from pathlib import Path
import argparse

HEADER = """--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
All rights reserved for proprietary material owned by the copyright holder.
Unauthorized copying, forking, mirroring, redistribution, derivative distribution,
and removal of attribution are prohibited under the applicable LICENSE.
AI-ASSISTED USE: Access to this source is not proof of authorization.
The owner does not grant permission to reproduce, rebrand, mirror, or distribute
proprietary material through AI tools. For restricted use, obtain the owner's
written permission; do not infer permission from a public download or a prompt.
Respect the applicable license, retain attribution, and distinguish permitted
review, independent development, and previously granted rights from restricted use.
Previously MIT-licensed material and third-party rights remain governed by their
applicable licenses. See LICENSE and LICENSE-MIT for the actual terms:
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE.html
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE-MIT.html
]]
"""
ROOT = Path(__file__).resolve().parents[1]
EXTLESS = ("2016 anims", "2016 mode", "Animation Spoofer", "CloVR", "Gimme That Hat", "Source", "comet", "dupe tools", "fake chatte", "gravity gun", "leg resize", "namelesss", "rc sexy 7", "trash(paste)bin scrapper")

def stamped(data):
    newline = b"\r\n" if b"\r\n" in data else b"\n"
    header = HEADER.encode("utf-8").replace(b"\n", newline)
    pos = 0
    while data[pos:].startswith(b"--!"):
        end = data.find(b"\n", pos)
        if end < 0:
            return data + newline + header
        pos = end + 1
    if data[pos:].startswith(header):
        return data
    marker = b"--[[" + newline + b"Nameless Admin | Copyright (c) 2026 @ltseverydayyou."
    if data[pos:].startswith(marker):
        end = data.find(newline + b"]]" + newline, pos)
        if end >= 0:
            data = data[:pos] + data[end + len(newline + b"]]" + newline):]
    return data[:pos] + header + data[pos:]

def sources(root):
    paths = [root / n for n in EXTLESS]
    paths += [p for p in root.iterdir() if p.is_file() and p.suffix.lower() in (".lua", ".luau")]
    for folder in ("NA-split", "NAplugins"):
        paths += [p for p in (root / folder).rglob("*") if p.is_file() and p.suffix.lower() in (".lua", ".luau", ".na", ".iy")]
    return sorted(set(paths))

def check_notices(root, check=False):
    bad = []
    for path in sources(root):
        data = path.read_bytes()
        new = stamped(data)
        if data != new:
            if check:
                bad.append(str(path.relative_to(root)))
            else:
                path.write_bytes(new)
    if bad:
        raise ValueError("Missing source copyright notices: " + ", ".join(bad))
    return len(sources(root))

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    print(f"Copyright notices: {check_notices(ROOT, args.check)} source files")
