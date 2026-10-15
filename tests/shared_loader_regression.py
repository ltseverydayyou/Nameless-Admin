from pathlib import Path
import argparse
import json
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_deferred_na import transform, apply_rows
from build_split_na import BOOT_LOADER, tokenize


def normal(data):
    lines = data.decode("utf-8").splitlines(keepends=True)
    starts = [0]
    for line in lines:
        starts.append(starts[-1] + len(line.encode("utf-8")))
    out = bytearray(data)
    for token in tokenize([line.rstrip("\r\n") for line in lines]):
        if token.value == "const":
            at = starts[token.line - 1] + len(lines[token.line - 1][:token.column - 1].encode("utf-8"))
            out[at:at + 5] = b"local"
    return bytes(out)


def run(cmd):
    proc = subprocess.run(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
    if proc.returncode:
        raise AssertionError(proc.stderr.decode("utf-8", errors="replace"))


def literal(text):
    eq = "="
    while "]" + eq + "]" in text:
        eq += "="
    return "[" + eq + "[" + text + "]" + eq + "]"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--ast", required=True)
    parser.add_argument("--compiler", required=True)
    parser.add_argument("--luau", required=True)
    args = parser.parse_args()
    total = 0
    bodies = []
    with tempfile.TemporaryDirectory(prefix="na-check-") as temp:
        tmp = Path(temp)
        files = list((ROOT / "NA-split/common").glob("*.lua"))
        rows = {}
        name = None
        for line in (ROOT / "NA-split/common/deferred.lua").read_text(encoding="utf-8").splitlines():
            match = re.search(r'\["(part-\d+\.lua)"\] = \{', line)
            if match:
                name = match.group(1)
                rows[name] = []
            elif line.strip().startswith("{"):
                rows[name].append(json.loads("[" + line.strip()[1:-2] + "]"))
        files += [ROOT / "Source.lua", ROOT / "NA testing.lua"]
        plugin = ROOT.parent / "NA-Plugins/doors.lua"
        if plugin.is_file():
            files.append(plugin)
        for index, path in enumerate(files):
            data = path.read_bytes()
            target = tmp / f"compile-{index}.luau"
            target.write_bytes(normal(data))
            run([args.compiler, "--binary", str(target)])
            total += 1
            if path.name in rows:
                slim = apply_rows(data, path.name, rows[path.name])
                target.write_bytes(normal(slim))
                run([args.compiler, "--binary", str(target)])
                for first, last, cut, _, _ in rows[path.name]:
                    body = b"function" + data[cut - 1:last] if cut else data[first - 1:last]
                    assert body.startswith(b"function") and body.rstrip().endswith(b"end")
                    bodies.append(body)
        target = tmp / "deferred.luau"
        target.write_bytes(normal(b"return {\n" + b",\n".join(bodies) + b"\n}"))
        run([args.compiler, "--binary", str(target)])

        pad = "x" * 600
        src = ('mark = "🌋"\r\n'
               f'function plain(x) local pad="{pad}"; return x + 2 end\r\n'
               f'do local n=7; function captured(x) local pad="{pad}"; return n+x end end\r\n'
               'cmd={add=function(a,b,fn) callback=fn end}\r\n'
               f'cmd.add({{"test"}},{{}},function(x) local pad="{pad}"; return x*3 end)\r\n'
               f'value=function(x) local n=x; local pad="{pad}"; return function() return n end end\r\n'
               'mt={}\r\n'
               f'mt.__index=function() local pad="{pad}"; return 4 end\r\n'
               'obj={}\r\n'
               f'function obj:method(x) local pad="{pad}"; return self,x end\r\n')
        source = tmp / "part-999.lua"
        source.write_bytes(src.encode("utf-8"))
        slim, count, _ = transform(source, args.ast)
        assert count == 3, count
        from build_deferred_na import plan
        data = plan(source, args.ast)
        code = (ROOT / "Source.lua").read_text(encoding="utf-8")
        prep = code[code.index("local function __NA_SPLIT_PREPARE("):code.index("local function __NA_SPLIT_LAZY(name")]
        check = next(line for line in code.splitlines() if line.startswith("local __NA_SPLIT_LIMITED ="))
        harness = 'local src=' + json.dumps(src, ensure_ascii=False) + '\nlocal env=setmetatable({}, {__index=getfenv()})\n'
        harness += "local __NA_SPLIT_DEFER\nlocal saved\nlocal function __NA_SPLIT_REMEMBER(_, s) saved=s end\n" + prep
        harness += 'assert(__NA_SPLIT_PREPARE(src,"part-999.lua")==src)\n'
        table = '{["part-999.lua"]={' + ','.join('{' + ','.join(json.dumps(v) for v in row) + '}' for row in data) + '}}'
        harness += '__NA_SPLIT_DEFER=' + table + '\nlocal slim=__NA_SPLIT_PREPARE(src,"part-999.lua")\nassert(saved==src and #slim<#src)\n'
        harness += '__NA_SPLIT_DEFER={["part-999.lua"]={{0,3,0,1,""}}}\nassert(__NA_SPLIT_PREPARE(src,"part-999.lua")==src)\n'
        harness += 'local function limited(hookfunction,getconnections)\n' + check + '\nreturn __NA_SPLIT_LIMITED\nend\n'
        harness += 'local fn=function() end\nassert(limited(nil,nil))\nassert(limited(fn,nil))\nassert(limited(nil,fn))\nassert(not limited(fn,fn))\n'
        harness += '''env.__NA_SPLIT_LAZY=function(_,first,last,cut)
 local body=cut>0 and "function"..src:sub(cut,last) or src:sub(first,last)
 local factory=assert(loadstring("return "..body))
 setfenv(factory,env)
 local fn=factory()
 return function(...) return fn(...) end
end
'''
        harness += 'local fn=assert(loadstring(slim))\nsetfenv(fn,env)\nfn()\n'
        harness += '''assert(env.plain(3)==5)
assert(env.captured(3)==10)
assert(env.callback(4)==12)
assert(env.value(8)()==8)
assert(env.mt.__index()==4)
local obj,x=env.obj:method(5)
assert(obj==env.obj and x==5)
'''
        target = tmp / "semantics.luau"
        target.write_text(harness, encoding="utf-8", newline="\n")
        run([args.luau, str(target)])

    for name, testing in (("Source.lua", "false"), ("NA testing.lua", "true")):
        text = (ROOT / name).read_text(encoding="utf-8")
        prefix = text[text.index("--!nonstrict"):text.index("local __NA_SPLIT_LOAD_TOKEN")].rstrip()
        expected = BOOT_LOADER.format(source_tag=name, testing=testing, prefix=prefix, chunk_count=29)
        assert expected.rstrip() == text.rstrip(), f"loader template drift: {name}"
    assert {p.name for p in (ROOT / "NA-split").iterdir() if p.is_dir()} == {"common"}
    print(json.dumps({"syntax_files": total, "deferred_functions": len(bodies), "semantics": "passed", "capability_modes": "passed", "loader_templates": "passed", "shared_distribution": "passed"}))


if __name__ == "__main__":
    main()
