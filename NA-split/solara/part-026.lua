SpawnCall(function()
	const NAresult = tick() - NAbegin
	const NAmilliseconds = math.max(0, math.floor((tonumber(NAresult) or 0) * 1000 + 0.5))
	const nameCheck = nameChecker(Player)

	Delay(0.3, function()
		local executorName = identifyexecutor and identifyexecutor() or "Unknown"
		local welcomeMessage = "Welcome to "..adminName..curVer

		executorName = maybeMock(executorName)
		welcomeMessage = maybeMock(welcomeMessage)

		const notifBody = welcomeMessage..
			(identifyexecutor and ("\nExecutor: "..executorName) or "")..
			"\nUpdated on: "..opt.NAupdDate..
			"\nTime Taken To Load: "..loadedResults(NAresult).." ("..tostring(NAmilliseconds).." ms)"

		if NAmanage.jlCfg.WelcomeNotif ~= false then
			DoNotif(notifBody, 6, rngMsg().." "..nameCheck)
		end

		if NAmanage.jlCfg.SupportedGameNotif ~= false then
			SpawnCall(function()
				NAmanage.NotifySupportedGameScripts()
			end)
		end

		if not FileSupport then
			--warn("NAWWW NO FILE SUPPORT???????")
			Window({
				Title = maybeMock("Would you like to enable QueueOnTeleport?"),
				Description = maybeMock("With QueueOnTeleport, "..adminName.." will automatically execute itself upon teleporting to a game or place."),
				Buttons = {
					{Text = "Yes", Callback = function()
						NAmanage.queueNA()
					end},
					{Text = "No", Callback = function() end}
				}
			})
		elseif not opt.queueteleport then
			warn('your executor is dog shit')
		end

		Wait(1)

		if IsOnPC and NAmanage.jlCfg.KeybindNotif ~= false then
			const keybindMessage = maybeMock("Your Keybind Prefix: "..opt.prefix)
			DoNotif(keybindMessage, 10, adminName.." Keybind Prefix")
		end

		const guardFlagName = (NAmanage._guardTokens and NAmanage._guardTokens.name) or ""
		const guardFlagValue = (NAmanage._guardTokens and NAmanage._guardTokens.value) or ""

		const function guardEnv()
			const env = (_na_env and type(_na_env) == "table" and _na_env) or ((getgenv and getgenv()) or _G or {})
			return env
		end

		const function readGuardValue(keyName, primary)
			if keyName == nil then
				return nil
			end

			local value = nil
			const function take(source)
				if value ~= nil or type(source) ~= "table" then
					return
				end

				local ok, got = pcall(rawget, source, keyName)
				if ok and got ~= nil then
					value = got
					return
				end

				ok, got = pcall(function()
					return source[keyName]
				end)
				if ok and got ~= nil then
					value = got
				end
			end

			if keyName == "ActivateAprilMode" then
				take(_na_boot and _na_boot.hostEnv)
			end
			take(primary)
			take(_na_env)
			take(_na_shared)
			take(_na_boot and _na_boot.runtimeEnv)
			take(_G)
			take(_na_boot and _na_boot.hostEnv)

			return value
		end

		const function writeGuardValue(keyName, value, primary)
			if keyName == nil then
				return
			end

			const function put(target)
				if type(target) == "table" then
					pcall(function()
						target[keyName] = value
					end)
				end
			end

			put(primary)
			put(_na_env)
			put(_na_shared)
			put(_na_boot and _na_boot.runtimeEnv)
			put(_G)
			put(_na_boot and _na_boot.hostEnv)
		end

		const guardSeedKeys = {
			"NAverify",
			"NAKey",
			"__NAKeySource",
			"adminName",
			"mainName",
			"testingName",
			"NATestingVer",
			"ActivateAprilMode",
			"NA_LOADED",
			"ltseverydayyou_NA",
			"__NAServiceResolver",
		}
		if type(guardFlagName) == "string" and guardFlagName ~= "" then
			guardSeedKeys[#guardSeedKeys + 1] = guardFlagName
		end

		const function mirrorGuardState(env)
			env = (type(env) == "table" and env) or guardEnv()

			local key = readGuardValue("NAverify", env)
			if key == nil then
				key = readGuardValue("NAKey", env)
			end
			key = tostring(key or "")
			if key ~= "" then
				writeGuardValue("NAverify", key, env)
				writeGuardValue("NAKey", key, env)
				writeGuardValue("__NAKeySource", "NA testing.luau", env)
			end

			local flag = readGuardValue(guardFlagName, env)
			if flag == nil and type(guardFlagValue) == "string" and guardFlagValue ~= "" then
				flag = guardFlagValue
			end
			if flag ~= nil and type(guardFlagName) == "string" and guardFlagName ~= "" then
				writeGuardValue(guardFlagName, flag, env)
			end
		end

		const function primeGuardEnv()
			const env = guardEnv()
			const testing = readGuardValue("NATestingVer", env) == true

			local resolvedName = tostring(adminName or "")
			if resolvedName ~= "NA" and resolvedName ~= "Nameless Admin" and resolvedName ~= "NA Testing" then
				resolvedName = testing and "NA Testing" or "Nameless Admin"
			end
			if resolvedName == "" then
				resolvedName = testing and "NA Testing" or "Nameless Admin"
			end

			if type(env.adminName) ~= "string" or env.adminName == "" then
				env.adminName = resolvedName
			end
			if type(env.mainName) ~= "string" or env.mainName == "" then
				env.mainName = "Nameless Admin"
			end
			if testing then
				env.testingName = "NA Testing"
			elseif type(env.testingName) ~= "string" or env.testingName == "" then
				env.testingName = resolvedName
			end

			writeGuardValue("adminName", env.adminName, env)
			writeGuardValue("mainName", env.mainName, env)
			writeGuardValue("testingName", env.testingName, env)
			writeGuardValue("NATestingVer", testing, env)
			writeGuardValue("NA_LOADED", readGuardValue("NA_LOADED", env) or naFlagValue, env)
			writeGuardValue("ltseverydayyou_NA", readGuardValue("ltseverydayyou_NA", env) or naFlagValue, env)

			mirrorGuardState(env)
			return env
		end

		const function buildGuardSandbox(sharedEnv)
			sharedEnv = (type(sharedEnv) == "table" and sharedEnv) or guardEnv()
			const sandbox = {}
			const sandboxShared = {}

			for _, keyName in guardSeedKeys do
				const value = readGuardValue(keyName, sharedEnv)
				if value ~= nil then
					sandbox[keyName] = value
					sandboxShared[keyName] = value
				end
			end

			setmetatable(sandboxShared, {
				__index = function(_, key)
					return readGuardValue(key, sharedEnv)
				end
			})

			sandbox.shared = sandboxShared
			sandbox._G = sandbox
			sandbox.getgenv = function()
				return sandbox
			end
			sandbox.getfenv = function()
				return sandbox
			end

			setmetatable(sandbox, {
				__index = function(_, key)
					if key == "_G" then
						return sandbox
					elseif key == "shared" then
						return sandboxShared
					elseif key == "getgenv" then
						return sandbox.getgenv
					elseif key == "getfenv" then
						return sandbox.getfenv
					end
					return readGuardValue(key, sharedEnv)
				end
			})

			return sandbox
		end

		const function syncGuardSandbox(sharedEnv, sandboxEnv)
			sharedEnv = (type(sharedEnv) == "table" and sharedEnv) or guardEnv()
			if type(sandboxEnv) ~= "table" then
				mirrorGuardState(sharedEnv)
				return
			end

			const sandboxShared = rawget(sandboxEnv, "shared")
			for _, keyName in guardSeedKeys do
				local value = rawget(sandboxEnv, keyName)
				if value == nil and type(sandboxShared) == "table" then
					value = rawget(sandboxShared, keyName)
				end
				if value ~= nil then
					writeGuardValue(keyName, value, sharedEnv)
				end
			end

			mirrorGuardState(sharedEnv)
		end

		const function runProtectors(url, chunkName, env)
			local okFetch, source = pcall(function()
				return NAmanage.HttpGetOrError(url)
			end)
			if not okFetch or type(source) ~= "string" or source == "" then
				return false
			end

			local chunk, compileErr = loadstring(source, chunkName)
			if not chunk then
				return false
			end

			local execEnv = env
			if type(env) == "table" then
				execEnv = buildGuardSandbox(env)
			end

			if type(setfenv) == "function" and type(execEnv) == "table" then
				pcall(setfenv, chunk, execEnv)
			end

			local okRun, runErr = pcall(chunk)
			if not okRun then end

			if type(env) == "table" then
				syncGuardSandbox(env, execEnv)
			else
				mirrorGuardState(env)
			end
			if env and env[guardFlagName] == guardFlagValue then
				mirrorGuardState(env)
			end

			return okRun
		end

		const sharedGuardEnv = primeGuardEnv()
		const baseRoute = {
			NAmanage._la0,
			{ m = true, b = NAStuff._lb0, s = 4 },
			NAmanage._lc0,
			{ m = true, b = NAmanage._ld0, s = 6 },
			NAmanage._le0,
		}
		const coreRoute = {
			baseRoute[1],
			baseRoute[2],
			baseRoute[3],
			baseRoute[4],
			baseRoute[5],
			{ m = true, b = NAmanage._cf0, s = 10 },
			NAStuff._cf1,
			{ m = true, b = NAmanage._cf2, s = 1 },
		}
		const cmdRoute = {
			baseRoute[1],
			baseRoute[2],
			baseRoute[3],
			baseRoute[4],
			baseRoute[5],
			NAmanage._lx0,
			{ m = true, b = NAStuff._lx1, s = 8 },
			NAmanage._lx2,
		}
		const coreGuiOk = runProtectors(NAmanage._linkGlyph(coreRoute), "CoreGuiManipulation", sharedGuardEnv)
		if coreGuiOk then
			runProtectors(NAmanage._linkGlyph(cmdRoute), "lxteCmdSupport", sharedGuardEnv)
		end

		-- just ignore this section (personal stuff)
		--[[Window({
			Title = adminName.." (Archived)",
			Description = 'This version is no longer maintained.\nCheck the README on GitLab for legacy details.',
			Buttons = {
				{
					Text = "Copy GitLab Repo",
					Callback = function()
						setclipboard(NAmanage._sourceGlyph(NAStuff.officialRepoLink))
					end
				},
				{
					Text = "Discord Server",
					Callback = function()
						setclipboard("https://discord.gg/zzjYhtMGFD")
					end
				},
				{
					Text = "Close",
					Callback = function() end
				}
			}
		})]]
	end)
	SpawnCall(function()
		while NAStuff.StartupInitializersReady ~= true do
			Wait()
		end

		if NAmanage.loadAutoExec then
			pcall(NAmanage.loadAutoExec)
		end

		if NAStuff.AutoExecEnabled == false then
			DebugNotif("AutoExec is disabled, skipping stored commands.")
			return
		end

		const data = NAEXECDATA or { commands = {}, args = {} }
		const commands = data.commands

		if type(commands) ~= "table" or #commands == 0 then
			return
		end

		const perf = NAStuff and NAStuff.StartupPerformance
		const autoExecStart = os.clock()
		if type(perf) == "table" then
			perf.autoExecStarted = autoExecStart
			perf.autoExecCount = #commands
			perf.autoExecTotalElapsed = 0
			perf.autoExecMaxElapsed = 0
			perf.autoExecCommands = {}
		end
		for i = 1, #commands do
			if i > 1 then Wait() end
			const it = commands[i]
			local c, a

			if type(it) == "table" then
				c = it.c or it.cmd or it.command or it[1]
				a = it.a or it.args or it.arguments or it[2] or ""
			elseif type(it) == "string" then
				c = it
				a = (data.args and data.args[it]) or ""
			end

			if type(c) == "string" then
				const run = { c }
				if type(a) == "string" and a ~= "" then
					const extra = ParseArguments(a)
					if type(extra) == "table" then
						for j = 1, #extra do
							run[#run + 1] = extra[j]
						end
					end
				end
				const commandStart = os.clock()
				pcall(cmd.run, run)
				if type(perf) == "table" then
					const commandElapsed = os.clock() - commandStart
					perf.autoExecTotalElapsed = (tonumber(perf.autoExecTotalElapsed) or 0) + commandElapsed
					const commandTimings = type(perf.autoExecCommands) == "table" and perf.autoExecCommands or {}
					perf.autoExecCommands = commandTimings
					if #commandTimings < 20 then
						commandTimings[#commandTimings + 1] = {
							name = tostring(c);
							elapsed = commandElapsed;
							index = i;
						}
					end
					if commandElapsed > (tonumber(perf.autoExecMaxElapsed) or 0) then
						perf.autoExecMaxElapsed = commandElapsed
						perf.autoExecMaxCommand = tostring(c)
					end
					perf.autoExecLastIndex = i
				end
			end
		end
		if type(perf) == "table" then
			perf.autoExecElapsed = os.clock() - autoExecStart
		end
	end)
	if NAmanage.IsLegacyCommandUI and NAmanage.IsLegacyCommandUI() then
		NAUIMANAGER.cmdInput.ZIndex = 2
		if predictionInput then
			predictionInput.ZIndex = 3
		end
	else
		NAUIMANAGER.cmdInput.ZIndex = math.max(tonumber(NAUIMANAGER.cmdInput.ZIndex) or 0, 23)
		if predictionInput then
			predictionInput.ZIndex = math.max(1, NAUIMANAGER.cmdInput.ZIndex - 1)
		end
	end
	NAUIMANAGER.cmdInput.PlaceholderText = isAprilFools() and '🤡 '..adminName..curVer..' 🤡' or NAmanage.getSeasonEmoji()..' '..adminName..curVer..' '..NAmanage.getSeasonEmoji()
	NAmanage.startAprilPranks()
end)

math.randomseed(os.time())

NAmanage.cleanupRobloxDevConsoleCopyButtons = function()
	if NAStuff and NAStuff._rbxDevConsoleCopyCleanup then
		pcall(NAStuff._rbxDevConsoleCopyCleanup)
		NAStuff._rbxDevConsoleCopyCleanup = nil
	end
	if NAStuff then
		NAStuff._rbxDevConsoleCopyTarget = nil
		NAStuff._rbxDevConsoleCopyRefresh = nil
	end
end

NAmanage.getRobloxDevConsoleWindow = __NA_SPLIT_LAZY("part-026.lua", 12960, 13669, 0, "NA-split/common/part-026.lua:461")

NAmanage.getRobloxDevConsoleClientLog = function(window, deep)
	const consoleUI = window and (window:FindFirstChild("DevConsoleUI") or window)
	const mainView = consoleUI and consoleUI:FindFirstChild("MainView")
	if not mainView then
		return nil
	end
	const clientLog = mainView:FindFirstChild("ClientLog")
	if clientLog or deep == false then
		return clientLog
	end
	return mainView:FindFirstChild("ClientLog", true)
end

NAmanage.bindRobloxDevConsoleCopyButtons = __NA_SPLIT_LAZY("part-026.lua", 14154, 24451, 0, "NA-split/common/part-026.lua:503")

NAmanage.refreshDevConsoleFeatures = __NA_SPLIT_LAZY("part-026.lua", 24493, 25278, 0, "NA-split/common/part-026.lua:890")

NAmanage.ensureRobloxDevConsoleCopyLoop = __NA_SPLIT_LAZY("part-026.lua", 25325, 26585, 0, "NA-split/common/part-026.lua:915")

NAmanage.injectNAConsole = __NA_SPLIT_LAZY("part-026.lua", 26617, 40479, 0, "NA-split/common/part-026.lua:954")

NAmanage.destroyNAConsole = __NA_SPLIT_LAZY("part-026.lua", 40512, 41151, 0, "NA-split/common/part-026.lua:1458")

NAmanage.applyLightingStyleAutomation = function()
	if NAStuff.LightingStyleAutomation ~= true or not Services.Lighting then
		return false
	end
	const styleName = type(NAStuff.LightingStyleAutomationStyle) == "string" and NAStuff.LightingStyleAutomationStyle or "Soft"
	const style = Enum.LightingStyle[styleName] or Enum.LightingStyle.Soft
	const ok = pcall(function()
		Services.Lighting.LightingStyle = style
	end)
	return ok == true
end

if not NAmanage._autoJumpGuardInitialized then
	NAmanage._autoJumpGuardInitialized = true
	NAmanage.applyLightingStyleAutomation()

	const function disableAutoJump(hum)
		if not hum or not hum.Parent then
			return
		end
		if hum.AutoJumpEnabled then
			hum.AutoJumpEnabled = false
		end
	end

	const function bindHumanoid(hum)
		NAlib.disconnect("na_autojump_hum")
		if not hum then
			return
		end
		disableAutoJump(hum)
		NAlib.connect("na_autojump_hum", hum:GetPropertyChangedSignal("AutoJumpEnabled"):Connect(function()
			disableAutoJump(hum)
		end))
		NAlib.connect("na_autojump_hum", hum.AncestryChanged:Connect(function(_, parent)
			if not parent then
				NAlib.disconnect("na_autojump_hum")
			end
		end))
	end

	const function bindCharacter(char)
		NAlib.disconnect("na_autojump_char_desc")
		if not char then
			bindHumanoid(nil)
			return
		end
		bindHumanoid(char:FindFirstChildOfClass("Humanoid"))
		NAlib.connect("na_autojump_char_desc", NAmanage.descAdd(char, function(inst)
			if inst and inst:IsA("Humanoid") then
				bindHumanoid(inst)
			end
		end, function(inst)
			return inst and inst:IsA("Humanoid")
		end))
		NAlib.connect("na_autojump_char_desc", char.AncestryChanged:Connect(function(_, parent)
			if not parent then
				NAlib.disconnect("na_autojump_char_desc")
			end
		end))
	end

	bindCharacter(getChar())
	NAlib.disconnect("na_autojump_char")
	NAlib.connect("na_autojump_char", LocalPlayer.CharacterAdded:Connect(bindCharacter))
end

SpawnCall(NAmanage.destroyNAConsole) -- ensure no dupes

SpawnCall(function() -- init
	if NAUIMANAGER.cmdBar then NAgui.NAProtection(NAUIMANAGER.cmdBar) end
	if NAUIMANAGER.chatLogsFrame then NAgui.NAProtection(NAUIMANAGER.chatLogsFrame) end
	--if NAUIMANAGER.NAchatFrame then NAgui.NAProtection(NAUIMANAGER.NAchatFrame) end
	if NAUIMANAGER.NAconsoleFrame then NAgui.NAProtection(NAUIMANAGER.NAconsoleFrame) end
	if NAUIMANAGER.commandsFrame then NAgui.NAProtection(NAUIMANAGER.commandsFrame) end
	if NAUIMANAGER.CommandKeybindsFrame then NAgui.NAProtection(NAUIMANAGER.CommandKeybindsFrame) end
	if NAUIMANAGER.resizeFrame then NAgui.NAProtection(NAUIMANAGER.resizeFrame) end
	if NAUIMANAGER.description then NAgui.NAProtection(NAUIMANAGER.description) end
	if NAUIMANAGER.ModalFixer then NAgui.NAProtection(NAUIMANAGER.ModalFixer) end
	if NAUIMANAGER.AUTOSCALER then NAgui.NAProtection(NAUIMANAGER.AUTOSCALER) NAUIMANAGER.AUTOSCALER.Scale = NAUIScale end
	if NAUIMANAGER.SettingsFrame then NAgui.NAProtection(NAUIMANAGER.SettingsFrame) end
	if NAUIMANAGER.WaypointFrame then NAgui.NAProtection(NAUIMANAGER.WaypointFrame) end
	if NAUIMANAGER.BindersFrame then NAgui.NAProtection(NAUIMANAGER.BindersFrame) end
	if NAUIMANAGER.PluginsFrame then NAgui.NAProtection(NAUIMANAGER.PluginsFrame) end
	if NAUIMANAGER.ExecutorFrame then NAgui.NAProtection(NAUIMANAGER.ExecutorFrame) end
	if NAUIMANAGER.NotepadFrame then NAgui.NAProtection(NAUIMANAGER.NotepadFrame) end
	if NAUIMANAGER.MusicFrame then NAgui.NAProtection(NAUIMANAGER.MusicFrame) end
	if NAUIMANAGER.ScriptHubFrame then NAgui.NAProtection(NAUIMANAGER.ScriptHubFrame) end
	if not PlrGui then PlrGui=Player:WaitForChild("PlayerGui",math.huge) end
end)

SpawnCall(function()
	if NADisableLastInput then
		Spawn(originalIO.ApplyLastInputPatch)
	end
end)

NAmanage.scheduleLoader('BindDevConsole', NAmanage.bindToDevConsole)
NAmanage.scheduleLoader('NAConsole', NAmanage.injectNAConsole)
NAmanage.scheduleLoader('DevConsoleCopyButtons', NAmanage.ensureRobloxDevConsoleCopyLoop)
NAmanage.scheduleLoader('Aliases', NAmanage.loadAliases)
NAmanage.scheduleLoader('UserButtons', function()
	if NAStuff.UserButtonsAutoLoad == false then
		return true
	end
	NAmanage.loadButtonIDS()
	return NAmanage.RenderUserButtons()
end, { requiresGui = true, retries = 5, delay = 0.4, retryOnFalse = true, heavy = true, spacing = 0.03 })
NAmanage.scheduleLoader('CmdIntegrationAutoRun', function()
	if NAStuff.CmdIntegrationAutoRun == true and NAmanage.loadCmdIntegration then
		local ok, err = NAmanage.loadCmdIntegration({ silent = true })
		if not ok then
			const msg = Format("Cmd auto-load failed: %s", tostring(err))
			if type(DebugNotif) == "function" then
				DebugNotif(msg, 3)
			else
				warn(msg)
			end
			return false
		end
	end
	return true
end, { retries = 2, delay = 0.6, retryOnFalse = true })
NAmanage.scheduleLoader('IYIntegrationAutoRun', function()
	if NAStuff.IYIntegrationAutoRun == true and NAmanage.loadIYIntegration then
		local ok, err = NAmanage.loadIYIntegration({ silent = true })
		if not ok then
			const msg = Format("Infinite Yield auto-load failed: %s", tostring(err))
			if type(DebugNotif) == "function" then DebugNotif(msg, 3) else warn(msg) end
			return false
		end
	end
	return true
end, { retries = 2, delay = 0.8, retryOnFalse = true })
NAmanage.scheduleLoader('CmdBar2AutoRun', function()
	if NAStuff.CmdBar2AutoRun == true and cmd and cmd.run then
		cmd.run({"cmdbar2"})
	end
	return true
end, { requiresGui = true, retries = 3, delay = 0.4 })
NAmanage.scheduleLoader('Plugins', function()
	NAmanage.InitPlugs()
	const silent = (NAmanage.jlCfg and NAmanage.jlCfg.PluginNotif == false) or false
	return NAmanage.LoadPlugins({ silent = silent, startup = true })
end, { retries = 4, delay = 0.5, retryOnFalse = true, heavy = true, spacing = 0.05 })
NAmanage.scheduleLoader('Waypoints', NAmanage.UpdateWaypointList, { spacing = 0.12 })
NAmanage.scheduleLoader('ESPSettings', NAmanage.LoadESPSettings, { spacing = 0.12 })

OrgDestroyHeight=NAlib.isProperty(Services.Workspace, "FallenPartsDestroyHeight") or math.huge

NAStuff.bindersList      = NAUIMANAGER.BindersList
SpawnCall(function()
	Wait(0.15)
	if not NAStuff.bindersList then
		return
	end
	local layoutOrder = 1
	for _, evName in events do
		const ev = evName
		const HEADER_H = 30

		const binderFrame = InstanceNew("Frame")
		binderFrame.Name             = ev.."Binder"
		binderFrame.Parent           = NAStuff.bindersList
		binderFrame.Size             = UDim2.new(1,0,0, HEADER_H)
		binderFrame.LayoutOrder      = layoutOrder
		binderFrame.ClipsDescendants = true
		binderFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
		const binderCorner = InstanceNew("UICorner", binderFrame)
		binderCorner.CornerRadius    = UDim.new(0, 6)
		const binderStroke = InstanceNew("UIStroke", binderFrame)
		binderStroke.Color           = Color3.fromRGB(60,60,60)
		binderStroke.Thickness       = 1

		const header = InstanceNew("TextButton")
		header.Name                   = "Header"
		header.Parent                 = binderFrame
		header.Size                   = UDim2.new(1,-30,0, HEADER_H)
		header.Position               = UDim2.new(0,0,0,0)
		header.BackgroundColor3       = Color3.fromRGB(30,30,30)
		header.AutoButtonColor        = false
		header.Font                   = Enum.Font.SourceSansSemibold
		header.TextSize               = 14
		header.TextColor3             = Color3.fromRGB(255,255,255)
		header.Text                   = ev
		const headerCorner = InstanceNew("UICorner", header)
		headerCorner.CornerRadius     = UDim.new(0, 6)
		header.MouseEnter:Connect(function() header.BackgroundColor3 = Color3.fromRGB(50,50,50) end)
		header.MouseLeave:Connect(function() header.BackgroundColor3 = Color3.fromRGB(30,30,30) end)

		const addBtn = InstanceNew("TextButton")
		addBtn.Name                    = "AddBtn"
		addBtn.Parent                  = binderFrame
		addBtn.Size                    = UDim2.new(0,30,0, HEADER_H)
		addBtn.Position                = UDim2.new(1,-30,0,0)
		addBtn.BackgroundColor3        = Color3.fromRGB(30,30,30)
		addBtn.AutoButtonColor         = false
		addBtn.Font                    = Enum.Font.SourceSansBold
		addBtn.TextSize                = 18
		addBtn.TextColor3              = Color3.fromRGB(255,255,255)
		addBtn.Text                    = "+"
		const addCorner = InstanceNew("UICorner", addBtn)
		addCorner.CornerRadius         = UDim.new(0, 6)
		addBtn.MouseEnter:Connect(function() addBtn.BackgroundColor3 = Color3.fromRGB(50,50,50) end)
		addBtn.MouseLeave:Connect(function() addBtn.BackgroundColor3 = Color3.fromRGB(30,30,30) end)

		const itemsFrame = InstanceNew("Frame")
		itemsFrame.Name                 = "Items"
		itemsFrame.Parent               = binderFrame
		itemsFrame.Position             = UDim2.new(0,0,0, HEADER_H)
		itemsFrame.Size                 = UDim2.new(1,0,0, 0)
		itemsFrame.BackgroundColor3     = Color3.fromRGB(25,25,25)
		const itemsCorner = InstanceNew("UICorner", itemsFrame)
		itemsCorner.CornerRadius        = UDim.new(0, 6)

		const uiLayout = InstanceNew("UIListLayout")
		uiLayout.SortOrder              = Enum.SortOrder.LayoutOrder
		uiLayout.Padding                = UDim.new(0,4)
		uiLayout.Parent                 = itemsFrame
		uiLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			if NAmanage.GetAttr(binderFrame, "Expanded") then
				const h = uiLayout.AbsoluteContentSize.Y + 8
				itemsFrame:TweenSize(UDim2.new(1,0,0,h), "Out", "Quint", 0.25, true)
				binderFrame:TweenSize(UDim2.new(1,0,0, HEADER_H + h), "Out", "Quint", 0.25, true)
			end
			updateCanvasSize(NAStuff.bindersList, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil)
		end)

		MouseButtonFix(header, function()
			const exp = NAmanage.GetAttr(binderFrame, "Expanded")
			NAmanage.SetAttr(binderFrame, "Expanded", not exp)
			if exp then
				itemsFrame:TweenSize(UDim2.new(1,0,0,0), "Out", "Quint", 0.25, true)
				binderFrame:TweenSize(UDim2.new(1,0,0, HEADER_H), "Out", "Quint", 0.25, true)
			else
				const h = uiLayout.AbsoluteContentSize.Y + 8
				itemsFrame:TweenSize(UDim2.new(1,0,0,h), "Out", "Quint", 0.25, true)
				binderFrame:TweenSize(UDim2.new(1,0,0, HEADER_H + h), "Out", "Quint", 0.25, true)
			end
		end)

		const function refreshItems()
			for _, child in itemsFrame:GetChildren() do
				if child.Name == "BinderItem" then
					child:Destroy()
				end
			end
			const list = Bindings[ev] or {}
			local activeCount, totalCount = NAmanage.BinderCounts(ev)
			if totalCount > 0 and activeCount ~= totalCount then
				header.Text = ev.." ("..activeCount.."/"..totalCount..")"
			else
				header.Text = ev.." ("..totalCount..")"
			end
			if #list > 0 then
				NAmanage.SetAttr(binderFrame, "Expanded", true)
				const h = uiLayout.AbsoluteContentSize.Y + 8
				itemsFrame:TweenSize(UDim2.new(1,0,0,h), "Out", "Quint", 0.25, true)
				binderFrame:TweenSize(UDim2.new(1,0,0, HEADER_H + h), "Out", "Quint", 0.25, true)
			else
				NAmanage.SetAttr(binderFrame, "Expanded", false)
				itemsFrame:TweenSize(UDim2.new(1,0,0,0), "Out", "Quint", 0.25, true)
				binderFrame:TweenSize(UDim2.new(1,0,0, HEADER_H), "Out", "Quint", 0.25, true)
			end
			for i, cmdStr in list do
				const text = NAmanage.BinderEntryText(cmdStr)
				const disabled = NAmanage.BinderEntryDisabled(cmdStr)
				const item = InstanceNew("Frame")
				item.Name               = "BinderItem"
				item.Parent             = itemsFrame
				item.Size               = UDim2.new(1,0,0,28)
				item.LayoutOrder        = i
				item.BackgroundColor3   = disabled and Color3.fromRGB(28,28,31) or Color3.fromRGB(35,35,35)
				item.BackgroundTransparency = disabled and 0.25 or 0
				const itemCorner = InstanceNew("UICorner", item)
				itemCorner.CornerRadius  = UDim.new(0, 6)

				const lbl = InstanceNew("TextLabel")
				lbl.Parent               = item
				lbl.Size                 = UDim2.new(1,-100,1,0)
				lbl.Position             = UDim2.new(0,8,0,0)
				lbl.BackgroundTransparency = 1
				lbl.Text                 = disabled and (text.." (disabled)") or text
				lbl.Font                 = Enum.Font.SourceSans
				lbl.TextSize             = 14
				lbl.TextColor3           = disabled and Color3.fromRGB(170,170,180) or Color3.fromRGB(255,255,255)
				lbl.TextXAlignment       = Enum.TextXAlignment.Left
				lbl.TextTruncate         = Enum.TextTruncate.AtEnd

				const dis = InstanceNew("TextButton")
				dis.Parent               = item
				dis.Size                 = UDim2.new(0,62,0,22)
				dis.Position             = UDim2.new(1,-90,0,3)
				dis.BorderSizePixel      = 0
				dis.BackgroundTransparency = 0.1
				dis.BackgroundColor3     = disabled and Color3.fromRGB(80,120,80) or Color3.fromRGB(184,124,54)
				dis.Text                 = disabled and "Enable" or "Disable"
				dis.Font                 = Enum.Font.SourceSansBold
				dis.TextSize             = 13
				dis.TextColor3           = Color3.fromRGB(244,244,244)
				const disCorner = InstanceNew("UICorner", dis)
				disCorner.CornerRadius   = UDim.new(0, 6)
				MouseButtonFix(dis, function()
					if NAmanage.BinderSetDisabled(ev, i, not disabled) then
						DoNotif((disabled and "Enabled" or "Disabled").." "..ev.." binding", 2)
					end
					refreshItems()
				end)

				const rem = InstanceNew("TextButton")
				rem.Parent               = item
				rem.Size                 = UDim2.new(0,20,0,20)
				rem.Position             = UDim2.new(1,-24,0,4)
				rem.BackgroundTransparency = 1
				rem.Text                 = "×"
				rem.Font                 = Enum.Font.SourceSansBold
				rem.TextSize             = 18
				rem.TextColor3           = Color3.fromRGB(255,100,100)
				MouseButtonFix(rem, function()
					table.remove(list, i)
					NAmanage.SaveBinders()
					refreshItems()
				end)
			end
		end
		MouseButtonFix(addBtn, function()
			Bindings[ev] = Bindings[ev] or {}
			const allowMe = (ev ~= "OnJoin" and ev ~= "OnLeave")

			Window({
				Title       = ev.." Target",
				Description = "Pick who this binder applies to.",
				Buttons     = (function()
					const B = {}

					Insert(B, {
						Text = "Guided Builder...",
						Callback = function()
							const function openGuidedInput(prefix, targetLabel)
								Window({
									Title = ev.." Guided Builder",
									Description = "Target: "..targetLabel.."\nAdd one or more steps with ';'.\nUse wait <seconds> between steps.\nExample: ws 100 ; wait 1 ; ws 16",
									InputField = true,
									Buttons = {{
										Text = "Add Sequence",
										Callback = function(input)
											const body = NAmanage.BinderTrim(input)
											if body == "" then
												DoNotif("Sequence cannot be empty.")
												return
											end
											const steps = NAmanage.BinderSplitSequence(body)
											if #steps == 0 then
												DoNotif("Sequence cannot be empty.")
												return
											end
											for idx, step in steps do
												if NAmanage.BinderWaitFromStep(step) == nil then
													const cmdName = step:match("^(%S+)")
													const lowerCmd = cmdName and Lower(cmdName) or nil
													if not (lowerCmd and (cmds.Commands[lowerCmd] or cmds.Aliases[lowerCmd])) then
														DoNotif("Step "..idx..": command '"..tostring(cmdName).."' not found.")
														return
													end
												end
											end
											Insert(Bindings[ev], prefix..body)
											NAmanage.SaveBinders()
											refreshItems()
										end
									}}
								})
							end

							const targetButtons = {}
							Insert(targetButtons, {
								Text = "No Selector",
								Callback = function()
									openGuidedInput("", "No Selector")
								end
							})

							if allowMe then
								Insert(targetButtons, {
									Text = "Me",
									Callback = function()
										openGuidedInput("<me> ", "Me")
									end
								})
							end

							Insert(targetButtons, {
								Text = "Others",
								Callback = function()
									openGuidedInput("<others> ", "Others")
								end
							})
							Insert(targetButtons, {
								Text = "All",
								Callback = function()
									openGuidedInput("<all> ", "All")
								end
							})
							Insert(targetButtons, {
								Text = "Friends",
								Callback = function()
									openGuidedInput("<friends> ", "Friends")
								end
							})
							Insert(targetButtons, {
								Text = "NonFriends",
								Callback = function()
									openGuidedInput("<nonfriends> ", "NonFriends")
								end
							})
							Insert(targetButtons, {
								Text = "Team",
								Callback = function()
									openGuidedInput("<team> ", "Team")
								end
							})
							Insert(targetButtons, {
								Text = "Nearest",
								Callback = function()
									openGuidedInput("<nearest> ", "Nearest")
								end
							})
							Insert(targetButtons, {
								Text = "Farthest",
								Callback = function()
									openGuidedInput("<farthest> ", "Farthest")
								end
							})
							Insert(targetButtons, {
								Text = "Random...",
								Callback = function()
									Window({
										Title = "Random Count",
										Description = "How many random players? Example: 1, 3, 5",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(n)
												n = tonumber(n) or 1
												n = math.max(1, math.floor(n))
												const prefix = "<#"..tostring(n).."> "
												openGuidedInput(prefix, "#" .. tostring(n) .. " Random")
											end
										}}
									})
								end
							})
							Insert(targetButtons, {
								Text = "Radius...",
								Callback = function()
									Window({
										Title = "Radius (studs)",
										Description = "Players within this radius of you. Example: 25",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(r)
												r = tonumber(r) or 25
												r = math.max(1, math.floor(r))
												const prefix = "<rad"..tostring(r).."> "
												openGuidedInput(prefix, "Radius "..tostring(r))
											end
										}}
									})
								end
							})
							Insert(targetButtons, {
								Text = "Team Prefix...",
								Callback = function()
									Window({
										Title = "Team Prefix",
										Description = "Example: red / blu / gua",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(prefix)
												prefix = tostring(prefix or ""):gsub("%s+", "")
												if prefix == "" then
													DoNotif("Team prefix cannot be empty.")
													return
												end
												const sel = "<%"..prefix.."> "
												openGuidedInput(sel, "Team Prefix "..prefix)
											end
										}}
									})
								end
							})
							Insert(targetButtons, {
								Text = "Specific Player...",
								Callback = function()
									Window({
										Title = "Player Name",
										Description = "Use full name or prefix. Example: coolguy / coo",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(name)
												name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
												if name == "" then
													DoNotif("Name cannot be empty.")
													return
												end
												const sel = "<player:"..name.."> "
												openGuidedInput(sel, "Player "..name)
											end
										}}
									})
								end
							})
							Insert(targetButtons, {
								Text = "UserId...",
								Callback = function()
									Window({
										Title = "UserId",
										Description = "Numbers only",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(id)
												id = tonumber(id)
												if not id then
													DoNotif("Invalid UserId.")
													return
												end
												const sel = "<id:"..tostring(id).."> "
												openGuidedInput(sel, "UserId "..tostring(id))
											end
										}}
									})
								end
							})
							Insert(targetButtons, {
								Text = "Custom Terms...",
								Callback = function()
									Window({
										Title = "Custom Terms",
										Description = "Comma-separated terms. Example: nearest,%blu,#3,group123,rad25",
										InputField = true,
										Buttons = {{
											Text = "Next",
											Callback = function(term)
												term = tostring(term or ""):gsub("%s+", "")
												if term == "" then
													DoNotif("Enter at least one term.")
													return
												end
												const sel = "<"..term.."> "
												openGuidedInput(sel, "Custom Terms")
											end
										}}
									})
								end
							})

							Window({
								Title = ev.." Guided Target",
								Description = "Pick who this sequence applies to.",
								Buttons = targetButtons
							})
						end
					})

					Insert(B, {
						Text = "No Selector",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					if allowMe then
						Insert(B, {
							Text = "Me",
							Callback = function()
								Window({
									Title = ev.." Binders",
									Description = "Enter command (target: <me>)",
									InputField = true,
									Buttons = {{
										Text = "Submit",
										Callback = function(input)
											const cmdName = input and input:match("^(%S+)")
											if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
												DoNotif("Command '"..tostring(cmdName).."' not found."); return
											end
											Insert(Bindings[ev], "<me> "..input)
											NAmanage.SaveBinders()
											refreshItems()
										end
									}}
								})
							end
						})
					end

					Insert(B, {
						Text = "Others",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <others>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<others> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "All",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <all>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<all> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Friends",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <friends>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<friends> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "NonFriends",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <nonfriends>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<nonfriends> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Team",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <team>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<team> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Nearest",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <nearest>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<nearest> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Farthest",
						Callback = function()
							Window({
								Title = ev.." Binders",
								Description = "Enter command (target: <farthest>)",
								InputField = true,
								Buttons = {{
									Text = "Submit",
									Callback = function(input)
										const cmdName = input and input:match("^(%S+)")
										if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
											DoNotif("Command '"..tostring(cmdName).."' not found."); return
										end
										Insert(Bindings[ev], "<farthest> "..input)
										NAmanage.SaveBinders()
										refreshItems()
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Random…",
						Callback = function()
							Window({
								Title = "Random Count",
								Description = "How many random players? (e.g. 1, 3, 5)",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(n)
										n = tonumber(n) or 1
										n = math.max(1, math.floor(n))
										const prefix = "<#"..tostring(n).."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..prefix..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], prefix..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Radius…",
						Callback = function()
							Window({
								Title = "Radius (studs)",
								Description = "Players within this radius of you (e.g. 25)",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(r)
										r = tonumber(r) or 25
										r = math.max(1, math.floor(r))
										const prefix = "<rad"..tostring(r).."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..prefix..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], prefix..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Team prefix…",
						Callback = function()
							Window({
								Title = "Team Prefix",
								Description = "e.g. red / blu / gua",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(prefix)
										prefix = tostring(prefix or ""):gsub("%s+","")
										if prefix == "" then DoNotif("Team prefix cannot be empty."); return end
										const sel = "<%"..prefix.."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..sel..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], sel..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Specific player…",
						Callback = function()
							Window({
								Title = "Player Name (prefix ok)",
								Description = "Example: coolguy / coo",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(name)
										name = tostring(name or ""):gsub("^%s+",""):gsub("%s+$","")
										if name == "" then DoNotif("Name cannot be empty."); return end
										const sel = "<player:"..name.."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..sel..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], sel..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "UserId…",
						Callback = function()
							Window({
								Title = "UserId",
								Description = "Numbers only",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(id)
										id = tonumber(id)
										if not id then DoNotif("Invalid UserId."); return end
										const sel = "<id:"..tostring(id).."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..sel..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], sel..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					Insert(B, {
						Text = "Custom term(s)…",
						Callback = function()
							Window({
								Title = "Custom PlayerArgs terms",
								Description = "Comma-separated: nearest,%blu,#3,group123,rad25",
								InputField = true,
								Buttons = {{
									Text = "Next",
									Callback = function(term)
										term = tostring(term or ""):gsub("%s+", "")
										if term == "" then DoNotif("Enter at least one term."); return end
										const sel = "<"..term.."> "
										Window({
											Title = ev.." Binders",
											Description = "Enter command (target: "..sel..")",
											InputField = true,
											Buttons = {{
												Text = "Submit",
												Callback = function(input)
													const cmdName = input and input:match("^(%S+)")
													if not (cmdName and (cmds.Commands[Lower(cmdName)] or cmds.Aliases[Lower(cmdName)])) then
														DoNotif("Command '"..tostring(cmdName).."' not found."); return
													end
													Insert(Bindings[ev], sel..input)
													NAmanage.SaveBinders()
													refreshItems()
												end
											}}
										})
									end
								}}
							})
						end
					})

					return B
				end)()
			})
		end)

		refreshItems()
		layoutOrder = layoutOrder + 1
		Wait()
	end
end)

-- [[ GUI ELEMENTS ]] --

--[[

NAgui.addToggle("Toggle Button", true, function(state)
	print("State:", state)
end)

NAgui.addColorPicker("Color Picker", Color3.fromRGB(200, 50, 100), function(color)
	print("Selected Color:", color)
end)

NAgui.addButton("button", function()
	print'pressed button'
end)

NAgui.addSection("Section Label")

NAgui.addInput("Input Label", "Placeholder", "", function(text)
	print("Input:", text)
end)

NAgui.addKeybind("Toggle Key", "F", function(key)
	print("key triggered:", key)
end)

NAgui.addSlider("Slider", 0, 100, 50, 5, "%", function(val) -- min, max, default, add, suffix
	print("Slider Value:", val)
end)

]]

NAmanage.finalizeLoadingState = NAmanage.finalizeLoadingState or __NA_SPLIT_LAZY("part-026.lua", 76983, 77614, 0, "NA-split/common/part-026.lua:2513")

NAStuff._loadingFinalizePending = NAStuff._loadingFinalizedOnce ~= true
NAStuff.SettingsBuildDeferredMobile = false
NAStuff.SettingsBuildRunning = true
NAStuff.SettingsBuildReady = false
NAgui.SettingsBuildState = NAgui.SettingsBuildState or {}
NAgui.SettingsBuildState.background = true
NAgui.SettingsBuildState.userInteracted = false
NAgui.SettingsBuildState.userSelectedTab = nil
NAgui.SettingsBuildState.lastYield = os.clock()
if NAgui.setSettingsTabContext then
	NAgui.setSettingsTabContext(nil)
end
NAStuff.StartupInitializersReady = true
if NAmanage.finalizeLoadingState then
	pcall(NAmanage.finalizeLoadingState)
end
if NAmanage.pumpLoaderQueue then
	pcall(NAmanage.pumpLoaderQueue)
end
