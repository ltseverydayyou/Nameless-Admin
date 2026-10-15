NAmanage.RewindCreateMobileButton = __NA_SPLIT_LAZY("part-011.lua", 37, 1321, 0, "NA-split/common/part-011.lua:1")

NAmanage.RewindClearHistory = function()
	const state = NAmanage.RewindState()
	if type(state.History) == "table" then
		table.clear(state.History)
	else
		state.History = {}
	end
end

NAmanage.RewindSetAnimate = __NA_SPLIT_LAZY("part-011.lua", 1548, 2302, 0, "NA-split/common/part-011.lua:60")

NAmanage.RewindStopPlayback = function(char, hum)
	const state = NAmanage.RewindState()
	state.IsRewinding = false
	NAmanage.RewindSetAnimate(char or getChar(), false)
	if hum then
		local ok, tracks = pcall(function()
			return hum:GetPlayingAnimationTracks()
		end)
		if ok and type(tracks) == "table" then
			for _, track in tracks do
				pcall(function()
					track:AdjustSpeed(1)
				end)
				pcall(function()
					track:Stop(0.1)
				end)
			end
		end
	end
end

NAmanage.RewindCaptureAnimations = __NA_SPLIT_LAZY("part-011.lua", 2831, 3377, 0, "NA-split/common/part-011.lua:113")

NAmanage.RewindApplySnapshot = __NA_SPLIT_LAZY("part-011.lua", 3413, 4797, 0, "NA-split/common/part-011.lua:140")

NAmanage.RewindStep = __NA_SPLIT_LAZY("part-011.lua", 4824, 7147, 0, "NA-split/common/part-011.lua:196")

NAmanage.RewindStart = __NA_SPLIT_LAZY("part-011.lua", 7175, 8010, 0, "NA-split/common/part-011.lua:288")

NAmanage.RewindStop = function(showNotif)
	const state = NAmanage.RewindState()
	state.Enabled = false
	NAmanage.RewindSetMobileActive(false)
	NAmanage.RewindStopPlayback(getChar(), getHum())
	NAmanage.RewindClearHistory()
	NAmanage.RewindDestroyMobileButton()
	NAlib.disconnect("NARewind")
	if showNotif ~= false then
		DebugNotif("Rewind disabled.", 3, "Rewind")
	end
end

cmd.add({"rewind"}, {"rewind [seconds]", "Enable rewind with hold-R on PC or a draggable mobile button"}, function(secondsArg)
	NAmanage.RewindStart(secondsArg)
end)

cmd.add({"unrewind", "stoprewind"}, {"unrewind (stoprewind)", "Disable rewind and clear its saved frames"}, function()
	NAmanage.RewindStop(true)
end)

cmd.add({"rewindspeed"}, {"rewindspeed <frames>", "Set rewind frames skipped per heartbeat"}, function(speedArg)
	const speed = tonumber(speedArg)
	if not speed then
		DoNotif("Usage: rewindspeed <1-60>", 3, "Rewind")
		return
	end
	const state = NAmanage.RewindState()
	state.Speed = math.max(1, math.min(60, math.floor(speed)))
	DebugNotif(("Rewind speed set to %dx."):format(state.Speed), 3, "Rewind")
end, true)

cmd.add({"rewindtime", "rewindseconds"}, {"rewindtime <seconds>", "Set how many seconds rewind stores"}, function(secondsArg)
	const seconds = tonumber(secondsArg)
	if not seconds then
		DoNotif("Usage: rewindtime <1-600>", 3, "Rewind")
		return
	end
	const state = NAmanage.RewindState()
	state.Seconds = math.max(1, math.min(600, math.floor(seconds)))
	NAmanage.RewindClearHistory()
	DebugNotif(("Rewind capture set to %d seconds."):format(state.Seconds), 3, "Rewind")
end, true)

NAStuff.WFCP = NAStuff.WFCP or {
	MouseUnlocked = false;
	AccessoriesHidden = false;
	AccessoryOriginals = {};
	RearViewActive = false;
	PrevMouseLock = nil;
	PrevMinZoom = nil;
	PrevMovementMode = nil;
	WMActive = false;
	WMYaw = 0;
	WMPitch = 0;
	WMCurrentZ = -0.1;
	PrevCameraType = nil;
	PrevMouseBehavior = nil;
	PrevMouseIconEnabled = nil;
	LastHead = nil;
	HeadOriginalLTM = nil;
}

NAmanage.WFCPState = __NA_SPLIT_LAZY("part-011.lua", 10083, 10791, 0, "NA-split/common/part-011.lua:372")

NAmanage.WFCPLocalPlayer = function()
	return LocalPlayer or Player or (Services.Players and Services.Players.LocalPlayer) or nil
end

NAmanage.WFCPGetCamera = function()
	return Services.Workspace and Services.Workspace.CurrentCamera or camera
end

NAmanage.WFCPSafeSet = function(inst, prop, value)
	if typeof(inst) ~= "Instance" then
		return false
	end
	local okCurrent, current = pcall(function()
		return inst[prop]
	end)
	if okCurrent and current == value then
		return true
	end
	const ok = pcall(function()
		inst[prop] = value
	end)
	return ok == true
end

NAmanage.WFCPSetMouseBehavior = function(value)
	if not Services.UserInputService then
		return false
	end
	local okCurrent, current = pcall(function()
		return Services.UserInputService.MouseBehavior
	end)
	if okCurrent and current == value then
		return true
	end
	const ok = pcall(function()
		Services.UserInputService.MouseBehavior = value
	end)
	return ok == true
end

NAmanage.WFCPForEachAccessoryPart = function(char, callback)
	if typeof(char) ~= "Instance" or type(callback) ~= "function" then
		return
	end
	for _, item in char:GetChildren() do
		if item:IsA("Accessory") then
			const handle = item:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				callback(handle)
			end
			for _, desc in NAmanage.QueryDescendants(item, "BasePart") do
				if desc ~= handle then
					callback(desc)
				end
			end
		end
	end
end

NAmanage.WFCPSetAccessoryPartHidden = __NA_SPLIT_LAZY("part-011.lua", 12312, 13347, 0, "NA-split/common/part-011.lua:453")

NAmanage.WFCPAccessoriesStep = function()
	const state = NAmanage.WFCPState()
	if state.AccessoriesHidden ~= true then
		NAlib.disconnect("NAWFCPAccessories")
		return
	end
	const char = getChar()
	if not char then
		return
	end
	NAmanage.WFCPForEachAccessoryPart(char, function(part)
		NAmanage.WFCPSetAccessoryPartHidden(part, true)
	end)
end

NAmanage.WFCPRestoreAccessories = function()
	const state = NAmanage.WFCPState()
	const originals = state.AccessoryOriginals
	if type(originals) ~= "table" then
		return
	end
	for part in originals do
		NAmanage.WFCPSetAccessoryPartHidden(part, false)
	end
end

NAmanage.WFCPSetAccessoriesHidden = __NA_SPLIT_LAZY("part-011.lua", 14022, 14658, 0, "NA-split/common/part-011.lua:515")

NAmanage.WFCPCameraFlip180 = __NA_SPLIT_LAZY("part-011.lua", 14692, 15222, 0, "NA-split/common/part-011.lua:537")

NAmanage.WFCPStopRearView = __NA_SPLIT_LAZY("part-011.lua", 15255, 16192, 0, "NA-split/common/part-011.lua:557")

NAmanage.WFCPRearViewStep = __NA_SPLIT_LAZY("part-011.lua", 16225, 17606, 0, "NA-split/common/part-011.lua:593")

NAmanage.WFCPStartRearView = __NA_SPLIT_LAZY("part-011.lua", 17640, 18453, 0, "NA-split/common/part-011.lua:638")

NAmanage.WFCPRestoreWorldModelHead = function()
	const state = NAmanage.WFCPState()
	const head = state.LastHead
	if typeof(head) == "Instance" and head:IsA("BasePart") then
		local restore = state.HeadOriginalLTM
		if restore == nil then
			restore = 0
		end
		NAmanage.WFCPSafeSet(head, "LocalTransparencyModifier", restore)
	end
	state.LastHead = nil
	state.HeadOriginalLTM = nil
end

NAmanage.WFCPStopWorldModelFP = __NA_SPLIT_LAZY("part-011.lua", 18892, 20005, 0, "NA-split/common/part-011.lua:681")

NAmanage.WFCPWorldModelFPStep = __NA_SPLIT_LAZY("part-011.lua", 20042, 22494, 0, "NA-split/common/part-011.lua:718")

NAmanage.WFCPStartWorldModelFP = __NA_SPLIT_LAZY("part-011.lua", 22532, 23555, 0, "NA-split/common/part-011.lua:794")

NAmanage.WFCPFrontViewReset = __NA_SPLIT_LAZY("part-011.lua", 23590, 24610, 0, "NA-split/common/part-011.lua:830")

cmd.add({"freemouse", "togglefreemouse", "wfcpfreemouse"}, {"freemouse", "Toggle cursor unlock while world model first person is active"}, function()
	const state = NAmanage.WFCPState()
	state.MouseUnlocked = not state.MouseUnlocked
	if state.MouseUnlocked then
		NAmanage.WFCPSetMouseBehavior(Enum.MouseBehavior.Default)
	end
	DebugNotif("WFCP free mouse "..(state.MouseUnlocked and "enabled." or "disabled."), 3, "WFCP")
end)

cmd.add({"hideacc", "accessories"}, {"hideacc (accessories)", "Hide or restore local accessory parts"}, function()
	const state = NAmanage.WFCPState()
	NAmanage.WFCPSetAccessoriesHidden(not state.AccessoriesHidden, true)
end)

cmd.add({"backview", "rearview", "rear", "f5"}, {"backview (rearview, rear, f5)", "Flip the camera behind you and invert movement controls"}, function()
	const state = NAmanage.WFCPState()
	if state.RearViewActive then
		NAmanage.WFCPStopRearView(true, true)
	else
		NAmanage.WFCPStartRearView()
	end
end)

cmd.add({"worldmodelfp", "wfcpfp", "realfirstperson", "fpmodel"}, {"worldmodelfp (wfcpfp, realfirstperson, fpmodel)", "WFCP world-model first person camera"}, function()
	const state = NAmanage.WFCPState()
	if state.WMActive then
		NAmanage.WFCPStopWorldModelFP(true)
	else
		NAmanage.WFCPStartWorldModelFP()
	end
end)

cmd.add({"frontview", "resetcam"}, {"frontview (resetcam)", "Reset WFCP camera state and return to a normal front view"}, function()
	NAmanage.WFCPFrontViewReset()
end)

cmd.add({"deletevelocity", "dv", "removevelocity", "removeforces"}, {"deletevelocity (dv, removevelocity, removeforces)", "removes any velocity/force instanceson your character"}, function()
	for _, className in { "BodyVelocity", "BodyGyro", "RocketPropulsion", "BodyThrust", "BodyAngularVelocity", "AngularVelocity", "BodyForce", "VectorForce", "LineForce" } do
		for _, vel in NAmanage.QueryDescendants(LocalPlayer.Character, className) do
			vel:Destroy()
		end
	end
end)

--Mobile Commands for the screen
if IsOnMobile then
	originalIO.setScreenOrientation=function(target)
		if target == "Default" then
			PlrGui.ScreenOrientation = Services.StarterGui.ScreenOrientation
			return "Default"
		end
		if typeof(target) == "EnumItem" then
			PlrGui.ScreenOrientation = target
			return target.Name
		end
	end

	originalIO.screenOrientationButtons=function()
		const buttons = {}
		Insert(buttons, {
			Text = "Default",
			Callback = function()
				originalIO.setScreenOrientation("Default")
			end
		})
		for _, so in Enum.ScreenOrientation:GetEnumItems() do
			Insert(buttons, {
				Text = so.Name,
				Callback = function()
					originalIO.setScreenOrientation(so)
				end
			})
		end
		return buttons
	end

	originalIO.screenOrientationCommand=__NA_SPLIT_LAZY("part-011.lua", 27394, 28354, 0, "NA-split/common/part-011.lua:942")

	cmd.add({"screenorientation","screenorient","scrorientation","scrorient","screenrotation","scrrotation","scrrot","so"},{"screenorientation [type]","Manage ScreenOrientation"},originalIO.screenOrientationCommand)

	cmd.add({"sensorrotationscreen","sensorscreen","senscreen"},{"sensorrotationscreen","Changes ScreenOrientation to Sensor"},function()
		originalIO.screenOrientationCommand("Sensor")
	end)

	cmd.add({"landscaperotationscreen","landscapescreen","landscreen"},{"landscaperotationscreen","Changes ScreenOrientation to Landscape Sensor"},function()
		originalIO.screenOrientationCommand("LandscapeSensor")
	end)

	cmd.add({"portraitrotationscreen","portraitscreen","portscreen"},{"portraitrotationscreen","Changes ScreenOrientation to Portrait"},function()
		originalIO.screenOrientationCommand("Portrait")
	end)

	cmd.add({"defaultrotationscreen","defaultrotaionscreen","defaultscreen","defscreen"},{"defaultrotationscreen","Changes ScreenOrientation to Default"},function()
		originalIO.screenOrientationCommand("Default")
	end)
end

NAmanage.NACommandCount=__NA_SPLIT_LAZY("part-011.lua", 29448, 30422, 0, "NA-split/common/part-011.lua:1001")

cmd.add({"commandcount","cc"},{"commandcount (cc)","Counts how many commands NA has"},__NA_SPLIT_LAZY("part-011.lua", 30513, 31166, 0, "NA-split/common/part-011.lua:1039"))

cmd.add({"flyfling","ff"}, {"flyfling (ff)", "makes you fly and fling"}, function()
	cmd.run({"unwalkfling"})
	cmd.run({"unvfly", ''})
	cmd.run({"walkfling"})
	cmd.run({"vfly"})
end)

cmd.add({"unflyfling","unff"}, {"unflyfling (unff)", "stops fly and fling"}, function()
	cmd.run({"unwalkfling"})
	cmd.run({"unvfly", ''})
end)

hiddenfling = false
hiddenflingspeed = hiddenflingspeed or 10000

NAmanage.ParseFlingSpeed = NAmanage.ParseFlingSpeed or function(value)
	local speed = tonumber(value)
	if not flingManager.IsFiniteNumber(speed) or speed <= 0 then
		speed = 10000
	end
	return math.clamp(speed, 1, 1000000000)
end

NAmanage.WalkFlingBurst = __NA_SPLIT_LAZY("part-011.lua", 31847, 32515, 0, "NA-split/common/part-011.lua:1082")

cmd.add({"walkfling","wfling","wf"},{"walkfling (wfling,wf) <speed>","probably the best fling lol"},__NA_SPLIT_LAZY("part-011.lua", 32620, 33213, 0, "NA-split/common/part-011.lua:1111"))

cmd.add({"unwalkfling","unwfling","unwf"},{"unwalkfling (unwfling,unwf)","stop the walkfling command"},function()
	if not hiddenfling then return end

	DebugNotif("Walkfling disabled",2)
	hiddenfling = false

	NAlib.disconnect("walkflinger")
end)

touchfling = false
NAStuff.TouchFling = NAStuff.TouchFling or {
	busy = false;
	range = 3.35;
	speed = 10000;
	dirs = {};
	origins = {};
	ignore = {};
	params = nil;
}

NAmanage.TouchFlingFilterType = NAmanage.TouchFlingFilterType or function()
	local ok, item = pcall(function()
		return Enum.RaycastFilterType.Exclude
	end)
	if ok and item then
		return item
	end
	return Enum.RaycastFilterType.Blacklist
end

NAmanage.TouchFlingPlayer = NAmanage.TouchFlingPlayer or function(model)
	if not (model and model:IsA("Model")) then
		return nil
	end
	local ok, plr = pcall(function()
		return __lt.cm("Players", "GetPlayerFromCharacter", model)
	end)
	if ok and plr then
		return plr
	end
	return nil
end

NAmanage.TouchFlingHum = NAmanage.TouchFlingHum or function(model)
	const plr = NAmanage.TouchFlingPlayer(model)
	local hum
	if plr then
		hum = getPlrHum(plr)
	else
		hum = getHum(model)
	end
	if not (hum and hum:IsA("Humanoid") and hum.Parent and hum.Health > 0) then
		return nil, plr
	end
	return hum, plr
end

NAmanage.TouchFlingParts = NAmanage.TouchFlingParts or function(model, hum)
	if not (model and model:IsA("Model")) then
		return nil, nil, nil
	end
	const root = (hum and hum.RootPart) or getRoot(model)
	const torso = getTorso(model)
	const head = getHead(model)
	return root, torso, head
end

NAmanage.TouchFlingModel = NAmanage.TouchFlingModel or function(part)
	const RawWorkspace = __lt.gs("Workspace")
	local cur = part
	while cur and cur ~= RawWorkspace do
		if cur:IsA("Model") then
			const hum = NAmanage.TouchFlingHum(cur)
			local root, torso, head = NAmanage.TouchFlingParts(cur, hum)
			if hum and (root or torso or head) then
				return cur
			end
		end
		cur = cur.Parent
	end
	return nil
end

NAmanage.TouchFlingTarget = NAmanage.TouchFlingTarget or __NA_SPLIT_LAZY("part-011.lua", 35334, 35974, 0, "NA-split/common/part-011.lua:1219")

NAmanage.TouchFlingDetect = NAmanage.TouchFlingDetect or __NA_SPLIT_LAZY("part-011.lua", 36036, 38041, 0, "NA-split/common/part-011.lua:1246")

NAmanage.TouchFlingBurst = function(root)
	const st = NAStuff.TouchFling
	if st.busy or not (root and root.Parent) then
		return
	end
	st.busy = true
	NAmanage.WalkFlingBurst(root, st.speed)
	st.busy = false
end

cmd.add({"touchfling","tfling","tf"},{"touchfling (tfling,tf) <speed>","walkfling only when touching a player or NPC"},__NA_SPLIT_LAZY("part-011.lua", 38388, 39110, 0, "NA-split/common/part-011.lua:1330"))

cmd.add({"untouchfling","untfling","untf"},{"untouchfling (untfling,untf)","stop the touchfling command"},function()
	if not touchfling then return end

	DebugNotif("Touchfling disabled",2)
	touchfling = false
	if NAStuff.TouchFling then
		NAStuff.TouchFling.busy = false
		NAStuff.TouchFling.last = nil
	end

	NAlib.disconnect("touchflinger")
end)

NAmanage.IsStartupTeleportUnsafe = NAmanage.IsStartupTeleportUnsafe or function()
	const st = NAgui and NAgui.SettingsBuildState
	if NAStuff.SettingsBuildRunning == true or NAStuff._loadingFinalizePending == true then
		return true
	end
	if type(st) == "table" and st.building == true then
		return true
	end
	if NAAssetsLoading and NAAssetsLoading._finalized ~= true then
		return true
	end
	return false
end

cmd.add({"rjre","rejoinrefresh"},{"rjre (rejoinrefresh)","Rejoins and teleports you to your previous position"},__NA_SPLIT_LAZY("part-011.lua", 40016, 42928, 0, "NA-split/common/part-011.lua:1382"))

cmd.add({"cancelteleport","canceltp"},{"cancelteleport","Cancel an in-progress teleport and dismiss the teleport UI"},function()
	local ok,err=pcall(function()
		__lt.cm("TeleportService", "TeleportCancel")
	end)
	local uiOk = true
	if type(NAmanage.TeleportGui_Cancel) == "function" then
		uiOk = pcall(NAmanage.TeleportGui_Cancel)
	end
	if ok and uiOk then
		DoNotif("Cancelled pending teleports and cleared the teleport UI.",2)
	elseif uiOk then
		DoNotif("Cleared teleport UI; cancel failed: "..tostring(err),3)
	else
		DoNotif("Failed to clear teleport UI.",3)
	end
end)

cmd.add({"cancelteleportloop","canceltploop","loopcancelteleport","loopcanceltp"},{"cancelteleportloop [interval]","Repeatedly cancels in-progress teleport"},__NA_SPLIT_LAZY("part-011.lua", 43686, 44464, 0, "NA-split/common/part-011.lua:1523"),true)

cmd.add({"uncancelteleportloop","uncanceltploop","unloopcancelteleport","unloopcanceltp"},{"uncancelteleportloop","Disable cancelteleport loop"},function()
	if NAlib.isConnected("cancelteleport_loop") then
		NAlib.disconnect("cancelteleport_loop")
		DoNotif("CancelTeleport loop disabled.",2)
	else
		DoNotif("CancelTeleport loop is already disabled.",2)
	end
end)

cmd.add({"rejoin","rj"},{"rejoin (rj)","Rejoin the game"},__NA_SPLIT_LAZY("part-011.lua", 44908, 50292, 0, "NA-split/common/part-011.lua:1558"))

cmd.add({"teleporttoplace","toplace","ttp", "gametp"},{"teleporttoplace <id>","Teleports you using PlaceId"},function(...)
	args={...}
	pId=tonumber(args[1])
	local ok, err = NAmanage.TeleportServiceCall("Teleport", { pId, Services.Players and Services.Players.LocalPlayer }, {
		placeId = pId;
		action = "TELEPORTING TO PLACE";
		detail = "Place ID "..tostring(pId);
	})
	if not ok then
		DoNotif("Teleport error: "..tostring(err))
	end
end,true)

--made by the_king.78
cmd.add({"adonisbypass","bypassadonis","badonis","adonisb"},{"adonisbypass (bypassadonis,badonis,adonisb)","bypasses adonis admin detection"},__NA_SPLIT_LAZY("part-011.lua", 50926, 55048, 0, "NA-split/common/part-011.lua:1736"))

--[ LOCALPLAYER ]--
NAmanage.AntiNilCharState = NAmanage.AntiNilCharState or {
	enabled = false;
	char = nil;
	lastParent = nil;
	lastCheck = 0;
	restoreWarned = false;
}

NAmanage.AntiNilChar_GetRestoreParent = function()
	const state = NAmanage.AntiNilCharState
	if state and typeof(state.lastParent) == "Instance" then
		return state.lastParent
	end
	return Services.Workspace
end

NAmanage.AntiNilChar_Restore = __NA_SPLIT_LAZY("part-011.lua", 55487, 56214, 0, "NA-split/common/part-011.lua:1892")

NAmanage.AntiNilChar_Attach = __NA_SPLIT_LAZY("part-011.lua", 56249, 56829, 0, "NA-split/common/part-011.lua:1921")

NAmanage.AntiNilChar_SetEnabled = __NA_SPLIT_LAZY("part-011.lua", 56868, 58028, 0, "NA-split/common/part-011.lua:1945")

NAmanage.NilChar_SetEnabled = __NA_SPLIT_LAZY("part-011.lua", 58063, 59555, 0, "NA-split/common/part-011.lua:1985")

respawn = __NA_SPLIT_LAZY("part-011.lua", 59560, 60500, 59576, "NA-split/common/part-011.lua:2034")

cmd.add({"antinil","anticharnil","antinilchar","charantinil","keepchar"},{"antinil (anticharnil, antinilchar, charantinil, keepchar)","Prevents your character from being parented to nil"},function()
	NAmanage.AntiNilChar_SetEnabled(true)
end)

cmd.add({"unantinil","unanticharnil","unantinilchar","allowcharnil","unkeepchar"},{"unantinil (unanticharnil, unantinilchar, allowcharnil, unkeepchar)","Stops preventing your character from being parented to nil"},function()
	NAmanage.AntiNilChar_SetEnabled(false)
end)

cmd.add({"nilchar","nilcharacter","charnil","nchar"},{"nilchar (nilcharacter, charnil, nchar)","Parents your character to nil"},function()
	NAmanage.NilChar_SetEnabled(true)
end)

cmd.add({"unnilchar","unnilcharacter","uncharnil","nonilchar","restorechar","bringchar"},{"unnilchar (unnilcharacter, uncharnil, nonilchar, restorechar, bringchar)","Restores your nil-parented character"},function()
	NAmanage.NilChar_SetEnabled(false)
end)

cmd.add({"accountage","accage"},{"accountage <player> (accage)","Tells the account age of a player in the server"},function(...)
	Username=(...)

	target=getPlr(Username)
	for _, plr in next, target do
		teller=plr.AccountAge
		accountage="The account age of "..nameChecker(plr).." is "..teller

		Wait();

		DoNotif(accountage)
	end
end,true)

cmd.add({"hitboxes"},{"hitboxes","shows all the hitboxes"},function()
	NAmanage.EngineSettings.setAndSave("RenderSettings", "ShowBoundingBoxes", true, "Render Bounding Boxes")
end)

cmd.add({"unhitboxes"},{"unhitboxes","removes the hitboxes outline"},function()
	NAmanage.EngineSettings.setAndSave("RenderSettings", "ShowBoundingBoxes", false, "Render Bounding Boxes")
end)

cmd.add({"vfly","vehiclefly"},{"vehiclefly (vfly)","be able to fly vehicles"},function(...)
	const arg=(...) or nil
	flyVariables.vFlySpeed=tonumber(arg) or flyVariables.vFlySpeed or 1
	NAmanage.connectVFlyKey()
	NAmanage.activateFlightModeFromCommand("vfly")
	if not IsOnMobile then
		Wait()
		DebugNotif("Vehicle fly enabled. Press '"..string.upper(flyVariables.vToggleKey).."' to vfly/unvfly.")
	end
end,true)

cmd.add({"unvfly","unvehiclefly"},{"unvfly","disable vehicle fly"},function()
	NAmanage.deactivateMode("vfly")
end)

cmd.add({"equiptools","equipall"},{"equiptools","Equip all of your tools"},function()
	const backpack=getBp()
	if backpack then
		for _,tool in backpack:GetChildren() do
			if tool:IsA("Tool") then
				tool.Parent=character
			end
		end
	end
end)

cmd.add({"usetools","uset"},{"usetools (uset)","Equips all tools, uses them, and unequips them"},__NA_SPLIT_LAZY("part-011.lua", 63118, 64004, 0, "NA-split/common/part-011.lua:2129"))

cmd.add({"settweenspeed","tweenspeed"},{"tweenspeed [seconds]","Set how long tween teleport commands take"},__NA_SPLIT_LAZY("part-011.lua", 64118, 64825, 0, "NA-split/common/part-011.lua:2172"))

NAmanage.verticalSelfTeleport=__NA_SPLIT_LAZY("part-011.lua", 64861, 65504, 0, "NA-split/common/part-011.lua:2196")

cmd.add({"tpup","up"},{"tpup <studs>","Teleports you up by the given amount of studs"},function(amount)
	NAmanage.verticalSelfTeleport(amount, 1)
end)

cmd.add({"tpdown","down"},{"tpdown <studs>","Teleports you down by the given amount of studs"},function(amount)
	NAmanage.verticalSelfTeleport(amount, -1)
end)

cmd.add({"tweento","tweengoto","tgoto"},{"tweengoto <player|npc:filter>","Teleportation method that bypasses some anticheats"},__NA_SPLIT_LAZY("part-011.lua", 65957, 67676, 0, "NA-split/common/part-011.lua:2225"),true)


NAStuff.reachOrigSize = NAStuff.reachOrigSize or "NAReachOriginalSize"
NAmanage.cacheReachOrig=function(part)
	if not part then
		return
	end
	const existing = NAmanage.GetAttr(part, NAStuff.reachOrigSize)
	if typeof(existing) ~= "Vector3" then
		NAmanage.SetAttr(part, NAStuff.reachOrigSize, part.Size)
	end
end

cmd.add({"reach", "swordreach"}, {"reach [number] [part] (swordreach)", "Extends sword reach in one direction"}, __NA_SPLIT_LAZY("part-011.lua", 68127, 69330, 0, "NA-split/common/part-011.lua:2286"), true)

cmd.add({"boxreach"}, {"boxreach [number] [part]", "Creates a box-shaped hitbox around your tool"}, __NA_SPLIT_LAZY("part-011.lua", 69442, 70641, 0, "NA-split/common/part-011.lua:2334"), true)

cmd.add({"resetreach", "normalreach", "unreach"}, {"resetreach (normalreach, unreach)", "Resets tool to normal size"}, __NA_SPLIT_LAZY("part-011.lua", 70772, 71484, 0, "NA-split/common/part-011.lua:2382"))

NAmanage.GetWorldRoot = NAmanage.GetWorldRoot or function(inst)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local current = inst
	while current do
		if current:IsA("WorldRoot") then
			return current
		end
		current = current.Parent
	end
	return nil
end

NAmanage.SafeFireTouchInterest = NAmanage.SafeFireTouchInterest or __NA_SPLIT_LAZY("part-011.lua", 71837, 72368, 0, "NA-split/common/part-011.lua:2420")

NAmanage.MakeAuraVisualizer = NAmanage.MakeAuraVisualizer or function(name, color, radius)
	const root = getRoot(getChar())
	if not root then
		return nil
	end
	const viz = InstanceNew("SphereHandleAdornment")
	viz.Name = name
	viz.Adornee = root
	viz.Radius = math.max(1, tonumber(radius) or 1)
	viz.AlwaysOnTop = true
	viz.Transparency = 0.55
	viz.Color3 = color
	viz.ZIndex = 1
	viz.Parent = root
	return viz
end

NAStuff.auraConn = NAStuff.auraConn or nil
NAStuff.auraViz = NAStuff.auraViz or nil

cmd.add({"aura"},{"aura [distance]","Continuously damages all nearby humanoid targets with equipped tool"},__NA_SPLIT_LAZY("part-011.lua", 73002, 77397, 0, "NA-split/common/part-011.lua:2458"),true)

cmd.add({"unaura"},{"unaura","Stops aura loop and removes visualizer"},__NA_SPLIT_LAZY("part-011.lua", 77479, 78028, 0, "NA-split/common/part-011.lua:2604"),true)

NAStuff.npcauraConn = NAStuff.npcauraConn or nil
NAStuff.npcauraViz = NAStuff.npcauraViz or nil
NAStuff.npcauraState = NAStuff.npcauraState or nil

NAmanage.StopNPCAura = __NA_SPLIT_LAZY("part-011.lua", 78214, 78736, 0, "NA-split/common/part-011.lua:2624")

cmd.add({"npcaura"},{"npcaura [distance]","Continuously damages nearby NPCs with equipped tool"},__NA_SPLIT_LAZY("part-011.lua", 78838, 84022, 0, "NA-split/common/part-011.lua:2645"),true)

cmd.add({"unnpcaura"},{"unnpcaura","Stops NPC aura loop and removes visualizer"},function()
	NAmanage.StopNPCAura()
	DebugNotif("NPCAura disabled",1.2)
end,true)

cmd.add({"antivoid"},{"antivoid","Prevents you from falling into the void by launching you upwards"},function()
	NAlib.disconnect("antivoid")

	NAlib.connect("antivoid", Services.RunService.RenderStepped:Connect(function()
		const character = getChar()
		const root = character and getRoot(character)
		if root and root.Position.Y <= OrgDestroyHeight + 25 then
			root.Velocity = Vector3.new(root.Velocity.X, root.Velocity.Y + 250, root.Velocity.Z)
		end
	end))

	DebugNotif("AntiVoid Enabled", 3)
end)

cmd.add({"unantivoid"},{"unantivoid","Disables antivoid"},function()
	NAlib.disconnect("antivoid")
	DebugNotif("AntiVoid Disabled", 3)
end)

cmd.add({"nofall","nofalldamage","antifall","nofalldmg"},{"nofall [limit] [slow]","Prevents fall damage by slowing falls and cancelling landing velocity (STILL IN BETA)"},__NA_SPLIT_LAZY("part-011.lua", 85036, 90876, 0, "NA-split/common/part-011.lua:2842"), true)

cmd.add({"unnofall","unnofalldamage","unantifall","unnofalldmg"},{"unnofall","Disables nofall"},function()
	const st = NAStuff._noFall

	if st then
		st.dead = true
		st.char = nil
		st.hum = nil
		st.root = nil

		if st.ray then
			st.ray.FilterDescendantsInstances = {}
		end
	end

	NAStuff._noFall = nil
	NAlib.disconnect("nofall")
	NAlib.disconnect("nofall_char")
	DebugNotif("NoFall disabled", 2)
end)

cmd.add({"fakeout"}, {"fakeout", "tp to void and back"}, __NA_SPLIT_LAZY("part-011.lua", 91373, 92383, 0, "NA-split/common/part-011.lua:3124"))

cmd.add({"invisfling"}, {"invisfling", "Enables invisible fling (the invis part is patched, try using the god command before using this)"}, __NA_SPLIT_LAZY("part-011.lua", 92529, 94777, 0, "NA-split/common/part-011.lua:3151"))

cmd.add({"split"}, {"split", "Destroys waist joint"}, function()
	if not IsR15() then
		DoNotif("This command requires the R15 rig type.", 3, "split")
		return
	end

	const character = getChar()
	if not character then
		DebugNotif("Split failed: no character", 2)
		return
	end

	const upperTorso = getTorso(character)
	const waist = upperTorso and upperTorso:FindFirstChild("Waist")
	if waist then
		waist:Destroy()
		DebugNotif("Waist joint removed.", 2)
	else
		DebugNotif("Split failed: waist joint not found.", 2)
	end
end)
originalFPDH = nil

cmd.add({"antivoid2"}, {"antivoid2", "sets FallenPartsDestroyHeight to -inf"}, function()
	if not originalFPDH then
		originalFPDH = Services.Workspace.FallenPartsDestroyHeight
	end

	Services.Workspace.FallenPartsDestroyHeight = -9e9
end)

cmd.add({"unantivoid2"}, {"unantivoid2", "reverts FallenPartsDestroyHeight"}, function()
	if originalFPDH ~= nil then
		Services.Workspace.FallenPartsDestroyHeight = originalFPDH
		DebugNotif("FallenPartsDestroyHeight reverted to original value | Antivoid2 Disabled",2)
	else
		DebugNotif("Original value was not stored. Cannot revert.",2)
	end
end)

cmd.add({"antivelocity","antivelo","av","velcap"}, {"antivelocity [limit]", "Limits your character's velocity to the provided value"}, __NA_SPLIT_LAZY("part-011.lua", 96099, 97065, 0, "NA-split/common/part-011.lua:3277"), true)

cmd.add({"unantivelocity","unantivelo","unav","unvelcap"}, {"unantivelocity", "Disables the antivelocity limiter"}, function()
	AntiVelocityLimit = nil
	NAlib.disconnect("antivelocity_limit")
	DebugNotif("Antivelocity disabled.", 2)
end)

NAStuff.AVCls = NAStuff.AVCls or {
	BodyAngularVelocity = true;
	BodyForce = true;
	BodyGyro = true;
	BodyPosition = true;
	BodyThrust = true;
	BodyVelocity = true;
	RocketPropulsion = true;
	LinearVelocity = true;
	AngularVelocity = true;
	VectorForce = true;
	Torque = true;
	LineForce = true;
	AlignPosition = true;
	AlignOrientation = true;
}

NAmanage.IsMover = function(obj)
	if typeof(obj) ~= "Instance" then
		return false
	end

	if NAStuff.AVCls[obj.ClassName] then
		return true
	end

	local ok, isBM = pcall(obj.IsA, obj, "BodyMover")
	return ok and isBM == true
end

NAmanage.KillMover = function(state, obj)
	if state ~= NAStuff._avState or state.enabled ~= true then
		return false
	end

	const char = state.char
	if not NAmanage.IsMover(obj) or typeof(char) ~= "Instance" or not obj:IsDescendantOf(char) then
		return false
	end

	const ok = pcall(function()
		obj:Destroy()
	end)
	if ok then
		state.removed = (tonumber(state.removed) or 0) + 1
	end
	return ok
end

NAmanage.BindMover = function(char, state)
	NAlib.disconnect("avm_desc")
	state.char = char

	if typeof(char) ~= "Instance" then
		return
	end

	for _, obj in NAmanage.QueryDescendants(char, "Instance") do
		NAmanage.KillMover(state, obj)
	end

	NAlib.connect("avm_desc", NAmanage.descAdd(char, function(obj)
		NAmanage.KillMover(state, obj)
	end, NAmanage.IsMover))
end

cmd.add({"antivelocityinstances","antivelocityobjects","antimovers","avinstances","avi"}, {"antivelocityinstances (antimovers)", "Continuously destroys force, torque, position, orientation, and velocity mover instances inside your character"}, __NA_SPLIT_LAZY("part-011.lua", 98986, 99694, 0, "NA-split/common/part-011.lua:3388"))

cmd.add({"unantivelocityinstances","unantivelocityobjects","unantimovers","unavinstances","unavi"}, {"unantivelocityinstances (unantimovers)", "Stops removing force and velocity mover instances from your character"}, function()
	NAlib.disconnect("avm_add")
	NAlib.disconnect("avm_desc")

	const state = NAStuff._avState
	if type(state) == "table" then
		state.enabled = false
		state.char = nil
	end
	NAStuff._avState = nil

	DebugNotif("Anti velocity instances disabled. Previously destroyed movers cannot be restored.", 3)
end)

NAStuff.AntiKBForceProps = NAStuff.AntiKBForceProps or {
	BodyVelocity = {
		Velocity = Vector3.zero,
		MaxForce = Vector3.zero,
		P = 0,
	};
	BodyForce = {
		Force = Vector3.zero,
	};
	BodyThrust = {
		Force = Vector3.zero,
		Location = Vector3.zero,
	};
	BodyGyro = {
		MaxTorque = Vector3.zero,
		P = 0,
		D = 0,
	};
	BodyAngularVelocity = {
		AngularVelocity = Vector3.zero,
		MaxTorque = Vector3.zero,
		P = 0,
	};
	LinearVelocity = {
		MaxForce = 0,
	};
	VectorForce = {
		Force = Vector3.zero,
	};
	AlignPosition = {
		MaxForce = 0,
		Responsiveness = 0,
	};
	AlignOrientation = {
		MaxTorque = 0,
		Responsiveness = 0,
		MaxAngularVelocity = 0,
	};
	BodyPosition = {
		MaxForce = Vector3.zero,
		P = 0,
		D = 0,
	};
}

NAmanage.antiKBInChar=function(obj, char)
	if not obj or not char then
		return false
	end
	local p = obj
	while p do
		if p == char then
			return true
		end
		p = p.Parent
	end
	return false
end

NAmanage.antiKBDropObj=function(state, obj)
	if not state or not obj then
		return
	end
	const conns = state.objConns and state.objConns[obj]
	if conns then
		for i = 1, #conns do
			const c = conns[i]
			if c and c.Connected then
				c:Disconnect()
			end
		end
		state.objConns[obj] = nil
	end
	if state.forces then
		state.forces[obj] = nil
	end
	if state.deferQ then
		state.deferQ[obj] = nil
	end
end

NAmanage.antiKBApplyObj=__NA_SPLIT_LAZY("part-011.lua", 101682, 102532, 0, "NA-split/common/part-011.lua:3511")

NAmanage.antiKBQueueObj=function(state, obj)
	if not state or not obj or state ~= NAStuff._antiKnockbackState then
		return
	end
	if not state.deferQ then
		state.deferQ = {}
	end
	if state.deferQ[obj] then
		return
	end
	state.deferQ[obj] = true
	Defer(function()
		if state.deferQ then
			state.deferQ[obj] = nil
		end
		NAmanage.antiKBApplyObj(state, obj)
	end)
end

NAmanage.antiKBBindObj=__NA_SPLIT_LAZY("part-011.lua", 102949, 103826, 0, "NA-split/common/part-011.lua:3563")

NAmanage.antiKBClearState=function(state)
	if not state then
		return
	end
	if state.objConns then
		for obj in state.objConns do
			NAmanage.antiKBDropObj(state, obj)
		end
	end
	if state.forces then
		table.clear(state.forces)
	end
	if state.deferQ then
		table.clear(state.deferQ)
	end
	state.root = nil
	state.char = nil
	state.rootSyncPend = nil
end

NAmanage.AntiKnockBack=__NA_SPLIT_LAZY("part-011.lua", 104230, 107092, 0, "NA-split/common/part-011.lua:3620")

cmd.add({"antiknockback","akb"}, {"antiknockback (akb)", "Disables knockback"}, __NA_SPLIT_LAZY("part-011.lua", 107177, 108044, 0, "NA-split/common/part-011.lua:3722"))

cmd.add({"unantiknockback","unakb"}, {"unantiknockback (unakb)", "Disables antiknockback"}, __NA_SPLIT_LAZY("part-011.lua", 108142, 108797, 0, "NA-split/common/part-011.lua:3753"))

comPart, comHL, comConn, comRadius = nil,nil,nil,nil

NAStuff.PredictionConfig = NAStuff.PredictionConfig or {
	color = Color3.fromRGB(255, 255, 0);
	radius = 0.35;
	defaultLead = 0.25;
	maxOffset = 40;
}

NAStuff.PredictionState = NAStuff.PredictionState or {
	conn = nil;
	cleanupConn = nil;
	folder = nil;
	lead = nil;
	tracks = {};
	lastRuntimeErrorAt = 0;
	stats = {
		tracked = 0;
		visible = 0;
		missingCharacter = 0;
		missingRoot = 0;
	};
}

cmd.add({"showcom","centerofmass","com"},{"showcom [radiusStuds]","Create a glass sphere with a Highlight at your center of mass"},__NA_SPLIT_LAZY("part-011.lua", 109410, 111257, 0, "NA-split/common/part-011.lua:3800"),true)

NAmanage.PredictionEnsureState = __NA_SPLIT_LAZY("part-011.lua", 111301, 112000, 0, "NA-split/common/part-011.lua:3853")

NAmanage.PredictionOrbSize = function()
	local _, cfg = NAmanage.PredictionEnsureState()
	const radius = tonumber(cfg.radius) or 0.35
	const diameter = radius * 2
	return Vector3.new(diameter, diameter, diameter)
end

NAmanage.PredictionEnsureFolder = function()
	const RawWorkspace = __lt.gs("Workspace")
	const state = NAmanage.PredictionEnsureState()
	if state.folder and state.folder.Parent == RawWorkspace then
		return state.folder
	end
	if state.folder then
		pcall(function() state.folder:Destroy() end)
	end
	state.folder = InstanceNew("Folder")
	state.folder.Parent = Services.Workspace
	return state.folder
end

NAmanage.PredictionCreateOrb = __NA_SPLIT_LAZY("part-011.lua", 112680, 113492, 0, "NA-split/common/part-011.lua:3893")

NAmanage.PredictionRootFromPlayer = function(plr)
	if not plr then
		return nil
	end
	const tchar = plr.Character
	if not tchar then
		return nil
	end
	local root = tchar:FindFirstChild("HumanoidRootPart")
		or getRoot(tchar)
		or tchar.PrimaryPart
		or tchar:FindFirstChildWhichIsA("BasePart")
	if not root then
		for _, inst in tchar:QueryDescendants("BasePart") do
			root = inst
			break
		end
	end
	if root and root:IsDescendantOf(Services.Workspace) then
		return root
	end
	return nil
end

NAmanage.PredictionResolvePlayer = function(userId, fallbackPlayer)
	const plr = fallbackPlayer
	if plr and plr.Parent and plr:IsDescendantOf(game) then
		return plr
	end
	const numericId = tonumber(userId) or (plr and tonumber(plr.UserId))
	if numericId then
		local ok, resolved = pcall(Services.Players.GetPlayerByUserId, Services.Players, numericId)
		if ok and resolved and resolved.Parent and resolved:IsDescendantOf(game) then
			return resolved
		end
	end
	return nil
end

NAmanage.PredictionEnsureEntry = __NA_SPLIT_LAZY("part-011.lua", 114547, 115167, 0, "NA-split/common/part-011.lua:3960")

NAmanage.PredictionDestroyEntry = function(userId)
	if userId == nil then return end
	const state = NAmanage.PredictionEnsureState()
	const entry = state.tracks and state.tracks[userId]
	if not entry then return end
	if entry.hl then pcall(function() entry.hl:Destroy() end) end
	if entry.part then pcall(function() entry.part:Destroy() end) end
	state.tracks[userId] = nil
end

NAmanage.PredictionStopIfEmpty = function()
	const state = NAmanage.PredictionEnsureState()
	if state.tracks and next(state.tracks) ~= nil then
		return
	end
	NAlib.disconnect("prediction_track")
	if state.conn then state.conn:Disconnect() state.conn=nil end
	if state.cleanupConn then state.cleanupConn:Disconnect() state.cleanupConn=nil end
	if state.folder and state.folder.Parent then
		pcall(function() state.folder:Destroy() end)
	end
	state.folder = nil
end

NAmanage.PredictionHeartbeatImpl = __NA_SPLIT_LAZY("part-011.lua", 116076, 117897, 0, "NA-split/common/part-011.lua:4005")

NAmanage.PredictionHeartbeatSafe = function()
	const state = NAmanage.PredictionEnsureState()
	local ok, resultOrErr = pcall(NAmanage.PredictionHeartbeatImpl)
	if ok then
		return resultOrErr
	end
	const now = tick()
	if now - state.lastRuntimeErrorAt >= 2 then
		state.lastRuntimeErrorAt = now
		warn("[NA predict] "..tostring(resultOrErr))
		DoNotif("Predict runtime error (see console).", 2, "Prediction")
	end
	return 0
end

NAmanage.PredictionEnsureLoop = function()
	const state = NAmanage.PredictionEnsureState()
	if not state.cleanupConn then
		state.cleanupConn = Services.Players.PlayerRemoving:Connect(function(plr)
			NAmanage.PredictionDestroyEntry(plr.UserId)
			NAmanage.PredictionStopIfEmpty()
		end)
	end
	if not state.conn then
		state.conn = NAlib.reconnect("prediction_track", Services.RunService.Heartbeat:Connect(NAmanage.PredictionHeartbeatSafe))
	end
end

cmd.add({"predict"},{"predict <player> [leadSeconds]","Visualize predicted player movement"},__NA_SPLIT_LAZY("part-011.lua", 118903, 120650, 0, "NA-split/common/part-011.lua:4091"))

cmd.add({"unpredict"},{"unpredict <player>","Remove prediction orb"},__NA_SPLIT_LAZY("part-011.lua", 120725, 121431, 0, "NA-split/common/part-011.lua:4152"))

cmd.add({"hidecom","unshowcom","uncom"},{"hidecom","Remove COM tracker"},function()
	NAlib.disconnect("com_track")
	if comConn then comConn:Disconnect() comConn=nil end
	if comHL then pcall(function() comHL:Destroy() end) comHL=nil end
	if comPart then pcall(function() comPart:Destroy() end) comPart=nil end
end)

NAmanage.canDropTool=function(tool)
	if not (tool and tool:IsA("Tool")) then
		return false
	end

	local ok, val = pcall(function()
		return tool.CanBeDropped
	end)

	return ok and val == true
end

NAmanage.waitToolParent=function(tool, parent, tries, step)
	tries = tonumber(tries) or 10
	step = tonumber(step) or 0.035

	for _ = 1, tries do
		if tool and tool.Parent == parent then
			return true
		end
		Wait(step)
	end

	return tool and tool.Parent == parent
end

NAmanage.waitDropParent=function(tool, parent, tries, step)
	tries = tries or 20
	step = step or 0.045

	for _ = 1, tries do
		if not (tool and tool.Parent) then
			return false
		end

		if tool.Parent == parent then
			return true
		end

		Wait(step)
	end

	return tool and tool.Parent == parent
end

NAmanage.dropToolStep=__NA_SPLIT_LAZY("part-011.lua", 122596, 123374, 0, "NA-split/common/part-011.lua:4233")

NAmanage.dropToolFast=function(tool, character, backpack)
	return NAmanage.dropToolStep(tool, character, backpack, function() end)
end

NAmanage.dropToolSafe=function(tool, character, backpack)
	return NAmanage.dropToolStep(tool, character or getChar(), backpack or getBp(), function() end)
end

NAmanage.collectDropTools=function(from, queue, seen, skip)
	if not from then
		return
	end

	for _, tool in from:GetChildren() do
		if NAmanage.canDropTool(tool) and not seen[tool] and not (skip and skip[tool]) then
			seen[tool] = true
			Insert(queue, tool)
		end
	end
end

NAmanage.buildDropQueue=function(character, backpack, skip)
	const seen = {}
	const queue = {}

	NAmanage.collectDropTools(character, queue, seen, skip)
	NAmanage.collectDropTools(backpack, queue, seen, skip)

	return queue
end

NAmanage.findNextDropTool=function(character, backpack, skip)
	const queue = NAmanage.buildDropQueue(character, backpack, skip)
	return queue[1]
end

NAmanage.isToolDropReady=function(tool, character, backpack)
	if not (tool and tool.Parent and character) then
		return false
	end

	if not NAmanage.canDropTool(tool) then
		return false
	end

	return tool.Parent == character or tool.Parent == backpack
end

NAmanage.dropOneTool=function(skip, done)
	const backpack = getBp()
	const character = getChar()
	if not character then
		if type(done) == "function" then done(false) end
		return false, "Character not available"
	end

	const tool = NAmanage.findNextDropTool(character, backpack, skip)
	if tool then
		return NAmanage.dropToolStep(tool, character, backpack, done), tool.Name, tool
	end

	if type(done) == "function" then done(false) end
	return false, "No droppable tool found"
end

NAmanage.dropQueueStep=__NA_SPLIT_LAZY("part-011.lua", 125160, 125959, 0, "NA-split/common/part-011.lua:4338")

NAmanage.dropAllToolsSafe=__NA_SPLIT_LAZY("part-011.lua", 125990, 127324, 0, "NA-split/common/part-011.lua:4374")
cmd.add({"droptool","dropatool","dtool"}, {"droptool", "Drop one of your tools"}, function()
	local ok, info = NAmanage.dropOneTool()
	if ok then
		DebugNotif("Dropped: "..tostring(info), 4)
	else
		DebugNotif(tostring(info or "No droppable tool found"), 4)
	end
end)

cmd.add({"droptools"}, {"dropalltools", "Drop all of your tools"}, function()
	local dropped, err = NAmanage.dropAllToolsSafe()
	if dropped and dropped > 0 then
		DebugNotif("Dropped "..dropped.." tool(s)", 4)
	else
		DebugNotif(err or "No droppable tools found", 4)
	end
end)

cmd.add({"loopdroptools","loopdrop","ldtools","ldtls"}, {"loopdroptools", "Loop drops your tools"}, __NA_SPLIT_LAZY("part-011.lua", 127992, 128609, 0, "NA-split/common/part-011.lua:4455"))

cmd.add({"unloopdroptools","unloopdrop","unldtools","unldtls"}, {"unloopdroptools", "Stops loop dropping tools"}, function()
	if not loopdrop then
		DebugNotif("Loop drop is not running", 2)
		return
	end
	loopdrop = false
end)

cmd.add({"notools"},{"notools","Remove your tools"},function()
	for _,tool in NAmanage.QueryDescendants(getChar(), "Tool") do
		tool:Destroy()
	end
	for _,tool in NAmanage.QueryDescendants(getBp(), "Tool") do
		tool:Destroy()
	end
end)

-- leg resize sureeee
cmd.addPatched({"breaklayeredclothing","blc"},{"breaklayeredclothing (blc)","Streches your layered clothing"},function()
	Wait();

	DoNotif("Break layered clothing executed,if you havent already equip shirt,jacket,pants and shoes (Layered Clothing ones)")
	local swimming=false
	oldgrav=Services.Workspace.Gravity
	Services.Workspace.Gravity=0
	const char=getChar()
	const swimDied=function()
		Services.Workspace.Gravity=oldgrav
		swimming=false
	end
	Humanoid=char:FindFirstChildWhichIsA("Humanoid")
	gravReset=NAmanage.ConnectHumanoidDeath(Humanoid, swimDied)
	enums=Enum.HumanoidStateType:GetEnumItems()
	table.remove(enums,Discover(enums,Enum.HumanoidStateType.None))
	for i,v in enums do
		Humanoid:SetStateEnabled(v,false)
	end
	Humanoid:ChangeState(Enum.HumanoidStateType.Swimming)
	swimbeat=NAlib.reconnect("breaklayeredclothing_swimbeat", Services.RunService.Heartbeat:Connect(function()
		pcall(function()
			getRoot(char).Velocity=((Humanoid.MoveDirection~=Vector3.new(0, 0, 0) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.Space)) and getRoot(char).Velocity or Vector3.new(0, 0, 0))
		end)
	end))
	swimming=true
	Clip=false
	Wait(0.1)
	function NoclipLoop()
		if Clip==false and char~=nil then
			for _,child in char:QueryDescendants("BasePart") do
				if child.CanCollide==true then
					child.CanCollide=false
				end
			end
		end
	end
	Noclipping=NAlib.reconnect("breaklayeredclothing_noclip", Services.RunService.PreSimulation:Connect(NoclipLoop))
	NAmanage.RunURL('https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/leg%20resize')
end)

do
	local active, restoring = false, false
	local rev = 0
	local cfg = {}
	local saved = setmetatable({}, { __mode = "k" })
	local held, cons, queue = {}, {}, {}
	local seen = setmetatable({}, { __mode = "k" })
	local queued = setmetatable({}, { __mode = "k" })
	local watches = setmetatable({}, { __mode = "k" })
	local chars = setmetatable({}, { __mode = "k" })
	local players = setmetatable({}, { __mode = "k" })
	local scans = {}
	local head, tail, running = 1, 0, false
	const world = Services.Workspace
	const classes = { "BasePart", "ParticleEmitter", "Trail", "Beam", "Fire", "Smoke", "Sparkles", "Light", "PostEffect", "Highlight", "Atmosphere", "SurfaceAppearance", "Decal", "SpecialMesh", "Explosion", "BillboardGui", "SurfaceGui" }
	const kinds = {
		ParticleEmitter = true, Trail = true, Beam = true, Fire = true, Smoke = true, Sparkles = true,
		PointLight = true, SpotLight = true, SurfaceLight = true, Highlight = true, Atmosphere = true,
		SurfaceAppearance = true, Decal = true, Texture = true, SpecialMesh = true, Explosion = true,
		BillboardGui = true, SurfaceGui = true,
	}
	const selector = "BasePart, ParticleEmitter, Trail, Beam, Fire, Smoke, Sparkles, Light, PostEffect, Highlight, Atmosphere, SurfaceAppearance, Decal, SpecialMesh, Explosion, BillboardGui, SurfaceGui"
	const function option(key, fallback)
		const value = cfg[key]
		if value == nil then return fallback end
		return value == true
	end
	const function connect(signal, fn)
		const conn = signal:Connect(fn)
		cons[#cons + 1] = conn
		return conn
	end
	const function read(obj, prop)
		return pcall(function() return obj[prop] end)
	end
	const function write(obj, prop, value)
		local ok = pcall(function() obj[prop] = value end)
		if not ok and (prop == "Decoration" or prop == "RenderFidelity") and type(sethiddenproperty) == "function" then
			ok = pcall(sethiddenproperty, obj, prop, value)
		end
		return ok
	end
	const function change(obj, prop, value)
		const ok, old = read(obj, prop)
		if not ok or old == value then return false end
		if not write(obj, prop, value) then return false end
		local props = saved[obj]
		if not props then props = {}; saved[obj] = props end
		if props[prop] == nil then props[prop] = old end
		return true
	end
	const function unwatch(obj)
		const props = watches[obj]
		if props then
			for _, conn in props do pcall(function() conn:Disconnect() end) end
			watches[obj] = nil
		end
	end
	const function watch(obj, prop, value)
		if not option("keepEffectsOff", false) then return end
		local props = watches[obj]
		if not props then props = {}; watches[obj] = props end
		if props[prop] then return end
		const mark = rev
		local ok, conn = pcall(function()
			return obj:GetPropertyChangedSignal(prop):Connect(function()
				if active and mark == rev then
					const good, current = read(obj, prop)
					if good and current ~= value then change(obj, prop, value) end
				end
			end)
		end)
		if ok then props[prop] = conn end
	end
	const function ignore(obj)
		if not option("ignoreSelf", true) and not option("ignorePlayers", false) then return false end
		local node = obj
		while node do
			const plr = chars[node]
			if plr then
				return if plr == LocalPlayer then option("ignoreSelf", true) else option("ignorePlayers", false)
			end
			node = node.Parent
		end
		return false
	end
	const function apply(obj)
		if not active or not obj.Parent or ignore(obj) then return end
		const kind = obj.ClassName
		if obj:IsA("BasePart") then
			if option("simplifyMaterials", true) then
				change(obj, "Material", Enum.Material.Plastic)
				change(obj, "MaterialVariant", "")
			end
			if option("disableShadows", true) then change(obj, "CastShadow", false) end
			if option("zeroReflectance", true) then change(obj, "Reflectance", 0) end
			if obj:IsA("MeshPart") or obj:IsA("PartOperation") then
				if option("optimizeMeshes", true) then change(obj, "RenderFidelity", Enum.RenderFidelity.Performance) end
				if kind == "MeshPart" and option("stripTextures", true) then change(obj, "TextureID", "") end
			end
		elseif kind == "ParticleEmitter" or kind == "Trail" or kind == "Beam" or kind == "Fire" or kind == "Smoke" or kind == "Sparkles" then
			if option("stripParticles", true) then
				change(obj, "Enabled", false)
				watch(obj, "Enabled", false)
				if kind == "ParticleEmitter" or kind == "Trail" then pcall(function() obj:Clear() end) end
			elseif kind == "ParticleEmitter" then
				const rate = math.clamp(tonumber(cfg.particleRate) or 0, 0, 1000)
				if rate > 0 and obj.Rate > rate then change(obj, "Rate", rate) end
			end
		elseif obj:IsA("Light") then
			if option("stripLights", true) then change(obj, "Enabled", false); watch(obj, "Enabled", false) end
			if option("disableShadows", true) then change(obj, "Shadows", false) end
		elseif obj:IsA("PostEffect") then
			if option("stripPostFx", true) then change(obj, "Enabled", false); watch(obj, "Enabled", false) end
		elseif kind == "Highlight" then
			if option("stripHighlights", true) then change(obj, "Enabled", false); watch(obj, "Enabled", false) end
		elseif kind == "Atmosphere" then
			if option("stripAtmosphere", true) then
				for _, prop in { "Density", "Haze", "Glare" } do change(obj, prop, 0) end
			end
		elseif kind == "SurfaceAppearance" then
			if option("stripSurfaceAppearance", true) then
				const parent = obj.Parent
				if write(obj, "Parent", nil) then held[obj] = parent end
			end
		elseif kind == "Texture" then
			if option("stripTextures", true) then change(obj, "Transparency", 1) end
		elseif kind == "Decal" then
			if option("stripDecals", true) then change(obj, "Transparency", 1) end
		elseif kind == "SpecialMesh" then
			if option("stripTextures", true) then change(obj, "TextureId", "") end
		elseif kind == "Explosion" then
			if option("stripExplosions", true) then change(obj, "Visible", false) end
		elseif kind == "BillboardGui" or kind == "SurfaceGui" then
			if option("disable3dUi", false) then change(obj, "Enabled", false); watch(obj, "Enabled", false) end
		end
	end
	const function enqueue(obj)
		if not active or seen[obj] == rev or queued[obj] then return end
		if not kinds[obj.ClassName] and not obj:IsA("BasePart") and not obj:IsA("PostEffect") then return end
		queued[obj] = true
		tail += 1
		queue[tail] = obj
		if running then return end
		running = true
		const mark = rev
		Defer(function()
			local count, at = 0, os.clock()
			while active and mark == rev and head <= tail do
				const item = queue[head]
				queue[head] = nil
				head += 1
				queued[item] = nil
				if seen[item] ~= mark then seen[item] = mark; pcall(apply, item) end
				count += 1
				if count >= 64 or os.clock() - at >= 0.002 then
					Wait()
					count, at = 0, os.clock()
				end
			end
			if mark == rev then queue = {}; head, tail, running = 1, 0, false end
		end)
	end
	const function scan(root)
		if not root then return end
		const mark = rev
		const token = { cancelled = false }
		scans[#scans + 1] = token
		const function finish()
			const index = table.find(scans, token)
			if index then table.remove(scans, index) end
		end
		Defer(function()
			if not active or mark ~= rev then finish(); return end
			local ok, list = pcall(function() return root:QueryDescendants(selector) end)
			if not ok then
				NAmanage.ForEachDescendantYield(root, function(obj)
					if active and mark == rev then enqueue(obj) end
				end, { yieldEvery = 64; cancelToken = token })
				finish()
				return
			end
			for i = 1, #list do
				if not active or mark ~= rev then break end
				enqueue(list[i])
				list[i] = nil
				if i % 128 == 0 then Wait() end
			end
			finish()
		end)
	end
	const function stop()
		if restoring and not NAStuff._unloading then return end
		active = false
		rev += 1
		for _, token in scans do token.cancelled = true end
		scans = {}
		queue = {}; queued = setmetatable({}, { __mode = "k" }); head, tail, running = 1, 0, false
		for _, conn in cons do pcall(function() conn:Disconnect() end) end
		cons = {}
		for plr, rec in players do
			rec.conn:Disconnect()
			players[plr] = nil
		end
		for obj in watches do unwatch(obj) end
		restoring = true
		local count, at = 0, os.clock()
		for obj, props in saved do
			for prop, value in props do
				const ok, current = read(obj, prop)
				if ok and current ~= value then write(obj, prop, value) end
			end
			saved[obj] = nil
			count += 1
			if (count >= 64 or os.clock() - at >= 0.002) and not NAStuff._unloading then
				Wait(); count, at = 0, os.clock()
			end
		end
		for obj, parent in held do
			if not obj.Parent and parent.Parent then write(obj, "Parent", parent) end
			held[obj] = nil
		end
		seen = setmetatable({}, { __mode = "k" })
		chars = setmetatable({}, { __mode = "k" })
		restoring = false
	end
	const function start()
		while restoring and _na_env.NA_FPS_ACTIVE and not NAStuff._unloading do Wait() end
		if active or not _na_env.NA_FPS_ACTIVE or NAStuff._unloading then return end
		cfg = table.clone(NAStuff.FPSBoostOptions or {})
		rev += 1
		active = true
		const function player(plr)
			if players[plr] then return end
			const rec = { char = plr.Character }
			if rec.char then chars[rec.char] = plr end
			rec.conn = plr.CharacterAdded:Connect(function(char)
				if rec.char then chars[rec.char] = nil end
				rec.char = char
				chars[char] = plr
			end)
			players[plr] = rec
		end
		for _, plr in Services.Players:GetPlayers() do player(plr) end
		connect(Services.Players.PlayerAdded, player)
		connect(Services.Players.PlayerRemoving, function(plr)
			const rec = players[plr]
			if rec then
				rec.conn:Disconnect()
				if rec.char then chars[rec.char] = nil end
				players[plr] = nil
			end
		end)
		if option("lowQuality", true) then
			pcall(function() change(settings().Rendering, "QualityLevel", Enum.QualityLevel.Level01) end)
			pcall(function() change(UserSettings():GetService("UserGameSettings"), "SavedQualityLevel", Enum.SavedQualitySetting.QualityLevel1) end)
		end
		if option("disableShadows", true) then change(Services.Lighting, "GlobalShadows", false) end
		const terrain = world:FindFirstChildOfClass("Terrain")
		if terrain then
			if option("disableGrass", true) then change(terrain, "Decoration", false) end
			if option("simpleWater", true) then
				for _, prop in { "WaterWaveSize", "WaterWaveSpeed", "WaterReflectance" } do change(terrain, prop, 0) end
			end
		end
		if option("liveUpdates", true) then
			cons[#cons + 1] = NAmanage.descSub(world, { added = enqueue; classNames = classes })
			cons[#cons + 1] = NAmanage.descSub(Services.Lighting, { added = enqueue; classNames = classes })
		end
		cons[#cons + 1] = NAmanage.descSub(world, { removing = unwatch; classNames = classes })
		cons[#cons + 1] = NAmanage.descSub(Services.Lighting, { removing = unwatch; classNames = classes })
		local camConn
		const function camera()
			if camConn then camConn:Disconnect(); camConn = nil end
			const cam = world.CurrentCamera
			if cam and not cam:IsDescendantOf(world) then
				if option("liveUpdates", true) then camConn = cam.DescendantAdded:Connect(enqueue) end
				scan(cam)
			end
		end
		connect(world:GetPropertyChangedSignal("CurrentCamera"), camera)
		cons[#cons + 1] = { Disconnect = function() if camConn then camConn:Disconnect(); camConn = nil end end }
		camera()
		scan(world)
		scan(Services.Lighting)
	end
	_na_env.NA_FPS_UNHOOK = function()
		_na_env.NA_FPS_ACTIVE = false
		stop()
	end
	_na_env.NA_FPS_REFRESH = function()
		if not _na_env.NA_FPS_ACTIVE then return end
		stop()
		start()
	end
	cmd.add({ "fpsbooster", "lowgraphics", "boostfps", "lowg", "antilag" }, { "fpsbooster", "Toggle low graphics using your FPSBooster settings" }, function()
		_na_env.NA_FPS_ACTIVE = not _na_env.NA_FPS_ACTIVE
		if _na_env.NA_FPS_ACTIVE then start() else stop() end
		DebugNotif("FPSBooster: "..(_na_env.NA_FPS_ACTIVE and "ON" or "OFF"), 3)
	end)
end


NAStuff.annoyLoop = false

cmd.add({"annoy"}, {"annoy <player|npc:filter>", "Annoys the given player or NPC"}, __NA_SPLIT_LAZY("part-011.lua", 143001, 144455, 0, "NA-split/common/part-011.lua:4848"), true)

cmd.add({"unannoy"}, {"unannoy", "Stops the annoy command"}, function()
	NAStuff.annoyLoop = false
end)

NAmanage.IsPlayerOrNPCPart = NAmanage.IsPlayerOrNPCPart or __NA_SPLIT_LAZY("part-011.lua", 144635, 145687, 0, "NA-split/common/part-011.lua:4913")

cmd.add({"deleteinvisparts","deleteinvisibleparts","dip"},{"deleteinvisparts","Deletes invisible parts"},__NA_SPLIT_LAZY("part-011.lua", 145797, 146550, 0, "NA-split/common/part-011.lua:4957"))

NAStuff.shownParts = {}

cmd.add({"invisibleparts","invisparts"},{"invisibleparts","Shows invisible parts"},function()
	for _, v in NAmanage.QueryDescendants(Services.Workspace, "BasePart") do
		if v.Transparency == 1 then
			local alreadyShown = false
			for _, p in NAStuff.shownParts do
				if p == v then
					alreadyShown = true
					break
				end
			end
			if not alreadyShown then
				Insert(NAStuff.shownParts, v)
			end
			v.Transparency = 0
		end
	end
end)

cmd.add({"uninvisibleparts","uninvisparts"},{"uninvisibleparts","Makes parts affected by invisparts return to normal"},function()
	for _, v in NAStuff.shownParts do
		if v and v:IsA("BasePart") then
			v.Transparency = 1
		end
	end
	table.clear(NAStuff.shownParts)
end)

cmd.add({"datalimit"},{"datalimit <kbps>","Set outgoing bandwidth limit in KBps"},function(value)
	const limit=tonumber(value)
	if not limit then
		DoNotif("Usage: datalimit <number>",2)
		return
	end
	const networkClient=SafeGetService("NetworkClient")
	if not networkClient then
		DoNotif("NetworkClient unavailable",3)
		return
	end
	local ok,err=pcall(function()
		__lt.cm("NetworkClient", "SetOutgoingKBPSLimit", limit)
	end)
	if ok then
		DoNotif("Outgoing limit set to "..tostring(limit).." kbps",2)
	else
		DoNotif("Failed to set limit: "..tostring(err),3)
	end
end,true)

NAmanage.RemoveAdsCandidate = NAmanage.RemoveAdsCandidate or __NA_SPLIT_LAZY("part-011.lua", 147987, 148528, 0, "NA-split/common/part-011.lua:5040")

NAmanage.RemoveAdsScan = NAmanage.RemoveAdsScan or function()
	local count = 0
	for _, obj in NAmanage.QueryDescendants(Services.Workspace, "PackageLink") do
		if NAmanage.RemoveAdsCandidate(obj) then
			count += 1
		end
	end
	return count
end

cmd.add({"removeads","adblock"},{"removeads (adblock)","Removes billboard advertisements as they appear"},__NA_SPLIT_LAZY("part-011.lua", 148894, 149602, 0, "NA-split/common/part-011.lua:5073"))

cmd.add({"unremoveads","noadblock","disableads"},{"unremoveads (noadblock,disableads)","Stop removing billboard advertisements"},function()
	const state=NAStuff._removeAdsLoop
	if not state or not state.active then
		DoNotif("Remove Ads is not active",2)
		NAStuff._removeAdsLoop=nil
		return
	end
	state.active=false
	NAStuff._removeAdsLoop=nil
	NAlib.disconnect("removeads_added")
	DoNotif("Remove Ads disabled",2)
end)

NAmanage.EngineSettings = NAmanage.EngineSettings or {}

NAmanage.EngineSettings.key = function(serviceName, propertyName)
	return tostring(serviceName or "").."."..tostring(propertyName or "")
end

NAmanage.EngineSettings.saved = function()
	return {}
end

NAmanage.EngineSettings.saveValue = function(serviceName, propertyName, value)
	return nil
end

NAmanage.EngineSettings.parseBool = function(value, default)
	if type(value) == "boolean" then
		return value
	end
	if value == nil or value == "" then
		return default ~= false
	end
	const text = Lower(tostring(value))
	if text == "true" or text == "1" or text == "on" or text == "yes" or text == "enable" or text == "enabled" then
		return true
	end
	if text == "false" or text == "0" or text == "off" or text == "no" or text == "disable" or text == "disabled" then
		return false
	end
	return default ~= false
end

NAmanage.EngineSettings.getService = __NA_SPLIT_LAZY("part-011.lua", 150984, 151584, 0, "NA-split/common/part-011.lua:5140")

NAmanage.EngineSettings.get = function(serviceName, propertyName, fallback)
	const service = NAmanage.EngineSettings.getService(serviceName)
	if not service then
		return fallback
	end
	local ok, value = pcall(function()
		return service[propertyName]
	end)
	if ok then
		return value
	end
	return fallback
end

NAmanage.EngineSettings.set = __NA_SPLIT_LAZY("part-011.lua", 151945, 152532, 0, "NA-split/common/part-011.lua:5171")

NAmanage.EngineSettings.setAndSave = function(serviceName, propertyName, value, label, silent)
	return NAmanage.EngineSettings.set(serviceName, propertyName, value, label, silent)
end

NAmanage.EngineSettings.setBool = function(entry, value, silent)
	return NAmanage.EngineSettings.setAndSave(entry.service, entry.property, value == true, entry.label, silent)
end

NAmanage.EngineSettings.setNumber = function(entry, value, silent)
	local n = tonumber(value)
	if not n then
		if not silent then
			DoNotif("Usage: "..entry.usage, 2)
		end
		return false
	end
	if entry.integer then
		n = math.floor(n + 0.5)
	end
	if entry.min ~= nil then
		n = math.max(entry.min, n)
	end
	if entry.max ~= nil then
		n = math.min(entry.max, n)
	end
	return NAmanage.EngineSettings.setAndSave(entry.service, entry.property, n, entry.label, silent)
end

NAmanage.EngineSettings.boolCommands = {
	{ aliases = {"renderstreamedregions","streamedregions"}, offAliases = {"unrenderstreamedregions","nostreamedregions"}, service = "NetworkSettings", property = "RenderStreamedRegions", label = "Render Streamed Regions" },
	{ aliases = {"joinbreakdown","printjoinsize"}, offAliases = {"unjoinbreakdown","noprintjoinsize"}, service = "NetworkSettings", property = "PrintJoinSizeBreakdown", label = "Print Join Size Breakdown" },
	{ aliases = {"streamquota","printstreamquota"}, offAliases = {"unstreamquota","noprintstreamquota"}, service = "NetworkSettings", property = "PrintStreamInstanceQuota", label = "Print Stream Instance Quota" },
	{ aliases = {"animationassetdata","showanimationasset"}, offAliases = {"unanimationassetdata","noanimationasset"}, service = "NetworkSettings", property = "ShowActiveAnimationAsset", label = "Show Active Animation Asset" },
	{ aliases = {"randomizejoinorder","randomjoinorder"}, offAliases = {"unrandomizejoinorder","norandomjoinorder"}, service = "NetworkSettings", property = "RandomizeJoinInstanceOrder", label = "Randomize Join Instance Order" },
	{ aliases = {"physallowsleep","allowsleep"}, offAliases = {"unphysallowsleep","noallowsleep"}, service = "PhysicsSettings", property = "AllowSleep", label = "Physics Allow Sleep" },
	{ aliases = {"physanchors","anchorsshown"}, offAliases = {"unphysanchors","noanchorsshown"}, service = "PhysicsSettings", property = "AreAnchorsShown", label = "Physics Anchors Shown" },
	{ aliases = {"physassemblies","assembliesshown"}, offAliases = {"unphysassemblies","noassembliesshown"}, service = "PhysicsSettings", property = "AreAssembliesShown", label = "Physics Assemblies Shown" },
	{ aliases = {"physbodytypes","bodytypesshown"}, offAliases = {"unphysbodytypes","nobodytypesshown"}, service = "PhysicsSettings", property = "AreBodyTypesShown", label = "Physics Body Types Shown" },
	{ aliases = {"collisioncosts","physcollisioncosts"}, offAliases = {"uncollisioncosts","nophyscollisioncosts"}, service = "PhysicsSettings", property = "AreCollisionCostsShown", label = "Collision Costs Shown" },
	{ aliases = {"jointcoords","physjointcoords"}, offAliases = {"unjointcoords","nophysjointcoords"}, service = "PhysicsSettings", property = "AreJointCoordinatesShown", label = "Joint Coordinates Shown" },
	{ aliases = {"physowners","ownersshown"}, offAliases = {"unphysowners","noownersshown"}, service = "PhysicsSettings", property = "AreOwnersShown", label = "Physics Owners Shown" },
	{ aliases = {"physregions","regionsshown"}, offAliases = {"unphysregions","noregionsshown"}, service = "PhysicsSettings", property = "AreRegionsShown", label = "Physics Regions Shown" },
	{ aliases = {"awakeparts","awakehighlight"}, offAliases = {"unawakeparts","noawakehighlight"}, service = "PhysicsSettings", property = "AreAwakePartsHighlighted", label = "Awake Parts Highlighted" },
	{ aliases = {"contactpoints","physcontactpoints"}, offAliases = {"uncontactpoints","nophyscontactpoints"}, service = "PhysicsSettings", property = "AreContactPointsShown", label = "Contact Points Shown" },
	{ aliases = {"mechanismsshown","physmechanisms"}, offAliases = {"unmechanismsshown","nophysmechanisms"}, service = "PhysicsSettings", property = "AreMechanismsShown", label = "Mechanisms Shown" },
	{ aliases = {"unalignedparts","showunaligned"}, offAliases = {"ununalignedparts","nounalignedparts"}, service = "PhysicsSettings", property = "AreUnalignedPartsShown", label = "Unaligned Parts Shown" },
	{ aliases = {"receiveage","showreceiveage"}, offAliases = {"unreceiveage","noreceiveage"}, service = "PhysicsSettings", property = "IsReceiveAgeShown", label = "Receive Age Shown" },
	{ aliases = {"interpolationthrottle","showinterpolationthrottle"}, offAliases = {"uninterpolationthrottle","nointerpolationthrottle"}, service = "PhysicsSettings", property = "IsInterpolationThrottleShown", label = "Interpolation Throttle Shown" },
	{ aliases = {"phystree","physicstree"}, offAliases = {"unphystree","nophysicstree"}, service = "PhysicsSettings", property = "IsTreeShown", label = "Physics Tree Shown" },
	{ aliases = {"decompositiongeometry","showdecomposition"}, offAliases = {"undecompositiongeometry","nodecomposition"}, service = "PhysicsSettings", property = "ShowDecompositionGeometry", label = "Decomposition Geometry" },
	{ aliases = {"drawcontactsforce","contactsnetforce"}, offAliases = {"undrawcontactsforce","nocontactsnetforce"}, service = "PhysicsSettings", property = "DrawContactsNetForce", label = "Draw Contacts Net Force" },
	{ aliases = {"drawconstraintsforce","constraintsnetforce"}, offAliases = {"undrawconstraintsforce","noconstraintsnetforce"}, service = "PhysicsSettings", property = "DrawConstraintsNetForce", label = "Draw Constraints Net Force" },
	{ aliases = {"drawtotalforce","totalnetforce"}, offAliases = {"undrawtotalforce","nototalnetforce"}, service = "PhysicsSettings", property = "DrawTotalNetForce", label = "Draw Total Net Force" },
	{ aliases = {"forceinstancenames","drawforcenames"}, offAliases = {"unforceinstancenames","noforcenames"}, service = "PhysicsSettings", property = "ShowInstanceNamesForDrawnForcesAndTorques", label = "Force Instance Names" },
	{ aliases = {"renderboundingboxes","showboundingboxes"}, offAliases = {"unrenderboundingboxes","noboundingboxes"}, service = "RenderSettings", property = "ShowBoundingBoxes", label = "Render Bounding Boxes" },
	{ aliases = {"rendercsgtriangles","rendercsgdebug"}, offAliases = {"unrendercsgtriangles","norendercsgdebug"}, service = "RenderSettings", property = "RenderCSGTrianglesDebug", label = "Render CSG Triangles Debug" },
	{ aliases = {"renderfrm","enablefrm"}, offAliases = {"unrenderfrm","disablefrm"}, service = "RenderSettings", property = "EnableFRM", label = "Frame Rate Manager" },
	{ aliases = {"eagerbulkexecution","renderbulk"}, offAliases = {"uneagerbulkexecution","norenderbulk"}, service = "RenderSettings", property = "EagerBulkExecution", label = "Eager Bulk Execution" },
	{ aliases = {"exportmergebymaterial","mergebymaterial"}, offAliases = {"unexportmergebymaterial","nomergebymaterial"}, service = "RenderSettings", property = "ExportMergeByMaterial", label = "Export Merge By Material" },
	{ aliases = {"soundwarnings","reportsoundwarnings"}, offAliases = {"unsoundwarnings","noreportsoundwarnings"}, service = "DebugSettings", property = "ReportSoundWarnings", label = "Report Sound Warnings" },
	{ aliases = {"videocapture","videocaptureenabled"}, offAliases = {"unvideocapture","novideocapture"}, service = "GameSettings", property = "VideoCaptureEnabled", label = "Video Capture Enabled" },
}

NAmanage.EngineSettings.numberCommands = {
	{ aliases = {"forcedrawscale","forcevisualscale"}, service = "PhysicsSettings", property = "ForceDrawScale", label = "Force Draw Scale", usage = "forcedrawscale <number>", min = 0, max = 1000 },
	{ aliases = {"torquedrawscale","torquevisualscale"}, service = "PhysicsSettings", property = "TorqueDrawScale", label = "Torque Draw Scale", usage = "torquedrawscale <number>", min = 0, max = 1000 },
	{ aliases = {"fluidforcedrawscale","fluidforcescale"}, service = "PhysicsSettings", property = "FluidForceDrawScale", label = "Fluid Force Draw Scale", usage = "fluidforcedrawscale <number>", min = 0, max = 1000 },
	{ aliases = {"forcesmoothingsteps","forcevisualsteps"}, service = "PhysicsSettings", property = "ForceVisualizationSmoothingSteps", label = "Force Smoothing Steps", usage = "forcesmoothingsteps <0-100>", min = 0, max = 100, integer = true },
	{ aliases = {"throttleadjusttime","physadjusttime"}, service = "PhysicsSettings", property = "ThrottleAdjustTime", label = "Throttle Adjust Time", usage = "throttleadjusttime <seconds>", min = 0, max = 120 },
	{ aliases = {"renderautofrm","autofrmlevel"}, service = "RenderSettings", property = "AutoFRMLevel", label = "Auto FRM Level", usage = "renderautofrm <number>", min = 0, max = 21, integer = true },
	{ aliases = {"meshcachesize","rendermeshcache"}, service = "RenderSettings", property = "MeshCacheSize", label = "Mesh Cache Size", usage = "meshcachesize <number>", min = 0, integer = true },
}

NAmanage.EngineSettings.extraSavedSettings = {
	{ service = "NetworkSettings", property = "IncomingReplicationLag", label = "Incoming Replication Lag", kind = "number" },
	{ service = "PhysicsSettings", property = "PhysicsEnvironmentalThrottle", label = "Physics Environmental Throttle", kind = "number" },
}

NAmanage.EngineSettings.retiredKeys = {
	"NetworkSettings.NetworkEmulationEnabled",
	"NetworkSettings.InboundNetworkLossPercent",
	"NetworkSettings.OutboundNetworkLossPercent",
	"NetworkSettings.InboundNetworkMinDelayMs",
	"NetworkSettings.InboundNetworkMaxDelayMs",
	"NetworkSettings.OutboundNetworkMinDelayMs",
	"NetworkSettings.OutboundNetworkMaxDelayMs",
}

NAmanage.EngineSettings.cleanupRetired = function()
	return nil
end

NAmanage.EngineSettings.loadSaved = function()
	return nil
end

for _, entry in NAmanage.EngineSettings.boolCommands do
	cmd.add(entry.aliases, {entry.usage or (entry.aliases[1].." [on/off]"), "Set "..entry.label}, function(...)
		const args = {...}
		NAmanage.EngineSettings.setBool(entry, NAmanage.EngineSettings.parseBool(args[1], true))
	end)
	if entry.offAliases then
		cmd.add(entry.offAliases, {entry.offAliases[1], "Disable "..entry.label}, function()
			NAmanage.EngineSettings.setBool(entry, false)
		end)
	end
end

for _, entry in NAmanage.EngineSettings.numberCommands do
	cmd.add(entry.aliases, {entry.usage, "Set "..entry.label}, function(value)
		NAmanage.EngineSettings.setNumber(entry, value)
	end, true)
end

cmd.add({"reloadassets","renderreloadassets"},{"reloadassets","Set RenderSettings.ReloadAssets"},function()
	NAmanage.EngineSettings.set("RenderSettings", "ReloadAssets", true, "Reload Assets")
end)

cmd.add({"enginesettingsinfo","enginedebug","rblxsettingsinfo"},{"enginesettingsinfo","Show Roblox settings service diagnostics"},__NA_SPLIT_LAZY("part-011.lua", 163431, 164411, 0, "NA-split/common/part-011.lua:5313"))

cmd.add({"replicationlag", "backtrack"}, {"replicationlag (backtrack)", "Set IncomingReplicationLag"}, function(num)
	NAmanage.EngineSettings.setAndSave("NetworkSettings", "IncomingReplicationLag", tonumber(num) or 0, "Incoming Replication Lag")
end, true)

cmd.add({"animdata"}, {"animdata", "Shows you information about your current animations"}, function(num)
	NAmanage.EngineSettings.setAndSave("NetworkSettings", "ShowActiveAnimationAsset", true, "Show Active Animation Asset")
end, true)

cmd.add({"unanimdata"}, {"unanimdata", ""}, function(num)
	NAmanage.EngineSettings.setAndSave("NetworkSettings", "ShowActiveAnimationAsset", false, "Show Active Animation Asset")
end, true)

cmd.add({"sleepon"}, {"sleepon", "Enable AllowSleep"}, function()
	NAmanage.EngineSettings.setAndSave("PhysicsSettings", "AllowSleep", true, "Physics Allow Sleep")
end)

cmd.add({"unsleepon"}, {"unsleepon", "Disable AllowSleep"}, function()
	NAmanage.EngineSettings.setAndSave("PhysicsSettings", "AllowSleep", false, "Physics Allow Sleep")
end)

cmd.add({"throttle"}, {"throttle", "Set PhysicsEnvironmentalThrottle (1 = default, 2 = disabled)"}, function(num)
	NAmanage.EngineSettings.setAndSave("PhysicsSettings", "PhysicsEnvironmentalThrottle", tonumber(num) or 1, "Physics Environmental Throttle")
end, true)

cmd.add({"quality","qualitylevel"},{"quality <1-21>","Manage rendering quality settings"},__NA_SPLIT_LAZY("part-011.lua", 165830, 166784, 0, "NA-split/common/part-011.lua:5362"))

cmd.add({"logphysics"}, {"logphysics", "Enable Physics Error Logging"}, function()
	settings():GetService("NetworkSettings").PrintPhysicsErrors = true
	NAmanage.jlCfg.PhysicsLog = true
	NAmanage.jlSave()
end)

cmd.add({"nologphysics"}, {"nologphysics", "Disable Physics Error Logging"}, function()
	settings():GetService("NetworkSettings").PrintPhysicsErrors = false
	NAmanage.jlCfg.PhysicsLog = false
	NAmanage.jlSave()
end)

cmd.add({"norender"},{"norender","Disable 3d Rendering to decrease the amount of CPU the client uses"},function()
	__lt.cm("RunService", "Set3dRenderingEnabled", false)
end)

cmd.add({"render"},{"render","Enable 3d Rendering"},function()
	__lt.cm("RunService", "Set3dRenderingEnabled", true)
end)

cmd.add({"noreset","disablereset"},{"noreset","disable reset button"},function()
	__lt.cm("StarterGui", "SetCore", "ResetButtonCallback",false)
end,true)

cmd.add({"resetbtn","enablereset"},{"resetbtn","enable reset button"},function()
	__lt.cm("StarterGui", "SetCore", "ResetButtonCallback",true)
end,true)

oofing = false

cmd.add({"loopoof"},{"loopoof","Loops everyone's character sounds (everyone can hear)"},function()
	oofing = true
	repeat Wait(0.1)
		for _, player in __lt.cm("Players", "GetPlayers") do
			const char = player.Character
			const head = getHead(char)
			if head then
				for _, child in head:GetChildren() do
					if child:IsA("Sound") and not child.Playing then
						child.Playing = true
					end
				end
			end
		end
	until not oofing
end)

cmd.add({"unloopoof"},{"unloopoof","Stops the oof chaos"},function()
	oofing = false
end)

cmd.add({"strengthen"},{"strengthen","Makes your character more dense (CustomPhysicalProperties)"},function(...)
	const args={...}
	const density = math.clamp(tonumber(args[1]) or 100, 0.01, 100)
	for _,child in (getChar() and getChar():QueryDescendants("BasePart") or {}) do
		pcall(function()
			child.CustomPhysicalProperties=PhysicalProperties.new(density,0.3,0.5)
		end)
	end
	if NAmanage.RebuildVelocityWalkSpeedHelper then
		NAmanage.RebuildVelocityWalkSpeedHelper()
	end
end,true)

cmd.add({"unweaken","unstrengthen"},{"unweaken (unstrengthen)","Sets your characters CustomPhysicalProperties to default"},function()
	for _,child in (getChar() and getChar():QueryDescendants("BasePart") or {}) do
		pcall(function()
			child.CustomPhysicalProperties=PhysicalProperties.new(0.7,0.3,0.5)
		end)
	end
	if NAmanage.RebuildVelocityWalkSpeedHelper then
		NAmanage.RebuildVelocityWalkSpeedHelper()
	end
end)

cmd.add({"weaken"},{"weaken","Makes your character less dense"},function(...)
	const args={...}
	const density = math.clamp(tonumber(args[1]) or 0.01, 0.01, 100)
	for _,child in (getChar() and getChar():QueryDescendants("BasePart") or {}) do
		pcall(function()
			child.CustomPhysicalProperties=PhysicalProperties.new(density,0.3,0.5)
		end)
	end
	if NAmanage.RebuildVelocityWalkSpeedHelper then
		NAmanage.RebuildVelocityWalkSpeedHelper()
	end
end,true)
