NAmanage.dropToolCache=function(tool)
	if typeof(tool) == "Instance" and tool:IsA("Tool") then
		NAmanage.toolCache[tool] = nil
		NAmanage.grabBusy[tool] = nil
		NAmanage.restoreToolCollision(tool)
	end
end

NAmanage.initToolCache=__NA_SPLIT_LAZY("part-014.lua", 240, 1545, 0, "NA-split/common/part-014.lua:9")

NAmanage.toolList=__NA_SPLIT_LAZY("part-014.lua", 1568, 2576, 0, "NA-split/common/part-014.lua:57")

NAmanage.saveToolCollision=function(tool)
	if not tool or NAmanage.toolGrabCol[tool] then
		return
	end

	const saved = setmetatable({}, { __mode = "k" })
	for _, part in NAmanage.toolParts(tool) do
		local ok, val = pcall(function()
			return part.CanCollide
		end)
		if ok then
			saved[part] = val
			if val ~= false then
				NACaller(function()
					part.CanCollide = false
				end)
			end
		end
	end
	NAmanage.toolGrabCol[tool] = saved
end

NAmanage.restoreToolCollision=function(tool)
	const saved = tool and NAmanage.toolGrabCol[tool]
	if not saved then
		return
	end

	for part, val in saved do
		if part and part.Parent then
			NACaller(function()
				part.CanCollide = val
			end)
		end
	end
	NAmanage.toolGrabCol[tool] = nil
end

NAmanage.touchTool=function(tool, root)
	if not tool or not root then
		return
	end

	for _, part in NAmanage.toolParts(tool) do
		if part and part.Parent and firetouchinterest then
			NACaller(function()
				firetouchinterest(root, part, 0)
				firetouchinterest(part, root, 0)
				firetouchinterest(root, part, 1)
				firetouchinterest(part, root, 1)
			end)
		end
	end
end

NAmanage.pullTool=function(tool, root)
	if not tool or not root then
		return
	end

	const cf = root.CFrame
	local n = 0
	for _, part in NAmanage.toolParts(tool) do
		if part and part.Parent then
			n += 1
			NACaller(function()
				part.AssemblyLinearVelocity = Vector3.zero
				part.AssemblyAngularVelocity = Vector3.zero
				part.CFrame = cf * CFrame.new((n % 3 - 1) * 0.35, 0, -0.7 - (n * 0.03))
			end)
		end
	end
end

NAmanage.grabTool=__NA_SPLIT_LAZY("part-014.lua", 4215, 6802, 0, "NA-split/common/part-014.lua:178")

NAmanage.parseGrabToolArgs=__NA_SPLIT_LAZY("part-014.lua", 6834, 7633, 0, "NA-split/common/part-014.lua:301")

NAmanage.toolGrabNameMatches=function(tool, query, partial)
	query = tostring(query or "")
	if query == "" then return true end
	const name = Lower(tostring(tool and tool.Name or ""))
	const needle = Lower(query)
	if partial == true then
		return string.find(name, needle, 1, true) ~= nil
	end
	return name == needle
end

NAmanage.grabAllTools=__NA_SPLIT_LAZY("part-014.lua", 7993, 9651, 0, "NA-split/common/part-014.lua:340")

NAmanage.notifyGrabToolsResult=__NA_SPLIT_LAZY("part-014.lua", 9687, 10286, 0, "NA-split/common/part-014.lua:388")

cmd.add({"grabtools","gtools","gtls"},{"grabtools [tool name] [range]","Grabs dropped tools, optionally filtering by exact tool name"},function(...)
	const range, query = NAmanage.parseGrabToolArgs(false, ...)
	const count, matched = NAmanage.grabAllTools(range, query, false)
	NAmanage.notifyGrabToolsResult(count, matched, range, query, false)
end)

cmd.add({"grabtoolsfind","gtoolsfind","gtlsfind","grabfind"},{"grabtoolsfind <tool name> [range]","Grabs dropped tools whose names contain the given text"},function(...)
	const range, query = NAmanage.parseGrabToolArgs(true, ...)
	if query == "" then
		DebugNotif("Usage: grabtoolsfind <tool name> [range]", 3)
		return
	end
	const count, matched = NAmanage.grabAllTools(range, query, true)
	NAmanage.notifyGrabToolsResult(count, matched, range, query, true)
end)

cmd.add({"loopgrabtools","loopgrab","lgtools","lgtls","lgrab","lg"},{"loopgrabtools [range]","Loop grabs dropped tools without changing your equipped tool"},function(...)
	if loopgrab then
		DebugNotif("Loop grab already running", 2)
		return
	end
	const firstArg = ...
	const range = tonumber(firstArg)

	loopgrab = true
	DebugNotif("Started loop grabbing tools", 2)
	SpawnCall(function()
		while loopgrab do
			NAmanage.grabAllTools(range, nil, false, true)
			Wait(1)
		end
		DebugNotif("Stopped loop grabbing tools", 2)
	end)
end)

cmd.add({"unloopgrabtools","unloopgrab","unlgtools","unlgtls","unlgrab","unlg"},{"unloopgrabtools","Stops the loop grab command"},function()
	if not loopgrab then
		DebugNotif("Loop grab is not running", 2)
		return
	end
	loopgrab = false
end)

cmd.add({"dance"},{"dance","Does a random dance"},__NA_SPLIT_LAZY("part-014.lua", 11982, 12743, 0, "NA-split/common/part-014.lua:447"))

cmd.add({"undance"},{"undance","Stops the dance command"},function()
	theanim:Stop()
	theanim:Destroy()
end)

cmd.add({"animspoofer","animationspoofer","spoofanim","animspoof"},{"animspoofer (animationspoofer, spoofanim, animspoof)","Loads up an animation spoofer,spoofs animations that use rbxassetid"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/Animation%20Spoofer")
end)

cmd.add({"badgeviewer", "badgeview", "bviewer","badgev","bv"},{"badgeviewer (badgeview, bviewer, badgev, bv)","loads up a badge viewer UI that views all badges in the game you're in"},__NA_SPLIT_LAZY("part-014.lua", 13363, 69313, 0, "NA-split/common/part-014.lua:476"))

cmd.add({"bodytransparency","btransparency","bodyt"}, {"bodytransparency <number> [part1] [part2] ... (btransparency,bodyt)", "Sets LocalTransparencyModifier on selected body parts (no Head) to a value (0-1). UI supports multi-select."}, __NA_SPLIT_LAZY("part-014.lua", 69557, 74312, 0, "NA-split/common/part-014.lua:2013"), true)

cmd.add({"unbodytransparency","unbtransparency","unbodyt"}, {"unbodytransparency (unbtransparency,unbodyt)", "Stops transparency loop"}, __NA_SPLIT_LAZY("part-014.lua", 74461, 75140, 0, "NA-split/common/part-014.lua:2223"))

NAStuff.charMaterialState = NAStuff.charMaterialState or {
	enabled = false;
	mat = nil;
	ch = nil;
	orig = setmetatable({}, { __mode = "k" });
}

originalIO.charMaterialState=function()
	local st = NAStuff.charMaterialState
	if type(st) ~= "table" then
		st = {
			enabled = false;
			mat = nil;
			ch = nil;
			orig = setmetatable({}, { __mode = "k" });
		}
		NAStuff.charMaterialState = st
	end
	if type(st.orig) ~= "table" then
		st.orig = setmetatable({}, { __mode = "k" })
	end
	return st
end

originalIO.resolveCharMaterial=__NA_SPLIT_LAZY("part-014.lua", 75701, 76397, 0, "NA-split/common/part-014.lua:2274")

originalIO.applyCharMaterialPart=function(p, mat)
	if typeof(p) ~= "Instance" or not p:IsA("BasePart") or not mat then
		return false
	end
	const st = originalIO.charMaterialState()
	if st.orig[p] == nil then
		local ok, old = pcall(function()
			return p.Material
		end)
		if ok then
			st.orig[p] = old
		end
	end
	const ok = pcall(function()
		p.Material = mat
	end)
	return ok
end

originalIO.applyCharMaterial=function(ch, mat)
	if typeof(ch) ~= "Instance" or not mat then
		return 0
	end
	local c = 0
	for _, p in NAmanage.QueryDescendants(ch, "BasePart") do
		if originalIO.applyCharMaterialPart(p, mat) then
			c += 1
		end
	end
	return c
end

originalIO.bindCharMaterial=function(ch)
	const st = originalIO.charMaterialState()
	NAlib.disconnect("char_material_add")
	st.ch = ch
	if typeof(ch) ~= "Instance" then
		return 0
	end
	const c = originalIO.applyCharMaterial(ch, st.mat)
	NAlib.connect("char_material_add", ch.DescendantAdded:Connect(function(v)
		if st.enabled and st.mat then
			Defer(function()
				originalIO.applyCharMaterialPart(v, st.mat)
			end)
		end
	end))
	return c
end

originalIO.startCharMaterial=__NA_SPLIT_LAZY("part-014.lua", 77581, 78254, 0, "NA-split/common/part-014.lua:2355")

originalIO.stopCharMaterial=__NA_SPLIT_LAZY("part-014.lua", 78287, 78852, 0, "NA-split/common/part-014.lua:2379")

cmd.add({"material","mat","charmaterial","cmat","bodymaterial","bmat"}, {"material <material> (mat, charmaterial, cmat, bodymaterial, bmat)", "Sets every BasePart in your character to a selected material"}, __NA_SPLIT_LAZY("part-014.lua", 79064, 79611, 0, "NA-split/common/part-014.lua:2403"))

cmd.add({"unmaterial","unmat","uncharmaterial","uncmat","unbodymaterial","unbmat","resetmaterial","restorematerial"}, {"unmaterial (unmat, uncharmaterial, uncmat, unbodymaterial, unbmat)", "Restores character materials changed by material"}, function()
	const st = originalIO.charMaterialState()
	if not st.enabled and (type(st.orig) ~= "table" or not next(st.orig)) then
		DebugNotif("No character material override running", 2)
		return
	end
	originalIO.stopCharMaterial()
end)

cmd.add({"animationspeed", "animspeed", "aspeed"}, {"animationspeed <speed> (animspeed,aspeed)", "Adjusts the speed of currently playing animations"}, function(speed)
	const targetSpeed = tonumber(speed) or 1

	NAlib.disconnect("animation_speed")

	NAlib.connect("animation_speed", Services.RunService.PreSimulation:Connect(function()
		const character = getChar()
		const humanoid = getHum()
		if humanoid then
			for _, track in humanoid:GetPlayingAnimationTracks() do
				if track and track:IsA("AnimationTrack") then
					track:AdjustSpeed(targetSpeed)
				end
			end
		end
	end))

	DebugNotif("Animation speed set to "..targetSpeed)
end, true)

cmd.add({"unanimationspeed", "unanimspeed", "unaspeed"}, {"unanimationspeed (unanimspeed,unaspeed)", "Stops the animation speed adjustment loop"}, function()
	if NAlib.isConnected("animation_speed") then
		NAlib.disconnect("animation_speed")
		DebugNotif("Animation speed disabled")
	else
		DebugNotif("No active animation speed to disable")
	end
end)

cmd.add({"placeid","pid"},{"placeid (pid)","Copies the PlaceId of the game you're in"},function()
	setclipboard(tostring(PlaceId))

	Wait();

	DebugNotif("Copied the game's PlaceId: "..PlaceId)
end)

cmd.add({"gameid","universeid","gid"},{"gameid (universeid,gid)","Copies the GameId/Universe Id of the game you're in"},function()
	setclipboard(tostring(GameId))

	Wait();

	DebugNotif("Copied the game's GameId: "..GameId)
end)

cmd.add({"firework"}, {"firework", "pop"}, __NA_SPLIT_LAZY("part-014.lua", 81628, 83121, 0, "NA-split/common/part-014.lua:2484"))

cmd.add({"placename","pname"},{"placename (pname)","Copies the game's place name to your clipboard"},function()
	placeNaem = placeName()
	setclipboard(placeNaem)

	Wait();

	DebugNotif("Copied the game's place name: "..placeNaem)
end)

cmd.add({"gameinfo","ginfo"},{"gameinfo (ginfo)","shows info about the game you're playing"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/GameInfo.lua")
end)

cmd.add({"userpreview","userp","upreview"},{"userpreview","show info about a user you name"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/UserInfo.luau")
end)

cmd.add({"copyname", "cname"}, {"copyname <player> (cname)", "Copies the username of the target"}, function(...)
	const usr = ...
	const tgt = getPlr(usr)

	for _, plr in next, tgt do
		setclipboard(tostring(plr.Name))
		Wait()
		DebugNotif("Copied the username of "..nameChecker(plr))
	end
end, true)

cmd.add({"copydisplay", "cdisplay"}, {"copydisplay <player> (cdisplay)", "Copies the display name of the target"}, function(...)
	const usr = ...
	const tgt = getPlr(usr)

	for _, plr in next, tgt do
		setclipboard(tostring(plr.DisplayName))
		Wait()
		DebugNotif("Copied the display name of "..nameChecker(plr))
	end
end, true)

cmd.add({"copyid", "id"}, {"copyid <player> (id)", "Copies the UserId of the target"}, function(...)
	const usr = ...
	const tgt = getPlr(usr)

	for _, plr in next, tgt do
		setclipboard(tostring(plr.UserId))
		Wait()
		DebugNotif("Copied the UserId of "..nameChecker(plr))
	end
end, true)

--[ PLAYER ]--
NAmanage.AntiTouchRestoreState = __NA_SPLIT_LAZY("part-014.lua", 84779, 86031, 0, "NA-split/common/part-014.lua:2594")

NAmanage.AntiTouchEnableRemoveParts = __NA_SPLIT_LAZY("part-014.lua", 86074, 87152, 0, "NA-split/common/part-014.lua:2644")

NAmanage.AntiTouchEnableCanTouch = __NA_SPLIT_LAZY("part-014.lua", 87192, 88606, 0, "NA-split/common/part-014.lua:2687")

NAmanage.AntiTouchEnableAdvanced = __NA_SPLIT_LAZY("part-014.lua", 88646, 90218, 0, "NA-split/common/part-014.lua:2740")

NAmanage.AntiTouchNormalizeMethod = __NA_SPLIT_LAZY("part-014.lua", 90259, 90887, 0, "NA-split/common/part-014.lua:2801")

NAmanage.AntiTouchEnable = __NA_SPLIT_LAZY("part-014.lua", 90919, 92166, 0, "NA-split/common/part-014.lua:2821")

cmd.add({"antitouch","antikillbrick","antikb"},{"antitouch [remove/cantouch/advanced/loop] (antikillbrick, antikb)","Disables touchable parts"},__NA_SPLIT_LAZY("part-014.lua", 92315, 93321, 0, "NA-split/common/part-014.lua:2855"))

cmd.add({"loopantitouch","loopantikillbrick","loopantikb"},{"loopantitouch (loopantikillbrick, loopantikb)","Enables AntiTouch live tracking without opening the method popup"},function()
	NAmanage.AntiTouchEnable("remove")
end)

cmd.add({"unantitouch","unantikillbrick","unantikb"},{"unantitouch (unantikillbrick, unantikb)","Re-enables touchable parts"},function()
	const stats = NAmanage.AntiTouchRestoreState()
	const restored = (stats.movedRestored or 0) + (stats.touchRestored or 0)
	const failed = (stats.movedFailed or 0) + (stats.touchFailed or 0)
	if restored > 0 or failed > 0 then
		DoNotif(("AntiTouch disabled. Restored %d part(s)%s."):format(restored, failed > 0 and (", failed: "..failed) or ""), 3, "AntiTouch")
	else
		DoNotif("AntiTouch is not active.", 2, "AntiTouch")
	end
end)

cmd.add({"height","hipheight","hh"},{"height <number> (hipheight,hh)","Changes your hipheight"},function(...)
	getHum().HipHeight=(...)
end,true)

cmd.add({"netbypass", "netb"}, {"netbypass (netb)", "Net bypass"}, function()
	Wait()
	DebugNotif("Netbypass enabled")
	const fenv = getfenv()
	const shp = fenv.sethiddenproperty or fenv.set_hidden_property or fenv.sethiddenprop or fenv.set_hidden_prop
	const ssr = fenv.setsimulationradius or fenv.setsimradius or fenv.set_simulation_radius
	net = shp and function(r) shp(lp, "SimulationRadius", r) end or ssr
end)

cmd.add({"day"},{"day","Makes it day"},function()
	Services.Lighting.ClockTime=14
end)

cmd.add({"night"},{"night","Makes it night"},function()
	Services.Lighting.ClockTime=0
end)

cmd.add({"time"}, {"time <number>", "Sets the time"}, function(...)
	const time = {...}
	if time then Services.Lighting.ClockTime = time[1] end
end, true)

cmd.add({"chat", "message"}, {"chat <text> (message)", "Chats for you, useful if you're muted"}, function(...)
	const chatMessage = Concat({...}, " ")
	const chatTarget = "All"
	NAlib.LocalPlayerChat(chatMessage, chatTarget)
end, true)

NA_CHAT_AFFIXES = {
	" :3",
	" >:3",
	" :333",
	" :3c",
	"!11!!",
	"!!!!",
	"!!!",
	"~~",
	"!!??!",
	"?!?!??",
	" >w<",
	" >.<",
	" owo",
	" OwO",
	" UwU",
	" nyaa~",
	" ^w^",
	" <3",
	" x3",
	" muah~",
	" :D",
	" hehe",
	" rawr",
	" mmm~",
	" ✧w✧",
	" hehehehe",
	" chu~",
	" ~nya",
	" kawaii~",
	" yay!!",
	" :DD",
	" *excited*",
	" wheee~~",
	" eheheheheheheh!",
	" heheheheh!!",
	" uheheheheheh!!",
	" uehh",
}

NAmanage.ChatCuteState = function()
	local st = NAStuff.ChatCute
	if type(st) ~= "table" then
		st = {}
		NAStuff.ChatCute = st
	end
	if type(st.opts) ~= "table" then
		st.opts = {}
	end
	if st.opts.split == nil then
		st.opts.split = true
	end
	if st.opts.suffix == nil then
		st.opts.suffix = true
	end
	if type(st.hold) ~= "table" then
		st.hold = {}
	end
	return st
end

NAmanage.ChatCuteText = __NA_SPLIT_LAZY("part-014.lua", 96191, 97153, 0, "NA-split/common/part-014.lua:3006")

NAmanage.ChatCutePath = function(root, ...)
	local cur = root
	for i = 1, select("#", ...) do
		if not cur then
			return nil
		end
		cur = cur:FindFirstChild(select(i, ...))
	end
	return cur
end

NAmanage.ChatCuteChannels = function()
	local tcs = Services.TextChatService
	if not tcs and SafeGetService then
		tcs = SafeGetService("TextChatService")
	end
	const chs = tcs and tcs:FindFirstChild("TextChannels")
	if chs then
		return chs
	end
	return nil
end

NAmanage.ChatCuteDefaultChannel = function()
	const chs = NAmanage.ChatCuteChannels()
	if not chs then
		return nil
	end
	return chs:FindFirstChild("RBXGeneral") or chs:FindFirstChild("General") or chs:FindFirstChild("RBXSystem") or chs:FindFirstChildWhichIsA("TextChannel")
end

NAmanage.ChatCuteWhisper = function(recipient)
	if not recipient or recipient == "All" then
		return nil
	end
	const chs = NAmanage.ChatCuteChannels()
	if not chs then
		return nil
	end
	for _, ch in chs:GetChildren() do
		if ch:IsA("TextChannel") and ch.Name:match("^RBXWhisper:") and ch:FindFirstChild(recipient) then
			return ch
		end
	end
	return nil
end

NAmanage.ChatCuteRecipient = function(chip)
	if chip and chip:IsA("TextButton") then
		const txt = tostring(chip.Text or "")
		const who = txt:match("^%[To%s+(.+)%]$")
		if who and who ~= "" then
			const low = who:lower()
			for _, plr in Services.Players:GetPlayers() do
				if tostring(plr.DisplayName or ""):lower() == low or tostring(plr.Name or ""):lower() == low then
					return plr.Name
				end
			end
			return who
		end
	end
	return "All"
end

NAmanage.ChatCuteSend = __NA_SPLIT_LAZY("part-014.lua", 98803, 99357, 0, "NA-split/common/part-014.lua:3107")

NAmanage.ChatCuteInput = __NA_SPLIT_LAZY("part-014.lua", 99387, 100236, 0, "NA-split/common/part-014.lua:3129")

NAmanage.ChatCuteRestore = __NA_SPLIT_LAZY("part-014.lua", 100268, 100830, 0, "NA-split/common/part-014.lua:3156")

NAmanage.ChatCuteSubmit = function(tb)
	const st = NAmanage.ChatCuteState()
	if not st.auto or not tb then
		return
	end
	local msg = tostring(tb.Text or "")
	if msg == "" then
		return
	end
	tb.Text = ""
	local _, _, chip = NAmanage.ChatCuteInput()
	const rec = NAmanage.ChatCuteRecipient(chip or st.chip)
	if msg:sub(1, 1) ~= "/" then
		msg = NAmanage.ChatCuteText(msg)
	end
	NAmanage.ChatCuteSend(msg, rec)
end

NAmanage.ChatCuteBind = __NA_SPLIT_LAZY("part-014.lua", 101292, 102122, 0, "NA-split/common/part-014.lua:3199")

NAmanage.ChatCuteAuto = __NA_SPLIT_LAZY("part-014.lua", 102151, 102981, 0, "NA-split/common/part-014.lua:3234")

cmd.add({"uwuify", "cutechat"}, {"uwuify <text> (cutechat)", "Stylizes and sends chat text"}, function(...)
	const msg = Concat({...}, " ")
	if msg == "" then
		DoNotif("Missing text", 2)
		return
	end
	NAmanage.ChatCuteSend(NAmanage.ChatCuteText(msg))
end, true)

cmd.add({"autouwuify", "autocutechat"}, {"autouwuify (autocutechat)", "Stylizes chat input before sending"}, function()
	const ok = NAmanage.ChatCuteAuto(true)
	if ok then
		const st = NAmanage.ChatCuteState()
		if not st.bound then
			DoNotif("Chat styling enabled, waiting for chat UI", 3)
		else
			DoNotif("Chat styling enabled", 2)
		end
	end
end)

cmd.add({"unautouwuify", "unautocutechat"}, {"unautouwuify (unautocutechat)", "Stops chat input styling"}, function()
	NAmanage.ChatCuteAuto(false)
	DoNotif("Chat styling disabled", 2)
end)

cmd.add({"uwustutter", "chatstutter"}, {"uwustutter (chatstutter)", "Enables stutter styling"}, function()
	NAmanage.ChatCuteState().opts.split = true
	DoNotif("Stutter styling enabled", 2)
end)

cmd.add({"unuwustutter", "unchatstutter"}, {"unuwustutter (unchatstutter)", "Disables stutter styling"}, function()
	NAmanage.ChatCuteState().opts.split = false
	DoNotif("Stutter styling disabled", 2)
end)

cmd.add({"uwuaffix", "chataffix"}, {"uwuaffix (chataffix)", "Enables suffix styling"}, function()
	NAmanage.ChatCuteState().opts.suffix = true
	DoNotif("Suffix styling enabled", 2)
end)

cmd.add({"unuwuaffix", "unchataffix"}, {"unuwuaffix (unchataffix)", "Disables suffix styling"}, function()
	NAmanage.ChatCuteState().opts.suffix = false
	DoNotif("Suffix styling disabled", 2)
end)

cmd.add({"privatemessage", "pm"}, {"privatemessage <player> <text> (pm)", "Sends a private message to a player"}, function(...)
	const args = {...}
	const Player = getPlr(args[1])

	for _, plr in next, Player do
		const chatMessage = Concat(args, " ", 2)
		const chatTarget = plr.Name
		const result = NAlib.LocalPlayerChat(chatMessage, chatTarget)
		if result == "Hooking" then
			Wait(.5)
			NAlib.LocalPlayerChat(chatMessage, chatTarget)
		end
	end
end,true)

cmd.add({"mimicchat", "mimic"}, {"mimicchat <player> (mimic)", "Mimics the chat of a player"}, function(name)
	NAlib.disconnect("mimicchat")

	const targets = getPlr(name)
	if #targets == 0 then
		DoNotif("Player not found",2)
		return
	end

	for _, plr in targets do
		DebugNotif("Now mimicking "..plr.Name.."'s chat", 2)

		NAlib.connect("mimicchat", plr.Chatted:Connect(function(msg)
			NAlib.LocalPlayerChat(msg, "All")
		end))
	end
end, true)

cmd.add({"stopmimicchat", "unmimicchat"}, {"stopmimicchat (unmimicchat)", "Stops mimicking a player"}, function()
	NAlib.disconnect("mimicchat")
	DebugNotif("Stopped mimicking", 2)
end, true)

cmd.add({"fixcam", "fix"}, {"fixcam", "Fix your camera"}, __NA_SPLIT_LAZY("part-014.lua", 105831, 106425, 0, "NA-split/common/part-014.lua:3355"))

flingManager.IsTargetActive = function(target)
	if typeof(target) ~= "Instance" then
		return false
	end
	if target:IsA("Player") then
		return target.Parent == __lt.gs("Players")
	end
	if target:IsA("Model") then
		return target.Parent ~= nil and target:IsDescendantOf(Services.Workspace)
	end
	return false
end

flingManager.GetTargetPrediction = __NA_SPLIT_LAZY("part-014.lua", 106793, 107404, 0, "NA-split/common/part-014.lua:3392")

cmd.add({"fling"}, {"fling <player|npc:filter>", "Fling the given player or NPC"}, __NA_SPLIT_LAZY("part-014.lua", 107492, 114942, 0, "NA-split/common/part-014.lua:3412"))

cmd.add({"verticalfling", "vfling", "updownfling", "udfling"}, {"verticalfling <player|npc:filter> (vfling, updownfling, udfling)", "Fling a player or NPC vertically by moving above and below them"}, __NA_SPLIT_LAZY("part-014.lua", 115148, 121828, 0, "NA-split/common/part-014.lua:3605"))

cmd.add({"horizontalfling", "hfling", "sidefling", "lrfling"}, {"horizontalfling <player|npc:filter> (hfling, sidefling, lrfling)", "Fling a player or NPC horizontally by moving left and right through them"}, __NA_SPLIT_LAZY("part-014.lua", 122043, 129064, 0, "NA-split/common/part-014.lua:3809"))

cmd.add({"commitoof", "suicide", "kys"}, {"commitoof (suicide, kys)", "Triggers a dramatic oof sequence for the player"}, __NA_SPLIT_LAZY("part-014.lua", 129192, 129792, 0, "NA-split/common/part-014.lua:4020"))

cmd.add({"volume","vol"},{"volume <0-10> (vol)","Changes your volume"},function(vol)
	local numberValue = tonumber(vol)
	if not numberValue then
		return DoNotif("please provide a number between 0-10",2)
	end
	numberValue = numberValue / 10
	const amount = math.clamp(numberValue, 0, 1)
	UserSettings():GetService("UserGameSettings").MasterVolume = amount
end,true)

cmd.add({"perfstats"},{"perfstats <on/off>","Shows or hides performance stats"},function(t)
	const s=UserSettings():GetService("UserGameSettings")
	const a=tostring(t or ""):lower()
	pcall(function() s.PerformanceStatsVisible=(a=="on" or a=="true" or a=="1") end)
end,true)

cmd.add({"preftransparency","prefalpha"},{"preftransparency <0-15>","Preferred UI transparency"},function(v)
	const s=UserSettings():GetService("UserGameSettings")
	const n=math.clamp(tonumber(v) or 0,0,15)
	pcall(function() s.PreferredTransparency=n end)
end,true)

cmd.add({"sensitivity","sens"},{"sensitivity <1-10> (sens)","Changes your sensitivity"},function(ss)
	Services.UserInputService.MouseDeltaSensitivity=ss
end,true)

cmd.add({"torandom","tr"},{"torandom (tr)","Teleports to a random player"},function()
	target=getPlr("random")
	for _, plr in next, target do
		SpawnCall(function() getRoot(getChar()).CFrame=getPlrHum(plr).RootPart.CFrame end)
	end
end)

cmd.add({"timestop", "tstop"}, {"timestop (tstop)", "freezes all players (ZA WARUDO)"}, __NA_SPLIT_LAZY("part-014.lua", 131230, 132201, 0, "NA-split/common/part-014.lua:4088"))

cmd.add({"untimestop", "untstop"}, {"untimestop (untstop)", "unfreeze all players"}, function()
	const target = getPlr("all")
	if #target == 0 then return end

	for _, plr in __lt.cm("Players", "GetPlayers") do
		NAlib.disconnect("timestop_char_"..plr.UserId)
	end
	NAlib.disconnect("timestop_playeradd")

	for _, plr in target do
		const char = NAmanage.PlayerArgChar(plr)
		if char then
			for _, v in char:QueryDescendants("BasePart") do
				v.Anchored = false
			end
		end
	end
end)

NAStuff._outfitCache=NAStuff._outfitCache or{};NAStuff._httpBackoff=NAStuff._httpBackoff or{};NAStuff._httpCooldown=NAStuff._httpCooldown or{}

NAmanage._avatarHttpJSON=__NA_SPLIT_LAZY("part-014.lua", 132885, 133650, 0, "NA-split/common/part-014.lua:4144")
NAmanage._resolveHumanoidUserId=__NA_SPLIT_LAZY("part-014.lua", 133685, 134353, 0, "NA-split/common/part-014.lua:4168")
NAmanage._mapAvatarAssetProp=function(assetType)
	const t=tostring(assetType or"")
	if t:find("Animation") then
		return t:gsub("Animation","").."Animation"
	end
	if t=="TShirt" or t=="TShirtGraphic" then
		return"GraphicTShirt"
	end
	if t=="Hat" then
		return"HatAccessory"
	end
	if t=="DynamicHead" then
		return"Head"
	end
	return t
end
NAmanage._buildHumanoidDescriptionFromAvatar=__NA_SPLIT_LAZY("part-014.lua", 134757, 139446, 0, "NA-split/common/part-014.lua:4200")
NAmanage._humanoidDescriptionHasAppearance=__NA_SPLIT_LAZY("part-014.lua", 139492, 140284, 0, "NA-split/common/part-014.lua:4324")

NAmanage._resolveHumanoidDescription=__NA_SPLIT_LAZY("part-014.lua", 140326, 141139, 0, "NA-split/common/part-014.lua:4368")

cmd.add({"team"},{"team <team name>","Changes your team (for the client)"},__NA_SPLIT_LAZY("part-014.lua", 141219, 142506, 0, "NA-split/common/part-014.lua:4388"),true)

cmd.add({"reselectchar","reselectcharacter","pickchar","charpicker"},{"reselectchar","Re-open the character picker"},function()
	if not (NA_GRAB_BODY and type(NA_GRAB_BODY.pickOverride) == "function") then
		DoNotif("Character picker is unavailable.", 3)
		return
	end
	SpawnCall(function()
		NA_GRAB_BODY.pickOverride()
	end)
end)

NAmanage._resolveExplicitOutfitId=function(target)
	const text=tostring(target or ""):gsub("^%s+",""):gsub("%s+$","")
	if text=="" then return nil end
	const matched=text:match("^[Oo][Uu][Tt][Ff][Ii][Tt]%s*[:#%-]?%s*(%d+)$")
		or text:match("^[Oo][Ii][Dd]%s*[:#%-]?%s*(%d+)$")
		or text:match("^[Ii][Dd]%s*[:#%-]?%s*(%d+)$")
		or text:match("^#(%d+)$")
	return tonumber(matched)
end

NAmanage._outfitHttpJSON=__NA_SPLIT_LAZY("part-014.lua", 143279, 146315, 0, "NA-split/common/part-014.lua:4445")
NAmanage._fetchUserOutfits=__NA_SPLIT_LAZY("part-014.lua", 146345, 147594, 0, "NA-split/common/part-014.lua:4551")

NAmanage._openOutfitPagedWindow=__NA_SPLIT_LAZY("part-014.lua", 147631, 149447, 0, "NA-split/common/part-014.lua:4595")

cmd.add({"goto","to","tp","teleport"},{"goto <player|npc:filter|X,Y,Z>","Teleport to the given player, NPC, or X,Y,Z coordinates"},__NA_SPLIT_LAZY("part-014.lua", 149583, 150331, 0, "NA-split/common/part-014.lua:4647"),true,{argumentHint="Examples: me, nearest, npc:name, npcs, X,Y,Z"})

function stareFIXER(char, facePos)
	const root = getRoot(char)
	if not root then return end
	const pos = root.Position
	const flatTarget = Vector3.new(facePos.X, pos.Y, facePos.Z)
	if (flatTarget - pos).Magnitude < 0.1 then return end
	NAmanage.UG_setRootCFrame(root, CFrame.new(pos, flatTarget))
end

cmd.add({"lookat", "stare"}, {"lookat <player|npc:filter>", "Stare at a player or NPC"}, __NA_SPLIT_LAZY("part-014.lua", 150804, 151695, 0, "NA-split/common/part-014.lua:4685"), true, {argumentHint="Examples: me, nearest, npc:name, npcs"})

cmd.add({"unlookat", "unstare"}, {"unlookat", "Stops staring"}, function()
	NAlib.disconnect("stare_direct")
	if getHum() then
		getHum().AutoRotate = true
	end
end)

cmd.add({"starenear", "stareclosest"}, {"starenear (stareclosest)", "Stare at the closest player"}, __NA_SPLIT_LAZY("part-014.lua", 152037, 152688, 0, "NA-split/common/part-014.lua:4721"))

cmd.add({"unstarenear", "unstareclosest"}, {"unstarenear (unstareclosest)", "Stop staring at closest player"}, function()
	NAlib.disconnect("stare_nearest")
	if getHum() then
		getHum().AutoRotate = true
	end
end)

specUI = nil
connStep, connAdd, connRemove = nil, nil, nil

spectateTarget, spectateSubject = nil, nil
spectateDescCharacter = nil
spectateConns = {
	char = nil,
	leave = nil,
	loop = nil,
	cam = nil,
	camW = nil,
	desc = nil
}

originalIO.disconnectSpectateConns=function()
	for k, c in spectateConns do
		if c then
			c:Disconnect()
			spectateConns[k] = nil
		end
	end
	NAlib.disconnect("spectate_char")
	NAlib.disconnect("spectate_loop")
	NAlib.disconnect("spectate_leave")
	NAlib.disconnect("spectate_cam")
	NAlib.disconnect("spectate_camW")
	NAlib.disconnect("spectate_desc")
	spectateDescCharacter = nil
end

originalIO.getSpectateSubject = function(character)
	if not (character and character.Parent) then
		return nil
	end

	const hum = getPlrHum(character)
	if hum and hum.Parent == character then
		return hum
	end

	const root = getRoot(character)
	if root and root:IsDescendantOf(character) then
		return root
	end

	const head = getHead(character)
	if head and head:IsDescendantOf(character) then
		return head
	end

	return character:FindFirstChildWhichIsA("BasePart", true)
end

originalIO.ensureCam=function()
	if not spectateTarget or not spectateSubject then return end
	if not Services.Workspace then return end
	const cam = Services.Workspace.CurrentCamera
	if not cam then return end
	if NAlib.isProperty(cam, "CameraSubject") == nil then return end
	if cam.CameraSubject ~= spectateSubject then
		NAlib.setProperty(cam, "CameraSubject", spectateSubject)
	end
end

originalIO.hookCameraGuard=__NA_SPLIT_LAZY("part-014.lua", 154494, 155383, 0, "NA-split/common/part-014.lua:4818")

cleanup = __NA_SPLIT_LAZY("part-014.lua", 155388, 156018, 155404, "NA-split/common/part-014.lua:4844")

spectatePlayer = __NA_SPLIT_LAZY("part-014.lua", 156023, 158850, 156046, "NA-split/common/part-014.lua:4868")

cmd.add({"watch", "view", "spectate"}, {"watch <Player> (view, spectate)", "Spectate player"}, function(...)
	cleanup()
	const targetPlayer = getPlr((...))
	for _, plr in next, targetPlayer do
		if not plr then return end
		spectatePlayer(plr)
	end
end, true)

cmd.add({"unwatch", "unview"}, {"unwatch (unview)", "Stop spectating"}, function()
	cleanup()
end)

cmd.add({"watch2","view2","spectate2"},{"watch2",""},__NA_SPLIT_LAZY("part-014.lua", 159282, 175344, 0, "NA-split/common/part-014.lua:4975"), true)

cmd.add({"unwatch2","unview2"},{"unwatch2",""},function()
	NAlib.disconnect("spectate2_step")
	NAlib.disconnect("spectate2_add")
	NAlib.disconnect("spectate2_remove")
	cleanup()
	DebugNotif("Spectate stopped", 1.2)
end, true)

cmd.add({"stealaudio","getaudio","steal","logaudio"},{"stealaudio <player|npc:filter>","Save sounds playing from a player or NPC to a file -Cyrus"},function(p)
	Wait(.1)
	const players=getPlr(p)
	if not next(players) then DoNotif("Player not found") return end
	const ids={}
	for _,plr in players do
		const char=plr and NAmanage.PlayerArgChar(plr)
		if char then
			for _,snd in NAmanage.QueryDescendants(char, "Sound") do
				if snd.Playing then
					ids[#ids+1]=snd.SoundId
				end
			end
		end
	end
	if #ids>0 then
		setclipboard(Concat(ids,"\n"))
		DebugNotif("Audio links copied.")
	else
		DebugNotif("No audio found.")
	end
end,true)

cmd.add({"follow", "stalk", "walk"}, {"follow <player|npc:filter>", "Follow a player or NPC wherever they go"}, __NA_SPLIT_LAZY("part-014.lua", 176368, 176998, 0, "NA-split/common/part-014.lua:5447"), true)

cmd.add({"unfollow", "unstalk", "unwalk", "unpathfind"}, {"unfollow", "Stop all attempts to follow a player"}, function()
	NAlib.disconnect("follow")
end)

PROXIMITY_RADIUS = 15
lastDistances = {}
ISfollowing = false
followTarget = nil
followConnection = nil
flwCharAdd = nil
followDeathConnection = nil

NAmanage.FollowUnload = __NA_SPLIT_LAZY("part-014.lua", 177351, 178161, 0, "NA-split/common/part-014.lua:5485")

cmd.add({"autofollow", "autostalk", "proxfollow"}, {"autofollow (autostalk,proxfollow)", "Automatically follow any player who comes close"}, __NA_SPLIT_LAZY("part-014.lua", 178307, 181228, 0, "NA-split/common/part-014.lua:5516"))

cmd.add({"unautofollow", "stopautofollow", "unproxfollow"}, {"unautofollow (stopautofollow,unproxfollow)", "Stop automatically following nearby players"}, function()
	NAlib.disconnect("autofollow")
	if followConnection then followConnection:Disconnect() followConnection = nil end
	NAlib.disconnect("autofollow_target")
	if flwCharAdd then flwCharAdd:Disconnect() flwCharAdd = nil end
	if followDeathConnection then followDeathConnection:Disconnect() followDeathConnection = nil end
	lastDistances = {}
	ISfollowing = false
	followTarget = nil
end)

cmd.add({"pathfind"},{"pathfind <player|npc:filter>","Follow a player or NPC using the pathfinder API"},__NA_SPLIT_LAZY("part-014.lua", 181899, 183134, 0, "NA-split/common/part-014.lua:5608"),true)

freezeBTNTOGGLE = nil
isFrozennn = false

cmd.add({"freeze","thaw","anchor","fr"},{"freeze (thaw,anchor,fr)","Freezes your character"}, __NA_SPLIT_LAZY("part-014.lua", 183284, 184880, 0, "NA-split/common/part-014.lua:5645"))

cmd.add({"unfreeze","unthaw","unanchor","unfr"},{"unfreeze (unthaw,unanchor,unfr)","Unfreezes your character"}, function()
	const char = getChar()
	if not char then return end

	for _, part in char:GetChildren() do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end

	isFrozennn = false

	if freezeBTNTOGGLE then
		freezeBTNTOGGLE:Destroy()
		freezeBTNTOGGLE = nil
	end
end)

cmd.add({"blackhole","bhole","bholepull"},{"blackhole","Makes unanchored parts teleport to the black hole"},__NA_SPLIT_LAZY("part-014.lua", 185404, 190064, 0, "NA-split/common/part-014.lua:5724"),true)

cmd.add({"disableanimations","disableanims"},{"disableanimations (disableanims)","Freezes your animations"},function()
	getChar().Animate.Disabled=true
end)

cmd.add({"undisableanimations","undisableanims"},{"undisableanimations (undisableanims)","Unfreezes your animations"},function()
	getChar().Animate.Disabled=false
end)

cmd.add({"hatresize"},{"hatresize","Makes your hats very big r15 only"},function()
	Wait();

	DebugNotif("Hat resize loaded, rthro needed")

	NAmanage.RunURL('https://raw.githubusercontent.com/DigitalityScripts/roblox-scripts/refs/heads/main/Patched/hat%20resize')
end)

cmd.add({"exit"},{"exit","Close down pedoblox"},function()
	game:Shutdown()
end)

NAmanage.NormalizeFireKeyName = function(name)
	return Lower(tostring(name or "")):gsub("[%s_%-%+]+", "")
end

NAmanage.ResolveFireKeyCode = function(input)
	if not input or input == "" then
		return nil
	end

	const cleaned = NAmanage.NormalizeFireKeyName(input)
	for _, keyCode in Enum.KeyCode:GetEnumItems() do
		const keyName = NAmanage.NormalizeFireKeyName(keyCode.Name)
		if keyName == cleaned or Match(keyName, cleaned) or Match(cleaned, keyName) then
			return keyCode
		end
	end

	return nil
end

NAmanage.IsFireKeyBlockedByTextBox = __NA_SPLIT_LAZY("part-014.lua", 191338, 192985, 0, "NA-split/common/part-014.lua:5890")

NAmanage.WaitForFireKeyTextBoxClear = function()
	while NAmanage.IsFireKeyBlockedByTextBox() do
		Services.RunService.RenderStepped:Wait()
	end
end

NAmanage.SendFireKey = function(keyCode)
	if typeof(keyCode) ~= "EnumItem" then
		return false
	end

	NAmanage.WaitForFireKeyTextBoxClear()
	__lt.cm("VirtualInputManager", "SendKeyEvent", true, keyCode, false, game)
	__lt.cm("VirtualInputManager", "SendKeyEvent", false, keyCode, false, game)
	return true
end

NAmanage.FireKeyButtons = function()
	const buttons = {}
	for _, keyCode in Enum.KeyCode:GetEnumItems() do
		Insert(buttons, {
			Text = keyCode.Name,
			Callback = function()
				NAmanage.SendFireKey(keyCode)
			end
		})
	end
	return buttons
end

cmd.add({"firekey","fkey"},{"firekey [key] (fkey)","makes you fire a keybind using VirtualInputManager"},function(...)
	const args = {...}
	const target = args[1]
	const buttons = NAmanage.FireKeyButtons()

	if target and target ~= "" then
		const keyCode = NAmanage.ResolveFireKeyCode(target)
		if keyCode then
			NAmanage.SendFireKey(keyCode)
		else
			DebugNotif("No matching keycode for: "..tostring(target), 3)
		end
	else
		Window({
			Title = "Fire Key",
			Buttons = buttons
		})
	end
end)

LOOPPROTECT = nil
LOOPFLING_ID = LOOPFLING_ID or 0

cmd.add({"loopfling"}, {"loopfling <player|npc:filter>", "Continuously flings a player or NPC"}, __NA_SPLIT_LAZY("part-014.lua", 194399, 196883, 0, "NA-split/common/part-014.lua:6014"), true)
cmd.add({"unloopfling"}, {"unloopfling", "Stops loop flinging a player"}, function()
	Loopvoid = false
	LOOPFLING_ID += 1
	repeat
		Wait()
		if LOOPPROTECT then
			pcall(function()
				LOOPPROTECT:Destroy()
			end)
			LOOPPROTECT = nil
		end
	until LOOPPROTECT == nil
end)

NAStuff.DirectionalFlingLoops = NAStuff.DirectionalFlingLoops or {
	vertical = { enabled = false; id = 0; };
	horizontal = { enabled = false; id = 0; };
}

NAmanage.StopDirectionalFlingLoop = function(kind)
	const loops = NAStuff.DirectionalFlingLoops
	const state = loops and loops[kind]
	if not state then
		return
	end
	state.enabled = false
	state.id = (tonumber(state.id) or 0) + 1
end

NAmanage.StopDirectionalFlingLoops = function(exceptKind)
	for _, kind in {"vertical", "horizontal"} do
		if kind ~= exceptKind then
			NAmanage.StopDirectionalFlingLoop(kind)
		end
	end
end

NAmanage.RunDirectionalFlingLoop = __NA_SPLIT_LAZY("part-014.lua", 197823, 199590, 0, "NA-split/common/part-014.lua:6139")

cmd.add({"loopverticalfling", "loopvfling", "loopupdownfling", "loopudfling"}, {"loopverticalfling <player|npc:filter> (loopvfling, loopupdownfling, loopudfling)", "Continuously vertical-flings a player or NPC"}, function(...)
	NAmanage.RunDirectionalFlingLoop("vertical", Concat({ ... }, " "), "verticalfling")
end, true)

cmd.add({"unloopverticalfling", "unloopvfling", "unloopupdownfling", "unloopudfling"}, {"unloopverticalfling (unloopvfling, unloopupdownfling, unloopudfling)", "Stops loop vertical fling"}, function()
	NAmanage.StopDirectionalFlingLoop("vertical")
end)

cmd.add({"loophorizontalfling", "loophfling", "loopsidefling", "looplrfling"}, {"loophorizontalfling <player|npc:filter> (loophfling, loopsidefling, looplrfling)", "Continuously horizontal-flings a player or NPC"}, function(...)
	NAmanage.RunDirectionalFlingLoop("horizontal", Concat({ ... }, " "), "horizontalfling")
end, true)

cmd.add({"unloophorizontalfling", "unloophfling", "unloopsidefling", "unlooplrfling"}, {"unloophorizontalfling (unloophfling, unloopsidefling, unlooplrfling)", "Stops loop horizontal fling"}, function()
	NAmanage.StopDirectionalFlingLoop("horizontal")
end)

cmd.add({"freegamepass", "freegp"},{"freegamepass (freegp)", "Pretends you own every gamepass and fires product purchase signals"},__NA_SPLIT_LAZY("part-014.lua", 200908, 203709, 0, "NA-split/common/part-014.lua:6225"))

NA_DEVPROD_GUI=nil
