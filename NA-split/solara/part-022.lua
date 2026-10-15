NAgui.addDropdown = __NA_SPLIT_LAZY("part-022.lua", 21, 21976, 0, "NA-split/common/part-022.lua:1")

NAgui.setDropdownValue = function(label, value, opts)
	const entry = NAgui._dropdownRegistry and NAgui._dropdownRegistry[label]
	if not entry then return end
	entry.set(value, opts or { fire = false, context = "set" })
end

NAgui.setDropdownOptions = function(label, options, opts)
	const entry = NAgui._dropdownRegistry and NAgui._dropdownRegistry[label]
	if not entry then return end
	entry.setOptions(options, opts or {})
end

NAmanage.Topbar_SanitizeButtonShape=function(shape)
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

NAmanage.Topbar_GetButtonShapeOptions=function()
	return { "Square", "Rounded", "Squircle", "Circle" }
end

NAmanage.Topbar_GetButtonCornerRadius=function(shape)
	const normalized = NAmanage.Topbar_SanitizeButtonShape(shape)
	if normalized == "Square" then
		return UDim.new(0, 0)
	elseif normalized == "Rounded" then
		return UDim.new(0.18, 0)
	elseif normalized == "Squircle" then
		return UDim.new(0.3, 0)
	end
	return UDim.new(1, 0)
end

NAmanage.Topbar_ApplyButtonShape=__NA_SPLIT_LAZY("part-022.lua", 23257, 23823, 0, "NA-split/common/part-022.lua:669")

NAStuff.TopbarButtonShape = NAmanage.Topbar_SanitizeButtonShape(NAStuff.TopbarButtonShape)

NAmanage.Topbar_PlayTween=function(key,instance,info,props)
	NAmanage._tweens=NAmanage._tweens or {}
	if NAmanage._tweens[key] then NAmanage._tweens[key]:Cancel() end
	const t=__lt.cm("TweenService", "Create", instance,info,props)
	NAmanage._tweens[key]=t
	t:Play()
	return t
end

NAmanage.Topbar_ButtonCount=function()
	local n=0
	for _ in TopBarApp.buttonDefs do n+=1 end
	return n
end

NAmanage.Menu_GetView=__NA_SPLIT_LAZY("part-022.lua", 24348, 24922, 0, "NA-split/common/part-022.lua:704")

NAmanage.Menu_WatchScale=__NA_SPLIT_LAZY("part-022.lua", 24952, 25470, 0, "NA-split/common/part-022.lua:715")

NAmanage.MenuScroll_Size=__NA_SPLIT_LAZY("part-022.lua", 25500, 26019, 0, "NA-split/common/part-022.lua:732")

NAmanage.MenuScroll_UpdateHint=__NA_SPLIT_LAZY("part-022.lua", 26055, 26857, 0, "NA-split/common/part-022.lua:743")

NAmanage.MenuScroll_BuildHint=__NA_SPLIT_LAZY("part-022.lua", 26892, 28311, 0, "NA-split/common/part-022.lua:766")

NAmanage.Topbar_ComputedSize=__NA_SPLIT_LAZY("part-022.lua", 28345, 30113, 0, "NA-split/common/part-022.lua:802")

function Topbar_GetMaxOffset()
	if not (TopBarApp and TopBarApp.frame and TopBarApp.toggle) then
		return nil
	end
	const scale = math.max(0.01, NAmanage.GetUIScaleFactor(TopBarApp.toggle.Parent))
	const fw = TopBarApp.frame.AbsoluteSize.X / scale
	const bw = TopBarApp.toggle.AbsoluteSize.X / scale
	if fw <= 0 then
		return nil
	end
	local maxOffset = (fw - bw) * 0.5
	if maxOffset < 0 then
		maxOffset = 0
	end
	return maxOffset
end

NAmanage.Topbar_SavePositionPreference=__NA_SPLIT_LAZY("part-022.lua", 30611, 31168, 0, "NA-split/common/part-022.lua:853")

NAmanage.Topbar_ResetPositionPreference=function()
	NATopbarPositionRatio = 0
	NAmanage.NASettingsSet("topbarPositionRatio", 0)
	if TopBarApp and TopBarApp.toggle then
		const pos = TopBarApp.toggle.Position
		TopBarApp.toggle.Position = UDim2.new(0.5, 0, pos.Y.Scale, pos.Y.Offset)
		if TopBarApp.isOpen then
			NAmanage.Topbar_PositionPanel()
		end
	end
end

NAmanage.Topbar_ApplySavedPosition=__NA_SPLIT_LAZY("part-022.lua", 31581, 32138, 0, "NA-split/common/part-022.lua:889")

NAmanage.Topbar_ApplyDock=__NA_SPLIT_LAZY("part-022.lua", 32169, 33141, 0, "NA-split/common/part-022.lua:909")

NAmanage.Topbar_ChooseSide=__NA_SPLIT_LAZY("part-022.lua", 33173, 33835, 0, "NA-split/common/part-022.lua:939")

NAmanage.Topbar_PositionPanel=__NA_SPLIT_LAZY("part-022.lua", 33870, 37463, 0, "NA-split/common/part-022.lua:957")

NAmanage.Topbar_AnimateIcon=function(iconText)
	const ti=TweenInfo.new(0.1,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
	const ti2=TweenInfo.new(0.1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
	NAmanage.Topbar_PlayTween("icon_shrink",TopBarApp.icon,ti,{TextSize=0}).Completed:Wait()
	TopBarApp.icon.Text=iconText or ""
	TopBarApp.icon.TextSize=0
	NAmanage.Topbar_PlayTween("icon_grow",TopBarApp.icon,ti2,{TextSize=24})
end

NAmanage.Topbar_UpdateToggleVisual=__NA_SPLIT_LAZY("part-022.lua", 37945, 39387, 0, "NA-split/common/part-022.lua:1038")

NAmanage.Topbar_SetOpen=__NA_SPLIT_LAZY("part-022.lua", 39416, 41964, 0, "NA-split/common/part-022.lua:1078")

NAmanage.Topbar_Toggle=function()
	NAmanage.Topbar_SetOpen(not TopBarApp.isOpen)
end

NAmanage.Topbar_ButtonIconFont = __NA_SPLIT_LAZY("part-022.lua", 42092, 42753, 0, "NA-split/common/part-022.lua:1153")

NAmanage.Topbar_DefFrame = function(def)
	if type(def) ~= "table" then
		return nil
	end
	const value = def.activeFrame
	if type(value) == "function" then
		local ok, frame = pcall(value, def)
		if ok then
			return frame
		end
		return nil
	end
	if type(value) == "string" and NAUIMANAGER then
		return NAUIMANAGER[value]
	end
	if typeof(value) == "Instance" then
		return value
	end
	return nil
end

NAmanage.Topbar_FrameOpen = function(frame)
	if typeof(frame) ~= "Instance" or not frame:IsA("GuiObject") then
		return false
	end
	if frame.Visible ~= true then
		return false
	end
	if NAmanage.GetAttr and NAmanage.GetAttr(frame, "NAMenuMinimized") == true then
		return false
	end
	return true
end

NAmanage.Topbar_ButtonActive = function(def)
	if type(def) ~= "table" then
		return false
	end
	if type(def.active) == "function" then
		local ok, active = pcall(def.active, def)
		if ok then
			return active == true
		end
	end
	const frame = NAmanage.Topbar_DefFrame(def)
	return NAmanage.Topbar_FrameOpen(frame)
end

NAmanage.Topbar_UpdateButtonVisuals = __NA_SPLIT_LAZY("part-022.lua", 43866, 44856, 0, "NA-split/common/part-022.lua:1218")

NAmanage.Topbar_WatchButtonState = __NA_SPLIT_LAZY("part-022.lua", 44896, 45549, 0, "NA-split/common/part-022.lua:1254")

NAmanage.SideSwipe_ButtonIconFont = __NA_SPLIT_LAZY("part-022.lua", 45590, 46141, 0, "NA-split/common/part-022.lua:1277")

NAmanage.SideSwipe_ButtonActive = function(def)
	if NAmanage.Topbar_ButtonActive then
		return NAmanage.Topbar_ButtonActive(def) == true
	end
	return false
end

NAmanage.SideSwipe_UpdateButtonVisuals = __NA_SPLIT_LAZY("part-022.lua", 46355, 47375, 0, "NA-split/common/part-022.lua:1300")

NAmanage.SideSwipe_SyncButtonVisuals = function()
	Defer(function()
		if NAmanage.Topbar_UpdateButtonVisuals then
			NAmanage.Topbar_UpdateButtonVisuals()
		end
		if NAmanage.SideSwipe_UpdateButtonVisuals then
			NAmanage.SideSwipe_UpdateButtonVisuals()
		end
	end)
end

NAmanage.SideSwipe_WatchButtonState = __NA_SPLIT_LAZY("part-022.lua", 47700, 48329, 0, "NA-split/common/part-022.lua:1347")

NAmanage.Topbar_Rebuild=__NA_SPLIT_LAZY("part-022.lua", 48358, 53715, 0, "NA-split/common/part-022.lua:1366")

NAmanage.Topbar_DeferActiveRefresh = NAmanage.Topbar_DeferActiveRefresh or __NA_SPLIT_LAZY("part-022.lua", 53795, 54685, 0, "NA-split/common/part-022.lua:1505")

NAmanage.Topbar_AddButton=function(def)
	TopBarApp.buttonDefs[#TopBarApp.buttonDefs+1]=def
	NAmanage.Topbar_Rebuild()
	NAmanage.SideSwipe_Rebuild()
	if TopBarApp.isOpen then NAmanage.Topbar_PositionPanel() end
end

NAmanage.Topbar_ClampToggle=__NA_SPLIT_LAZY("part-022.lua", 54940, 55497, 0, "NA-split/common/part-022.lua:1537")

NAmanage.Topbar_MakeDraggableHorizontal=__NA_SPLIT_LAZY("part-022.lua", 55542, 57283, 0, "NA-split/common/part-022.lua:1555")

NAmanage.Topbar_SetMode=function(mode)
	if mode~="bottom" and mode~="side" then return end
	TopBarApp.mode=mode
	NAmanage.topbar_writeMode(mode)
	NAmanage.Topbar_Rebuild()
	if TopBarApp.isOpen then NAmanage.Topbar_PositionPanel() end
end

NAmanage.Topbar_SetDock=function(dock)
	dock = dock == "bottom" and "bottom" or "top"
	NATopbarDock = dock
	TopBarApp.dock = dock
	NAmanage.topbar_writeDock(dock)
	NAmanage.Topbar_ApplyDock(dock)
end

NAmanage.Topbar_SetVisible=__NA_SPLIT_LAZY("part-022.lua", 57771, 58413, 0, "NA-split/common/part-022.lua:1629")

NAmanage.Commands_IsFrame = function(frame)
	return NAUIMANAGER and frame ~= nil and frame == NAUIMANAGER.commandsFrame
end

NAmanage.Commands_IsMinimized = function(frame)
	frame = frame or (NAUIMANAGER and NAUIMANAGER.commandsFrame)
	return frame ~= nil and NAmanage.GetAttr and NAmanage.GetAttr(frame, "NAMenuMinimized") == true
end

NAmanage.Commands_SyncHiddenState = __NA_SPLIT_LAZY("part-022.lua", 58800, 59761, 0, "NA-split/common/part-022.lua:1659")

NAmanage.Commands_SetVisible = __NA_SPLIT_LAZY("part-022.lua", 59797, 60603, 0, "NA-split/common/part-022.lua:1689")

NAmanage.Commands_Toggle = function()
	const frame = NAUIMANAGER and NAUIMANAGER.commandsFrame
	if not frame then
		return false
	end
	if frame.Visible then
		return NAmanage.Commands_SetVisible(false, { refresh = false })
	end
	return NAmanage.Commands_SetVisible(true, { refresh = true; center = true; resetCanvas = true })
end

NAmanage.Topbar_BuildBaseButtons=__NA_SPLIT_LAZY("part-022.lua", 60983, 65144, 0, "NA-split/common/part-022.lua:1732")

NAmanage.GetManagedUIRoot = NAmanage.GetManagedUIRoot or __NA_SPLIT_LAZY("part-022.lua", 65206, 66508, 0, "NA-split/common/part-022.lua:1850")

NAmanage.Topbar_RefreshLayout=function()
	if not TopBarApp.top then return end
	NAmanage.Topbar_ClampToggle()
	if TopBarApp.updateCanvas then TopBarApp.updateCanvas() end
	NAmanage.Topbar_PositionPanel()
end

NAmanage.Topbar_Init=__NA_SPLIT_LAZY("part-022.lua", 66750, 72969, 0, "NA-split/common/part-022.lua:1909")
NAmanage.Topbar_Destroy=__NA_SPLIT_LAZY("part-022.lua", 72996, 73800, 0, "NA-split/common/part-022.lua:2035")

NAmanage.SideSwipe_GetButtons=function()
	if TopBarApp and TopBarApp.buttonDefs and #TopBarApp.buttonDefs > 0 then
		return TopBarApp.buttonDefs
	end
	return NAmanage.Topbar_BuildBaseButtons()
end

NAmanage.SideSwipe_PositionHandles=__NA_SPLIT_LAZY("part-022.lua", 74045, 76088, 0, "NA-split/common/part-022.lua:2060")

NAmanage.SideSwipe_UpdateHandleColors=function(color)
	const mainColor = typeof(color) == "Color3" and color or NAUISTROKER or DEFAULT_UI_STROKE_COLOR or Color3.fromRGB(148,93,255)
	if SideSwipeApp.handles.left then
		SideSwipeApp.handles.left.BackgroundColor3 = mainColor
	end
	if SideSwipeApp.handles.right then
		SideSwipeApp.handles.right.BackgroundColor3 = mainColor
	end
end

NAmanage.SideSwipe_UpdateHandleSide=function()
	const side = SideSwipeApp.side or "left"
	if SideSwipeApp.handles.left then
		SideSwipeApp.handles.left.Visible = side == "left"
		SideSwipeApp.handles.left.Active = side == "left"
	end
	if SideSwipeApp.handles.right then
		SideSwipeApp.handles.right.Visible = side == "right"
		SideSwipeApp.handles.right.Active = side == "right"
	end
	NAmanage.SideSwipe_PositionHandles()
end

NAmanage.SideSwipe_PointInside=function(gui, point)
	if not (gui and gui.Visible) then return false end
	const pos = gui.AbsolutePosition
	const size = gui.AbsoluteSize
	return point.X >= pos.X and point.X <= pos.X + size.X and point.Y >= pos.Y and point.Y <= pos.Y + size.Y
end

NAmanage.SideSwipe_GetPanelY=function(vp, size, margin)
	vp = vp or Vector2.new(1280, 720)
	size = size or Vector2.new(0, 0)
	margin = tonumber(margin) or 10
	const centerY = vp.Y * 0.5
	const minY = size.Y * 0.5 + margin
	const maxY = vp.Y - size.Y * 0.5 - margin
	if maxY < minY then
		return centerY
	end
	return math.clamp(centerY, minY, maxY)
end

NAmanage.SideSwipe_ShouldCloseFrom=function(point)
	if NAmanage.SideSwipe_PointInside(SideSwipeApp.panel, point)
		or NAmanage.SideSwipe_PointInside(SideSwipeApp.underlay, point)
		or NAmanage.SideSwipe_PointInside(SideSwipeApp.scroll, point) then
		return false
	end
	if NAmanage.SideSwipe_PointInside(SideSwipeApp.handles.left, point) or NAmanage.SideSwipe_PointInside(SideSwipeApp.handles.right, point) then
		return false
	end
	return true
end

NAmanage.SideSwipe_GetPlacement=__NA_SPLIT_LAZY("part-022.lua", 78071, 78666, 0, "NA-split/common/part-022.lua:2149")

NAmanage.SideSwipe_PositionPanel=function(opts)
	opts = opts or {}
	if not SideSwipeApp.panel then return end
	const anchor, xOn, xOff, y = NAmanage.SideSwipe_GetPlacement()
	if SideSwipeApp.panel.AnchorPoint ~= anchor then SideSwipeApp.panel.AnchorPoint = anchor end
	const pos = UDim2.fromOffset(opts.state == false and xOff or xOn, y)
	if SideSwipeApp.panel.Position ~= pos then SideSwipeApp.panel.Position = pos end
end

NAmanage.SideSwipe_UpdateCanvas=__NA_SPLIT_LAZY("part-022.lua", 79137, 81278, 0, "NA-split/common/part-022.lua:2170")

NAmanage.SideSwipe_Rebuild=__NA_SPLIT_LAZY("part-022.lua", 81310, 86436, 0, "NA-split/common/part-022.lua:2205")

NAmanage.SideSwipe_DeferActiveRefresh = NAmanage.SideSwipe_DeferActiveRefresh or __NA_SPLIT_LAZY("part-022.lua", 86522, 87545, 0, "NA-split/common/part-022.lua:2328")

NAmanage.SideSwipe_SetOpen=__NA_SPLIT_LAZY("part-022.lua", 87577, 89768, 0, "NA-split/common/part-022.lua:2355")

NAmanage.SideSwipe_SetSide=__NA_SPLIT_LAZY("part-022.lua", 89800, 90369, 0, "NA-split/common/part-022.lua:2407")

NAmanage.SideSwipe_WireHandle=__NA_SPLIT_LAZY("part-022.lua", 90404, 92551, 0, "NA-split/common/part-022.lua:2427")

NAmanage.SideSwipe_RefreshLayout=function()
	if not SideSwipeApp.gui then return end
	NAmanage.SideSwipe_UpdateCanvas()
	NAmanage.SideSwipe_PositionHandles()
end

NAmanage.SideSwipe_Init=__NA_SPLIT_LAZY("part-022.lua", 92749, 97419, 0, "NA-split/common/part-022.lua:2502")

NAmanage.SideSwipe_Destroy=__NA_SPLIT_LAZY("part-022.lua", 97451, 97977, 0, "NA-split/common/part-022.lua:2600")

NAgui._menuCleanups = NAgui._menuCleanups or {}

NAgui._getMenuCleanupKey = NAgui._getMenuCleanupKey or function(menu)
	return "NAMenu_"..tostring((menu and menu.GetDebugId and menu:GetDebugId()) or menu)
end

NAgui.cleanupMenu = NAgui.cleanupMenu or function(menu)
	if not menu then return end
	const key = NAgui._getMenuCleanupKey(menu)
	const cleanup = NAgui._menuCleanups[key]
	if type(cleanup) == "function" then
		pcall(cleanup)
	end
	NAlib.disconnect(key)
end

NAgui._bindMenuCleanup = NAgui._bindMenuCleanup or __NA_SPLIT_LAZY("part-022.lua", 98517, 99158, 0, "NA-split/common/part-022.lua:2629")

NAgui._menuCompleted = NAgui._menuCompleted or function(key, tween, callback)
	if not (key and tween and tween.Completed) then
		if type(callback) == "function" then
			callback()
		end
		return nil
	end
	local conn
	conn = NAlib.connect(key, tween.Completed:Connect(function()
		if conn then
			pcall(function() conn:Disconnect() end)
			conn = nil
		end
		if NAmanage and NAmanage.prnCon then
			NAmanage.prnCon(key)
		end
		if type(callback) == "function" then
			callback()
		end
	end))
	return conn
end

NAgui._bindMenuMaximize = __NA_SPLIT_LAZY("part-022.lua", 99721, 104530, 0, "NA-split/common/part-022.lua:2678")

NAgui.menu = __NA_SPLIT_LAZY("part-022.lua", 104548, 110156, 0, "NA-split/common/part-022.lua:2807")

NAgui.menuv2 = __NA_SPLIT_LAZY("part-022.lua", 110176, 118153, 0, "NA-split/common/part-022.lua:2973")

NAgui.menuv3 = __NA_SPLIT_LAZY("part-022.lua", 118173, 119261, 0, "NA-split/common/part-022.lua:3216")

NAmanage.setCmdAutofillItemInteractivity = __NA_SPLIT_LAZY("part-022.lua", 119309, 120018, 0, "NA-split/common/part-022.lua:3249")

NAgui.hideFill = __NA_SPLIT_LAZY("part-022.lua", 120040, 120925, 0, "NA-split/common/part-022.lua:3282")

NAmanage.IsCmdAutofillHidden = function()
	return type(NAStuff) == "table" and NAStuff.HideCmdAutofill == true
end

NAmanage.ApplyCmdAutofillVisibility = __NA_SPLIT_LAZY("part-022.lua", 121088, 121879, 0, "NA-split/common/part-022.lua:3319")

NAmanage.SetCmdAutofillHidden = function(hidden, opts)
	opts = type(opts) == "table" and opts or {}
	NAStuff.HideCmdAutofill = hidden == true
	if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
		pcall(NAmanage.NASettingsSet, "hideCmdAutofill", NAStuff.HideCmdAutofill)
	end
	NAmanage.ApplyCmdAutofillVisibility({ refresh = opts.refresh ~= false })
	if opts.notify == true then
		DoNotif("Command autofill list "..(NAStuff.HideCmdAutofill and "hidden" or "shown"), 2)
	end
	return NAStuff.HideCmdAutofill
end

NAmanage.isCmdBarActive = function()
	if NAStuff and NAStuff.cmdBarSelected == true then
		return true
	end
	const box = NAUIMANAGER and NAUIMANAGER.cmdInput
	if not box then
		return false
	end
	local ok, focused = pcall(function()
		return box:IsFocused()
	end)
	return ok and focused == true
end

NAmanage.setCmdAutofillClickable = function(enabled)
	const isEnabled = enabled == true and not (NAmanage.IsCmdAutofillHidden and NAmanage.IsCmdAutofillHidden())
	NAStuff.cmdAutofillClickable = isEnabled

	for i = 1, #prevVisible do
		NAmanage.setCmdAutofillItemInteractivity(prevVisible[i], isEnabled)
	end
end

NAmanage.applyCmdAutofillFill = __NA_SPLIT_LAZY("part-022.lua", 123098, 125631, 0, "NA-split/common/part-022.lua:3380")

NAmanage.bindCmdAutofillFrame = __NA_SPLIT_LAZY("part-022.lua", 125668, 127545, 0, "NA-split/common/part-022.lua:3458")

NAmanage.ensureCmdAutofillSuggestionPool = __NA_SPLIT_LAZY("part-022.lua", 127593, 128726, 0, "NA-split/common/part-022.lua:3517")

NAmanage.applyCmdAutofillEntryToFrame = __NA_SPLIT_LAZY("part-022.lua", 128771, 130135, 0, "NA-split/common/part-022.lua:3565")

NAgui.loadCMDS = __NA_SPLIT_LAZY("part-022.lua", 130157, 133408, 0, "NA-split/common/part-022.lua:3606")

NAmanage.queueCommandDataBuild = NAmanage.queueCommandDataBuild or __NA_SPLIT_LAZY("part-022.lua", 133480, 134662, 0, "NA-split/common/part-022.lua:3698")

SpawnCall(function() -- plugin tester
	NAStuff._pluginTesterLoop = true
	local waitTime = 2
	local stableStreak = 0
	while NAStuff._pluginTesterLoop do
		Wait(waitTime)
		if NAmanage.isLoad and NAmanage.isLoad() then
			waitTime = 4
			stableStreak = 0
		elseif not (NAUIMANAGER and NAUIMANAGER.cmdAutofill and NAUIMANAGER.cmdAutofill.Parent) then
			waitTime = math.min(8, waitTime + 1)
		else
			if NAStuff.cmdAutofillLoading ~= true
				and type(NAmanage.isCommandDataStale) == "function"
				and NAmanage.isCommandDataStale() then
				local ok, err = pcall(function()
					if type(NAmanage.queueCommandDataBuild) == "function" then
						return NAmanage.queueCommandDataBuild()
					end
					return NAgui.loadCMDS({ force = true })
				end)
				if not ok then
					warn("[NA] Command refresh loop failed:", err)
				end
				waitTime = 2
				stableStreak = 0
			else
				stableStreak = math.min(stableStreak + 1, 20)
				waitTime = math.min(12, 2 + stableStreak * 0.5)
			end
		end
	end
end)

if NAmanage.pulseLoadingUI then
	NAmanage.pulseLoadingUI("initializing topbar and edge swipe gesture", 0.985)
end

SpawnCall(function()
	if NAmanage.Topbar_Init then
		if not (TopBarApp and TopBarApp.top and TopBarApp.top.Parent) then
			pcall(NAmanage.Topbar_Init)
		elseif NAmanage.Topbar_ClampToggle then
			pcall(NAmanage.Topbar_ClampToggle)
		end
	end
end)

SpawnCall(function()
	Wait(0.25)
	if NAmanage.SideSwipe_Init then
		if not (SideSwipeApp and SideSwipeApp.gui and SideSwipeApp.gui.Parent) then
			pcall(NAmanage.SideSwipe_Init)
		elseif NAmanage.SideSwipe_PositionHandles then
			pcall(NAmanage.SideSwipe_PositionHandles)
		end
	end
end)

cmdDefaultClear = nil
NAStuff.cmdInputSoftFocus = false
NAStuff.cmdInputSoftSelectAll = false
NAStuff.cmdInputSoftPrevTextEditable = nil
NAStuff.cmdInputSoftSinkBound = false
NAStuff.cmdInputSoftSelectionAnchor = nil
NAStuff.cmdInputSoftVisualBound = false
NAStuff.cmdInputSoftOutsideBound = false
NAStuff.cmdInputSoftCaretBlinkToken = 0
NAStuff.cmdInputSoftRepeatToken = 0
NAStuff.cmdInputSoftRepeatKey = nil
NAStuff.cmdInputSoftRepeatInput = nil
NAStuff.cmdInputSoftCursor = nil

NAmanage.CmdInputUseSoftFocus = function()
	return type(NAStuff) == "table" and NAStuff.CmdInputSafeMode ~= false
end

if type(NAStuff.CmdInputSafeMode) ~= "boolean" then
	NAStuff.CmdInputSafeMode = IsOnPC == true and IsOnMobile ~= true
end
NAStuff.MobileCmdSafeInput = NAStuff.CmdInputSafeMode ~= false
NAStuff.cmdMobileKeyboardShift = NAStuff.cmdMobileKeyboardShift == true
NAStuff.cmdMobileSelectMode = NAStuff.cmdMobileSelectMode == true

NAmanage.CmdInputGetCursor = __NA_SPLIT_LAZY("part-022.lua", 137353, 137986, 0, "NA-split/common/part-022.lua:3827")

NAmanage.CmdInputActualFocused = function()
	const box = NAUIMANAGER and NAUIMANAGER.cmdInput
	if not box then
		return false
	end
	local ok, focused = pcall(function()
		return box:IsFocused()
	end)
	return ok and focused == true
end

NAmanage.isCmdSoftInputActive = function()
	return NAStuff and NAStuff.cmdInputSoftFocus == true and NAStuff.cmdBarSelected == true
end

NAmanage.isAnyNAInputActive = function()
	if NAmanage.isCmdSoftInputActive and NAmanage.isCmdSoftInputActive() then
		return true
	end
	if NAmanage.CmdInputActualFocused and NAmanage.CmdInputActualFocused() then
		return true
	end
	if Services.UserInputService and Services.UserInputService.GetFocusedTextBox then
		local ok, focusedBox = pcall(function()
			return __lt.cm("UserInputService", "GetFocusedTextBox")
		end)
		if ok and focusedBox then
			return true
		end
	end
	return false
end


NAmanage.CmdInputStopKeyRepeat = function()
	if type(NAStuff) ~= "table" then
		return
	end
	NAStuff.cmdInputSoftRepeatToken = (tonumber(NAStuff.cmdInputSoftRepeatToken) or 0) + 1
	NAStuff.cmdInputSoftRepeatKey = nil
	NAStuff.cmdInputSoftRepeatInput = nil
end

NAmanage.CmdInputStartKeyRepeat = __NA_SPLIT_LAZY("part-022.lua", 139198, 140546, 0, "NA-split/common/part-022.lua:3895")

NAmanage.CmdInputGetSoftSinkInputs = __NA_SPLIT_LAZY("part-022.lua", 140588, 141137, 0, "NA-split/common/part-022.lua:3939")

NAmanage.CmdInputBindSoftSink = __NA_SPLIT_LAZY("part-022.lua", 141174, 143624, 0, "NA-split/common/part-022.lua:3964")

NAgui.CmdMobileKeyboardHide = function()
	const gui = NAStuff and NAStuff.cmdMobileKeyboardGui
	if gui and gui.Parent then
		pcall(function()
			gui.Enabled = false
		end)
	end
	NAStuff.cmdMobileKeyboardVisible = false
end

NAgui.CmdMobileKeyboardGetRows = __NA_SPLIT_LAZY("part-022.lua", 143896, 147829, 0, "NA-split/common/part-022.lua:4047")
NAgui.CmdMobileKeyboardRefresh = function()
	const root = NAStuff and NAStuff.cmdMobileKeyboardFrame
	if not root then
		return
	end
	if NAgui.CmdMobileKeyboardBuild then
		NAgui.CmdMobileKeyboardBuild(root)
	end
end

NAgui.CmdMobileKeyboardShow = __NA_SPLIT_LAZY("part-022.lua", 148090, 158824, 0, "NA-split/common/part-022.lua:4136")

NAmanage.GuiPointInside = NAmanage.GuiPointInside or function(obj, pos)
	if not (obj and obj.Parent and obj:IsA("GuiObject") and pos) then
		return false
	end
	const x = tonumber(pos.X) or 0
	const y = tonumber(pos.Y) or 0
	const p = obj.AbsolutePosition
	const s = obj.AbsoluteSize
	return x >= p.X and y >= p.Y and x <= (p.X + s.X) and y <= (p.Y + s.Y)
end

NAmanage.CmdInputPointInsideSafeArea = __NA_SPLIT_LAZY("part-022.lua", 159239, 159974, 0, "NA-split/common/part-022.lua:4453")

NAmanage.CmdInputClearSoftSelection = function(updateVisual)
	NAStuff.cmdInputSoftSelectAll = false
	NAStuff.cmdInputSoftSelectionAnchor = nil
	const box = NAUIMANAGER and NAUIMANAGER.cmdInput
	if box then
		pcall(function()
			box.SelectionStart = -1
		end)
	end
	if updateVisual ~= false and NAmanage.CmdInputUpdateSoftVisual then
		NAmanage.CmdInputUpdateSoftVisual()
	end
end

NAmanage.CmdInputGetSelectionRange = __NA_SPLIT_LAZY("part-022.lua", 160411, 161074, 0, "NA-split/common/part-022.lua:4491")

NAmanage.CmdInputDeleteSelection = function(box, recordUndo)
	box = box or (NAUIMANAGER and NAUIMANAGER.cmdInput)
	if not box then
		return false
	end
	local s, e = NAmanage.CmdInputGetSelectionRange(box)
	if not s then
		return false
	end
	const text = tostring(box.Text or "")
	if recordUndo ~= false and NAmanage.CmdInputPushUndo then
		NAmanage.CmdInputPushUndo(box)
	end
	box.Text = text:sub(1, s - 1)..text:sub(e)
	NAmanage.CmdInputClearSoftSelection(false)
	NAmanage.CmdInputSetCursor(box, s, false)
	return true
end

NAmanage.CmdInputMeasureTextWidth = __NA_SPLIT_LAZY("part-022.lua", 161659, 162320, 0, "NA-split/common/part-022.lua:4532")

NAmanage.CmdInputEnsureSoftVisual = __NA_SPLIT_LAZY("part-022.lua", 162361, 164080, 0, "NA-split/common/part-022.lua:4555")

NAmanage.CmdInputUpdateSoftVisual = __NA_SPLIT_LAZY("part-022.lua", 164121, 168056, 0, "NA-split/common/part-022.lua:4609")

NAmanage.CmdInputStartCaretBlink = __NA_SPLIT_LAZY("part-022.lua", 168096, 168654, 0, "NA-split/common/part-022.lua:4699")

NAmanage.CmdInputBindOutsideSoftBlur = __NA_SPLIT_LAZY("part-022.lua", 168698, 169825, 0, "NA-split/common/part-022.lua:4716")

NAgui.CmdInputSoftOverlaySet = __NA_SPLIT_LAZY("part-022.lua", 169861, 171698, 0, "NA-split/common/part-022.lua:4750")

NAmanage.CmdInputSetRealTextHidden = __NA_SPLIT_LAZY("part-022.lua", 171740, 172743, 0, "NA-split/common/part-022.lua:4810")

NAmanage.CmdSoftInputStart = __NA_SPLIT_LAZY("part-022.lua", 172777, 174464, 0, "NA-split/common/part-022.lua:4844")

NAmanage.CmdSoftInputStop = __NA_SPLIT_LAZY("part-022.lua", 174497, 175583, 0, "NA-split/common/part-022.lua:4898")

NAmanage.SetCmdInputSafeMode = __NA_SPLIT_LAZY("part-022.lua", 175619, 177183, 0, "NA-split/common/part-022.lua:4932")

NAmanage.CmdInputSetCursor = __NA_SPLIT_LAZY("part-022.lua", 177217, 178182, 0, "NA-split/common/part-022.lua:4979")
NAmanage.CmdInputCaptureState = __NA_SPLIT_LAZY("part-022.lua", 178217, 178824, 0, "NA-split/common/part-022.lua:5012")

NAmanage.CmdInputStatesEqual = function(a, b)
	return type(a) == "table"
		and type(b) == "table"
		and tostring(a.text or "") == tostring(b.text or "")
		and tonumber(a.cursor) == tonumber(b.cursor)
		and tonumber(a.anchor) == tonumber(b.anchor)
		and (a.selectAll == true) == (b.selectAll == true)
end

NAmanage.CmdInputResetHistory = function(box)
	const state = NAmanage.CmdInputCaptureState(box)
	NAStuff.cmdInputUndoStack = state and { state } or {}
	NAStuff.cmdInputRedoStack = {}
end

NAmanage.CmdInputPushUndo = __NA_SPLIT_LAZY("part-022.lua", 179365, 179919, 0, "NA-split/common/part-022.lua:5047")

NAmanage.CmdInputApplyState = __NA_SPLIT_LAZY("part-022.lua", 179954, 180626, 0, "NA-split/common/part-022.lua:5069")

NAmanage.CmdInputUndo = __NA_SPLIT_LAZY("part-022.lua", 180655, 181180, 0, "NA-split/common/part-022.lua:5090")

NAmanage.CmdInputRedo = __NA_SPLIT_LAZY("part-022.lua", 181209, 181728, 0, "NA-split/common/part-022.lua:5108")

NAmanage.CmdInputIsWordChar = function(ch)
	return type(ch) == "string" and ch:match("[%w_]") ~= nil
end

NAmanage.CmdInputFindWordLeft = function(text, cursor)
	text = tostring(text or "")
	cursor = math.clamp(tonumber(cursor) or (#text + 1), 1, #text + 1)
	local i = cursor - 1
	while i > 1 and text:sub(i - 1, i - 1):match("%s") do
		i -= 1
	end
	while i > 1 and NAmanage.CmdInputIsWordChar(text:sub(i - 1, i - 1)) do
		i -= 1
	end
	return math.clamp(i, 1, #text + 1)
end

NAmanage.CmdInputFindWordRight = function(text, cursor)
	text = tostring(text or "")
	cursor = math.clamp(tonumber(cursor) or (#text + 1), 1, #text + 1)
	local i = cursor
	const len = #text
	while i <= len and text:sub(i, i):match("%s") do
		i += 1
	end
	while i <= len and NAmanage.CmdInputIsWordChar(text:sub(i, i)) do
		i += 1
	end
	return math.clamp(i, 1, len + 1)
end

NAmanage.CmdInputDeleteWordBack = __NA_SPLIT_LAZY("part-022.lua", 182648, 183381, 0, "NA-split/common/part-022.lua:5157")

NAmanage.CmdInputDeleteWordForward = __NA_SPLIT_LAZY("part-022.lua", 183423, 184158, 0, "NA-split/common/part-022.lua:5180")

NAmanage.CmdInputInsertText = __NA_SPLIT_LAZY("part-022.lua", 184193, 184957, 0, "NA-split/common/part-022.lua:5203")

NAmanage.CmdInputDeleteBack = __NA_SPLIT_LAZY("part-022.lua", 184992, 185614, 0, "NA-split/common/part-022.lua:5226")

NAmanage.CmdInputDeleteForward = __NA_SPLIT_LAZY("part-022.lua", 185652, 186277, 0, "NA-split/common/part-022.lua:5247")

NAmanage.CmdInputKeyToChar = __NA_SPLIT_LAZY("part-022.lua", 186311, 188649, 0, "NA-split/common/part-022.lua:5268")


NAmanage.CmdInputGetSelectedText = function(box)
	box = box or (NAUIMANAGER and NAUIMANAGER.cmdInput)
	if not box then
		return ""
	end
	local s, e = NAmanage.CmdInputGetSelectionRange(box)
	if not s or not e or e <= s then
		return ""
	end
	const text = tostring(box.Text or "")
	return text:sub(s, e - 1)
end

NAmanage.CmdInputGetClipboardSet = function()
	for _, fn in { "setclipboard", "toclipboard", "set_clipboard" } do
		local value = rawget(_na_boot.hostEnv, fn)
		if type(value) == "function" then
			return value
		end
		if type(_G) == "table" then
			value = rawget(_G, fn)
			if type(value) == "function" then
				return value
			end
		end
	end
	if type(setclipboard) == "function" then
		return setclipboard
	end
	if type(toclipboard) == "function" then
		return toclipboard
	end
	return nil
end

NAmanage.CmdInputGetClipboardGet = function()
	for _, fn in { "getclipboard", "get_clipboard", "readclipboard" } do
		local value = rawget(_na_boot.hostEnv, fn)
		if type(value) == "function" then
			return value
		end
		if type(_G) == "table" then
			value = rawget(_G, fn)
			if type(value) == "function" then
				return value
			end
		end
	end
	if type(getclipboard) == "function" then
		return getclipboard
	end
	if type(readclipboard) == "function" then
		return readclipboard
	end
	return nil
end

NAmanage.CmdInputCopySelection = function()
	const selected = NAmanage.CmdInputGetSelectedText()
	if selected == "" then
		return true
	end
	const setter = NAmanage.CmdInputGetClipboardSet and NAmanage.CmdInputGetClipboardSet()
	if type(setter) == "function" then
		pcall(setter, selected)
	end
	return true
end

NAmanage.CmdInputCutSelection = function()
	const selected = NAmanage.CmdInputGetSelectedText()
	if selected ~= "" then
		const setter = NAmanage.CmdInputGetClipboardSet and NAmanage.CmdInputGetClipboardSet()
		if type(setter) == "function" then
			pcall(setter, selected)
		end
		NAmanage.CmdInputDeleteSelection()
	end
	return true
end

NAmanage.CmdInputNotifyMissingClipboardGet = function()
	const now = os.clock()
	if tonumber(NAStuff.cmdInputClipboardGetWarnAt) and now - NAStuff.cmdInputClipboardGetWarnAt < 1.25 then
		return
	end
	NAStuff.cmdInputClipboardGetWarnAt = now
	if type(DoNotif) == "function" then
		DoNotif("Your executor does not support getclipboard, so Ctrl+V cannot paste in Safe Command Input.", 2)
	end
end

NAmanage.CmdInputPasteClipboard = function()
	const getter = NAmanage.CmdInputGetClipboardGet and NAmanage.CmdInputGetClipboardGet()
	if type(getter) ~= "function" then
		if NAmanage.CmdInputNotifyMissingClipboardGet then
			NAmanage.CmdInputNotifyMissingClipboardGet()
		end
		return true
	end
	local ok, value = pcall(getter)
	if not ok or value == nil then
		return true
	end
	value = tostring(value):gsub("\r\n", " "):gsub("[\r\n]", " ")
	if value ~= "" then
		NAmanage.CmdInputInsertText(value)
	end
	return true
end

NAmanage.CmdInputRefreshPredictionNow = __NA_SPLIT_LAZY("part-022.lua", 191692, 192300, 0, "NA-split/common/part-022.lua:5413")

NAmanage.CmdInputApplyPrediction = __NA_SPLIT_LAZY("part-022.lua", 192340, 193250, 0, "NA-split/common/part-022.lua:5434")

NAmanage.CmdInputSubmit = __NA_SPLIT_LAZY("part-022.lua", 193281, 194014, 0, "NA-split/common/part-022.lua:5464")

NAmanage.HandleCmdSoftInput = __NA_SPLIT_LAZY("part-022.lua", 194049, 198509, 0, "NA-split/common/part-022.lua:5491")

NAgui.ensureCmdFocus = __NA_SPLIT_LAZY("part-022.lua", 198537, 199130, 0, "NA-split/common/part-022.lua:5601")

NAgui.barSelect = __NA_SPLIT_LAZY("part-022.lua", 199153, 201527, 0, "NA-split/common/part-022.lua:5622")

NAgui.activateCmdInput = __NA_SPLIT_LAZY("part-022.lua", 201557, 202963, 0, "NA-split/common/part-022.lua:5688")

NAgui.barDeselect = __NA_SPLIT_LAZY("part-022.lua", 202988, 205721, 0, "NA-split/common/part-022.lua:5744")

--[[ AUTOFILL SEARCHER ]]--
fixStupidSearchGoober = __NA_SPLIT_LAZY("part-022.lua", 205755, 206641, 205785, "NA-split/common/part-022.lua:5829")

NAmanage.computeScore=__NA_SPLIT_LAZY("part-022.lua", 206668, 208492, 0, "NA-split/common/part-022.lua:5871")

NAmanage.performSearch = __NA_SPLIT_LAZY("part-022.lua", 208522, 215863, 0, "NA-split/common/part-022.lua:5933")

NAgui.searchCommands = __NA_SPLIT_LAZY("part-022.lua", 215891, 217560, 0, "NA-split/common/part-022.lua:6168")
