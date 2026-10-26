import argparse
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_split_na import tokenize


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--luau", default="luau")
    parser.add_argument("--ref")
    args = parser.parse_args()
    path = "NA-split/common/part-007.lua"
    code = subprocess.check_output(["git", "show", args.ref + ":" + path], cwd=ROOT).decode("utf-8") if args.ref else (ROOT / path).read_bytes().decode("utf-8")
    code = code[:code.index("NAmanage.PartESP_RebuildVisuals =")]
    lines = code.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == "const":
            row, col = token.line - 1, token.column - 1
            lines[row] = lines[row][:col] + "local" + lines[row][col + 5:]
    with tempfile.TemporaryDirectory(prefix="na-part-esp-") as tmp:
        base = Path(tmp)
        (base / "runtime.luau").write_text("return function(ctx)\nsetfenv(1, ctx)\n" + "\n".join(lines) + "\nreturn NAmanage\nend\n", encoding="utf-8")
        (base / "test.luau").write_bytes((ROOT / "tests/part_esp_distance_regression.luau").read_bytes())
        subprocess.run([args.luau, str(base / "test.luau")], check=True)


if __name__ == "__main__":
    main()
