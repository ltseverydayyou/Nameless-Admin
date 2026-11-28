import argparse
import subprocess
import tempfile
from pathlib import Path

from build_split_na import tokenize

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--luau", required=True)
args = parser.parse_args()


def section(text, first, last):
    start = text.index(first)
    return text[start:text.index(last, start)]


def plain(text):
    lines = text.splitlines()
    for tok in reversed(tokenize(lines)):
        if tok.value == "const":
            line = lines[tok.line - 1]
            pos = tok.column - 1
            lines[tok.line - 1] = line[:pos] + "local" + line[pos + 5:]
    return "\n".join(lines)


part = (root / "NA-split/common/part-004.lua").read_text(encoding="utf-8")
src = (root / "Source.lua").read_text(encoding="utf-8")
settings = (root / "NA-split/common/part-027.lua").read_text(encoding="utf-8")
check = section(part, "NAAssetsLoading.runLoadingCheck = function", "NAAssetsLoading.cachePrefetchedRemote =")
fetch = section(part, "NAmanage.uiSrcGet =", "NAmanage.prepareUiSource =")
ui = section(part, 'NAAssetsLoading.runLoadingCheck("Loading UI",', 'if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("uiloader")')
color = section(settings, 'NAgui.addColorPicker("Staffwatch Marker Color",', 'NAgui.addSection("Command & AutoFire Options")')
refresh = section(src, "local __NA_MODULE_ACTIVE = false", "local function __NA_SPLIT_RUN()")

prefs = (root / "NA-split/common/part-005.lua").read_text(encoding="utf-8")
inputs = (root / "NA-split/common/part-022.lua").read_text(encoding="utf-8")
seed = section((root / "NA-split/common/part-001.lua").read_text(encoding="utf-8"), "\tCmdInputSafeMode =", "\tHideCmdAutofill =")
coerce = section(part, "NAmanage.NASettingsSchemaState.coerceBoolean =", "NAmanage.NASettingsSchemaState.clampChannel =")
schema = section(part, "\t\tcmdInputSafeMode = {", "\t\thideCmdAutofill = {")
safeInit = section(prefs, "NAStuff.CmdBar2AutoRun =", "NAStuff.HideCmdAutofill =")
safeFocus = section(inputs, "NAmanage.CmdInputUseSoftFocus =", "NAmanage.CmdInputGetCursor =")
paste = section(inputs, "NAmanage.CmdInputNotifyMissingClipboardGet =", "NAmanage.CmdInputRefreshPredictionNow =")
mode = section(inputs, "NAmanage.SetCmdInputSafeMode =", "NAmanage.CmdInputSetCursor =")

tests = [
    (
        "skip preserves required preparation",
        """
local NAAssetsLoading = {getSkip = function() return true end, normalizeStatusError = tostring}
local NAmanage = {}
local NAStuff = {StartupPerformance = {}, _prefetchedRemotes = {ui = "return 1"}}
local opt = {NAUILOADER = "ui"}
local Format = string.format
local waits = 0
local function Wait() waits += 1 end
local calls = 0
""" + check + """
assert(NAAssetsLoading.runLoadingCheck("optional", function() calls += 1 return true, "ok" end) == nil)
assert(calls == 0)
assert(NAAssetsLoading.runLoadingCheck("required", function() calls += 1 return true, "ok" end, nil, {required=true}) == "ok")
assert(calls == 1)
calls = 0
NAAssetsLoading.runLoadingCheck("failure", function() calls += 1 return false, nil, "failed" end, nil, {required=true,maxAttempts=2})
assert(calls == 2 and waits == 1)
local downloads, compiles = 0, 0
NAmanage.getPrefetchedRemote = function(url) return NAStuff._prefetchedRemotes[url] end
NAAssetsLoading.moduleModes = {ui = "network"}
NAAssetsLoading.uiModuleKey = function() return "NAUI" end
NAAssetsLoading.fetchCachedScript = function()
downloads += 1
return true, "return 2"
end
NAmanage.uiFnGet = function()
compiles += 1
return function() end
end
""" + fetch + ui + """
assert(NAStuff.uiSrc == "return 1")
assert(compiles == 1 and downloads == 0)
NAStuff._prefetchedRemotes = {}
assert(NAmanage.uiSrcGet(false) == "return 1")
assert(downloads == 0)
NAmanage.uiSrcGet(true)
assert(downloads == 1)
print("PASS required preparation, optional skip, bounded retries, UI reuse and forced refresh")
""",
    ),
    (
        "staffwatch initialization avoids role scans",
        """
local col = {R=0.2,G=0.4,B=0.8}
local typeof = function(v) return v == col and "Color3" or type(v) end
local scans, saves = 0, 0
local onChange
local NAStuff = {StaffwatchMarkerColor = col}
local NAmanage = {
StaffwatchGetMarkerColor = function() return col end,
StaffwatchRefreshMarkers = function() scans += 1 end,
NASettingsSet = function() saves += 1 end,
}
local NAgui = {addColorPicker = function(label, value, callback, opts)
assert(label == "Staffwatch Marker Color" and value == col)
onChange = callback
if not opts or opts.fireOnInit ~= false then callback(value) end
end}
""" + color + """
assert(scans == 0 and saves == 0)
onChange(col)
assert(scans == 1 and saves == 1)
print("PASS Staffwatch startup and user color changes")
""",
    ),
    (
        "module updates wait for settings and honor unload",
        """
local __NA_SPLIT_FAST = false
local __NA_SPLIT_REMOTE_META = {}
local own = true
local scheduled, delay
local reads, writes = 0, 0
local __NA_SPLIT_ENV = {
Wait = function() end,
NAmanage = {RunAfterSettingsBuild = function(d, cb) delay, scheduled = d, cb end},
}
local function __NA_SPLIT_OWNS() return own end
local function __NA_SPLIT_SAVE_MODULE() writes += 1 end
local __NA_MODULE_REFRESH = {ui={url="ui",fetch=function() reads += 1 return "return 1" end}}
""" + refresh + """
__NA_SPLIT_REFRESH_MODULES()
assert(type(scheduled) == "function" and delay == 0.2)
assert(reads == 0 and writes == 0)
scheduled()
assert(reads == 1 and writes == 1 and next(__NA_MODULE_REFRESH) == nil)
local runs = 0
scheduled = nil
__NA_SPLIT_QUEUE_REFRESH("late", "late", function()
runs += 1
if runs == 1 then
__NA_SPLIT_QUEUE_REFRESH("late", "late", function() runs += 1 return "return 3" end)
end
return "return 2"
end)
assert(type(scheduled) == "function" and runs == 0)
scheduled()
assert(runs == 2 and writes == 3 and next(__NA_MODULE_REFRESH) == nil)
__NA_MODULE_REFRESH = {ui={url="ui",fetch=function() reads += 1 own = false return "return 1" end}}
__NA_SPLIT_REFRESH_MODULES()
scheduled()
assert(reads == 2 and writes == 3)
own = false
__NA_MODULE_REFRESH = {ui={url="ui",fetch=function() reads += 1 end}}
__NA_SPLIT_REFRESH_MODULES()
scheduled()
assert(reads == 2 and next(__NA_MODULE_REFRESH) == nil)
scheduled = nil
__NA_SPLIT_REMOTE_META = nil
__NA_SPLIT_REFRESH_MODULES()
assert(scheduled == nil)
print("PASS desktop cache updates, delayed and late refresh, requeued updates, unload ownership and offline mode")
""",
    ),
]


tests.extend([
    (
        "safe input defaults and saved choices",
        """
local NAStuff = {}
local NAmanage = {NASettingsSchemaState={}}
local saved
NAmanage.NASettingsGet = function(key) if key == "cmdInputSafeMode" then return saved end end
local seed = {
""" + seed + """
}
assert(seed.CmdInputSafeMode == false)
""" + coerce + """
local schema = {
""" + schema + """
}
assert(schema.cmdInputSafeMode.default == false)
assert(schema.cmdInputSafeMode.coerce(nil) == false)
assert(schema.cmdInputSafeMode.coerce({}) == false)
assert(schema.cmdInputSafeMode.coerce("false") == false)
assert(schema.cmdInputSafeMode.coerce("true") == true)
for _, mobile in {false,true} do
local IsOnMobile, IsOnPC = mobile, not mobile
saved = nil
""" + safeInit + safeFocus + """
assert(NAStuff.CmdInputSafeMode == false and not NAmanage.CmdInputUseSoftFocus())
assert(NAStuff.MobileCmdSafeInput == false)
saved = true
""" + safeInit + safeFocus + """
assert(NAStuff.CmdInputSafeMode == true and NAmanage.CmdInputUseSoftFocus())
saved = false
""" + safeInit + """
assert(NAStuff.CmdInputSafeMode == false)
end
print("PASS desktop/mobile defaults, malformed settings and saved opt-in")
""",
    ),
    (
        "safe paste explains missing support without spamming",
        """
local NAStuff = {CmdInputSafeMode=true}
local NAmanage = {}
local now = 100
local os = {clock=function() return now end}
local notices, inserts = {}, {}
local function DoNotif(text, seconds) notices[#notices+1]={text=text,seconds=seconds} end
NAmanage.CmdInputInsertText = function(text) inserts[#inserts+1]=text end
NAmanage.CmdInputGetClipboardGet = function() return nil end
""" + paste + """
assert(NAmanage.CmdInputPasteClipboard() == true)
assert(#notices == 1 and #inserts == 0)
assert(notices[1].text:find("Safe Command Input",1,true))
assert(notices[1].text:find("Settings > General > Commands",1,true))
assert(notices[1].seconds >= 5)
assert(NAStuff.CmdInputSafeMode == true)
NAmanage.CmdInputPasteClipboard()
assert(#notices == 1)
now += 8
NAmanage.CmdInputGetClipboardGet = function() return function() error("unsupported") end end
NAmanage.CmdInputPasteClipboard()
assert(#notices == 2 and #inserts == 0)
NAmanage.CmdInputGetClipboardGet = function() return function() return "one\\r\\ntwo\\nthree" end end
NAmanage.CmdInputPasteClipboard()
assert(#inserts == 1 and inserts[1] == "one two three")
print("PASS missing/throwing clipboard APIs, actionable notice, rate limit and supported paste")
""",
    ),
    (
        "disabling safe input restores native typing",
        """
local NAStuff = {CmdInputSafeMode=true}
local NAUIMANAGER = {cmdInput={TextEditable=false}}
local stopped, hidden, saved = 0, 0, nil
local NAgui = {CmdInputSoftOverlaySet=function() hidden += 1 end,CmdMobileKeyboardHide=function() end}
local NAmanage = {
CmdSoftInputStop=function() stopped += 1 end,
NASettingsSet=function(key,v) assert(key=="cmdInputSafeMode") saved=v end,
}
""" + mode + """
assert(NAmanage.SetCmdInputSafeMode(false,{notify=false}) == false)
assert(saved == false and stopped == 1 and hidden == 1)
assert(NAUIMANAGER.cmdInput.TextEditable == true)
assert(NAStuff.CmdInputSafeMode == false and NAStuff.MobileCmdSafeInput == false)
assert(NAmanage.SetCmdInputSafeMode(true,{notify=false,save=false}) == true)
assert(saved == false and NAStuff.CmdInputSafeMode == true)
assert(NAmanage.SetCmdInputSafeMode(nil,{notify=false,save=false}) == false)
print("PASS opt-in and restoring native text entry")
""",
    ),
])


tests.extend([
    (
        "console extensions remain opt-in",
        """
local NAmanage = {NASettingsSchemaState={}}
""" + coerce + """
local schema = {
""" + section(part, "\t\tforceRconsoleNAConsole = {", "\t\tfriendRequestAutoDismiss = {") + section(part, "\t\tdevConsoleMasterInput = {", "\t\tdevConsoleTimestamps = {") + """
}
for _, key in {"forceRconsoleNAConsole","devConsoleMasterInput"} do
local entry = schema[key]
assert(entry.default == false and entry.coerce(nil) == false)
assert(entry.coerce(true) == true and entry.coerce(false) == false)
end
print("PASS console first-run defaults and explicit saved opt-ins")
""",
    ),
    (
        "normal save paths remain unchanged",
        section((root / "NA-split/common/part-002.lua").read_text(encoding="utf-8"), "NAfiles = {", "NAmanage.isFileAccessErr=") + """
assert(NAfiles.NAFILEPATH == "Nameless-Admin")
for key, path in NAfiles do
assert(path == "Nameless-Admin" or path:sub(1,15) == "Nameless-Admin/",key)
end
print("PASS normal Nameless-Admin save paths")
""",
    ),
])


progress = section(part, "NAmanage.nextLoadingPercent =", "NAmanage.createLoadingUI=")
tests.append((
    "monotonic loading progress",
    "local NAmanage = {}\n" + plain(progress) + """
local p = 0
local expected = {0.96, 0.975, 0.985, 0.99, 0.99, 0.995, 1, 1}
for i, v in {0.96, 0.975, 0.985, 0.99, 0.975, 0.995, 1, 0.98} do
    p = NAmanage.nextLoadingPercent(v, p) or p
    assert(p == expected[i], i)
end
assert(NAmanage.nextLoadingPercent(0/0, 0.5) == nil)
assert(NAmanage.nextLoadingPercent(math.huge, 0.5) == nil)
assert(NAmanage.nextLoadingPercent("bad", 0.5) == nil)
assert(NAmanage.nextLoadingPercent(98, 0.97) == 0.98)
print("PASS monotonic loading progress and invalid update rejection")
""",
))

visible_progress = section(part, "\tlocal lastP = 0", "\n\tflags.autoSkip =")
pulse = section(part, "NAmanage.pulseLoadingUI =", "NAmanage.finishLoadingUI =")
tests.append((
    "visible progress and stale status",
    "local NAmanage = {}\n" + plain(progress) + """
local dead, closing = false, false
local ui = {percentLabel = {Text = "0%"}, toastPercent = {Text = "0%"}, progressFill = {}, toastFill = {}}
local UDim2 = {fromScale = function(x) return x end, new = function(x) return x end}
local calls = 0
local function tween(obj, _, props)
    assert(props.Size >= (obj.Size or 0))
    obj.Size = props.Size
    calls += 1
end
""" + plain(visible_progress) + """
local status
local NAAssetsLoading = {setPercent = setPercent, setStatus = function(s) status = s end}
""" + plain(pulse) + """
NAmanage.pulseLoadingUI("early", 0.975)
NAmanage.pulseLoadingUI("later", 0.985)
NAmanage.pulseLoadingUI("stale", 0.975)
assert(status == "later")
assert(ui.percentLabel.Text == "98%" and ui.toastPercent.Text == "98%")
assert(calls == 4 and ui.progressFill.Size == 0.985 and ui.toastFill.Size == 0.985)
NAmanage.pulseLoadingUI("ready", 1)
assert(status == "ready" and ui.percentLabel.Text == "100%")
assert(calls == 6)
print("PASS visible and minimized bars, stale status and duplicate tween suppression")
""",
))

hash_check = section(src, "local function __NA_SPLIT_PART_FINGERPRINT", "local function __NA_SPLIT_LOCAL_PART")
tests.append((
    "service-free chunk integrity and fallback",
    """
local probe = string.char(0, 1, 127, 128, 255, 13, 10, 90)
local expected = "b524451e4442a2b1e84c59884e22562549c682e6"
local fp = "f2ba8f84ab5c1bce84a7b441cb1959cfc7093b7f"
for _, mode in {"executor", "broken", "no_hash"} do
    local calls = 0
    local game = {GetService = function() error("unexpected service access") end}
    local crypt = mode ~= "no_hash" and {hash = function(data, algorithm)
        calls += 1
        assert(algorithm == "sha1")
        if data == probe then return expected end
        if mode == "broken" then error("unsupported") end
        if data == "blob 3\\0abc" then return fp end
        return string.rep("0", 40)
    end} or nil
    local __NARootHost = {crypt = crypt}
    local function __NA_SPLIT_YIELD() end
""" + hash_check + """
    local meta = {parts = {part = fp}, integrity = {part = {3, 38600999}}}
    assert(__NA_SPLIT_PART_VALID("abc", meta, "part"), mode)
    assert(not __NA_SPLIT_PART_VALID("abd", meta, "part"), mode)
    assert(not __NA_SPLIT_PART_VALID("ab", meta, "part"), mode)
    assert(calls == (mode == "executor" and 3 or mode == "broken" and 2 or 0), mode)
end
print("PASS service-free SHA-1, fallback compatibility and corrupt chunk rejection")
""",
))

tests.append((
    "buffered SHA-1 vectors and Solara fallback",
    """
local __NARootHost = {}
local function __NARootExecutorInfo() return "Solara" end
local function __NA_SPLIT_YIELD() end
""" + hash_check + """
assert(__NA_SPLIT_FAST_HASH ~= nil)
assert(__NA_SPLIT_SHA1(string.rep("x", 0)) == "da39a3ee5e6b4b0d3255bfef95601890afd80709")
assert(__NA_SPLIT_SHA1(string.rep("x", 1)) == "11f6ad8ec52a2984abaafd7c3b516503785c2072")
assert(__NA_SPLIT_SHA1(string.rep("x", 55)) == "cef734ba81a024479e09eb5a75b6ddae62e6abf1")
assert(__NA_SPLIT_SHA1(string.rep("x", 56)) == "901305367c259952f4e7af8323f480d59f81335b")
assert(__NA_SPLIT_SHA1(string.rep("x", 63)) == "0ddc4e0cccd9a12850deb5abb0853a4425559fec")
assert(__NA_SPLIT_SHA1(string.rep("x", 64)) == "bb2fa3ee7afb9f54c6dfb5d021f14b1ffe40c163")
assert(__NA_SPLIT_SHA1(string.rep("x", 65)) == "78c741ddc482e4cdf8c474a0876347a0905b6233")
assert(__NA_SPLIT_SHA1(string.rep("x", 119)) == "4300320394f7ee239bcdce7d3b8bcee173a0cd5c")
assert(__NA_SPLIT_SHA1(string.rep("x", 120)) == "ceb2821639c4b6dcb10bce0e522ca2e608ce056d")
assert(__NA_SPLIT_SHA1(string.rep("x", 128)) == "150fa3fbdc899bd0b8f95a9fb6027f564d953762")
assert(__NA_SPLIT_SHA1(string.rep("x", 4096)) == "0494dc592da04a1753223918ea73bcb86876372c")
assert(__NA_SPLIT_SHA1(string.rep("x", 960000)) == "5921bf8389f0d40dd6a5c5568009bbdae4336085")
local fp = "f2ba8f84ab5c1bce84a7b441cb1959cfc7093b7f"
local meta = {parts = {part = fp}, integrity = {part = {3, 38600999}}}
assert(__NA_SPLIT_PART_VALID("abc", meta, "part"))
assert(not __NA_SPLIT_PART_VALID("abd", meta, "part"))
__NA_SPLIT_FAST_HASH = function() error("buffer failure") end
__NA_SPLIT_HASH = function(data) assert(data == "blob 3\\0abc") return fp end
assert(__NA_SPLIT_PART_VALID("abc", meta, "part"))
assert(__NA_SPLIT_FAST_HASH == nil)
print("PASS buffered SHA-1 boundary vectors, corruption rejection and executor fallback")
""",
))

with tempfile.TemporaryDirectory(prefix="na-startup-") as temp:
    for index, (name, text) in enumerate(tests):
        path = Path(temp) / f"case-{index}.luau"
        path.write_text(plain(text), encoding="utf-8")
        result = subprocess.run([args.luau, str(path)], capture_output=True, text=True, encoding="utf-8")
        if result.returncode:
            raise SystemExit(name + "\n" + result.stdout + result.stderr)
        print(result.stdout.strip())
print(f"{len(tests)}/{len(tests)} startup regression groups passed")
