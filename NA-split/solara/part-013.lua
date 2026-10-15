NAmanage.callRaknetDesync = function(rk, enabled)
	if type(rk) ~= "table" and type(rk) ~= "userdata" then
		return false, "raknet unavailable"
	end

	local helper
	const okGet = pcall(function()
		helper = rk.desync
	end)
	if not okGet or type(helper) ~= "function" then
		return false, "raknet.desync unavailable"
	end

	local ok, ret = pcall(helper, enabled == true)
	if ok and ret ~= false then
		return true, ret
	end

	return false, ret or "raknet.desync failed"
end

NAmanage.setRaknetDesync = function(enabled)
	local ok, msg = NAmanage.callRaknetDesync(NAmanage.getRaknet(), enabled == true)
	if not ok then
		return false, msg
	end

	NAStuff.raknetDesyncOn = enabled == true
	if enabled then
		return true, "RakNet desync enabled [raknet.desync(true)]"
	end
	return true, "RakNet desync disabled [raknet.desync(false)]"
end

cmd.add({"raknetdesync", "rkdesync", "rkds", "rkd"},{"raknetdesync (rkdesync,rkds,rkd)","Enables RakNet desync using raknet.desync(true)"},function()
	if NAStuff.raknetDesyncOn then
		DoNotif("RakNet desync is already enabled", 3)
		return
	end

	local ok, msg = NAmanage.setRaknetDesync(true)
	if ok then
		DoNotif(msg, 4)
	else
		DoNotif("Failed to enable RakNet desync: "..tostring(msg), 4)
	end
end)

cmd.add({"unraknetdesync", "unrkdesync", "unrkds", "unrkd"},{"unraknetdesync (unrkdesync,unrkds,unrkd)","Disables RakNet desync using raknet.desync(false)"},function()
	if not NAStuff.raknetDesyncOn then
		DoNotif("RakNet desync is already disabled", 3)
		return
	end

	local ok, msg = NAmanage.setRaknetDesync(false)
	if ok then
		DoNotif(msg, 3)
	else
		DoNotif("Failed to disable RakNet desync: "..tostring(msg), 4)
	end
end)

cmd.add({"runanim", "playanim", "anim"}, {"runanim <id> [speed] (playanim,anim)", "Plays an animation by ID with optional speed multiplier"}, function(id, speed)
	const hum = getHum()
	if not hum then return end
	id = tostring(id)
	speed = tonumber(speed) or 1
	const animator = hum:FindFirstChildOfClass("Animator") or InstanceNew("Animator", hum)
	const anim = InstanceNew("Animation")
	anim.AnimationId = "rbxassetid://"..id
	const track = animator:LoadAnimation(anim)
	track:Play()
	track:AdjustSpeed(speed)
	Delay(track.Length / speed, function()
		track:Stop()
		track:Destroy()
		anim:Destroy()
	end)
end, true)

NAStuff.storedAnims = NAStuff.storedAnims or {}
NAStuff.savedAnims = NAStuff.savedAnims or {}
builderAnim = nil

NAmanage.animBuilderPath = NAmanage.animBuilderPath or (((NAfiles and NAfiles.NAFILEPATH) or "Nameless-Admin").."/AnimBuilder.json")

NAmanage.abFileOk=function()
	return type(isfile) == "function"
		and type(readfile) == "function"
		and type(writefile) == "function"
		and Services.HttpService
		and type(Services.HttpService.JSONEncode) == "function"
		and type(Services.HttpService.JSONDecode) == "function"
end

NAmanage.abDir=function()
	const dir = (NAfiles and NAfiles.NAFILEPATH) or "Nameless-Admin"
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return
	end
	local ok, ex = pcall(isfolder, dir)
	if ok and not ex then
		pcall(makefolder, dir)
	end
end

NAmanage.abId=function(raw)
	raw = tostring(raw or ""):match("%d+")
	if raw and raw ~= "" then
		return "rbxassetid://"..raw, raw
	end
end

NAmanage.abRead=function()
	if not NAmanage.abFileOk() then
		return {}
	end
	const path = NAmanage.animBuilderPath
	local okEx, ex = pcall(isfile, path)
	if not okEx or not ex then
		return {}
	end
	local okRead, raw = pcall(readfile, path)
	if not okRead or type(raw) ~= "string" or raw == "" then
		return {}
	end
	local okDec, data = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
	if okDec and type(data) == "table" then
		return data
	end
	return {}
end

NAmanage.abWrite=function(data)
	if not NAmanage.abFileOk() then
		return false
	end
	NAmanage.abDir()
	local okEnc, enc = pcall(Services.HttpService.JSONEncode, Services.HttpService, data)
	if not okEnc or type(enc) ~= "string" then
		return false
	end
	const okWrite = pcall(writefile, NAmanage.animBuilderPath, enc)
	return okWrite == true
end

NAmanage.abClean=function(src)
	const out = {}
	if type(src) ~= "table" then
		return out
	end
	for k, v in src do
		local _, num = NAmanage.abId(v)
		if num then
			out[tostring(k):lower()] = num
		end
	end
	return out
end

NAmanage.abHas=function(t)
	if type(t) ~= "table" then
		return false
	end
	for _, v in t do
		if NAmanage.abId(v) then
			return true
		end
	end
	return false
end

NAmanage.abRig=function(char)
	local hum
	if typeof(char) == "Instance" then
		hum = char:FindFirstChildWhichIsA("Humanoid",true)
	end
	if not hum then
		if type(IsR6) == "function" and IsR6() then
			return "R6"
		end
		if type(IsR15) == "function" and IsR15() then
			return "R15"
		end
		hum = getHum and getHum()
	end
	if hum and hum.RigType == Enum.HumanoidRigType.R15 then
		return "R15"
	end
	return "R6"
end

NAmanage.abKey=function(rig)
	return tostring(rig or NAmanage.abRig())
end

NAmanage.abLoad=__NA_SPLIT_LAZY("part-013.lua", 5156, 5721, 0, "NA-split/common/part-013.lua:197")

NAmanage.abSave=function(rig, src)
	const rigKey = tostring(rig or NAmanage.abRig())
	const memKey = NAmanage.abKey(rigKey)
	const data = NAmanage.abRead()
	const clean = NAmanage.abClean(src)
	data._ver = 4
	data.rigs = type(data.rigs) == "table" and data.rigs or {}
	data.rigs[rigKey] = clean
	data.R6 = nil
	data.R15 = nil
	data.animations = nil
	NAStuff.savedAnims[memKey] = clean
	return NAmanage.abWrite(data)
end

NAmanage.abForget=function(rig)
	const rigKey = tostring(rig or NAmanage.abRig())
	const memKey = NAmanage.abKey(rigKey)
	if type(NAStuff.savedAnims) == "table" then
		NAStuff.savedAnims[memKey] = nil
	end
	const data = NAmanage.abRead()
	data._ver = 4
	if type(data.rigs) == "table" then
		data.rigs[rigKey] = nil
	else
		data.rigs = {}
	end
	data[rigKey] = nil
	data.animations = nil
	return NAmanage.abWrite(data)
end

NAmanage.abAutoEnabled=function()
	if type(NAStuff.abAutoReapply) == "boolean" then
		return NAStuff.abAutoReapply
	end
	const data = NAmanage.abRead()
	local got = false
	if type(data.settings) == "table" and type(data.settings.autoReapply) == "boolean" then
		got = data.settings.autoReapply
	end
	NAStuff.abAutoReapply = got
	return got
end

NAmanage.abSetAuto=function(val)
	val = val == true
	NAStuff.abAutoReapply = val
	NAStuff.abAutoApplyRespawn = nil
	const data = NAmanage.abRead()
	data._ver = 5
	data.settings = type(data.settings) == "table" and data.settings or {}
	data.settings.autoReapply = val
	data.settings.autoRespawn = nil
	data.autoRespawn = nil
	return NAmanage.abWrite(data)
end

NAmanage.abStates = NAmanage.abStates or {"Idle","Walk","Run","Jump","Fall","Climb","Swim","Sit"}

NAmanage.abData=__NA_SPLIT_LAZY("part-013.lua", 7450, 7979, 0, "NA-split/common/part-013.lua:281")

NAmanage.abCapture=__NA_SPLIT_LAZY("part-013.lua", 8003, 8626, 0, "NA-split/common/part-013.lua:302")

NAmanage.abSetAnim=function(animate, key, raw)
	local id, num = NAmanage.abId(raw)
	if not id or not animate then return false end
	const sv = animate:FindFirstChild(tostring(key):lower())
	if not sv or not sv:IsA("StringValue") then return false end
	local hit = false
	for _, obj in NAmanage.QueryDescendants(sv, "Animation") do
		obj.AnimationId = id
		hit = true
	end
	const a = sv:FindFirstChildWhichIsA("Animation")
	if a and not hit then
		a.AnimationId = id
		hit = true
	end
	return hit, num
end

NAmanage.abRefresh=function(hum, animate)
	if animate and NAlib and NAlib.isProperty and NAlib.isProperty(animate, "Disabled") ~= nil then
		pcall(function()
			animate.Disabled = true
			Delay(0.04, function()
				if animate and animate.Parent then
					animate.Disabled = false
				end
			end)
		end)
	elseif hum then
		pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
	end
end

NAmanage.abApply=__NA_SPLIT_LAZY("part-013.lua", 9589, 10475, 0, "NA-split/common/part-013.lua:359")

NAmanage.abApplySaved=function(rig, opts)
	const char = type(opts) == "table" and opts.char or nil
	const rk = tostring(rig or NAmanage.abRig(char))
	const data = NAmanage.abLoad(rk)
	return NAmanage.abApply(data, rk, opts)
end

NAmanage.abQueue=function(char, force)
	if force ~= true and not NAmanage.abAutoEnabled() then return end
	NAStuff.abTok = (NAStuff.abTok or 0) + 1
	const tok = NAStuff.abTok
	for _, d in {0.15, 0.75, 1.5} do
		Delay(d, function()
			if NAStuff.abTok ~= tok then return end
			if force ~= true and not NAmanage.abAutoEnabled() then return end
			const rk = NAmanage.abRig(char)
			NAmanage.abApplySaved(rk, {char = char, silent = true, refresh = true})
		end)
	end
end


cmd.add({"animbuilder","abuilder"},{"animbuilder (abuilder)","Opens animation builder GUI"},__NA_SPLIT_LAZY("part-013.lua", 11294, 30619, 0, "NA-split/common/part-013.lua:415"))


cmd.add({"setkiller", "killeranim"}, {"setkiller (killeranim)", "Sets killer animation set"}, __NA_SPLIT_LAZY("part-013.lua", 30721, 31649, 0, "NA-split/common/part-013.lua:942"))

cmd.add({"setpsycho", "psychoanim"}, {"setpsycho (psychoanim)", "Sets psycho animation set"}, __NA_SPLIT_LAZY("part-013.lua", 31749, 33093, 0, "NA-split/common/part-013.lua:979"))

cmd.add({"resetanims", "defaultanims", "animsreset"}, {"resetanims (defaultanims,animsreset)", "Restores your previous animations"}, __NA_SPLIT_LAZY("part-013.lua", 33232, 33797, 0, "NA-split/common/part-013.lua:1031"))

cmd.add({"animcopycore","animcopy","copyanim","copyan"}, {"animcopycore <player|npc:filter>","Copy core animations from a player or NPC"}, __NA_SPLIT_LAZY("part-013.lua", 33942, 35987, 0, "NA-split/common/part-013.lua:1055"))

cmd.add({"syncanim","animsync"}, {"syncanim <player|npc:filter>","Mirror player or NPC animations (live)"}, __NA_SPLIT_LAZY("part-013.lua", 36101, 43086, 0, "NA-split/common/part-013.lua:1114"))

cmd.add({"syncstop","stopsync","syncend","endsync","syncoff"}, {"syncstop","Stop live sync and restore defaults"}, __NA_SPLIT_LAZY("part-013.lua", 43207, 44102, 0, "NA-split/common/part-013.lua:1330"))

cmd.add({"animresetcore","animreset","resetanim","resetan"}, {"animresetcore","Reset core animations to saved"}, __NA_SPLIT_LAZY("part-013.lua", 44221, 45232, 0, "NA-split/common/part-013.lua:1355"))

cmd.add({"unsyncreset","unsync","unsres","unsr"}, {"unsyncreset","Stop sync and reset saved"}, __NA_SPLIT_LAZY("part-013.lua", 45333, 46980, 0, "NA-split/common/part-013.lua:1388"))

cmd.add({"mimic","mirror","mclone","mcopy","mimi"}, {"mimic <player|npc:filter> [delay]","Clone player or NPC movement with optional delay"}, __NA_SPLIT_LAZY("part-013.lua", 47128, 58726, 0, "NA-split/common/part-013.lua:1441"))

cmd.add({"mstop","moff","stopmimic","mend"}, {"mstop","Stop mimic and restore defaults"}, __NA_SPLIT_LAZY("part-013.lua", 58822, 59615, 0, "NA-split/common/part-013.lua:1792"))

cmd.add({"bubblechat","bchat"},{"bubblechat (bchat)","Enables BubbleChat"},function()
	NAStuff.ChatSettings.bubbles.enabled = true
	NAmanage.SaveTextChatSettings()
	NAmanage.ApplyTextChatSettings()
end)

cmd.add({"unbubblechat","unbchat"},{"unbubblechat (unbchat)","Disabled BubbleChat"},function()
	NAStuff.ChatSettings.bubbles.enabled = false
	NAmanage.SaveTextChatSettings()
	NAmanage.ApplyTextChatSettings()
end)

cmd.add({"hideicon","iconhide"},{"hideicon","Hides the NA icon"},function()
	if NAmanage.IconSetInvisible then
		NAmanage.IconSetInvisible(true)
	end
end)

cmd.add({"showicon","iconshow"},{"showicon","Shows the NA icon"},function()
	if NAmanage.IconSetInvisible then
		NAmanage.IconSetInvisible(false)
	end
end)

cmd.add({"topbar","showtopbar"},{"topbar (showtopbar)","Shows the NA topbar"},function()
	if NAmanage.Topbar_SetVisible then
		NAmanage.Topbar_SetVisible(true)
	else
		NATOPBARVISIBLE = true
		if TopBarApp and TopBarApp.top then
			TopBarApp.top.Visible = true
		end
		NAmanage.NASettingsSet("topbarVisible", true)
		DebugNotif("Topbar shown", 2)
	end
end)

cmd.add({"untopbar","hidetopbar"},{"untopbar (hidetopbar)","Hides the NA topbar"},function()
	if NAmanage.Topbar_SetVisible then
		NAmanage.Topbar_SetVisible(false)
	else
		NATOPBARVISIBLE = false
		if TopBarApp and TopBarApp.top then
			TopBarApp.top.Visible = false
		end
		NAmanage.NASettingsSet("topbarVisible", false)
		DebugNotif("Topbar hidden", 2)
	end
end)

cmd.add({"lockiconposition","lockicon"},{"lockiconposition","Locks the NA icon's position (can't be dragged)"},function()
	if NAgui.setIconLocked then
		NAgui.setIconLocked(true)
	end
end)

cmd.add({"unlockiconposition","unlockicon"},{"unlockiconposition","Unlocks the NA icon's position (can be dragged again)"},function()
	if NAgui.setIconLocked then
		NAgui.setIconLocked(false)
	end
end)

NAmanage.LoadSaveInstance420 = NAmanage.LoadSaveInstance420 or __NA_SPLIT_LAZY("part-013.lua", 61595, 67281, 0, "NA-split/common/part-013.lua:1874")

NAmanage.SaveInstance420Loader = type(NAmanage.SaveInstance420Loader) == "table" and NAmanage.SaveInstance420Loader or {
	loading = false;
	ready = false;
	value = nil;
	error = nil;
}

NAmanage.StartSaveInstance420 = NAmanage.StartSaveInstance420 or __NA_SPLIT_LAZY("part-013.lua", 67544, 68355, 0, "NA-split/common/part-013.lua:2082")

NAmanage.GetSaveInstance420 = __NA_SPLIT_LAZY("part-013.lua", 68390, 68988, 0, "NA-split/common/part-013.lua:2114")

NAmanage.StartSaveInstance420()

NAmanage.GetSaveInstancePlaceName = NAmanage.GetSaveInstancePlaceName or __NA_SPLIT_LAZY("part-013.lua", 69101, 69815, 0, "NA-split/common/part-013.lua:2141")

NAmanage.FormatSaveInstanceFileName = NAmanage.FormatSaveInstanceFileName or __NA_SPLIT_LAZY("part-013.lua", 69897, 71087, 0, "NA-split/common/part-013.lua:2163")

NAmanage.TrimSaveInstanceText = NAmanage.TrimSaveInstanceText or function(value, fallback)
	const text = tostring(value or ""):match("^%s*(.-)%s*$") or ""
	if text == "" and fallback ~= nil then
		return fallback
	end
	return text
end

NAmanage.ParseSaveInstanceList = NAmanage.ParseSaveInstanceList or function(value)
	const out = {}
	const seen = {}
	for _, entry in string.split(tostring(value or ""), ",") do
		const clean = tostring(entry):match("^%s*(.-)%s*$") or ""
		if clean ~= "" and not seen[clean] then
			seen[clean] = true
			out[#out + 1] = clean
		end
	end
	return out
end

NAmanage.DecodeSaveInstanceExtraOptions = NAmanage.DecodeSaveInstanceExtraOptions or function(text)
	const trimmed = NAmanage.TrimSaveInstanceText(text, "")
	if trimmed == "" then
		return {}
	end
	local okDecode, decoded = pcall(function()
		return Services.HttpService:JSONDecode(trimmed)
	end)
	if not okDecode or type(decoded) ~= "table" then
		error("Extra Options JSON is invalid")
	end
	return decoded
end

NAmanage.BuildSaveInstanceOptions = NAmanage.BuildSaveInstanceOptions or __NA_SPLIT_LAZY("part-013.lua", 72204, 76427, 0, "NA-split/common/part-013.lua:2241")

NAmanage.RunSaveInstance = NAmanage.RunSaveInstance or function(extra)
	const saveInstance420 = NAmanage.GetSaveInstance420()
	const options = NAmanage.BuildSaveInstanceOptions(extra)
	local ok, result = pcall(saveInstance420, options)
	if not ok then
		error(result)
	end
	return result
end


NAStuff.FullMapStreamingState = type(NAStuff.FullMapStreamingState) == "table" and NAStuff.FullMapStreamingState or {
	enabled = false;
	token = 0;
	connection = nil;
	previousStreamOutBehavior = nil;
	originalModelModes = nil;
	sweepRunning = false;
	completed = 0;
	failed = 0;
	total = 0;
}

NAmanage.StopFullMapStreaming = NAmanage.StopFullMapStreaming or __NA_SPLIT_LAZY("part-013.lua", 77109, 78366, 0, "NA-split/common/part-013.lua:2352")

NAmanage.SetFullMapStreaming = NAmanage.SetFullMapStreaming or __NA_SPLIT_LAZY("part-013.lua", 78434, 84212, 0, "NA-split/common/part-013.lua:2397")

if type(NAmanage.RegisterUnloadCleanup) == "function" then
	NAmanage.RegisterUnloadCleanup("full_map_streaming_restore", function()
		NAmanage.StopFullMapStreaming({ save = false; notify = false; })
	end, 115)
end

task.defer(function()
	if NAmanage.NASettingsGet("fullMapStreamingEnabled") == true then
		NAmanage.SetFullMapStreaming(true, { save = false; notify = false; })
	end
end)

NAmanage.BuildSaveInstanceTab = NAmanage.BuildSaveInstanceTab or __NA_SPLIT_LAZY("part-013.lua", 84681, 95966, 0, "NA-split/common/part-013.lua:2608")

NAmanage.OpenSaveInstanceSettings = NAmanage.OpenSaveInstanceSettings or __NA_SPLIT_LAZY("part-013.lua", 96044, 97241, 0, "NA-split/common/part-013.lua:2812")

NAmanage.RunSaveInstanceCommand = NAmanage.RunSaveInstanceCommand or function()
	local ok, err = pcall(NAmanage.RunSaveInstance)
	if ok then
		DoNotif("SaveInstance 420 Edition finished with your saved NA settings.", 3)
	else
		DoNotif("SaveInstance 420 Edition failed: "..tostring(err), 4)
	end
end

cmd.add({"saveinstance","savegame"},{"saveinstance (savegame)","Saves the game with SaveInstance 420 Edition using your saved options"},__NA_SPLIT_LAZY("part-013.lua", 97692, 98584, 0, "NA-split/common/part-013.lua:2857"))

cmd.add({"admin","whitelist"},{"admin <player>","Whitelist the user to have access to *your* client-side commands, anything they type runs on *you*, not on themselves"},__NA_SPLIT_LAZY("part-013.lua", 98759, 100055, 0, "NA-split/common/part-013.lua:2888"),true)

cmd.add({"unadmin"},{"unadmin <player>","removes someone from being admin"},function(...)
	function ChatMessage(Message,Whisper)
		NAlib.LocalPlayerChat(Message,Whisper or "All")
	end
	const Player=getPlr(NAmanage.PlayerQueryFromArgs(...))
	for _, plr in next, Player do
		if plr~=nil and Admin[plr.UserId] then
			Admin[plr.UserId]=nil
			ChatMessage("You can no longer use commands",plr.Name)
			DoNotif(nameChecker(plr).." is no longer an admin",15)
		else
			DoNotif("Player not found")
		end
	end
end,true)

cmd.add({"partname","partpath","partgrabber"},{"partname (partpath,partgrabber)","gives a ui and allows you click on a part to grab it's path"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/PartGrabber.lua")
end)

cmd.add({"jobid"},{"jobid","Copies your job id"},function()
	if setclipboard then
		setclipboard(tostring(JobId))
		Wait();

		DebugNotif("Copied your jobid ("..JobId..")")
	else
		DoNotif("Your executor does not support setclipboard")
	end
end)

cmd.add({"joinjobid","joinjid","jjobid","jjid"},{"joinjobid <jobid>","Joins the job id you put in"},function(...)
	zeId={...}
	id=zeId[1]
	NAmanage.TeleportServiceCall("TeleportToPlaceInstance", { PlaceId, id, Services.Players.LocalPlayer }, { placeId = PlaceId; placeName = game.Name; action = "JOINING SERVER"; detail = "Job ID "..tostring(id) })
end,true)

NAmanage.CopyScriptsPlugin = NAmanage.CopyScriptsPlugin or {}
(function(csp)
	csp.num = function(n)
		n = tonumber(n) or 0
		if n ~= n or n == math.huge or n == -math.huge then
			return "0"
		end
		local text = Format("%.17g", n)
		if text == "-0" then
			text = "0"
		end
		return text
	end

	csp.cf = function(cf)
		const vals = { cf:GetComponents() }
		for i = 1, #vals do
			vals[i] = csp.num(vals[i])
		end
		return "CFrame.new("..Concat(vals, ", ")..")"
	end

	csp.vec = function(vec)
		return "Vector3.new("..csp.num(vec.X)..", "..csp.num(vec.Y)..", "..csp.num(vec.Z)..")"
	end

	csp.get = function()
		const lp = Services.Players and Services.Players.LocalPlayer
		const ch = lp and lp.Character
		if not ch then
			return nil, "No character found"
		end
		const root = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
		local ok, piv = pcall(function()
			return ch:GetPivot()
		end)
		if not ok or typeof(piv) ~= "CFrame" then
			if not root then
				return nil, "No character pivot found"
			end
			piv = root.CFrame
		end
		return {
			ch = ch;
			root = root;
			piv = piv;
			rcf = root and root.CFrame or piv;
			pos = root and root.Position or piv.Position;
		}
	end

	csp.clip = function(text, msg)
		if type(setclipboard) ~= "function" then
			DoNotif("Your executor does not support setclipboard", 3)
			return
		end
		local ok, err = pcall(setclipboard, tostring(text or ""))
		if ok then
			DoNotif(msg or "Copied script to clipboard.", 3)
		else
			DoNotif("Clipboard failed: "..tostring(err), 4)
		end
	end

	csp.lines = function(list)
		return Concat(list, "\n")
	end

	csp.mkTeleport = function()
		local dat, err = csp.get()
		if not dat then return nil, err end
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local lp = Players.LocalPlayer",
			"local ch = lp.Character or lp.CharacterAdded:Wait()",
			"ch:PivotTo("..csp.cf(dat.piv)..")",
		})
	end

	csp.mkTween = function()
		local dat, err = csp.get()
		if not dat then return nil, err end
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local TweenService = game:GetService(\"TweenService\")",
			"local lp = Players.LocalPlayer",
			"local ch = lp.Character or lp.CharacterAdded:Wait()",
			"local root = ch:WaitForChild(\"HumanoidRootPart\")",
			"local info = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)",
			"local tw = TweenService:Create(root, info, { CFrame = "..csp.cf(dat.rcf).." })",
			"tw:Play()",
			"tw.Completed:Wait()",
		})
	end

	csp.mkMoveTo = function()
		local dat, err = csp.get()
		if not dat then return nil, err end
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local lp = Players.LocalPlayer",
			"local ch = lp.Character or lp.CharacterAdded:Wait()",
			"local hum = ch:FindFirstChildOfClass(\"Humanoid\") or ch:WaitForChild(\"Humanoid\")",
			"hum:MoveTo("..csp.vec(dat.pos)..")",
			"hum.MoveToFinished:Wait()",
		})
	end

	csp.mkLerp = function()
		local dat, err = csp.get()
		if not dat then return nil, err end
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local RunService = game:GetService(\"RunService\")",
			"local lp = Players.LocalPlayer",
			"local ch = lp.Character or lp.CharacterAdded:Wait()",
			"local root = ch:WaitForChild(\"HumanoidRootPart\")",
			"local goal = "..csp.cf(dat.rcf),
			"local con",
			"con = RunService.Heartbeat:Connect(function(dt)",
			"\tif not root.Parent then con:Disconnect() return end",
			"\troot.CFrame = root.CFrame:Lerp(goal, math.clamp(dt * 8, 0, 1))",
			"\tif (root.Position - goal.Position).Magnitude <= 0.5 then",
			"\t\troot.CFrame = goal",
			"\t\tcon:Disconnect()",
			"\tend",
			"end)",
		})
	end

	csp.mkGame = function()
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local TeleportService = game:GetService(\"TeleportService\")",
			"local ExperienceService = game:GetService(\"ExperienceService\")",
			"local lp = Players.LocalPlayer",
			"local params = { placeId = "..tostring(PlaceId).." }",
			"local usedFallback = false",
			"local function fallback() if usedFallback then return end usedFallback = true pcall(function() ExperienceService:LaunchExperience(params) end) end",
			"local con; con = TeleportService.TeleportInitFailed:Connect(function(player) if player == lp then if con then con:Disconnect() end fallback() end end)",
			"local ok = pcall(function() TeleportService:Teleport("..tostring(PlaceId)..", lp) end)",
			"if not ok then if con then con:Disconnect() end fallback() end",
		})
	end

	csp.mkServer = function()
		const instanceId = Format("%q", tostring(JobId or ""))
		return csp.lines({
			"local Players = game:GetService(\"Players\")",
			"local TeleportService = game:GetService(\"TeleportService\")",
			"local ExperienceService = game:GetService(\"ExperienceService\")",
			"local lp = Players.LocalPlayer",
			"local params = { placeId = "..tostring(PlaceId)..", gameInstanceId = "..instanceId.." }",
			"local usedFallback = false",
			"local function fallback() if usedFallback then return end usedFallback = true pcall(function() ExperienceService:LaunchExperience(params) end) end",
			"local con; con = TeleportService.TeleportInitFailed:Connect(function(player) if player == lp then if con then con:Disconnect() end fallback() end end)",
			"local ok = pcall(function() TeleportService:TeleportToPlaceInstance("..tostring(PlaceId)..", "..instanceId..", lp) end)",
			"if not ok then if con then con:Disconnect() end fallback() end",
		})
	end

	csp.run = function(maker, msg)
		local text, err = maker()
		if not text then
			DoNotif(tostring(err or "Failed to create script"), 3)
			return
		end
		csp.clip(text, msg)
	end
end)(NAmanage.CopyScriptsPlugin)

cmd.add({"copyteleport","ct"},{"copyteleport (ct)","Copies a script that teleports you to your coordinates"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkTeleport, "Copied teleport script to clipboard.")
end)

cmd.add({"copytween","ctw"},{"copytween (ctw)","Copies a TweenService script that moves you to your coordinates"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkTween, "Copied tween script to clipboard.")
end)

cmd.add({"copymoveto","cmt"},{"copymoveto (cmt)","Copies a Humanoid:MoveTo script that moves you to your coordinates"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkMoveTo, "Copied MoveTo script to clipboard.")
end)

cmd.add({"copylerp","cl"},{"copylerp (cl)","Copies a CFrame:Lerp script that moves you to your coordinates"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkLerp, "Copied Lerp script to clipboard.")
end)

cmd.add({"copytptogame","cttg"},{"copytptogame (cttg)","Copies a script for teleporting to the game you are currently in"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkGame, "Copied game teleport script to clipboard.")
end)

cmd.add({"copytptoserver","ctts"},{"copytptoserver (ctts)","Copies a script for teleporting to your current game server"},function()
	NAmanage.CopyScriptsPlugin.run(NAmanage.CopyScriptsPlugin.mkServer, "Copied server teleport script to clipboard.")
end)

NAStuff.srv = NAStuff.srv or {}

NAStuff.srvWorker = NAStuff.srvWorker or "https://solaraserverhop.ltseverydayyou.workers.dev"

NAStuff.srv.b = {
	"https://games.rotunnel.com",
	"https://games.roproxy.com",
	"https://games.roblox.com",
}

NAStuff.srv.latency = type(NAStuff.srv.latency) == "table" and NAStuff.srv.latency or {}
NAStuff.srv.latency.cfg = {
	rovalraBase = "https://apis.rovalra.com";
	datacentersUrl = "https://apis.rovalra.com/v1/datacenters/list";
	geolocationUrl = "https://ipapi.co/json/";
	modelTtl = 900;
	regionTtl = 45;
	publicPageLimit = 25;
	regionPageLimit = 2;
	requestDelay = 0.12;
	baseOverheadMs = 30;
	defaultCoefficient = 1;
	minCoefficient = 0.3;
	maxCoefficient = 3;
	calibrationMinDistanceKm = 200;
}
NAStuff.srv.latency.model = type(NAStuff.srv.latency.model) == "table" and NAStuff.srv.latency.model or {
	ready = false;
	loading = false;
	updatedAt = 0;
	datacenters = {};
	origin = nil;
	originIsReal = false;
	coefficient = 1;
	baseOverheadMs = 30;
	currentServerRealPing = nil;
	currentServerCity = nil;
	cityOrder = {};
	cityRank = {};
	cityPing = {};
}
NAStuff.srv.latency.regionCache = type(NAStuff.srv.latency.regionCache) == "table" and NAStuff.srv.latency.regionCache or {}
NAStuff.srv.detailsCache = type(NAStuff.srv.detailsCache) == "table" and NAStuff.srv.detailsCache or {}
NAStuff.srv.countsCache = type(NAStuff.srv.countsCache) == "table" and NAStuff.srv.countsCache or {}
NAStuff.srv.detailsTtl = tonumber(NAStuff.srv.detailsTtl) or 60
NAStuff.srv.countsTtl = tonumber(NAStuff.srv.countsTtl) or 60

NAStuff.srv.j = function(self, s)
	if type(s) ~= "string" or #s == 0 then
		return nil
	end
	local ok, js = pcall(function()
		return Services.HttpService:JSONDecode(s)
	end)
	if ok and type(js) == "table" then
		return js
	end
	return nil
end

NAStuff.srv.get = function(self, url)
	local ok, body = NAmanage.HttpGet(url, {
		timeout = 6,
		maxAttempts = 5,
		Headers = { Accept = "application/json" },
	})
	if ok and type(body) == "string" and #body > 0 then
		return body
	end
end

NAStuff.srv.extractLatLon = function(self, location)
	if type(location) ~= "table" then
		return nil, nil
	end
	if type(location.latLong) == "table" then
		return tonumber(location.latLong[1]), tonumber(location.latLong[2])
	end
	if location.latitude ~= nil and location.longitude ~= nil then
		return tonumber(location.latitude), tonumber(location.longitude)
	end
	if location.lat ~= nil and location.lon ~= nil then
		return tonumber(location.lat), tonumber(location.lon)
	end
	return nil, nil
end

NAStuff.srv.haversine = __NA_SPLIT_LAZY("part-013.lua", 111529, 112041, 0, "NA-split/common/part-013.lua:3248")

NAStuff.srv.getCurrentRealPing = function(self)
	local ok, value = pcall(function()
		return Services.Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" and value > 0 then
		return value
	end
	return nil
end

NAStuff.srv.getCurrentServerCity = __NA_SPLIT_LAZY("part-013.lua", 112344, 112905, 0, "NA-split/common/part-013.lua:3271")


NAStuff.srv.parseIsoTimestamp = function(self, value)
	if type(value) ~= "string" or value == "" then return nil end
	local y, mo, d, h, mi, s = value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)T(%d%d):(%d%d):(%d%d)")
	y, mo, d, h, mi, s = tonumber(y), tonumber(mo), tonumber(d), tonumber(h), tonumber(mi), tonumber(s)
	if not (y and mo and d and h and mi and s) then return nil end
	local ok, dt = pcall(DateTime.fromUniversalTime, y, mo, d, h, mi, s)
	if ok and dt then return dt.UnixTimestamp end
	return nil
end

NAStuff.srv.formatUptime = __NA_SPLIT_LAZY("part-013.lua", 113457, 114136, 0, "NA-split/common/part-013.lua:3298")

NAStuff.srv.normalizeDetail = __NA_SPLIT_LAZY("part-013.lua", 114171, 115751, 0, "NA-split/common/part-013.lua:3314")

NAStuff.srv.fetchDetails = __NA_SPLIT_LAZY("part-013.lua", 115783, 117201, 0, "NA-split/common/part-013.lua:3347")

NAStuff.srv.getServerDetail = function(self, placeId, serverId, force)
	const id = tostring(serverId or "")
	if id == "" then return nil end
	const map = self:fetchDetails(placeId, { id }, force)
	return map[id]
end

NAStuff.srv.getCounts = __NA_SPLIT_LAZY("part-013.lua", 117454, 118085, 0, "NA-split/common/part-013.lua:3393")

NAStuff.srv.queryRoValraServers = __NA_SPLIT_LAZY("part-013.lua", 118124, 119076, 0, "NA-split/common/part-013.lua:3409")

NAStuff.srv.resolveRegionQuery = __NA_SPLIT_LAZY("part-013.lua", 119114, 120134, 0, "NA-split/common/part-013.lua:3438")

NAStuff.srv.matchPublicByIds = __NA_SPLIT_LAZY("part-013.lua", 120170, 121382, 0, "NA-split/common/part-013.lua:3466")

NAStuff.srv.pickUptime = __NA_SPLIT_LAZY("part-013.lua", 121412, 121924, 0, "NA-split/common/part-013.lua:3495")

NAStuff.srv.pickVersion = __NA_SPLIT_LAZY("part-013.lua", 121955, 122573, 0, "NA-split/common/part-013.lua:3507")

NAStuff.srv.pickOldestVersion = __NA_SPLIT_LAZY("part-013.lua", 122610, 123349, 0, "NA-split/common/part-013.lua:3521")

NAStuff.srv.pickRegion = __NA_SPLIT_LAZY("part-013.lua", 123379, 124409, 0, "NA-split/common/part-013.lua:3537")

NAStuff.srv.refreshLatencyModel = __NA_SPLIT_LAZY("part-013.lua", 124448, 127994, 0, "NA-split/common/part-013.lua:3560")

NAStuff.srv.pg = __NA_SPLIT_LAZY("part-013.lua", 128016, 129492, 0, "NA-split/common/part-013.lua:3676")

NAStuff.srv.collect = __NA_SPLIT_LAZY("part-013.lua", 129519, 130694, 0, "NA-split/common/part-013.lua:3720")

NAStuff.srv.regionIds = __NA_SPLIT_LAZY("part-013.lua", 130723, 131906, 0, "NA-split/common/part-013.lua:3760")

NAStuff.srv.sortCandidates = __NA_SPLIT_LAZY("part-013.lua", 131940, 132739, 0, "NA-split/common/part-013.lua:3794")

NAStuff.srv.pickLatency = __NA_SPLIT_LAZY("part-013.lua", 132770, 133932, 0, "NA-split/common/part-013.lua:3822")

NAStuff.srv.latencyText = function(self, server, fallbackLatency)
	server = type(server) == "table" and server or {}
	const value = tonumber(server.latency) or tonumber(fallbackLatency) or tonumber(server.ping) or 0
	local text = value > 0 and ((server.latencyEstimated == true and "~" or "")..tostring(math.floor(value)).." ms") or "unknown latency"
	const regionText = server.regionLabel or server.region
	if regionText and tostring(regionText) ~= "" then
		text ..= " | "..tostring(regionText)
	end
	return text
end

NAStuff.srv.enrichLatencyList = __NA_SPLIT_LAZY("part-013.lua", 134500, 136478, 0, "NA-split/common/part-013.lua:3872")

NAStuff.srv.scan = function(self, mode, placeId)
	const server, err = self:pickLatency(placeId or PlaceId, mode)
	if not server then
		return nil, nil, nil, nil, err
	end
	return server.id, server.playing, tonumber(server.latency) or tonumber(server.ping), server, nil
end

NAmanage.ServerhopDefault = function()
	DebugNotif("Teleporting with the legacy serverhop method")
	local ok, err = NAmanage.TeleportServiceCall("Teleport", { PlaceId, Services.Players.LocalPlayer }, {
		placeId = PlaceId;
		placeName = game.Name;
		action = "SERVER HOP";
		detail = "Legacy Roblox serverhop";
	})
	if not ok then
		DebugNotif("Teleport failed: "..tostring(err or "?"))
		return false, err
	end
	return true
end

NAmanage.ServerhopLegacyPick = __NA_SPLIT_LAZY("part-013.lua", 137241, 138480, 0, "NA-split/common/part-013.lua:3957")

NAmanage.ServerhopLegacyServer = __NA_SPLIT_LAZY("part-013.lua", 138518, 139404, 0, "NA-split/common/part-013.lua:3989")

NAmanage.ServerhopAdvanced = __NA_SPLIT_LAZY("part-013.lua", 139438, 140505, 0, "NA-split/common/part-013.lua:4007")

NAmanage.SmallServerhopLegacy = function()
	return NAmanage.ServerhopLegacyServer("low", "SMALL SERVER HOP", "Legacy small server")
end

NAmanage.SmallServerhopRoValra = __NA_SPLIT_LAZY("part-013.lua", 140684, 141434, 0, "NA-split/common/part-013.lua:4039")

NAmanage.PingServerhopLegacy = function()
	return NAmanage.ServerhopLegacyServer("ping", "PING SERVER HOP", "Legacy best Roblox ping")
end

NAmanage.PingServerhopRoValra = __NA_SPLIT_LAZY("part-013.lua", 141615, 142378, 0, "NA-split/common/part-013.lua:4060")

NAmanage.ServerhopMethodPicker = __NA_SPLIT_LAZY("part-013.lua", 142416, 143002, 0, "NA-split/common/part-013.lua:4077")

NAmanage.ServerhopResolveMethod = __NA_SPLIT_LAZY("part-013.lua", 143041, 143704, 0, "NA-split/common/part-013.lua:4093")

cmd.add({"serverhop","shop"},{"serverhop [default/advanced] (shop)","serverhop using Roblox's default handling or NA's advanced RoValra method"},__NA_SPLIT_LAZY("part-013.lua", 143854, 144906, 0, "NA-split/common/part-013.lua:4108"))

cmd.add({"smallserverhop","sshop"},{"smallserverhop [legacy/rovalra] (sshop)","serverhop to a small server using Roblox data or RoValra"},function(method)
	Wait()
	return NAmanage.ServerhopResolveMethod(method, "Small Serverhop", "Legacy chooses the smallest server from Roblox's public server data. RoValra chooses a small server inside the best-latency region.", NAmanage.SmallServerhopLegacy, NAmanage.SmallServerhopRoValra, "Usage: smallserverhop [legacy/rovalra]")
end)

cmd.add({"pingserverhop","pshop"},{"pingserverhop [legacy/rovalra] (pshop)","serverhop by Roblox-reported ping or RoValra estimated latency"},function(method)
	Wait()
	return NAmanage.ServerhopResolveMethod(method, "Ping Serverhop", "Legacy sorts by Roblox's reported server ping. RoValra estimates the best region and latency before choosing.", NAmanage.PingServerhopLegacy, NAmanage.PingServerhopRoValra, "Usage: pingserverhop [legacy/rovalra]")
end)

NAmanage.RoValraHopServer = __NA_SPLIT_LAZY("part-013.lua", 145880, 146649, 0, "NA-split/common/part-013.lua:4146")

cmd.add({"oldserverhop","oldhop"},{"oldserverhop (oldhop)","serverhop to one of the oldest active servers"},function()
	Wait()
	DebugNotif("Searching for an old active server")
	local server, err = NAStuff.srv:pickUptime(PlaceId, "oldest")
	if not server then DebugNotif("No old server found: "..tostring(err or "unknown")) return end
	NAmanage.RoValraHopServer(server, "OLDEST SERVER HOP", "Oldest active server")
end)

cmd.add({"newserverhop","newhop"},{"newserverhop (newhop)","serverhop to one of the newest active servers"},function()
	Wait()
	DebugNotif("Searching for a new active server")
	local server, err = NAStuff.srv:pickUptime(PlaceId, "newest")
	if not server then DebugNotif("No new server found: "..tostring(err or "unknown")) return end
	NAmanage.RoValraHopServer(server, "NEWEST SERVER HOP", "Newest active server")
end)

cmd.add({"versionhop","vhop"},{"versionhop <version> (vhop)","serverhop to a server running a specific active place version"},function(version)
	const ver = tonumber(version)
	if not ver then DoNotif("Usage: versionhop <version>", 4, "Serverhop") return end
	Wait()
	local server, err = NAStuff.srv:pickVersion(PlaceId, ver)
	if not server then DebugNotif("No server found for version "..tostring(ver)..": "..tostring(err or "unknown")) return end
	NAmanage.RoValraHopServer(server, "VERSION SERVER HOP", "Place version "..tostring(math.floor(ver)))
end)

cmd.add({"oldversionhop","ovhop"},{"oldversionhop (ovhop)","serverhop to the oldest currently active place version"},function()
	Wait()
	local server, err, version = NAStuff.srv:pickOldestVersion(PlaceId)
	if not server then DebugNotif("No old-version server found: "..tostring(err or "unknown")) return end
	NAmanage.RoValraHopServer(server, "OLD VERSION SERVER HOP", "Oldest active version "..tostring(version or server.placeVersion or "?"))
end)

cmd.add({"regionhop","rhop"},{"regionhop <region/city> (rhop)","serverhop to a public server in a requested RoValra region"},function(...)
	const query = Concat({...}, " "):match("^%s*(.-)%s*$") or ""
	if query == "" then DoNotif("Usage: regionhop <region/city>", 4, "Serverhop") return end
	Wait()
	local server, err, resolved = NAStuff.srv:pickRegion(PlaceId, query)
	if not server then DebugNotif("No server found for region "..query..": "..tostring(err or "unknown")) return end
	NAmanage.RoValraHopServer(server, "REGION SERVER HOP", "Region: "..tostring((resolved and resolved.city) or query))
end)

cmd.add({"autorejoin", "autorj"}, {"autorejoin (autorj)", "Rejoins the server if you get kicked / disconnected"}, __NA_SPLIT_LAZY("part-013.lua", 149262, 153682, 0, "NA-split/common/part-013.lua:4201"))

cmd.add({"unautorejoin", "unautorj"}, {"unautorejoin (unautorj)", "Disables auto rejoin command"}, function()
	if NAlib.isConnected("autorejoin") then
		NAlib.disconnect("autorejoin")
		DebugNotif("Auto Rejoin is now disabled!")
	else
		DebugNotif("Auto Rejoin is already disabled!")
	end
end)

cmd.add({"functionspy"},{"functionspy","Check console"},__NA_SPLIT_LAZY("part-013.lua", 154048, 167330, 0, "NA-split/common/part-013.lua:4352"))

cmd.add({"fly"},{"fly [speed]","Enable flight"},function(...)
	const arg=(...) or nil
	flyVariables.flySpeed=tonumber(arg) or flyVariables.flySpeed or 1
	NAmanage.connectFlyKey()
	NAmanage.activateFlightModeFromCommand("fly")
	if not IsOnMobile then
		Wait()
		DebugNotif("Fly enabled. Press '"..string.upper(flyVariables.toggleKey).."' to fly/unfly.")
	end
end,true)

cmd.add({"unfly"},{"unfly","Disable flight"},function()
	NAmanage.deactivateMode("fly")
end)

cmd.add({"cframefly","cfly"},{"cframefly [speed] (cfly)","Enable CFrame-based flight with respawn-safe cleanup"},function(...)
	const arg=(...) or nil
	flyVariables.cFlySpeed=tonumber(arg) or flyVariables.cFlySpeed or 1
	flyVariables.flySpeed=flyVariables.cFlySpeed
	NAmanage.connectCFlyKey()
	NAmanage.activateFlightModeFromCommand("cfly")
	if not IsOnMobile then
		Wait()
		DebugNotif("CFrame Fly enabled. Press '"..string.upper(flyVariables.cToggleKey).."' to cfly/uncfly.")
	end
end,true)

cmd.add({"uncframefly","uncfly"},{"uncfly","Disable CFrame-based flight"},function()
	NAmanage.deactivateMode("cfly")
end)

cmd.add({"tfly","tweenfly"},{"tfly [speed] (tweenfly)","Enables smooth flying"},function(...)
	const arg=(...) or nil
	flyVariables.TflySpeed=tonumber(arg) or flyVariables.TflySpeed or 1
	NAmanage.connectTFlyKey()
	NAmanage.activateFlightModeFromCommand("tfly")
	if not IsOnMobile then
		Wait()
		DebugNotif("TFly enabled. Press '"..string.upper(flyVariables.tflyToggleKey).."' to tfly/untfly.")
	end
end,true)

cmd.add({"untfly","untweenfly"},{"untfly","Disables tween flying"},function()
	NAmanage.deactivateMode("tfly")
end)

cmd.add({"tpfly","translatefly"},{"tpfly [speed] (translatefly)","Enable TranslateBy-based flight without forcing PlatformStand"},function(...)
	const arg=(...) or nil
	flyVariables.tpFlySpeed=math.max(0, tonumber(arg) or flyVariables.tpFlySpeed or 1)
	NAmanage.connectTPFlyKey()
	NAmanage.activateFlightModeFromCommand("tpfly")
	if not IsOnMobile then
		Wait()
		DebugNotif("TPFly enabled. Press '"..string.upper(flyVariables.tpFlyToggleKey).."' to tpfly/untpfly.")
	end
end,true)

cmd.add({"untpfly","untranslatefly"},{"untpfly","Disable TranslateBy-based flight"},function()
	NAmanage.deactivateMode("tpfly")
end)

-- idk what i am doing lol (bored af :P)

cmd.add({"noclip","nclip","nc"},{"noclip","Disable your player's collision"},__NA_SPLIT_LAZY("part-013.lua", 169746, 170393, 0, "NA-split/common/part-013.lua:4811"))

cmd.add({"clip","unnoclip","stopclip","unnclip","unnc"},{"clip","Enable your player's collision"},function()
	NAStuff._ncClip = true
	NAlib.disconnect("noclip")

	const col = NAStuff._ncColl
	if type(col) == "table" then
		for part, can in col do
			if typeof(part) == "Instance" and part.Parent and part:IsA("BasePart") then
				part.CanCollide = can == true
			end
			col[part] = nil
		end
	end

	NAStuff._ncColl = nil
end)

cmd.add({"antianchor","aa"},{"antianchor","Prevent your parts from being anchored"},__NA_SPLIT_LAZY("part-013.lua", 170927, 173356, 0, "NA-split/common/part-013.lua:4857"))

cmd.add({"unantianchor","unaa"},{"unantianchor","Allow your parts to be anchored"},__NA_SPLIT_LAZY("part-013.lua", 173445, 174010, 0, "NA-split/common/part-013.lua:4921"))

originalPos = nil
platformPart = nil
activationTime = nil

cmd.addRestricted({"antibang"}, {"antibang", "prevents users to bang you (still WORK IN PROGRESS)"}, function()
	NAlib.disconnect("antibang_loop")

	local root = getRoot(LocalPlayer.Character)
	if not root then return end

	originalPos = root.CFrame
	const orgHeight = Services.Workspace.FallenPartsDestroyHeight
	const anims = {"rbxassetid://5918726674", "rbxassetid://148840371", "rbxassetid://698251653", "rbxassetid://72042024", "rbxassetid://189854234", "rbxassetid://106772613", "rbxassetid://10714360343", "rbxassetid://95383980"}
	local inVoid = false
	local targetPlayer = nil
	local toldNotif = false
	local activationTime = nil
	const backshotState = {}

	LocalPlayer.CharacterAdded:Connect(function(char)
		Wait(1)
		root = getRoot(char)
	end)

	const function startAntibang(player)
		if not player then
			return
		end

		inVoid = true
		activationTime = tick()
		targetPlayer = player
		Services.Workspace.FallenPartsDestroyHeight = 0/1/0

		if platformPart then
			platformPart:Destroy()
		end

		platformPart = InstanceNew("Part")
		platformPart.Size = Vector3.new(9999, 1, 9999)
		platformPart.Anchored = true
		platformPart.CanCollide = true
		platformPart.Transparency = 1
		platformPart.Position = Vector3.new(0, orgHeight - 30, 0)
		platformPart.Parent = Services.Workspace
		NAmanage.UG_setRootCFrame(root, CFrame.new(Vector3.new(0, orgHeight - 25, 0)))

		if not toldNotif then
			toldNotif = true
			DebugNotif("Antibang activated | Target: "..nameChecker(targetPlayer), 2)
		end
	end

	const function detectBackshot(player, back, deltaTime)
		const char = player.Character
		const ehrp = char and getRoot(char)
		const ehum = char and getHum(char)
		local data = backshotState[player]
		local ok = false
		local triggered = false
		const dt = deltaTime or 0

		if ehrp and ehum and root then
			const dist = (ehrp.Position - root.Position).Magnitude
			if dist < 10 then
				const dirToThem = (ehrp.Position - root.Position).Unit
				const backDot = back:Dot(dirToThem)
				if backDot > 0.5 then
					const toMe = (root.Position - ehrp.Position).Unit
					const faceDot = ehrp.CFrame.LookVector:Dot(toMe)
					if faceDot > 0.4 then
						const mv = ehum.MoveDirection
						if mv.Magnitude > 0.1 then
							ok = true
							const mvDot = mv.Unit:Dot(back)
							data = data or {lastSign = 0, flips = 0, t = 0}
							backshotState[player] = data

							local sign = 0
							if mvDot > 0.3 then
								sign = 1
							elseif mvDot < -0.3 then
								sign = -1
							end

							if sign ~= 0 and sign ~= data.lastSign then
								data.flips += 1
								data.lastSign = sign
							end

							data.t += dt
							if data.t >= 1 then
								if data.flips >= 3 then
									triggered = true
								end
								data.flips = 0
								data.t = 0
							end
						end
					end
				end
			end
		end

		if not ok and data then
			data.lastSign = 0
			data.flips = 0
			data.t = 0
		end

		return triggered
	end

	NAlib.connect("antibang_loop", Services.RunService.PreSimulation:Connect(function(_, dt)
		if not root then
			return
		end

		const back = -root.CFrame.LookVector

		for _, p in __lt.cm("Players", "GetPlayers") do
			if p ~= LocalPlayer then
				const char = p.Character
				const targetRoot = char and getRoot(char)
				if targetRoot then
					if not inVoid and detectBackshot(p, back, dt) then
						startAntibang(p)
					end

					if (targetRoot.Position - root.Position).Magnitude <= 10 then
						const humanoid = getPlrHum(p)
						if humanoid then
							const tracks = humanoid:GetPlayingAnimationTracks()
							for _, t in tracks do
								if Discover(anims, t.Animation.AnimationId) then
									if not inVoid then
										startAntibang(p)
									end
								end
							end
						end
					end
				end
			end
		end

		if inVoid then
			if (not targetPlayer or not targetPlayer.Character or not getPlrHum(targetPlayer) or getPlrHum(targetPlayer).Health <= 0)
				or (activationTime and tick() - activationTime >= 10) then
				inVoid = false
				targetPlayer = nil
				NAmanage.UG_setRootCFrame(root, originalPos)
				root.Anchored = true
				Wait()
				root.Anchored = false
				Services.Workspace.FallenPartsDestroyHeight = orgHeight
				if platformPart then
					platformPart:Destroy()
					platformPart = nil
				end
				if toldNotif then
					toldNotif = false
					if activationTime and tick() - activationTime >= 10 then
						DebugNotif("Antibang deactivated (timeout)", 2)
					else
						DebugNotif("Antibang deactivated", 2)
					end
				end
			end
		end
	end))

	DebugNotif("Antibang Enabled", 3)
end)

cmd.addRestricted({"unantibang"}, {"unantibang", "disables antibang"}, function()
	NAlib.disconnect("antibang_loop")
	if platformPart then
		platformPart:Destroy()
		platformPart = nil
	end
	DebugNotif("Antibang Disabled", 3)
end)

NAmanage.getOrbitSpeed=function(v)
	const n = tonumber(v)
	if not n then
		return 0.05
	end
	return math.clamp(n, 0.005, 1)
end

cmd.add({"orbit"}, {"orbit <player|npc:filter> <distance> [speed]", "Orbit around a player or NPC"}, __NA_SPLIT_LAZY("part-013.lua", 179300, 180323, 0, "NA-split/common/part-013.lua:5131"), true)

cmd.add({"uporbit"}, {"uporbit <player|npc:filter> <distance> [speed]", "Orbit around a player or NPC on the Y axis"}, __NA_SPLIT_LAZY("part-013.lua", 180454, 181477, 0, "NA-split/common/part-013.lua:5159"), true)

cmd.add({"unorbit"}, {"unorbit", "Stop orbiting"}, function()
	NAlib.disconnect("orbit")
end)

fcBTNTOGGLE = nil

NAmanage.StartFreecamAtCFrame=function(cframe)
	if typeof(cframe) ~= "CFrame" then
		return false
	end
	if NAFreecam and NAFreecam.IsEnabled() and NAFreecam.SetCFrame then
		return NAFreecam.SetCFrame(cframe)
	end
	if NAlib.isConnected("freecam") and typeof(NAStuff.FreecamLegacyPart) == "Instance" then
		NAStuff.FreecamLegacyPart.CFrame = cframe
		return true
	end
	NAStuff.FreecamStartCFrame = cframe
	cmd.run({"freecam"})
	return true
end

cmd.add({"freecam","fc","fcam"},{"freecam [speed] (fc,fcam)","Enable free camera"},__NA_SPLIT_LAZY("part-013.lua", 182152, 190162, 0, "NA-split/common/part-013.lua:5209"), true)

cmd.add({"freecamgoto","fcgoto","fcgo","fcg","freecamto","fcto"},{"freecamgoto <player|npc:filter> (fcgoto,fcgo,fcg,freecamto,fcto)","Start or move freecam to a player or NPC"},__NA_SPLIT_LAZY("part-013.lua", 190351, 190935, 0, "NA-split/common/part-013.lua:5469"), true)

cmd.add({"freecamgotopart","fcgotopart","fcgpart","fcgp","freecamtopart","fctopart","fctp"},{"freecamgotopart <partname> (fcgotopart,fcgpart,fcgp,freecamtopart,fctopart,fctp)","Start or move freecam to an exact part name"},__NA_SPLIT_LAZY("part-013.lua", 191170, 191705, 0, "NA-split/common/part-013.lua:5494"), true)

cmd.add({"unfreecam","unfc","unfcam"},{"unfreecam (unfc,unfcam)","Disable free camera"},function()
	NAStuff.FreecamStartCFrame = nil
	NAStuff.FreecamLegacyPart = nil
	if NAFreecam and NAFreecam.IsEnabled() then
		NAFreecam.Stop()
	end
	NAlib.disconnect("freecam")
	camera.CameraSubject = getChar()
	SpawnCall(function() cmd.run({"unfr"}) end)
	flyVariables.mOn = false
	if fcBTNTOGGLE then fcBTNTOGGLE:Destroy() fcBTNTOGGLE = nil end
	DebugNotif("Freecam disabled", 2)
end)

cmd.add({"nohats","drophats"},{"nohats (drophats)","Drop all of your hats"},function()
	for _,hat in getChar():GetChildren() do
		if hat:IsA("Accoutrement") then
			hat:FindFirstChildWhichIsA("Weld",true):Destroy()
		end
	end
end)

cmd.add({"instantrespawn", "instantr", "irespawn"}, {"instantrespawn (instantr, irespawn)", "respawn instantly"}, __NA_SPLIT_LAZY("part-013.lua", 192560, 193327, 0, "NA-split/common/part-013.lua:5538"))

function getAllTools()
	const tools={}
	const backpack=localPlayer:FindFirstChildWhichIsA("Backpack")
	if backpack then
		for i,v in backpack:GetChildren() do
			if v:IsA("Tool") then
				Insert(tools,v)
			end
		end
	end
	for i,v in character:GetChildren() do
		if v:IsA("Tool") then
			Insert(tools,v)
		end
	end
	return tools
end

cmd.add({"circlemath", "cm"}, {"circlemath <mode> <size>", "Gay circle math\nModes: a,b,c,d,e"}, __NA_SPLIT_LAZY("part-013.lua", 193782, 195333, 0, "NA-split/common/part-013.lua:5586"),true)

GRIPUITHINGYIDFK = nil

cmd.add({"grippos", "setgrip"}, {"grippos (setgrip)", "Opens a UI to manually input grip offset and rotation."}, __NA_SPLIT_LAZY("part-013.lua", 195483, 200417, 0, "NA-split/common/part-013.lua:5651"))

cmd.add({"seizure"}, {"seizure", "Gives you a seizure"}, __NA_SPLIT_LAZY("part-013.lua", 200480, 202525, 0, "NA-split/common/part-013.lua:5813"))

cmd.add({"unseizure"}, {"unseizure", "Stops you from having a seizure not in real life noob"}, __NA_SPLIT_LAZY("part-013.lua", 202626, 203372, 0, "NA-split/common/part-013.lua:5878"))

FakeLagCfg = { interval = 0.05, jitter = 0.02, duration = nil }

cmd.add({"fakelag", "flag"}, {"fakelag (flag)", "fake lag"}, __NA_SPLIT_LAZY("part-013.lua", 203506, 204983, 0, "NA-split/common/part-013.lua:5910"))

cmd.add({"unfakelag", "unflag"}, {"unfakelag (unflag)", "stops the fake lag command"}, function()
	if not FakeLag and not NAlib.isConnected("FakeLag") then return end
	FakeLag = false
	NAlib.disconnect("FakeLag")
	const r = getRoot(getChar())
	if r then NAlib.setProperty(r, "Anchored", false) end
end)

r=math.rad
center=CFrame.new(1.5,0.5,-1.5)

cmd.add({"hide", "unshow"}, {"hide <player> (unshow)", "places the selected player to lighting"}, function(...)
	Wait()
	DebugNotif("Hid the player")
	const Username = (...)
	const target = getPlr(Username)
	for _, plr in next, target do
		if plr and plr.Character then
			const A_1 = "/mute "..plr.Name
			const A_2 = "All"
			NAlib.LocalPlayerChat(A_1, A_2)
			plr.Character.Parent = Services.Lighting
		end
	end
end, true)

cmd.add({"unhide", "show"}, {"show <player> (unhide)", "places the selected player back to workspace"}, function(...)
	Wait()
	DebugNotif("Unhid the player")
	const Username = (...)
	const target = getPlr(Username)
	for _, plr in next, target do
		if plr and plr.Character then
			const A_1 = "/unmute "..plr.Name
			const A_2 = "All"
			NAlib.LocalPlayerChat(A_1, A_2)
			plr.Character.Parent = Services.Workspace
		end
	end
end, true)

cmd.add({"aimbot","aimbotui","aimbotgui"},{"aimbot (aimbotui,aimbotgui)","aimbot and yeah"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/NewAimbot.lua")
	--NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/Aimbot.lua",true)
end)

NAmanage.toolCache = NAmanage.ensureWeakKeyTable(NAmanage.toolCache or {})
NAmanage.toolGrabCol = NAmanage.ensureWeakKeyTable(NAmanage.toolGrabCol or {})
NAmanage.grabBusy = NAmanage.ensureWeakKeyTable(NAmanage.grabBusy or {})
NAmanage.toolCacheReady = NAmanage.toolCacheReady or false

NAmanage.isOwnPackTool = NAmanage.isOwnPackTool or function(tool)
	if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then
		return false
	end

	const char = getChar()
	const bp = getBp()
	return (char and tool:IsDescendantOf(char)) or (bp and tool:IsDescendantOf(bp))
end

NAmanage.isCharTool = NAmanage.isCharTool or __NA_SPLIT_LAZY("part-013.lua", 207159, 207752, 0, "NA-split/common/part-013.lua:6019")

NAmanage.isDroppedTool = NAmanage.isDroppedTool or function(tool)
	if typeof(tool) ~= "Instance" or not tool:IsA("Tool") then
		return false
	end
	if not tool:IsDescendantOf(Services.Workspace) then
		return false
	end
	if NAmanage.isOwnPackTool(tool) then
		return false
	end
	if NAmanage.isCharTool(tool) then
		return false
	end
	return true
end

NAmanage.toolPart = NAmanage.toolPart or function(tool)
	if typeof(tool) ~= "Instance" then
		return nil
	end

	const handle = tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		return handle
	end

	for _, d in NAmanage.QueryDescendants(tool, "BasePart") do
		return d
	end

	return nil
end

NAmanage.toolParts=function(tool)
	const parts = {}
	if typeof(tool) ~= "Instance" then
		return parts
	end

	const handle = tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		parts[#parts + 1] = handle
	end

	for _, d in NAmanage.QueryDescendants(tool, "BasePart") do
		if d ~= handle then
			parts[#parts + 1] = d
		end
	end

	return parts
end

NAmanage.toolPrompts = NAmanage.toolPrompts or function(tool)
	const prompts = {}
	if typeof(tool) ~= "Instance" then
		return prompts
	end

	for _, inst in NAmanage.QueryDescendants(tool, "ProximityPrompt") do
		if inst.Parent then
			prompts[#prompts + 1] = inst
		end
	end

	return prompts
end

NAmanage.toolHasPrompt = NAmanage.toolHasPrompt or function(tool)
	return #NAmanage.toolPrompts(tool) > 0
end

NAmanage.fireToolPrompts = NAmanage.fireToolPrompts or __NA_SPLIT_LAZY("part-013.lua", 209330, 210750, 0, "NA-split/common/part-013.lua:6120")

NAmanage.fireToolPromptsFromCharacter = NAmanage.fireToolPromptsFromCharacter or __NA_SPLIT_LAZY("part-013.lua", 210836, 212174, 0, "NA-split/common/part-013.lua:6181")

NAmanage.touchEquipTool = NAmanage.touchEquipTool or function(tool, root, hum, settleTime)
	if not (tool and root) then
		return false
	end

	NAmanage.touchTool(tool, root)
	const settle = tonumber(settleTime) or 0.05
	if settle > 0 then
		Wait(settle)
	end

	if NAmanage.isOwnPackTool(tool) then
		return true
	end

	if hum then
		NACaller(function()
			hum:EquipTool(tool)
		end)
		if settle > 0 then
			Wait(settle)
		end
	end

	return NAmanage.isOwnPackTool(tool)
end

NAmanage.addToolCache=function(tool)
	if typeof(tool) == "Instance" and tool:IsA("Tool") then
		NAmanage.toolCache[tool] = true
	end
end

NAmanage.scanToolBranch=function(inst)
	if typeof(inst) ~= "Instance" then
		return
	end

	if inst:IsA("Tool") then
		NAmanage.addToolCache(inst)
		return
	end

	if inst:IsA("Folder") or inst:IsA("Model") then
		for _, d in NAmanage.QueryDescendants(inst, "Tool") do
			NAmanage.addToolCache(d)
		end
	end
end
