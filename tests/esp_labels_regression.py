import argparse
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_split_na import tokenize


def section(path, first, last):
    source = path.read_bytes().decode("utf-8").replace("\r\n", "\n")
    start = source.index(first)
    return source[start:source.index(last, start)]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--luau", default="luau")
    args = parser.parse_args()
    common = ROOT / "NA-split/common"
    code = section(common / "part-005.lua", "NAmanage.LoadESPSettings =", "NAmanage.ESP_LocatorRegisterArrow =")
    code += section(common / "part-007.lua", "do\n\tconst cache = NAmanage.ensureWeakKeyTable()", "NAmanage.ESP_RegisterModel=")
    code += "\nNAmanage.LoadESPSettings()\n"
    code += section(common / "part-027.lua", "for _, field in {\n\t{ \"Show Account Age", 'NAgui.addSection("Label Appearance")')
    lines = code.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == "const":
            row, col = token.line - 1, token.column - 1
            lines[row] = lines[row][:col] + "local" + lines[row][col + 5:]
    with tempfile.TemporaryDirectory(prefix="na-esp-labels-") as temp:
        base = Path(temp)
        (base / "runtime.luau").write_text("return function(ctx)\nsetfenv(1, ctx)\n" + "\n".join(lines) + "\nreturn NAmanage\nend\n", encoding="utf-8")
        (base / "test.luau").write_bytes((ROOT / "tests/esp_labels_regression.luau").read_bytes())
        subprocess.run([args.luau, str(base / "test.luau")], check=True)


if __name__ == "__main__":
    main()
