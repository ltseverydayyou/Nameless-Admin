#!/usr/bin/env python3
"""Execute the real welder and carpet code with mocked Roblox services.

Usage: python tests/na_welder_regression.py --luau /path/to/luau --compiler /path/to/luau-compile
Generated Luau stays in a temporary directory outside the repository. These tests
exercise compatibility and cleanup behavior; they do not require Roblox Studio.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
from pathlib import Path


PRELUDE = r'''
NAmanage = {}
NAStuff = {}
originalIO = {}
local commands = {}
cmd = {add = function(names, _description, callback)
    for _, name in names do commands[name] = callback end
end}

local frameMt = {__mul = function(a, b)
    return setmetatable({X=a.X+b.X, Y=a.Y+b.Y, Z=a.Z+b.Z,
        RX=a.RX+b.RX, RY=a.RY+b.RY, RZ=a.RZ+b.RZ}, getmetatable(a))
end}
CFrame = {
    new = function(x, y, z)
        return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,RX=0,RY=0,RZ=0}, frameMt)
    end,
    Angles = function(x, y, z)
        return setmetatable({X=0,Y=0,Z=0,RX=x,RY=y,RZ=z}, frameMt)
    end,
}
Vector3 = {zero = {X=0,Y=0,Z=0}}
Enum = {
    HumanoidStateType = {Physics="Physics", GettingUp="GettingUp"},
    HumanoidRigType = {R6="R6", R15="R15"},
}

local function signal()
    local s = {listeners={}}
    function s:Connect(callback)
        local c = {Connected=true, DisconnectCount=0, callback=callback}
        function c:Disconnect()
            if self.Connected then self.DisconnectCount += 1 end
            self.Connected = false
        end
        table.insert(self.listeners, c)
        return c
    end
    function s:Fire()
        for _, c in table.clone(self.listeners) do
            if c.Connected then c.callback() end
        end
    end
    function s:ActiveCount()
        local count=0
        for _, c in self.listeners do if c.Connected then count += 1 end end
        return count
    end
    return s
end

local function part(name, x, y, z, canCollide, massless, depth)
    local p = {Name=name, Parent={}, Position={X=x,Y=y,Z=z},
        CFrame=CFrame.new(x,y,z), Size={X=2,Y=2,Z=depth or 2},
        CanCollide=canCollide, Massless=massless,
        AssemblyLinearVelocity={X=9,Y=9,Z=9}, AssemblyAngularVelocity={X=8,Y=8,Z=8}}
    function p:IsA(class) return class == "BasePart" end
    return p
end

local function character(x, y, z)
    local c = {Parent={}, parts={}}
    c.root = part("HumanoidRootPart", x,y,z,true,false)
    c.torso = part("Torso", x,y,z,false,true,4)
    c.leftFoot = part("LeftFoot", x,y-4,z,true,false)
    c.rightFoot = part("RightFoot", x,y-4,z,false,false)
    c.parts = {c.root,c.torso,c.leftFoot,c.rightFoot}
    c.hum = {Parent=c, Sit=false, PlatformStand=false, AutoRotate=true,
        RigType=Enum.HumanoidRigType.R15, HipHeight=2}
    function c.hum:ChangeState(state) self.LastState=state end
    function c:GetDescendants() return self.parts end
    function c:FindFirstChild(name)
        for _, p in self.parts do if p.Name == name then return p end end
    end
    function c:FindFirstChildWhichIsA(_class, _recursive) return nil end
    return c
end

local currentCharacter, targetPlayer, writes, refs, hidden, getterCalls, fixture
local connections = {}
local function setter(root, property, value)
    table.insert(writes,{root=root,property=property,value=value})
    hidden[root] = hidden[root] or {}
    hidden[root][property] = value
end
local function getter(root, property)
    table.insert(getterCalls,{root=root,property=property})
    return (hidden[root] or {})[property]
end
local function makeReference(target)
    table.insert(refs,target)
    return {Target=target}
end
local function eq(actual, expected, message)
    assert(actual == expected, (message or "values differ") .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
end
local function near(actual, expected, message)
    assert(math.abs(actual-expected)<0.00001, (message or "numbers differ") .. ": expected " .. expected .. ", got " .. actual)
end
local function reset()
    NAStuff = {}
    writes, refs, getterCalls, hidden = {}, {}, {}, {}
    connections = {}
    carpetLoop, carpetDied = nil, nil
    carpetCollisionState, carpetHumanoidState = {}, nil
    carpetReplicationRoot, carpetReplicationState = nil, nil
    Services = {RunService={Heartbeat=signal(),PreSimulation=signal()}}
    currentCharacter = character(0,0,0)
    LocalPlayer = {Character=currentCharacter}
    targetPlayer = {Character=character(10,10,30)}
    fixture = {character=currentCharacter, root=currentCharacter.root,
        target=targetPlayer.Character.root, originalPart={}, originalRef={}}
    hidden[fixture.root] = {PhysicsRepRootPart=fixture.originalPart,PhysicsRepRootRef=fixture.originalRef}
    opt = {hiddenprop=setter}
    sethiddenproperty, set_hidden_property, set_hidden_prop = nil,nil,nil
    gethiddenproperty, get_hidden_property, gethiddenprop, get_hidden_prop = getter,nil,nil,nil
    InstanceHandle = {new=makeReference}
    return fixture
end
getChar = function() return currentCharacter end
getPlrChar = function(player) return player.Character end
getRoot = function(c) return c and c.root end
getHum = function(c) return c and c.hum end
getPlr = function(_query) return {targetPlayer} end
DoNotif = function(_message, _seconds) end
NACaller = function(callback) return callback() end
NAmanage.QueryDescendants = function(c, _class) return c.parts end
NAmanage.PlayerArgChar = function(player) return player.Character end
NAmanage.NewPersistentPlayerRef = function(player) return player end
NAmanage.ResolvePersistentPlayer = function(player) return player end
NAmanage.ConnectHumanoidDeath = function(hum, callback)
    hum.Died = signal()
    return hum.Died:Connect(callback)
end
NAmanage.RegisterUnloadCleanup = function(_name, _callback, _priority) end
NAlib = {
    connect=function(name, c) connections[name]=c return c end,
    reconnect=function(name, c)
        if connections[name] then connections[name]:Disconnect() end
        connections[name]=c
        return c
    end,
    disconnect=function(name)
        if connections[name] then connections[name]:Disconnect() connections[name]=nil end
    end,
    isProperty=function(obj, name) return obj[name] ~= nil end,
}
'''


TESTS = r'''
local passed, failed = 0, 0
local function test(name, callback)
    local ok, err = pcall(callback)
    if ok then passed += 1 print("PASS " .. name)
    else failed += 1 print("FAIL " .. name .. ": " .. tostring(err)) end
end
local function weld(f)
    return NAmanage.WeldToPlayerPart(f.target,CFrame.new(0,2,3),LocalPlayer,nil)
end
local function lastWrite(property)
    for i=#writes,1,-1 do if writes[i].property==property then return writes[i] end end
end

test("heartbeat writes both roots and references the target part", function()
    local f=reset()
    local w=weld(f)
    Services.RunService.Heartbeat:Fire()
    eq(#writes,2)
    eq(writes[1].root,f.root) eq(writes[1].property,"PhysicsRepRootPart") eq(writes[1].value,f.target)
    eq(writes[2].property,"PhysicsRepRootRef") eq(writes[2].value.Target,f.target)
    eq(refs[1],f.target)
    near(f.root.CFrame.X,10) near(f.root.CFrame.Y,12) near(f.root.CFrame.Z,33)
    eq(f.root.AssemblyLinearVelocity,Vector3.zero) eq(f.root.AssemblyAngularVelocity,Vector3.zero)
    Services.RunService.Heartbeat:Fire() eq(#writes,4) eq(refs[2],f.target)
    w:Disconnect()
    eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
end)

test("all setter and getter aliases work without opt", function()
    for _, setterAlias in {"sethiddenproperty","set_hidden_property","set_hidden_prop"} do
        for _, getterAlias in {"gethiddenproperty","get_hidden_property","gethiddenprop","get_hidden_prop"} do
            local f=reset()
            opt=nil
            gethiddenproperty=nil
            getfenv()[setterAlias]=setter
            getfenv()[getterAlias]=getter
            local w=weld(f)
            Services.RunService.Heartbeat:Fire()
            eq(hidden[f.root].PhysicsRepRootPart,f.target)
            eq(hidden[f.root].PhysicsRepRootRef.Target,f.target)
            w:Destroy()
            eq(hidden[f.root].PhysicsRepRootPart,f.originalPart)
            eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
        end
    end
end)

test("opt setter takes priority and errors are isolated per property", function()
    for _, unsupported in {"PhysicsRepRootPart","PhysicsRepRootRef"} do
        local f=reset()
        sethiddenproperty=function() error("fallback must not run") end
        opt.hiddenprop=function(root, property, value)
            if property==unsupported then error("unsupported property") end
            setter(root,property,value)
        end
        local w=weld(f)
        Services.RunService.Heartbeat:Fire()
        eq(w.Connected,true)
        if unsupported=="PhysicsRepRootPart" then eq(hidden[f.root].PhysicsRepRootRef.Target,f.target)
        else eq(hidden[f.root].PhysicsRepRootPart,f.target) end
        near(f.root.CFrame.Y,12)
        w:Destroy()
        eq(w.Connected,false)
        if unsupported=="PhysicsRepRootPart" then eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
        else eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) end
    end
end)

test("missing or throwing InstanceHandle preserves legacy following", function()
    for _, unavailable in {"missing","throws"} do
        local f=reset()
        if unavailable=="missing" then InstanceHandle=nil
        else InstanceHandle={new=function() error("constructor unavailable") end} end
        gethiddenproperty=nil
        local w=weld(f)
        Services.RunService.Heartbeat:Fire()
        eq(hidden[f.root].PhysicsRepRootPart,f.target)
        eq(#writes,1) near(f.root.CFrame.Y,12)
        w:Destroy()
        eq(hidden[f.root].PhysicsRepRootPart,f.root)
        eq(#writes,2)
    end
end)

test("no hidden setter leaves following and cleanup functional", function()
    local f=reset() opt=nil
    local w=weld(f)
    Services.RunService.Heartbeat:Fire()
    near(f.root.CFrame.Y,12) eq(#writes,0)
    w:Destroy()
    eq(f.root.CanCollide,true) eq(f.root.Massless,false)
end)

test("successful nil getter values are restored as nil", function()
    local f=reset() hidden[f.root]={}
    local w=weld(f)
    Services.RunService.Heartbeat:Fire()
    w:Destroy()
    eq(lastWrite("PhysicsRepRootPart").value,nil)
    eq(lastWrite("PhysicsRepRootRef").value,nil)
    eq(hidden[f.root].PhysicsRepRootPart,nil) eq(hidden[f.root].PhysicsRepRootRef,nil)
    eq(#refs,1) -- Only the active target reference, never an own-root fallback.
end)

test("unavailable getters independently restore own-root fallbacks", function()
    for _, unavailable in {"all","PhysicsRepRootPart","PhysicsRepRootRef"} do
        local f=reset()
        if unavailable=="all" then gethiddenproperty=nil
        else gethiddenproperty=function(root, property)
            if property==unavailable then error("getter unsupported") end
            return getter(root,property)
        end end
        local w=weld(f)
        Services.RunService.Heartbeat:Fire()
        w:Destroy()
        if unavailable=="all" or unavailable=="PhysicsRepRootPart" then eq(lastWrite("PhysicsRepRootPart").value,f.root)
        else eq(lastWrite("PhysicsRepRootPart").value,f.originalPart) end
        if unavailable=="all" or unavailable=="PhysicsRepRootRef" then
            eq(hidden[f.root].PhysicsRepRootRef.Target,f.root)
        else eq(hidden[f.root].PhysicsRepRootRef,f.originalRef) end
    end
end)

test("two welds restore original part flags only after the last disconnect", function()
    local f=reset()
    local originals={}
    for _, p in f.character.parts do originals[p]={p.CanCollide,p.Massless} end
    local a=weld(f) local b=weld(f)
    Services.RunService.Heartbeat:Fire()
    eq(#getterCalls,2)
    a:Disconnect() a:Destroy() a:Disconnect()
    eq(hidden[f.root].PhysicsRepRootPart,f.target)
    eq(f.root.CanCollide,false) eq(f.root.Massless,true)
    b:Disconnect()
    for p, flags in originals do eq(p.CanCollide,flags[1]) eq(p.Massless,flags[2]) end
    eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
    eq(Services.RunService.Heartbeat:ActiveCount(),0)
    local count=#writes b:Destroy() b:Disconnect() eq(#writes,count)
    eq(NAStuff.weldState[f.root],nil) eq(NAStuff.weldReplicationState[f.root],nil)
end)

test("target or character removal automatically releases a weld once", function()
    for _, remove in {"target","character"} do
        local f=reset() local w=weld(f)
        Services.RunService.Heartbeat:Fire()
        if remove=="target" then f.target.Parent=nil else f.character.Parent=nil end
        Services.RunService.Heartbeat:Fire()
        eq(w.Connected,false)
        eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
        eq(f.root.CanCollide,true) eq(f.root.Massless,false)
        local count=#writes Services.RunService.Heartbeat:Fire() w:Destroy() eq(#writes,count)
    end
end)

test("carpet and helper share a lease in both release orders", function()
    for _, helperFirst in {true,false} do
        local f=reset() local w=weld(f)
        commands.carpet("target")
        Services.RunService.Heartbeat:Fire()
        eq(#getterCalls,2)
        eq(NAStuff.weldReplicationState[f.root].Users,2)
        local before=#writes
        if helperFirst then w:Destroy() else commands.uncarpet() end
        eq(#writes,before) eq(NAStuff.weldReplicationState[f.root].Users,1)
        eq(hidden[f.root].PhysicsRepRootPart,f.target)
        eq(hidden[f.root].PhysicsRepRootRef.Target,f.target)
        if helperFirst then commands.nocarpet() else w:Disconnect() end
        eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
        eq(NAStuff.weldReplicationState[f.root],nil)
        before=#writes commands.uncarpet() w:Destroy() eq(#writes,before)
    end
end)

test("carpet tracks changing feet and thickness, and target respawn", function()
    local f=reset() commands.carpet("target")
    Services.RunService.Heartbeat:Fire()
    near(f.root.CFrame.Y,3) near(f.root.CFrame.RX,math.pi*0.5)
    eq(hidden[f.root].PhysicsRepRootPart,f.target)
    eq(hidden[f.root].PhysicsRepRootRef.Target,f.target)
    targetPlayer.Character.leftFoot.Position.Y=8
    targetPlayer.Character.rightFoot.Position.Y=8
    f.character.torso.Size.Z=6
    Services.RunService.Heartbeat:Fire()
    near(f.root.CFrame.Y,4)
    targetPlayer.Character=character(100,20,30)
    Services.RunService.Heartbeat:Fire()
    near(f.root.CFrame.X,100) near(f.root.CFrame.Y,12)
    eq(hidden[f.root].PhysicsRepRootPart,targetPlayer.Character.root)
    eq(hidden[f.root].PhysicsRepRootRef.Target,targetPlayer.Character.root)
    commands.uncarpet()
    eq(f.character.hum.Sit,false) eq(f.character.hum.PlatformStand,false) eq(f.character.hum.AutoRotate,true)
    eq(f.root.CanCollide,true) eq(f.character.torso.CanCollide,false)
end)

test("carpet local respawn restores the original root and leaves the new root alone", function()
    local f=reset() commands.carpet("target")
    Services.RunService.Heartbeat:Fire()
    local replacement=character(200,50,10)
    local replacementPart, replacementRef={},{}
    hidden[replacement.root]={PhysicsRepRootPart=replacementPart,PhysicsRepRootRef=replacementRef}
    currentCharacter=replacement LocalPlayer.Character=replacement
    Services.RunService.PreSimulation:Fire()
    eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
    eq(hidden[replacement.root].PhysicsRepRootPart,replacementPart)
    eq(hidden[replacement.root].PhysicsRepRootRef,replacementRef)
    for _, write in writes do eq(write.root,f.root) end
    eq(Services.RunService.Heartbeat:ActiveCount(),0) eq(Services.RunService.PreSimulation:ActiveCount(),0)
    eq(f.character.hum.Sit,false) eq(f.character.hum.AutoRotate,true)
    local before=#writes commands.uncarpet() eq(#writes,before)
end)

test("carpet target loss and humanoid death release their leases", function()
    for _, reason in {"target","death"} do
        local f=reset() commands.carpet("target")
        Services.RunService.Heartbeat:Fire()
        if reason=="target" then targetPlayer.Character=nil Services.RunService.Heartbeat:Fire()
        else f.character.hum.Died:Fire() end
        eq(hidden[f.root].PhysicsRepRootPart,f.originalPart) eq(hidden[f.root].PhysicsRepRootRef,f.originalRef)
        eq(Services.RunService.Heartbeat:ActiveCount(),0) eq(Services.RunService.PreSimulation:ActiveCount(),0)
    end
end)

print(string.format("Welder regression: %d passed, %d failed",passed,failed))
assert(failed==0, "welder regression failures")
'''


def extract(source: str, start: str, end: str) -> str:
    """Load complete definitions/registrations without copying implementation."""
    if source.count(start) != 1 or source.count(end) != 1:
        raise ValueError(f"Expected unique source boundaries: {start!r}, {end!r}")
    return source[source.index(start):source.index(end)]


def normalize_const(source: str, tokenize) -> str:
    lines = source.splitlines()
    for token in reversed(tokenize(lines)):
        if token.value == "const":
            index, column = token.line - 1, token.column - 1
            lines[index] = lines[index][:column] + "local" + lines[index][column + 5:]
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--luau", type=Path, required=True)
    parser.add_argument("--compiler", type=Path, required=True)
    args = parser.parse_args()
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(args.repo))
    from tools.build_split_na import tokenize

    helpers = extract(
        (args.repo / "NA-split/common/part-015.lua").read_text(encoding="utf-8"),
        "NAmanage.SetWeldReplicationRoot = function", "\nplatformParts = {}\nheadsitWeld = nil\n",
    )
    carpet = extract(
        (args.repo / "NA-split/common/part-016.lua").read_text(encoding="utf-8"),
        "\ncarpetLoop = nil\n", "\nclimbPart = nil\n",
    )
    source = PRELUDE + normalize_const(helpers, tokenize) + normalize_const(carpet, tokenize) + TESTS
    with tempfile.TemporaryDirectory(prefix="na-welder-regression-") as temp:
        script = Path(temp) / "regression.luau"
        script.write_text(source, encoding="utf-8")
        compiled = subprocess.run([str(args.compiler), "--null", str(script)], text=True, capture_output=True)
        if compiled.returncode:
            print(compiled.stdout + compiled.stderr, end="")
            return compiled.returncode
        result = subprocess.run([str(args.luau), str(script)], text=True, capture_output=True)
        print(result.stdout + result.stderr, end="")
        return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
