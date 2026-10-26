import argparse
import re
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return path.read_bytes().decode("utf-8").replace("\r\n", "\n")


def section(text, first, last):
    start = text.index(first)
    return text[start:text.index(last, start)]


def make_na():
    text = read(ROOT / "NA-split/common/part-013.lua")
    helper = section(text, "do\n\tlocal names, aliases, flips", "NAmanage.LoadSynSaveInstance =")
    code = helper + section(text, "NAmanage.LoadSynSaveInstance =", "NAmanage.SynSaveInstanceLoader =")
    code += section(text, "NAmanage.TrimSaveInstanceText =", "NAmanage.RunSaveInstance =")
    schema = read(ROOT / "NA-split/common/part-004.lua")
    rows = []
    for key in ("DecompileTimeout", "BytecodeTimeout", "CompressionMode", "NotCreatableFixes"):
        start = schema.index("\t\tsaveInstance" + key + " = {")
        rows.append(schema[start:schema.index("\n\t\t};", start) + len("\n\t\t};")])
    code += "\nlocal schema = {\n" + "\n".join(rows) + "\n}\n"
    code += "return { kind = 'na'; merge = NAmanage.MergeSaveOptions; fix = NAmanage.FixSaveOptions; wrap = NAmanage.LoadSynSaveInstance(); build = NAmanage.BuildSaveInstanceOptions; parse = NAmanage.ParseSaveInstanceList; schema = schema }\n"
    import sys
    sys.path.insert(0, str(ROOT / "tools"))
    from build_split_na import tokenize
    lines = code.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == "const":
            row, col = token.line - 1, token.column - 1
            lines[row] = lines[row][:col] + "local" + lines[row][col + 5:]
    return [("na", "\n".join(lines), helper)]


def make_dex():
    module = read(ROOT / "DexPlusModules/SaveInstance.luau")
    config = section(module, "\tlocal SaveInstanceArgs =", "\tlocal function AddCheckbox")
    parse = section(module, "\tlocal function parseSimpleList", "\tlocal function parseAutoNumber")
    build = section(module, "\tlocal function buildSaveOptions", "\tlocal function refreshFileNamePreview")
    clone = section(module, "\tcloneOptions = function(options)", "\tlocal function buildSaveOptions")
    result = []
    for name in ("DexPlusBackup.luau", "DexByMoonMobile"):
        text = read(ROOT / name)
        helper = section(text, "\t\tdo\n\t\t\tlocal names, aliases, flips", "\t\tenv.saveinstance = (function()")
        start = text.index("\t\tenv.saveinstance = (function()")
        end = text.index("\n\t\tend)()", start) + len("\n\t\tend)()")
        wrapper = text[start:end] + "\n"
        code = helper + wrapper + config + parse + clone + build
        code += "\nreturn { kind = 'dex'; merge = Main.MergeSaveOptions; fix = Main.FixSaveOptions; wrap = env.saveinstance; build = buildSaveOptions; parse = parseSimpleList; args = SaveInstanceArgs }\n"
        result.append((name, code, helper))
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--luau", default="luau")
    parser.add_argument("--upstream", type=Path)
    args = parser.parse_args()
    sources = make_na() if (ROOT / "NA-split").is_dir() else make_dex()
    with tempfile.TemporaryDirectory(prefix="save-options-") as temp:
        base = Path(temp)
        modules = []
        for i, (name, code, helper) in enumerate(sources):
            if args.upstream:
                docs = section(read(args.upstream), "--- @interface SaveInstanceOptions", "--- @interface OptionsAliases")
                expected = set(re.findall(r"@field (\w+)", docs))
                keys = set(re.findall(r'"(\w+)"', helper[:helper.index("} do names")]))
                assert keys == expected, (name, keys - expected, expected - keys)
            (base / f"runtime{i}.luau").write_text("return function(ctx)\nsetfenv(1, ctx)\n" + code + "\nend\n", encoding="utf-8")
            modules.append(f'require("./runtime{i}")')
        test = "local factories = { " + ", ".join(modules) + " }\n" + read(ROOT / "tests/save_options_regression.luau")
        (base / "test.luau").write_text(test, encoding="utf-8")
        subprocess.run([args.luau, str(base / "test.luau")], check=True)


if __name__ == "__main__":
    main()
