local rt = assert(shared.NAFullTest and shared.NAFullTest.runtime)
local M, S = rt.NAmanage, rt.NAStuff
local pps = cloneref(game:GetService("ProximityPromptService"))
local player = game:GetService("Players").LocalPlayer
local root = assert(player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
local camera = workspace.CurrentCamera
local saved = { kind = camera.CameraType; cf = camera.CFrame; subject = camera.CameraSubject; enabled = pps.Enabled; fire = rt.fireproximityprompt }
local native = rt.fireproximityprompt
local failures, passed, commands, calls, triggered = {}, 0, {}, {}, {}
local fixture = Instance.new("Folder")
fixture.Name = "NA_PromptRegression"
local owned, shown, conns = {}, {}, {}
local function check(value, name)
	if value then passed += 1 else failures[#failures + 1] = name end
end
local function run(text)
	commands[#commands + 1] = text
	local result = NA_MCP.run(text)
	assert(result.ok, "NA MCP rejected "..text)
	task.wait(0.03)
end
local function make(name, offset, range, enabled)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored, part.CanCollide, part.Transparency = true, false, 0.6
	part.Size = Vector3.new(1, 1, 1)
	part.Position = root.Position + offset
	part.Parent = fixture
	local pp = Instance.new("ProximityPrompt")
	pp.Name = name
	pp.ActionText = name
	pp.ObjectText = "NA local test"
	pp.HoldDuration = 3
	pp.MaxActivationDistance = range or 10
	pp.RequiresLineOfSight = true
	pp.Enabled = enabled ~= false
	owned[pp] = true
	pp.Parent = part
	conns[#conns + 1] = pp.Triggered:Connect(function() triggered[pp] = (triggered[pp] or 0) + 1 end)
	return pp
end
local function waitFor(fn, seconds)
	local untilTime = os.clock() + (seconds or 1)
	repeat if fn() then return true end task.wait() until os.clock() > untilTime
	return fn()
end
local function cleanup()
	M.InstantProximityPromptsDisable()
	M.FastProximityPromptsDisable()
	M.MultiPromptsDisable()
	M.PromptDistanceDisable()
	M.PromptWallsDisable()
	rt.fireproximityprompt = saved.fire
	for _, conn in conns do conn:Disconnect() end
	fixture:Destroy()
	camera.CameraType, camera.CFrame, camera.CameraSubject = saved.kind, saved.cf, saved.subject
	pps.Enabled = saved.enabled
end
local ok, err = xpcall(function()
	for _, state in { S.instantProximityPrompts, S.fastProximityPrompts, S.multiProximityPrompts, S.ppWalls, S.ppDistance } do
		assert(not state.active, "Prompt regression requires prompt modifiers disabled")
	end
	pps.Enabled = true
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = CFrame.new(root.Position + Vector3.new(0, 4, 12), root.Position + Vector3.new(0, 2, 0))
	conns[#conns + 1] = pps.PromptShown:Connect(function(pp) if owned[pp] then shown[pp] = true end end)
	conns[#conns + 1] = pps.PromptHidden:Connect(function(pp) if owned[pp] then shown[pp] = nil end end)
	local a = make("A", Vector3.new(-2, 2, 0))
	local b = make("B", Vector3.new(2, 2, 0))
	local off = make("Offscreen", Vector3.new(40, 2, 0), 100)
	local far = make("Far", Vector3.new(0, 2, -100), 5)
	local disabled = make("Disabled", Vector3.new(0, 2, -2), 10, false)
	local wall = Instance.new("Part")
	wall.Name, wall.Anchored, wall.CanCollide = "Wall", true, false
	wall.Size = Vector3.new(18, 12, 1)
	wall.Position = root.Position + Vector3.new(0, 4, 6)
	wall.Parent = fixture
	fixture.Parent = workspace
	task.wait(0.3)
	check(not shown[a] and not shown[b], "Wall initially hides normal prompts")
	run("promptwalls")
	check(a.RequiresLineOfSight == false and b.RequiresLineOfSight == false, "Walls disables existing prompt LOS")
	check(waitFor(function() return shown[a] or shown[b] end, 1), "Engine displays prompt through wall")
	a.RequiresLineOfSight = true
	task.wait()
	check(a.RequiresLineOfSight == false, "Walls reapplies after external LOS reset")
	local late = make("Late", Vector3.new(3, 2, -1))
	check(waitFor(function() return late.RequiresLineOfSight == false end), "Walls handles newly added prompts")
	late.Enabled = false
	late.RequiresLineOfSight = true
	late.Enabled = true
	task.wait()
	check(late.RequiresLineOfSight == false, "Walls handles prompt re-enable")
	run("unpromptwalls")
	check(a.RequiresLineOfSight and b.RequiresLineOfSight and late.RequiresLineOfSight, "Walls restores originals")
	check(not next(S.ppWalls.prompts), "Walls releases tracked prompts")
	wall:Destroy()
	run("promptdistance 3")
	check(a.MaxActivationDistance == 30, "Distance multiplies baseline")
	a.MaxActivationDistance = 8
	task.wait()
	check(a.MaxActivationDistance == 24, "Distance enforces game changes using new baseline")
	local writes = 0
	local writeConn = a:GetPropertyChangedSignal("MaxActivationDistance"):Connect(function() writes += 1 end)
	a.MaxActivationDistance = 9
	task.wait(0.1)
	check(a.MaxActivationDistance == 27, "Distance reapplies updated value")
	check(writes <= 3, "Distance enforcement does not recurse")
	writeConn:Disconnect()
	run("promptdistance 4")
	check(a.MaxActivationDistance == 36, "Changing multiplier does not compound applied range")
	local fresh = make("Fresh", Vector3.new(-3, 2, -1), 7)
	check(waitFor(function() return fresh.MaxActivationDistance == 28 end), "Distance handles newly added prompts")
	fresh.Parent.Parent = nil
	check(waitFor(function() return fresh.MaxActivationDistance == 7 end), "Distance restores prompts leaving Workspace")
	fresh.Parent.Parent = fixture
	check(waitFor(function() return fresh.MaxActivationDistance == 28 end), "Distance tracks reparented prompts")
	fresh.MaxActivationDistance = 0
	task.wait()
	check(fresh.MaxActivationDistance == 0, "Distance preserves zero range")
	run("promptdistance -2")
	check(a.MaxActivationDistance == 36 and S.ppDistance.multiplier == 4, "Invalid distance leaves active multiplier intact")
	run("promptdistance inf")
	check(a.MaxActivationDistance == 36, "Infinite distance multiplier rejected")
	run("unpromptdistance")
	check(a.MaxActivationDistance == 9 and b.MaxActivationDistance == 10, "Distance restores latest baselines")
	check(not next(S.ppDistance.prompts), "Distance releases property listeners")
	run("instantpp")
	check(a.HoldDuration == 3 and b.HoldDuration == 3, "Instant does not change HoldDuration")
	rt.fireproximityprompt = function(pp)
		if not owned[pp] then return end
		calls[pp] = (calls[pp] or 0) + 1
		firesignal(pps.PromptButtonHoldBegan, pp, player)
		firesignal(pps.PromptTriggered, pp, player)
	end
	firesignal(pps.PromptButtonHoldBegan, a, player)
	task.wait(0.25)
	check(calls[a] == 1, "Instant fires once when hold starts")
	check(a.HoldDuration == 3, "Instant keeps duration after activation")
	task.wait(0.1)
	firesignal(pps.PromptButtonHoldBegan, a, player)
	task.wait(0.25)
	check(calls[a] == 2, "Instant handles repeated interactions")
	run("uninstantpp")
	firesignal(pps.PromptButtonHoldBegan, b, player)
	task.wait()
	check(calls[b] == nil, "Instant off disconnects service event")
	run("multiprompts")
	check(a.Exclusivity == Enum.ProximityPromptExclusivity.AlwaysShow, "Multi allows neighboring prompts to show")
	check(waitFor(function() return M.MultiPromptVisible(a) and M.MultiPromptVisible(b) end), "Multi includes prompts already visible when enabled")
	check(M.MultiPromptVisible(b), "Multi accepts visible in-range prompt")
	check(not M.MultiPromptVisible(off), "Multi excludes offscreen prompt")
	check(not M.MultiPromptVisible(far), "Multi excludes out-of-range prompt")
	check(not M.MultiPromptVisible(disabled), "Multi excludes disabled prompt")
	firesignal(pps.PromptHidden, b)
	task.wait()
	check(not M.MultiPromptVisible(b), "Multi excludes prompts hidden by the engine")
	firesignal(pps.PromptShown, b, Enum.ProximityPromptInputType.Keyboard)
	task.wait()
	local beforeA, beforeB = calls[a] or 0, calls[b] or 0
	firesignal(pps.PromptTriggered, a, player)
	task.wait(0.3)
	check((calls[a] or 0) == beforeA, "Multi does not refire source")
	check((calls[b] or 0) == beforeB + 1, "Multi fires other visible prompt once")
	check(calls[off] == nil and calls[far] == nil and calls[disabled] == nil, "Multi never fires excluded prompts")
	local afterB = calls[b] or 0
	task.wait(0.3)
	check((calls[b] or 0) == afterB, "Synthetic prompt signals do not create a firing loop")
	b.Exclusivity = Enum.ProximityPromptExclusivity.OneGlobally
	task.wait()
	check(b.Exclusivity == Enum.ProximityPromptExclusivity.AlwaysShow, "Multi keeps exclusivity applied")
	run("instantpp")
	local countA, countB = calls[a] or 0, calls[b] or 0
	firesignal(pps.PromptButtonHoldBegan, a, player)
	task.wait(0.3)
	check((calls[a] or 0) == countA + 1 and (calls[b] or 0) == countB + 1, "Instant and multi cooperate without duplicate firing")
	run("unmultiprompts")
	check(a.Exclusivity == Enum.ProximityPromptExclusivity.OnePerButton and b.Exclusivity == Enum.ProximityPromptExclusivity.OneGlobally, "Multi restores latest exclusivity values")
	check(not next(S.multiProximityPrompts.prompts) and not next(S.multiProximityPrompts.shown), "Multi clears records on disable")
	local oldCount = calls[b] or 0
	firesignal(pps.PromptTriggered, a, player)
	task.wait()
	check((calls[b] or 0) == oldCount, "Multi off disconnects trigger event")
	task.wait(0.25)
	rt.fireproximityprompt = function(pp)
		if not owned[pp] then return end
		calls[pp] = (calls[pp] or 0) + 1
		return native(pp)
	end
	local count = calls[a] or 0
	a:InputHoldBegin()
	check(waitFor(function() return (calls[a] or 0) > count end, 0.4), "Native InputHoldBegin reaches instant service handler")
	check(a.HoldDuration == 3, "Native instant activation preserves hold duration")
	a:InputHoldEnd()
	run("uninstantpp")
	run("fastpp 2")
	check(a.HoldDuration == 1.5, "Existing fastpp still applies")
	run("instantpp")
	check(a.HoldDuration == 3 and not S.fastProximityPrompts.active, "Instant restores fastpp before connecting")
	run("uninstantpp")
	run("promptdistance 2")
	local doomed = make("Destroyed", Vector3.new(1, 2, -1), 6)
	check(waitFor(function() return S.ppDistance.prompts[doomed] ~= nil end), "New prompt gains distance record")
	doomed:Destroy()
	task.wait()
	check(S.ppDistance.prompts[doomed] == nil, "Destroyed prompt releases distance record")
	run("unpromptdistance")
end, debug.traceback)
cleanup()
if not ok then failures[#failures + 1] = err end
local report = { suite = "prompts"; passed = passed; failed = #failures; failures = failures; commands = commands }
shared.NAPromptRegressionResults = report
return report
