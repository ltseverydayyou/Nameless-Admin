from pathlib import Path
import argparse
import json
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_solara_na import transform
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
        files = list((ROOT / "NA-split/common").glob("*.lua")) + list((ROOT / "NA-split/solara").glob("*.lua"))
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
            if path.parent.name == "solara" and path.name.startswith("part-"):
                for match in re.finditer(rb'__NA_SPLIT_LAZY\("([^"]+)", (\d+), (\d+), (\d+),', data):
                    name, first, last, cut = match.groups()
                    source = (ROOT / "NA-split/common" / name.decode("ascii")).read_bytes()
                    first, last, cut = int(first), int(last), int(cut)
                    body = b"function" + source[cut - 1:last] if cut else source[first - 1:last]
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
        harness = 'local src=' + json.dumps(src, ensure_ascii=False) + '\nlocal env=setmetatable({}, {__index=getfenv()})\n'
        harness += '''env.__NA_SPLIT_LAZY=function(_,first,last,cut)
 local body=cut>0 and "function"..src:sub(cut,last) or src:sub(first,last)
 local factory=assert(loadstring("return "..body))
 setfenv(factory,env)
 local fn=factory()
 return function(...) return fn(...) end
end
'''
        harness += 'local fn=assert(loadstring(' + literal(slim.decode("utf-8")) + '))\nsetfenv(fn,env)\nfn()\n'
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
    print(json.dumps({"syntax_files": total, "deferred_functions": len(bodies), "semantics": "passed", "loader_templates": "passed"}))


if __name__ == "__main__":
    main()
