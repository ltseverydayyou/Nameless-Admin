<div align="center">

# Nameless Admin

**Official continuation of Nameless Admin.**

A Roblox admin script with commands, plugins, UI tools, settings, and fixes kept in one place.

<p>
  <a href="https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE"><img src="https://img.shields.io/badge/License-Proprietary-blue?style=flat-square" alt="License"></a>
  <a href="https://discord.gg/zzjYhtMGFD"><img src="https://img.shields.io/badge/Discord-Join-5865F2?style=flat-square&logo=discord&logoColor=white" alt="Discord"></a>
  <a href="https://ko-fi.com/ltseverydayyou"><img src="https://img.shields.io/badge/Ko--fi-Support-FF5E5B?style=flat-square&logo=kofi&logoColor=white" alt="Ko-fi"></a>
  <img src="https://img.shields.io/badge/Luau-Nameless%20Admin-00A2FF?style=flat-square&logo=lua&logoColor=white" alt="Luau">
</p>

<img src="Github_Images/banner.png" alt="Nameless Admin Banner" width="820">

</div>

---

## Load

The entrypoints below are intentionally small bootstraps. They load the
ordered runtime chunks from `NA-split/common/`, so executors do not have to
compile the former 5 MB monolith as one unit.

The bootstrap checks the remote chunk manifest and refreshes stale local
chunks automatically when a new version is published. Runtime chunks and the
loader itself are cached under `NA-split/`, so the last complete copy can run
when GitLab Pages is unavailable.

```lua
local url = "https://ltseverydayyou.gitlab.io/Nameless-Admin/Source.lua"
local cache = "NA-split/Source.lua"
local ok, source = pcall(game.HttpGet, game, url)
local chunk, compileError

if ok and type(source) == "string" and source ~= "" then
    chunk, compileError = loadstring(source)
    if chunk and type(writefile) == "function" then
        if type(makefolder) == "function" then pcall(makefolder, "NA-split") end
        pcall(writefile, cache, source)
    end
end

if not chunk and type(readfile) == "function" then
    local readOk, cached = pcall(readfile, cache)
    if readOk and type(cached) == "string" and cached ~= "" then
        chunk, compileError = loadstring(cached)
    end
end

assert(chunk, compileError or "Nameless Admin loader unavailable and no local cache exists")
chunk()
```

<details>
<summary><b>Testing build</b></summary>

Use the same resilient launcher with the testing entrypoint/cache:

```lua
local url = "https://ltseverydayyou.gitlab.io/Nameless-Admin/NA%20testing.lua"
local cache = "NA-split/NA testing.lua"
local ok, source = pcall(game.HttpGet, game, url)
local chunk, compileError

if ok and type(source) == "string" and source ~= "" then
    chunk, compileError = loadstring(source)
    if chunk and type(writefile) == "function" then
        if type(makefolder) == "function" then pcall(makefolder, "NA-split") end
        pcall(writefile, cache, source)
    end
end

if not chunk and type(readfile) == "function" then
    local readOk, cached = pcall(readfile, cache)
    if readOk and type(cached) == "string" and cached ~= "" then
        chunk, compileError = loadstring(cached)
    end
end

assert(chunk, compileError or "Nameless Admin testing loader unavailable and no local cache exists")
chunk()
```

</details>

---

## Window Tools

Both loaders automatically create custom scrollbars for NA scrolling areas, including UI opened or created later. The shared runtime handles mouse and touch input, UI scale, visibility, and overflow. It reserves content space for both axes, including Executor and Notepad, so the rails stay outside the text viewport.

Open these from the topbar, Settings > General > Window Tools, or the command bar:

| Window | Command | Usage |
|---|---|---|
| Action Recorder | `actionrecorder` | Record actions or inputs, edit steps, save per-place recordings, and replay with pause, repeats, and a floating stop button. |
| Interaction Browser | `interactionbrowser` | Find loaded prompts, click detectors, touch parts, and game buttons. Activate, highlight, repeat, copy paths, or add them to a recording. |
| Game Profiles | `gameprofiles` | Save settings, command keybinds, mobile buttons, installed plugin states, and optional startup commands. Assign profiles to a game, place, or all games. |
| Asset Browser | `assetbrowser` | Browse and preview loaded sounds, animations, images, meshes, and videos. Look up Roblox asset IDs or URLs, save favorites, and export results. |

`recordactions` starts capture, `playrecord <name|id> [repeats]` plays a saved recording, and `stopactions` stops capture, playback, and interaction repeats. Use quotes around names containing spaces. `applyprofile <name|id>` applies a saved profile. `morse <text>` sends Morse code through Roblox chat.

Recordings and profiles support JSON import/export. Recordings can also be exported as .na plugins. Profile automatic use and startup commands are opt-in. Preview changes before applying a profile; settings without a mounted control use their saved values on the next load. Credentials and webhook values are excluded from profiles.

Data is saved in `Nameless-Admin/WindowTools.json` with a backup. Without file support, data stays in the current session. Input playback depends on the executor; unsupported steps stop with an explanation. Browsers show client-loaded objects, and asset previews require the asset to be available to the client.

The client regression checks use isolated settings and local fixtures. Build them with:

```text
python tools/build_window_tools_test.py --compiler path/to/luau-compile --output path/to/window-tools-test.luau
```

Run the generated file in a Roblox client to check recording, replay, cancellation, profile restoration, streaming updates, narrow layouts, and cleanup.

---

## Plugins

Put plugins here:

| Folder | Type |
|---|---|
| `Nameless-Admin/Plugins` | `.na` plugins |
| `Nameless-Admin/PluginsIY` | `.iy` plugins |

`.na` plugins use the newer `Plugin.new(...)` API.

<details open>
<summary><b>Small .na example</b></summary>

```lua
local plugin = Plugin.new("Hello")

plugin:cmd("hello", "hi")
    :args("<name>")
    :info("Say hi")
    :requiresArgs()
    :run(function(ctx, name)
        ctx:notify("Hello " .. tostring(name), 3)
    end)

plugin:cmd("fastfly")
    :info("Starts fly at speed 50")
    :run(function(ctx)
        ctx:run("fly 50")
    end)
```

</details>

Useful plugin calls:

```lua
ctx:notify("message", 3)
ctx:run("fly 50")
ctx:run("to", "random")
ctx:run({"noclip"})
```

Full docs: **https://ltseverydayyou.gitlab.io/NA-docs/**

---

## Links

- Main file: [`Source.lua`](Source.lua)
- Testing file: [`NA testing.lua`](NA%20testing.lua)
- Commands data: [`commands.json`](commands.json)
- Discord: https://discord.gg/zzjYhtMGFD
- Support Ko-fi: https://ko-fi.com/ltseverydayyou

---

## Maintainers

<table>
<tr>
<td align="center" width="50%">
<a href="https://gitlab.com/ltseverydayyou">
<img src="https://gitlab.com/uploads/-/system/user/avatar/22199783/avatar.png?v=1796230015" width="96"><br>
<b>Vyperia</b><br>
<sub>@ltseverydayyou · active maintainer</sub>
</a>
</td>
<td align="center" width="50%">
<a href="https://github.com/Cosmella-v">
<img src="https://avatars.githubusercontent.com/Cosmella-v" width="96"><br>
<b>Viper</b><br>
<sub>@Cosmella-v · retired maintainer</sub>
</a>
</td>
</tr>
</table>

---

## Original Owner

<table>
<tr>
<td align="center" width="50%">
<a href="https://github.com/FilteringEnabled">
<img src="https://github.com/FilteringEnabled.png?size=96" width="96"><br>
<b>FilteringEnabled</b><br>
<sub>original account</sub>
</a>
</td>
<td align="center" width="50%">
<a href="https://github.com/yeku">
<img src="https://github.com/yeku.png?size=96" width="96"><br>
<b>yeku</b><br>
<sub>same owner / later account</sub>
</a>
</td>
</tr>
</table>

---

## License

Nameless Admin's current distribution is proprietary as of December 2, 2026 ([transition commit](https://gitlab.com/ltseverydayyou/Nameless-Admin/-/commit/7e74de42e0ac3345c7e8e13eaf4e4f57bc975519)). New original material is governed by the [proprietary license](LICENSE).

The [original MIT license](LICENSE-MIT) continues to cover material previously released under MIT. The [last pre-transition revision](https://gitlab.com/ltseverydayyou/Nameless-Admin/-/tree/b29a3943b61cef8f81bad2e0b3bf2a83c17fd522) provides a reference for that history. MIT-covered material may still be used, modified and redistributed subject to the MIT notice requirements. That does not grant permission to redistribute later proprietary additions. Third-party rights and applicable law remain unchanged. The revision is a reference point, not a component-by-component licensing inventory.
