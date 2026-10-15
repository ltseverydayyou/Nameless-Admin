originalIO.startMultiTool=__NA_SPLIT_LAZY("part-016.lua", 27, 4421, 0, "NA-split/common/part-016.lua:1")

cmd.add({"edgejump", "ejump"}, {"edgejump (ejump)", "Automatically jumps when you get to the edge of an object"}, __NA_SPLIT_LAZY("part-016.lua", 4540, 5769, 0, "NA-split/common/part-016.lua:177"))

cmd.add({"unedgejump", "noedgejump", "noejump", "unejump"}, {"unedgejump (noedgejump, noejump, unejump)", "Disables edgejump"}, function()
	if HumanModCons.ejLoop then
		HumanModCons.ejLoop:Disconnect()
		HumanModCons.ejLoop = nil
	end
	NAlib.disconnect("edgejump_loop")

	if HumanModCons.ejCA then
		HumanModCons.ejCA:Disconnect()
		HumanModCons.ejCA = nil
	end
end)

cmd.add({"equiptools","etools","equipt"},{"equiptools (etools,equipt)","Equips every tool in your inventory"},function()
	for i,v in LocalPlayer:FindFirstChildOfClass("Backpack"):GetChildren() do
		if v:IsA("Tool") then
			v.Parent = getChar()
		end
	end
end)
cmd.add({"unequiptools"},{"unequiptools","Unequips every tool you are currently holding"},function()
	if getChar() then
		getChar():FindFirstChildOfClass('Humanoid'):UnequipTools()
	end
end)

cmd.add({"equiptool","etool"},{"equiptool (etool)","Equip a specific tool by name or selection"},__NA_SPLIT_LAZY("part-016.lua", 6719, 7748, 0, "NA-split/common/part-016.lua:235"))

cmd.add({"loopequiptool","lequiptool","loopet"},{"loopequiptool <tool name>","Keeps a specific tool equipped until disabled"},__NA_SPLIT_LAZY("part-016.lua", 7880, 8925, 0, "NA-split/common/part-016.lua:276"))

cmd.add({"unloopequiptool","unloopet","unlequiptool"},{"unloopequiptool","Stops the loop equip behaviour"},function()
	originalIO.stopEquipToolLoop()
end)

cmd.add({"multitool","mtool"},{"multitool (mtool)","Allows stacking equipped tools from your inventory"},function(mode)
	const arg = type(mode) == "string" and Lower(mode) or ""
	if arg == "off" or arg == "false" or arg == "0" then
		if MultiToolCons.enabled then
			originalIO.stopMultiTool()
		else
			DoNotif("Multitool is already disabled.", 2)
		end
		return
	end

	if MultiToolCons.enabled then
		DoNotif("Multitool is already enabled. Use unmultitool to disable.", 2)
		return
	end

	originalIO.startMultiTool()
end)

cmd.add({"unmultitool","nomultitool"},{"unmultitool (nomultitool)","Disables multitool mode"},function()
	if MultiToolCons.enabled then
		originalIO.stopMultiTool()
	else
		DoNotif("Multitool is already disabled.", 2)
	end
end)

bangLoop = nil
bangAnim = nil
bangDied = nil
doBang = nil
BANGPARTS = {}
bangWeld = nil

originalIO.stopBang = function()
	if bangWeld then bangWeld:Destroy() bangWeld = nil end
	NAlib.disconnect("bang_loop")
	if doBang then doBang:Stop() doBang = nil end
	if bangAnim then bangAnim:Destroy() bangAnim = nil end
	if bangDied then bangDied:Disconnect() bangDied = nil end
	for _, p in BANGPARTS do pcall(function() p:Destroy() end) end
	BANGPARTS = {}
end

cmd.addRestricted({"bang", "fuck"}, {"bang <player> <number> (fuck)", "fucks the player by attaching to them"}, function(h, d)
	originalIO.stopBang()
	const speed = d or 10
	const targets = h and h ~= "" and getPlr(h) or {}
	const plr = targets[1]
	if h and h ~= "" and not plr then return DoNotif("No targets found", 2) end
	const targetChar = plr and plr.Character
	const targetRoot = targetChar and getRoot(targetChar)
	if not targetRoot then return end

	bangAnim = InstanceNew("Animation")
	bangAnim.AnimationId = not IsR15(Services.Players.LocalPlayer) and "rbxassetid://148840371" or "rbxassetid://5918726674"
	const hum = getHum()
	if not hum then return end
	doBang = hum:LoadAnimation(bangAnim)
	doBang:Play(0.1, 1, 1)
	doBang:AdjustSpeed(speed)

	bangWeld = NAmanage.WeldToPlayerPart(targetRoot, CFrame.new(0, 0, 1.1), LocalPlayer, nil)
	if not bangWeld then return originalIO.stopBang() end
	bangDied = NAmanage.ConnectHumanoidDeath(hum, originalIO.stopBang)
end, true)

cmd.addRestricted({"unbang", "unfuck"}, {"unbang (unfuck)", "Unbangs the player"}, function()
	originalIO.stopBang()
end)

carpetLoop = nil
carpetDied = nil
carpetCollisionState = {}
carpetHumanoidState = nil
carpetReplicationRoot = nil
carpetReplicationState = nil

originalIO.stopCarpet=__NA_SPLIT_LAZY("part-016.lua", 11651, 13061, 0, "NA-split/common/part-016.lua:399")

NAmanage.RegisterUnloadCleanup("carpet_cleanup", function()
	originalIO.stopCarpet()
end, 60)

cmd.add({"carpet"}, {"carpet <player>", "Be someone's carpet"}, __NA_SPLIT_LAZY("part-016.lua", 13229, 17537, 0, "NA-split/common/part-016.lua:450"), true)

cmd.add({"uncarpet", "nocarpet"}, {"uncarpet (nocarpet)", "Undoes carpet"}, function()
	originalIO.stopCarpet()
end)

climbPart = nil
climbLoop = nil
originalIO.stopClimb=function()
	if climbLoop then
		climbLoop:Disconnect()
		climbLoop = nil
	end
	NAlib.disconnect("climb_loop")
	if climbPart then
		climbPart:Destroy()
		climbPart = nil
	end
end

cmd.add({"climb"}, {"climb", "Allows you to climb while in air"}, __NA_SPLIT_LAZY("part-016.lua", 17983, 18870, 0, "NA-split/common/part-016.lua:572"))

cmd.add({"unclimb"}, {"unclimb", "Disables climb"}, function()
	originalIO.stopClimb()
end)

inversebangLoop = nil
inversebangAnim = nil
inversebangAnim2 = nil
inversebangDied = nil
doInversebang = nil
doInversebang2 = nil
INVERSEBANGPARTS = {}
inversebangWeld = nil

stopInversebang = __NA_SPLIT_LAZY("part-016.lua", 19157, 19781, 19181, "NA-split/common/part-016.lua:617")

cmd.addRestricted({"inversebang","ibang","inverseb"},{"inversebang <player> <number>","you're the one getting fucked today ;)"},function(h,d)
	stopInversebang()
	const speed = d or 10
	const targets = h and h ~= "" and getPlr(h) or {}
	const plr = targets[1]
	if h and h ~= "" and not plr then return DoNotif("No targets found", 2) end
	const targetRoot = plr and plr.Character and getRoot(plr.Character)
	if not targetRoot then return end

	inversebangAnim = InstanceNew("Animation")
	const isR15 = IsR15(Services.Players.LocalPlayer)
	if not isR15 then
		inversebangAnim.AnimationId = "rbxassetid://189854234"
		inversebangAnim2 = InstanceNew("Animation")
		inversebangAnim2.AnimationId = "rbxassetid://106772613"
	else
		inversebangAnim.AnimationId = "rbxassetid://10714360343"
		inversebangAnim2 = nil
	end
	const hum = getHum()
	if not hum then return end
	doInversebang = hum:LoadAnimation(inversebangAnim)
	doInversebang:Play(0.1,1,1)
	doInversebang:AdjustSpeed(speed)
	if not isR15 and inversebangAnim2 then
		doInversebang2 = hum:LoadAnimation(inversebangAnim2)
		doInversebang2:Play(0.1,1,1)
		doInversebang2:AdjustSpeed(speed)
	end

	inversebangWeld = NAmanage.WeldToPlayerPart(targetRoot, CFrame.new(0,0,-1.3), LocalPlayer, nil)
	if not inversebangWeld then return stopInversebang() end
	inversebangDied = NAmanage.ConnectHumanoidDeath(hum, stopInversebang)
end,true)

cmd.addRestricted({"uninversebang","unibang","uninverseb"},{"uninversebang","no more fun"},function()
	stopInversebang()
end)

sussyID = "rbxassetid://106772613"
susTrack, susCONN = nil, nil

cmd.addRestricted({"suslay", "laysus"}, {"suslay (laysus)", "Lay down in a suspicious way"}, function()
	if not IsR6() then return DoNotif("R6 only") end

	if susTrack then
		susTrack:Stop()
		susTrack = nil
	end

	if susCONN then
		susCONN:Disconnect()
		susCONN = nil
	end

	const hum = getHum()
	const root = hum.RootPart

	hum.Sit = true
	Wait(0.1)
	NAmanage.UG_setRootCFrame(root, (NAmanage.UG_clientCFrame(root) or root.CFrame) * CFrame.Angles(math.pi * 0.5, 0, 0))

	for _, a in hum:GetPlayingAnimationTracks() do
		a:Stop()
	end

	const anim = InstanceNew("Animation")
	anim.AnimationId = sussyID
	susTrack = hum:LoadAnimation(anim)
	susTrack:Play()

	susCONN = hum:GetPropertyChangedSignal("Jump"):Connect(function()
		if susTrack then
			susTrack:Stop()
			susTrack = nil
		end
		if susCONN then
			susCONN:Disconnect()
			susCONN = nil
		end
	end)
end)

cmd.addRestricted({"unsuslay"}, {"unsuslay", "Stand up from the sussy lay"}, function()
	const hum = getHum()
	if hum then
		NAmanage.LaunchHumanoid(hum)
	end

	if susTrack then
		susTrack:Stop()
		susTrack = nil
	end

	if susCONN then
		susCONN:Disconnect()
		susCONN = nil
	end
end)

cmd.addRestricted({"jerk", "jork"}, {"jerk (jork)", "jorking it"}, function()
	const humanoid = getHum()
	const backpack = getBp()
	if not humanoid or not backpack then return end

	const tool = InstanceNew("Tool")
	tool.Name = "Jerk"
	tool.ToolTip = "oh yes i am feeling it COMING OUT AHHHHHHHHHHHHHHHHHHHHH"
	tool.RequiresHandle = false
	tool.Parent = backpack

	local jorkin = false
	local track = nil

	const function stopTomfoolery()
		jorkin = false
		if track then
			track:Stop()
			track = nil
		end
	end

	tool.Equipped:Connect(function() jorkin = true end)
	tool.Unequipped:Connect(stopTomfoolery)
	NAmanage.ConnectHumanoidDeath(humanoid, stopTomfoolery)

	while Wait() do
		if not jorkin then continue end

		if not track then
			const anim = InstanceNew("Animation")
			anim.AnimationId = not IsR15() and "rbxassetid://72042024" or "rbxassetid://698251653"
			track = humanoid:LoadAnimation(anim)
		end

		track:Play()
		track:AdjustSpeed(IsR15() and 0.7 or 0.65)
		track.TimePosition = 0.6
		Wait(0.2)
		while track and track.TimePosition < (not IsR15() and 0.65 or 0.7) do Wait(0.2) end
		if track then
			track:Stop()
			track = nil
		end
	end
end)

huggiePARTS = {}
hugUI = nil
currentHugTracks = {}
currentHugTarget = nil
currentHugWeld = nil
hugFromFront = false
hugModeEnabled = false

originalIO.stopCurrentHugWeld = function()
	if currentHugWeld then
		currentHugWeld:Destroy()
		currentHugWeld = nil
	end
end

originalIO.startCurrentHugWeld = function(targetCharacter)
	originalIO.stopCurrentHugWeld()
	if not targetCharacter then return false end
	const targetHRP = getRoot(targetCharacter)
	if not targetHRP then return false end
	local offset
	if hugFromFront then
		offset = CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0)
	else
		offset = CFrame.new(0, 0, 1.5)
	end
	currentHugWeld = NAmanage.WeldToPlayerPart(targetHRP, offset, LocalPlayer, nil)
	return currentHugWeld ~= nil
end

cmd.add({"hug", "clickhug"}, {"hug (clickhug)", "huggies time (click on a target to hug)"}, __NA_SPLIT_LAZY("part-016.lua", 24695, 28579, 0, "NA-split/common/part-016.lua:806"))

cmd.add({"unhug"}, {"unhug", "no huggies :("}, function()
	NAlib.disconnect("hug_toggle")
	NAlib.disconnect("hug_side")
	NAlib.disconnect("hug_click")
	NAlib.disconnect("hug_plat")
	originalIO.stopCurrentHugWeld()
	for _, track in currentHugTracks do NACaller(function() track:Stop() end) end
	currentHugTracks = {}
	currentHugTarget = nil
	hugFromFront = false
	hugModeEnabled = false
	for _, part in huggiePARTS do pcall(function() part:Destroy() end) end
	huggiePARTS = {}
	if hugUI then hugUI:Destroy() hugUI = nil end
end)

glueloop = {}
GLUE_LOOP_ID = GLUE_LOOP_ID or 0

NAmanage.StopGlueTarget = function(target)
	const entry = glueloop[target]
	if not entry then
		return
	end
	glueloop[target] = nil

	if entry.ConnectionName then
		NAlib.disconnect(entry.ConnectionName)
	end

	const weld = entry.Weld or entry
	if weld and weld.Destroy then
		pcall(function()
			weld:Destroy()
		end)
	end
end

NAmanage.StopAllGlueTargets = function()
	const targets = {}
	for target in glueloop do
		Insert(targets, target)
	end
	for _, target in targets do
		NAmanage.StopGlueTarget(target)
	end
	glueloop = {}
end

cmd.add({"glue","loopgoto","lgoto"},{"glue <player|npc:filter>","Loop teleport to a player or NPC"},__NA_SPLIT_LAZY("part-016.lua", 29847, 31685, 0, "NA-split/common/part-016.lua:953"),true)

cmd.add({"unglue","unloopgoto","noloopgoto"},{"unglue (unloopgoto, noloopgoto)","Stops teleporting you to a player or NPC"},function()
	NAmanage.StopAllGlueTargets()
end)

NAmanage.RegisterUnloadCleanup("glue_cleanup", function()
	NAmanage.StopAllGlueTargets()
end, 60)

glueBACKER = {}

cmd.add({"glueback","loopbehind","lbehind"},{"glueback <player>","Loop teleport behind a player"},function(...)
	const targets = getPlr((...))
	for _, target in next, targets do
		const name = target.Name
		if glueBACKER[name] then glueBACKER[name]:Destroy() end
		const targetRoot = target.Character and getRoot(target.Character)
		if targetRoot then
			glueBACKER[name] = NAmanage.WeldToPlayerPart(targetRoot, CFrame.new(0,0,3), LocalPlayer, nil)
		end
	end
end,true)

cmd.add({"unglueback","unloopbehind","unlbehind"},{"unglueback","Stops teleporting you to a player"},function()
	for name, weld in glueBACKER do
		if weld and weld.Destroy then weld:Destroy() end
		NAlib.disconnect("glueback_loop_"..name)
	end
	glueBACKER = {}
end)

cmd.add({"spook", "scare"}, {"spook <player|npc:filter> (scare)", "Teleports next to a player or NPC for a few seconds"}, __NA_SPLIT_LAZY("part-016.lua", 32874, 33536, 0, "NA-split/common/part-016.lua:1037"), true)

loopspook = false

cmd.add({"loopspook","loopscare"},{"loopspook <player>","Teleports next to a player repeatedly"},__NA_SPLIT_LAZY("part-016.lua", 33666, 34442, 0, "NA-split/common/part-016.lua:1060"),true)

cmd.add({"unloopspook","unloopscare"},{"unloopspook","Stops the loopspook command"},function()
	loopspook = false
end)

Airwalker, awPart = nil, nil
NAStuff.airwalk = {
	Vars = {
		keybinds = {
			Increase = Enum.KeyCode.E,
			Decrease = Enum.KeyCode.Q,
		},
		decrease = false,
		increase = false,
		offset = 0,
		isTyping = false,
	},
	connections = {},
	guis = {},
	mouse = nil,
	previousTargetFilter = nil,
	targetFilterPart = nil,
	targetFilterCaptured = false,
}

NAmanage.AirwalkRestoreTargetFilter = function()
	const state = NAStuff.airwalk
	const mouse = state and state.mouse
	if state and state.targetFilterCaptured == true and mouse then
		pcall(function()
			const current = mouse.TargetFilter
			if current == state.targetFilterPart or current == nil then
				mouse.TargetFilter = state.previousTargetFilter
			end
		end)
	end
	if state then
		state.mouse = nil
		state.previousTargetFilter = nil
		state.targetFilterPart = nil
		state.targetFilterCaptured = false
	end
end

NAmanage.AirwalkApplyTargetFilter = __NA_SPLIT_LAZY("part-016.lua", 35522, 36538, 0, "NA-split/common/part-016.lua:1131")

cmd.add({"airwalk", "float", "aw"}, {"airwalk (float, aw)", "Press space to go up, unairwalk to stop"}, __NA_SPLIT_LAZY("part-016.lua", 36647, 41500, 0, "NA-split/common/part-016.lua:1172"))

cmd.add({"unairwalk", "unfloat", "unaw"}, {"unairwalk (unfloat, unaw)", "Stops the airwalk command"}, function()
	if Airwalker then Airwalker:Disconnect() Airwalker = nil end
	NAlib.disconnect("airwalk_loop")
	NAmanage.AirwalkRestoreTargetFilter()
	if awPart then awPart:Destroy() awPart = nil end
	for _, conn in NAStuff.airwalk.connections do
		if conn then conn:Disconnect() end
	end
	NAStuff.airwalk.connections = {}
	for _, guiObject in NAStuff.airwalk.guis do
		if guiObject then guiObject:Destroy() end
	end
	NAStuff.airwalk.guis = {}
	DebugNotif("Airwalk: OFF")
end)

NAStuff.airMomentum = NAStuff.airMomentum or {
	enabled = false,
	connections = {},
	root = nil,
	hum = nil,
	flatMask = Vector3.new(1, 0, 1),
	upMask = Vector3.new(0, 1, 0),
	config = {
		airAcc = 140,
		airSpd = 70,
		airDrag = 2.5,
		keep = 0.02,
	},
}

NAmanage.AirMomentumFlat = function(v)
	return v * NAStuff.airMomentum.flatMask
end

NAmanage.AirMomentumUp = function(v)
	return v * NAStuff.airMomentum.upMask
end

NAmanage.AirMomentumDisconnect = function(key)
	const conn = NAStuff.airMomentum.connections[key]
	if conn then
		conn:Disconnect()
		NAStuff.airMomentum.connections[key] = nil
	end
end

NAmanage.AirMomentumStopSim = function()
	NAmanage.AirMomentumDisconnect("sim")
end

NAmanage.AirMomentumSim = __NA_SPLIT_LAZY("part-016.lua", 42854, 44100, 0, "NA-split/common/part-016.lua:1342")

NAmanage.AirMomentumStartSim = function()
	const state = NAStuff.airMomentum
	if not state.enabled or state.connections.sim or not state.root or not state.hum then
		return
	end

	const signal = Services.RunService.PreSimulation or Services.RunService.Heartbeat
	state.connections.sim = signal:Connect(NAmanage.AirMomentumSim)
end

NAmanage.AirMomentumHandleState = function(_, newState)
	if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Freefall then
		NAmanage.AirMomentumStartSim()
	else
		NAmanage.AirMomentumStopSim()
	end
end

NAmanage.AirMomentumBindCharacter = __NA_SPLIT_LAZY("part-016.lua", 44727, 45653, 0, "NA-split/common/part-016.lua:1403")

NAmanage.DisableAirMomentum = function(notify)
	const state = NAStuff.airMomentum
	state.enabled = false
	NAmanage.AirMomentumStopSim()
	NAmanage.AirMomentumDisconnect("state")
	NAmanage.AirMomentumDisconnect("died")
	NAmanage.AirMomentumDisconnect("charAdded")
	state.root = nil
	state.hum = nil
	if notify ~= false then
		DebugNotif("Air momentum: OFF")
	end
end

NAmanage.EnableAirMomentum = function()
	const state = NAStuff.airMomentum
	state.enabled = true
	NAmanage.AirMomentumDisconnect("charAdded")
	state.connections.charAdded = LocalPlayer.CharacterAdded:Connect(function(char)
		Defer(NAmanage.AirMomentumBindCharacter, char)
	end)
	NAmanage.AirMomentumBindCharacter(getChar())
	DebugNotif("Air momentum: ON")
end

cmd.add({"airmomentum", "amomentum", "aircontrol"}, {"airmomentum (amomentum, aircontrol)", "Overrides default in-air horizontal movement with custom air control"}, function()
	NAmanage.EnableAirMomentum()
end)

cmd.add({"unairmomentum", "unamomentum", "unaircontrol"}, {"unairmomentum (unamomentum, unaircontrol)", "Stops the custom air momentum command"}, function()
	NAmanage.DisableAirMomentum()
end)

bringc = {}

NAmanage.parseBringDistance=function(args, defaultDistance)
	const distance = tonumber(args[#args])
	if distance then
		table.remove(args, #args)
		return math.clamp(distance, 0, 1000)
	end
	return defaultDistance or 0
end

NAmanage.bringOffsetCFrame=function(cf, distance)
	if not cf then return nil end
	distance = tonumber(distance) or 0
	return cf + cf.LookVector * distance
end

cmd.add({"cbring", "clientbring", "clientb"}, {"cbring <player|npc:filter> [distance]", "Brings a player or NPC once on your client"}, __NA_SPLIT_LAZY("part-016.lua", 47373, 47960, 0, "NA-split/common/part-016.lua:1482"), true)

NAmanage.CBringStop = function()
	NAlib.disconnect("cbring")
	NAlib.disconnect("cbnoclip")
	table.clear(bringc)
end
NAmanage.RegisterUnloadCleanup("cbring_cleanup", NAmanage.CBringStop)

cmd.add({"loopcbring", "loopclientb", "loppclientb", "loopclientbring", "lcbring", "lclientb"}, {"loopcbring <player|npc:filter> [distance]", "Continuously brings a player or NPC on your client"}, __NA_SPLIT_LAZY("part-016.lua", 48363, 49235, 0, "NA-split/common/part-016.lua:1510"), true)

cmd.add({"unloopcbring", "unloopclientb", "unloopcientb", "unlcbring", "unlclientb", "uncbring", "unclientb"}, {"unloopcbring", "Disable looped client bring"}, NAmanage.CBringStop)

cmd.add({"mute", "muteboombox"}, {"mute <player|npc:filter> (muteboombox)", "Mutes sounds from a player or NPC"}, __NA_SPLIT_LAZY("part-016.lua", 49545, 50099, 0, "NA-split/common/part-016.lua:1538"), true)

NAmanage.GetOffsetWalkState = function()
	if type(NAStuff.OffsetWalkState) ~= "table" then
		NAStuff.OffsetWalkState = {}
	end
	const state = NAStuff.OffsetWalkState
	state.holdDuration = math.max(0.01, tonumber(state.holdDuration) or 0.13)
	state.interval = state.holdDuration
	state.bindName = tostring(state.bindName or "NA_OffsetWalkReplication")
	state.externalTeleportDistance = math.max(0.5, tonumber(state.externalTeleportDistance) or 4)
	return state
end

NAmanage.OffsetWalkCFrameNear = function(a, b, distance)
	return typeof(a) == "CFrame" and typeof(b) == "CFrame"
		and (a.Position - b.Position).Magnitude <= (distance or 0.05)
end

NAmanage.OffsetWalkAdoptExternalCFrame = __NA_SPLIT_LAZY("part-016.lua", 50816, 51578, 0, "NA-split/common/part-016.lua:1581")

NAmanage.OffsetWalkGetUndergroundState = function(root)
	const undergroundState = NAStuff.NAundergroundState
	if type(undergroundState) ~= "table" or undergroundState.Underground ~= true then
		return nil
	end
	if root and type(NAmanage.UG_isLocalRoot) == "function" and not NAmanage.UG_isLocalRoot(root) then
		return nil
	end
	return undergroundState
end

NAmanage.OffsetWalkReplicationCFrame = __NA_SPLIT_LAZY("part-016.lua", 51991, 52878, 0, "NA-split/common/part-016.lua:1617")

NAmanage.OffsetWalkRestoreDirectSpeed = __NA_SPLIT_LAZY("part-016.lua", 52923, 53491, 0, "NA-split/common/part-016.lua:1638")

NAmanage.StopOffsetWalk = __NA_SPLIT_LAZY("part-016.lua", 53522, 55154, 0, "NA-split/common/part-016.lua:1660")

NAmanage.OffsetWalkResetRootState = __NA_SPLIT_LAZY("part-016.lua", 55195, 55993, 0, "NA-split/common/part-016.lua:1711")

NAmanage.OffsetWalkWriteAnchor = function(state, root, hum)
	if not (state and root and hum) then
		return
	end
	const anchor = state.serverCFrame or state.localCFrame or root.CFrame
	const replicationCFrame = NAmanage.OffsetWalkReplicationCFrame(root, hum, anchor, state.localCFrame) or anchor
	state.lastWriteCFrame = replicationCFrame
	pcall(function()
		root.CFrame = replicationCFrame
		if typeof(state.localLinearVelocity) == "Vector3" then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end)
end

NAmanage.OffsetWalkStep = __NA_SPLIT_LAZY("part-016.lua", 56549, 58228, 0, "NA-split/common/part-016.lua:1748")

NAmanage.OffsetWalkRender = __NA_SPLIT_LAZY("part-016.lua", 58261, 58883, 0, "NA-split/common/part-016.lua:1794")

NAmanage.StartOffsetWalk = __NA_SPLIT_LAZY("part-016.lua", 58915, 60633, 0, "NA-split/common/part-016.lua:1818")

cmd.add({"offsetwalk", "owalk", "offsetspeed", "ospeed"}, {"offsetwalk <number|off> (owalk,offsetspeed,ospeed)", "moves the character by teleporting it a set number of studs every frame"}, __NA_SPLIT_LAZY("part-016.lua", 60827, 61514, 0, "NA-split/common/part-016.lua:1871"), true)

cmd.add({"unoffsetwalk", "unowalk", "unoffsetspeed", "unospeed"}, {"unoffsetwalk (unowalk,unoffsetspeed,unospeed)", "Stops Offset Walk"}, function()
	NAmanage.StopOffsetWalk(true)
	DoNotif("Offset Walk disabled", 2)
end)

TPWalk = false

cmd.add({"tpwalk", "tpwalk"}, {"tpwalk <number>", "More undetectable walkspeed script"}, __NA_SPLIT_LAZY("part-016.lua", 61860, 63095, 0, "NA-split/common/part-016.lua:1900"), true)

cmd.add({"untpwalk"}, {"untpwalk", "Stops the tpwalk command"}, function()
	TPWalk = false
	NAlib.disconnect("TPWalkingConnection")
end)

TPJump = false

NAmanage.TPJumpInputAllowed = function(hum)
	if not hum then
		return false
	end
	if hum.FloorMaterial ~= Enum.Material.Air then
		return true
	end
	return (NAlib.isConnected("infjump_jump") or NAlib.isConnected("flyjump")) and true or false
end

NAmanage.TPJumpPulse = __NA_SPLIT_LAZY("part-016.lua", 63548, 64141, 0, "NA-split/common/part-016.lua:1958")

cmd.add({"tpjump", "tjump"}, {"tpjump <number>",""}, __NA_SPLIT_LAZY("part-016.lua", 64199, 66796, 0, "NA-split/common/part-016.lua:1982"), true)

cmd.add({"untpjump", "untjump"}, {"untpjump", "Stops the tpjump command"}, function()
	TPJump = false
	NAStuff.TPJumpState = nil
	NAlib.disconnect("TPJumpConnection")
	NAlib.disconnect("TPJumpRequest")
	NAlib.disconnect("TPJumpCharacter")
	NAlib.disconnect("TPJumpHumanoidJump")
end)

muteLOOP = {}

cmd.add({"loopmute", "loopmuteboombox"}, {"loopmute <player|npc:filter> (loopmuteboombox)", "Loop mutes sounds from a player or NPC"}, __NA_SPLIT_LAZY("part-016.lua", 67254, 68174, 0, "NA-split/common/part-016.lua:2090"), true)

cmd.add({"unloopmute", "unloopmuteboombox"}, {"unloopmute <player|npc:filter> (unloopmuteboombox)", "Stops loop muting a player or NPC"}, function(...)
	const u = ...
	const pls = getPlr(u)
	if #pls == 0 then return end

	for _, p in pls do
		const id = p:IsA("Player") and ("player:"..tostring(p.UserId)) or p
		const t = muteLOOP[id]
		if t then
			coroutine.close(t)
			muteLOOP[id] = nil
			DebugNotif("Unloopmuted "..p.Name)
		else
			DebugNotif(p.Name.." not loopmuted")
		end
	end
end, true)

cmd.add({"getmass"}, {"getmass <player|npc:filter>", "Get a player or NPC root mass"}, function(...)
	const target = getPlr(NAmanage.PlayerQueryFromArgs(...))
	for _, plr in next, target do
		const char = NAmanage.PlayerArgChar(plr)
		if char then
			const root = getRoot(char)
			if root then
				const mass = root.AssemblyMass
				DoNotif(nameChecker(plr).."'s mass is "..mass)
			end
		end
		Wait()
	end
end, true)

cmd.add({"copyposition", "copypos", "cpos"}, {"copyposition <player|npc:filter>", "Get the position of a player or NPC"}, __NA_SPLIT_LAZY("part-016.lua", 69260, 70101, 0, "NA-split/common/part-016.lua:2164"), true)

cmd.add({"equiptools"},{"equiptools","Equips every tool in your inventory at once"},function()
	for i,v in Player:FindFirstChildOfClass("Backpack"):GetChildren() do
		if v:IsA("Tool") or v:IsA("HopperBin") then
			v.Parent=Player.Character
		end
	end
end)

cmd.add({"unequiptools"},{"unequiptools","Unequips every tool you are currently holding at once"},function()
	Player.Character:FindFirstChildOfClass('Humanoid'):UnequipTools()
end)

cmd.add({"removeterrain", "rterrain", "noterrain"},{"removeterrain (rterrain, noterrain)","clears terrain"},function()
	Services.Workspace:FindFirstChildOfClass('Terrain'):Clear()
end)

cmd.add({"memory", "mem"}, {"memory", "Shows you your current memory usage"}, function(args)
	--DoNotif(stats():GetTotalMemoryUsageMb().." mb",5,"Memory")
	DoNotif(__lt.cm("Stats", "WaitForChild", "PerformanceStats"):WaitForChild("Memory"):GetValueString(),5,"Memory")
end, true)

cmd.add({"clearnilinstances", "nonilinstances", "cni"},{"clearnilinstances (nonilinstances, cni)","Removes nil instances"},function()
	if getnilinstances then
		for _,nill in getnilinstances() do
			nill:Destroy()
		end
	else
		DoNotif("Your exploit does not support getnilinstances")
	end
end)

cmd.add({"inspect"}, {"inspect", "checks a user's items"}, __NA_SPLIT_LAZY("part-016.lua", 71405, 71994, 0, "NA-split/common/part-016.lua:2231"), true)

promptTBL = promptTBL or {}
promptTBL.tracked = promptTBL.tracked or {}
promptTBL.conns = promptTBL.conns or {}
promptTBL.blocking = promptTBL.blocking == true
promptTBL.polling = promptTBL.polling == true
promptTBL.guiConns = NAmanage.ensureWeakTable(promptTBL.guiConns, "k")
promptTBL.objConns = NAmanage.ensureWeakTable(promptTBL.objConns, "k")
promptTBL.objPrev = NAmanage.ensureWeakTable(promptTBL.objPrev, "k")
promptTBL.foundation = NAmanage.ensureWeakTable(promptTBL.foundation, "k")

function NAmanage.isPromptGuiName(name)
	if type(name) ~= "string" then
		return false
	end
	const lowerName = name:lower()
	return lowerName:find("purchaseprompt", 1, true) ~= nil or lowerName:find("foundationoverlay", 1, true) ~= nil
end

function NAmanage.isFoundationOverlay(inst)
	return typeof(inst) == "Instance" and inst:IsA("ScreenGui") and Lower(tostring(inst.Name or "")) == "foundationoverlay"
end

NAmanage.trackPromptGui = __NA_SPLIT_LAZY("part-016.lua", 72932, 73533, 72964, "NA-split/common/part-016.lua:2272")

NAmanage.nuhuhprompt = __NA_SPLIT_LAZY("part-016.lua", 73538, 79912, 73567, "NA-split/common/part-016.lua:2293")

if NAStuff and NAStuff.PurchasePromptsDisabled == true then
	NAmanage.nuhuhprompt(false)
end

notificationButtonBlock = notificationButtonBlock or { conns = {}, blocking = false, frames = {} }

NAmanage._isFriendRequestFrame=__NA_SPLIT_LAZY("part-016.lua", 80148, 81581, 0, "NA-split/common/part-016.lua:2546")

NAmanage.setFriendRequestAutoDismiss = __NA_SPLIT_LAZY("part-016.lua", 81625, 84539, 0, "NA-split/common/part-016.lua:2597")

if NAStuff and NAStuff.FriendRequestAutoDismiss == true then
	NAmanage.setFriendRequestAutoDismiss(true)
end

networkPauseBlock = networkPauseBlock or {}
networkPauseBlock.tracked = networkPauseBlock.tracked or {}
networkPauseBlock.conns = networkPauseBlock.conns or {}
networkPauseBlock.guiEnabled = NAmanage.ensureWeakTable and NAmanage.ensureWeakTable(networkPauseBlock.guiEnabled, "k") or (networkPauseBlock.guiEnabled or {})
networkPauseBlock.guiConns = networkPauseBlock.guiConns or {}
networkPauseBlock.blocking = networkPauseBlock.blocking == true
networkPauseBlock.polling = networkPauseBlock.polling == true

NAmanage.isNetworkPauseScript = __NA_SPLIT_LAZY("part-016.lua", 85175, 85783, 85213, "NA-split/common/part-016.lua:2715")

function NAmanage.isNetworkPauseGui(inst)
	if typeof(inst) ~= "Instance" then
		return false
	end
	local ok, isGui = pcall(function()
		return inst:IsA("ScreenGui")
	end)
	if not ok or not isGui then
		return false
	end
	const name = Lower(tostring(inst.Name or ""))
	if name ~= "robloxnetworkpausenotification" and not name:find("networkpause", 1, true) then
		return false
	end
	return inst:IsDescendantOf(Services.CoreGui)
end

function NAmanage.getNetworkPauseScript()
	const robloxGui = __lt.cm("CoreGui", "FindFirstChild", "RobloxGui")
	if not robloxGui then
		return nil
	end

	const direct = robloxGui:FindFirstChild("CoreScripts/NetworkPause")
	if direct and NAmanage.isNetworkPauseScript(direct) then
		return direct
	end
	return nil
end

function NAmanage.forceGameplayPausedOff()
	pcall(function()
		const plr = LocalPlayer
		if plr and plr.GameplayPaused == true then
			plr.GameplayPaused = false
		end
	end)
end

NAmanage.fireNetworkPauseEnabled = __NA_SPLIT_LAZY("part-016.lua", 86755, 87277, 86796, "NA-split/common/part-016.lua:2776")

function NAmanage.setNetworkPauseFocused(focused)
	pcall(function()
		Services.RunService:SetRobloxGuiFocused(focused == true)
	end)
end

NAmanage.setNetworkPauseGuiBlocked = __NA_SPLIT_LAZY("part-016.lua", 87426, 88791, 87469, "NA-split/common/part-016.lua:2803")

NAmanage.scanNetworkPauseItems = __NA_SPLIT_LAZY("part-016.lua", 88796, 89508, 88835, "NA-split/common/part-016.lua:2857")

NAmanage.setNetworkPauseBlocked = __NA_SPLIT_LAZY("part-016.lua", 89513, 93026, 89553, "NA-split/common/part-016.lua:2881")

NAmanage.RegisterUnloadCleanup("network_pause_cleanup", function()
	if networkPauseBlock.blocking then NAmanage.setNetworkPauseBlocked(false) end
end)

if NAStuff and NAStuff.NetworkPauseDisabled == true then
	NAmanage.setNetworkPauseBlocked(true)
end

cmd.add({"noprompt","nopurchaseprompts","noprompts","np"},{"noprompt (nopurchaseprompts,noprompts,np)","remove the stupid purchase prompt"},function()
	NAStuff.PurchasePromptsDisabled = true
	pcall(NAmanage.NASettingsSet, "purchasePromptsDisabled", true)
	NAmanage.nuhuhprompt(false)
	DebugNotif("Purchase prompts have been disabled")
end)

cmd.add({"prompt","purchaseprompts","showprompts","showpurchaseprompts","ppr"},{"prompt (purchaseprompts,showprompts,showpurchaseprompts,ppr)","allows the stupid purchase prompt"},function()
	NAStuff.PurchasePromptsDisabled = false
	pcall(NAmanage.NASettingsSet, "purchasePromptsDisabled", false)
	NAmanage.nuhuhprompt(true)
	DebugNotif("Purchase prompts have been enabled")
end)

cmd.add({"nonetworkpause","disableNetworkPause","nnw","nnpause"},{"nonetworkpause (disableNetworkPause,nnw,nnpause)","Disable Roblox network pause overlay"},function()
	NAStuff.NetworkPauseDisabled = true
	pcall(NAmanage.NASettingsSet, "networkPauseDisabled", true)
	NAmanage.setNetworkPauseBlocked(true)
	DoNotif("Network pause UI blocked", 3)
end)

cmd.add({"networkpause","enablenetworkpause","nw","npause"},{"networkpause (enablenetworkpause,nw,npause)","Re-enable Roblox network pause overlay"},function()
	NAStuff.NetworkPauseDisabled = false
	pcall(NAmanage.NASettingsSet, "networkPauseDisabled", false)
	NAmanage.setNetworkPauseBlocked(false)
	DoNotif("Network pause UI allowed", 3)
end)

cmd.add({"wallwalk"},{"wallwalk","Makes you walk on walls"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/WallWalk.lua") -- backup cause i don't trust pastebin
end)

hiddenGUIS = hiddenGUIS or {}
showPrev = showPrev or {}
NAStuff.TargetGuiHidePrev = NAStuff.TargetGuiHidePrev or {}
NAStuff.TargetGuiShowPrev = NAStuff.TargetGuiShowPrev or {}
NAStuff.HideCurrentGuiPrev = NAStuff.HideCurrentGuiPrev or {}

NAmanage.TargetGuiRoots = function()
	const roots = {}
	const seen = {}
	const function add(root)
		if typeof(root) == "Instance" and not seen[root] then
			seen[root] = true
			Insert(roots, root)
		end
	end
	const lp = Services.Players.LocalPlayer
	add(PlrGui)
	add(lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")))
	add(HUI)
	add(Services.CoreGui)
	return roots
end

NAmanage.TargetGuiIsUi = function(inst)
	if typeof(inst) ~= "Instance" then return false end
	if inst:IsA("GuiObject") then return true end
	local ok, isLayer = pcall(function()
		return inst:IsA("LayerCollector")
	end)
	return ok and isLayer == true
end

NAmanage.TargetGuiSetShown = function(inst, shown)
	if typeof(inst) ~= "Instance" then return false end
	if inst:IsA("GuiObject") and NAlib.isProperty(inst, "Visible") ~= nil then
		return NAlib.setProperty(inst, "Visible", shown == true)
	end
	if NAlib.isProperty(inst, "Enabled") ~= nil then
		return NAlib.setProperty(inst, "Enabled", shown == true)
	end
	return false
end

NAmanage.TargetGuiSaveState = function(store, inst)
	if type(store) ~= "table" or typeof(inst) ~= "Instance" or store[inst] then return end
	const state = {}
	const enabled = NAlib.isProperty(inst, "Enabled")
	const visible = NAlib.isProperty(inst, "Visible")
	if enabled ~= nil then state.enabled = enabled end
	if visible ~= nil then state.visible = visible end
	if state.enabled ~= nil or state.visible ~= nil then
		store[inst] = state
	end
end

NAmanage.TargetGuiRestore = function(store)
	local n = 0
	if type(store) ~= "table" then return n end
	for inst, state in store do
		if typeof(inst) == "Instance" and inst.Parent and type(state) == "table" then
			if state.enabled ~= nil then NAlib.setProperty(inst, "Enabled", state.enabled) end
			if state.visible ~= nil then NAlib.setProperty(inst, "Visible", state.visible) end
			n += 1
		end
		store[inst] = nil
	end
	return n
end

NAmanage.TargetGuiFind = __NA_SPLIT_LAZY("part-016.lua", 97202, 97889, 0, "NA-split/common/part-016.lua:3109")

NAmanage.TargetGuiCollectUi = function()
	const list = {}
	const added = {}
	const function add(inst)
		if NAmanage.TargetGuiIsUi(inst) and not added[inst] then
			added[inst] = true
			Insert(list, inst)
		end
	end
	for _, root in NAmanage.TargetGuiRoots() do
		add(root)
		for _, inst in NAmanage.QueryDescendants(root, "Instance") do
			add(inst)
		end
	end
	return list
end

NAmanage.HideCurrentGuiRoots = function()
	const roots = {}
	const seen = {}
	const function add(root)
		if typeof(root) == "Instance" and not seen[root] then
			seen[root] = true
			Insert(roots, root)
		end
	end
	const lp = Services.Players.LocalPlayer
	add(PlrGui)
	add(lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:FindFirstChild("PlayerGui")))
	return roots
end

NAmanage.HideCurrentGuiIsShown = __NA_SPLIT_LAZY("part-016.lua", 98713, 99561, 0, "NA-split/common/part-016.lua:3166")

NAmanage.HideCurrentGuiCollect = __NA_SPLIT_LAZY("part-016.lua", 99599, 100189, 0, "NA-split/common/part-016.lua:3207")

cmd.add({"hideguis"}, {"hideguis","Hides GUIs"}, function()
	for _, guiElement in NAmanage.QueryDescendants(PlrGui, "GuiObject") do
		if guiElement.Visible then
			guiElement.Visible = false
			if not Discover(hiddenGUIS, guiElement) then
				Insert(hiddenGUIS, guiElement)
			end
		end
	end
end)

cmd.add({"unhideguis"}, {"unhideguis","Restores GUIs hidden by hideguis"}, function()
	for _, guiElement in hiddenGUIS do
		if guiElement and guiElement.Parent then
			guiElement.Visible = true
		end
	end
	hiddenGUIS = {}
end)

cmd.add({"hidecurrentguis","hidecurrentgui","hidecguis","hcguis","hcgui","cguis","currentguis"}, {"hidecurrentguis","Hides only currently visible GUIs"}, function()
	const store = NAStuff.HideCurrentGuiPrev
	local changed = 0

	for _, inst in NAmanage.HideCurrentGuiCollect() do
		NAmanage.TargetGuiSaveState(store, inst)
		if NAmanage.TargetGuiSetShown(inst, false) then
			changed += 1
		end
	end

	DoNotif(("Hidden %d current GUI object(s)."):format(changed), 3, "Current GUIs")
end)

cmd.add({"unhidecurrentguis","unhidecurrentgui","unhidecguis","unhcguis","unhcgui","uncguis","restorecurrentguis","restorecguis"}, {"unhidecurrentguis","Restores GUIs hidden by hidecurrentguis"}, function()
	const n = NAmanage.TargetGuiRestore(NAStuff.HideCurrentGuiPrev)
	DoNotif(("Restored %d current GUI object(s)."):format(n), 2, "Current GUIs")
end)

cmd.add({"showguis"}, {"showguis","Enables every UI"}, function()
	for _, inst in NAmanage.QueryDescendants(PlrGui, "ScreenGui") do
		if not showPrev[inst] then showPrev[inst] = {enabled = inst.Enabled} end
		inst.Enabled = true
	end
	for _, inst in NAmanage.QueryDescendants(PlrGui, "GuiObject") do
		if not showPrev[inst] then showPrev[inst] = {visible = inst.Visible} else if showPrev[inst].visible == nil then showPrev[inst].visible = inst.Visible end end
		inst.Visible = true
	end
end)

cmd.add({"unshowguis"}, {"unshowguis","Restores UI states set by showguis"}, function()
	for inst, prev in showPrev do
		if inst and inst.Parent then
			if prev.enabled ~= nil and inst:IsA("ScreenGui") then inst.Enabled = prev.enabled end
			if prev.visible ~= nil and inst:IsA("GuiObject") then inst.Visible = prev.visible end
		end
		showPrev[inst] = nil
	end
end)

cmd.add({"hidetargetgui","hidegui"},{"hidetargetgui <name>","Hides a specific GUI by name"},__NA_SPLIT_LAZY("part-016.lua", 102577, 103207, 0, "NA-split/common/part-016.lua:3301"))

cmd.add({"unhidetargetgui","unhidegui"},{"unhidetargetgui","Restores GUIs hidden by hidetargetgui"},function()
	const n = NAmanage.TargetGuiRestore(NAStuff.TargetGuiHidePrev)
	DoNotif(("Restored %d hidden GUI object(s)."):format(n), 2, "Target GUI")
end)

cmd.add({"showtargetgui","onlygui"},{"showtargetgui <name>","Shows only a specific GUI by name"},__NA_SPLIT_LAZY("part-016.lua", 103571, 104623, 0, "NA-split/common/part-016.lua:3329"))

cmd.add({"unshowtargetgui","restoreguis"},{"unshowtargetgui","Restores GUI states changed by showtargetgui"},function()
	const n = NAmanage.TargetGuiRestore(NAStuff.TargetGuiShowPrev)
	DoNotif(("Restored %d GUI object(s)."):format(n), 2, "Target GUI")
end)

spinThingy = nil
spinPart = nil

cmd.add({"spin"}, {"spin {amount}", "Makes your character spin as fast as you want"}, __NA_SPLIT_LAZY("part-016.lua", 105014, 105880, 0, "NA-split/common/part-016.lua:3378"), true)

cmd.add({"unspin"}, {"unspin", "Makes your character unspin"}, function()
	Wait()

	if spinThingy then
		spinThingy:Destroy()
		spinThingy = nil
	end

	if spinPart then
		spinPart:Destroy()
		spinPart = nil
	end

	DebugNotif("Spin Disabled", 3)
end)

cmd.add({"notepad","npad"},{"notepad","integrated notepad"},function()
	if NAmanage.Notepad_Toggle then
		NAmanage.Notepad_Toggle()
	else
		DoNotif("Notepad UI unavailable.", 3)
	end
end)

cmd.add({"rc7"},{"rc7","RC7 Internal UI"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/rc%20sexy%207")
end)

cmd.add({"scriptviewer","viewscripts"},{"scriptviewer (viewscripts)","Can view scripts made by 0866"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/scriptviewer",true)
end)

cmd.add({"moduleeditor","moduletable","modulartable","mtable","mt"},{"moduleeditor","loads the module editor UI"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/ModuleEditor.lua")
end)

cmd.add({"upvalueeditor","upvaleditor","uveditor","upeditor","uve"},{"upvalueeditor","loads the upvalue editor UI"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/UpvalueEditor.lua")
end)

cmd.add({"hydroxide","hydro"},{"hydroxide (hydro)","executes hydroxide"},function()
	Spawn(function()
		Wait(0.85)
		const user = "ltseverydayyou"
		const repo = "uuuuuuu"
		const branch = "main"
		const repoPath = "Hydroxide"

		const function webImport(file)
			const url = ("https://raw.githubusercontent.com/%s/%s/%s/%s/%s.lua"):format(user, repo, branch, repoPath, file)
			return loadstring(NAmanage.HttpGetOrError(url, { timeout = 10 }), file..".luau")()
		end

		webImport("init")
		webImport("ui/main")
	end)
end)

cmd.add({"remotespy","simplespy","rspy"},{"remotespy (simplespy,rspy)","executes simplespy that supports both pc and mobile"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/SimpleSpyRework.luau")
end)

cmd.add({"cobaltspy","cobalt","cspy"},{"cobaltspy (cobalt,cspy)"},function()
	NAmanage.RunURL("https://gitlab.com/upio/cobalt/-/releases/permalink/latest/downloads/Cobalt.luau")
end)

cmd.add({"turtlespy","tspy"},{"turtlespy (tspy)","executes Turtle Spy that supports both pc and mobile"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/Turtle%20Spy.lua")
end)

cmd.add({"gravity","grav"},{"gravity <amount> (grav)","sets game gravity to whatever u want"},function(...)
	Services.Workspace.Gravity=(...)
end,true)

cmd.add({"fireclickdetectors","fcd","firecd"},{"fireclickdetectors (fcd,firecd)","Fires every ClickDetector in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 108647, 109564, 0, "NA-split/common/part-016.lua:3489"),true)

cmd.add({"fireclickdetectorsfind","fcdfind","firecdfind"},{"fireclickdetectorsfind <target> (fcdfind,firecdfind)","Fires ClickDetectors substring-matching [target] in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 109754, 110667, 0, "NA-split/common/part-016.lua:3519"),true)

cmd.add({"fireproximityprompts","fpp","firepp"},{"fireproximityprompts (fpp,firepp)","Fires every ProximityPrompt in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 110807, 111780, 0, "NA-split/common/part-016.lua:3549"),true)

cmd.add({"fireproximitypromptsfind","fppfind","fireppfind"},{"fireproximitypromptsfind <target> (fppfind,fireppfind)","Fires ProximityPrompts substring-matching [target] in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 111976, 112945, 0, "NA-split/common/part-016.lua:3582"),true)

cmd.add({"firetouchinterests","fti"},{"firetouchinterests (fti)","Fires every TouchInterest in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 113063, 114873, 0, "NA-split/common/part-016.lua:3615"),true)

cmd.add({"firetouchinterestsfind","ftifind","firetifind"},{"firetouchinterestsfind <target> (ftifind,firetifind)","Fires TouchInterests substring-matching [target] in Workspace"},__NA_SPLIT_LAZY("part-016.lua", 115063, 116853, 0, "NA-split/common/part-016.lua:3669"),true)

NAutil.parseInterval = function(defaultInterval, ...)
	const args = { ... }
	const n1 = tonumber(args[1])
	if n1 then
		return n1, (args[2] and Lower(Concat(args, " ", 2)) or nil)
	else
		return defaultInterval, (args[1] and Lower(Concat(args, " ", 1)) or nil)
	end
end

NAmanage.getAutoInteractDefaultInterval = function()
	return math.clamp(tonumber(NAStuff.AutoInteractDefaultInterval) or 0.1, 0, 1)
end

NAmanage.getAutoFireRemoteDefaultInterval = function()
	return math.clamp(tonumber(NAStuff.AutoFireRemoteDefaultInterval) or NAmanage.getAutoInteractDefaultInterval(), 0, 1)
end

promptPartCache = NAmanage.ensureWeakTable(nil, "k")
carPartCache = NAmanage.ensureWeakTable(nil, "k")
promptNamesCache = NAmanage.ensureWeakTable(nil, "k")
clickNamesCache = NAmanage.ensureWeakTable(nil, "k")
partNamesCache = NAmanage.ensureWeakTable(nil, "k")

NAindex.pruneCaches = function()
	NAmanage.pruneInstanceKeyMap(promptPartCache)
	NAmanage.pruneInstanceValueMap(promptPartCache)
	NAmanage.pruneInstanceKeyMap(carPartCache)
	NAmanage.pruneInstanceValueMap(carPartCache)
	NAmanage.pruneInstanceKeyMap(promptNamesCache)
	NAmanage.pruneInstanceKeyMap(clickNamesCache)
	NAmanage.pruneInstanceKeyMap(partNamesCache)
end

NAindex.lc = function(s)
	if s then
		return Lower(s)
	end
	return ""
end

NAindex.carPart = __NA_SPLIT_LAZY("part-016.lua", 118213, 119169, 0, "NA-split/common/part-016.lua:3761")

NAindex.getPromptPart = __NA_SPLIT_LAZY("part-016.lua", 119198, 120146, 0, "NA-split/common/part-016.lua:3805")

NAindex.namesForPrompt = __NA_SPLIT_LAZY("part-016.lua", 120176, 121131, 0, "NA-split/common/part-016.lua:3852")

NAindex.namesForClick = __NA_SPLIT_LAZY("part-016.lua", 121160, 121847, 0, "NA-split/common/part-016.lua:3897")

NAindex.namesForPart = function(part)
	if not part or not NAmanage.isLiveInstance(part) then
		if part then
			partNamesCache[part] = nil
		end
		return {}
	end
	const cached = partNamesCache[part]
	if cached then
		return cached
	end
	const names = {}
	Insert(names, NAindex.lc(part.Name))
	local m = part:FindFirstAncestorWhichIsA("Model")
	while m do
		Insert(names, NAindex.lc(m.Name))
		m = m:FindFirstAncestorWhichIsA("Model")
	end
	partNamesCache[part] = names
	return names
end

NAindex.matchAny = function(names, target)
	target = NAindex.lc(target)
	if not target or target == "" then
		return true
	end
	for i = 1, #names do
		if names[i] == target then
			return true
		end
	end
	return false
end

NAindex.matchAnyFind = function(names, target)
	target = NAindex.lc(target)
	if not target or target == "" then
		return true
	end
	for i = 1, #names do
		const n = names[i]
		if n == target or Find(n, target, 1, true) then
			return true
		end
	end
	return false
end

NAindex.promptTarget = function(pp)
	const part = NAindex.getPromptPart(pp)
	return part, part and part.Position or nil
end

NAindex.clickTarget = function(cd)
	const part = NAindex.carPart(cd.Parent or cd)
	return part, part and part.Position or nil
end

NAmanage.GotoInteractable = __NA_SPLIT_LAZY("part-016.lua", 123174, 126238, 0, "NA-split/common/part-016.lua:3989")

cmd.add({"proximitypromptgoto", "promptgoto", "ppgoto"}, {"proximitypromptgoto [name] (promptgoto, ppgoto)", "Teleports to the nearest ProximityPrompt part, optionally matching its name/object/action/parent/model"}, function(...)
	NAmanage.GotoInteractable("prompt", ...)
end, true)

cmd.add({"clickdetectorgoto", "clickgoto", "cdgoto"}, {"clickdetectorgoto [name] (clickgoto, cdgoto)", "Teleports to the nearest ClickDetector part, optionally matching its name/parent/model"}, function(...)
	NAmanage.GotoInteractable("click", ...)
end, true)

cmd.add({"touchinterestgoto", "touchgoto", "tigoto"}, {"touchinterestgoto [name] (touchgoto, tigoto)", "Teleports to the nearest TouchInterest part, optionally matching its name/parent/part/model"}, function(...)
	NAmanage.GotoInteractable("touch", ...)
end, true)

NAmanage.ClickTouchGetConfig = __NA_SPLIT_LAZY("part-016.lua", 127097, 127735, 0, "NA-split/common/part-016.lua:4096")

NAmanage.ClickTouchFindTouchForPart = function(part)
	if not (part and part:IsA("BasePart")) then
		return nil
	end
	if not (InstancesTbl and type(InstancesTbl.touch) == "table") then
		return nil
	end
	for _, ti in InstancesTbl.touch do
		if ti and ti.Parent then
			const touchPart = NAindex.carPart(ti.Parent)
			if touchPart == part then
				return ti, touchPart
			end
		end
	end
	return nil
end

NAmanage.ClickTouchName = function(ti, part)
	const names = {}
	if part and part.Name and part.Name ~= "" then
		Insert(names, part.Name)
	end
	const parent = part and part.Parent
	if parent and parent:IsA("Model") and parent.Name and parent.Name ~= "" then
		Insert(names, 1, parent.Name)
	end
	if ti and ti.Name and ti.Name ~= "" and ti.Name ~= "TouchInterest" then
		Insert(names, ti.Name)
	end
	if #names > 0 then
		return table.concat(names, " / ")
	end
	return "TouchTransmitter"
end

NAmanage.ClickTouchMouseRay = function(mouse)
	if not mouse then
		return nil
	end

	local okOrigin, origin = pcall(function()
		return mouse.Origin
	end)
	local okHit, hit = pcall(function()
		return mouse.Hit
	end)
	if not (okOrigin and typeof(origin) == "CFrame" and okHit and typeof(hit) == "CFrame") then
		return nil
	end

	const delta = hit.Position - origin.Position
	if delta.Magnitude <= 0.001 then
		return nil
	end
	return origin.Position, delta.Unit
end

NAmanage.ClickTouchOccludedByCollide = __NA_SPLIT_LAZY("part-016.lua", 129198, 130356, 0, "NA-split/common/part-016.lua:4171")

NAmanage.ClickTouchPickRaycast = __NA_SPLIT_LAZY("part-016.lua", 130394, 131637, 0, "NA-split/common/part-016.lua:4211")

NAmanage.ClickTouchPickInvisible = __NA_SPLIT_LAZY("part-016.lua", 131677, 133615, 0, "NA-split/common/part-016.lua:4250")

NAmanage.ClickTouchPickTarget = function(mouse, excludeList)
	NAindex.init()
	const cfg = NAmanage.ClickTouchGetConfig()
	local part, ti, result, mode = NAmanage.ClickTouchPickRaycast(mouse, excludeList, cfg)
	if part and ti then
		return part, ti, result, mode
	end
	if mode == "blocked" then
		return nil, nil, result, mode
	end
	return NAmanage.ClickTouchPickInvisible(mouse, excludeList, cfg)
end

NAmanage.ClickTouchFire = __NA_SPLIT_LAZY("part-016.lua", 134061, 134786, 0, "NA-split/common/part-016.lua:4314")

NAindex.inRangePrompt = function(pp, rootPos, extra)
	local part, pos = NAindex.promptTarget(pp)
	if not pos then
		return false, math.huge, part
	end
	const dist = (pos - rootPos).Magnitude
	const maxd = (pp.MaxActivationDistance or 0) + (extra or 0)
	return dist <= maxd, dist, part
end

NAindex.inRangeClick = function(cd, rootPos, extra)
	local part, pos = NAindex.clickTarget(cd)
	if not pos then
		return false, math.huge, part
	end
	const dist = (pos - rootPos).Magnitude
	const maxd = (cd.MaxActivationDistance or 0) + (extra or 0)
	return dist <= maxd, dist, part
end

NAindex.init = function(opts)
	if NAindex._init and not (opts and opts.force == true) then return end
	if NAmanage.ensureInteractionIndex then
		NAindex._init = true
		NAmanage.ensureInteractionIndex(opts)
	else
		NAindex._init = false
	end
end

NAsuppress._acquire = function(pp)
	const r = NAsuppress.ref[pp] or 0
	if r == 0 then
		NAsuppress.snap[pp] = pp.Enabled
		pp.Enabled = false
	end
	NAsuppress.ref[pp] = r + 1
end

NAsuppress._release = function(pp)
	local r = NAsuppress.ref[pp]
	if not r then return end
	r -= 1
	if r <= 0 then
		const prev = NAsuppress.snap[pp]
		if prev ~= nil and pp and pp.Parent then
			pp.Enabled = prev
		end
		NAsuppress.ref[pp] = nil
		NAsuppress.snap[pp] = nil
	else
		NAsuppress.ref[pp] = r
	end
end

NAsuppress.collectAndAcquire = function(centerPos, radius, allowSet)
	NAindex.init()
	const list = {}
	if InstancesTbl and type(InstancesTbl.proxy) == "table" then
		for _, p in InstancesTbl.proxy do
			if p and p.Parent and p.Enabled and not (allowSet and allowSet[p]) then
				local _, pos = NAindex.promptTarget(p)
				if pos and (pos - centerPos).Magnitude <= radius then
					NAsuppress._acquire(p)
					Insert(list, p)
				end
			end
		end
	end
	return list
end

NAsuppress.releaseList = function(list)
	for _, p in list do
		NAsuppress._release(p)
	end
end

NAjobs._tracked = NAjobs._tracked or {}
NAjobs._tracked.prompt = NAjobs._tracked.prompt or { list = {}, idx = {} }
NAjobs._tracked.click = NAjobs._tracked.click or { list = {}, idx = {} }
NAjobs._tracked.remote = NAjobs._tracked.remote or { list = {}, idx = {} }

NAjobs._trackedAdd = function(kind, inst)
	if not inst then
		return
	end
	const bucket = NAjobs._tracked[kind]
	if not bucket then
		return
	end
	if bucket.idx[inst] then
		return
	end
	const list = bucket.list
	const n = #list + 1
	list[n] = inst
	bucket.idx[inst] = n
end

NAjobs._trackedRemove = __NA_SPLIT_LAZY("part-016.lua", 137340, 138305, 0, "NA-split/common/part-016.lua:4443")

NAjobs._ensureTracked = __NA_SPLIT_LAZY("part-016.lua", 138334, 139840, 0, "NA-split/common/part-016.lua:4484")

NAjobs._isRemote = function(inst)
	return typeof(inst) == "Instance" and (inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("RemoteFunction"))
end

NAjobs._skipRemoteRoot = function(inst)
	const cg = Services.CoreGui
	if typeof(inst) ~= "Instance" or typeof(cg) ~= "Instance" then
		return false
	end
	if inst == cg then
		return true
	end
	local ok, res = pcall(function()
		return inst:IsDescendantOf(cg)
	end)
	return ok and res == true
end

NAjobs._ensureRemoteTracked = __NA_SPLIT_LAZY("part-016.lua", 140361, 141638, 0, "NA-split/common/part-016.lua:4549")

NAjobs._remoteFullName = function(r)
	local ok, res = pcall(function()
		return r:GetFullName()
	end)
	return ok and tostring(res or r.Name) or tostring(r and r.Name or "Remote")
end

NAjobs._fireRemote = __NA_SPLIT_LAZY("part-016.lua", 141855, 142438, 0, "NA-split/common/part-016.lua:4611")

NAjobs._resolvePromptPart = function(pp)
	if not (pp and pp.Parent) then
		return nil
	end
	const parent = pp.Parent
	if parent:IsA("Attachment") then
		const p = parent.Parent
		if p and p:IsA("BasePart") then
			return p
		end
	elseif parent:IsA("BasePart") then
		return parent
	end
	const model = pp:FindFirstAncestorWhichIsA("Model")
	if model then
		return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	end
	return pp:FindFirstAncestorWhichIsA("BasePart")
end

NAjobs._resolveClickPart = function(cd)
	if not (cd and cd.Parent) then
		return nil
	end
	const src = cd.Parent
	if src:IsA("BasePart") then
		return src
	end
	if src:IsA("Model") then
		return src.PrimaryPart or src:FindFirstChildWhichIsA("BasePart", true)
	end
	const model = cd:FindFirstAncestorWhichIsA("Model")
	if model then
		return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
	end
	return cd:FindFirstAncestorWhichIsA("BasePart")
end

NAjobs._collectNames = __NA_SPLIT_LAZY("part-016.lua", 143462, 144399, 0, "NA-split/common/part-016.lua:4674")

NAjobs._matchNames = function(matcher, names, target)
	if not target or target == "" then
		return true
	end
	return matcher(names, target)
end

NAjobs._claim = function(key)
	if not key then return true end
	if NAjobs._claimed[key] == NAjobs._frame then return false end
	NAjobs._claimed[key] = NAjobs._frame
	return true
end

NAjobs._restoreTouchDue = function()
	const now = time()
	for part, st in NAjobs._touchState do
		if st.moved and st.restoreAt and now >= st.restoreAt then
			if part and part.Parent then
				part.CFrame = st.orig
			end
			st.moved = false
			st.orig = nil
			st.restoreAt = nil
			NAjobs._touchState[part] = nil
		end
	end
end

NAjobs._effectiveInterval = function(job, zeroCount)
	const ivl = tonumber(job and job.interval) or 0
	if ivl > 0 then
		return ivl
	end
	const minIvl = math.max(0.01, tonumber(NAjobs._zeroMinInterval) or 0.03)
	const targetTPS = math.max(1, tonumber(NAjobs._zeroTargetTicksPerSecond) or 45)
	return math.max(minIvl, (tonumber(zeroCount) or 1) / targetTPS)
end

NAjobs._enqueue = function(job)
	const tail = (NAjobs._qTail or 0) + 1
	NAjobs._qTail = tail
	NAjobs._q[tail] = job
end

NAjobs._dequeue = function()
	local head = NAjobs._qHead or 1
	const tail = NAjobs._qTail or 0
	if head > tail then
		return nil
	end
	const job = NAjobs._q[head]
	NAjobs._q[head] = nil
	head += 1
	if head > tail then
		NAjobs._qHead = 1
		NAjobs._qTail = 0
	else
		NAjobs._qHead = head
	end
	return job
end

NAjobs._buildTargetPlan = function(dueJobs)
	const plan = {
		all = false,
		exact = {},
		findList = {},
	}
	const findSeen = {}
	for i = 1, #dueJobs do
		const job = dueJobs[i]
		const target = job and job.target
		if not target or target == "" then
			plan.all = true
		elseif job.useFind then
			if not findSeen[target] then
				findSeen[target] = true
				Insert(plan.findList, target)
			end
		else
			plan.exact[target] = true
		end
	end
	return plan
end

NAjobs._matchesTargetPlan = function(names, plan)
	if plan.all then
		return true
	end
	for i = 1, #names do
		if plan.exact[names[i]] then
			return true
		end
	end
	const findList = plan.findList
	for i = 1, #findList do
		const target = findList[i]
		for j = 1, #names do
			const name = names[j]
			if name == target or Find(name, target, 1, true) then
				return true
			end
		end
	end
	return false
end

NAjobs._batchInterval = function(dueJobs, zeroCount, floor)
	local minInterval = nil
	for i = 1, #dueJobs do
		const job = dueJobs[i]
		if job and NAjobs.jobs[job.id] == job then
			const ivl = NAjobs._effectiveInterval(job, zeroCount)
			if not minInterval or ivl < minInterval then
				minInterval = ivl
			end
		end
	end
	if not minInterval then
		minInterval = 0.1
	end
	const minFloor = tonumber(floor) or 0
	if minInterval < minFloor then
		minInterval = minFloor
	end
	return minInterval
end

NAjobs._canRefire = function(lastMap, inst, now, cooldown)
	if type(lastMap) ~= "table" or not inst then
		return true
	end
	const cd = tonumber(cooldown) or 0
	if cd <= 0 then
		return true
	end
	const last = tonumber(lastMap[inst]) or 0
	return (now - last) >= cd
end

NAjobs._promptFireBusy = NAmanage.ensureWeakKeyTable(nil)
NAjobs._promptUnblockBusy = NAmanage.ensureWeakKeyTable(nil)

NAjobs._promptInteractionContainer = function(inst)
	if not (inst and inst.Parent) then
		return nil
	end
	local node = inst.Parent
	for _ = 1, 6 do
		if not node then
			break
		end
		if node:IsA("Model") then
			return node
		end
		node = node.Parent
	end
	return inst.Parent
end

NAjobs._promptCoveredByActiveJob = __NA_SPLIT_LAZY("part-016.lua", 148098, 148624, 0, "NA-split/common/part-016.lua:4885")

NAjobs._snapshotContainerPrompts = function(container, ignore)
	const snapshot = NAmanage.ensureWeakKeyTable(nil)
	if not (container and container.Parent) then
		return snapshot
	end
	for _, pp in NAmanage.QueryDescendants(container, "ProximityPrompt") do
		if pp ~= ignore and pp.Parent then
			snapshot[pp] = pp.Enabled == true
		end
	end
	return snapshot
end

NAjobs._dispatchPromptUnblocker = function(inst)
	if not (inst and inst.Parent and inst.Enabled) then
		return false
	end
	local busyMap = NAjobs._promptUnblockBusy
	if type(busyMap) ~= "table" then
		busyMap = NAmanage.ensureWeakKeyTable(nil)
		NAjobs._promptUnblockBusy = busyMap
	end
	if busyMap[inst] or (NAjobs._promptFireBusy and NAjobs._promptFireBusy[inst]) then
		return false
	end
	busyMap[inst] = true
	Spawn(function()
		pcall(fireproximityprompt, inst)
		busyMap[inst] = nil
	end)
	return true
end

NAjobs._watchPromptBlocker = __NA_SPLIT_LAZY("part-016.lua", 149566, 150140, 0, "NA-split/common/part-016.lua:4938")

NAjobs._dispatchPromptFire = __NA_SPLIT_LAZY("part-016.lua", 150174, 150863, 0, "NA-split/common/part-016.lua:4961")

NAjobs._runPromptBatch = __NA_SPLIT_LAZY("part-016.lua", 150893, 153347, 0, "NA-split/common/part-016.lua:4987")

NAjobs._runClickBatch = __NA_SPLIT_LAZY("part-016.lua", 153376, 155802, 0, "NA-split/common/part-016.lua:5062")


NAjobs._runRemoteBatch = __NA_SPLIT_LAZY("part-016.lua", 155834, 157828, 0, "NA-split/common/part-016.lua:5140")

NAjobs._jobMethod = function(job)
	if not job then
		return NAmanage.GetAutoFireDefaultMethod("prompt")
	end
	return NAmanage.SanitizeLoopMethod(job.method or NAmanage.GetAutoFireDefaultMethod(job.kind))
end

NAjobs._batchNextFor = function(kind, method)
	NAjobs._batchNext = type(NAjobs._batchNext) == "table" and NAjobs._batchNext or {}
	NAjobs._batchNext[kind] = type(NAjobs._batchNext[kind]) == "table" and NAjobs._batchNext[kind] or {}
	return NAjobs._batchNext[kind], NAmanage.SanitizeLoopMethod(method or "PostSimulation")
end

NAjobs._runStep = __NA_SPLIT_LAZY("part-016.lua", 158399, 161502, 0, "NA-split/common/part-016.lua:5221")

NAjobs._sigKey = function(method)
	return "NAjobs_stp_"..NAmanage.SanitizeLoopMethod(method or "PostSimulation")
end

NAjobs._activeMethods = function()
	const methods = {}
	for _, job in NAjobs.jobs do
		if job then
			methods[NAjobs._jobMethod(job)] = true
		end
	end
	return methods
end

NAjobs._connectMethod = __NA_SPLIT_LAZY("part-016.lua", 161836, 163092, 0, "NA-split/common/part-016.lua:5336")

NAjobs._schedule = function()
	NAjobs.hb = type(NAjobs.hb) == "table" and NAjobs.hb or {}
	const active = NAjobs._activeMethods()
	for method in NAjobs.hb do
		if not active[method] then
			NAlib.disconnect(NAjobs._sigKey(method))
			NAjobs.hb[method] = nil
			if type(NAjobs._accum) == "table" then
				NAjobs._accum[method] = nil
			end
		end
	end
	for method in active do
		NAjobs._connectMethod(method)
	end
end

NAjobs._reschedule = function()
	if type(NAjobs.hb) == "table" then
		for method in NAjobs.hb do
			NAlib.disconnect(NAjobs._sigKey(method))
		end
	end
	NAjobs.hb = {}
	NAjobs._accum = {}
	NAjobs._batchNext = { prompt = {}, click = {}, remote = {} }
	NAjobs._schedule()
end

NAjobs._maybeStop = __NA_SPLIT_LAZY("part-016.lua", 163838, 164569, 0, "NA-split/common/part-016.lua:5410")

NAjobs._findExisting = function(kind, target, useFind)
	const findMode = useFind and true or false
	for id, job in NAjobs.jobs do
		if job.kind == kind and (job.target or nil) == target and (job.useFind and true or false) == findMode then
			return id, job
		end
	end
	return nil
end

NAjobs._nextIdForKind = function(kind)
	const used = {}
	for id, job in NAjobs.jobs do
		if job.kind == kind then
			const n = tonumber(tostring(id):match("^"..kind.."#(%d+)$"))
			if n then used[n] = true end
		end
	end
	local i = 1
	while used[i] do i += 1 end
	return kind.."#"..tostring(i)
end

NAjobs.start = __NA_SPLIT_LAZY("part-016.lua", 165196, 171074, 0, "NA-split/common/part-016.lua:5462")

NAjobs._restoreAllTouch = function()
	for part, st in NAjobs._touchState do
		if st.moved and st.orig and part and part.Parent then
			part.CFrame = st.orig
		end
		NAjobs._touchState[part] = nil
	end
end

NAjobs.stopByKind = function(kind)
	for id, job in NAjobs.jobs do
		if job.kind == kind then NAjobs.jobs[id] = nil end
	end
	if kind == "touch" then NAjobs._restoreAllTouch() end
	NAjobs._maybeStop()
end

NAjobs.stopById = function(id)
	const job = NAjobs.jobs[id]
	if not job then return end
	NAjobs.jobs[id] = nil
	if job.kind == "touch" then NAjobs._restoreAllTouch() end
	NAjobs._maybeStop()
end

NAjobs.stopAll = function()
	for id in NAjobs.jobs do NAjobs.jobs[id] = nil end
	NAjobs._restoreAllTouch()
	NAjobs._maybeStop()
end

NAjobs.setAutoIntervalLink = function(id, linked)
	const job = NAjobs.jobs[id]
	if not job then
		return false
	end
	job.autoIntervalLinked = linked == true
	return true
end

NAjobs.applyLinkedAutoInteractInterval = function(interval)
	const n = tonumber(interval)
	if not n then
		return 0
	end
	const ivl = math.max(0, n)
	local changed = 0
	for _, job in NAjobs.jobs do
		if job and (job.kind == "prompt" or job.kind == "click" or job.kind == "touch") and job.autoIntervalLinked == true then
			job.interval = ivl
			job.next = time()
			changed += 1
		end
	end
	return changed
end

NAjobs.applyLinkedAutoFireRemoteInterval = function(interval)
	const n = tonumber(interval)
	if not n then
		return 0
	end
	const ivl = math.max(0, n)
	local changed = 0
	for _, job in NAjobs.jobs do
		if job and job.kind == "remote" and job.autoIntervalLinked == true then
			job.interval = ivl
			job.next = time()
			changed += 1
		end
	end
	return changed
end

NAmanage._sortedJobs = __NA_SPLIT_LAZY("part-016.lua", 172867, 173384, 0, "NA-split/common/part-016.lua:5723")

buildStopWindow = __NA_SPLIT_LAZY("part-016.lua", 173389, 174143, 173413, "NA-split/common/part-016.lua:5742")

NAmanage._windowStopKind=function(kind, titleText)
	buildStopWindow(kind, titleText, false)
end

NAmanage._windowStopKindFind=function(kind, titleText)
	buildStopWindow(kind, titleText, true)
end

cmd.add({"autofireproxi","afp"},{"autofireproxi <interval> [target]","Automatically fires ProximityPrompts matching [target] every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 174506, 175182, 0, "NA-split/common/part-016.lua:5780"), true)

cmd.add({"autofireproxifind","afpfind"},{"autofireproxifind <interval> [target]","Automatically fires ProximityPrompts matching [target] using substring matching every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 175384, 176074, 0, "NA-split/common/part-016.lua:5797"), true)

cmd.add({"autofireclick","afc"},{"autofireclick <interval> [target]","Automatically fires ClickDetectors matching [target] every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 176237, 176912, 0, "NA-split/common/part-016.lua:5814"), true)

cmd.add({"autofireclickfind","afcfind"},{"autofireclickfind <interval> [target]","Automatically fires ClickDetectors matching [target] using substring matching every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 177112, 177801, 0, "NA-split/common/part-016.lua:5831"), true)

cmd.add({"autotouch","at"},{"autotouch <interval> [target]","Automatically fires TouchInterests on parts matching [target] every <interval> seconds"}, function(...)
	const args = {...}
	const useDefaultInterval = args[1] == nil or not tonumber(args[1])
	local interval, target = NAutil.parseInterval(NAmanage.getAutoInteractDefaultInterval(), ...)
	local id, reused = NAjobs.start("touch", interval, target)
	NAjobs.setAutoIntervalLink(id, useDefaultInterval)
	const action = reused and "updated" or "started"
	DebugNotif(target and ("at %s (%s) → %s"):format(action, target, id) or ("at %s → %s"):format(action, id), 2)
end, true)

cmd.add({"autotouchfind","atfind"},{"autotouchfind <interval> [target]","Automatically fires TouchInterests on parts matching [target] using substring matching every <interval> seconds"}, function(...)
	const args = {...}
	const useDefaultInterval = args[1] == nil or not tonumber(args[1])
	local interval, target = NAutil.parseInterval(NAmanage.getAutoInteractDefaultInterval(), ...)
	local id, reused = NAjobs.start("touch", interval, target, true)
	NAjobs.setAutoIntervalLink(id, useDefaultInterval)
	const action = reused and "updated" or "started"
	DebugNotif(target and ("atfind %s (%s) → %s"):format(action, target, id) or ("atfind %s → %s"):format(action, id), 2)
end, true)

cmd.add({"autofireremote","afr"},{"autofireremote <interval> [target]","Automatically fires remotes matching [target] every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 179304, 179982, 0, "NA-split/common/part-016.lua:5868"), true)

cmd.add({"autofireremotefind","afrfind"},{"autofireremotefind <interval> [target]","Automatically fires remotes matching [target] using substring matching every <interval> seconds"}, __NA_SPLIT_LAZY("part-016.lua", 180177, 180869, 0, "NA-split/common/part-016.lua:5885"), true)

cmd.add({"unautofireproxi","uafp"},{"unautofireproxi (uafp)","Stops all AutoFireProxi loops"}, function()
	NAmanage._windowStopKind("prompt","AutoFireProxi Jobs")
end)

cmd.add({"unautofireclick","uafc"},{"unautofireclick (uafc)","Stops all AutoFireClick loops"}, function()
	NAmanage._windowStopKind("click","AutoFireClick Jobs")
end)

cmd.add({"unautotouch","uat"},{"unautotouch (uat)","Stops all AutoTouch loops"}, function()
	NAmanage._windowStopKind("touch","AutoTouch Jobs")
end)

cmd.add({"unautofireremote","uafr"},{"unautofireremote (uafr)","Stops all AutoFireRemote loops"}, function()
	NAmanage._windowStopKind("remote","AutoFireRemote Jobs")
end)

cmd.add({"unautotouchfind","uatfind"},{"unautotouchfind (uatfind)","Stops substring-matching AutoTouch loops"}, function()
	NAmanage._windowStopKindFind("touch","AutoTouchFind Jobs")
end)

cmd.add({"unautofireproxifind","uafpfind"},{"unautofireproxifind (uafpfind)","Stops substring-matching AutoFireProxi loops"}, function()
	NAmanage._windowStopKindFind("prompt","AutoFireProxiFind Jobs")
end)

cmd.add({"unautofireclickfind","uafcfind"},{"unautofireclickfind (uafcfind)","Stops substring-matching AutoFireClick loops"}, function()
	NAmanage._windowStopKindFind("click","AutoFireClickFind Jobs")
end)

cmd.add({"unautofireremotefind","uafrfind"},{"unautofireremotefind (uafrfind)","Stops substring-matching AutoFireRemote loops"}, function()
	NAmanage._windowStopKindFind("remote","AutoFireRemoteFind Jobs")
end)

cmd.add({"noclickdetectorlimits","nocdlimits","removecdlimits"},{"noclickdetectorlimits <limit> (nocdlimits,removecdlimits)","Sets all click detectors MaxActivationDistance to math.huge"},function(...)
	const limit = (...) or math.huge
	NAindex.init()
	for _,v in InstancesTbl.click do
		v.MaxActivationDistance = limit
	end
end,true)

cmd.add({"noproximitypromptlimits","nopplimits","removepplimits"},{"noproximitypromptlimits <limit> (nopplimits,removepplimits)","Sets all proximity prompts MaxActivationDistance to math.huge"},function(...)
	const limit = (...) or math.huge
	NAindex.init()
	for _,v in InstancesTbl.proxy do
		v.MaxActivationDistance = limit
	end
end,true)

NAStuff.instantProximityPrompts = type(NAStuff.instantProximityPrompts) == "table" and NAStuff.instantProximityPrompts or {}
NAStuff.instantProximityPrompts.active = NAStuff.instantProximityPrompts.active == true
NAStuff.instantProximityPrompts.prompts = NAmanage.ensureWeakKeyTable(NAStuff.instantProximityPrompts.prompts)
NAStuff.fastProximityPrompts = type(NAStuff.fastProximityPrompts) == "table" and NAStuff.fastProximityPrompts or {}
NAStuff.fastProximityPrompts.active = NAStuff.fastProximityPrompts.active == true
NAStuff.fastProximityPrompts.multiplier = math.max(tonumber(NAStuff.fastProximityPrompts.multiplier) or 2, 0.01)
NAStuff.fastProximityPrompts.prompts = NAmanage.ensureWeakKeyTable(NAStuff.fastProximityPrompts.prompts)

NAmanage.InstantProximityPromptsTrack = __NA_SPLIT_LAZY("part-016.lua", 183872, 184839, 0, "NA-split/common/part-016.lua:5958")

NAmanage.InstantProximityPromptsUntrack = function(pp, restore)
	const state = NAStuff.instantProximityPrompts
	const record = state.prompts[pp]
	if not record then
		return
	end
	state.prompts[pp] = nil
	record.connection = NAmanage.tryDisconnect(record.connection)
	if restore == true and typeof(pp) == "Instance" and pp:IsA("ProximityPrompt") then
		pcall(function()
			pp.HoldDuration = record.restore
		end)
	end
end

NAmanage.InstantProximityPromptsDisable = function()
	const state = NAStuff.instantProximityPrompts
	state.active = false
	NAlib.disconnect("instantpp")
	NAmanage.clrWsH("instantpp_duration")
	const prompts = {}
	for pp in state.prompts do
		prompts[#prompts + 1] = pp
	end
	for i = 1, #prompts do
		NAmanage.InstantProximityPromptsUntrack(prompts[i], true)
	end
end

NAmanage.FastProximityPromptsTrack = __NA_SPLIT_LAZY("part-016.lua", 185701, 187038, 0, "NA-split/common/part-016.lua:6027")
