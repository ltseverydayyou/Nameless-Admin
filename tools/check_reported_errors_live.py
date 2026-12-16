import argparse
import tempfile
from pathlib import Path
from build_split_na import tokenize

ROOT = Path(__file__).resolve().parents[1]


def section(path, start, end):
    text = path.read_text(encoding="utf-8")
    a = text.index(start)
    b = text.index(end, a)
    lines = text[a:b].splitlines()
    for tok in reversed(tokenize(lines)):
        if tok.value == "const":
            pos = tok.column - 1
            line = lines[tok.line - 1]
            lines[tok.line - 1] = line[:pos] + "local" + line[pos + 5:]
    return "\n".join(lines) + "\n"


def literal(s):
    n = 1
    while "]" + "=" * n + "]" in s:
        n += 1
    eq = "=" * n
    return "[" + eq + "[" + s + "]" + eq + "]"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--hydroxide", type=Path, default=ROOT.parent / "uuuuuuu" / "Hydroxide")
    parser.add_argument("--output", type=Path, default=Path(tempfile.gettempdir()) / "na-reported-errors-live.luau")
    args = parser.parse_args()
    common = ROOT / "NA-split/common"
    helpers = section(common / "part-002.lua", "NA_GRAB_BODY = (function()", "NAmanage.GetJumpLaunchVelocity =")
    binder = section(common / "part-025.lua", "originalIO.binderAttachHumanoidListeners=", "originalIO.binderAttachToolListeners=")
    setup = section(common / "part-025.lua", "originalIO.binderSetupCharacter=", "NAmanage.RefreshBinderHooks =")
    canvas = section(common / "part-020.lua", "\tlayoutState.UpdateTabCanvas = function", "\tlayoutState.SyncTabButtons = function")
    selector = (args.hydroxide / "ui/controls/TabSelector.lua").read_text(encoding="utf-8")
    args.output.write_text(
        "local binderSrc = " + literal(helpers + binder + setup) + "\nlocal canvasSrc = " + literal(canvas) +
        "\nlocal selectorSrc = " + literal(selector) + "\n" + TEST, encoding="utf-8")
    print(args.output)


TEST = r'''
local results = {}
local function run(src, ctx)
    local f, err = loadstring(src)
    assert(f, err)
    setfenv(f, setmetatable(ctx, {__index = getfenv()}))
    return f()
end

do
    local fixture = Instance.new("Folder")
    local model = Instance.new("Model")
    model.Parent = fixture
    local ac = Instance.new("AnimationController")
    ac.Parent = model
    local humanoid = Instance.new("Humanoid")
    humanoid.Health = 100
    local stuff, io = {}, {}
    local calls = 0
    local mgr = {
        BinderNeedsHumanoidHooks = function() return true end,
        BinderNeedsCharacterHooks = function() return true end,
        BinderHasEntries = function(ev) return ev == "OnDamage" end,
        ExecuteBindings = function(ev) if ev == "OnDamage" then calls += 1 end end,
        tryDisconnect = function(c) if c then c:Disconnect() end end,
        descAdd = function(m, cb) return m.DescendantAdded:Connect(cb) end,
        descRem = function(m, cb) return m.DescendantRemoving:Connect(cb) end,
    }
    local ctx = {
        originalIO = io, NAStuff = stuff, NAmanage = mgr,
        Services = {Players = game:GetService("Players"), Workspace = workspace},
        LocalPlayer = {}, Defer = task.defer, Wait = task.wait,
    }
    run(binderSrc, ctx)
    assert(ctx.getHum(model) == nil, "controller-only model returned a Humanoid")
    assert(mgr.GetAnimationHost(model) == ac, "animation host fallback lost")
    local nested = Instance.new("Folder", model)
    local deep = Instance.new("Humanoid", nested)
    task.wait()
    assert(ctx.getHum(model) == deep, "nested Humanoid not found")
    assert(mgr.GetAnimationHost(model) == deep, "real Humanoid not preferred")
    humanoid.Parent = model
    assert(ctx.getHum(model) == humanoid, "direct Humanoid not preferred")
    humanoid.Parent = nil
    deep:Destroy()
    task.wait()
    assert(ctx.getHum(model) == nil, "removed Humanoid was retained")
    task.delay(0.06, function() humanoid.Parent = model end)
    assert(ctx.getHum(model, 1) == humanoid, "late Humanoid not found")
    humanoid.Parent = nil
    task.wait()
    assert(ctx.getHum(model) == nil, "removed direct Humanoid was retained")
    io.binderAttachToolListeners = function() end
    local player = {Parent = true}
    io.binderAttachHumanoidListeners(player, ac)
    assert(stuff.bHum == nil, "controller was treated as a Humanoid")
    io.binderSetupCharacter(player, model)
    assert(stuff.bHum == nil, "controller-only character was bound")
    humanoid.Parent = model
    io.binderSetupCharacter(player, model)
    local rec = stuff.bHum[humanoid]
    assert(rec and rec.lastHP == 100 and rec.wantDamage, "real Humanoid was not bound")
    io.binderSetupCharacter(player, model)
    assert(stuff.bHum[humanoid] == rec, "duplicate Humanoid listener")
    humanoid.Health = 80
    task.wait()
    assert(calls == 1, "health damage callback missing or duplicated")
    humanoid.Parent = nil
    model.Parent = nil
    task.wait()
    assert(not stuff.bHum[humanoid] and not stuff.bSet[model], "listener cleanup failed")
    humanoid:Destroy()
    model:Destroy()
    fixture:Destroy()
    results.humanoid = true
end

do
    local layout = {
        IsHorizontal = function() return false end,
        GetScale = function() return 2 end,
    }
    local queued = {}
    local list = {AbsoluteContentSize = Vector2.new(120, 400)}
    local tab = {
        Parent = true, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(), CanvasPosition = Vector2.new(0, 999),
        AbsoluteCanvasSize = Vector2.new(120, 400), AbsoluteWindowSize = Vector2.new(120, 100),
        IsA = function(_, c) return c == "ScrollingFrame" end,
        FindFirstChildWhichIsA = function(_, c) if c == "UIListLayout" then return list end end,
        ResetScrollVelocity = function() end,
    }
    run(canvasSrc, {
        layoutState = layout, NAUIMANAGER = {SettingsTabs = tab},
        NAmanage = {GetUIScaleFactor = function() error("unavailable helper") end},
        UDim2 = {new = UDim2.new},
        Defer = false, Delay = function(_, cb) queued[#queued+1] = cb end,
    })
    assert(layout.UpdateTabCanvas(false))
    assert(tab.CanvasSize.Y.Offset == 202, "incorrect scale fallback")
    assert(layout.UpdateTabCanvas(true))
    assert(#queued == 1, "duplicate canvas work")
    queued[1]()
    assert(tab.CanvasPosition == Vector2.new(0, 0), "canvas reset failed")
    assert(not layout.canvasQueued, "canvas queue did not release")
    results.canvas = true
end

do
    game:GetService("TweenService")
    for _, missing in {false, true} do
        local ui = assert(game:GetObjects("rbxassetid://11389137937")[1])
        local pages = ui.Base.Body.Pages
        local oldHome = pages:FindFirstChild("Home")
        if missing and oldHome then oldHome:Destroy() end
        local notices = 0
        local selector = run(selectorSrc, {
            import = function(name)
                if name == "rbxassetid://11389137937" then return ui end
                if name == "ui/controls/MessageBox" then
                    return {Show = function() notices += 1 end}, {OK = 1}
                end
                return {RequiredMethods = {}}
            end,
            oh = {Methods = {}},
        })
        local home = pages:FindFirstChild("Home")
        assert(home and home:IsA("GuiObject"), "Home not resolved")
        if not missing then assert(home == oldHome, "existing Home was replaced") end
        assert(selector.SelectTab("ConstantScanner") == true, "valid tab failed")
        assert(not home.Visible and pages.ConstantScanner.Visible, "page visibility incorrect")
        assert(selector.SelectTab("MissingSection") == false and notices == 1, "missing tab not handled")
        pages.ModuleScanner:Destroy()
        assert(selector.SelectTab("ModuleScanner") == false and notices == 2, "missing page not handled")
        ui:Destroy()
    end
    results.hydroxide = true
end

print("NA REPORTED ERRORS PASS", game:GetService("HttpService"):JSONEncode(results))
return results
'''


if __name__ == "__main__":
    main()

