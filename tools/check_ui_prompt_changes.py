import argparse
import subprocess
import tempfile
from pathlib import Path
from build_split_na import tokenize

parser = argparse.ArgumentParser()
parser.add_argument("--compiler", required=True)
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
files = sorted((root / "NA-split/common").glob("*.lua"))
files += [root / name for name in ("Source.lua", "NA testing.lua", "NAUI.lua", "NAUITEST.lua")]
files += sorted((root / "tests").glob("*.luau"))
failures = []
with tempfile.TemporaryDirectory(prefix="na-luau-") as tmp:
    for index, path in enumerate(files):
        lines = path.read_text(encoding="utf-8-sig").splitlines()
        for token in reversed(tokenize(lines)):
            if token.value == "const":
                line = lines[token.line - 1]
                start = token.column - 1
                lines[token.line - 1] = line[:start] + "local" + line[start + 5:]
        target = Path(tmp) / (str(index) + ".luau")
        target.write_text("\n".join(lines) + "\n", encoding="utf-8")
        result = subprocess.run([args.compiler, str(target)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE, text=True, encoding="utf-8")
        if result.returncode:
            failures.append((str(path.relative_to(root)), result.stderr))
for name, error in failures:
    print(name + "\n" + error)
print(str(len(files) - len(failures)) + "/" + str(len(files)) + " Luau files compiled")
raise SystemExit(bool(failures))
