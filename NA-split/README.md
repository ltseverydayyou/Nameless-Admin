# Chunked Nameless Admin runtime

`Source.lua` and `NA testing.lua` are small bootstraps. They load the ordered
files in `common/`, compile each file independently, and execute them in the
same private environment.

On each run the bootstrap checks the small remote `manifest.lua`. Matching
chunk fingerprints reuse the local copy; only changed or missing chunks are
downloaded. Downloaded chunks are cached separately in `common/.parts/`, using
their fingerprint as the filename. The local manifest is updated after all
chunks execute successfully and their cache writes succeed. A failed update
therefore keeps the previous cached build usable.

The manifest contains data only. After a successful load, the bootstrap caches
a compile-checked copy of the selected loader and its version marker.

The bootstrap checks these local chunk paths first:

- `NA-split-gitlab/common/`
- `Nameless-Admin/NA-split-gitlab/common/`
- `Nameless Admin/NA-split-gitlab/common/`

The matching loader is cached one directory above `common/`, for example
`NA-split-gitlab/Source.lua` or `NA-split-gitlab/NA testing.lua`. The loader cache has its own
version marker, so it does not need to redownload the loader every run.

The bootstrap also stores notification and UI source files in
`common/.modules/`, alongside ServiceResolver and UIprotector. A successful
notification load and UI build save their source. The unused default UI variant
is downloaded and checked in the background after settings finish building, so
both `NAUI.lua` and `NAUITEST.lua` can be available offline.

Verified cached helper and UI modules start immediately on every executor.
When the manifest is reachable, updates run in the background after settings
finish building and take effect on the next load. Missing modules and explicit
refreshes still download immediately; failed or invalid downloads fall back to
the cache. Each cache record identifies its source URL, and updates preserve a
verified backup before replacing the current file.
A custom UI URL has its own cache. Executors need working filesystem APIs, and
at least one successful online load is needed to create the cached files.

If the files are not present, it downloads them from the repository's raw
GitLab URL. An executor can override the chunk URL with
`getgenv().__NA_SPLIT_BASE_URL` before loading Nameless Admin.


The GitHub repository distribution remains at `NA-split/common/`; only executor
cache paths change. After the new cache has been verified, the loader deletes
legacy `NA-split` cache directories, including the old prefixed variants. Other
Nameless Admin settings remain intact. If filesystem APIs are unavailable,
cleanup is skipped.

To run cleanup manually, execute `NA-split/CleanLegacyCache.luau` from the
GitHub repository in the executor.

The loader yields between chunks when `task.wait` is available. This spreads
compilation and top-level startup work across frames instead of presenting the
executor with one large source/bytecode unit. Settings construction and queued
startup jobs keep their instance budgets after the loading screen closes.
Heavy queued jobs wait for the settings build to finish; startup frame tracking
continues until queued work settles, with a 60-second limit.

Auto Skip skips optional loading work. Required UI preparation runs with either
setting, so its prefetched source is consumed before temporary caches clear.
Building the Staffwatch color picker displays its saved color without running
player role checks. Changing the color still refreshes Staffwatch markers.

To split a future monolithic source file, pass it explicitly:

```text
python tools/build_split_na.py --input path/to/monolith.lua
```

The builder is intended for a monolithic input. Normal changes
should be made in the generated chunks once the split distribution is in use.

After editing existing chunks or launchers, refresh their metadata without
splitting a monolith again:

```text
python tools/build_split_na.py --refresh-metadata
```

Check source compilation with:

```text
python tools/check_ui_prompt_changes.py --compiler /path/to/luau-compile
```

Run startup behavior checks with:

```text
python tools/check_startup_loading.py --luau /path/to/luau
python tools/check_source_labels.py --luau /path/to/luau
```

See [the audit notes](../docs/na-split-performance-audit.md) for coverage and
[client results](../docs/na-split-client-results.md) for pinned captures,
measurement limits, and instructions for the optional client probe.

## Executors with limited APIs

Every executor uses the same `common/` distribution and
`NA-split-gitlab/common/` cache. The loader checks whether `hookfunction` and
`getconnections` are available. When either is missing, it reads the verified
`common/deferred.lua` index and compiles independent functions on first use.
Executors with both APIs keep the regular compilation path and do not load that
index. No executor name or brand determines this behavior.

Functions that capture local variables remain intact. Deferred functions reuse
the verified common source chunks, with at most four retained in memory. All
common chunks are cached by the normal loader, so offline loading is preserved.
Missing optional deferred metadata falls back to regular compilation.

Cached helper and UI modules use the same immediate-start behavior on all
executors; updates are fetched after settings finish. `--refresh-metadata` and
`--check-metadata` also generate or verify the deferred index. They need `luau-ast` on PATH,
`LUAU_AST` set to its executable, or the sibling
`Documents/luau-windows/luau-ast.exe` installation.

## Nameless Admin MCP

The runtime exposes `NA_MCP`. Call `manifest()` to discover its helpers.
`status()` shows whether the bridge is ready and identified. Use `identify()`
with the actual model and tool before running commands or accessing NA data.

```luau
local mcp = NA_MCP
assert(mcp.identify({model = "Model name", tool = "MCP tool", client = "Client app"}).ok)
local health = mcp.command("hp").command
local page = mcp.commands({query = "health", limit = 10})
local windows = mcp.windows()
local chat = mcp.window("chat", "show")
local sequence = mcp.runSequence({{"gethealth"}, {wait = 0.2}, {"gethealth"}}, {
    stopOnError = true,
})
local recent = mcp.activity()
local updates = mcp.activity({after = recent.nextCursor, limit = 20})
```

Use `nextOffset` for the next command page and `nextCursor` for the next
activity poll. The activity history keeps the latest 100 entries independently
of HUD notifications. A sequence accepts command strings, argument arrays and
waits. Its results report each step, including command errors and suggestions.

Command notifications, read notifications, UI instance access, and command
prediction default to on. Saved choices take precedence. Use **Restore MCP
Defaults** in NA Settings or `options({reset = true})` to turn all four on.
