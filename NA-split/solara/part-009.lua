NAmanage.RenderUserButtons = __NA_SPLIT_LAZY("part-009.lua", 30, 27090, 0, "NA-split/common/part-009.lua:1")

NAmanage.UserButtonColorFromTable = function(t, defaultColor)
	if typeof(t) == "Color3" then
		return t
	end
	if type(t) ~= "table" then
		return defaultColor
	end
	const r = t.R or t[1]
	const g = t.G or t[2]
	const b = t.B or t[3]
	if r == nil or g == nil or b == nil then
		return defaultColor
	end
	return Color3.fromRGB(tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0)
end

NAmanage.UserButtonColorToTable = function(c)
	return {
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5),
	}
end

NAmanage.ApplyUserButtonStyles = __NA_SPLIT_LAZY("part-009.lua", 27693, 29286, 0, "NA-split/common/part-009.lua:795")

do
	const _renderUserButtons = NAmanage.RenderUserButtons
	NAmanage.RenderUserButtons = function(...)
		local ok, result = pcall(_renderUserButtons, ...)
		if ok then
			if type(NAmanage.ApplyUserButtonStyles) == "function" then
				pcall(NAmanage.ApplyUserButtonStyles)
			end
			if type(NAmanage.RefreshUserButtonEditor) == "function" then
				pcall(NAmanage.RefreshUserButtonEditor, { preserveSelection = true })
			end
			return result
		else
			error(result)
		end
	end
end

lp=Services.Players.LocalPlayer
NAStuff.ChatLocalIdentity = NAStuff.ChatLocalIdentity or {}
if lp then
	if type(NAStuff.ChatLocalIdentity.realName) ~= "string" or NAStuff.ChatLocalIdentity.realName == "" then
		NAStuff.ChatLocalIdentity.realName = tostring(lp.Name or "")
	end
	if type(NAStuff.ChatLocalIdentity.realUserId) ~= "number" or NAStuff.ChatLocalIdentity.realUserId <= 0 then
		const uid = tonumber(lp.UserId)
		if uid and uid > 0 then
			NAStuff.ChatLocalIdentity.realUserId = uid
		end
	end
end

--[[ LIB FUNCTIONS ]]--
chatmsgshooks = chatmsgshooks or {}
Playerchats = Playerchats or {}
oldChat = false--TextChatService.ChatVersion == Enum.ChatVersion.LegacyChatService and __lt.cm("ReplicatedStorage", "FindFirstChild", "DefaultChatSystemChatEvents") and  ReplicatedStorage.DefaultChatSystemChatEvents:FindFirstChild("SayMessageRequest")

if oldChat then
	NAlib.LocalPlayerChat=function(...)
		const args={...}
		if args[2] and args[2]~="All" then
			Services.ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer("/w "..args[2].." "..args[1] or "","All")
		else
			Services.ReplicatedStorage.DefaultChatSystemChatEvents.SayMessageRequest:FireServer(args[1] or "","All")
		end
	end
else
	local RBXGeneral = nil

	const function getTextChannelsContainer()
		if typeof(Services.TextChatService) ~= "Instance" then
			return nil
		end
		local container
		local ok = pcall(function()
			container = Services.TextChatService:FindFirstChild("TextChannels")
		end)
		if ok and typeof(container) == "Instance" then
			return container
		end
		return nil
	end

	const function getTextChannels()
		const container = getTextChannelsContainer()
		const channels = {}
		local children

		if container then
			local ok, result = pcall(container.GetChildren, container)
			if ok then
				children = result
			end
		else
			local ok, result = pcall(Services.TextChatService.GetChildren, Services.TextChatService)
			if ok then
				children = result
			end
		end

		if children then
			for i = 1, #children do
				const inst = children[i]
				if inst and inst:IsA("TextChannel") then
					channels[#channels + 1] = inst
				end
			end
		end

		return channels, container
	end

	const function getTextSource(channel, playerName)
		if not channel or type(playerName) ~= "string" then
			return nil
		end
		const src = channel:FindFirstChild(playerName)
		if src and src:IsA("TextSource") then
			return src
		end
		return nil
	end

	const function getStableLocalUserId()
		const cached = NAStuff and NAStuff.ChatLocalIdentity and tonumber(NAStuff.ChatLocalIdentity.realUserId)
		if cached and cached > 0 then
			return cached
		end
		const uid = lp and tonumber(lp.UserId)
		if uid and uid > 0 then
			return uid
		end
		return nil
	end

	const function getLocalNameCandidates()
		const out = {}
		const seen = {}
		const function add(value)
			const v = tostring(value or "")
			if v ~= "" and not seen[v] then
				seen[v] = true
				out[#out + 1] = v
			end
		end
		add(lp and lp.Name)
		add(NAStuff and NAStuff.ChatLocalIdentity and NAStuff.ChatLocalIdentity.realName)
		return out
	end

	const function getLocalTextSource(channel)
		if not channel then
			return nil
		end

		const candidates = getLocalNameCandidates()
		for i = 1, #candidates do
			const src = getTextSource(channel, candidates[i])
			if src then
				return src
			end
		end

		const stableUid = getStableLocalUserId()
		if stableUid then
			const children = channel:GetChildren()
			for i = 1, #children do
				const child = children[i]
				if child and child:IsA("TextSource") and tonumber(child.UserId) == stableUid then
					return child
				end
			end
		end

		const children = channel:GetChildren()
		for i = 1, #children do
			const child = children[i]
			if child and child:IsA("TextSource") and child.CanSend == true then
				return child
			end
		end

		return nil
	end

	const function localCanSend(channel)
		const src = getLocalTextSource(channel)
		return src and src.CanSend
	end

	const function resolveGeneralChannel()
		local channels, container = getTextChannels()

		if Services.TextChatService.CreateDefaultTextChannels and container then
			const ch = container:FindFirstChild("RBXGeneral")
			if ch and ch:IsA("TextChannel") and localCanSend(ch) then
				return ch
			end
		end

		for i = 1, #channels do
			const ch = channels[i]
			if ch and ch:IsA("TextChannel") and ch.Name == "RBXGeneral" and localCanSend(ch) then
				return ch
			end
		end

		for i = 1, #channels do
			const ch = channels[i]
			if localCanSend(ch) then
				return ch
			end
		end

		return nil
	end

	const function ensureGeneralChannel()
		if RBXGeneral and RBXGeneral.Parent ~= nil and localCanSend(RBXGeneral) then
			return RBXGeneral
		end
		RBXGeneral = resolveGeneralChannel()
		return RBXGeneral
	end

	const function findWhisperChannel(targetName)
		if type(targetName) ~= "string" or targetName == "" then
			return nil
		end
		const channels = getTextChannels()
		for i = 1, #channels do
			const ch = channels[i]
			if ch and ch:IsA("TextChannel") and Find(ch.Name, "RBXWhisper:") then
				if ch:FindFirstChild(targetName) then
					const src = getLocalTextSource(ch)
					if src and src.CanSend ~= false then
						return ch
					end
				end
			end
		end
		return nil
	end

	NACaller({ context = "TextChat / Channel Resolver" }, function()
		RBXGeneral = resolveGeneralChannel()

		NAlib.LocalPlayerChat=function(...)
			const args={...}
			const message = tostring(args[1] or "")
			local target = args[2]
			if target ~= nil and target ~= "All" then
				target = tostring(target)
			end

			local general = ensureGeneralChannel()
			if not general then
				local channels, container = getTextChannels()
				if container then
					const fallback = container:FindFirstChild("RBXGeneral")
					if fallback and fallback:IsA("TextChannel") then
						general = fallback
					end
				end
				if not general and channels and channels[1] and channels[1]:IsA("TextChannel") then
					general = channels[1]
				end
				if not general then
					pcall(function()
						DebugNotif("unable to get the chat system for the game", 3)
					end)
					return nil
				end
			end

			local sendto = general
			if target ~= nil and target ~= "All" then
				const cached = Playerchats[target]
				if cached and cached.Parent ~= nil then
					const src = getLocalTextSource(cached)
					if src and src.CanSend ~= false then
						sendto = cached
					else
						Playerchats[target] = nil
					end
				end

				if sendto == general then
					const whisper = findWhisperChannel(target)
					if whisper then
						Playerchats[target] = whisper
						sendto = whisper
					else
						const entry = { msg = message, ts = tick() }
						chatmsgshooks[target] = entry
						SpawnCall(function()
							pcall(function()
								general:SendAsync("/w @"..tostring(target))
							end)
						end)
						Delay(15, function()
							if chatmsgshooks[target] == entry then
								chatmsgshooks[target] = nil
							end
						end)
						return "Hooking"
					end
				end
			end

			const okSend = pcall(function()
				sendto:SendAsync(message or "")
			end)
			if not okSend and sendto ~= general then
				pcall(function()
					general:SendAsync(message or "")
				end)
			end

		end
	end)

	const textChannelsContainer = getTextChannelsContainer()
	if textChannelsContainer then
		NAmanage.childAdd(textChannelsContainer, function(v)
			if  v:IsA("TextChannel") and Find(v.Name,"RBXWhisper:") then
				Wait(0.25)
				for target, entry in chatmsgshooks do
					if type(target) == "string" and type(entry) == "table" and v:FindFirstChild(target) then
						const src = getLocalTextSource(v)
						if src and src.CanSend ~= false then
							Playerchats[target] = v
							chatmsgshooks[target] = nil
							pcall(function()
								v:SendAsync(entry.msg or "")
							end)
						end
					end
				end
			end
		end, function(v)
			return v and v:IsA("TextChannel") and Find(v.Name,"RBXWhisper:")
		end)
	end
end

NAlib.lpchat=NAlib.LocalPlayerChat

NAlib.find=function(t,v)	--mmmmmm
	for i,e in t do
		if i==v or e==v then
			return i
		end
	end
	return nil
end

NAlib.parseText = __NA_SPLIT_LAZY("part-009.lua", 38250, 40532, 0, "NA-split/common/part-009.lua:1185")

NAlib.parseCommand = function(text, rPlr)
	wrap(function()
		const prefix = rPlr and (isRelAdmin(rPlr) and not isRelAdmin(Services.Players.LocalPlayer) and ";" or nil) or opt.prefix
		if not prefix then return end
		const commands = NAlib.parseText(text, prefix, rPlr)
		if not commands then return end
		for _, parsed in commands do
			const args = {}
			for _, arg in parsed do
				Insert(args, arg)
			end
			cmd.run(args)
		end
	end)
end

--prepare for annoying and unnecessary tool grip math
rad=math.rad
clamp=math.clamp
tan=math.tan

NAmanage.CmdBar2ApplySize = __NA_SPLIT_LAZY("part-009.lua", 41127, 43244, 0, "NA-split/common/part-009.lua:1304")

--[[ COMMANDS ]]--

cmd.add({"cmdbar2","cbar2"},{"cmdbar2 (cbar2)","Opens a HD-Admin style cmdbar (black & white)"},__NA_SPLIT_LAZY("part-009.lua", 43367, 50875, 0, "NA-split/common/part-009.lua:1357"))

cmd.add({"url"}, {"url <link>", "Run the script using URL"}, function(...)
	const args = {...}
	const link = Concat(args, " ")

	if not link or link == "" then
		return DoNotif("no link provided", 2)
	end

	local okRun, errRun = NAmanage.RunURL(link, "@NAUrlCommand")
	if not okRun then
		warn(errRun)
	end
end, true)

cmd.add({"loadstring", "ls", "lstring", "loads", "execute"}, {"loadstring <code> (ls, lstring, loads, execute)", "Run code using loadstring"}, function(...)
	const args = {...}
	const code = Concat(args, " ")

	if not code or code == "" then
		return DoNotif("no code provided", 2)
	end

	local runSource = NAmanage._loopDispatchDepth and NAmanage._loopDispatchDepth > 0 and NAmanage.RunLoopSource or NAmanage.RunSource
	local okRun, errRun = runSource(code, "@NALoadstringCommand")
	if not okRun then
		warn(errRun)
	end
end, true)


NAmanage.GetNoCooldownState = __NA_SPLIT_LAZY("part-009.lua", 51795, 52738, 0, "NA-split/common/part-009.lua:1662")

NAmanage.RestoreNoCooldownHooks = __NA_SPLIT_LAZY("part-009.lua", 52777, 53487, 0, "NA-split/common/part-009.lua:1690")

NAmanage.InstallNoCooldownHooks = __NA_SPLIT_LAZY("part-009.lua", 53526, 59839, 0, "NA-split/common/part-009.lua:1720")

cmd.add({"nocooldown", "ncd"}, {"nocooldown <number> (ncd)", "Override game-script cooldown timing with the chosen number of seconds; defaults to 0 when omitted"}, __NA_SPLIT_LAZY("part-009.lua", 60008, 60805, 0, "NA-split/common/part-009.lua:1942"))

cmd.add({"unnocooldown", "unncd"}, {"unnocooldown (unncd)", "Disable the game-script cooldown timing override"}, function()
	const state = NAmanage.GetNoCooldownState()
	state.enabled = false
	state.generation = (tonumber(state.generation) or 0) + 1
	DoNotif("Cooldown override disabled.", 2, "No Cooldown")
end)

cmd.add({"waitcap", "maxwait"}, {"waitcap <seconds> (maxwait)", "Caps game-script wait/delay durations without shortening waits already below the cap"}, __NA_SPLIT_LAZY("part-009.lua", 61285, 62117, 0, "NA-split/common/part-009.lua:1971"), true)

cmd.add({"unwaitcap", "unmaxwait"}, {"unwaitcap (unmaxwait)", "Disables the game-script wait/delay cap"}, function()
	const state = NAmanage.GetNoCooldownState()
	state.waitCapEnabled = false
	DoNotif("Wait/delay cap disabled.", 2, "Wait Cap")
end)

NAmanage.GetNoTweenState = function()
	const host = _na_boot.hostEnv
	local state = type(host) == "table" and rawget(host, "__NA_NoTweenState") or nil
	if type(state) ~= "table" then
		state = {
			enabled = false;
			seconds = 0;
			original = nil;
			installed = false;
			failure = nil;
		}
		if type(host) == "table" then
			pcall(rawset, host, "__NA_NoTweenState", state)
		end
	end
	state.enabled = state.enabled == true
	state.seconds = math.max(0, tonumber(state.seconds) or 0)
	return state
end

NAmanage.InstallNoTweenHook = __NA_SPLIT_LAZY("part-009.lua", 62940, 67005, 0, "NA-split/common/part-009.lua:2020")

cmd.add({"notween", "instanttween"}, {"notween [seconds] (instanttween)", "Forces all TweenService-created tweens, including NA/executor UI tweens, to the chosen duration; defaults to 0"}, __NA_SPLIT_LAZY("part-009.lua", 67199, 67922, 0, "NA-split/common/part-009.lua:2135"))

cmd.add({"unnotween", "uninstanttween"}, {"unnotween (uninstanttween)", "Stops overriding game-created tween durations"}, function()
	const state = NAmanage.GetNoTweenState()
	state.enabled = false
	DoNotif("Tween override disabled.", 2, "No Tween")
end)

NAmanage.GCSearch = __NA_SPLIT_LAZY("part-009.lua", 68210, 72938, 0, "NA-split/common/part-009.lua:2158")

cmd.add({"gcsearch", "gcs"}, {"gcsearch <text> (gcs)", "Searches getgc tables, function metadata, constants, and upvalues for text"}, __NA_SPLIT_LAZY("part-009.lua", 73077, 74029, 0, "NA-split/common/part-009.lua:2316"), true)

NAmanage.GetAutoPatchToolState = __NA_SPLIT_LAZY("part-009.lua", 74074, 75327, 0, "NA-split/common/part-009.lua:2337")

NAmanage.AutoPatchToolKey = __NA_SPLIT_LAZY("part-009.lua", 75360, 77066, 0, "NA-split/common/part-009.lua:2364")

NAmanage.AutoPatchToolRememberTable = function(state, tbl, key, oldValue)
	local seen = state.seenTables[tbl]
	if type(seen) ~= "table" then
		seen = {}
		state.seenTables[tbl] = seen
	end
	if seen[key] then return end
	seen[key] = true
	state.records[#state.records + 1] = { kind="table"; target=tbl; key=key; old=oldValue; }
end

NAmanage.AutoPatchToolRememberInstance = function(state, inst, key, oldValue, kind)
	local seen = state.seenInstances[inst]
	if type(seen) ~= "table" then
		seen = {}
		state.seenInstances[inst] = seen
	end
	const token = tostring(kind)..":"..tostring(key)
	if seen[token] then return end
	seen[token] = true
	state.records[#state.records + 1] = { kind=kind; target=inst; key=key; old=oldValue; }
end

NAmanage.AutoPatchToolTable = __NA_SPLIT_LAZY("part-009.lua", 77858, 78645, 0, "NA-split/common/part-009.lua:2420")

NAmanage.AutoPatchToolValue = __NA_SPLIT_LAZY("part-009.lua", 78680, 79612, 0, "NA-split/common/part-009.lua:2443")

NAmanage.AutoPatchToolAttributes = __NA_SPLIT_LAZY("part-009.lua", 79652, 80771, 0, "NA-split/common/part-009.lua:2467")

NAmanage.AutoPatchToolObject = __NA_SPLIT_LAZY("part-009.lua", 80807, 81604, 0, "NA-split/common/part-009.lua:2494")

NAmanage.AutoPatchToolRuntimeTables = __NA_SPLIT_LAZY("part-009.lua", 81647, 85726, 0, "NA-split/common/part-009.lua:2517")

NAmanage.AutoPatchToolApply = __NA_SPLIT_LAZY("part-009.lua", 85761, 86770, 0, "NA-split/common/part-009.lua:2644")

NAmanage.AutoPatchToolFind = __NA_SPLIT_LAZY("part-009.lua", 86804, 87419, 0, "NA-split/common/part-009.lua:2675")

NAmanage.AutoPatchToolDisconnect = function(state)
	for key, conn in next, state.connections do
		if conn and type(conn.Disconnect) == "function" then pcall(conn.Disconnect, conn) end
		state.connections[key] = nil
	end
	for key, conn in next, state.guardConnections do
		if conn and type(conn.Disconnect) == "function" then pcall(conn.Disconnect, conn) end
		state.guardConnections[key] = nil
	end
end

NAmanage.AutoPatchToolRestore = __NA_SPLIT_LAZY("part-009.lua", 87871, 89022, 0, "NA-split/common/part-009.lua:2710")

NAmanage.AutoPatchToolEnableAll = __NA_SPLIT_LAZY("part-009.lua", 89061, 90324, 0, "NA-split/common/part-009.lua:2736")

cmd.add({"autopatchtool", "apt"}, {"autopatchtool [tool|all] (apt)", "Aggressively patches common cooldown, reload, recoil, spread, ammo, fire-rate, range, and damage settings for a tool"}, __NA_SPLIT_LAZY("part-009.lua", 90519, 91866, 0, "NA-split/common/part-009.lua:2776"))

NAmanage.GetPatchToolState = __NA_SPLIT_LAZY("part-009.lua", 91901, 93221, 0, "NA-split/common/part-009.lua:2810")

NAmanage.PatchToolRules = {
	cooldown = {
		zero = {
			cooldown=true; cooldowntime=true; cooldownseconds=true; attackdelay=true; recoverydelay=true;
			chargetime=true; winduptime=true; windup=true;
		};
		falseValue = { coolingdown=true; oncooldown=true; overheated=true; isoverheated=true; };
	};
	reload = {
		zero = { reloadtime=true; reloadduration=true; equiptime=true; equipdelay=true; };
		high = { reloadspeed=true; };
		falseValue = { reloading=true; isreloading=true; jammed=true; isjammed=true; };
	};
	recoil = {
		zero = {
			recoil=true; recoilx=true; recoily=true; recoilz=true; kick=true; kickback=true; sway=true;
			heatperbullet=true;
		};
	};
	spread = {
		zero = { spread=true; maxspread=true; minspread=true; bloom=true; deviation=true; inaccuracy=true; };
	};
	ammo = {
		high = {
			ammo=true; currentammo=true; maxammo=true; ammocount=true; reserveammo=true; maxreserveammo=true;
			magazine=true; magsize=true; magazinesize=true; clipsize=true; clip=true; capacity=true;
		};
		trueValue = { infiniteammo=true; unlimitedammo=true; };
	};
	firerate = {
		zero = { firedelay=true; shotdelay=true; fireinterval=true; };
		high = { firerate=true; rateoffire=true; rpm=true; };
		trueValue = { automatic=true; auto=true; fullauto=true; canfire=true; canshoot=true; };
	};
	range = {
		high = { range=true; maxrange=true; projectilerange=true; bulletspeed=true; projectilespeed=true; velocity=true; };
	};
	damage = {
		high = { damage=true; basedamage=true; bulletdamage=true; hitdamage=true; };
	};
}

NAmanage.PatchToolCategoryOrder = { "cooldown", "reload", "recoil", "spread", "ammo", "firerate", "range", "damage" }

NAmanage.PatchToolNormalizeCategory = function(value)
	local category = Lower(tostring(value or "")):gsub("[^%w]", "")
	const aliases = {
		all="all";
		cooldown="cooldown"; cd="cooldown";
		reload="reload";
		recoil="recoil";
		spread="spread"; bloom="spread";
		ammo="ammo";
		firerate="firerate"; fire="firerate"; rate="firerate"; rof="firerate";
		range="range";
		damage="damage"; dmg="damage";
	}
	return aliases[category]
end

NAmanage.PatchToolKey = __NA_SPLIT_LAZY("part-009.lua", 95389, 96425, 0, "NA-split/common/part-009.lua:2899")

NAmanage.PatchToolTable = __NA_SPLIT_LAZY("part-009.lua", 96456, 97242, 0, "NA-split/common/part-009.lua:2929")

NAmanage.PatchToolValue = __NA_SPLIT_LAZY("part-009.lua", 97273, 98221, 0, "NA-split/common/part-009.lua:2953")

NAmanage.PatchToolAttributes = __NA_SPLIT_LAZY("part-009.lua", 98257, 99400, 0, "NA-split/common/part-009.lua:2976")

NAmanage.PatchToolObject = function(state, inst, stats)
	if typeof(inst) ~= "Instance" then return end
	NAmanage.PatchToolAttributes(state, inst, stats)
	if inst:IsA("ValueBase") then
		NAmanage.PatchToolValue(state, inst, stats)
	elseif inst:IsA("ModuleScript") then
		local okModule, exported = pcall(require, inst)
		if okModule and type(exported) == "table" then
			stats.modules += 1
			NAmanage.PatchToolTable(state, exported, stats, 0)
		end
	end
end

NAmanage.PatchToolApply = __NA_SPLIT_LAZY("part-009.lua", 99904, 100815, 0, "NA-split/common/part-009.lua:3017")

NAmanage.PatchToolDisconnect = function(state)
	for key, conn in next, state.connections do
		if conn and type(conn.Disconnect) == "function" then pcall(conn.Disconnect, conn) end
		state.connections[key] = nil
	end
	for key, conn in next, state.guardConnections do
		if conn and type(conn.Disconnect) == "function" then pcall(conn.Disconnect, conn) end
		state.guardConnections[key] = nil
	end
end

NAmanage.PatchToolRestore = __NA_SPLIT_LAZY("part-009.lua", 101259, 102427, 0, "NA-split/common/part-009.lua:3058")

NAmanage.PatchToolEnableAll = __NA_SPLIT_LAZY("part-009.lua", 102462, 103721, 0, "NA-split/common/part-009.lua:3085")

cmd.add({"patchtool", "pt"}, {"patchtool [tool|all] [category] (pt)", "Lightweight tool patcher for cooldown, reload, recoil, spread, ammo, fire-rate, range, or damage without runtime/GC scanning"}, __NA_SPLIT_LAZY("part-009.lua", 103925, 105756, 0, "NA-split/common/part-009.lua:3125"))

cmd.add({"unpatchtool", "unpt"}, {"unpatchtool (unpt)", "Restores values changed by Patch Tool and disables its guards"}, function()
	const restored = NAmanage.PatchToolRestore()
	DoNotif("Patch Tool disabled. Restored "..tostring(restored).." recorded value(s).", 4, "Patch Tool")
end)

cmd.add({"unautopatchtool", "unapt"}, {"unautopatchtool (unapt)", "Restores values changed by Auto Patch Tool and disables its guards"}, function()
	const restored = NAmanage.AutoPatchToolRestore()
	DoNotif("Auto Patch Tool disabled. Restored "..tostring(restored).." recorded value(s).", 4, "Auto Patch Tool")
end)

NAStuff.TailSwayURL = "https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/TailSway.luau"

cmd.add({"tailsway", "tailwag", "tailwagging", "tailswaying"}, {"tailsway (tailwag, tailwagging, tailswaying)", "Load the TailSway physics/wagging script"}, function()
	local okRun, errRun = NAmanage.RunURL(NAStuff.TailSwayURL, true, "@TailSway.luau")
	if not okRun then
		return DoNotif("Failed to queue TailSway: "..tostring(errRun), 4, "Tail Sway")
	end
	DoNotif("TailSway queued.", 2, "Tail Sway")
end)

NAStuff.SecureScriptsLoggerUrl = "https://sirmemegithub.com/RealSlimShady2000/SecureScriptsLogger/raw/branch/main/logger.lua"

NAmanage.IsSecureScriptsLoggerActive = function()
	if rawget(_na_env, "__NA_SS_LOGGER_LOADED") == true then
		return true
	end
	for _, target in { _na_env, _na_shared, _na_boot.runtimeEnv, _na_boot.hostEnv } do
		if type(target) == "table" and rawget(target, "__SS_LOGGER_ACTIVE") == true then
			return true
		end
	end
	return false
end

NAmanage.ClearSecureScriptsLoggerConfig = function()
	for _, target in { _na_env, _na_shared, _na_boot.runtimeEnv, _na_boot.hostEnv } do
		if type(target) == "table" then
			pcall(function()
				target.SS_LOGGER_CONFIG = nil
			end)
		end
	end
end

NAmanage.LoadSecureScriptsLogger = __NA_SPLIT_LAZY("part-009.lua", 107661, 109294, 0, "NA-split/common/part-009.lua:3234")

cmd.add({"scriptlogger", "sslogger", "securescriptslogger", "securelogger"}, {"scriptlogger [gui/console/both] (sslogger, securescriptslogger, securelogger)", "Load SecureScripts Logger before running a suspicious script"}, function(mode)
	local ok, result = NAmanage.LoadSecureScriptsLogger(mode)
	if not ok then
		return DoNotif(result, 4, "SecureScripts Logger")
	end

	local message = "SecureScripts Logger is active in "..result.." mode. Its hooks remain active until you rejoin."
	if result ~= "console" then
		message ..= " Press RightShift to toggle its GUI."
	end
	DoNotif(message, 6, "SecureScripts Logger")
end)

NAStuff.TASCreatorUrl = "https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/TAS.luau"

NAmanage.RunTASCreator = __NA_SPLIT_LAZY("part-009.lua", 110052, 110783, 0, "NA-split/common/part-009.lua:3306")

cmd.add({"tas", "tascreator", "toolassistedspeedrun", "toolassistantspeedrun"}, {"tas [file] [smooth] [fps] [path] [velocity] [nocamera]", "Launch TAS Recorder Redux; optionally auto-load and play a saved run"}, __NA_SPLIT_LAZY("part-009.lua", 111000, 112630, 0, "NA-split/common/part-009.lua:3330"), true)


cmd.add({"scriptload", "sload", "loadscript", "runsavedscript"}, {"scriptload <name> (sload, loadscript)", "Run a saved script from the NA executor saved scripts folder"}, function(...)
	const args = {...}
	local name = Concat(args, " ")
	name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		return DoNotif("usage: scriptload <name>", 3)
	end
	local ok, err = NAmanage.RunExecutorSavedScript(name)
	if not ok then
		DoNotif(tostring(err), 3)
		warn(err)
	end
end, true)

NA_SHADER_EFFECT_NAMES = {
	"NAShaderBloom",
	"NAShaderTropic",
	"NAShaderSky",
	"NAShaderBlur",
	"NAShaderEfecto",
	"NAShaderInari",
	"NAShaderNormal",
	"NAShaderSunRays",
	"NAShaderSunset",
	"NAShaderTakayama",
}

NAmanage.NAremoveShaderEffects=function(lighting)
	for _, name in NA_SHADER_EFFECT_NAMES do
		const inst = lighting:FindFirstChild(name)
		if inst then
			inst:Destroy()
		end
	end
end

cmd.add({"shaders", "shader", "rtx", "hd"}, {"shaders (shader, rtx, hd)", "Enable a shader preset for Lighting"}, __NA_SPLIT_LAZY("part-009.lua", 113698, 119188, 0, "NA-split/common/part-009.lua:3419"))

cmd.add({"unshaders", "shadersoff", "rtxoff"}, {"unshaders (shadersoff, rtxoff)", "Disable the shader preset and restore Lighting"}, __NA_SPLIT_LAZY("part-009.lua", 119327, 119913, 0, "NA-split/common/part-009.lua:3580"))

NAmanage.NAibtoolsVectorString=function(vec)
	return Format("Vector3.new(%s,%s,%s)", tostring(vec.X), tostring(vec.Y), tostring(vec.Z))
end

NAmanage.NAibtoolsCreateUI=__NA_SPLIT_LAZY("part-009.lua", 120091, 124111, 0, "NA-split/common/part-009.lua:3613")

NAmanage.NAibtoolsCleanup=__NA_SPLIT_LAZY("part-009.lua", 124142, 124696, 0, "NA-split/common/part-009.lua:3749")

cmd.add({"ibtools"}, {"ibtools", "Load the iBuild Tools helper tool"}, __NA_SPLIT_LAZY("part-009.lua", 124772, 131595, 0, "NA-split/common/part-009.lua:3779"))

cmd.add({"unibtools"}, {"unibtools", "Remove the iBuild Tools helper tool"}, function()
	const state = NAmanage._ibtools
	if not state then
		DoNotif("iBTools is not active.", 3)
		return
	end
	if state.tool then
		pcall(function()
			state.tool:Destroy()
		end)
	end
	NAmanage.NAibtoolsCleanup(state)
	if state.toolConnections then
		for _, conn in state.toolConnections do
			if conn and conn.Disconnect then
				conn:Disconnect()
			end
		end
		state.toolConnections = nil
	end
	NAmanage._ibtools = nil
	DoNotif("iBTools removed.", 3)
end)

cmd.add({"setfflag", "setff"}, {"setfflag <flag> <value> [save] (setff)", "Set a fast flag (use 'save' to store it)"}, __NA_SPLIT_LAZY("part-009.lua", 132288, 133490, 0, "NA-split/common/part-009.lua:4074"), true)

NAgui.refAliasesCmds=__NA_SPLIT_LAZY("part-009.lua", 133523, 134136, 0, "NA-split/common/part-009.lua:4107")

cmd.add({"addalias"}, {"addalias <command> <alias>", "Adds a persistent alias for an existing command"}, __NA_SPLIT_LAZY("part-009.lua", 134246, 135386, 0, "NA-split/common/part-009.lua:4127"), true)

cmd.add({"removealias"}, {"removealias", "Select and remove a saved alias"}, __NA_SPLIT_LAZY("part-009.lua", 135475, 136582, 0, "NA-split/common/part-009.lua:4166"))

cmd.add({"clearaliases"}, {"clearaliases", "Removes all aliases created using addalias."}, function()
	if next(cmds.NASAVEDALIASES) == nil then
		DoNotif("No saved aliases to clear", 2)
		return
	end

	for alias in cmds.NASAVEDALIASES do
		cmds.Aliases[alias] = nil
	end

	cmds.NASAVEDALIASES = {}

	if FileSupport then
		writefile(NAfiles.NAALIASPATH, "{}")
	else
		DebugNotif("Aliases cleared for this session (no file support).")
	end

	DoNotif("All aliases have been removed", 2)
	NAgui.refAliasesCmds()
end)

cmd.add({"addbutton", "ab"}, {"addbutton <command> <label> [<command2>] (ab)", "Add a mobile button"}, function(arg1, arg2, arg3)
	if not arg1 or not arg2 then
		DoNotif("Usage: ;addbutton <command> <label> [<command2>]", 2)
		return
	end

	const id = NAUserButtonNextId()
	NAUserButtons[id] = {
		Cmd1 = arg1,
		Label = arg2,
		Cmd2 = arg3
	}

	NAmanage.UserButtonsSave("add button")

	NAmanage.RenderUserButtons()

	DoNotif("Added button with id "..id, 2)
end,true)

cmd.add({"removebutton", "rb"}, {"removebutton (rb)", "Remove a user button"}, __NA_SPLIT_LAZY("part-009.lua", 137692, 142854, 0, "NA-split/common/part-009.lua:4254"))

cmd.add({"clearbuttons", "clearbtns", "cb"}, {"clearbuttons (clearbtns, cb)", "Clear all user buttons"}, __NA_SPLIT_LAZY("part-009.lua", 142965, 143485, 0, "NA-split/common/part-009.lua:4443"))

NAmanage.EnsureAEX = function()
	NAEXECDATA = NAEXECDATA or { commands = {}, args = {} }
	if type(NAEXECDATA.commands) ~= "table" then
		NAEXECDATA.commands = {}
	end
	if type(NAEXECDATA.args) ~= "table" then
		NAEXECDATA.args = {}
	end
	return NAEXECDATA
end

NAmanage.FmtAExec = function(cmdName, argTxt)
	const argsTxt = type(argTxt) == "string" and argTxt or tostring(argTxt or "")
	return argsTxt ~= "" and (tostring(cmdName).." "..argsTxt) or tostring(cmdName)
end

NAmanage.GetAExec = __NA_SPLIT_LAZY("part-009.lua", 143999, 144712, 0, "NA-split/common/part-009.lua:4486")

NAmanage.FindAEX = function(tCmd, tArgs)
	tArgs = type(tArgs) == "string" and tArgs or tostring(tArgs or "")
	const entries = NAmanage.GetAExec()
	for i = 1, #entries do
		const entry = entries[i]
		if entry.command == tCmd and entry.args == tArgs then
			return entry.index
		end
	end
end

NAmanage.AddAEX = __NA_SPLIT_LAZY("part-009.lua", 145037, 145950, 0, "NA-split/common/part-009.lua:4529")

NAmanage.AddAEXTxt = function(rawTxt)
	const parsed = ParseArguments(tostring(rawTxt or ""))
	if type(parsed) ~= "table" or not parsed[1] then
		return false, "Enter a command to add."
	end

	const cmdName = parsed[1]
	table.remove(parsed, 1)

	return NAmanage.AddAEX(cmdName, Unpack(parsed))
end

NAmanage.DelAEX = function(tCmd, tArgs)
	const data = NAmanage.EnsureAEX()
	const eidx = NAmanage.FindAEX(tCmd, tArgs)
	if not eidx then
		return false, "Unable to remove AutoExec command."
	end

	const removed = table.remove(data.commands, eidx)
	if not removed then
		return false, "Unable to remove AutoExec command."
	end

	if not NAmanage.AutoExecSave(data) then
		DebugNotif("Failed to save AutoExec changes; they will reset after this session.")
	end

	return true, NAmanage.FmtAExec(tCmd, tArgs)
end

NAmanage.ClrAEX = function()
	const data = NAmanage.EnsureAEX()
	if #data.commands == 0 then
		return false, "No AutoExec commands to clear"
	end

	const clearedCount = #data.commands
	table.clear(data.commands)
	data.args = {}

	if not NAmanage.AutoExecSave(data) then
		DebugNotif("Failed to save AutoExec changes; they will reset after this session.")
	end

	return true, clearedCount
end

cmd.add({"addautoexec", "aaexec", "addae", "addauto", "aexecadd"}, {"addautoexec <command> [arguments] (aaexec, addae, addauto, aexecadd)", "Add a command to autoexecute"}, function(arg1, ...)
	local ok, message = NAmanage.AddAEX(arg1, ...)
	if not ok then
		DoNotif(message, 2)
		return
	end

	DoNotif("Added to AutoExec: "..message, 2)
end, true)

cmd.add({"removeautoexec", "raexec", "removeae", "removeauto", "aexecremove"}, {"removeautoexec (raexec, removeae, removeauto, aexecremove)", "Remove a command from autoexecute"}, __NA_SPLIT_LAZY("part-009.lua", 147743, 148373, 0, "NA-split/common/part-009.lua:4618"))

cmd.add({"clearautoexec", "caexec", "clearauto", "autoexecclear", "aexecclear", "aeclear"}, {"clearautoexec (caexec, clearauto, autoexecclear, aexecclear, aeclear)", "Clear all AutoExec commands"}, __NA_SPLIT_LAZY("part-009.lua", 148577, 149099, 0, "NA-split/common/part-009.lua:4648"))

cmd.add({"executor","exec"},{"executor (exec)","Toggle the integrated executor UI"},function()
	NAmanage.Executor_Toggle()
end)

cmd.add({"lastcommand","lastcmd"},{"lastcommand (lastcmd)","Re-run your previously executed command"},__NA_SPLIT_LAZY("part-009.lua", 149340, 150007, 0, "NA-split/common/part-009.lua:4678"))

cmd.add({"ifundone","ifnotdone","ifnew"},{"ifundone <command> [arguments]","Runs a command only if that exact command has not been done this session"},__NA_SPLIT_LAZY("part-009.lua", 150164, 150885, 0, "NA-split/common/part-009.lua:4701"),true)

cmd.add({"commandloop", "cmdloop"}, {"commandloop <command> {arguments} (cmdloop)", "Run a command on loop"}, function(...)
	const args = {...}
	const commandName = args[1]
	table.remove(args, 1)

	if not commandName then
		DoNotif("Command name is required.",3)
		return
	end

	cmd.loop(commandName, args)
end,true)

cmd.add({"stoploop", "uncmdloop", "sloop", "stopl"}, {"stoploop", "Stop a running loop"}, function()
	cmd.stopLoop()
end)

cmd.add({"scripthub","hub"},{"scripthub (hub)","Open the built-in Script Hub using RScripts, RoScripts, RobloxScripts, HaxHell, and ScriptBlox"},function()
	if NAmanage.ScriptHub_Toggle then
		NAmanage.ScriptHub_Toggle()
	else
		DoNotif("Script Hub UI unavailable.", 3, "Script Hub")
	end
end)

cmd.add({"gamescripts", "supportedscripts", "gamesupport"}, {"gamescripts [refresh/on/off] (supportedscripts, gamesupport)", "Show scripts listed for the current game"}, __NA_SPLIT_LAZY("part-009.lua", 151827, 152403, 0, "NA-split/common/part-009.lua:4753"))

scaleFrame = nil
cmd.add({"uiscale", "uscale", "guiscale", "gscale"}, {"uiscale (uscale)", "Adjust the scale of the "..adminName.." UI"}, __NA_SPLIT_LAZY("part-009.lua", 152548, 163158, 0, "NA-split/common/part-009.lua:4770"))

cmd.add({"prefix"}, {"prefix <symbol>", "Changes the admin prefix"}, __NA_SPLIT_LAZY("part-009.lua", 163233, 164056, 0, "NA-split/common/part-009.lua:5101"), true)

cmd.add({"saveprefix"}, {"saveprefix <symbol>", "Saves the prefix to a file and applies it"}, __NA_SPLIT_LAZY("part-009.lua", 164162, 165151, 0, "NA-split/common/part-009.lua:5122"), true)

--[ UTILITY ]--

cmd.add({"chatlogs","clogs"},{"chatlogs (clogs)","Open the chat logs"},function()
	NAgui.chatlogs()
end)
cmd.add({"music","musicplayer","songplayer"},{"music (musicplayer)","Open the NA music player"},function()
	if NAmanage and NAmanage.MusicWindow_Open then
		NAmanage.MusicWindow_Open()
	else
		DoNotif("Music player UI unavailable.", 3, "Music")
	end
end)


cmd.add({"gotocampos","tocampos","tcp"},{"gotocampos (tocampos,tcp)","Teleports you to your camera position works with free cam but freezes you"},function()
	const player=Services.Players.LocalPlayer
	function teleportPlayer()
		const character=player.Character or player.CharacterAdded:wait(1)
		const camera=Services.Workspace.CurrentCamera
		const cameraPosition=camera.CFrame.Position
		NAmanage.UG_pivotModel(character, CFrame.new(cameraPosition))
	end
	const camera=Services.Workspace.CurrentCamera
	repeat Wait() until camera.CFrame~=CFrame.new()

	teleportPlayer()
end)

cmd.add({"teleportgui","tpui","universeviewer","uviewer"},{"teleportgui","Open the universe subplace and public-server viewer"},function()
	if NAmanage.SubplaceViewer_Toggle then
		NAmanage.SubplaceViewer_Toggle()
	else
		DoNotif("Subplace Viewer UI unavailable.", 3, "Subplace Viewer")
	end
end)

cmd.add({"imagescanner","imgscanner","imgscan","imgs","images"},{"imagescanner","Gives an UI that grabs all images on the game"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/ImageScanner.lua");
end)

cmd.add({"audiologger","alogger","audiol","alog","al"},{"audiologger","Gives an UI that grabs all audios on the game"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/AudioLogger.luau");
end)

cmd.add({"serverremotespy","srs","sremotespy"},{"serverremotespy (srs,sremotespy)","Gives an UI that logs all the remotes being called from the server (thanks SolSpy lol)"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/Server%20Spy.lua")
end)

NAmanage.RunSmokeRepo = NAmanage.RunSmokeRepo or __NA_SPLIT_LAZY("part-009.lua", 167260, 168466, 0, "NA-split/common/part-009.lua:5195")

cmd.add({"cig", "givecig", "cigarette"}, {"cig (givecig,cigarette)", "Gives a cigarette pack (client R6)"}, function()
	NAmanage.RunSmokeRepo("Cigs.lua")
end)

cmd.add({"cigar", "givecigar"}, {"cigar (givecigar)", "Gives a cigar (client R6)"}, function()
	NAmanage.RunSmokeRepo("cigar.lua")
end)

cmd.add({"pipe", "givepipe"}, {"pipe (givepipe)", "Gives a smoking pipe (client R6)"}, function()
	NAmanage.RunSmokeRepo("Pipe.lua")
end)

cmd.add({"discord", "invite", "support", "help"}, {"discord", "Copy an invite link"}, __NA_SPLIT_LAZY("part-009.lua", 169005, 169604, 0, "NA-split/common/part-009.lua:5241"))

clickflingUI = nil
clickflingEnabled = true

cmd.add({"clickfling","mousefling"},{"clickfling (mousefling)","Fling a player by clicking them"},__NA_SPLIT_LAZY("part-009.lua", 169756, 171399, 0, "NA-split/common/part-009.lua:5267"))

cmd.add({"unclickfling","unmousefling"},{"unclickfling (unmousefling)","disables clickfling"},function()
	clickflingEnabled = false
	if clickflingUI then clickflingUI:Destroy() end
	NAlib.disconnect("clickfling_mouse")
end)

NAStuff.NAundergroundState = NAStuff.NAundergroundState or {}
NAStuff.NA_UNDERGROUND_BIND_NAME = NAStuff.NA_UNDERGROUND_BIND_NAME
	or NAmanage.GetSessionActionName("UndergroundBind")
NAStuff.NA_UNDERGROUND_OFFSET = NAStuff.NA_UNDERGROUND_OFFSET or Vector3.new(0, -15, 0)
NAStuff.NA_UNDERGROUND_EXTERNAL_TELEPORT_DISTANCE = NAStuff.NA_UNDERGROUND_EXTERNAL_TELEPORT_DISTANCE or 4
NAStuff.NA_OFFSET_VISUALIZER_UPDATE_RATE = NAStuff.NA_OFFSET_VISUALIZER_UPDATE_RATE or (1 / 30)
NAStuff.NA_OFFSET_VISUALIZER_MESH_RATE = NAStuff.NA_OFFSET_VISUALIZER_MESH_RATE or 0.35
NAStuff.NA_OFFSET_VISUALIZER_PRUNE_RATE = NAStuff.NA_OFFSET_VISUALIZER_PRUNE_RATE or 0.75

NAStuff.ovOld = NAStuff.ovOld or {
	NA_OffsetPartBox = true,
	NA_OffsetVisualizer = true,
	NA_OffsetBeam = true,
	NA_OffsetBillboard = true,
	NA_OffsetMarkerAttachment = true,
	NA_OffsetRootAttachment = true,
	NA_OffsetCharacterVisualizer = true,
	NA_OffVis = true,
	NA_OffMdl = true,
	NA_OffHL = true,
	NA_OffPart = true,
}
NAStuff.ovOld[NAmanage.GetSessionInstanceName("OffsetFolder")] = true
NAStuff.ovOld[NAmanage.GetSessionInstanceName("OffsetModel")] = true
NAStuff.ovOld[NAmanage.GetSessionInstanceName("OffsetHighlight")] = true
NAStuff.ovOld[NAmanage.GetSessionInstanceName("OffsetPart")] = true

NAmanage.ovCfg = __NA_SPLIT_LAZY("part-009.lua", 172939, 173633, 0, "NA-split/common/part-009.lua:5348")

NAmanage.ovDsc = __NA_SPLIT_LAZY("part-009.lua", 173655, 174173, 0, "NA-split/common/part-009.lua:5370")

NAmanage.ovPartAdd = __NA_SPLIT_LAZY("part-009.lua", 174199, 174784, 0, "NA-split/common/part-009.lua:5398")

NAmanage.ovPartRem = __NA_SPLIT_LAZY("part-009.lua", 174810, 175728, 0, "NA-split/common/part-009.lua:5426")

NAmanage.ovTrack = __NA_SPLIT_LAZY("part-009.lua", 175752, 176775, 0, "NA-split/common/part-009.lua:5471")

NAmanage.ovSyncMesh = __NA_SPLIT_LAZY("part-009.lua", 176802, 177633, 0, "NA-split/common/part-009.lua:5511")

NAmanage.ovClr = function(st)
	if type(st) ~= "table" then
		return
	end
	NAmanage.ovDsc(st)
	if type(st.ovMap) == "table" then
		for _, v in st.ovMap do
			if v then
				pcall(function() v:Destroy() end)
			end
		end
	end
	if st.ovFld and st.ovFld.Parent then
		pcall(function() st.ovFld:Destroy() end)
	end
	st.ovFld = nil
	st.ovMdl = nil
	st.ovMap = nil
	st.ovHL = nil
	st.ovPropCache = nil
	st.ovMvP = nil
	st.ovMvC = nil
	st.ovMvN = nil
end

NAmanage.ovNamePrefix = function(st)
	if type(st) == "table" and type(st.ovPrefix) == "string" and st.ovPrefix ~= "" then
		return st.ovPrefix
	end
	return "Offset"
end

function ovScopedName(st, suffix)
	return NAmanage.GetSessionInstanceName(NAmanage.ovNamePrefix(st)..tostring(suffix or ""))
end

NAmanage.ovPrg = __NA_SPLIT_LAZY("part-009.lua", 178438, 179003, 0, "NA-split/common/part-009.lua:5579")

NAmanage.ovEns = __NA_SPLIT_LAZY("part-009.lua", 179025, 180173, 0, "NA-split/common/part-009.lua:5600")

NAmanage.ovMk = __NA_SPLIT_LAZY("part-009.lua", 180194, 181023, 0, "NA-split/common/part-009.lua:5651")

NAmanage.ovUpd = __NA_SPLIT_LAZY("part-009.lua", 181045, 185384, 0, "NA-split/common/part-009.lua:5689")

NAmanage.ovLive = __NA_SPLIT_LAZY("part-009.lua", 185407, 186368, 0, "NA-split/common/part-009.lua:5876")

if Services.RunService and Services.RunService.UnbindFromRenderStep then
	pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, NAStuff.NA_UNDERGROUND_BIND_NAME)
end
do
	const st = NAStuff.NAundergroundState
	if st.heartbeatConnection then
		pcall(function() st.heartbeatConnection:Disconnect() end)
	end
	NAmanage.ovClr(st)
	NAmanage.ovPrg()
	st.ovPruned = true
	st.Underground = false
	st.UndergroundBind = false
	st.UndergroundCurrent = nil
	st.UndergroundServerCFrame = nil
	st.UndergroundTransform = nil
	st.UndergroundMirrorGround = nil
	st.UndergroundOffsetActive = nil
	st.UndergroundUpsideDown = nil
	st.UndergroundResolvedOffset = nil
	st.PendingTranslation = nil
	st.heartbeatConnection = nil
end

NAStuff.NA_UNDERGROUND_IDENTITY_CFRAME = NAStuff.NA_UNDERGROUND_IDENTITY_CFRAME or CFrame.new()
NAStuff.NA_UNDERGROUND_UPSIDEDOWN_CFRAME = NAStuff.NA_UNDERGROUND_UPSIDEDOWN_CFRAME
	or (CFrame.Angles(math.rad(180), 0, 0) * CFrame.Angles(0, math.rad(180), 0))
NAStuff.NA_UNDERGROUND_MIRROR_RAY_DISTANCE = NAStuff.NA_UNDERGROUND_MIRROR_RAY_DISTANCE or 2048
NAStuff.NA_UNDERGROUND_MIRROR_FALLBACK_OFFSET = NAStuff.NA_UNDERGROUND_MIRROR_FALLBACK_OFFSET or Vector3.new(0, -15, 0)
NAStuff.OffsetRotationPresetOrder = NAStuff.OffsetRotationPresetOrder or {
	"Custom",
	"Normal",
	"Lay Forward",
	"Lay Backward",
	"Lay Left",
	"Lay Right",
	"Face Backward",
	"Upside Down",
}
NAStuff.OffsetRotationPresets = NAStuff.OffsetRotationPresets or {
	Normal = Vector3.new(0, 0, 0);
	["Lay Forward"] = Vector3.new(90, 0, 0);
	["Lay Backward"] = Vector3.new(-90, 0, 0);
	["Lay Left"] = Vector3.new(0, 0, 90);
	["Lay Right"] = Vector3.new(0, 0, -90);
	["Face Backward"] = Vector3.new(0, 180, 0);
	["Upside Down"] = Vector3.new(180, 180, 0);
}

NAmanage.UG_getCustomization = __NA_SPLIT_LAZY("part-009.lua", 188202, 188758, 0, "NA-split/common/part-009.lua:5966")

NAmanage.UG_saveCustomization = function()
	const cfg = NAmanage.UG_getCustomization()
	NAStuff.OffsetCustomization = NAmanage.NASettingsSet("offsetCustomization", cfg) or cfg
	return NAStuff.OffsetCustomization
end

NAmanage.UG_getConfiguredOffset = function()
	const cfg = NAmanage.UG_getCustomization()
	return Vector3.new(cfg.positionX, cfg.positionY, cfg.positionZ)
end

NAmanage.UG_getConfiguredRotation = function()
	const cfg = NAmanage.UG_getCustomization()
	return Vector3.new(cfg.rotationX, cfg.rotationY, cfg.rotationZ)
end

NAmanage.UG_syncCustomizationUI = __NA_SPLIT_LAZY("part-009.lua", 189350, 190139, 0, "NA-split/common/part-009.lua:5998")

NAmanage.UG_setConfiguredOffset = function(vec, syncUI)
	if typeof(vec) ~= "Vector3" then
		return NAmanage.UG_getConfiguredOffset()
	end
	const cfg = NAmanage.UG_getCustomization()
	cfg.positionX = vec.X
	cfg.positionY = vec.Y
	cfg.positionZ = vec.Z
	NAmanage.UG_saveCustomization()
	if syncUI ~= false then
		NAmanage.UG_syncCustomizationUI()
	end
	return Vector3.new(cfg.positionX, cfg.positionY, cfg.positionZ)
end

NAmanage.UG_setConfiguredRotation = __NA_SPLIT_LAZY("part-009.lua", 190615, 191134, 0, "NA-split/common/part-009.lua:6028")

NAmanage.UG_refreshTransform = __NA_SPLIT_LAZY("part-009.lua", 191170, 191887, 0, "NA-split/common/part-009.lua:6044")

NAmanage.UG_applyCustomization = __NA_SPLIT_LAZY("part-009.lua", 191925, 192530, 0, "NA-split/common/part-009.lua:6065")

NAmanage.UG_setCustomizationValue = __NA_SPLIT_LAZY("part-009.lua", 192571, 193245, 0, "NA-split/common/part-009.lua:6086")

NAmanage.UG_applyRotationPreset = __NA_SPLIT_LAZY("part-009.lua", 193284, 193832, 0, "NA-split/common/part-009.lua:6106")

NAmanage.UG_enableConfiguredOffset = __NA_SPLIT_LAZY("part-009.lua", 193874, 194445, 0, "NA-split/common/part-009.lua:6126")

NAmanage.UG_hasOffset = function(vec)
	return typeof(vec) == "Vector3" and vec.Magnitude > 0.0001
end

NAmanage.UG_getTransform = function(state)
	const transform = state and state.UndergroundTransform
	if typeof(transform) == "CFrame" then
		return transform
	end
	return NAStuff.NA_UNDERGROUND_IDENTITY_CFRAME
end

NAmanage.UG_hasTransform = function(state)
	return NAmanage.UG_getTransform(state) ~= NAStuff.NA_UNDERGROUND_IDENTITY_CFRAME
end

NAmanage.UG_updateVisualizer = __NA_SPLIT_LAZY("part-009.lua", 194944, 195508, 0, "NA-split/common/part-009.lua:6160")

NAmanage.UG_fetchCharPieces = function()
	const chr = getChar()
	if not chr then
		return nil, nil, nil
	end
	const hum = getHum()
	local root = getRoot(chr)
	if not root then
		for _, part in chr:GetChildren() do
			if part:IsA("BasePart") then
				root = part
				break
			end
		end
	end
	return chr, root, hum
end

NAmanage.UG_activeState = function()
	const st = NAStuff and NAStuff.NAundergroundState
	if type(st) == "table" and st.Underground == true then
		return st
	end
	return nil
end

NAmanage.UG_clientCFrame = __NA_SPLIT_LAZY("part-009.lua", 196062, 196623, 0, "NA-split/common/part-009.lua:6200")

NAmanage.UG_clientPosition = function(root, fallback)
	const cf = NAmanage.UG_clientCFrame and NAmanage.UG_clientCFrame(root) or nil
	if typeof(cf) == "CFrame" then
		return cf.Position
	end
	if typeof(fallback) == "Vector3" then
		return fallback
	end
	return root and root.Position or nil
end

NAmanage.UG_setClientCFrame = __NA_SPLIT_LAZY("part-009.lua", 196965, 197742, 0, "NA-split/common/part-009.lua:6233")

NAmanage.UG_isLocalObject = function(obj)
	if typeof(obj) ~= "Instance" then
		return false
	end
	const chr = getChar and getChar() or nil
	if not chr then
		return false
	end
	return obj == chr or obj:IsDescendantOf(chr)
end

NAmanage.UG_isLocalRoot = function(root)
	if typeof(root) ~= "Instance" then
		return false
	end
	const chr = getChar and getChar() or nil
	if not chr then
		return false
	end
	const liveRoot = getRoot and getRoot(chr) or nil
	return root == liveRoot or root:IsDescendantOf(chr)
end

NAmanage.UG_rootForModel = function(model)
	if typeof(model) ~= "Instance" then
		return nil
	end
	const chr = getChar and getChar() or nil
	if chr and (model == chr or model:IsDescendantOf(chr)) then
		return getRoot and getRoot(chr) or nil
	end
	if model:IsA("BasePart") then
		return model
	end
	return getRoot and getRoot(model) or model:FindFirstChildWhichIsA("BasePart", true)
end

NAmanage.UG_setRootCFrame = function(root, cf)
	if typeof(cf) ~= "CFrame" then
		return false
	end
	if NAmanage.UG_activeState and NAmanage.UG_activeState() and NAmanage.UG_isLocalRoot(root) then
		return NAmanage.UG_setClientCFrame(root, cf)
	end
	if root then
		const ok = pcall(function()
			root.CFrame = cf
		end)
		return ok
	end
	return false
end

NAmanage.UG_pivotModel = __NA_SPLIT_LAZY("part-009.lua", 199079, 199633, 0, "NA-split/common/part-009.lua:6313")

NAmanage.UG_raycastDown = function(origin)
	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	const filter = {}
	const chr = getChar()
	if chr then
		Insert(filter, chr)
	end
	params.FilterDescendantsInstances = filter
	return Services.Workspace:Raycast(origin, Vector3.new(0, -NAStuff.NA_UNDERGROUND_MIRROR_RAY_DISTANCE, 0), params)
end

NAmanage.UG_getActiveOffset = __NA_SPLIT_LAZY("part-009.lua", 200057, 200802, 0, "NA-split/common/part-009.lua:6345")
