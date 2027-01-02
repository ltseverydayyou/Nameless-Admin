"""Build a self-contained client check. All parts stay in detached folders."""
import argparse
import tempfile
from pathlib import Path

from check_reported_errors_live import ROOT, section


def extract(number, start, end):
    return section(ROOT / f"NA-split/common/part-{number:03d}.lua", start, end)


def build():
    fps = extract(11, "do\n\tlocal active, restoring = false, false", "NAStuff.annoyLoop = false")
    fps = fps.replace('world:GetPropertyChangedSignal("CurrentCamera")', 'world:GetPropertyChangedSignal("Name")')
    fps = fps.replace("world.CurrentCamera", "nil")
    users = extract(29, "local function receiveUsers(", "NAChat.service.OnUserListUpdate.Event:Connect")
    translation = extract(25, "function translator:ensureTranslation(", "function translator:registerMessage(")
    guards = []
    for part, name, end in [(13, "functionspy", "const toLog="), (16, "hydroxide", "Spawn(function()")]:
        cb = extract(part, f'name = "{name}"', end).split("callback = function()", 1)[1]
        guards.append("do\nlocal function unavailable()" + cb + '\nerror("guard fell through")\nend\nunavailable()\nend')
    return (TEST.replace("-- FPS", fps).replace("-- USER_LIST", users)
            .replace("-- TRANSLATE", translation).replace("-- GUARDS", "\n".join(guards)))


TEST = r'''
local results = {}
do
    local hookfunction, hookmetamethod
    local count = 0
    local function DoNotif() count += 1 end
    -- GUARDS
    assert(count == 2, "missing capability notices")
    results.unavailable = count
end
do
    local NAChat = {service = {OnUserListUpdateAdmin = true}, users = {}, indexPeople = function() end}
    local NAmanage = {StreamerTrackIdentity = function() end}
    local function makeUserSignature(list) return #list end
    local function buildServerSet() return {}, false end
    local function updateServerJoinState() end
    local function isChatUiSuppressed() return true end
    local rendered
    local function refreshStatus() rendered = #NAChat.users end
    -- USER_LIST
    for _, admin in {false, true} do
        NAChat.serverIsAdmin = admin
        local good = {{username = "Fixture"}}
        receiveUsers(good, admin)
        assert(rendered == 1 and NAChat.users == good)
        NAChat.usersFetchInFlight = true
        receiveUsers(Vector3.new(2, 1, 0), admin)
        receiveUsers(nil, admin)
        receiveUsers({}, not admin)
        assert(NAChat.users == good and not NAChat.usersFetchInFlight)
        receiveUsers({}, admin)
        assert(rendered == 0)
    end
    results.users = true
end
do
    local sync, paints = false, 0
    local task = {synchronize = function() sync = true end}
    local function Wait() assert(sync) end
    local function Spawn(f) f() end
    local function translatePayload() sync = false return "hello", "es" end
    local function escapeForRichText(s) return s end
    local Lower = string.lower
    local NAmanage = {iso2 = function(s) return s end}
    local translator = {chatTarget = "en", messages = {}, applyDisplay = function() paints += 1 end}
    -- TRANSLATE
    local info = {message = "hola"}
    translator.messages.test = info
    translator:ensureTranslation("test", info)
    assert(not info.translating and info.translationLine == "[EN] hello" and paints == 1)
    info.translationLine = nil
    Wait = function() info.revision += 1 end
    translator:ensureTranslation("test", info)
    assert(info.translationLine == nil and paints == 1)
    results.translation = true
end

local world, lights, playerSignal = Instance.new("Folder"), Instance.new("Folder"), Instance.new("BindableEvent")
local Services = {Workspace = world, Lighting = lights, Players = {
    PlayerAdded = playerSignal.Event, PlayerRemoving = playerSignal.Event, GetPlayers = function() return {} end,
}}
local rendering = {MeshPartDetailLevel = Enum.MeshPartDetailLevel.DistanceBased}
local function settings() return {Rendering = rendering} end
local LocalPlayer = {Character = Instance.new("Model", world)}
local NAStuff, _na_env = {FPSBoostOptions = {lowQuality = false, keepEffectsOff = true}}, {}
local toggle, failure, jobs = nil, nil, 0
local cmd = {register = function(def) toggle = def.callback end}
local function DebugNotif() end
local Wait = task.wait
local function Defer(f, ...)
    jobs += 1
    task.defer(function(...)
        local ok, err = pcall(f, ...)
        if not ok then failure = err end
        jobs -= 1
    end, ...)
end
local function finish()
    local deadline = os.clock() + 10
    repeat task.wait() until jobs == 0 or os.clock() >= deadline
    assert(not failure, tostring(failure))
    assert(jobs == 0, "worker did not finish")
end
-- FPS

local function run()
    local function fill(n)
        local folder = Instance.new("Folder", world)
        for i = 1, n do
            local item = Instance.new("Part")
            item.Material, item.Reflectance, item.CastShadow = Enum.Material.Metal, 0.25, true
            item.Parent = folder
            if i % 500 == 0 then task.wait() end
        end
        return folder
    end
    local function check(folder, on)
        local list = folder:GetChildren()
        for _, item in list do
            assert(item.Material == (on and Enum.Material.Plastic or Enum.Material.Metal))
            assert(item.CastShadow ~= on and item.Reflectance == (on and 0 or 0.25))
        end
        return #list
    end
    local batch = fill(10000)
    local streamed = fill(3000)
    streamed.Parent = nil
    local effect = Instance.new("BloomEffect", lights)
    local own = Instance.new("Part", LocalPlayer.Character)
    own.CastShadow = true
    toggle()
    toggle()
    finish()
    assert(check(batch, false) == 10000 and effect.Enabled)
    local t = os.clock()
    toggle()
    assert(not effect.Enabled, "lighting was delayed")
    finish()
    results.applyMs = math.round((os.clock() - t) * 1000)
    assert(check(batch, true) == 10000 and own.CastShadow)
    effect.Enabled = true
    t = os.clock()
    streamed.Parent = world
    finish()
    results.streamMs = math.round((os.clock() - t) * 1000)
    assert(check(streamed, true) == 3000 and not effect.Enabled)
    t = os.clock()
    toggle()
    results.restoreMs = math.round((os.clock() - t) * 1000)
    results.restored = check(batch, false) + check(streamed, false)
    assert(effect.Enabled and rendering.MeshPartDetailLevel == Enum.MeshPartDetailLevel.DistanceBased)
    NAStuff.FPSBoostOptions.liveUpdates = false
    toggle()
    finish()
    local untouched = fill(10)
    finish()
    assert(check(untouched, false) == 10)
    _na_env.NA_FPS_UNHOOK()
    assert(check(batch, false) == 10000)
    return results
end
local ok, result = xpcall(run, debug.traceback)
if _na_env.NA_FPS_ACTIVE then _na_env.NA_FPS_UNHOOK() end
world:Destroy()
lights:Destroy()
playerSignal:Destroy()
assert(ok, result)
return result
'''


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=Path(tempfile.gettempdir()) / "na-fps-live.luau")
    output = parser.parse_args().output
    output.write_text(build(), encoding="utf-8")
    print(output)
