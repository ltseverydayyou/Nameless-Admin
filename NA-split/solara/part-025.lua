originalIO.naTransLatooor=__NA_SPLIT_LAZY("part-025.lua", 27, 59266, 0, "NA-split/common/part-025.lua:1")
originalIO.naTransLatooor()

do
	const function bind(name, index, choices, defaults, needArgs)
		const data = cmds.Commands[name] or cmds.Aliases[name]
		if not data then return end
		data[4] = data[4] or {}
		data[4].keyPreset = { index = index, choices = choices, defaults = defaults, needArgs = needArgs }
	end
	const function enumChoices(name, extra)
		return function()
			const values = table.clone(extra or {})
			for _, item in Enum[name]:GetEnumItems() do Insert(values, item.Name) end
			return values
		end
	end
	const function toolParts()
		const char, bp = getChar(), getBp()
		const tool = char and char:FindFirstChildOfClass("Tool") or bp and bp:FindFirstChildOfClass("Tool")
		const values, seen = {}, {}
		if tool then
			for _, part in NAmanage.QueryDescendants(tool, "BasePart") do
				if not seen[part.Name] then
					seen[part.Name] = true
					Insert(values, part.Name)
				end
			end
		end
		if #values == 0 then Insert(values, "Handle") end
		table.sort(values)
		return values
	end
	const function bodyParts(args)
		const values = { "All", "Head", "HumanoidRootPart", "Torso", "UpperTorso", "LowerTorso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
		const seen = {}
		for _, value in values do seen[value] = true end
		for _, target in getPlr(args[2]) do
			const char = typeof(target) == "Instance" and target:IsA("Model") and target or getPlrChar(target)
			if char then
				for _, part in char:GetChildren() do
					if part:IsA("BasePart") and not seen[part.Name] then
						seen[part.Name] = true
						Insert(values, part.Name)
					end
				end
			end
		end
		return values
	end
	const function reachSize(args)
		if args[2] == nil or args[2] == "" then args[2] = "15" end
	end
	bind("hitbox", 4, bodyParts, function(args)
		if args[3] == nil or args[3] == "" then args[3] = tostring(NAmanage.GetHitboxOpts().size or 10) end
	end, true)
	bind("reach", 3, toolParts, reachSize)
	bind("boxreach", 3, toolParts, reachSize)
	for _, name in { "reverb", "forcereverb" } do bind(name, 2, enumChoices("ReverbType")) end
	for _, name in { "cam", "forcecam" } do bind(name, 2, enumChoices("CameraType")) end
	for _, name in { "enable", "disable" } do bind(name, 2, enumChoices("CoreGuiType", { "Shiftlock", "Reset" })) end
	bind("quality", 2, enumChoices("QualityLevel"))
	bind("lighting", 2, enumChoices("Technology"))
	bind("material", 2, enumChoices("Material"))
	bind("screenorientation", 2, enumChoices("ScreenOrientation", { "Default" }))
	for _, name in { "antikick", "antiteleport" } do
		bind(name, 2, { { value = "success", label = "Fake Success" }, { value = "error", label = "Error" } })
	end
	bind("antitouch", 2, { "remove", "cantouch", "advanced" })
	bind("godmode", 2, { "strong", "hooking", "alt", "off" })
	bind("console", 2, { { value = "roblox", label = "Roblox Console" }, { value = "custom", label = "Custom Console" } })
	bind("tptool", 2, { { value = "ui", label = "UI Buttons" }, { value = "tools", label = "Backpack Tools" } })
end

NAmanage.CommandKeybindsAdd=__NA_SPLIT_LAZY("part-025.lua", 62538, 64410, 0, "NA-split/common/part-025.lua:1979")

NAmanage.CommandKeybindsRemove=__NA_SPLIT_LAZY("part-025.lua", 64446, 65987, 0, "NA-split/common/part-025.lua:2040")

NAmanage.CommandKeybindsList=__NA_SPLIT_LAZY("part-025.lua", 66021, 67400, 0, "NA-split/common/part-025.lua:2090")

NAmanage.CommandKeybindsUIInit=__NA_SPLIT_LAZY("part-025.lua", 67436, 74837, 0, "NA-split/common/part-025.lua:2133")

NAmanage.CommandKeybindsRefreshScroll=__NA_SPLIT_LAZY("part-025.lua", 74880, 75788, 0, "NA-split/common/part-025.lua:2325")

NAmanage.CommandKeybindsUpdateToggleLayout=__NA_SPLIT_LAZY("part-025.lua", 75836, 77335, 0, "NA-split/common/part-025.lua:2353")

NAmanage.CommandKeybindsUIRefresh=__NA_SPLIT_LAZY("part-025.lua", 77374, 86369, 0, "NA-split/common/part-025.lua:2399")

NAmanage.CommandKeybindsUIWire=__NA_SPLIT_LAZY("part-025.lua", 86405, 93708, 0, "NA-split/common/part-025.lua:2662")

--[[ CHAT TO USE COMMANDS ]]--
NAmanage.formatLogPlayerName=function(plr, opts)
	opts = type(opts) == "table" and opts or {}
	local baseName = nameChecker(plr)
	if opts.useDisplayName == false then
		baseName = "@"..tostring((plr and plr.Name) or "Unknown")
	end
	if opts.showUserId == true then
		baseName = baseName.." [UserId: "..tostring((plr and plr.UserId) or "Unknown").."]"
	end
	return baseName
end

NAmanage.bindToChat=__NA_SPLIT_LAZY("part-025.lua", 94155, 100136, 0, "NA-split/common/part-025.lua:2920")

NAmanage.bindToDevConsole = __NA_SPLIT_LAZY("part-025.lua", 100169, 128380, 0, "NA-split/common/part-025.lua:3103");

--[[function NAUISCALEUPD()
	if not Workspace.CurrentCamera then return end

	screenHeight = Workspace.CurrentCamera.ViewportSize.Y
	baseHeight = 720
	AUTOSCALER.Scale = math.clamp(screenHeight / baseHeight, 0.75, 1.25)
end]]

NAStuff.logClrs=NAStuff.logClrs or {
	GREEN   = "#00FF00";
	WHITE   = "#FFFFFF";
	RED     = "#FF0000";
}

NAStuff.binderKillerTags = NAStuff.binderKillerTags or {
	"creator",
	"Creator",
	"creatorPlayer",
	"creatorTag",
	"killer",
	"Killer",
	"attacker",
	"Attacker",
	"DamageOwner",
	"DamageTag",
	"LastDamager",
	"lastDamager",
}

originalIO.binderResolvePlayerFromValue=__NA_SPLIT_LAZY("part-025.lua", 129015, 129535, 0, "NA-split/common/part-025.lua:3929")

originalIO.binderFindPlayerInTag=__NA_SPLIT_LAZY("part-025.lua", 129573, 130444, 0, "NA-split/common/part-025.lua:3950")

originalIO.binderFindKiller=function(humanoid)
	if not humanoid then
		return nil
	end
	for _, name in NAStuff.binderKillerTags do
		const tag = humanoid:FindFirstChild(name)
		const killer = originalIO.binderFindPlayerInTag(tag)
		if killer then
			return killer
		end
	end
	for _, child in humanoid:GetChildren() do
		const killer = originalIO.binderFindPlayerInTag(child)
		if killer then
			return killer
		end
	end
	return nil
end

originalIO.binderAttachHumanoidListeners=__NA_SPLIT_LAZY("part-025.lua", 130947, 135251, 0, "NA-split/common/part-025.lua:4003")

originalIO.binderAttachToolListeners=__NA_SPLIT_LAZY("part-025.lua", 135293, 137681, 0, "NA-split/common/part-025.lua:4174")

originalIO.binderSetupCharacter=__NA_SPLIT_LAZY("part-025.lua", 137718, 138988, 0, "NA-split/common/part-025.lua:4270")

NAmanage.RefreshBinderHooks = function()
	if not Services.Players then
		return
	end
	if not NAmanage.BinderNeedsCharacterHooks() then
		return
	end
	for _, plr in __lt.cm("Players", "GetPlayers") do
		const char = plr and plr.Character
		if char then
			originalIO.binderSetupCharacter(plr, char)
		end
	end
end

originalIO.waitForCharacterReady=function(plr)
	if not plr then
		return nil
	end
	while plr.Parent do
		const char = plr.Character
		if char and NAmanage.IsValidESPModel(char, false) then
			return char
		end
		Wait(0.25)
	end
	return nil
end

NAmanage.lcKey = NAmanage.lcKey or function(prefix, plr)
	local id = "unknown"
	if plr then
		const uid = tonumber(plr.UserId)
		if uid and uid > 0 then
			id = tostring(uid)
		elseif plr.Name then
			id = tostring(plr.Name)
		end
	end
	return prefix.."_"..id
end

NAmanage._charAddHub = NAmanage._charAddHub or {
	q = {},
	pending = {},
	set = setmetatable({}, {
		__mode = "k"
	}),
	head = 1,
	tail = 0,
	busy = false,
	kick = false,
}

NAmanage._charAddRun = NAmanage._charAddRun or __NA_SPLIT_LAZY("part-025.lua", 140092, 141288, 0, "NA-split/common/part-025.lua:4374")

NAmanage.queueCharacterWork = NAmanage.queueCharacterWork or __NA_SPLIT_LAZY("part-025.lua", 141354, 142088, 0, "NA-split/common/part-025.lua:4426")

originalIO.setupPlayer=__NA_SPLIT_LAZY("part-025.lua", 142116, 144028, 0, "NA-split/common/part-025.lua:4463")

for _, plr in __lt.cm("Players", "GetPlayers") do
	originalIO.setupPlayer(plr, true)
	if plr.Character and NAmanage.BinderNeedsCharacterHooks() then
		NAmanage.queueCharacterWork(plr, plr.Character, false)
	end
end

NAlib.disconnect("playerLifecycle")
NAlib.connect("playerLifecycle", NAmanage.playersSub({
	added = function(plr)
		originalIO.setupPlayer(plr)
		if NAmanage.WebhookJoinLeave then
			NAmanage.WebhookJoinLeave(plr, "join")
		end
	end,
	removing = function(plr)
		NAlib.disconnect(NAmanage.lcKey("playerLifecycle_chat", plr))
		NAlib.disconnect(NAmanage.lcKey("playerLifecycle_char", plr))
		const charHub = NAmanage._charAddHub
		if type(charHub) == "table" then
			if type(charHub.pending) == "table" then
				charHub.pending[plr] = nil
			end
			if type(charHub.set) == "table" then
				charHub.set[plr] = nil
			end
		end
		NAmanage.ExecuteBindings("OnLeave", plr)
		NAmanage.ESP_Disconnect(plr)
		const suppressJoinLeave = NAStuff and NAStuff.StreamerModeEnabled == true
		if NAmanage.jlCfg.LeaveLog and not suppressJoinLeave then
			NAmanage.NotifyJoinLeave(plr, "Leave", "left")
		end
		if NAmanage.WebhookJoinLeave then
			NAmanage.WebhookJoinLeave(plr, "leave")
		end
	end,
}))

	SpawnCall(function()
		const HUI = NAlib.distinctHuiGrabber and NAlib.distinctHuiGrabber(Services.CoreGui) or nil;
	const iIdx = {
		click = NAmanage.ensureWeakTable(nil, "k");
		proxy = NAmanage.ensureWeakTable(nil, "k");
		touch = NAmanage.ensureWeakTable(nil, "k");
	};
	NAmanage._interactionIndexActive = NAmanage._interactionIndexActive == true;
	NAmanage._interactionIndexReady = NAmanage._interactionIndexReady == true;
	const function pruneI(kind)
		const list = InstancesTbl[kind];
		const idxMap = iIdx[kind];
		if type(list) ~= "table" or type(idxMap) ~= "table" then
			return;
		end;
		local write = 1;
		for read = 1, #list do
			const inst = list[read];
			const keep = NAmanage.isLiveInstance(inst) and not (HUI and inst:IsDescendantOf(HUI));
			if keep then
				list[write] = inst;
				idxMap[inst] = write;
				write += 1;
			elseif inst then
				idxMap[inst] = nil;
			end;
		end;
		for i = write, #list do
			list[i] = nil;
		end;
	end;
	NAmanage.pruneInteractionIndex = function()
		pruneI("click");
		pruneI("proxy");
		pruneI("touch");
	end;
	const function addI(kind, inst)
		const list = InstancesTbl[kind];
		const idxMap = iIdx[kind];
		if (not list) or (not idxMap) or idxMap[inst] then
			return;
		end;
		const idx = #list + 1;
		list[idx] = inst;
		idxMap[inst] = idx;
	end;
	const function remI(kind, inst)
		const list = InstancesTbl[kind];
		const idxMap = iIdx[kind];
		const idx = idxMap and idxMap[inst];
		if (not list) or (not idxMap) or (not idx) then
			return;
		end;
		const last = #list;
		const lastInst = list[last];
		list[last] = nil;
		if idx ~= last then
			list[idx] = lastInst;
			if lastInst then
				idxMap[lastInst] = idx;
			end;
		end;
		idxMap[inst] = nil;
	end;
	const function regI(inst)
		if not inst or (not inst.Parent) then
			return;
		end;
		if HUI and inst:IsDescendantOf(HUI) then
			return;
		end;
		if inst:IsA("ClickDetector") then
			addI("click", inst);
		elseif inst:IsA("ProximityPrompt") then
			addI("proxy", inst);
		elseif inst:IsA("TouchTransmitter") then
			addI("touch", inst);
		end;
	end;
	const function unregI(inst)
		if not inst then
			return;
		end;
		if inst:IsA("ClickDetector") then
			remI("click", inst);
		elseif inst:IsA("ProximityPrompt") then
			remI("proxy", inst);
		elseif inst:IsA("TouchTransmitter") then
			remI("touch", inst);
		end;
	end;
	const function isITgt(inst)
		if not inst then
			return false
		end
		const cn = inst.ClassName
		return cn == "ClickDetector" or cn == "ProximityPrompt" or cn == "TouchTransmitter"
	end;
	NAmanage.ensureInteractionIndex = function(opts)
		opts = type(opts) == "table" and opts or {};
		if NAmanage._interactionIndexReady == true and opts.force ~= true then
			return true;
		end;
		if opts.force == true then
			for _, kind in { "click", "proxy", "touch" } do
				InstancesTbl[kind] = {};
				iIdx[kind] = NAmanage.ensureWeakTable(nil, "k");
			end;
		end;
		NAmanage._interactionIndexActive = true;
		NAmanage._interactionIndexReady = true;
		NAmanage.ForEachWorkspaceYield(function(inst)
			if isITgt(inst) then
				regI(inst);
			end;
		end, {
			yieldEvery = tonumber(opts.yieldEvery) or 160;
			delayTime = tonumber(opts.delayTime) or 0;
		});
		NAmanage.pruneInteractionIndex();
		return true;
	end;
	const bulkAddRoots = NAmanage.ensureWeakTable(nil, "k");
	const function scanNow(root, fn, onDone)
		if not root or (not fn) then
			return;
		end;
		const q = { root };
		local qi = 1;
		local qn = 1;
		Spawn(function()
			while qi <= qn do
				local budget, waitDelay = NAmanage._evtHubBudget(64, {
					delay = 0,
					ldSc = 0.25,
					ldDel = 0.012,
				});
				while budget > 0 and qi <= qn do
					const inst = q[qi];
					q[qi] = nil;
					qi += 1;
					if inst and (inst == root or inst.Parent) then
						fn(inst);
						local ok, children = pcall(inst.GetChildren, inst);
						if ok and type(children) == "table" then
							for i = 1, #children do
								qn += 1;
								q[qn] = children[i];
							end;
						end;
					end;
					budget -= 1;
				end;
				if qi <= qn then
					if waitDelay > 0 then
						Wait(waitDelay);
					else
						Wait();
					end;
				end;
			end;
			if type(onDone) == "function" then
				pcall(onDone);
			end;
		end);
	end;
	const function runWsH(kind, inst)
		const handlers = (kind == "added") and InstancesTbl.wsAdd or InstancesTbl.wsRem;
		if type(handlers) ~= "table" then
			return;
		end;
		const gateKind = (kind == "added") and "add" or "rem"
		for key, fn in handlers do
			if type(fn) == "function" and (not NAmanage._wsHPasses or NAmanage._wsHPasses(gateKind, key, inst)) then
				pcall(fn, inst);
			end;
		end;
	end;
	const function enqueueDesc(inst, interactState, wsAddFlag, wsRemFlag)
		if not (inst and typeof(inst) == "Instance") then
			return;
		end;
		if interactState ~= nil and isITgt(inst) then
			if interactState then
				regI(inst);
			else
				unregI(inst);
			end;
		end;
		if wsAddFlag == true and NAmanage.hasWsH("add", inst) then
			runWsH("added", inst);
		end;
		if wsRemFlag == true and NAmanage.hasWsH("rem", inst) then
			runWsH("removing", inst);
		end;
	end;
	const function hasBulkAddRoot(inst)
		const RawWorkspace = __lt.gs("Workspace")
		local parent = inst and inst.Parent;
		while parent and parent ~= RawWorkspace do
			if bulkAddRoots[parent] then
				return true;
			end;
			parent = parent.Parent;
		end;
		return false;
	end;
	const function shouldBulkAddScan(inst, interactState, wsAddFlag, wsRemFlag)
		if wsRemFlag == true then
			return false;
		end;
		if not (interactState ~= nil or wsAddFlag == true) then
			return false;
		end;
		if not (inst and inst.Parent) then
			return false;
		end;
		if not (inst:IsA("Model") or inst:IsA("Folder")) then
			return false;
		end;
		local ok, children = pcall(inst.GetChildren, inst);
		return ok and children and #children > 0;
	end;
	const function handleDesc(inst, interactState, wsAddFlag, wsRemFlag)
		if not (inst and typeof(inst) == "Instance") then
			return;
		end;
		if shouldBulkAddScan(inst, interactState, wsAddFlag, wsRemFlag) then
			if hasBulkAddRoot(inst) then
				return;
			end;
			bulkAddRoots[inst] = true;
			scanNow(inst, function(desc)
				enqueueDesc(desc, interactState, wsAddFlag, wsRemFlag);
			end, function()
				bulkAddRoots[inst] = nil;
			end);
			return;
		end;
		if wsRemFlag ~= true and hasBulkAddRoot(inst) then
			return;
		end;
		enqueueDesc(inst, interactState, wsAddFlag, wsRemFlag);
	end;
	NAlib.disconnect("NA_InteractAdded");
	NAlib.connect("NA_InteractAdded", NAmanage.wsSub({
		added = function(inst)
			handleDesc(inst, NAmanage._interactionIndexActive == true and true or nil, true, nil);
		end,
		filterAdded = function(inst)
			if NAmanage.hasWsH("add", inst) then
				return true
			end
			return NAmanage._interactionIndexActive == true and isITgt(inst)
		end,
	}));
	NAlib.disconnect("NA_InteractRemoved");
	NAlib.connect("NA_InteractRemoved", NAmanage.wsSub({
		removing = function(inst)
			handleDesc(inst, NAmanage._interactionIndexActive == true and false or nil, nil, true);
		end,
		filterRemoving = function(inst)
			if NAmanage.hasWsH("rem", inst) then
				return true
			end
			return NAmanage._interactionIndexActive == true and isITgt(inst)
		end,
	}));
end);

SpawnCall(function()
	const fbHumCons = {}
	const token = NAmanage._runToken
	const function clrFbHum()
		NAlib.disconnect("flashback_character")
		for i = 1, #fbHumCons do
			const con = fbHumCons[i]
			if con then
				pcall(function()
					con:Disconnect()
				end)
				fbHumCons[i] = nil
			end
		end
	end

	NAmanage.RegisterUnloadCleanup("flashback_character", clrFbHum)

	const function saveFb(c, fallback)
		const root = c and getRoot(c)
		const cf = root and (NAmanage.UG_clientCFrame(root) or root.CFrame) or fallback
		if cf then
			deathCFrame = cf
			NAStuff.fba_cf = cf
		end
	end

	const function setupFLASHBACK(c)
		if not c then return end
		clrFbHum()
		local hum = c:FindFirstChildOfClass("Humanoid")
		if not hum then
			local okWait, waited = pcall(function()
				return c:WaitForChild("Humanoid", 3)
			end)
			if okWait then
				hum = waited
			end
		end
		if not hum or not NAmanage.IsActiveRun(token) then
			return
		end
		local lastSafe = 0
		const safeSampleInterval = 0.35
		fbHumCons[#fbHumCons + 1] = NAlib.connect("flashback_character", Services.RunService.Heartbeat:Connect(function()
			const now = os.clock()
			if now - lastSafe < safeSampleInterval then
				return
			end
			lastSafe = now
			if not c.Parent or hum.Health <= 0 then
				return
			end
			const root = getRoot(c)
			if NAmanage.fbaSafe and NAmanage.fbaSafe(root, hum, c) then
				NAStuff.fba_safe = NAmanage.UG_clientCFrame(root) or root.CFrame
			end
		end))
		fbHumCons[#fbHumCons + 1] = NAlib.connect("flashback_character", hum.HealthChanged:Connect(function(hp)
			if tonumber(hp) and hp <= 0 then
				saveFb(c, NAStuff.fba_safe)
			end
		end))
		fbHumCons[#fbHumCons + 1] = NAlib.connect("flashback_character", NAmanage.ConnectHumanoidDeath(hum, function()
			saveFb(c, NAStuff.fba_cf or NAStuff.fba_safe)
			NAmanage._persist.lastMode=NAmanage._state and NAmanage._state.mode or "none"
			NAmanage._persist.wasFlying=(FLYING==true)
			if FLYING then
				NAmanage.pauseCurrent()
			end
			NAmanage._clearPhysics(true)
			NAmanage._persist.resumeAfterSpawn=false
		end))
	end

	NAlib.disconnect("flashback_char_added")
	NAlib.connect("flashback_char_added", LocalPlayer.CharacterAdded:Connect(function(c)
		setupFLASHBACK(c)
		if not NAmanage.IsActiveRun(token) then return end
		NAmanage.ExecuteBindings("OnSpawn", LocalPlayer, c)
		if NAmanage.abQueue then
			NAmanage.abQueue(c)
		end

		NAmanage.connectFlyKey()
		NAmanage.connectVFlyKey()
		NAmanage.connectCFlyKey()
		NAmanage.connectTFlyKey()
		NAmanage.connectTPFlyKey()
		NAmanage.startWatcher()

		SpawnCall(function()
			if not NAmanage._persist or NAmanage._persist.resumeAfterSpawn then
				return
			end
			if not NAmanage._persist.wasFlying then
				return
			end
			const desired=NAmanage._persist.lastMode
			if not desired or desired=="none" then
				NAmanage._persist.wasFlying=false
				return
			end
			if not NAmanage._modeEnabled(desired) then
				NAmanage._persist.wasFlying=false
				return
			end
			local elapsed=0
			while elapsed<5 and (not getChar() or not getRoot(getChar()) or not getHum()) do
				elapsed+=(Wait() or 0.03)
			end
			if not getChar() or not getRoot(getChar()) or not getHum() then
				return
			end
			NAmanage._clearPhysics(true)
			NAmanage._applyMode(desired,true)
			NAmanage._persist.wasFlying=false
		end)
	end))

	NAlib.disconnect("flashback_char_removing")
	NAlib.connect("flashback_char_removing", LocalPlayer.CharacterRemoving:Connect(function()
		clrFbHum()
	end))

	if LocalPlayer.Character then
		setupFLASHBACK(LocalPlayer.Character)
		if NAmanage.abQueue then
			NAmanage.abQueue(LocalPlayer.Character)
		end
	end

	NAmanage.startWatcher()
end)

do
	NAStuff.dTick = NAStuff.dTick or 0
	NAlib.disconnect("NA_MouseDesc")
	if mouse and NAUIMANAGER and NAUIMANAGER.description then
		const desc = NAUIMANAGER.description
		local lastDescText = desc.Text or ""
		local lastDescX = nil
		local lastDescY = nil
		NAlib.connect("NA_MouseDesc", NAmanage.mouseMoveSub(mouse, {
			minInterval = 0.016,
			minDelta = 1,
			fn = function(x, y, now)
			if not desc.Visible then
				return
			end
			x = tonumber(x) or mouse.X or 0
			y = tonumber(y) or mouse.Y or 0
			if x ~= lastDescX or y ~= lastDescY then
				desc.Position = UDim2.fromOffset(x, y)
				lastDescX = x
				lastDescY = y
			end
			now = tonumber(now) or os.clock()
			const textNow = desc.Text or ""
			if textNow ~= lastDescText or now - NAStuff.dTick > 0.12 then
				lastDescText = textNow
				NAStuff.dTick = now
				const sz = NAgui.txtSize(desc, 200, 100)
				desc.Size = UDim2.new(0, sz.X, 0, sz.Y)
			end
		end,
		}))
	end
end

NAgui.badPfx=function(prefix)
	if type(prefix) ~= "string" then
		return true
	end
	local okLen, prefixLen = pcall(utf8.len, prefix)
	if not okLen or prefixLen ~= 1 then
		return true
	end
	return prefix:match("[%w]")
		or prefix:match("[%[%]%(%)%*%^%$%%{}<>]")
		or prefix:match("&amp;")
		or prefix:match("&lt;")
		or prefix:match("&gt;")
		or prefix:match("&quot;")
		or prefix:match("&#x27;")
		or prefix:match("&#x60;")
end

do
	NAStuff.pfTick = NAStuff.pfTick or 0
	NAStuff.canvasTick = NAStuff.canvasTick or 0
	NAStuff.memCleanTick = NAStuff.memCleanTick or 0
	NAStuff.pfxCache = NAStuff.pfxCache or {
		value = nil;
		invalid = nil;
	}
	const function isFrameVisible(frame)
		local node = frame
		while node do
			local okVisible, visible = pcall(function()
				return node.Visible
			end)
			if okVisible and visible == false then
				return false
			end
			node = node.Parent
			if node == nil or node == NAStuff.NASCREENGUI then
				break
			end
		end
		return true
	end
	local canvasFrames = {}
	local canvasIndex = 1
	const function rebuildCanvasFrames()
		canvasFrames = {}
		if NAUIMANAGER then
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.chatLogs
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.NAconsoleLogs
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.commandsList
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.SettingsList
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.WaypointList
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.BindersList
			canvasFrames[#canvasFrames + 1] = NAUIMANAGER.PluginsList
		end
	end
	const function updateNextCanvas(scale)
		if #canvasFrames == 0 then
			rebuildCanvasFrames()
		end
		const total = #canvasFrames
		if total == 0 then
			return
		end
		if canvasIndex > total then
			canvasIndex = 1
		end
		const frame = canvasFrames[canvasIndex]
		canvasIndex += 1
		if frame and frame.Parent and isFrameVisible(frame) and not (NAmanage.GetAttr and NAmanage.GetAttr(frame, "NAManualCanvasSize") == true) then
			updateCanvasSize(frame, scale)
		end
	end
	NAlib.disconnect("NA_RenderStepMain")
	const mainLoopToken = (tonumber(NAStuff._mainLoopToken) or 0) + 1
	NAStuff._mainLoopToken = mainLoopToken
	const watcher = {
		Connected = true,
	}
	function watcher:Disconnect()
		if not self.Connected then
			return
		end
		self.Connected = false
		if NAStuff and NAStuff._mainLoopToken == mainLoopToken then
			NAStuff._mainLoopToken = mainLoopToken + 1
		end
	end
	NAlib.connect("NA_RenderStepMain", watcher)
	Spawn(function()
		local nextCanvasAt = 0
		local nextMemAt = 0
		local nextPrefixAt = 0
		local maintenancePhase = 0
		while watcher.Connected and NAStuff and NAStuff._mainLoopToken == mainLoopToken do
			const now = os.clock()
			const uiVisible = NAStuff and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI.Parent and NAStuff.NASCREENGUI.Enabled ~= false
			const canvasInterval = uiVisible and 0.22 or 1.2
			const prefixInterval = uiVisible and 0.75 or 1.6

			if now >= nextCanvasAt then
				nextCanvasAt = now + canvasInterval
				if NAUIMANAGER then
					const s = NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or 1
					updateNextCanvas(s)
				end
			end

			if now >= nextMemAt then
				nextMemAt = now + 2.5
				maintenancePhase = (maintenancePhase % 4) + 1
				if maintenancePhase == 1 then
					if NAgui and type(NAgui.pruneRegisteredStrokes) == "function" then
						pcall(NAgui.pruneRegisteredStrokes, false)
					end
					if NAmanage and type(NAmanage.prnAllCon) == "function" then
						pcall(NAmanage.prnAllCon, 128)
					end
				elseif maintenancePhase == 2 then
					if NAmanage and type(NAmanage.wsReleaseCacheIfIdle) == "function" then
						pcall(NAmanage.wsReleaseCacheIfIdle)
					end
					if NAmanage and type(NAmanage.pruneBlockedRemoteState) == "function" then
						pcall(NAmanage.pruneBlockedRemoteState)
					end
				elseif maintenancePhase == 3 then
					if NAmanage and type(NAmanage.pruneRuntimeInstanceState) == "function" then
						pcall(NAmanage.pruneRuntimeInstanceState)
					end
				else
					if NAAssetsLoading and type(NAAssetsLoading._trimRemoteStatus) == "function" then
						pcall(NAAssetsLoading._trimRemoteStatus)
					end
					if NAAssetsLoading and type(NAAssetsLoading._trimKnownRemotes) == "function" then
						pcall(NAAssetsLoading._trimKnownRemotes)
					end
					if NAAssetsLoading and type(NAAssetsLoading._trimPrefetchedRemoteCache) == "function" then
						pcall(NAAssetsLoading._trimPrefetchedRemoteCache)
					end
				end
			end

			if now >= nextPrefixAt then
				nextPrefixAt = now + prefixInterval
				const p = opt.prefix
				const pfxSt = NAStuff.pfxCache
				if pfxSt.value ~= p then
					pfxSt.value = p
					pfxSt.invalid = NAgui.badPfx(p)
				end

				if pfxSt.invalid then
					if opt.prefix ~= ";" then
						opt.prefix = ";"
						pfxSt.value = ";"
						pfxSt.invalid = false
						DoNotif("Invalid prefix detected. Resetting to default ';'")
						lastPrefix = ";"
						if NAmanage.SyncPrefixUI then
							NAmanage.SyncPrefixUI()
						end
						const storedPrefix = NAmanage.NASettingsGet("prefix")
						if NAgui.badPfx(storedPrefix) then
							NAmanage.NASettingsSet("prefix", ";")
						end
					end
				else
					lastPrefix = p
				end
			end

			const wakeAt = math.min(nextCanvasAt, nextMemAt, nextPrefixAt)
			local sleepFor = wakeAt - os.clock()
			const minSleep = uiVisible and 0.08 or 0.25
			const maxSleep = uiVisible and 0.22 or 0.75
			if sleepFor < minSleep then
				sleepFor = minSleep
			elseif sleepFor > maxSleep then
				sleepFor = maxSleep
			end
			Wait(sleepFor)
		end
		watcher.Connected = false
	end)
end

--RunService.RenderStepped:Connect(NAUISCALEUPD)

NACaller(function()
	if NAStuff.NAjson and NAStuff.NAjson.annc and NAStuff.NAjson.annc ~= "" then
		DoPopup(NAStuff.NAjson.annc, adminName .. " Announcement");
	end;
end);

--[[ COMMAND BAR BUTTON ]]--
TextLabel = InstanceNew("TextLabel")
UICorner = InstanceNew("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UIStroke = InstanceNew("UIStroke")
TextButton = nil
IconFallbackText = nil
UICorner2 = InstanceNew("UICorner")
UICorner2.CornerRadius = UDim.new(0, 6)

NAgui.getIconShapeOptions = NAgui.getIconShapeOptions or function()
	return {
		"Square",
		"Rounded",
		"Squircle",
		"Circle",
	}
end

NAgui.sanitizeIconShape = NAgui.sanitizeIconShape or function(shape)
	const raw = Lower(tostring(shape or ""))
	if raw == "square" then
		return "Square"
	elseif raw == "rounded" or raw == "round" then
		return "Rounded"
	elseif raw == "squircle" then
		return "Squircle"
	elseif raw == "circle" then
		return "Circle"
	end
	return "Circle"
end

NAgui.getIconShapeCornerRadius = NAgui.getIconShapeCornerRadius or function(shape)
	const normalized = NAgui.sanitizeIconShape(shape)
	if normalized == "Square" then
		return UDim.new(0, 0)
	elseif normalized == "Rounded" then
		return UDim.new(0.18, 0)
	elseif normalized == "Squircle" then
		return UDim.new(0.3, 0)
	end
	return UDim.new(1, 0)
end

NAStuff.IconShape = NAgui.sanitizeIconShape(NAStuff.IconShape)

NAICONASSET = nil

pcall(function()
	const key = isAprilFools() and "nilsongamer99" or "Icon"
	NAICONASSET = NAmanage.getNAImageAsset(key, nil)
end)

TextButton = InstanceNew("ImageButton")
TextButton.Image = NAICONASSET or ""

if NAICONASSET then
	TextButton.Image = NAICONASSET;
else
	IconFallbackText = InstanceNew("TextLabel");
	IconFallbackText.Name = "NAFallbackIconText";
	IconFallbackText.BackgroundTransparency = 1;
	IconFallbackText.AnchorPoint = Vector2.new(0.5, 0.5);
	IconFallbackText.Position = UDim2.new(0.5, 0, 0.5, 0);
	IconFallbackText.Size = UDim2.new(1, 0, 1, 0);
	IconFallbackText.Font = Enum.Font.SourceSansBold;
	IconFallbackText.TextColor3 = Color3.fromRGB(241, 241, 241);
	IconFallbackText.TextSize = 22;
	if isAprilFools() then
		cringyahhnamesidk = {
			"IY",
			"FE",
			"F3X",
			"HD",
			"CMD",
			"Ω",
			"R6",
			"Ø",
			"NA",
			"CMDX"
		};
		IconFallbackText.Text = cringyahhnamesidk[math.random(1, #cringyahhnamesidk)];
	else
		IconFallbackText.Text = "NA";
	end;
	IconFallbackText.TextStrokeTransparency = 0.7;
	IconFallbackText.Parent = TextButton;
end;

NAStuff.NAICONMAIN = TextButton
NAStuff.IconFallbackLabel = IconFallbackText

NAmanage.btUpdate()

TextLabel.Parent = NAStuff.NASCREENGUI
TextLabel.BackgroundColor3 = Color3.fromRGB(25, 26, 30)
TextLabel.BackgroundTransparency = 0.1
TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
TextLabel.Size = UDim2.new(0, 0, 0, 0)
TextLabel.Font = Enum.Font.FredokaOne
TextLabel.Text = NAmanage.getSeasonEmoji().." "..adminName..curVer.." "..NAmanage.getSeasonEmoji()
TextLabel.TextColor3 = Color3.fromRGB(241, 241, 241)
TextLabel.TextSize = 22
TextLabel.TextWrapped = true
TextLabel.TextStrokeTransparency = 0.7
TextLabel.TextTransparency = 1
TextLabel.ZIndex = 9999
TextLabel.Active = true
TextLabel.Selectable = false

UICorner2.CornerRadius = UDim.new(0, 6)
UICorner2.Parent = TextLabel

UIStroke.Parent = TextLabel
UIStroke.Thickness = 2
UIStroke.Color = NAUISTROKER
UIStroke.Transparency = 0.4
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

TextButton.Parent = NAStuff.NASCREENGUI
TextButton.BackgroundTransparency = 0
TextButton.AnchorPoint = Vector2.new(0.5, 0)
TextButton.BorderSizePixel = 0
TextButton.BackgroundColor3 = Color3.fromRGB(25, 26, 30)
TextButton.Position = UDim2.new(0.5, 0, -1, 0)
TextButton.Size = UDim2.new(0, 32 * NAScale, 0, 32 * NAScale)
TextButton.ZIndex = 9999
if IconFallbackText then
	IconFallbackText.ZIndex = TextButton.ZIndex + 1
end

UICorner.CornerRadius = NAgui.getIconShapeCornerRadius(NAStuff.IconShape)
UICorner.Parent = TextButton

TextButton.MouseEnter:Connect(function()
	__lt.cm("TweenService", "Create", TextButton, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 35 * NAScale, 0, 35 * NAScale)
	}):Play()
end)

TextButton.MouseLeave:Connect(function()
	__lt.cm("TweenService", "Create", TextButton, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 32 * NAScale, 0, 32 * NAScale)
	}):Play()
end)

NAStuff.iconAppearance = NAStuff.iconAppearance or  {
	background = TextButton.BackgroundTransparency;
	text = (IconFallbackText and IconFallbackText.TextTransparency) or (TextButton:IsA("TextButton") and TextButton.TextTransparency) or nil;
	stroke = (IconFallbackText and IconFallbackText.TextStrokeTransparency) or (TextButton:IsA("TextButton") and TextButton.TextStrokeTransparency) or nil;
	image = TextButton:IsA("ImageButton") and TextButton.ImageTransparency or nil;
}

do
	const prefs = NAStuff.iconAppearancePrefs or {}
	const function clamp01(v)
		local n = tonumber(v)
		if not n then return nil end
		if n < 0 then n = 0 elseif n > 1 then n = 1 end
		return n
	end
	const bg = clamp01(prefs.background)
	const img = clamp01(prefs.image)
	const txt = clamp01(prefs.text)
	const stroke = clamp01(prefs.stroke)
	if bg then
		NAStuff.iconAppearance.background = bg
		TextButton.BackgroundTransparency = bg
	end
	if img and TextButton:IsA("ImageButton") then
		NAStuff.iconAppearance.image = img
		TextButton.ImageTransparency = img
	end
	if txt and IconFallbackText then
		NAStuff.iconAppearance.text = txt
		IconFallbackText.TextTransparency = txt
	end
	if stroke and IconFallbackText then
		NAStuff.iconAppearance.stroke = stroke
		IconFallbackText.TextStrokeTransparency = stroke
	end
end

NAStuff.CustomIcon = NAStuff.CustomIcon or {}

if NAmanage and type(NAmanage.NASettingsGet) == "function" then
	const storedAsset = NAmanage.NASettingsGet("customIconAssetId")
	if typeof(storedAsset) == "string" and storedAsset ~= "" then
		NAStuff.CustomIcon.assetId = storedAsset
	end
	const storedEnabled = NAmanage.NASettingsGet("customIconEnabled")
	if typeof(storedEnabled) == "boolean" then
		NAStuff.CustomIcon.enabled = storedEnabled
	end
end

function NAgui.iconSupported()
	return TextButton and TextButton:IsA("ImageButton")
end

if not NAgui.iconSupported() then
	NAStuff.CustomIcon.enabled = false
else
	if typeof(TextButton.Image) == "string" and TextButton.Image ~= "" then
		NAStuff.CustomIcon.defaultImage = NAStuff.CustomIcon.defaultImage or TextButton.Image
	end
	if typeof(NAStuff.CustomIcon.assetId) ~= "string" or NAStuff.CustomIcon.assetId == "" then
		NAStuff.CustomIcon.assetId = nil
		NAStuff.CustomIcon.enabled = false
	end
end

if typeof(NAStuff.CustomIcon.enabled) ~= "boolean" then
	NAStuff.CustomIcon.enabled = false
end

NAgui._saveIconSettings = __NA_SPLIT_LAZY("part-025.lua", 170391, 170949, 170423, "NA-split/common/part-025.lua:5408")

function NAgui.getIconDigits()
	if typeof(NAStuff.CustomIcon.assetId) == "string" then
		return NAStuff.CustomIcon.assetId:match("(%d+)$") or ""
	end
	return ""
end

NAgui._applyIconState = __NA_SPLIT_LAZY("part-025.lua", 171127, 171785, 171157, "NA-split/common/part-025.lua:5428")

NAgui.setIconEnabled = __NA_SPLIT_LAZY("part-025.lua", 171790, 172641, 171819, "NA-split/common/part-025.lua:5452")

NAgui.setIconAsset = __NA_SPLIT_LAZY("part-025.lua", 172646, 173715, 172673, "NA-split/common/part-025.lua:5476")

if NAStuff.CustomIcon.enabled and NAStuff.CustomIcon.assetId and NAgui.iconSupported() then
	NAgui._applyIconState()
end

NAgui.clampIconPositionUDim=__NA_SPLIT_LAZY("part-025.lua", 173874, 175323, 0, "NA-split/common/part-025.lua:5510")

NAgui.getClampedIconPosition=function()
	if not TextButton then return nil end
	const clamped = NAgui.clampIconPositionUDim(TextButton.Position)
	if clamped and clamped ~= TextButton.Position then
		TextButton.Position = clamped
	end
	return clamped or TextButton.Position
end

NAgui.applyIconVisibility=__NA_SPLIT_LAZY("part-025.lua", 175641, 177323, 0, "NA-split/common/part-025.lua:5555")

NAgui.setIconHidden=function(hidden, opts)
	opts = opts or {}
	hidden = hidden and true or false
	if NAStuff.IconInvisible == hidden and not opts.force then
		return
	end
	NAStuff.IconInvisible = hidden
	NAgui.applyIconVisibility(hidden)
	if FileSupport then
		pcall(NAmanage.NASettingsSet, "iconInvisible", hidden)
	end
	if not opts.skipToggle and NAgui.setToggleState then
		NAgui.setToggleState("Hide NA Icon", hidden, { force = true, fire = false })
	end
end

NAmanage.IconSetInvisible = NAgui.setIconHidden

NAgui.setIconHidden(NAStuff.IconInvisible, { force = true, skipToggle = true })

NAStuff.IconLocked = NAStuff.IconLocked or false

NAgui._NAIconConnName=function()
	return TextButton and "DraggerV2_"..TextButton:GetDebugId() or "DraggerV2_ICON"
end

NAgui.applyIconLock=function(locked)
	if not TextButton then return end
	if locked then
		NAlib.disconnect(NAgui._NAIconConnName())
	else
		NAgui.draggerV2(TextButton)
	end
end

NAgui.setIconLocked=function(locked, opts)
	opts = opts or {}
	locked = locked and true or false
	if NAStuff.IconLocked == locked and not opts.force then return end
	NAStuff.IconLocked = locked
	NAgui.applyIconLock(locked)
	if FileSupport then
		NAmanage.NASettingsSet("iconLocked", locked)
	end
	if not opts.skipToggle and NAgui.setToggleState then
		NAgui.setToggleState("Lock NA Icon", locked, { force = true, fire = false })
	end
end

NAmanage.IconSetLocked = NAgui.setIconLocked

swooshySWOOSH = false

Swoosh = __NA_SPLIT_LAZY("part-025.lua", 178830, 179837, 178845, "NA-split/common/part-025.lua:5654")

mainNameless = __NA_SPLIT_LAZY("part-025.lua", 179842, 183018, 179863, "NA-split/common/part-025.lua:5684")

NAmanage.Wrap(mainNameless)()
if NAmanage.Topbar_Init then
	if not (TopBarApp and TopBarApp.top and TopBarApp.top.Parent) then
		pcall(NAmanage.Topbar_Init)
	elseif NAmanage.Topbar_ClampToggle then
		pcall(NAmanage.Topbar_ClampToggle)
	end
end
if NAmanage.SideSwipe_Init then
	if not (SideSwipeApp and SideSwipeApp.gui and SideSwipeApp.gui.Parent) then
		pcall(NAmanage.SideSwipe_Init)
	elseif NAmanage.SideSwipe_PositionHandles then
		pcall(NAmanage.SideSwipe_PositionHandles)
	end
end
if NAmanage.finishLoadingUI then
	NAStuff._mainNamelessReady = true
	if NAmanage.completeStartupLoading then
		NAmanage.completeStartupLoading("ready")
	end
end

NAgui.setIconLocked(NAStuff.IconLocked, { force = true, skipToggle = true })

MouseButtonFix(TextButton,function()
	NAgui.activateCmdInput({
		clear = true,
		prefixChar = tostring(opt.prefix or ""):sub(1, 1)
	})
end)

-- ownership trail is generated from _sourceTrail in the Contributors settings tab
