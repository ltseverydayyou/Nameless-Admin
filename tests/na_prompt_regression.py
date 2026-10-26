import argparse
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_split_na import tokenize


def source(path, ref):
    if ref:
        return subprocess.check_output(["git", "show", f"{ref}:{path}"], cwd=ROOT).decode("utf-8")
    return (ROOT / path).read_bytes().decode("utf-8")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--luau", default="luau")
    parser.add_argument("--ref")
    args = parser.parse_args()
    prev = source("NA-split/common/part-016.lua", args.ref)
    part = source("NA-split/common/part-017.lua", args.ref)
    code = prev[prev.index("NAStuff.instantProximityPrompts ="):]
    code += "\n" + part[:part.index('cmd.add({"enableproximitypromptservice"')]
    lines = code.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == "const":
            row, col = token.line - 1, token.column - 1
            lines[row] = lines[row][:col] + "local" + lines[row][col + 5:]
    with tempfile.TemporaryDirectory(prefix="na-prompts-") as tmp:
        base = Path(tmp)
        (base / "runtime.luau").write_text("return function(env)\nsetfenv(1, env)\n" + "\n".join(lines) + "\nend\n", encoding="utf-8")
        (base / "test.luau").write_bytes((ROOT / "tests/na_prompt_regression.luau").read_bytes())
        subprocess.run([args.luau, str(base / "test.luau")], check=True)


if __name__ == "__main__":
    main()
