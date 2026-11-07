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

with tempfile.TemporaryDirectory(prefix="na-startup-") as temp:
    for index, (name, text) in enumerate(tests):
        path = Path(temp) / f"case-{index}.luau"
        path.write_text(plain(text), encoding="utf-8")
        result = subprocess.run([args.luau, str(path)], capture_output=True, text=True, encoding="utf-8")
        if result.returncode:
            raise SystemExit(name + "\n" + result.stdout + result.stderr)
        print(result.stdout.strip())
print(f"{len(tests)}/{len(tests)} startup regression groups passed")
