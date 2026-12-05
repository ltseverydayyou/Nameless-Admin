from html import escape
from pathlib import Path
import sys

VENDOR = Path(__file__).with_name("vendor")
sys.path[:0] = [str(p) for p in sorted(VENDOR.glob("*.whl"))]

from markdown_it import MarkdownIt
from pygments import highlight
from pygments.formatters import HtmlFormatter
from pygments.lexers import get_lexer_by_name
from pygments.lexers.special import TextLexer
from pygments.util import ClassNotFound

CSS = """
:root{color-scheme:light dark;--bg:#fff;--surface:#f6f8fa;--fg:#1f2328;--muted:#656d76;--line:#d0d7de;--accent:#0969da;--header:#fff}
@media(prefers-color-scheme:dark){:root:not([data-theme=light]){color-scheme:dark;--bg:#0d1117;--surface:#161b22;--fg:#e6edf3;--muted:#8b949e;--line:#30363d;--accent:#58a6ff;--header:#0d1117}}
:root[data-theme=dark]{color-scheme:dark;--bg:#0d1117;--surface:#161b22;--fg:#e6edf3;--muted:#8b949e;--line:#30363d;--accent:#58a6ff;--header:#0d1117}
:root[data-theme=light]{color-scheme:light}
*{box-sizing:border-box}
html{scroll-padding-top:80px}
body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.65 -apple-system,BlinkMacSystemFont,"Segoe UI",Helvetica,Arial,sans-serif}
a{color:var(--accent);text-decoration:none;overflow-wrap:anywhere}
a:hover{text-decoration:underline}
header{position:sticky;top:0;z-index:5;background:var(--header);border-bottom:1px solid var(--line)}
.bar{max-width:1080px;margin:auto;padding:12px 24px;display:flex;align-items:center;gap:12px;flex-wrap:wrap}
.brand{font-weight:650;color:var(--fg);display:flex;align-items:center;gap:8px;margin-right:auto}
.brand img{width:26px;height:26px;object-fit:contain}
nav{display:flex;flex-wrap:wrap;gap:14px;align-items:center;font-size:13px}
nav a{color:var(--muted)}
button{border:1px solid var(--line);border-radius:6px;background:var(--surface);color:var(--fg);font:inherit;font-size:12px;cursor:pointer;padding:6px 10px}
button:hover{border-color:var(--muted)}
button:focus-visible,a:focus-visible,summary:focus-visible{outline:2px solid var(--accent);outline-offset:3px}
main{max-width:980px;margin:32px auto;padding:32px 42px;border:1px solid var(--line);border-radius:8px}
h1,h2,h3,h4{line-height:1.28;margin:1.6em 0 .65em;letter-spacing:-.02em}
h1{font-size:2em}h2{font-size:1.45em;border-bottom:1px solid var(--line);padding-bottom:.35em}
h3{font-size:1.17em}
main>div:first-child h1,main>h1:first-child{margin-top:0}
p,ul,ol{margin:0 0 16px}
img{max-width:100%;height:auto;vertical-align:middle}
hr{height:1px;border:0;background:var(--line);margin:32px 0}
code,pre{font-family:ui-monospace,SFMono-Regular,Consolas,"Liberation Mono",monospace;font-size:.86em}
:not(pre)>code{background:var(--surface);border-radius:4px;padding:.2em .35em;overflow-wrap:anywhere}
pre{margin:0;padding:16px;overflow:auto;line-height:1.55;tab-size:4}
.codebox{position:relative;background:var(--surface);border:1px solid var(--line);border-radius:6px;margin:16px 0;overflow:hidden}
.codebar{display:flex;align-items:center;justify-content:space-between;padding:6px 12px;border-bottom:1px solid var(--line);font-size:12px;color:var(--muted)}
.codebar button{padding:3px 8px}
table{width:100%;border-collapse:collapse;font-size:14px;margin:16px 0}
th,td{border:1px solid var(--line);padding:8px 12px;text-align:left;overflow-wrap:anywhere}
th{background:var(--surface)}td[align=center]{text-align:center}
.table-wrap{overflow-x:auto;max-width:100%;margin:16px 0}.table-wrap table{margin:0}
details{border:1px solid var(--line);border-radius:6px;padding:12px 16px;margin:16px 0}
summary{cursor:pointer;color:var(--fg)}details[open] summary{margin-bottom:12px}
blockquote{border-left:3px solid var(--line);padding:0 16px;margin:16px 0;color:var(--muted)}
.license{white-space:pre-wrap;overflow-wrap:anywhere;background:var(--surface);border:1px solid var(--line);border-radius:6px}
footer{max-width:980px;margin:0 auto 32px;padding:0 24px;color:var(--muted);font-size:13px;display:flex;flex-wrap:wrap;gap:12px;justify-content:space-between}
@media(max-width:700px){.bar{padding:10px 14px;gap:8px}nav{gap:10px;font-size:12px}main{margin:14px 0;padding:24px 16px;border:0;border-radius:0}h1{font-size:1.7em}pre{padding:12px;font-size:12px}th,td{padding:6px 8px}footer{padding:0 16px}}
"""

JS = """
(() => {
  const root = document.documentElement;
  const theme = document.querySelector('#theme');
  const media = matchMedia('(prefers-color-scheme: dark)');
  const dark = () => root.dataset.theme === 'dark' || (!root.dataset.theme && media.matches);
  try { const saved = localStorage.getItem('na-pages-theme'); if (['light','dark'].includes(saved)) root.dataset.theme = saved; } catch {}
  const sync = () => { theme.textContent = dark() ? 'Light theme' : 'Dark theme'; };
  sync();
  theme.addEventListener('click', () => {
    root.dataset.theme = dark() ? 'light' : 'dark';
    try { localStorage.setItem('na-pages-theme', root.dataset.theme); } catch {}
    sync();
  });
  media.addEventListener?.('change', sync);
  document.querySelectorAll('main table').forEach(table => {
    const wrap = document.createElement('div'); wrap.className = 'table-wrap';
    table.before(wrap); wrap.append(table);
  });
  document.querySelectorAll('.copy').forEach(btn => btn.addEventListener('click', async () => {
    const code = btn.closest('.codebox').querySelector('code').textContent;
    try {
      await navigator.clipboard.writeText(code);
      btn.textContent = 'Copied';
    } catch { btn.textContent = 'Select text to copy'; }
    setTimeout(() => { btn.textContent = 'Copy'; }, 1800);
  }));
})();
"""

def fence(tokens, idx, options, env):
    tok = tokens[idx]
    lang = tok.info.strip().split()[0] if tok.info.strip() else "text"
    try:
        lexer = get_lexer_by_name("lua" if lang == "luau" else lang, stripnl=False, ensurenl=False)
    except ClassNotFound:
        lexer = TextLexer(stripnl=False, ensurenl=False)
    code = highlight(tok.content, lexer, HtmlFormatter(nowrap=True))
    return f'<div class="codebox"><div class="codebar"><span>{escape(lang)}</span><button type="button" class="copy">Copy</button></div><pre class="highlight"><code>{code}</code></pre></div>\n'

BASE = "https://ltseverydayyou.gitlab.io/Nameless-Admin/"
DESCRIPTION = "The official continuation of Nameless Admin. Explore the Roblox admin script, commands, plugins, loaders and documentation."

def page(title, content, raw):
    is_readme = raw == "README.md"
    name = "Nameless Admin" if is_readme else f"{title} | Nameless Admin"
    desc = DESCRIPTION if is_readme else f"Read the {title.lower()} for Nameless Admin."
    url = BASE if is_readme else BASE + raw + ".html"
    image = BASE + "_readme/banner.jpg"
    return f'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{escape(name)}</title>
<meta name="description" content="{escape(desc, quote=True)}">
<link rel="canonical" href="{url}">
<meta name="theme-color" content="#8b5cf6">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Nameless Admin">
<meta property="og:title" content="{escape(name, quote=True)}">
<meta property="og:description" content="{escape(desc, quote=True)}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{image}">
<meta property="og:image:secure_url" content="{image}">
<meta property="og:image:type" content="image/jpeg">
<meta property="og:image:width" content="2687">
<meta property="og:image:height" content="583">
<meta property="og:image:alt" content="Nameless Admin banner">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="{escape(name, quote=True)}">
<meta name="twitter:description" content="{escape(desc, quote=True)}">
<meta name="twitter:image" content="{image}">
<meta name="twitter:image:alt" content="Nameless Admin banner">
<link rel="icon" href="NAimages/NAnew.png">
<link rel="stylesheet" href="_readme/style.css">
<script src="_readme/site.js" defer></script>
</head>
<body>
<header><div class="bar"><a class="brand" href="./"><img src="NAimages/NAnew.png" alt="">Nameless Admin</a>
<nav aria-label="Site navigation"><a href="./">README</a><a href="https://ltseverydayyou.gitlab.io/NA-docs/">Docs</a><a href="commits.json">Commits</a><a href="LICENSE.html">License</a></nav>
<button type="button" id="theme">Theme</button></div></header>
<main>{content}</main>
<footer><span>Nameless Admin · Public release documentation</span><a href="{escape(raw, quote=True)}">View raw file</a></footer>
</body></html>'''

def render_docs(tree, out):
    assets = out / "_readme"
    assets.mkdir(parents=True, exist_ok=True)
    banner = (tree / "Github_Images/banner.png").read_bytes()
    if not banner.startswith(b"\xff\xd8"):
        raise ValueError("Expected JPEG banner")
    (assets / "banner.jpg").write_bytes(banner)
    light = HtmlFormatter(style="friendly").get_style_defs(".highlight")
    dark_explicit = HtmlFormatter(style="native").get_style_defs(":root[data-theme=dark] .highlight")
    (assets / "style.css").write_text(CSS + "\n" + light + "\n@media(prefers-color-scheme:dark){\n" + HtmlFormatter(style="native").get_style_defs(":root:not([data-theme=light]) .highlight") + "\n}\n" + dark_explicit + "\n.highlight{background:transparent!important}\n", encoding="utf-8")
    (assets / "site.js").write_text(JS, encoding="utf-8")
    md = MarkdownIt("gfm-like", {"html": True})
    md.renderer.rules["fence"] = fence
    body = md.render((tree / "README.md").read_text(encoding="utf-8-sig"))
    for name in ("LICENSE", "LICENSE-MIT"):
        body = body.replace(f'href="{name}"', f'href="{name}.html"').replace(f'href="https://ltseverydayyou.gitlab.io/Nameless-Admin/{name}"', f'href="{name}.html"')
    rendered = page("README", body, "README.md")
    for name in ("index.html", "README.html"):
        (out / name).write_text(rendered, encoding="utf-8")
    for name, title in (("LICENSE", "Proprietary license"), ("LICENSE-MIT", "Historical MIT license")):
        text = (tree / name).read_text(encoding="utf-8-sig")
        note = '<p>Continuing license terms for material covered by earlier MIT grants, including redistribution with the required notices. New proprietary additions are governed by the <a href="LICENSE.html">current license</a>.</p>' if name == "LICENSE-MIT" else ""
        content = f'<h1>{escape(title)}</h1>{note}<pre class="license">{escape(text)}</pre>'
        (out / f"{name}.html").write_text(page(title, content, name), encoding="utf-8")
