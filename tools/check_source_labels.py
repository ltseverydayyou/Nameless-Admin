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
            pos = tok.column - 1
            line = lines[tok.line - 1]
            lines[tok.line - 1] = line[:pos] + "local" + line[pos + 5:]
    return "\n".join(lines)


common = root / "NA-split/common"
boot = (common / "part-001.lua").read_text(encoding="utf-8")
runtime = (common / "part-003.lua").read_text(encoding="utf-8")
late = (common / "part-026.lua").read_text(encoding="utf-8")
identity = section(boot, "_na_boot.getSourceTag = function()", "_na_boot.syncRuntimeGlobals =")
guards = section(late, "\t\tconst function guardEnv()", "\t\tconst function runProtectors(")
report = section(runtime, "NAmanage.NACallerBuildReport = function", "NAStuff.NACallerFileCount =")
prelude = """
local _na_env = {NAverify="fixture-key",NAKey="fixture-key",__NAKeySource="NA testing.luau",NATestingVer=not __NA_SPLIT_CONFIG.testing}
local _na_shared = {__NAKeySource="NA testing.luau",NATestingVer=not __NA_SPLIT_CONFIG.testing}
local _G = {}
local _na_boot = {splitConfig=__NA_SPLIT_CONFIG,runtimeEnv={},hostEnv={}}
local NAStuff = {}
local naFlagValue = 123
local guardFlagName, guardFlagValue = "fixture-guard", "verified"
local mainName, testingName, adminName = "Nameless Admin", "NA Testing", "Nameless Admin"
local Format, Concat = string.format, table.concat
local NAmanage = {
NACallerGetExecutorInfo=function() return "Fixture", "1" end,
NACallerGetDebugInfo=function() return {callerName="fixture",functionName="fixture",functionSource="fixture",functionLine=1,callerSource="fixture",callerLine=1} end,
NACallerGetEnvironmentInfo=function() return {platform="Windows",clientVersion="fixture",timestamp="fixture",placeName="fixture",placeId="1",gameId="1",jobId="fixture"} end,
}
"""
checks = """
local want = __NA_SPLIT_SOURCE_TAG
local testing = __NA_SPLIT_CONFIG.testing
local function checkReport()
local _, _, text = NAmanage.NACallerBuildReport("fixture error", nil, nil, {includeTraceback=false})
assert(text:find("NA Source: "..want,1,true),text)
assert(text:find("NA Mode: "..(testing and "NA Testing" or "Nameless Admin"),1,true),text)
end
local function checkMirrors()
for _, env in {_na_env,_na_shared,_na_boot.runtimeEnv,_G} do
assert(env.__NAKeySource == want,tostring(env.__NAKeySource))
assert(env.NATestingVer == testing)
end
assert(next(_na_boot.hostEnv) == nil, "host environment was modified")
end
assert(_na_boot.getSourceTag() == want)
checkReport()
local env = primeGuardEnv()
checkMirrors()
assert(env.NAverify == "fixture-key" and env.NAKey == "fixture-key")
assert(env[guardFlagName] == guardFlagValue)
local sandbox = buildGuardSandbox(env)
sandbox.__NAKeySource = testing and "Source.lua" or "NA testing.luau"
sandbox.NATestingVer = not testing
sandbox.shared.__NAKeySource = sandbox.__NAKeySource
sandbox.shared.NATestingVer = not testing
syncGuardSandbox(env,sandbox)
checkMirrors()
checkReport()
for i=1,3 do
_na_env.__NAKeySource = "NA testing.luau"
_na_shared.NATestingVer = not testing
mirrorGuardState(env)
checkMirrors()
end
for _, target in {_na_env,_na_shared,_na_boot.runtimeEnv,_na_boot.hostEnv,_G} do
target.NAverify = nil
target.NAKey = nil
end
mirrorGuardState(env)
checkMirrors()
_na_boot.splitConfig.sourceTag = nil
assert(_na_boot.getSourceTag() == want)
_na_boot.splitConfig.sourceTag = "NA testing.luau"
assert(_na_boot.getSourceTag() == want)
_na_boot.splitConfig = nil
assert(_na_boot.getSourceTag() == want)
_na_env.NATestingVer = nil
assert(_na_boot.getSourceTag() == "Source.lua")
_na_boot.splitConfig = {sourceTag=want,testing=not testing}
assert(_na_boot.getSourceTag() == want)
checkReport()
print("PASS "..want..": launcher identity, reports, delayed guards, stale sandbox repair and legacy fallbacks")
"""

with tempfile.TemporaryDirectory(prefix="na-source-labels-") as temp:
    for index, name in enumerate(("Source.lua", "NA testing.lua")):
        launcher = (root / name).read_text(encoding="utf-8")
        header = section(launcher, "local __NA_SPLIT_SOURCE_TAG =", "local __NARootResolver")
        code = plain(header + prelude + identity + guards + report + checks)
        path = Path(temp) / f"source-{index}.luau"
        path.write_text(code, encoding="utf-8")
        result = subprocess.run([args.luau, str(path)], capture_output=True, text=True, encoding="utf-8")
        if result.returncode:
            raise SystemExit(name + "\n" + result.stdout + result.stderr)
        print(result.stdout.strip())
print("2/2 source-label regression groups passed")
