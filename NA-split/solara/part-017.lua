NAmanage.FastProximityPromptsUntrack = function(pp, restore)
	const state = NAStuff.fastProximityPrompts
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

NAmanage.FastProximityPromptsDisable = function()
	const state = NAStuff.fastProximityPrompts
	state.active = false
	NAlib.disconnect("fastpp")
	NAmanage.clrWsH("fastpp_duration")
	const prompts = {}
	for pp in state.prompts do
		prompts[#prompts + 1] = pp
	end
	for i = 1, #prompts do
		NAmanage.FastProximityPromptsUntrack(prompts[i], true)
	end
end

cmd.add({"instantproximityprompts","instantpp","ipp"},{"instantproximityprompts (instantpp,ipp)","Sets proximity prompt HoldDuration values to 0"},__NA_SPLIT_LAZY("part-017.lua", 947, 1502, 0, "NA-split/common/part-017.lua:30"))

cmd.add({"uninstantproximityprompts","uninstantpp","unipp"},{"uninstantproximityprompts (uninstantpp,unipp)","Restores tracked proximity prompt HoldDuration values"},function()
	NAmanage.InstantProximityPromptsDisable()
end)

cmd.add({"fastprompts","fastproximityprompts","fastpp"},{"fastprompts [speed] (fastproximityprompts,fastpp)","Makes proximity prompts use the specified speed multiplier, defaulting to 2x"},__NA_SPLIT_LAZY("part-017.lua", 1927, 2690, 0, "NA-split/common/part-017.lua:56"))

cmd.add({"unfastprompts","unfastproximityprompts","unfastpp"},{"unfastprompts (unfastproximityprompts,unfastpp)","Restores tracked proximity prompt HoldDuration values"},function()
	NAmanage.FastProximityPromptsDisable()
end)

NAStuff.ppWalls = {
	active = false;
	prompts = NAmanage.ensureWeakKeyTable();
}

NAmanage.PromptWallsTrack = __NA_SPLIT_LAZY("part-017.lua", 3042, 3940, 0, "NA-split/common/part-017.lua:93")

NAmanage.PromptWallsUntrack = function(pp, restore)
	const state = NAStuff.ppWalls
	const rec = state.prompts[pp]
	if not rec then
		return
	end
	state.prompts[pp] = nil
	rec.conn = NAmanage.tryDisconnect(rec.conn)
	if restore == true then
		pcall(function()
			if pp.RequiresLineOfSight ~= rec.restore then
				pp.RequiresLineOfSight = rec.restore
			end
		end)
	end
end

NAmanage.PromptWallsDisable = function()
	const state = NAStuff.ppWalls
	state.active = false
	NAmanage.clrWsH("ppwalls")
	const prompts = {}
	for pp in state.prompts do
		prompts[#prompts + 1] = pp
	end
	for _, pp in prompts do
		NAmanage.PromptWallsUntrack(pp, true)
	end
end

NAmanage.RegisterUnloadCleanup("promptwalls_restore", NAmanage.PromptWallsDisable)

cmd.add({"promptwalls","proximitypromptwalls","ppwalls"},{"promptwalls (proximitypromptwalls,ppwalls)","Allows proximity prompts to be used through walls"},__NA_SPLIT_LAZY("part-017.lua", 4869, 5387, 0, "NA-split/common/part-017.lua:165"))

cmd.add({"unpromptwalls","unproximitypromptwalls","unppwalls"},{"unpromptwalls (unproximitypromptwalls,unppwalls)","Restores the original proximity prompt wall checks"},function()
	NAmanage.PromptWallsDisable()
	DebugNotif("Prompt wall checks restored",2)
end)

cmd.add({"enableproximitypromptservice","enablepps","epps","ppson","ppon"},{"enableproximitypromptservice (enablepps,epps,ppson,ppon)","enable proximity prompt buttons"},function()
	SafeGetService("ProximityPromptService",false).Enabled = true
end,true)

cmd.add({"disableproximitypromptservice","disablepps","dpps","ppsoff","ppoff"},{"disableproximitypromptservice (disablepps,dpps,ppsoff,ppoff)","disable proximity prompt buttons"},function()
	SafeGetService("ProximityPromptService",false).Enabled = false
end,true)

cmd.add({"enableproximityprompts","enableprox","enprox","enprx","enpp"},{"enableproximityprompts [name]","Enable ProximityPrompts (all or matching)"},function(...)
	const term = Lower(Concat({...}," "))
	NAindex.init()
	for _,obj in InstancesTbl.proxy do
		if obj and obj.Parent then
			if term=="" or Find(Lower(obj.Name), term) then
				obj.Enabled = true
			end
		end
	end
end,true)

cmd.add({"disableproximityprompts","disableprox","disprox","dprx","dpp"},{"disableproximityprompts [name]","Disable ProximityPrompts (all or matching)"},function(...)
	const term = Lower(Concat({...}," "))
	NAindex.init()
	for _,obj in InstancesTbl.proxy do
		if obj and obj.Parent then
			if term=="" or Find(Lower(obj.Name), term) then
				obj.Enabled = false
			end
		end
	end
end,true)

proxyEnableLoopState = {active=false;}

NAmanage.StopProximityPromptEnableWatcher = function()
	const state = proxyEnableLoopState
	if state then
		state.active = false
		if type(state.records) == "table" then
			for _, record in state.records do
				for _, conn in record do
					pcall(function()
						if conn and type(conn.Disconnect) == "function" then
							conn:Disconnect()
						end
					end)
				end
			end
		end
	end
	NAlib.disconnect("loopenableproximityprompts_add")
	proxyEnableLoopState = nil
end

NAmanage.StartProximityPromptEnableWatcher = __NA_SPLIT_LAZY("part-017.lua", 7570, 9767, 0, "NA-split/common/part-017.lua:247")

cmd.add({"loopenableproximityprompts","loopenableprox","lenprox","lenpp"},{"loopenableproximityprompts [name]","Continuously enable ProximityPrompts (all or matching)"},function(...)
	NAmanage.StartProximityPromptEnableWatcher(Concat({...}," "))
end,true)

cmd.add({"unloopenableproximityprompts","unloopenableprox","unlenprox","unlenpp"},{"unloopenableproximityprompts","Stop enabling loop"},function()
	NAmanage.StopProximityPromptEnableWatcher()
end)

NAmanage.rigPromptErr = function(n, er)
	er=tostring(er or "unknown error"):gsub("[\r\n]", " ")
	if #er > 240 then
		er=er:sub(1, 240).."..."
	end
	DoNotif(n.." failed: "..er, 8, "Rig Type")
end

NAmanage.runRigPrompt = __NA_SPLIT_LAZY("part-017.lua", 10463, 12304, 0, "NA-split/common/part-017.lua:350")

cmd.add({"r6"},{"r6","Shows a prompt that will switch your character rig type into R6"},function()
	NAmanage.runRigPrompt("R6", Enum.HumanoidRigType.R6)
end)

cmd.add({"r15"},{"r15","Shows a prompt that will switch your character rig type into R15"},function()
	NAmanage.runRigPrompt("R15", Enum.HumanoidRigType.R15)
end)

cmd.add({"breakvelocity","breakv","bvel","zvel","zerovel","stopvel","brkvel"},{"breakvelocity (breakv,bvel,zvel,zerovel,stopvel,brkvel)","Sets your character's velocity to zero momentarily"},function()
	const char=getChar()
	if not char then
		DoNotif("Character unavailable",2)
		return
	end
	const zero=Vector3.zero
	const stopAt=time()+1
	repeat
		for _,part in char:QueryDescendants("BasePart") do
			NAlib.setProperty(part,"AssemblyLinearVelocity",zero)
			NAlib.setProperty(part,"AssemblyAngularVelocity",zero)
			NAlib.setProperty(part,"Velocity",zero)
			NAlib.setProperty(part,"RotVelocity",zero)
		end
		Wait()
	until time()>=stopAt or not char.Parent
end)

_na_env.NamelessMaxSlopeAngle = nil
NAStuff.loopmsa = false

function applyMaxSlopeAngle(amount, notify)
	const humanoid = getHum()
	if humanoid then
		humanoid.MaxSlopeAngle = amount
		if notify then
			DebugNotif(Format("Set MaxSlopeAngle to %s", tostring(amount)), 2)
		end
		return humanoid
	end
	if notify then
		DebugNotif("Humanoid not found or invalid.", 2)
	end
	return nil
end

cmd.add({"maxslopeangle", "msa"}, {"maxslopeangle <number> (msa)", "Changes your character's MaxSlopeAngle"}, function(...)
	const args = {...}
	const amount = tonumber(args[1]) or 89
	applyMaxSlopeAngle(amount, true)
end,true)

cmd.add({"loopmaxslopeangle", "loopmsa", "lmsa"}, {"loopmaxslopeangle <number> (loopmsa,lmsa)", "Loop MaxSlopeAngle"}, __NA_SPLIT_LAZY("part-017.lua", 14087, 14888, 0, "NA-split/common/part-017.lua:481"),true)

cmd.add({"unloopmaxslopeangle", "unloopmsa", "unlmsa"}, {"unloopmaxslopeangle (unloopmsa,unlmsa)", "Disable loop MaxSlopeAngle"}, function()
	NAStuff.loopmsa = false
	_na_env.NamelessMaxSlopeAngle = nil
	NAlib.disconnect("loopmsa_apply")
	NAlib.disconnect("loopmsa_char")
end)

-- garbage that needs to be changed to something else

NAStuff._godEnabled = NAStuff._godEnabled or false
NAStuff._godMethod  = NAStuff._godMethod  or "nohooks_strong"
NAStuff._godTarget  = NAStuff._godTarget  or 1e9
NAStuff._godOrig    = NAStuff._godOrig    or {}
NAStuff._godSignals = NAStuff._godSignals or {}
NAStuff._godHumRef  = NAStuff._godHumRef  or nil
NAStuff._godHooked  = NAStuff._godHooked  or false
NAStuff._godOldNC   = NAStuff._godOldNC   or nil
NAStuff._godOldNI   = NAStuff._godOldNI   or nil
NAStuff._godStrong  = NAStuff._godStrong  or true

NAmanage.God_ClearSignals = function()
	NAlib.disconnect("godmode")
	NAlib.disconnect("god_char")
	NAlib.disconnect("god_loops")
	for _,arr in NAStuff._godSignals do
		for _,c in arr do if c then c:Disconnect() end end
	end
	for k in NAStuff._godSignals do NAStuff._godSignals[k] = nil end
end

NAmanage.God_UnhookMeta = function()
	if NAStuff._godHooked and NAStuff._godOldNC and NAStuff._godOldNI and typeof(getrawmetatable)=="function" and typeof(setreadonly)=="function" then
		const mt = getrawmetatable(game)
		const ro = isreadonly and isreadonly(mt)
		if ro then setreadonly(mt,false) end
		mt.__namecall = NAStuff._godOldNC
		mt.__newindex = NAStuff._godOldNI
		if ro then setreadonly(mt,true) end
	end
	NAStuff._godHooked, NAStuff._godOldNC, NAStuff._godOldNI = false, nil, nil
end

NAmanage.God_CommonApply = function(h)
	if not h then return end
	NAStuff._godHumRef = h
	if NAStuff._godOrig[h] == nil then
		NAStuff._godOrig[h] = { max = h.MaxHealth, bjd = NAlib.isProperty(h,"BreakJointsOnDeath") }
	end
	if h.MaxHealth < NAStuff._godTarget then NAlib.setProperty(h,"MaxHealth", NAStuff._godTarget) end
	if h.Health < h.MaxHealth then NAlib.setProperty(h,"Health", h.MaxHealth) end
	if NAlib.isProperty(h,"BreakJointsOnDeath") ~= false then NAlib.setProperty(h,"BreakJointsOnDeath", false) end
end

NAmanage.God_WireNoHooks = __NA_SPLIT_LAZY("part-017.lua", 17131, 20302, 0, "NA-split/common/part-017.lua:563")

NAmanage.God_HookMeta = __NA_SPLIT_LAZY("part-017.lua", 20331, 21996, 0, "NA-split/common/part-017.lua:627")

NAmanage.God_GetAltSignal = function(lp)
	local sig
	const ok = pcall(function()
		sig = lp and lp.Kill
	end)
	if ok and sig then
		return sig
	end
	return nil
end

NAmanage.God_CanAltRepSignal = function()
	return typeof(replicatesignal)=="function" and NAmanage.God_GetAltSignal(Services.Players.LocalPlayer) ~= nil
end

NAmanage.God_SetAltStates = function(h, enabled)
	if not h then return end
	pcall(function() h:SetStateEnabled(15, enabled) end)
	pcall(function() h:SetStateEnabled(1, enabled) end)
	pcall(function() h:SetStateEnabled(0, enabled) end)
	pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Dead, enabled) end)
	pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled) end)
	pcall(function() h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled) end)
end

NAmanage.God_SetAltHealth = __NA_SPLIT_LAZY("part-017.lua", 22864, 23690, 0, "NA-split/common/part-017.lua:703")

NAmanage.God_AltRepSignal = function(h)
	if not h or typeof(replicatesignal)~="function" then
		return false
	end
	const sig = NAmanage.God_GetAltSignal(Services.Players.LocalPlayer)
	if not sig then
		return false
	end
	NAmanage.God_SetAltStates(h, false)
	const rsOk = pcall(function() replicatesignal(sig) end)
	if not rsOk then
		return false
	end
	return NAmanage.God_SetAltHealth(h)
end

NAmanage.God_Enable = __NA_SPLIT_LAZY("part-017.lua", 24127, 25564, 0, "NA-split/common/part-017.lua:751")

NAmanage.God_Disable = function()
	NAStuff._godEnabled = false
	NAmanage.God_ClearSignals()
	NAmanage.God_UnhookMeta()
	const h = getHum()
	const o = h and NAStuff._godOrig[h]
	if h and o then
		NAlib.setProperty(h,"MaxHealth", o.max or 100)
		NAlib.setProperty(h,"Health", o.max or 100)
		if o.bjd ~= nil then NAlib.setProperty(h,"BreakJointsOnDeath", o.bjd) end
		NAmanage.God_SetAltStates(h, true)
	end
	for k in NAStuff._godOrig do NAStuff._godOrig[k] = nil end
	NAStuff._godHumRef = nil
end

cmd.add({"godmode","god"},{"godmode (god)","Pick and enable an invincibility method"},__NA_SPLIT_LAZY("part-017.lua", 26168, 28788, 0, "NA-split/common/part-017.lua:820"))

cmd.add({"ungodmode","ungod"},{"ungodmode (ungod)","Disable invincibility"},function()
	NAmanage.God_Disable()
end)

cmd.add({"controllock","ctrllock"},{"controllock (ctrllock)","Set Shiftlock keys to Control for this session"},function()
	if not IsOnPC then DebugNotif("PC-only feature") return end
	NAmanage.ControlLock_Apply("LeftControl,RightControl")
end)

cmd.add({"uncontrollock","unctrllock"},{"uncontrollock (unctrllock)","Restore Shiftlock keys to default (Shift)"},function()
	if not IsOnPC then DebugNotif("PC-only feature") return end
	NAmanage.ControlLock_Apply("LeftShift,RightShift")
end)

cmd.add({"resetlock"}, {"resetlock", "Resets your Shiftlock keybinds to default (LeftShift)"}, function()
	const player = LocalPlayer
	const mouseLockController = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")
	const boundKeys = mouseLockController:WaitForChild("BoundKeys")

	boundKeys.Value = "LeftShift,RightShift"

	DebugNotif("Reset your Shiftlock keybinds to Shift")
end)

--[[
cmd.add({"autoreport"}, {"autoreport", "Automatically reports players to get them banned"}, function()
	ReportKeywords = {
		kid = "Bullying",
		youtube = "Offsite Links",
		date = "Dating",
		hack = "Cheating/Exploiting",
		idiot = "Bullying",
		fat = "Bullying",
		exploit = "Cheating/Exploiting",
		cheat = "Cheating/Exploiting",
		noob = "Bullying",
		clown = "Bullying",
	}

	function CheckIfReportable(message)
		message = message:lower()
		for keyword, reason in ReportKeywords do
			if message:find(keyword) then
				return keyword, reason
			end
		end
		return nil, nil
	end

	function MonitorPlayerChat(player)
		if player == LocalPlayer then return end

		player.Chatted:Connect(function(message)
			keyword, reason = CheckIfReportable(message)
			if keyword and reason then
				DebugNotif(Format("Reported %s", nameChecker(player)).." | "..Format("Reason - %s", reason))

				if reportplayer then
					reportplayer(player, reason, Format("Saying %s", keyword))
				else
					__lt.cm("Players", "ReportAbuse", player, reason, Format("Saying %s", keyword))
				end
			end
		end)
	end

	for _, player in __lt.cm("Players", "GetPlayers") do
		MonitorPlayerChat(player)
	end

	Players.PlayerAdded:Connect(function(player)
		MonitorPlayerChat(player)
	end)
end)

]]
cmd.add({"flashlight","fl"},{"flashlight (fl)","Gives you a flashlight tool"},__NA_SPLIT_LAZY("part-017.lua", 31294, 35275, 0, "NA-split/common/part-017.lua:972"))

cmd.add({"light"},{"light <range> <brightness> <hexColor>","Gives your player dynamic light"},__NA_SPLIT_LAZY("part-017.lua", 35375, 36303, 0, "NA-split/common/part-017.lua:1114"), true)

cmd.add({"unlight","nolight"},{"unlight (nolight)","Removes dynamic light from your player"},function()
	if settingsLight.LIGHTER then
		settingsLight.LIGHTER:Destroy()
		settingsLight.LIGHTER = nil
	end
end)

cmd.add({"lighting","lightingcontrol"},{"lighting (lightingcontrol)","Manage lighting technology settings"},__NA_SPLIT_LAZY("part-017.lua", 36640, 37664, 0, "NA-split/common/part-017.lua:1151"))

cmd.add({"friend"}, {"friend <player>", "Sends a friend request to your target"}, __NA_SPLIT_LAZY("part-017.lua", 37752, 38677, 0, "NA-split/common/part-017.lua:1192"), true)

cmd.add({"unfriend"}, {"unfriend <player>", "Prompts to unfriend your target"}, __NA_SPLIT_LAZY("part-017.lua", 38769, 39680, 0, "NA-split/common/part-017.lua:1232"), true)

NAmanage.GetBlockedUserIdsSafe = NAmanage.GetBlockedUserIdsSafe or function()
	for _ = 1, 25 do
		local ok, ids = pcall(function()
			return __lt.cm("StarterGui", "GetCore", "GetBlockedUserIds")
		end)
		if ok and type(ids) == "table" then
			return ids
		end
		Wait(0.05)
	end
	return nil
end

NAmanage.IsBlockedUserId = NAmanage.IsBlockedUserId or function(userId, ids)
	userId = tonumber(userId)
	if not userId then
		return false
	end
	ids = type(ids) == "table" and ids or NAmanage.GetBlockedUserIdsSafe()
	if type(ids) ~= "table" then
		return false
	end
	for _, id in ids do
		if tonumber(id) == userId then
			return true
		end
	end
	return false
end

NAmanage.GetCorePromptGui = NAmanage.GetCorePromptGui or function()
	local ok, rg = pcall(function()
		return __lt.cm("CoreGui", "FindFirstChild", "RobloxGui")
	end)
	if not ok or not rg then
		return nil
	end
	local okFind, gui = pcall(function()
		return rg:FindFirstChild("PromptDialog", true) or rg:FindFirstChild("RobloxPromptGui", true)
	end)
	if okFind then
		return gui
	end
	return nil
end

NAmanage.WaitCorePromptClosed = NAmanage.WaitCorePromptClosed or __NA_SPLIT_LAZY("part-017.lua", 40863, 41475, 0, "NA-split/common/part-017.lua:1318")

NAmanage.GetFirstBlockTarget = NAmanage.GetFirstBlockTarget or function(list)
	if type(list) ~= "table" then
		return nil
	end
	for _, plr in list do
		if typeof(plr) == "Instance" and plr:IsA("Player") and plr ~= LocalPlayer and tonumber(plr.UserId) and plr.UserId >= 0 then
			return plr
		end
	end
	return nil
end

NAmanage.PromptBlockState = NAmanage.PromptBlockState or __NA_SPLIT_LAZY("part-017.lua", 41867, 42601, 0, "NA-split/common/part-017.lua:1363")

cmd.add({"block","blockuser"},{"block <player> (blockuser)","Open block / unblock prompt for target player"},function(p)
	const t = NAmanage.GetFirstBlockTarget(getPlr(p))
	if not t then
		DoNotif("No valid player found", 2)
		return
	end

	const ids = NAmanage.GetBlockedUserIdsSafe()
	const unblock = NAmanage.IsBlockedUserId(t.UserId, ids)
	if not NAmanage.PromptBlockState(t, unblock) then
		DoNotif("Failed to open block prompt for "..tostring(t.Name), 2)
	end
end,true)

cmd.add({"unblock","unblockuser"},{"unblock <player> (unblockuser)","Open unblock prompt for target player"},function(p)
	const t = NAmanage.GetFirstBlockTarget(getPlr(p))
	if not t then
		DoNotif("No valid player found", 2)
		return
	end

	if not NAmanage.PromptBlockState(t, true) then
		DoNotif("Failed to open unblock prompt for "..tostring(t.Name), 2)
	end
end,true)

NAmanage.NAgetFriendCircles=__NA_SPLIT_LAZY("part-017.lua", 43510, 45033, 0, "NA-split/common/part-017.lua:1423")

NAmanage.SocialClientGetService = NAmanage.SocialClientGetService or function()
	return SafeGetService("SocialService")
end

NAmanage.SocialClientGetLocalPlayer = NAmanage.SocialClientGetLocalPlayer or function()
	return Services.Players and Services.Players.LocalPlayer or nil
end

NAmanage.SocialClientResolveUserId = NAmanage.SocialClientResolveUserId or __NA_SPLIT_LAZY("part-017.lua", 45404, 45925, 0, "NA-split/common/part-017.lua:1504")

NAmanage.SocialClientPromptInvite = NAmanage.SocialClientPromptInvite or __NA_SPLIT_LAZY("part-017.lua", 46003, 47731, 0, "NA-split/common/part-017.lua:1523")

NAmanage.SocialClientEventTitle = NAmanage.SocialClientEventTitle or function(event)
	if type(event) ~= "table" then
		return "Unknown Event"
	end
	return tostring(event.DisplayTitle or event.Title or event.Id or "Unknown Event")
end

NAmanage.SocialClientEventTime = NAmanage.SocialClientEventTime or function(value)
	if type(value) ~= "table" then
		return "Unknown"
	end
	local year = tonumber(value.Year)
	local month = tonumber(value.Month)
	local day = tonumber(value.Day)
	local hour = tonumber(value.Hour) or 0
	local minute = tonumber(value.Minute) or 0
	if year and month and day then
		return Format("%04d-%02d-%02d %02d:%02d", year, month, day, hour, minute)
	end
	return "Unknown"
end

NAmanage.SocialClientEventInfoText = NAmanage.SocialClientEventInfoText or __NA_SPLIT_LAZY("part-017.lua", 48532, 49425, 0, "NA-split/common/part-017.lua:1597")

NAmanage.SocialClientOpenEventPopup = NAmanage.SocialClientOpenEventPopup or __NA_SPLIT_LAZY("part-017.lua", 49507, 50713, 0, "NA-split/common/part-017.lua:1621")

NAmanage.SocialClientShowEvents = NAmanage.SocialClientShowEvents or __NA_SPLIT_LAZY("part-017.lua", 50787, 52833, 0, "NA-split/common/part-017.lua:1667")

NAmanage.SocialClientShowEventInfo = NAmanage.SocialClientShowEventInfo or __NA_SPLIT_LAZY("part-017.lua", 52913, 53683, 0, "NA-split/common/part-017.lua:1731")

NAmanage.SocialClientPromptRsvp = NAmanage.SocialClientPromptRsvp or __NA_SPLIT_LAZY("part-017.lua", 53757, 54410, 0, "NA-split/common/part-017.lua:1756")

NAmanage.SocialClientPromptFeedback = NAmanage.SocialClientPromptFeedback or function()
	const service = NAmanage.SocialClientGetService()
	if not service or type(service.PromptFeedbackSubmissionAsync) ~= "function" then
		DoNotif("Feedback submission is unavailable on this client.", 4, "Social")
		return false
	end
	local ok, result = pcall(function()
		return service:PromptFeedbackSubmissionAsync()
	end)
	if not ok then
		DoNotif("Feedback prompt failed: "..tostring(result), 5, "Social")
		return false
	end
	return true, result
end

cmd.add({"invitefriends","invite"},{"invitefriends [username/userId] (invite)","Opens Roblox's client invite prompt, optionally targeting a user"},function(target)
	NAmanage.SocialClientPromptInvite(target)
end)

cmd.add({"experienceevents","events"},{"experienceevents (events)","Shows upcoming experience events with copy/details/RSVP options"},function()
	NAmanage.SocialClientShowEvents()
end)

cmd.add({"eventinfo"},{"eventinfo <eventId>","Shows an experience event with copy/details/RSVP options"},function(eventId)
	NAmanage.SocialClientShowEventInfo(eventId)
end,true)

cmd.add({"rsvpevent","eventrsvp"},{"rsvpevent <eventId> (eventrsvp)","Opens Roblox's RSVP prompt for an experience event"},function(eventId)
	NAmanage.SocialClientPromptRsvp(eventId)
end,true)

cmd.add({"feedback"},{"feedback","Opens Roblox's client experience feedback prompt"},function()
	NAmanage.SocialClientPromptFeedback()
end)

cmd.add({"friendweb","fweb"},{"friendweb (fweb)","Finds friend circles in the current server"},__NA_SPLIT_LAZY("part-017.lua", 56000, 57396, 0, "NA-split/common/part-017.lua:1814"))

cmd.add({"massfollowedinto"}, {"massfollowedinto", "Shows everyone in the server that followed someone into the game"}, __NA_SPLIT_LAZY("part-017.lua", 57522, 58475, 0, "NA-split/common/part-017.lua:1852"))

cmd.add({"tweengotocampos","tweentocampos","tweentcp"}, {"tweengotocampos (tweentcp)","Another version of goto camera position but bypassing more anti-cheats"}, __NA_SPLIT_LAZY("part-017.lua", 58642, 59231, 0, "NA-split/common/part-017.lua:1882"));

cmd.add({"delete","remove","del"}, {"delete {partname} (remove, del)","Removes any part with a certain name from the workspace"}, function(...)
	local deleteCount = 0;
	const args = {
		...
	};
	const targetName = Concat(args, " ");
	for _, d in Services.Workspace:QueryDescendants("Instance") do
		if d.Name:lower() == targetName:lower() then
			d:Destroy();
			deleteCount = deleteCount + 1;
		end;
	end;
	Wait();
	if deleteCount > 0 then
		DebugNotif("Deleted " .. deleteCount .. " instance(s) of '" .. targetName .. "'", 2.5);
	else
		DebugNotif("'" .. targetName .. "' not found to delete", 2.5);
	end;
end, true);

cmd.add({"deletefind", "removefind", "delfind"}, {"deletefind {partname} (removefind, delfind)", "Removes any part with a name containing the given text from the workspace"}, function(...)
	local deFind = 0
	const targetName = Concat({...}, " "):lower()

	for _, d in Services.Workspace:QueryDescendants("Instance") do
		if d.Name:lower():find(targetName) then
			d:Destroy()
			deFind = deFind + 1
		end
	end

	Wait()

	if deFind > 0 then
		DebugNotif("Deleted "..deFind.." instance(s) containing '"..targetName.."'", 2.5)
	else
		DebugNotif("No instances found containing '"..targetName.."'", 2.5)
	end
end, true)

cmd.add({"deletelighting", "removelighting", "removel", "ldel"},{"deletelighting (removelighting, removel, ldel)","Removes all descendants (objects) within Lighting."},function()
	for _, l in NAmanage.QueryDescendants(Services.Lighting, "Instance") do
		l:Destroy()
	end
end)

cmd.add({"lightingdisable", "disablelighting", "ldisable"},{"lightingdisable (disablelighting, ldisable)", "Disables all post-processing effects in Lighting instead of deleting them."},function()
	for _, inst in NAmanage.QueryDescendants(Services.Lighting, "PostEffect") do
		inst.Enabled = false
	end
end)

autoRemover = {}
autoRemoveConnection = nil

function handleDescendantAdd(part)
	if #autoRemover > 0 then
		if FindInTable(autoRemover, part.Name:lower()) then
			Defer(function()
				if part and part.Parent then
					part:Destroy()
				end
			end)
		end
	else
		if autoRemoveConnection then
			autoRemoveConnection:Disconnect()
			autoRemoveConnection = nil
		end
	end
end

cmd.add({"autodelete", "autoremove", "autodel"}, {"autodelete {partname} (autoremove, autodel)", "Removes any part with a certain name from the workspace on loop"}, __NA_SPLIT_LAZY("part-017.lua", 61673, 62185, 0, "NA-split/common/part-017.lua:1972"), true)

cmd.add({"unautodelete", "unautoremove", "unautodel"}, {"unautodelete {partname} (unautoremove, unautodel)", "Disables autodelete"}, __NA_SPLIT_LAZY("part-017.lua", 62330, 64004, 0, "NA-split/common/part-017.lua:1993"))

autoFinder = {}
finderConn = nil

function onAdd(obj)
	if #autoFinder > 0 then
		for _, kw in autoFinder do
			if obj.Name:lower():find(kw) then
				Defer(function()
					if obj and obj.Parent then
						obj:Destroy()
					end
				end)
				break
			end
		end
	else
		if finderConn then
			finderConn:Disconnect()
			finderConn = nil
		end
	end
end

cmd.add({"autodeletefind", "autoremovefind", "autodelfind"}, {"autodeletefind {name} (autoremovefind, autodelfind)", "Auto removes parts with names containing text"}, function(...)
	const args = {...}
	const kw = Concat(args, " "):lower()

	if not FindInTable(autoFinder, kw) then
		Insert(autoFinder, kw)
		for _, obj in Services.Workspace:QueryDescendants("Instance") do
			if obj.Name:lower():find(kw) then
				obj:Destroy()
			end
		end
	end

	if not finderConn then
		finderConn = NAmanage.wsAdd(onAdd)
	end

	Wait()
	DebugNotif("Auto deleting parts containing: "..kw, 2.5)
end, true)

cmd.add({"unautodeletefind", "unautoremovefind", "unautodelfind"}, {"unautodeletefind (unautoremovefind,unautodelfind)", "Stops autodeletefind"}, __NA_SPLIT_LAZY("part-017.lua", 65140, 66797, 0, "NA-split/common/part-017.lua:2119"))

cmd.add({"deleteclass", "removeclass", "dc"}, {"deleteclass {ClassName} (removeclass, dc)", "Removes any part with a certain classname from the workspace"}, function(...)
	const args = {...}
	const targetClass = args[1]:lower()
	local deleteCount = 0

	for _, part in Services.Workspace:QueryDescendants("Instance") do
		if part.ClassName:lower() == targetClass then
			part:Destroy()
			deleteCount = deleteCount + 1
		end
	end

	Wait()
	if deleteCount > 0 then
		DebugNotif("Deleted "..deleteCount.." instance(s) of class: "..targetClass, 2.5)
	else
		DebugNotif("No instances of class: "..targetClass.." found to delete", 2.5)
	end
end, true)

NAStuff.autoClassRemover = {}
NAStuff.autoClassConnection = nil

function handleClassDescendantAdd(part)
	if #NAStuff.autoClassRemover > 0 then
		if FindInTable(NAStuff.autoClassRemover, part.ClassName:lower()) then
			Defer(function()
				if part and part.Parent then
					part:Destroy()
				end
			end)
		end
	else
		if NAStuff.autoClassConnection then
			NAStuff.autoClassConnection:Disconnect()
			NAStuff.autoClassConnection = nil
		end
	end
end

cmd.add({"autodeleteclass", "autoremoveclass", "autodc"}, {"autodeleteclass {ClassName} (autoremoveclass, autodc)", "Removes any part with a certain classname from the workspace on loop"}, __NA_SPLIT_LAZY("part-017.lua", 68131, 68689, 0, "NA-split/common/part-017.lua:2241"), true)

cmd.add({"unautodeleteclass", "unautoremoveclass", "unautodc"}, {"unautodeleteclass {ClassName} (unautoremoveclass, unautodc)", "Disables autodeleteclass"}, __NA_SPLIT_LAZY("part-017.lua", 68858, 70681, 0, "NA-split/common/part-017.lua:2262"))

cmd.add({"chardelete", "charremove", "chardel", "cdelete", "cremove", "cdel"}, {"chardelete {partname} (charremove, chardel, cdelete, cremove, cdel)", "Removes any part with a certain name from your character"}, __NA_SPLIT_LAZY("part-017.lua", 70899, 71416, 0, "NA-split/common/part-017.lua:2344"), true)

cmd.add({"chardeletefind", "charremovefind", "chardelfind", "cdeletefind", "cremovefind", "cdelfind"}, {"chardeletefind {name} (charremovefind, chardelfind, cdeletefind, cremovefind, cdelfind)", "Removes parts in your character with names containing text"}, function(...)
	const args = {...}
	const kw = Concat(args, " "):lower()
	local count = 0

	for _, obj in NAmanage.QueryDescendants(Player.Character, "Instance") do
		if obj.Name:lower():find(kw) then
			obj:Destroy()
			count = count + 1
		end
	end

	Wait()
	if count > 0 then
		DebugNotif("Deleted "..count.." instance(s) containing '"..kw.."' in character", 2.5)
	else
		DebugNotif("Nothing found containing '"..kw.."' in character", 2.5)
	end
end, true)

cmd.add({"chardeleteclass", "charremoveclass", "chardeleteclassname", "cdc"}, {"chardeleteclass {ClassName} (charremoveclass, chardeleteclassname, cdc)", "Removes any part with a certain classname from your character"}, __NA_SPLIT_LAZY("part-017.lua", 72384, 72922, 0, "NA-split/common/part-017.lua:2384"), true)

NAStuff.activeTeleports = {};
originalIO.gotoNext = originalIO.gotoNext or {};

do
	const gotoNext = originalIO.gotoNext;
	const state = gotoNext.state or {
		teleporting = false,
		totalDuplicates = 0,
		duplicatesSessionOrder = {},
		tracerPart = nil,
		tracerConnection = nil,
		tracerHue = 0
	};
	gotoNext.state = state;
	function gotoNext.trim(str)
		if type(str) ~= "string" then
			return str;
		end;
		const trimmed = str:match("^%s*(.-)%s*$");
		return trimmed or str;
	end;
	function gotoNext.tokenizeArgs(rawArgs)
		const tokens = {};
		if not rawArgs or #rawArgs == 0 then
			return tokens;
		end;
		const combined = Concat(rawArgs, " ");
		if combined == "" then
			return tokens;
		end;
		const length = #combined;
		local index = 1;
		while index <= length do
			while index <= length and (combined:sub(index, index)):match("%s") do
				index = index + 1;
			end;
			if index > length then
				break;
			end;
			const ch = combined:sub(index, index);
			if ch == "\"" or ch == "'" then
				const quote = ch;
				index = index + 1;
				const buffer = {};
				while index <= length do
					const current = combined:sub(index, index);
					if current == quote then
						index = index + 1;
						break;
					end;
					buffer[(#buffer) + 1] = current;
					index = index + 1;
				end;
				tokens[(#tokens) + 1] = Concat(buffer);
			else
				const start = index;
				while index <= length and (not (combined:sub(index, index)):match("%s")) do
					index = index + 1;
				end;
				tokens[(#tokens) + 1] = combined:sub(start, index - 1);
			end;
		end;
		if #tokens == 0 then
			for _, value in rawArgs do
				if type(value) == "string" and value ~= "" then
					tokens[(#tokens) + 1] = value;
				end;
			end;
		end;
		for i = 1, #tokens do
			tokens[i] = gotoNext.trim(tokens[i]);
		end;
		return tokens;
	end;
	function gotoNext.buildSearchNames(rawPrefix, normalizedPrefix, index)
		const variants = {};
		const seen = {};
		const function add(name)
			if not name or name == "" then
				return;
			end;
			const canonical = name:lower();
			if not seen[canonical] then
				variants[(#variants) + 1] = name;
				seen[canonical] = true;
			end;
		end;
		const idx = tostring(index);
		add(idx);
		const normalized = normalizedPrefix and gotoNext.trim(normalizedPrefix) or nil;
		if normalized and normalized ~= "" then
			add(normalized .. " " .. idx);
			add(normalized .. idx);
		end;
		if rawPrefix and rawPrefix ~= "" then
			if not rawPrefix:match("%s$") then
				add(rawPrefix .. " " .. idx);
			end;
			add(rawPrefix .. idx);
		end;
		return variants;
	end;
	function gotoNext.extractIndexedToken(token)
		if type(token) ~= "string" then
			return nil;
		end;
		if token == "" then
			return nil;
		end;
		local head, digits = token:match("^(.-)(%-?%d+)%s*$");
		if not digits then
			return nil;
		end;
		local rawPrefix = head;
		local normalized = gotoNext.trim(rawPrefix or "");
		if normalized == "" then
			normalized = nil;
			rawPrefix = nil;
		end;
		return {
			raw = rawPrefix,
			normalized = normalized,
			number = tonumber(digits)
		};
	end;
	function gotoNext.sessionKey(objectType, normalizedLower, index)
		local keyPrefix = gotoNext.trim(normalizedLower or "");
		if keyPrefix ~= "" then
			keyPrefix = keyPrefix:lower();
		end;
		return (objectType or "Part") .. "|" .. keyPrefix .. "|" .. tostring(index);
	end;
	function gotoNext.notify(message, duration)
		DoNotif(message, duration or 3, "GotoNext");
	end;
	function gotoNext.clearTracer()
		if state.tracerConnection then
			state.tracerConnection:Disconnect();
			state.tracerConnection = nil;
		end;
		NAlib.disconnect("gotonext_tracer");
		if state.tracerPart and state.tracerPart.Parent then
			state.tracerPart:Destroy();
		end;
		state.tracerPart = nil;
	end;
	function gotoNext.setTracer(nextCFrame)
		gotoNext.clearTracer();
		if not nextCFrame then
			return;
		end;
		const tracer = InstanceNew("Part", Services.Workspace);
		tracer.Name = NAmanage.GetSessionInstanceName("GotoNextTracer");
		tracer.Anchored = true;
		tracer.CanCollide = false;
		tracer.Material = Enum.Material.Neon;
		tracer.Size = Vector3.new(2, 2, 2);
		tracer.CFrame = nextCFrame + Vector3.new(0, 3, 0);
		tracer.TopSurface = Enum.SurfaceType.Smooth;
		tracer.BottomSurface = Enum.SurfaceType.Smooth;
		state.tracerPart = tracer;
		state.tracerHue = 0;
		state.tracerConnection = NAlib.reconnect("gotonext_tracer", Services.RunService.Heartbeat:Connect(function(dt)
			if not state.tracerPart or (not state.tracerPart.Parent) then
				gotoNext.clearTracer();
				return;
			end;
			state.tracerHue = (state.tracerHue + dt * 0.5) % 1;
			state.tracerPart.Color = Color3.fromHSV(state.tracerHue, 1, 1);
		end));
	end;
	function gotoNext.fullPath(inst)
		if not inst then
			return "Unknown";
		end;
		const segments = {
			inst.Name
		};
		local parent = inst.Parent;
		while parent do
			Insert(segments, 1, parent.Name);
			parent = parent.Parent;
		end;
		return Concat(segments, ".");
	end;
	function gotoNext.isTypeMatch(objectType, inst)
		if objectType == "Part" then
			return inst:IsA("BasePart");
		elseif objectType == "Model" then
			return inst:IsA("Model");
		elseif objectType == "Folder" then
			return inst:IsA("Folder");
		end;
		return false;
	end;
	function gotoNext.buildNameIndex(objectType)
		const nameIndex = {};
		const queue = {
			Services.Workspace
		};
		local index = 1;
		while queue[index] do
			const current = queue[index];
			index += 1;
			for _, child in current:GetChildren() do
				if gotoNext.isTypeMatch(objectType, child) and child.Name and child.Name ~= "" then
					const lowered = child.Name:lower();
					local bucket = nameIndex[lowered];
					if not bucket then
						bucket = {};
						nameIndex[lowered] = bucket;
					end;
					Insert(bucket, {
						inst = child,
						parent = child.Parent
					});
				end;
				queue[(#queue) + 1] = child;
			end;
		end;
		return nameIndex;
	end;
	function gotoNext.findMatches(objectType, targetName, nameIndex)
		const matches = {};
		if not targetName or targetName == "" then
			return matches;
		end;
		const targetLower = targetName:lower();
		if type(nameIndex) == "table" then
			const bucket = nameIndex[targetLower];
			if not bucket then
				return matches;
			end;
			for _, info in bucket do
				const inst = info.inst;
				if inst and inst.Parent then
					Insert(matches, {
						inst = inst,
						parent = inst.Parent
					});
				end;
			end;
			return matches;
		end;
		const queue = {
			Services.Workspace
		};
		local index = 1;
		while queue[index] do
			const current = queue[index];
			index += 1;
			for _, child in current:GetChildren() do
				const isValid = gotoNext.isTypeMatch(objectType, child);
				if isValid and child.Name and child.Name:lower() == targetLower then
					Insert(matches, {
						inst = child,
						parent = child.Parent
					});
				end;
				queue[(#queue) + 1] = child;
			end;
		end;
		return matches;
	end;
	function gotoNext.resolveCFrame(inst)
		if not inst then
			return nil;
		end;
		if inst:IsA("BasePart") then
			return inst.CFrame;
		elseif inst:IsA("Model") then
			local ok, pivot = pcall(function()
				return inst:GetPivot();
			end);
			if ok then
				return pivot;
			end;
			const primary = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart");
			if primary then
				return primary.CFrame;
			end;
		end;
		return nil;
	end;
	function gotoNext.teleportToInstance(inst)
		const char = getChar();
		if not char then
			return false;
		end;
		const targetCFrame = gotoNext.resolveCFrame(inst);
		if not targetCFrame then
			return false;
		end;
		const hum = getHum(char);
		if hum then
			hum.Sit = false;
		end;
		pcall(function()
			NAmanage.UG_pivotModel(char, targetCFrame + Vector3.new(0, 4, 0));
		end);
		return true;
	end;
	function gotoNext.collectFolderParts(folder)
		const parts = {};
		for _, descendant in NAmanage.QueryDescendants(folder, "BasePart") do
			Insert(parts, descendant);
		end;
		table.sort(parts, function(a, b)
			return a:GetFullName() < b:GetFullName();
		end);
		return parts;
	end;
	function gotoNext.normalizeSelection(selection)
		const normalized = {};
		for _, inst in selection or {} do
			if inst and inst.Parent then
				Insert(normalized, {
					inst = inst,
					parent = inst.Parent
				});
			end;
		end;
		return normalized;
	end;
	function gotoNext.promptDuplicates(name, duplicates)
		const selectionEvent = InstanceNew("BindableEvent");
		local selected;
		local resolved = false;
		local window;
		const descriptionLines = {
			Format("Found %d duplicates for '%s'. Choose a starting instance or TP all.", #duplicates, name)
		};
		for idx, info in duplicates do
			Insert(descriptionLines, Format("%d) %s", idx, gotoNext.fullPath(info.inst)));
		end;
		const buttons = {};
		const function finalize(choice)
			if resolved then
				return;
			end;
			selected = choice;
			resolved = true;
			if window and window.Parent then
				window:Destroy();
			end;
			selectionEvent:Fire();
		end;
		for idx, info in duplicates do
			Insert(buttons, {
				Text = Format("Start #%d", idx),
				Callback = function()
					finalize({
						info.inst
					});
				end
			});
		end;
		Insert(buttons, {
			Text = Format("TP All (%d)", #duplicates),
			Callback = function()
				const all = {};
				for _, entry in duplicates do
					Insert(all, entry.inst);
				end;
				finalize(all);
			end
		});
		Insert(buttons, {
			Text = "Cancel",
			Callback = function()
				finalize(nil);
			end
		});
		window = Window({
			Title = "GotoNext",
			Description = Concat(descriptionLines, "\n"),
			Buttons = buttons
		});
		if window then
			window.AncestryChanged:Connect(function(_, parent)
				if not parent and (not resolved) then
					resolved = true;
					selected = nil;
					selectionEvent:Fire();
				end;
			end);
		end;
		selectionEvent.Event:Wait();
		selectionEvent:Destroy();
		return selected;
	end;
	function gotoNext.parseArgs(rawArgs)
		const tokens = gotoNext.tokenizeArgs(rawArgs);
		const args = {};
		for _, value in tokens do
			if type(value) == "string" and value ~= "" then
				Insert(args, value);
			end;
		end;
		const first = args[1];
		if not first then
			return nil, "Usage:\n- gotopartnext <start> [end] [delay]\n- gotopartnext <prefix> <start> [end] [delay]";
		end;
		local prefixRaw;
		local prefixNormalized;
		local startNum;
		local endNum;
		local delay;
		const function applyPrefix(rawCandidate, normalizedCandidate)
			if rawCandidate and rawCandidate ~= "" then
				if not prefixRaw then
					prefixRaw = rawCandidate;
				end;
			end;
			if normalizedCandidate and normalizedCandidate ~= "" then
				normalizedCandidate = gotoNext.trim(normalizedCandidate);
				if normalizedCandidate == "" then
					normalizedCandidate = nil;
				end;
			else
				normalizedCandidate = nil;
			end;
			if normalizedCandidate then
				if prefixNormalized and prefixNormalized ~= normalizedCandidate then
					return false;
				end;
				prefixNormalized = prefixNormalized or normalizedCandidate;
			end;
			if not prefixRaw and prefixNormalized then
				prefixRaw = prefixNormalized;
			end;
			return true;
		end;
		const second = args[2];
		const third = args[3];
		const fourth = args[4];
		const firstNumeric = tonumber(first);
		const firstInfo = gotoNext.extractIndexedToken(first);
		const secondNumeric = tonumber(second);
		const secondInfo = gotoNext.extractIndexedToken(second);
		const thirdNumeric = tonumber(third);
		const thirdInfo = gotoNext.extractIndexedToken(third);
		if firstNumeric then
			startNum = math.floor(firstNumeric);
			if secondNumeric then
				endNum = math.floor(secondNumeric);
				delay = tonumber(third);
			elseif secondInfo and secondInfo.number then
				if not applyPrefix(secondInfo.raw, secondInfo.normalized) then
					return nil, "Start/end names use different prefixes.";
				end;
				endNum = math.floor(secondInfo.number);
				delay = tonumber(third);
			else
				endNum = startNum;
				delay = tonumber(second);
			end;
		elseif firstInfo and firstInfo.number then
			if not applyPrefix(firstInfo.raw, firstInfo.normalized) then
				return nil, "Start/end names use different prefixes.";
			end;
			startNum = math.floor(firstInfo.number);
			if secondNumeric then
				endNum = math.floor(secondNumeric);
				delay = tonumber(third);
			elseif secondInfo and secondInfo.number then
				if not applyPrefix(secondInfo.raw, secondInfo.normalized) then
					return nil, "Start/end names use different prefixes.";
				end;
				endNum = math.floor(secondInfo.number);
				delay = tonumber(third);
			else
				endNum = startNum;
				delay = tonumber(second);
			end;
		else
			if not applyPrefix(first, first) then
				return nil, "Invalid prefix value.";
			end;
			if not second then
				return nil, "Start number missing. Example: gotopartnext checkpoint 1 5";
			end;
			if secondNumeric then
				startNum = math.floor(secondNumeric);
				if thirdNumeric then
					endNum = math.floor(thirdNumeric);
					delay = tonumber(fourth);
				elseif thirdInfo and thirdInfo.number then
					if not applyPrefix(thirdInfo.raw, thirdInfo.normalized) then
						return nil, "Start/end names use different prefixes.";
					end;
					endNum = math.floor(thirdInfo.number);
					delay = tonumber(fourth);
				else
					endNum = startNum;
					delay = tonumber(third);
				end;
			elseif secondInfo and secondInfo.number then
				if not applyPrefix(secondInfo.raw, secondInfo.normalized) then
					return nil, "Start/end names use different prefixes.";
				end;
				startNum = math.floor(secondInfo.number);
				if thirdNumeric then
					endNum = math.floor(thirdNumeric);
					delay = tonumber(fourth);
				elseif thirdInfo and thirdInfo.number then
					if not applyPrefix(thirdInfo.raw, thirdInfo.normalized) then
						return nil, "Start/end names use different prefixes.";
					end;
					endNum = math.floor(thirdInfo.number);
					delay = tonumber(fourth);
				else
					endNum = startNum;
					delay = tonumber(third);
				end;
			else
				return nil, "Start number missing. Example: gotopartnext checkpoint 1 10 0.5";
			end;
		end;
		if not startNum then
			return nil, "Start number missing. Example: gotopartnext checkpoint 1 10 0.5";
		end;
		endNum = endNum or startNum;
		delay = tonumber(delay) or 0.5;
		if delay < 0 then
			delay = 0;
		end;
		local prefixRawOriginal = prefixRaw;
		if prefixRawOriginal then
			const trimmedCandidate = gotoNext.trim(prefixRawOriginal);
			if trimmedCandidate == "" then
				prefixRawOriginal = nil;
			end;
		end;
		if prefixNormalized then
			prefixNormalized = gotoNext.trim(prefixNormalized);
			if prefixNormalized == "" then
				prefixNormalized = nil;
			end;
		end;
		if not prefixNormalized and prefixRawOriginal then
			const trimmedRaw = gotoNext.trim(prefixRawOriginal);
			if trimmedRaw ~= "" then
				prefixNormalized = trimmedRaw;
			end;
		end;
		local prefixDisplay = nil;
		if prefixRawOriginal then
			prefixDisplay = gotoNext.trim(prefixRawOriginal);
			if prefixDisplay == "" then
				prefixDisplay = nil;
			end;
		end;
		if not prefixDisplay then
			prefixDisplay = prefixNormalized;
		end;
		const prefixLower = prefixNormalized and prefixNormalized:lower() or nil;
		return {
			prefixRaw = prefixRawOriginal,
			prefixNormalized = prefixNormalized,
			prefixLower = prefixLower,
			prefixDisplay = prefixDisplay,
			startNum = startNum,
			endNum = endNum,
			delay = delay
		};
	end;
	function gotoNext.handleSequence(objectType, rawArgs)
		if state.teleporting then
			gotoNext.notify("Sequence already running.", 2);
			return;
		end;
		local parsed, err = gotoNext.parseArgs(rawArgs);
		if not parsed then
			gotoNext.notify(err or "Invalid arguments.", 4);
			return;
		end;
		state.teleporting = true;
		state.totalDuplicates = 0;
		const prefixLabel = parsed.prefixDisplay;
		local descriptor;
		if prefixLabel and prefixLabel ~= "" then
			descriptor = Format("Teleporting %s '%s' %d -> %d (delay %.2fs)", objectType, prefixLabel, parsed.startNum, parsed.endNum, parsed.delay);
		else
			descriptor = Format("Teleporting %s %d -> %d (delay %.2fs)", objectType, parsed.startNum, parsed.endNum, parsed.delay);
		end;
		gotoNext.notify(descriptor, 3);
		SpawnCall(function()
			const nameIndex = gotoNext.buildNameIndex(objectType);
			const step = parsed.startNum <= parsed.endNum and 1 or (-1);
			for index = parsed.startNum, parsed.endNum, step do
				if not state.teleporting then
					break;
				end;
				local searchNames = gotoNext.buildSearchNames(parsed.prefixRaw, parsed.prefixNormalized, index);
				if #searchNames == 0 then
					searchNames = {
						tostring(index)
					};
				end;
				const indexString = tostring(index);
				local displayName = searchNames[1];
				for _, candidateName in searchNames do
					if candidateName:find(" " .. indexString, 1, true) then
						displayName = candidateName;
						break;
					end;
				end;
				if parsed.prefixDisplay and parsed.prefixDisplay ~= "" then
					const prefixLowerForDisplay = parsed.prefixDisplay:lower();
					for _, candidateName in searchNames do
						const candidateLower = candidateName:lower();
						if candidateLower:find(prefixLowerForDisplay, 1, true) then
							displayName = candidateName;
							if candidateName:find(" " .. indexString, 1, true) then
								break;
							end;
						end;
					end;
				end;
				const sessionKey = gotoNext.sessionKey(objectType, parsed.prefixLower, index);
				local candidates = {};
				const seen = {};
				for _, name in searchNames do
					const found = gotoNext.findMatches(objectType, name, nameIndex);
					for _, info in found do
						const inst = info.inst;
						if inst and (not seen[inst]) then
							seen[inst] = true;
							Insert(candidates, info);
						end;
					end;
				end;
				if #candidates == 0 then
					gotoNext.notify(Format("No %s named '%s'.", objectType, displayName), 2);
				else
					if #candidates > 1 then
						local sessionChoice = state.duplicatesSessionOrder[sessionKey];
						if sessionChoice then
							sessionChoice = gotoNext.normalizeSelection(sessionChoice);
							if #sessionChoice == 0 then
								state.duplicatesSessionOrder[sessionKey] = nil;
								sessionChoice = nil;
							end;
						end;
						if not sessionChoice then
							const selection = gotoNext.promptDuplicates(displayName, candidates);
							if not selection or #selection == 0 then
								gotoNext.notify("Sequence canceled.", 2);
								state.teleporting = false;
								gotoNext.clearTracer();
								return;
							end;
							state.duplicatesSessionOrder[sessionKey] = selection;
							sessionChoice = gotoNext.normalizeSelection(selection);
						end;
						state.totalDuplicates = state.totalDuplicates + math.max(0, ((#sessionChoice) - 1));
						candidates = sessionChoice;
					end;
					for idx, info in candidates do
						if not state.teleporting then
							break;
						end;
						const inst = info.inst;
						if objectType == "Folder" then
							const parts = gotoNext.collectFolderParts(inst);
							for partIndex, part in parts do
								if not state.teleporting then
									break;
								end;
								const nextPart = parts[partIndex + 1];
								gotoNext.setTracer(nextPart and nextPart.CFrame or nil);
								gotoNext.teleportToInstance(part);
								Wait(parsed.delay);
							end;
						else
							const nextInfo = candidates[idx + 1];
							const nextTarget = nextInfo and gotoNext.resolveCFrame(nextInfo.inst) or nil;
							gotoNext.setTracer(nextTarget);
							gotoNext.teleportToInstance(inst);
							Wait(parsed.delay);
						end;
					end;
				end;
			end;
			gotoNext.clearTracer();
			if state.teleporting then
				gotoNext.notify(Format("Finished teleporting! Duplicates: %d", state.totalDuplicates), 4);
			else
				gotoNext.notify("Sequence stopped.", 2);
			end;
			state.teleporting = false;
		end);
	end;
	function gotoNext.cancelSequence()
		state.totalDuplicates = 0;
		state.duplicatesSessionOrder = {};
		if state.teleporting then
			state.teleporting = false;
			gotoNext.clearTracer();
			gotoNext.notify("Teleport sequence stopped!", 3);
		else
			gotoNext.clearTracer();
			gotoNext.notify("No teleport in progress.", 2);
		end;
	end;
end;

cmd.add({"gotopartnext", "gpn"}, {"gotopartnext [prefix] <start> [end] [delay] (gpn)", "Teleport sequentially to parts with optional prefix and duplicate handling."}, function(...)
	originalIO.gotoNext.handleSequence("Part", {...})
end, true)

cmd.add({"gotomodelnext", "gmn"}, {"gotomodelnext [prefix] <start> [end] [delay] (gmn)", "Teleport sequentially to models with optional prefix and duplicate handling."}, function(...)
	originalIO.gotoNext.handleSequence("Model", {...})
end, true)

cmd.add({"gotofoldernext", "gfn"}, {"gotofoldernext [prefix] <start> [end] [delay] (gfn)", "Teleport sequentially through folder contents with optional prefix."}, function(...)
	originalIO.gotoNext.handleSequence("Folder", {...})
end, true)

cmd.add({"gotobreak", "gb"}, {"gotobreak (gb)", "Stop the active goto sequence and clear duplicate selections."}, function()
	originalIO.gotoNext.cancelSequence()
end)

NAmanage.fastWorkspaceMatches=__NA_SPLIT_LAZY("part-017.lua", 94758, 95409, 0, "NA-split/common/part-017.lua:3128")

cmd.add({"gotopart", "topart", "toprt"}, {"gotopart {partname}", "Teleports you to each matching part by name once"}, __NA_SPLIT_LAZY("part-017.lua", 95532, 96234, 0, "NA-split/common/part-017.lua:3155"), true)

cmd.add({"tweengotopart","tgotopart","ttopart","ttoprt"},{"tweengotopart <partName>","Tween to each matching part by name once"},__NA_SPLIT_LAZY("part-017.lua", 96375, 98613, 0, "NA-split/common/part-017.lua:3179"),true)


cmd.add({"gotopartfind", "topartfind", "toprtfind"}, {"gotopartfind {name}", "Teleports to each part containing name once"}, __NA_SPLIT_LAZY("part-017.lua", 98751, 99451, 0, "NA-split/common/part-017.lua:3245"), true)

cmd.add({"tweengotopartfind", "tgotopartfind", "ttopartfind", "ttoprtfind"}, {"tweengotopartfind {name}", "Tweens to each part containing name once"}, __NA_SPLIT_LAZY("part-017.lua", 99614, 100789, 0, "NA-split/common/part-017.lua:3269"), true)

cmd.add({"gotopartclass", "gpc", "gotopartc", "gotoprtc"}, {"gotopartclass {classname}", "Teleports to each part of class once"}, __NA_SPLIT_LAZY("part-017.lua", 100931, 101638, 0, "NA-split/common/part-017.lua:3309"), true)

cmd.add({"bringpart", "bpart", "bprt"}, {"bringpart {partname} [distance] (bpart, bprt)", "Brings a part to your character by name"}, __NA_SPLIT_LAZY("part-017.lua", 101784, 102331, 0, "NA-split/common/part-017.lua:3333"), true)

cmd.add({"bringpartfind","bpartfind","bprtfind"},{"bringpartfind {name} [distance] (bpartfind, bprtfind)","Brings all parts containing name to your character"},__NA_SPLIT_LAZY("part-017.lua", 102503, 103073, 0, "NA-split/common/part-017.lua:3351"),true)

cmd.add({"bringmodel", "bmodel"}, {"bringmodel {modelname} [distance] (bmodel)", "Brings a model to your character by name"}, __NA_SPLIT_LAZY("part-017.lua", 103210, 103761, 0, "NA-split/common/part-017.lua:3371"), true)

cmd.add({"bringmodelfind","bmodelfind"},{"bringmodelfind {name} [distance] (bmodelfind)","Brings all models whose name contains the given text to your character"},__NA_SPLIT_LAZY("part-017.lua", 103936, 104506, 0, "NA-split/common/part-017.lua:3389"),true)

cmd.add({"bringfolder","bfldr"},{"bringfolder {folderName} [partName] [distance] (bfldr)","Brings all parts in a folder or a specified part"},__NA_SPLIT_LAZY("part-017.lua", 104659, 106190, 0, "NA-split/common/part-017.lua:3409"),true)

cmd.add({"gotomodel", "tomodel"}, {"gotomodel {modelname}", "Teleports to each model with name once"}, __NA_SPLIT_LAZY("part-017.lua", 106304, 107010, 0, "NA-split/common/part-017.lua:3455"), true)

cmd.add({"gotomodelfind", "tomodelfind"}, {"gotomodelfind {name}", "Teleports to each model containing name once"}, __NA_SPLIT_LAZY("part-017.lua", 107138, 107839, 0, "NA-split/common/part-017.lua:3479"), true)

cmd.add({"gotomodelfind", "tomodelfind"}, {"gotomodelfind {name} (tomodelfind)", "Teleports you to a model whose name contains the given text"}, function(...)
	const name = Concat({...}, " "):lower()
	const partDelay = NAmanage.tpDelay()

	for _, model in NAmanage.fastWorkspaceMatches("Model", name, "contains") do
		if model.Name:lower():find(name) then
			if getHum() then
				getHum().Sit = false
				Wait(0.1)
			end
			if getChar() then
				NAmanage.UG_pivotModel(getChar(), model:GetPivot())
			end
			Wait(partDelay)
		end
	end
end, true)

cmd.add({"gotofolder","gofldr"},{"gotofolder {folderName}","Teleports you to all parts in a folder"},__NA_SPLIT_LAZY("part-017.lua", 108518, 109443, 0, "NA-split/common/part-017.lua:3521"),true)

OGGRAVV = Services.Workspace.Gravity;
SWIMMERRRR = false;

NAStuff.SWIM_STATES = NAStuff.SWIM_STATES or {
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Freefall,
	Enum.HumanoidStateType.Landed,
	Enum.HumanoidStateType.PlatformStanding,
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.Seated
};

function ZEhumSTATE(humanoid, enabled)
	for _, st in NAStuff.SWIM_STATES do
		humanoid:SetStateEnabled(st, enabled);
	end;
end;

cmd.add({"swim"}, {"swim {speed}","Swim in the air"}, __NA_SPLIT_LAZY("part-017.lua", 110010, 111394, 0, "NA-split/common/part-017.lua:3567"), true);

cmd.add({"unswim"}, {"unswim","Stops the swim script"}, function()
	const humanoid = getHum();
	if not humanoid then
		return;
	end;
	Services.Workspace.Gravity = OGGRAVV;
	SWIMMERRRR = false;
	NAlib.disconnect("swim_die");
	NAlib.disconnect("swim_heartbeat");
	ZEhumSTATE(humanoid, true);
	humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics);
	humanoid.WalkSpeed = 16;
	const hrp = getRoot(humanoid.Parent);
	if hrp then
		hrp.Velocity = Vector3.zero;
	end;
end);

cmd.add({"punch"},{"punch","punch tool that flings"},function()
	NAmanage.RunURL('https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/puncher.luau')
end)

cmd.add({"tpua","bringua"},{"tpua <player|npc:filter>","Brings every unanchored part on the map to a player or NPC"},__NA_SPLIT_LAZY("part-017.lua", 112185, 113436, 0, "NA-split/common/part-017.lua:3636"),true)

cmd.add({"blackholefollow","bhf","bhpull","bhfollow"},{"blackholefollow","Pulls unanchored parts to you with spin"},__NA_SPLIT_LAZY("part-017.lua", 113563, 115126, 0, "NA-split/common/part-017.lua:3678"),true)

cmd.add({"noblackholefollow","nobhf","nobhpull","stopbhf"},{"noblackholefollow","Stops blackhole follow and clears constraints"},__NA_SPLIT_LAZY("part-017.lua", 115266, 115792, 0, "NA-split/common/part-017.lua:3725"),true)

cmd.add({"swordfighter", "sfighter", "swordf", "swordbot", "sf"},{"swordfighter (sfighter, swordf, swordbot, sf)", "Activates a sword fighting bot that engages in automated PvP combat"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/Sword%20Fight%20Bot")
end)

NAmanage.CreateBox = __NA_SPLIT_LAZY("part-017.lua", 116124, 124382, 0, "NA-split/common/part-017.lua:3747")

NAmanage.RemoveEspFromPart = __NA_SPLIT_LAZY("part-017.lua", 124416, 125863, 0, "NA-split/common/part-017.lua:3982")

NAmanage.GetPartESPColor = function(key, fallbackColor)
	const value = NAStuff and NAStuff[key]
	if typeof(value) == "Color3" then
		return value
	end
	return fallbackColor or Color3.new(1, 1, 1)
end

NAmanage.RecolorPartESPList = function(list, color)
	if type(list) ~= "table" then return end
	const applyColor = (typeof(color) == "Color3") and color or Color3.new(1, 1, 1)
	for _, part in list do
		if part and part.Parent then
			NAmanage.CreateBox(part, applyColor, NAStuff.ESP_PartTransparency or 0.45)
		end
	end
end

NAmanage.RecolorFolderESPEntries = function(color)
	const members = NAStuff and NAStuff.folderESPMembers
	if type(members) ~= "table" then return end
	const applyColor = (typeof(color) == "Color3") and color or Color3.fromRGB(255, 220, 0)
	for _, list in members do
		if type(list) == "table" then
			NAmanage.RecolorPartESPList(list, applyColor)
		end
	end
end

NAmanage.RecolorModelESPEntries = __NA_SPLIT_LAZY("part-017.lua", 126819, 127375, 0, "NA-split/common/part-017.lua:4058")

NAmanage.RecolorNameESPEntries = function(color)
	const applyColor = (typeof(color) == "Color3") and color or Color3.fromRGB(255, 255, 255)
	if NAStuff and NAStuff.nameESPPartLists then
		NAmanage.RecolorPartESPList(NAStuff.nameESPPartLists.exact, applyColor)
		NAmanage.RecolorPartESPList(NAStuff.nameESPPartLists.partial, applyColor)
	end
end

NAmanage.EnableEsp = __NA_SPLIT_LAZY("part-017.lua", 127755, 129968, 0, "NA-split/common/part-017.lua:4086")

NAmanage.DisableEsp = __NA_SPLIT_LAZY("part-017.lua", 129995, 130592, 0, "NA-split/common/part-017.lua:4159")

NAmanage.NameESP_SelfMatches = __NA_SPLIT_LAZY("part-017.lua", 130628, 131176, 0, "NA-split/common/part-017.lua:4182")

NAmanage.NameESP_MatchedModelForPart = function(part, mode)
	const RawWorkspace = __lt.gs("Workspace")
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") then
		return nil
	end

	local obj = part.Parent
	while obj do
		if obj:IsA("Model") and NAmanage.NameESP_SelfMatches(obj, mode) then
			return obj
		end
		if obj == RawWorkspace then
			break
		end
		obj = obj.Parent
	end

	return nil
end

NAmanage.NameESP_BasePartMatches = __NA_SPLIT_LAZY("part-017.lua", 131639, 132204, 0, "NA-split/common/part-017.lua:4228")

NAmanage.NameESP_TermMatchesPart = function(term, part, mode)
	const RawWorkspace = __lt.gs("Workspace")
	term = Lower(tostring(term or ""))
	if term == "" or typeof(part) ~= "Instance" then
		return false
	end

	local obj = part
	while obj do
		const nm = Lower(obj.Name)
		if (mode == "exact" and nm == term) or (mode == "partial" and Find(nm, term)) then
			return true
		end
		if obj == RawWorkspace then
			break
		end
		obj = obj.Parent
	end

	return false
end

NAmanage.NameESP_HasActiveMode = function(mode)
	const lists = NAStuff and NAStuff.espNameLists
	const list = type(lists) == "table" and lists[mode]
	return type(list) == "table" and #list > 0
end

NAmanage.NameESP_HasAnyActive = function()
	return NAmanage.NameESP_HasActiveMode("exact") or NAmanage.NameESP_HasActiveMode("partial")
end

NAmanage.NameESP_IsWatchable = function(obj)
	if typeof(obj) ~= "Instance" then
		return false
	end
	if obj:IsA("BasePart") or obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("Tool") then
		return true
	end
	for _, className in { "Accessory", "WorldModel", "Actor" } do
		local ok, result = pcall(function()
			return obj:IsA(className)
		end)
		if ok and result then
			return true
		end
	end
	return false
end

NAmanage.NameESP_DisconnectWatcher = function(obj)
	const watchers = NAStuff and NAStuff.espNameWatchers
	if type(watchers) ~= "table" or obj == nil then
		return
	end
	const rec = watchers[obj]
	watchers[obj] = nil
	if type(rec) == "table" then
		for _, conn in rec do
			pcall(function()
				conn:Disconnect()
			end)
		end
	else
		pcall(function()
			rec:Disconnect()
		end)
	end
	const qMap = NAStuff and NAStuff.espNameWatchQueueMap
	if type(qMap) == "table" then
		qMap[obj] = nil
	end
end

NAmanage.NameESP_QueueCheck = __NA_SPLIT_LAZY("part-017.lua", 134031, 136930, 0, "NA-split/common/part-017.lua:4330")

NAmanage.NameESP_AttachWatcher = __NA_SPLIT_LAZY("part-017.lua", 136968, 137748, 0, "NA-split/common/part-017.lua:4421")

NAmanage.NameESP_StartNameWatch = __NA_SPLIT_LAZY("part-017.lua", 137787, 138821, 0, "NA-split/common/part-017.lua:4455")

NAmanage.NameESP_StopNameWatchIfIdle = __NA_SPLIT_LAZY("part-017.lua", 138865, 139583, 0, "NA-split/common/part-017.lua:4492")

NAmanage.EnableNameEsp = __NA_SPLIT_LAZY("part-017.lua", 139613, 146554, 0, "NA-split/common/part-017.lua:4516")

NAmanage.DisableNameEsp = __NA_SPLIT_LAZY("part-017.lua", 146585, 147444, 0, "NA-split/common/part-017.lua:4782")

NAmanage.EnableUnanchoredEsp = __NA_SPLIT_LAZY("part-017.lua", 147480, 149346, 0, "NA-split/common/part-017.lua:4809")

NAmanage.DisableUnanchoredEsp = __NA_SPLIT_LAZY("part-017.lua", 149383, 150011, 0, "NA-split/common/part-017.lua:4867")

NAmanage.EnableCollisionEsp = __NA_SPLIT_LAZY("part-017.lua", 150046, 152552, 0, "NA-split/common/part-017.lua:4887")

NAmanage.DisableCollisionEsp = __NA_SPLIT_LAZY("part-017.lua", 152588, 153622, 0, "NA-split/common/part-017.lua:4956")

NAmanage.ESP_LocatorEnsureGui = function()
	if NAStuff.ESP_LocatorGui and NAStuff.ESP_LocatorGui.Parent then return NAStuff.ESP_LocatorGui end
	const g = InstanceNew("ScreenGui")
	NAgui.NaProtectUI(g)
	NAStuff.ESP_LocatorGui = g
	return g
end

NAmanage.ESP_LocatorDisposeHolder = __NA_SPLIT_LAZY("part-017.lua", 153915, 154640, 0, "NA-split/common/part-017.lua:4988")

NAmanage.ESP_LocatorDirection = __NA_SPLIT_LAZY("part-017.lua", 154677, 155328, 0, "NA-split/common/part-017.lua:5015")

NAmanage.ESP_LocatorUseGuiFallback = function()
	NAlib.disconnect("esp_locator_loop")
	if NAStuff.ESP_LocatorArrows then
		for _, holder in NAStuff.ESP_LocatorArrows do
			NAmanage.ESP_LocatorDisposeHolder(holder)
		end
	end
	NAStuff.ESP_LocatorArrows = {}
	NAStuff.ESP_LocatorBackend = nil
	Defer(function()
		if NAStuff.ESP_LocatorEnabled then
			NAmanage.ESP_LocatorEnableGui(true)
			NAmanage.ESP_LocatorApplyFlags()
		end
	end)
end

NAmanage.ESP_LocatorEnableGui = __NA_SPLIT_LAZY("part-017.lua", 155820, 166671, 0, "NA-split/common/part-017.lua:5056")

NAmanage.ESP_LocatorEnableDrawing = __NA_SPLIT_LAZY("part-017.lua", 166712, 174193, 0, "NA-split/common/part-017.lua:5379")

NAmanage.ESP_LocatorShouldUseDrawing = function()
	return NAgui.espUsesDrawing("part") and NAmanage.DrawingTriangleSupported()
end

NAmanage.ESP_LocatorEnable = function(force)
	const targetBackend = NAmanage.ESP_LocatorShouldUseDrawing() and "drawing" or "gui"
	const currentBackend = tostring(NAStuff.ESP_LocatorBackend or "")
	if NAlib.isConnected("esp_locator_loop") and (force or currentBackend ~= targetBackend) then
		NAmanage.ESP_LocatorDisable()
	end
	if targetBackend == "drawing" then
		NAmanage.ESP_LocatorEnableDrawing(force)
	else
		NAmanage.ESP_LocatorEnableGui(force)
	end
end

NAmanage.ESP_LocatorDisable = function()
	NAStuff.ESP_LocatorEnabled = false
	NAlib.disconnect("esp_locator_loop")
	if NAStuff.ESP_LocatorArrows then
		for _, holder in NAStuff.ESP_LocatorArrows do
			NAmanage.ESP_LocatorDisposeHolder(holder)
		end
	end
	NAStuff.ESP_LocatorArrows = {}
	NAStuff.ESP_LocatorBackend = nil
	if NAStuff.ESP_LocatorGui and NAStuff.ESP_LocatorGui.Parent then
		NAStuff.ESP_LocatorGui:Destroy()
		NAStuff.ESP_LocatorGui = nil
	end
end

NAmanage.ESP_PlayerLocatorEnsureGui = function()
	if NAStuff.ESP_PlayerLocatorGui and NAStuff.ESP_PlayerLocatorGui.Parent then
		return NAStuff.ESP_PlayerLocatorGui
	end
	const g = InstanceNew("ScreenGui")
	NAgui.NaProtectUI(g)
	NAStuff.ESP_PlayerLocatorGui = g
	return g
end

NAmanage.ESP_PlayerLocatorShouldUseDrawing = function()
	return NAgui.espUsesDrawing("players") and NAmanage.DrawingTriangleSupported()
end

NAmanage.ESP_PlayerLocatorUseGuiFallback = function()
	NAlib.disconnect("esp_player_locator_loop")
	if NAStuff.ESP_PlayerLocatorArrows then
		for _, holder in NAStuff.ESP_PlayerLocatorArrows do
			NAmanage.ESP_LocatorDisposeHolder(holder)
		end
	end
	NAStuff.ESP_PlayerLocatorArrows = {}
	NAStuff.ESP_PlayerLocatorBackend = nil
	Defer(function()
		if NAStuff.ESP_PlayerLocatorEnabled then
			NAmanage.ESP_PlayerLocatorEnableGui(true)
			NAmanage.ESP_PlayerLocatorApplyFlags()
		end
	end)
end

NAmanage.ESP_PlayerLocatorEnableGui = __NA_SPLIT_LAZY("part-017.lua", 176267, 187681, 0, "NA-split/common/part-017.lua:5673")
