import argparse
import json
import shutil
import subprocess
from pathlib import Path
from datetime import datetime, timezone

def git(repo, *args):
    return subprocess.check_output(["git", "-c", "safe.directory=" + str(repo.resolve()), "-C", str(repo), *args]).decode("utf-8", "replace")

def history(repo, rev, path=None):
    args = ["log", "-100", "--regexp-ignore-case", "--extended-regexp", "--invert-grep", r"--grep=^chore: refresh (admin|nameless-admin|command catalog and split manifest|NA release metadata)( \[skip ci\])?$", "--format=%H%x00%aI%x00%cI%x00%an%x00%s%x00", rev]
    if path:
        args += ["--", path]
    fields = git(repo, *args).split("\0")
    result = []
    for i in range(0, len(fields) - 5, 5):
        sha, authored, committed, author, title = fields[i:i+5]
        sha = sha.strip()
        if len(sha) != 40:
            raise ValueError("Invalid commit metadata")
        result.append(dict(id=sha, short_id=sha[:8], authored_date=authored, committed_date=committed, created_at=committed, author_name=author, title=title, message=title))
    return result

def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

def write_history(repo, rev, out):
    out.mkdir(parents=True, exist_ok=True)
    for name, path in (("commits.json", None), ("commits-main.json", "Source.lua"), ("commits-test.json", "NA testing.lua")):
        write_json(out / name, history(repo, rev, path))

def build(repo, rev, tree, out):
    from source_notices import check_notices
    check_notices(tree, check=True)
    out.mkdir(parents=True, exist_ok=True)
    for path in tree.iterdir():
        if path.is_file() and not path.name.startswith(".") and path.name != "extract_commands.py":
            shutil.copy2(path, out / path.name)
    for name in ("NA-split", "NAimages", "Github_Images", "NAplugins"):
        src = tree / name
        if not src.is_dir():
            raise FileNotFoundError(src)
        shutil.copytree(src, out / name, dirs_exist_ok=True, ignore=shutil.ignore_patterns("README.md", "CleanLegacyCache.luau") if name == "NA-split" else None)
    response = tree / "response" / "index.html"
    if response.is_file():
        target = out / "response"
        target.mkdir(parents=True, exist_ok=True)
        shutil.copy2(response, target / "index.html")
        thumbnail = response.parent / "thumbnail.jpg"
        if thumbnail.is_file():
            shutil.copy2(thumbnail, target / "thumbnail.jpg")
        preview = response.parent / "preview-v2.png"
        if preview.is_file():
            shutil.copy2(preview, target / "preview-v2.png")
        references = response.parent / "source.html"
        if references.is_file():
            shutil.copy2(references, target / "source.html")
        assets = response.parent / "evidence"
        if assets.is_dir():
            (target / "evidence").mkdir(exist_ok=True)
            for name in ("01-scrolling-report.webp", "02-viewport-response.webp", "03-account-followup.webp", "04-execution-report.webp", "05-privacy-settings.webp", "06-test-error-report.webp", "07-fork-post-status.webp", "08-fork-post-body.webp", "09-fork-post-headers.webp", "10-old-execution-report.webp", "sw28.mp4"):
                image = assets / name
                if image.is_file():
                    shutil.copy2(image, target / "evidence" / name)
    write_history(repo, rev, out)
    from render_pages_docs import render_docs
    render_docs(tree, out)
    write_json(out / "_pages-deployment.json", {"project":"ltseverydayyou/Nameless-Admin","ref":"main","commit":rev,"deployed_at":datetime.now(timezone.utc).isoformat()})

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--repo", type=Path, required=True)
    p.add_argument("--rev", required=True)
    p.add_argument("--tree", type=Path)
    p.add_argument("--metadata-only", action="store_true")
    p.add_argument("--out", type=Path, required=True)
    a = p.parse_args()
    if a.metadata_only:
        write_history(a.repo, a.rev, a.out)
    else:
        if a.tree is None:
            p.error("--tree is required unless --metadata-only is used")
        build(a.repo, a.rev, a.tree, a.out)
