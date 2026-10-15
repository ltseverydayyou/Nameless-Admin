from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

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


def transform(path: Path, ast: str) -> tuple[bytes, int, int]:
    src = path.read_bytes()
    if path.name == "part-001.lua":
        return src, 0, 0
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
    with tempfile.TemporaryDirectory(prefix="na-solara-") as temp:
        copy = Path(temp) / path.name
        copy.write_bytes(parsed)
        proc = subprocess.run([ast, str(copy)], capture_output=True)
    if proc.returncode or proc.stderr:
        raise ValueError(f"{path}: " + proc.stderr.decode("utf-8", errors="replace"))
    tree = json.loads(proc.stdout)
    moved = 0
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
            if fn.get("index") == "add" and fn.get("expr", {}).get("global") == "cmd" and len(args) >= 3:
                allowed.add(id(args[2]))
    chosen = []
    for cb in walk(tree["root"]):
        if cb.get("type") != "AstExprFunction" or cb.get("functionDepth") != 1 or id(cb) not in allowed:
            continue
        start, end = span(cb, starts)
        if end - start < 512 or any(a <= start < b for a, b, _ in chosen):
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
        label = f"NA-split/common/{path.name}:{line}"
        cut = span(target["name"], starts)[1] + 1 if target else 0
        replacement = prefix + "__NA_SPLIT_LAZY(" + json.dumps(path.name) + f", {start + 1}, {end}, {cut}, " + json.dumps(label) + ")"
        chosen.append((start, end, replacement.encode("utf-8")))
        moved += end - start
    for start, end, replacement in sorted(chosen, reverse=True):
        src = src[:start] + replacement + src[end:]
    return src, len(chosen), moved


def build(ast: str | None = None, check: bool = False) -> dict:
    from build_split_na import loader_digest, render_manifest

    ast = ast or os.environ.get("LUAU_AST") or shutil.which("luau-ast") or shutil.which("luau-ast.exe")
    nearby = ROOT.parent.parent / "luau-windows" / "luau-ast.exe"
    if not ast and nearby.is_file():
        ast = str(nearby)
    if not ast:
        raise RuntimeError("luau-ast is required; set LUAU_AST or pass --ast")
    out = ROOT / "NA-split" / "solara"
    parts = []
    total = moved = 0
    for path in sorted((ROOT / "NA-split" / "common").glob("part-*.lua")):
        data, count, size = transform(path, ast)
        parts.append((path.name, data))
        total += count
        moved += size
    manifest = render_manifest(parts, loader_digest()).replace(b'directory = "common"', b'directory = "solara"')
    source = (ROOT / "NA-split" / "common" / "manifest.lua").read_bytes()
    version = hashlib.sha256(manifest + source).hexdigest()[:16].encode("ascii")
    manifest = re.sub(rb'version = "[^"]+"', b'version = "' + version + b'"', manifest, count=1)
    source = source[source.index(b"local meta = {") + len(b"local meta = "):source.rindex(b"return meta")].strip()
    manifest = manifest.replace(b"\r\nreturn meta", b"\r\nmeta.sources = " + source + b"\r\n\r\nreturn meta")
    expected = dict(parts)
    expected["manifest.lua"] = manifest
    if check:
        valid = out.is_dir() and {p.name for p in out.glob("*.lua")} == set(expected)
        valid = valid and all((out / name).read_bytes() == data for name, data in expected.items())
        if not valid:
            raise RuntimeError("Solara files are outdated; rebuild with tools/build_solara_na.py")
    else:
        out.mkdir(parents=True, exist_ok=True)
        for name, data in expected.items():
            (out / name).write_bytes(data)
        for path in out.glob("*.lua"):
            if path.name not in expected:
                path.unlink()
    return {"files": len(parts), "callbacks": total, "deferred_bytes": moved}


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--ast")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    print(json.dumps(build(args.ast, args.check)))
