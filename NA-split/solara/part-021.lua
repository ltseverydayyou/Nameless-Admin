NAmanage.Commands_UpdateExpandedMetrics = __NA_SPLIT_LAZY("part-021.lua", 43, 758, 0, "NA-split/common/part-021.lua:1")

NAStuff.CommandInlineTweens = type(NAStuff.CommandInlineTweens) == "table" and NAStuff.CommandInlineTweens or setmetatable({}, { __mode = "k" })

NAmanage.Commands_StopInlineTween = function(object)
	if not object then
		return
	end
	const tween = NAStuff.CommandInlineTweens and NAStuff.CommandInlineTweens[object]
	if tween then
		pcall(function()
			tween:Cancel()
		end)
		NAStuff.CommandInlineTweens[object] = nil
	end
end

NAmanage.Commands_TweenInline = __NA_SPLIT_LAZY("part-021.lua", 1239, 1988, 0, "NA-split/common/part-021.lua:44")

NAmanage.Commands_SetInlineExpanded = __NA_SPLIT_LAZY("part-021.lua", 2031, 3340, 0, "NA-split/common/part-021.lua:77")

createCommandListLabel = __NA_SPLIT_LAZY("part-021.lua", 3345, 9952, 3376, "NA-split/common/part-021.lua:122")

releaseCommandListLabel = __NA_SPLIT_LAZY("part-021.lua", 9957, 10535, 9989, "NA-split/common/part-021.lua:288")

acquireCommandListLabel = __NA_SPLIT_LAZY("part-021.lua", 10540, 11128, 10572, "NA-split/common/part-021.lua:307")

pruneCommandListRows = __NA_SPLIT_LAZY("part-021.lua", 11133, 11718, 11162, "NA-split/common/part-021.lua:330")

applyCommandListEntry = __NA_SPLIT_LAZY("part-021.lua", 11723, 18815, 11753, "NA-split/common/part-021.lua:350")

function clearStaticCommandLabels(state)
	if type(state.staticLabels) ~= "table" then
		state.staticLabels = {}
		return
	end
	for i = 1, #state.staticLabels do
		const label = state.staticLabels[i]
		if typeof(label) == "Instance" then
			pcall(function()
				label:Destroy()
			end)
		end
	end
	state.staticLabels = {}
end

rebuildStaticCommandLabels = __NA_SPLIT_LAZY("part-021.lua", 19162, 20102, 19197, "NA-split/common/part-021.lua:528")

function requestCommandListSync(state)
	if not state or NAStuff.CommandListState ~= state or state.syncQueued == true then
		return
	end
	state.syncQueued = true
	Defer(function()
		if NAStuff.CommandListState ~= state then
			return
		end
		state.syncQueued = false
		if type(NAmanage.syncVisibleCommandRows) == "function" then
			NAmanage.syncVisibleCommandRows(state)
		end
	end)
end

getCommandTemplateHeight = __NA_SPLIT_LAZY("part-021.lua", 20511, 21380, 20544, "NA-split/common/part-021.lua:577")

NAmanage.ensureCommandListState=__NA_SPLIT_LAZY("part-021.lua", 21417, 25706, 0, "NA-split/common/part-021.lua:603")

syncCommandListRows = __NA_SPLIT_LAZY("part-021.lua", 25711, 31424, 25739, "NA-split/common/part-021.lua:745")

NAmanage.syncVisibleCommandRows=function(state)
	state = state or NAmanage.ensureCommandListState()
	if not state or NAStuff.CommandListState ~= state then return end
	if state.syncing == true then
		state.syncAgain = true
		return
	end
	state.syncing = true
	const ok, err = pcall(syncCommandListRows, state)
	state.syncing = false
	if state.syncAgain == true then
		state.syncAgain = false
		requestCommandListSync(state)
	end
	if not ok then error(err, 0) end
end

NAgui.commands = __NA_SPLIT_LAZY("part-021.lua", 31931, 33736, 0, "NA-split/common/part-021.lua:917")
NAgui.chatlogs = function()
	if NAUIMANAGER.chatLogsFrame then
		if not NAUIMANAGER.chatLogsFrame.Visible then
			NAUIMANAGER.chatLogsFrame.Visible = true
		end
		--NAUIMANAGER.chatLogsFrame.Position = UDim2.new(0.43, 0, 0.4, 0)
		NAmanage.centerFrame(NAUIMANAGER.chatLogsFrame)
	end
end
NAgui.doModal = function(v)
	NAUIMANAGER.ModalFixer.Modal = v
end
NAgui.consoleeee = function()
	if NAUIMANAGER.NAconsoleFrame then
		if not NAUIMANAGER.NAconsoleFrame.Visible then
			NAUIMANAGER.NAconsoleFrame.Visible = true
		end
		--NAUIMANAGER.NAconsoleFrame.Position = UDim2.new(0.43, 0, 0.4, 0)
		NAmanage.centerFrame(NAUIMANAGER.NAconsoleFrame)
	end
end

NAmanage.MusicWindowInit = NAmanage.MusicWindowInit or __NA_SPLIT_LAZY("part-021.lua", 34466, 56649, 0, "NA-split/common/part-021.lua:1007")

NAmanage.MusicWindow_Open = NAmanage.MusicWindow_Open or function()
	if not NAmanage.MusicWindowInit() then
		DoNotif("Music player UI unavailable.", 3, "Music")
		return false
	end
	const frame = NAUIMANAGER and NAUIMANAGER.MusicFrame
	if frame then
		frame.Visible = true
		NAmanage.centerFrame(frame)
		if NAmanage.OnUIWindowShown then pcall(NAmanage.OnUIWindowShown, frame) end
		return true
	end
	return false
end

NAmanage.MusicWindow_Toggle = NAmanage.MusicWindow_Toggle or function()
	const frame = NAUIMANAGER and NAUIMANAGER.MusicFrame
	if frame and frame.Visible then
		frame.Visible = false
		return true
	end
	return NAmanage.MusicWindow_Open()
end

NAgui.musicplayer = NAgui.musicplayer or function()
	return NAmanage.MusicWindow_Open()
end

NAgui.settingss = __NA_SPLIT_LAZY("part-021.lua", 57456, 58340, 0, "NA-split/common/part-021.lua:1609")
NAgui.commandkeybinds = __NA_SPLIT_LAZY("part-021.lua", 58367, 58977, 0, "NA-split/common/part-021.lua:1634")
NAgui.waypointers = function()
	if NAUIMANAGER.WaypointFrame then
		if not NAUIMANAGER.WaypointFrame.Visible then
			NAUIMANAGER.WaypointFrame.Visible = true
		end
		--NAUIMANAGER.WaypointFrame.Position = UDim2.new(0.43, 0, 0.4, 0)
		NAmanage.centerFrame(NAUIMANAGER.WaypointFrame)
	end
end
NAgui.eventbinders = function()
	if NAUIMANAGER.BindersFrame then
		if not NAUIMANAGER.BindersFrame.Visible then
			NAUIMANAGER.BindersFrame.Visible = true
		end
		--NAUIMANAGER.BindersFrame.Position = UDim2.new(0.43, 0, 0.4, 0)
		NAmanage.centerFrame(NAUIMANAGER.BindersFrame)
	end
end
NAgui.tween = __NA_SPLIT_LAZY("part-021.lua", 59590, 60158, 0, "NA-split/common/part-021.lua:1675")

NAmanage.PluginsWindow_Clear = NAmanage.PluginsWindow_Clear or function()
	const list = NAUIMANAGER and NAUIMANAGER.PluginsList
	if not list then
		return
	end
	for _, child in list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if not list:FindFirstChildWhichIsA("UIListLayout") then
		const layout = InstanceNew("UIListLayout", list)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 6)
	end
end

NAmanage.PluginsWindow_Row = NAmanage.PluginsWindow_Row or function(height)
	const list = NAUIMANAGER and NAUIMANAGER.PluginsList
	if not list then
		return nil
	end
	const row = InstanceNew("Frame")
	row.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
	row.BackgroundTransparency = 0.08
	row.BorderSizePixel = 0
	row.Size = UDim2.new(1, -6, 0, height or 42)
	row.Parent = list
	InstanceNew("UICorner", row).CornerRadius = UDim.new(0, 6)
	return row
end

NAmanage.PluginsWindow_AddSection = NAmanage.PluginsWindow_AddSection or __NA_SPLIT_LAZY("part-021.lua", 61183, 61821, 0, "NA-split/common/part-021.lua:1726")

NAmanage.PluginsWindow_AddInfo = NAmanage.PluginsWindow_AddInfo or __NA_SPLIT_LAZY("part-021.lua", 61893, 62668, 0, "NA-split/common/part-021.lua:1743")

NAmanage.PluginsWindow_AddButton = NAmanage.PluginsWindow_AddButton or __NA_SPLIT_LAZY("part-021.lua", 62744, 64271, 0, "NA-split/common/part-021.lua:1763")

NAmanage.PluginsWindow_AddToggle = NAmanage.PluginsWindow_AddToggle or __NA_SPLIT_LAZY("part-021.lua", 64347, 66325, 0, "NA-split/common/part-021.lua:1802")

NAmanage.PluginsWindow_AddInput = NAmanage.PluginsWindow_AddInput or __NA_SPLIT_LAZY("part-021.lua", 66399, 68240, 0, "NA-split/common/part-021.lua:1857")

NAmanage.PluginsWindow_AddPlugin = NAmanage.PluginsWindow_AddPlugin or __NA_SPLIT_LAZY("part-021.lua", 68316, 74864, 0, "NA-split/common/part-021.lua:1903")

NAmanage.PluginsWindow_AddAvailablePlugin = NAmanage.PluginsWindow_AddAvailablePlugin or __NA_SPLIT_LAZY("part-021.lua", 74958, 78164, 0, "NA-split/common/part-021.lua:2063")

NAmanage.PluginsWindow_Filter = NAmanage.PluginsWindow_Filter or __NA_SPLIT_LAZY("part-021.lua", 78234, 78885, 0, "NA-split/common/part-021.lua:2137")

NAmanage.PluginsWindow_Rebuild = NAmanage.PluginsWindow_Rebuild or __NA_SPLIT_LAZY("part-021.lua", 78957, 85394, 0, "NA-split/common/part-021.lua:2157")

NAmanage.PluginsWindow_RequestRebuild = NAmanage.PluginsWindow_RequestRebuild or __NA_SPLIT_LAZY("part-021.lua", 85480, 86227, 0, "NA-split/common/part-021.lua:2323")

NAgui.plugins = function()
	if NAmanage.PluginsWindow_Toggle then
		return NAmanage.PluginsWindow_Toggle()
	end
	const frame = NAmanage.EnsurePluginsWindow and NAmanage.EnsurePluginsWindow()
	if not frame then
		DoNotif("Plugins UI unavailable.", 3)
		return false
	end
	frame.Visible = not frame.Visible
	return true
end

NAmanage.PluginsWindow_Bind = NAmanage.PluginsWindow_Bind or __NA_SPLIT_LAZY("part-021.lua", 86629, 87494, 0, "NA-split/common/part-021.lua:2360")

NAmanage.PluginsWindow_SetVisible = NAmanage.PluginsWindow_SetVisible or __NA_SPLIT_LAZY("part-021.lua", 87572, 88465, 0, "NA-split/common/part-021.lua:2384")

NAmanage.PluginsWindow_Toggle = NAmanage.PluginsWindow_Toggle or function(forceState, opts)
	const frame = NAmanage.EnsurePluginsWindow and NAmanage.EnsurePluginsWindow()
	if not frame then
		DoNotif("Plugins UI unavailable.", 3)
		return false
	end
	local nextState = forceState
	if type(nextState) ~= "boolean" then
		nextState = not frame.Visible
	end
	return NAmanage.PluginsWindow_SetVisible(nextState, opts)
end

NAgui._resizeCleanup = NAmanage.ensureWeakTable(NAgui._resizeCleanup, "k")
NAgui.isSettingsLayoutSuspended = NAgui.isSettingsLayoutSuspended or function()
	return NAUIMANAGER
		and NAUIMANAGER.SettingsFrame
		and NAmanage.GetAttr
		and NAmanage.GetAttr(NAUIMANAGER.SettingsFrame, "NAHeavyResizeSuspended") == true
end

NAgui._setHeavyResizeSuspended = NAgui._setHeavyResizeSuspended or __NA_SPLIT_LAZY("part-021.lua", 89296, 90499, 0, "NA-split/common/part-021.lua:2434")

NAgui.resizeable = __NA_SPLIT_LAZY("part-021.lua", 90523, 102821, 0, "NA-split/common/part-021.lua:2473")
NAmanage.RefreshResizeHandles=__NA_SPLIT_LAZY("part-021.lua", 102854, 105606, 0, "NA-split/common/part-021.lua:2871")
NAmanage.UpdateWaypointList=__NA_SPLIT_LAZY("part-021.lua", 105637, 111404, 0, "NA-split/common/part-021.lua:2931")

NAgui.atchSettings = __NA_SPLIT_LAZY("part-021.lua", 111430, 112431, 0, "NA-split/common/part-021.lua:3086")

NAgui.SettingsBuildState = NAgui.SettingsBuildState or {
	count = 0;
	lastYield = 0;
	batch = 12;
	budget = 0.004;
	building = false;
	background = false;
	userInteracted = false;
	userSelectedTab = nil;
}

NAgui.SettingsBuildStep = NAgui.SettingsBuildStep or __NA_SPLIT_LAZY("part-021.lua", 112707, 114002, 0, "NA-split/common/part-021.lua:3133")

NAgui.SettingsBuildDone = NAgui.SettingsBuildDone or function()
	if type(NAgui.SettingsBuildState) ~= "table" then
		return
	end
	if NAgui.setSettingsTabContext then
		NAgui.setSettingsTabContext(nil)
	end
	NAgui.SettingsBuildState.building = false
	NAgui.SettingsBuildState.background = false
	NAgui.SettingsBuildState.lastYield = 0
end

NAmanage.SettingsBuildTeleportPause = NAmanage.SettingsBuildTeleportPause or {
	active = false;
	token = nil;
	started = 0;
	timeout = 30;
	reason = nil;
}

NAmanage.PauseSettingsBuildForTeleport = __NA_SPLIT_LAZY("part-021.lua", 114564, 115118, 0, "NA-split/common/part-021.lua:3182")

NAmanage.ResumeSettingsBuildAfterTeleport = __NA_SPLIT_LAZY("part-021.lua", 115167, 115723, 0, "NA-split/common/part-021.lua:3199")

NAmanage.IsSettingsBuildTeleportPaused = function()
	const st = NAmanage.SettingsBuildTeleportPause
	if type(st) ~= "table" or st.active ~= true then
		return false
	end
	const started = tonumber(st.started) or 0
	const timeout = tonumber(st.timeout) or 30
	if started > 0 and timeout > 0 and tick() - started > timeout then
		NAmanage.ResumeSettingsBuildAfterTeleport(st.token, "timeout")
		return false
	end
	return true
end

NAgui.addButton = __NA_SPLIT_LAZY("part-021.lua", 116188, 116932, 0, "NA-split/common/part-021.lua:3233")

NAgui.addSection = __NA_SPLIT_LAZY("part-021.lua", 116956, 117838, 0, "NA-split/common/part-021.lua:3254")

NAgui.getInputMinWidth=function(frame, fallback)
	fallback = fallback or 32
	if not (frame and frame.GetAttribute) then
		return fallback
	end
	local ok, attr = pcall(function()
		return NAmanage.GetAttr(frame, "NAMinWidth")
	end)
	const minAttr = tonumber(ok and attr or nil)
	if not minAttr then
		return fallback
	end
	return math.max(fallback, minAttr)
end

NAgui.getInputMeasureText=__NA_SPLIT_LAZY("part-021.lua", 118246, 118764, 0, "NA-split/common/part-021.lua:3290")

NAgui.getInputTextWidth=__NA_SPLIT_LAZY("part-021.lua", 118793, 119851, 0, "NA-split/common/part-021.lua:3315")

NAgui.addInfo = __NA_SPLIT_LAZY("part-021.lua", 119872, 130640, 0, "NA-split/common/part-021.lua:3351")

NAgui._toggleRegistry = NAgui._toggleRegistry or {}
NAgui._colorPickerRegistry = NAgui._colorPickerRegistry or {}
NAgui._sliderRegistry = NAgui._sliderRegistry or {}
NAgui._inputRegistry = NAgui._inputRegistry or {}
NAgui._dropdownRegistry = NAgui._dropdownRegistry or {}
NAgui._keybindRegistry = NAgui._keybindRegistry or {}

NAgui.addToggle = __NA_SPLIT_LAZY("part-021.lua", 130997, 140756, 0, "NA-split/common/part-021.lua:3708")

NAgui.setToggleState = function(label, value, opts)
	const entry = NAgui._toggleRegistry and NAgui._toggleRegistry[label]
	if not entry then return end
	entry.set(value, opts)
end

NAgui.addColorPicker = __NA_SPLIT_LAZY("part-021.lua", 140971, 161710, 0, "NA-split/common/part-021.lua:4049")

NAgui.setColorPickerValue = function(label, color, opts)
	const entry = NAgui._colorPickerRegistry and NAgui._colorPickerRegistry[label]
	if not entry then return end
	entry.set(color, opts or { fire = false })
end

NAgui.setColorPickerAutoRGB = function(label, enabled)
	const entry = NAgui._colorPickerRegistry and NAgui._colorPickerRegistry[label]
	if not entry or not entry.setAutoRGB then return end
	entry.setAutoRGB(enabled)
end

NAgui.getColorPickerAutoRGB = function(label)
	const entry = NAgui._colorPickerRegistry and NAgui._colorPickerRegistry[label]
	if not entry or not entry.getAutoRGB then return nil end
	return entry.getAutoRGB()
end

NAgui.addInput = __NA_SPLIT_LAZY("part-021.lua", 162403, 170750, 0, "NA-split/common/part-021.lua:4743")

NAgui.setInputValue = function(label, value, opts)
	const entry = NAgui._inputRegistry and NAgui._inputRegistry[label]
	if not entry then return end
	entry.set(value, opts or { fire = false })
end

NAmanage.SyncPrefixUI = function(opts)
	if not NAgui then return end
	local prefixValue = opt and tostring(opt.prefix or "") or ""
	if prefixValue == "" then
		prefixValue = ";"
	end
	opts = opts or {}
	const setterOpts = {
		force = opts.force == true,
		fire = opts.fire == true,
	}
	if NAgui.setKeybindValue then
		NAgui.setKeybindValue("Prefix", prefixValue, setterOpts)
		return
	end
	if NAgui.setInputValue then
		NAgui.setInputValue("Prefix", prefixValue, setterOpts)
	end
end

NAmanage.SyncUIScaleUI = function(opts)
	if not (NAgui and NAgui.setInputValue) then return end
	opts = opts or {}
	local value = opts.value
	if value == nil then
		value = NAUIScale
	end
	const clamped = NAmanage.ClampUIScale(value, 1)
	const setterOpts = {
		force = opts.force ~= false,
		fire = opts.fire == true,
	}
	NAgui.setInputValue("UI Scale", Format("%.2f", clamped), setterOpts)
end

NAmanage._uiAutoSync = NAmanage._uiAutoSync or { toggles = {} }

NAmanage.RegisterToggleAutoSync = function(label, getter, opts)
	if type(label) ~= "string" or type(getter) ~= "function" then return end
	const store = NAmanage._uiAutoSync
	local entry = store.toggles[label]
	if not entry then
		entry = { getter = getter, last = nil, opts = opts }
		store.toggles[label] = entry
	else
		entry.getter = getter
		entry.opts = opts or entry.opts
	end
end

NAmanage.RunUIAutoSync = __NA_SPLIT_LAZY("part-021.lua", 172369, 174029, 0, "NA-split/common/part-021.lua:5122")

NAmanage.StartUIAutoSyncLoop = __NA_SPLIT_LAZY("part-021.lua", 174065, 175637, 0, "NA-split/common/part-021.lua:5171")

NAmanage.StartUIAutoSyncLoop()
if NAmanage.InstallUIVisibilityOptimizer then pcall(NAmanage.InstallUIVisibilityOptimizer) end

NAgui.addKeybind = __NA_SPLIT_LAZY("part-021.lua", 175791, 186475, 0, "NA-split/common/part-021.lua:5213")

NAgui.setKeybindValue = function(label, value, opts)
	const entry = NAgui._keybindRegistry and NAgui._keybindRegistry[label]
	if not entry then return end
	if not (entry.keybind and entry.keybind.Parent) then
		NAgui._keybindRegistry[label] = nil
		return
	end
	entry.set(value, opts or { fire = false })
end

NAgui.addSlider = __NA_SPLIT_LAZY("part-021.lua", 186818, 198478, 0, "NA-split/common/part-021.lua:5610")

NAgui.setSliderValue = function(label, value, opts)
	const entry = NAgui._sliderRegistry and NAgui._sliderRegistry[label]
	if not entry then return end
	entry.set(value, opts or { fire = false })
end
