NAmanage.RunUnloadCleanups = __NA_SPLIT_LAZY("part-006.lua", 30, 679, 0, "NA-split/common/part-006.lua:1")

NAmanage.UnloadDisconnectTree = __NA_SPLIT_LAZY("part-006.lua", 716, 3023, 0, "NA-split/common/part-006.lua:29")

NAmanage.UnloadCancelRuntimeTasks = __NA_SPLIT_LAZY("part-006.lua", 3064, 4174, 0, "NA-split/common/part-006.lua:94")

NAmanage.UnloadLegacySharedStates = __NA_SPLIT_LAZY("part-006.lua", 4215, 6966, 0, "NA-split/common/part-006.lua:133")

NAmanage.RemovePlexityGradients = __NA_SPLIT_LAZY("part-006.lua", 7005, 7825, 0, "NA-split/common/part-006.lua:232")

NAmanage.OwnsRuntimeCallback = function(callback)
	if type(callback) ~= "function" or type(_na_boot.hostGetfenv) ~= "function" then return false end
	const ok, env = pcall(_na_boot.hostGetfenv, callback)
	if not ok or type(env) ~= "table" then return false end
	if env == _na_boot.runtimeEnv then return true end
	const boot = rawget(env, "_na_boot")
	return type(boot) == "table" and boot.privateRoot == _na_boot.privateRoot
end

NAmanage.UnloadLegacySignalConnections = __NA_SPLIT_LAZY("part-006.lua", 8311, 13055, 0, "NA-split/common/part-006.lua:278")

NAmanage.UnloadLegacyEditorConnections = __NA_SPLIT_LAZY("part-006.lua", 13101, 21168, 0, "NA-split/common/part-006.lua:429")

NAmanage.UnloadRuntimeFlags = __NA_SPLIT_LAZY("part-006.lua", 21203, 22097, 0, "NA-split/common/part-006.lua:678")

NAmanage.Unload = __NA_SPLIT_LAZY("part-006.lua", 22120, 37823, 0, "NA-split/common/part-006.lua:707")

cmd.add({"unload", "unloadna", "exitna"}, {"unload", "Unload Nameless Admin and clean up its active runtime"}, function()
	if NAStuff._unloadBusy then
		return
	end
	if type(DoNotif) == "function" then
		DoNotif("Unloading Nameless Admin...", 2)
	end
	const unloadDefer = NAmanage._rawTaskDefer or task.defer
	unloadDefer(function()
		NAmanage.Unload()
	end)
end)

cmd.run = __NA_SPLIT_LAZY("part-006.lua", 38216, 43433, 0, "NA-split/common/part-006.lua:1242")

NAmanage.MCPNormalizeArgs = NAmanage.MCPNormalizeArgs or __NA_SPLIT_LAZY("part-006.lua", 43495, 44893, 0, "NA-split/common/part-006.lua:1403")

NAmanage.MCPTrim = NAmanage.MCPTrim or function(text)
	text = tostring(text or "")
	text = text:gsub("^%s+", "")
	text = text:gsub("%s+$", "")
	return text
end

NAmanage.MCPSplitSequence = NAmanage.MCPSplitSequence or function(text)
	const steps = {}
	for part in tostring(text or ""):gmatch("[^;\n]+") do
		const step = NAmanage.MCPTrim(part)
		if step ~= "" then
			steps[#steps + 1] = step
		end
	end
	return steps
end

NAmanage.MCPCommandList = __NA_SPLIT_LAZY("part-006.lua", 45365, 46804, 0, "NA-split/common/part-006.lua:1490")

NAmanage.MCPFormatCommand = NAmanage.MCPFormatCommand or function(argv)
	if type(argv) ~= "table" then
		return tostring(argv or "")
	end
	const parts = {}
	for i = 1, #argv do
		local value = tostring(argv[i] or "")
		if value:find("%s") then
			value = '"'..value:gsub('"', '\\"')..'"'
		end
		parts[#parts + 1] = value
	end
	return Concat(parts, " ")
end

NAmanage.MCPCleanText = function(value, maxLength)
	local text = tostring(value or "")
	text = text:gsub("^%s+", ""):gsub("%s+$", "")
	maxLength = math.clamp(math.floor(tonumber(maxLength) or 96), 1, 512)
	if #text > maxLength then
		text = text:sub(1, maxLength)
	end
	return text
end

NAmanage.MCPAgentInstructions = "Before using any operational Nameless Admin MCP helper, call identify/handshake and provide your AI provider when known, exact model name, MCP/AI tool, and client application. Never invent an exact model name; report unknown only when the host genuinely does not expose it. In the next user-facing response after identification, explicitly state the model and AI/MCP tool/client connected to Nameless Admin MCP Bridge. After every run, runSequence, or settings mutation, explicitly tell the user which NA MCP helper/command executed and summarize the result."

NAmanage.MCPNormalizeIdentity = __NA_SPLIT_LAZY("part-006.lua", 48108, 49174, 0, "NA-split/common/part-006.lua:1566")

NAmanage.MCPIdentitySnapshot = __NA_SPLIT_LAZY("part-006.lua", 49210, 49885, 0, "NA-split/common/part-006.lua:1592")

NAmanage.MCPIdentityLabel = function(identity)
	identity = type(identity) == "table" and identity or NAmanage.MCPIdentitySnapshot()
	if not identity then
		return ""
	end
	const tool = NAmanage.MCPCleanText(identity.tool ~= "" and identity.tool or identity.client, 96)
	const model = NAmanage.MCPCleanText(identity.model, 96)
	if tool ~= "" and model ~= "" then
		return tool.." | "..model
	elseif model ~= "" then
		return model
	end
	return tool
end

NAmanage.MCPIdentityDisclosure = function(operation, detail, identity)
	identity = type(identity) == "table" and identity or NAmanage.MCPIdentitySnapshot()
	if not identity then
		return nil
	end
	const provider = identity.provider ~= "" and (" by "..identity.provider) or ""
	local action = tostring(operation or "activity")
	if detail and tostring(detail) ~= "" then
		action ..= " ["..tostring(detail).."]"
	end
	return "Nameless Admin MCP Bridge "..action.." used "..identity.tool.." with "..identity.model..provider.."."
end

NAmanage.MCPNotifyActivity = __NA_SPLIT_LAZY("part-006.lua", 50931, 53259, 0, "NA-split/common/part-006.lua:1638")

NAmanage.MCPMeta = __NA_SPLIT_LAZY("part-006.lua", 53283, 53933, 0, "NA-split/common/part-006.lua:1698")

NAmanage.MCPAttachMeta = function(payload, operation, detail, identity)
	if type(payload) ~= "table" then
		payload = { ok = true, result = payload }
	end
	const meta = NAmanage.MCPMeta(operation, detail, identity)
	payload.mcp = meta
	if meta.userDisclosure and payload.mustTellUser == nil then
		payload.mustTellUser = meta.userDisclosure
	end
	return payload
end

NAmanage.MCPRequireIdentity = __NA_SPLIT_LAZY("part-006.lua", 54347, 55168, 0, "NA-split/common/part-006.lua:1726")

NAmanage.InstallMCPBridge = __NA_SPLIT_LAZY("part-006.lua", 55201, 73358, 0, "NA-split/common/part-006.lua:1749")

NAmanage.InstallMCPBridge()

NAmanage._safeLoadQ = {}
NAmanage._safeLoadBusy = false
NAmanage._safeLoadGap = 0.35

NAmanage._safeLoadStart = __NA_SPLIT_LAZY("part-006.lua", 73510, 75378, 0, "NA-split/common/part-006.lua:2206")

NAmanage.RunSource = function(src, chunkName, ...)
	if type(src) ~= "string" or src == "" then
		return false, "empty source"
	end
	const delayTime = ((tonumber(NAmanage._cmdRunDepth) or 0) > 0) and 0.85 or 0.35
	Insert(NAmanage._safeLoadQ, {
		src = src,
		chunkName = chunkName,
		args = {...},
		n = select("#", ...),
		delay = delayTime,
	})
	NAmanage._safeLoadStart()
	return true
end

NAmanage.RunSourceInEnv = function(src, chunkName, env, onReturn, ...)
	if type(src) ~= "string" or src == "" then
		return false, "empty source"
	end
	const delayTime = ((tonumber(NAmanage._cmdRunDepth) or 0) > 0) and 0.85 or 0.35
	Insert(NAmanage._safeLoadQ, {
		src = src,
		chunkName = chunkName,
		args = {...},
		n = select("#", ...),
		delay = delayTime,
		env = type(env) == "table" and env or nil,
		onReturn = type(onReturn) == "function" and onReturn or nil,
	})
	NAmanage._safeLoadStart()
	return true
end

NAmanage.RunURL = function(url, noCache, chunkName)
	if type(url) ~= "string" or url == "" then
		return false, "empty url"
	end
	if type(noCache) ~= "boolean" then
		chunkName = noCache
		noCache = nil
	end
	const delayTime = ((tonumber(NAmanage._cmdRunDepth) or 0) > 0) and 0.85 or 0.35
	Insert(NAmanage._safeLoadQ, {
		url = url,
		noCache = noCache,
		chunkName = chunkName,
		delay = delayTime,
	})
	NAmanage._safeLoadStart()
	return true
end

NAmanage.RawCompile = __NA_SPLIT_LAZY("part-006.lua", 76817, 77567, 0, "NA-split/common/part-006.lua:2332")

NAmanage.RunLoopSource = __NA_SPLIT_LAZY("part-006.lua", 77597, 78826, 0, "NA-split/common/part-006.lua:2354")

NAStuff.ScriptCatalogUrl = "https://ltseverydayyou.gitlab.io/scripts/catalog.json"
NAStuff.ScriptCatalogState = type(NAStuff.ScriptCatalogState) == "table" and NAStuff.ScriptCatalogState or {
	entries = nil;
	notified = {};
}
NAStuff.ScriptCatalogState.notified = type(NAStuff.ScriptCatalogState.notified) == "table" and NAStuff.ScriptCatalogState.notified or {}

NAmanage.ScriptCatalogHasId = function(ids, wanted)
	if type(ids) ~= "table" then
		return false
	end
	wanted = tostring(wanted or "")
	if wanted == "" then
		return false
	end
	for _, id in ids do
		if tostring(id) == wanted then
			return true
		end
	end
	return false
end

NAmanage.FetchScriptCatalog = __NA_SPLIT_LAZY("part-006.lua", 79524, 80802, 0, "NA-split/common/part-006.lua:2418")

NAmanage.GetSupportedGameScripts = __NA_SPLIT_LAZY("part-006.lua", 80842, 81566, 0, "NA-split/common/part-006.lua:2459")

NAmanage.ShowSupportedGameScripts = __NA_SPLIT_LAZY("part-006.lua", 81607, 82882, 0, "NA-split/common/part-006.lua:2486")

NAmanage.NotifySupportedGameScripts = __NA_SPLIT_LAZY("part-006.lua", 82925, 84331, 0, "NA-split/common/part-006.lua:2524")

NAmanage.ExecutorScriptsSanitizeName = function(name)
	name = tostring(name or "")
	name = name:gsub('[\\/:*?"<>|]', "")
	name = name:gsub("%s+", " ")
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		return ""
	end
	if not name:lower():match("%.lua$") and not name:lower():match("%.luau$") and not name:lower():match("%.txt$") then
		name ..= ".luau"
	end
	return name
end

NAmanage.ExecutorScriptsStripExt = function(name)
	return tostring(name or ""):gsub("%.luau$", ""):gsub("%.lua$", ""):gsub("%.txt$", "")
end

NAmanage.ExecutorScriptsBase = function()
	const base = "Nameless-Admin/NA-Exec"
	return base, base.."/Scripts", base.."/scripts.json"
end

NAmanage.ExecutorScriptsReadIndex = __NA_SPLIT_LAZY("part-006.lua", 85071, 85680, 0, "NA-split/common/part-006.lua:2595")

NAmanage.ExecutorScriptsList = __NA_SPLIT_LAZY("part-006.lua", 85716, 86612, 0, "NA-split/common/part-006.lua:2616")

NAmanage.ExecutorScriptsResolve = __NA_SPLIT_LAZY("part-006.lua", 86651, 87328, 0, "NA-split/common/part-006.lua:2655")

NAmanage.RunExecutorSavedScript = __NA_SPLIT_LAZY("part-006.lua", 87367, 88043, 0, "NA-split/common/part-006.lua:2678")

NAmanage.SanitizeLoopMethod = function(method)
	local value = type(method) == "string" and method or tostring(method or "")
	value = value:match("^%s*(.-)%s*$") or value
	const key = value:lower():gsub("[%s_%-]", "")
	if key == "postsimulation" then
		return "PostSimulation"
	elseif key == "presimulation" then
		return "PreSimulation"
	elseif key == "renderstepped" then
		return "RenderStepped"
	elseif key == "heartbeat" then
		return "Heartbeat"
	end
	return "PostSimulation"
end

NAmanage.GetLoopSignal = __NA_SPLIT_LAZY("part-006.lua", 88575, 89149, 0, "NA-split/common/part-006.lua:2714")

NAmanage.GetLoopDt = function(...)
	const n = select("#", ...)
	for i = n, 1, -1 do
		const v = select(i, ...)
		if type(v) == "number" then
			return v
		end
	end
	return 0
end

NAmanage._runLoopCommand = __NA_SPLIT_LAZY("part-006.lua", 89371, 90100, 0, "NA-split/common/part-006.lua:2742")

NAmanage.ConnectLoop = __NA_SPLIT_LAZY("part-006.lua", 90128, 91052, 0, "NA-split/common/part-006.lua:2764")

NAmanage.RebindLoops = function()
	if type(Loops) ~= "table" then
		return
	end
	for loopKey, loopData in Loops do
		if loopData and loopData.running then
			NAmanage.ConnectLoop(loopKey)
		end
	end
end

NAmanage.SetLoopMethod = function(method, opts)
	const picked = NAmanage.SanitizeLoopMethod(method)
	NAStuff.LoopMethod = picked
	if type(Loops) == "table" and (not opts or opts.updateRunning ~= false) then
		for _, loopData in Loops do
			if type(loopData) == "table" then
				loopData.method = picked
			end
		end
	end
	if not opts or opts.save ~= false then
		pcall(NAmanage.NASettingsSet, "loopMethod", picked)
	end
	if not opts or opts.rebind ~= false then
		NAmanage.RebindLoops()
	end
	return picked
end

NAmanage.GetAutoFireDefaultMethod = function(kind)
	if kind == "remote" then
		return NAmanage.SanitizeLoopMethod(NAStuff.AutoFireRemoteMethod or NAStuff.AutoInteractMethod or NAStuff.LoopMethod or "PostSimulation")
	end
	return NAmanage.SanitizeLoopMethod(NAStuff.AutoInteractMethod or NAStuff.LoopMethod or "PostSimulation")
end

NAmanage.SetAutoFireDefaultMethod = __NA_SPLIT_LAZY("part-006.lua", 92178, 93087, 0, "NA-split/common/part-006.lua:2834")

NAStuff.LoopMethodOptions = NAStuff.LoopMethodOptions or { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }
NAStuff.LoopMethod = NAmanage.SanitizeLoopMethod(NAStuff.LoopMethod or "PostSimulation")
NAStuff.AutoInteractMethod = NAmanage.GetAutoFireDefaultMethod("prompt")
NAStuff.AutoFireRemoteMethod = NAmanage.GetAutoFireDefaultMethod("remote")

NAmanage.FmtLoop = function(args)
	if not args or #args == 0 then
		return "(no args)"
	end
	return Concat(args, ", ")
end

NAmanage.LoopKey = function(name, args)
	const loopArgs = type(args) == "table" and args or {}
	return Lower(tostring(name or "")).." "..Concat(loopArgs, " ")
end

NAmanage.StartLoop = __NA_SPLIT_LAZY("part-006.lua", 93781, 95083, 0, "NA-split/common/part-006.lua:2876")

NAmanage.StopLoop = function(loopKey)
	const loopData = Loops[loopKey]
	if not loopData then
		return false, "Loop not found."
	end

	loopData.running = false
	if loopData.key then
		NAlib.disconnect(loopData.key)
	end
	Loops[loopKey] = nil

	return true, loopData
end

NAmanage.GetLoops = __NA_SPLIT_LAZY("part-006.lua", 95393, 95935, 0, "NA-split/common/part-006.lua:2941")

cmd.loop = __NA_SPLIT_LAZY("part-006.lua", 95951, 97311, 0, "NA-split/common/part-006.lua:2957")

cmd.stopLoop = __NA_SPLIT_LAZY("part-006.lua", 97331, 97975, 0, "NA-split/common/part-006.lua:2998")

--[[ LIBRARY FUNCTIONS ]]--
NAlib.wrap=function(f)
	return NAmanage.Wrap(function(call)
		if not NAmanage.IsActiveRun(call.token) then
			return
		end
		return call.func()
	end)({
		token = NAmanage._runToken,
		func = f,
	})
end

wrap=NAlib.wrap

function rngMsg()
	return msg[math.random(1,#msg)]
end

MouseButtonFix = __NA_SPLIT_LAZY("part-006.lua", 98303, 102757, 98326, "NA-split/common/part-006.lua:3047")

NAmanage.AttachMessageCopy = __NA_SPLIT_LAZY("part-006.lua", 102791, 105305, 0, "NA-split/common/part-006.lua:3238")


--[[ FUNCTION TO GET A PLAYER ]]--
NAmanage.NPCArgAll = NAmanage.NPCArgAll or function()
	const out = {}
	const seen = {}
	const function add(m)
		if typeof(m) ~= "Instance" or not m:IsA("Model") then
			return
		end
		if seen[m] then
			return
		end
		if CheckIfNPC(m) then
			seen[m] = true
			Insert(out, m)
		end
	end
	if Services.Workspace then
		for _, m in Services.Workspace:QueryDescendants("Model") do
			add(m)
		end
	end
	return out
end

NAmanage.NPCArgRoot = NAmanage.NPCArgRoot or function(speaker)
	local char = getPlrChar(speaker or LocalPlayer)
	if not char and typeof(speaker) == "Instance" and speaker:IsA("Model") then
		char = speaker
	end
	char = char or getPlrChar(LocalPlayer) or (LocalPlayer and LocalPlayer.Character)
	return char and getRoot(char) or nil
end

NAmanage.NPCArgTrim = NAmanage.NPCArgTrim or function(txt)
	txt = tostring(txt or "")
	return txt:match("^%s*(.-)%s*$") or ""
end

NAmanage.NPCArgSplit = NAmanage.NPCArgSplit or function(txt)
	const out = {}
	txt = NAmanage.NPCArgTrim(txt)
	if txt == "" then
		return out
	end
	for part in txt:gmatch("[^,|]+") do
		part = NAmanage.NPCArgTrim(part)
		if part ~= "" then
			Insert(out, Lower(part))
		end
	end
	if #out == 0 then
		Insert(out, Lower(txt))
	end
	return out
end

NAmanage.NPCArgName = NAmanage.NPCArgName or __NA_SPLIT_LAZY("part-006.lua", 106676, 107363, 0, "NA-split/common/part-006.lua:3410")

NAmanage.NPCArgOneByDistance = NAmanage.NPCArgOneByDistance or function(pool, speaker, far)
	const org = NAmanage.NPCArgRoot(speaker)
	if not org then
		return {}
	end
	local best = nil
	local bestDist = far and -math.huge or math.huge
	for _, m in pool do
		const r = getRoot(m)
		if r then
			const dist = (r.Position - org.Position).Magnitude
			if (far and dist > bestDist) or ((not far) and dist < bestDist) then
				bestDist = dist
				best = m
			end
		end
	end
	return best and { best } or {}
end

NAmanage.NPCArgWithinRadius = NAmanage.NPCArgWithinRadius or function(pool, speaker, radius)
	const out = {}
	const org = NAmanage.NPCArgRoot(speaker)
	radius = tonumber(radius)
	if not org or not radius then
		return out
	end
	for _, m in pool do
		const r = getRoot(m)
		if r and (r.Position - org.Position).Magnitude <= radius then
			Insert(out, m)
		end
	end
	return out
end

NAmanage.NPCArgFilter = NAmanage.NPCArgFilter or __NA_SPLIT_LAZY("part-006.lua", 108340, 109911, 0, "NA-split/common/part-006.lua:3477")

NAmanage.ParseNPCPlayerArg = NAmanage.ParseNPCPlayerArg or function(raw)
	raw = NAmanage.NPCArgTrim(raw)
	if raw == "npc" or raw == "npcs" then
		return ""
	end
	for _, head in { "npc", "npcs" } do
		const a = head..":"
		const b = head..":["
		const c = head.."["
		if Sub(raw, 1, #b) == b and Sub(raw, -1) == "]" then
			return Sub(raw, #b + 1, -2)
		end
		if Sub(raw, 1, #c) == c and Sub(raw, -1) == "]" then
			return Sub(raw, #c + 1, -2)
		end
		if Sub(raw, 1, #a) == a then
			return Sub(raw, #a + 1)
		end
	end
	return nil
end

NAmanage.ResolveNPCPlayerArg = NAmanage.ResolveNPCPlayerArg or function(speaker, raw)
	const pool = NAmanage.NPCArgAll()
	const toks = NAmanage.NPCArgSplit(raw)
	const out = {}
	const seen = {}
	const function add(list)
		for _, m in list do
			if typeof(m) == "Instance" and not seen[m] then
				seen[m] = true
				Insert(out, m)
			end
		end
	end
	if #toks == 0 then
		add(pool)
	else
		for _, tok in toks do
			add(NAmanage.NPCArgFilter(pool, speaker, tok))
		end
	end
	return out
end

NAmanage.PlayerArgChar = NAmanage.PlayerArgChar or function(target)
	if typeof(target) ~= "Instance" then
		return nil
	end
	if target:IsA("Player") then
		return target.Character or getPlrChar(target)
	end
	if target:IsA("Model") then
		return target
	end
	return getPlrChar(target)
end

NAmanage.PlayerArgRoot = NAmanage.PlayerArgRoot or function(target)
	const char = NAmanage.PlayerArgChar(target)
	return char and getRoot(char) or nil
end

NAmanage.PlayerArgHum = NAmanage.PlayerArgHum or function(target)
	const char = NAmanage.PlayerArgChar(target)
	return char and getPlrHum(char) or nil
end

NAmanage.PlayerArgPivot = NAmanage.PlayerArgPivot or function(target)
	const char = NAmanage.PlayerArgChar(target)
	if not (char and char.Parent) then
		return nil
	end
	local ok, cf = pcall(function()
		return char:GetPivot()
	end)
	if ok and typeof(cf) == "CFrame" then
		return cf
	end
	const root = getRoot(char)
	if root then
		return (NAmanage.UG_clientCFrame and NAmanage.UG_clientCFrame(root)) or root.CFrame
	end
	return nil
end

NAmanage.PlayerArgName = NAmanage.PlayerArgName or function(target)
	if typeof(target) == "Instance" then
		if target:IsA("Player") then
			return nameChecker(target)
		end
		return target.Name
	end
	return tostring(target)
end

NAmanage.PlayerArgIsNeutral = NAmanage.PlayerArgIsNeutral or function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return true
	end
	local ok, neutral = pcall(function()
		return player.Neutral
	end)
	return ok and neutral == true
end

NAmanage.PlayerArgSameTeam = __NA_SPLIT_LAZY("part-006.lua", 112614, 113427, 0, "NA-split/common/part-006.lua:3637")

NAmanage.PlayerArgNonTeam = function(target, speaker)
	const lp = speaker or Services.Players.LocalPlayer
	if not (typeof(target) == "Instance" and target:IsA("Player")) then
		return false
	end
	if target == lp then
		return false
	end
	return not NAmanage.PlayerArgSameTeam(target, lp)
end

PlayerArgs = {
	["all"] = function()
		return __lt.cm("Players", "GetPlayers")
	end,

	["others"] = function(speaker)
		const Targets = {}
		speaker = speaker or LocalPlayer

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			if Player ~= speaker then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["me"] = function(speaker)
		speaker = speaker or LocalPlayer
		return speaker and { speaker } or {}
	end,

	["random"] = function(speaker, _, currentList)
		const list = { Unpack(currentList or __lt.cm("Players", "GetPlayers")) }
		speaker = speaker or LocalPlayer
		if speaker then
			const i = Discover(list, speaker)
			if i then table.remove(list, i) end
		end
		if #list == 0 then
			return {}
		end
		return { list[math.random(1, #list)] }
	end,

	["npc"] = function()
		return NAmanage.NPCArgAll()
	end,

	["npcs"] = function()
		return NAmanage.NPCArgAll()
	end,

	["seated"] = function(_, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = NAmanage.PlayerArgHum(Player)
			if Hum and Hum.Sit then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["stood"] = function(_, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = NAmanage.PlayerArgHum(Player)
			if Hum and not Hum.Sit then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["nearest"] = function(speaker, _, currentList)
		speaker = speaker or LocalPlayer
		const origin = NAmanage.PlayerArgRoot(speaker)
		if not origin then return {} end
		local lowest = math.huge
		local Target = nil

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if Player ~= speaker then
				const root = NAmanage.PlayerArgRoot(Player)
				if root then
					const distance = (root.Position - origin.Position).Magnitude
					if distance < lowest then
						lowest = distance
						Target = Player
					end
				end
			end
		end)

		return Target and { Target } or {}
	end,

	["farthest"] = function(speaker, _, currentList)
		speaker = speaker or LocalPlayer
		const origin = NAmanage.PlayerArgRoot(speaker)
		if not origin then return {} end
		local highest = -math.huge
		local Target = nil

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if Player ~= speaker then
				const root = NAmanage.PlayerArgRoot(Player)
				if root then
					const distance = (root.Position - origin.Position).Magnitude
					if distance > highest then
						highest = distance
						Target = Player
					end
				end
			end
		end)

		return Target and { Target } or {}
	end,

	["dead"] = function(_, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = NAmanage.PlayerArgHum(Player)
			if not Hum or Hum.Health <= 0 then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["alive"] = function(_, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = NAmanage.PlayerArgHum(Player)
			if Hum and Hum.Health > 0 then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["friends"] = function(speaker, _, currentList)
		const Targets = {}
		speaker = speaker or LocalPlayer
		if not speaker then return Targets end

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			local ok, isFriend = pcall(Player.IsFriendsWith, Player, speaker.UserId)
			if Player ~= speaker and ok and isFriend then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["nonfriends"] = function(speaker, _, currentList)
		const Targets = {}
		speaker = speaker or LocalPlayer
		if not speaker then return Targets end

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			local ok, isFriend = pcall(Player.IsFriendsWith, Player, speaker.UserId)
			if Player ~= speaker and ok and not isFriend then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["team"] = function(speaker, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if NAmanage.PlayerArgSameTeam(Player, speaker) then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["nonteam"] = function(speaker, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if NAmanage.PlayerArgNonTeam(Player, speaker) then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["r15"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = getPlrHum(Player.Character)
			if Hum and Hum.RigType == Enum.HumanoidRigType.R15 then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["r6"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = getPlrHum(Player.Character)
			if Hum and Hum.RigType == Enum.HumanoidRigType.R6 then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["invisible"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Char = Player.Character
			if Char then
				local isInvisible = true
				for _, part in Char:GetChildren() do
					if part:IsA("BasePart") and part.Transparency < 1 then
						isInvisible = false
						break
					end
				end
				if isInvisible then
					Insert(Targets, Player)
				end
			end
		end)

		return Targets
	end,

	["bacon"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Char = Player.Character
			if Char then
				for _, v in Char:GetChildren() do
					if v:IsA("Accessory") and v.Name:lower():find("pal") or v.Name:lower():find("kate") then
						Insert(Targets, Player)
						break
					end
				end
			end
		end)

		return Targets
	end,

	["slenders"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = getPlrHum(Player.Character)
			if Hum and Hum.RigType == Enum.HumanoidRigType.R15 then
				const desc = Hum:GetAppliedDescription()
				if desc and tonumber(desc.BodyHeightScale) > 1.05 then
					Insert(Targets, Player)
				end
			end
		end)

		return Targets
	end,

	["short"] = function()
		const Targets = {}

		Foreach(__lt.cm("Players", "GetPlayers"), function(_, Player)
			const Hum = getPlrHum(Player.Character)
			if Hum and Hum.RigType == Enum.HumanoidRigType.R15 then
				const desc = Hum:GetAppliedDescription()
				if desc and tonumber(desc.BodyHeightScale) < 0.9 then
					Insert(Targets, Player)
				end
			end
		end)

		return Targets
	end,


	["#(%d+)"] = function(speaker, args, currentList)
		const returns = {}
		const randAmount = tonumber(args[1])
		const pool = { unpack(currentList or __lt.cm("Players", "GetPlayers")) }
		for i = 1, math.min(randAmount, #pool) do
			const idx = math.random(1, #pool)
			Insert(returns, pool[idx])
			table.remove(pool, idx)
		end
		return returns
	end,

	["%%(.+)"] = function(speaker, args)
		const returns = {}
		const teamPrefix = args[1]:lower()
		for _, plr in __lt.cm("Players", "GetPlayers") do
			if plr.Team
				and plr.Team.Name:lower():sub(1, #teamPrefix) == teamPrefix
			then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["allies"] = function(speaker, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if NAmanage.PlayerArgSameTeam(Player, speaker) then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["enemies"] = function(speaker, _, currentList)
		const Targets = {}

		Foreach(currentList or __lt.cm("Players", "GetPlayers"), function(_, Player)
			if NAmanage.PlayerArgNonTeam(Player, speaker) then
				Insert(Targets, Player)
			end
		end)

		return Targets
	end,

	["age(%d+)"] = function(speaker, args)
		const returns = {}
		const maxAge = tonumber(args[1])
		for _, plr in __lt.cm("Players", "GetPlayers") do
			if plr.AccountAge <= maxAge then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["group(%d+)"] = function(speaker, args)
		const returns = {}
		const groupID = tonumber(args[1])
		for _, plr in __lt.cm("Players", "GetPlayers") do
			if plr:IsInGroup(groupID) then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["rad(%d+)"] = function(speaker, args)
		const returns = {}
		const radius = tonumber(args[1])
		const origin = getRoot(speaker.Character)
		if not origin then return returns end
		for _, plr in __lt.cm("Players", "GetPlayers") do
			const root = getRoot(plr.Character)
			if root and (root.Position - origin.Position).Magnitude <= radius then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["userid:(%d+)"] = function(_, args, currentList)
		const returns = {}
		const userId = tonumber(args[1])
		for _, plr in currentList or __lt.cm("Players", "GetPlayers") do
			if plr.UserId == userId then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["username:(.+)"] = function(_, args, currentList)
		const returns = {}
		const search = Lower(tostring(args[1] or ""))
		for _, plr in currentList or __lt.cm("Players", "GetPlayers") do
			if Sub(Lower(plr.Name), 1, #search) == search then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["display:(.+)"] = function(_, args, currentList)
		const returns = {}
		const search = Lower(tostring(args[1] or ""))
		for _, plr in currentList or __lt.cm("Players", "GetPlayers") do
			if Sub(Lower(plr.DisplayName), 1, #search) == search then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["exactuser:(.+)"] = function(_, args, currentList)
		const returns = {}
		const search = Lower(tostring(args[1] or ""))
		for _, plr in currentList or __lt.cm("Players", "GetPlayers") do
			if Lower(plr.Name) == search then
				Insert(returns, plr)
			end
		end
		return returns
	end,

	["cursor"] = function(speaker)
		const returns = {}
		const v = NAmanage.getPlrCursor()
		if v then Insert(returns, v) end
		return returns
	end,
}

PlayerArgs["noteam"] = PlayerArgs["nonteam"]
PlayerArgs["noteams"] = PlayerArgs["nonteam"]
PlayerArgs["nonteams"] = PlayerArgs["nonteam"]
PlayerArgs["notteam"] = PlayerArgs["nonteam"]
PlayerArgs["enemy"] = PlayerArgs["enemies"]
PlayerArgs["ally"] = PlayerArgs["allies"]
PlayerArgs["everyone"] = PlayerArgs["all"]
PlayerArgs["other"] = PlayerArgs["others"]
PlayerArgs["self"] = PlayerArgs["me"]
PlayerArgs["closest"] = PlayerArgs["nearest"]
PlayerArgs["furthest"] = PlayerArgs["farthest"]
PlayerArgs["sat"] = PlayerArgs["seated"]
PlayerArgs["standing"] = PlayerArgs["stood"]
PlayerArgs["friend"] = PlayerArgs["friends"]
PlayerArgs["nonfriend"] = PlayerArgs["nonfriends"]
PlayerArgs["teammate"] = PlayerArgs["team"]
PlayerArgs["teammates"] = PlayerArgs["team"]
PlayerArgs["id:(%d+)"] = PlayerArgs["userid:(%d+)"]
PlayerArgs["name:(.+)"] = PlayerArgs["username:(.+)"]

originalIO.normalizePlayerQuery=function(query)
	if type(query) == "string" then
		return Lower(query:match("^%s*(.-)%s*$") or "")
	end
	if typeof(query) == "Instance" and query:IsA("Player") then
		return Lower(query.Name)
	end
	if type(query) == "table" and type(query.Name) == "string" then
		return Lower(query.Name)
	end
	return ""
end

NAmanage.PlayerArgIntersect = function(source, matches)
	const allowed = {}
	const out = {}
	for _, target in matches or {} do
		allowed[target] = true
	end
	for _, target in source or {} do
		if allowed[target] then
			Insert(out, target)
		end
	end
	return out
end

NAmanage.PlayerArgRemove = function(source, matches)
	const blocked = {}
	const out = {}
	for _, target in matches or {} do
		blocked[target] = true
	end
	for _, target in source or {} do
		if not blocked[target] then
			Insert(out, target)
		end
	end
	return out
end

NAmanage.PlayerArgResolveSimple = __NA_SPLIT_LAZY("part-006.lua", 126258, 127569, 0, "NA-split/common/part-006.lua:4171")

getPlr = __NA_SPLIT_LAZY("part-006.lua", 127574, 128991, 127589, "NA-split/common/part-006.lua:4222")

NAmanage.getPlr = getPlr
NAmanage.PlayerQueryFromArgs = function(...)
	const args = { ... }
	for i = 1, #args do
		args[i] = tostring(args[i] or "")
	end
	return Concat(args, " "):match("^%s*(.-)%s*$") or ""
end

NAmanage.NewPersistentPlayerRef = function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return nil
	end
	const userId = tonumber(player.UserId)
	return {
		UserId = userId,
		Name = player.Name,
		Selector = userId and userId > 0 and ("userid:"..userId) or ("exactuser:"..player.Name),
		Player = player,
	}
end

NAmanage.ResolvePersistentPlayer = function(ref)
	const RawPlayers = __lt.gs("Players")
	if type(ref) ~= "table" then
		return nil
	end
	local player = ref.Player
	if typeof(player) == "Instance" and player:IsA("Player") and player.Parent == RawPlayers then
		return player
	end
	const targets = getPlr(ref.Selector or (ref.Name and ("exactuser:"..ref.Name)) or "")
	player = targets[1]
	ref.Player = player
	return player
end

NAmanage.PersistentPlayerRefs = function(query, speaker)
	const refs = {}
	const seen = {}
	for _, player in getPlr(speaker or Services.Players.LocalPlayer, query) do
		if typeof(player) == "Instance" and player:IsA("Player") and not seen[player.UserId] then
			seen[player.UserId] = true
			Insert(refs, NAmanage.NewPersistentPlayerRef(player))
		end
	end
	return refs
end


NAmanage.JoinLeaveTitle = function(kind)
	if kind == "Join" then
		return ('<font color="%s">Join</font>/'..'<font color="%s">Leave</font>'):format(NAStuff.logClrs.GREEN, NAStuff.logClrs.WHITE)
	end
	return ('<font color="%s">Join</font>/'..'<font color="%s">Leave</font>'):format(NAStuff.logClrs.WHITE, NAStuff.logClrs.RED)
end

NAmanage.FormatJoinLeaveMessage = function(plr, action)
	return NAmanage.formatLogPlayerName(plr, {
		showUserId = NAmanage.jlCfg.JoinLeaveShowUserIds == true;
	}).." has "..tostring(action).." the game."
end

NAmanage.NotifyJoinLeave = function(plr, kind, action)
	const msg = NAmanage.FormatJoinLeaveMessage(plr, action)
	DoNotif(msg, 1, NAmanage.JoinLeaveTitle(kind))
	NAmanage.LogJoinLeave(msg)
end
NAmanage.SpecialMarkerColor = function(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	if type(value) == "table" then
		local r = tonumber(value.R or value.r)
		local g = tonumber(value.G or value.g)
		local b = tonumber(value.B or value.b)
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return fallback or Color3.new(1, 1, 1)
end

NAmanage.SpecialMarkerOutlineColor = function(color)
	color = NAmanage.SpecialMarkerColor(color, Color3.new(1, 1, 1))
	return color:Lerp(Color3.new(1, 1, 1), 0.72)
end

NAmanage.SpecialMarkerStrokeColor = function(color)
	color = NAmanage.SpecialMarkerColor(color, Color3.new(1, 1, 1))
	return Color3.new(color.R * 0.15, color.G * 0.15, color.B * 0.15)
end


NAmanage.StaffwatchGetMarkerColor = function()
	return NAmanage.SpecialMarkerColor(NAStuff.StaffwatchMarkerColor, Color3.fromRGB(35, 140, 255))
end


--[[ MORE VARIABLES ]]--
plr=Player
speaker=Player
char=plr.Character
deathCFrame = nil
JSONEncode,JSONDecode=Services.HttpService.JSONEncode,Services.HttpService.JSONDecode

NACaller(function()
	LocalPlayer.CharacterAdded:Connect(function(c)
		if not c then return end
		character=c
		Character=c
		char=c
	end)
end)

ESPenabled=false
chamsEnabled=false
ESPAutoTrackAll=false
ESPPlayersEnabled=false
NPCESPenabled=false
NAStuff.NPC_ESP_Chams = false
NAStuff.ESP_IgnoreTeam = NAStuff.ESP_IgnoreTeam == true
NAStuff.ESP_TargetTeam = tostring(NAStuff.ESP_TargetTeam or "")
NAStuff.ESP_PlayerTargetMode = tostring(NAStuff.ESP_PlayerTargetMode or "all")
if type(espCONS) ~= "table" then
	espCONS = {}
end
if getmetatable(espCONS) then
	setmetatable(espCONS, nil)
end
if type(NAStuff.ESP_PlayerLabelOverrides) ~= "table" then
	NAStuff.ESP_PlayerLabelOverrides = {}
end
if type(NAStuff.ESP_PlayerLabelOverrideText) ~= "table" then
	NAStuff.ESP_PlayerLabelOverrideText = {}
end

NAmanage.ESP_SetPlayerLabelOverride = function(player, enabled, text)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return
	end
	const uid = tonumber(player.UserId)
	if not uid or uid <= 0 then
		return
	end
	if enabled == true then
		NAStuff.ESP_PlayerLabelOverrides[uid] = true
		if type(text) == "string" and text ~= "" then
			NAStuff.ESP_PlayerLabelOverrideText[uid] = text
		end
	else
		NAStuff.ESP_PlayerLabelOverrides[uid] = nil
		NAStuff.ESP_PlayerLabelOverrideText[uid] = nil
	end
end

NAmanage.ESP_HasPlayerLabelOverride = function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return false
	end
	const uid = tonumber(player.UserId)
	if not uid or uid <= 0 then
		return false
	end
	return NAStuff.ESP_PlayerLabelOverrides[uid] == true
end

NAmanage.ESP_GetPlayerLabelOverrideText = function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return nil
	end
	const uid = tonumber(player.UserId)
	if not uid or uid <= 0 then
		return nil
	end
	const text = NAStuff.ESP_PlayerLabelOverrideText and NAStuff.ESP_PlayerLabelOverrideText[uid]
	if type(text) == "string" and text ~= "" then
		return text
	end
	return nil
end

NAmanage.ESP_HasAnyPlayerLabelOverride = function()
	if type(NAStuff.ESP_PlayerLabelOverrides) ~= "table" then
		return false
	end
	for _, enabled in NAStuff.ESP_PlayerLabelOverrides do
		if enabled == true then
			return true
		end
	end
	return false
end

NAmanage.ESP_ClearPlayerLabelOverrides = function()
	NAStuff.ESP_PlayerLabelOverrides = {}
	NAStuff.ESP_PlayerLabelOverrideText = {}
end

NAmanage.ESP_RecomputeEnabled=function()
	ESPenabled = ESPPlayersEnabled or NPCESPenabled
end

NAmanage.ESP_IsWithinDistance=function(dist, maxDistance)
	const max = tonumber(maxDistance)
	if not max or max <= 0 then
		return true
	end
	if dist == nil then
		return true
	end
	return dist <= max
end

NAmanage.ESP_WaitForPlayerCharacter = __NA_SPLIT_LAZY("part-006.lua", 135170, 135738, 0, "NA-split/common/part-006.lua:4489")


NAgui.getDrawingLibrary = function()
	const draw = Drawing
	if type(draw) == "table" and type(draw.new) == "function" then
		return draw
	end
	local ok, env = false, nil
	if type(getgenv) == "function" then
		ok, env = pcall(getgenv)
	end
	if ok and type(env) == "table" then
		const fromEnv = rawget(env, "Drawing")
		if type(fromEnv) == "table" and type(fromEnv.new) == "function" then
			return fromEnv
		end
	end
	return nil
end

NAmanage.DrawingObjectSupported = __NA_SPLIT_LAZY("part-006.lua", 136231, 137894, 0, "NA-split/common/part-006.lua:4531")

NAgui.hasDrawingAPI = function()
	return NAmanage.DrawingObjectSupported("Square")
end

NAgui.getESPRenderModeOptions = function(includeCharacterBox)
	const options = { "BoxHandleAdornment" }
	if includeCharacterBox ~= false then
		options[#options + 1] = "Character Box"
	end
	options[#options + 1] = "Highlight"
	if NAgui.hasDrawingAPI() then
		options[#options + 1] = "Drawing API"
	end
	return options
end

NAgui.getNPCESPRenderModeOptions = function()
	const options = { "Highlight" }
	if NAgui.hasDrawingAPI() then
		options[#options + 1] = "Drawing API"
	end
	return options
end

NAgui.getESPDrawingBoxStyleOptions = function()
	return { "Square", "Corners" }
end

NAgui.sanitizeESPDrawingBoxStyle = function(value)
	const normalized = Lower(tostring(value or "square"))
	if normalized == "corners" or normalized == "corner" then
		return "Corners"
	end
	return "Square"
end

NAgui.getESPDrawingTracerOriginOptions = function()
	return { "Bottom", "Center", "Top" }
end

NAgui.sanitizeESPDrawingTracerOrigin = function(value)
	const normalized = Lower(tostring(value or "bottom"))
	if normalized == "top" then
		return "Top"
	end
	if normalized == "center" or normalized == "middle" then
		return "Center"
	end
	return "Bottom"
end

NAgui.getESPDrawingTracerTargetOptions = function()
	return { "Bottom", "Center", "Top" }
end

NAgui.sanitizeESPDrawingTracerTarget = function(value)
	const normalized = Lower(tostring(value or "bottom"))
	if normalized == "top" then
		return "Top"
	end
	if normalized == "center" or normalized == "middle" then
		return "Center"
	end
	return "Bottom"
end

NAgui.getDrawingTextFontOptions = function()
	return { "UI", "System", "Plex", "Monospace" }
end

NAgui.sanitizeDrawingTextFont = function(value)
	const normalized = Lower(tostring(value or "ui"))
	if normalized == "system" or normalized == "1" then
		return "System"
	end
	if normalized == "plex" or normalized == "2" then
		return "Plex"
	end
	if normalized == "monospace" or normalized == "mono" or normalized == "3" then
		return "Monospace"
	end
	return "UI"
end

NAgui.getDrawingTextFontValue = function(value)
	const font = NAgui.sanitizeDrawingTextFont(value)
	if font == "System" then
		return 1
	end
	if font == "Plex" then
		return 2
	end
	if font == "Monospace" then
		return 3
	end
	return 0
end

NAgui.sanitizeDrawingAlpha = function(value)
	return math.clamp(1 - NAgui.sanitizeTransparency(value), 0, 1)
end

NAgui.sanitizeESPRenderMode = __NA_SPLIT_LAZY("part-006.lua", 140452, 141607, 0, "NA-split/common/part-006.lua:4696")

NAgui.sanitizeNPCESPRenderMode = function(mode)
	const desired = Lower(tostring(mode or ""))
	if desired == "drawing api" or desired == "drawingapi" or desired == "drawing" then
		if NAgui.hasDrawingAPI() then
			return "Drawing API"
		end
	end
	return "Highlight"
end

NAgui.getESPRenderMode = __NA_SPLIT_LAZY("part-006.lua", 141917, 142497, 0, "NA-split/common/part-006.lua:4731")

NAgui.espUsesHighlight=function(target)
	return NAgui.getESPRenderMode(target) == "Highlight"
end

NAgui.espUsesDrawing = function(target)
	return NAgui.getESPRenderMode(target) == "Drawing API"
end

NAgui.espUsesCharacterBox = function(target)
	return NAgui.getESPRenderMode(target) == "Character Box"
end

NAgui.sanitizeTransparency=function(value)
	local tr = tonumber(value) or 0.7
	if tr < 0 then
		tr = 0
	elseif tr > 1 then
		tr = 1
	end
	return tr
end

NAgui.sanitizeLabelSize=function(value)
	local sz = tonumber(value) or 12
	if sz < 8 then
		sz = 8
	elseif sz > 72 then
		sz = 72
	end
	sz = math.floor(sz + 0.5)
	return sz
end

NAgui.getInstanceWorldPosition=function(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst.Position
	elseif inst:IsA("Model") then
		const primary = inst.PrimaryPart
		if primary and primary.Parent then
			return primary.Position
		end
		local okBox, cf = pcall(inst.GetBoundingBox, inst)
		if okBox and cf then
			return cf.Position
		end
		local okPivot, pivot = pcall(inst.GetPivot, inst)
		if okPivot and pivot then
			return pivot.Position
		end
	end
	return nil
end

NAgui.getInstanceAdornee = function(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst
	end
	if inst:IsA("Model") then
		const primary = inst.PrimaryPart
		if primary and primary.Parent then
			return primary
		end
		const root = getRoot(inst)
		if root and root:IsA("BasePart") then
			return root
		end
		for _, desc in NAmanage.QueryDescendants(inst, "BasePart") do
			if desc and desc.Parent then
				return desc
			end
		end
	end
	return nil
end

NAgui.getInstanceWorldBounds = function(inst)
	if not (inst and inst.Parent) then
		return nil, nil
	end
	if inst:IsA("BasePart") then
		return inst.CFrame, inst.Size
	end
	if inst:IsA("Model") then
		local ok, cf, size = pcall(inst.GetBoundingBox, inst)
		if ok and cf and size then
			return cf, size
		end
	end
	return nil, nil
end

NAgui.getInstanceViewportBounds = __NA_SPLIT_LAZY("part-006.lua", 144593, 146151, 0, "NA-split/common/part-006.lua:4839")

NAgui.isWorldPositionInViewport = function(worldPos, camera)
	camera = camera or (Services.Workspace and Services.Workspace.CurrentCamera)
	if not camera or typeof(worldPos) ~= "Vector3" then
		return false
	end
	const point, visible = camera:WorldToViewportPoint(worldPos)
	if point.Z <= 0 then
		return false
	end
	const viewportSize = camera.ViewportSize
	return visible == true
		and point.X >= 0 and point.X <= viewportSize.X
		and point.Y >= 0 and point.Y <= viewportSize.Y
end

NAgui.isInstanceInViewport = function(inst, camera)
	local minX = NAgui.getInstanceViewportBounds(inst, camera)
	return minX ~= nil
end

NAgui.toDrawingTransparency = function(fillTransparency)
	return math.clamp(1 - NAgui.sanitizeTransparency(fillTransparency), 0, 1)
end

NAgui.getInstanceLabelWorldPosition = __NA_SPLIT_LAZY("part-006.lua", 146977, 147512, 0, "NA-split/common/part-006.lua:4915")

NAmanage.DrawingRemoveObject = function(obj)
	if not obj then return end
	pcall(function()
		obj.Visible = false
	end)
	pcall(function()
		obj:Remove()
	end)
	pcall(function()
		obj:Destroy()
	end)
end

NAmanage.DrawingTriangleSupported = function(refresh)
	return NAmanage.DrawingObjectSupported("Triangle", refresh)
end

NAmanage.DrawingLineSupported = function(refresh)
	return NAmanage.DrawingObjectSupported("Line", refresh)
end

NAmanage.DrawingTextSupported = function(refresh)
	return NAmanage.DrawingObjectSupported("Text", refresh)
end

NAmanage.DrawingCreateSquare = __NA_SPLIT_LAZY("part-006.lua", 148120, 149020, 0, "NA-split/common/part-006.lua:4958")

NAmanage.DrawingUpdateSquare = __NA_SPLIT_LAZY("part-006.lua", 149056, 149945, 0, "NA-split/common/part-006.lua:4988")

NAmanage.DrawingCreateText = __NA_SPLIT_LAZY("part-006.lua", 149979, 151418, 0, "NA-split/common/part-006.lua:5015")

NAmanage.DrawingUpdateText = __NA_SPLIT_LAZY("part-006.lua", 151452, 153063, 0, "NA-split/common/part-006.lua:5060")

NAmanage.DrawingCreateLine = __NA_SPLIT_LAZY("part-006.lua", 153097, 153858, 0, "NA-split/common/part-006.lua:5108")

NAmanage.DrawingUpdateLine = __NA_SPLIT_LAZY("part-006.lua", 153892, 154531, 0, "NA-split/common/part-006.lua:5136")

NAmanage.DrawingCreateTriangle = __NA_SPLIT_LAZY("part-006.lua", 154569, 155249, 0, "NA-split/common/part-006.lua:5158")

NAmanage.DrawingUpdateTriangle = __NA_SPLIT_LAZY("part-006.lua", 155287, 156485, 0, "NA-split/common/part-006.lua:5185")

NAgui.updateLabelBounds=__NA_SPLIT_LAZY("part-006.lua", 156514, 157329, 0, "NA-split/common/part-006.lua:5225")

NAgui.applyLabelStyle=function(label)
	if not label then return end
	label.AutomaticSize = Enum.AutomaticSize.None
	label.TextScaled = NAStuff.ESP_LabelTextScaled
	label.TextWrapped = false
	label.ClipsDescendants = false
	label.TextStrokeTransparency = math.clamp(tonumber(NAStuff.ESP_LabelStrokeTransparency) or 0.5, 0, 1)
	label.TextSize = NAgui.sanitizeLabelSize(NAStuff.ESP_LabelTextSize)
	NAgui.updateLabelBounds(label)
end

NAgui.updateLabelForInstance=function(inst)
	if not inst or not inst.Parent then return end
	for _, child in inst:GetChildren() do
		if child:IsA("BillboardGui") and Sub(Lower(child.Name),-6) == "_label" then
			const lbl = child:FindFirstChildWhichIsA("TextLabel")
			if lbl then
				NAgui.applyLabelStyle(lbl)
			end
		end
	end
end

NAmanage.ESP_ApplyLabelStyles = __NA_SPLIT_LAZY("part-006.lua", 158155, 160854, 0, "NA-split/common/part-006.lua:5270")

NAgui.highlightNeedsGlass = function(base)
	if not base or not base:IsA("BasePart") then
		return false
	end
	const transparency = tonumber(base.Transparency) or 0
	const localTransparency = tonumber(base.LocalTransparencyModifier) or 0
	return transparency > 0.01 or localTransparency > 0.01
end

NAStuff.ESP_HighlightMaterialPartStates = NAmanage.ensureWeakTable(NAStuff.ESP_HighlightMaterialPartStates, "k")
NAStuff.ESP_HighlightMaterialTargetStates = NAmanage.ensureWeakTable(NAStuff.ESP_HighlightMaterialTargetStates, "k")

NAgui.highlightMaterialApplyPart = __NA_SPLIT_LAZY("part-006.lua", 161435, 162430, 0, "NA-split/common/part-006.lua:5356")

NAgui.highlightMaterialAcquirePart = __NA_SPLIT_LAZY("part-006.lua", 162472, 163771, 0, "NA-split/common/part-006.lua:5386")

NAgui.highlightMaterialReleasePart = __NA_SPLIT_LAZY("part-006.lua", 163813, 164572, 0, "NA-split/common/part-006.lua:5426")

NAgui.highlightMaterialAcquireTarget = __NA_SPLIT_LAZY("part-006.lua", 164616, 166160, 0, "NA-split/common/part-006.lua:5454")

NAgui.highlightMaterialReleaseTarget = __NA_SPLIT_LAZY("part-006.lua", 166204, 167215, 0, "NA-split/common/part-006.lua:5509")

NAgui.adjustHighlightMaterialFor = function(target, enable, owner)
	if enable then
		NAgui.highlightMaterialAcquireTarget(target, owner)
	else
		NAgui.highlightMaterialReleaseTarget(target, owner)
	end
end

NAmanage.ESP_AdjustHighlightMaterial = function(target, enable, owner)
	NAgui.adjustHighlightMaterialFor(target, enable, owner)
end

NAStuff.partESPEntries = NAStuff.partESPEntries or {}
NAStuff.partESPVisualMap = NAmanage.ensureWeakTable(NAStuff.partESPVisualMap, "k")
NAStuff.partESPPartMap = NAmanage.ensureWeakTable(NAStuff.partESPPartMap, "k")
NAStuff.partESPQueueMap = NAmanage.ensureWeakTable(NAStuff.partESPQueueMap, "k")
NAStuff.partESPQueue = NAStuff.partESPQueue or {}
NAStuff.partESPQueueHead = tonumber(NAStuff.partESPQueueHead) or 1
NAStuff.partESPQueueTail = tonumber(NAStuff.partESPQueueTail) or 0
NAStuff.partESPActiveCount = tonumber(NAStuff.partESPActiveCount) or 0
NAStuff.partESPSweeps = NAStuff.partESPSweeps or {}
NAStuff.espScanTokens = NAStuff.espScanTokens or {}
NAStuff.espSweepCursor = NAStuff.espSweepCursor or {}
NAStuff.espNameApplicators = NAStuff.espNameApplicators or {}
NAStuff.espNameWatchers = NAmanage.ensureWeakTable(NAStuff.espNameWatchers, "k")
NAStuff.espNameWatchQueue = NAStuff.espNameWatchQueue or {}
NAStuff.espNameWatchQueueMap = NAmanage.ensureWeakTable(NAStuff.espNameWatchQueueMap, "k")
NAStuff.espNameWatchHead = tonumber(NAStuff.espNameWatchHead) or 1
NAStuff.espNameWatchTail = tonumber(NAStuff.espNameWatchTail) or 0

NAmanage.PartESP_QueueClear = function()
	NAStuff.partESPQueue = {}
	NAStuff.partESPQueueMap = NAmanage.ensureWeakTable(nil, "k")
	NAStuff.partESPQueueHead = 1
	NAStuff.partESPQueueTail = 0
	NAlib.disconnect("esp_part_queue")
end

NAmanage.PartESP_QueueRun = __NA_SPLIT_LAZY("part-006.lua", 168996, 170493, 0, "NA-split/common/part-006.lua:5585")

NAmanage.PartESP_QueueCreate = __NA_SPLIT_LAZY("part-006.lua", 170529, 171485, 0, "NA-split/common/part-006.lua:5636")

NAmanage.PartESP_QueueRemove = function(part)
	if not part then
		return false
	end
	const qMap = NAStuff.partESPQueueMap
	if type(qMap) ~= "table" then
		return false
	end
	const item = qMap[part]
	if not item then
		return false
	end
	qMap[part] = nil
	item.part = nil
	item.guard = nil
	return true
end

NAmanage.PartESP_MaxActive = function()
	local cap = math.clamp(math.floor(tonumber(NAStuff.ESP_PartMaxActive) or 450), 50, 5000)
	local mode = nil
	pcall(function()
		mode = NAgui.getESPRenderMode("part")
	end)
	if mode == "Highlight" then
		cap = math.min(cap, 255)
	end
	return cap
end

NAmanage.PartESP_CanCreateFor = function(part)
	if not part then
		return false
	end
	const partMap = NAStuff.partESPPartMap
	if type(partMap) == "table" and partMap[part] ~= nil then
		return true
	end
	const qMap = NAStuff.partESPQueueMap
	if type(qMap) == "table" and qMap[part] ~= nil then
		return true
	end
	return (tonumber(NAStuff.partESPActiveCount) or 0) < NAmanage.PartESP_MaxActive()
end

NAmanage.PartESP_StartSweep = __NA_SPLIT_LAZY("part-006.lua", 172563, 174685, 0, "NA-split/common/part-006.lua:5716")

NAmanage.PartESP_StopSweep = function(key)
	if type(key) ~= "string" or key == "" then
		return
	end
	const sweeps = NAStuff.partESPSweeps
	const state = type(sweeps) == "table" and sweeps[key] or nil
	if state and state.token then
		NAmanage.CancelTokenCancel(state.token)
	end
	if type(sweeps) == "table" then
		sweeps[key] = nil
	end
	NAlib.disconnect(key)
	if NAStuff.espSweepCursor then
		NAStuff.espSweepCursor[key] = nil
	end
end

NAmanage.ESP_ClearOcclusionCache = function()
	NAStuff.ESP_OcclusionCache = setmetatable({}, { __mode = "k" })
	NAStuff.ESP_OcclusionFrame = nil
	NAStuff.ESP_OcclusionUsed = 0
	NAStuff.ESP_OcclusionRaycastParams = nil
	NAStuff.partESPLastUpdate = 0
	if type(espCONS) == "table" then
		for _, data in espCONS do
			if data then
				data.next = 0
			end
		end
	end
end

NAmanage.ESP_GetOccludedColor = function(color)
	if typeof(color) ~= "Color3" then
		color = Color3.new(1, 1, 1)
	end
	local blockedColor = NAStuff.ESP_OcclusionColor
	if typeof(blockedColor) ~= "Color3" then
		blockedColor = Color3.fromRGB(130, 130, 130)
	end
	const amount = math.clamp(tonumber(NAStuff.ESP_OcclusionDimAmount) or 0.55, 0, 1)
	return color:Lerp(blockedColor, amount)
end

NAmanage.ESP_GetOccludedTransparency = function(transparency)
	const base = NAgui.sanitizeTransparency(transparency)
	const amount = math.clamp(tonumber(NAStuff.ESP_OcclusionDimAmount) or 0.55, 0, 1)
	return math.clamp(base + ((1 - base) * amount), 0, 1)
end

NAmanage.ESP_CanSpendOcclusionRay = function(now)
	now = tonumber(now) or tick()
	const frame = math.floor(now * 30)
	if NAStuff.ESP_OcclusionFrame ~= frame then
		NAStuff.ESP_OcclusionFrame = frame
		NAStuff.ESP_OcclusionUsed = 0
	end
	const maxPerStep = math.clamp(math.floor(tonumber(NAStuff.ESP_OcclusionMaxPerStep) or 12), 1, 128)
	const used = tonumber(NAStuff.ESP_OcclusionUsed) or 0
	if used >= maxPerStep then
		return false
	end
	NAStuff.ESP_OcclusionUsed = used + 1
	return true
end

NAmanage.ESP_ShouldIgnoreOcclusionHit = __NA_SPLIT_LAZY("part-006.lua", 176748, 177499, 0, "NA-split/common/part-006.lua:5856")

NAmanage.ESP_GetOcclusionFilterList = function(inst, localChar, opts)
	const filter = {}
	if localChar then
		filter[#filter + 1] = localChar
	end
	if typeof(inst) == "Instance" then
		if opts and opts.partESP == true and NAStuff.ESP_OcclusionIgnoreSameModel == true then
			const parent = inst.Parent
			if parent and parent:IsA("Model") then
				filter[#filter + 1] = parent
			else
				filter[#filter + 1] = inst
			end
		else
			filter[#filter + 1] = inst
		end
	end
	return filter
end

NAmanage.ESP_RaycastOccluded = __NA_SPLIT_LAZY("part-006.lua", 178046, 179591, 0, "NA-split/common/part-006.lua:5903")

NAmanage.ESP_GetOcclusionState = __NA_SPLIT_LAZY("part-006.lua", 179629, 180602, 0, "NA-split/common/part-006.lua:5951")
