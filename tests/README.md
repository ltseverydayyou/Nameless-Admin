Run these checks in a disposable Roblox session with Client Executor. The prompt suite creates local fixtures, temporarily adjusts prompt modifiers and the camera, and restores them afterward. Start with prompt modifiers disabled.

Serve this repository on Windows:

```powershell
python -m http.server 8766 --bind 127.0.0.1
```

Load the local production build:

```lua
assert(loadstring(game:HttpGet("http://127.0.0.1:8766/tests/load_local_build.luau")))("Source.lua")
NA_MCP.identify({provider="OpenAI", model="GPT-6", tool="Client Executor", client="ChatGPT Work", sessionId="na-regression"})
```

Use `"NA testing.lua"` to check the testing loader. Unload the current NA runtime before loading another build. The loader temporarily routes this repository's GitLab source requests to localhost, restores the request hooks afterward, and records the actual UI files fetched in `shared.NAFullTest.hits`.

Run suites one at a time:

```lua
assert(loadstring(game:HttpGet("http://127.0.0.1:8766/tests/ui_regression.luau")))()
assert(loadstring(game:HttpGet("http://127.0.0.1:8766/tests/prompt_regression.luau")))()
assert(loadstring(game:HttpGet("http://127.0.0.1:8766/tests/scrollbar_regression.luau")))()
```

The UI suite checks window controls and motion cancellation, scrollbar gutters, repeated tab unmounting, long input, and 60 focus cycles. It temporarily enables animation through the shared preference reader to test motion even when Roblox Reduce Motion is enabled, then restores the original reader.

For mobile layout checks, resize the actual Roblox client with its current HWND and run the UI suite with `"mobile"`:

```powershell
python tools/set_test_viewport.py --hwnd <Roblox HWND> --width 320 --height 568
```

```lua
assert(loadstring(game:HttpGet("http://127.0.0.1:8766/tests/ui_regression.luau")))("mobile")
```

Mobile tests simulate the mobile layout and touch signals on Windows. They do not replace a physical Android or iOS device test. Restore the Roblox window afterward.

Compile every runtime chunk, loader, UI variant, and regression script with upstream Luau:

```powershell
python tools/check_ui_prompt_changes.py --compiler <path-to-luau-compile.exe>
python tools/build_split_na.py --check-metadata
git -c core.whitespace=cr-at-eol diff --check
```

The compile check converts the project's `const` declarations through its tokenizer in temporary files. Production files remain unchanged.
