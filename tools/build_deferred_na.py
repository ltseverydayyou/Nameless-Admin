from __future__ import annotations

import argparse
from bisect import bisect_right
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
try:
    from .source_notices import stamped
except ImportError:
    from source_notices import stamped

ROOT = Path(__file__).resolve().parents[1]


def span(node: dict, starts: list[int]) -> tuple[int, int]:
    left, right = node["location"].split(" - ")
    a, b = (int(v) for v in left.split(","))
    c, d = (int(v) for v in right.split(","))
    return starts[a] + b, starts[c] + d


def walk(node):
    if isinstance(node, dict):
        yield node
        for value in node.values():
            yield from walk(value)
    elif isinstance(node, list):
        for value in node:
            yield from walk(value)


def outer_walk(node):
    if isinstance(node, dict):
        if node.get("type") == "AstExprFunction":
            return
        yield node
        for value in node.values():
            yield from outer_walk(value)
    elif isinstance(node, list):
        for value in node:
            yield from outer_walk(value)


def settings_plan(root: dict, starts: list[int]) -> list:
    for node in walk(root):
        if node.get("type") != "AstStatLocal" or [v["name"] for v in node.get("vars", [])] != ["okBuild", "errBuild"]:
            continue
        values = node.get("values", [])
        if len(values) != 1 or values[0].get("func", {}).get("global") != "pcall":
            continue
        args = values[0].get("args", [])
        if len(args) != 1 or args[0].get("type") != "AstExprFunction":
            continue
        cb = args[0]
        first, last = span(cb, starts)
        if cb.get("args") or cb.get("vararg") or any(n.get("type") == "AstStatReturn" for n in outer_walk(cb["body"])):
            continue
        refs = [(span(n["local"], starts)[0], span(n, starts)[0])
                for n in walk(cb) if n.get("type") == "AstExprLocal"]
        if any(not first <= decl < last for decl, _ in refs):
            continue
        stmts = cb["body"]["body"]
        if not stmts:
            continue
        pos = span(stmts[0], starts)[0]
        ends = [span(st, starts)[1] for st in stmts]
        safe = [end for end in ends if not any(decl < end <= ref for decl, ref in refs)]
        if not safe or safe[-1] != ends[-1]:
            continue
        groups = []
        while pos < safe[-1]:
            candidates = [end for end in safe if pos < end <= pos + 40000]
            end = candidates[-1] if candidates else next(end for end in safe if end > pos)
            groups.append([pos + 1, end, bisect_right(starts, pos)])
            pos = end
        if len(groups) < 2:
            continue
        return [first + 1, last, 0, bisect_right(starts, first), "", groups]
    raise ValueError("Settings callback cannot be safely split; check local lifetimes and returns")


def lua_value(value):
    if isinstance(value, list):
        return "{" + ", ".join(lua_value(v) for v in value) + "}"
    return json.dumps(value, ensure_ascii=False)


def plan(path: Path, ast: str) -> list[list]:
    src = path.read_bytes()
    if path.name == "part-001.lua":
        return []
    lines = src.splitlines(keepends=True)
    starts = [0]
    for line in lines:
        starts.append(starts[-1] + len(line))
    from build_split_na import tokenize

    parsed = bytearray(src)
    text = src.decode("utf-8").splitlines()
    for token in tokenize(text):
        if token.value == "const":
            at = starts[token.line - 1] + len(text[token.line - 1][:token.column - 1].encode("utf-8"))
            parsed[at:at + 5] = b"local"
    with tempfile.TemporaryDirectory(prefix="na-deferred-") as temp:
        copy = Path(temp) / path.name
        copy.write_bytes(parsed)
        proc = subprocess.run([ast, str(copy)], capture_output=True)
    if proc.returncode or proc.stderr:
        raise ValueError(f"{path}: " + proc.stderr.decode("utf-8", errors="replace"))
    tree = json.loads(proc.stdout.decode("utf-8", errors="surrogateescape"))
    named = {id(node["func"]): node for node in walk(tree["root"])
             if node.get("type") == "AstStatFunction"}
    allowed = set(named)
    for node in walk(tree["root"]):
        if node.get("type") == "AstStatAssign":
            if any(str(v.get("index", "")).startswith("__") for v in node.get("vars", [])):
                continue
            for value in node.get("values", []):
                if value.get("type") in {"AstExprFunction", "AstExprBinary"}:
                    allowed.update(id(v) for v in walk(value) if v.get("type") == "AstExprFunction")
        if node.get("type") == "AstExprCall":
            fn = node.get("func", {})
            args = node.get("args", [])
            if fn.get("expr", {}).get("global") != "cmd":
                continue
            if fn.get("index") == "add" and len(args) >= 3:
                allowed.add(id(args[2]))
            elif fn.get("index") == "register" and args and args[0].get("type") == "AstExprTable":
                for item in args[0]["items"]:
                    if item.get("kind") == "record" and item["key"].get("value") == "callback":
                        allowed.add(id(item["value"]))
    chosen = [settings_plan(tree["root"], starts)] if path.name == "part-027.lua" else []
    for cb in walk(tree["root"]):
        if cb.get("type") != "AstExprFunction" or cb.get("functionDepth") != 1 or id(cb) not in allowed:
            continue
        start, end = span(cb, starts)
        if end - start < 512 or any(row[0] <= start + 1 <= row[1] for row in chosen):
            continue
        captures = [ref for ref in walk(cb) if ref.get("type") == "AstExprLocal"
                    and not start <= span(ref["local"], starts)[0] < end]
        if captures:
            continue
        body = src[start:end].decode("utf-8")
        target = named.get(id(cb))
        prefix = ""
        if not target and not re.match(r"function\s*\(", body):
            continue
        if target:
            name = target["name"]
            if name.get("op") == ":" or str(name.get("index", "")).startswith("__") or any(n.get("type") == "AstExprLocal" for n in walk(name)):
                continue
            left, right = span(name, starts)
            prefix = src[left:right].decode("utf-8") + " = "
            body = "function" + src[right:end].decode("utf-8")
        if not body.startswith("function") or not body.rstrip().endswith("end"):
            raise ValueError(f"invalid callback boundary in {path}:{cb['location']}")
        line = int(cb["location"].split(",", 1)[0]) + 1
        cut = span(target["name"], starts)[1] + 1 if target else 0
        chosen.append([start + 1, end, cut, line, prefix])
    return sorted(chosen)


def apply_rows(source: bytes, name: str, rows: list[list]) -> bytes:
    for row in reversed(rows):
        first, last, cut, line, prefix = row[:5]
        label = f"NA-split/common/{name}:{line}"
        args = [name, first, last, cut, label] + row[5:]
        code = prefix + "__NA_SPLIT_LAZY(" + ", ".join(lua_value(v) for v in args) + ")"
        source = source[:first - 1] + code.encode("utf-8") + source[last:]
    return source


def transform(path: Path, ast: str) -> tuple[bytes, int, int]:
    rows = plan(path, ast)
    return apply_rows(path.read_bytes(), path.name, rows), len(rows), sum(row[1] - row[0] + 1 for row in rows)


def build(ast: str | None = None, check: bool = False) -> dict:
    ast = ast or os.environ.get("LUAU_AST") or shutil.which("luau-ast") or shutil.which("luau-ast.exe")
    nearby = ROOT.parent.parent / "luau-windows" / "luau-ast.exe"
    if not ast and nearby.is_file():
        ast = str(nearby)
    if not ast:
        raise RuntimeError("luau-ast is required; set LUAU_AST or pass --ast")
    out = ROOT / "NA-split" / "common" / "deferred.lua"
    lines = ["return {"]
    total = moved = 0
    for path in sorted(out.parent.glob("part-*.lua")):
        rows = plan(path, ast)
        if not rows:
            continue
        lines.append("\t[" + json.dumps(path.name) + "] = {")
        for row in rows:
            values = [lua_value(value) for value in row]
            lines.append("\t\t{" + ", ".join(values) + "};")
        lines.append("\t};")
        total += len(rows)
        moved += sum(row[1] - row[0] + 1 for row in rows)
    lines.extend(["}", ""])
    data = stamped("\r\n".join(lines).encode("utf-8"))
    if check:
        if not out.is_file() or out.read_bytes() != data:
            raise RuntimeError("Deferred metadata is outdated; refresh the split metadata")
    else:
        out.write_bytes(data)
    return {"callbacks": total, "deferred_bytes": moved, "data": data}


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--ast")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    result = build(args.ast, args.check)
    print(json.dumps({k: v for k, v in result.items() if k != "data"}))
