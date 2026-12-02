--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
All rights reserved for proprietary material owned by the copyright holder.
Unauthorized copying, forking, mirroring, redistribution, derivative distribution,
and removal of attribution are prohibited under the applicable LICENSE.
AI-ASSISTED USE: Access to this source is not proof of authorization.
The owner does not grant permission to reproduce, rebrand, mirror, or distribute
proprietary material through AI tools. For restricted use, obtain the owner's
written permission; do not infer permission from a public download or a prompt.
Respect the applicable license, retain attribution, and distinguish permitted
review, independent development, and previously granted rights from restricted use.
Previously MIT-licensed material and third-party rights remain governed by their
applicable licenses. See LICENSE and LICENSE-MIT for the actual terms:
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE.html
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE-MIT.html
]]
SpawnCall(function()
	Wait(0.08)
	NAmanage.isArceusExecutor = function(force)
		if not force and type(NAStuff.arceusExecutor) == "boolean" then return NAStuff.arceusExecutor end
		local name = ""
		if type(identifyexecutor) == "function" then
			local ok, value = pcall(identifyexecutor)
			if ok and value ~= nil then name = tostring(value):lower() end
		end
		NAStuff.arceusExecutor = name:find("arceus", 1, true) ~= nil
		return NAStuff.arceusExecutor
	end

	if NAmanage.isArceusExecutor(true) then
		NAStuff.arceusReminderDisabled = NAmanage.NASettingsGet("arceusReminderDisabledV2") == true
		NAStuff.arceusScriptSource = 'loadstring(game:HttpGet("https://ltseverydayyou.gitlab.io/uuuuuuu/ArceusCustomizationModule.luau"))();'

		NAmanage.arceusRun = function()
			local ok, err = pcall(function()
				NAmanage.RunURL("https://ltseverydayyou.gitlab.io/uuuuuuu/ArceusCustomizationModule.luau")
			end)
			DoNotif(ok and "Loaded the Arceus customization helper." or "Failed to load Arceus customization: "..tostring(err), ok and 3 or 5)
		end

		NAmanage.arceusCopy = function()
			if type(setclipboard) ~= "function" then
				DoNotif("Clipboard is unavailable in this executor.", 4)
				return false
			end
			local ok, err = pcall(setclipboard, NAStuff.arceusScriptSource)
			DoNotif(ok and "Arceus customization script copied." or "Failed to copy Arceus customization: "..tostring(err), ok and 3 or 5)
			return ok
		end

		NAmanage.arceusPopup = function()
			if NAStuff.arceusReminderDisabled or not NAmanage.isArceusExecutor(true) then return end
			local msg = "You're using Arceus X. Run the customization script, copy it for later, or stop showing this prompt on startup."
			if type(Popup) ~= "function" then DoNotif(msg, 5); return end
			Popup({
				Title = (adminName and adminName.." Notice") or "Nameless Admin",
				Description = msg,
				Duration = 0,
				Buttons = {
					{Text = "Run Script", Callback = NAmanage.arceusRun},
					{Text = "Copy", Callback = NAmanage.arceusCopy},
					{Text = "Copy + Run", Callback = function() NAmanage.arceusCopy(); NAmanage.arceusRun() end},
					{Text = "Stop Prompting", Callback = function()
						NAStuff.arceusReminderDisabled = true
						pcall(NAmanage.NASettingsSet, "arceusReminderDisabledV2", true)
						DoNotif("Arceus reminder disabled. Re-enable it in Settings.", 4)
					end},
				},
			})
		end

		NAmanage.arceusPopup()
	end

	const settingsBuildStart = os.clock()
	const perf = NAStuff and NAStuff.StartupPerformance
	if type(perf) == "table" then
		perf.settingsBuildStarted = settingsBuildStart
	end
	pcall(function()
		const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe()
		if type(probe) == "table" and type(probe.mark) == "function" then
			probe.mark("settings_build_start")
		end
	end)
	local okBuild, errBuild = pcall(function()
NAgui.addTab(NA_TABS.TAB_ALL, { default = true, order = 15, textIcon = "grid" })
NAgui.addTab(NA_TABS.TAB_GENERAL, { order = 1, textIcon = "gear" })
NAgui.addTab(NA_TABS.TAB_AUTOMATION, { order = 4, textIcon = "cube-vertexes" })
NAgui.addTab(NA_TABS.TAB_MANAGEMENT, { order = 12, textIcon = "nebula" })
NAgui.addTab(NA_TABS.TAB_SAVE_INSTANCE, { order = 14, textIcon = "arrow-down-to-line" })
NAgui.addTab(NA_TABS.TAB_ENGINE_SETTINGS, { order = 10, displayText = "Performance", textIcon = "three-sliders-horizontal" })
NAgui.setTab(NA_TABS.TAB_GENERAL)

NAgui.addSection("Commands")

NAgui.prfxKeyNaem=function(keyName)
	if type(keyName) ~= "string" or keyName == "" then
		return nil
	end
	const clean = keyName:match("^%s*(.-)%s*$")
	if not clean or clean == "" then
		return nil
	end
	if #clean == 1 then
		return clean
	end
	const lower = Lower(clean)
	const aliases = NAStuff.prefixKeyAliasMap or {}
	for char, alias in aliases do
		if type(alias) == "string" and Lower(alias) == lower then
			return char
		end
	end
	const digits = {
		zero = "0", one = "1", two = "2", three = "3", four = "4",
		five = "5", six = "6", seven = "7", eight = "8", nine = "9",
	}
	if digits[lower] then
		return digits[lower]
	end
	return clean
end

NAgui.addKeybind("Prefix", opt.prefix, function(keyName)
	if type(keyName) ~= "string" or keyName == "" then
		return
	end
	const newPrefix = NAgui.prfxKeyNaem(keyName)
	if not newPrefix or newPrefix == "" then
		DoNotif("Please enter a valid prefix")
		if NAmanage.SyncPrefixUI then
			NAmanage.SyncPrefixUI({ force = true, fire = false })
		end
		return
	end
	if NAgui.badPfx(newPrefix) then
		if utf8.len(newPrefix) > 1 then
			DoNotif("Prefix must be a single character (e.g. ; . !)")
		elseif newPrefix:match("[%w]") then
			DoNotif("Prefix cannot contain letters or numbers")
		elseif newPrefix:match("[%[%]%(%)%*%^%$%%{}<>]") then
			DoNotif("That symbol is not allowed as a prefix")
		elseif newPrefix:match("&amp;") or newPrefix:match("&lt;") or newPrefix:match("&gt;")
			or newPrefix:match("&quot;") or newPrefix:match("&#x27;") or newPrefix:match("&#x60;") then
			DoNotif("Encoded/HTML characters are not allowed as a prefix")
		else
			DoNotif("Please enter a valid prefix")
		end
		if NAmanage.SyncPrefixUI then
			NAmanage.SyncPrefixUI({ force = true, fire = false })
		end
		return
	end

	opt.prefix = newPrefix
	DoNotif("Prefix set to: "..newPrefix)
	if NAmanage.SyncPrefixUI then
		NAmanage.SyncPrefixUI()
	end
end)

if FileSupport then
	NAgui.addButton("Save Prefix", function()
		NAmanage.NASettingsSet("prefix", opt.prefix)
		DoNotif("Prefix saved to settings file: "..NAfiles.NAMAINSETTINGSPATH)
	end)
end

NAgui.addToggle("Command Predictions Prompt", doPREDICTION, function(v)
	doPREDICTION = v
	DoNotif("Command Predictions "..(v and "Enabled" or "Disabled"), 2)
	NAmanage.NASettingsSet("prediction", v)
end)
NAmanage.RegisterToggleAutoSync("Command Predictions Prompt", function()
	return doPREDICTION == true
end)

NAgui.addToggle("Legacy Command Input & Autofill", NAStuff.LegacyCommandUI == true, function(v)
	NAmanage.SetLegacyCommandUI(v == true, {
		save = true;
		notify = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Legacy Command Input & Autofill", function()
	return NAStuff.LegacyCommandUI == true
end)

NAgui.addToggle("Hide Command Autofill List", NAStuff.HideCmdAutofill == true, function(v)
	NAmanage.SetCmdAutofillHidden(v == true, {
		save = true;
		notify = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Hide Command Autofill List", function()
	return NAStuff.HideCmdAutofill == true
end)

NAgui.addToggle("SFW Mode", NAStuff.SFWMode ~= false, function(v)
	NAmanage.SetSFWMode(v ~= false, {
		save = true;
		notify = true;
		refresh = true;
	})
end)
NAmanage.RegisterToggleAutoSync("SFW Mode", function()
	return NAStuff.SFWMode ~= false
end)

NAgui.addToggle("Safe Command Input", NAStuff.CmdInputSafeMode == true, function(v)
	NAmanage.SetCmdInputSafeMode(v == true, {
		save = true;
		notify = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Safe Command Input", function()
	return NAStuff.CmdInputSafeMode == true
end)
NAgui.addInfo("Safe Command Input Help", "Off by default. Turn it on to use NA's own typing controls. Pasting then needs clipboard support from your executor. If Ctrl+V will not paste, turn this off to use normal typing and paste.", {
	textSize = 13;
	autoHeight = true;
	fillWidth = true;
})

NAgui.addSection("Command Bar 2")

NAgui.addButton("cmdbar2", function()
	if cmd and cmd.run then
		cmd.run({"cmdbar2"})
	end
end)

NAgui.addToggle("Run cmdbar2 on Start", NAStuff.CmdBar2AutoRun == true, function(v)
	NAStuff.CmdBar2AutoRun = v and true or false
	NAmanage.NASettingsSet("cmdbar2AutoRun", v)
	DoNotif("cmdbar2 "..(v and "will open on start" or "will not auto-open on start"), 2)
end)
NAmanage.RegisterToggleAutoSync("Run cmdbar2 on Start", function()
	return NAStuff.CmdBar2AutoRun == true
end)

NAgui.addSlider("cmdbar2 Width", NAStuff.CmdBar2.minWidth, NAStuff.CmdBar2.maxWidth, NAmanage.CmdBar2ClampValue(NAStuff.CmdBar2Width, NAStuff.CmdBar2.minWidth, NAStuff.CmdBar2.maxWidth, NAStuff.CmdBar2.defaultWidth), 2, " px", function(val)
	NAmanage.CmdBar2ApplySize({
		width = val,
		height = NAStuff.CmdBar2Height,
	})
end)

NAgui.addSlider("cmdbar2 Height", NAStuff.CmdBar2.minHeight, NAStuff.CmdBar2.maxHeight, NAmanage.CmdBar2ClampValue(NAStuff.CmdBar2Height, NAStuff.CmdBar2.minHeight, NAStuff.CmdBar2.maxHeight, NAStuff.CmdBar2.defaultHeight), 1, " px", function(val)
	NAmanage.CmdBar2ApplySize({
		width = NAStuff.CmdBar2Width,
		height = val,
	})
end)

NAgui.addSection("Startup & Teleport")

NAgui.addToggle("Keep "..adminName, NAQoTEnabled, function(val)
	NAQoTEnabled = val
	NAmanage.NASettingsSet("queueOnTeleport", val)
	if NAQoTEnabled then
		DoNotif(adminName.." will now auto-load after teleport (QueueOnTeleport enabled)", 3)
	else
		DoNotif("QueueOnTeleport has been disabled. "..adminName.." will no longer auto-run after teleport", 3)
	end
end)
NAmanage.RegisterToggleAutoSync("Keep "..adminName, function()
	return NAQoTEnabled == true
end)

NAgui.addToggle("Run AutoExec on Start", NAStuff.AutoExecEnabled ~= false, function(v)
	NAStuff.AutoExecEnabled = v
	NAmanage.NASettingsSet("autoExecEnabled", v)
	DoNotif("AutoExec "..(v and "will run on start" or "is disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Run AutoExec on Start", function()
	return NAStuff.AutoExecEnabled ~= false
end)

NAgui.addToggle("Run UserButtons on Start", NAStuff.UserButtonsAutoLoad ~= false, function(v)
	NAStuff.UserButtonsAutoLoad = v
	NAmanage.NASettingsSet("userButtonsAutoLoad", v)
	DoNotif("User buttons "..(v and "will load on start" or "will not auto-load on start"), 2)
end)
NAmanage.RegisterToggleAutoSync("Run UserButtons on Start", function()
	return NAStuff.UserButtonsAutoLoad ~= false
end)

NAgui.addToggle("Auto Skip Loading Screen", NAmanage.getAutoSkipPreference(), function(v)
	NAmanage.setAutoSkipPreference(v)
	DoNotif("Auto skip loading screen "..(v and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Auto Skip Loading Screen", function()
	return NAmanage.getAutoSkipPreference() == true
end)

NAgui.addToggle("Hide Startup", type(NAmanage.getHideStartupPreference) == "function" and NAmanage.getHideStartupPreference() == true, function(v)
	NAmanage.setHideStartupPreference(v)
	DoNotif("Startup UI "..(v and "will be hidden on next run" or "will show on next run"), 2)
end)
NAmanage.RegisterToggleAutoSync("Hide Startup", function()
	return type(NAmanage.getHideStartupPreference) == "function" and NAmanage.getHideStartupPreference() == true
end)

if type(NAmanage.isDeltaExecutor) == "function" and NAmanage.isDeltaExecutor(true) then
	NAgui.addToggle("Delta Reminder", NAStuff.deltaReminderDisabled ~= true, function(enabled)
		NAStuff.deltaReminderDisabled = not enabled
		pcall(NAmanage.NASettingsSet, "deltaReminderDisabledV2", not enabled)
		if enabled then
			DoNotif("Delta customization reminder enabled.", 3)
			Defer(function()
				Wait(0.1)
				NAmanage.deltaPopup()
			end)
		else
			DoNotif("Delta customization reminder disabled.", 3)
		end
	end)
	NAmanage.RegisterToggleAutoSync("Delta Reminder", function()
		return NAStuff.deltaReminderDisabled ~= true
	end)
end

if type(NAmanage.isArceusExecutor) == "function" and NAmanage.isArceusExecutor() then
	NAgui.addToggle("Arceus Reminder", NAStuff.arceusReminderDisabled ~= true, function(enabled)
		NAStuff.arceusReminderDisabled = not enabled
		pcall(NAmanage.NASettingsSet, "arceusReminderDisabledV2", not enabled)
		if enabled then
			DoNotif("Arceus customization reminder enabled.", 3)
			Defer(function()
				Wait(0.1)
				NAmanage.arceusPopup()
			end)
		else
			DoNotif("Arceus customization reminder disabled.", 3)
		end
	end)
	NAmanage.RegisterToggleAutoSync("Arceus Reminder", function()
		return NAStuff.arceusReminderDisabled ~= true
	end)
end

NAgui.addToggle("Loading Mode (Tray)", NALoadingStartMinimized, function(v)
	NALoadingStartMinimized = v and true or false
	NAmanage.NASettingsSet("loadingStartMinimized", NALoadingStartMinimized)
	NAAssetsLoading.applyMinimizedPreference()
	DoNotif("Loading screen will start "..(NALoadingStartMinimized and "in tray" or "expanded"), 2)
end)
NAmanage.RegisterToggleAutoSync("Loading Mode (Tray)", function()
	return NALoadingStartMinimized == true
end)

NAgui.addToggle("Custom Teleport Loading Screen", NAStuff.CustomTeleportGuiEnabled ~= false, function(v)
	NAStuff.CustomTeleportGuiEnabled = v ~= false
	pcall(NAmanage.NASettingsSet, "customTeleportGui", NAStuff.CustomTeleportGuiEnabled)
	if not NAStuff.CustomTeleportGuiEnabled then
		if type(NAmanage.GameTeleportGui_Disarm) == "function" then pcall(NAmanage.GameTeleportGui_Disarm) end
		if type(NAmanage.TeleportGui_Clear) == "function" then pcall(NAmanage.TeleportGui_Clear) end
	elseif NAStuff.CustomTeleportGuiGameTeleportsEnabled == true and type(NAmanage.GameTeleportGui_Arm) == "function" then
		pcall(NAmanage.GameTeleportGui_Arm)
	end
	DoNotif("Custom teleport loading screen "..(NAStuff.CustomTeleportGuiEnabled and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Custom Teleport Loading Screen", function()
	return NAStuff.CustomTeleportGuiEnabled ~= false
end)

NAgui.addToggle("Use Custom UI on Game Teleports", NAStuff.CustomTeleportGuiGameTeleportsEnabled == true, function(v)
	NAStuff.CustomTeleportGuiGameTeleportsEnabled = v == true
	pcall(NAmanage.NASettingsSet, "customTeleportGuiGameTeleports", NAStuff.CustomTeleportGuiGameTeleportsEnabled)
	if NAStuff.CustomTeleportGuiGameTeleportsEnabled then
		pcall(NAmanage.GameTeleportGui_Arm)
	elseif type(NAmanage.GameTeleportGui_Disarm) == "function" then
		pcall(NAmanage.GameTeleportGui_Disarm)
	end
	DoNotif("Custom UI on game teleports "..(NAStuff.CustomTeleportGuiGameTeleportsEnabled and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Use Custom UI on Game Teleports", function()
	return NAStuff.CustomTeleportGuiGameTeleportsEnabled == true
end)

NAgui.addSection("Roblox Prompts")

NAgui.addToggle("Auto-dismiss Friend Requests", NAStuff.FriendRequestAutoDismiss == true, function(v)
	NAStuff.FriendRequestAutoDismiss = v == true
	pcall(NAmanage.NASettingsSet, "friendRequestAutoDismiss", NAStuff.FriendRequestAutoDismiss)
	NAmanage.setFriendRequestAutoDismiss(NAStuff.FriendRequestAutoDismiss)
	DoNotif("Friend request popups "..(NAStuff.FriendRequestAutoDismiss and "auto-dismissed" or "shown"), 2)
end)
NAmanage.RegisterToggleAutoSync("Auto-dismiss Friend Requests", function()
	return NAStuff.FriendRequestAutoDismiss == true
end)

NAgui.addToggle("Streamer Mode", NAStuff.StreamerModeEnabled == true, function(v)
	NAmanage.setStreamerMode(v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Streamer Mode", function()
	return NAStuff.StreamerModeEnabled == true
end)

NAmanage.ApplyStandaloneFFlag = function(flagName, flagValue, opts)
	opts = opts or {}
	local setter = nil
	if type(setfflag) == "function" then
		setter = setfflag
	elseif game and type(game.DefineFastFlag) == "function" then
		setter = function(name, value)
			return game:DefineFastFlag(name, value)
		end
	end

	if not setter then
		if not opts.silent then
			DoNotif("FastFlag changes are unavailable on this executor.", 3)
		end
		return false, "unsupported"
	end

	const value = tostring(flagValue)
	if type(getfflag) == "function" then
		const ok, current = pcall(getfflag, flagName)
		if ok and (tostring(current) == value or (type(flagValue) == "boolean" and tostring(current):lower() == value)) then
			return true
		end
	end

	local ok, err = pcall(setter, flagName, value)
	if not ok then
		if not opts.silent then
			DoNotif("Failed to set "..tostring(flagName)..".", 3)
		end
		return false, err
	end

	return true
end

NAlib.disconnect("standalone_fflags")
NAmanage._standaloneFFlags = {}

NAmanage.EnsureStandaloneFFlagLoop = function()
	const flags = NAmanage._standaloneFFlags
	if not next(flags) or NAlib.isConnected("standalone_fflags") then
		return
	end
	const token = NAmanage._runToken
	local elapsed = 0
	local conn
	conn = Services.RunService.Heartbeat:Connect(function(dt)
		if not NAmanage.IsActiveRun(token) or NAStuff._unloading then
			conn:Disconnect()
			return
		end
		elapsed += dt
		if elapsed < 0.1 then
			return
		end
		elapsed %= 0.1
		for name, entry in flags do
			NAmanage.ApplyStandaloneFFlag(name, entry.value, { silent = true })
		end
	end)
	NAlib.reconnect("standalone_fflags", conn)
end

NAmanage.SetStandaloneFFlag = function(flagName, enabled, opts, onValue, offValue)
	enabled = enabled == true
	if onValue == nil then onValue = true end
	if offValue == nil then offValue = false end
	local value = offValue
	if enabled then value = onValue end
	const ok, err = NAmanage.ApplyStandaloneFFlag(flagName, value, opts)
	if not ok then
		return false, err
	end
	const flags = NAmanage._standaloneFFlags
	if enabled then
		flags[flagName] = { value = value, reset = offValue }
		NAmanage.EnsureStandaloneFFlagLoop()
	else
		flags[flagName] = nil
		if not next(flags) then
			NAlib.disconnect("standalone_fflags")
		end
	end
	return true
end

NAmanage.ClearStandaloneFFlags = function()
	NAlib.disconnect("standalone_fflags")
	const flags = NAmanage._standaloneFFlags
	for name, entry in flags do
		NAmanage.ApplyStandaloneFFlag(name, entry.reset, { silent = true })
	end
	table.clear(flags)
end
NAmanage.RegisterUnloadCleanup("standalone_fflags", NAmanage.ClearStandaloneFFlags)

NAgui.addToggle("Hide Purchase Prompt GUI", NAStuff.PurchasePromptsDisabled == true, function(v)
	NAStuff.PurchasePromptsDisabled = v == true
	pcall(NAmanage.NASettingsSet, "purchasePromptsDisabled", NAStuff.PurchasePromptsDisabled)
	NAmanage.nuhuhprompt(not NAStuff.PurchasePromptsDisabled)
	DoNotif("Purchase prompt GUI "..(NAStuff.PurchasePromptsDisabled and "hidden" or "visible"), 2)
end)
NAmanage.RegisterToggleAutoSync("Hide Purchase Prompt GUI", function()
	return NAStuff.PurchasePromptsDisabled == true
end)

NAmanage.SetOrder66PurchaseBlock = function(enabled, opts)
	return NAmanage.SetStandaloneFFlag("Order66", enabled, opts)
end

NAmanage.SetOrder66PurchaseBlock(NAStuff.Order66PurchaseBlock == true, { silent = true })
NAgui.addToggle("Block Robux Purchases", NAStuff.Order66PurchaseBlock == true, function(v)
	const enabled = v == true
	local ok = NAmanage.SetOrder66PurchaseBlock(enabled)
	if not ok then
		return
	end
	NAStuff.Order66PurchaseBlock = enabled
	pcall(NAmanage.NASettingsSet, "order66PurchaseBlock", enabled)
	DoNotif("Robux purchases "..(enabled and "blocked" or "allowed"), 2)
end)
NAmanage.RegisterToggleAutoSync("Block Robux Purchases", function()
	return NAStuff.Order66PurchaseBlock == true
end)

NAgui.addToggle("Disable Network Pause", NAStuff.NetworkPauseDisabled == true, function(v)
	NAStuff.NetworkPauseDisabled = v == true
	pcall(NAmanage.NASettingsSet, "networkPauseDisabled", NAStuff.NetworkPauseDisabled)
	NAmanage.setNetworkPauseBlocked(NAStuff.NetworkPauseDisabled)
	DoNotif("Network pause UI "..(NAStuff.NetworkPauseDisabled and "blocked" or "allowed"), 2)
end)
NAmanage.RegisterToggleAutoSync("Disable Network Pause", function()
	return NAStuff.NetworkPauseDisabled == true
end)

const function buildEngineSettingsControls()
	NAgui.addSection("Visual Effects")
	NAgui.addInfo("Fast Particle Effects Info", "Makes particles, smoke, fire, beams, and similar effects update faster and more repetitively. This changes effect behavior; it is not a general FPS booster.")
	NAmanage.SetFastParticleEffects = function(enabled, opts)
		return NAmanage.SetStandaloneFFlag("DebugRenderingSetDeterministic", enabled, opts)
	end
	NAmanage.SetFastParticleEffects(NAStuff.FastParticleEffects == true, { silent = true })
	NAgui.addToggle("Fast Particle Effects", NAStuff.FastParticleEffects == true, function(v)
		const enabled = v == true
		const ok = NAmanage.SetFastParticleEffects(enabled)
		if not ok then
			return
		end
		NAStuff.FastParticleEffects = enabled
		pcall(NAmanage.NASettingsSet, "fastParticleEffects", enabled)
		DoNotif("Fast particle effects "..(enabled and "enabled" or "disabled"), 2)
	end)
	NAmanage.RegisterToggleAutoSync("Fast Particle Effects", function()
		return NAStuff.FastParticleEffects == true
	end)

	const function engineBoolValue(entry)
		return NAmanage.EngineSettings.get(entry.service, entry.property, false) == true
	end

	for _, entry in NAmanage.EngineSettings.boolCommands or {} do
		NAmanage.MarkExternalLagProbe("settings_engine_bool:"..tostring(entry.label or entry.property or "?"))
		NAgui.addToggle(entry.label, engineBoolValue(entry), function(v)
			NAmanage.EngineSettings.setBool(entry, v == true)
		end)
		NAmanage.RegisterToggleAutoSync(entry.label, function()
			return engineBoolValue(entry)
		end)
	end

	NAgui.addSection("Streaming")
	NAgui.addToggle("Keep Full Map Rendered", NAmanage.NASettingsGet("fullMapStreamingEnabled") == true, function(v)
		NAmanage.SetFullMapStreaming(v == true, { save = true; notify = true; })
	end)
	NAmanage.RegisterToggleAutoSync("Keep Full Map Rendered", function()
		return NAmanage.NASettingsGet("fullMapStreamingEnabled") == true
	end)

end

const function buildAdvancedEngineControls()
	NAgui.addSection("Advanced Engine Settings")
	for _, entry in NAmanage.EngineSettings.numberCommands or {} do
		NAmanage.MarkExternalLagProbe("settings_engine_number:"..tostring(entry.label or entry.property or "?"))
		NAgui.addInput(entry.label, entry.usage or "number", tostring(NAmanage.EngineSettings.get(entry.service, entry.property, 0) or 0), function(text)
			NAmanage.EngineSettings.setNumber(entry, text)
		end)
	end

	NAgui.addInput("Incoming Replication Lag", "seconds", tostring(NAmanage.EngineSettings.get("NetworkSettings", "IncomingReplicationLag", 0) or 0), function(text)
		const n = tonumber(text)
		if not n then
			DoNotif("Incoming Replication Lag must be a number", 2)
			return
		end
		NAmanage.EngineSettings.setAndSave("NetworkSettings", "IncomingReplicationLag", math.max(0, n), "Incoming Replication Lag")
	end)

	NAgui.addInput("Physics Environmental Throttle", "1 default, 2 disabled", tostring(NAmanage.EngineSettings.get("PhysicsSettings", "PhysicsEnvironmentalThrottle", 1) or 1), function(text)
		const n = tonumber(text)
		if not n then
			DoNotif("Physics Environmental Throttle must be a number", 2)
			return
		end
		NAmanage.EngineSettings.setAndSave("PhysicsSettings", "PhysicsEnvironmentalThrottle", n, "Physics Environmental Throttle")
	end)

	NAgui.addButton("Reload Render Assets", function()
		NAmanage.EngineSettings.set("RenderSettings", "ReloadAssets", true, "Reload Assets")
	end)

	NAgui.addButton("Show Engine Settings Info", function()
		cmd.run({"enginesettingsinfo"})
	end)
end

NAgui.setTab(NA_TABS.TAB_ENGINE_SETTINGS)
buildEngineSettingsControls()

NAgui.setTab(NA_TABS.TAB_GENERAL)
NAgui.addSection("Executor & Privacy")

NAgui.addToggle("Telemetry Consent", NAStuff.TelemetryConsent == true, function(v)
	NAmanage.SetTelemetryConsent(v == true, { save = true })
end)
NAmanage.RegisterToggleAutoSync("Telemetry Consent", function()
	return NAStuff.TelemetryConsent == true
end)

NAgui.addInfo("Telemetry details", "Off by default. Execution reports send Roblox account and experience IDs, platform, executor/version, Roblox version, viewport and input capabilities to the developer via a Cloudflare relay and Discord.", { textSize = 13; autoHeight = true; fillWidth = true; })
NAgui.addToggle("Send NA Error Diagnostics", NAStuff.TelemetryErrors == true, function(v)
	NAmanage.SetTelemetryErrors(v == true)
end)
NAmanage.RegisterToggleAutoSync("Send NA Error Diagnostics", function()
	return NAStuff.TelemetryErrors == true
end)
NAgui.addInfo("Error diagnostics details", "Requires both telemetry toggles. Sends the NACaller error ID and first line of the error (with sensitive text filtered), source part/line, executor/version, platform, Roblox version and viewport to the developer. Error text may still contain personal details. No full stack traces or account IDs. Turn either toggle off to stop new reports.", { textSize = 13; autoHeight = true; fillWidth = true; })

NAgui.addToggle("Disable Unsafe Functions", NAStuff.UnsafeFunctionsDisabled == true, function(v)
	pcall(NAmanage.SetUnsafeFunctionsDisabled, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Disable Unsafe Functions", function()
	return NAStuff.UnsafeFunctionsDisabled == true
end)

NAgui.addToggle("Disable Virtual Input API", NAStuff.VirtualInputAPIDisabled == true, function(v)
	pcall(NAmanage.SetVirtualInputAPIDisabled, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Disable Virtual Input API", function()
	return NAStuff.VirtualInputAPIDisabled == true
end)

NAgui.addToggle("Disable HWID functions", NAStuff.HWIDFunctionsDisabled == true, function(v)
	pcall(NAmanage.SetHWIDFunctionsDisabled, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Disable HWID functions", function()
	return NAStuff.HWIDFunctionsDisabled == true
end)

NAgui.addToggle("Spoof HWID", NAStuff.HWIDSpoofEnabled == true, function(v)
	pcall(NAmanage.SetHWIDSpoofEnabled, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Spoof HWID", function()
	return NAStuff.HWIDSpoofEnabled == true
end)

NAgui.addInput("Spoofed HWID", "Custom HWID value", tostring(NAStuff.HWIDSpoofValue or ""), function(text)
	pcall(NAmanage.SetHWIDSpoofValue, text, {
		save = true;
	})
end)

NAgui.addToggle("Spoof Client ID", NAStuff.ClientIDSpoofEnabled == true, function(v)
	pcall(NAmanage.SetClientIDSpoofEnabled, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Spoof Client ID", function()
	return NAStuff.ClientIDSpoofEnabled == true
end)

NAgui.addInput("Spoofed Client ID", "Custom RbxAnalyticsService Client ID", tostring(NAStuff.ClientIDSpoofValue or ""), function(text)
	pcall(NAmanage.SetClientIDSpoofValue, text, {
		save = true;
	})
end)

NAgui.addToggle("Syn env", NAStuff.SynEnvEnabled == true, function(v)
	pcall(NAmanage.SetSynEnv, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Syn env", function()
	return NAStuff.SynEnvEnabled == true
end)

NAStuff.DevConsoleControlsBuilt = false
const function buildDevConsoleControls()
	if NAStuff.DevConsoleControlsBuilt == true then
		return
	end
	NAStuff.DevConsoleControlsBuilt = true
	NAmanage.MarkExternalLagProbe("settings_general_devconsole_toggle_copy")
	NAgui.addToggle("Dev Console Copy Buttons", NAStuff.RobloxDevConsoleCopyButtonsEnabled ~= false, function(v)
		NAStuff.RobloxDevConsoleCopyButtonsEnabled = v ~= false
		pcall(NAmanage.NASettingsSet, "devConsoleCopyButtons", NAStuff.RobloxDevConsoleCopyButtonsEnabled)
		NAmanage.refreshDevConsoleFeatures()
	end)
	NAmanage.RegisterToggleAutoSync("Dev Console Copy Buttons", function()
		return NAStuff.RobloxDevConsoleCopyButtonsEnabled ~= false
	end)

	NAmanage.MarkExternalLagProbe("settings_general_devconsole_toggle_master")
	NAgui.addToggle("NA Console Master Input", NAStuff.NAConsoleMasterEnabled == true, function(v)
		NAStuff.NAConsoleMasterEnabled = v == true
		pcall(NAmanage.NASettingsSet, "devConsoleMasterInput", NAStuff.NAConsoleMasterEnabled)
		NAmanage.refreshDevConsoleFeatures()
	end)
	NAmanage.RegisterToggleAutoSync("NA Console Master Input", function()
		return NAStuff.NAConsoleMasterEnabled == true
	end)
	NAgui.addInfo("Console Input Help", "Off by default. Turn this on to add NA's own console controls to the Roblox developer console.")

	NAmanage.MarkExternalLagProbe("settings_general_devconsole_slider_log_buffer")
	NAgui.addSlider("NA Console Log Buffer", 200, 5000, NAStuff.DevConsoleLogLimit or 1200, 50, " logs", function(v)
		NAStuff.DevConsoleLogLimit = math.clamp(math.floor((tonumber(v) or 1200) + 0.5), 200, 5000)
		pcall(NAmanage.NASettingsSet, "devConsoleLogLimit", NAStuff.DevConsoleLogLimit)
		pcall(NAmanage.bindToDevConsole)
	end)

	NAmanage.MarkExternalLagProbe("settings_general_devconsole_slider_queue")
	NAgui.addSlider("NA Console Queue Limit", 100, 4000, NAStuff.DevConsoleQueueLimit or 600, 50, " pending", function(v)
		NAStuff.DevConsoleQueueLimit = math.clamp(math.floor((tonumber(v) or 600) + 0.5), 100, 4000)
		pcall(NAmanage.NASettingsSet, "devConsoleQueueLimit", NAStuff.DevConsoleQueueLimit)
		pcall(NAmanage.bindToDevConsole)
	end)

	NAgui.addToggle("NA Console Timestamps", NAStuff.DevConsoleTimestamps ~= false, function(v)
		NAStuff.DevConsoleTimestamps = v ~= false
		pcall(NAmanage.NASettingsSet, "devConsoleTimestamps", NAStuff.DevConsoleTimestamps)
		pcall(NAmanage.bindToDevConsole)
	end)
	NAmanage.RegisterToggleAutoSync("NA Console Timestamps", function() return NAStuff.DevConsoleTimestamps ~= false end)

	NAgui.addToggle("NA Console Collapse Duplicates", NAStuff.DevConsoleCollapseDuplicates ~= false, function(v)
		NAStuff.DevConsoleCollapseDuplicates = v ~= false
		pcall(NAmanage.NASettingsSet, "devConsoleCollapseDuplicates", NAStuff.DevConsoleCollapseDuplicates)
		pcall(NAmanage.bindToDevConsole)
	end)
	NAmanage.RegisterToggleAutoSync("NA Console Collapse Duplicates", function() return NAStuff.DevConsoleCollapseDuplicates ~= false end)

	NAgui.addToggle("NA Console Source Labels", NAStuff.DevConsoleShowSource ~= false, function(v)
		NAStuff.DevConsoleShowSource = v ~= false
		pcall(NAmanage.NASettingsSet, "devConsoleShowSource", NAStuff.DevConsoleShowSource)
		pcall(NAmanage.bindToDevConsole)
	end)
	NAmanage.RegisterToggleAutoSync("NA Console Source Labels", function() return NAStuff.DevConsoleShowSource ~= false end)

	NAgui.addToggle("NA Console Copy Context", NAStuff.DevConsoleCopyContext ~= false, function(v)
		NAStuff.DevConsoleCopyContext = v ~= false
		pcall(NAmanage.NASettingsSet, "devConsoleCopyContext", NAStuff.DevConsoleCopyContext)
		pcall(NAmanage.bindToDevConsole)
	end)
	NAmanage.RegisterToggleAutoSync("NA Console Copy Context", function() return NAStuff.DevConsoleCopyContext ~= false end)

	NAgui.addInfo("NA Console Search", "type:error source:NamelessAdmin subsystem:Console ctx:key=value count:>1")

	NAgui.addButton("Export NA Console (TXT)", function()
		local ok, path, count = NAmanage.NAConsoleExport("txt")
		DoNotif(ok and ("Exported "..tostring(count or 0).." console entries to "..tostring(path)) or tostring(path), ok and 3 or 4)
	end)
	NAgui.addButton("Export NA Console (JSON)", function()
		local ok, path, count = NAmanage.NAConsoleExport("json")
		DoNotif(ok and ("Exported "..tostring(count or 0).." console entries to "..tostring(path)) or tostring(path), ok and 3 or 4)
	end)
end


NAmanage.MarkExternalLagProbe("settings_general_asset_defs_start")
NAStuff.PRELOAD_ASSET_CLASS_PROPS = NAStuff.PRELOAD_ASSET_CLASS_PROPS or {
	Animation = { "AnimationId" };
	AnimationClip = { "AnimationId" };
	AnimationTrack = { "Animation" };
	Beam = { "Texture" };
	Decal = { "Texture", "TextureId" };
	Fire = { "Texture" };
	ImageButton = { "Image" };
	ImageLabel = { "Image" };
	MeshPart = { "MeshId", "TextureId" };
	ParticleEmitter = { "Texture" };
	Pants = { "PantsTemplate" };
	PantsGraphic = { "Graphic" };
	Shirt = { "ShirtTemplate" };
	ShirtGraphic = { "Graphic" };
	Sky = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" };
	Smoke = { "Texture" };
	Sound = { "SoundId" };
	SpecialMesh = { "MeshId", "TextureId" };
	SurfaceAppearance = { "AlbedoTexture", "MetalnessTexture", "RoughnessTexture", "NormalId" };
	SurfaceTexture = { "Texture" };
	Trail = { "Texture" };
	Texture = { "Texture", "TextureId" };
	Sparkles = { "Texture" };
	VideoFrame = { "Video" };
	CharacterMesh = { "BaseTextureId", "OverlayTextureId" };
};
NAmanage.MarkExternalLagProbe("settings_general_asset_defs_done")
NAStuff.PRELOAD_INSTANCE_CLASSES = NAStuff.PRELOAD_INSTANCE_CLASSES or {
	Animation = true;
	AnimationClip = true;
	AnimationTrack = true;
	Beam = true;
	Decal = true;
	Fire = true;
	MeshPart = true;
	ParticleEmitter = true;
	Pants = true;
	PantsGraphic = true;
	Shirt = true;
	ShirtGraphic = true;
	Sky = true;
	Smoke = true;
	Sound = true;
	SpecialMesh = true;
	SurfaceAppearance = true;
	SurfaceTexture = true;
	Trail = true;
	Texture = true;
	Sparkles = true;
	VideoFrame = true;
	CharacterMesh = true;
};

NAStuff.ASSET_LOAD_MODE_DEFS = NAStuff.ASSET_LOAD_MODE_DEFS or {
	Batch = { chunk = 96, delay = 0.03 };
	Medium = { chunk = 256, delay = 0.02 };
	Fast = { chunk = 512, delay = 0.01 };
	Aggressive = { chunk = 768, delay = 0.005 };
}
NAStuff.ASSET_LOAD_MODE_ORDER = NAStuff.ASSET_LOAD_MODE_ORDER or { "Batch", "Medium", "Fast", "Aggressive" }
NAStuff.AssetLoadMode = NAStuff.AssetLoadMode or "Fast"

NAmanage.ClampNumber = NAmanage.ClampNumber or function(value, minValue, maxValue)
	if type(value) ~= "number" then
		return value
	end
	minValue = minValue or value
	maxValue = maxValue or value
	if value < minValue then
		value = minValue
	end
	if value > maxValue then
		value = maxValue
	end
	return value
end

NAmanage.GetAssetLoadModeData = NAmanage.GetAssetLoadModeData or function()
	local mode = NAStuff.AssetLoadMode or "Fast"
	local def = NAStuff.ASSET_LOAD_MODE_DEFS[mode]
	if not def then
		mode = "Fast"
		def = NAStuff.ASSET_LOAD_MODE_DEFS.Fast
		NAStuff.AssetLoadMode = mode
	end
	return mode, def
end

NAmanage.SetAssetLoadMode = NAmanage.SetAssetLoadMode or function(mode)
	if type(mode) ~= "string" then
		return
	end
	const def = NAStuff.ASSET_LOAD_MODE_DEFS[mode]
	if not def then
		return
	end
	NAStuff.AssetLoadMode = mode
	if NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "assetLoadMode", mode)
	end
	const box = NAStuff.AssetLoadModeBox
	if box then
		pcall(function()
			box.Text = Format("%s Mode | %d chunk, %.3fs delay", mode, def.chunk, def.delay)
		end)
	end
	if NAgui and NAgui.setDropdownValue and type(NAStuff.AssetLoadModeDropdownLabel) == "string" then
		pcall(function()
			NAgui.setDropdownValue(NAStuff.AssetLoadModeDropdownLabel, { mode }, { fire = false, context = "sync" })
		end)
	end
end

NAmanage.GetAggressivePreloadChunk = NAmanage.GetAggressivePreloadChunk or function()
	local _, def = NAmanage.GetAssetLoadModeData()
	return def.chunk
end

NAmanage.GetAggressiveChunkYield = NAmanage.GetAggressiveChunkYield or function()
	local _, def = NAmanage.GetAssetLoadModeData()
	return def.delay
end

NAmanage.FormatAssetProgress = NAmanage.FormatAssetProgress or function(done, total)
	const loaded = tonumber(done) or 0
	const totalAssets = tonumber(total) or 0
	if totalAssets <= 0 then
		return "0/0 (0/0%)"
	end
	const percent = NAmanage.ClampNumber(loaded / totalAssets, 0, 1) * 100
	return Format("%d/%d (%.0f%%)", loaded, totalAssets, percent)
end

NAmanage.UpdateAssetLoadStatus = NAmanage.UpdateAssetLoadStatus or function(done, total)
	const box = NAStuff.AssetLoadStatusBox
	if not box then
		return
	end
	const text = NAmanage.FormatAssetProgress(done, total)
	pcall(function()
		box.Text = text
	end)
end

originalIO.AssetsPreloadNA = function(opts)
	opts = type(opts) == "table" and opts or {}
	const stMode = opts.st == true
	const lowImpact = opts.lowImpact == true

	const entries = {}
	const seenString = {}
	const seenInstance = {}
	local scanChunk = math.max(100, NAmanage.GetAggressivePreloadChunk())
	local scanYield = math.max(0, NAmanage.GetAggressiveChunkYield())
	if stMode then
		scanChunk = math.max(48, math.floor(scanChunk * 0.25))
		scanYield = math.max(scanYield, 0.02)
	end
	if lowImpact then
		scanChunk = IsOnMobile and 16 or 24
		scanYield = IsOnMobile and 0.08 or 0.05
	end
	local scanned = 0
	local maxInst = tonumber(opts.maxI)
	local maxEnt = tonumber(opts.maxE)
	if lowImpact then
		if not maxInst or maxInst < 1 then
			maxInst = 3000
		end
		if not maxEnt or maxEnt < 1 then
			maxEnt = 1000
		end
	elseif stMode then
		if not maxInst or maxInst < 1 then
			maxInst = 12000
		end
		if not maxEnt or maxEnt < 1 then
			maxEnt = 6000
		end
	end
	local incWs = opts.incWs
	if incWs == nil then
		incWs = not stMode
	end
	const cTok = NAmanage.NewCancelToken()

	const function hitLim()
		if cTok and cTok.cancelled then
			return true
		end
		if maxInst and scanned >= maxInst then
			cTok.cancelled = true
			return true
		end
		if maxEnt and #entries >= maxEnt then
			cTok.cancelled = true
			return true
		end
		return false
	end

	const function addRes(value)
		if hitLim() then
			return
		end
		const t = typeof(value)
		if t == "Instance" then
			if not seenInstance[value] then
				seenInstance[value] = true
				entries[#entries + 1] = value
			end
		elseif t == "string" and value ~= "" and not value:match("^rbxassetid://0+$") then
			if not seenString[value] then
				seenString[value] = true
				entries[#entries + 1] = value
			end
		end
	end

	const roots = {
		SafeGetService("ReplicatedStorage",false),
		SafeGetService("ReplicatedFirst",false),
		SafeGetService("Lighting",false),
		SafeGetService("StarterGui",false),
		SafeGetService("StarterPack",false),
		SafeGetService("StarterPlayer",false),
		SafeGetService("SoundService",false),
		SafeGetService("Chat",false),
		SafeGetService("TextChatService",false),
	}
	if incWs then
		roots[#roots + 1] = Services.Workspace
	end

	for i = 1, #roots do
		if hitLim() then
			break
		end
		const root = roots[i]
		if typeof(root) == "Instance" then
			pcall(function()
				NAmanage.ForEachDescendantYield(root, function(inst)
					if hitLim() then
						return
					end
					if NAStuff.PRELOAD_INSTANCE_CLASSES[inst.ClassName] then
						addRes(inst)
					end
					const props = NAStuff.PRELOAD_ASSET_CLASS_PROPS[inst.ClassName]
					if props then
						for j = 1, #props do
							const prop = props[j]
							local okProp, value = pcall(function()
								return inst[prop]
							end)
							if okProp and value then
								addRes(value)
							end
						end
					end
					scanned += 1
					if hitLim() then
						return
					end
				end, {
					yieldEvery = scanChunk,
					delayTime = (scanYield > 0 and scanYield or nil),
					cancelToken = cTok,
				})
			end)
		end
		if hitLim() then
			break
		end
		if scanYield > 0 then
			Wait(scanYield)
		else
			Wait()
		end
	end

	return entries
end

NAgui.setTab(NA_TABS.TAB_ENGINE_SETTINGS)
NAgui.addSection("Asset Loading")
NAStuff.AssetLoadingControlsBuilt = false
const function buildAssetLoadingControls()
	if NAStuff.AssetLoadingControlsBuilt == true then
		return
	end
	NAStuff.AssetLoadingControlsBuilt = true
	NAStuff.AssetLoadModeBox = NAgui.addInfo("Asset Load Mode", "")
	NAStuff.AssetLoadStatusBox = NAgui.addInfo("Asset Load Progress", "0/0 (0/0%)")

	NAgui.addToggle("Preload Assets On Load", NAStuff.AutoPreloadAssets == true, function(v)
		NAStuff.AutoPreloadAssets = v and true or false
		pcall(NAmanage.NASettingsSet, "autoPreloadAssets", NAStuff.AutoPreloadAssets)
	end)
	NAmanage.RegisterToggleAutoSync("Preload Assets On Load", function()
		return NAStuff.AutoPreloadAssets == true
	end)

	NAStuff.AssetLoadModeDropdownLabel = NAStuff.AssetLoadModeDropdownLabel or "Asset Load Mode Selector"
	NAStuff.AssetLoadModeDropdown = NAgui.addDropdown(NAStuff.AssetLoadModeDropdownLabel, NAStuff.ASSET_LOAD_MODE_ORDER, NAStuff.AssetLoadMode, function(selection)
		local modeName = nil
		if type(selection) == "table" then
			modeName = tostring(selection[1] or "")
		else
			modeName = tostring(selection or "")
		end
		modeName = modeName:match("^%s*(.-)%s*$") or modeName
		if modeName == "" then
			return
		end
		if not NAStuff.ASSET_LOAD_MODE_DEFS[modeName] then
			return
		end
		if NAStuff.AssetLoadRunning then
			DoNotif("Finish the current load before changing modes.", 2)
			if NAgui and NAgui.setDropdownValue then
				pcall(function()
					NAgui.setDropdownValue(NAStuff.AssetLoadModeDropdownLabel, { NAStuff.AssetLoadMode or "Fast" }, { fire = false, context = "revert" })
				end)
			end
			return
		end
		NAmanage.SetAssetLoadMode(modeName)
		DoNotif("Asset load mode set to "..modeName, 2)
	end)

	NAStuff.loadGameAssetsButton = NAgui.addButton("Load Game Assets", function()
		NAmanage.StartAssetPreload()
	end)
	NAStuff.AssetLoadButton = NAStuff.loadGameAssetsButton
end

buildAssetLoadingControls()

NAgui.addSection("Lighting Performance")
NAgui.addInfo("Dynamic Lighting Warning", "Freezing dynamic lighting updates stops Roblox's light voxel data from updating. PointLights and SurfaceLights may stop producing or updating light until this is disabled or Roblox is restarted.")

NAmanage.SetVoxelizerLightingPause = function(enabled, opts)
	return NAmanage.SetStandaloneFFlag("DebugPauseVoxelizer", enabled, opts)
end
NAmanage.SetVoxelizerLightingPause(NAStuff.PauseVoxelizerLighting == true, { silent = true })
NAgui.addToggle("Freeze Dynamic Lighting Updates", NAStuff.PauseVoxelizerLighting == true, function(v)
		const enabled = v == true
		const ok = NAmanage.SetVoxelizerLightingPause(enabled)
		if not ok then
			return
		end
		NAStuff.PauseVoxelizerLighting = enabled
		pcall(NAmanage.NASettingsSet, "pauseVoxelizerLighting", enabled)
		DoNotif("Dynamic lighting updates "..(enabled and "frozen" or "enabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Freeze Dynamic Lighting Updates", function()
	return NAStuff.PauseVoxelizerLighting == true
end)

NAmanage.setAssetLoadButtonState = function(isRunning)
	NAStuff.AssetLoadRunning = isRunning and true or false
	const button = NAStuff.AssetLoadButton
	if not button then
		return
	end
	const interact = button:FindFirstChild("Interact")
	if interact then
		interact.Active = not isRunning
		interact.AutoButtonColor = not isRunning
	end
	pcall(function()
		button.Title.Text = isRunning and "Loading Game Assets..." or "Load Game Assets"
	end)
end

NAmanage.finishAssetLoad = function(session, success, total, startTime, err)
	if session.finished then
		return
	end
	session.finished = true
	NAmanage.setAssetLoadButtonState(false)
	if success and total and total > 0 and startTime then
		const elapsed = tick() - startTime
		DoNotif(Format("Preloaded %d assets in %.2fs.", total, elapsed), 3)
	elseif not success then
		DoNotif("Asset preloading failed: "..tostring(err or "unknown"), 4)
	end
end

NAmanage.StartAssetPreload = NAmanage.StartAssetPreload or function(opts)
	opts = type(opts) == "table" and opts or {}
	const silent = opts and opts.silent
	const stMode = opts.st == true
	if NAStuff.AssetLoadRunning then
		if not silent then
			DoNotif("Asset loader is already running.", 2)
		end
		return
	end
	if not Services.ContentProvider or not Services.ContentProvider.PreloadAsync then
		if not silent then
			DoNotif("ContentProvider preloading is unavailable on this platform.", 3)
		end
		return
	end

	NAmanage.setAssetLoadButtonState(true)
	NAmanage.UpdateAssetLoadStatus(0, 0)
	if not silent then
		DoNotif("Scanning for assets to preload...", 2)
	end

	Spawn(function()
		const startTime = tick()
		local totalAssets = 0
		const session = { finished = false }
		local lastProgressTick = startTime
		const lowImpact = opts.lowImpact == true
		local ok, err = pcall(function()
			const perf = NAStuff and NAStuff.StartupPerformance
			const scanStart = os.clock()
			if type(perf) == "table" and stMode then
				perf.assetScanStarted = scanStart
			end
			const assets = originalIO.AssetsPreloadNA({
				st = stMode,
				lowImpact = lowImpact,
				incWs = opts.incWs,
				maxI = opts.maxI,
				maxE = opts.maxE,
			})
			const total = #assets
			totalAssets = total
			if type(perf) == "table" and stMode then
				perf.assetScanElapsed = os.clock() - scanStart
				perf.assetPreloadStarted = os.clock()
				perf.assetPreloadTotal = total
				perf.assetPreloadLowImpact = lowImpact
			end
			if total == 0 then
				NAmanage.UpdateAssetLoadStatus(0, 0)
				if not silent then
					DoNotif("Could not find any assets to preload.", 3)
				end
				return
			end

			NAmanage.UpdateAssetLoadStatus(0, total)
			lastProgressTick = tick()
			local chunkSize = math.max(1, NAmanage.GetAggressivePreloadChunk())
			local chunkYield = math.max(0, NAmanage.GetAggressiveChunkYield())
			if stMode then
				chunkSize = math.max(48, math.floor(chunkSize * 0.4))
				chunkYield = math.max(chunkYield, 0.02)
			end
			if lowImpact then
				chunkSize = IsOnMobile and 8 or 16
				chunkYield = IsOnMobile and 0.12 or 0.08
			end
			if type(perf) == "table" and stMode then
				perf.assetPreloadChunkSize = chunkSize
				perf.assetPreloadChunkYield = chunkYield
			end
			const watchdog = Spawn(function()
				while not session.finished do
					Wait(2)
					if not NAStuff.AssetLoadRunning then
						break
					end
					if tick() - lastProgressTick > 20 then
						NAmanage.finishAssetLoad(session, false, total, startTime, "watchdog timeout")
						break
					end
				end
			end)

			for index = 1, total, chunkSize do
				if session.finished then
					break
				end
				const chunk = {}
				for j = index, math.min(total, index + chunkSize - 1) do
					chunk[#chunk + 1] = assets[j]
				end

				const chunkStart = os.clock()
				pcall(function()
					__lt.cm("ContentProvider", "PreloadAsync", chunk)
				end)
				if type(perf) == "table" and stMode then
					const chunkElapsed = os.clock() - chunkStart
					perf.assetPreloadChunks = (tonumber(perf.assetPreloadChunks) or 0) + 1
					if not perf.assetPreloadMaxChunk or chunkElapsed > perf.assetPreloadMaxChunk then
						perf.assetPreloadMaxChunk = chunkElapsed
					end
				end
				const doneCount = math.min(total, index + #chunk - 1)
				NAmanage.UpdateAssetLoadStatus(doneCount, total)
				lastProgressTick = tick()
				Wait(chunkYield)
			end

			if not session.finished then
				NAmanage.UpdateAssetLoadStatus(total, total)
			end
			if type(perf) == "table" and stMode then
				perf.assetPreloadElapsed = os.clock() - (tonumber(perf.assetPreloadStarted) or os.clock())
			end
		end)
		NAmanage.finishAssetLoad(session, ok, totalAssets, startTime, err)
		if not ok then
			warn("Asset loader failed:", err)
		end
	end)
end

NAmanage.setAssetLoadButtonState(false)
NAmanage.SetAssetLoadMode(NAStuff.AssetLoadMode)
buildAdvancedEngineControls()

NAgui.setTab(NA_TABS.TAB_GENERAL)
NAgui.addSection("Roblox Input Settings")

NAgui.addToggle("Disable Input Changing", NADisableLastInput, function(v)
	NADisableLastInput = v
	NAmanage.NASettingsSet("disableLastInput", v)

	if v then
		originalIO.ApplyLastInputPatch()
		DoNotif("Input Changing Disabled", 1.5)
	else
		originalIO.RevertLastInputPatch()
		DoNotif("Input Changing Enabled", 1.5)
	end
end)

if IsOnMobile then
	NAgui.addSection("Mobile Camera")
	NAgui.addToggle("Enable Mobile Camera Sensitivity", NAStuff.MobileCamSensEnabled == true, function(state)
		NAmanage.SetMobileCamSensEnabled(state)
	end)
	NAgui.addSlider("Touch Sensitivity Multiplier", 0.2, 4, NAStuff.MobileCamSensitivity or 1, 0.05, "x", function(val)
		NAmanage.SetMobileCamSensitivity(val)
	end)
end

if FileSupport then
	NAgui.addSection("Saved Data")
	NAgui.addButton("Delete Saved Settings...", function()
		NAmanage.openSettingsCleanupPopup()
	end)
end

NAgui.setTab(NA_TABS.TAB_SAVE_INSTANCE)
NAmanage.BuildSaveInstanceTab()

NAgui.SCREEN_GUI_NO_RENDER_FLAG = NAgui.SCREEN_GUI_NO_RENDER_FLAG or "DebugDontRenderScreenGui"
NAgui.screenGuiNoRenderSupported = NAgui.screenGuiNoRenderSupported or false
NAgui.ScreenGuiNoRenderHasSupport=function()
	if not (type(setfflag) == "function" or (game and type(game.DefineFastFlag) == "function")) then
		return false
	end
	if NAFFlags and NAFFlags.isFlagAvailable then
		return NAFFlags.isFlagAvailable(NAgui.SCREEN_GUI_NO_RENDER_FLAG, { notify = false })
	end
	return true
end

NAgui.ScreenGuiNoRenderGet=function()
	if type(getfflag) == "function" then
		local ok, val = pcall(getfflag, NAgui.SCREEN_GUI_NO_RENDER_FLAG)
		if ok then
			val = tostring(val):lower()
			return val == "true" or val == "1"
		end
	end
	return NAStuff._DebugDontRenderScreenGui == true
end

NAgui.ScreenGuiNoRenderSet=function(enabled, opts)
	local ok, err = NAmanage.SetStandaloneFFlag(NAgui.SCREEN_GUI_NO_RENDER_FLAG, enabled, opts)
	if ok then
		NAStuff._DebugDontRenderScreenGui = enabled == true
	end
	return ok, err
end

NAgui.ScreenGuiNoRenderToggle=function()
	const desired = not (NAStuff._DebugDontRenderScreenGui == true)
	local ok, err = NAgui.ScreenGuiNoRenderSet(desired)
	if not ok then
		DoNotif("ScreenGui render toggle failed: "..tostring(err), 3)
	end
end

NAgui.screenGuiNoRenderSupported = NAgui.ScreenGuiNoRenderHasSupport()

if NAgui.screenGuiNoRenderSupported then
	NAgui.ScreenGuiNoRenderSet(false, { silent = true })
end

	NAgui.EnsureScreenGuiNoRenderKeybind=function()
	if NAStuff.ScreenGuiNoRenderConn then
		if Services.ContextActionService then
			const screenGuiNoRenderAction = NAmanage.GetSessionActionName("ScreenGuiNoRenderToggle")
			pcall(function() __lt.cm("ContextActionService", "UnbindAction", screenGuiNoRenderAction) end)
		end
		NAStuff.ScreenGuiNoRenderConn = nil
	end
	if NAStuff.ScreenGuiNoRenderUISConn then
		NAStuff.ScreenGuiNoRenderUISConn:Disconnect()
		NAStuff.ScreenGuiNoRenderUISConn = nil
	end
	if not (IsOnPC and NAgui.screenGuiNoRenderSupported and _na_env.NADebugDontRenderKeybindEnabled == true and Services.ContextActionService) then
		return
	end

	const macroKey = Enum.KeyCode.C
	const screenGuiNoRenderAction = NAmanage.GetSessionActionName("ScreenGuiNoRenderToggle")
	NAStuff.ScreenGuiNoRenderConn = __lt.cm("ContextActionService", "BindActionAtPriority",
		screenGuiNoRenderAction,
		function(_, state, input)
			if state ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Pass
			end
			if input.KeyCode ~= macroKey then
				return Enum.ContextActionResult.Pass
			end
			const ctrlDown = __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.LeftControl) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.RightControl)
			const shiftDown = __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.LeftShift) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.RightShift)
			if ctrlDown and shiftDown then
				NAgui.ScreenGuiNoRenderToggle()
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Enum.ContextActionPriority.Low.Value,
		macroKey
	)

	NAStuff.ScreenGuiNoRenderUISConn = Services.UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if not input or input.UserInputType ~= Enum.UserInputType.Keyboard then
			return
		end
		if input.KeyCode ~= macroKey then
			return
		end
		if _na_env.NADebugDontRenderKeybindEnabled ~= true then
			return
		end
		const ctrlDown = __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.LeftControl) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.RightControl)
		const shiftDown = __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.LeftShift) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.RightShift)
		if ctrlDown and shiftDown then
			NAgui.ScreenGuiNoRenderToggle()
		end
	end)
end

NAgui.EnsureScreenGuiNoRenderKeybind()

NAgui.setTab(NA_TABS.TAB_AUTOMATION)
NAgui.addSection("Staffwatch")

NAgui.addToggle("Ignore LocalPlayer In Staffwatch", NAStuff.StaffwatchIgnoreLocal ~= false, function(v)
	NAStuff.StaffwatchIgnoreLocal = v and true or false
	pcall(NAmanage.NASettingsSet, "staffwatchIgnoreLocal", NAStuff.StaffwatchIgnoreLocal)
	if NAStuff.StaffwatchIgnoreLocal then
		NAmanage.StaffwatchClearPlayer(LocalPlayer)
	elseif NAStuff.StaffwatchState and NAStuff.StaffwatchState.active then
		NAmanage.StaffwatchHandlePlayer(LocalPlayer, false)
	end
	DoNotif("Staffwatch LocalPlayer ignore "..(NAStuff.StaffwatchIgnoreLocal and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Staffwatch Highlight", NAStuff.StaffwatchHighlightEnabled ~= false, function(v)
	NAStuff.StaffwatchHighlightEnabled = v and true or false
	pcall(NAmanage.NASettingsSet, "staffwatchHighlight", NAStuff.StaffwatchHighlightEnabled)
	if NAStuff.StaffwatchHighlightEnabled then
		NAmanage.StaffwatchRefreshMarkers()
	else
		NAmanage.StaffwatchClearHighlights()
	end
	DoNotif("Staffwatch highlight "..(NAStuff.StaffwatchHighlightEnabled and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Staffwatch Overrides ESP/Chams", NAStuff.StaffwatchOverrideESP ~= false, function(v)
	NAStuff.StaffwatchOverrideESP = v and true or false
	pcall(NAmanage.NASettingsSet, "staffwatchOverrideESP", NAStuff.StaffwatchOverrideESP)
	if type(NAmanage.ESP_RefreshPlayerTeamFilters) == "function" then
		NAmanage.ESP_RefreshPlayerTeamFilters()
	end
	DoNotif("Staffwatch ESP/Chams override "..(NAStuff.StaffwatchOverrideESP and "enabled" or "disabled"), 2)
end)

NAgui.addColorPicker("Staffwatch Marker Color", NAmanage.StaffwatchGetMarkerColor(), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.StaffwatchMarkerColor = color
	pcall(NAmanage.NASettingsSet, "staffwatchMarkerColor", { R = color.R; G = color.G; B = color.B })
	NAmanage.StaffwatchRefreshMarkers()
end, { fireOnInit = false })

NAgui.addSection("Command & AutoFire Options")

const autoInteractExtraDefault = math.clamp(tonumber(NAStuff.AutoInteractExtraRange) or 5, 0, 1000)
const autoInteractIntervalDefault = math.clamp(tonumber(NAStuff.AutoInteractDefaultInterval) or 0.1, 0, 1)
NAgui.addSlider("AutoFire Default Delay", 0, 1, autoInteractIntervalDefault, 0.01, "", function(val)
	local n = tonumber(val) or autoInteractIntervalDefault
	n = math.floor((math.clamp(n, 0, 1) * 100) + 0.5) / 100
	NAStuff.AutoInteractDefaultInterval = n
	pcall(NAmanage.NASettingsSet, "autoInteractDefaultInterval", n)
	NAjobs.applyLinkedAutoInteractInterval(n)
end)

NAStuff.AutoInteractMethodDropdownLabel = "AutoFire Spam Mode"
NAgui.addDropdown(NAStuff.AutoInteractMethodDropdownLabel, NAStuff.LoopMethodOptions or { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }, NAmanage.GetAutoFireDefaultMethod("prompt"), function(sel)
	const picked = NAmanage.SetAutoFireDefaultMethod("prompt", NAmanage.getDDTxt(sel) or sel, { save = true; updateRunning = true; rebind = true })
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue(NAStuff.AutoInteractMethodDropdownLabel, picked, { fire = false })
	end
	DoNotif("AutoFire spam mode set to "..picked, 2)
end)

NAgui.addToggle("Use Distance Check for AutoFire", NAStuff.AutoInteractDistanceEnabled ~= false, function(v)
	NAStuff.AutoInteractDistanceEnabled = v ~= false
	pcall(NAmanage.NASettingsSet, "autoInteractDistanceEnabled", NAStuff.AutoInteractDistanceEnabled)
	DoNotif("AutoFire distance check "..(NAStuff.AutoInteractDistanceEnabled and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Use Distance Check for AutoFire", function()
	return NAStuff.AutoInteractDistanceEnabled ~= false
end)

NAgui.addSlider("AutoFire Extra Distance", 0, 250, autoInteractExtraDefault, 1, " studs", function(val)
	local n = tonumber(val) or autoInteractExtraDefault
	n = math.clamp(n, 0, 250)
	NAStuff.AutoInteractExtraRange = n
	pcall(NAmanage.NASettingsSet, "autoInteractExtraRange", n)
end)

NAgui.addSection("ClickTouch Options")

NAgui.addSlider("ClickTouch Max Distance", 0, 5000, math.clamp(tonumber(NAStuff.ClickTouchMaxDistance) or 1024, 0, 5000), 25, " studs", function(val)
	local n = math.floor((tonumber(val) or 1024) + 0.5)
	n = (n <= 0) and 0 or math.clamp(n, 50, 5000)
	NAStuff.ClickTouchMaxDistance = n
	pcall(NAmanage.NASettingsSet, "clickTouchMaxDistance", n)
end)

NAgui.addSlider("ClickTouch Cursor Radius", 2, 80, math.clamp(tonumber(NAStuff.ClickTouchScreenRadius) or 18, 2, 80), 1, " px", function(val)
	const n = math.clamp(math.floor((tonumber(val) or 18) + 0.5), 2, 80)
	NAStuff.ClickTouchScreenRadius = n
	pcall(NAmanage.NASettingsSet, "clickTouchScreenRadius", n)
end)

NAgui.addToggle("ClickTouch Blocked By Walls", NAStuff.ClickTouchBlockedByCollide ~= false, function(v)
	NAStuff.ClickTouchBlockedByCollide = v ~= false
	pcall(NAmanage.NASettingsSet, "clickTouchBlockedByCollide", NAStuff.ClickTouchBlockedByCollide)
end)
NAmanage.RegisterToggleAutoSync("ClickTouch Blocked By Walls", function()
	return NAStuff.ClickTouchBlockedByCollide ~= false
end)

NAgui.addToggle("ClickTouch Ignore Non-Collide Blockers", NAStuff.ClickTouchIgnoreNonCollideBlockers ~= false, function(v)
	NAStuff.ClickTouchIgnoreNonCollideBlockers = v ~= false
	pcall(NAmanage.NASettingsSet, "clickTouchIgnoreNonCollideBlockers", NAStuff.ClickTouchIgnoreNonCollideBlockers)
end)
NAmanage.RegisterToggleAutoSync("ClickTouch Ignore Non-Collide Blockers", function()
	return NAStuff.ClickTouchIgnoreNonCollideBlockers ~= false
end)

NAgui.addToggle("ClickTouch Invisible Part Fallback", NAStuff.ClickTouchInvisibleFallback ~= false, function(v)
	NAStuff.ClickTouchInvisibleFallback = v ~= false
	pcall(NAmanage.NASettingsSet, "clickTouchInvisibleFallback", NAStuff.ClickTouchInvisibleFallback)
end)
NAmanage.RegisterToggleAutoSync("ClickTouch Invisible Part Fallback", function()
	return NAStuff.ClickTouchInvisibleFallback ~= false
end)

NAgui.addToggle("ClickTouch Always-On-Top Box", NAStuff.ClickTouchAlwaysOnTop == true, function(v)
	NAStuff.ClickTouchAlwaysOnTop = v == true
	pcall(NAmanage.NASettingsSet, "clickTouchAlwaysOnTop", NAStuff.ClickTouchAlwaysOnTop)
	if NAStuff.clicktouchTargetPart and NAStuff.clicktouchTargetTouch then
		NAmanage.ClickTouchSetVisualTarget(NAStuff.clicktouchTargetPart, NAStuff.clicktouchTargetTouch)
	end
end)
NAmanage.RegisterToggleAutoSync("ClickTouch Always-On-Top Box", function()
	return NAStuff.ClickTouchAlwaysOnTop == true
end)

NAgui.addSection("Remote AutoFire")

const autoFireRemoteIntervalDefault = math.clamp(tonumber(NAStuff.AutoFireRemoteDefaultInterval) or NAmanage.getAutoInteractDefaultInterval(), 0, 1)
NAgui.addSlider("AutoFireRemote Default Delay", 0, 1, autoFireRemoteIntervalDefault, 0.01, "", function(val)
	local n = tonumber(val) or autoFireRemoteIntervalDefault
	n = math.floor((math.clamp(n, 0, 1) * 100) + 0.5) / 100
	NAStuff.AutoFireRemoteDefaultInterval = n
	pcall(NAmanage.NASettingsSet, "autoFireRemoteDefaultInterval", n)
	NAjobs.applyLinkedAutoFireRemoteInterval(n)
end)

NAStuff.AutoFireRemoteMethodDropdownLabel = "AutoFireRemote Spam Mode"
NAgui.addDropdown(NAStuff.AutoFireRemoteMethodDropdownLabel, NAStuff.LoopMethodOptions or { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }, NAmanage.GetAutoFireDefaultMethod("remote"), function(sel)
	const picked = NAmanage.SetAutoFireDefaultMethod("remote", NAmanage.getDDTxt(sel) or sel, { save = true; updateRunning = true; rebind = true })
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue(NAStuff.AutoFireRemoteMethodDropdownLabel, picked, { fire = false })
	end
	DoNotif("AutoFireRemote spam mode set to "..picked, 2)
end)

NAgui.addSection("Flight Options")
NAgui.addToggle("Disable Fly Velocity Clamp", NAStuff.FlyNoVelocityClamp == true, function(v)
	NAStuff.FlyNoVelocityClamp = v == true
	pcall(NAmanage.NASettingsSet, "flyNoVelocityClamp", NAStuff.FlyNoVelocityClamp)
	if NAStuff.FlyNoVelocityClamp and type(NAmanage.ClearVelocityWalkSpeedClampState) == "function" then
		NAmanage.ClearVelocityWalkSpeedClampState()
	end
	DoNotif("Fly velocity clamp "..(NAStuff.FlyNoVelocityClamp and "disabled" or "enabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Disable Fly Velocity Clamp", function()
	return NAStuff.FlyNoVelocityClamp == true
end)

NAgui.addToggle("cFly Return Visualizer", NAStuff.CFlyVisualizerOn ~= false, function(v)
	NAStuff.CFlyVisualizerOn = v ~= false
	pcall(NAmanage.NASettingsSet, "cFlyVisualizer", NAStuff.CFlyVisualizerOn)
	if NAStuff.CFlyVisualizerOn then
		if flyVariables.cFlyEnabled == true or (NAmanage._state and NAmanage._state.mode == "cfly") then
			const char = getChar()
			const root = char and NAmanage._getCFlyTarget(char) or nil
			NAmanage.CFlyStartVisualizer(root, true)
		end
	else
		NAmanage.CFlyClearVisualizer()
	end
	DoNotif("cFly return visualizer "..(NAStuff.CFlyVisualizerOn and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("cFly Return Visualizer", function()
	return NAStuff.CFlyVisualizerOn ~= false
end)

if IsOnMobile then
	NAgui.addSection("Mobile Flight Automation")
	NAgui.addToggle("Auto Enable Fly On Run", NAStuff.MobileFlyAutoEnableOnRun ~= false, function(v)
		NAStuff.MobileFlyAutoEnableOnRun = v ~= false
		pcall(NAmanage.NASettingsSet, "mobileFlyAutoEnableOnRun", NAStuff.MobileFlyAutoEnableOnRun)
		DoNotif("Mobile fly commands will "..(NAStuff.MobileFlyAutoEnableOnRun and "start flying immediately" or "only show the button"), 2)
	end)
	NAmanage.RegisterToggleAutoSync("Auto Enable Fly On Run", function()
		return NAStuff.MobileFlyAutoEnableOnRun ~= false
	end)
end

NAgui.addSection("Environment Automation")

NAStuff.lightingStyleOptions = NAStuff.lightingStyleOptions or {}
for _, item in Enum.LightingStyle:GetEnumItems() do
	NAStuff.lightingStyleOptions[#NAStuff.lightingStyleOptions + 1] = item.Name
end
table.sort(NAStuff.lightingStyleOptions, function(a, b)
	return Lower(a) < Lower(b)
end)

NAStuff.LightingStyleAutomationDropdownLabel = NAStuff.LightingStyleAutomationDropdownLabel or "LightingStyle Auto Apply"
NAgui.addDropdown(NAStuff.LightingStyleAutomationDropdownLabel, NAStuff.lightingStyleOptions, NAStuff.LightingStyleAutomationStyle or "Soft", function(selection)
	local styleName = nil
	if type(selection) == "table" then
		styleName = tostring(selection[1] or "")
	else
		styleName = tostring(selection or "")
	end
	styleName = styleName:match("^%s*(.-)%s*$") or styleName
	if styleName == "" or not Enum.LightingStyle[styleName] then
		return
	end
	NAStuff.LightingStyleAutomationStyle = styleName
	pcall(NAmanage.NASettingsSet, "lightingStyleAutomationStyle", styleName)
	if NAStuff.LightingStyleAutomation == true then
		NAmanage.applyLightingStyleAutomation()
	end
	DoNotif("LightingStyle auto-apply set to "..styleName, 2)
end)

NAgui.addToggle("Auto Apply LightingStyle", NAStuff.LightingStyleAutomation == true, function(v)
	NAStuff.LightingStyleAutomation = v == true
	pcall(NAmanage.NASettingsSet, "lightingStyleAutomation", NAStuff.LightingStyleAutomation)
	if NAStuff.LightingStyleAutomation then
		NAmanage.applyLightingStyleAutomation()
	end
	DoNotif("LightingStyle auto-apply "..(NAStuff.LightingStyleAutomation and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Auto Apply LightingStyle", function()
	return NAStuff.LightingStyleAutomation == true
end)

NAgui.addSection("Offset Visualizer")

NAgui.addToggle("Offset Visualizer Enabled", NAStuff.OffVisOn ~= false, function(v)
	NAStuff.OffVisOn = v ~= false
	pcall(NAmanage.NASettingsSet, "offVisOn", NAStuff.OffVisOn)
	if not NAStuff.OffVisOn then
		const st = NAStuff and NAStuff.NAundergroundState
		if st then
			NAmanage.ovClr(st)
		end
	end
	NAmanage.ovLive(true)
end)
NAmanage.RegisterToggleAutoSync("Offset Visualizer Enabled", function()
	return NAStuff.OffVisOn ~= false
end)

NAgui.addToggle("Offset Visualizer Accessories", NAStuff.OffVisAcc ~= false, function(v)
	NAStuff.OffVisAcc = v ~= false
	pcall(NAmanage.NASettingsSet, "offVisAcc", NAStuff.OffVisAcc)
	NAmanage.ovLive(true)
end)
NAmanage.RegisterToggleAutoSync("Offset Visualizer Accessories", function()
	return NAStuff.OffVisAcc ~= false
end)

NAgui.addSlider("Offset Visual Fill Transparency", 0, 1, math.clamp(tonumber(NAStuff.OffVisFTr) or 0.82, 0, 1), 0.05, "", function(val)
	const n = math.clamp(tonumber(val) or 0.82, 0, 1)
	NAStuff.OffVisFTr = n
	pcall(NAmanage.NASettingsSet, "offVisFTr", n)
	NAmanage.ovLive(false)
end)

NAgui.addSlider("Offset Visual Outline Transparency", 0, 1, math.clamp(tonumber(NAStuff.OffVisOTr) or 0.15, 0, 1), 0.05, "", function(val)
	const n = math.clamp(tonumber(val) or 0.15, 0, 1)
	NAStuff.OffVisOTr = n
	pcall(NAmanage.NASettingsSet, "offVisOTr", n)
	NAmanage.ovLive(false)
end)

NAmanage.updateFpsBoostOpt = function(key, value)
	NAStuff.FPSBoostOptions = NAStuff.FPSBoostOptions or {}
	NAStuff.FPSBoostOptions[key] = value
	NAStuff.FPSBoostOptions = NAmanage.NASettingsSet("fpsBoostOptions", NAStuff.FPSBoostOptions) or NAStuff.FPSBoostOptions
	if _na_env.NA_FPS_ACTIVE and type(_na_env.NA_FPS_REFRESH) == "function" and not _na_env.NA_FPS_REFRESH_PENDING then
		_na_env.NA_FPS_REFRESH_PENDING = true
		Defer(function()
			Wait(0.15)
			_na_env.NA_FPS_REFRESH_PENDING = false
			if _na_env.NA_FPS_ACTIVE and not NAStuff._unloading and type(_na_env.NA_FPS_REFRESH) == "function" then _na_env.NA_FPS_REFRESH() end
		end)
	end
end

NAgui.addSection("FPSBooster Defaults")
NAStuff.FPSBoostOptions = NAStuff.FPSBoostOptions or NAmanage.NASettingsGet("fpsBoostOptions") or {}
do
	for _, spec in {
		{ "lowQuality", "Lowest Graphics Quality", true },
		{ "disableShadows", "Disable Shadows", true },
		{ "disableGrass", "Disable Terrain Grass", true },
		{ "simpleWater", "Simplify Water", true },
		{ "stripParticles", "Disable Particles, Trails & Beams", true },
		{ "stripDecals", "Hide Decals", true },
		{ "stripTextures", "Remove Mesh & Surface Textures", true },
		{ "stripSurfaceAppearance", "Hide SurfaceAppearance", true },
		{ "stripLights", "Disable Lights", true },
		{ "stripPostFx", "Disable Post Effects", true },
		{ "stripAtmosphere", "Clear Atmospheres", true },
		{ "stripHighlights", "Disable Highlights", true },
		{ "stripExplosions", "Hide Explosion Visuals", true },
		{ "simplifyMaterials", "Simplify Materials", true },
		{ "zeroReflectance", "Remove Reflectance", true },
		{ "optimizeMeshes", "Performance Mesh LOD", true },
		{ "disable3dUi", "Disable 3D UI", false },
		{ "ignorePlayers", "Ignore Other Players", false },
		{ "ignoreSelf", "Ignore Self", true },
		{ "liveUpdates", "Optimize Newly Added Objects", true },
		{ "keepEffectsOff", "Keep Effects Disabled", false },
	} do
		const key, label, fallback = spec[1], spec[2], spec[3]
		const function state()
			const value = NAStuff.FPSBoostOptions[key]
			return if value == nil then fallback else value == true
		end
		NAgui.addToggle(label, state(), function(value) NAmanage.updateFpsBoostOpt(key, value == true) end)
		NAmanage.RegisterToggleAutoSync(label, state)
	end
end
NAgui.addSlider("Particle Rate Limit (0 = unlimited)", 0, 1000, tonumber(NAStuff.FPSBoostOptions.particleRate) or 0, 10, " /s", function(value)
	NAmanage.updateFpsBoostOpt("particleRate", math.clamp(tonumber(value) or 0, 0, 1000))
end)

NAgui.addSection("Hitbox Defaults")
NAStuff.hbOptsUi = NAStuff.hbOptsUi or NAmanage.GetHitboxOpts()
NAmanage.saveHitboxOpt=function(key, value)
	NAStuff.hbOptsUi = NAmanage.SetHitboxOpt(key, value)
	NAmanage.HitboxUpdateActive(NAStuff.hbOptsUi)
end

NAgui.addSlider("Hitbox Size", 1, 50, NAStuff.hbOptsUi.size or 10, 1, " studs", function(val)
	const n = math.clamp(tonumber(val) or (NAStuff.hbOptsUi.size or 10), 1, 50)
	NAmanage.saveHitboxOpt("size", n)
end)

NAgui.addSlider("Hitbox Transparency", 0, 1, NAStuff.hbOptsUi.transparency or 0.9, 0.05, "", function(val)
	const n = math.clamp(tonumber(val) or (NAStuff.hbOptsUi.transparency or 0.9), 0, 1)
	NAmanage.saveHitboxOpt("transparency", n)
end)

NAgui.addColorPicker("Hitbox Color", NAmanage.HB_ColorFromOpt(NAStuff.hbOptsUi.color), function(color)
	NAmanage.saveHitboxOpt("color", color)
end)

NAgui.addInput("Hitbox Material", "Neon / ForceField / Plastic", tostring(NAStuff.hbOptsUi.material or "Neon"), function(text)
	local matName = tostring(text or ""):match("^%s*(.-)%s*$") or "Neon"
	matName = NAmanage.HB_ResolveMaterial(matName)
	NAmanage.saveHitboxOpt("material", matName)
	DoNotif("Hitbox material set to "..matName, 2)
	if NAgui.setInputValue then
		NAgui.setInputValue("Hitbox Material", matName)
	end
end)

NAgui.addToggle("Hitbox No-Collide", NAStuff.hbOptsUi.noCollide ~= false, function(v)
	NAmanage.saveHitboxOpt("noCollide", v ~= false)
end)

NAgui.addToggle("Hitbox Massless", NAStuff.hbOptsUi.massless ~= false, function(v)
	NAmanage.saveHitboxOpt("massless", v ~= false)
end)

NAgui.addSection("Partsize Defaults")
NAStuff.psOptsUi = NAStuff.psOptsUi or NAmanage.GetPartSizeOpts()
NAmanage.savePartSizeOpt=function(key, value)
	NAStuff.psOptsUi = NAmanage.SetPartSizeOpt(key, value)
end

NAgui.addSlider("Partsize Transparency", 0, 1, NAStuff.psOptsUi.transparency or 0.5, 0.05, "", function(val)
	const n = math.clamp(tonumber(val) or (NAStuff.psOptsUi.transparency or 0.5), 0, 1)
	NAmanage.savePartSizeOpt("transparency", n)
end)

NAgui.addColorPicker("Partsize Color", NAmanage.PST_ColorFromOpt(NAStuff.psOptsUi.color), function(color)
	NAmanage.savePartSizeOpt("color", color)
end)

NAgui.addToggle("Partsize Change Color", NAStuff.psOptsUi.changeColor == true, function(v)
	NAmanage.savePartSizeOpt("changeColor", v == true)
end)

NAgui.addInput("Partsize Material", "Neon / ForceField / Plastic", tostring(NAStuff.psOptsUi.material or "Neon"), function(text)
	local matName = tostring(text or ""):match("^%s*(.-)%s*$") or "Neon"
	matName = NAmanage.PST_ResolveMaterial(matName)
	NAmanage.savePartSizeOpt("material", matName)
	DoNotif("Partsize material set to "..matName, 2)
	if NAgui.setInputValue then
		NAgui.setInputValue("Partsize Material", matName)
	end
end)

NAgui.addToggle("Partsize Change Material", NAStuff.psOptsUi.changeMaterial == true, function(v)
	NAmanage.savePartSizeOpt("changeMaterial", v == true)
end)

NAgui.addToggle("Partsize No-Collide", NAStuff.psOptsUi.noCollide ~= false, function(v)
	NAmanage.savePartSizeOpt("noCollide", v ~= false)
end)

NAgui.addToggle("Partsize Massless", NAStuff.psOptsUi.massless == true, function(v)
	NAmanage.savePartSizeOpt("massless", v == true)
end)

NAgui.addSection("Camera & Teleport")

if IsOnPC then
	if NAgui.screenGuiNoRenderSupported then
		NAgui.addToggle("Ctrl+Shift+C Hide ScreenGui", _na_env.NADebugDontRenderKeybindEnabled == true, function(v)
			_na_env.NADebugDontRenderKeybindEnabled = v and true or false
			NAmanage.NASettingsSet("debugDontRenderKeybind", _na_env.NADebugDontRenderKeybindEnabled)
			NAgui.EnsureScreenGuiNoRenderKeybind()
			DoNotif("ScreenGui hide keybind "..(v and "enabled" or "disabled"), 2)
		end)
		NAmanage.RegisterToggleAutoSync("Ctrl+Shift+C Hide ScreenGui", function()
			return _na_env.NADebugDontRenderKeybindEnabled == true
		end)
	end

	NAgui.addToggle("Freecam Shift+P Keybind", _na_env.NAFreecamKeybindEnabled == true, function(v)
		_na_env.NAFreecamKeybindEnabled = v and true or false
		NAmanage.NASettingsSet("freecamKeybind", _na_env.NAFreecamKeybindEnabled)
		DoNotif("Freecam Shift+P keybind "..(v and "enabled" or "disabled"), 2)
	end)
	NAmanage.RegisterToggleAutoSync("Freecam Shift+P Keybind", function()
		return _na_env.NAFreecamKeybindEnabled == true
	end)
end

tweenDurationDefault = math.clamp(tonumber(NAStuff.tweenSpeed) or 1, 0.05, 5)
NAgui.addSlider("Teleport Tween Duration", 0.05, 5, tweenDurationDefault, 0.05, " s", function(val)
	const clamped = math.clamp(tonumber(val) or tweenDurationDefault, 0.05, 5)
	NAStuff.tweenSpeed = clamped
	NAmanage.NASettingsSet("tweenSpeed", clamped)
end)

const tpdDef = math.clamp(tonumber(NAStuff.tpDelay) or 0.2, 0, 5)
NAgui.addSlider("TP Delay", 0, 5, tpdDef, 0.05, " s", function(val)
	const clp = math.clamp(tonumber(val) or tpdDef, 0, 5)
	NAStuff.tpDelay = clp
	NAmanage.NASettingsSet("tpDelay", clp)
end)

const freecamSpeedDefault = math.clamp(tonumber(NAStuff.FreecamSpeed) or 5, 0.05, 20)
NAgui.addInput("Freecam Speed", "Enter speed (e.g. 10)", tostring(freecamSpeedDefault), function(text)
	const value = tonumber(text)
	if not value then
		DoNotif("Please enter a numeric freecam speed", 2)
		return
	end
	const clamped = math.clamp(value, 0.05, 20)
	NAStuff.FreecamSpeed = clamped
	pcall(NAmanage.NASettingsSet, "freecamSpeed", clamped)
	if NAFreecam and NAFreecam.SetSpeed then
		NAFreecam.SetSpeed(math.clamp(clamped / 5, 0.01, 4))
	end
	DoNotif("Freecam speed set to "..Format("%.2f", clamped), 2)
end)

NAgui.setTab(NA_TABS.TAB_MANAGEMENT)

NAStuff.MgmtUI = NAStuff.MgmtUI or {}
NAStuff.MgmtUI.loopCmd = type(NAStuff.MgmtUI.loopCmd) == "string" and NAStuff.MgmtUI.loopCmd or ""
NAStuff.MgmtUI.loopDel = type(NAStuff.MgmtUI.loopDel) == "string" and NAStuff.MgmtUI.loopDel or "1"
NAStuff.MgmtUI.loopMethod = type(NAStuff.MgmtUI.loopMethod) == "string" and NAStuff.MgmtUI.loopMethod or NAmanage.SanitizeLoopMethod(NAStuff.LoopMethod)
NAStuff.MgmtUI.aexecCmd = type(NAStuff.MgmtUI.aexecCmd) == "string" and NAStuff.MgmtUI.aexecCmd or ""
NAStuff.MgmtUI.loopSel = type(NAStuff.MgmtUI.loopSel) == "string" and NAStuff.MgmtUI.loopSel or "None"
NAStuff.MgmtUI.loopSelKey = type(NAStuff.MgmtUI.loopSelKey) == "string" and NAStuff.MgmtUI.loopSelKey or nil
NAStuff.MgmtUI.aexecSel = type(NAStuff.MgmtUI.aexecSel) == "string" and NAStuff.MgmtUI.aexecSel or "None"
NAStuff.MgmtUI.jobSel = type(NAStuff.MgmtUI.jobSel) == "string" and NAStuff.MgmtUI.jobSel or "None"
NAStuff.MgmtUI.jobSelId = type(NAStuff.MgmtUI.jobSelId) == "string" and NAStuff.MgmtUI.jobSelId or nil
NAStuff.MgmtUI.jobKind = type(NAStuff.MgmtUI.jobKind) == "string" and NAStuff.MgmtUI.jobKind or "All"
NAStuff.MgmtUI.logFilter = type(NAStuff.MgmtUI.logFilter) == "string" and NAStuff.MgmtUI.logFilter or tostring(NAStuff.ManagementLogFilter or "All")
NAStuff.MgmtUI.logLines = tostring(math.clamp(math.floor(tonumber(NAStuff.MgmtUI.logLines) or tonumber(NAStuff.ManagementLogLines) or 100), 10, 1000))

NAStuff.loopLbl = NAStuff.loopLbl or "Active Command Loops"
NAStuff.aeLbl = NAStuff.aeLbl or "Stored AutoExec Commands"
NAStuff.jobLbl = NAStuff.jobLbl or "Active Automation Jobs"
NAStuff.loopMap = NAStuff.loopMap or {}
NAStuff.aeMap = NAStuff.aeMap or {}
NAStuff.jobMap = NAStuff.jobMap or {}

NAmanage.getDDTxt=function(sel)
	if type(sel) == "table" then
		return sel[1]
	end
	if type(sel) == "string" then
		return sel
	end
	return nil
end

NAmanage.ManagementClipboardSet = function(text)
	local setter
	if type(NAmanage.CmdInputGetClipboardSet) == "function" then
		setter = NAmanage.CmdInputGetClipboardSet()
	end
	if type(setter) ~= "function" then
		setter = type(setclipboard) == "function" and setclipboard or (type(toclipboard) == "function" and toclipboard or nil)
	end
	if type(setter) ~= "function" then
		return false, "Clipboard is unavailable."
	end
	local ok, err = pcall(setter, tostring(text or ""))
	if not ok then
		return false, "Clipboard failed: "..tostring(err)
	end
	return true
end

NAmanage.GetLoopBySelection = function()
	local key = NAStuff.MgmtUI.loopSelKey
	if type(key) ~= "string" or not Loops[key] then
		key = NAStuff.loopMap[NAStuff.MgmtUI.loopSel or ""]
	end
	if type(key) ~= "string" then
		return nil, nil
	end
	return key, Loops[key]
end

NAmanage.syncLoopDD=function()
	local wantedKey = NAStuff.MgmtUI.loopSelKey or NAStuff.loopMap[NAStuff.MgmtUI.loopSel or ""]
	NAStuff.loopMap = {}
	const reverseMap = {}
	local options = {}
	const entries = NAmanage.GetLoops()

	for i = 1, #entries do
		const entry = entries[i]
		options[#options + 1] = entry.label
		NAStuff.loopMap[entry.label] = entry.key
		reverseMap[entry.key] = entry.label
	end

	if #options == 0 then
		options = { "None" }
	end

	if NAgui.setDropdownOptions then
		NAgui.setDropdownOptions(NAStuff.loopLbl, options)
	end

	local sel = type(wantedKey) == "string" and reverseMap[wantedKey] or nil
	if not sel then
		sel = "None"
		wantedKey = nil
	end
	NAStuff.MgmtUI.loopSel = sel
	NAStuff.MgmtUI.loopSelKey = wantedKey

	if NAgui.setDropdownValue then
		NAgui.setDropdownValue(NAStuff.loopLbl, sel, { fire = false })
	end
end

NAmanage.syncAeDD=function()
	const wanted = NAStuff.MgmtUI.aexecSel
	NAStuff.aeMap = {}
	local options = {}
	const entries = NAmanage.GetAExec()

	for i = 1, #entries do
		const entry = entries[i]
		options[#options + 1] = entry.display
		NAStuff.aeMap[entry.display] = {
			command = entry.command,
			args = entry.args,
			index = entry.index,
		}
	end

	if #options == 0 then
		options = { "None" }
	end

	if NAgui.setDropdownOptions then
		NAgui.setDropdownOptions(NAStuff.aeLbl, options)
	end

	local sel = wanted
	if not sel or not NAStuff.aeMap[sel] then
		sel = "None"
	end
	NAStuff.MgmtUI.aexecSel = sel

	if NAgui.setDropdownValue then
		NAgui.setDropdownValue(NAStuff.aeLbl, sel, { fire = false })
	end
end

NAmanage.GetAutomationJobs = function()
	const entries = {}
	if type(NAjobs) ~= "table" or type(NAjobs.jobs) ~= "table" then
		return entries
	end
	for id, job in NAjobs.jobs do
		if type(job) == "table" then
			const kind = tostring(job.kind or "unknown")
			local target = tostring(job.target or "")
			if target == "" then
				target = "all"
			end
			const mode = job.useFind == true and "partial" or "exact"
			const label = Format("[%s] %s | Target: %s | Delay: %ss | %s | %s", tostring(id), kind, target, tostring(job.interval or 0), tostring(job.method or NAmanage.GetAutoFireDefaultMethod(kind)), mode)
			entries[#entries + 1] = {
				id = tostring(id),
				job = job,
				label = label,
			}
		end
	end
	table.sort(entries, function(a, b)
		return tostring(a.label) < tostring(b.label)
	end)
	return entries
end

NAmanage.syncJobDD = function()
	local wantedId = NAStuff.MgmtUI.jobSelId or NAStuff.jobMap[NAStuff.MgmtUI.jobSel or ""]
	NAStuff.jobMap = {}
	const reverseMap = {}
	local options = {}
	const entries = NAmanage.GetAutomationJobs()
	for i = 1, #entries do
		const entry = entries[i]
		options[#options + 1] = entry.label
		NAStuff.jobMap[entry.label] = entry.id
		reverseMap[entry.id] = entry.label
	end
	if #options == 0 then
		options = { "None" }
	end
	if NAgui.setDropdownOptions then
		NAgui.setDropdownOptions(NAStuff.jobLbl, options)
	end
	local sel = type(wantedId) == "string" and reverseMap[wantedId] or nil
	if not sel then
		sel = "None"
		wantedId = nil
	end
	NAStuff.MgmtUI.jobSel = sel
	NAStuff.MgmtUI.jobSelId = wantedId
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue(NAStuff.jobLbl, sel, { fire = false })
	end
end

NAmanage.PauseLoop = function(loopKey)
	const loopData = type(loopKey) == "string" and Loops[loopKey] or nil
	if not loopData then
		return false, "Loop not found."
	end
	if loopData.running ~= true then
		return false, "Loop is already paused."
	end
	loopData.running = false
	if loopData.key then
		NAlib.disconnect(loopData.key)
	end
	return true, loopData
end

NAmanage.ResumeLoop = function(loopKey)
	const loopData = type(loopKey) == "string" and Loops[loopKey] or nil
	if not loopData then
		return false, "Loop not found."
	end
	if loopData.running == true then
		return false, "Loop is already running."
	end
	loopData.running = true
	local ok, message = NAmanage.ConnectLoop(loopKey)
	if not ok then
		loopData.running = false
		return false, message or "Unable to resume loop."
	end
	return true, loopData
end

NAmanage.RunLoopOnce = function(loopKey)
	const loopData = type(loopKey) == "string" and Loops[loopKey] or nil
	if not loopData then
		return false, "Loop not found."
	end
	local ok, err = pcall(function()
		loopData.command(Unpack(loopData.args or {}))
	end)
	if not ok then
		return false, "Loop command failed: "..tostring(err)
	end
	return true, loopData
end

NAmanage.UpdateLoop = function(loopKey, interval, method)
	const loopData = type(loopKey) == "string" and Loops[loopKey] or nil
	if not loopData then
		return false, "Loop not found."
	end
	const value = tonumber(interval)
	if value == nil or value < 0 then
		return false, "Loop delay must be a number at or above 0."
	end
	loopData.interval = value
	loopData.method = NAmanage.SanitizeLoopMethod(method or loopData.method or NAStuff.LoopMethod)
	if loopData.running == true then
		local ok, message = NAmanage.ConnectLoop(loopKey)
		if not ok then
			return false, message or "Unable to rebind loop."
		end
	end
	return true, loopData
end

NAmanage.StopAllLoops = function()
	const keys = {}
	for key in Loops do
		keys[#keys + 1] = key
	end
	local stopped = 0
	for i = 1, #keys do
		const ok = NAmanage.StopLoop(keys[i])
		if ok then
			stopped += 1
		end
	end
	return stopped
end

NAmanage.RunAutoExecEntry = function(entry)
	if type(entry) ~= "table" or type(entry.command) ~= "string" then
		return false, "No AutoExec command selected."
	end
	if NAStuff.AutoExecBlockedCommands[NAmanage.resolveCommandName(entry.command) or entry.command] then
		return false, "Command is blocked from AutoExec."
	end
	const run = { entry.command }
	if type(entry.args) == "string" and entry.args ~= "" then
		const parsed = ParseArguments(entry.args)
		if type(parsed) == "table" then
			for i = 1, #parsed do
				run[#run + 1] = parsed[i]
			end
		end
	end
	Spawn(function()
		pcall(cmd.run, run)
	end)
	return true, NAmanage.FmtAExec(entry.command, entry.args)
end

NAmanage.RunAllAutoExec = function()
	const entries = NAmanage.GetAExec()
	local count = 0
	for i = 1, #entries do
		if NAmanage.RunAutoExecEntry(entries[i]) then count += 1 end
	end
	return count
end

NAmanage.ReplaceAEXTxt = function(oldCommand, oldArgs, rawText)
	const data = NAmanage.EnsureAEX(true)
	if not data then return false, "AutoExec storage could not be loaded; no changes saved." end
	const index = NAmanage.FindAEX(oldCommand, oldArgs)
	if not index then
		return false, "Selected AutoExec command no longer exists."
	end
	const parsed = ParseArguments(tostring(rawText or ""))
	if type(parsed) ~= "table" or not parsed[1] then
		return false, "Enter a replacement command."
	end
	const rawName = Lower(tostring(parsed[1]))
	const canonical = NAmanage.resolveCommandName(rawName)
	if not canonical then
		return false, "Command ["..rawName.."] does not exist"
	end
	if NAStuff.AutoExecBlockedCommands[canonical] then
		return false, "Command ["..canonical.."] is blocked."
	end
	table.remove(parsed, 1)
	const argString = #parsed > 0 and Concat(parsed, " ") or ""
	const duplicateIndex = NAmanage.FindAEX(canonical, argString)
	if duplicateIndex and duplicateIndex ~= index then
		return false, "Already in AutoExec: "..NAmanage.FmtAExec(canonical, argString)
	end
	data.commands[index] = { c = canonical, a = argString }
	if not NAmanage.AutoExecSave(data) then
		return false, "Failed to save AutoExec changes."
	end
	return true, NAmanage.FmtAExec(canonical, argString)
end

NAmanage.ExportAutoExecText = function()
	const entries = NAmanage.GetAExec()
	const lines = {}
	for i = 1, #entries do
		lines[i] = entries[i].display
	end
	return Concat(lines, "\n"), #entries
end

NAmanage.ManagementCountConnections = function()
	local groups = 0
	local total = 0
	if type(NAStuff.conns) ~= "table" then
		return groups, total
	end
	const names = {}
	for name in NAStuff.conns do
		names[#names + 1] = name
	end
	for i = 1, #names do
		const count = type(NAmanage.prnCon) == "function" and NAmanage.prnCon(names[i]) or 0
		if count > 0 then
			groups += 1
			total += count
		end
	end
	return groups, total
end

NAmanage.GetStartupPerformanceSnapshot = function()
	const perf = NAStuff and NAStuff.StartupPerformance
	if type(perf) ~= "table" then
		return nil
	end
	const function copyList(list, limit)
		const out = {}
		if type(list) == "table" then
			for i = 1, math.min(#list, limit or 12) do
				const item = list[i]
				if type(item) == "table" then
					out[#out + 1] = {
						name = item.name,
						at = item.at,
						elapsed = item.elapsed,
						dt = item.dt,
						attempt = item.attempt,
						index = item.index,
						ok = item.ok,
					}
				end
			end
		end
		return out
	end
	return {
		finished = perf.finished == true,
		elapsed = perf.elapsed,
		totalElapsed = perf.totalElapsed,
		readyElapsed = perf.readyElapsed,
		readyBeforeSettings = perf.readyBeforeSettings,
		finishedStatus = perf.finishedStatus,
		reloadIndex = perf.reloadIndex,
		maxFrame = perf.maxFrame,
		frames = perf.frames,
		spikes = copyList(perf.spikes, 12),
		stages = copyList(perf.stages, 24),
		uiFetchElapsed = perf.uiFetchElapsed,
		uiPrepareElapsed = perf.uiPrepareElapsed,
		uiCompileElapsed = perf.uiCompileElapsed,
		uiLoaderRunElapsed = perf.uiLoaderRunElapsed,
		uiRegisterElapsed = perf.uiRegisterElapsed,
		uiWaitElapsed = perf.uiWaitElapsed,
		uiWaitOk = perf.uiWaitOk,
		uiManagerElapsed = perf.uiManagerElapsed,
		uiRunAttempts = copyList(perf.uiRunAttempts, 12),
		loaderTasks = copyList(perf.loaderTasks, 16),
		uiSourceInstances = perf.uiSourceInstances,
		instanceYields = perf.instanceYields,
		settingsYields = perf.settingsYields,
		workYields = perf.workYields,
		workWaitElapsed = perf.workWaitElapsed,
		commandYields = perf.commandYields,
		instanceNameElapsed = perf.instanceNameElapsed,
		instanceNameCount = perf.instanceNameCount,
		settingsBuildElapsed = perf.settingsBuildElapsed,
		settingsBuildOk = perf.settingsBuildOk,
		autoExecCount = perf.autoExecCount,
		autoExecElapsed = perf.autoExecElapsed,
		autoExecTotalElapsed = perf.autoExecTotalElapsed,
		autoExecMaxElapsed = perf.autoExecMaxElapsed,
		autoExecMaxCommand = perf.autoExecMaxCommand,
		autoExecCommands = copyList(perf.autoExecCommands, 20),
		staffwatchScanElapsed = perf.staffwatchScanElapsed,
		staffwatchScanPlayers = perf.staffwatchScanPlayers,
		assetPreloadDelay = perf.assetPreloadDelay,
		assetScanElapsed = perf.assetScanElapsed,
		assetPreloadElapsed = perf.assetPreloadElapsed,
		assetPreloadTotal = perf.assetPreloadTotal,
		assetPreloadLowImpact = perf.assetPreloadLowImpact,
		assetPreloadChunkSize = perf.assetPreloadChunkSize,
		assetPreloadChunkYield = perf.assetPreloadChunkYield,
		assetPreloadChunks = perf.assetPreloadChunks,
		assetPreloadMaxChunk = perf.assetPreloadMaxChunk,
	}
end

NAmanage.GetManagementSnapshot = function()
	local loopsRunning = 0
	local loopsPaused = 0
	for _, loopData in Loops do
		if type(loopData) == "table" and loopData.running == true then
			loopsRunning += 1
		else
			loopsPaused += 1
		end
	end

	const jobCounts = {
		prompt = 0,
		click = 0,
		touch = 0,
		remote = 0,
		other = 0,
	}
	local jobsTotal = 0
	if type(NAjobs) == "table" and type(NAjobs.jobs) == "table" then
		for _, job in NAjobs.jobs do
			jobsTotal += 1
			local kind = type(job) == "table" and tostring(job.kind or "other") or "other"
			if jobCounts[kind] == nil then
				kind = "other"
			end
			jobCounts[kind] += 1
		end
	end

	const autoExecCount = #NAmanage.GetAExec()
	local connGroups, connTotal = NAmanage.ManagementCountConnections()
	const memory = tonumber(NAmanage.getMemoryMb and NAmanage.getMemoryMb())
	const fps = tonumber(NAmanage.getRealFPS and NAmanage.getRealFPS()) or 0
	const ping = tonumber(NAmanage.GetDataPingMs and NAmanage.GetDataPingMs()) or 0
	const uptime = math.max(0, os.clock() - (tonumber(NASESSIONSTARTEDIDK) or os.clock()))
	const hours = math.floor(uptime / 3600)
	const minutes = math.floor((uptime % 3600) / 60)
	const seconds = math.floor(uptime % 60)
	const uptimeText = hours > 0 and Format("%dh %02dm %02ds", hours, minutes, seconds) or Format("%dm %02ds", minutes, seconds)

	return {
		loopsRunning = loopsRunning,
		loopsPaused = loopsPaused,
		autoExecCount = autoExecCount,
		jobsTotal = jobsTotal,
		jobCounts = jobCounts,
		connGroups = connGroups,
		connTotal = connTotal,
		memory = memory,
		fps = fps,
		ping = ping,
		uptime = uptimeText,
		placeId = tostring(game.PlaceId),
		gameId = tostring(game.GameId),
		jobId = tostring(game.JobId),
		startupPerformance = type(NAmanage.GetStartupPerformanceSnapshot) == "function" and NAmanage.GetStartupPerformanceSnapshot() or nil,
	}
end

NAmanage.RefreshManagementSummary = function()
	const snapshot = NAmanage.GetManagementSnapshot()
	const commandText = Format("Loops: %d running / %d paused | AutoExec: %d", snapshot.loopsRunning, snapshot.loopsPaused, snapshot.autoExecCount)
	const automationText = Format("Jobs: %d | Prompt %d | Click %d | Touch %d | Remote %d", snapshot.jobsTotal, snapshot.jobCounts.prompt, snapshot.jobCounts.click, snapshot.jobCounts.touch, snapshot.jobCounts.remote)
	const memoryText = snapshot.memory and Format("%.1f MB", snapshot.memory) or "Unknown"
	const clientText = Format("FPS %d | Ping %d ms | Memory %s | Connections %d/%d | Uptime %s", snapshot.fps, snapshot.ping, memoryText, snapshot.connTotal, snapshot.connGroups, snapshot.uptime)

	const function updateInfo(box, value)
		if box and box.Parent and box.Text ~= value then
			box.Text = value
		end
	end
	updateInfo(NAStuff.MgmtCommandInfo, commandText)
	updateInfo(NAStuff.MgmtAutomationInfo, automationText)
	updateInfo(NAStuff.MgmtClientInfo, clientText)
	return snapshot
end

NAmanage.FormatManagementSnapshot = function(snapshot)
	snapshot = type(snapshot) == "table" and snapshot or NAmanage.GetManagementSnapshot()
	const memoryText = snapshot.memory and Format("%.2f MB", snapshot.memory) or "Unknown"
	return Concat({
		"Nameless Admin Runtime Snapshot",
		"PlaceId: "..snapshot.placeId,
		"GameId: "..snapshot.gameId,
		"JobId: "..snapshot.jobId,
		"Uptime: "..snapshot.uptime,
		Format("FPS: %d", snapshot.fps),
		Format("Ping: %d ms", snapshot.ping),
		"Memory: "..memoryText,
		Format("Command loops: %d running, %d paused", snapshot.loopsRunning, snapshot.loopsPaused),
		Format("AutoExec entries: %d", snapshot.autoExecCount),
		Format("Automation jobs: %d (prompt %d, click %d, touch %d, remote %d, other %d)", snapshot.jobsTotal, snapshot.jobCounts.prompt, snapshot.jobCounts.click, snapshot.jobCounts.touch, snapshot.jobCounts.remote, snapshot.jobCounts.other),
		Format("Tracked connections: %d across %d groups", snapshot.connTotal, snapshot.connGroups),
	}, "\n")
end

NAmanage.GetRecentClientLogs = function(limit, filter)
	limit = math.clamp(math.floor(tonumber(limit) or 100), 10, 1000)
	filter = tostring(filter or "All")
	if not Services.LogService then
		return false, "LogService is unavailable."
	end
	local ok, history = pcall(function()
		if type(__lt) == "table" and type(__lt.cm) == "function" then
			return __lt.cm("LogService", "GetLogHistory")
		end
		return Services.LogService:GetLogHistory()
	end)
	if not ok or type(history) ~= "table" then
		return false, "Unable to read client logs."
	end
	const reversed = {}
	for i = #history, 1, -1 do
		const entry = history[i]
		if type(entry) == "table" then
			const messageType = tostring(entry.messageType or entry.MessageType or "Output")
			const lowerType = Lower(messageType)
			const include = filter == "All"
				or (filter == "Warnings & Errors" and (Find(lowerType, "warning", 1, true) or Find(lowerType, "error", 1, true)))
				or (filter == "Errors Only" and Find(lowerType, "error", 1, true))
			if include then
				const message = tostring(entry.message or entry.Message or "")
				const timestamp = entry.timestamp or entry.Timestamp
				const prefix = timestamp ~= nil and ("["..tostring(timestamp).."] ") or ""
				reversed[#reversed + 1] = prefix.."["..messageType.."] "..message
				if #reversed >= limit then
					break
				end
			end
		end
	end
	const lines = {}
	for i = #reversed, 1, -1 do
		lines[#lines + 1] = reversed[i]
	end
	return true, Concat(lines, "\n"), #lines
end

NAmanage.SetManagementAutoRefresh = function(enabled, opts)
	const state = enabled == true
	NAStuff.ManagementAutoRefresh = state
	if not opts or opts.save ~= false then
		pcall(NAmanage.NASettingsSet, "managementAutoRefresh", state)
	end
	NAlib.disconnect("ManagementDashboardAutoRefresh")
	if state and Services.RunService and Services.RunService.Heartbeat then
		local elapsed = 0
		NAlib.connect("ManagementDashboardAutoRefresh", Services.RunService.Heartbeat:Connect(function(dt)
			elapsed += tonumber(dt) or 0
			const interval = math.clamp(tonumber(NAStuff.ManagementRefreshInterval) or 2, 0.5, 10)
			if elapsed >= interval then
				elapsed %= interval
				if type(NAmanage.RefreshManagementSummary) == "function" then
					NAmanage.RefreshManagementSummary()
				end
			end
		end))
	end
	return state
end

NAgui.addSection("Command Loop Manager")

NAgui.addDropdown("Command Loop Method", NAStuff.LoopMethodOptions or { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }, NAmanage.SanitizeLoopMethod(NAStuff.LoopMethod), function(sel)
	const txt = NAmanage.getDDTxt(sel) or "PostSimulation"
	const picked = NAmanage.SetLoopMethod(txt, { save = true; rebind = true })
	NAStuff.MgmtUI.loopMethod = picked
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue("Command Loop Method", picked, { fire = false })
		NAgui.setDropdownValue("Selected Loop Method", picked, { fire = false })
	end
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
	DoNotif("Command loop method set to "..picked, 2)
end)

NAgui.addInput("Loop Command", "command arguments", NAStuff.MgmtUI.loopCmd, function(text)
	NAStuff.MgmtUI.loopCmd = tostring(text or "")
end)

NAgui.addInput("Loop Delay", "seconds (0 = every frame)", NAStuff.MgmtUI.loopDel, function(text)
	NAStuff.MgmtUI.loopDel = tostring(text or "")
end)

NAgui.addDropdown("Selected Loop Method", NAStuff.LoopMethodOptions or { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }, NAStuff.MgmtUI.loopMethod, function(sel)
	NAStuff.MgmtUI.loopMethod = NAmanage.SanitizeLoopMethod(NAmanage.getDDTxt(sel) or NAStuff.LoopMethod)
end)

NAgui.addButton("Start Loop", function()
	const parsed = ParseArguments(tostring(NAStuff.MgmtUI.loopCmd or ""))
	if type(parsed) ~= "table" or not parsed[1] then
		DoNotif("Enter a command to loop.", 2)
		return
	end
	const cmdName = parsed[1]
	table.remove(parsed, 1)
	const interval = tonumber(NAStuff.MgmtUI.loopDel)
	if interval == nil then
		DoNotif("Loop delay must be a number.", 2)
		return
	end
	local ok, result, loopData = NAmanage.StartLoop(cmdName, parsed, interval, NAStuff.MgmtUI.loopMethod)
	if not ok then
		DoNotif(result, 2)
		return
	end
	NAStuff.MgmtUI.loopSelKey = result
	DoNotif("Loop started for '"..cmdName.."' with delay: "..loopData.interval.."s. Method: "..(loopData.method or NAmanage.SanitizeLoopMethod(NAStuff.LoopMethod))..". Args: "..NAmanage.FmtLoop(loopData.args), 2)
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addDropdown(NAStuff.loopLbl, { "None" }, "None", function(sel)
	const txt = NAmanage.getDDTxt(sel) or "None"
	NAStuff.MgmtUI.loopSel = txt
	NAStuff.MgmtUI.loopSelKey = NAStuff.loopMap[txt]
end)

NAgui.addButton("Load Selected Loop", function()
	local _, loopData = NAmanage.GetLoopBySelection()
	if not loopData then
		DoNotif("No command loop selected.", 2)
		return
	end
	local commandText = tostring(loopData.commandName or "")
	if type(loopData.args) == "table" and #loopData.args > 0 then
		commandText ..= " "..Concat(loopData.args, " ")
	end
	NAStuff.MgmtUI.loopCmd = commandText
	NAStuff.MgmtUI.loopDel = tostring(loopData.interval or 0)
	NAStuff.MgmtUI.loopMethod = NAmanage.SanitizeLoopMethod(loopData.method or NAStuff.LoopMethod)
	if NAgui.setInputValue then
		NAgui.setInputValue("Loop Command", commandText)
		NAgui.setInputValue("Loop Delay", NAStuff.MgmtUI.loopDel)
	end
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue("Selected Loop Method", NAStuff.MgmtUI.loopMethod, { fire = false })
	end
	DoNotif("Selected loop loaded into the editor.", 2)
end)

NAgui.addButton("Apply Selected Loop Changes", function()
	const key = NAmanage.GetLoopBySelection()
	if not key then
		DoNotif("No command loop selected.", 2)
		return
	end
	local ok, result = NAmanage.UpdateLoop(key, NAStuff.MgmtUI.loopDel, NAStuff.MgmtUI.loopMethod)
	if not ok then
		DoNotif(result, 2)
		return
	end
	DoNotif("Updated loop delay to "..tostring(result.interval).."s and method to "..tostring(result.method)..".", 2)
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Run Selected Loop Once", function()
	const key = NAmanage.GetLoopBySelection()
	if not key then
		DoNotif("No command loop selected.", 2)
		return
	end
	local ok, result = NAmanage.RunLoopOnce(key)
	DoNotif(ok and ("Ran loop once: "..tostring(result.commandName)) or result, 2)
end)

NAgui.addButton("Pause / Resume Selected Loop", function()
	local key, loopData = NAmanage.GetLoopBySelection()
	if not key or not loopData then
		DoNotif("No command loop selected.", 2)
		return
	end
	local ok, result
	if loopData.running == true then
		ok, result = NAmanage.PauseLoop(key)
	else
		ok, result = NAmanage.ResumeLoop(key)
	end
	if not ok then
		DoNotif(result, 2)
		return
	end
	DoNotif("Loop "..(result.running == true and "resumed" or "paused")..": "..tostring(result.commandName), 2)
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Stop Selected Loop", function()
	const loopKey = NAmanage.GetLoopBySelection()
	if not loopKey then
		DoNotif("No active loop selected.", 2)
		NAmanage.syncLoopDD()
		return
	end
	local ok, result = NAmanage.StopLoop(loopKey)
	if not ok then
		DoNotif(result, 2)
		NAmanage.syncLoopDD()
		return
	end
	NAStuff.MgmtUI.loopSelKey = nil
	DoNotif("Stopped loop: '"..result.commandName.."' with args: "..NAmanage.FmtLoop(result.args), 2)
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Stop All Command Loops", function()
	const stopped = NAmanage.StopAllLoops()
	NAStuff.MgmtUI.loopSelKey = nil
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
	DoNotif(stopped > 0 and ("Stopped "..tostring(stopped).." command loop"..(stopped == 1 and "" or "s")..".") or "No command loops were active.", 2)
end)

NAgui.addButton("Refresh Loop List", function()
	NAmanage.syncLoopDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addSection("AutoExec Manager")

NAgui.addInput("AutoExec Command", "command arguments", NAStuff.MgmtUI.aexecCmd, function(text)
	NAStuff.MgmtUI.aexecCmd = tostring(text or "")
end)

NAgui.addButton("Add AutoExec Entry", function()
	local ok, message = NAmanage.AddAEXTxt(NAStuff.MgmtUI.aexecCmd)
	if not ok then
		DoNotif(message, 2)
		return
	end
	NAStuff.MgmtUI.aexecSel = message
	DoNotif("Added to AutoExec: "..message, 2)
	NAmanage.syncAeDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addDropdown(NAStuff.aeLbl, { "None" }, "None", function(sel)
	const txt = NAmanage.getDDTxt(sel) or "None"
	NAStuff.MgmtUI.aexecSel = txt
end)

NAgui.addButton("Load Selected AutoExec", function()
	const entry = NAStuff.aeMap[NAStuff.MgmtUI.aexecSel or ""]
	if not entry then
		DoNotif("No AutoExec command selected.", 2)
		return
	end
	const textValue = NAmanage.FmtAExec(entry.command, entry.args)
	NAStuff.MgmtUI.aexecCmd = textValue
	if NAgui.setInputValue then
		NAgui.setInputValue("AutoExec Command", textValue)
	end
	DoNotif("Selected AutoExec entry loaded into the editor.", 2)
end)

NAgui.addButton("Replace Selected AutoExec", function()
	const entry = NAStuff.aeMap[NAStuff.MgmtUI.aexecSel or ""]
	if not entry then
		DoNotif("No AutoExec command selected.", 2)
		return
	end
	local ok, message = NAmanage.ReplaceAEXTxt(entry.command, entry.args, NAStuff.MgmtUI.aexecCmd)
	if not ok then
		DoNotif(message, 2)
		return
	end
	NAStuff.MgmtUI.aexecSel = message
	DoNotif("Replaced AutoExec entry with: "..message, 2)
	NAmanage.syncAeDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Run Selected AutoExec Now", function()
	const entry = NAStuff.aeMap[NAStuff.MgmtUI.aexecSel or ""]
	local ok, message = NAmanage.RunAutoExecEntry(entry)
	DoNotif(ok and ("Ran AutoExec: "..message) or message, 2)
end)

NAgui.addButton("Run All AutoExec Now", function()
	const count = NAmanage.RunAllAutoExec()
	DoNotif(count > 0 and ("Ran "..tostring(count).." AutoExec command"..(count == 1 and "" or "s")..".") or "No AutoExec commands are stored.", 2)
end)

NAgui.addButton("Remove Selected AutoExec", function()
	const aeEnt = NAStuff.aeMap[NAStuff.MgmtUI.aexecSel or ""]
	if not aeEnt then
		DoNotif("No AutoExec command selected.", 2)
		NAmanage.syncAeDD()
		return
	end
	local ok, message = NAmanage.DelAEX(aeEnt.command, aeEnt.args)
	if not ok then
		DoNotif(message, 2)
		NAmanage.syncAeDD()
		return
	end
	NAStuff.MgmtUI.aexecSel = "None"
	DoNotif("Removed AutoExec command: "..message, 2)
	NAmanage.syncAeDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Export AutoExec List", function()
	local payload, count = NAmanage.ExportAutoExecText()
	if count == 0 then
		DoNotif("No AutoExec commands are stored.", 2)
		return
	end
	local ok, message = NAmanage.ManagementClipboardSet(payload)
	DoNotif(ok and ("Copied "..tostring(count).." AutoExec command"..(count == 1 and "" or "s")..".") or message, 2)
end)

NAgui.addButton("Clear All AutoExec", function()
	local ok, result = NAmanage.ClrAEX()
	if not ok then
		DoNotif(result, 2)
		return
	end
	NAStuff.MgmtUI.aexecSel = "None"
	DoNotif("Cleared "..tostring(result).." AutoExec command"..(result == 1 and "" or "s"), 2)
	NAmanage.syncAeDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Refresh AutoExec List", function()
	NAmanage.syncAeDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addSection("Automation Job Manager")

NAgui.addDropdown(NAStuff.jobLbl, { "None" }, "None", function(sel)
	const txt = NAmanage.getDDTxt(sel) or "None"
	NAStuff.MgmtUI.jobSel = txt
	NAStuff.MgmtUI.jobSelId = NAStuff.jobMap[txt]
end)

NAgui.addDropdown("Automation Job Type", { "All", "Prompt", "Click", "Touch", "Remote" }, NAStuff.MgmtUI.jobKind, function(sel)
	NAStuff.MgmtUI.jobKind = NAmanage.getDDTxt(sel) or "All"
end)

NAgui.addButton("Stop Selected Automation Job", function()
	const id = NAStuff.MgmtUI.jobSelId or NAStuff.jobMap[NAStuff.MgmtUI.jobSel or ""]
	if not id or not (NAjobs.jobs and NAjobs.jobs[id]) then
		DoNotif("No automation job selected.", 2)
		NAmanage.syncJobDD()
		return
	end
	NAjobs.stopById(id)
	NAStuff.MgmtUI.jobSelId = nil
	DoNotif("Stopped automation job: "..tostring(id), 2)
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Stop Selected Automation Type", function()
	const picked = tostring(NAStuff.MgmtUI.jobKind or "All")
	if picked == "All" then
		const count = #NAmanage.GetAutomationJobs()
		NAjobs.stopAll()
		DoNotif(count > 0 and ("Stopped "..tostring(count).." automation job"..(count == 1 and "" or "s")..".") or "No automation jobs were active.", 2)
	else
		const kind = Lower(picked)
		local count = 0
		for _, entry in NAmanage.GetAutomationJobs() do
			if type(entry.job) == "table" and tostring(entry.job.kind) == kind then
				count += 1
			end
		end
		NAjobs.stopByKind(kind)
		DoNotif(count > 0 and ("Stopped "..tostring(count).." "..kind.." automation job"..(count == 1 and "" or "s")..".") or ("No "..kind.." automation jobs were active."), 2)
	end
	NAStuff.MgmtUI.jobSelId = nil
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addButton("Stop All Automation Jobs", function()
	const count = #NAmanage.GetAutomationJobs()
	NAjobs.stopAll()
	NAStuff.MgmtUI.jobSelId = nil
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
	DoNotif(count > 0 and ("Stopped "..tostring(count).." automation job"..(count == 1 and "" or "s")..".") or "No automation jobs were active.", 2)
end)

NAgui.addButton("Refresh Automation List", function()
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
end)

NAgui.addSection("MCP Bridge")
for _, spec in NAmanage.MCPOptionFields do
	const key, title = spec[1], spec[3]
	NAgui.addToggle(title, NAStuff.MCP[key] == true, function(value)
		const enabled = value == true
		NAmanage.MCPUpdateOptions({[key] = enabled})
		DoNotif(title.." "..(enabled and "enabled" or "disabled")..".", 2)
	end)
	NAmanage.RegisterToggleAutoSync(title, function()
		return NAStuff.MCP[key] == true
	end)
end

NAgui.addButton("Restore MCP Defaults", function()
	NAmanage.MCPUpdateOptions({reset = true})
	NAmanage.RunUIAutoSync()
	DoNotif("MCP defaults restored.", 2)
end)

NAgui.addInfo("MCP AI Identity", "Model + AI/MCP tool handshake is mandatory before MCP commands, reads, logs, snapshots, or UI access.")

NAgui.addButton("Show MCP AI Identity", function()
	const identity = type(NAmanage.MCPIdentitySnapshot) == "function" and NAmanage.MCPIdentitySnapshot() or nil
	if not identity then
		DoNotif("No AI is identified. Operational MCP helpers are blocked until identify/handshake provides model + tool.", 4, "MCP AI Identity")
		return
	end
	const provider = identity.provider ~= "" and identity.provider or "Unknown"
	const client = identity.client ~= "" and identity.client or "Unknown"
	DoNotif("Tool: "..identity.tool.."\nModel: "..identity.model.."\nClient: "..client.."\nProvider: "..provider, 5, "MCP AI Identity")
end)

NAgui.addButton("Reset MCP AI Identity", function()
	NAStuff.MCP = type(NAStuff.MCP) == "table" and NAStuff.MCP or {}
	const identity = type(NAmanage.MCPIdentitySnapshot) == "function" and NAmanage.MCPIdentitySnapshot() or nil
	if identity and type(NAmanage.MCPNotifyActivity) == "function" then
		pcall(NAmanage.MCPNotifyActivity, "AI identity reset", NAmanage.MCPIdentityLabel(identity), { force = true, identity = identity, duration = 3 })
	end
	NAStuff.MCP.identity = nil
	NAStuff.MCP.actor = ""
	DoNotif("MCP AI identity cleared. The next operational helper must identify its model + tool again.", 3.5, "MCP AI Identity")
end)

NAgui.addSection("Runtime Dashboard")

NAStuff.MgmtCommandInfo = NAgui.addInfo("Command Runtime", "Loading...")
NAStuff.MgmtAutomationInfo = NAgui.addInfo("Automation Runtime", "Loading...")
NAStuff.MgmtClientInfo = NAgui.addInfo("Client Runtime", "Loading...", {
	textScaled = false;
	minTextSize = 9;
})

NAgui.addToggle("Auto-refresh Management Dashboard", NAStuff.ManagementAutoRefresh == true, function(v)
	NAmanage.SetManagementAutoRefresh(v == true, { save = true })
	NAmanage.RefreshManagementSummary()
	DoNotif("Management dashboard auto-refresh "..(v and "enabled" or "disabled")..".", 2)
end)
NAmanage.RegisterToggleAutoSync("Auto-refresh Management Dashboard", function()
	return NAStuff.ManagementAutoRefresh == true
end)

NAgui.addSlider("Dashboard Refresh Interval", 0.5, 10, math.clamp(tonumber(NAStuff.ManagementRefreshInterval) or 2, 0.5, 10), 0.5, " s", function(value)
	const clamped = math.clamp(tonumber(value) or 2, 0.5, 10)
	NAStuff.ManagementRefreshInterval = clamped
	pcall(NAmanage.NASettingsSet, "managementRefreshInterval", clamped)
end)

NAgui.addButton("Refresh Management Dashboard", function()
	NAmanage.syncLoopDD()
	NAmanage.syncAeDD()
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
	DoNotif("Management dashboard refreshed.", 2)
end)

NAgui.addButton("Copy Runtime Snapshot", function()
	const snapshot = NAmanage.RefreshManagementSummary()
	local ok, message = NAmanage.ManagementClipboardSet(NAmanage.FormatManagementSnapshot(snapshot))
	DoNotif(ok and "Runtime snapshot copied." or message, 2)
end)

NAgui.addButton("Prune Stale Runtime State", function()
	local ok, err = pcall(NAmanage.pruneRuntimeInstanceState)
	if type(NAindex) == "table" and type(NAindex.pruneCaches) == "function" then
		pcall(NAindex.pruneCaches)
	end
	NAmanage.syncLoopDD()
	NAmanage.syncJobDD()
	NAmanage.RefreshManagementSummary()
	DoNotif(ok and "Stale runtime state and caches were pruned." or ("Runtime prune failed: "..tostring(err)), 2)
end)

NAgui.addSection("Client Log Export")

NAgui.addDropdown("Log Copy Filter", { "All", "Warnings & Errors", "Errors Only" }, NAStuff.MgmtUI.logFilter, function(sel)
	const picked = NAmanage.getDDTxt(sel) or "All"
	NAStuff.MgmtUI.logFilter = picked
	NAStuff.ManagementLogFilter = picked
	pcall(NAmanage.NASettingsSet, "managementLogFilter", picked)
end)

NAgui.addInput("Log Lines to Copy", "10 - 1000", NAStuff.MgmtUI.logLines, function(text)
	const value = math.clamp(math.floor(tonumber(text) or tonumber(NAStuff.ManagementLogLines) or 100), 10, 1000)
	NAStuff.MgmtUI.logLines = tostring(value)
	NAStuff.ManagementLogLines = value
	pcall(NAmanage.NASettingsSet, "managementLogLines", value)
	if NAgui.setInputValue then
		NAgui.setInputValue("Log Lines to Copy", tostring(value))
	end
end)

NAgui.addButton("Copy Recent Client Logs", function()
	local ok, payload, count = NAmanage.GetRecentClientLogs(NAStuff.MgmtUI.logLines, NAStuff.MgmtUI.logFilter)
	if not ok then
		DoNotif(payload, 2)
		return
	end
	if count == 0 then
		DoNotif("No client logs matched the selected filter.", 2)
		return
	end
	local copied, message = NAmanage.ManagementClipboardSet(payload)
	DoNotif(copied and ("Copied "..tostring(count).." client log line"..(count == 1 and "" or "s")..".") or message, 2)
end)

NAgui.addButton("Clear Last Command Replay", function()
	NAStuff._lastCommand = nil
	NAStuff._prevCommand = nil
	DoNotif("Last-command replay history cleared.", 2)
end)

NAgui.addSection("Dev Console")

NAgui.addToggle("Force rconsole To NA Console", NAStuff.ForceRconsoleNAConsole == true, function(v)
	pcall(NAmanage.SetForceRconsoleNAConsole, v == true, {
		save = true;
	})
end)
NAmanage.RegisterToggleAutoSync("Force rconsole To NA Console", function()
	return NAStuff.ForceRconsoleNAConsole == true
end)
NAgui.addInfo("Console Output Help", "Off by default. Turn this on to send executor console messages to NA. Scripts that ask for typed answers in the executor console may not work with this on.")

NAgui.addToggle("Debug Notifications", NAStuff.nuhuhNotifs, function(v)
	NAStuff.nuhuhNotifs = v
	DoNotif("Debug Notifications "..(v and "Enabled" or "Disabled"), 2)
	NAmanage.NASettingsSet("notifsToggle", v)
end)
NAmanage.RegisterToggleAutoSync("Debug Notifications", function()
	return NAStuff.nuhuhNotifs == true
end)

buildDevConsoleControls()

NAmanage.syncLoopDD()
NAmanage.syncAeDD()
NAmanage.syncJobDD()
NAmanage.RefreshManagementSummary()
NAmanage.SetManagementAutoRefresh(NAStuff.ManagementAutoRefresh == true, { save = false })

NAgui.addTab(NA_TABS.TAB_FFLAGS, { order = 11, textIcon = "flag" })
NAgui.setTab(NA_TABS.TAB_FFLAGS)

do
const NAFFlags = NAmanage.NAFFlags or {}
NAmanage.NAFFlags = NAFFlags

NAFFlags.whitelist = {
	{ name = "GameBasicSettingsFramerateCap5", default = true, valueType = "boolean", category = "FPS & Frame Timing" };
	{ name = "DebugDisplayFPS", default = true, valueType = "boolean", category = "FPS & Frame Timing" };
	{ name = "MaxFrameBufferSize", default = 4, valueType = "number", category = "FPS & Frame Timing" };
	{ name = "DebugPerfMode", default = true, valueType = "boolean", category = "FPS & Frame Timing" };
	{ name = "TaskSchedulerTargetFps", default = 2147483647, valueType = "number", category = "FPS & Frame Timing" };
	{ name = "TaskSchedulerLimitTargetFpsTo2402", default = false, valueType = "boolean", category = "FPS & Frame Timing" };
	{ name = "GameBasicSettingsFramerateCap", default = 0, valueType = "number", category = "FPS & Frame Timing" };
	{ name = "EnableFPSAndFrameTime", default = true, valueType = "boolean", category = "FPS & Frame Timing" };
	{ name = "PerformanceControlRespectUserFpsOverridden", default = true, valueType = "boolean", category = "FPS & Frame Timing" };

	{ name = "FullscreenTitleBarTriggerDelayMillis", default = 3600000, valueType = "number", category = "Rendering API & Display" };
	{ name = "HandleAltEnterFullscreenManually", default = false, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DebugGraphicsPreferD3D11", default = false, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DebugGraphicsPreferD3D11FL10", default = false, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DebugGraphicsPreferVulkan", default = true, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DebugGraphicsPreferOpenGL", default = false, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DebugGraphicsDisableDirect3D11", default = true, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "RenderCheckThreading", default = true, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "DisableDPIScale", default = true, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "GraphicsGLEnableHQShadersExclusion", default = true, valueType = "boolean", category = "Rendering API & Display" };
	{ name = "GraphicsGLEnableSuperHQShadersExclusion", default = true, valueType = "boolean", category = "Rendering API & Display" };

	{ name = "LCCageDeformLimit", default = -1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "RobloxGuiBlurIntensity", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "RenderShadowmapBias", default = -1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "DebugForceMSAASamples", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "TextureQualityOverrideEnabled", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "TextureQualityOverride", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "TextureCompositorLowResFactor", default = 1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "PerformanceControlTextureQualityBestUtility", default = -1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "EnableRequestAsyncCompression", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "DisablePostFx", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "DebugRenderForceTechnologyVoxel", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "NewLightAttenuation", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "RenderShadowIntensity", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "RomarkStartWithGraphicQualityLevel", default = 1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "DebugFRMQualityLevelOverride", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "DebugTextureManagerSkipMips", default = -1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "DebugSSAOForce", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "SSAOMipLevels", default = 0, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "DebugSkyGray", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "CommitToGraphicsQualityFix", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "FixGraphicsQuality", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "GraphicsSettingsOnlyShowValidModes", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "PartTexturePackTable2022", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "PartTexturePackTablePre2022", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "CloudsReflectOnWater", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "DebugForceFutureIsBrightPhase2", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "DebugForceFutureIsBrightPhase3", default = false, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "RenderLocalLightFadeInMs_enabled", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "RenderLocalLightUpdatesMax", default = 1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "RenderLocalLightUpdatesMin", default = 1, valueType = "number", category = "Graphics Quality & Lighting" };
	{ name = "NullCheckCloudsRendering", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "GpuGeometryManager7", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "FastGPULightCulling3", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "FRMDisableCloudsAtLowQL", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "RenderAllocateShadowMapResourcesOnDemand2", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };
	{ name = "GpuVoxelCompression", default = true, valueType = "boolean", category = "Graphics Quality & Lighting" };

	{ name = "CSGLevelOfDetailSwitchingDistance", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGLevelOfDetailSwitchingDistanceL12", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGLevelOfDetailSwitchingDistanceL23", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGLevelOfDetailSwitchingDistanceL34", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGv2LodsToGenerate", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGv2LodMinTriangleCount", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "CSGVoxelizerFadeRadius", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "TerrainArraySliceSize", default = 0, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "TextureCompositorActiveJobs", default = 1, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "ViewportFrameMaxSize", default = 9999999, valueType = "number", category = "Textures, Geometry & LOD" };
	{ name = "EnableMultiVETextureManagerSharing", default = true, valueType = "boolean", category = "Textures, Geometry & LOD" };

	{ name = "FixParticleEmissionBias2", default = true, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "FixParticleAttachmentCulling", default = true, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "GlobalWindActivated", default = false, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "GlobalWindRendering", default = false, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "AnimationLodFacsDistanceMin", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "AnimationLodFacsDistanceMax", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "AnimationLodFacsVisibilityDenominator", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "FRMMaxGrassDistance", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "FRMMinGrassDistance", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "RenderGrassDetailStrands", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "GrassMovementReducedMotionFactor", default = 100, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "RenderGrassHeightScaler", default = 0, valueType = "number", category = "Particles, Grass, Wind & Animation" };
	{ name = "RenderParticlesCapNonVisibleEmission", default = true, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "RenderParticlesNonVisibleSimBudget1", default = true, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };
	{ name = "RenderParticlesOptimizeVisibleSimLocality", default = true, valueType = "boolean", category = "Particles, Grass, Wind & Animation" };

	{ name = "RuntimeConcurrency", default = 15, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "SimWorldTaskQueueParallelTasks", default = 16, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "LuaGcParallelMinMultiTasks", default = 16, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "TaskSchedulerAutoThreadLimit", default = 15, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "TaskSchedulerAsyncTasksMinimumThreadCount", default = 15, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "SmoothClusterTaskQueueMaxParallelTasks", default = 16, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "DebugRestrictGCDistance", default = 50, valueType = "number", category = "CPU, Threads & Memory" };
	{ name = "MSRefactor5", default = false, valueType = "boolean", category = "CPU, Threads & Memory" };
	{ name = "PerformanceControlEnablePortTextureManagerTrimMemory", default = true, valueType = "boolean", category = "CPU, Threads & Memory" };
	{ name = "AvatarUseRuntimeThreads", default = true, valueType = "boolean", category = "CPU, Threads & Memory" };

	{ name = "PhysicsReceiveNumParallelTasks", default = 16, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "ReplicationDataCacheNumParallelTasks", default = 16, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "NetworkClusterPacketCacheNumParallelTasks", default = 16, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "InterpolationNumParallelTasks", default = 16, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "MegaReplicatorNumParallelTasks", default = 16, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "OptimizeNetworkTransport", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "OptimizeNetworkRouting", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "RakNetResendBufferArrayLength", default = 128, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "WaitOnRecvFromLoopEndedMS", default = 100, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "OptimizeNetwork", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "OptimizeServerTickRate", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "OptimizePingThreshold", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "QueueDataPingFromSendData", default = true, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "DontCreatePingJob", default = false, valueType = "boolean", category = "Network, Replication & Physics" };
	{ name = "ServerTickRate", default = 60, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "ServerPhysicsUpdateRate", default = 60, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "PlayerNetworkUpdateRate", default = 60, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "PlayerNetworkUpdateQueueSize", default = 20, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "NetworkLatencyTolerance", default = 0, valueType = "number", category = "Network, Replication & Physics" };
	{ name = "NetworkPrediction", default = true, valueType = "boolean", category = "Network, Replication & Physics" };

	{ name = "TeleportReconnect", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "TeleportReconnect3", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "AddJoinAttemptId", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "EnableQuickGameLaunch", default = false, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "PreloadAllFonts", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "BatchAssetApi", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "BatchAssetApiNoFallbackOnFail", default = false, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "HttpBatchApi_maxWaitMs", default = 50, valueType = "number", category = "Loading, Assets & Teleport" };
	{ name = "HttpBatchApi_bgDelayMs", default = 10, valueType = "number", category = "Loading, Assets & Teleport" };
	{ name = "EnableTexturePreloading", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "EnableSoundPreloading", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };
	{ name = "EnableMeshPreloading2", default = true, valueType = "boolean", category = "Loading, Assets & Teleport" };

	{ name = "ChatTranslationSettingEnabled3", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "UserShowGuiHideToggles", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "GuiHidingApiSupport2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "CameraMaxZoomDistance", default = 400, valueType = "number", category = "Interface, Camera & Accessibility" };
	{ name = "DebugForceChatDisabled", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "DebugDontRenderScreenGui", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableCommandAutocomplete", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "CoreGuiTypeSelfViewPresent", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "InGameMenuV1FullScreenTitleBar", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableInGameMenuV3", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableInGameMenuControls", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableMenuModernizationABTest", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableMenuModernizationABTest2", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableMenuControlsABTest", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableInGameMenuChromeABTest2", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableInGameMenuChromeABTest3", default = false, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableReportAbuseMenuRoact2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableReportAbuseMenuLayerOnV3", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableBubbleChatConfigurationV2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableChromePinnedChat", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableAccessibilitySettingsAPIV2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableAccessibilitySettingsInExperienceMenu2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableAccessibilitySettingsEffectsInExperienceChat", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };
	{ name = "EnableAccessibilitySettingsEffectsInCoreScripts2", default = true, valueType = "boolean", category = "Interface, Camera & Accessibility" };

	{ name = "EnableAudioOutputDevice", default = true, valueType = "boolean", category = "Audio" };
	{ name = "FmodUseRuntimeThreading5", default = true, valueType = "boolean", category = "Audio" };

	{ name = "DebugDisableTelemetryEphemeralCounter", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryEphemeralStat", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryEventIngest", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryPoint", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryV2Counter", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryV2Event", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "DebugDisableTelemetryV2Stat", default = true, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "RenderPerformanceTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "EnableHardwareTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "AudioDeviceTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "EnableSoundTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "EnableFmodErrorsTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "SimReportCPUInfo", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "EnableGCapsHardwareTelemetry", default = false, valueType = "boolean", category = "Telemetry & Privacy" };
	{ name = "HardwareTelemetryHundredthsPercent", default = 100, valueType = "number", category = "Telemetry & Privacy" };
	{ name = "LightstepHTTPTransportHundredthsPercent2", default = 100, valueType = "number", category = "Telemetry & Privacy" };
	{ name = "ClientLightingEnvmapPlacementTelemetryHundredthsPercent", default = 100, valueType = "number", category = "Telemetry & Privacy" };

	{ name = "AdServiceEnabled", default = false, valueType = "boolean", category = "Client Features & Compatibility" };
}

const groups = {
	{ title = "Performance", flags = {
		{ "DFIntDebugFRMQualityLevelOverride", "Graphics Quality Override", 2, "0 = auto, 1–21" },
		{ "DFFlagTextureQualityOverrideEnabled", "Override Texture Quality", true },
		{ "DFIntTextureQualityOverride", "Texture Quality Level", 0, "0–3, requires texture override" },
		{ "FIntDebugForceMSAASamples", "Anti-Aliasing Samples", 1, "1, 2, 4 or 8" },
		{ "FIntFRMMinGrassDistance", "Minimum Grass Distance", 0, "Studs, 0 to hide grass" },
		{ "FIntFRMMaxGrassDistance", "Maximum Grass Distance", 0, "Studs, 0 to hide grass" },
		{ "FFlagFRMDisableCloudsAtLowQL", "Skip Clouds at Low Quality", true },
		{ "FFlagRenderParticlesCapNonVisibleEmission", "Limit Off-Screen Particles", true },
		{ "DFIntTaskSchedulerTargetFps", "Target Frame Rate", 2147483647, "1–1000 FPS" },
		{ "DFIntDebugDynamicRenderKiloPixels", "Render Resolution Target", 0, "0–16000 kilopixels" },
		{ "FIntDebugTextureManagerSkipMips", "Texture Mip Levels to Skip", -1, "-1–8 mip levels" },
	} },
	{ title = "Rendering", flags = {
		{ "FFlagDebugGraphicsPreferD3D11", "Prefer Direct3D 11 (Launch)", true, nil, true },
		{ "FFlagDebugGraphicsPreferVulkan", "Prefer Vulkan (Launch)", true, nil, true },
		{ "FFlagDebugGraphicsPreferOpenGL", "Prefer OpenGL (Launch)", true, nil, true },
		{ "FFlagHighlightOutlinesOnMobile", "Highlight Outlines on Mobile", true },
	} },
	{ title = "Mesh Detail", flags = {
		{ "DFIntCSGLevelOfDetailSwitchingDistance", "CSG Detail Distance", 250, "0–10000 studs" },
		{ "DFIntCSGLevelOfDetailSwitchingDistanceL12", "CSG LOD 1 to 2 Distance", 0, "0–10000 studs" },
		{ "DFIntCSGLevelOfDetailSwitchingDistanceL23", "CSG LOD 2 to 3 Distance", 0, "0–10000 studs" },
		{ "DFIntCSGLevelOfDetailSwitchingDistanceL34", "CSG LOD 3 to 4 Distance", 0, "0–10000 studs" },
	} },
	{ title = "Roblox UI", flags = {
		{ "FIntRobloxGuiBlurIntensity", "Menu Blur Intensity", 0, "0 disables blur" },
		{ "FFlagDebugDisplayFPS", "Roblox FPS Counter", true },
		{ "FIntGrassMovementReducedMotionFactor", "Grass Motion in Reduce Motion", 0, "0–100" },
		{ "FFlagHandleAltEnterFullscreenManually", "Alt+Enter Fullscreen", true },
		{ "DFFlagDisableDPIScale", "Disable DPI Scaling (Launch)", true, nil, true },
		{ "FFlagUserShowGuiHideToggles", "Roblox GUI Hide Controls", true },
		{ "FIntFontSizePadding", "Roblox Font Size Padding", 0, "-20–20" },
	} },
	{ title = "Debugging", flags = {
		{ "DFFlagDebugPrintDataPingBreakDown", "Log Data Ping Breakdown", true },
		{ "FLogNetwork", "Network Log Level", 0, "0–7" },
		{ "FStringDebugShowFlagState", "Log Selected Flag State", "", "Flag name to inspect" },
		{ "FFlagDebugLightGridShowChunks", "Show Lighting Grid Chunks", true },
		{ "FFlagDebugPerfMode", "Performance Debug Mode", true },
	} },
	{ title = "Testing", flags = {
		{ "FFlagDebugEnablePseudolocalization", "Test UI Localization", true },
		{ "FFlagDebugDisplayUnthemedInstances", "Highlight Unthemed UI", true },
		{ "FFlagDebugSkyGray", "Use Gray Sky", true },
		{ "FFlagNewCameraControls", "Test New Camera Controls", true },
		{ "FFlagDebugForceChatDisabled", "Test With Roblox Chat Hidden", false },
	} },
	{ title = "Diagnostics & Privacy", flags = {
		{ "DFIntWindowsWebViewTelemetryThrottleHundredthsPercent", "Windows WebView Diagnostics Sampling", 0, "0 = off, 100 = 1%" },
		{ "DFIntClientLightingTechnologyChangedTelemetryHundredthsPercent", "Lighting Diagnostics Sampling", 0, "0 = off, 100 = 1%" },
		{ "DFFlagAddClientFpsDataToTracer", "Include FPS in Diagnostics", false },
	} },
}

const popular = {
	"DebugFRMQualityLevelOverride", "TextureQualityOverrideEnabled", "TextureQualityOverride",
	"DebugForceMSAASamples", "TaskSchedulerTargetFps", "DebugDynamicRenderKiloPixels",
	"CSGLevelOfDetailSwitchingDistance", "CSGLevelOfDetailSwitchingDistanceL12",
	"CSGLevelOfDetailSwitchingDistanceL23", "CSGLevelOfDetailSwitchingDistanceL34",
	"DisableDPIScale", "HandleAltEnterFullscreenManually", "DebugGraphicsPreferD3D11",
	"DebugGraphicsPreferVulkan", "DebugGraphicsPreferOpenGL",
}

NAFFlags.clientPrefixes = { "DFFlag", "DFInt", "DFString", "DFLog", "FFlag", "FInt", "FString", "FLog", "SFFlag", "SFInt", "SFString", "SFLog" }
NAFFlags.stripClientPrefix = function(name)
	for _, prefix in NAFFlags.clientPrefixes do
		if Sub(name, 1, #prefix) == prefix then
			return Sub(name, #prefix + 1)
		end
	end
	return name
end

const entries = {}
for _, entry in NAFFlags.whitelist do
	entries[entry.name] = entry
end
for _, group in groups do
	for _, row in group.flags do
		const key, label, default, hint, startup = table.unpack(row, 1, 5)
		const name = NAFFlags.stripClientPrefix(key)
		local entry = entries[name]
		if not entry then
			entry = { name = name, valueType = type(default) }
			entries[name] = entry
			Insert(NAFFlags.whitelist, entry)
		end
		entry.clientKey = key
		entry.label = label
		entry.default = default
		entry.hint = hint
		entry.startup = startup
	end
end

const backends = { "DebugGraphicsPreferD3D11", "DebugGraphicsPreferD3D11FL10", "DebugGraphicsPreferVulkan", "DebugGraphicsPreferOpenGL" }
entries.DebugGraphicsPreferD3D11FL10.startup = true
entries.DebugGraphicsDisableDirect3D11.startup = true

const ranges = {
	DebugFRMQualityLevelOverride = { 0, 21 },
	TextureQualityOverride = { 0, 3 },
	FRMMinGrassDistance = { 0, 10000 },
	FRMMaxGrassDistance = { 0, 10000 },
	TaskSchedulerTargetFps = { 1, 1000 },
	DebugDynamicRenderKiloPixels = { 0, 16000 },
	DebugTextureManagerSkipMips = { -1, 8 },
	CSGLevelOfDetailSwitchingDistance = { 0, 10000 },
	CSGLevelOfDetailSwitchingDistanceL12 = { 0, 10000 },
	CSGLevelOfDetailSwitchingDistanceL23 = { 0, 10000 },
	CSGLevelOfDetailSwitchingDistanceL34 = { 0, 10000 },
	RobloxGuiBlurIntensity = { 0, 56 },
	FontSizePadding = { -20, 20 },
	GrassMovementReducedMotionFactor = { 0, 100 },
	Network = { 0, 7 },
	WindowsWebViewTelemetryThrottleHundredthsPercent = { 0, 10000 },
	ClientLightingTechnologyChangedTelemetryHundredthsPercent = { 0, 10000 },
}

const function trim(raw)
	return (tostring(raw or ""):match("^%s*(.-)%s*$"))
end

NAFFlags.parseCustomValue = function(raw)
	if type(raw) ~= "string" then
		return raw
	end
	const text = trim(raw)
	const lower = Lower(text)
	if lower == "true" then
		return true
	elseif lower == "false" then
		return false
	end
	return tonumber(text) or text
end

const function norm(entry, raw)
	if entry and entry.valueType == "string" then
		return type(raw) == "string" and raw or nil
	end
	const value = NAFFlags.parseCustomValue(raw)
	if entry and entry.valueType == "boolean" then
		if type(value) == "boolean" then return value end
	elseif entry and entry.valueType == "number" then
		if type(value) == "number" and value % 1 == 0 and value >= -2147483648 and value <= 2147483647 then
			return value
		end
	elseif type(value) == "string" or type(value) == "boolean" or (type(value) == "number" and math.abs(value) < math.huge) then
		return value
	end
	return nil
end

const function isManagedName(name)
	return name:match("^[%a_][%w_]*$") ~= nil
		and name ~= NAgui.SCREEN_GUI_NO_RENDER_FLAG
		and name ~= "DebugPauseVoxelizer"
		and name ~= "DebugRenderingSetDeterministic"
end

const function addValue(cfg, rawName, rawValue)
	const key = trim(rawName)
	const name = NAFFlags.stripClientPrefix(key)
	if not isManagedName(name) then
		return false
	end
	const entry = entries[name]
	const value = norm(entry, rawValue)
	if value == nil then
		return false
	end
	if entry then
		cfg.flags[name] = value
		cfg.enabledFlags[name] = true
	else
		cfg.custom[name] = value
	end
	if key ~= name then
		cfg.clientKeyAliases[name] = key
	end
	return true
end

const function newValues()
	return { flags = {}, custom = {}, enabledFlags = {}, clientKeyAliases = {} }
end

const cfg = newValues()
cfg.useFFlags = false
cfg.autoApply = false
cfg.autoApplyLoop = false
cfg.autoApplyInterval = 3
cfg.applyWhitelistOnly = false
cfg.favorites = {}
NAFFlags.config = cfg
NAFFlags.filePath = NAfiles.NAFFLAGSPATH or (NAfiles.NAFILEPATH.."/NAFFlags.json")
NAFFlags.metaPath = NAfiles.NAFFLAGSCONFIGPATH or (NAfiles.NAFILEPATH.."/NAFFlagsConfig.json")

const function decode(raw)
	const ok, data = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
	return ok and type(data) == "table" and data or nil
end

const function readJson(path)
	if not FileSupport then return nil end
	const ok, raw = pcall(readfile, path)
	return ok and type(raw) == "string" and decode(raw) or nil
end

const function readSaved()
	const saved = readJson(NAFFlags.filePath)
	const legacy = saved and (type(saved.flags) == "table" or type(saved.custom) == "table" or type(saved.enabledFlags) == "table"
		or type(saved.useFFlags) == "boolean" or type(saved.autoApply) == "boolean")
	local meta = readJson(NAFFlags.metaPath)
	if legacy then
		meta = meta or {}
		for key, value in saved do
			meta[key] = value
		end
	end
	if meta then
		for _, key in { "useFFlags", "autoApply", "autoApplyLoop", "applyWhitelistOnly" } do
			if type(meta[key]) == "boolean" then
				cfg[key] = meta[key]
			end
		end
		const interval = tonumber(meta.autoApplyInterval)
		cfg.autoApplyInterval = interval and interval == interval and math.clamp(interval, 0.1, 60) or 3
		if type(meta.flags) == "table" then
			for name, raw in meta.flags do
				const entry = entries[name]
				if entry and isManagedName(name) then
					cfg.flags[name] = norm(entry, raw)
				end
			end
		end
		if legacy and type(meta.enabledFlags) == "table" then
			for name, enabled in meta.enabledFlags do
				const entry = entries[name]
				if enabled == true and entry and isManagedName(name) then
					cfg.enabledFlags[name] = true
					if cfg.flags[name] == nil and entry.valueType == "boolean" then
						cfg.flags[name] = false
					end
				end
			end
		end
		if type(meta.clientKeyAliases) == "table" then
			for name, key in meta.clientKeyAliases do
				if type(name) == "string" and type(key) == "string" and NAFFlags.stripClientPrefix(key) == name then
					cfg.clientKeyAliases[name] = key
				end
			end
		end
		if type(meta.favorites) == "table" then
			for name, key in meta.favorites do
				if type(name) == "string" and type(key) == "string" and isManagedName(name)
					and NAFFlags.stripClientPrefix(key) == name then
					cfg.favorites[name] = key
				end
			end
		end
	end
	const values = legacy and saved.custom or (not legacy and saved)
	if type(values) == "table" then
		local any = false
		for key, value in values do
			if type(key) == "string" then
				any = addValue(cfg, key, value) or any
			end
		end
		if not meta and any then
			cfg.useFFlags = true
		end
	end
end

const function normalizeBackends(prefer)
	local active = nil
	if prefer and cfg.enabledFlags[prefer] and cfg.flags[prefer] == true then
		active = prefer
	end
	for _, name in backends do
		if cfg.enabledFlags[name] and cfg.flags[name] == true then
			if active and active ~= name then
				cfg.flags[name] = false
			else
				active = name
			end
		end
	end
end

readSaved()
normalizeBackends()

const function flagValue(entry)
	const saved = cfg.flags[entry.name]
	if saved ~= nil then
		return saved
	end
	return entry.default
end

const prefixes = { boolean = "FFlag", number = "FInt", string = "FString" }

const function makeJson(withCustom)
	const out = {}
	for _, entry in NAFFlags.whitelist do
		if cfg.enabledFlags[entry.name] then
			const prefix = prefixes[entry.valueType]
			const key = entry.clientKey or cfg.clientKeyAliases[entry.name] or prefix..entry.name
			const value = flagValue(entry)
			out[key] = type(value) == "boolean" and (value and "True" or "False") or tostring(value)
		end
	end
	if withCustom then
		for name, value in cfg.custom do
			const key = cfg.clientKeyAliases[name] or name
			out[key] = type(value) == "boolean" and (value and "True" or "False") or tostring(value)
		end
	end
	return Services.HttpService:JSONEncode(out)
end

const function saveMeta()
	if not FileSupport then return end
	const ok, json = pcall(Services.HttpService.JSONEncode, Services.HttpService, {
		useFFlags = cfg.useFFlags,
		autoApply = cfg.autoApply,
		autoApplyLoop = cfg.autoApplyLoop,
		autoApplyInterval = cfg.autoApplyInterval,
		applyWhitelistOnly = cfg.applyWhitelistOnly,
		clientKeyAliases = cfg.clientKeyAliases,
		flags = cfg.flags,
		favorites = cfg.favorites,
	})
	if not ok or not pcall(writefile, NAFFlags.metaPath, json) then
		DoNotif("Could not save FastFlag settings.", 4)
	end
end

NAFFlags.save = function()
	if not FileSupport then return end
	const ok, json = pcall(makeJson, true)
	if not ok or not pcall(writefile, NAFFlags.filePath, json) then
		DoNotif("Could not save FastFlag overrides.", 4)
		return
	end
	saveMeta()
end

const getter = type(getfflag) == "function" and getfflag or getfastflag
const setter = type(setfflag) == "function" and setfflag or setfastflag
const getType = type(getfflagtype) == "function" and getfflagtype or getfastflagtype
const avail = {}
const applied = {}
const original = {}

NAFFlags.hasSupport = function()
	return type(setter) == "function"
end

const function readFlag(name)
	if type(getter) ~= "function" then return nil end
	const ok, value = pcall(getter, name)
	if ok and value ~= nil then
		return tostring(value)
	end
	return nil
end

NAFFlags.isFlagAvailable = function(rawName)
	const name = NAFFlags.stripClientPrefix(rawName)
	if avail[name] == nil then
		if type(getter) == "function" then
			avail[name] = readFlag(name) ~= nil
		elseif type(getType) == "function" then
			const ok, kind = pcall(getType, name)
			avail[name] = ok and type(kind) == "string" and kind ~= "" and kind ~= "invalid" and kind ~= "unknown"
		end
	end
	return avail[name]
end

const function sameFlag(a, b)
	if a == b then return true end
	if a == nil or b == nil then return false end
	const low = Lower(b)
	return (low == "true" or low == "false") and Lower(a) == low
end

const function writeFlag(name, value)
	const ok, ret = pcall(setter, name, value)
	if not ok or ret == false then
		return false, ok and "Executor rejected the override" or tostring(ret)
	end
	if type(getter) == "function" and not sameFlag(readFlag(name), value) then
		return false, "Client did not accept the value"
	end
	return true
end

NAFFlags.apply = function(rawName, value, opts)
	opts = opts or {}
	if not cfg.useFFlags and not opts.allowDisabled then
		return false, "FastFlags are disabled"
	end
	if not NAFFlags.hasSupport() then
		return false, "setfflag is unavailable"
	end
	const name = NAFFlags.stripClientPrefix(trim(rawName))
	if not name:match("^[%a_][%w_]*$") or value == nil then
		return false, "Invalid flag name or value"
	end
	if NAFFlags.isFlagAvailable(name) == false then
		return false, "Flag unavailable on this client"
	end
	const text = tostring(value)
	const current = readFlag(name)
	if sameFlag(current, text) or (type(getter) ~= "function" and applied[name] == text) then
		return true
	end
	const ok, err = writeFlag(name, text)
	if ok then
		if applied[name] == nil or (current ~= nil and not sameFlag(current, applied[name])) then
			original[name] = current
		end
		applied[name] = text
	elseif current ~= nil then
		const after = readFlag(name)
		if after ~= nil and not sameFlag(after, current) then
			writeFlag(name, current)
		end
	end
	return ok, err
end

const function restore(name)
	const last = applied[name]
	if last == nil then return true end
	const current = readFlag(name)
	const old = original[name]
	if current == nil or old == nil then return false end
	if sameFlag(current, last) and not writeFlag(name, old) then
		return false
	end
	applied[name] = nil
	original[name] = nil
	return true
end

const function restoreAll()
	local failed = 0
	for name in applied do
		if not restore(name) then
			failed += 1
		end
	end
	return failed
end

const function getTargets()
	const names = {}
	for _, entry in NAFFlags.whitelist do
		if cfg.enabledFlags[entry.name] and not entry.startup then
			Insert(names, entry.name)
		end
	end
	if not cfg.applyWhitelistOnly then
		for name in cfg.custom do
			Insert(names, name)
		end
	end
	return names
end

const function targetValue(name)
	const entry = entries[name]
	if entry then
		if cfg.enabledFlags[name] and not entry.startup then
			return flagValue(entry)
		end
	elseif not cfg.applyWhitelistOnly then
		return cfg.custom[name]
	end
	return nil
end

NAFFlags.applyAll = function(opts)
	const notify = not opts or opts.notify ~= false
	if not cfg.useFFlags or not NAFFlags.hasSupport() then
		if notify then
			DoNotif(cfg.useFFlags and "setfflag is unavailable." or "Turn on Use FastFlags first.", 3)
		end
		return 0, false
	end
	local count, total = 0, 0
	const work = {}
	for _, name in getTargets() do
		if not cfg.useFFlags then break end
		const value = targetValue(name)
		if value ~= nil then
			total += 1
			if NAFFlags.apply(name, value) then count += 1 end
		end
		NAmanage.WorkBudgetStep(work, 4, 0.002)
	end
	if notify then
		DoNotif(Format("Applied %d of %d runtime overrides.", count, total), 3)
	end
	return count, true
end

local loop
const function stopLoop()
	if loop then
		task.cancel(loop)
		loop = nil
	end
end

const function queueLoop()
	if loop or NAStuff._unloading or not (cfg.useFFlags and cfg.autoApply and cfg.autoApplyLoop and NAFFlags.hasSupport()) then
		return
	end
	loop = task.delay(cfg.autoApplyInterval, function()
		loop = nil
		NAFFlags.applyAll({ notify = false })
		queueLoop()
	end)
end

NAmanage.RegisterUnloadCleanup("FastFlags", function()
	cfg.useFFlags = false
	stopLoop()
	restoreAll()
end)

const savedLabel = "Saved Advanced Overrides"
const nameLabel = "Custom Flag Name"
const valueLabel = "Custom Flag Value"
const listLabel = "FastFlag List"
const pickLabel = "Selected FastFlag"
const quickLabel = "Selected Flag Value"
const noFlag = "(None)"
local selected
local editName, editValue = "", ""
local view = "Popular"
local picked, flagInfo
local draft = ""

const function controlValue(entry)
	if not cfg.enabledFlags[entry.name] then return "Default" end
	const value = flagValue(entry)
	if entry.valueType == "boolean" then
		return value and "On" or "Off"
	end
	return tostring(value)
end

const function flagKey(name)
	const entry = entries[name]
	return (entry and entry.clientKey) or cfg.clientKeyAliases[name] or cfg.favorites[name] or name
end

const function syncPicked()
	const entry = picked and entries[picked]
	const value = picked and cfg.custom[picked]
	draft = entry and controlValue(entry) or (value == nil and "Default" or tostring(value))
	if not picked then draft = "" end
	NAgui.setInputValue(quickLabel, draft, { fire = false })
	if flagInfo then
		local text = picked and flagKey(picked) or "Select a flag from the list."
		if entry and entry.hint then text ..= "\n"..entry.hint end
		if flagInfo.Text ~= text then flagInfo.Text = text end
	end
end

const function syncPicker()
	const options = { { value = noFlag, display = "Select a flag" } }
	local found = false
	const function add(name)
		const entry = entries[name]
		const label = entry and entry.label or name
		Insert(options, { value = name, display = (cfg.favorites[name] and "★ " or "")..label })
		found = found or name == picked
	end
	if view == "Favorites" then
		const names = {}
		for name in cfg.favorites do Insert(names, name) end
		table.sort(names)
		for _, name in names do add(name) end
	elseif view == "Popular" then
		for _, name in popular do add(name) end
	else
		for _, group in groups do
			for _, row in group.flags do add(NAFFlags.stripClientPrefix(row[1])) end
		end
	end
	if not found then
		picked = nil
		syncPicked()
	end
	NAgui.setDropdownOptions(pickLabel, options)
	NAgui.setDropdownValue(pickLabel, picked or noFlag, { fire = false })
end

const function toggleFavorite(raw)
	const key = trim(raw)
	const name = NAFFlags.stripClientPrefix(key)
	if not isManagedName(name) then
		DoNotif("Select or enter a valid flag name first.", 3)
		return
	end
	local added = false
	if cfg.favorites[name] then
		cfg.favorites[name] = nil
	else
		cfg.favorites[name] = key ~= name and key or flagKey(name)
		added = true
	end
	saveMeta()
	syncPicker()
	DoNotif(added and "Added to FastFlag favorites." or "Removed from FastFlag favorites.", 2)
end

const function syncControls()
	NAgui.setToggleState("Use FastFlags", cfg.useFFlags, { fire = false })
	for _, group in groups do
		for _, row in group.flags do
			const entry = entries[NAFFlags.stripClientPrefix(row[1])]
			const value = controlValue(entry)
			if entry.valueType == "boolean" then
				NAgui.setDropdownValue(entry.label, value, { fire = false })
			else
				NAgui.setInputValue(entry.label, value, { fire = false })
			end
		end
	end
	const names = {}
	for name in cfg.custom do Insert(names, name) end
	for name, enabled in cfg.enabledFlags do
		if enabled and (not entries[name].label or avail[name] == false) then
			Insert(names, name)
		end
	end
	table.sort(names)
	if #names == 0 then Insert(names, "None") end
	if not table.find(names, selected) then selected = nil end
	NAgui.setDropdownOptions(savedLabel, names)
	NAgui.setDropdownValue(savedLabel, selected or names[1], { fire = false })
	syncPicked()
end

NAFFlags.setCustomFlag = function(rawName, value)
	const name = NAFFlags.stripClientPrefix(trim(rawName))
	if not addValue(cfg, rawName, value) then
		return false, "Invalid flag name or value"
	end
	if table.find(backends, name) then normalizeBackends(name) end
	NAFFlags.save()
	syncControls()
	return true
end

const function applyEntry(entry)
	if not cfg.useFFlags or not cfg.enabledFlags[entry.name] then return end
	if entry.startup then
		DoNotif("Saved for export. Set it in ClientAppSettings before launching Roblox.", 3)
		return
	end
	const ok, err = NAFFlags.apply(entry.name, flagValue(entry))
	if not ok then DoNotif((entry.label or entry.name).." — "..tostring(err), 3) end
end

const function saveControl(name, raw)
	if type(raw) == "table" then raw = raw[1] end
	const choice = Lower(trim(raw))
	if choice == "" or choice == "default" then
		cfg.enabledFlags[name] = nil
		cfg.custom[name] = nil
		if not restore(name) then DoNotif("Restart Roblox to clear this override.", 3) end
		NAFFlags.save()
		syncControls()
		return
	end

	const entry = entries[name]
	local value = norm(entry, raw)
	if entry and entry.valueType == "boolean" and (choice == "on" or choice == "off") then
		value = choice == "on"
	end
	const range = ranges[name]
	if value == nil or (range and (value < range[1] or value > range[2]))
		or (name == "DebugForceMSAASamples" and not table.find({ 1, 2, 4, 8 }, value)) then
		DoNotif("Enter "..((entry and entry.hint) or "On, Off, or Default")..".", 3)
		syncControls()
		return
	end
	addValue(cfg, flagKey(name), value)
	if table.find(backends, name) then normalizeBackends(name) end
	NAFFlags.save()
	if entry then
		applyEntry(entry)
	elseif cfg.useFFlags and not cfg.applyWhitelistOnly then
		const ok, err = NAFFlags.apply(name, value)
		if not ok then DoNotif(tostring(err), 3) end
	end
	syncControls()
end

const function preset(title, items)
	local saved, appliedCount = 0, 0
	for _, item in items do
		const name, value = item[1], item[2]
		if NAFFlags.isFlagAvailable(name) == true and addValue(cfg, name, value) then
			cfg.useFFlags = true
			saved += 1
			if NAFFlags.apply(name, value) then appliedCount += 1 end
		end
	end
	if saved == 0 then
		DoNotif("This client has no matching flags for "..title..".", 3)
		return
	end
	NAFFlags.save()
	syncControls()
	queueLoop()
	DoNotif(Format("%s applied %d of %d supported overrides.", title, appliedCount, saved), 3)
end

const function importText(raw)
	const decoded = type(raw) == "string" and decode(raw)
	const nextCfg = newValues()
	local count = 0
	for key, value in decoded or {} do
		if type(key) == "string" and addValue(nextCfg, key, value) then
			count += 1
		end
	end
	if count == 0 then
		DoNotif("No valid FastFlags found in the JSON.", 3)
		return
	end
	restoreAll()
	for key, value in nextCfg do
		cfg[key] = value
	end
	normalizeBackends()
	cfg.useFFlags = true
	NAFFlags.save()
	syncControls()
	if cfg.autoApply then
		NAFFlags.applyAll({ notify = false })
		queueLoop()
	end
	DoNotif(Format("Imported %d FastFlags.", count), 3)
end

const function restoreSession()
	cfg.useFFlags = false
	stopLoop()
	const failed = restoreAll()
	NAFFlags.save()
	if failed > 0 then
		DoNotif(Format("%d overrides could not be restored. Restart Roblox to clear them.", failed), 4)
	else
		DoNotif("Session overrides restored.", 2)
	end
end

NAgui.addSection("Session Overrides")
NAgui.addToggle("Use FastFlags", cfg.useFFlags, function(state)
	if state then
		cfg.useFFlags = true
		NAFFlags.save()
		NAFFlags.applyAll()
		queueLoop()
	else
		restoreSession()
	end
end)
NAgui.addToggle("Auto-apply FastFlags", cfg.autoApply, function(state)
	cfg.autoApply = state == true
	NAFFlags.save()
	if state then
		if cfg.useFFlags then NAFFlags.applyAll() end
		queueLoop()
	else
		stopLoop()
	end
end)
NAgui.addButton("Apply Saved Runtime Overrides", function()
	NAFFlags.applyAll()
end)
NAgui.addButton("Restore Session Defaults", function()
	restoreSession()
	NAgui.setToggleState("Use FastFlags", false, { force = true, fire = false })
end)

NAgui.addSection("Quick Access")
NAgui.addDropdown(listLabel, { "Popular", "Favorites", "All Controls" }, view, function(value)
	view = type(value) == "table" and value[1] or value
	syncPicker()
end)
NAgui.addDropdown(pickLabel, { noFlag }, noFlag, function(value)
	const name = type(value) == "table" and value[1] or value
	picked = type(name) == "string" and name ~= noFlag and name or nil
	syncPicked()
end)
flagInfo = NAgui.addInfo("Flag Details", "Select a flag from the list.")
NAgui.addInput(quickLabel, "Default or a value", draft, function(text) draft = text end)
NAgui.addButton("Save Selected Override", function()
	if picked then
		saveControl(picked, draft)
	else
		DoNotif("Select a flag first.", 3)
	end
end)
NAgui.addButton("Favorite / Unfavorite Selected Flag", function()
	toggleFavorite(picked)
end)
syncPicker()

for _, group in groups do
	NAgui.addSection(group.title)
	if group.title == "Performance" then
		NAgui.addButton("Apply Low Graphics", function()
			preset("Low Graphics", {
				{ "DebugFRMQualityLevelOverride", 2 },
				{ "TextureQualityOverrideEnabled", true },
				{ "TextureQualityOverride", 0 },
				{ "DebugForceMSAASamples", 1 },
				{ "FRMMinGrassDistance", 0 },
				{ "FRMMaxGrassDistance", 0 },
			})
		end)
	elseif group.title == "Diagnostics & Privacy" then
		NAgui.addButton("Reduce Listed Diagnostics", function()
			preset("Reduced Diagnostics", {
				{ "WindowsWebViewTelemetryThrottleHundredthsPercent", 0 },
				{ "ClientLightingTechnologyChangedTelemetryHundredthsPercent", 0 },
				{ "AddClientFpsDataToTracer", false },
			})
		end)
	end
	for _, item in group.flags do
		const name = NAFFlags.stripClientPrefix(item[1])
		const entry = entries[name]
		const function setValue(raw)
			saveControl(name, raw)
		end
		local row
		if entry.valueType == "boolean" then
			const dropdown = NAgui.addDropdown(entry.label, { "Default", "On", "Off" }, controlValue(entry), setValue)
			row = dropdown and dropdown.Instance
		else
			row = NAgui.addInput(entry.label, entry.hint, controlValue(entry), setValue)
		end
		if row then NAmanage.SetSearch.tag(row, entry.label.." "..name.." "..entry.clientKey) end
	end
end

NAgui.addSection("Advanced Overrides")
NAgui.addDropdown(savedLabel, { "None" }, "None", function(value)
	const name = type(value) == "table" and value[1] or value
	if type(name) ~= "string" or name == "None" then return end
	selected = name
	editName = cfg.clientKeyAliases[name] or name
	local saved = cfg.custom[name]
	if entries[name] then saved = flagValue(entries[name]) end
	editValue = tostring(saved)
	NAgui.setInputValue(nameLabel, editName, { force = true, fire = false })
	NAgui.setInputValue(valueLabel, editValue, { force = true, fire = false })
end)
NAgui.addInput(nameLabel, "Flag name or full JSON key", editName, function(text) editName = text end)
NAgui.addInput(valueLabel, "Enter a value", editValue, function(text) editValue = text end)
NAgui.addButton("Save Override", function()
	selected = NAFFlags.stripClientPrefix(trim(editName))
	const ok, err = NAFFlags.setCustomFlag(editName, editValue)
	DoNotif(ok and "Override saved." or tostring(err), 3)
end)
NAgui.addButton("Favorite / Unfavorite Custom Flag", function()
	toggleFavorite(editName)
end)
NAgui.addButton("Apply Flag Once", function()
	const ok, err = NAFFlags.apply(editName, NAFFlags.parseCustomValue(editValue), { allowDisabled = true })
	DoNotif(ok and "Override applied for this session." or tostring(err), 3)
end)
NAgui.addButton("Remove Saved Override", function()
	const name = NAFFlags.stripClientPrefix(trim(editName))
	if not cfg.enabledFlags[name] and cfg.custom[name] == nil then
		DoNotif("No saved override with that name.", 3)
		return
	end
	cfg.enabledFlags[name] = nil
	cfg.flags[name] = nil
	cfg.custom[name] = nil
	cfg.clientKeyAliases[name] = nil
	NAFFlags.save()
	syncControls()
	DoNotif(restore(name) and "Override removed." or "Override removed. Restart Roblox to clear its runtime value.", 3)
end)
NAgui.addToggle("Apply Only Built-In Flags", cfg.applyWhitelistOnly, function(state)
	cfg.applyWhitelistOnly = state == true
	NAFFlags.save()
	if state then
		for name in cfg.custom do restore(name) end
	end
end)
NAgui.addToggle("Reapply on an Interval", cfg.autoApplyLoop, function(state)
	cfg.autoApplyLoop = state == true
	NAFFlags.save()
	if state then queueLoop() else stopLoop() end
end)
NAgui.addInput("Reapply Interval (Seconds)", "0.1–60", tostring(cfg.autoApplyInterval), function(text)
	const n = tonumber(text)
	if not n or n ~= n then
		DoNotif("Enter an interval in seconds.", 3)
	else
		cfg.autoApplyInterval = math.clamp(n, 0.1, 60)
		NAFFlags.save()
		stopLoop()
		queueLoop()
	end
	NAgui.setInputValue("Reapply Interval (Seconds)", tostring(cfg.autoApplyInterval), { force = true, fire = false })
end)

NAgui.addSection("Import & Export")
const function copy(text, message)
	if type(setclipboard) ~= "function" then
		DoNotif("Clipboard is unavailable.", 3)
		return
	end
	const ok = pcall(setclipboard, text)
	DoNotif(ok and message or "Could not copy to the clipboard.", 3)
end
NAgui.addButton("Copy Enabled setfflag Script", function()
	const lines = { 'if not setfflag then return end' }
	for _, name in getTargets() do
		const value = targetValue(name)
		if value ~= nil and avail[name] ~= false then
			Insert(lines, Format("pcall(setfflag, %q, %q)", name, tostring(value)))
		end
	end
	copy(Concat(lines, "\n"), "setfflag script copied.")
end)
NAgui.addButton("Copy ClientAppSettings JSON", function()
	copy(makeJson(not cfg.applyWhitelistOnly), "ClientAppSettings JSON copied.")
end)
NAgui.addButton("Paste ClientAppSettings JSON", function()
	Window({
		Title = "Import ClientAppSettings JSON";
		Description = "Paste JSON to replace your saved FastFlag overrides.";
		InputField = true;
		Buttons = {{ Text = "Import"; Callback = importText }};
	})
end)
if type(getclipboard) == "function" then
	NAgui.addButton("Import ClientAppSettings from Clipboard", function()
		const ok, raw = pcall(getclipboard)
		if ok then importText(raw) else DoNotif("Could not read the clipboard.", 3) end
	end)
end
NAgui.addInfo("Runtime Support", NAFFlags.hasSupport() and "Available through the executor" or "setfflag is unavailable")
NAgui.addInfo("Flag Availability", "Support depends on the Roblox build and executor. NA checks when applying an override.")
NAgui.addInfo("Default Values", "Choose Default or clear a number to restore the original client value.")
NAgui.addInfo("Launch Flags", "Export these to ClientAppSettings. Roblox only reads allowlisted flags from that file.")
syncControls()

if cfg.useFFlags and cfg.autoApply then
	SpawnCall(function()
		NAFFlags.applyAll({ notify = false })
		queueLoop()
	end)
end
end

NAgui.addTab(NA_TABS.TAB_INTEGRATIONS, { order = 13, textIcon = "chain-link" })
NAgui.setTab(NA_TABS.TAB_INTEGRATIONS)

NAgui.addSection("Integrations")

NAgui.addButton("Load Cmd (qipu)", function()
	local ok, err = NAmanage.loadCmdIntegration()
	if not ok then
		const msg = "Cmd failed to load: "..tostring(err)
		if type(DoNotif) == "function" then
			DoNotif(msg, 4)
		else
			warn(msg)
		end
	end
end)

NAgui.addToggle("Auto-load Cmd (qipu)", NAStuff.CmdIntegrationAutoRun == true, function(v)
	NAStuff.CmdIntegrationAutoRun = v and true or false
	pcall(NAmanage.NASettingsSet, "cmdIntegrationAutoRun", NAStuff.CmdIntegrationAutoRun)
	if v then
		local ok, err = NAmanage.loadCmdIntegration()
		if not ok then
			const msg = "Cmd failed to load: "..tostring(err)
			if type(DoNotif) == "function" then
				DoNotif(msg, 4)
			else
				warn(msg)
			end
		end
	end
end)
NAmanage.RegisterToggleAutoSync("Auto-load Cmd (qipu)", function()
	return NAStuff.CmdIntegrationAutoRun == true
end)

NAgui.addButton("Refresh Cmd Integration", function()
	if not NAStuff.CmdIntegrationLoaded then
		local ok, err = NAmanage.detectCmdManualLoad()
		if not ok then
			DoNotif("Cmd integration unavailable: "..tostring(err), 4)
			return
		end
	end
	local ok, result = NAmanage.CmdIntegrationRefresh({ refreshUI = true })
	if ok then
		DoNotif("Cmd integration refreshed ("..tostring(#result).." commands)", 3)
	else
		DoNotif("Cmd refresh failed: "..tostring(result), 4)
	end
end)

NAgui.addButton("Open Cmd Command Bar", function()
	const bridge = NAStuff.CmdIntegrationBridge
	const openMethod = NAmanage.CmdIntegrationGetMethod(bridge, { "OpenCommandBar", "openCommandBar", "open" })
	if type(openMethod) ~= "function" then
		DoNotif("Cmd command bar access is unavailable.", 3)
		return
	end
	local ok, result = pcall(openMethod)
	if not ok or result == false then
		DoNotif("Cmd command bar failed to open.", 3)
	end
end)

NAgui.addButton("Cmd Integration Status", function()
	const bridge = NAStuff.CmdIntegrationBridge
	if type(bridge) ~= "table" then
		DoNotif("Cmd integration is disconnected.", 3)
		return
	end
	const stateMethod = NAmanage.CmdIntegrationGetMethod(bridge, { "GetState", "getState" })
	local state = NAStuff.CmdIntegrationState or {}
	if type(stateMethod) == "function" then
		local ok, result = pcall(stateMethod)
		if ok and type(result) == "table" then
			state = result
			NAStuff.CmdIntegrationState = result
		end
	end
	const commandCount = type(NAStuff.CmdIntegrationCommands) == "table" and #NAStuff.CmdIntegrationCommands or tonumber(state.commandCount) or 0
	DoNotif("Cmd v"..tostring(state.version or bridge.Version or bridge.version or "unknown").." | protocol "..tostring(NAStuff.CmdIntegrationProtocol or bridge.Protocol or bridge.protocol or 1).." | "..tostring(commandCount).." commands | route: "..tostring(NAStuff.CmdIntegrationRoutingMode), 5)
end)

NAgui.addButton("Disconnect Cmd Integration", function()
	NAmanage.disconnectCmdIntegration()
end)

NAgui.addDropdown("Cmd Routing Priority", NAmanage.CmdIntegrationModes, NAStuff.CmdIntegrationRoutingMode, function(selection)
	NAStuff.CmdIntegrationRoutingMode = NAmanage.CmdIntegrationNormalizeMode(selection)
	pcall(NAmanage.NASettingsSet, "cmdIntegrationRoutingMode", NAStuff.CmdIntegrationRoutingMode)
	DoNotif("Cmd routing set to "..NAStuff.CmdIntegrationRoutingMode, 3)
end)

NAgui.addToggle("Expose NA Gateway in Cmd", NAStuff.CmdIntegrationExposeGateway ~= false, function(value)
	NAStuff.CmdIntegrationExposeGateway = value == true
	pcall(NAmanage.NASettingsSet, "cmdIntegrationExposeGateway", NAStuff.CmdIntegrationExposeGateway)
	if NAStuff.CmdIntegrationLoaded then
		if NAStuff.CmdIntegrationExposeGateway then
			local ok, err = NAmanage.CmdIntegrationInstallGateway()
			if not ok then
				DoNotif("NA gateway failed: "..tostring(err), 4)
			end
		else
			NAmanage.CmdIntegrationRemoveGateway()
		end
		NAmanage.CmdIntegrationRefresh({ refreshUI = true })
	end
end)
NAmanage.RegisterToggleAutoSync("Expose NA Gateway in Cmd", function()
	return NAStuff.CmdIntegrationExposeGateway ~= false
end)

NAgui.addToggle("Cmd Command Notifications", NAStuff.CmdIntegrationUseNotifications ~= false, function(value)
	NAStuff.CmdIntegrationUseNotifications = value == true
	pcall(NAmanage.NASettingsSet, "cmdIntegrationUseNotifications", NAStuff.CmdIntegrationUseNotifications)
end)
NAmanage.RegisterToggleAutoSync("Cmd Command Notifications", function()
	return NAStuff.CmdIntegrationUseNotifications ~= false
end)

NAgui.addToggle("Mirror Cmd Notifications in NA", NAStuff.CmdIntegrationMirrorNotifications == true, function(value)
	NAStuff.CmdIntegrationMirrorNotifications = value == true
	pcall(NAmanage.NASettingsSet, "cmdIntegrationMirrorNotifications", NAStuff.CmdIntegrationMirrorNotifications)
end)
NAmanage.RegisterToggleAutoSync("Mirror Cmd Notifications in NA", function()
	return NAStuff.CmdIntegrationMirrorNotifications == true
end)

NAgui.addSection("Infinite Yield")

NAgui.addButton("Load Infinite Yield", function()
	local ok, err = NAmanage.loadIYIntegration()
	if not ok then
		const msg = "Infinite Yield failed to load: "..tostring(err)
		if type(DoNotif) == "function" then DoNotif(msg, 4) else warn(msg) end
	end
end)

NAgui.addToggle("Auto-load Infinite Yield", NAStuff.IYIntegrationAutoRun == true, function(v)
	NAStuff.IYIntegrationAutoRun = v and true or false
	pcall(NAmanage.NASettingsSet, "iyIntegrationAutoRun", NAStuff.IYIntegrationAutoRun)
	if v then
		local ok, err = NAmanage.loadIYIntegration()
		if not ok then
			const msg = "Infinite Yield failed to load: "..tostring(err)
			if type(DoNotif) == "function" then DoNotif(msg, 4) else warn(msg) end
		end
	end
end)
NAmanage.RegisterToggleAutoSync("Auto-load Infinite Yield", function() return NAStuff.IYIntegrationAutoRun == true end)

NAgui.addButton("Refresh Infinite Yield Integration", function()
	if not NAStuff.IYIntegrationLoaded then
		local ok, err = NAmanage.detectIYManualLoad()
		if not ok then DoNotif("Infinite Yield integration unavailable: "..tostring(err), 4); return end
	end
	local ok, result = NAmanage.IYIntegrationRefresh({ refreshUI = true })
	if ok then DoNotif("Infinite Yield integration refreshed ("..tostring(#result).." commands)", 3) else DoNotif("Infinite Yield refresh failed: "..tostring(result), 4) end
end)

NAgui.addButton("Open Infinite Yield Command Bar", function()
	const bridge = NAStuff.IYIntegrationBridge
	const openMethod = NAmanage.IYIntegrationGetMethod(bridge, { "OpenCommandBar", "openCommandBar", "open" })
	if type(openMethod) ~= "function" then DoNotif("Infinite Yield command bar access is unavailable.", 3); return end
	local ok, result = pcall(openMethod)
	if not ok or result == false then DoNotif("Infinite Yield command bar failed to open.", 3) end
end)

NAgui.addButton("Infinite Yield Integration Status", function()
	const bridge = NAStuff.IYIntegrationBridge
	if type(bridge) ~= "table" then DoNotif("Infinite Yield integration is disconnected.", 3); return end
	const stateMethod = NAmanage.IYIntegrationGetMethod(bridge, { "GetState", "getState" })
	local state = NAStuff.IYIntegrationState or {}
	if type(stateMethod) == "function" then
		local ok, result = pcall(stateMethod)
		if ok and type(result) == "table" then state = result; NAStuff.IYIntegrationState = result end
	end
	const commandCount = type(NAStuff.IYIntegrationCommands) == "table" and #NAStuff.IYIntegrationCommands or tonumber(state.commandCount) or 0
	DoNotif("Infinite Yield v"..tostring(state.version or bridge.Version or bridge.version or "unknown").." | protocol "..tostring(NAStuff.IYIntegrationProtocol or bridge.Protocol or bridge.protocol or 1).." | "..tostring(commandCount).." commands | route: "..tostring(NAStuff.IYIntegrationRoutingMode), 5)
end)

NAgui.addButton("Disconnect Infinite Yield Integration", function() NAmanage.disconnectIYIntegration() end)

NAgui.addDropdown("Infinite Yield Routing Priority", NAmanage.IYIntegrationModes, NAStuff.IYIntegrationRoutingMode, function(selection)
	NAStuff.IYIntegrationRoutingMode = NAmanage.IYIntegrationNormalizeMode(selection)
	pcall(NAmanage.NASettingsSet, "iyIntegrationRoutingMode", NAStuff.IYIntegrationRoutingMode)
	DoNotif("Infinite Yield routing set to "..NAStuff.IYIntegrationRoutingMode, 3)
end)

NAgui.addToggle("Expose NA Gateway in Infinite Yield", NAStuff.IYIntegrationExposeGateway ~= false, function(value)
	NAStuff.IYIntegrationExposeGateway = value == true
	pcall(NAmanage.NASettingsSet, "iyIntegrationExposeGateway", NAStuff.IYIntegrationExposeGateway)
	if NAStuff.IYIntegrationLoaded then
		if NAStuff.IYIntegrationExposeGateway then
			local ok, err = NAmanage.IYIntegrationInstallGateway()
			if not ok then DoNotif("Infinite Yield NA gateway failed: "..tostring(err), 4) end
		else
			NAmanage.IYIntegrationRemoveGateway()
		end
		NAmanage.IYIntegrationRefresh({ refreshUI = true })
	end
end)
NAmanage.RegisterToggleAutoSync("Expose NA Gateway in Infinite Yield", function() return NAStuff.IYIntegrationExposeGateway ~= false end)

NAgui.addToggle("Mirror Infinite Yield Notifications in NA", NAStuff.IYIntegrationMirrorNotifications == true, function(value)
	NAStuff.IYIntegrationMirrorNotifications = value == true
	pcall(NAmanage.NASettingsSet, "iyIntegrationMirrorNotifications", NAStuff.IYIntegrationMirrorNotifications)
end)
NAmanage.RegisterToggleAutoSync("Mirror Infinite Yield Notifications in NA", function() return NAStuff.IYIntegrationMirrorNotifications == true end)

NAgui.addToggle("Bloxtrap RPC Presence", NAmanage.btEnabled(), function(v)
	NAmanage.btSetEnabled(v)
	if v then
		NAmanage.btGetExecutorInfo(true)
		NAmanage.btUpdate()
	end
end)
NAmanage.RegisterToggleAutoSync("Bloxtrap RPC Presence", function()
	return NAmanage.btEnabled()
end)

NAgui.addSection("Discord Webhook Routing")
NAStuff.Integrations = NAStuff.Integrations or {}
const webhookCfg = NAmanage.NormalizeWebhookConfig(NAStuff.Integrations.webhook or {})
NAStuff.Integrations.webhook = webhookCfg

NAmanage.SaveWebhookOptions = NAmanage.SaveWebhookOptions or function()
	if NAmanage.NASettingsSet and NAStuff.Integrations and NAStuff.Integrations.webhook then
		NAmanage.NASettingsSet("integrationWebhookOptions", NAStuff.Integrations.webhook.options)
	end
end
NAmanage.SaveWebhookTemplates = NAmanage.SaveWebhookTemplates or function()
	if NAmanage.NASettingsSet and NAStuff.Integrations and NAStuff.Integrations.webhook then
		NAmanage.NASettingsSet("integrationWebhookTemplates", NAStuff.Integrations.webhook.templates)
	end
end

NAgui.addToggle("Enable Discord Webhooks", webhookCfg.options.enabled, function(v)
	webhookCfg.options.enabled = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("All Events Webhook", "https://discord.com/api/webhooks/...", webhookCfg.urls.all, function(text)
	webhookCfg.urls.all = text or ""
	webhookCfg.url = webhookCfg.urls.all
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUrlAll", webhookCfg.urls.all)
		NAmanage.NASettingsSet("integrationWebhookUrl", webhookCfg.urls.all)
	end
end)
NAgui.addInput("Join/Leave Webhook", "https://discord.com/api/webhooks/...", webhookCfg.urls.joinleave, function(text)
	webhookCfg.urls.joinleave = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUrlJoinLeave", webhookCfg.urls.joinleave)
	end
end)
NAgui.addInput("Chat Webhook", "https://discord.com/api/webhooks/...", webhookCfg.urls.chat, function(text)
	webhookCfg.urls.chat = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUrlChat", webhookCfg.urls.chat)
	end
end)
NAgui.addInput("Command Webhook", "https://discord.com/api/webhooks/...", webhookCfg.urls.commands, function(text)
	webhookCfg.urls.commands = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUrlCommands", webhookCfg.urls.commands)
	end
end)
NAgui.addToggle("Send To All Webhooks", webhookCfg.useAll == true, function(v)
	webhookCfg.useAll = v and true or false
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUseAll", webhookCfg.useAll)
	end
end)
NAgui.addSlider("Min Delivery Interval", 0, 30, NAmanage.clampNumber(webhookCfg.minInterval, 0, 30, 2), 0.5, " s", function(v)
	webhookCfg.minInterval = NAmanage.clampNumber(v, 0, 30, 2)
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookInterval", webhookCfg.minInterval)
	end
end)
NAgui.addToggle("Separate Event Cooldowns", webhookCfg.options.separateCooldowns, function(v)
	webhookCfg.options.separateCooldowns = v and true or false
	webhookCfg.lastSentByKind = {}
	NAmanage.SaveWebhookOptions()
end)

NAgui.addSection("Webhook Event Capture")
NAgui.addToggle("Send Join/Leave", webhookCfg.enableJoinLeave, function(v)
	webhookCfg.enableJoinLeave = v and true or false
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookJoinLeave", webhookCfg.enableJoinLeave)
	end
end)
NAgui.addToggle("Send Chat Messages", webhookCfg.enableChat, function(v)
	webhookCfg.enableChat = v and true or false
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookChat", webhookCfg.enableChat)
	end
end)
NAgui.addToggle("Send Command Logs", webhookCfg.enableCommands, function(v)
	webhookCfg.enableCommands = v and true or false
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookCommands", webhookCfg.enableCommands)
	end
end)

NAgui.addSection("Webhook Appearance")
NAgui.addInput("Webhook Username", "Nameless Admin", webhookCfg.options.username, function(text)
	webhookCfg.options.username = tostring(text or ""):sub(1, 80)
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("Webhook Avatar URL", "https://example.com/avatar.png", webhookCfg.options.avatarUrl, function(text)
	webhookCfg.options.avatarUrl = text or ""
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Use Rich Embeds", webhookCfg.options.useEmbeds, function(v)
	webhookCfg.options.useEmbeds = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("Embed Title Prefix", "Nameless Admin", webhookCfg.options.titlePrefix, function(text)
	webhookCfg.options.titlePrefix = tostring(text or ""):sub(1, 120)
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("Embed Footer", "Nameless Admin", webhookCfg.options.footerText, function(text)
	webhookCfg.options.footerText = tostring(text or ""):sub(1, 2048)
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("Embed Thumbnail URL", "https://example.com/icon.png", webhookCfg.options.thumbnailUrl, function(text)
	webhookCfg.options.thumbnailUrl = text or ""
	NAmanage.SaveWebhookOptions()
end)
NAgui.addInput("Embed Image URL", "https://example.com/banner.png", webhookCfg.options.imageUrl, function(text)
	webhookCfg.options.imageUrl = text or ""
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Include Timestamp", webhookCfg.options.includeTimestamp, function(v)
	webhookCfg.options.includeTimestamp = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Include Server Context", webhookCfg.options.includeServerInfo, function(v)
	webhookCfg.options.includeServerInfo = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Block All Mentions", webhookCfg.options.blockMentions, function(v)
	webhookCfg.options.blockMentions = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Silent Notifications", webhookCfg.options.silent, function(v)
	webhookCfg.options.silent = v and true or false
	NAmanage.SaveWebhookOptions()
end)
NAgui.addToggle("Text To Speech", webhookCfg.options.tts, function(v)
	webhookCfg.options.tts = v and true or false
	NAmanage.SaveWebhookOptions()
end)

NAgui.addSection("Webhook Event Colors")
for _, colorInfo in {
	{ "Join Color", "join" };
	{ "Leave Color", "leave" };
	{ "Chat Color", "chat" };
	{ "Command Color", "command" };
	{ "Main Message Color", "main" };
	{ "Test Color", "test" };
} do
	const colorLabel, colorKey = colorInfo[1], colorInfo[2]
	NAgui.addInput(colorLabel, "Hex: 7C3AED", webhookCfg.options.colors[colorKey], function(text)
		webhookCfg.options.colors[colorKey] = NAmanage.NormalizeWebhookHex(text, NAmanage.WebhookColorDefaults[colorKey])
		NAmanage.SaveWebhookOptions()
	end)
end

NAgui.addSection("Webhook Event Templates")
NAgui.addSection("Placeholders: {player} {display} {userId} {message} {command} {placeId} {gameId} {jobId} {players} {maxPlayers} {admin} {time}")
NAgui.addInput("Join Template", "**{player}** joined the server.", webhookCfg.templates.join, function(text)
	webhookCfg.templates.join = text ~= "" and text or NAmanage.WebhookTemplateDefaults.join
	NAmanage.SaveWebhookTemplates()
end)
NAgui.addInput("Leave Template", "**{player}** left the server.", webhookCfg.templates.leave, function(text)
	webhookCfg.templates.leave = text ~= "" and text or NAmanage.WebhookTemplateDefaults.leave
	NAmanage.SaveWebhookTemplates()
end)
NAgui.addInput("Chat Template", "**{player}:** {message}", webhookCfg.templates.chat, function(text)
	webhookCfg.templates.chat = text ~= "" and text or NAmanage.WebhookTemplateDefaults.chat
	NAmanage.SaveWebhookTemplates()
end)
NAgui.addInput("Command Template", "**{player}** ran `{command}`", webhookCfg.templates.command, function(text)
	webhookCfg.templates.command = text ~= "" and text or NAmanage.WebhookTemplateDefaults.command
	NAmanage.SaveWebhookTemplates()
end)

NAgui.addSection("Webhook Tests & Diagnostics")
NAmanage.WebhookSampleContext = NAmanage.WebhookSampleContext or {
	player = "ExamplePlayer";
	display = "Example Player";
	userId = "123456789";
	message = "Hello from Nameless Admin.";
	command = ";fly me";
	action = "joined";
}
NAmanage.SendWebhookUiTest = NAmanage.SendWebhookUiTest or function(kind)
	local content
	if kind == "test" then
		content = Format("Configuration test from %s.", adminName or "NA")
	else
		content = NAmanage.BuildWebhookEventText(kind, NAmanage.WebhookSampleContext)
	end
	local ok, err, count = NAmanage.SendIntegrationWebhook(kind, content)
	if ok then
		DoNotif(Format("Webhook test sent to %d route(s).", tonumber(count) or 1), 3)
	else
		DoNotif("Webhook test failed: "..tostring(err), 4)
	end
end
NAgui.addButton("Test All Configured Webhooks", function()
	NAmanage.SendWebhookUiTest("test")
end)
NAgui.addButton("Test Join Route", function()
	NAmanage.SendWebhookUiTest("join")
end)
NAgui.addButton("Test Leave Route", function()
	NAmanage.SendWebhookUiTest("leave")
end)
NAgui.addButton("Test Chat Route", function()
	NAmanage.SendWebhookUiTest("chat")
end)
NAgui.addButton("Test Command Route", function()
	NAmanage.SendWebhookUiTest("command")
end)
NAgui.addButton("Copy Payload Preview", function()
	const previewText = NAmanage.BuildWebhookEventText("chat", NAmanage.WebhookSampleContext)
	const payload = NAmanage.BuildIntegrationWebhookPayload("chat", previewText)
	local ok, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, payload)
	if not ok then
		DoNotif("Preview encode failed: "..tostring(encoded), 3)
	elseif type(setclipboard) == "function" then
		setclipboard(encoded)
		DoNotif("Webhook payload preview copied.", 2)
	else
		DoNotif(encoded, 5)
	end
end)
NAgui.addButton("Show Delivery Stats", function()
	const stats = webhookCfg.stats
	const statusText = stats.lastStatus and tostring(stats.lastStatus) or "none"
	local message = Format("Sent: %d | Failed: %d | Last HTTP: %s", stats.sent, stats.failed, statusText)
	if stats.lastError ~= "" then
		message ..= " | Error: "..NAmanage.WebhookClampText(stats.lastError, 120)
	end
	DoNotif(message, 5)
end)
NAgui.addButton("Reset Delivery Stats", function()
	webhookCfg.stats.sent = 0
	webhookCfg.stats.failed = 0
	webhookCfg.stats.lastStatus = nil
	webhookCfg.stats.lastError = ""
	webhookCfg.stats.lastSentAt = 0
	DoNotif("Webhook delivery stats reset.", 2)
end)

NAgui.addSection("Main Webhook Sender")
NAgui.addInput("Main Webhook", "https://discord.com/api/webhooks/...", webhookCfg.urls.main, function(text)
	webhookCfg.urls.main = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookUrlMain", webhookCfg.urls.main)
	end
end)
NAgui.addInput("Message", "Enter message to send", webhookCfg.mainMessage, function(text)
	webhookCfg.mainMessage = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookDraft", webhookCfg.mainMessage)
	end
end)
NAgui.addButton("Send Main Webhook Message", function()
	const msg = webhookCfg.mainMessage or ""
	if msg == "" then
		DoNotif("Please enter a message to send.", 3)
		return
	end
	local ok, err = NAmanage.SendIntegrationWebhook("main", msg)
	if ok then
		DoNotif("Main webhook message sent.", 2)
	else
		DoNotif("Main webhook failed: "..tostring(err), 3)
	end
end)

NAgui.addSection("Raw Webhook Payload")
NAgui.addInput("Raw JSON Payload", [[{"content":"Hello from Nameless Admin"}]], webhookCfg.rawPayload, function(text)
	webhookCfg.rawPayload = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationWebhookRawDraft", webhookCfg.rawPayload)
	end
end)
NAgui.addButton("Send Raw JSON To Main Webhook", function()
	local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, webhookCfg.rawPayload or "")
	if not okDecode or type(decoded) ~= "table" then
		DoNotif("Raw webhook JSON is invalid: "..tostring(decoded), 4)
		return
	end
	local ok, err = NAmanage.SendIntegrationWebhook("main", decoded)
	if ok then
		DoNotif("Raw webhook payload sent.", 2)
	else
		DoNotif("Raw webhook failed: "..tostring(err), 3)
	end
end)
NAgui.addButton("Copy Raw JSON Example", function()
	const example = [[{"content":"Optional plain text","embeds":[{"title":"Custom title","description":"Custom description","color":8131565}]}]]
	if type(setclipboard) == "function" then
		setclipboard(example)
		DoNotif("Raw webhook JSON example copied.", 2)
	else
		DoNotif(example, 5)
	end
end)

NAgui.addSection("API Health Checks")
const function setHealthEndpoint(i, val)
	NAStuff.Integrations.health.endpoints[i] = val or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationHealthEndpoints", NAStuff.Integrations.health.endpoints)
	end
end
const healthDefaults = NAStuff.Integrations.health.endpoints
for i = 1, 3 do
	NAgui.addInput("Endpoint #"..i, "https://example.com/health", healthDefaults[i] or "", function(text)
		setHealthEndpoint(i, text)
	end)
end
NAgui.addButton("Ping Endpoints", function()
	const results = NAmanage.HealthPingAll()
	if #results == 0 then
		DoNotif("No endpoints configured.", 3)
	else
		DoNotif(Concat(results, " | "), 4)
	end
end)
NAgui.addButton("Copy Health Report", function()
	const results = NAmanage.HealthPingAll()
	const report = #results > 0 and Concat(results, " | ") or "No endpoints configured."
	if type(setclipboard) == "function" then
		setclipboard(report)
		DoNotif("Health report copied.", 2)
	else
		DoNotif(report, 5)
	end
end)
NAgui.addButton("Send Health Report To Main Webhook", function()
	const results = NAmanage.HealthPingAll()
	if #results == 0 then
		DoNotif("No endpoints configured.", 3)
		return
	end
	local ok, err = NAmanage.SendIntegrationWebhook("main", "**API Health Report**\n"..Concat(results, "\n"))
	if ok then
		DoNotif("Health report sent to main webhook.", 2)
	else
		DoNotif("Health report failed: "..tostring(err), 3)
	end
end)

NAgui.addSection("Notes / Clipboard")
NAgui.addInput("Note Text", "Optional note to save/copy", NAStuff.Integrations.notes.last, function(text)
	NAStuff.Integrations.notes.last = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationNotesLast", NAStuff.Integrations.notes.last)
	end
end)
NAgui.addButton("Copy Server Info + Note", function()
	const note = NAStuff.Integrations.notes.last or ""
	const payload = NAmanage.ComposeServerNote(note)
	if setclipboard then
		setclipboard(payload)
		DoNotif("Server info copied to clipboard.", 2)
	else
		DoNotif(payload, 3)
	end
end)

NAgui.addSection("Server Actions")
const function copyIntegrationText(label, value)
	if type(setclipboard) ~= "function" then
		DoNotif("Your executor does not support setclipboard.", 3)
		return false
	end
	local ok, err = pcall(setclipboard, tostring(value or ""))
	if ok then
		DoNotif(label.." copied to clipboard.", 2)
		return true
	end
	DoNotif("Clipboard failed: "..tostring(err), 3)
	return false
end

const function getIntegrationTeleportScript()
	const placeId = tostring(game.PlaceId or "")
	const jobId = tostring(game.JobId or "")
	if placeId == "" or jobId == "" then
		return ""
	end
	return Concat({
		NAmanage.ResolverCode,
		'local Players = SR.cs("Players", cloneref or SR.cr)',
		'local TeleportService = SR.cs("TeleportService", cloneref or SR.cr)',
		'local ExperienceService = SR.cs("ExperienceService", cloneref or SR.cr)',
		'local lp = Players.LocalPlayer',
		'local params = { placeId = '..placeId..', gameInstanceId = '..Format("%q", jobId)..' }',
		'local usedFallback = false',
		'local function fallback() if usedFallback then return end usedFallback = true pcall(function() ExperienceService:LaunchExperience(params) end) end',
		'local con; con = TeleportService.TeleportInitFailed:Connect(function(player) if player == lp then if con then con:Disconnect() end fallback() end end)',
		'local ok = pcall(function() TeleportService:TeleportToPlaceInstance('..placeId..', '..Format("%q", jobId)..', lp) end)',
		'if not ok then if con then con:Disconnect() end fallback() end',
	}, "\n")
end

const function getIntegrationServerIds()
	const parts = {
		"PlaceId: "..tostring(game.PlaceId or ""),
		"GameId: "..tostring(game.GameId or ""),
	}
	const jobId = tostring(game.JobId or "")
	if jobId ~= "" then
		parts[#parts + 1] = "JobId: "..jobId
	end
	return Concat(parts, " | ")
end

const function getIntegrationGameUrl()
	const placeId = tostring(game.PlaceId or "")
	if placeId == "" then
		return ""
	end
	return "https://www.roblox.com/games/"..placeId
end

NAgui.addButton("Copy PlaceId", function()
	copyIntegrationText("PlaceId", game.PlaceId or "")
end)
NAgui.addButton("Copy GameId", function()
	const gameId = tostring(game.GameId or "")
	if gameId == "" then
		DoNotif("This game does not expose a GameId yet.", 3)
		return
	end
	copyIntegrationText("GameId", gameId)
end)
NAgui.addButton("Copy JobId", function()
	const jobId = tostring(game.JobId or "")
	if jobId == "" then
		DoNotif("This server does not expose a JobId yet.", 3)
		return
	end
	copyIntegrationText("JobId", jobId)
end)
NAgui.addButton("Copy Teleport Script", function()
	const scriptText = getIntegrationTeleportScript()
	if scriptText == "" then
		DoNotif("Teleport script unavailable right now.", 3)
		return
	end
	copyIntegrationText("Teleport script", scriptText)
end)
NAgui.addButton("Copy All Server IDs", function()
	copyIntegrationText("Server IDs", getIntegrationServerIds())
end)
NAgui.addButton("Copy Game URL", function()
	const gameUrl = getIntegrationGameUrl()
	if gameUrl == "" then
		DoNotif("Game URL unavailable right now.", 3)
		return
	end
	copyIntegrationText("Game URL", gameUrl)
end)
NAgui.addButton("Send Server Info To Main Webhook", function()
	const payload = NAmanage.ComposeServerNote(NAStuff.Integrations.notes.last or "")
	local ok, err = NAmanage.SendIntegrationWebhook("main", payload)
	if ok then
		DoNotif("Server info sent to main webhook.", 2)
	else
		DoNotif("Main webhook failed: "..tostring(err), 3)
	end
end)
NAgui.addButton("Ping Main Webhook + Server Info", function()
	const note = NAStuff.Integrations.notes.last or ""
	const payload = Format("[Ping] %s | %s", adminName or "NA", NAmanage.ComposeServerNote(note))
	local ok, err = NAmanage.SendIntegrationWebhook("main", payload)
	if ok then
		DoNotif("Main webhook ping sent.", 2)
	else
		DoNotif("Main webhook failed: "..tostring(err), 3)
	end
end)
NAgui.addButton("Send Server IDs To Main Webhook", function()
	const payload = Format("[Server IDs] %s | %s", adminName or "NA", getIntegrationServerIds())
	local ok, err = NAmanage.SendIntegrationWebhook("main", payload)
	if ok then
		DoNotif("Server IDs sent to main webhook.", 2)
	else
		DoNotif("Main webhook failed: "..tostring(err), 3)
	end
end)

NAgui.addSection("Bloxstrap RPC Settings")
NAgui.addToggle("Custom RPC Text", NAStuff.Integrations.rpc.useCustom, function(v)
	NAStuff.Integrations.rpc.useCustom = v and true or false
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationRpcUseCustom", NAStuff.Integrations.rpc.useCustom)
	end
	if NAmanage.btEnabled() then
		NAmanage.btUpdate()
	end
end)
NAgui.addInput("RPC Details Text", "Supports {cmds} {game}", NAStuff.Integrations.rpc.details, function(text)
	NAStuff.Integrations.rpc.details = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationRpcDetails", NAStuff.Integrations.rpc.details)
	end
	if NAmanage.btEnabled() and NAStuff.Integrations.rpc.useCustom then
		NAmanage.btUpdate()
	end
end)
NAgui.addInput("RPC State Text", "Supports {cmds} {game}", NAStuff.Integrations.rpc.state, function(text)
	NAStuff.Integrations.rpc.state = text or ""
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("integrationRpcState", NAStuff.Integrations.rpc.state)
	end
	if NAmanage.btEnabled() and NAStuff.Integrations.rpc.useCustom then
		NAmanage.btUpdate()
	end
end)
NAgui.addButton("Refresh RPC Presence", function()
	NAmanage.btUpdate()
	DoNotif("Bloxstrap RPC refreshed.", 2)
end)

NAgui.addTab(NA_TABS.TAB_INTERFACE, { order = 2, textIcon = "two-makeup-brushes" })
NAgui.setTab(NA_TABS.TAB_INTERFACE)

NAgui.clamp01 = NAgui.clamp01 or function(v, fallback)
	local n = tonumber(v)
	if n == nil then
		return fallback or 0
	end
	if n < 0 then n = 0 elseif n > 1 then n = 1 end
	return n
end

NAStuff.IconDefaultTrans = NAStuff.IconDefaultTrans or {
	background = NAStuff.iconAppearance and NAStuff.iconAppearance.background or 0,
	image = NAStuff.iconAppearance and NAStuff.iconAppearance.image or 0,
	text = NAStuff.iconAppearance and NAStuff.iconAppearance.text or 0,
	stroke = NAStuff.iconAppearance and NAStuff.iconAppearance.stroke or 0.7,
}

NAmanage.destroyCrosshair=function()
	if NAStuff.CrosshairGui then
		pcall(function() NAStuff.CrosshairGui:Destroy() end)
	end
	NAStuff.CrosshairGui = nil
end

NAmanage.applyCrosshair = function()
	if not NAStuff.CrosshairEnabled then
		NAmanage.destroyCrosshair()
		return
	end
	local targetParent = NAStuff.NASCREENGUI
	if not targetParent or not targetParent.Parent then
		targetParent = (type(NAmanage.guiCHECKINGAHHHHH) == "function" and NAmanage.guiCHECKINGAHHHHH()) or nil
	end
	if not targetParent then
		const pg = Services.Players and Services.Players.LocalPlayer and Services.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		targetParent = pg
	end
	if not targetParent then return end
	if NAStuff.CrosshairGui and NAStuff.CrosshairGui.Parent ~= targetParent then
		NAmanage.destroyCrosshair()
	end
	if not NAStuff.CrosshairGui then
		const gui = InstanceNew("ScreenGui")
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Archivable = false
		local ok = pcall(function()
			gui.Parent = targetParent
		end)
		if not ok then
			const fallbackPg = Services.Players and Services.Players.LocalPlayer and Services.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if fallbackPg then
				ok = pcall(function()
					gui.Parent = fallbackPg
				end)
			end
		end
		if not ok then
			gui:Destroy()
			return
		end
		NAStuff.CrosshairGui = gui
	end
	const gui = NAStuff.CrosshairGui
	gui:ClearAllChildren()

	const size = math.clamp(tonumber(NAStuff.CrosshairSize) or 8, 2, 100)
	const thick = math.clamp(tonumber(NAStuff.CrosshairThickness) or 2, 1, 20)
	const color = NAStuff.CrosshairColor or Color3.new(1, 1, 1)
	const gap = math.clamp(math.floor((tonumber(NAStuff.CrosshairGap) or 2) + 0.5), 0, 30)
	const showCenter = NAStuff.CrosshairShowCenter ~= false

	const function line(w, h, pos)
		const f = InstanceNew("Frame")
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.new(0, w, 0, h)
		f.Position = pos
		f.Parent = gui
		return f
	end

	if showCenter then
		line(thick, thick, UDim2.fromScale(0.5, 0.5))
	end

	line(thick, size, UDim2.new(0.5, 0, 0.5, -(gap + size / 2))) -- top
	line(thick, size, UDim2.new(0.5, 0, 0.5,  (gap + size / 2))) -- bottom
	line(size, thick, UDim2.new(0.5, -(gap + size / 2), 0.5, 0)) -- left
	line(size, thick, UDim2.new(0.5,  (gap + size / 2), 0.5, 0)) -- right
end

NAmanage.applyIconShape = function(shape)
	const normalized = NAgui.sanitizeIconShape(shape)
	NAStuff.IconShape = normalized
	if UICorner then
		UICorner.CornerRadius = NAgui.getIconShapeCornerRadius(normalized)
	end
	return normalized
end

NAmanage.applyIconAppearance = function()
	if not TextButton then return end
	const clamp01 = NAgui.clamp01
	const label = IconFallbackText
	const bg = clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.background or 0, 0)
	if NAStuff.iconAppearance then NAStuff.iconAppearance.background = bg end
	TextButton.BackgroundTransparency = bg
	if TextButton:IsA("ImageButton") then
		const imgT = clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.image or 0, 0)
		if NAStuff.iconAppearance then NAStuff.iconAppearance.image = imgT end
		TextButton.ImageTransparency = imgT
	else
		const txtT = clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.text or 0, 0)
		if NAStuff.iconAppearance then NAStuff.iconAppearance.text = txtT end
		TextButton.TextTransparency = txtT
		const strokeT = clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.stroke or 0.7, 0.7)
		if NAStuff.iconAppearance then NAStuff.iconAppearance.stroke = strokeT end
		TextButton.TextStrokeTransparency = strokeT
	end
	if label then
		if NAStuff.iconAppearance and NAStuff.iconAppearance.text ~= nil then
			label.TextTransparency = clamp01(NAStuff.iconAppearance.text, 0)
		end
		if NAStuff.iconAppearance and NAStuff.iconAppearance.stroke ~= nil then
			label.TextStrokeTransparency = clamp01(NAStuff.iconAppearance.stroke, 0.7)
		end
	end
	if NAStuff.IconInvisible == true and NAgui.applyIconVisibility then
		NAgui.applyIconVisibility(true)
	end
end

NAmanage.applyTopbarStyle = function()
	const clamp01 = NAgui.clamp01
	NAmanage.Topbar_ApplyButtonShape(NAStuff.TopbarButtonShape, { save = false })
	const glass = TopBarApp and TopBarApp.tGlass
	if glass then
		glass.BackgroundTransparency = clamp01(NAStuff.TopbarGlassTransparency or 0.12, 0.12)
	end
	const stroke = TopBarApp and TopBarApp.tStroke
	if stroke then
		stroke.Transparency = clamp01(NAStuff.TopbarStrokeTransparency or 0.15, 0.15)
	end
	const panel = TopBarApp and TopBarApp.underlay
	if panel then
		panel.BackgroundTransparency = clamp01(NAStuff.TopbarPanelTransparency or 0.1, 0.1)
	end
	const buttonTransparency = clamp01(NAStuff.TopbarButtonTransparency or 0.18, 0.18)
	const scroll = TopBarApp and TopBarApp.scroll
	if scroll then
		for _, btn in scroll:GetChildren() do
			if btn:IsA("TextButton") then
				const bg = btn:FindFirstChildOfClass("Frame")
				if bg then
					bg.BackgroundTransparency = buttonTransparency
				end
			end
		end
	end
	if TopBarApp and TopBarApp.isOpen ~= nil and NAmanage.Topbar_UpdateToggleVisual then
		NAmanage.Topbar_UpdateToggleVisual(TopBarApp.isOpen, { skipIcon = true })
	end
end

NAmanage.applySideSwipeStyle = function(opts)
	const clamp01 = NAgui.clamp01
	if NAmanage.SideSwipe_Init then
		NAmanage.SideSwipe_Init()
	end
	if SideSwipeApp then
		if SideSwipeApp.underlay then
			const basePanelTransparency = clamp01(NAStuff.SideSwipePanelTransparency or 0.35, 0.35)
			SideSwipeApp.underlay.BackgroundTransparency = SideSwipeApp.isOpen and math.max(0, basePanelTransparency - 0.27) or basePanelTransparency
		end
		if SideSwipeApp.handles then
			const ht = clamp01(NAStuff.SideSwipeHandleTransparency or 0.72, 0.72)
			if SideSwipeApp.handles.left then
				SideSwipeApp.handles.left.BackgroundTransparency = ht
			end
			if SideSwipeApp.handles.right then
				SideSwipeApp.handles.right.BackgroundTransparency = ht
			end
		end
		const scroll = SideSwipeApp.scroll
		if scroll then
			scroll.ScrollBarThickness = math.clamp(math.floor((tonumber(NAStuff.SideSwipeScrollBarThickness) or 4) + 0.5), 0, 12)
		end
		if SideSwipeApp.scroll then
			const buttonTransparency = clamp01(NAStuff.SideSwipeButtonTransparency or 0.16, 0.16)
			for _, btn in SideSwipeApp.scroll:GetChildren() do
				if btn:IsA("TextButton") then
					const bg = btn:FindFirstChildOfClass("Frame")
					if bg then
						bg.BackgroundTransparency = buttonTransparency
					end
				end
			end
		end
		const layout = SideSwipeApp.layout
		if layout and layout.Parent then
			const pad = layout.Parent:FindFirstChildOfClass("UIPadding")
			if pad then
				-- force a layout refresh by toggling padding
				const old = pad.PaddingTop
				pad.PaddingTop = old + UDim.new(0, 0)
				pad.PaddingTop = old
			end
		end
		if SideSwipeApp.scroll and SideSwipeApp.scroll:FindFirstChildWhichIsA("UIListLayout", true) then
			const list = SideSwipeApp.scroll:FindFirstChildWhichIsA("UIListLayout", true)
			if list then
				-- triggers AbsoluteContentSize recompute
				list.Padding = list.Padding
			end
		end
		if opts and opts.rebuild and NAmanage.SideSwipe_Rebuild then
			NAmanage.SideSwipe_Rebuild()
		end
		if NAmanage.SideSwipe_UpdateCanvas then
			NAmanage.SideSwipe_UpdateCanvas()
		end
		if NAmanage.SideSwipe_PositionHandles then
			NAmanage.SideSwipe_PositionHandles()
		end
	end
end


const previousRobloxTopbarEditor = NAmanage.RobloxTopbarEditor
if type(NAmanage.RobloxTopbar_SetEnabled) == "function" and type(previousRobloxTopbarEditor) == "table" and previousRobloxTopbarEditor.enabled == true then
	pcall(NAmanage.RobloxTopbar_SetEnabled, false)
end
NAmanage.RobloxTopbarEditor = {}

do
	const editor = NAmanage.RobloxTopbarEditor
	editor.enabled = false
	editor.applying = false
	editor.applyQueued = false
	editor.geometryQueued = false
	editor.generation = 0
	editor.originals = setmetatable({}, { __mode = "k" })
	editor.activePatches = setmetatable({}, { __mode = "k" })
	editor.dynamicPatches = setmetatable({}, { __mode = "k" })
	editor.owned = {}
	editor.connections = {}
	editor.rootConnections = {}
	editor.visibilityConnections = {}
	editor.cornerHelpers = setmetatable({}, { __mode = "k" })
	editor.strokeHelpers = setmetatable({}, { __mode = "k" })
	editor.scaleHelpers = setmetatable({}, { __mode = "k" })
	editor.paddingHelpers = setmetatable({}, { __mode = "k" })
	editor.groupFrames = {}
	editor.groupSpecs = {}
	editor.root = nil
	editor.app = nil
	editor.targets = nil
	editor.cameraConnection = nil

	local scheduleApply
	local scheduleGeometry
	local updateGeometry

	const function disconnectList(list)
		for i = #list, 1, -1 do
			const connection = list[i]
			list[i] = nil
			if connection then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end
	end

	const function disconnectCamera()
		if editor.cameraConnection then
			pcall(function()
				editor.cameraConnection:Disconnect()
			end)
			editor.cameraConnection = nil
		end
	end

	const function trackOwned(object)
		if object then
			editor.owned[#editor.owned + 1] = object
		end
		return object
	end

	const function clearOwned()
		for i = #editor.owned, 1, -1 do
			const object = editor.owned[i]
			editor.owned[i] = nil
			if object then
				pcall(function()
					object:Destroy()
				end)
			end
		end
		editor.cornerHelpers = setmetatable({}, { __mode = "k" })
		editor.strokeHelpers = setmetatable({}, { __mode = "k" })
		editor.scaleHelpers = setmetatable({}, { __mode = "k" })
		editor.paddingHelpers = setmetatable({}, { __mode = "k" })
		editor.groupFrames = {}
		editor.groupSpecs = {}
	end

	const function safeGet(instance, property)
		if not instance then
			return false, nil
		end
		return pcall(function()
			return instance[property]
		end)
	end

	const function remember(instance, property)
		if not instance then
			return nil
		end
		local properties = editor.originals[instance]
		if not properties then
			properties = {}
			editor.originals[instance] = properties
		end
		local record = properties[property]
		if not record then
			local ok, value = safeGet(instance, property)
			if ok then
				record = { value = value }
				properties[property] = record
			end
		end
		return record and record.value or nil
	end

	const function baseValue(instance, property)
		const properties = instance and editor.originals[instance]
		const record = properties and properties[property]
		if record then
			return record.value
		end
		return remember(instance, property)
	end

	const function writeProperty(instance, property, value)
		if not instance then
			return false
		end
		remember(instance, property)
		local ok, current = safeGet(instance, property)
		if ok and current == value then
			return true
		end
		return pcall(function()
			instance[property] = value
		end)
	end

	const function restoreProperty(instance, property)
		const properties = instance and editor.originals[instance]
		const record = properties and properties[property]
		if not record then
			return
		end
		pcall(function()
			if instance[property] ~= record.value then
				instance[property] = record.value
			end
		end)
	end

	const function restoreAll()
		for instance, properties in editor.originals do
			if instance then
				for property, record in properties do
					pcall(function()
						if instance[property] ~= record.value then
							instance[property] = record.value
						end
					end)
				end
			end
		end
		editor.originals = setmetatable({}, { __mode = "k" })
		editor.activePatches = setmetatable({}, { __mode = "k" })
		editor.dynamicPatches = setmetatable({}, { __mode = "k" })
	end

	const function want(desired, instance, property, value)
		if not instance then
			return
		end
		local properties = desired[instance]
		if not properties then
			properties = {}
			desired[instance] = properties
		end
		properties[property] = value
	end

	const function applyDesired(desired)
		for instance, properties in editor.activePatches do
			const wanted = desired[instance]
			for property in properties do
				if not wanted or wanted[property] == nil then
					restoreProperty(instance, property)
					properties[property] = nil
				end
			end
			if next(properties) == nil then
				editor.activePatches[instance] = nil
			end
		end
		for instance, properties in desired do
			local active = editor.activePatches[instance]
			if not active then
				active = {}
				editor.activePatches[instance] = active
			end
			for property, value in properties do
				writeProperty(instance, property, value)
				active[property] = value
			end
		end
	end

	const function setDynamic(instance, property, value)
		if not instance then
			return
		end
		writeProperty(instance, property, value)
		local properties = editor.dynamicPatches[instance]
		if not properties then
			properties = {}
			editor.dynamicPatches[instance] = properties
		end
		properties[property] = true
	end

	const function restoreDynamic(instance, property)
		const properties = instance and editor.dynamicPatches[instance]
		if not properties or not properties[property] then
			return
		end
		restoreProperty(instance, property)
		properties[property] = nil
		if next(properties) == nil then
			editor.dynamicPatches[instance] = nil
		end
	end

	const function lowerName(instance)
		return instance and tostring(instance.Name):lower() or ""
	end

	const function findTopbarApp()
		if not Services.CoreGui then
			return nil, nil
		end
		const root = Services.CoreGui:FindFirstChild("TopBarApp")
		if not root then
			return nil, nil
		end
		if root:IsA("ScreenGui") and root:FindFirstChild("MenuIconHolder") and root:FindFirstChild("UnibarLeftFrame") then
			return root, root
		end
		const direct = root:FindFirstChild("TopBarApp")
		if direct and direct:IsA("ScreenGui") and direct:FindFirstChild("MenuIconHolder") and direct:FindFirstChild("UnibarLeftFrame") then
			return root, direct
		end
		for _, descendant in root:GetDescendants() do
			if descendant:IsA("ScreenGui") and descendant:FindFirstChild("MenuIconHolder") and descendant:FindFirstChild("UnibarLeftFrame") then
				return root, descendant
			end
		end
		return root, nil
	end

	const function classifyButton(instance)
		const tokens = { lowerName(instance) }
		local scanned = 0
		for _, descendant in instance:GetDescendants() do
			tokens[#tokens + 1] = lowerName(descendant)
			scanned += 1
			if scanned >= 64 then
				break
			end
		end
		const joined = table.concat(tokens, " ")
		if joined:find("nine_dot", 1, true) or joined:find("nine dot", 1, true) or joined:find("overflow", 1, true) or joined:find("more", 1, true) then
			return "more"
		end
		if joined:find("voice", 1, true) or joined:find("microphone", 1, true) or joined:find("mic", 1, true) or joined:find("audio", 1, true) then
			return "voice"
		end
		if joined:find("chat", 1, true) then
			return "chat"
		end
		return "other"
	end

	const function isButtonFrame(instance)
		if not instance or not instance:IsA("GuiObject") or instance.Name:sub(1, 3) == "NA_" then
			return false
		end
		return instance:FindFirstChild("IntegrationIconFrame") ~= nil or instance:FindFirstChildWhichIsA("GuiButton") ~= nil
	end

	const function resolveTargets(app)
		const menuHolder = app and app:FindFirstChild("MenuIconHolder", true) or nil
		const triggerPoint = menuHolder and menuHolder:FindFirstChild("TriggerPoint", true) or nil
		const menuHit = triggerPoint and (triggerPoint:FindFirstChild("IconHitArea", true) or triggerPoint:FindFirstChildWhichIsA("GuiButton", true)) or nil
		const menuIcon = menuHit and (menuHit:FindFirstChild("ScalingIcon", true) or menuHit:FindFirstChildWhichIsA("TextLabel", true) or menuHit:FindFirstChildWhichIsA("ImageLabel", true)) or nil
		const unibar = app and app:FindFirstChild("UnibarLeftFrame", true) or nil
		const unibarMenu = unibar and unibar:FindFirstChild("UnibarMenu", true) or nil
		local buttonContainer = nil
		local bestCount = 0
		if unibarMenu then
			const scope = unibarMenu:FindFirstChild("Unibar", true) or unibarMenu:FindFirstChild("2") or unibarMenu
			const candidates = { scope }
			for _, descendant in scope:GetDescendants() do
				candidates[#candidates + 1] = descendant
			end
			for _, descendant in candidates do
				if descendant:IsA("GuiObject") and descendant.Name:sub(1, 3) ~= "NA_" then
					local count = 0
					for _, child in descendant:GetChildren() do
						if isButtonFrame(child) then
							count += 1
						end
					end
					if count > bestCount then
						buttonContainer = descendant
						bestCount = count
					end
				end
			end
		end
		const holder = buttonContainer and buttonContainer.Parent or nil
		local background = nil
		if holder then
			for _, child in holder:GetChildren() do
				if child ~= buttonContainer and child:IsA("GuiObject") and child.Name:sub(1, 3) ~= "NA_" and child:FindFirstChildOfClass("UICorner") then
					background = child
					break
				end
			end
		end
		const buttons = {}
		if buttonContainer then
			for _, child in buttonContainer:GetChildren() do
				if isButtonFrame(child) then
					buttons[#buttons + 1] = child
				end
			end
		end
		return {
			menuHolder = menuHolder;
			triggerPoint = triggerPoint;
			menuHit = menuHit;
			menuIcon = menuIcon;
			unibar = unibar;
			unibarMenu = unibarMenu;
			unibarPadding = unibar and unibar:FindFirstChildOfClass("UIPadding") or nil;
			holder = holder;
			background = background;
			buttonContainer = buttonContainer;
			buttons = buttons;
			subMenuHost = unibarMenu and unibarMenu:FindFirstChild("SubMenuHost", true) or nil;
		}
	end

	const function sortButtons(buttons)
		table.sort(buttons, function(a, b)
			const aPosition = baseValue(a, "Position") or a.Position
			const bPosition = baseValue(b, "Position") or b.Position
			if aPosition.X.Scale ~= bPosition.X.Scale then
				return aPosition.X.Scale < bPosition.X.Scale
			end
			if aPosition.X.Offset ~= bPosition.X.Offset then
				return aPosition.X.Offset < bPosition.X.Offset
			end
			const aOrder = baseValue(a, "LayoutOrder") or a.LayoutOrder
			const bOrder = baseValue(b, "LayoutOrder") or b.LayoutOrder
			if aOrder ~= bOrder then
				return aOrder < bOrder
			end
			return tostring(a.Name) < tostring(b.Name)
		end)
	end

	const function orderButtons(buttons, morePosition)
		local ordered = {}
		for _, button in buttons do
			ordered[#ordered + 1] = button
		end
		sortButtons(ordered)
		local moreButton = nil
		for _, button in ordered do
			if classifyButton(button) == "more" then
				moreButton = button
				break
			end
		end
		if moreButton and morePosition ~= "Original" then
			const filtered = {}
			for _, button in ordered do
				if button ~= moreButton then
					filtered[#filtered + 1] = button
				end
			end
			if morePosition == "Left" then
				table.insert(filtered, 1, moreButton)
			else
				filtered[#filtered + 1] = moreButton
			end
			ordered = filtered
		end
		return ordered, moreButton
	end

	const function layoutButtons(buttons, morePosition, layout)
		local ordered, moreButton = orderButtons(buttons, morePosition)
		if layout ~= "Menu + Chat + Voice" then
			return ordered, moreButton
		end
		const joined = {}
		const separated = {}
		for _, button in ordered do
			const role = classifyButton(button)
			if role == "chat" or role == "voice" then
				joined[#joined + 1] = button
			else
				separated[#separated + 1] = button
			end
		end
		if #joined == 0 then
			return ordered, moreButton
		end
		for _, button in separated do
			joined[#joined + 1] = button
		end
		return joined, moreButton
	end

	const function getOwnedHelper(map, target, className, name)
		local helper = map[target]
		if helper and helper.Parent == target then
			return helper
		end
		helper = target and target:FindFirstChild(name) or nil
		if helper and not helper:IsA(className) then
			helper = nil
		end
		if not helper and target then
			helper = InstanceNew(className)
			helper.Name = name
			helper.Parent = target
			trackOwned(helper)
		end
		map[target] = helper
		return helper
	end

	const function styleObject(desired, object, color, transparency, radius, strokeUsed)
		if not object then
			return
		end
		want(desired, object, "BackgroundColor3", color)
		want(desired, object, "BackgroundTransparency", transparency)
		local corner = object:FindFirstChildOfClass("UICorner")
		if corner and corner.Name ~= "NA_TopBarAppCorner" then
			want(desired, corner, "CornerRadius", UDim.new(0, radius))
		else
			corner = getOwnedHelper(editor.cornerHelpers, object, "UICorner", "NA_TopBarAppCorner")
			if corner then
				corner.CornerRadius = UDim.new(0, radius)
			end
		end
		const stroke = getOwnedHelper(editor.strokeHelpers, object, "UIStroke", "NA_TopBarAppStroke")
		if stroke then
			strokeUsed[stroke] = true
			stroke.Enabled = NAStuff.RobloxTopbarStrokeEnabled == true
			stroke.Color = NAStuff.RobloxTopbarStrokeColor or Color3.new(1, 1, 1)
			stroke.Transparency = math.clamp(tonumber(NAStuff.RobloxTopbarStrokeTransparency) or 0.5, 0, 1)
			stroke.Thickness = math.clamp(tonumber(NAStuff.RobloxTopbarStrokeThickness) or 1, 0, 4)
			pcall(function()
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			end)
		end
	end

	const function ensureLayout(targets, desired, ordered, buttonSize, gap, layout)
		if not targets.buttonContainer then
			return
		end
		const sidePadding = layout == "Controls Unified" and 4 or 0
		local visibleCount = 0
		for _, button in ordered do
			want(desired, button, "Size", UDim2.fromOffset(buttonSize, buttonSize))
			want(desired, button, "AnchorPoint", Vector2.new(0, 0))
			if button.Visible then
				want(desired, button, "Position", UDim2.fromOffset(sidePadding + visibleCount * (buttonSize + gap), 0))
				visibleCount += 1
			end
		end
		const width = sidePadding * 2 + visibleCount * buttonSize + math.max(0, visibleCount - 1) * gap
		want(desired, targets.holder, "AutomaticSize", Enum.AutomaticSize.None)
		want(desired, targets.holder, "Size", UDim2.fromOffset(width, buttonSize))
		if targets.background then
			want(desired, targets.background, "Position", UDim2.fromOffset(0, 0))
			want(desired, targets.background, "Size", UDim2.fromScale(1, 1))
		end
		want(desired, targets.buttonContainer, "Position", UDim2.fromOffset(0, 0))
		want(desired, targets.buttonContainer, "Size", UDim2.fromScale(1, 1))
		want(desired, targets.unibarMenu, "Size", UDim2.fromOffset(width, buttonSize))
	end

	const function applyOuterSizing(targets, desired, buttonSize, menuGap, verticalOffset, horizontalInset)
		const outerHeight = buttonSize + 4
		if targets.menuHolder then
			want(desired, targets.menuHolder, "AnchorPoint", Vector2.new(0, 0))
			want(desired, targets.menuHolder, "Position", UDim2.fromOffset(horizontalInset, verticalOffset))
			want(desired, targets.menuHolder, "Size", UDim2.new(1, -horizontalInset * 2, 0, outerHeight))
		end
		if targets.unibar then
			const left = horizontalInset + buttonSize + menuGap
			want(desired, targets.unibar, "AnchorPoint", Vector2.new(0, 0))
			want(desired, targets.unibar, "Position", UDim2.fromOffset(left, verticalOffset))
			want(desired, targets.unibar, "Size", UDim2.new(1, -left - horizontalInset, 0, outerHeight))
		end
		want(desired, targets.unibarPadding, "PaddingLeft", UDim.new(0, 0))
		want(desired, targets.unibarPadding, "PaddingTop", UDim.new(0, 2))
		want(desired, targets.unibarPadding, "PaddingBottom", UDim.new(0, 2))
		want(desired, targets.triggerPoint, "Position", UDim2.fromOffset(0, 0))
		want(desired, targets.triggerPoint, "Size", UDim2.new(0, buttonSize, 1, 0))
		want(desired, targets.menuHit, "AnchorPoint", Vector2.new(0, 0.5))
		want(desired, targets.menuHit, "Position", UDim2.fromScale(0, 0.5))
		want(desired, targets.menuHit, "Size", UDim2.fromOffset(buttonSize, buttonSize))
	end

	const function iconNodes(targets)
		const nodes = {}
		const seen = setmetatable({}, { __mode = "k" })
		const function add(node)
			if node and node:IsA("GuiObject") and not seen[node] then
				seen[node] = true
				nodes[#nodes + 1] = node
			end
		end
		add(targets.menuIcon)
		for _, button in targets.buttons do
			const iconFrame = button:FindFirstChild("IntegrationIconFrame", true)
			if iconFrame then
				for _, descendant in iconFrame:GetDescendants() do
					if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("ImageLabel") or descendant:IsA("ImageButton") then
						add(descendant)
					end
				end
			end
		end
		return nodes
	end

	const function styleIcons(targets, desired)
		const color = NAStuff.RobloxTopbarIconColor or Color3.new(1, 1, 1)
		const transparency = math.clamp(tonumber(NAStuff.RobloxTopbarIconTransparency) or 0, 0, 1)
		const scale = math.clamp(tonumber(NAStuff.RobloxTopbarIconScale) or 1, 0.6, 1.4)
		const keepGradient = NAStuff.RobloxTopbarKeepIconGradient ~= false
		for _, node in iconNodes(targets) do
			if node:IsA("TextLabel") or node:IsA("TextButton") then
				want(desired, node, "TextColor3", color)
				want(desired, node, "TextTransparency", transparency)
			else
				want(desired, node, "ImageColor3", color)
				want(desired, node, "ImageTransparency", transparency)
			end
			if not keepGradient then
				for _, gradient in node:GetDescendants() do
					if gradient:IsA("UIGradient") then
						want(desired, gradient, "Enabled", false)
					end
				end
			end
			const uiScale = getOwnedHelper(editor.scaleHelpers, node, "UIScale", "NA_TopBarAppIconScale")
			if uiScale then
				uiScale.Scale = scale
			end
		end
	end

	const function getGroupFrame(index, app)
		local frame = editor.groupFrames[index]
		if frame and frame.Parent == app then
			return frame
		end
		frame = InstanceNew("Frame")
		frame.Name = "NA_TopBarAppGroup" .. tostring(index)
		frame.Active = false
		frame.Selectable = false
		frame.BorderSizePixel = 0
		frame.BackgroundTransparency = 1
		frame.Visible = false
		frame.ZIndex = 0
		pcall(function()
			frame.Interactable = false
		end)
		frame.Parent = app
		trackOwned(frame)
		const corner = InstanceNew("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Name = "NA_TopBarAppCorner"
		corner.Parent = frame
		trackOwned(corner)
		const stroke = InstanceNew("UIStroke")
		stroke.Name = "NA_TopBarAppStroke"
		pcall(function()
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		end)
		stroke.Parent = frame
		trackOwned(stroke)
		editor.groupFrames[index] = frame
		return frame
	end

	const function configureGroup(frame, color, transparency, radius)
		frame.BackgroundColor3 = color
		frame.BackgroundTransparency = transparency
		const corner = frame:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0, radius)
		end
		const stroke = frame:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Enabled = NAStuff.RobloxTopbarStrokeEnabled == true
			stroke.Color = NAStuff.RobloxTopbarStrokeColor or Color3.new(1, 1, 1)
			stroke.Transparency = math.clamp(tonumber(NAStuff.RobloxTopbarStrokeTransparency) or 0.5, 0, 1)
			stroke.Thickness = math.clamp(tonumber(NAStuff.RobloxTopbarStrokeThickness) or 1, 0, 4)
		end
	end

	const function addGroup(app, members, padding, color, transparency, radius)
		if not app or #members == 0 then
			return
		end
		const index = #editor.groupSpecs + 1
		const frame = getGroupFrame(index, app)
		configureGroup(frame, color, transparency, radius)
		frame.Visible = false
		editor.groupSpecs[index] = {
			frame = frame;
			members = members;
			padding = padding;
		}
	end

	const function styleLayout(targets, desired, app, ordered, moreButton)
		const color = NAStuff.RobloxTopbarBackgroundColor or Color3.fromRGB(18, 18, 21)
		const transparency = math.clamp(tonumber(NAStuff.RobloxTopbarBackgroundTransparency) or 0.08, 0, 1)
		const radius = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarCornerRadius) or 22) + 0.5), 0, 32)
		const padding = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarGroupPadding) or 0) + 0.5), 0, 12)
		const layout = NAStuff.RobloxTopbarLayout or "Controls Unified"
		const strokeUsed = setmetatable({}, { __mode = "k" })
		for _, stroke in editor.strokeHelpers do
			if stroke then
				stroke.Enabled = false
			end
		end
		for _, frame in editor.groupFrames do
			if frame then
				frame.Visible = false
			end
		end
		editor.groupSpecs = {}
		if targets.background then
			want(desired, targets.background, "BackgroundTransparency", 1)
		end
		if targets.menuHit then
			want(desired, targets.menuHit, "BackgroundTransparency", 1)
		end
		for _, button in targets.buttons do
			want(desired, button, "BackgroundTransparency", 1)
		end
		if layout == "All Separate" then
			styleObject(desired, targets.menuHit, color, transparency, radius, strokeUsed)
			for _, button in ordered do
				styleObject(desired, button, color, transparency, radius, strokeUsed)
			end
		elseif layout == "Menu + Chat + Voice" then
			const joined = {}
			const separated = {}
			for _, button in ordered do
				const role = classifyButton(button)
				if role == "chat" or role == "voice" then
					joined[#joined + 1] = button
				else
					separated[#separated + 1] = button
				end
			end
			if #joined == 0 then
				for _, button in ordered do
					if button ~= moreButton then
						joined[#joined + 1] = button
					end
				end
			end
			for _, button in separated do
				styleObject(desired, button, color, transparency, radius, strokeUsed)
			end
			const members = {}
			if targets.menuHit then
				members[#members + 1] = targets.menuHit
			end
			for _, button in joined do
				members[#members + 1] = button
			end
			addGroup(app, members, padding, color, transparency, radius)
		elseif layout == "All Unified" then
			const members = {}
			if targets.menuHit then
				members[#members + 1] = targets.menuHit
			end
			for _, button in ordered do
				members[#members + 1] = button
			end
			addGroup(app, members, padding, color, transparency, radius)
		else
			styleObject(desired, targets.menuHit, color, transparency, radius, strokeUsed)
			if targets.background then
				styleObject(desired, targets.background, color, transparency, radius, strokeUsed)
			else
				addGroup(app, ordered, padding, color, transparency, radius)
			end
		end
	end

	const function visibleMembersRect(members)
		local minX, minY = math.huge, math.huge
		local maxX, maxY = -math.huge, -math.huge
		local minZ = math.huge
		for _, member in members do
			local visible = member and member.Parent and member:IsA("GuiObject") and member.Visible and member.AbsoluteSize.X > 0 and member.AbsoluteSize.Y > 0
			local ancestor = member and member.Parent
			while visible and ancestor do
				if ancestor:IsA("GuiObject") and not ancestor.Visible or ancestor:IsA("ScreenGui") and not ancestor.Enabled then
					visible = false
				end
				ancestor = ancestor.Parent
			end
			if visible then
				const position = member.AbsolutePosition
				const size = member.AbsoluteSize
				minX = math.min(minX, position.X)
				minY = math.min(minY, position.Y)
				maxX = math.max(maxX, position.X + size.X)
				maxY = math.max(maxY, position.Y + size.Y)
				minZ = math.min(minZ, member.ZIndex)
			end
		end
		if minX == math.huge then
			return nil
		end
		return minX, minY, maxX, maxY, minZ
	end

	const function updateMoreSubMenu(targets, moreButton)
		if not targets.subMenuHost or not moreButton then
			return
		end
		const padding = targets.subMenuHost:FindFirstChildOfClass("UIPadding") or getOwnedHelper(editor.paddingHelpers, targets.subMenuHost, "UIPadding", "NA_TopBarAppPadding")
		const sidePadding = (NAStuff.RobloxTopbarLayout or "Controls Unified") == "Controls Unified" and 4 or 0
		if padding then
			setDynamic(padding, "PaddingLeft", UDim.new(0, math.max(0, moreButton.Position.X.Offset - sidePadding)))
		end
	end

	updateGeometry = function()
		if not editor.enabled or editor.applying then
			return
		end
		const targets = editor.targets
		if not targets then
			return
		end
		const layout = NAStuff.RobloxTopbarLayout or "Controls Unified"
		local _, moreButton = layoutButtons(targets.buttons, NAStuff.RobloxTopbarMorePosition or "Original", layout)
		updateMoreSubMenu(targets, moreButton)
		restoreDynamic(targets.triggerPoint, "Position")
		for _, spec in editor.groupSpecs do
			const frame = spec.frame
			local minX, minY, maxX, maxY, minZ = visibleMembersRect(spec.members)
			if frame and minX then
				const padding = math.max(0, tonumber(spec.padding) or 0)
				const rootOrigin = frame.AbsolutePosition - Vector2.new(frame.Position.X.Offset, frame.Position.Y.Offset)
				frame.Visible = true
				frame.Position = UDim2.fromOffset(math.floor(minX - padding - rootOrigin.X + 0.5), math.floor(minY - padding - rootOrigin.Y + 0.5))
				frame.Size = UDim2.fromOffset(math.max(1, math.floor(maxX - minX + padding * 2 + 0.5)), math.max(1, math.floor(maxY - minY + padding * 2 + 0.5)))
				frame.ZIndex = minZ == math.huge and 0 or math.max(0, minZ - 1)
			elseif frame then
				frame.Visible = false
			end
		end
	end

	scheduleGeometry = function()
		if not editor.enabled or editor.geometryQueued then
			return
		end
		editor.geometryQueued = true
		const generation = editor.generation
		Delay(0.03, function()
			editor.geometryQueued = false
			if editor.enabled and generation == editor.generation then
				updateGeometry()
			end
		end)
	end

	const function relevantStructure(instance)
		return instance ~= nil and instance.Name:sub(1, 3) ~= "NA_" and (instance:IsA("GuiObject") or instance:IsA("ScreenGui") or instance:IsA("UIListLayout") or instance:IsA("UIPadding"))
	end

	const function bindVisibility(targets)
		disconnectList(editor.visibilityConnections)
		const bound = {}
		const function bind(object, property, callback)
			if not object then
				return
			end
			local properties = bound[object]
			if not properties then
				properties = {}
				bound[object] = properties
			end
			if properties[property] then
				return
			end
			properties[property] = true
			editor.visibilityConnections[#editor.visibilityConnections + 1] = object:GetPropertyChangedSignal(property):Connect(function()
				if editor.enabled and not editor.applying then
					callback()
				end
			end)
		end
		for instance, properties in editor.activePatches do
			for property in properties do
				bind(instance, property, function()
					const active = editor.activePatches[instance]
					const ok, value = safeGet(instance, property)
					if active and active[property] ~= nil and ok and value ~= active[property] then
						scheduleApply()
					end
				end)
			end
		end
		const objects = { targets.menuHolder, targets.triggerPoint, targets.menuHit, targets.unibar, targets.unibarMenu, targets.holder, targets.buttonContainer }
		for _, button in targets.buttons do
			objects[#objects + 1] = button
		end
		for _, object in objects do
			bind(object, "Visible", scheduleApply)
			bind(object, "AbsolutePosition", scheduleGeometry)
			bind(object, "AbsoluteSize", scheduleGeometry)
		end
		bind(editor.app, "Enabled", scheduleGeometry)
	end

	const function bindRoot(root, app)
		if editor.root == root and editor.app == app and #editor.rootConnections > 0 then
			return
		end
		disconnectList(editor.rootConnections)
		disconnectList(editor.visibilityConnections)
		clearOwned()
		restoreAll()
		editor.root = root
		editor.app = app
		editor.targets = nil
		if root then
			editor.rootConnections[#editor.rootConnections + 1] = root.AncestryChanged:Connect(function(_, parent)
				if editor.enabled and not parent then
					scheduleApply()
				end
			end)
			editor.rootConnections[#editor.rootConnections + 1] = root.DescendantAdded:Connect(function(descendant)
				if editor.enabled and not editor.applying and relevantStructure(descendant) then
					scheduleApply()
				end
			end)
			editor.rootConnections[#editor.rootConnections + 1] = root.DescendantRemoving:Connect(function(descendant)
				if editor.enabled and not editor.applying and relevantStructure(descendant) then
					scheduleApply()
				end
			end)
		end
	end

	const function bindCamera()
		disconnectCamera()
		const camera = Services.Workspace.CurrentCamera
		if camera then
			editor.cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				if editor.enabled and not editor.applying then
					scheduleGeometry()
				end
			end)
		end
	end

	const function applyEditor()
		if not editor.enabled or editor.applying then
			return false
		end
		editor.applying = true
		editor.generation += 1
		const generation = editor.generation
		local ok, applied = pcall(function()
			local root, app = findTopbarApp()
			bindRoot(root, app)
			if not app then
				return false
			end
			const targets = resolveTargets(app)
			if not targets.menuHit or not targets.buttonContainer then
				disconnectList(editor.visibilityConnections)
				clearOwned()
				restoreAll()
				editor.targets = targets
				return false
			end
			editor.targets = targets
			restoreDynamic(targets.triggerPoint, "Position")
			restoreDynamic(targets.subMenuHost, "Position")
			const desired = setmetatable({}, { __mode = "k" })
			const buttonSize = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarButtonSize) or 44) + 0.5), 32, 56)
			const gap = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarSeparateGap) or 4) + 0.5), 0, 16)
			const menuGap = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarMenuGap) or 4) + 0.5), 0, 24)
			const verticalOffset = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarVerticalOffset) or 10) + 0.5), 0, 32)
			const horizontalInset = math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarHorizontalInset) or 16) + 0.5), 0, 48)
			const layout = NAStuff.RobloxTopbarLayout or "Controls Unified"
			local ordered, moreButton = layoutButtons(targets.buttons, NAStuff.RobloxTopbarMorePosition or "Original", layout)
			applyOuterSizing(targets, desired, buttonSize, menuGap, verticalOffset, horizontalInset)
			ensureLayout(targets, desired, ordered, buttonSize, gap, layout)
			styleIcons(targets, desired)
			styleLayout(targets, desired, app, ordered, moreButton)
			applyDesired(desired)
			bindVisibility(targets)
			Defer(function()
				if editor.enabled and generation == editor.generation then
					updateGeometry()
				end
			end)
			Delay(0.08, function()
				if editor.enabled and generation == editor.generation then
					updateGeometry()
				end
			end)
			return true
		end)
		editor.applying = false
		editor.lastError = not ok and tostring(applied) or nil
		return ok and applied == true
	end

	scheduleApply = function()
		if not editor.enabled or editor.applyQueued then
			return
		end
		editor.applyQueued = true
		Delay(0.05, function()
			editor.applyQueued = false
			if editor.enabled then
				applyEditor()
			end
		end)
	end

	NAmanage.RobloxTopbar_Apply = applyEditor
	NAmanage.RobloxTopbar_ScheduleApply = scheduleApply
	NAmanage.RobloxTopbar_Refresh = function()
		if not editor.enabled then
			return false
		end
		editor.generation += 1
		disconnectList(editor.rootConnections)
		disconnectList(editor.visibilityConnections)
		clearOwned()
		restoreAll()
		editor.root = nil
		editor.app = nil
		editor.targets = nil
		return applyEditor()
	end
	NAmanage.RobloxTopbar_SetEnabled = function(enabled)
		const nextEnabled = enabled == true
		NAStuff.RobloxTopbarEditorEnabled = nextEnabled
		if editor.enabled == nextEnabled then
			if nextEnabled then
				scheduleApply()
			end
			return editor.enabled
		end
		editor.enabled = nextEnabled
		editor.generation += 1
		if editor.enabled then
			if Services.CoreGui then
				editor.connections[#editor.connections + 1] = Services.CoreGui.ChildAdded:Connect(function(child)
					if editor.enabled and child.Name == "TopBarApp" then
						scheduleApply()
					end
				end)
				editor.connections[#editor.connections + 1] = Services.CoreGui.ChildRemoved:Connect(function(child)
					if editor.enabled and child.Name == "TopBarApp" then
						scheduleApply()
					end
				end)
			end
			editor.connections[#editor.connections + 1] = Services.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				if editor.enabled then
					bindCamera()
					scheduleApply()
				end
			end)
			if Services.GuiService then
				local okConnection, connection = pcall(function()
					return Services.GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
						if editor.enabled and not editor.applying then
							scheduleGeometry()
						end
					end)
				end)
				if okConnection and connection then
					editor.connections[#editor.connections + 1] = connection
				end
			end
			bindCamera()
			scheduleApply()
		else
			editor.applyQueued = false
			editor.geometryQueued = false
			disconnectCamera()
			disconnectList(editor.visibilityConnections)
			disconnectList(editor.rootConnections)
			disconnectList(editor.connections)
			clearOwned()
			restoreAll()
			editor.root = nil
			editor.app = nil
			editor.targets = nil
		end
		return editor.enabled
	end
end
NAmanage.applyIconAppearance()
NAmanage.applyTopbarStyle()
NAmanage.applySideSwipeStyle({ rebuild = false })

NAmanage.WindowAppearance = NAmanage.WindowAppearance or {}
NAStuff.WindowAppearance = NAStuff.WindowAppearance or {}

if NAStuff.WindowAppearance.initialized ~= true then
	NAStuff.WindowAppearance.enabled = NAmanage.NASettingsGet("windowBackgroundEnabled") == true
	NAStuff.WindowAppearance.source = tostring(NAmanage.NASettingsGet("windowBackgroundSource") or "")
	NAStuff.WindowAppearance.localPath = tostring(NAmanage.NASettingsGet("windowBackgroundLocalPath") or "")
	NAStuff.WindowAppearance.scaleMode = tostring(NAmanage.NASettingsGet("windowBackgroundScaleMode") or "Crop")
	NAStuff.WindowAppearance.imageTransparency = tonumber(NAmanage.NASettingsGet("windowBackgroundTransparency")) or 0
	NAStuff.WindowAppearance.topbarTransparency = tonumber(NAmanage.NASettingsGet("windowBackgroundTopbarTransparency")) or 0.3
	NAStuff.WindowAppearance.containerTransparency = tonumber(NAmanage.NASettingsGet("windowBackgroundContainerTransparency")) or 1
	NAStuff.WindowAppearance.elementTransparency = tonumber(NAmanage.NASettingsGet("windowBackgroundElementTransparency")) or 0.75
	NAStuff.WindowAppearance.pendingInput = NAStuff.WindowAppearance.source
	NAStuff.WindowAppearance.entries = {}
	NAStuff.WindowAppearance.index = 0
	NAStuff.WindowAppearance.initialized = true
end

NAmanage.WindowAppearance.targetKeys = NAmanage.WindowAppearance.targetKeys or {
	"SettingsFrame";
	"commandsFrame";
	"chatLogsFrame";
	"NAchatFrame";
	"NAconsoleFrame";
	"CommandKeybindsFrame";
	"WaypointFrame";
	"BindersFrame";
	"ExecutorFrame";
	"NotepadFrame";
	"PluginsFrame";
	"MusicFrame";
	"PurchaseFrame";
	"ScriptHubFrame";
	"SubplaceViewerFrame";
	"ServerListFrame";
	"ActionRecorderFrame";
	"InteractionBrowserFrame";
	"GameProfilesFrame";
	"AssetBrowserFrame";
	"EmotePickerFrame";
	"AnimationPickerFrame";
}
if not table.find(NAmanage.WindowAppearance.targetKeys, "ServerListFrame") then
	NAmanage.WindowAppearance.targetKeys[#NAmanage.WindowAppearance.targetKeys + 1] = "ServerListFrame"
end
if not table.find(NAmanage.WindowAppearance.targetKeys, "NAchatFrame") then
	NAmanage.WindowAppearance.targetKeys[#NAmanage.WindowAppearance.targetKeys + 1] = "NAchatFrame"
end
if not table.find(NAmanage.WindowAppearance.targetKeys, "PurchaseFrame") then
	NAmanage.WindowAppearance.targetKeys[#NAmanage.WindowAppearance.targetKeys + 1] = "PurchaseFrame"
end

for _, key in { "EmotePickerFrame", "AnimationPickerFrame", "EmotePreviewFrame", "AnimationPreviewFrame" } do
	if not table.find(NAmanage.WindowAppearance.targetKeys, key) then table.insert(NAmanage.WindowAppearance.targetKeys, key) end
end

NAmanage.WindowAppearance.manifestPath = NAfiles.NAWINDOWBACKGROUNDPATH.."/SavedBackgrounds.json"

NAmanage.WindowAppearance.getTargets = function()
	const result = {}
	for _, key in NAmanage.WindowAppearance.targetKeys do
		const frame = NAUIMANAGER and NAUIMANAGER[key]
		if typeof(frame) == "Instance" and frame:IsA("GuiObject") then
			result[#result + 1] = frame
		end
	end
	return result
end

NAmanage.WindowAppearance.scaleType = function(mode)
	mode = tostring(mode or "Crop")
	if mode == "Fit" then
		return Enum.ScaleType.Fit
	elseif mode == "Stretch" then
		return Enum.ScaleType.Stretch
	elseif mode == "Tile" then
		return Enum.ScaleType.Tile
	end
	return Enum.ScaleType.Crop
end

NAmanage.WindowAppearance.ensureFolder = function()
	if not (FileSupport and type(writefile) == "function") then
		return false, "Saved window backgrounds require file support."
	end
	return NAmanage.safeMakeFolder(NAfiles.NAWINDOWBACKGROUNDPATH)
end

NAmanage.WindowAppearance.normalizeUrl = function(value)
	if type(NAgui.iconNormUrl) == "function" then
		const normalized = NAgui.iconNormUrl(value)
		if typeof(normalized) == "string" and normalized ~= "" then
			return normalized
		end
	end
	if typeof(value) ~= "string" then
		return nil
	end
	value = value:match("^%s*(.-)%s*$") or ""
	if value:match("^https?://") then
		return value:gsub(" ", "%%20")
	end
	return nil
end

NAmanage.WindowAppearance.fileNameFromUrl = function(url)
	local name = tostring(url or ""):match("/([^/%?]+)%??[^/]*$") or "window_background.png"
	name = name:gsub("%%[%x][%x]", "_"):gsub("[^%w%._%-]", "_")
	if #name > 96 then
		name = name:sub(#name - 95)
	end
	const extension = name:lower():match("%.([%w]+)$")
	if extension ~= "png" and extension ~= "jpg" and extension ~= "jpeg" and extension ~= "webp" and extension ~= "bmp" then
		name ..= ".png"
	end
	return name
end

NAmanage.WindowAppearance.isImageFile = function(name)
	const ext = tostring(name or ""):lower():match("%.([%w]+)$")
	return ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "webp" or ext == "bmp"
end

NAmanage.WindowAppearance.isManagedPath = function(path)
	if type(path) ~= "string" or path == "" then
		return false
	end
	const normalized = path:gsub("\\", "/")
	const root = tostring(NAfiles.NAWINDOWBACKGROUNDPATH):gsub("\\", "/")
	return normalized == root or normalized:sub(1, #root + 1) == root.."/"
end

NAmanage.WindowAppearance.entryKey = function(entry)
	if type(entry) ~= "table" then
		return ""
	end
	const localPath = tostring(entry.localPath or "")
	if localPath ~= "" then
		return "file:"..localPath:gsub("\\", "/")
	end
	return "source:"..tostring(entry.source or "")
end

NAmanage.WindowAppearance.resolveInput = function(inputValue)
	local raw = typeof(inputValue) == "string" and inputValue or tostring(inputValue or "")
	raw = raw:match("^%s*(.-)%s*$") or ""
	if raw == "" then
		return false, "Enter a Roblox asset id, image URL, or local image path."
	end

	const directDigits = raw:match("^rbxassetid://(%d+)$") or raw:match("^%s*(%d+)%s*$")
	const isRobloxUrl = raw:match("^https?://[^/]*roblox%.com/") ~= nil
	const robloxDigits = isRobloxUrl and (raw:match("[?&]id=(%d+)") or raw:match("^https?://[^/]*roblox%.com/.-/(%d+)")) or nil
	const digits = directDigits or robloxDigits
	if digits then
		return true, {
			source = "rbxassetid://"..digits;
			asset = "rbxassetid://"..digits;
			localPath = "";
			name = "Roblox "..digits;
		}
	end

	if FileSupport and type(getcustomasset) == "function" and NAmanage.safeIsFile(raw) then
		local okAsset, asset = pcall(getcustomasset, raw)
		if okAsset and typeof(asset) == "string" and asset ~= "" then
			return true, {
				source = raw;
				asset = asset;
				localPath = raw;
				name = (type(getFName) == "function" and getFName(raw)) or raw:match("([^/\\]+)$") or "Local Background";
			}
		end
		return false, "Unable to load that local image with getcustomasset."
	end

	const url = NAmanage.WindowAppearance.normalizeUrl(raw)
	if not url then
		return false, "Enter a valid Roblox asset id, HTTP(S) image URL, or local image path."
	end
	if type(getcustomasset) ~= "function" then
		return false, "URL backgrounds require getcustomasset support."
	end
	local okFolder, folderErr = NAmanage.WindowAppearance.ensureFolder()
	if not okFolder then
		return false, folderErr or "Unable to prepare the window background folder."
	end
	local okGet, data = NAmanage.HttpGet(url, { timeout = 10 })
	if not (okGet and typeof(data) == "string" and data ~= "") then
		return false, "Unable to download the window background image."
	end
	const fileName = NAmanage.WindowAppearance.fileNameFromUrl(url)
	const path = NAfiles.NAWINDOWBACKGROUNDPATH.."/"..fileName
	local okWrite, writeErr = NAmanage.safeWriteFile(path, data)
	if not okWrite then
		return false, writeErr or "Unable to save the window background image."
	end
	local okAsset, asset = pcall(getcustomasset, path)
	if not (okAsset and typeof(asset) == "string" and asset ~= "") then
		return false, "The image downloaded, but getcustomasset could not load it."
	end
	return true, {
		source = url;
		asset = asset;
		localPath = path;
		name = fileName;
	}
end

NAmanage.WindowAppearance.ensureLayer = function(frame)
	local image = frame:FindFirstChild("NAWindowBackground")
	if not (image and image:IsA("ImageLabel")) then
		if image then
			image:Destroy()
		end
		image = Instance.new("ImageLabel")
		image.Name = "NAWindowBackground"
		image.BackgroundTransparency = 1
		image.BorderSizePixel = 0
		image.Position = UDim2.fromScale(0, 0)
		image.Size = UDim2.fromScale(1, 1)
		image.Active = false
		image.Selectable = false
		const corner = Instance.new("UICorner", image)
		const edge = frame:FindFirstChildWhichIsA("UICorner")
		corner.CornerRadius = edge and edge.CornerRadius or UDim.new(0, 6)
		image.Parent = frame
	end
	image.ZIndex = 0
	image.ImageColor3 = Color3.fromRGB(255, 255, 255)
	image:SetAttribute("NAWindowBackgroundLayer", true)
	const oldShade = image:FindFirstChild("NALightnessOverlay")
	if oldShade then
		oldShade:Destroy()
	end
	local shade = image:FindFirstChild("NAWindowShade")
	if not (shade and shade:IsA("Frame")) then
		if shade then
			shade:Destroy()
		end
		shade = Instance.new("Frame")
		shade.Name = "NAWindowShade"
		shade.BackgroundTransparency = 1
		shade.BorderSizePixel = 0
		shade.Size = UDim2.fromScale(1, 1)
		shade.Active = false
		shade.Selectable = false
		const edge = image:FindFirstChildWhichIsA("UICorner")
		Instance.new("UICorner", shade).CornerRadius = edge and edge.CornerRadius or UDim.new(0, 6)
		shade.Parent = image
	end
	shade.ZIndex = 0
	shade.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shade:SetAttribute("NAWindowBackgroundLayer", true)
	return image, shade
end

NAmanage.WindowAppearance.isContentSurface = function(item)
	return item:GetAttribute("NAWindowContentSurface") == true
		or item.Name == "Pages"
		or item.Name == "SidebarSurface"
		or item.Name == "TabContainer"
end

NAmanage.WindowAppearance.captureTransparency = function(item)
	if not (item and item:IsA("GuiObject")) then
		return
	end
	if item:GetAttribute("NAOriginalBackgroundTransparency") == nil then
		item:SetAttribute("NAOriginalBackgroundTransparency", item.BackgroundTransparency)
	end
end

NAmanage.WindowAppearance.restoreTransparency = function(item)
	if not (item and item:IsA("GuiObject")) then
		return
	end
	const original = item:GetAttribute("NAOriginalBackgroundTransparency")
	if type(original) == "number" then
		item.BackgroundTransparency = original
	end
end

NAmanage.WindowAppearance.elementRegistry = NAmanage.WindowAppearance.elementRegistry or setmetatable({}, { __mode = "k" })

NAmanage.WindowAppearance.isElementSurface = function(item, frame)
	if not (item and item:IsA("GuiObject")) or item == frame then
		return false
	end
	if item:GetAttribute("NAWindowBackgroundLayer") == true then
		return false
	end
	if item.Name == "Topbar" or item.Name == "Container" or item.Name == "HeaderAccent" or item.Name == "HeaderDivider" then
		return false
	end
	return item.BackgroundTransparency < 0.999 or type(item:GetAttribute("NAOriginalElementBackgroundTransparency")) == "number"
end

NAmanage.WindowAppearance.captureElementTransparency = function(item)
	if not (item and item:IsA("GuiObject")) then
		return
	end
	if item:GetAttribute("NAOriginalElementBackgroundTransparency") == nil then
		item:SetAttribute("NAOriginalElementBackgroundTransparency", item.BackgroundTransparency)
	end
end

NAmanage.WindowAppearance.restoreElementTransparency = function(item)
	if not (item and item:IsA("GuiObject")) then
		return
	end
	const original = item:GetAttribute("NAOriginalElementBackgroundTransparency")
	if type(original) == "number" then
		item.BackgroundTransparency = original
	end
end

NAmanage.WindowAppearance.applyElementSurface = function(item, enabled)
	if not (item and item:IsA("GuiObject")) then
		return
	end
	const original = item:GetAttribute("NAOriginalElementBackgroundTransparency")
	if type(original) ~= "number" then
		return
	end
	local target = original
	if enabled then
		if NAmanage.WindowAppearance.isContentSurface(item) then
			target = 1
		else
			const amount = math.clamp(tonumber(NAStuff.WindowAppearance.elementTransparency) or 0.75, 0, 1)
			target = original + ((1 - original) * amount)
		end
	end
	if item.BackgroundTransparency ~= target then
		item.BackgroundTransparency = target
	end
end

NAmanage.WindowAppearance.ensureElementRegistry = function(frame)
	if not (frame and frame:IsA("GuiObject")) then
		return nil
	end
	local registry = NAmanage.WindowAppearance.elementRegistry[frame]
	if type(registry) == "table" and registry.kept == true then
		return registry
	end
	if type(registry) == "table" then
		registry.closed = true
		for _, key in { "connection", "removed", "cleanup" } do
			if registry[key] then registry[key]:Disconnect() end
		end
		table.clear(registry.items)
	end
	registry = {
		items = {};
		kept = true;
	}
	NAmanage.WindowAppearance.elementRegistry[frame] = registry
	for _, item in NAmanage.QueryDescendants(frame, "GuiObject") do
		if NAmanage.WindowAppearance.isElementSurface(item, frame) then
			registry.items[item] = true
			NAmanage.WindowAppearance.captureElementTransparency(item)
		end
	end
	registry.connection = frame.DescendantAdded:Connect(function(item)
		if not item:IsA("GuiObject") then
			return
		end
		Defer(function()
			if registry.closed or not (item.Parent and frame.Parent and item:IsDescendantOf(frame)) then
				return
			end
			if registry.items[item] or not NAmanage.WindowAppearance.isElementSurface(item, frame) then
				return
			end
			registry.items[item] = true
			NAmanage.WindowAppearance.captureElementTransparency(item)
			NAmanage.WindowAppearance.applyElementSurface(item, NAStuff.WindowAppearance.enabled == true and typeof(NAStuff.WindowAppearance.runtimeAsset) == "string" and NAStuff.WindowAppearance.runtimeAsset ~= "")
		end)
	end)
	registry.removed = frame.DescendantRemoving:Connect(function(item)
		registry.items[item] = nil
	end)
	registry.cleanup = frame.Destroying:Connect(function()
		registry.closed = true
		registry.connection:Disconnect()
		registry.removed:Disconnect()
		registry.cleanup:Disconnect()
		table.clear(registry.items)
		NAmanage.WindowAppearance.elementRegistry[frame] = nil
	end)
	return registry
end

NAmanage.WindowAppearance.setElementSurface = function(item, value, frame)
	if not (item and item:IsA("GuiObject")) then return end
	const base = math.clamp(tonumber(value) or 0, 0, 1)
	if item:GetAttribute("NAOriginalElementBackgroundTransparency") ~= base then
		item:SetAttribute("NAOriginalElementBackgroundTransparency", base)
	end
	if frame and frame:IsA("GuiObject") then
		const registry = NAmanage.WindowAppearance.ensureElementRegistry(frame)
		if registry then registry.items[item] = true end
	end
	const state = NAStuff.WindowAppearance or {}
	NAmanage.WindowAppearance.applyElementSurface(item, state.enabled == true and typeof(state.runtimeAsset) == "string" and state.runtimeAsset ~= "")
end

NAmanage.WindowAppearance.applyElementSurfaces = function(frame, enabled)
	const registry = NAmanage.WindowAppearance.ensureElementRegistry(frame)
	if type(registry) ~= "table" then
		return
	end
	for item in registry.items do
		if item.Parent and item:IsDescendantOf(frame) then
			NAmanage.WindowAppearance.applyElementSurface(item, enabled)
		else
			registry.items[item] = nil
		end
	end
end

NAmanage.WindowAppearance.applyFrame = function(frame)
	if not (frame and frame:IsA("GuiObject")) then
		return
	end
	const state = NAStuff.WindowAppearance
	const image, shade = NAmanage.WindowAppearance.ensureLayer(frame)
	const topbar = frame:FindFirstChild("Topbar")
	const container = frame:FindFirstChild("Container")
	NAmanage.WindowAppearance.captureTransparency(frame)
	NAmanage.WindowAppearance.captureTransparency(topbar)
	NAmanage.WindowAppearance.captureTransparency(container)

	if state.enabled and typeof(state.runtimeAsset) == "string" and state.runtimeAsset ~= "" then
		const alpha = math.clamp(tonumber(state.imageTransparency) or 0, 0, 1)
		const dim = 1 - math.clamp(tonumber(state.containerTransparency) or 1, 0, 1)
		image.BackgroundColor3 = frame.BackgroundColor3
		image.BackgroundTransparency = math.clamp(tonumber(frame:GetAttribute("NAOriginalBackgroundTransparency")) or 0, 0, 1)
		if frame.BackgroundTransparency ~= 1 then
			frame.BackgroundTransparency = 1
		end
		image.Image = state.runtimeAsset
		image.ImageColor3 = Color3.fromRGB(255, 255, 255)
		image.ImageTransparency = alpha
		image.ScaleType = NAmanage.WindowAppearance.scaleType(state.scaleMode)
		image.TileSize = UDim2.fromOffset(160, 160)
		image.Visible = true
		shade.BackgroundTransparency = 1 - (dim * (1 - alpha))
		shade.Visible = alpha < 1 and dim > 0
		if topbar and topbar:IsA("GuiObject") then
			const value = math.clamp(tonumber(state.topbarTransparency) or 0.3, 0, 1)
			if topbar.BackgroundTransparency ~= value then
				topbar.BackgroundTransparency = value
			end
		end
		if container and container:IsA("GuiObject") and container.BackgroundTransparency ~= 1 then
			container.BackgroundTransparency = 1
		end
		NAmanage.WindowAppearance.applyElementSurfaces(frame, true)
	else
		image.Visible = false
		image.Image = ""
		shade.Visible = false
		NAmanage.WindowAppearance.restoreTransparency(frame)
		NAmanage.WindowAppearance.restoreTransparency(topbar)
		NAmanage.WindowAppearance.restoreTransparency(container)
		NAmanage.WindowAppearance.applyElementSurfaces(frame, false)
	end
end

NAmanage.WindowAppearance.applyAll = function()
	for _, frame in NAmanage.WindowAppearance.getTargets() do
		NAmanage.WindowAppearance.applyFrame(frame)
	end
end

NAmanage.WindowAppearance.save = function()
	const state = NAStuff.WindowAppearance
	const settings = NAmanage.NASettingsEnsure()
	const schema = NAmanage.NASettingsGetSchema()
	const values = {
		windowBackgroundEnabled = state.enabled == true;
		windowBackgroundSource = tostring(state.source or "");
		windowBackgroundLocalPath = tostring(state.localPath or "");
		windowBackgroundScaleMode = tostring(state.scaleMode or "Crop");
		windowBackgroundTransparency = math.clamp(tonumber(state.imageTransparency) or 0, 0, 1);
		windowBackgroundTopbarTransparency = math.clamp(tonumber(state.topbarTransparency) or 0.3, 0, 1);
		windowBackgroundContainerTransparency = math.clamp(tonumber(state.containerTransparency) or 1, 0, 1);
		windowBackgroundElementTransparency = math.clamp(tonumber(state.elementTransparency) or 0.75, 0, 1);
	}
	for key, value in values do
		const def = schema[key]
		if def then
			settings[key] = NAmanage.NASettingsCoerce(def, value)
		end
	end
	NAmanage.NASettingsSave()
end

NAmanage.WindowAppearance.scheduleSave = function()
	const state = NAStuff.WindowAppearance
	state.saveSequence = (tonumber(state.saveSequence) or 0) + 1
	const sequence = state.saveSequence
	Delay(0.2, function()
		if NAStuff.WindowAppearance and NAStuff.WindowAppearance.saveSequence == sequence then
			NAmanage.WindowAppearance.save()
		end
	end)
end

NAmanage.WindowAppearance.loadLibraryFile = function()
	if not (FileSupport and NAmanage.safeIsFile(NAmanage.WindowAppearance.manifestPath)) then
		return {}
	end
	local okRead, raw = NAmanage.safeReadFile(NAmanage.WindowAppearance.manifestPath)
	if not (okRead and type(raw) == "string" and raw ~= "") then
		return {}
	end
	local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
	if not (okDecode and type(decoded) == "table") then
		return {}
	end
	return decoded
end

NAmanage.WindowAppearance.saveLibrary = function()
	if not NAmanage.WindowAppearance.ensureFolder() then
		return false
	end
	const payload = {}
	for _, entry in NAStuff.WindowAppearance.entries or {} do
		if type(entry) == "table" and tostring(entry.source or "") ~= "" then
			payload[#payload + 1] = {
				name = tostring(entry.name or "Background");
				source = tostring(entry.source or "");
				localPath = tostring(entry.localPath or "");
			}
		end
	end
	local okEncode, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, payload)
	if not okEncode then
		return false
	end
	return NAmanage.safeWriteFile(NAmanage.WindowAppearance.manifestPath, encoded)
end

NAmanage.WindowAppearance.scanLibrary = function()
	const entries = {}
	const seenSource = {}
	const seenPath = {}
	local manifestChanged = false
	for _, saved in NAmanage.WindowAppearance.loadLibraryFile() do
		if type(saved) == "table" then
			const source = tostring(saved.source or "")
			const localPath = tostring(saved.localPath or "")
			local keep = source ~= ""
			if keep and localPath ~= "" and FileSupport then
				keep = NAmanage.safeIsFile(localPath) == true
				if not keep then
					manifestChanged = true
				end
			end
			if keep then
				const sourceKey = source:lower()
				const pathKey = localPath ~= "" and localPath:gsub("\\", "/"):lower() or ""
				if not seenSource[sourceKey] and (pathKey == "" or not seenPath[pathKey]) then
					entries[#entries + 1] = {
						name = tostring(saved.name or "Background");
						source = source;
						localPath = localPath;
					}
					seenSource[sourceKey] = true
					if pathKey ~= "" then seenPath[pathKey] = true end
				end
			elseif source ~= "" then
				manifestChanged = true
			end
		end
	end

	if FileSupport and type(listfiles) == "function" and NAmanage.WindowAppearance.ensureFolder() then
		local okList, items = pcall(listfiles, NAfiles.NAWINDOWBACKGROUNDPATH)
		if okList and type(items) == "table" then
			for _, fullPath in items do
				const name = (type(getFName) == "function" and getFName(fullPath)) or tostring(fullPath):match("([^/\\]+)$")
				if name and NAmanage.WindowAppearance.isImageFile(name) and NAmanage.safeIsFile(fullPath) then
					const pathKey = tostring(fullPath):gsub("\\", "/"):lower()
					if not seenPath[pathKey] then
						entries[#entries + 1] = {
							name = name;
							source = fullPath;
							localPath = fullPath;
						}
						seenPath[pathKey] = true
						manifestChanged = true
					end
				end
			end
		end
	end

	table.sort(entries, function(a, b)
		return tostring(a.name or ""):lower() < tostring(b.name or ""):lower()
	end)
	NAStuff.WindowAppearance.entries = entries
	if manifestChanged then
		NAmanage.WindowAppearance.saveLibrary()
	end
	return entries
end

NAmanage.WindowAppearance.currentEntry = function()
	const state = NAStuff.WindowAppearance
	const source = tostring(state.source or "")
	const path = tostring(state.localPath or "")
	for i, entry in NAStuff.WindowAppearance.entries or {} do
		if entry and ((path ~= "" and tostring(entry.localPath or "") == path) or (source ~= "" and tostring(entry.source or "") == source)) then
			return entry, i
		end
	end
	return nil, 0
end

NAmanage.WindowAppearance.makeCurrentName = function()
	const state = NAStuff.WindowAppearance
	if tostring(state.localPath or "") ~= "" then
		return (type(getFName) == "function" and getFName(state.localPath)) or tostring(state.localPath):match("([^/\\]+)$") or "Local Background"
	end
	const digits = tostring(state.source or ""):match("^rbxassetid://(%d+)$")
	if digits then
		return "Roblox "..digits
	end
	if tostring(state.source or "") ~= "" then
		return NAmanage.WindowAppearance.fileNameFromUrl(state.source)
	end
	return "Background"
end

NAmanage.WindowAppearance.saveCurrentToLibrary = function()
	const state = NAStuff.WindowAppearance
	if tostring(state.source or "") == "" then
		return false, "No current window background to save."
	end
	if not NAmanage.WindowAppearance.ensureFolder() then
		return false, "Saving multiple backgrounds requires file support."
	end
	NAmanage.WindowAppearance.scanLibrary()
	local existing, existingIndex = NAmanage.WindowAppearance.currentEntry()
	if existing then
		existing.name = existing.name or NAmanage.WindowAppearance.makeCurrentName()
		existing.source = tostring(state.source or existing.source or "")
		existing.localPath = tostring(state.localPath or existing.localPath or "")
		NAStuff.WindowAppearance.index = existingIndex
		NAmanage.WindowAppearance.saveLibrary()
		return true, existing.name
	end

	local name = NAmanage.WindowAppearance.makeCurrentName()
	const base = name
	local suffix = 2
	local duplicate = true
	while duplicate do
		duplicate = false
		for _, entry in NAStuff.WindowAppearance.entries or {} do
			if entry and tostring(entry.name or ""):lower() == name:lower() then
				duplicate = true
				name = base.." ("..tostring(suffix)..")"
				suffix += 1
				break
			end
		end
	end
	NAStuff.WindowAppearance.entries[#NAStuff.WindowAppearance.entries + 1] = {
		name = name;
		source = tostring(state.source or "");
		localPath = tostring(state.localPath or "");
	}
	NAStuff.WindowAppearance.index = #NAStuff.WindowAppearance.entries
	NAmanage.WindowAppearance.saveLibrary()
	return true, name
end

NAmanage.WindowAppearance.useEntry = function(entry)
	if type(entry) ~= "table" then
		return false, "No saved window background selected."
	end
	local result
	const localPath = tostring(entry.localPath or "")
	const source = tostring(entry.source or "")
	if localPath ~= "" and FileSupport and type(getcustomasset) == "function" and NAmanage.safeIsFile(localPath) then
		local okAsset, asset = pcall(getcustomasset, localPath)
		if okAsset and typeof(asset) == "string" and asset ~= "" then
			result = { source = source ~= "" and source or localPath; asset = asset; localPath = localPath; name = entry.name }
		end
	end
	if not result and source:match("^rbxassetid://%d+$") then
		result = { source = source; asset = source; localPath = ""; name = entry.name }
	end
	if not result and source ~= "" then
		local okResolve, resolved = NAmanage.WindowAppearance.resolveInput(source)
		if okResolve then
			result = resolved
		end
	end
	if not result then
		return false, "Saved window background is unavailable."
	end
	const state = NAStuff.WindowAppearance
	state.source = result.source
	state.localPath = result.localPath or ""
	state.runtimeAsset = result.asset
	state.enabled = true
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.save()
	if NAgui.setToggleState then
		NAgui.setToggleState("Use Custom Window Background", true, { force = true, fire = false })
	end
	return true
end

NAmanage.WindowAppearance.removeEntry = function(entry)
	if type(entry) ~= "table" then
		return false
	end
	const state = NAStuff.WindowAppearance
	const removingCurrent = (tostring(state.localPath or "") ~= "" and tostring(entry.localPath or "") == tostring(state.localPath or ""))
		or (tostring(state.source or "") ~= "" and tostring(entry.source or "") == tostring(state.source or ""))
	const localPath = tostring(entry.localPath or "")
	if localPath ~= "" and NAmanage.WindowAppearance.isManagedPath(localPath) and type(delfile) == "function" and NAmanage.safeIsFile(localPath) then
		pcall(delfile, localPath)
	end
	const kept = {}
	for _, candidate in NAStuff.WindowAppearance.entries or {} do
		if candidate ~= entry then
			kept[#kept + 1] = candidate
		end
	end
	NAStuff.WindowAppearance.entries = kept
	NAmanage.WindowAppearance.saveLibrary()
	if removingCurrent then
		state.enabled = false
		state.source = ""
		state.localPath = ""
		state.runtimeAsset = nil
		state.pendingInput = ""
		NAmanage.WindowAppearance.applyAll()
		NAmanage.WindowAppearance.save()
		if NAgui.setToggleState then
			NAgui.setToggleState("Use Custom Window Background", false, { force = true, fire = false })
		end
	end
	NAmanage.WindowAppearance.scanLibrary()
	return true
end

NAmanage.WindowAppearance.removeAll = function()
	if FileSupport and type(listfiles) == "function" and type(delfile) == "function" and NAmanage.WindowAppearance.ensureFolder() then
		local okList, items = pcall(listfiles, NAfiles.NAWINDOWBACKGROUNDPATH)
		if okList and type(items) == "table" then
			for _, fullPath in items do
				const name = (type(getFName) == "function" and getFName(fullPath)) or tostring(fullPath):match("([^/\\]+)$")
				if name and NAmanage.WindowAppearance.isImageFile(name) and NAmanage.safeIsFile(fullPath) then
					pcall(delfile, fullPath)
				end
			end
		end
		if NAmanage.safeIsFile(NAmanage.WindowAppearance.manifestPath) then
			pcall(delfile, NAmanage.WindowAppearance.manifestPath)
		end
	end
	NAStuff.WindowAppearance.entries = {}
	NAStuff.WindowAppearance.index = 0
	NAStuff.WindowAppearance.enabled = false
	NAStuff.WindowAppearance.source = ""
	NAStuff.WindowAppearance.localPath = ""
	NAStuff.WindowAppearance.runtimeAsset = nil
	NAStuff.WindowAppearance.pendingInput = ""
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.save()
	if NAgui.setToggleState then
		NAgui.setToggleState("Use Custom Window Background", false, { force = true, fire = false })
	end
end

NAmanage.WindowAppearance.refreshInfo = function()
	const info = NAStuff.WindowAppearance.info
	if not info then
		return
	end
	const state = NAStuff.WindowAppearance
	const count = #(state.entries or {})
	local prefix
	if state.enabled and typeof(state.runtimeAsset) == "string" and state.runtimeAsset ~= "" then
		prefix = "Enabled • "..tostring(state.scaleMode or "Crop")
	elseif tostring(state.source or "") ~= "" then
		prefix = state.enabled and "Saved but unavailable" or "Disabled"
	else
		prefix = "No background selected"
	end
	info.Text = prefix.." • "..tostring(count).." saved"
end

NAmanage.WindowAppearance.refreshDropdown = function()
	const entries = NAStuff.WindowAppearance.entries or {}
	local options = {}
	local selected = "None"
	const current, currentIndex = NAmanage.WindowAppearance.currentEntry()
	for _, entry in entries do
		if entry and tostring(entry.name or "") ~= "" then
			options[#options + 1] = tostring(entry.name)
		end
	end
	if #options == 0 then
		options = { "None" }
		NAStuff.WindowAppearance.index = 0
	elseif current then
		selected = tostring(current.name or options[1])
		NAStuff.WindowAppearance.index = currentIndex
	else
		local idx = math.floor(tonumber(NAStuff.WindowAppearance.index) or 1)
		if idx < 1 or idx > #options then
			idx = 1
		end
		selected = options[idx]
		NAStuff.WindowAppearance.index = idx
	end
	if NAgui.setDropdownOptions then
		NAgui.setDropdownOptions("Select Saved Window Background", options)
	end
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue("Select Saved Window Background", selected, { fire = false })
	end
	NAmanage.WindowAppearance.refreshInfo()
end

NAmanage.WindowAppearance.loadStoredAsset = function()
	const state = NAStuff.WindowAppearance
	if typeof(state.localPath) == "string" and state.localPath ~= "" and FileSupport and type(getcustomasset) == "function" and NAmanage.safeIsFile(state.localPath) then
		local okAsset, asset = pcall(getcustomasset, state.localPath)
		if okAsset and typeof(asset) == "string" and asset ~= "" then
			state.runtimeAsset = asset
			return true
		end
	end
	if typeof(state.source) == "string" then
		const digits = state.source:match("^rbxassetid://(%d+)$")
		if digits then
			state.runtimeAsset = "rbxassetid://"..digits
			return true
		end
	end
	state.runtimeAsset = nil
	return false
end

NAmanage.WindowAppearance.setEnabled = function(value, opts)
	opts = opts or {}
	const state = NAStuff.WindowAppearance
	value = value == true
	if value and not (typeof(state.runtimeAsset) == "string" and state.runtimeAsset ~= "") then
		if not NAmanage.WindowAppearance.loadStoredAsset() then
			if not opts.skipToggle and NAgui.setToggleState then
				NAgui.setToggleState("Use Custom Window Background", false, { force = true, fire = false })
			end
			return false, "Apply or select a window background before enabling it."
		end
	end
	state.enabled = value
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.save()
	NAmanage.WindowAppearance.refreshInfo()
	if not opts.skipToggle and NAgui.setToggleState then
		NAgui.setToggleState("Use Custom Window Background", value, { force = true, fire = false })
	end
	return true
end

NAmanage.WindowAppearance.applyInput = function(inputValue)
	local ok, result = NAmanage.WindowAppearance.resolveInput(inputValue)
	if not ok then
		return false, result
	end
	const state = NAStuff.WindowAppearance
	state.source = result.source
	state.localPath = result.localPath or ""
	state.runtimeAsset = result.asset
	state.pendingInput = ""
	state.enabled = true
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.save()
	if NAgui.setToggleState then
		NAgui.setToggleState("Use Custom Window Background", true, { force = true, fire = false })
	end
	NAmanage.WindowAppearance.saveCurrentToLibrary()
	NAmanage.WindowAppearance.scanLibrary()
	NAmanage.WindowAppearance.refreshDropdown()
	return true, result.source
end

NAmanage.WindowAppearance.clear = function()
	const state = NAStuff.WindowAppearance
	state.enabled = false
	state.source = ""
	state.localPath = ""
	state.runtimeAsset = nil
	state.pendingInput = ""
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.save()
	NAmanage.WindowAppearance.refreshInfo()
	if NAgui.setToggleState then
		NAgui.setToggleState("Use Custom Window Background", false, { force = true, fire = false })
	end
	if NAgui.setInputValue then
		NAgui.setInputValue("Window Background Asset / URL", "", { force = true, fire = false })
	end
	NAmanage.WindowAppearance.refreshDropdown()
end

NAmanage.WindowAppearance.loadStoredAsset()
NAmanage.WindowAppearance.scanLibrary()
NAmanage.WindowAppearance.applyAll()

NAgui.addSection("Layout & Scale")

NAgui.addInput("UI Scale", "0.5 - 2.5", Format("%.2f", NAmanage.ClampUIScale(NAUIScale, 1)), function(text)
	const parsed = tonumber(text)
	if not parsed then
		DoNotif("UI Scale must be a number between 0.5 and 2.5", 2)
		if NAmanage.SyncUIScaleUI then
			NAmanage.SyncUIScaleUI({ force = true })
		end
		return
	end

	const clamped = NAmanage.ApplyUIScale(parsed, { save = true, syncUI = false })
	if clamped ~= parsed then
		DoNotif("UI Scale clamped to "..Format("%.2f", clamped), 2)
	else
		DoNotif("UI Scale set to "..Format("%.2f", clamped), 2)
	end

	if NAmanage.SyncUIScaleUI then
		NAmanage.SyncUIScaleUI({ value = clamped, force = true })
	end
end)
NAgui.addToggle("Legacy Horizontal Settings Tabs", NAStuff.LegacyHorizontalSettingsTabs == true, function(v)
	const enabled = NAmanage.SetHorizontalSettingsTabs and NAmanage.SetHorizontalSettingsTabs(v, { save = true }) or (v == true)
	DoNotif("Settings tabs changed to "..(enabled and "horizontal" or "vertical sidebar"), 2)
end)
NAmanage.RegisterToggleAutoSync("Legacy Horizontal Settings Tabs", function()
	return NAStuff.LegacyHorizontalSettingsTabs == true
end)

NAgui.addToggle("Low-End UI Mode", NAStuff.LowEndMode == true, function(v)
	NAStuff.LowEndMode = v == true
	pcall(NAmanage.NASettingsSet, "lowEndUiMode", NAStuff.LowEndMode)
	if NAmanage.InstallUIVisibilityOptimizer then pcall(NAmanage.InstallUIVisibilityOptimizer) end
	DoNotif("Low-End UI Mode "..(NAStuff.LowEndMode and "enabled" or "disabled"), 2)
end)
NAmanage.RegisterToggleAutoSync("Low-End UI Mode", function() return NAStuff.LowEndMode == true end)

NAgui.addSection("NA Icon")

NAgui.addToggle("Hide NA Icon", NAStuff.IconInvisible, function(v)
	NAmanage.IconSetInvisible(v, { skipToggle = true, force = true })
	DoNotif("Icon Visibility is "..(v and "Off" or "On"), 2)
end)
NAmanage.RegisterToggleAutoSync("Hide NA Icon", function()
	return NAStuff.IconInvisible == true
end)

NAgui.addToggle("Lock NA Icon", NAStuff.IconLocked, function(v)
	NAgui.setIconLocked(v, { force = true, skipToggle = true })
	DoNotif("Icon Position is "..(v and "Locked" or "Unlocked"), 2)
end)
NAmanage.RegisterToggleAutoSync("Lock NA Icon", function()
	return NAStuff.IconLocked == true
end)

NAgui.addToggle("Keep Icon Position", NAiconSaveEnabled, function(v)
	local pos = NAgui.getClampedIconPosition() or TextButton.Position
	if v then
		TextButton.Position = pos
	else
		pos = NAgui.clampIconPositionUDim(UDim2.new(0.5, 0, 0.1, 0))
	end
	pcall(NAmanage.NASettingsSet, "iconPosition", {
		X = pos.X.Scale;
		Y = pos.Y.Scale;
	})
	pcall(NAmanage.NASettingsSet, "iconKeepPosition", v == true)
	NAiconSaveEnabled = v == true
	DoNotif("Icon position "..(v and "will be saved" or "won't be saved").." on exit", 2)
end)
NAmanage.RegisterToggleAutoSync("Keep Icon Position", function()
	return NAiconSaveEnabled == true
end)

NAgui.addSlider("NA Icon Size", 0.5, 3, NAScale, 0.01, "", function(val)
	NAScale = val
	TextButton.Size = UDim2.new(0, 32 * val, 0, 32 * val)
	NAmanage.NASettingsSet("buttonSize", val)
end)

NAgui.addDropdown("NA Icon Shape", NAgui.getIconShapeOptions(), NAgui.sanitizeIconShape(NAStuff.IconShape), function(selection)
	local picked = selection
	if type(picked) == "table" then
		picked = picked[1]
	end
	const shape = NAmanage.applyIconShape(picked)
	NAmanage.NASettingsSet("iconShape", shape)
end)

const mainColorDefault = (NAStuff and NAStuff.AprilFoolsData and NAStuff.AprilFoolsData.originalColor) or NAUISTROKER

const MAIN_COLOR_TAB_REFRESH_INTERVAL = 1 / 30
const MAIN_COLOR_SAVE_DEBOUNCE = 0.2

NAmanage._mainColorState = NAmanage._mainColorState or {
	pendingTabColor = nil,
	tabFlushQueued = false,
	lastTabFlush = 0,
	pendingSaveColor = nil,
	saveSeq = 0,
	nextStrokePrune = 0,
}

NAgui.applyMainColorToRegisteredStrokes=function(color)
	const state = NAmanage._mainColorState
	const list = NACOLOREDELEMENTS
	if type(list) ~= "table" then
		return
	end

	const now = tick()
	const doPrune = now >= (state.nextStrokePrune or 0)

	if doPrune then
		local writeIdx = 0
		for i = 1, #list do
			const stroke = list[i]
			if typeof(stroke) == "Instance" and stroke:IsA("UIStroke") and stroke.Parent then
				writeIdx += 1
				list[writeIdx] = stroke
				if stroke.Color ~= color then stroke.Color = color end
			end
		end
		for i = writeIdx + 1, #list do
			list[i] = nil
		end
		state.nextStrokePrune = now + 1.5
	else
		for i = 1, #list do
			const stroke = list[i]
			if typeof(stroke) == "Instance" and stroke:IsA("UIStroke") then
				if stroke.Color ~= color then stroke.Color = color end
			end
		end
	end
end

NAgui.applyMainColorToAccentSurfaces=function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	if type(NAStuff.WindowAccentSurfaces) ~= "table" then
		NAStuff.WindowAccentSurfaces = {}
		if NAStuff.NASCREENGUI then
			for _, item in NAStuff.NASCREENGUI:GetDescendants() do
				if item:IsA("GuiObject") and item:GetAttribute("NAAccentSurface") == true then
					NAStuff.WindowAccentSurfaces[#NAStuff.WindowAccentSurfaces + 1] = item
				end
			end
		end
	end
	local writeIndex = 0
	for i = 1, #NAStuff.WindowAccentSurfaces do
		const item = NAStuff.WindowAccentSurfaces[i]
		if typeof(item) == "Instance" and item:IsA("GuiObject") and item.Parent then
			writeIndex += 1
			NAStuff.WindowAccentSurfaces[writeIndex] = item
			if item.BackgroundColor3 ~= color then item.BackgroundColor3 = color end
		end
	end
	for i = writeIndex + 1, #NAStuff.WindowAccentSurfaces do
		NAStuff.WindowAccentSurfaces[i] = nil
	end
end

NAgui.flushMainColorTabRefresh=function()
	const state = NAmanage._mainColorState
	state.tabFlushQueued = false

	const color = state.pendingTabColor
	if typeof(color) ~= "Color3" then
		return
	end
	state.lastTabFlush = tick()

	if not (TabManager and TabManager.tabs) then
		return
	end

	const computeColor = NAmanage.getTabStrokeColor
	const canCompute = type(computeColor) == "function"
	for name, info in TabManager.tabs do
		const btn = info and info.button
		if btn then
			local stroke = info._tabStrokeCache
			if not (typeof(stroke) == "Instance" and stroke.Parent) then
				stroke = btn:FindFirstChildWhichIsA("UIStroke", true)
				info._tabStrokeCache = stroke
			end
			if stroke then
				if canCompute then
					stroke.Color = computeColor(TabManager.current == name)
				else
					stroke.Color = color
				end
			end
			if originalIO.applyTabDisplayText then
				originalIO.applyTabDisplayText(info, {
					isActive = info._isActive,
					defaultColor = color,
				})
			end
		end
	end
end

NAgui.scheduleMainColorTabRefresh=function(color, forceNow)
	const state = NAmanage._mainColorState
	state.pendingTabColor = color

	if forceNow then
		NAgui.flushMainColorTabRefresh()
		return
	end

	const now = tick()
	const elapsed = now - (state.lastTabFlush or 0)
	if elapsed >= MAIN_COLOR_TAB_REFRESH_INTERVAL and not state.tabFlushQueued then
		NAgui.flushMainColorTabRefresh()
		return
	end

	if state.tabFlushQueued then
		return
	end
	state.tabFlushQueued = true
	const waitFor = math.max(0, MAIN_COLOR_TAB_REFRESH_INTERVAL - elapsed)
	Delay(waitFor, NAgui.flushMainColorTabRefresh)
end

NAgui.scheduleMainColorSave=function(color)
	const state = NAmanage._mainColorState
	state.pendingSaveColor = color
	state.saveSeq = (state.saveSeq or 0) + 1
	const seq = state.saveSeq
	Delay(MAIN_COLOR_SAVE_DEBOUNCE, function()
		const latest = NAmanage._mainColorState
		if not latest or latest.saveSeq ~= seq then
			return
		end
		const pending = latest.pendingSaveColor
		if typeof(pending) == "Color3" then
			SaveUIStroke(pending)
		end
	end)
end

NAgui.addColorPicker("Main Color", mainColorDefault, function(color, meta)
	if typeof(color) ~= "Color3" then
		return
	end

	NAUISTROKER = color
	NAgui.applyMainColorToRegisteredStrokes(color)
	NAgui.applyMainColorToAccentSurfaces(color)
	NAgui.scheduleMainColorTabRefresh(color, meta and meta.context == "init")
	NAmanage.SideSwipe_UpdateHandleColors(color)

	if not (meta and meta.context == "init") then
		NAgui.scheduleMainColorSave(color)
	end
end, {
	fireOnInit = true,
})

NAgui.addSection("Window Appearance")

NAStuff.WindowAppearance.info = NAgui.addInfo("Custom Window Background", "No custom window background selected")
NAmanage.WindowAppearance.refreshInfo()

NAgui.addToggle("Use Custom Window Background", NAStuff.WindowAppearance.enabled == true and typeof(NAStuff.WindowAppearance.runtimeAsset) == "string", function(value)
	local ok, err = NAmanage.WindowAppearance.setEnabled(value, { skipToggle = true })
	if not ok then
		if err then
			DoNotif(err, 3)
		end
		if NAgui.setToggleState then
			NAgui.setToggleState("Use Custom Window Background", NAStuff.WindowAppearance.enabled == true, { force = true, fire = false })
		end
	end
end)

NAmanage.RegisterToggleAutoSync("Use Custom Window Background", function()
	return NAStuff.WindowAppearance.enabled == true and typeof(NAStuff.WindowAppearance.runtimeAsset) == "string" and NAStuff.WindowAppearance.runtimeAsset ~= ""
end)

NAgui.addInput("Window Background Asset / URL", "Asset id, image URL, or local path", NAStuff.WindowAppearance.pendingInput or "", function(text)
	NAStuff.WindowAppearance.pendingInput = text or ""
end)

NAgui.addButton("Apply Window Background", function()
	local ok, result = NAmanage.WindowAppearance.applyInput(NAStuff.WindowAppearance.pendingInput)
	if not ok then
		DoNotif(result or "Unable to apply window background.", 3)
		return
	end
	NAStuff.WindowAppearance.pendingInput = ""
	if NAgui.setInputValue then
		NAgui.setInputValue("Window Background Asset / URL", "", { force = true, fire = false })
	end
	DoNotif("Custom window background applied and saved.", 2)
end)

NAgui.addDropdown("Select Saved Window Background", { "None" }, "None", function(selection)
	local selected = type(selection) == "table" and selection[1] or selection
	selected = tostring(selected or "")
	if selected == "" or Lower(selected) == "none" then
		return
	end
	local target, targetIndex
	for i, entry in NAStuff.WindowAppearance.entries or {} do
		if entry and tostring(entry.name or "") == selected then
			target = entry
			targetIndex = i
			break
		end
	end
	if not target then
		DoNotif("Selected saved background is missing.", 3)
		return
	end
	local okUse, errUse = NAmanage.WindowAppearance.useEntry(target)
	if not okUse then
		DoNotif(errUse or "Unable to apply saved background.", 3)
		return
	end
	NAStuff.WindowAppearance.index = targetIndex or 0
	NAmanage.WindowAppearance.refreshDropdown()
	DoNotif('Applied saved background "'..selected..'".', 2)
end)
NAmanage.WindowAppearance.refreshDropdown()

NAgui.addButton("Save Current Window Background", function()
	local okSave, result = NAmanage.WindowAppearance.saveCurrentToLibrary()
	if not okSave then
		DoNotif(result or "Unable to save current background.", 3)
		return
	end
	NAmanage.WindowAppearance.scanLibrary()
	NAmanage.WindowAppearance.refreshDropdown()
	DoNotif('Saved window background "'..tostring(result)..'".', 2)
end)

NAgui.addDropdown("Window Background Scale", { "Crop", "Fit", "Stretch", "Tile" }, NAStuff.WindowAppearance.scaleMode or "Crop", function(selection)
	local picked = type(selection) == "table" and selection[1] or selection
	picked = tostring(picked or "Crop")
	if picked ~= "Fit" and picked ~= "Stretch" and picked ~= "Tile" then
		picked = "Crop"
	end
	NAStuff.WindowAppearance.scaleMode = picked
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.scheduleSave()
	NAmanage.WindowAppearance.refreshInfo()
end)

NAgui.addSlider("Window Background Opacity", 0, 100, (1 - (NAStuff.WindowAppearance.imageTransparency or 0)) * 100, 1, "%", function(value)
	NAStuff.WindowAppearance.imageTransparency = 1 - (math.clamp(tonumber(value) or 100, 0, 100) / 100)
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.scheduleSave()
end)

NAgui.addSlider("Window Topbar Transparency", 0, 1, NAStuff.WindowAppearance.topbarTransparency or 0.3, 0.05, "", function(value)
	NAStuff.WindowAppearance.topbarTransparency = math.clamp(tonumber(value) or 0.3, 0, 1)
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.scheduleSave()
end)

NAgui.addSlider("Window Background Dimming", 0, 100, (1 - (NAStuff.WindowAppearance.containerTransparency or 1)) * 100, 1, "%", function(value)
	NAStuff.WindowAppearance.containerTransparency = 1 - (math.clamp(tonumber(value) or 0, 0, 100) / 100)
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.scheduleSave()
end)

NAgui.addSlider("Window UI Element Transparency", 0, 1, NAStuff.WindowAppearance.elementTransparency or 0.75, 0.05, "", function(value)
	NAStuff.WindowAppearance.elementTransparency = math.clamp(tonumber(value) or 0.75, 0, 1)
	NAmanage.WindowAppearance.applyAll()
	NAmanage.WindowAppearance.scheduleSave()
end)

NAgui.addButton("Reload Window Backgrounds", function()
	NAmanage.WindowAppearance.scanLibrary()
	NAmanage.WindowAppearance.refreshDropdown()
	DoNotif("Saved window backgrounds reloaded.", 2)
end)

NAgui.addButton("Delete Selected Window Background", function()
	local entry = NAmanage.WindowAppearance.currentEntry()
	if not entry then
		const idx = tonumber(NAStuff.WindowAppearance.index)
		entry = idx and (NAStuff.WindowAppearance.entries or {})[idx] or nil
	end
	if not entry then
		DoNotif("No saved window background selected.", 3)
		return
	end
	const label = tostring(entry.name or "Background")
	if not NAmanage.WindowAppearance.removeEntry(entry) then
		DoNotif("Unable to delete the selected window background.", 3)
		return
	end
	NAmanage.WindowAppearance.refreshDropdown()
	DoNotif('Deleted saved background "'..label..'".', 2)
end)

NAgui.addButton("Remove Window Background...", function()
	const entries = NAStuff.WindowAppearance.entries or {}
	if #entries == 0 then
		DoNotif("No saved window backgrounds.", 3)
		return
	end
	if type(Popup) ~= "function" then
		DoNotif("Popup UI is unavailable in this session.", 3)
		return
	end
	const buttons = {}
	for _, entry in entries do
		const label = tostring(entry.name or "Background")
		Insert(buttons, {
			Text = label,
			Callback = function()
				NAmanage.WindowAppearance.removeEntry(entry)
				NAmanage.WindowAppearance.refreshDropdown()
				DoNotif('Removed saved background "'..label..'".', 2)
			end,
		})
	end
	Insert(buttons, { Text = "Cancel", Callback = function() end })
	Popup({
		Title = "Remove Window Background",
		Description = "Select a saved background to delete.",
		Duration = 0,
		Buttons = buttons,
	})
end)

NAgui.addButton("Remove All Window Backgrounds", function()
	if #(NAStuff.WindowAppearance.entries or {}) == 0 then
		DoNotif("No saved window backgrounds.", 3)
		return
	end
	NAmanage.WindowAppearance.removeAll()
	NAmanage.WindowAppearance.refreshDropdown()
	DoNotif("Removed all saved window backgrounds.", 2)
end)

NAgui.addButton("Clear Window Background", function()
	NAmanage.WindowAppearance.clear()
	DoNotif("Custom window background cleared.", 2)
end)

NAgui.addSection("NA Icon Transparency")

NAgui.addSlider("Icon Background Transparency", 0, 1, NAgui.clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.background or 0, 0), 0.05, "", function(val)
	const v = NAgui.clamp01(val, 0)
	NAStuff.iconAppearance.background = v
	NAmanage.applyIconAppearance()
	NAmanage.NASettingsSet("iconBgTransparency", v)
end)

if TextButton and TextButton:IsA("ImageButton") then
	NAgui.addSlider("Icon Image Transparency", 0, 1, NAgui.clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.image or 0, 0), 0.05, "", function(val)
		const v = NAgui.clamp01(val, 0)
		NAStuff.iconAppearance.image = v
		NAmanage.applyIconAppearance()
		NAmanage.NASettingsSet("iconImageTransparency", v)
	end)
end

NAgui.addSlider("Icon Text Transparency", 0, 1, NAgui.clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.text or 0, 0), 0.05, "", function(val)
	const v = NAgui.clamp01(val, 0)
	NAStuff.iconAppearance.text = v
	NAmanage.applyIconAppearance()
	NAmanage.NASettingsSet("iconTextTransparency", v)
end)

NAgui.addSlider("Icon Stroke Transparency", 0, 1, NAgui.clamp01(NAStuff.iconAppearance and NAStuff.iconAppearance.stroke or 0.7, 0.7), 0.05, "", function(val)
	const v = NAgui.clamp01(val, 0.7)
	NAStuff.iconAppearance.stroke = v
	NAmanage.applyIconAppearance()
	NAmanage.NASettingsSet("iconStrokeTransparency", v)
end)

NAgui.addButton("Reset Icon Transparency", function()
	NAStuff.iconAppearance.background = NAStuff.IconDefaultTrans.background
	NAStuff.iconAppearance.image = NAStuff.IconDefaultTrans.image
	NAStuff.iconAppearance.text = NAStuff.IconDefaultTrans.text
	NAStuff.iconAppearance.stroke = NAStuff.IconDefaultTrans.stroke
	NAmanage.applyIconAppearance()
	if NAgui.setSliderValue then
		NAgui.setSliderValue("Icon Background Transparency", NAStuff.IconDefaultTrans.background or 0, { force = true, fire = false })
		NAgui.setSliderValue("Icon Text Transparency", NAStuff.IconDefaultTrans.text or 0, { force = true, fire = false })
		NAgui.setSliderValue("Icon Stroke Transparency", NAStuff.IconDefaultTrans.stroke or 0.7, { force = true, fire = false })
		if TextButton and TextButton:IsA("ImageButton") then
			NAgui.setSliderValue("Icon Image Transparency", NAStuff.IconDefaultTrans.image or 0, { force = true, fire = false })
		end
	end
	NAmanage.NASettingsSet("iconBgTransparency", NAStuff.IconDefaultTrans.background or 0)
	NAmanage.NASettingsSet("iconImageTransparency", NAStuff.IconDefaultTrans.image or 0)
	NAmanage.NASettingsSet("iconTextTransparency", NAStuff.IconDefaultTrans.text or 0)
	NAmanage.NASettingsSet("iconStrokeTransparency", NAStuff.IconDefaultTrans.stroke or 0.7)
end)

NAgui.addSection("Crosshair")

NAgui.addToggle("Show Crosshair", NAStuff.CrosshairEnabled == true, function(v)
	NAStuff.CrosshairEnabled = v == true
	NAmanage.NASettingsSet("crosshairEnabled", NAStuff.CrosshairEnabled)
	NAmanage.applyCrosshair()
end)

NAgui.addSlider("Crosshair Size", 2, 100, math.clamp(tonumber(NAStuff.CrosshairSize) or 8, 2, 100), 1, " px", function(val)
	const n = math.clamp(tonumber(val) or NAStuff.CrosshairSize or 8, 2, 100)
	NAStuff.CrosshairSize = n
	NAmanage.NASettingsSet("crosshairSize", n)
	NAmanage.applyCrosshair()
end)

NAgui.addSlider("Crosshair Thickness", 1, 20, math.clamp(tonumber(NAStuff.CrosshairThickness) or 2, 1, 20), 1, " px", function(val)
	const n = math.clamp(tonumber(val) or NAStuff.CrosshairThickness or 2, 1, 20)
	NAStuff.CrosshairThickness = n
	NAmanage.NASettingsSet("crosshairThickness", n)
	NAmanage.applyCrosshair()
end)

NAgui.addSlider("Crosshair Gap", 0, 30, math.clamp(tonumber(NAStuff.CrosshairGap) or 2, 0, 30), 1, " px", function(val)
	const n = math.clamp(math.floor((tonumber(val) or NAStuff.CrosshairGap or 2) + 0.5), 0, 30)
	NAStuff.CrosshairGap = n
	NAmanage.NASettingsSet("crosshairGap", n)
	NAmanage.applyCrosshair()
end)

NAgui.addToggle("Crosshair Center Dot", NAStuff.CrosshairShowCenter ~= false, function(v)
	NAStuff.CrosshairShowCenter = v ~= false
	NAmanage.NASettingsSet("crosshairShowCenter", NAStuff.CrosshairShowCenter)
	NAmanage.applyCrosshair()
end)

NAgui.addColorPicker("Crosshair Color", NAStuff.CrosshairColor or Color3.new(1,1,1), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.CrosshairColor = color
	NAmanage.NASettingsSet("crosshairColor", { R = color.R, G = color.G, B = color.B })
	NAmanage.applyCrosshair()
end, {
	fireOnInit = false,
})

NAgui.addSection("Window Resizing")

NAgui.addToggle("Resize Handle Icons", NAStuff.ResizeHandleIconsEnabled == true, function(v)
	NAStuff.ResizeHandleIconsEnabled = v == true
	NAmanage.NASettingsSet("resizeHandleIcons", NAStuff.ResizeHandleIconsEnabled)
	if NAmanage.RefreshResizeHandles then
		NAmanage.RefreshResizeHandles()
	end
end)
NAmanage.RegisterToggleAutoSync("Resize Handle Icons", function()
	return NAStuff.ResizeHandleIconsEnabled == true
end)

NAgui.addSection("Minimized Windows")

do
	const places = { "Top Left", "Top Center", "Top Right", "Middle Left", "Middle Center", "Middle Right", "Bottom Left", "Bottom Center", "Bottom Right" }
	const sliders = {
		{"minWinSize", "Minimized Button Size", 28, 80, 1, " px", 42};
		{"minWinIconSize", "Minimized Icon Size", 12, 48, 1, " px", 24};
		{"minWinCorner", "Minimized Corner Radius", 0, 40, 1, " px", 6};
		{"minWinGap", "Minimized Button Spacing", 0, 24, 1, " px", 6};
		{"minWinInset", "Minimized Edge Offset", 0, 48, 1, " px", 12};
		{"minWinBg", "Minimized Background Transparency", 0, 1, 0.01, "", 0.18};
		{"minWinIconAlpha", "Minimized Icon Transparency", 0, 1, 0.01, "", 0};
		{"minWinStroke", "Minimized Stroke Transparency", 0, 1, 0.01, "", 0.15};
		{"minWinThickness", "Minimized Stroke Thickness", 0, 4, 0.1, " px", 1};
	}
	NAgui.addDropdown("Minimized Window Placement", places, NAmanage.NASettingsGet("minWinPlace"), function(value)
		const picked = type(value) == "table" and value[1] or value
		if not table.find(places, picked) then return end
		if NAmanage.NASettingsGet("minWinPlace") ~= picked then
			NAmanage.NASettingsSet("minWinPlace", picked)
			NAgui.applyMenuBubbles(true)
		end
	end, {fireOnInit = false})
	for _, item in sliders do
		const key, label = item[1], item[2]
		NAgui.addSlider(label, item[3], item[4], NAmanage.NASettingsGet(key), item[5], item[6], function(value)
			if NAmanage.NASettingsGet(key) == value then return end
			NAmanage.NASettingsSet(key, value)
			NAgui.applyMenuBubbles(false)
		end, {fireOnInit = false})
	end
	NAgui.addButton("Reset Minimized Window Positions", function()
		NAgui.applyMenuBubbles(true)
	end)
	NAgui.addButton("Reset Minimized Window Appearance", function()
		const cfg = NAmanage.NASettingsEnsure()
		cfg.minWinPlace = "Top Center"
		NAgui.setDropdownValue("Minimized Window Placement", cfg.minWinPlace, {fire = false})
		for _, item in sliders do
			cfg[item[1]] = item[7]
			NAgui.setSliderValue(item[2], item[7], {force = true, fire = false})
		end
		NAmanage.NASettingsSave()
		NAgui.applyMenuBubbles(true)
	end)
end

NAgui.addSection("NA Topbar")

NAgui.addDropdown("Topbar Toggle Shape", NAmanage.Topbar_GetButtonShapeOptions(), NAmanage.Topbar_SanitizeButtonShape(NAStuff.TopbarButtonShape), function(selection)
	local picked = selection
	if type(picked) == "table" then
		picked = picked[1]
	end
	NAmanage.Topbar_ApplyButtonShape(picked, { save = true })
end)

NAgui.addToggle("Dropdown Under Toggle", TopBarApp.mode == "bottom", function(state)
	NAmanage.Topbar_SetMode(state and "bottom" or "side")
end)

NAgui.addInfo("Topbar Scrolling", "The dropdown shows 5 columns and 2 rows by default. Swipe or scroll for more buttons, or tap the Scroll hint.")

NAgui.addSlider("Topbar Dropdown Columns", 1, 8, NAStuff.TopbarColumns or 5, 1, " columns", function(v)
	NAStuff.TopbarColumns = math.clamp(math.floor((tonumber(v) or 5) + 0.5), 1, 8)
	NAmanage.NASettingsSet("topbarColumns", NAStuff.TopbarColumns)
	NAmanage.Topbar_PositionPanel()
end)

NAgui.addSlider("Topbar Visible Rows", 1, 5, NAStuff.TopbarVisibleRows or 2, 1, " rows", function(v)
	NAStuff.TopbarVisibleRows = math.clamp(math.floor((tonumber(v) or 2) + 0.5), 1, 5)
	NAmanage.NASettingsSet("topbarVisibleRows", NAStuff.TopbarVisibleRows)
	NAmanage.Topbar_PositionPanel()
end)

NAgui.addSlider("Topbar Horizontal Visible Buttons", 1, 10, NAStuff.TopbarVisibleButtons or 4, 1, " buttons", function(v)
	NAStuff.TopbarVisibleButtons = math.clamp(math.floor((tonumber(v) or 4) + 0.5), 1, 10)
	NAmanage.NASettingsSet("topbarVisibleButtons", NAStuff.TopbarVisibleButtons)
	NAmanage.Topbar_PositionPanel()
end)

NAgui.addToggle("Topbar Scroll Hint", NAStuff.TopbarScrollHint ~= false, function(v)
	NAStuff.TopbarScrollHint = v == true
	NAmanage.NASettingsSet("topbarScrollHint", NAStuff.TopbarScrollHint)
	NAmanage.Topbar_PositionPanel()
end)
NAmanage.RegisterToggleAutoSync("Topbar Scroll Hint", function()
	return NAStuff.TopbarScrollHint ~= false
end)

NATopbarDock = NAmanage.topbar_readDock()
NAgui.addToggle("Topbar on Bottom", NATopbarDock == "bottom", function(state)
	NAmanage.Topbar_SetDock(state and "bottom" or "top")
end)
NAmanage.RegisterToggleAutoSync("Topbar on Bottom", function()
	return NATopbarDock == "bottom"
end)

NAgui.addToggle("TopBar Visibility", NATOPBARVISIBLE, function(v)
	NAmanage.Topbar_SetVisible(v, { notify = false })
end)
NAmanage.RegisterToggleAutoSync("TopBar Visibility", function()
	return NATOPBARVISIBLE == true
end)

NAgui.addToggle("Keep Topbar Position", NATopbarKeepPosition, function(v)
	NATopbarKeepPosition = v and true or false
	NAmanage.NASettingsSet("topbarKeepPosition", NATopbarKeepPosition)
	if NATopbarKeepPosition then
		NAmanage.Topbar_SavePositionPreference({ force = true })
		DoNotif("Topbar position will be saved on exit", 2)
	else
		NAmanage.Topbar_ResetPositionPreference()
		DoNotif("Topbar position reset to center", 2)
	end
	NAmanage.Topbar_ClampToggle()
end)
NAmanage.RegisterToggleAutoSync("Keep Topbar Position", function()
	return NATopbarKeepPosition == true
end)

NAgui.addSlider("Topbar Glass Transparency", 0, 1, NAgui.clamp01(NAStuff.TopbarGlassTransparency or 0.12, 0.12), 0.05, "", function(v)
	NAStuff.TopbarGlassTransparency = NAgui.clamp01(v, 0.12)
	NAmanage.applyTopbarStyle()
	NAmanage.NASettingsSet("topbarGlassTransparency", NAStuff.TopbarGlassTransparency)
end)

NAgui.addSlider("Topbar Stroke Transparency", 0, 1, NAgui.clamp01(NAStuff.TopbarStrokeTransparency or 0.15, 0.15), 0.05, "", function(v)
	NAStuff.TopbarStrokeTransparency = NAgui.clamp01(v, 0.15)
	NAmanage.applyTopbarStyle()
	NAmanage.NASettingsSet("topbarStrokeTransparency", NAStuff.TopbarStrokeTransparency)
end)

NAgui.addSlider("Topbar Panel Transparency", 0, 1, NAgui.clamp01(NAStuff.TopbarPanelTransparency or 0.1, 0.1), 0.05, "", function(v)
	NAStuff.TopbarPanelTransparency = NAgui.clamp01(v, 0.1)
	NAmanage.applyTopbarStyle()
	NAmanage.NASettingsSet("topbarPanelTransparency", NAStuff.TopbarPanelTransparency)
end)

NAgui.addSlider("Topbar Button Transparency", 0, 1, NAgui.clamp01(NAStuff.TopbarButtonTransparency or 0.18, 0.18), 0.05, "", function(v)
	NAStuff.TopbarButtonTransparency = NAgui.clamp01(v, 0.18)
	NAmanage.applyTopbarStyle()
	NAmanage.NASettingsSet("topbarButtonTransparency", NAStuff.TopbarButtonTransparency)
end)


NAgui.addSection("Roblox Topbar Editor")

const robloxTopbarLayouts = {
	"Controls Unified",
	"All Unified",
	"All Separate",
	"Menu + Chat + Voice",
}
const robloxTopbarMorePositions = {
	"Original",
	"Left",
	"Right",
}

NAgui.addToggle("Enable Roblox TopBarApp Editor", NAStuff.RobloxTopbarEditorEnabled == true, function(v)
	NAmanage.NASettingsSet("robloxTopbarEditorEnabled", v == true)
	NAmanage.RobloxTopbar_SetEnabled(v == true)
end)
NAmanage.RegisterToggleAutoSync("Enable Roblox TopBarApp Editor", function()
	return NAmanage.RobloxTopbarEditor and NAmanage.RobloxTopbarEditor.enabled == true
end)

NAgui.addButton("Refresh TopBarApp Editor", function()
	NAmanage.RobloxTopbar_Refresh()
end)

NAgui.addDropdown("TopBarApp Button Grouping", robloxTopbarLayouts, NAStuff.RobloxTopbarLayout or "Controls Unified", function(selection)
	const value = type(selection) == "table" and selection[1] or selection
	NAStuff.RobloxTopbarLayout = NAmanage.NASettingsSet("robloxTopbarLayout", value) or "Controls Unified"
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addDropdown("TopBarApp More Button Position", robloxTopbarMorePositions, NAStuff.RobloxTopbarMorePosition or "Original", function(selection)
	const value = type(selection) == "table" and selection[1] or selection
	NAStuff.RobloxTopbarMorePosition = NAmanage.NASettingsSet("robloxTopbarMorePosition", value) or "Original"
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Button Size", 32, 56, NAStuff.RobloxTopbarButtonSize or 44, 1, " px", function(v)
	NAStuff.RobloxTopbarButtonSize = math.clamp(math.floor((tonumber(v) or 44) + 0.5), 32, 56)
	NAmanage.NASettingsSet("robloxTopbarButtonSize", NAStuff.RobloxTopbarButtonSize)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Button Gap", 0, 16, NAStuff.RobloxTopbarSeparateGap or 4, 1, " px", function(v)
	NAStuff.RobloxTopbarSeparateGap = math.clamp(math.floor((tonumber(v) or 4) + 0.5), 0, 16)
	NAmanage.NASettingsSet("robloxTopbarSeparateGap", NAStuff.RobloxTopbarSeparateGap)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Menu Gap", 0, 24, NAStuff.RobloxTopbarMenuGap or 4, 1, " px", function(v)
	NAStuff.RobloxTopbarMenuGap = math.clamp(math.floor((tonumber(v) or 4) + 0.5), 0, 24)
	NAmanage.NASettingsSet("robloxTopbarMenuGap", NAStuff.RobloxTopbarMenuGap)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Group Padding", 0, 12, NAStuff.RobloxTopbarGroupPadding or 0, 1, " px", function(v)
	NAStuff.RobloxTopbarGroupPadding = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 12)
	NAmanage.NASettingsSet("robloxTopbarGroupPadding", NAStuff.RobloxTopbarGroupPadding)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Vertical Offset", 0, 32, NAStuff.RobloxTopbarVerticalOffset or 10, 1, " px", function(v)
	NAStuff.RobloxTopbarVerticalOffset = math.clamp(math.floor((tonumber(v) or 10) + 0.5), 0, 32)
	NAmanage.NASettingsSet("robloxTopbarVerticalOffset", NAStuff.RobloxTopbarVerticalOffset)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Horizontal Inset", 0, 48, NAStuff.RobloxTopbarHorizontalInset or 16, 1, " px", function(v)
	NAStuff.RobloxTopbarHorizontalInset = math.clamp(math.floor((tonumber(v) or 16) + 0.5), 0, 48)
	NAmanage.NASettingsSet("robloxTopbarHorizontalInset", NAStuff.RobloxTopbarHorizontalInset)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addColorPicker("TopBarApp Background Color", NAStuff.RobloxTopbarBackgroundColor or Color3.fromRGB(18, 18, 21), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.RobloxTopbarBackgroundColor = color
	NAmanage.NASettingsSet("robloxTopbarBackgroundColor", { R = color.R; G = color.G; B = color.B })
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Background Transparency", 0, 1, NAgui.clamp01(NAStuff.RobloxTopbarBackgroundTransparency or 0.08, 0.08), 0.01, "", function(v)
	NAStuff.RobloxTopbarBackgroundTransparency = NAgui.clamp01(v, 0.08)
	NAmanage.NASettingsSet("robloxTopbarBackgroundTransparency", NAStuff.RobloxTopbarBackgroundTransparency)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Corner Radius", 0, 32, math.clamp(math.floor((tonumber(NAStuff.RobloxTopbarCornerRadius) or 22) + 0.5), 0, 32), 1, " px", function(v)
	NAStuff.RobloxTopbarCornerRadius = math.clamp(math.floor((tonumber(v) or 22) + 0.5), 0, 32)
	NAmanage.NASettingsSet("robloxTopbarCornerRadius", NAStuff.RobloxTopbarCornerRadius)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addToggle("TopBarApp Stroke", NAStuff.RobloxTopbarStrokeEnabled == true, function(v)
	NAStuff.RobloxTopbarStrokeEnabled = v == true
	NAmanage.NASettingsSet("robloxTopbarStrokeEnabled", NAStuff.RobloxTopbarStrokeEnabled)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addColorPicker("TopBarApp Stroke Color", NAStuff.RobloxTopbarStrokeColor or Color3.new(1, 1, 1), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.RobloxTopbarStrokeColor = color
	NAmanage.NASettingsSet("robloxTopbarStrokeColor", { R = color.R; G = color.G; B = color.B })
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Stroke Transparency", 0, 1, NAgui.clamp01(NAStuff.RobloxTopbarStrokeTransparency or 0.5, 0.5), 0.01, "", function(v)
	NAStuff.RobloxTopbarStrokeTransparency = NAgui.clamp01(v, 0.5)
	NAmanage.NASettingsSet("robloxTopbarStrokeTransparency", NAStuff.RobloxTopbarStrokeTransparency)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Stroke Thickness", 0, 4, math.clamp(tonumber(NAStuff.RobloxTopbarStrokeThickness) or 1, 0, 4), 0.1, " px", function(v)
	NAStuff.RobloxTopbarStrokeThickness = math.clamp(tonumber(v) or 1, 0, 4)
	NAmanage.NASettingsSet("robloxTopbarStrokeThickness", NAStuff.RobloxTopbarStrokeThickness)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addColorPicker("TopBarApp Icon Color", NAStuff.RobloxTopbarIconColor or Color3.new(1, 1, 1), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.RobloxTopbarIconColor = color
	NAmanage.NASettingsSet("robloxTopbarIconColor", { R = color.R; G = color.G; B = color.B })
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Icon Transparency", 0, 1, NAgui.clamp01(NAStuff.RobloxTopbarIconTransparency or 0, 0), 0.01, "", function(v)
	NAStuff.RobloxTopbarIconTransparency = NAgui.clamp01(v, 0)
	NAmanage.NASettingsSet("robloxTopbarIconTransparency", NAStuff.RobloxTopbarIconTransparency)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addSlider("TopBarApp Icon Scale", 0.6, 1.4, math.clamp(tonumber(NAStuff.RobloxTopbarIconScale) or 1, 0.6, 1.4), 0.05, "x", function(v)
	NAStuff.RobloxTopbarIconScale = math.clamp(tonumber(v) or 1, 0.6, 1.4)
	NAmanage.NASettingsSet("robloxTopbarIconScale", NAStuff.RobloxTopbarIconScale)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addToggle("Keep Roblox Icon Gradient", NAStuff.RobloxTopbarKeepIconGradient ~= false, function(v)
	NAStuff.RobloxTopbarKeepIconGradient = v ~= false
	NAmanage.NASettingsSet("robloxTopbarKeepIconGradient", NAStuff.RobloxTopbarKeepIconGradient)
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAgui.addButton("Reset TopBarApp Editor", function()
	NAStuff.RobloxTopbarLayout = "Controls Unified"
	NAStuff.RobloxTopbarMorePosition = "Original"
	NAStuff.RobloxTopbarButtonSize = 44
	NAStuff.RobloxTopbarSeparateGap = 4
	NAStuff.RobloxTopbarMenuGap = 4
	NAStuff.RobloxTopbarGroupPadding = 0
	NAStuff.RobloxTopbarVerticalOffset = 10
	NAStuff.RobloxTopbarHorizontalInset = 16
	NAStuff.RobloxTopbarBackgroundColor = Color3.fromRGB(18, 18, 21)
	NAStuff.RobloxTopbarBackgroundTransparency = 0.08
	NAStuff.RobloxTopbarCornerRadius = 22
	NAStuff.RobloxTopbarStrokeEnabled = false
	NAStuff.RobloxTopbarStrokeColor = Color3.new(1, 1, 1)
	NAStuff.RobloxTopbarStrokeTransparency = 0.5
	NAStuff.RobloxTopbarStrokeThickness = 1
	NAStuff.RobloxTopbarIconColor = Color3.new(1, 1, 1)
	NAStuff.RobloxTopbarIconTransparency = 0
	NAStuff.RobloxTopbarIconScale = 1
	NAStuff.RobloxTopbarKeepIconGradient = true
	NAmanage.NASettingsSet("robloxTopbarLayout", NAStuff.RobloxTopbarLayout)
	NAmanage.NASettingsSet("robloxTopbarMorePosition", NAStuff.RobloxTopbarMorePosition)
	NAmanage.NASettingsSet("robloxTopbarButtonSize", NAStuff.RobloxTopbarButtonSize)
	NAmanage.NASettingsSet("robloxTopbarSeparateGap", NAStuff.RobloxTopbarSeparateGap)
	NAmanage.NASettingsSet("robloxTopbarMenuGap", NAStuff.RobloxTopbarMenuGap)
	NAmanage.NASettingsSet("robloxTopbarGroupPadding", NAStuff.RobloxTopbarGroupPadding)
	NAmanage.NASettingsSet("robloxTopbarVerticalOffset", NAStuff.RobloxTopbarVerticalOffset)
	NAmanage.NASettingsSet("robloxTopbarHorizontalInset", NAStuff.RobloxTopbarHorizontalInset)
	NAmanage.NASettingsSet("robloxTopbarBackgroundColor", { R = NAStuff.RobloxTopbarBackgroundColor.R; G = NAStuff.RobloxTopbarBackgroundColor.G; B = NAStuff.RobloxTopbarBackgroundColor.B })
	NAmanage.NASettingsSet("robloxTopbarBackgroundTransparency", NAStuff.RobloxTopbarBackgroundTransparency)
	NAmanage.NASettingsSet("robloxTopbarCornerRadius", NAStuff.RobloxTopbarCornerRadius)
	NAmanage.NASettingsSet("robloxTopbarStrokeEnabled", NAStuff.RobloxTopbarStrokeEnabled)
	NAmanage.NASettingsSet("robloxTopbarStrokeColor", { R = 1; G = 1; B = 1 })
	NAmanage.NASettingsSet("robloxTopbarStrokeTransparency", NAStuff.RobloxTopbarStrokeTransparency)
	NAmanage.NASettingsSet("robloxTopbarStrokeThickness", NAStuff.RobloxTopbarStrokeThickness)
	NAmanage.NASettingsSet("robloxTopbarIconColor", { R = 1; G = 1; B = 1 })
	NAmanage.NASettingsSet("robloxTopbarIconTransparency", NAStuff.RobloxTopbarIconTransparency)
	NAmanage.NASettingsSet("robloxTopbarIconScale", NAStuff.RobloxTopbarIconScale)
	NAmanage.NASettingsSet("robloxTopbarKeepIconGradient", NAStuff.RobloxTopbarKeepIconGradient)
	if NAgui.setDropdownValue then
		NAgui.setDropdownValue("TopBarApp Button Grouping", NAStuff.RobloxTopbarLayout, { fire = false })
		NAgui.setDropdownValue("TopBarApp More Button Position", NAStuff.RobloxTopbarMorePosition, { fire = false })
	end
	if NAgui.setColorPickerValue then
		NAgui.setColorPickerValue("TopBarApp Background Color", NAStuff.RobloxTopbarBackgroundColor, { fire = false })
		NAgui.setColorPickerValue("TopBarApp Stroke Color", NAStuff.RobloxTopbarStrokeColor, { fire = false })
		NAgui.setColorPickerValue("TopBarApp Icon Color", NAStuff.RobloxTopbarIconColor, { fire = false })
	end
	if NAgui.setSliderValue then
		NAgui.setSliderValue("TopBarApp Button Size", NAStuff.RobloxTopbarButtonSize, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Button Gap", NAStuff.RobloxTopbarSeparateGap, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Menu Gap", NAStuff.RobloxTopbarMenuGap, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Group Padding", NAStuff.RobloxTopbarGroupPadding, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Vertical Offset", NAStuff.RobloxTopbarVerticalOffset, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Horizontal Inset", NAStuff.RobloxTopbarHorizontalInset, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Background Transparency", NAStuff.RobloxTopbarBackgroundTransparency, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Corner Radius", NAStuff.RobloxTopbarCornerRadius, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Stroke Transparency", NAStuff.RobloxTopbarStrokeTransparency, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Stroke Thickness", NAStuff.RobloxTopbarStrokeThickness, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Icon Transparency", NAStuff.RobloxTopbarIconTransparency, { force = true, fire = false })
		NAgui.setSliderValue("TopBarApp Icon Scale", NAStuff.RobloxTopbarIconScale, { force = true, fire = false })
	end
	NAmanage.RobloxTopbar_ScheduleApply()
end)

NAmanage.RobloxTopbar_SetEnabled(NAStuff.RobloxTopbarEditorEnabled == true)

NAgui.addSection("Edge Swipe Gesture")

NAgui.addToggle("Gesture Handle On Left", NASideSwipeSide ~= "right", function(v)
	NAmanage.SideSwipe_SetSide(v and "left" or "right")
end)
NAmanage.RegisterToggleAutoSync("Gesture Handle On Left", function()
	return NASideSwipeSide ~= "right"
end)

NAgui.addToggle("Edge Swipe Gesture Enabled", NASideSwipeEnabled, function(v)
	NASideSwipeEnabled = v and true or false
	if SideSwipeApp and SideSwipeApp.gui then
		SideSwipeApp.gui.Visible = NASideSwipeEnabled
	end
	NAmanage.NASettingsSet("sideSwipeEnabled", NASideSwipeEnabled)
end)
NAmanage.RegisterToggleAutoSync("Edge Swipe Gesture Enabled", function()
	return NASideSwipeEnabled == true
end)

NAgui.addSection("Edge Swipe Gesture Styling")
NAgui.addInfo("Gesture Auto Size", "Panel Height 0 uses the Visible Buttons limit (5 by default). A custom height overrides it. Set Handle Width or Handle Height to 0 for automatic sizing.")
NAgui.addInfo("Gesture Scrolling", "Swipe up or down for more buttons, or tap the Scroll hint. Choosing Visible Buttons restores automatic panel height.")

NAgui.addSlider("Gesture Visible Buttons", 1, 12, NAStuff.SideSwipeVisibleButtons or 5, 1, " buttons", function(v)
	NAStuff.SideSwipeVisibleButtons = math.clamp(math.floor((tonumber(v) or 5) + 0.5), 1, 12)
	NAStuff.SideSwipePanelHeight = 0
	NAmanage.NASettingsSet("sideSwipeVisibleButtons", NAStuff.SideSwipeVisibleButtons)
	NAmanage.NASettingsSet("sideSwipePanelHeight", 0)
	if NAgui.setSliderValue then
		NAgui.setSliderValue("Gesture Panel Height", 0, { fire = false })
	end
	NAmanage.SideSwipe_UpdateCanvas()
end)

NAgui.addToggle("Gesture Scroll Hint", NAStuff.SideSwipeScrollHint ~= false, function(v)
	NAStuff.SideSwipeScrollHint = v == true
	NAmanage.NASettingsSet("sideSwipeScrollHint", NAStuff.SideSwipeScrollHint)
	NAmanage.SideSwipe_UpdateCanvas()
end)
NAmanage.RegisterToggleAutoSync("Gesture Scroll Hint", function()
	return NAStuff.SideSwipeScrollHint ~= false
end)

NAgui.addSlider("Gesture Panel Width", 60, 200, math.clamp(tonumber(NAStuff.SideSwipeWidth) or 80, 60, 200), 1, " px", function(v)
	NAStuff.SideSwipeWidth = math.clamp(math.floor((tonumber(v) or 80) + 0.5), 60, 200)
	NAmanage.NASettingsSet("sideSwipeWidth", NAStuff.SideSwipeWidth)
	NAmanage.applySideSwipeStyle({ rebuild = true })
end)

NAgui.addSlider("Gesture Panel Height", 0, 1200, math.clamp(math.floor((tonumber(NAStuff.SideSwipePanelHeight) or 0) + 0.5), 0, 1200), 5, " px", function(v)
	NAStuff.SideSwipePanelHeight = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 1200)
	NAmanage.NASettingsSet("sideSwipePanelHeight", NAStuff.SideSwipePanelHeight)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Handle Width", 0, 120, math.clamp(math.floor((tonumber(NAStuff.SideSwipeHandleWidth) or 0) + 0.5), 0, 120), 1, " px", function(v)
	NAStuff.SideSwipeHandleWidth = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 120)
	NAmanage.NASettingsSet("sideSwipeHandleWidth", NAStuff.SideSwipeHandleWidth)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Handle Height", 0, 800, math.clamp(math.floor((tonumber(NAStuff.SideSwipeHandleHeight) or 0) + 0.5), 0, 800), 5, " px", function(v)
	NAStuff.SideSwipeHandleHeight = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 800)
	NAmanage.NASettingsSet("sideSwipeHandleHeight", NAStuff.SideSwipeHandleHeight)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Handle Vertical Position", 0, 100, math.clamp(tonumber(NAStuff.SideSwipeHandleVerticalPosition) or 50, 0, 100), 1, "%", function(v)
	NAStuff.SideSwipeHandleVerticalPosition = math.clamp(tonumber(v) or 50, 0, 100)
	NAmanage.NASettingsSet("sideSwipeHandleVerticalPosition", NAStuff.SideSwipeHandleVerticalPosition)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Swipe Threshold", 8, 120, math.clamp(math.floor((tonumber(NAStuff.SideSwipeSwipeThreshold) or 28) + 0.5), 8, 120), 1, " px", function(v)
	NAStuff.SideSwipeSwipeThreshold = math.clamp(math.floor((tonumber(v) or 28) + 0.5), 8, 120)
	NAmanage.NASettingsSet("sideSwipeSwipeThreshold", NAStuff.SideSwipeSwipeThreshold)
end)

NAgui.addSlider("Gesture Button Height", 32, 96, math.clamp(math.floor((tonumber(NAStuff.SideSwipeButtonHeight) or 48) + 0.5), 32, 96), 1, " px", function(v)
	NAStuff.SideSwipeButtonHeight = math.clamp(math.floor((tonumber(v) or 48) + 0.5), 32, 96)
	NAmanage.NASettingsSet("sideSwipeButtonHeight", NAStuff.SideSwipeButtonHeight)
	NAmanage.applySideSwipeStyle({ rebuild = true })
end)

NAgui.addSlider("Gesture Button Spacing", 0, 32, math.clamp(math.floor((tonumber(NAStuff.SideSwipeButtonSpacing) or 8) + 0.5), 0, 32), 1, " px", function(v)
	NAStuff.SideSwipeButtonSpacing = math.clamp(math.floor((tonumber(v) or 8) + 0.5), 0, 32)
	NAmanage.NASettingsSet("sideSwipeButtonSpacing", NAStuff.SideSwipeButtonSpacing)
	NAmanage.applySideSwipeStyle({ rebuild = true })
end)

NAgui.addSlider("Gesture Handle Transparency", 0, 1, NAgui.clamp01(NAStuff.SideSwipeHandleTransparency or 0.72, 0.72), 0.05, "", function(v)
	NAStuff.SideSwipeHandleTransparency = NAgui.clamp01(v, 0.72)
	NAmanage.NASettingsSet("sideSwipeHandleTransparency", NAStuff.SideSwipeHandleTransparency)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Panel Transparency", 0, 1, NAgui.clamp01(NAStuff.SideSwipePanelTransparency or 0.35, 0.35), 0.05, "", function(v)
	NAStuff.SideSwipePanelTransparency = NAgui.clamp01(v, 0.35)
	NAmanage.NASettingsSet("sideSwipePanelTransparency", NAStuff.SideSwipePanelTransparency)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Button Transparency", 0, 1, NAgui.clamp01(NAStuff.SideSwipeButtonTransparency or 0.16, 0.16), 0.05, "", function(v)
	NAStuff.SideSwipeButtonTransparency = NAgui.clamp01(v, 0.16)
	NAmanage.NASettingsSet("sideSwipeButtonTransparency", NAStuff.SideSwipeButtonTransparency)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAgui.addSlider("Gesture Scrollbar Thickness", 0, 12, math.clamp(math.floor((tonumber(NAStuff.SideSwipeScrollBarThickness) or 4) + 0.5), 0, 12), 1, " px", function(v)
	NAStuff.SideSwipeScrollBarThickness = math.clamp(math.floor((tonumber(v) or NAStuff.SideSwipeScrollBarThickness or 4) + 0.5), 0, 12)
	NAmanage.NASettingsSet("sideSwipeScrollBarThickness", NAStuff.SideSwipeScrollBarThickness)
	NAmanage.applySideSwipeStyle({ rebuild = false })
end)

NAmanage.NAInitCoreGuiCustomization=function()
	return NAgui.withSettingsTabContext(NA_TABS.TAB_INTERFACE, function()
		NAgui.addSection("CoreGui Customization")

	if Services.CoreGui then
		const coreCustomizerBatch = IsOnMobile and 12 or 32
		const PT = {
			path      = NAfiles.NAFILEPATH.."/plexity_theme.json",
			default   = { enabled = false, start = { h = 0.8, s = 1, v = 1 }, finish = { h = 0, s = 1, v = 1 } },
			cg        = Services.CoreGui,
			images    = setmetatable({}, { __mode = "k" }),
			gradients = setmetatable({}, { __mode = "k" }),
			watchers  = setmetatable({}, { __mode = "k" }),
			queue     = {},
			queueHead = 1,
			queueTail = 0,
			queueSet  = setmetatable({}, { __mode = "k" }),
			queueToken = 0,
			processing = false,
			queueKickPending = false,
			applying   = false,
			needApplyAll = false,
			applyAllSeq = 0,
			trackedApplyQueued = false,
			rescanning = false,
			rescanAgain = false,
			gradientSeq = nil,
			gradientSeqKey = nil,
			gradientTrans = NumberSequence.new{
				NumberSequenceKeypoint.new(0, 0, 0),
				NumberSequenceKeypoint.new(0.5, 0, 0),
				NumberSequenceKeypoint.new(1, 0, 0),
			},
			recheckQueue = {},
			recheckSet = setmetatable({}, { __mode = "k" }),
			recheckHead = 1,
			recheckTail = 0,
			recheckShortTail = 0,
			recheckShortQueued = false,
			recheckLongQueued = false,
		}

		local data = PT.default
		if FileSupport then
			if not isfile(PT.path) then
				writefile(PT.path, Services.HttpService:JSONEncode(PT.default))
			end

			local okRead, raw = pcall(readfile, PT.path)
			if okRead and type(raw) == "string" then
				local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
				if okDecode and type(decoded) == "table" then
					data = decoded
				end
			end
		end

		const function normalizePlexData(raw)
			const out = {
				enabled = false,
				start = {
					h = PT.default.start.h,
					s = PT.default.start.s,
					v = PT.default.start.v,
				},
				finish = {
					h = PT.default.finish.h,
					s = PT.default.finish.s,
					v = PT.default.finish.v,
				},
			}
			if type(raw) ~= "table" then
				return out
			end
			out.enabled = raw.enabled == true
			if type(raw.start) == "table" then
				out.start.h = math.clamp(tonumber(raw.start.h) or out.start.h, 0, 1)
				out.start.s = math.clamp(tonumber(raw.start.s) or out.start.s, 0, 1)
				out.start.v = math.clamp(tonumber(raw.start.v) or out.start.v, 0, 1)
			end
			if type(raw.finish) == "table" then
				out.finish.h = math.clamp(tonumber(raw.finish.h) or out.finish.h, 0, 1)
				out.finish.s = math.clamp(tonumber(raw.finish.s) or out.finish.s, 0, 1)
				out.finish.v = math.clamp(tonumber(raw.finish.v) or out.finish.v, 0, 1)
			end
			return out
		end

		PT.data = normalizePlexData(data)
		local plexSaveSeq = 0

		const function savePlexData(opts)
			if not FileSupport then
				return
			end
			opts = opts or {}
			plexSaveSeq += 1
			const seq = plexSaveSeq
			const function writePlexData()
				pcall(function()
					writefile(PT.path, Services.HttpService:JSONEncode(PT.data))
				end)
			end
			if opts.immediate == true then
				writePlexData()
				return
			end
			Delay(0.2, function()
				if seq == plexSaveSeq then
					writePlexData()
				end
			end)
		end

		const HUI = NAlib.distinctHuiGrabber and NAlib.distinctHuiGrabber(Services.CoreGui) or nil
		const function skipCoreGuiHiddenRoot(inst)
			return HUI and inst == HUI
		end

		const function resetPlexQueue()
			PT.queueToken += 1
			PT.queue = {}
			PT.queueHead = 1
			PT.queueTail = 0
			PT.queueSet = setmetatable({}, { __mode = "k" })
			PT.processing = false
			PT.queueKickPending = false
			PT.recheckQueue = {}
			PT.recheckSet = setmetatable({}, { __mode = "k" })
			PT.recheckHead = 1
			PT.recheckTail = 0
			PT.recheckShortTail = 0
			PT.recheckShortQueued = false
			PT.recheckLongQueued = false
		end

		const function resetPlexImages()
			PT.images = setmetatable({}, { __mode = "k" })
			PT.gradients = setmetatable({}, { __mode = "k" })
		end

		const function resetPlexWatchers()
			const pending = {}
			for o, conns in PT.watchers do
				pending[#pending + 1] = { object = o, conns = conns }
			end
			for i = 1, #pending do
				const conns = pending[i].conns
				if type(conns) == "table" then
					for j = 1, #conns do
						const c = conns[j]
						if c then
							pcall(function()
								c:Disconnect()
							end)
						end
					end
				end
			end
			PT.watchers = setmetatable({}, { __mode = "k" })
		end

		const function getPlexGradientSequence()
			const start = PT.data.start or PT.default.start
			const finish = PT.data.finish or PT.default.finish
			const sh = math.clamp(tonumber(start.h) or PT.default.start.h, 0, 1)
			const ss = math.clamp(tonumber(start.s) or PT.default.start.s, 0, 1)
			const sv = math.clamp(tonumber(start.v) or PT.default.start.v, 0, 1)
			const fh = math.clamp(tonumber(finish.h) or PT.default.finish.h, 0, 1)
			const fs = math.clamp(tonumber(finish.s) or PT.default.finish.s, 0, 1)
			const fv = math.clamp(tonumber(finish.v) or PT.default.finish.v, 0, 1)
			const key = Format("%.5f:%.5f:%.5f|%.5f:%.5f:%.5f",
				sh,
				ss,
				sv,
				fh,
				fs,
				fv
			)
			if PT.gradientSeqKey ~= key then
				PT.gradientSeqKey = key
				PT.gradientSeq = ColorSequence.new{
					ColorSequenceKeypoint.new(0, Color3.fromHSV(sh, ss, sv)),
					ColorSequenceKeypoint.new(1, Color3.fromHSV(fh, fs, fv)),
				}
			end
			return PT.gradientSeq
		end

		const function isPlexImage(o)
			return o and (o:IsA("ImageLabel") or o:IsA("ImageButton"))
		end

		const function isPlexText(o)
			return o and (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox"))
		end

		const function isPlexTarget(o)
			if not (o and o.Parent) then
				return false
			end
			if not (isPlexImage(o) or isPlexText(o)) then
				return false
			end
			if HUI and o:IsDescendantOf(HUI) then
				return false
			end
			return true
		end

		const function isPlexCandidate(o)
			if not (o and (isPlexImage(o) or isPlexText(o))) then
				return false
			end
			if HUI and (o == HUI or o:IsDescendantOf(HUI)) then
				return false
			end
			return true
		end

		const function getImageId(o)
			local value = NAlib.isProperty(o, "Image")
			if type(value) == "string" and value ~= "" then
				return value
			end
			value = NAlib.isProperty(o, "Texture")
			if type(value) == "string" and value ~= "" then
				return value
			end
			value = NAlib.isProperty(o, "TextureId")
			if type(value) == "string" and value ~= "" then
				return value
			end
			return nil
		end

		const function isPlexIconImage(o, imgId)
			if type(imgId) ~= "string" or imgId == "" then
				return false
			end
			const low = imgId:lower()
			if low:match("img_set_%dx_%d+%.png$") then
				return true
			end
			if low:find("rbxasset://textures/ui/", 1, true) or low:find("rbxasset://textures/topbar/", 1, true) then
				return true
			end
			local okRect, rect = pcall(function()
				return o.ImageRectSize
			end)
			if okRect and typeof(rect) == "Vector2" and (rect.X > 0 or rect.Y > 0) then
				return true
			end
			local okSize, size = pcall(function()
				return o.AbsoluteSize
			end)
			if okSize and typeof(size) == "Vector2" and size.X <= 120 and size.Y <= 120 then
				return true
			end
			const name = tostring(o.Name or ""):lower()
			return name:find("icon", 1, true) ~= nil or name:find("glyph", 1, true) ~= nil
		end

		local installPlexWatcher

		const function applyIfReady(o)
			if not (PT.data.enabled and o and o.Parent) then
				return false
			end

			if PT.images[o] then
				if HUI and o:IsDescendantOf(HUI) then
					return false
				end
				if installPlexWatcher then
					installPlexWatcher(o)
				end
				NAmanage.plex_apply(o)
				return true
			end

			if not isPlexTarget(o) then
				return false
			end

			const imgId = getImageId(o)
			if isPlexImage(o) and isPlexIconImage(o, imgId) then
				PT.images[o] = true
				if installPlexWatcher then
					installPlexWatcher(o)
				end
				NAmanage.plex_apply(o)
				return true
			end

			if isPlexText(o) then
				const ff = NAlib.isProperty(o, "FontFace")
				const ffType = ff and typeof(ff) or nil
				const fam = ff and ff.Family or nil

				if (ffType == "Font" or ffType == "FontFace")
					and type(fam) == "string"
					and fam:find("BuilderIcons/BuilderIcons.json", 1, true)
				then
					PT.images[o] = true
					if installPlexWatcher then
						installPlexWatcher(o)
					end
					NAmanage.plex_apply(o)
					return true
				end
			end

			return false
		end

		NAmanage.plex_remove = function(o)
			if not o then
				return
			end
			PT.queueSet[o] = nil
			const cached = PT.gradients and PT.gradients[o] or nil
			if cached and cached.Parent == o and cached.Name == "PlexityGradient" and cached:IsA("UIGradient") then
				pcall(function()
					cached:Destroy()
				end)
				PT.gradients[o] = nil
				return
			end
			local okChildren, children = pcall(function()
				return o:GetChildren()
			end)
			if not (okChildren and type(children) == "table") then
				return
			end
			for i = 1, #children do
				const g = children[i]
				if g and g.Name == "PlexityGradient" and g:IsA("UIGradient") then
					pcall(function()
						g:Destroy()
					end)
				end
			end
			if PT.gradients then
				PT.gradients[o] = nil
			end
		end

		NAmanage.plex_apply = function(o)
			if not (o and o.Parent) then
				return
			end
			if HUI and o:IsDescendantOf(HUI) then
				return
			end
			if isPlexTarget(o) then
				PT.images[o] = true
			end
			if PT.data.enabled then
				const seq = getPlexGradientSequence()
				const trans = PT.gradientTrans
				local ug = PT.gradients and PT.gradients[o] or nil
				if not (ug and ug.Parent == o and ug:IsA("UIGradient")) then
					ug = o:FindFirstChild("PlexityGradient")
					if not (ug and ug:IsA("UIGradient")) then
						if ug then
							pcall(function()
								ug:Destroy()
							end)
						end
						ug = InstanceNew("UIGradient")
						ug.Name = "PlexityGradient"
						pcall(function()
							ug:SetAttribute("NamelessAdminPlexity", true)
						end)
						NAlib.setProperty(ug, "Color", seq)
						NAlib.setProperty(ug, "Rotation", 45)
						NAlib.setProperty(ug, "Transparency", trans)
						ug.Parent = o
						if PT.gradients then
							PT.gradients[o] = ug
						end
						return
					end
					if PT.gradients then
						PT.gradients[o] = ug
					end
				end
				NAlib.setProperty(ug, "Color", seq)
				NAlib.setProperty(ug, "Rotation", 45)
				NAlib.setProperty(ug, "Transparency", trans)
			else
				NAmanage.plex_remove(o)
			end
		end

		local enqueue
		local scheduleQueueProcess

		installPlexWatcher = function(o)
			if not (o and o.Parent and isPlexCandidate(o)) then
				return
			end
			if PT.watchers[o] then
				return
			end
			const conns = {}
			const function bump()
				if not (PT.data.enabled and o and o.Parent) then
					return
				end
				enqueue(o)
				scheduleQueueProcess()
			end
			const function hook(prop)
				local ok, sig = pcall(function()
					return o:GetPropertyChangedSignal(prop)
				end)
				if ok and sig then
					const c = NAmanage.safeConnect(sig, bump)
					if c then
						conns[#conns + 1] = c
					end
				end
			end
			if isPlexImage(o) then
				hook("Image")
				hook("ImageRectSize")
				hook("AbsoluteSize")
			else
				hook("FontFace")
			end
			const anc = NAmanage.safeConnect(o.AncestryChanged, function(_, parent)
				if parent then
					return
				end
				const list = PT.watchers[o]
				if type(list) == "table" then
					for i = 1, #list do
						const c = list[i]
						if c then
							pcall(function()
								c:Disconnect()
							end)
						end
					end
				end
				PT.watchers[o] = nil
				PT.images[o] = nil
				PT.queueSet[o] = nil
				const list = PT.watchers[o]
				if type(list) == "table" then
					for i = 1, #list do
						const c = list[i]
						if c then pcall(function() c:Disconnect() end) end
					end
				end
				PT.watchers[o] = nil
			end)
			if anc then
				conns[#conns + 1] = anc
			end
			PT.watchers[o] = conns
		end

		enqueue = function(o)
			if not (PT.data.enabled and o and o.Parent) then
				return
			end
			if PT.cg and not o:IsDescendantOf(PT.cg) then
				return
			end
			if not isPlexCandidate(o) then
				return
			end
			if PT.queueSet[o] then
				return
			end
			if HUI and o:IsDescendantOf(HUI) then
				return
			end
			PT.queueSet[o] = true
			PT.queueTail += 1
			PT.queue[PT.queueTail] = o
		end

		const function processQueue()
			if PT.processing then
				return
			end
			PT.processing = true
			const token = PT.queueToken
			NAmanage.Wrap(function()
				while token == PT.queueToken and PT.data.enabled and PT.queueHead <= PT.queueTail do
					local budget, waitDelay = NAmanage._evtHubBudget(8, {
						delay = 0,
						ldSc = 0.25,
						ldDel = 0.012,
					})
					while budget > 0 and token == PT.queueToken and PT.data.enabled and PT.queueHead <= PT.queueTail do
						const o = PT.queue[PT.queueHead]
						PT.queue[PT.queueHead] = nil
						PT.queueHead += 1
						if o then
							PT.queueSet[o] = nil
							if o.Parent and PT.data.enabled then
								applyIfReady(o)
							end
						end
						budget -= 1
					end
					if waitDelay > 0 then
						Wait(waitDelay)
					else
						Wait()
					end
				end
				if token == PT.queueToken then
					PT.queue = {}
					PT.queueHead = 1
					PT.queueTail = 0
					PT.queueSet = setmetatable({}, { __mode = "k" })
					PT.processing = false
					PT.queueKickPending = false
				end
			end)()
		end

		scheduleQueueProcess = function()
			if PT.queueKickPending then
				return
			end
			PT.queueKickPending = true
			Defer(function()
				PT.queueKickPending = false
				processQueue()
			end)
		end

		NAmanage.plex_add = function(o)
			enqueue(o)
			scheduleQueueProcess()
		end

		NAmanage.plex_applyAll = function()
			if not PT.data.enabled then
				PT.needApplyAll = false
				return
			end
			if PT.applying then
				PT.needApplyAll = true
				return
			end
			PT.applying = true
			PT.needApplyAll = false
			PT.applyAllSeq += 1
			const seq = PT.applyAllSeq

			NAmanage.Wrap(function()
				const cg = PT.cg
				if cg and PT.data.enabled and seq == PT.applyAllSeq then
					NAmanage.ForEachDescendantYield(cg, function(o)
						if not (PT.data.enabled and seq == PT.applyAllSeq) then
							return
						end
						if o and o.Parent then
							applyIfReady(o)
						end
					end, {
						yieldEvery = coreCustomizerBatch,
						delayTime = 0,
						skipChildren = skipCoreGuiHiddenRoot,
					})
				end
				PT.applying = false
				if PT.needApplyAll then
					NAmanage.plex_applyAll()
				end
			end)()
		end

		PT.scheduleTrackedPlexApply = function()
			if not PT.data.enabled or PT.trackedApplyQueued then
				return
			end
			PT.trackedApplyQueued = true
			Delay(0.05, function()
				PT.trackedApplyQueued = false
				if not PT.data.enabled then
					return
				end
				local count = 0
				for o in PT.images do
					if o and o.Parent then
						NAmanage.plex_apply(o)
						count += 1
						if count % 24 == 0 then
							Wait()
						end
					else
						PT.images[o] = nil
					end
				end
			end)
		end

		PT.rescanAll = function()
			if PT.rescanning then
				PT.rescanAgain = true
				return
			end
			PT.rescanning = true
			NAmanage.Wrap(function()
				repeat
					PT.rescanAgain = false
					const cg = PT.cg
					if cg and PT.data.enabled then
						NAmanage.ForEachDescendantYield(cg, function(inst)
							if not PT.data.enabled then
								return
							end
							enqueue(inst)
						end, {
							yieldEvery = coreCustomizerBatch,
							delayTime = 0,
							skipChildren = skipCoreGuiHiddenRoot,
						})
						processQueue()
					end
				until not (PT.data.enabled and PT.rescanAgain)
				PT.rescanning = false
			end)()
		end

		const function drainPlexRecheck(clearAfter)
			const tail = PT.recheckTail
			const head = clearAfter and PT.recheckHead or ((PT.recheckShortTail or 0) + 1)
			for i = head, tail do
				const o = PT.recheckQueue[i]
				if o and o.Parent and PT.data.enabled then
					enqueue(o)
				end
			end
			scheduleQueueProcess()
			if clearAfter then
				PT.recheckQueue = {}
				PT.recheckSet = setmetatable({}, { __mode = "k" })
				PT.recheckHead = 1
				PT.recheckTail = 0
				PT.recheckShortTail = 0
				PT.recheckLongQueued = false
			else
				PT.recheckShortTail = math.max(PT.recheckShortTail or 0, tail)
				PT.recheckShortQueued = false
			end
		end

		const function schedulePlexRecheck(o)
			if not (PT.data.enabled and o and o.Parent) then
				return
			end
			if not PT.recheckSet[o] then
				PT.recheckSet[o] = true
				PT.recheckTail += 1
				PT.recheckQueue[PT.recheckTail] = o
			end
			if not PT.recheckShortQueued then
				PT.recheckShortQueued = true
				Delay(0.05, function()
					if PT.data.enabled then
						drainPlexRecheck(false)
					else
						PT.recheckShortQueued = false
					end
				end)
			end
			if not PT.recheckLongQueued then
				PT.recheckLongQueued = true
				Delay(0.25, function()
					if PT.data.enabled then
						drainPlexRecheck(true)
					else
						PT.recheckQueue = {}
						PT.recheckSet = setmetatable({}, { __mode = "k" })
						PT.recheckHead = 1
						PT.recheckTail = 0
						PT.recheckShortTail = 0
						PT.recheckShortQueued = false
						PT.recheckLongQueued = false
					end
				end)
			end
		end

		PT.onDescendantAdded = function(o)
			if not PT.data.enabled then
				return
			end
			enqueue(o)
			scheduleQueueProcess()
			schedulePlexRecheck(o)
		end

		PT.setPlexW = function(on)
			NAlib.disconnect("PlexyDescAdded")
			NAlib.disconnect("PlexyDescRemoving")
			if not on or not PT.cg then
				return
			end
			NAlib.connect("PlexyDescAdded", NAmanage.descSub(PT.cg, {
				added = PT.onDescendantAdded,
				filterAdded = isPlexCandidate,
				classNames = { "ImageLabel", "ImageButton", "TextLabel", "TextButton", "TextBox" },
			}))
			NAlib.connect("PlexyDescRemoving", NAmanage.descSub(PT.cg, {
				removing = function(o)
					PT.images[o] = nil
					PT.queueSet[o] = nil
					if PT.gradients then
						PT.gradients[o] = nil
					end
				end,
				filterRemoving = function(o)
					return PT.images[o] == true or PT.queueSet[o] == true
				end,
				classNames = { "ImageLabel", "ImageButton", "TextLabel", "TextButton", "TextBox" },
			}))
		end

		NAmanage.PlexityThemeUnload = function()
			PT.data.enabled = false
			PT.applyAllSeq += 1
			PT.needApplyAll = false
			PT.rescanAgain = false
			PT.setPlexW(false)
			resetPlexQueue()
			resetPlexWatchers()
			const targets = {}
			const targetSet = setmetatable({}, { __mode = "k" })
			for target in PT.images do
				if target and not targetSet[target] then
					targetSet[target] = true
					targets[#targets + 1] = target
				end
			end
			for target in PT.gradients do
				if target and not targetSet[target] then
					targetSet[target] = true
					targets[#targets + 1] = target
				end
			end
			for i = 1, #targets do
				NAmanage.plex_remove(targets[i])
			end
			const cg = PT.cg
			if cg then
				local ok, descendants = pcall(function()
					return cg:GetDescendants()
				end)
				if ok and type(descendants) == "table" then
					for i = 1, #descendants do
						const object = descendants[i]
						if object and object:IsA("UIGradient") and object.Name == "PlexityGradient" then
							pcall(function()
								object:Destroy()
							end)
						end
					end
				end
			end
			resetPlexImages()
		end

		if PT.data.enabled then
			PT.setPlexW(true)
			Defer(function()
				if not PT.data.enabled then
					return
				end
				for _, rootName in { "TopBarApp", "ExperienceChat", "RobloxGui" } do
					const root = PT.cg and PT.cg:FindFirstChild(rootName)
					if root then
						local okList, list = pcall(root.GetDescendants, root)
						if okList and type(list) == "table" then
							for i = 1, #list do
								const object = list[i]
								if isPlexCandidate(object) then
									applyIfReady(object)
								end
							end
						end
					end
				end
				PT.rescanAll()
			end)
		else
			PT.setPlexW(false)
		end

		NAgui.addSection("Plexity Theme")
		NAgui.addToggle("Enable Theme", PT.data.enabled, function(v)
			PT.data.enabled = v
			if v then
				PT.setPlexW(true)
				PT.rescanAll()
			else
				PT.setPlexW(false)
				PT.applyAllSeq += 1
				PT.needApplyAll = false
				resetPlexQueue()
				resetPlexWatchers()
				const cg = PT.cg
				if cg then
					NAmanage.ForEachDescendantYield(cg, function(inst)
						NAmanage.plex_remove(inst)
					end, {
						yieldEvery = coreCustomizerBatch,
						delayTime = 0,
						skipChildren = skipCoreGuiHiddenRoot,
					})
				end
				resetPlexImages()
			end
			savePlexData({ immediate = true })
		end)

		NAgui.addColorPicker("Gradient Start Color", Color3.fromHSV(PT.data.start.h, PT.data.start.s, PT.data.start.v), function(c)
			local h, s, v = c:ToHSV()
			PT.data.start.h, PT.data.start.s, PT.data.start.v = h, s, v
			PT.gradientSeqKey = nil
			if PT.data.enabled then
				PT.scheduleTrackedPlexApply()
			end
			savePlexData()
		end)

		NAgui.addColorPicker("Gradient End Color", Color3.fromHSV(PT.data.finish.h, PT.data.finish.s, PT.data.finish.v), function(c)
			local h, s, v = c:ToHSV()
			PT.data.finish.h, PT.data.finish.s, PT.data.finish.v = h, s, v
			PT.gradientSeqKey = nil
			if PT.data.enabled then
				PT.scheduleTrackedPlexApply()
			end
			savePlexData()
		end)

		const function initBuilderIconEditor()
			if type(NAmanage.BuilderIconEditorUnload) == "function" then
				NAmanage.BuilderIconEditorUnload()
			end
			const BuilderIconEditor = {
				path = NAfiles.NAFILEPATH.."/BuilderIconsEditor.json",
				default = {
					enabled = false,
					overrides = {},
				},
				data = {
					enabled = false,
					overrides = {},
				},
				entries = {},
				entryPaths = {},
				entryInstSet = setmetatable({}, { __mode = "k" }),
				liveTargets = {},
				selectedLabel = "None",
				selectedDisplay = "None",
				selectedPath = nil,
				selectedInst = nil,
				pendingText = "",
				originalText = {},
				refreshQueued = false,
				reapplyQueued = false,
				catalogUrl = "https://ltseverydayyou.gitlab.io/.well-known/buildericons/icons.json",
				catalogPlaceholder = "Select BuilderIcon",
				catalogLoadingLabel = "Loading BuilderIcons...",
				catalogEntries = {},
				catalogOptions = {},
				catalogLookupByText = {},
				catalogLookupByStyle = {
					regular = {},
					filled = {},
				},
				catalogLoading = false,
				catalogLoaded = false,
				catalogError = nil,
				selectedIconLabel = "Select BuilderIcon",
				watchersEnabled = false,
				refreshToken = 0,
				reapplyToken = 0,
				catalogFetchToken = 0,
				overrideLeafs = {},
			}
			BuilderIconEditor.liveTargets = setmetatable(BuilderIconEditor.liveTargets, {
				__mode = "k",
			})
			const builderIconDropdownLabel = "BuilderIcon Target"
			const builderIconInputLabel = "Custom BuilderIcon"

			const function isBuilderIconTarget(o)
				if not (o and o.Parent) then
					return false
				end
				if not (o:IsA("TextLabel") or o:IsA("TextButton")) then
					return false
				end
				if HUI and o:IsDescendantOf(HUI) then
					return false
				end
				const ff = NAlib.isProperty(o, "FontFace")
				const ffType = ff and typeof(ff) or nil
				const family = ff and ff.Family or nil
				return (ffType == "Font" or ffType == "FontFace")
					and type(family) == "string"
					and family:find("BuilderIcons/BuilderIcons.json", 1, true) ~= nil
			end

			const function isBuilderIconCandidate(o)
				if not (o and (o:IsA("TextLabel") or o:IsA("TextButton"))) then
					return false
				end
				if HUI and (o == HUI or o:IsDescendantOf(HUI)) then
					return false
				end
				return true
			end

			const function getBuilderIconSelectionValue(selection)
				local value = selection
				if type(value) == "table" then
					value = value[1]
				end
				if type(value) ~= "string" then
					return nil
				end
				value = value:match("^%s*(.-)%s*$")
				if not value or value == "" or Lower(value) == "none" then
					return nil
				end
				return value
			end

			const function getBuilderIconText(inst)
				const text = NAlib.isProperty(inst, "Text")
				if type(text) ~= "string" then
					return ""
				end
				return text
			end

			local resolveBuilderIconDisplayText
			local findBuilderIconCatalogLabelByText
			local getBuilderIconTextTokenForEntry

			const function getBuilderIconPreviewText(text)
				text = tostring(text or "")
				text = text:gsub("[\r\n\t]", " ")
				if text == "" then
					return "<empty>"
				end
				if #text > 14 then
					return text:sub(1, 14) .. "..."
				end
				return text
			end

			const function getBuilderIconPath(inst)
				const RawCoreGui = __lt.gs("CoreGui")
				const parts = {}
				local current = inst
				local depth = 0
				while current and depth < 64 do
					if current == RawCoreGui then
						break
					end
					Insert(parts, 1, tostring(current.Name or current.ClassName))
					current = current.Parent
					depth += 1
				end
				return Concat(parts, "/")
			end

			const function normalizeBuilderIconOverridePath(path)
				if type(path) ~= "string" or path == "" then
					return nil
				end
				const trimmed = path:match("^%s*(.-)%s*$")
				if not trimmed or trimmed == "" then
					return nil
				end
				const suffix = trimmed:match("CoreGui/(.+)$")
				if type(suffix) == "string" and suffix ~= "" then
					return suffix
				end
				return trimmed
			end

			const function rebuildBuilderIconOverrideLeafs()
				const leafs = {}
				const overrides = BuilderIconEditor.data and BuilderIconEditor.data.overrides
				if type(overrides) == "table" then
					for path in overrides do
						const normalized = normalizeBuilderIconOverridePath(path)
						const leaf = type(normalized) == "string" and normalized:match("([^/]+)$") or nil
						if type(leaf) == "string" and leaf ~= "" then
							leafs[leaf] = true
						end
					end
				end
				BuilderIconEditor.overrideLeafs = leafs
			end

			const function makeBuilderIconLabel(inst)
				const currentText = getBuilderIconText(inst)
				local originalText = BuilderIconEditor.originalText[inst]
				if type(originalText) ~= "string" or originalText == "" then
					originalText = currentText
				end
				const originalDisplay = resolveBuilderIconDisplayText and resolveBuilderIconDisplayText(originalText) or getBuilderIconPreviewText(originalText)
				if currentText ~= originalText then
					const modifiedDisplay = resolveBuilderIconDisplayText and resolveBuilderIconDisplayText(currentText) or getBuilderIconPreviewText(currentText)
					return Format("%s | %s | %s", originalDisplay, modifiedDisplay, getBuilderIconPath(inst))
				end
				return Format("%s | %s", originalDisplay, getBuilderIconPath(inst))
			end

			const function isTrackedBuilderIconTarget(o)
				if o == BuilderIconEditor.selectedInst then
					return true
				end
				if BuilderIconEditor.originalText[o] ~= nil then
					return true
				end
				if BuilderIconEditor.entryInstSet[o] == true then
					return true
				end
				return false
			end

			const function normalizeBuilderIconData(raw)
				const out = {
					enabled = false,
					overrides = {},
				}
				if type(raw) ~= "table" then
					return out
				end
				if type(raw.enabled) == "boolean" then
					out.enabled = raw.enabled
				end
				const overrides = raw.overrides
				if type(overrides) == "table" then
					for path, text in overrides do
						const normalizedPath = normalizeBuilderIconOverridePath(path)
						if type(normalizedPath) == "string" and normalizedPath ~= "" and type(text) == "string" then
							out.overrides[normalizedPath] = text
						end
					end
				end
				return out
			end

			const function saveBuilderIconData()
				if not FileSupport then
					rebuildBuilderIconOverrideLeafs()
					return
				end
				pcall(function()
					writefile(BuilderIconEditor.path, Services.HttpService:JSONEncode(BuilderIconEditor.data))
				end)
			end

			const function loadBuilderIconData()
				BuilderIconEditor.data = normalizeBuilderIconData(BuilderIconEditor.default)
				if not FileSupport then
					return
				end
				if not isfile(BuilderIconEditor.path) then
					rebuildBuilderIconOverrideLeafs()
					saveBuilderIconData()
					return
				end
				local okRead, raw = pcall(readfile, BuilderIconEditor.path)
				if not okRead or type(raw) ~= "string" or raw == "" then
					saveBuilderIconData()
					return
				end
				local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
				if okDecode then
					BuilderIconEditor.data = normalizeBuilderIconData(decoded)
					rebuildBuilderIconOverrideLeafs()
				else
					saveBuilderIconData()
				end
			end

			const function getSavedBuilderIconTextForPath(path)
				path = normalizeBuilderIconOverridePath(path)
				if type(path) ~= "string" or path == "" then
					return nil
				end
				const overrides = BuilderIconEditor.data and BuilderIconEditor.data.overrides
				if type(overrides) ~= "table" then
					return nil
				end
				const value = overrides[path]
				if type(value) ~= "string" then
					return nil
				end
				return value
			end

			const function setSavedBuilderIconOverride(path, text)
				path = normalizeBuilderIconOverridePath(path)
				if type(path) ~= "string" or path == "" then
					return
				end
				BuilderIconEditor.data.overrides[path] = tostring(text or "")
				rebuildBuilderIconOverrideLeafs()
				saveBuilderIconData()
			end

			const function clearSavedBuilderIconOverride(path)
				path = normalizeBuilderIconOverridePath(path)
				if type(path) ~= "string" or path == "" then
					return
				end
				if BuilderIconEditor.data.overrides[path] == nil then
					return
				end
				BuilderIconEditor.data.overrides[path] = nil
				rebuildBuilderIconOverrideLeafs()
				saveBuilderIconData()
			end

			const function clearAllSavedBuilderIconOverrides()
				BuilderIconEditor.data.overrides = {}
				rebuildBuilderIconOverrideLeafs()
				saveBuilderIconData()
			end

			const function hasSavedBuilderIconOverrides()
				return type(BuilderIconEditor.data) == "table"
					and type(BuilderIconEditor.data.overrides) == "table"
					and next(BuilderIconEditor.data.overrides) ~= nil
			end

			const function restoreAppliedBuilderIconOverrides()
				local restoredAny = false
				for inst, original in BuilderIconEditor.originalText do
					if type(original) == "string" and inst and inst.Parent and isBuilderIconTarget(inst) then
						if getBuilderIconText(inst) ~= original then
							pcall(function()
								inst.Text = original
							end)
							restoredAny = true
						end
					end
				end
				return restoredAny
			end

			const function applySavedBuilderIconOverrideToInstance(inst)
				if BuilderIconEditor.data.enabled ~= true then
					return false
				end
				if not isBuilderIconTarget(inst) then
					return false
				end
				const path = getBuilderIconPath(inst)
				const savedText = getSavedBuilderIconTextForPath(path)
				if type(savedText) ~= "string" then
					return false
				end
				BuilderIconEditor.liveTargets[inst] = true
				if BuilderIconEditor.originalText[inst] == nil then
					BuilderIconEditor.originalText[inst] = getBuilderIconText(inst)
				end
				if getBuilderIconText(inst) ~= savedText then
					pcall(function()
						inst.Text = savedText
					end)
				end
				return true
			end

			const function applySavedBuilderIconOverrides()
				if BuilderIconEditor.data.enabled ~= true then
					return false, false
				end
				if not hasSavedBuilderIconOverrides() then
					return false, false
				end
				local foundAny = false
				local appliedAny = false
				NAmanage.ForEachDescendantYield(Services.CoreGui, function(inst)
					if isBuilderIconTarget(inst) then
						const path = getBuilderIconPath(inst)
						if getSavedBuilderIconTextForPath(path) ~= nil then
							foundAny = true
							if applySavedBuilderIconOverrideToInstance(inst) then
								appliedAny = true
							end
						end
					end
				end, {
					yieldEvery = coreCustomizerBatch,
					delayTime = 0,
					skipChildren = skipCoreGuiHiddenRoot,
				})
				return foundAny, appliedAny
			end

			const function hasPendingSavedBuilderIconPaths()
				if BuilderIconEditor.data.enabled ~= true then
					return false
				end
				if not hasSavedBuilderIconOverrides() then
					return false
				end
				const foundPaths = {}
				NAmanage.ForEachDescendantYield(Services.CoreGui, function(inst)
					if isBuilderIconTarget(inst) then
						const path = normalizeBuilderIconOverridePath(getBuilderIconPath(inst))
						if type(path) == "string" and path ~= "" then
							foundPaths[path] = true
						end
					end
				end, {
					yieldEvery = coreCustomizerBatch,
					delayTime = 0,
					skipChildren = skipCoreGuiHiddenRoot,
				})
				for path in BuilderIconEditor.data.overrides do
					if not foundPaths[path] then
						return true
					end
				end
				return false
			end

			local refreshBuilderIconDropdown
			local queueBuilderIconRefresh

			const function collectBuilderIconLiveTargets()
				const found = {}
				const seen = {}
				for inst in BuilderIconEditor.liveTargets do
					if isBuilderIconTarget(inst) and not seen[inst] then
						seen[inst] = true
						found[#found + 1] = inst
					else
						BuilderIconEditor.liveTargets[inst] = nil
					end
				end
				return found
			end

			const function queueSavedBuilderIconReapply(opts)
				opts = opts or {}
				if BuilderIconEditor.data.enabled ~= true or not hasSavedBuilderIconOverrides() then
					return
				end
				if BuilderIconEditor.reapplyQueued then
					return
				end
				BuilderIconEditor.reapplyToken += 1
				const token = BuilderIconEditor.reapplyToken
				BuilderIconEditor.reapplyQueued = true
				Delay(opts.delay or 0.35, function()
					if token ~= BuilderIconEditor.reapplyToken or BuilderIconEditor.data.enabled ~= true then
						BuilderIconEditor.reapplyQueued = false
						return
					end
					BuilderIconEditor.reapplyQueued = false
					local _, appliedAny = applySavedBuilderIconOverrides()
					if appliedAny and opts.refreshDropdown == true and NAgui and NAgui._dropdownRegistry and NAgui._dropdownRegistry[builderIconDropdownLabel] then
						queueBuilderIconRefresh({
							delay = 1.25,
						})
					end
				end)
			end

			const function getBuilderIconCatalogSelectionValue(selection)
				local value = selection
				if type(value) == "table" then
					value = value[1]
				end
				if type(value) ~= "string" then
					return nil
				end
				value = value:match("^%s*(.-)%s*$")
				if not value or value == "" then
					return nil
				end
				if value == BuilderIconEditor.catalogPlaceholder or value == BuilderIconEditor.catalogLoadingLabel then
					return nil
				end
				return value
			end

			const function normalizeBuilderIconCatalog(raw)
				local catalog = raw
				if type(raw) == "table" and type(raw.icons) == "table" then
					catalog = raw.icons
				end
				if type(catalog) ~= "table" then
					return {}
				end

				const sourceEntries = {}
				if #catalog > 0 then
					for _, entry in catalog do
						sourceEntries[#sourceEntries + 1] = entry
					end
				else
					for _, entry in catalog do
						if type(entry) == "table" then
							sourceEntries[#sourceEntries + 1] = entry
						end
					end
				end

				const out = {}
				for _, entry in sourceEntries do
					if type(entry) == "table" then
						const name = entry.name or entry.label or entry.components
						const styles = {}
						if type(entry.styles) == "table" then
							for _, styleName in { "regular", "filled" } do
								const styleEntry = entry.styles[styleName]
								if type(styleEntry) == "table" then
									const character = styleEntry.character or styleEntry.glyph or styleEntry.text
									if type(character) == "string" and character ~= "" then
										styles[styleName] = character
									end
								elseif type(styleEntry) == "string" and styleEntry ~= "" then
									styles[styleName] = styleEntry
								end
							end
						end
						if type(name) == "string" and name ~= "" and next(styles) ~= nil then
							out[#out + 1] = {
								name = name,
								components = type(entry.components) == "string" and entry.components or name,
								styles = styles,
							}
						end
					end
				end

				table.sort(out, function(a, b)
					const left = Lower(a.name or a.components or "")
					const right = Lower(b.name or b.components or "")
					if left == right then
						return tostring(a.components or "") < tostring(b.components or "")
					end
					return left < right
				end)

				return out
			end

			const function escapeBuilderIconRichText(text)
				text = tostring(text or "")
				text = text:gsub("&", "&amp;")
				text = text:gsub("<", "&lt;")
				text = text:gsub(">", "&gt;")
				text = text:gsub('"', "&quot;")
				text = text:gsub("'", "&apos;")
				return text
			end

			const function getBuilderIconCatalogEntryByText(text)
				const matched = findBuilderIconCatalogLabelByText(text)
				if type(matched) ~= "string" or matched == "" then
					return nil
				end
				const entry = BuilderIconEditor.catalogEntries and BuilderIconEditor.catalogEntries[matched]
				if type(entry) ~= "table" then
					return nil
				end
				return entry
			end

			const function makeBuilderIconRichSegment(text)
				const entry = getBuilderIconCatalogEntryByText(text)
				const token = entry and getBuilderIconTextTokenForEntry(entry) or tostring(text or "")
				if type(token) == "string" and token ~= "" then
					return Format(
						'<font family="rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json">%s</font>',
						escapeBuilderIconRichText(token)
					)
				end
				const preview = resolveBuilderIconDisplayText and resolveBuilderIconDisplayText(text) or getBuilderIconPreviewText(text)
				return escapeBuilderIconRichText(preview)
			end

			const function makeBuilderIconDisplayLabel(inst)
				const currentText = getBuilderIconText(inst)
				local originalText = BuilderIconEditor.originalText[inst]
				if type(originalText) ~= "string" or originalText == "" then
					originalText = currentText
				end
				const pathDisplay = escapeBuilderIconRichText(getBuilderIconPath(inst))
				const originalDisplay = makeBuilderIconRichSegment(originalText)
				if currentText ~= originalText then
					const modifiedDisplay = makeBuilderIconRichSegment(currentText)
					return Format("%s | %s | %s", originalDisplay, modifiedDisplay, pathDisplay)
				end
				return Format("%s | %s", originalDisplay, pathDisplay)
			end

			const function rebuildBuilderIconCatalog(entries)
				const options = {}
				const catalogEntries = {}
				const lookupByText = {}
				const lookupByStyle = {
					regular = {},
					filled = {},
				}
				const labelCount = {}

				for _, entry in entries do
					const baseLabel = entry.name or entry.components or "BuilderIcon"
					labelCount[baseLabel] = (labelCount[baseLabel] or 0) + 1
					local label = baseLabel
					if labelCount[baseLabel] > 1 then
						label = baseLabel .. " #" .. tostring(labelCount[baseLabel])
					end
					entry.label = label
					catalogEntries[label] = entry
					if type(entry.components) == "string" and entry.components ~= "" then
						lookupByText[entry.components] = label
					end
					if type(entry.name) == "string" and entry.name ~= "" then
						lookupByText[entry.name] = label
					end
					const token = type(entry.components) == "string" and entry.components ~= "" and entry.components or baseLabel
					const richDisplay = Format(
						'<font family="rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json">%s</font>  %s',
						escapeBuilderIconRichText(token),
						escapeBuilderIconRichText(label)
					)
					options[#options + 1] = {
						value = label,
						display = richDisplay,
						selectedDisplay = richDisplay,
						richText = true,
					}
					for styleName, character in entry.styles or {} do
						if type(character) == "string" and character ~= "" and type(lookupByStyle[styleName]) == "table" then
							lookupByStyle[styleName][character] = label
						end
					end
				end

				BuilderIconEditor.catalogEntries = catalogEntries
				BuilderIconEditor.catalogOptions = options
				BuilderIconEditor.catalogLookupByText = lookupByText
				BuilderIconEditor.catalogLookupByStyle = lookupByStyle
				BuilderIconEditor.catalogLoaded = #entries > 0
				BuilderIconEditor.catalogError = (#entries > 0) and nil or "No BuilderIcons available."
			end

			getBuilderIconTextTokenForEntry = function(entry)
				if type(entry) ~= "table" then
					return nil
				end
				const components = entry.components
				if type(components) == "string" and components ~= "" then
					return components
				end
				const name = entry.name
				if type(name) == "string" and name ~= "" then
					return name
				end
				return nil
			end

			findBuilderIconCatalogLabelByText = function(text)
				if type(text) ~= "string" or text == "" then
					return nil
				end
				const byText = BuilderIconEditor.catalogLookupByText
				if type(byText) == "table" and byText[text] then
					return byText[text]
				end
				for label, entry in BuilderIconEditor.catalogEntries or {} do
					if type(entry) == "table" then
						if entry.components == text or entry.name == text then
							return label
						end
					end
				end
				for _, lookup in BuilderIconEditor.catalogLookupByStyle or {} do
					if type(lookup) == "table" and lookup[text] then
						return lookup[text]
					end
				end
				return nil
			end

			resolveBuilderIconDisplayText = function(text)
				const matched = findBuilderIconCatalogLabelByText(text)
				if type(matched) == "string" and matched ~= "" then
					return matched
				end
				return getBuilderIconPreviewText(text)
			end

			local syncBuilderIconInput

			const function getVisibleBuilderIconCatalogOptions()
				const visible = {}
				for _, option in BuilderIconEditor.catalogOptions or {} do
					visible[#visible + 1] = option
				end
				if #visible == 0 then
					if BuilderIconEditor.catalogLoading then
						visible[1] = BuilderIconEditor.catalogLoadingLabel
					else
						visible[1] = BuilderIconEditor.catalogPlaceholder
					end
				end
				return visible
			end

			const function syncBuilderIconCatalogDropdown()
				if NAgui.setDropdownOptions then
					NAgui.setDropdownOptions(builderIconInputLabel, getVisibleBuilderIconCatalogOptions())
				end
				if syncBuilderIconInput then
					syncBuilderIconInput()
				end
			end

			const function failBuilderIconCatalog(token, msg, opts)
				if token ~= BuilderIconEditor.catalogFetchToken then
					return
				end
				BuilderIconEditor.catalogLoading = false
				BuilderIconEditor.catalogLoaded = false
				BuilderIconEditor.catalogError = msg
				BuilderIconEditor.catalogOptions = { BuilderIconEditor.catalogPlaceholder }
				syncBuilderIconCatalogDropdown()
				if opts and opts.notify ~= false then
					DoNotif(msg, 3)
				end
			end

			const function fetchBuilderIconCatalog(opts)
				opts = opts or {}
				if BuilderIconEditor.catalogLoading then
					return
				end
				BuilderIconEditor.catalogFetchToken += 1
				const token = BuilderIconEditor.catalogFetchToken
				BuilderIconEditor.catalogLoading = true
				BuilderIconEditor.catalogError = nil
				BuilderIconEditor.catalogLoaded = false
				BuilderIconEditor.catalogOptions = { BuilderIconEditor.catalogLoadingLabel }
				BuilderIconEditor.catalogEntries = {}
				BuilderIconEditor.catalogLookupByText = {}
				BuilderIconEditor.catalogLookupByStyle = {
					regular = {},
					filled = {},
				}
				syncBuilderIconCatalogDropdown()

				Delay(opts.timeout or 8, function()
					if token == BuilderIconEditor.catalogFetchToken and BuilderIconEditor.catalogLoading then
						failBuilderIconCatalog(token, "BuilderIcons catalog timed out.", opts)
						BuilderIconEditor.catalogFetchToken += 1
					end
				end)

				Spawn(function()
					local okHttp, raw = NAmanage.HttpGet(BuilderIconEditor.catalogUrl, { timeout = opts.timeout or 8, Headers = { Accept = "application/json" } })
					if token ~= BuilderIconEditor.catalogFetchToken then
						return
					end
					if not (okHttp and type(raw) == "string" and raw ~= "") then
						failBuilderIconCatalog(token, "Unable to fetch BuilderIcons catalog.", opts)
						return
					end

					local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
					if token ~= BuilderIconEditor.catalogFetchToken then
						return
					end
					if not (okDecode and type(decoded) == "table") then
						failBuilderIconCatalog(token, "Invalid BuilderIcons catalog.", opts)
						return
					end

					const entries = normalizeBuilderIconCatalog(decoded)
					if token ~= BuilderIconEditor.catalogFetchToken then
						return
					end
					BuilderIconEditor.catalogLoading = false
					rebuildBuilderIconCatalog(entries)
					if not BuilderIconEditor.catalogLoaded then
						BuilderIconEditor.catalogOptions = { BuilderIconEditor.catalogPlaceholder }
						syncBuilderIconCatalogDropdown()
						if opts.notify ~= false then
							DoNotif(BuilderIconEditor.catalogError or "No BuilderIcons available.", 3)
						end
						return
					end

					syncBuilderIconCatalogDropdown()
					if refreshBuilderIconDropdown then
						refreshBuilderIconDropdown({
							keepInstance = BuilderIconEditor.selectedInst,
							syncText = false,
						})
					end
					if opts.notify then
						DoNotif("BuilderIcon list refreshed.", 2)
					end
				end)
			end

			syncBuilderIconInput = function()
				local selectedLabel = BuilderIconEditor.catalogPlaceholder
				if BuilderIconEditor.catalogLoading then
					selectedLabel = BuilderIconEditor.catalogLoadingLabel
				elseif BuilderIconEditor.catalogLoaded then
					const matched = findBuilderIconCatalogLabelByText(BuilderIconEditor.pendingText or "")
					if type(matched) == "string" and matched ~= "" then
						selectedLabel = matched
					end
				end
				BuilderIconEditor.selectedIconLabel = selectedLabel
				if NAgui.setDropdownValue then
					NAgui.setDropdownValue(builderIconInputLabel, selectedLabel, {
						fire = false,
					})
				end
			end

			refreshBuilderIconDropdown = function(opts)
				opts = opts or {}
				const previousInst = BuilderIconEditor.selectedInst
				const previousLabel = BuilderIconEditor.selectedLabel
				const previousDisplay = BuilderIconEditor.selectedDisplay
				const previousPath = BuilderIconEditor.selectedPath
				local keepInst = opts.keepInstance
				if keepInst == nil then
					keepInst = previousInst
				end

				local found = {}
				local entries = {}
				local entryPaths = {}
				if opts.fullScan == true then
					BuilderIconEditor.liveTargets = setmetatable({}, {
						__mode = "k",
					})
					NAmanage.ForEachDescendantYield(Services.CoreGui, function(inst)
						if isBuilderIconTarget(inst) then
							BuilderIconEditor.liveTargets[inst] = true
							Insert(found, inst)
						end
					end, {
						yieldEvery = coreCustomizerBatch,
						delayTime = 0,
						skipChildren = skipCoreGuiHiddenRoot,
					})
				else
					found = collectBuilderIconLiveTargets()
				end
				table.sort(found, function(a, b)
					const aPath = getBuilderIconPath(a)
					const bPath = getBuilderIconPath(b)
					if aPath == bPath then
						return getBuilderIconText(a) < getBuilderIconText(b)
					end
					return aPath < bPath
				end)

				local labels = {}
				const labelCount = {}
				local selectedLabel = nil
				local selectedDisplay = nil
				local selectedPath = nil
				for i = 1, #found do
					const inst = found[i]
					const path = getBuilderIconPath(inst)
					const base = makeBuilderIconLabel(inst)
					const display = makeBuilderIconDisplayLabel(inst)
					labelCount[base] = (labelCount[base] or 0) + 1
					local label = base
					if labelCount[base] > 1 then
						label = base .. " #" .. tostring(labelCount[base])
					end
					entries[label] = inst
					entryPaths[label] = path
					labels[#labels + 1] = {
						value = label,
						display = display,
						selectedDisplay = display,
						richText = true,
					}
					if inst == keepInst or (keepInst == nil and type(previousPath) == "string" and previousPath ~= "" and previousPath == path) then
						selectedLabel = label
						selectedDisplay = display
						selectedPath = path
					end
				end

				const keepMissingSelection = keepInst == nil
					and type(previousPath) == "string"
					and previousPath ~= ""
					and selectedPath == nil
					and type(previousLabel) == "string"
					and previousLabel ~= ""
					and type(previousDisplay) == "string"
					and previousDisplay ~= ""

				if keepMissingSelection then
					Insert(labels, 1, {
						value = previousLabel,
						display = previousDisplay,
						selectedDisplay = previousDisplay,
						richText = true,
					})
					selectedLabel = previousLabel
					selectedDisplay = previousDisplay
					selectedPath = previousPath
					BuilderIconEditor.selectedInst = nil
					BuilderIconEditor.selectedLabel = selectedLabel
					BuilderIconEditor.selectedDisplay = selectedDisplay
					BuilderIconEditor.selectedPath = selectedPath
				elseif #labels == 0 then
					labels = { "None" }
					entries = {}
					entryPaths = {}
					selectedLabel = "None"
					selectedDisplay = "None"
					selectedPath = nil
					BuilderIconEditor.selectedInst = nil
					BuilderIconEditor.selectedLabel = selectedLabel
					BuilderIconEditor.selectedDisplay = selectedDisplay
					BuilderIconEditor.selectedPath = selectedPath
					if opts.syncText ~= false then
						BuilderIconEditor.pendingText = ""
					end
				else
					if not selectedLabel then
						const firstOption = labels[1]
						if type(firstOption) == "table" then
							selectedLabel = firstOption.value
							selectedDisplay = firstOption.selectedDisplay or firstOption.display or selectedLabel
						else
							selectedLabel = firstOption
							selectedDisplay = firstOption
						end
						BuilderIconEditor.selectedInst = entries[selectedLabel]
						selectedPath = entryPaths[selectedLabel]
					else
						BuilderIconEditor.selectedInst = entries[selectedLabel]
						selectedPath = selectedPath or entryPaths[selectedLabel]
					end
					BuilderIconEditor.selectedLabel = selectedLabel
					BuilderIconEditor.selectedDisplay = selectedDisplay or BuilderIconEditor.selectedDisplay or selectedLabel
					BuilderIconEditor.selectedPath = selectedPath
					if opts.syncText == true or BuilderIconEditor.selectedInst ~= previousInst then
						BuilderIconEditor.pendingText = BuilderIconEditor.selectedInst and getBuilderIconText(BuilderIconEditor.selectedInst) or BuilderIconEditor.pendingText
					end
				end

				BuilderIconEditor.entries = entries
				BuilderIconEditor.entryPaths = entryPaths
				BuilderIconEditor.entryInstSet = setmetatable({}, { __mode = "k" })
				for _, inst in entries do
					if inst then
						BuilderIconEditor.entryInstSet[inst] = true
					end
				end
				if NAgui.setDropdownOptions then
					NAgui.setDropdownOptions(builderIconDropdownLabel, labels)
				end
				if NAgui.setDropdownValue then
					NAgui.setDropdownValue(builderIconDropdownLabel, BuilderIconEditor.selectedLabel, {
						fire = false,
					})
				end
				if opts.syncText ~= false or BuilderIconEditor.selectedInst ~= previousInst then
					syncBuilderIconInput()
				end
			end

			loadBuilderIconData()

			queueBuilderIconRefresh = function(opts)
				opts = opts or {}
				if BuilderIconEditor.refreshQueued then
					BuilderIconEditor.refreshNeeded = true
					return
				end
				BuilderIconEditor.refreshQueued = true
				BuilderIconEditor.refreshToken += 1
				const token = BuilderIconEditor.refreshToken
				Delay(opts.delay or 2.5, function()
					if token ~= BuilderIconEditor.refreshToken then
						return
					end
					BuilderIconEditor.refreshQueued = false
					BuilderIconEditor.refreshNeeded = false
					refreshBuilderIconDropdown({
						keepInstance = BuilderIconEditor.selectedInst,
						syncText = false,
					})
				end)
			end

			const function disconnectBuilderIconWatchers()
				BuilderIconEditor.watchersEnabled = false
				BuilderIconEditor.refreshQueued = false
				BuilderIconEditor.reapplyQueued = false
				BuilderIconEditor.refreshToken += 1
				BuilderIconEditor.reapplyToken += 1
				BuilderIconEditor.liveTargets = setmetatable({}, {
					__mode = "k",
				})
				NAlib.disconnect("BuilderIconEditorAdded")
				NAlib.disconnect("BuilderIconEditorRemoving")
			end

			NAmanage.BuilderIconEditorUnload = function()
				disconnectBuilderIconWatchers()
				restoreAppliedBuilderIconOverrides()
			end

			const function connectBuilderIconWatchers()
				if BuilderIconEditor.watchersEnabled then
					return
				end
				BuilderIconEditor.watchersEnabled = true
				NAlib.disconnect("BuilderIconEditorAdded")
				NAlib.disconnect("BuilderIconEditorRemoving")
				NAlib.connect("BuilderIconEditorAdded", NAmanage.descSub(Services.CoreGui, {
					added = function(o)
						if not isBuilderIconTarget(o) then
							return
						end
						BuilderIconEditor.liveTargets[o] = true
						const path = getBuilderIconPath(o)
						applySavedBuilderIconOverrideToInstance(o)
						if type(BuilderIconEditor.selectedPath) == "string" and BuilderIconEditor.selectedPath ~= "" and BuilderIconEditor.selectedPath == path then
							BuilderIconEditor.selectedInst = o
							BuilderIconEditor.pendingText = getBuilderIconText(o)
							syncBuilderIconInput()
						end
						queueBuilderIconRefresh()
					end,
					removing = function(o)
						BuilderIconEditor.liveTargets[o] = nil
						const removedPath = isTrackedBuilderIconTarget(o) and getBuilderIconPath(o) or nil
						if o == BuilderIconEditor.selectedInst then
							BuilderIconEditor.selectedInst = nil
							if type(removedPath) == "string" and removedPath ~= "" then
								BuilderIconEditor.selectedPath = removedPath
							end
						end
						BuilderIconEditor.originalText[o] = nil
						BuilderIconEditor.entryInstSet[o] = nil
						queueBuilderIconRefresh()
					end,
					filterAdded = function(o)
						return BuilderIconEditor.data.enabled == true and isBuilderIconCandidate(o)
					end,
					filterRemoving = function(o)
						return o and (BuilderIconEditor.liveTargets[o] == true or isTrackedBuilderIconTarget(o))
					end,
					classNames = { "TextLabel", "TextButton" },
				}))
			end

			NAgui.addSection("BuilderIcon Editor")
			NAgui.addToggle("Use Modified BuilderIcons", BuilderIconEditor.data.enabled == true, function(v)
				const enabled = v == true
				if BuilderIconEditor.data.enabled == enabled then
					return
				end
				BuilderIconEditor.data.enabled = enabled
				saveBuilderIconData()
				if enabled then
					connectBuilderIconWatchers()
					refreshBuilderIconDropdown({
						syncText = true,
						fullScan = true,
					})
					if BuilderIconEditor.catalogLoaded ~= true and BuilderIconEditor.catalogLoading ~= true then
						fetchBuilderIconCatalog({
							notify = false,
							timeout = 8,
						})
					end
					queueSavedBuilderIconReapply({
						delay = 0.05,
						refreshDropdown = true,
					})
				else
					disconnectBuilderIconWatchers()
					restoreAppliedBuilderIconOverrides()
					BuilderIconEditor.pendingText = BuilderIconEditor.selectedInst and getBuilderIconText(BuilderIconEditor.selectedInst) or BuilderIconEditor.pendingText
					syncBuilderIconInput()
					refreshBuilderIconDropdown({
						keepInstance = BuilderIconEditor.selectedInst,
						syncText = true,
					})
				end
			end)
			NAgui.addDropdown(builderIconDropdownLabel, { "None" }, "None", function(selection)
				const picked = getBuilderIconSelectionValue(selection)
				const inst = picked and BuilderIconEditor.entries[picked] or nil
				if inst and inst.Parent then
					BuilderIconEditor.selectedLabel = picked
					BuilderIconEditor.selectedDisplay = makeBuilderIconDisplayLabel(inst)
					BuilderIconEditor.selectedPath = BuilderIconEditor.entryPaths[picked] or getBuilderIconPath(inst)
					BuilderIconEditor.selectedInst = inst
					BuilderIconEditor.pendingText = getBuilderIconText(inst)
					syncBuilderIconInput()
					return
				end
				refreshBuilderIconDropdown({
					syncText = true,
				})
			end)
			NAgui.addDropdown(builderIconInputLabel, { BuilderIconEditor.catalogPlaceholder }, BuilderIconEditor.catalogPlaceholder, function(selection)
				const chosen = getBuilderIconCatalogSelectionValue(selection)
				if not chosen then
					return
				end
				const entry = BuilderIconEditor.catalogEntries[chosen]
				if type(entry) ~= "table" then
					return
				end
				const token = getBuilderIconTextTokenForEntry(entry)
				if type(token) ~= "string" or token == "" then
					DoNotif("Selected BuilderIcon has no usable text token.", 3)
					syncBuilderIconInput()
					return
				end
				BuilderIconEditor.selectedIconLabel = chosen
				BuilderIconEditor.pendingText = token
			end)
			NAgui.addButton("Apply BuilderIcon", function()
				const inst = BuilderIconEditor.selectedInst
				local path = BuilderIconEditor.selectedPath
				const hasLiveInst = inst and inst.Parent and isBuilderIconTarget(inst)
				if hasLiveInst then
					path = getBuilderIconPath(inst)
				end
				if type(path) ~= "string" or path == "" then
					refreshBuilderIconDropdown({
						syncText = false,
					})
					DoNotif("Selected BuilderIcon is no longer available.", 2)
					return
				end
				if hasLiveInst and BuilderIconEditor.originalText[inst] == nil then
					BuilderIconEditor.originalText[inst] = getBuilderIconText(inst)
				end
				const newText = tostring(BuilderIconEditor.pendingText or "")
				if hasLiveInst then
					if BuilderIconEditor.data.enabled == true then
						local ok, err = pcall(function()
							inst.Text = newText
						end)
						if not ok then
							DoNotif("Failed to apply BuilderIcon: "..tostring(err), 3)
							return
						end
					end
				end
				BuilderIconEditor.selectedPath = path
				setSavedBuilderIconOverride(path, newText)
				queueSavedBuilderIconReapply({
					delay = 0.05,
					refreshDropdown = false,
				})
				refreshBuilderIconDropdown({
					keepInstance = hasLiveInst and inst or nil,
					syncText = false,
				})
				if BuilderIconEditor.data.enabled == true then
					DoNotif("BuilderIcon updated.", 2)
				else
					DoNotif("BuilderIcon saved but not active.", 2)
				end
			end)
			NAgui.addButton("Restore BuilderIcon", function()
				const inst = BuilderIconEditor.selectedInst
				if not (inst and inst.Parent and isBuilderIconTarget(inst)) then
					refreshBuilderIconDropdown({
						syncText = false,
					})
					DoNotif("Selected BuilderIcon is no longer available.", 2)
					return
				end
				const original = BuilderIconEditor.originalText[inst]
				if type(original) ~= "string" then
					DoNotif("No saved BuilderIcon text for this entry yet.", 2)
					return
				end
				const path = getBuilderIconPath(inst)
				local ok, err = pcall(function()
					inst.Text = original
				end)
				if not ok then
					DoNotif("Failed to restore BuilderIcon: "..tostring(err), 3)
					return
				end
				clearSavedBuilderIconOverride(path)
				BuilderIconEditor.pendingText = original
				syncBuilderIconInput()
				refreshBuilderIconDropdown({
					keepInstance = inst,
					syncText = false,
				})
				DoNotif("BuilderIcon restored.", 2)
			end)
			NAgui.addButton("Clear All Saved BuilderIcons", function()
				clearAllSavedBuilderIconOverrides()
				local restoredCount = 0
				for inst, original in BuilderIconEditor.originalText do
					if type(original) == "string" and inst and inst.Parent and isBuilderIconTarget(inst) then
						pcall(function()
							inst.Text = original
						end)
						restoredCount += 1
					end
				end
				BuilderIconEditor.pendingText = BuilderIconEditor.selectedInst and getBuilderIconText(BuilderIconEditor.selectedInst) or ""
				syncBuilderIconInput()
				refreshBuilderIconDropdown({
					keepInstance = BuilderIconEditor.selectedInst,
					syncText = false,
				})
				DoNotif("Cleared saved BuilderIcon overrides ("..tostring(restoredCount)..").", 2)
			end)
			NAgui.addButton("Refresh BuilderIcon List", function()
				refreshBuilderIconDropdown({
					syncText = true,
					fullScan = true,
				})
				fetchBuilderIconCatalog({
					notify = true,
					timeout = 8,
				})
			end)

			if BuilderIconEditor.data.enabled == true then
				connectBuilderIconWatchers()
				queueSavedBuilderIconReapply({
					delay = 0.02,
					refreshDropdown = false,
				})
				Defer(function()
					if BuilderIconEditor.data.enabled == true then
						refreshBuilderIconDropdown({
							syncText = false,
							fullScan = false,
						})
					end
				end)
				fetchBuilderIconCatalog({
					notify = false,
					timeout = 8,
				})
			else
				syncBuilderIconCatalogDropdown()
				disconnectBuilderIconWatchers()
			end
		end
		local okBuilder, builderErr = pcall(initBuilderIconEditor)
		if not okBuilder then
			warn(builderErr)
		end
		if type(NAmanage.initUIEditors) == "function" then
			local okEditors, editorsErr = pcall(NAmanage.initUIEditors, Services.CoreGui, HUI)
			if not okEditors then
				warn(editorsErr)
			end
		end

	end
	end)
end
NAmanage.finalizeLoadingState = NAmanage.finalizeLoadingState or function()
	if NAStuff._loadingFinalizedOnce == true then
		NAStuff._loadingFinalizePending = false
		if type(NAmanage.queueStartupAssetPreload) == "function" then
			NAmanage.queueStartupAssetPreload()
		end
		return
	end
	if type(NAmanage.completeStartupLoading) == "function" then
		NAmanage.completeStartupLoading("ready")
	end
end

NAmanage.finalizeLoadingState()

NAmanage.NAInitCoreGuiCustomization()
NAgui.addTab(NA_TABS.TAB_USER_BUTTONS, { order = 8, textIcon = "circle-plus" })
NAgui.setTab(NA_TABS.TAB_USER_BUTTONS)

originalIO.UserBtnEditor=function()
	const editorState = {
		editAll = false,
		currentIndex = 1,
		currentId = nil,
		width = 60,
		height = 60,
		corner = 0.25,
		bgColor = Color3.fromRGB(0, 0, 0),
		textColor = Color3.fromRGB(255, 255, 255),
		lbl = "",
		hidden = false,
		locked = false,
		interactable = true,
		childIdx = 1,
		childLbl = "",
		childBg = Color3.fromRGB(0,0,0),
		childTc = Color3.fromRGB(255,255,255),
	}

	NAgui.addSection("User Buttons Loader")

	NAgui.addButton("Load User Buttons", function()
		if type(NAmanage.loadButtonIDS) == "function" then
			NAmanage.loadButtonIDS()
		end
		if type(NAmanage.RenderUserButtons) == "function" then
			NAmanage.RenderUserButtons()
		end
		if type(NAmanage.RefreshUserButtonEditor) == "function" then
			NAmanage.RefreshUserButtonEditor({ preserveSelection = true })
		end
		DoNotif("User buttons loaded", 2)
	end)

	const function collectAllIds()
		const ids = {}
		for id, data in NAUserButtons do
			if type(id) == "number" and type(data) == "table" then
				Insert(ids, id)
			end
		end
		table.sort(ids)
		return ids
	end

	const function getTargetIds()
		if editorState.editAll then
			return collectAllIds()
		end
		if type(editorState.currentId) == "number" then
			return { editorState.currentId }
		end
		return {}
	end

	const function applyToTargets(mutator, description)
		if not next(NAUserButtons) then
			return
		end

		const targets = getTargetIds()
		if #targets == 0 then
			return
		end

		local applied = 0
		for _, id in targets do
			const data = NAUserButtons[id]
			if type(data) == "table" then
				mutator(data, id)
				applied = applied + 1
			end
		end

		if applied == 0 then
			return
		end

		NAmanage.UserButtonsSave("editor apply")
		if type(NAmanage.RenderUserButtons) == "function" then
			NAmanage.RenderUserButtons()
		end

		if description then
			const suffix = (applied == 1) and " button" or " buttons"
			--DoNotif(description.." applied to "..tostring(applied)..suffix, 2)
		end
	end

	const function lblPr(def, cb)
		const sg = NAmanage.waitForScreenGui and NAmanage.waitForScreenGui(5)
		if not sg then
			return
		end

		const gui = InstanceNew("ScreenGui")
		gui.IgnoreGuiInset = true
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.Parent = sg

		const f = InstanceNew("Frame")
		f.Size = UDim2.new(0, 280, 0, 150)
		f.Position = UDim2.new(0.5, -140, 0.5, -75)
		f.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		f.BorderSizePixel = 0
		f.Parent = gui

		const u = InstanceNew("UICorner")
		u.CornerRadius = UDim.new(0, 6)
		u.Parent = f

		const t = InstanceNew("TextLabel")
		t.Size = UDim2.new(1, -20, 0, 30)
		t.Position = UDim2.new(0, 10, 0, 10)
		t.BackgroundTransparency = 1
		t.Text = "Rename UserButton Label"
		t.TextColor3 = Color3.fromRGB(255, 255, 255)
		t.Font = Enum.Font.GothamBold
		t.TextSize = 16
		t.TextWrapped = true
		t.Parent = f

		const tb = InstanceNew("TextBox")
		tb.Size = UDim2.new(1, -20, 0, 32)
		tb.Position = UDim2.new(0, 10, 0, 55)
		tb.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		tb.TextColor3 = Color3.fromRGB(255, 255, 255)
		tb.PlaceholderText = "Type new label"
		tb.Text = type(def) == "string" and def or ""
		tb.TextSize = 16
		tb.Font = Enum.Font.Gotham
		tb.ClearTextOnFocus = false
		tb.Parent = f

		const s = InstanceNew("TextButton")
		s.Size = UDim2.new(0.5, -15, 0, 30)
		s.Position = UDim2.new(0, 10, 1, -40)
		s.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
		s.Text = "Save"
		s.TextColor3 = Color3.fromRGB(255, 255, 255)
		s.Font = Enum.Font.GothamBold
		s.TextSize = 14
		s.Parent = f

		const c = InstanceNew("TextButton")
		c.Size = UDim2.new(0.5, -15, 0, 30)
		c.Position = UDim2.new(0.5, 5, 1, -40)
		c.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		c.Text = "Cancel"
		c.TextColor3 = Color3.fromRGB(255, 255, 255)
		c.Font = Enum.Font.GothamBold
		c.TextSize = 14
		c.Parent = f

		MouseButtonFix(s, function()
			local txt = tostring(tb.Text or "")
			txt = GSub(txt, "^%s+", "")
			txt = GSub(txt, "%s+$", "")
			if txt == "" then
				gui:Destroy()
				return
			end
			gui:Destroy()
			cb(txt)
		end)

		MouseButtonFix(c, function()
			gui:Destroy()
		end)

		NAgui.draggerV2(f)
	end

	NAgui.addSection("Label")

	NAgui.addInput("UserButton Label", "Type label", "", function(txt)
		editorState.lbl = tostring(txt or "")
	end)

	NAgui.addButton("Apply Label", function()
		local txt = tostring(editorState.lbl or "")
		txt = GSub(txt, "^%s+", "")
		txt = GSub(txt, "%s+$", "")
		if txt == "" then
			DoNotif("Type a label first", 2)
			return
		end
		applyToTargets(function(data)
			data.Label = txt
		end, "Label")
		updateSelectionLabel()
	end)

	local selectionInfo
	const buttonDropdownLabel = "Select Button"
	const childDropdownLabel = "Select Child"
	local refreshButtonDropdown
	local refreshChildDropdown

	const function cData()
		if type(editorState.currentId) ~= "number" then
			return
		end
		const g = NAUserButtons[editorState.currentId]
		if not (type(g) == "table" and g.Type == "group" and type(g.Children) == "table" and #g.Children > 0) then
			return
		end
		local idx = tonumber(editorState.childIdx) or 1
		if idx < 1 or idx > #g.Children then
			idx = 1
		end
		editorState.childIdx = idx
		return g, g.Children, idx, g.Children[idx]
	end

	const function cSync()
		local g, list, idx, ch = cData()
		if not ch then
			editorState.childLbl = ""
			editorState.childBg = Color3.fromRGB(0,0,0)
			editorState.childTc = Color3.fromRGB(255,255,255)
			if NAgui and NAgui.setInputValue then
				NAgui.setInputValue("Child Index", "", { force = true, fire = false })
				NAgui.setInputValue("Child Label", "", { force = true, fire = false })
			end
			if NAgui and NAgui.setColorPickerValue then
				NAgui.setColorPickerValue("Child Background", Color3.fromRGB(0,0,0), { fire = false })
				NAgui.setColorPickerValue("Child Text", Color3.fromRGB(255,255,255), { fire = false })
			end
			if refreshChildDropdown then
				refreshChildDropdown()
			end
			return
		end
		const bg = NAmanage.UserButtonColorFromTable(ch.BgColor, Color3.fromRGB(0,0,0))
		const tc = NAmanage.UserButtonColorFromTable(ch.TextColor, Color3.fromRGB(255,255,255))
		editorState.childLbl = ch.Label or ""
		editorState.childBg = bg
		editorState.childTc = tc
		if NAgui and NAgui.setInputValue then
			NAgui.setInputValue("Child Index", tostring(idx), { force = true, fire = false })
			NAgui.setInputValue("Child Label", editorState.childLbl, { force = true, fire = false })
		end
		if NAgui and NAgui.setColorPickerValue then
			NAgui.setColorPickerValue("Child Background", bg, { fire = false })
			NAgui.setColorPickerValue("Child Text", tc, { fire = false })
		end
		if refreshChildDropdown then
			refreshChildDropdown()
		end
	end

	const function updateSelectionLabel()
		if not selectionInfo then
			return
		end
		if type(editorState.currentId) ~= "number" then
			selectionInfo.Text = "Selected: None"
			editorState.lbl = ""
			editorState.childIdx = 1
			editorState.childLbl = ""
			if NAgui and NAgui.setInputValue then
				NAgui.setInputValue("UserButton Label", "", { force = true, fire = false })
			end
			cSync()
			if refreshButtonDropdown then
				refreshButtonDropdown()
			end
			return
		end

		const id = editorState.currentId
		const data = NAUserButtons[id]

		const hidden = (type(data) == "table" and data.Hidden) and true or false
		const locked = (type(data) == "table" and data.Locked) and true or false
		const interactable = not (type(data) == "table" and data.Interactable == false)

		const raw = (type(data) == "table" and type(data.Label) == "string") and data.Label or ""
		local label = raw
		if label == "" then
			label = "Button "..tostring(id)
		end

		local groupSuffix = ""
		if data.Type == "group" then
			const count = (type(data.Children) == "table") and #data.Children or 0
			groupSuffix = (" (group: %d)"):format(count)
		end

		selectionInfo.Text = ("Selected: [%d] %s%s"):format(id, label, groupSuffix)
		if refreshButtonDropdown then
			refreshButtonDropdown()
		end

		if editorState.editAll then
			if NAgui and NAgui.setInputValue then
				NAgui.setInputValue("UserButton Label", editorState.lbl or "", { force = true, fire = false })
			end
			return
		end

		editorState.lbl = raw
		if NAgui and NAgui.setInputValue then
			NAgui.setInputValue("UserButton Label", raw, { force = true, fire = false })
		end

		editorState.hidden = hidden
		editorState.locked = locked
		editorState.interactable = interactable
		if NAgui and NAgui.setToggleState then
			NAgui.setToggleState("Hide Button", hidden, { force = true, fire = false })
			NAgui.setToggleState("Lock Button", locked, { force = true, fire = false })
			NAgui.setToggleState("Toggle Interactable", interactable, { force = true, fire = false })
			NAgui.setToggleState("Side Toggle Layout", data.Type == "group" and data.GroupMode == "side" or false, { force = true, fire = false })
		end

		const w = tonumber(data and data.Width) or 60
		const h = tonumber(data and data.Height) or 60
		local cr = tonumber(data and data.CornerRadius) or 0.25
		if cr < 0 then cr = 0 end
		if cr > 1 then cr = 1 end

		const bg = NAmanage.UserButtonColorFromTable(data and data.BgColor, Color3.fromRGB(0, 0, 0))
		const tc = NAmanage.UserButtonColorFromTable(data and data.TextColor, Color3.fromRGB(255, 255, 255))

		editorState.width = w
		editorState.height = h
		editorState.corner = cr
		editorState.bgColor = bg
		editorState.textColor = tc

		if NAgui and NAgui.setSliderValue then
			NAgui.setSliderValue("Button Width", w, { fire = false })
			NAgui.setSliderValue("Button Height", h, { fire = false })
			NAgui.setSliderValue("Corner Radius", cr, { fire = false })
		end

		if NAgui and NAgui.setColorPickerValue then
			NAgui.setColorPickerValue("Background Color", bg, { fire = false })
			NAgui.setColorPickerValue("Text Color", tc, { fire = false })
		end
		cSync()
	end

	const function selectByDelta(delta)
		const ids = collectAllIds()
		if #ids == 0 then
			editorState.currentId = nil
			editorState.currentIndex = 0
			updateSelectionLabel()
			return
		end
		local idx = editorState.currentIndex
		if idx < 1 or idx > #ids then
			idx = 1
		end
		if delta ~= 0 then
			idx = ((idx - 1 + delta) % #ids) + 1
		end
		editorState.currentIndex = idx
		editorState.currentId = ids[idx]
		updateSelectionLabel()
	end

	const function selectChildByDelta(delta)
		local g, list, idx = cData()
		if not (g and list) then
			DoNotif("Select a group with children", 2)
			return
		end
		idx = ((idx - 1 + delta) % #list) + 1
		editorState.childIdx = idx
		cSync()
	end

	const function getDropdownText(selection)
		local value = selection
		if type(value) == "table" then
			value = value[1]
		end
		if type(value) ~= "string" then
			return nil
		end
		value = value:match("^%s*(.-)%s*$")
		if value == "" then
			return nil
		end
		return value
	end

	refreshButtonDropdown = function()
		const ids = collectAllIds()
		local options = {}
		local selected = "None"
		const currentId = type(editorState.currentId) == "number" and editorState.currentId or nil
		for i, id in ids do
			const data = NAUserButtons[id]
			const label = (type(data) == "table" and type(data.Label) == "string" and data.Label ~= "") and data.Label or ("Button "..tostring(id))
			local groupSuffix = ""
			if type(data) == "table" and data.Type == "group" then
				const count = (type(data.Children) == "table") and #data.Children or 0
				groupSuffix = (" (group: %d)"):format(count)
			end
			const option = ("[%d] %s%s"):format(id, label, groupSuffix)
			Insert(options, option)
			if currentId == id then
				selected = option
				editorState.currentIndex = i
			end
		end
		if #options == 0 then
			options = { "None" }
			selected = "None"
		elseif selected == "None" then
			local idx = editorState.currentIndex
			if idx < 1 or idx > #options then
				idx = 1
			end
			selected = options[idx]
		end
		if NAgui and NAgui.setDropdownOptions then
			NAgui.setDropdownOptions(buttonDropdownLabel, options)
		end
		if NAgui and NAgui.setDropdownValue then
			NAgui.setDropdownValue(buttonDropdownLabel, selected, { fire = false })
		end
	end

	refreshChildDropdown = function()
		local g, list, idx = cData()
		local options = {}
		local selected = "None"
		if g and list and #list > 0 then
			for i, child in list do
				const label = (type(child) == "table" and type(child.Label) == "string" and child.Label ~= "") and child.Label or ("Action "..tostring(i))
				const option = ("[%d] %s"):format(i, label)
				Insert(options, option)
				if i == idx then
					selected = option
				end
			end
		end
		if #options == 0 then
			options = { "None" }
			selected = "None"
		elseif selected == "None" then
			selected = options[1]
		end
		if NAgui and NAgui.setDropdownOptions then
			NAgui.setDropdownOptions(childDropdownLabel, options)
		end
		if NAgui and NAgui.setDropdownValue then
			NAgui.setDropdownValue(childDropdownLabel, selected, { fire = false })
		end
	end

	NAmanage.RefreshUserButtonEditor = function(opts)
		opts = opts or {}
		const ids = collectAllIds()
		if #ids == 0 then
			editorState.currentId = nil
			editorState.currentIndex = 0
			updateSelectionLabel()
			return 0
		end

		local selectedIndex
		if opts.preserveSelection ~= false and type(editorState.currentId) == "number" then
			for i, id in ids do
				if id == editorState.currentId then
					selectedIndex = i
					break
				end
			end
		end

		if not selectedIndex then
			selectedIndex = tonumber(editorState.currentIndex) or 1
			selectedIndex = math.clamp(math.floor(selectedIndex), 1, #ids)
			editorState.currentId = ids[selectedIndex]
		end
		editorState.currentIndex = selectedIndex
		updateSelectionLabel()
		return #ids
	end

	const function getChildPickerColor(label, fallback)
		const reg = NAgui and NAgui._colorPickerRegistry
		const entry = reg and reg[label]
		if entry and entry.get then
			local ok, col = pcall(entry.get)
			if ok and typeof(col) == "Color3" then
				return col
			end
		end
		return fallback
	end

	const function currentChildColors()
		const bg = getChildPickerColor("Child Background", editorState.childBg or Color3.fromRGB(0,0,0))
		const tc = getChildPickerColor("Child Text", editorState.childTc or Color3.fromRGB(255,255,255))
		editorState.childBg = bg
		editorState.childTc = tc
		return bg, tc
	end

	const function applyChildUpdates()
		local g, list, idx, ch = cData()
		if not ch then
			return
		end
		local label = tostring(editorState.childLbl or "")
		label = GSub(label, "^%s+", "")
		label = GSub(label, "%s+$", "")
		if label == "" then
			label = ch.Label or ("Action "..idx)
		end
		local bg, tc = currentChildColors()
		list[idx].Label = label
		list[idx].BgColor = NAmanage.UserButtonColorToTable(bg)
		list[idx].TextColor = NAmanage.UserButtonColorToTable(tc)
		NAmanage.UserButtonsSave("edit group child")
		if type(NAmanage.RenderUserButtons) == "function" then
			NAmanage.RenderUserButtons()
		end
		cSync()
		return true
	end

	NAgui.addSection("Selection")

	NAgui.addToggle("Edit All User Buttons", false, function(value)
		editorState.editAll = value and true or false
	end)

	selectionInfo = NAgui.addInfo("Selected Button", "Selected: None")
	NAgui.addDropdown(buttonDropdownLabel, { "None" }, "None", function(selection)
		const selected = getDropdownText(selection)
		if not selected or Lower(selected) == "none" then
			return
		end
		const id = tonumber(Match(selected, "^%[(%d+)%]"))
		if not id or type(NAUserButtons[id]) ~= "table" then
			if refreshButtonDropdown then
				refreshButtonDropdown()
			end
			return
		end
		const ids = collectAllIds()
		for idx, currentId in ids do
			if currentId == id then
				editorState.currentIndex = idx
				break
			end
		end
		editorState.currentId = id
		updateSelectionLabel()
	end)
	if type(NAmanage.RefreshUserButtonEditor) == "function" then
		NAmanage.RefreshUserButtonEditor({ preserveSelection = true })
	else
		selectByDelta(0)
		if refreshButtonDropdown then
			refreshButtonDropdown()
		end
	end

	NAgui.addButton("Delete Button", function()
		if not next(NAUserButtons) then
			DoNotif("No user buttons to delete", 2)
			return
		end

		const targets = getTargetIds()
		if #targets == 0 then
			DoNotif("No selected button to delete", 2)
			return
		end

		local deleted = 0
		for _, id in targets do
			if NAUserButtons[id] ~= nil then
				NAUserButtons[id] = nil
				originalIO.clearUserButtonState(id)
				deleted = deleted + 1
			end
		end

		if deleted == 0 then
			DoNotif("No user buttons were deleted", 2)
			return
		end

		NAmanage.UserButtonsSave("editor delete")
		if type(NAmanage.RenderUserButtons) == "function" then
			NAmanage.RenderUserButtons()
		end

		editorState.currentId = nil
		editorState.currentIndex = 0
		updateSelectionLabel()

		const suffix = (deleted == 1) and " button" or " buttons"
		DoNotif("Deleted "..tostring(deleted)..suffix, 2)
	end)

	NAgui.addSection("Grouping")

	NAgui.addToggle("Side Toggle Layout", false, function(state)
		const mode = state and "side" or "dropdown"
		applyToTargets(function(data)
			if data.Type == "group" then
				data.GroupMode = mode
			end
		end, "Group mode")
	end)

	NAgui.addButton("Ungroup Selected", function()
		if type(editorState.currentId) ~= "number" then
			DoNotif("Select a group to ungroup", 2)
			return
		end
		const data = NAUserButtons[editorState.currentId]
		if not (type(data) == "table" and data.Type == "group") then
			DoNotif("Selected item is not a group", 2)
			return
		end
		local ok, msg = NAmanage.UserButtons_Ungroup(editorState.currentId)
		if ok then
			editorState.currentId = nil
			editorState.currentIndex = 0
			if type(NAmanage.RenderUserButtons) == "function" then
				NAmanage.RenderUserButtons()
			end
			updateSelectionLabel()
			DoNotif(msg or "Ungrouped", 2)
		else
			DoNotif(msg or "Failed to ungroup", 3)
		end
	end)

	NAgui.addSection("Button State")

	NAgui.addToggle("Hide Button", false, function(state)
		editorState.hidden = state and true or false
		applyToTargets(function(data)
			data.Hidden = editorState.hidden or nil
		end, "Visibility")
	end)

	NAgui.addSection("Group Children")
	NAgui.addDropdown(childDropdownLabel, { "None" }, "None", function(selection)
		const selected = getDropdownText(selection)
		if not selected or Lower(selected) == "none" then
			return
		end
		const idx = tonumber(Match(selected, "^%[(%d+)%]"))
		const g = type(editorState.currentId) == "number" and NAUserButtons[editorState.currentId] or nil
		if not (idx and type(g) == "table" and g.Type == "group" and type(g.Children) == "table" and g.Children[idx]) then
			if refreshChildDropdown then
				refreshChildDropdown()
			end
			return
		end
		editorState.childIdx = idx
		cSync()
	end)
	if refreshChildDropdown then
		refreshChildDropdown()
	end

	NAgui.addInput("Child Index", "Number in group", "", function(txt)
		editorState.childIdx = tonumber(txt) or editorState.childIdx or 1
		cSync()
	end)

	NAgui.addInput("Child Label", "Type child label", "", function(txt)
		editorState.childLbl = tostring(txt or "")
		applyChildUpdates()
	end)

	NAgui.addColorPicker("Child Background", editorState.childBg, function(color)
		if typeof(color) ~= "Color3" then
			return
		end
		editorState.childBg = color
		applyChildUpdates()
	end)

	NAgui.addColorPicker("Child Text", editorState.childTc, function(color)
		if typeof(color) ~= "Color3" then
			return
		end
		editorState.childTc = color
		applyChildUpdates()
	end)

	NAgui.addToggle("Lock Button", false, function(state)
		editorState.locked = state and true or false
		applyToTargets(function(data)
			data.Locked = editorState.locked or nil
		end, "Lock")
	end)

	NAgui.addToggle("Toggle Interactable", true, function(state)
		editorState.interactable = state and true or false
		applyToTargets(function(data)
			if editorState.interactable then
				data.Interactable = nil
			else
				data.Interactable = false
			end
		end, "Interactable")
	end)

	NAgui.addSection("Appearance")

	NAgui.addSlider("Button Width", 20, 500, editorState.width, 2, " px", function(value)
		editorState.width = value
		applyToTargets(function(data)
			data.Width = math.floor(value + 0.5)
		end)
	end)

	NAgui.addSlider("Button Height", 20, 500, editorState.height, 2, " px", function(value)
		editorState.height = value
		applyToTargets(function(data)
			data.Height = math.floor(value + 0.5)
		end)
	end)

	NAgui.addSlider("Corner Radius", 0, 1, editorState.corner, 0.05, "", function(value)
		editorState.corner = value
		applyToTargets(function(data)
			data.CornerRadius = value
		end)
	end)

	NAgui.addColorPicker("Background Color", editorState.bgColor, function(color)
		if typeof(color) ~= "Color3" then
			return
		end
		editorState.bgColor = color
		const stored = NAmanage.UserButtonColorToTable(color)
		applyToTargets(function(data)
			data.BgColor = stored
		end)
	end)

	NAgui.addColorPicker("Text Color", editorState.textColor, function(color)
		if typeof(color) ~= "Color3" then
			return
		end
		editorState.textColor = color
		const stored = NAmanage.UserButtonColorToTable(color)
		applyToTargets(function(data)
			data.TextColor = stored
		end)
	end)

	NAgui.addButton("Reset Appearance Overrides", function()
		applyToTargets(function(data)
			data.Width = nil
			data.Height = nil
			data.BgColor = nil
			data.TextColor = nil
			data.CornerRadius = nil
		end, "Appearance reset")
	end)
	updateSelectionLabel()
end
originalIO.UserBtnEditor()

NAStuff.joinLeaveWarned = false
function NAmanage.jlSave()
	NAmanage.jlCfg = NAmanage.jlNorm(NAmanage.jlCfg)
	NAmanage.logApply()
	if FileSupport then
		local okEncode, encoded = pcall(function()
			return Services.HttpService:JSONEncode(NAmanage.jlCfg)
		end)
		if not okEncode or type(encoded) ~= "string" then
			DebugNotif("Failed to encode logging settings: "..tostring(encoded))
			return false
		end

		local okWrite, writeErr
		if type(NAmanage.safeWriteJsonFileWithRecovery) == "function" then
			okWrite, writeErr = NAmanage.safeWriteJsonFileWithRecovery(NAfiles.NAJOINLEAVE, encoded, {
				tempPath = NAfiles.NAJOINLEAVE..".tmp";
				backupPath = NAmanage.BackupPath(NAfiles.NAJOINLEAVE);
			})
		else
			okWrite, writeErr = NAmanage.safeWriteFile(NAfiles.NAJOINLEAVE, encoded)
		end
		if not okWrite then
			DebugNotif("Failed to save logging settings: "..tostring(writeErr))
			return false
		end
		return true
	elseif not NAStuff.joinLeaveWarned then
		NAStuff.joinLeaveWarned = true
		DebugNotif("Logging settings will reset after this session (no file support detected).")
	end
	return false
end

NAgui.addTab(NA_TABS.TAB_LOGGING, { order = 9, textIcon = "list-bulleted" })
NAgui.setTab(NA_TABS.TAB_LOGGING)

NAgui.addSection("Join/Leave Logging")

NAgui.addToggle("Log Player Joins", NAmanage.jlCfg.JoinLog, function(v)
	NAmanage.jlCfg.JoinLog = v
	NAmanage.jlSave()
	DoNotif("Join logging "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Log Player Leaves", NAmanage.jlCfg.LeaveLog, function(v)
	NAmanage.jlCfg.LeaveLog = v
	NAmanage.jlSave()
	DoNotif("Leave logging "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Notify If Followed Into", NAmanage.jlCfg.NotifyFollowed == true, function(v)
	NAmanage.jlCfg.NotifyFollowed = v and true or false
	NAmanage.jlSave()
	DoNotif("Followed-into notification "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Save Join/Leave Logs", NAmanage.jlCfg.SaveLog, function(v)
	NAmanage.jlCfg.SaveLog = v
	NAmanage.jlSave()
	DoNotif("Join/Leave log saving has been "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Include User IDs In Join/Leave Logs", NAmanage.jlCfg.JoinLeaveShowUserIds == true, function(v)
	NAmanage.jlCfg.JoinLeaveShowUserIds = v and true or false
	NAmanage.jlSave()
	DoNotif("Join/leave user IDs "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addSection("Chat Logging")

NAgui.addToggle("Log Chat Messages", NAmanage.jlCfg.ChatLog, function(v)
	NAmanage.jlCfg.ChatLog = v
	NAmanage.jlSave()
	DoNotif("Chat logging "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Save Chat Logs", NAmanage.jlCfg.SaveChatLog, function(v)
	NAmanage.jlCfg.SaveChatLog = v
	NAmanage.jlSave()
	DoNotif("Chat log saving has been "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Show Chat Timestamps", NAmanage.jlCfg.ChatShowTimestamps ~= false, function(v)
	NAmanage.jlCfg.ChatShowTimestamps = v and true or false
	NAmanage.jlSave()
	DoNotif("Chat timestamps "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Use Display Names In Chat Log", NAmanage.jlCfg.ChatUseDisplayNames ~= false, function(v)
	NAmanage.jlCfg.ChatUseDisplayNames = v and true or false
	NAmanage.jlSave()
	DoNotif("Display names in chat log "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Include User IDs In Chat Log", NAmanage.jlCfg.ChatShowUserIds == true, function(v)
	NAmanage.jlCfg.ChatShowUserIds = v and true or false
	NAmanage.jlSave()
	DoNotif("Chat log user IDs "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Log Your Own Chat Messages", NAmanage.jlCfg.ChatLogLocalPlayer ~= false, function(v)
	NAmanage.jlCfg.ChatLogLocalPlayer = v and true or false
	NAmanage.jlSave()
	DoNotif("Own chat logging "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addSlider("On-Screen Chat Buffer", 20, 500, tonumber(NAmanage.jlCfg.ChatMaxMessages) or 200, 10, " messages", function(v)
	NAmanage.jlCfg.ChatMaxMessages = math.floor(tonumber(v) or 200)
	if NAStuff.ChatLogState then
		NAStuff.ChatLogState.maxMessages = NAmanage.jlCfg.ChatMaxMessages
		const entries = NAStuff.ChatLogState.entries
		if type(entries) == "table" then
			while #entries > NAStuff.ChatLogState.maxMessages do
				const old = table.remove(entries, 1)
				if old and old.Parent then
					old:Destroy()
				end
			end
		end
	end
	NAmanage.jlSave()
end)

NAgui.addSection("Saved Log Format")

NAgui.addToggle("Include Game/Server Info In Saved Logs", NAmanage.jlCfg.LogIncludeGameInfo ~= false, function(v)
	NAmanage.jlCfg.LogIncludeGameInfo = v and true or false
	NAmanage.jlSave()
	DoNotif("Saved log metadata "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addSection("Notification Preferences")

NAgui.addToggle("Show Welcome Notification", NAmanage.jlCfg.WelcomeNotif ~= false, function(v)
	NAmanage.jlCfg.WelcomeNotif = v and true or false
	NAmanage.jlSave()
	DoNotif("Welcome notification "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Supported Game Alerts", NAmanage.jlCfg.SupportedGameNotif ~= false, function(v)
	NAmanage.jlCfg.SupportedGameNotif = v and true or false
	NAmanage.jlSave()
	DoNotif("Supported game alerts "..(v and "enabled" or "disabled"), 2)
	if v then
		SpawnCall(function()
			NAmanage.NotifySupportedGameScripts({ force = true })
		end)
	end
end)

NAgui.addToggle("Show Keybind Prefix Reminder", NAmanage.jlCfg.KeybindNotif ~= false, function(v)
	NAmanage.jlCfg.KeybindNotif = v and true or false
	NAmanage.jlSave()
	DoNotif("Keybind prefix reminder "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Show Plugin Load Summary", NAmanage.jlCfg.PluginNotif ~= false, function(v)
	NAmanage.jlCfg.PluginNotif = v and true or false
	NAmanage.jlSave()
	DoNotif("Plugin load summary "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addToggle("Show Intro Text Label", NAmanage.jlCfg.IconLabel ~= false, function(v)
	NAmanage.jlCfg.IconLabel = v and true or false
	NAmanage.jlSave()
	DoNotif("Intro text label "..(v and "enabled" or "disabled"), 2)
end)

NAgui.addSection("Other Logging")

NAgui.addToggle("Log Physics Errors", NAmanage.jlCfg.PhysicsLog, function(v)
	NAmanage.jlCfg.PhysicsLog = v
	NAmanage.jlSave()
	DoNotif("Physics error logging "..(v and "enabled" or "disabled"), 2)
end)

if type(NAmanage.RegisterToggleAutoSync) == "function" then
	local loggingToggleGetters = {
		["Log Player Joins"] = function() return NAmanage.jlCfg.JoinLog == true end;
		["Log Player Leaves"] = function() return NAmanage.jlCfg.LeaveLog == true end;
		["Notify If Followed Into"] = function() return NAmanage.jlCfg.NotifyFollowed == true end;
		["Save Join/Leave Logs"] = function() return NAmanage.jlCfg.SaveLog == true end;
		["Include User IDs In Join/Leave Logs"] = function() return NAmanage.jlCfg.JoinLeaveShowUserIds == true end;
		["Log Chat Messages"] = function() return NAmanage.jlCfg.ChatLog ~= false end;
		["Save Chat Logs"] = function() return NAmanage.jlCfg.SaveChatLog == true end;
		["Show Chat Timestamps"] = function() return NAmanage.jlCfg.ChatShowTimestamps ~= false end;
		["Use Display Names In Chat Log"] = function() return NAmanage.jlCfg.ChatUseDisplayNames ~= false end;
		["Include User IDs In Chat Log"] = function() return NAmanage.jlCfg.ChatShowUserIds == true end;
		["Log Your Own Chat Messages"] = function() return NAmanage.jlCfg.ChatLogLocalPlayer ~= false end;
		["Include Game/Server Info In Saved Logs"] = function() return NAmanage.jlCfg.LogIncludeGameInfo ~= false end;
		["Show Welcome Notification"] = function() return NAmanage.jlCfg.WelcomeNotif ~= false end;
		["Supported Game Alerts"] = function() return NAmanage.jlCfg.SupportedGameNotif ~= false end;
		["Show Keybind Prefix Reminder"] = function() return NAmanage.jlCfg.KeybindNotif ~= false end;
		["Show Plugin Load Summary"] = function() return NAmanage.jlCfg.PluginNotif ~= false end;
		["Show Intro Text Label"] = function() return NAmanage.jlCfg.IconLabel ~= false end;
		["Log Physics Errors"] = function() return NAmanage.jlCfg.PhysicsLog == true end;
	}
	for label, getter in loggingToggleGetters do
		NAmanage.RegisterToggleAutoSync(label, getter)
	end
end

NAgui.addSection("Log Maintenance")

NAgui.addButton("Clear Join/Leave Log File", function()
	if not FileSupport then
		DoNotif("File operations not supported by this executor.", 2)
		return
	end
	local ok, msg = originalIO.safeDeleteFile(NAfiles.NAJOINLEAVELOG)
	DoNotif(ok and "Join/Leave log cleared." or ("Failed to clear: "..tostring(msg)), 2.5)
end)

NAgui.addButton("Clear Chat Log File", function()
	if not FileSupport then
		DoNotif("File operations not supported by this executor.", 2)
		return
	end
	local ok, msg = originalIO.safeDeleteFile(NAfiles.NACHATLOGS)
	DoNotif(ok and "Chat log cleared." or ("Failed to clear: "..tostring(msg)), 2.5)
end)


NAmanage.EnsureESPSettingsLoadedForUI = function(timeout)
	const state = NAmanage.ESPSettingsState
	if type(state) ~= "table" then
		return false
	end
	if state.loaded == true then
		return true
	end
	const deadline = os.clock() + math.max(0.1, tonumber(timeout) or 1.5)
	while state.loading == true and os.clock() < deadline do
		Wait()
	end
	if state.loaded == true then
		return true
	end
	if state.loading == true or type(NAmanage.LoadESPSettings) ~= "function" then
		return false
	end
	local ok, loaded = pcall(NAmanage.LoadESPSettings, { reason = "hydrate ESP settings UI" })
	return ok and loaded ~= false and state.loaded == true
end

NAmanage.EnsureESPSettingsLoadedForUI(1.5)

NAgui.addTab(NA_TABS.TAB_ESP, { order = 7, textIcon = "crosshairs" })
NAgui.setTab(NA_TABS.TAB_ESP)

NAgui.isListActive=function(list)
	return type(list) == "table" and next(list) ~= nil
end

NAgui.trimText=function(str)
	return (str or ""):match("^%s*(.-)%s*$")
end

const function addPartESPColorPicker(label, key, defaultColor, refreshFn)
	const startColor = NAmanage.GetPartESPColor(key, defaultColor)
	NAgui.addColorPicker(label, startColor, function(color)
		if typeof(color) ~= "Color3" then
			return
		end
		NAStuff[key] = color
		if type(refreshFn) == "function" then
			refreshFn(color)
		end
		NAmanage.SaveESPSettings()
		NAmanage.PartESP_UpdateTexts(true)
	end)
end

NAgui.addSection("Visuals & Color")
NAgui.addInfo("Drawing API Warning", "Drawing API may break with Vulkan enabled by a bootstrapper");

(function()
	local supportInfo
	const function drawingSupportText(refresh)
		const hasLib = NAgui.getDrawingLibrary() ~= nil
		const sq = NAmanage.DrawingObjectSupported("Square", refresh)
		const ln = NAmanage.DrawingObjectSupported("Line", refresh)
		const tx = NAmanage.DrawingObjectSupported("Text", refresh)
		const tr = NAmanage.DrawingObjectSupported("Triangle", refresh)
		return Format("Lib:%s | Square:%s | Line:%s | Text:%s | Triangle:%s", hasLib and "yes" or "no", sq and "yes" or "no", ln and "yes" or "no", tx and "yes" or "no", tr and "yes" or "no")
	end
	supportInfo = NAgui.addInfo("Drawing API Support", drawingSupportText(false), {
		minTextSize = 8;
		autoShrink = true;
	})
	NAgui.addButton("Refresh Drawing API Support", function()
		if type(NAmanage._drawingObjectSupport) == "table" then
			for key in NAmanage._drawingObjectSupport do
				NAmanage._drawingObjectSupport[key] = nil
			end
		end
		if supportInfo then
			supportInfo.Text = drawingSupportText(true)
		end
		DoNotif("Drawing API support refreshed.", 2)
	end)
	NAgui.addButton("Clear Drawing Cache + Rebuild ESP", function()
		if type(cleardrawcache) == "function" then
			pcall(cleardrawcache)
		end
		if type(NAmanage._drawingObjectSupport) == "table" then
			for key in NAmanage._drawingObjectSupport do
				NAmanage._drawingObjectSupport[key] = nil
			end
		end
		NAmanage.ESP_RebuildVisuals()
		NAmanage.PartESP_RebuildVisuals()
		if supportInfo then
			supportInfo.Text = drawingSupportText(true)
		end
		DoNotif("Drawing ESP rebuilt.", 2)
	end)
end)()

const espRenderOptions = NAgui.getESPRenderModeOptions(true)
const partEspRenderOptions = NAgui.getESPRenderModeOptions(false)
const npcEspRenderOptions = NAgui.getNPCESPRenderModeOptions()
NAStuff.ESP_RenderMode = NAgui.sanitizeESPRenderMode(NAStuff.ESP_RenderMode, "Highlight")
NAStuff.ESP_PartRenderMode = NAgui.sanitizeESPRenderMode(NAStuff.ESP_PartRenderMode, "BoxHandleAdornment")
if NAStuff.ESP_PartRenderMode == "Character Box" then NAStuff.ESP_PartRenderMode = "BoxHandleAdornment" end
NAStuff.NPC_ESP_RenderMode = NAgui.sanitizeNPCESPRenderMode(NAStuff.NPC_ESP_RenderMode)
NAStuff.ESP_DrawingBoxStyle = NAgui.sanitizeESPDrawingBoxStyle(NAStuff.ESP_DrawingBoxStyle)
NAStuff.ESP_DrawingPartBoxStyle = NAgui.sanitizeESPDrawingBoxStyle(NAStuff.ESP_DrawingPartBoxStyle)
NAStuff.ESP_DrawingTracerOrigin = NAgui.sanitizeESPDrawingTracerOrigin(NAStuff.ESP_DrawingTracerOrigin)
NAStuff.ESP_DrawingTracerTarget = NAgui.sanitizeESPDrawingTracerTarget(NAStuff.ESP_DrawingTracerTarget)
NAStuff.ESP_DrawingTextFont = NAgui.sanitizeDrawingTextFont(NAStuff.ESP_DrawingTextFont)

NAgui.addDropdown("ESP Render Mode", espRenderOptions, NAStuff.ESP_RenderMode, function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const mode = NAgui.sanitizeESPRenderMode(picked, NAStuff.ESP_RenderMode)
	if mode == NAStuff.ESP_RenderMode then
		return
	end
	NAStuff.ESP_RenderMode = mode
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addDropdown("Part ESP Render Mode", partEspRenderOptions, NAStuff.ESP_PartRenderMode, function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const mode = NAgui.sanitizeESPRenderMode(picked, NAStuff.ESP_PartRenderMode)
	if mode == NAStuff.ESP_PartRenderMode then
		return
	end
	NAStuff.ESP_PartRenderMode = mode
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addDropdown("NPC ESP Render Mode", npcEspRenderOptions, NAStuff.NPC_ESP_RenderMode, function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const mode = NAgui.sanitizeNPCESPRenderMode(picked)
	if mode == NAStuff.NPC_ESP_RenderMode then
		return
	end
	NAStuff.NPC_ESP_RenderMode = mode
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addToggle("Use Custom ESP Color", NAStuff.ESP_UseCustomColor == true, function(state)
	NAStuff.ESP_UseCustomColor = state
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addColorPicker("Custom ESP Color", NAStuff.ESP_CustomColor or Color3.new(1, 1, 1), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.ESP_CustomColor = color
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addToggle("ESP Color By Team", (NAStuff.ESP_ColorByTeam ~= false), function(state)
	NAStuff.ESP_ColorByTeam = state
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("ESP Ignore Team", NAStuff.ESP_IgnoreTeam == true, function(state)
	NAStuff.ESP_IgnoreTeam = state == true
	NAmanage.SaveESPSettings()
	if NAmanage.ESP_RefreshPlayerTeamFilters then
		NAmanage.ESP_RefreshPlayerTeamFilters()
	end
end)

NAgui.addInput("ESP Team Prefix", "empty = any team", tostring(NAStuff.ESP_TargetTeam or ""), function(text)
	NAStuff.ESP_TargetTeam = tostring(text or ""):match("^%s*(.-)%s*$") or ""
	NAmanage.SaveESPSettings()
	if NAmanage.ESP_RefreshPlayerTeamFilters then
		NAmanage.ESP_RefreshPlayerTeamFilters()
	end
end)

NAgui.addSlider("Player ESP Transparency", 0, 1, NAgui.sanitizeTransparency(NAStuff.ESP_Transparency or 0.7), 0.05, "", function(v)
	const alpha = NAgui.sanitizeTransparency(v)
	NAStuff.ESP_Transparency = alpha
	for _, data in espCONS do
		if data.highlight then
			data.highlight.FillTransparency = alpha
		end
		if data.drawingBox then
			pcall(function()
				data.drawingBox.Transparency = NAgui.toDrawingTransparency(alpha)
			end)
		end
		for _, box in data.boxTable do
			if box then box.Transparency = alpha end
		end
	end
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Part ESP Transparency", 0, 1, NAgui.sanitizeTransparency(NAStuff.ESP_PartTransparency or 0.45), 0.05, "", function(v)
	const alpha = NAgui.sanitizeTransparency(v)
	NAStuff.ESP_PartTransparency = alpha
	NAmanage.PartESP_UpdateTexts(true)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Highlight Outline Transparency", 0, 1, NAgui.sanitizeTransparency(NAStuff.ESP_OutlineTransparency or 0), 0.05, "", function(v)
	const outline = NAgui.sanitizeTransparency(v)
	NAStuff.ESP_OutlineTransparency = outline
	for _, data in espCONS do
		if data and data.highlight then
			data.highlight.OutlineTransparency = outline
		end
	end
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSection("Player Drawing API")

NAgui.addDropdown("Drawing Box Style", NAgui.getESPDrawingBoxStyleOptions(), NAStuff.ESP_DrawingBoxStyle, function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const style = NAgui.sanitizeESPDrawingBoxStyle(picked)
	if style == NAStuff.ESP_DrawingBoxStyle then
		return
	end
	NAStuff.ESP_DrawingBoxStyle = style
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addSlider("Drawing Box Thickness", 1, 6, math.clamp(tonumber(NAStuff.ESP_DrawingBoxThickness) or 1, 1, 6), 1, " px", function(v)
	NAStuff.ESP_DrawingBoxThickness = math.clamp(tonumber(v) or 1, 1, 6)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addToggle("Drawing Filled Boxes", NAStuff.ESP_DrawingFilledBoxes == true, function(state)
	NAStuff.ESP_DrawingFilledBoxes = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addToggle("Drawing Box Outline", NAStuff.ESP_DrawingBoxOutline ~= false, function(state)
	NAStuff.ESP_DrawingBoxOutline = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addSlider("Drawing Outline Thickness", 1, 10, math.clamp(tonumber(NAStuff.ESP_DrawingBoxOutlineThickness) or 3, 1, 10), 1, " px", function(v)
	NAStuff.ESP_DrawingBoxOutlineThickness = math.clamp(tonumber(v) or 3, 1, 10)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addSlider("Drawing Corner Length", 0.05, 0.5, math.clamp(tonumber(NAStuff.ESP_DrawingCornerScale) or 0.25, 0.05, 0.5), 0.01, " scale", function(v)
	NAStuff.ESP_DrawingCornerScale = math.clamp(tonumber(v) or 0.25, 0.05, 0.5)
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Drawing Text Outline", NAStuff.ESP_DrawingTextOutline ~= false, function(state)
	NAStuff.ESP_DrawingTextOutline = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
end)

NAgui.addToggle("Drawing Text Centered", NAStuff.ESP_DrawingTextCentered ~= false, function(state)
	NAStuff.ESP_DrawingTextCentered = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
end)

NAgui.addSlider("Drawing Text Transparency", 0, 1, math.clamp(tonumber(NAStuff.ESP_DrawingTextTransparency) or 0, 0, 1), 0.05, "", function(v)
	NAStuff.ESP_DrawingTextTransparency = math.clamp(tonumber(v) or 0, 0, 1)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
end)

NAgui.addDropdown("Drawing Text Font", NAgui.getDrawingTextFontOptions(), NAgui.sanitizeDrawingTextFont(NAStuff.ESP_DrawingTextFont), function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	NAStuff.ESP_DrawingTextFont = NAgui.sanitizeDrawingTextFont(picked)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Drawing Tracers", NAStuff.ESP_DrawingTracerEnabled == true, function(state)
	NAStuff.ESP_DrawingTracerEnabled = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addDropdown("Tracer Origin", NAgui.getESPDrawingTracerOriginOptions(), NAStuff.ESP_DrawingTracerOrigin, function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const origin = NAgui.sanitizeESPDrawingTracerOrigin(picked)
	if origin == NAStuff.ESP_DrawingTracerOrigin then
		return
	end
	NAStuff.ESP_DrawingTracerOrigin = origin
	NAmanage.SaveESPSettings()
end)

NAgui.addDropdown("Tracer Target", NAgui.getESPDrawingTracerTargetOptions(), NAgui.sanitizeESPDrawingTracerTarget(NAStuff.ESP_DrawingTracerTarget), function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const target = NAgui.sanitizeESPDrawingTracerTarget(picked)
	if target == NAStuff.ESP_DrawingTracerTarget then
		return
	end
	NAStuff.ESP_DrawingTracerTarget = target
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Tracer Outline", NAStuff.ESP_DrawingTracerOutline ~= false, function(state)
	NAStuff.ESP_DrawingTracerOutline = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addSlider("Tracer Thickness", 1, 6, math.clamp(tonumber(NAStuff.ESP_DrawingTracerThickness) or 1, 1, 6), 1, " px", function(v)
	NAStuff.ESP_DrawingTracerThickness = math.clamp(tonumber(v) or 1, 1, 6)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_RebuildVisuals()
end)

NAgui.addSection("Part Drawing API")

NAgui.addDropdown("Part Drawing Box Style", NAgui.getESPDrawingBoxStyleOptions(), NAgui.sanitizeESPDrawingBoxStyle(NAStuff.ESP_DrawingPartBoxStyle), function(selection)
	const picked = type(selection) == "table" and selection[1] or selection
	const style = NAgui.sanitizeESPDrawingBoxStyle(picked)
	if style == NAgui.sanitizeESPDrawingBoxStyle(NAStuff.ESP_DrawingPartBoxStyle) then
		return
	end
	NAStuff.ESP_DrawingPartBoxStyle = style
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_RebuildVisuals()
end)

NAgui.addSlider("Part Drawing Box Thickness", 1, 6, math.clamp(tonumber(NAStuff.ESP_DrawingPartBoxThickness) or 1, 1, 6), 1, " px", function(v)
	NAStuff.ESP_DrawingPartBoxThickness = math.clamp(tonumber(v) or 1, 1, 6)
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_RebuildVisuals()
end)

NAgui.addToggle("Part Drawing Filled Boxes", NAStuff.ESP_DrawingPartFilledBoxes == true, function(state)
	NAStuff.ESP_DrawingPartFilledBoxes = state == true
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_RebuildVisuals()
end)

NAgui.addToggle("Part Drawing Box Outline", NAStuff.ESP_DrawingPartBoxOutline ~= false, function(state)
	NAStuff.ESP_DrawingPartBoxOutline = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_RebuildVisuals()
end)

NAgui.addSlider("Part Drawing Outline Thickness", 1, 10, math.clamp(tonumber(NAStuff.ESP_DrawingPartBoxOutlineThickness) or 3, 1, 10), 1, " px", function(v)
	NAStuff.ESP_DrawingPartBoxOutlineThickness = math.clamp(tonumber(v) or 3, 1, 10)
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_RebuildVisuals()
end)

NAgui.addSlider("Part Drawing Corner Length", 0.05, 0.5, math.clamp(tonumber(NAStuff.ESP_DrawingPartCornerScale) or 0.25, 0.05, 0.5), 0.01, " scale", function(v)
	NAStuff.ESP_DrawingPartCornerScale = math.clamp(tonumber(v) or 0.25, 0.05, 0.5)
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Part Drawing Text Outline", NAStuff.ESP_DrawingPartTextOutline ~= false, function(state)
	NAStuff.ESP_DrawingPartTextOutline = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Part Drawing Text Centered", NAStuff.ESP_DrawingPartTextCentered ~= false, function(state)
	NAStuff.ESP_DrawingPartTextCentered = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Part Drawing Text Transparency", 0, 1, math.clamp(tonumber(NAStuff.ESP_DrawingPartTextTransparency) or 0, 0, 1), 0.05, "", function(v)
	NAStuff.ESP_DrawingPartTextTransparency = math.clamp(tonumber(v) or 0, 0, 1)
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Part Drawing Queue Batch", 1, 512, math.clamp(math.floor(tonumber(NAStuff.ESP_DrawingPartQueuePerStep) or 64), 1, 512), 1, " items", function(v)
	NAStuff.ESP_DrawingPartQueuePerStep = math.clamp(math.floor(tonumber(v) or 64), 1, 512)
	NAmanage.SaveESPSettings()
end)

NAgui.addSection("Visibility & Performance")
NAgui.addInfo("ESP Distance Note", "Set a distance slider to 0 to remove that limit.")

NAgui.addSlider("ESP Box Distance", 0, 2000, NAStuff.ESP_BoxMaxDistance or 120, 5, " studs", function(v)
	NAStuff.ESP_BoxMaxDistance = v
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("ESP Label Distance", 0, 5000, NAStuff.ESP_LabelMaxDistance or 1000, 25, " studs", function(v)
	NAStuff.ESP_LabelMaxDistance = v
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("ESP Update Batch Size", 1, 256, math.clamp(math.floor(tonumber(NAStuff.ESP_MaxPerStep) or 24), 1, 256), 1, " models", function(v)
	NAStuff.ESP_MaxPerStep = math.clamp(math.floor(tonumber(v) or 24), 1, 256)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Drawing ESP Update Batch", 16, 512, math.clamp(math.floor(tonumber(NAStuff.ESP_DrawingMaxPerStep) or 64), 16, 512), 1, " models", function(v)
	NAStuff.ESP_DrawingMaxPerStep = math.clamp(math.floor(tonumber(v) or 64), 16, 512)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Part ESP Update Batch", 1, 512, math.clamp(math.floor(tonumber(NAStuff.ESP_PartUpdatePerStep) or 48), 1, 512), 1, " parts", function(v)
	NAStuff.ESP_PartUpdatePerStep = math.clamp(math.floor(tonumber(v) or 48), 1, 512)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Part ESP Max Active", 50, 5000, math.clamp(math.floor(tonumber(NAStuff.ESP_PartMaxActive) or 450), 50, 5000), 10, " visuals", function(v)
	NAStuff.ESP_PartMaxActive = math.clamp(math.floor(tonumber(v) or 450), 50, 5000)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Part ESP Sweep Interval", 1, 30, math.clamp(tonumber(NAStuff.ESP_PartSweepInterval) or 4, 1, 30), 0.25, "s", function(v)
	NAStuff.ESP_PartSweepInterval = math.clamp(tonumber(v) or 4, 0.75, 30)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Part ESP Name Safety Sweep", 5, 60, math.clamp(tonumber(NAStuff.ESP_PartNameSweepInterval) or 18, 5, 60), 1, "s", function(v)
	NAStuff.ESP_PartNameSweepInterval = math.clamp(tonumber(v) or 18, 5, 60)
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("ESP Raycast Occlusion", NAStuff.ESP_OcclusionEnabled == true, function(state)
	NAStuff.ESP_OcclusionEnabled = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Affects Player ESP", NAStuff.ESP_OcclusionIncludePlayers == true, function(state)
	NAStuff.ESP_OcclusionIncludePlayers = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addToggle("Occlusion Affects NPC ESP", NAStuff.ESP_OcclusionIncludeNPCs == true, function(state)
	NAStuff.ESP_OcclusionIncludeNPCs = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addToggle("Occlusion Affects Part ESP", NAStuff.ESP_OcclusionIncludeParts == true, function(state)
	NAStuff.ESP_OcclusionIncludeParts = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Hides Player/NPC Labels", NAStuff.ESP_OcclusionHideLabels == true, function(state)
	NAStuff.ESP_OcclusionHideLabels = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Hides Part Labels", NAStuff.ESP_OcclusionHidePartLabels == true, function(state)
	NAStuff.ESP_OcclusionHidePartLabels = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Hides Tracers", NAStuff.ESP_OcclusionHideTracers == true, function(state)
	NAStuff.ESP_OcclusionHideTracers = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addToggle("Occlusion Dims Boxes", NAStuff.ESP_OcclusionDimBoxes == true, function(state)
	NAStuff.ESP_OcclusionDimBoxes = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Dims Labels", NAStuff.ESP_OcclusionDimLabels == true, function(state)
	NAStuff.ESP_OcclusionDimLabels = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Ignores Transparent", NAStuff.ESP_OcclusionIgnoreTransparent == true, function(state)
	NAStuff.ESP_OcclusionIgnoreTransparent = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Transparent Ignore Threshold", 0, 1, math.clamp(tonumber(NAStuff.ESP_OcclusionTransparentThreshold) or 0.85, 0, 1), 0.05, "", function(v)
	NAStuff.ESP_OcclusionTransparentThreshold = math.clamp(tonumber(v) or 0.85, 0, 1)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Ignores Non-Collidable", NAStuff.ESP_OcclusionIgnoreNonCollidable == true, function(state)
	NAStuff.ESP_OcclusionIgnoreNonCollidable = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Occlusion Ignores Same Model", NAStuff.ESP_OcclusionIgnoreSameModel == true, function(state)
	NAStuff.ESP_OcclusionIgnoreSameModel = state == true
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addColorPicker("Occluded ESP Color", NAStuff.ESP_OcclusionColor or Color3.fromRGB(130, 130, 130), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.ESP_OcclusionColor = color
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Occlusion Dim Amount", 0, 1, math.clamp(tonumber(NAStuff.ESP_OcclusionDimAmount) or 0.55, 0, 1), 0.05, "", function(v)
	NAStuff.ESP_OcclusionDimAmount = math.clamp(tonumber(v) or 0.55, 0, 1)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Occlusion Update Interval", 0.05, 1, math.clamp(tonumber(NAStuff.ESP_OcclusionUpdateInterval) or 0.25, 0.05, 1), 0.05, " s", function(v)
	NAStuff.ESP_OcclusionUpdateInterval = math.clamp(tonumber(v) or 0.25, 0.05, 1)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addSlider("Occlusion Ray Batch", 1, 128, math.clamp(math.floor(tonumber(NAStuff.ESP_OcclusionMaxPerStep) or 12), 1, 128), 1, " rays", function(v)
	NAStuff.ESP_OcclusionMaxPerStep = math.clamp(math.floor(tonumber(v) or 12), 1, 128)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addSlider("Occlusion Hit Probe Limit", 1, 20, math.clamp(math.floor(tonumber(NAStuff.ESP_OcclusionHitProbeLimit) or 4), 1, 20), 1, " hits", function(v)
	NAStuff.ESP_OcclusionHitProbeLimit = math.clamp(math.floor(tonumber(v) or 4), 1, 20)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSlider("Occlusion Max Distance", 0, 10000, math.clamp(tonumber(NAStuff.ESP_OcclusionMaxDistance) or 1500, 0, 10000), 50, " studs", function(v)
	NAStuff.ESP_OcclusionMaxDistance = math.clamp(tonumber(v) or 1500, 0, 10000)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ClearOcclusionCache()
end)

NAgui.addSection("Label Content")

NAgui.addToggle("Show Name In Label", (NAStuff.ESP_ShowName ~= false), function(state)
	NAStuff.ESP_ShowName = state
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Show Health In Label", (NAStuff.ESP_ShowHealth ~= false), function(state)
	NAStuff.ESP_ShowHealth = state
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Show Team In Label", (NAStuff.ESP_ShowTeamText ~= false), function(state)
	NAStuff.ESP_ShowTeamText = state
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Show Distance In Label", (NAStuff.ESP_ShowDistance ~= false), function(state)
	NAStuff.ESP_ShowDistance = state
	NAmanage.SaveESPSettings()
end)

for _, field in {
	{ "Show Account Age (days) In Label", "ESP_ShowAccountAge" };
	{ "Show Account Creation Date In Label", "ESP_ShowCreatedDate" };
	{ "Show User ID In Label", "ESP_ShowUserId" };
	{ "Show Rig Type In Label", "ESP_ShowRigType" };
	{ "Show Walk Speed In Label", "ESP_ShowWalkSpeed" };
	{ "Show Movement Speed In Label", "ESP_ShowMoveSpeed" };
	{ "Show Jump Power/Height In Label", "ESP_ShowJump" };
	{ "Show Equipped Tool In Label", "ESP_ShowTool" };
} do
	const key = field[2]
	NAgui.addToggle(field[1], NAStuff[key] == true, function(state)
		NAStuff[key] = state == true
		NAmanage.SaveESPSettings()
		for _, data in espCONS do
			if data.isNPC ~= true then data.next = 0 end
		end
	end)
end

NAgui.addSection("Label Appearance")

NAgui.addSlider("Label Text Size", 8, 72, NAgui.sanitizeLabelSize(NAStuff.ESP_LabelTextSize), 1, " px", function(v)
	const size = NAgui.sanitizeLabelSize(v)
	NAStuff.ESP_LabelTextSize = size
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
end)

NAgui.addToggle("Label Text Scaled", NAStuff.ESP_LabelTextScaled, function(state)
	NAStuff.ESP_LabelTextScaled = state
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
end)

NAgui.addSlider("Label Stroke Transparency", 0, 1, math.clamp(tonumber(NAStuff.ESP_LabelStrokeTransparency) or 0.5, 0, 1), 0.05, "", function(v)
	NAStuff.ESP_LabelStrokeTransparency = math.clamp(tonumber(v) or 0.5, 0, 1)
	NAmanage.SaveESPSettings()
	NAmanage.ESP_ApplyLabelStyles()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addSection("Player ESP Locator Arrows")

NAgui.addToggle("Player ESP Locator Arrows", NAStuff.ESP_PlayerLocatorEnabled == true, function(state)
	NAmanage.ESP_SetPlayerLocatorEnabled(state)
end)

NAgui.addSlider("Player Locator Size", 12, 128, math.clamp(tonumber(NAStuff.ESP_PlayerLocatorSize) or 26, 12, 128), 1, " px", function(v)
	NAStuff.ESP_PlayerLocatorSize = math.clamp(tonumber(v) or 26, 12, 128)
	NAmanage.ESP_PlayerLocatorApplyFlags()
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Player Locator Show Text", NAStuff.ESP_PlayerLocatorShowText == true, function(state)
	NAmanage.ESP_SetPlayerLocatorShowText(state)
end)

NAgui.addSlider("Player Locator Text Size", 10, 48, math.clamp(tonumber(NAStuff.ESP_PlayerLocatorTextSize) or 14, 10, 48), 1, " px", function(v)
	NAStuff.ESP_PlayerLocatorTextSize = math.clamp(tonumber(v) or 14, 10, 48)
	NAmanage.ESP_PlayerLocatorApplyFlags()
	NAmanage.SaveESPSettings()
end)

NAgui.addSection("Waypoint ESP")

NAgui.addToggle("Waypoint ESP", (NAmanage.WaypointESPGetState and NAmanage.WaypointESPGetState().enabled == true) or false, function(state)
	if state then
		NAmanage.WaypointESPSetEnabled(true)
	else
		NAmanage.WaypointESPSetEnabled(false)
	end
end)
NAmanage.RegisterToggleAutoSync("Waypoint ESP", function()
	return NAmanage.WaypointESPGetState and NAmanage.WaypointESPGetState().enabled == true
end)

NAgui.addToggle("Waypoint ESP Box", NAStuff.WaypointESP_ShowBox == true, function(state)
	NAStuff.WaypointESP_ShowBox = state == true
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addToggle("Waypoint ESP Name Text", NAStuff.WaypointESP_ShowName ~= false, function(state)
	NAStuff.WaypointESP_ShowName = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addToggle("Waypoint ESP Distance Text", NAStuff.WaypointESP_ShowDistance ~= false, function(state)
	NAStuff.WaypointESP_ShowDistance = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addToggle("Waypoint ESP BuilderIcon", NAStuff.WaypointESP_ShowIcon ~= false, function(state)
	NAStuff.WaypointESP_ShowIcon = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addToggle("Waypoint ESP Highlight", NAStuff.WaypointESP_ShowHighlight ~= false, function(state)
	NAStuff.WaypointESP_ShowHighlight = state ~= false
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addToggle("Waypoint Path Nodes", NAStuff.WaypointPath_ShowNodes ~= false, function(state)
	NAStuff.WaypointPath_ShowNodes = state ~= false
	NAmanage.SaveESPSettings()
	if NAStuff.WaypointPath_ShowNodes ~= false then
		NAmanage.WaypointPathRedraw()
	else
		NAmanage.WaypointPathDestroy(false)
	end
end)

NAgui.addToggle("Waypoint Path Node Text", NAStuff.WaypointPath_ShowText == true, function(state)
	NAStuff.WaypointPath_ShowText = state == true
	NAmanage.SaveESPSettings()
	if type(NAmanage.WaypointPathApplyTextVisibility) == "function" then
		NAmanage.WaypointPathApplyTextVisibility()
	end
end)

NAgui.addSlider("Loop Path Tween Speed", 1, 500, math.clamp(tonumber(NAStuff.WaypointPath_TweenSpeed) or 24, 1, 500), 1, " studs/s", function(v)
	NAStuff.WaypointPath_TweenSpeed = math.clamp(tonumber(v) or 24, 1, 500)
	NAmanage.SaveESPSettings()
end)

NAgui.addSlider("Loop Path TP Delay", 0, 10, math.clamp(tonumber(NAStuff.WaypointPath_TeleportDelay) or 0.25, 0, 10), 0.05, " s", function(v)
	NAStuff.WaypointPath_TeleportDelay = math.clamp(tonumber(v) or 0.25, 0, 10)
	NAmanage.SaveESPSettings()
end)

NAgui.addColorPicker("Waypoint ESP Color", NAStuff.WaypointESP_Color or Color3.fromRGB(75, 155, 255), function(color)
	if typeof(color) ~= "Color3" then
		return
	end
	NAStuff.WaypointESP_Color = color
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addSlider("Waypoint Icon Size", 16, 96, math.clamp(tonumber(NAStuff.WaypointESP_IconSize) or 42, 16, 96), 1, " px", function(v)
	NAStuff.WaypointESP_IconSize = math.clamp(math.floor((tonumber(v) or 42) + 0.5), 16, 96)
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addSlider("Waypoint Text Size", 10, 48, math.clamp(tonumber(NAStuff.WaypointESP_TextSize) or 18, 10, 48), 1, " px", function(v)
	NAStuff.WaypointESP_TextSize = math.clamp(math.floor((tonumber(v) or 18) + 0.5), 10, 48)
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addSlider("Waypoint ESP Distance", 50, 100000, math.clamp(tonumber(NAStuff.WaypointESP_MaxDistance) or 100000, 50, 100000), 50, " studs", function(v)
	NAStuff.WaypointESP_MaxDistance = math.clamp(tonumber(v) or 100000, 50, 100000)
	NAmanage.SaveESPSettings()
	NAmanage.WaypointESPApplyOptions()
end)

NAgui.addSection("Part ESP")

NAgui.addToggle("Show Part ESP Text", (NAStuff.ESP_ShowPartText ~= false), function(state)
	NAStuff.ESP_ShowPartText = state
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_UpdateTexts(true)
end)

NAgui.addToggle("Show Part Distance", (NAStuff.ESP_ShowPartDistance == true), function(state)
	NAStuff.ESP_ShowPartDistance = state
	NAmanage.SaveESPSettings()
	NAmanage.PartESP_UpdateTexts(true)
end)

addPartESPColorPicker("Part ESP Name Color", "ESP_PartColor_Name", Color3.fromRGB(255, 255, 255), function(color)
	NAmanage.RecolorNameESPEntries(color)
end)
addPartESPColorPicker("Folder ESP Color", "ESP_PartColor_Folder", Color3.fromRGB(255, 220, 0), function(color)
	NAmanage.RecolorFolderESPEntries(color)
end)
addPartESPColorPicker("Model ESP Color", "ESP_PartColor_Model", Color3.fromRGB(0, 200, 255), function(color)
	NAmanage.RecolorModelESPEntries(color)
end)
addPartESPColorPicker("Touch ESP Color", "ESP_PartColor_Touch", Color3.fromRGB(255, 0, 0), function(color)
	NAmanage.RecolorPartESPList(NAStuff.touchESPList, color)
end)
addPartESPColorPicker("Proximity ESP Color", "ESP_PartColor_Proximity", Color3.fromRGB(0, 0, 255), function(color)
	NAmanage.RecolorPartESPList(NAStuff.proximityESPList, color)
end)
addPartESPColorPicker("Click ESP Color", "ESP_PartColor_Click", Color3.fromRGB(255, 165, 0), function(color)
	NAmanage.RecolorPartESPList(NAStuff.clickESPList, color)
end)
addPartESPColorPicker("Item ESP Color", "ESP_PartColor_Item", Color3.fromRGB(90, 255, 135), function(color)
	if NAStuff.itemESPEnabled == true then
		NAmanage.ItemESPRefresh(true)
	else
		NAmanage.RecolorPartESPList(NAStuff.itemESPList, color)
	end
end)
addPartESPColorPicker("Seat ESP Color", "ESP_PartColor_Seat", Color3.fromRGB(0, 255, 0), function(color)
	NAmanage.RecolorPartESPList(NAStuff.siteESPList, color)
end)
addPartESPColorPicker("Vehicle Seat ESP Color", "ESP_PartColor_VehicleSeat", Color3.fromRGB(255, 0, 255), function(color)
	NAmanage.RecolorPartESPList(NAStuff.vehicleSiteESPList, color)
end)
addPartESPColorPicker("Unanchored ESP Color", "ESP_PartColor_Unanchored", Color3.fromRGB(255, 220, 0), function(color)
	NAmanage.RecolorPartESPList(NAStuff.unanchoredESPList, color)
end)
addPartESPColorPicker("Collidable ESP Color", "ESP_PartColor_CollisionTrue", Color3.fromRGB(0, 200, 255), function(color)
	NAmanage.RecolorPartESPList(NAStuff.collisiontrueESPList, color)
end)
addPartESPColorPicker("Non-Collidable ESP Color", "ESP_PartColor_CollisionFalse", Color3.fromRGB(255, 120, 120), function(color)
	NAmanage.RecolorPartESPList(NAStuff.collisionfalseESPList, color)
end)
addPartESPColorPicker("Property ESP Color", "ESP_PartColor_Property", Color3.fromRGB(190, 120, 255), function(color)
	NAmanage.RecolorPartESPList(NAStuff.propertyESPList, color)
end)

NAgui.addSection("Part ESP Locator Arrows")

NAgui.addToggle("ESP Locator Arrows", NAStuff.ESP_LocatorEnabled == true, function(state)
	NAmanage.ESP_SetLocatorEnabled(state)
end)

NAgui.addSlider("Locator Size", 12, 128, math.clamp(tonumber(NAStuff.ESP_LocatorSize) or 26, 12, 128), 1, " px", function(v)
	NAStuff.ESP_LocatorSize = math.clamp(tonumber(v) or 26, 12, 128)
	NAmanage.ESP_LocatorApplyFlags()
	NAmanage.SaveESPSettings()
end)

NAgui.addToggle("Locator Show Text", NAStuff.ESP_LocatorShowText == true, function(state)
	NAmanage.ESP_SetLocatorShowText(state)
end)

NAgui.addSlider("Locator Text Size", 10, 48, math.clamp(tonumber(NAStuff.ESP_LocatorTextSize) or 14, 10, 48), 1, " px", function(v)
	NAStuff.ESP_LocatorTextSize = math.clamp(tonumber(v) or 14, 10, 48)
	NAmanage.ESP_LocatorApplyFlags()
	NAmanage.SaveESPSettings()
end)

NAgui.addSection("Interactable ESP (touchesp/proximityesp/clickesp)")

NAgui.addToggle("Touch ESP", NAgui.isListActive(NAStuff.touchESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"touchesp"})
		else
			cmd.run({"untouchesp"})
		end
	end)
end)

NAgui.addToggle("Proximity Prompt ESP", NAgui.isListActive(NAStuff.proximityESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"proximityesp"})
		else
			cmd.run({"unproximityesp"})
		end
	end)
end)

NAgui.addToggle("Click Detector ESP", NAgui.isListActive(NAStuff.clickESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"clickesp"})
		else
			cmd.run({"unclickesp"})
		end
	end)
end)

NAgui.addToggle("Item ESP", NAStuff.itemESPEnabled == true or NAgui.isListActive(NAStuff.itemESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"itemesp"})
		else
			cmd.run({"unitemesp"})
		end
	end)
end)

NAgui.addSection("Seat ESP")

NAgui.addToggle("Seat ESP", NAgui.isListActive(NAStuff.siteESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"sitesp"})
		else
			cmd.run({"unsitesp"})
		end
	end)
end)

NAgui.addToggle("Vehicle Seat ESP", NAgui.isListActive(NAStuff.vehicleSiteESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"vehiclesitesp"})
		else
			cmd.run({"unvehiclesitesp"})
		end
	end)
end)

NAgui.addSection("Physics ESP")

NAgui.addToggle("Unanchored Parts ESP", NAgui.isListActive(NAStuff.unanchoredESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"unanchored"})
		else
			cmd.run({"ununanchored"})
		end
	end)
end)

NAgui.addToggle("Collidable Parts ESP", NAgui.isListActive(NAStuff.collisiontrueESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"collisionesp"})
		else
			cmd.run({"uncollisionesp"})
		end
	end)
end)

NAgui.addToggle("Non-Collidable Parts ESP", NAgui.isListActive(NAStuff.collisionfalseESPList), function(state)
	SpawnCall(function()
		if state then
			cmd.run({"nocollisionesp"})
		else
			cmd.run({"unnocollisionesp"})
		end
	end)
end)

NAgui.addSection("Part Filters")

NAgui.addInput("Shape", "Block/Ball/Cylinder/Wedge/CornerWedge", NAStuff.ESP_LastShapeESP, function(text)
	NAStuff.ESP_LastShapeESP = text
end)

NAgui.addButton("Apply Shape ESP", function()
	const rawShape = NAgui.trimText(NAStuff.ESP_LastShapeESP)
	if rawShape == "" then
		SpawnCall(function() cmd.run({"shapeesp"}) end)
		return
	end
	const shapeName = NAmanage.PropertyESP_ResolvePartShape(rawShape)
	if not shapeName then
		DoNotif("No matching shape for: "..rawShape, 3)
		return
	end
	NAStuff.ESP_LastShapeESP = shapeName
	SpawnCall(function() cmd.run({"shapeesp", shapeName}) end)
end)

NAgui.addButton("Clear Shape ESP", function()
	SpawnCall(function() cmd.run({"unshapeesp"}) end)
end)

NAgui.addInput("Property Finder", "Shape Block / Shape=Block", NAStuff.ESP_LastPropertyESP, function(text)
	NAStuff.ESP_LastPropertyESP = text
end)

NAgui.addButton("Apply Property ESP", function()
	const rawInput = NAgui.trimText(NAStuff.ESP_LastPropertyESP)
	if rawInput == "" then
		DoNotif("Enter a property and value before using propertyesp.", 2)
		return
	end
	SpawnCall(function() cmd.run({"propertyesp", rawInput}) end)
end)

NAgui.addButton("Clear Property ESP", function()
	SpawnCall(function() cmd.run({"unpropertyesp"}) end)
end)

NAgui.addInput("Exact Part Name", "Exact part name (partesp)", NAStuff.ESP_LastExactPart, function(text)
	NAStuff.ESP_LastExactPart = text
end)

NAgui.addButton("Apply Exact Part ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastExactPart)
	if name == "" then
		DoNotif("Enter an exact part name before using partesp.", 2)
		return
	end
	SpawnCall(function() cmd.run({"pesp", name}) end)
end)

NAgui.addButton("Clear Exact Part ESP", function()
	SpawnCall(function() cmd.run({"unpesp"}) end)
end)

NAgui.addInput("Partial Part Name", "Partial part name (pespfind)", NAStuff.ESP_LastPartialPart, function(text)
	NAStuff.ESP_LastPartialPart = text
end)

NAgui.addButton("Apply Partial Part ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastPartialPart)
	if name == "" then
		DoNotif("Enter a partial part name before using pespfind.", 2)
		return
	end
	SpawnCall(function() cmd.run({"pespfind", name}) end)
end)

NAgui.addButton("Clear Partial Part ESP", function()
	SpawnCall(function() cmd.run({"unpespfind"}) end)
end)

NAgui.addSection("Folder ESP")

NAgui.addToggle("Highlight Folder ESP By Models", (NAStuff.ESP_FolderMode == "models"), function(state)
	NAStuff.ESP_FolderMode = state and "models" or "parts"
	NAmanage.SaveESPSettings()
	DoNotif("Folder ESP will highlight by "..(state and "models" or "parts")..".", 2)
	if NAmanage.FolderESP_RefreshActive then
		NAmanage.FolderESP_RefreshActive()
	end
end)

NAgui.addInput("Folder Name", "Folder name to highlight", NAStuff.ESP_LastFolderName, function(text)
	NAStuff.ESP_LastFolderName = text
end)

NAgui.addButton("Apply Folder ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastFolderName)
	if name == "" then
		DoNotif("Enter a folder name before using folderesp.", 2)
		return
	end
	SpawnCall(function() cmd.run({"folderesp", name}) end)
end)

NAgui.addButton("Clear Folder ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastFolderName)
	SpawnCall(function()
		if name ~= "" then
			cmd.run({"unfolderesp", name})
		else
			cmd.run({"unfolderesp"})
		end
	end)
end)

NAgui.addSection("Model ESP")

NAgui.addToggle("Highlight Model ESP By Models", (NAStuff.ESP_ModelMode == "models"), function(state)
	NAStuff.ESP_ModelMode = state and "models" or "parts"
	NAmanage.SaveESPSettings()
	DoNotif("Model ESP will highlight by "..(state and "models" or "parts")..".", 2)
	if NAmanage.ModelESP_RefreshActive then
		NAmanage.ModelESP_RefreshActive()
	end
end)

NAgui.addInput("Model Name", "Model name to highlight", NAStuff.ESP_LastModelName, function(text)
	NAStuff.ESP_LastModelName = text
end)

NAgui.addButton("Apply Model ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastModelName)
	if name == "" then
		DoNotif("Enter a model name before using modelesp.", 2)
		return
	end
	SpawnCall(function() cmd.run({"modelesp", name}) end)
end)

NAgui.addButton("Clear Model ESP", function()
	const name = NAgui.trimText(NAStuff.ESP_LastModelName)
	SpawnCall(function()
		if name ~= "" then
			cmd.run({"unmodelesp", name})
		else
			cmd.run({"unmodelesp"})
		end
	end)
end)

NAgui.addTab(NA_TABS.TAB_CHAT, { order = 6, textIcon = "speech-bubble-align-center" })
NAgui.setTab(NA_TABS.TAB_CHAT)

do
	const function tblToC3(t)
		if typeof(t) == "Color3" then return t end
		const r = (t and (t.R or t[1])) or 255
		const g = (t and (t.G or t[2])) or 255
		const b = (t and (t.B or t[3])) or 255
		return Color3.fromRGB(r, g, b)
	end
	const function c3ToTbl(c)
		return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end
	const function dropdownValue(selection, fallback)
		if type(selection) == "table" then
			selection = selection[1]
		end
		if selection == nil then
			return fallback
		end
		return tostring(selection)
	end
	const function saveApplyChat()
		NAmanage.SaveTextChatSettings()
		NAmanage.ApplyTextChatSettings()
	end
	const function updateBubbleLocalOffset(index, value)
		const bubbles = NAStuff.ChatSettings.bubbles
		local current = bubbles.localPlayerStudsOffset
		if type(current) ~= "table" then
			current = {0,0,0}
			bubbles.localPlayerStudsOffset = current
		end
		current[index] = tonumber(value) or 0
		saveApplyChat()
	end
	const bubbleOffsetDefault = NAStuff.ChatSettings.bubbles.localPlayerStudsOffset or {}
	const chatChannelDropdownLabel = "Target Chat Channel"
	const function getTextChatChannelOptions()
		if NAmanage.GetTextChatChannelOptions then
			return NAmanage.GetTextChatChannelOptions()
		end
		return { "Keep Default" }
	end

	NAgui.addSection("Text Chat")
	NAgui.addToggle("Enable Custom Chat Styling", NAStuff.ChatSettings.customEnabled, function(v)
		const wasEnabled = NAStuff.ChatSettings.customEnabled == true
		NAStuff.ChatSettings.customEnabled = v

		if wasEnabled and not v then
			originalIO.backupChatSection("bubbles")
			if not originalIO.assignChatSectionFromTemplate("bubbles") then
				originalIO.restoreChatSectionFromBackup("bubbles")
			end
		elseif v and not wasEnabled then
			if not originalIO.restoreChatSectionFromBackup("bubbles") and type(NAStuff.ChatSettings.bubbles) ~= "table" then
				originalIO.assignChatSectionFromTemplate("bubbles")
			end
		end

		NAmanage.SaveTextChatSettings()
		NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addButton("Reset Custom Chat Settings", function()
		local ok, err = pcall(function()
			const template = NAStuff.ChatSettingsTemplate
			if type(template) ~= "table" then
				error("Chat default settings unavailable.")
			end

			local current = NAStuff.ChatSettings
			const preserveCustom = (current and current.customEnabled) or false
			const preserveCoreChat = (current and current.coreGuiChat ~= nil) and current.coreGuiChat or true
			const preserveCoreChatLoop = (current and current.coreGuiChatLoop == true)
			const templateCopy = originalIO.deepCopyTable(template)

			if type(current) ~= "table" then
				current = {}
				NAStuff.ChatSettings = current
			end

			for key in current do
				current[key] = nil
			end
			for key, value in templateCopy do
				current[key] = value
			end

			NAStuff.ChatSettingsCustomBackup = nil
			current.customEnabled = preserveCustom
			current.coreGuiChat = preserveCoreChat
			current.coreGuiChatLoop = preserveCoreChatLoop

			NAStuff.ChatCustomizationActive = nil
			NAmanage.SaveTextChatSettings()
			NAmanage.ApplyTextChatSettings()
		end)

		if ok then
			DoNotif("Chat style options reset to defaults.", 2)
		else
			warn("[NA] Reset Custom Chat Settings failed:", err)
			DoNotif("Failed to reset chat settings. Check console for details.", 3)
		end
	end)

	NAgui.addToggle("Enable Chat (CoreGui)", NAStuff.ChatSettings.coreGuiChat, function(v)
		NAStuff.ChatSettings.coreGuiChat = v
		NAStuff.ChatSettingsDirty = true
		NAmanage.SaveTextChatSettings()
		NAmanage.ApplyTextChatSettings(true)
	end)

	NAgui.addToggle("Loop Chat CoreGui Apply", NAStuff.ChatSettings.coreGuiChatLoop == true, function(v)
		NAStuff.ChatSettings.coreGuiChatLoop = v == true
		NAStuff.ChatSettingsDirty = true
		NAmanage.SaveTextChatSettings()
		NAmanage.ApplyTextChatSettings(true)
	end)

	NAgui.addSection("Chat Window")
	NAgui.addToggle("Window Enabled", NAStuff.ChatSettings.window.enabled, function(v)
		NAStuff.ChatSettings.window.enabled = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addInput("Window Font Asset", "rbxasset://fonts/families/BuilderSans.json", NAStuff.ChatSettings.window.font or "", function(text)
		NAStuff.ChatSettings.window.font = tostring(text or ""); saveApplyChat()
	end)
	NAgui.addSlider("Window Width Scale", 0.5, 2, tonumber(NAStuff.ChatSettings.window.widthScale) or 1, 0.05, "", function(v)
		NAStuff.ChatSettings.window.widthScale = v; saveApplyChat()
	end)
	NAgui.addSlider("Window Height Scale", 0.5, 2, tonumber(NAStuff.ChatSettings.window.heightScale) or 1, 0.05, "", function(v)
		NAStuff.ChatSettings.window.heightScale = v; saveApplyChat()
	end)
	NAgui.addDropdown("Window Horizontal Alignment", { "Left", "Center", "Right" }, tostring(NAStuff.ChatSettings.window.horizontalAlignment or "Left"), function(selection)
		NAStuff.ChatSettings.window.horizontalAlignment = dropdownValue(selection, "Left"); saveApplyChat()
	end)
	NAgui.addDropdown("Window Vertical Alignment", { "Top", "Center", "Bottom" }, tostring(NAStuff.ChatSettings.window.verticalAlignment or "Top"), function(selection)
		NAStuff.ChatSettings.window.verticalAlignment = dropdownValue(selection, "Top"); saveApplyChat()
	end)
	NAgui.addSlider("Text Size (Window)", 5, 50, NAStuff.ChatSettings.window.textSize, 1, " px", function(v)
		NAStuff.ChatSettings.window.textSize = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Text Color", tblToC3(NAStuff.ChatSettings.window.textColor), function(c)
		NAStuff.ChatSettings.window.textColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Text Transparency (Window)", 0, 1, NAStuff.ChatSettings.window.textTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.window.textTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Text Stroke Color", tblToC3(NAStuff.ChatSettings.window.strokeColor), function(c)
		NAStuff.ChatSettings.window.strokeColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Text Stroke Transparency", 0, 1, NAStuff.ChatSettings.window.strokeTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.window.strokeTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Window Background", tblToC3(NAStuff.ChatSettings.window.backgroundColor), function(c)
		NAStuff.ChatSettings.window.backgroundColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Window Background Transparency", 0, 1, NAStuff.ChatSettings.window.backgroundTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.window.backgroundTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)

	NAgui.addSection("Channel Tabs")
	NAgui.addToggle("Tabs Enabled", NAStuff.ChatSettings.tabs.enabled, function(v)
		NAStuff.ChatSettings.tabs.enabled = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addInput("Tabs Font Asset", "rbxasset://fonts/families/BuilderSans.json", NAStuff.ChatSettings.tabs.font or "", function(text)
		NAStuff.ChatSettings.tabs.font = tostring(text or ""); saveApplyChat()
	end)
	NAgui.addSlider("Text Size (Tabs)", 5, 50, NAStuff.ChatSettings.tabs.textSize, 1, " px", function(v)
		NAStuff.ChatSettings.tabs.textSize = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Tab Background", tblToC3(NAStuff.ChatSettings.tabs.backgroundColor), function(c)
		NAStuff.ChatSettings.tabs.backgroundColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Background Transparency (Tabs)", 0, 1, NAStuff.ChatSettings.tabs.backgroundTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.tabs.backgroundTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Tab Hover Background", tblToC3(NAStuff.ChatSettings.tabs.hoverBackgroundColor), function(c)
		NAStuff.ChatSettings.tabs.hoverBackgroundColor = c3ToTbl(c); saveApplyChat()
	end)
	NAgui.addSlider("Text Transparency (Tabs)", 0, 1, NAStuff.ChatSettings.tabs.textTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.tabs.textTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Text Color (Tabs)", tblToC3(NAStuff.ChatSettings.tabs.textColor), function(c)
		NAStuff.ChatSettings.tabs.textColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Selected Text Color", tblToC3(NAStuff.ChatSettings.tabs.selectedTextColor), function(c)
		NAStuff.ChatSettings.tabs.selectedTextColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Unselected Text Color", tblToC3(NAStuff.ChatSettings.tabs.unselectedTextColor), function(c)
		NAStuff.ChatSettings.tabs.unselectedTextColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Text Stroke Color (Tabs)", tblToC3(NAStuff.ChatSettings.tabs.strokeColor), function(c)
		NAStuff.ChatSettings.tabs.strokeColor = c3ToTbl(c); saveApplyChat()
	end)
	NAgui.addSlider("Text Stroke Transparency (Tabs)", 0, 1, tonumber(NAStuff.ChatSettings.tabs.strokeTransparency) or 0.5, 0.05, "", function(v)
		NAStuff.ChatSettings.tabs.strokeTransparency = v; saveApplyChat()
	end)

	NAgui.addSection("Chat Input")
	NAgui.addToggle("Input Enabled", NAStuff.ChatSettings.input.enabled, function(v)
		NAStuff.ChatSettings.input.enabled = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addInput("Input Font Asset", "rbxasset://fonts/families/BuilderSans.json", NAStuff.ChatSettings.input.font or "", function(text)
		NAStuff.ChatSettings.input.font = tostring(text or ""); saveApplyChat()
	end)
	NAgui.addToggle("Autocomplete", NAStuff.ChatSettings.input.autocomplete, function(v)
		NAStuff.ChatSettings.input.autocomplete = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addToggle("Target #RBXGeneral", NAStuff.ChatSettings.input.targetGeneral, function(v)
		NAStuff.ChatSettings.input.targetGeneral = v
		if v then
			NAStuff.ChatSettings.input.targetChannel = "RBXGeneral"
		elseif NAStuff.ChatSettings.input.targetChannel == "RBXGeneral" then
			NAStuff.ChatSettings.input.targetChannel = ""
		end
		saveApplyChat()
	end)
	NAgui.addDropdown(chatChannelDropdownLabel, getTextChatChannelOptions(), (type(NAStuff.ChatSettings.input.targetChannel) == "string" and NAStuff.ChatSettings.input.targetChannel ~= "") and NAStuff.ChatSettings.input.targetChannel or (NAStuff.ChatSettings.input.targetGeneral and "RBXGeneral" or "Keep Default"), function(selection)
		const channelName = dropdownValue(selection, "Keep Default")
		if channelName == "Keep Default" then
			NAStuff.ChatSettings.input.targetChannel = ""
			NAStuff.ChatSettings.input.targetGeneral = false
		else
			NAStuff.ChatSettings.input.targetChannel = channelName
			NAStuff.ChatSettings.input.targetGeneral = (channelName == "RBXGeneral")
		end
		saveApplyChat()
	end)
	NAgui.addSlider("Text Size (Input)", 5, 25, NAStuff.ChatSettings.input.textSize, 1, " px", function(v)
		NAStuff.ChatSettings.input.textSize = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Text Color (Input)", tblToC3(NAStuff.ChatSettings.input.textColor), function(c)
		NAStuff.ChatSettings.input.textColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Input Stroke Color", tblToC3(NAStuff.ChatSettings.input.strokeColor), function(c)
		NAStuff.ChatSettings.input.strokeColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Text Stroke Transparency (Input)", 0, 1, NAStuff.ChatSettings.input.strokeTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.input.strokeTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Placeholder Color", tblToC3(NAStuff.ChatSettings.input.placeholderColor), function(c)
		NAStuff.ChatSettings.input.placeholderColor = c3ToTbl(c); saveApplyChat()
	end)
	NAgui.addColorPicker("Input Background", tblToC3(NAStuff.ChatSettings.input.backgroundColor), function(c)
		NAStuff.ChatSettings.input.backgroundColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Background Transparency (Input)", 0, 1, NAStuff.ChatSettings.input.backgroundTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.input.backgroundTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	if not IsOnMobile then
		NAgui.addKeybind("Chat Key", NAStuff.ChatSettings.input.keyCode or "Slash", function(keyName)
			NAStuff.ChatSettings.input.keyCode = tostring(keyName or "Slash"); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
		end)
	end

	NAgui.addSection("Bubble Chat")
	NAgui.addToggle("Bubbles Enabled", NAStuff.ChatSettings.bubbles.enabled, function(v)
		NAStuff.ChatSettings.bubbles.enabled = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addInput("Bubble Font Asset", "leave blank to use Roblox default", NAStuff.ChatSettings.bubbles.font or "", function(text)
		NAStuff.ChatSettings.bubbles.font = tostring(text or ""); saveApplyChat()
	end)
	NAgui.addInput("Bubble Adornee Name", "HumanoidRootPart", NAStuff.ChatSettings.bubbles.adorneeName or "HumanoidRootPart", function(text)
		NAStuff.ChatSettings.bubbles.adorneeName = tostring(text or "HumanoidRootPart"); saveApplyChat()
	end)
	NAgui.addSlider("Max Distance", 10, 500, NAStuff.ChatSettings.bubbles.maxDistance, 5, " u", function(v)
		NAStuff.ChatSettings.bubbles.maxDistance = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Minimize Distance", 0, 350, NAStuff.ChatSettings.bubbles.minimizeDistance, 2, " u", function(v)
		NAStuff.ChatSettings.bubbles.minimizeDistance = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Vertical Studs Offset", -10, 20, tonumber(NAStuff.ChatSettings.bubbles.verticalStudsOffset) or 0, 0.25, "", function(v)
		NAStuff.ChatSettings.bubbles.verticalStudsOffset = v; saveApplyChat()
	end)
	NAgui.addSlider("Local Player Offset X", -20, 20, tonumber(bubbleOffsetDefault[1] or bubbleOffsetDefault.X) or 0, 0.25, "", function(v)
		updateBubbleLocalOffset(1, v)
	end)
	NAgui.addSlider("Local Player Offset Y", -20, 20, tonumber(bubbleOffsetDefault[2] or bubbleOffsetDefault.Y) or 0, 0.25, "", function(v)
		updateBubbleLocalOffset(2, v)
	end)
	NAgui.addSlider("Local Player Offset Z", -20, 20, tonumber(bubbleOffsetDefault[3] or bubbleOffsetDefault.Z) or 0, 0.25, "", function(v)
		updateBubbleLocalOffset(3, v)
	end)
	NAgui.addSlider("Text Size (Bubble)", 5, 30, NAStuff.ChatSettings.bubbles.textSize, 1, " px", function(v)
		NAStuff.ChatSettings.bubbles.textSize = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Bubble Text Color", tblToC3(NAStuff.ChatSettings.bubbles.textColor), function(c)
		NAStuff.ChatSettings.bubbles.textColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Text Transparency (Bubble)", 0, 1, NAStuff.ChatSettings.bubbles.textTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.bubbles.textTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Bubble Spacing", 0, 12, NAStuff.ChatSettings.bubbles.spacing, 1, " px", function(v)
		NAStuff.ChatSettings.bubbles.spacing = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addColorPicker("Bubble Background", tblToC3(NAStuff.ChatSettings.bubbles.backgroundColor), function(c)
		NAStuff.ChatSettings.bubbles.backgroundColor = c3ToTbl(c); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Background Transparency (Bubble)", 0, 1, NAStuff.ChatSettings.bubbles.backgroundTransparency, 0.05, "", function(v)
		NAStuff.ChatSettings.bubbles.backgroundTransparency = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Bubble Duration", 3, 30, NAStuff.ChatSettings.bubbles.bubbleDuration, 1, " s", function(v)
		NAStuff.ChatSettings.bubbles.bubbleDuration = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addSlider("Max Bubbles", 1, 5, math.min(5, NAStuff.ChatSettings.bubbles.maxBubbles or 1), 1, "", function(v)
		NAStuff.ChatSettings.bubbles.maxBubbles = math.min(5, v); NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
	NAgui.addToggle("Tail Visible", NAStuff.ChatSettings.bubbles.tailVisible, function(v)
		NAStuff.ChatSettings.bubbles.tailVisible = v; NAmanage.SaveTextChatSettings(); NAmanage.ApplyTextChatSettings()
	end)
end

if not IsOnMobile or NAmanage.CanUseCommandKeybinds() then
	NAgui.addTab(NA_TABS.TAB_KEYBINDS, { order = 3, textIcon = "xbox-a" })
	NAgui.setTab(NA_TABS.TAB_KEYBINDS)

	if NAmanage.CanUseCommandKeybinds() then
		NAgui.addSection("Command Keybinds")
		NAgui.addButton("Open Command Keybinds", function()
			NAgui.commandkeybinds()
		end)
		if NAmanage.CommandKeybindsUIInit() then
			NAmanage.CommandKeybindsUIWire()
			NAmanage.CommandKeybindsUIRefresh()
		end
	end

	if IsOnPC then
		NAgui.addSection("Control Lock")
		NAgui.addKeybind("Add Shiftlock Key","LeftShift",function(k)
			if k then NAmanage.ControlLock_AddKey(k) end
		end)
		NAgui.addKeybind("Remove Shiftlock Key","RightShift",function(k)
			if k then NAmanage.ControlLock_RemoveKey(k) end
		end)
		NAgui.addButton("Apply Saved Keys",function()
			NAmanage.ControlLock_Apply(NAStuff._ctrlLockKeys)
		end)
		NAgui.addButton("Reset To Default (Shift)",function()
			NAmanage.ControlLock_ClearToDefault()
		end)
		NAgui.addToggle("Reapply On Respawn",NAStuff._ctrlLockPersist,function(state)
			NAStuff._ctrlLockPersist = state and true or false
			NAmanage.ControlLock_Bind()
		end)

		NAgui.addSection("Fly Keybinds")
		NAgui.addToggle("Enable Fly Toggle Keybinds", flyVariables.toggleKeybindsEnabled ~= false, function(state)
			flyVariables.toggleKeybindsEnabled = state ~= false
			if flyVariables.toggleKeybindsEnabled then
				NAmanage.connectFlyKey()
				NAmanage.connectVFlyKey()
				NAmanage.connectCFlyKey()
				NAmanage.connectTFlyKey()
				NAmanage.connectTPFlyKey()
			else
				for _, connField in {"keybindConn", "vKeybindConn", "cKeybindConn", "tflyKeyConn", "tpFlyKeyConn"} do
					const conn = flyVariables[connField]
					if conn then
						pcall(function() conn:Disconnect() end)
						flyVariables[connField] = nil
					end
				end
			end
			NAmanage.SaveFlyKeybinds()
			DebugNotif("Fly toggle keybinds "..(flyVariables.toggleKeybindsEnabled and "enabled" or "disabled"))
		end)
		NAmanage.RegisterToggleAutoSync("Enable Fly Toggle Keybinds", function()
			return flyVariables.toggleKeybindsEnabled ~= false
		end)

		const function createFlyKeybindHandler(varField, connField, connectFunc, successTemplate, emptyMessage)
			emptyMessage = emptyMessage or "Please provide a keybind."
			return function(keyName)
				if keyName == nil then
					return
				end
				const newKey = NAmanage.normalizeFlyBindKey(keyName)
				if newKey == "" then
					DoNotif(emptyMessage)
					return
				end
				flyVariables[varField] = newKey
				const existingConn = flyVariables[connField]
				if existingConn then
					existingConn:Disconnect()
					flyVariables[connField] = nil
				end
				connectFunc()
				NAmanage.SaveFlyKeybinds()
				DebugNotif(Format(successTemplate, newKey:upper()))
			end
		end

		NAgui.addKeybind("Fly Keybind", string.upper(flyVariables.toggleKey or "F"), createFlyKeybindHandler(
			"toggleKey",
			"keybindConn",
			NAmanage.connectFlyKey,
			"Fly keybind set to '%s'"
			))

		NAgui.addKeybind("sFly Keybind", string.upper(flyVariables.superToggleKey or "F"), createFlyKeybindHandler(
			"superToggleKey",
			"keybindConn",
			NAmanage.connectFlyKey,
			"sFly keybind set to '%s'"
			))

		NAgui.addKeybind("vFly Keybind", string.upper(flyVariables.vToggleKey or "V"), createFlyKeybindHandler(
			"vToggleKey",
			"vKeybindConn",
			NAmanage.connectVFlyKey,
			"vFly keybind set to '%s'"
			))

		NAgui.addKeybind("cFly Keybind", string.upper(flyVariables.cToggleKey or "C"), createFlyKeybindHandler(
			"cToggleKey",
			"cKeybindConn",
			NAmanage.connectCFlyKey,
			"CFrame fly keybind set to '%s'"
			))

		NAgui.addKeybind("tFly Keybind", string.upper(flyVariables.tflyToggleKey or "T"), createFlyKeybindHandler(
			"tflyToggleKey",
			"tflyKeyConn",
			NAmanage.connectTFlyKey,
			"TFly keybind set to '%s'",
			"Please provide a key."
			))

		NAgui.addKeybind("TPFly Keybind", string.upper(flyVariables.tpFlyToggleKey or "Y"), createFlyKeybindHandler(
			"tpFlyToggleKey",
			"tpFlyKeyConn",
			NAmanage.connectTPFlyKey,
			"TPFly keybind set to '%s'",
			"Please provide a key."
			))

		NAgui.addSection("Double Tap Space")
		for _, entry in {{"fly", "Fly"}, {"superfly", "sFly"}, {"vfly", "vFly"}, {"cfly", "cFly"}, {"tfly", "tFly"}, {"tpfly", "TPFly"}} do
			const mode, name = entry[1], entry[2].." Double Tap Space"
			NAgui.addToggle(name, flyVariables.doubleSpace[mode] == true, function(state)
				flyVariables.doubleSpace[mode] = state == true
				flyVariables._spaceTap = nil
				NAmanage.SaveFlyKeybinds()
			end)
			NAmanage.RegisterToggleAutoSync(name, function()
				return flyVariables.doubleSpace[mode] == true
			end)
		end

		NAgui.addSection("Fly / Freecam Vertical")
		NAgui.addToggle("Enable Fly Up/Down Keybinds", flyVariables.verticalKeybindsEnabled ~= false, function(state)
			flyVariables.verticalKeybindsEnabled = state ~= false
			if flyVariables.verticalKeybindsEnabled then
				NAmanage._bindQE()
			else
				NAmanage._releaseQE()
				if CONTROL then
					CONTROL.Q = 0
					CONTROL.E = 0
				end
			end
			NAmanage.SaveFlyKeybinds()
			DebugNotif("Fly up/down keybinds "..(flyVariables.verticalKeybindsEnabled and "enabled" or "disabled"))
		end)
		NAmanage.RegisterToggleAutoSync("Enable Fly Up/Down Keybinds", function()
			return flyVariables.verticalKeybindsEnabled ~= false
		end)

		const function createStoredFlyKeyHandler(varField, successTemplate, afterSave)
			return function(keyName)
				if keyName == nil then
					return
				end
				const newKey = NAmanage.normalizeFlyBindKey(keyName)
				if newKey == "" then
					DoNotif("Please provide a key.")
					return
				end
				flyVariables[varField] = newKey
				if type(afterSave) == "function" then
					afterSave(newKey)
				end
				NAmanage.SaveFlyKeybinds()
				DebugNotif(Format(successTemplate, newKey:upper()))
			end
		end
		const function restartFreecamIfRunning()
			if NAFreecam and NAFreecam.IsEnabled and NAFreecam.IsEnabled() then
				const speed = math.clamp((tonumber(NAStuff.FreecamSpeed) or 5) / 5, 0.01, 4)
				NAFreecam.Stop()
				NAFreecam.Start(speed)
			end
		end
		NAgui.addKeybind("Fly Up Key", string.upper(flyVariables.flyUpKey or "SPACE"), createStoredFlyKeyHandler(
			"flyUpKey",
			"Fly up key set to '%s'",
			NAmanage._bindQE
			))
		NAgui.addKeybind("Fly Down Key", string.upper(flyVariables.flyDownKey or "LEFTCONTROL"), createStoredFlyKeyHandler(
			"flyDownKey",
			"Fly down key set to '%s'",
			NAmanage._bindQE
			))
		NAgui.addKeybind("Freecam Up Key", string.upper(flyVariables.freecamUpKey or "E"), createStoredFlyKeyHandler(
			"freecamUpKey",
			"Freecam up key set to '%s'",
			function(newKey)
				NAStuff.FreecamUpKey = newKey
				restartFreecamIfRunning()
			end
			))
		NAgui.addKeybind("Freecam Down Key", string.upper(flyVariables.freecamDownKey or "Q"), createStoredFlyKeyHandler(
			"freecamDownKey",
			"Freecam down key set to '%s'",
			function(newKey)
				NAStuff.FreecamDownKey = newKey
				restartFreecamIfRunning()
			end
			))

	end

end

NAgui.addTab(NA_TABS.TAB_CHARACTER, { order = 5, textIcon = "circle-person" })
NAgui.setTab(NA_TABS.TAB_CHARACTER)

NAgui.addSection("Avatar Pickers")
NAgui.addButton("Open Emote Picker", function()
	if type(NAmanage.OpenEmotePicker) == "function" then
		NAmanage.OpenEmotePicker()
	else
		DoNotif("The emote picker is still loading.", 3)
	end
end, {icon = "smile", fallback = "square-face-waving-hand"})
NAgui.addButton("Open Animation Picker", function()
	if type(NAmanage.OpenAnimationPicker) == "function" then
		NAmanage.OpenAnimationPicker()
	else
		DoNotif("The animation picker is still loading.", 3)
	end
end, {icon = "clapperboard", fallback = "person-walking"})

NAmanage.ApplyWalkSpeed = function(val)
	const hum = getHum(getChar())
	if hum then
		hum.WalkSpeed = val
	end
end

NAmanage.ApplyJump = function(val)
	const hum = getHum(getChar())
	if hum then
		if hum.UseJumpPower ~= false then
			hum.JumpPower = val
		else
			hum.JumpHeight = val
		end
	end
end

NAgui.addSection("Methods")
NAmanage.SetEnhancedPhysicsReplication = function(enabled, opts)
	const rate = enabled == true and 64 or 15
	return NAmanage.SetStandaloneFFlag("S2PhysicsSenderRate", enabled, opts, 64, 15), rate
end

NAmanage.SetEnhancedPhysicsReplication(NAStuff.EnhancedPhysicsReplication == true, { silent = true })
NAgui.addToggle("Enhanced Physics Replication", NAStuff.EnhancedPhysicsReplication == true, function(v)
	const enabled = v == true
	local ok, rate = NAmanage.SetEnhancedPhysicsReplication(enabled)
	if not ok then
		return
	end
	NAStuff.EnhancedPhysicsReplication = enabled
	pcall(NAmanage.NASettingsSet, "enhancedPhysicsReplication", enabled)
	DoNotif("Physics sender rate set to "..tostring(rate), 2)
end)
NAmanage.RegisterToggleAutoSync("Enhanced Physics Replication", function()
	return NAStuff.EnhancedPhysicsReplication == true
end)

NAgui.addToggle("Safe Speed Method", NAStuff.SafeSpeedMethod ~= false, function(state)
	NAStuff.SafeSpeedMethod = state ~= false
	NAmanage.NASettingsSet("safeSpeedMethod", NAStuff.SafeSpeedMethod)
	NAmanage.SyncSpeedMethodState()
end)
NAmanage.RegisterToggleAutoSync("Safe Speed Method", function()
	return NAStuff.SafeSpeedMethod ~= false
end)

NAgui.addToggle("Safe Jump Method", NAStuff.SafeJumpMethod ~= false, function(state)
	NAStuff.SafeJumpMethod = state ~= false
	NAmanage.NASettingsSet("safeJumpMethod", NAStuff.SafeJumpMethod)
end)
NAmanage.RegisterToggleAutoSync("Safe Jump Method", function()
	return NAStuff.SafeJumpMethod ~= false
end)

NAgui.addSection("Offset Customization")
NAgui.addSlider("Offset Position X", -100, 100, NAmanage.UG_getCustomization().positionX, 0.5, " studs", function(value)
	NAmanage.UG_setCustomizationValue("positionX", value)
end)
NAgui.addSlider("Offset Position Y", -100, 100, NAmanage.UG_getCustomization().positionY, 0.5, " studs", function(value)
	NAmanage.UG_setCustomizationValue("positionY", value)
end)
NAgui.addSlider("Offset Position Z", -100, 100, NAmanage.UG_getCustomization().positionZ, 0.5, " studs", function(value)
	NAmanage.UG_setCustomizationValue("positionZ", value)
end)
NAgui.addDropdown("Offset Rotation Preset", NAStuff.OffsetRotationPresetOrder, NAmanage.UG_getCustomization().preset, function(selection)
	NAmanage.UG_applyRotationPreset(selection)
end)
NAgui.addSlider("Offset Rotation X", -180, 180, NAmanage.UG_getCustomization().rotationX, 1, "°", function(value)
	NAmanage.UG_setCustomizationValue("rotationX", value)
end)
NAgui.addSlider("Offset Rotation Y", -180, 180, NAmanage.UG_getCustomization().rotationY, 1, "°", function(value)
	NAmanage.UG_setCustomizationValue("rotationY", value)
end)
NAgui.addSlider("Offset Rotation Z", -180, 180, NAmanage.UG_getCustomization().rotationZ, 1, "°", function(value)
	NAmanage.UG_setCustomizationValue("rotationZ", value)
end)
NAgui.addButton("Enable / Update Offset", function()
	const wasActive = NAStuff.NAundergroundState.Underground == true and NAStuff.NAundergroundState.UndergroundOffsetActive == true
	if NAmanage.UG_enableConfiguredOffset() then
		DoNotif(wasActive and "Offset customization updated" or "Offset customization enabled", 2)
	else
		DoNotif("Character is not ready yet", 2)
	end
end)
NAgui.addButton("Reset Offset Rotation", function()
	NAmanage.UG_setConfiguredRotation(Vector3.new(0, 0, 0), "Normal", true)
	NAmanage.UG_applyCustomization()
	DoNotif("Offset rotation reset", 2)
end)
NAgui.addButton("Reset Offset Customization", function()
	NAmanage.UG_setConfiguredOffset(Vector3.new(0, -15, 0), false)
	NAmanage.UG_setConfiguredRotation(Vector3.new(0, 0, 0), "Normal", false)
	NAmanage.UG_syncCustomizationUI()
	NAmanage.UG_applyCustomization()
	DoNotif("Offset customization reset", 2)
end)

NAStuff.CustomMovementSounds = NAStuff.CustomMovementSounds or {
	Enabled = false,
	WalkInput = "",
	JumpInput = "",
	FallInput = "",
	LandInput = "",
	Volume = 1,
}

do
	const cfg = NAStuff.CustomMovementSounds
	cfg.WalkInput = tostring(cfg.WalkInput or cfg.WalkSoundId or "")
	cfg.JumpInput = tostring(cfg.JumpInput or cfg.JumpSoundId or "")
	cfg.FallInput = tostring(cfg.FallInput or cfg.FallSoundId or "")
	cfg.LandInput = tostring(cfg.LandInput or cfg.LandSoundId or "")
	cfg.Volume = math.clamp(tonumber(cfg.Volume) or 1, 0, 10)
end

NAmanage.CustomMovementSoundSaveSettings = NAmanage.CustomMovementSoundSaveSettings or function()
	const cfg = NAStuff.CustomMovementSounds or {}
	NAmanage.NASettingsSet("customMovementSoundsEnabled", cfg.Enabled == true)
	NAmanage.NASettingsSet("customMovementSoundsWalk", tostring(cfg.WalkInput or ""))
	NAmanage.NASettingsSet("customMovementSoundsJump", tostring(cfg.JumpInput or ""))
	NAmanage.NASettingsSet("customMovementSoundsFall", tostring(cfg.FallInput or ""))
	NAmanage.NASettingsSet("customMovementSoundsLand", tostring(cfg.LandInput or ""))
	NAmanage.NASettingsSet("customMovementSoundsVolume", math.clamp(tonumber(cfg.Volume) or 1, 0, 10))
end

NAmanage.CustomMovementSoundNormalize = NAmanage.CustomMovementSoundNormalize or function(raw)
	if typeof(raw) ~= "string" then
		raw = tostring(raw or "")
	end
	raw = raw:match("^%s*(.-)%s*$")
	if raw == "" then
		return ""
	end
	const digits = raw:match("^rbxassetid://(%d+)$") or raw:match("id=(%d+)") or raw:match("(%d+)$")
	if not digits then
		return nil
	end
	return "rbxassetid://"..digits
end

NAmanage.CustomMovementSoundKind = NAmanage.CustomMovementSoundKind or function(sound)
	if typeof(sound) ~= "Instance" or not sound:IsA("Sound") then
		return nil
	end
	const name = tostring(sound.Name or "")
	if name == "Running" or name == "Run" or name == "Walk" then
		return "Walk"
	end
	if name == "Jumping" or name == "Jump" then
		return "Jump"
	end
	if name == "FreeFalling" or name == "Falling" or name == "Fall" then
		return "Fall"
	end
	if name == "Landing" or name == "Land" then
		return "Land"
	end
	return nil
end

NAmanage.CustomMovementSoundCapture = NAmanage.CustomMovementSoundCapture or function(sound)
	const capturedAttr = "NA_MoveSoundCaptured"
	const origIdAttr = "NA_MoveSoundOrigSoundId"
	const origVolAttr = "NA_MoveSoundOrigVolume"
	if typeof(sound) ~= "Instance" or not sound:IsA("Sound") then
		return
	end
	if NAmanage.GetAttr(sound, capturedAttr) then
		return
	end
	local okId, soundId = pcall(function()
		return sound.SoundId
	end)
	local okVol, volume = pcall(function()
		return sound.Volume
	end)
	pcall(function()
		NAmanage.SetAttr(sound, capturedAttr, true)
		NAmanage.SetAttr(sound, origIdAttr, okId and tostring(soundId or "") or "")
		NAmanage.SetAttr(sound, origVolAttr, okVol and tonumber(volume) or 1)
	end)
end

NAmanage.CustomMovementSoundRestore = NAmanage.CustomMovementSoundRestore or function(sound)
	const capturedAttr = "NA_MoveSoundCaptured"
	const origIdAttr = "NA_MoveSoundOrigSoundId"
	const origVolAttr = "NA_MoveSoundOrigVolume"
	if typeof(sound) ~= "Instance" or not sound:IsA("Sound") then
		return
	end
	const captured = NAmanage.GetAttr(sound, capturedAttr)
	if captured ~= true then
		return
	end
	const origId = NAmanage.GetAttr(sound, origIdAttr)
	const origVol = NAmanage.GetAttr(sound, origVolAttr)
	if origId ~= nil then
		pcall(function()
			sound.SoundId = tostring(origId)
		end)
	end
	if type(origVol) == "number" then
		pcall(function()
			sound.Volume = origVol
		end)
	end
end

NAmanage.CustomMovementSoundApplyOne = NAmanage.CustomMovementSoundApplyOne or function(sound)
	const origIdAttr = "NA_MoveSoundOrigSoundId"
	const kind = NAmanage.CustomMovementSoundKind(sound)
	if not kind then
		return false
	end
	NAmanage.CustomMovementSoundCapture(sound)
	const cfg = NAStuff.CustomMovementSounds or {}
	if cfg.Enabled ~= true then
		NAmanage.CustomMovementSoundRestore(sound)
		return true
	end
	local asset = cfg[kind.."SoundId"]
	if type(asset) ~= "string" then
		asset = ""
	end
	if asset ~= "" then
		pcall(function()
			sound.SoundId = asset
		end)
	else
		const origId = NAmanage.GetAttr(sound, origIdAttr)
		if origId ~= nil then
			pcall(function()
				sound.SoundId = tostring(origId)
			end)
		end
	end
	pcall(function()
		sound.Volume = math.clamp(tonumber(cfg.Volume) or 1, 0, 10)
	end)
	return true
end

NAmanage.CustomMovementSoundApplyToCharacter = NAmanage.CustomMovementSoundApplyToCharacter or function(char)
	char = char or getChar()
	if typeof(char) ~= "Instance" then
		return 0
	end
	local applied = 0
	for _, desc in NAmanage.QueryDescendants(char, "Instance") do
		if NAmanage.CustomMovementSoundApplyOne(desc) then
			applied += 1
		end
	end
	return applied
end

NAmanage.CustomMovementSoundSyncConfig = NAmanage.CustomMovementSoundSyncConfig or function(notifyInvalid)
	const cfg = NAStuff.CustomMovementSounds or {}
	const invalid = {}
	for _, key in {"Walk", "Jump", "Fall", "Land"} do
		local normalized = NAmanage.CustomMovementSoundNormalize(cfg[key.."Input"])
		if normalized == nil then
			invalid[#invalid + 1] = Lower(key)
			normalized = ""
		end
		cfg[key.."SoundId"] = normalized
	end
	cfg.Volume = math.clamp(tonumber(cfg.Volume) or 1, 0, 10)
	if notifyInvalid and #invalid > 0 then
		DoNotif("Invalid movement sound id for: "..Concat(invalid, ", "), 3, "Movement Sounds")
	end
	return #invalid == 0
end

NAmanage.CustomMovementSoundBindCharacter = NAmanage.CustomMovementSoundBindCharacter or function(char)
	NAlib.disconnect("na_move_sounds_desc")
	if typeof(char) ~= "Instance" then
		return
	end
	NAlib.connect("na_move_sounds_desc", NAmanage.descAdd(char, function(inst)
		NAmanage.CustomMovementSoundApplyOne(inst)
	end, function(inst)
		return NAmanage.CustomMovementSoundKind(inst) ~= nil
	end))
end

NAmanage.CustomMovementSoundSetEnabled = NAmanage.CustomMovementSoundSetEnabled or function(enabled, opts)
	const cfg = NAStuff.CustomMovementSounds or {}
	cfg.Enabled = enabled and true or false
	NAmanage.CustomMovementSoundSaveSettings()
	opts = opts or {}
	if cfg.Enabled then
		NAmanage.CustomMovementSoundSyncConfig(opts.notifyInvalid == true)
		NAlib.disconnect("na_move_sounds_char")
		NAlib.connect("na_move_sounds_char", Services.Players.LocalPlayer.CharacterAdded:Connect(function(char)
			Defer(function()
				NAmanage.CustomMovementSoundBindCharacter(char)
				NAmanage.CustomMovementSoundApplyToCharacter(char)
			end)
		end))
		const char = getChar()
		NAmanage.CustomMovementSoundBindCharacter(char)
		const applied = NAmanage.CustomMovementSoundApplyToCharacter(char)
		if opts.notifyApplied == true then
			DoNotif("Applied custom movement sounds to "..tostring(applied).." sound(s).", 2, "Movement Sounds")
		end
	else
		NAlib.disconnect("na_move_sounds_char")
		NAlib.disconnect("na_move_sounds_desc")
		const char = getChar()
		const restored = NAmanage.CustomMovementSoundApplyToCharacter(char)
		if opts.notifyApplied == true then
			DoNotif("Restored "..tostring(restored).." movement sound(s).", 2, "Movement Sounds")
		end
	end
end

NAgui.addSection("Character Selection")
NAgui.addButton("Re-select Character", function()
	if NA_GRAB_BODY and NA_GRAB_BODY.pickOverride then
		Spawn(function()
			NA_GRAB_BODY.pickOverride()
		end)
	end
end)

NAgui.addSection("Character Light")
NAgui.addSlider("Range",      0,  120, settingsLight.range,      0.1,   "", function(val) settingsLight.range      = val end)
NAgui.addSlider("Brightness", 0,   100, settingsLight.brightness, 0.5,   "", function(val) settingsLight.brightness = val end)
NAgui.addColorPicker("Color",  settingsLight.color, function(col) settingsLight.color = col end)
NAgui.addButton("Apply Light", function()
	const root = getRoot(getChar())
	if not root then return end
	local light = settingsLight.LIGHTER
	if not light or not light.Parent then
		light = InstanceNew("PointLight")
		settingsLight.LIGHTER = light
	end
	light.Parent     = root
	light.Range      = settingsLight.range
	light.Brightness = settingsLight.brightness
	light.Color      = settingsLight.color
end)
NAgui.addButton("Remove Light", function()
	if settingsLight.LIGHTER then
		settingsLight.LIGHTER:Destroy()
		settingsLight.LIGHTER = nil
	end
end)

NAgui.addSection("Character Cleanup")
NAgui.addButton("Remove Accessories", function()
	const hum = getHum(getChar())
	const char = hum and hum.Parent
	if not char then
		DoNotif("Character not found.", 2)
		return
	end
	local removed = 0
	for _, child in char:GetChildren() do
		if child:IsA("Accessory") then
			removed += 1
			child:Destroy()
		end
	end
	DoNotif(removed > 0 and ("Removed "..removed.." accessory(ies).") or "No accessories to remove.", 2)
end)

NAgui.addSection("Custom Movement Sounds")
NAgui.addToggle("Enable Custom Movement Sounds", NAStuff.CustomMovementSounds.Enabled == true, function(state)
	NAmanage.CustomMovementSoundSetEnabled(state, {
		notifyInvalid = state == true,
		notifyApplied = true,
	})
end)
NAgui.addInput("Walk Sound", "asset id for running/walk", NAStuff.CustomMovementSounds.WalkInput or "", function(val)
	NAStuff.CustomMovementSounds.WalkInput = tostring(val or "")
	NAmanage.CustomMovementSoundSaveSettings()
end)
NAgui.addInput("Jump Sound", "asset id for jumping", NAStuff.CustomMovementSounds.JumpInput or "", function(val)
	NAStuff.CustomMovementSounds.JumpInput = tostring(val or "")
	NAmanage.CustomMovementSoundSaveSettings()
end)
NAgui.addInput("Fall Sound", "asset id for freefall", NAStuff.CustomMovementSounds.FallInput or "", function(val)
	NAStuff.CustomMovementSounds.FallInput = tostring(val or "")
	NAmanage.CustomMovementSoundSaveSettings()
end)
NAgui.addInput("Land Sound", "optional landing asset id", NAStuff.CustomMovementSounds.LandInput or "", function(val)
	NAStuff.CustomMovementSounds.LandInput = tostring(val or "")
	NAmanage.CustomMovementSoundSaveSettings()
end)
NAgui.addSlider("Movement Sound Volume", 0, 10, tonumber(NAStuff.CustomMovementSounds.Volume) or 1, 0.05, "", function(val)
	NAStuff.CustomMovementSounds.Volume = val
	NAmanage.CustomMovementSoundSaveSettings()
	if NAStuff.CustomMovementSounds.Enabled == true then
		NAmanage.CustomMovementSoundApplyToCharacter(getChar())
	end
end)
NAgui.addButton("Apply Movement Sounds", function()
	NAmanage.CustomMovementSoundSyncConfig(true)
	if NAStuff.CustomMovementSounds.Enabled == true then
		NAmanage.CustomMovementSoundSetEnabled(true, {
			notifyInvalid = true,
			notifyApplied = true,
		})
	else
		DoNotif("Enable custom movement sounds first.", 2, "Movement Sounds")
	end
end)
NAgui.addButton("Restore Default Movement Sounds", function()
	NAStuff.CustomMovementSounds.WalkInput = ""
	NAStuff.CustomMovementSounds.JumpInput = ""
	NAStuff.CustomMovementSounds.FallInput = ""
	NAStuff.CustomMovementSounds.LandInput = ""
	NAStuff.CustomMovementSounds.WalkSoundId = ""
	NAStuff.CustomMovementSounds.JumpSoundId = ""
	NAStuff.CustomMovementSounds.FallSoundId = ""
	NAStuff.CustomMovementSounds.LandSoundId = ""
	NAStuff.CustomMovementSounds.Volume = 1
	NAmanage.CustomMovementSoundSetEnabled(false, {
		notifyApplied = true,
	})
	NAmanage.CustomMovementSoundSaveSettings()
	if NAgui.setToggleState then
		NAgui.setToggleState("Enable Custom Movement Sounds", false, { force = true, fire = false })
	end
	if NAgui.setSliderValue then
		NAgui.setSliderValue("Movement Sound Volume", 1, { force = true, fire = false })
	end
	DoNotif("Movement sounds reset. Reopen the Character tab to refresh the sound-id inputs.", 2, "Movement Sounds")
end)
if NAStuff.CustomMovementSounds.Enabled == true then
	Defer(function()
		NAmanage.CustomMovementSoundSetEnabled(true)
	end)
end

NAmanage.SetupBasicInfoTab = function()
	const previousTab = NAgui.getActiveTab()
	NAgui.addTab(NA_TABS.TAB_BASIC_INFO, { order = 16, displayText = "Client Info", textIcon = "circle-i" })
	NAgui.setTab(NA_TABS.TAB_BASIC_INFO)

	const basicInfoConfig = {
		{
			title = "Player";
			fields = {
				{ id = "playerDisplayName", label = "Display Name", path = {"player","displayName"} };
				{ id = "playerUsername", label = "Username", path = {"player","username"} };
				{ id = "playerUserId", label = "UserId", path = {"player","userId"} };
				{ id = "playerAccountAge", label = "Account Age", path = {"player","accountAge"} };
				{ id = "playerMembership", label = "Membership", path = {"player","membership"} };
				{ id = "playerTeam", label = "Team", path = {"player","team"} };
			};
		},
		{
			title = "Platform";
			fields = {
				{ id = "platformName", label = "Platform", path = {"platform","platform"} };
				{ id = "executorName", label = "Executor", path = {"platform","executor"} };
				{ id = "platformDevice", label = "Device", path = {"platform","device"} };
			};
		},
		{
			title = "Game";
			fields = {
				{ id = "gameName", label = "Game Name", path = {"game","name"} };
				{ id = "gameCreator", label = "Creator", path = {"game","creator"} };
				{ id = "gameGenre", label = "Genre", path = {"game","genre"} };
				{ id = "placeVersion", label = "Place Version", path = {"game","placeVersion"} };
			};
		},
		{
			title = "Identifiers";
			fields = {
				{ id = "placeId", label = "Place ID", path = {"ids","placeId"} };
				{ id = "gameId", label = "Game ID", path = {"ids","gameId"} };
				{ id = "jobId", label = "Job ID", path = {"ids","jobId"} };
			};
		},
		{
			title = "Server";
			fields = {
				{ id = "serverPlayers", label = "Players", path = {"server","playerCount"} };
				{ id = "serverPing", label = "Ping", path = {"server","ping"} };
				{ id = "serverRegion", label = "Region", path = {"server","region"} };
				{ id = "serverCity", label = "City", path = {"server","city"} };
				{ id = "serverCountry", label = "Country", path = {"server","country"} };
				{ id = "serverDatacenter", label = "Datacenter ID", path = {"server","datacenter"} };
				{ id = "serverIp", label = "Server IP", path = {"server","ip"} };
				{ id = "serverUptime", label = "Server Uptime", path = {"server","uptime"} };
				{ id = "serverPlaceVersion", label = "Server Place Version", path = {"server","placeVersion"} };
			};
		},
		{
			title = "System";
			fields = {
				{ id = "robloxLocale", label = "Roblox Locale", path = {"system","robloxLocale"} };
				{ id = "systemLocale", label = "System Locale", path = {"system","systemLocale"} };
				{ id = "qualitySetting", label = "Graphics Quality", path = {"system","quality"} };
				{ id = "voiceStatus", label = "Voice Chat", path = {"system","voice"} };
				{ id = "screenResolution", label = "Resolution", path = {"system","resolution"} };
			};
		},
		{
			title = "Session";
			fields = {
				{ id = "sessionUptime", label = "Session Uptime", path = {"session","uptime"} };
			};
		},
		{
			title = "Flags";
			fields = {
				{ id = "naVersion", label = "NA Version", path = {"flags","version"} };
				{ id = "aprilMode", label = "April Fools Mode", path = {"flags","aprilFools"} };
				{ id = "timestamp", label = "Timestamp", path = "timestamp" };
			};
		},
	}

	const basicInfoBoxes = {}

	const function resolveValue(snapshot, path)
		local current = snapshot
		if type(path) == "table" then
			for _, key in path do
				if current == nil then
					break
				end
				current = current[key]
			end
		elseif path ~= nil then
			current = current and current[path] or nil
		end
		if current == nil or current == "" then
			return "Unknown"
		end
		return tostring(current)
	end

	const function copyBasicInfoField(field)
		if type(field) ~= "table" then
			return false
		end

		local clip = type(NAmanage.CmdInputGetClipboardSet) == "function" and NAmanage.CmdInputGetClipboardSet() or nil
		if type(clip) ~= "function" and type(setclipboard) == "function" then
			clip = setclipboard
		end
		if type(clip) ~= "function" then
			DoNotif("Your executor does not support setclipboard.", 3)
			return false
		end

		const snapshot = NAmanage.GetBasicInfoSnapshot()
		const value = resolveValue(snapshot, field.path)
		if value == "" or value == "Unknown" then
			DoNotif("No "..tostring(field.label or "info").." value to copy.", 2)
			return false
		end

		local ok, err = pcall(clip, value)
		if ok then
			DoNotif(tostring(field.label or "Info").." copied to clipboard.", 1.5)
			return true
		end

		DoNotif("Clipboard failed: "..tostring(err), 3)
		return false
	end

	for _, section in basicInfoConfig do
		if NAgui.addSection then
			NAgui.addSection(section.title)
		end
		for _, field in section.fields do
			const currentField = field
			const box = NAgui.addInfo(currentField.label, "", {
				textScaled = true;
				sideChip = true;
				sideText = "Copy";
				sideDoneText = "Copied";
				sideClick = function()
					return copyBasicInfoField(currentField)
				end;
			})
			if box then
				box.Selectable = true
				box.Active = true
			end
			basicInfoBoxes[field.id] = box
		end
	end

	const function refreshBasicInfo()
		const snapshot = NAmanage.GetBasicInfoSnapshot()
		for _, section in basicInfoConfig do
			for _, field in section.fields do
				const box = basicInfoBoxes[field.id]
				if box then
					const value = resolveValue(snapshot, field.path)
					box.Text = value
				end
			end
		end
	end

	NAgui.RefreshBasicInfo = refreshBasicInfo
	refreshBasicInfo()
	NAgui.addButton("Refresh Basic Info", function()
		if type(NAmanage.BasicInfoServerCache) == "table" then
			NAmanage.BasicInfoServerCache.lastFetch = 0
		end
		refreshBasicInfo()
	end)

	const updateInterval = 1
	if not NAgui.BasicInfoUpdate then
		NAgui.BasicInfoUpdate = { interval = updateInterval, token = 0 }
		NAgui.BasicInfoUpdate.token += 1
		const token = NAgui.BasicInfoUpdate.token
		Spawn(function()
			while NAgui.BasicInfoUpdate and NAgui.BasicInfoUpdate.token == token do
				const data = NAgui.BasicInfoUpdate
				const active = TabManager and TabManager.current == NA_TABS.TAB_BASIC_INFO
				if active then
					refreshBasicInfo()
				end
				local waitTime = active and (tonumber(data.interval) or updateInterval) or 1.5
				if NAmanage.isLoad and NAmanage.isLoad() then
					waitTime = math.max(waitTime, 2)
				end
				Wait(waitTime)
			end
		end)
	else
		NAgui.BasicInfoUpdate.interval = updateInterval
	end

	if previousTab and previousTab ~= NA_TABS.TAB_BASIC_INFO then
		NAgui.setTab(previousTab)
	end
end
NAmanage.SetupBasicInfoTab()

NAgui.addTab(NA_TABS.TAB_ROBLOX_DATA, { order = 17, displayText = "Roblox Versions", textIcon = "tilt" })
NAgui.setTab(NA_TABS.TAB_ROBLOX_DATA)

NAStuff.GitHubLoadingText = "Loading..."
NAStuff.GitHubFailureText = "Failed to load commits"
NAStuff.GitHubEmptyText = "No commits found"
NAStuff.GitHubEndpointField = nil
NAStuff.GitHubCommits = nil
NAStuff.GitHubCommitMessageField = nil
NAStuff.GitHubCommitDescriptionField = nil
NAStuff.GitHubCommitAuthorField = nil
NAStuff.GitHubCommitDateField = nil
NAStuff.GitHubCommitsLastFetch = 0
NAStuff.GitHubTabInitialized = false
NAStuff.GitHubCommitHeaders = {
	["Accept"] = "application/json";
}

NAStuff.RobloxVersionEndpoints = {
	"https://ltseverydayyou.gitlab.io/.well-known/weao/versions.json";
	"https://ltseverydayyou.gitlab.io/.well-known/weao/versions.json";
	"https://ltseverydayyou.gitlab.io/.well-known/weao/versions.json";
}

NAStuff.RobloxVersionSource = NAStuff.RobloxVersionEndpoints[1]


originalIO.parseRobloxVersionBody=function(body)
	if type(body) ~= "string" then return nil end
	if body:sub(1,3) == "\239\187\191" then body = body:sub(4) end
	local ok, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
	if ok and type(decoded) == "table" then return decoded end
	local a,depth,inStr,esc=nil,0,false,false
	for i=1,#body do
		const c=body:sub(i,i)
		if inStr then
			if esc then esc=false elseif c=="\\" then esc=true elseif c=='"' then inStr=false end
		else
			if c=='"' then inStr=true
			elseif c=='{' then depth=depth+1 a=a or i
			elseif c=='}' and depth>0 then
				depth=depth-1
				if depth==0 and a then
					local ok2, j = pcall(Services.HttpService.JSONDecode, Services.HttpService, body:sub(a,i))
					if ok2 and type(j)=="table" then return j end
				end
			end
		end
	end
	return nil
end

originalIO.normalizeRobloxVersionData=function(decoded)
	if type(decoded) ~= "table" then
		return nil
	end

	local root = decoded
	if type(root.data) == "table" and type(root.data.current) == "table" then
		root = root.data.current
	elseif type(root.current) == "table" then
		root = root.current
	elseif type(root.versions) == "table" and type(root.versions.current) == "table" then
		root = root.versions.current
	end

	if type(root) ~= "table" then
		return nil
	end

	const function txt(value)
		if value == nil then
			return nil
		end
		local out = tostring(value)
		out = out:match("^%s*(.-)%s*$") or out
		if out == "" then
			return nil
		end
		return out
	end

	const function responseVersion(name)
		const response = root[name.."Response"]
		const versionText = type(response) == "table" and txt(response.version) or nil
		const uploadText = txt(root[name]) or (type(response) == "table" and txt(response.clientVersionUpload) or nil)
		if versionText and uploadText and uploadText ~= versionText then
			return versionText.." ("..uploadText..")"
		end
		return versionText or uploadText
	end

	const out = {
		Windows = responseVersion("Windows");
		Mac = responseVersion("Mac");
		Android = responseVersion("Android") or txt(root.Android);
		iOS = responseVersion("iOS") or txt(root.iOS) or txt(root.IOS);
		WindowsDate = txt(root.WindowsDate);
		MacDate = txt(root.MacDate);
		AndroidDate = txt(root.AndroidDate);
		iOSDate = txt(root.iOSDate) or txt(root.IOSDate);
	}

	const fetchedAt = txt(decoded.fetchedAt)
	if fetchedAt then
		out.WindowsDate = out.WindowsDate or fetchedAt
		out.MacDate = out.MacDate or fetchedAt
		out.AndroidDate = out.AndroidDate or fetchedAt
		out.iOSDate = out.iOSDate or fetchedAt
	end

	if out.Windows or out.Mac or out.Android or out.iOS then
		return out
	end

	return nil
end

originalIO.fetchGitHubCommits = function(forceRefresh)
	const cached = NAStuff.GitHubCommits
	const lastFetch = NAStuff.GitHubCommitsLastFetch or 0
	if cached and not forceRefresh and (tick() - lastFetch) < 300 then
		return true, cached
	end

	const requestFunc = NAmanage.HttpRequest

	const baseUrl = opt and opt.githubUrl
	if type(baseUrl) ~= "string" or baseUrl == "" then
		return false, "GitLab URL is not configured"
	end

	const endpoints = {}
	const function appendEndpoint(url)
		if url and url ~= "" then
			Insert(endpoints, url)
		end
	end

	appendEndpoint(baseUrl)

	if not baseUrl:lower():find("^https?://r%.jina%.ai/") then
		appendEndpoint("https://r.jina.ai/"..baseUrl)
	end

	if _na_env and rawget(_na_env, "GITHUB_PROXY") then
		const proxy = tostring(_na_env.GITHUB_PROXY)
		if proxy ~= "" then
			appendEndpoint(proxy)
		end
	end

	const headers = {}
	for key, value in NAStuff.GitHubCommitHeaders or {} do
		headers[key] = value
	end

	local lastError
	for _, endpoint in endpoints do
		const sep = endpoint:find("?", 1, true) and "&" or "?"
		const cacheBuster = "_="..tostring(os.time())..tostring(math.random(1, 1e6))
		const url = endpoint..sep..cacheBuster
		local okRequest, response = requestFunc({
			Url = url;
			Method = "GET";
			Headers = headers;
			Timeout = 8;
			FollowRedirects = true;
			SslVerify = false;
		}, { maxAttempts = 5, timeout = 8 })
		if okRequest and response then
			const status = tonumber(response.StatusCode) or tonumber(response.Status)
			const body = response.Body or response.body
			if status == 200 and type(body) == "string" then
				local decodeOk, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
				if decodeOk and type(decoded) == "table" then
					NAStuff.GitHubCommits = decoded
					NAStuff.GitHubCommitsLastFetch = tick()
					return true, decoded
				else
					lastError = "Invalid JSON response"
				end
			elseif status == 304 and cached then
				NAStuff.GitHubCommitsLastFetch = tick()
				return true, cached
			else
				const statusText = status and tostring(status) or "unknown"
				lastError = Format("GitLab request failed (HTTP %s)", statusText)
			end
		else
			const err = okRequest and "Unknown response error" or tostring(response)
			lastError = err
		end
	end

	if type(baseUrl) == "string" and baseUrl ~= "" then
		const sep = baseUrl:find("?", 1, true) and "&" or "?"
		const cacheBuster = "_="..tostring(os.time())..tostring(math.random(1, 1e6))
		const directUrl = baseUrl..sep..cacheBuster
		local okDirect, bodyDirect = NAmanage.HttpGet(directUrl, { timeout = 8, Headers = headers })
		if okDirect and type(bodyDirect) == "string" then
			local decodeOk, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, bodyDirect)
			if decodeOk and type(decoded) == "table" then
				NAStuff.GitHubCommits = decoded
				NAStuff.GitHubCommitsLastFetch = tick()
				return true, decoded
			end
		end
	end

	return false, lastError or NAStuff.GitHubFailureText
end

originalIO.splitCommitMessage = function(message)
	local raw = tostring(message or "")
	raw = raw:gsub("\r\n", "\n"):gsub("\r", "\n")
	local title, body
	const firstNewline = string.find(raw, "\n", 1, true)
	if firstNewline then
		title = raw:sub(1, firstNewline - 1)
		body = raw:sub(firstNewline + 1)
	else
		title = raw
		body = ""
	end
	title = tostring(title or ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
	body = tostring(body or ""):gsub("^\n+", ""):gsub("\n+$", "")
	body = body:gsub("[\t\v\f]+", " ")
	if title == "" then
		title = "(no message)"
	end
	if body:match("^%s*$") then
		body = "No description provided."
	end
	return title, body
end

originalIO.sanitizeCommitMessage = function(message)
	local title = originalIO.splitCommitMessage(message)
	if #title > 86 then
		title = title:sub(1, 83).."..."
	end
	return title
end

originalIO.sanitizeCommitDescription = function(message)
	local _, description = originalIO.splitCommitMessage(message)
	return description
end

originalIO.formatCommitAuthor = function(commit)
	if type(commit) ~= "table" then
		return "Unknown author"
	end
	const commitInfo = commit.commit or {}
	const authorInfo = commitInfo.author or {}
	const fallbackAuthor = commit.author or {}
	const nickname = commit.author_name or authorInfo.name or commit.committer_name
	const username = fallbackAuthor.login
	if nickname and username then
		if nickname == username then
			return nickname
		else
			return Format("%s (%s)", nickname, username)
		end
	elseif nickname then
		return nickname
	elseif username then
		return username
	end
	return "Unknown author"
end

originalIO.formatCommitDate = function(isoDate)
	if type(isoDate) ~= "string" then
		return "Unknown date", nil
	end
	local year, month, day, hour, minute = isoDate:match("^(%d+)%-(%d+)%-(%d+)T(%d+):(%d+)")
	if year and month and day and hour and minute then
		const zone = isoDate:match("([%+%-]%d%d:%d%d)$")
		const suffix = zone and (" UTC"..zone) or (isoDate:sub(-1) == "Z" and " UTC" or "")
		const display = Format("%02d/%02d/%s %s:%s%s", tonumber(month), tonumber(day), year, hour, minute, suffix)
		const shortDate = Format("%02d/%02d/%s", tonumber(month), tonumber(day), year)
		return display, shortDate
	end
	return isoDate, nil
end

NAmanage.FormatGitHubCommitSummary = function(commit)
	if type(commit) ~= "table" then
		return NAStuff.GitHubFailureText
	end
	const sha = tostring(commit.short_id or commit.id or commit.sha or "unknown"):sub(1, 7)
	const commitInfo = commit.commit or {}
	const message = originalIO.sanitizeCommitMessage(commit.message or commitInfo.message or commit.title)
	return Format("%s (%s)", message, sha)
end

NAmanage.UpdateGitHubCommitUI = function(commits, statusMessage)
	commits = commits or NAStuff.GitHubCommits
	const commit = (type(commits) == "table" and commits[1]) or nil
	const messageField = NAStuff.GitHubCommitMessageField
	const descriptionField = NAStuff.GitHubCommitDescriptionField
	const authorField = NAStuff.GitHubCommitAuthorField
	const dateField = NAStuff.GitHubCommitDateField

	const endpointField = NAStuff.GitHubEndpointField
	if endpointField then
		endpointField.Text = (type(opt.githubUrl) == "string" and opt.githubUrl ~= "" and opt.githubUrl) or "Unavailable"
	end

	if commit then
		const message = NAmanage.FormatGitHubCommitSummary(commit)
		const authorDisplay = originalIO.formatCommitAuthor(commit)
		const commitInfo = commit.commit or {}
		const description = originalIO.sanitizeCommitDescription(commit.message or commitInfo.message or commit.title)
		const authorInfo = commitInfo.author or commitInfo.committer or {}
		local dateDisplay, shortDate = originalIO.formatCommitDate(commit.authored_date or commit.committed_date or commit.created_at or authorInfo.date)

		if messageField then
			messageField.Text = message or NAStuff.GitHubEmptyText
		end
		if descriptionField then
			descriptionField.Text = description or "No description provided."
		end
		if authorField then
			authorField.Text = authorDisplay or NAStuff.GitHubEmptyText
		end
		if dateField then
			dateField.Text = dateDisplay or NAStuff.GitHubEmptyText
		end

		if shortDate then
			opt.NAupdDate = shortDate
		end
	else
		const fallback = statusMessage or NAStuff.GitHubEmptyText
		if messageField then
			messageField.Text = fallback
		end
		if descriptionField then
			descriptionField.Text = fallback
		end
		if authorField then
			authorField.Text = fallback
		end
		if dateField then
			dateField.Text = fallback
		end
	end
end

NAmanage.RefreshGitHubCommits = function(forceRefresh)
	local ok, result = originalIO.fetchGitHubCommits(forceRefresh)
	if ok then
		NAmanage.UpdateGitHubCommitUI(result)
	else
		local message = result or NAStuff.GitHubFailureText
		if type(message) == "string" and #message > 128 then
			message = message:sub(1, 125).."..."
		end
		warn("[NA] GitLab commit fetch failed:", message)
		NAmanage.UpdateGitHubCommitUI(nil, "Error: "..message)
	end
	return ok
end

originalIO.fetchRobloxVersionData=function(forceRefresh)
	const cached = NAStuff.RobloxVersionData
	const lastFetch = NAStuff.RobloxVersionLastFetch or 0
	if cached and not forceRefresh and (tick() - lastFetch) < 300 then
		return true, cached
	end

	const function cacheData(data, source, remote)
		NAStuff.RobloxVersionData = data
		NAStuff.RobloxVersionLastFetch = tick()
		NAStuff.RobloxVersionFromRemote = remote == true
		NAStuff.RobloxVersionSource = source
		return data
	end

	const function decodeBody(body, source)
		if type(body) ~= "string" or body == "" then
			return nil
		end
		const decoded = originalIO.parseRobloxVersionBody(body)
		const data = originalIO.normalizeRobloxVersionData(decoded)
		if data then
			return cacheData(data, source, true)
		end
		return nil
	end

	const function readUrl(url)
		if type(url) ~= "string" or url == "" then
			return nil
		end

		local okHttp, body = pcall(function()
			return NAmanage.HttpGetOrError(url)
		end)
		if okHttp then
			const data = decodeBody(body, url)
			if data then
				return data
			end
		end

		return nil
	end

	const function localDeviceFallback()
		local okVersion, currentVersion = pcall(function()
			return version and version() or nil
		end)
		if not okVersion or type(currentVersion) ~= "string" or currentVersion == "" then
			if _VERSION then
				currentVersion = tostring(_VERSION)
			else
				return nil
			end
		end

		const nowText = os.date("!%m/%d/%Y, %I:%M:%S %p UTC")
		const sourceText = "Local Client ("..nowText..")"
		return {
			Windows = currentVersion;
			WindowsDate = sourceText;
			Mac = currentVersion;
			MacDate = sourceText;
			Android = currentVersion;
			AndroidDate = sourceText;
			iOS = currentVersion;
			iOSDate = sourceText;
		}
	end

	for _, url in NAStuff.RobloxVersionEndpoints do
		const data = readUrl(url)
		if data then
			return true, data
		end
	end

	const fallback = localDeviceFallback()
	if fallback then
		return true, cacheData(fallback, "Local Client", false)
	end

	if type(cached) == "table" and next(cached) ~= nil then
		return true, cached
	end

	return false, cached
end

NAStuff.RobloxVersionLoadingText = "Loading..."
NAStuff.RobloxVersionMissingText = "Unavailable"
NAStuff.RobloxVersionFailureText = "Failed to load"

NAStuff.RobloxVersionRows = {}
NAStuff.RobloxVersionFromRemote = NAStuff.RobloxVersionFromRemote == true
originalIO.addRobloxVersionSection=function(sectionTitle, versionKey, dateKey)
	NAgui.addSection(sectionTitle)
	const versionField = NAgui.addInfo("Version", NAStuff.RobloxVersionLoadingText)
	const updatedField = NAgui.addInfo("Last Updated", NAStuff.RobloxVersionLoadingText)
	Insert(NAStuff.RobloxVersionRows, {
		versionKey = versionKey;
		dateKey = dateKey;
		versionField = versionField;
		dateField = updatedField;
	})
end

originalIO.withRobloxVersionTab=function(callback)
	if type(callback) ~= "function" then
		return false
	end

	const targetTab = NA_TABS.TAB_ROBLOX_DATA

	const deadline = os.clock() + 5
	while os.clock() < deadline do
		if TabManager and TabManager.tabs and TabManager.tabs[targetTab] and NAgui and NAgui.setTab and NAgui.getActiveTab then
			break
		end
		Wait()
	end

	if not (TabManager and TabManager.tabs and TabManager.tabs[targetTab] and NAgui and NAgui.setTab and NAgui.getActiveTab) then
		return false
	end

	local ok, result = pcall(function()
		return NAgui.withSettingsTabContext(targetTab, callback)
	end)

	return ok, result
end

originalIO.hasRobloxVersionData=function(data)
	if type(data) ~= "table" then
		return false
	end
	const keys = { "Windows", "Mac", "Android", "iOS" }
	for i = 1, #keys do
		const value = data[keys[i]]
		if value ~= nil and tostring(value) ~= "" then
			return true
		end
	end
	return false
end

originalIO.ensureRobloxVersionRows=function()
	if type(NAStuff.RobloxVersionRows) == "table" and #NAStuff.RobloxVersionRows > 0 then
		return true
	end

	local made = false
	const ok = originalIO.withRobloxVersionTab(function()
		NAStuff.RobloxVersionRows = {}
		NAgui.addSection("Powered by weao.xyz API")
		originalIO.addRobloxVersionSection("Windows", "Windows", "WindowsDate")
		originalIO.addRobloxVersionSection("Mac", "Mac", "MacDate")
		originalIO.addRobloxVersionSection("Android", "Android", "AndroidDate")
		originalIO.addRobloxVersionSection("iOS", "iOS", "iOSDate")
		made = true
	end)

	return ok == true and made == true
end

originalIO.renderRobloxVersionSections=function(ok, data)
	if not originalIO.ensureRobloxVersionRows() then
		return false
	end

	const fallbackText = ok and NAStuff.RobloxVersionMissingText or NAStuff.RobloxVersionFailureText
	for _, entry in NAStuff.RobloxVersionRows do
		if entry.versionField then
			const value = type(data) == "table" and data[entry.versionKey] or nil
			entry.versionField.Text = value and tostring(value) or fallbackText
		end
		if entry.dateField then
			const value = type(data) == "table" and data[entry.dateKey] or nil
			entry.dateField.Text = value and tostring(value) or fallbackText
		end
	end

	return true
end

const function buildRobloxDataControls()
	local clientVersion = "Unknown"
	local okVersion, versionValue = pcall(function()
		return version and version() or nil
	end)
	if okVersion and versionValue ~= nil then
		clientVersion = tostring(versionValue)
	elseif _VERSION then
		clientVersion = tostring(_VERSION)
	end
	const luauVersion = tostring(_VERSION or "")
	local textValue = clientVersion
	if luauVersion ~= "" and luauVersion ~= clientVersion then
		textValue = clientVersion.."-"..luauVersion
	end
	NAgui.addInfo("Your Version", textValue, {
		minTextSize = 11;
		clampAlignLeft = false;
		autoShrink = true;
	})

	NAStuff.RobloxVersionRows = {}
	NAgui.addSection("Powered by weao.xyz API")
	originalIO.addRobloxVersionSection("Windows", "Windows", "WindowsDate")
	originalIO.addRobloxVersionSection("Mac", "Mac", "MacDate")
	originalIO.addRobloxVersionSection("Android", "Android", "AndroidDate")
	originalIO.addRobloxVersionSection("iOS", "iOS", "iOSDate")
end

buildRobloxDataControls()

NAgui.addTab(NA_TABS.TAB_CONTRIBUTORS, { order = 19, textIcon = "code" })
NAgui.setTab(NA_TABS.TAB_CONTRIBUTORS)

if not NAStuff.ContributorsTabInitialized then
	NAmanage._sourceTrail = NAmanage._sourceTrail or function()
		if type(NAStuff.Contributors) == "table" and #NAStuff.Contributors > 0 then
			return NAStuff.Contributors
		end

		const sealed = {
			{
				name = { 104, 140, 132, 122, 136, 128, 114 };
				handle = { 82, 127, 136, 136, 123, 141, 118, 132, 140, 120, 118, 143, 144, 128, 135 };
				role = { 97, 138, 130, 122, 136 };
				link = { 122, 135, 136, 133, 137, 81, 64, 65, 122, 125, 137, 130, 120, 115, 64, 118, 131, 130, 69, 131, 133, 133, 120, 138, 122, 136, 144, 117, 115, 140, 141, 132, 139 };
			};
			{
				name = { 104, 124, 132, 122, 136 };
				handle = { 82, 86, 131, 136, 131, 124, 125, 126, 116 };
				role = { 97, 138, 130, 122, 136 };
				link = { 122, 135, 136, 133, 137, 81, 64, 65, 122, 125, 137, 126, 140, 115, 64, 118, 131, 130, 69, 90, 128, 133, 128, 121, 129, 130, 120, 62, 136 };
			};
			{
				name = { 131, 124, 132, 138 };
				handle = { 82, 140, 121, 128, 139 };
				role = { 97, 133, 125, 124, 127, 133, 114, 126, 51, 99, 140, 132, 124, 131 };
				link = { 122, 135, 136, 133, 137, 81, 64, 65, 122, 125, 137, 126, 140, 115, 64, 118, 131, 130, 69, 144, 118, 125, 136 };
			};
		}

		const function unseal(nums)
			const chars = {}
			for i = 1, #nums do
				chars[i] = string.char(nums[i] - ((i % 7) + 17))
			end
			return Concat(chars)
		end

		const decoded = {}
		for i, row in sealed do
			decoded[i] = {
				name = unseal(row.name);
				handle = unseal(row.handle);
				role = unseal(row.role);
				link = unseal(row.link);
			}
		end
		NAStuff.Contributors = decoded
		return decoded
	end

	const function copyContributorLink(label, url)
		url = tostring(url or "")
		if url == "" then
			return
		end
		if type(setclipboard) == "function" then
			const okCopy = pcall(setclipboard, url)
			if okCopy then
				DoNotif(label.." link copied.", 2)
				return
			end
		end
		if type(DoWindow) == "function" then
			DoWindow(url, label)
		else
			DoNotif(label..": "..url, 4)
		end
	end

	NAgui.addSection("Official Contributors")
	for _, contributor in NAmanage._sourceTrail() do
		const name = tostring(contributor.name or "")
		const handle = tostring(contributor.handle or "")
		const role = tostring(contributor.role or "")
		const link = tostring(contributor.link or "")
		local label = name
		if handle ~= "" then
			label = label.." ("..handle..")"
		end
		NAgui.addInfo(role ~= "" and role or "Contributor", label, {
			minTextSize = 10;
			autoShrink = true;
		})
		if link ~= "" then
			const host = link:lower():find("gitlab.com", 1, true) and "GitLab" or "GitHub"
			NAgui.addButton("Copy "..name.." "..host, function()
				copyContributorLink(name, link)
			end)
		end
	end

	NAgui.addSection("Verification")
	NAgui.addInfo("Trust Note", "If this looks different, check it against the official repo.", {
		textSize = 12;
		minTextSize = 8;
		autoShrink = true;
	})
	NAgui.addButton("Copy Official Repository", function()
		copyContributorLink("Official repository", NAmanage._sourceGlyph(NAStuff.officialRepoLink))
	end)
	NAgui.addButton("Copy Official Source", function()
		copyContributorLink("Official source", opt.loader or "")
	end)

	NAStuff.ContributorsTabInitialized = true
end

NAgui.addTab(NA_TABS.TAB_ADMIN_INFO, { order = 18, textIcon = "code" })
NAgui.setTab(NA_TABS.TAB_ADMIN_INFO)

if not NAStuff.GitHubTabInitialized then
	NAgui.addSection("Links")
NAgui.addButton("Discord Server", function()
	const inviteLink = NAmanage._sourceGlyph(NAStuff.inviteLink)
	if setclipboard then
		setclipboard(inviteLink)
		DoNotif("Discord link copied to clipboard!")
	else
		DoNotif("Unable to copy automatically. Invite: "..inviteLink, 3)
	end
end)
NAgui.addButton(adminName.." Documents", function()
	const docsLink = NAmanage._sourceGlyph(NAStuff.docsLink)
	if setclipboard then
		setclipboard(docsLink)
		DoNotif("Documents link copied to clipboard!")
	else
		DoNotif("Unable to copy automatically. Documents: "..docsLink, 3)
	end
end)
NAgui.addButton("Support Ko-fi", function()
	const supportLink = NAmanage._sourceGlyph(NAStuff.supportLink)
	if setclipboard then
		setclipboard(supportLink)
		DoNotif("Support Ko-fi link copied to clipboard!")
	else
		DoNotif("Unable to copy automatically. Support Ko-fi: "..supportLink, 3)
	end
end)

NAgui.addSection("Latest Commit")
	NAStuff.GitHubCommitMessageField = NAgui.addInfo("Commit", NAStuff.GitHubLoadingText)
	NAStuff.GitHubCommitDescriptionField = NAgui.addInfo("Description", NAStuff.GitHubLoadingText, {
		textWrapped = true;
		textScaled = false;
		textSize = 11;
		minTextSize = 10;
		autoShrink = false;
		fillWidth = true;
		autoHeight = true;
		inputHeight = 46;
		minInputHeight = 30;
		maxInputHeight = 84;
		textYAlignment = "Center";
	})
	NAStuff.GitHubCommitAuthorField = NAgui.addInfo("Author", NAStuff.GitHubLoadingText)
	NAStuff.GitHubCommitDateField = NAgui.addInfo("Updated", NAStuff.GitHubLoadingText)

	NAgui.addButton("Refresh Commits", function()
		NAmanage.UpdateGitHubCommitUI(nil, NAStuff.GitHubLoadingText)
		SpawnCall(function()
			local ok, result = originalIO.fetchGitHubCommits(true)
			if ok then
				NAmanage.UpdateGitHubCommitUI(result)
				if DoNotif then
					DoNotif("GitLab commits updated.", 2)
				end
			else
				local message = result or NAStuff.GitHubFailureText
				if type(message) == "string" and #message > 128 then
					message = message:sub(1, 125).."..."
				end
				warn("[NA] GitLab commit refresh failed:", message)
				NAmanage.UpdateGitHubCommitUI(nil, "Error: "..tostring(message))
				if DoNotif then
					DoNotif("Failed to refresh GitLab commits.", 3)
				end
			end
		end)
	end)

	NAStuff.GitHubTabInitialized = true
end

SpawnCall(function()
	Wait()
	local callOk, fetchOk, data = pcall(originalIO.fetchRobloxVersionData)
	if callOk then
		originalIO.renderRobloxVersionSections(fetchOk, data)
	else
		warn("[NA] Roblox version fetch failed:", fetchOk)
		originalIO.renderRobloxVersionSections(false, nil)
	end
end)

NAmanage.UpdateGitHubCommitUI(nil, NAStuff.GitHubLoadingText)

SpawnCall(function()
	Wait()
	local callOk, refreshResult = pcall(NAmanage.RefreshGitHubCommits, false)
	if not callOk then
		warn("[NA] GitLab commit refresh crashed:", refreshResult)
		NAmanage.UpdateGitHubCommitUI(nil, NAStuff.GitHubFailureText)
	end
end)

SpawnCall(function()
	Wait(20)
	for _, entry in NAStuff.RobloxVersionRows or {} do
		if entry.versionField and entry.versionField.Text == NAStuff.RobloxVersionLoadingText then
			entry.versionField.Text = NAStuff.RobloxVersionFailureText
		end
		if entry.dateField and entry.dateField.Text == NAStuff.RobloxVersionLoadingText then
			entry.dateField.Text = NAStuff.RobloxVersionFailureText
		end
	end
	if (NAStuff.GitHubCommitMessageField and NAStuff.GitHubCommitMessageField.Text == NAStuff.GitHubLoadingText)
		or (NAStuff.GitHubCommitDescriptionField and NAStuff.GitHubCommitDescriptionField.Text == NAStuff.GitHubLoadingText)
		or (NAStuff.GitHubCommitAuthorField and NAStuff.GitHubCommitAuthorField.Text == NAStuff.GitHubLoadingText)
		or (NAStuff.GitHubCommitDateField and NAStuff.GitHubCommitDateField.Text == NAStuff.GitHubLoadingText) then
		NAmanage.UpdateGitHubCommitUI(nil, NAStuff.GitHubFailureText)
	end
end)

	end)
	if type(perf) == "table" then
		perf.settingsBuildElapsed = os.clock() - settingsBuildStart
		perf.settingsBuildOk = okBuild == true
	end
	pcall(function()
		const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe()
		if type(probe) == "table" and type(probe.mark) == "function" then
			probe.mark("settings_build_done")
		end
	end)
	pcall(function()
		const state = NAgui and NAgui.SettingsBuildState
		local requestedTab = type(state) == "table" and state.userSelectedTab or nil
		if not (requestedTab and TabManager and TabManager.tabs and TabManager.tabs[requestedTab]) then
			requestedTab = nil
		end
		const mountTab = requestedTab or (NA_TABS and NA_TABS.TAB_GENERAL) or (TabManager and TabManager.lastNonAll)
		if okBuild and mountTab and NAgui and NAgui.setTab then
			NAgui.setTab(mountTab, { forceMount = true })
		end
		if type(state) == "table" then
			state.userInteracted = false
			state.userSelectedTab = nil
		end
	end)
	if NAgui.SettingsBuildDone then
		pcall(NAgui.SettingsBuildDone)
	end
	NAStuff.SettingsBuildRunning = false
	NAStuff._loadingFinalizePending = false
	NAStuff.SettingsBuildReady = okBuild == true
	if NAmanage.finalizeLoadingState then
		pcall(NAmanage.finalizeLoadingState)
	end
	NAStuff.StartupInitializersReady = true
	if NAmanage.pumpLoaderQueue then
		pcall(NAmanage.pumpLoaderQueue)
	end
	if type(NAmanage.FinishStartupPerformanceWhenIdle) == "function" then
		pcall(NAmanage.FinishStartupPerformanceWhenIdle, okBuild and "settings ready" or "settings failed")
	end
	if not okBuild then
		warn(errBuild)
	end
end)
