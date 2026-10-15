NAmanage.ScriptHub_DownloadImage = __NA_SPLIT_LAZY("part-020.lua", 36, 2379, 0, "NA-split/common/part-020.lua:1")

NAmanage.ScriptHub_ApplyImage = function(imageLabel, asset)
	if not (imageLabel and imageLabel:IsA("ImageLabel") and type(asset) == "string" and asset ~= "") then
		return
	end
	imageLabel.Image = asset
	imageLabel.ImageTransparency = math.clamp(tonumber(imageLabel:GetAttribute("NAScriptHubLoadedTransparency")) or 0, 0, 1)
end

NAmanage.ScriptHub_LoadImage = __NA_SPLIT_LAZY("part-020.lua", 2753, 3945, 0, "NA-split/common/part-020.lua:95")

NAmanage.ScriptHub_SetActionText = function(button, text, iconName)
	if not button then
		return
	end
	if type(iconName) == "string" and iconName ~= "" then
		const iconFont = BUILDER_ICON_FONT_PATH or "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
		button.RichText = true
		button.Text = Format('<font family="%s">%s</font>  %s', iconFont, iconName, tostring(text or ""))
	else
		button.RichText = false
		button.Text = tostring(text or "")
	end
end

NAmanage.ScriptHub_CreateActionButton = __NA_SPLIT_LAZY("part-020.lua", 4495, 5356, 0, "NA-split/common/part-020.lua:145")

NAmanage.ScriptHub_CreateCard = __NA_SPLIT_LAZY("part-020.lua", 5393, 16150, 0, "NA-split/common/part-020.lua:167")

NAmanage.ScriptHub_Render = __NA_SPLIT_LAZY("part-020.lua", 16183, 17688, 0, "NA-split/common/part-020.lua:387")

NAmanage.ScriptHub_FetchCatalogGameIcons = __NA_SPLIT_LAZY("part-020.lua", 17736, 19237, 0, "NA-split/common/part-020.lua:425")

NAmanage.ScriptHub_FetchCatalogGameNames = __NA_SPLIT_LAZY("part-020.lua", 19285, 20897, 0, "NA-split/common/part-020.lua:471")

NAmanage.ScriptHub_LoadSupported = __NA_SPLIT_LAZY("part-020.lua", 20937, 25053, 0, "NA-split/common/part-020.lua:523")

NAmanage.ScriptHub_ResolveScriptBloxPlaceId = __NA_SPLIT_LAZY("part-020.lua", 25104, 26080, 0, "NA-split/common/part-020.lua:620")

NAmanage.ScriptHub_ResolveRobloxScriptsPlaceId = __NA_SPLIT_LAZY("part-020.lua", 26134, 28224, 0, "NA-split/common/part-020.lua:646")

NAmanage.ScriptHub_HydratePlaceIds = __NA_SPLIT_LAZY("part-020.lua", 28266, 29410, 0, "NA-split/common/part-020.lua:699")

NAmanage.ScriptHub_BuildURL = __NA_SPLIT_LAZY("part-020.lua", 29445, 30932, 0, "NA-split/common/part-020.lua:744")

NAmanage.ScriptHub_ParseResponse = __NA_SPLIT_LAZY("part-020.lua", 30972, 33399, 0, "NA-split/common/part-020.lua:781")

NAmanage.ScriptHub_Fetch = __NA_SPLIT_LAZY("part-020.lua", 33431, 35944, 0, "NA-split/common/part-020.lua:819")

NAmanage.ScriptHub_SearchInput = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const query = ui and ui.searchBox and ui.searchBox.Text or ""
	if hub.tabMode == "supported" then
		return NAmanage.ScriptHub_LoadSupported(query, 1)
	elseif hub.tabMode == "saved" then
		return NAmanage.ScriptHub_LoadSaved(query, 1)
	end
	return NAmanage.ScriptHub_Fetch(query, 1)
end

NAmanage.ScriptHub_RequestPage = function(page)
	const hub = NAmanage.ScriptHub
	if hub.searching or #hub.entries == 0 then
		return
	end
	page = math.clamp(math.floor(tonumber(page) or hub.page), 1, math.max(hub.totalPages, 1))
	if page ~= hub.page then
		if hub.tabMode == "supported" then
			NAmanage.ScriptHub_LoadSupported(hub.query, page)
		elseif hub.tabMode == "saved" then
			NAmanage.ScriptHub_LoadSaved(hub.query, page)
		else
			NAmanage.ScriptHub_Fetch(hub.query, page)
		end
	end
end

NAmanage.ScriptHub_Init = __NA_SPLIT_LAZY("part-020.lua", 36916, 41490, 0, "NA-split/common/part-020.lua:916")

NAmanage.ScriptHub_Toggle = __NA_SPLIT_LAZY("part-020.lua", 41523, 42435, 0, "NA-split/common/part-020.lua:1030")

do
	const perf = NAStuff and NAStuff.StartupPerformance
	if type(perf) == "table" then
		perf.uiManagerElapsed = os.clock() - uiManagerBuildStart
	end
	pcall(function()
		const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe()
		if type(probe) == "table" and type(probe.mark) == "function" then
			probe.mark("ui_manager_done")
		end
	end)
end

NAmanage.EnsurePluginsWindow = NAmanage.EnsurePluginsWindow or __NA_SPLIT_LAZY("part-020.lua", 42883, 48739, 0, "NA-split/common/part-020.lua:1074")

NAmanage.EnsurePluginsWindow()

originalIO.resizeCursors = function(key, fallback)
	const asset = NAmanage.getNAImageAsset(key, nil)
	if type(asset) == "string" and asset ~= "" then
		return asset
	end;
	return fallback;
end;

NAStuff.resizeVerticalAsset = originalIO.resizeCursors("ResizeVertical", "rbxassetid://2911850935")
NAStuff.resizeHorizontalAsset = originalIO.resizeCursors("ResizeHorizontal", "rbxassetid://2911851464")
NAStuff.resizeDiagonal1Asset = originalIO.resizeCursors("ResizeDiagonal1", "rbxassetid://2911851859")
NAStuff.resizeDiagonal2Asset = originalIO.resizeCursors("ResizeDiagonal2", "rbxassetid://2911852219")

resizeXY = {
	Top = {
		Vector2.new(0, -1),
		Vector2.new(0, -1),
		NAStuff.resizeVerticalAsset
	},
	Bottom = {
		Vector2.new(0, 1),
		Vector2.new(0, 0),
		NAStuff.resizeVerticalAsset
	},
	Left = {
		Vector2.new(-1, 0),
		Vector2.new(1, 0),
		NAStuff.resizeHorizontalAsset
	},
	Right = {
		Vector2.new(1, 0),
		Vector2.new(0, 0),
		NAStuff.resizeHorizontalAsset
	},
	TopLeft = {
		Vector2.new(-1, -1),
		Vector2.new(1, -1),
		NAStuff.resizeDiagonal2Asset
	},
	TopRight = {
		Vector2.new(1, -1),
		Vector2.new(0, -1),
		NAStuff.resizeDiagonal1Asset
	},
	BottomLeft = {
		Vector2.new(-1, 1),
		Vector2.new(1, 0),
		NAStuff.resizeDiagonal1Asset
	},
	BottomRight = {
		Vector2.new(1, 1),
		Vector2.new(0, 0),
		NAStuff.resizeDiagonal2Asset
	}
};

NAmanage.IsLegacyCommandUI = function()
	return type(NAStuff) == "table" and NAStuff.LegacyCommandUI == true
end

NAmanage.ApplyCmdAutofillFrameMode = __NA_SPLIT_LAZY("part-020.lua", 50336, 53397, 0, "NA-split/common/part-020.lua:1285")

NAmanage.ApplyCommandPredictionMode = __NA_SPLIT_LAZY("part-020.lua", 53440, 54785, 0, "NA-split/common/part-020.lua:1355")

NAmanage.ApplyCommandUIMode = __NA_SPLIT_LAZY("part-020.lua", 54820, 62673, 0, "NA-split/common/part-020.lua:1393")

NAmanage.SetLegacyCommandUI = __NA_SPLIT_LAZY("part-020.lua", 62708, 63516, 0, "NA-split/common/part-020.lua:1564")

NAmanage.ApplyCommandUIMode({ skipPosition = true })

do
	const legacy = NAmanage.IsLegacyCommandUI()
	const fallbackFillSize = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0)
	const rightFill = NAUIMANAGER and NAUIMANAGER.rightFill
	const leftFill = NAUIMANAGER and NAUIMANAGER.leftFill
	fillSizes = {
		right = rightFill and rightFill.Size or fallbackFillSize,
		left = leftFill and leftFill.Size or fallbackFillSize
	}
	const centerBar = NAUIMANAGER and NAUIMANAGER.centerBar
	cmdBarExpandedSize = legacy and UDim2.new(0, 280, 1, 10) or (centerBar and centerBar.Size or UDim2.new(0, 520, 1, 0))
end
NAmanage.PositionCmdBarAtViewportCenter = __NA_SPLIT_LAZY("part-020.lua", 64194, 67795, 0, "NA-split/common/part-020.lua:1600")
NAmanage.PositionCmdBarAtViewportCenter()
if Services.Workspace and Services.Workspace.CurrentCamera then
	NAlib.connect("CmdBarViewportCenter", Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
end
if NAUIMANAGER.AUTOSCALER then
	NAlib.connect("CmdBarUIScale", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
end
if Services.GuiService then
	pcall(function()
		NAlib.connect("CmdBarInsetCenter", Services.GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
	end)
end
if NAUIMANAGER.cmdExample then
	NAUIMANAGER.cmdExample.Parent = nil;
end;
if NAUIMANAGER.chatExample then
	NAUIMANAGER.chatExample.Parent = nil;
end;
if NAUIMANAGER.NAconsoleExample then
	NAUIMANAGER.NAconsoleExample.Parent = nil;
end;
if NAUIMANAGER.commandExample then
	NAUIMANAGER.commandExample.Parent = nil;
end;
if NAUIMANAGER.resizeFrame then
	NAUIMANAGER.resizeFrame.Parent = nil;
end;
if NAUIMANAGER.SettingsButton then
	NAUIMANAGER.SettingsButton.Parent = nil;
end;
if NAUIMANAGER.SettingsColorPicker then
	NAUIMANAGER.SettingsColorPicker.Parent = nil;
end;
if NAUIMANAGER.SettingsSectionTitle then
	NAUIMANAGER.SettingsSectionTitle.Parent = nil;
end;
if NAUIMANAGER.SettingsToggle then
	NAUIMANAGER.SettingsToggle.Parent = nil;
end;
if NAUIMANAGER.SettingsInput then
	NAUIMANAGER.SettingsInput.Parent = nil;
end;
if NAUIMANAGER.SettingsKeybind then
	NAUIMANAGER.SettingsKeybind.Parent = nil;
end;
if NAUIMANAGER.SettingsSlider then
	NAUIMANAGER.SettingsSlider.Parent = nil;
end;
if NAUIMANAGER.SettingsDropdown then
	NAUIMANAGER.SettingsDropdown.Parent = nil;
end;
if NAUIMANAGER.SettingsTabButton then
	NAUIMANAGER.SettingsTabButton.Parent = nil;
end;
if NAUIMANAGER.WPFrame then
	NAUIMANAGER.WPFrame.Parent = nil;
end;
templates = {
	Button = NAUIMANAGER.SettingsButton,
	ColorPicker = NAUIMANAGER.SettingsColorPicker,
	SectionTitle = NAUIMANAGER.SettingsSectionTitle,
	Toggle = NAUIMANAGER.SettingsToggle,
	Input = NAUIMANAGER.SettingsInput,
	Keybind = NAUIMANAGER.SettingsKeybind,
	Slider = NAUIMANAGER.SettingsSlider,
	Dropdown = NAUIMANAGER.SettingsDropdown,
	WaypointerFrame = NAUIMANAGER.WPFrame
};
TabManager = {
	holder = NAUIMANAGER.SettingsTabs,
	container = NAUIMANAGER.SettingsPages,
	template = NAUIMANAGER.SettingsTabButton,
	defaultPage = NAUIMANAGER.SettingsList,
	tabs = {},
	order = {},
	current = nil,
	fallback = nil,
	fallbackIndex = 0,
	lastNonAll = nil
};

NAmanage.SettingsTabLayout = NAmanage.SettingsTabLayout or {}
do
	const layoutState = NAmanage.SettingsTabLayout

	layoutState.IsHorizontal = function()
		return NAStuff.LegacyHorizontalSettingsTabs == true
	end

	layoutState.IsCompact = function()
		return layoutState.IsHorizontal() ~= true and NAStuff.SettingsSidebarCompactMode == true
	end

	layoutState.GetScale = function()
		local scale = NAUIMANAGER and NAUIMANAGER.AUTOSCALER and tonumber(NAUIMANAGER.AUTOSCALER.Scale) or tonumber(NAUIScale) or 1
		if not scale or scale <= 0 then
			scale = 1
		end
		return scale
	end

	layoutState.CapturePreferredSize = function(force)
		const frame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
		if not frame then
			return layoutState.preferredSize
		end
		if not force and layoutState.preferredSize then
			return layoutState.preferredSize
		end
		const size = frame.Size
		local width = tonumber(size.X.Offset) or 0
		local height = tonumber(size.Y.Offset) or 0
		if width <= 0 or height <= 0 then
			const logical = NAmanage.GetLogicalAbsoluteSize and NAmanage.GetLogicalAbsoluteSize(frame) or Vector2.new(720, 480)
			width = math.max(1, tonumber(logical.X) or 720)
			height = math.max(1, tonumber(logical.Y) or 480)
		end
		layoutState.preferredSize = Vector2.new(width, height)
		return layoutState.preferredSize
	end

	layoutState.FitFrameToViewport = function()
		const frame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
		if not frame or layoutState.internalSizeChange == true then
			return false
		end
		if NAmanage.GetAttr and (NAmanage.GetAttr(frame, "NAMenuMaximized") == true or NAmanage.GetAttr(frame, "NAMenuMinimized") == true) then
			return false
		end
		const preferred = layoutState.CapturePreferredSize(false)
		if not preferred then
			return false
		end
		local viewport = NAStuff and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI.AbsoluteSize or nil
		if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
			viewport = Services.Workspace and Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		end
		const scale = layoutState.GetScale()
		const maxWidth = math.max(220, math.floor(((viewport.X - 24) / scale) + 0.5))
		const maxHeight = math.max(160, math.floor(((viewport.Y - 24) / scale) + 0.5))
		const targetWidth = math.min(preferred.X, maxWidth)
		const targetHeight = math.min(preferred.Y, maxHeight)
		const current = frame.Size
		if math.abs((tonumber(current.X.Offset) or 0) - targetWidth) < 1 and math.abs((tonumber(current.Y.Offset) or 0) - targetHeight) < 1 then
			return false
		end
		layoutState.internalSizeChange = true
		frame.Size = UDim2.fromOffset(targetWidth, targetHeight)
		layoutState.internalSizeChange = false
		return true
	end

	layoutState.GetLogicalSize = function(inst, fallback)
		if inst and type(NAmanage.GetLogicalAbsoluteSize) == "function" then
			local ok, size = pcall(NAmanage.GetLogicalAbsoluteSize, inst)
			if ok and typeof(size) == "Vector2" and size.X > 0 and size.Y > 0 then
				return size
			end
		end
		return fallback or Vector2.new(700, 414)
	end

	layoutState.StyleButton = __NA_SPLIT_LAZY("part-020.lua", 73618, 74845, 0, "NA-split/common/part-020.lua:1839")

	layoutState.UpdateTabCanvas = function(resetPosition)
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		if not (tabList and tabList:IsA("ScrollingFrame")) then
			return false
		end
		const listLayout = tabList:FindFirstChildWhichIsA("UIListLayout")
		if not listLayout then
			return false
		end
		local scale = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(tabList) or layoutState.GetScale()
		if not scale or scale <= 0 then
			scale = 1
		end
		const content = listLayout.AbsoluteContentSize
		const padding = tabList:FindFirstChildWhichIsA("UIPadding")
		local padX = 0
		local padY = 0
		if padding then
			padX = (padding.PaddingLeft.Offset or 0) + (padding.PaddingRight.Offset or 0)
			padY = (padding.PaddingTop.Offset or 0) + (padding.PaddingBottom.Offset or 0)
		end
		const horizontal = layoutState.IsHorizontal()
		tabList.AutomaticCanvasSize = Enum.AutomaticSize.None
		if horizontal then
			const width = math.max(0, math.ceil((content.X / scale) + padX + 2))
			tabList.CanvasSize = UDim2.fromOffset(width, 0)
		else
			const height = math.max(0, math.ceil((content.Y / scale) + padY + 2))
			tabList.CanvasSize = UDim2.fromOffset(0, height)
		end
		Defer(function()
			if not (tabList and tabList.Parent) then
				return
			end
			pcall(function() tabList:ResetScrollVelocity() end)
			if resetPosition then
				tabList.CanvasPosition = Vector2.new(0, 0)
				return
			end
			const maxX = math.max(0, tabList.AbsoluteCanvasSize.X - tabList.AbsoluteWindowSize.X)
			const maxY = math.max(0, tabList.AbsoluteCanvasSize.Y - tabList.AbsoluteWindowSize.Y)
			const pos = tabList.CanvasPosition
			tabList.CanvasPosition = Vector2.new(math.clamp(pos.X, 0, maxX), math.clamp(pos.Y, 0, maxY))
		end)
		return true
	end

	layoutState.SyncTabButtons = function(horizontal)
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		if not tabList then
			return
		end
		if TabManager and type(TabManager.tabs) == "table" then
			for _, info in TabManager.tabs do
				if info and info.button then
					if info.button.Parent ~= tabList then
						info.button.Parent = tabList
					end
					info.button.Visible = true
					layoutState.StyleButton(info.button, horizontal)
					if originalIO and type(originalIO.applyTabDisplayText) == "function" then
						originalIO.applyTabDisplayText(info, {
							isActive = info._isActive,
							defaultColor = NAUISTROKER or DEFAULT_UI_STROKE_COLOR
						})
					end
				end
			end
		end
	end

	layoutState.EnsureCompactToggleButton = function(sidebar)
		if not (sidebar and sidebar:IsA("GuiObject")) then
			return nil
		end
		local button = sidebar:FindFirstChild("CompactModeToggle")
		if button and not button:IsA("TextButton") then
			pcall(function() button:Destroy() end)
			button = nil
		end
		if not button then
			button = Instance.new("TextButton")
			button.Name = "CompactModeToggle"
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -7)
			button.Size = UDim2.new(1, -14, 0, 32)
			button.BorderSizePixel = 0
			button.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
			button.BackgroundTransparency = 0.12
			button.AutoButtonColor = false
			button.TextColor3 = Color3.fromRGB(235, 235, 245)
			button.TextSize = 13
			button.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
			button.ZIndex = 8
			button.Parent = sidebar

			const corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = button

			const stroke = Instance.new("UIStroke")
			stroke.Name = "UIStroker"
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = 1
			stroke.Transparency = 0.34
			stroke.Color = NAUISTROKER or DEFAULT_UI_STROKE_COLOR or Color3.fromRGB(155, 100, 255)
			stroke.Parent = button
			if NAgui and type(NAgui.RegisterColoredStroke) == "function" then
				NAgui.RegisterColoredStroke(stroke)
			end

			MouseButtonFix(button, function()
				if layoutState.IsHorizontal() then
					return
				end
				if type(NAmanage.SetSettingsSidebarCompact) == "function" then
					NAmanage.SetSettingsSidebarCompact(not NAStuff.SettingsSidebarCompactMode, { save = true })
				else
					NAStuff.SettingsSidebarCompactMode = not NAStuff.SettingsSidebarCompactMode
					layoutState.Apply()
				end
			end)
		end
		return button
	end

	layoutState.Apply = function(opts)
		opts = type(opts) == "table" and opts or {}
		const tabContainer = NAUIMANAGER and NAUIMANAGER.SettingsTabContainer
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		const searchBox = NAUIMANAGER and NAUIMANAGER.SettingsSearchBox
		const pages = NAUIMANAGER and NAUIMANAGER.SettingsPages
		if not (tabContainer and tabList and searchBox and pages) then
			return false
		end

		const horizontal = layoutState.IsHorizontal()
		const compact = layoutState.IsCompact()
		const listLayout = tabList:FindFirstChildWhichIsA("UIListLayout")
		const sidebar = tabContainer:FindFirstChild("SidebarSurface")
		const compactToggle = layoutState.EnsureCompactToggleButton(sidebar)

		const modeChanged = layoutState.lastHorizontal ~= nil and layoutState.lastHorizontal ~= horizontal
		layoutState.lastHorizontal = horizontal
		tabList.AutomaticCanvasSize = Enum.AutomaticSize.None
		tabList.CanvasSize = UDim2.fromOffset(0, 0)
		tabList.ElasticBehavior = Enum.ElasticBehavior.Never
		tabList.ScrollingEnabled = true
		tabList.ZIndex = 5

		if horizontal then
			if sidebar and sidebar:IsA("GuiObject") then
				sidebar.Visible = false
			end
			if compactToggle then
				compactToggle.Visible = false
			end
			tabList.Visible = true
			tabList.ScrollingDirection = Enum.ScrollingDirection.X
			tabList.Size = UDim2.new(1, -16, 0, 40)
			tabList.Position = UDim2.new(0, 8, 0, 8)
			tabList.ScrollBarThickness = 2
			if listLayout then
				listLayout.FillDirection = Enum.FillDirection.Horizontal
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
				listLayout.Padding = UDim.new(0, 6)
			end
			searchBox.Position = UDim2.new(0, 8, 0, 56)
			searchBox.Size = UDim2.new(1, -16, 0, 36)
			pages.Position = UDim2.new(0, 8, 0, 100)
			pages.Size = UDim2.new(1, -16, 1, -108)
		else
			const logical = layoutState.GetLogicalSize(tabContainer, Vector2.new(700, 414))
			const minSidebar = IsOnMobile and 132 or 148
			const maxSidebar = IsOnMobile and 160 or 190
			const expandedWidth = math.clamp(math.floor((logical.X * 0.25) + 0.5), minSidebar, maxSidebar)
			const sidebarWidth = compact and (IsOnMobile and 54 or 58) or expandedWidth
			const contentX = sidebarWidth + 14
			if sidebar and sidebar:IsA("GuiObject") then
				sidebar.Visible = true
				sidebar.Position = UDim2.new(0, 4, 0, 4)
				sidebar.Size = UDim2.new(0, sidebarWidth, 1, -8)
			end
			if compactToggle then
				compactToggle.Visible = true
				compactToggle.Size = compact and UDim2.new(0, 40, 0, 32) or UDim2.new(1, -14, 0, 32)
				compactToggle.Text = compact and ">>" or "<<  Compact"
				compactToggle.TextSize = compact and 15 or 13
			end
			tabList.Visible = true
			tabList.ScrollingDirection = Enum.ScrollingDirection.Y
			tabList.Size = UDim2.new(0, compact and 46 or math.max(104, sidebarWidth - 8), 1, -56)
			tabList.Position = UDim2.new(0, compact and 6 or 8, 0, 8)
			tabList.ScrollBarThickness = compact and 0 or 2
			if listLayout then
				listLayout.FillDirection = Enum.FillDirection.Vertical
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
				listLayout.Padding = UDim.new(0, 5)
			end
			searchBox.Position = UDim2.new(0, contentX, 0, 8)
			searchBox.Size = UDim2.new(1, -(contentX + 8), 0, 36)
			pages.Position = UDim2.new(0, contentX, 0, 52)
			pages.Size = UDim2.new(1, -(contentX + 8), 1, -60)
		end

		layoutState.StyleButton(TabManager and TabManager.template, horizontal)
		layoutState.SyncTabButtons(horizontal)
		const resetCanvas = opts.resetCanvas == true or modeChanged
		if resetCanvas then
			tabList.CanvasPosition = Vector2.new(0, 0)
		end
		Defer(function()
			if layoutState and type(layoutState.SyncTabButtons) == "function" then
				layoutState.SyncTabButtons(horizontal)
			end
			if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
				layoutState.UpdateTabCanvas(resetCanvas)
			end
		end)

		if NAUIMANAGER.SettingsList and type(updateCanvasSize) == "function" then
			Defer(function()
				if NAUIMANAGER and NAUIMANAGER.SettingsList then
					updateCanvasSize(NAUIMANAGER.SettingsList, layoutState.GetScale())
				end
			end)
		end
		return true
	end

	NAmanage.GetSettingsResizeMin = function()
		const horizontal = layoutState.IsHorizontal()
		const compact = layoutState.IsCompact()
		const base = horizontal
			and (IsOnMobile and Vector2.new(340, 270) or Vector2.new(440, 320))
			or (compact
				and (IsOnMobile and Vector2.new(330, 280) or Vector2.new(430, 340))
				or (IsOnMobile and Vector2.new(390, 300) or Vector2.new(520, 360)))
		local viewport = NAStuff and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI.AbsoluteSize or nil
		if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
			viewport = Services.Workspace and Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		end
		const scale = layoutState.GetScale()
		const maxX = math.max(220, math.floor(((viewport.X - 24) / scale) + 0.5))
		const maxY = math.max(160, math.floor(((viewport.Y - 24) / scale) + 0.5))
		return Vector2.new(math.min(base.X, maxX), math.min(base.Y, maxY))
	end

	NAmanage.RefreshSettingsResizeHandle = function()
		if NAgui and type(NAgui.resizeable) == "function" and NAUIMANAGER and NAUIMANAGER.SettingsFrame then
			return NAgui.resizeable(NAUIMANAGER.SettingsFrame, NAmanage.GetSettingsResizeMin(), Vector2.new(5000, 5000))
		end
	end

	NAmanage.SetSettingsSidebarCompact = function(enabled, opts)
		opts = type(opts) == "table" and opts or {}
		NAStuff.SettingsSidebarCompactMode = enabled == true
		if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
			pcall(NAmanage.NASettingsSet, "compactVerticalSettingsTabs", NAStuff.SettingsSidebarCompactMode)
		end
		layoutState.Apply({ resetCanvas = opts.resetCanvas == true })
		if opts.refreshResize ~= false then
			Defer(NAmanage.RefreshSettingsResizeHandle)
		end
		return NAStuff.SettingsSidebarCompactMode
	end

	NAmanage.SetHorizontalSettingsTabs = function(enabled, opts)
		opts = type(opts) == "table" and opts or {}
		NAStuff.LegacyHorizontalSettingsTabs = enabled == true
		if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
			pcall(NAmanage.NASettingsSet, "legacyHorizontalSettingsTabs", NAStuff.LegacyHorizontalSettingsTabs)
		end
		layoutState.Apply({ resetCanvas = true })
		if opts.refreshResize ~= false then
			Defer(NAmanage.RefreshSettingsResizeHandle)
		end
		return NAStuff.LegacyHorizontalSettingsTabs
	end

	layoutState.CapturePreferredSize(true)
	layoutState.FitFrameToViewport()

	NAlib.disconnect("NA_SettingsTabLayout")
	if NAUIMANAGER and NAUIMANAGER.SettingsFrame then
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.SettingsFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			layoutState.Apply()
		end))
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.SettingsFrame:GetPropertyChangedSignal("Size"):Connect(function()
			if layoutState.internalSizeChange ~= true and NAmanage.GetAttr and NAmanage.GetAttr(NAUIMANAGER.SettingsFrame, "NAResizeActive") == true then
				layoutState.CapturePreferredSize(true)
			end
		end))
	end
	if NAUIMANAGER and NAUIMANAGER.AUTOSCALER then
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(function()
			Defer(function()
				layoutState.FitFrameToViewport()
				layoutState.Apply()
				NAmanage.RefreshSettingsResizeHandle()
				const settingsFrame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
				if settingsFrame and settingsFrame.Parent and settingsFrame.Visible and type(NAmanage.centerFrame) == "function" then
					NAmanage.centerFrame(settingsFrame)
				end
			end)
		end))
	end
	if NAStuff and NAStuff.NASCREENGUI then
		NAlib.connect("NA_SettingsTabLayout", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			Defer(function()
				layoutState.FitFrameToViewport()
				layoutState.Apply()
				NAmanage.RefreshSettingsResizeHandle()
			end)
		end))
	end
	const tabCanvasList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
	const tabCanvasLayout = tabCanvasList and tabCanvasList:FindFirstChildWhichIsA("UIListLayout")
	NAlib.disconnect("NA_SettingsTabCanvasContent")
	NAlib.disconnect("NA_SettingsTabCanvasSize")
	if tabCanvasLayout then
		NAlib.connect("NA_SettingsTabCanvasContent", tabCanvasLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Defer(function()
				if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
					layoutState.UpdateTabCanvas(false)
				end
			end)
		end))
	end
	if tabCanvasList then
		NAlib.connect("NA_SettingsTabCanvasSize", tabCanvasList:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			Defer(function()
				if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
					layoutState.UpdateTabCanvas(false)
				end
			end)
		end))
	end
	layoutState.Apply({ resetCanvas = false })
end

BUILDER_ICON_FONT_PATH = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"

originalIO.escapeRichTextText = function(text)
	text = tostring(text or "");
	if text == "" then
		return "";
	end;
	return ((text:gsub("&", "&amp;")):gsub("<", "&lt;")):gsub(">", "&gt;");
end;
originalIO.colorValueToHex = function(color)
	if typeof(color) == "Color3" then
		const r = math.clamp(math.floor(color.R * 255 + 0.5), 0, 255);
		const g = math.clamp(math.floor(color.G * 255 + 0.5), 0, 255);
		const b = math.clamp(math.floor(color.B * 255 + 0.5), 0, 255);
		return Format("#%02X%02X%02X", r, g, b);
	elseif type(color) == "string" and color ~= "" then
		return color;
	end;
	return nil;
end;
originalIO.resolveTabIconMarkup = __NA_SPLIT_LAZY("part-020.lua", 89368, 91499, 0, "NA-split/common/part-020.lua:2240");
originalIO.composeTabTitleText = __NA_SPLIT_LAZY("part-020.lua", 91536, 93094, 0, "NA-split/common/part-020.lua:2307");
originalIO.applyTabDisplayText = __NA_SPLIT_LAZY("part-020.lua", 93131, 93740, 0, "NA-split/common/part-020.lua:2349");
NAStuff.tabsLayout = TabManager.holder and (TabManager.holder:FindFirstChildWhichIsA("UIListLayout") or TabManager.holder:FindFirstChildWhichIsA("UIGridLayout"));
if NAStuff.tabsLayout and NAStuff.tabsLayout.SortOrder ~= Enum.SortOrder.LayoutOrder then
	pcall(function()
		NAStuff.tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder;
	end);
end;

if TabManager.template then
	TabManager.template.Visible = false;
end;
if TabManager.defaultPage then
	local maxOrder = 0;
	for _, child in TabManager.defaultPage:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "UIListLayout" then
			maxOrder = math.max(maxOrder, child.LayoutOrder or 0);
		end;
	end;
	TabManager.pageTemplate = TabManager.defaultPage:Clone();
	TabManager.pageTemplate.Name = "TabPageTemplate";
	TabManager.pageTemplate.CanvasPosition = Vector2.new(0, 0);
	TabManager.pageTemplate.Parent = nil;
	TabManager.fallback = {
		page = TabManager.defaultPage,
		layoutIndex = maxOrder
	};
	TabManager.fallbackIndex = maxOrder;
	TabManager.defaultPage.Visible = true;
end;
NAmanage.CustomScroll = NAmanage.CustomScroll or {};
do
	const registry = NAmanage.CustomScroll;
	registry.controllers = registry.controllers or {};
	registry._byTarget = registry._byTarget or setmetatable({}, {
		__mode = "k"
	});
	registry._targetFitBase = registry._targetFitBase or setmetatable({}, {
		__mode = "k"
	});
	registry.step = registry.step or 54;
	registry.repeatDelay = registry.repeatDelay or 0.28;
	registry.repeatRate = registry.repeatRate or 0.05;

	const function disconnectConn(conn)
		if conn and conn.Disconnect then
			pcall(function()
				conn:Disconnect();
			end);
		end;
	end;

	const function disconnectAll(conns)
		if not conns then
			return;
		end;
		for key, conn in conns do
			disconnectConn(conn);
			conns[key] = nil;
		end;
	end;

	const function isPressInput(inputType)
		return inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch;
	end;

	const function isScrollingFrame(frame)
		return frame and typeof(frame) == "Instance" and frame:IsA("ScrollingFrame");
	end;

	const function normalizeWidgets(widgets)
		if type(widgets) ~= "table" then
			return nil;
		end;
		const bar = widgets.bar or widgets[1];
		const upButton = widgets.upButton or widgets.up or widgets[2];
		const downButton = widgets.downButton or widgets.down or widgets[3];
		const track = widgets.track or widgets[4];
		const thumb = widgets.thumb or widgets[5];
		if not (bar and upButton and downButton and track and thumb) then
			return nil;
		end;
		return {
			bar = bar,
			upButton = upButton,
			downButton = downButton,
			track = track,
			thumb = thumb
		};
	end;

	function registry.getScale()
		const scaler = NAUIMANAGER and NAUIMANAGER.AUTOSCALER;
		local scale = tonumber(scaler and scaler.Scale) or 1;
		if not scale or scale <= 0 then
			scale = 1;
		end;
		return scale;
	end;

	function registry.refreshByTarget(frame)
		if not frame then
			return;
		end;
		const ctrls = registry._byTarget[frame];
		if not ctrls then
			return;
		end;
		for ctrl in ctrls do
			if ctrl and ctrl.scheduleRefresh then
				ctrl.scheduleRefresh();
			end;
		end;
	end;

	const function untrackTarget(ctrl)
		const target = ctrl and ctrl.target;
		if not target then
			return;
		end;
		const bucket = registry._byTarget[target];
		if bucket then
			bucket[ctrl] = nil;
			if next(bucket) == nil then
				registry._byTarget[target] = nil;
			end;
		end;
	end;

	const function trackTarget(ctrl, target)
		if not target then
			return;
		end;
		local bucket = registry._byTarget[target];
		if not bucket then
			bucket = {};
			registry._byTarget[target] = bucket;
		end;
		bucket[ctrl] = true;
	end;

	function registry.create(name, config)
		const ctrl = registry.controllers[name] or {};
		registry.controllers[name] = ctrl;

		ctrl.name = name;
		ctrl.config = config or ctrl.config or {};
		ctrl.axis = (ctrl.config.axis == "X" or ctrl.config.axis == "Horizontal") and "X" or "Y";
		ctrl.step = ctrl.config.step or ctrl.step or registry.step;
		ctrl.repeatDelay = ctrl.config.repeatDelay or ctrl.repeatDelay or registry.repeatDelay;
		ctrl.repeatRate = ctrl.config.repeatRate or ctrl.repeatRate or registry.repeatRate;
		ctrl._widgetConns = ctrl._widgetConns or {};
		ctrl._targetConns = ctrl._targetConns or {};
		ctrl._widgetRoot = ctrl._widgetRoot or nil;

		function ctrl.getWidgets()
			const getter = ctrl.config and ctrl.config.getWidgets;
			if not getter then
				return nil;
			end;
			local ok, widgets = pcall(getter, ctrl);
			if not ok then
				return nil;
			end;
			return normalizeWidgets(widgets);
		end;

		function ctrl.getTarget()
			if isScrollingFrame(ctrl.target) then
				return ctrl.target;
			end;
			const getter = ctrl.config and ctrl.config.getTarget;
			if getter then
				local ok, target = pcall(getter, ctrl);
				if ok and isScrollingFrame(target) then
					return target;
				end;
			end;
			return nil;
		end;

		function ctrl.isActive()
			const checker = ctrl.config and ctrl.config.isActive
			if type(checker) == "function" then
				local ok, active = pcall(checker, ctrl)
				if ok and active == false then return false end
			end
			const target = ctrl.getTarget()
			if not target then return false end
			return not NAmanage.IsGuiActuallyVisible or NAmanage.IsGuiActuallyVisible(target)
		end;

		function ctrl.getVisibleSpace(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getVisibleSpace) == "function" then
				local ok, result = pcall(ctrl.config.getVisibleSpace, ctrl, target);
				if ok and type(result) == "number" then
					return math.max(0, result);
				end;
			end;
			local logicalSize = nil;
			if target:IsA("ScrollingFrame") and NAmanage.GetLogicalWindowSize then
				logicalSize = NAmanage.GetLogicalWindowSize(target);
			elseif NAmanage.GetLogicalAbsoluteSize then
				logicalSize = NAmanage.GetLogicalAbsoluteSize(target);
			end;
			if logicalSize then
				return math.max(0, (ctrl.axis == "X" and logicalSize.X or logicalSize.Y) or 0);
			end;
			const absSize = ctrl.axis == "X" and target.AbsoluteSize.X or target.AbsoluteSize.Y;
			return math.max(0, (absSize or 0) / registry.getScale());
		end;

		function ctrl.getTotalSpace(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getTotalSpace) == "function" then
				local ok, result = pcall(ctrl.config.getTotalSpace, ctrl, target);
				if ok and type(result) == "number" then
					return math.max(0, result);
				end;
			end;
			return math.max(ctrl.getVisibleSpace(target), tonumber((ctrl.axis == "X" and target.CanvasSize.X or target.CanvasSize.Y).Offset) or 0);
		end;

		function ctrl.getPosition(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getPosition) == "function" then
				local ok, result = pcall(ctrl.config.getPosition, ctrl, target);
				if ok and type(result) == "number" then
					return result;
				end;
			end;
			if NAmanage.GetLogicalCanvasPosition then
				const logicalPos = NAmanage.GetLogicalCanvasPosition(target);
				return tonumber(ctrl.axis == "X" and logicalPos.X or logicalPos.Y) or 0;
			end
			return tonumber(ctrl.axis == "X" and target.CanvasPosition.X or target.CanvasPosition.Y) or 0;
		end;

		function ctrl.getMaxPosition(target)
			if not target then
				return 0;
			end;
			const total = ctrl.getTotalSpace(target);
			const visible = ctrl.getVisibleSpace(target);
			return math.max(0, total - visible);
		end;

		function ctrl.applyTargetDefaults(target)
			if not isScrollingFrame(target) then
				return;
			end;
			pcall(function()
				target.Active = true;
				target.ScrollBarThickness = 0;
				target.ScrollBarImageTransparency = 1;
				target.VerticalScrollBarInset = Enum.ScrollBarInset.None;
				target.HorizontalScrollBarInset = Enum.ScrollBarInset.None;
			end);
			if ctrl.config and ctrl.config.applyTargetDefaults then
				pcall(ctrl.config.applyTargetDefaults, ctrl, target);
			end;
		end;

		ctrl.applyPageDefaults = ctrl.applyTargetDefaults;

		function ctrl.fitTargetToBar(target, widgets, reserveSpace)
			if ctrl.axis == "X" or not (ctrl.config and ctrl.config.fitTargetToBar == true) then
				return false;
			end;
			const bar = widgets and widgets.bar;
			if not (target and target.Parent and bar and bar.Parent) then
				return false;
			end;
			if target.AnchorPoint and math.abs((target.AnchorPoint.X or 0)) > 0.001 then
				return false;
			end;
			local base = registry._targetFitBase[target];
			local scale = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(target.Parent) or 1;
			if not scale or scale <= 0 then
				scale = 1;
			end;
			if not base then
				const parentWidth = ((target.Parent.AbsoluteSize and target.Parent.AbsoluteSize.X) or 0) / scale;
				const targetX = (((target.AbsolutePosition and target.AbsolutePosition.X) or 0) - (((target.Parent.AbsolutePosition and target.Parent.AbsolutePosition.X) or 0))) / scale;
				const targetWidth = ((target.AbsoluteSize and target.AbsoluteSize.X) or 0) / scale;
				base = {
					size = target.Size,
					position = target.Position,
					rightReserve = math.max(0, parentWidth - targetX - targetWidth),
				};
				registry._targetFitBase[target] = base;
			end;
			const barWidth = math.max(0, (((bar.AbsoluteSize and bar.AbsoluteSize.X) or 0) / scale));
			const remove = math.floor(math.min(tonumber(base.rightReserve) or 0, barWidth + 2) + 0.5);
			local nextSize = base.size;
			if not reserveSpace and remove > 0 then
				nextSize = UDim2.new(base.size.X.Scale, base.size.X.Offset + remove, base.size.Y.Scale, base.size.Y.Offset);
			end;
			if target.Position ~= base.position then
				target.Position = base.position;
			end;
			if target.Size ~= nextSize then
				target.Size = nextSize;
				return true;
			end;
			return false;
		end;

		function ctrl.hide()
			ctrl._lastScrollMetrics = nil;
			const widgets = ctrl.getWidgets();
			if widgets and widgets.bar then
				widgets.bar.Visible = false;
			end;
		end;

		function ctrl.scheduleRefresh()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl._needsRefresh = true
				ctrl.hide()
				return
			end
			if ctrl._refreshQueued then
				return;
			end;
			ctrl._refreshQueued = true;
			Defer(function()
				ctrl._refreshQueued = false;
				if registry.controllers[name] == ctrl then
					ctrl.refresh();
				end;
			end);
		end;

		function ctrl.stopArrowHold()
			if ctrl._arrowHold and ctrl._arrowHold.stop then
				ctrl._arrowHold.stop();
			end;
			ctrl._arrowHold = nil;
		end;

		function ctrl.stopThumbDrag()
			if ctrl._thumbDrag and ctrl._thumbDrag.stop then
				ctrl._thumbDrag.stop();
			end;
			ctrl._thumbDrag = nil;
		end;

		function ctrl.disconnectTarget()
			ctrl.stopArrowHold();
			ctrl.stopThumbDrag();
			untrackTarget(ctrl);
			disconnectAll(ctrl._targetConns);
			ctrl._layout = nil;
			ctrl._lastScrollMetrics = nil;
			ctrl.target = nil;
		end;

		function ctrl.refresh()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl._needsRefresh = true
				ctrl.hide()
				return
			end
			ctrl._needsRefresh = false
			const widgets = ctrl.getWidgets();
			if not widgets then
				return;
			end;
			const bar = widgets.bar;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			const target = ctrl.getTarget();

			if ctrl.config and ctrl.config.layoutForTarget then
				pcall(ctrl.config.layoutForTarget, ctrl, target, widgets);
			end;

			if not (target and target.Parent and (target.Visible ~= false or (ctrl.config and ctrl.config.allowHiddenTarget == true)) and bar and bar.Parent and track and thumb) then
				ctrl.hide();
				return;
			end;

			ctrl.applyTargetDefaults(target);

			const layout = target:FindFirstChildOfClass("UIListLayout");
			if layout ~= ctrl._layout then
				disconnectConn(ctrl._targetConns.layout);
				ctrl._targetConns.layout = nil;
				ctrl._layout = layout;
				if layout then
					ctrl._targetConns.layout = layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
						updateCanvasSize(target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
						ctrl.scheduleRefresh();
					end);
				end;
			end;

			local visible = ctrl.getVisibleSpace(target);
			local total = math.max(visible, ctrl.getTotalSpace(target));
			local maxPos = math.max(0, total - visible);
			local trackSize = math.max(0, ctrl.axis == "X" and (track.AbsoluteSize.X or 0) or (track.AbsoluteSize.Y or 0));
			local canScroll = maxPos > 1 and visible > 0 and trackSize > 0;
			if canScroll and ctrl.fitTargetToBar(target, widgets, true) then
				if updateCanvasSize then
					pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
				end;
				if ctrl.config and ctrl.config.layoutForTarget then
					pcall(ctrl.config.layoutForTarget, ctrl, target, widgets);
				end;
				visible = ctrl.getVisibleSpace(target);
				total = math.max(visible, ctrl.getTotalSpace(target));
				maxPos = math.max(0, total - visible);
				trackSize = math.max(0, ctrl.axis == "X" and (track.AbsoluteSize.X or 0) or (track.AbsoluteSize.Y or 0));
				canScroll = maxPos > 1 and visible > 0 and trackSize > 0;
			end;
			if not canScroll and ctrl.fitTargetToBar(target, widgets, false) then
				if updateCanvasSize then
					pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
				end;
				visible = ctrl.getVisibleSpace(target);
				total = math.max(visible, ctrl.getTotalSpace(target));
				maxPos = math.max(0, total - visible);
				trackSize = math.max(0, ctrl.axis == "X" and (track.AbsoluteSize.X or 0) or (track.AbsoluteSize.Y or 0));
				canScroll = maxPos > 1 and visible > 0 and trackSize > 0;
				if canScroll and ctrl.fitTargetToBar(target, widgets, true) then
					if updateCanvasSize then
						pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
					end;
					visible = ctrl.getVisibleSpace(target);
					total = math.max(visible, ctrl.getTotalSpace(target));
					maxPos = math.max(0, total - visible);
					trackSize = math.max(0, ctrl.axis == "X" and (track.AbsoluteSize.X or 0) or (track.AbsoluteSize.Y or 0));
					canScroll = maxPos > 1 and visible > 0 and trackSize > 0;
				end;
			end;
			bar.Visible = canScroll;
			if not canScroll then
				return;
			end;

			ctrl._lastScrollMetrics = {
				visible = visible,
				total = total,
				maxPos = maxPos,
				trackSize = trackSize
			};
			ctrl.updateThumb(widgets, target, visible, total, maxPos, trackSize);
		end;

		function ctrl.updateThumb(widgets, target, visible, total, maxPos, trackSize)
			widgets = widgets or ctrl.getWidgets();
			target = target or ctrl.getTarget();
			if not widgets or not target then
				return false;
			end;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			if not (upButton and downButton and track and thumb) then
				return false;
			end;
			visible = tonumber(visible) or ctrl.getVisibleSpace(target);
			total = tonumber(total) or math.max(visible, ctrl.getTotalSpace(target));
			maxPos = tonumber(maxPos) or math.max(0, total - visible);
			trackSize = tonumber(trackSize) or math.max(0, ctrl.axis == "X" and (track.AbsoluteSize.X or 0) or (track.AbsoluteSize.Y or 0));
			if maxPos <= 1 or visible <= 0 or trackSize <= 0 then
				return false;
			end;
			const currentPos = math.clamp(tonumber(ctrl.getPosition(target)) or 0, 0, maxPos);
			const upEnabled = currentPos > 0.5;
			const downEnabled = currentPos < (maxPos - 0.5);
			upButton.BackgroundTransparency = upEnabled and 0.15 or 0.55;
			downButton.BackgroundTransparency = downEnabled and 0.15 or 0.55;
			upButton.TextTransparency = upEnabled and 0 or 0.5;
			downButton.TextTransparency = downEnabled and 0 or 0.5;

			const minThumb = tonumber(ctrl.config.minThumb) or (IsOnMobile and 28 or 18);
				local thumbMainSize = trackSize;
				if total > 0 then
					const maxThumb = math.max(1, trackSize);
					const minSafe = math.min(math.max(1, minThumb), maxThumb);
					const rawThumb = trackSize * (visible / total);
					thumbMainSize = math.floor(math.clamp(rawThumb, minSafe, maxThumb) + 0.5);
				end;
			const travel = math.max(0, trackSize - thumbMainSize);
			const percent = maxPos > 0 and (currentPos / maxPos) or 0;
			if ctrl.axis == "X" then
				thumb.Size = UDim2.new(0, thumbMainSize, 1, 0);
				thumb.Position = UDim2.new(0, math.floor(travel * percent + 0.5), 0, 0);
			else
				thumb.Size = UDim2.new(1, 0, 0, thumbMainSize);
				thumb.Position = UDim2.new(0, 0, 0, math.floor(travel * percent + 0.5));
			end;
			return true;
		end;

		function ctrl.refreshPosition()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl.hide();
				return;
			end;
			const widgets = ctrl.getWidgets();
			const target = ctrl.getTarget();
			if not (widgets and target and widgets.bar and widgets.bar.Visible == true) then
				return;
			end;
			const metrics = ctrl._lastScrollMetrics;
			if metrics and ctrl.updateThumb(widgets, target, metrics.visible, metrics.total, metrics.maxPos, metrics.trackSize) then
				return;
			end;
			ctrl.updateThumb(widgets, target);
		end;

		function ctrl.scrollTo(pos)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const maxPos = ctrl.getMaxPosition(target);
			const nextPos = math.clamp(tonumber(pos) or 0, 0, maxPos);
			if ctrl.config and type(ctrl.config.setPosition) == "function" then
				pcall(ctrl.config.setPosition, ctrl, target, nextPos);
				ctrl.refreshPosition();
				return;
			end;
			if NAmanage.GetLogicalCanvasPosition and NAmanage.SetLogicalCanvasPosition then
				const logicalPos = NAmanage.GetLogicalCanvasPosition(target);
				const currentX = tonumber(logicalPos.X) or 0;
				const currentY = tonumber(logicalPos.Y) or 0;
				if ctrl.axis == "X" then
					NAmanage.SetLogicalCanvasPosition(target, nextPos, currentY);
				else
					NAmanage.SetLogicalCanvasPosition(target, currentX, nextPos);
				end
			else
				const currentX = tonumber(target.CanvasPosition.X) or 0;
				const currentY = tonumber(target.CanvasPosition.Y) or 0;
				target.CanvasPosition = ctrl.axis == "X" and Vector2.new(nextPos, currentY) or Vector2.new(currentX, nextPos);
			end
			ctrl.refreshPosition();
		end;

		function ctrl.scrollBy(delta)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const current = ctrl.getPosition(target);
			ctrl.scrollTo((tonumber(current) or 0) + (tonumber(delta) or 0));
		end;

		function ctrl.pageStep(direction)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const amount = math.max(24, ctrl.getVisibleSpace(target) - 24);
			ctrl.scrollBy((direction or 1) < 0 and -amount or amount);
		end;

		function ctrl.setTarget(target)
			if not isScrollingFrame(target) then
				target = nil;
			end;
			if ctrl.target == target then
				ctrl.scheduleRefresh();
				return target;
			end;

			ctrl.disconnectTarget();
			ctrl.target = target;
			if not target then
				ctrl.hide();
				return nil;
			end;

			trackTarget(ctrl, target);
			ctrl.applyTargetDefaults(target);
			ctrl._targetConns.canvasPos = target:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				ctrl.refreshPosition();
			end);
			ctrl._targetConns.canvasSize = target:GetPropertyChangedSignal("CanvasSize"):Connect(function()
				ctrl.scheduleRefresh();
			end);
			ctrl._targetConns.absSize = target:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				ctrl.scheduleRefresh();
			end);
			ctrl._targetConns.ancestry = target.AncestryChanged:Connect(function(_, parent)
				if not parent then
					ctrl.setTarget(nil);
				else
					ctrl.scheduleRefresh();
				end;
			end);
			if target.Destroying then
				ctrl._targetConns.destroying = target.Destroying:Connect(function()
					ctrl.setTarget(nil);
				end);
			end;

			ctrl.scheduleRefresh();
			return target;
		end;

		function ctrl.install()
			const widgets = ctrl.getWidgets();
			if not widgets then
				return nil;
			end;
			const bar = widgets.bar;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			if ctrl._widgetRoot ~= bar then
				ctrl.stopArrowHold();
				ctrl.stopThumbDrag();
				disconnectAll(ctrl._widgetConns);
				ctrl._widgetRoot = bar;

				const function startArrowHold(delta, input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					ctrl.stopThumbDrag();
					ctrl.stopArrowHold();

					local active = true;
					const pointer = input.UserInputType == Enum.UserInputType.Touch and input or nil;
					local touchLocked = false;
					local endConn;
					const touchMode = ctrl.name .. "-scroll-arrow";

					if pointer and NAgui.tryLockTouchGesture and not NAgui.tryLockTouchGesture(bar, touchMode, pointer) then
						return;
					end;
					touchLocked = pointer ~= nil;

					const function stop()
						if not active then
							return;
						end;
						active = false;
						if touchLocked and NAgui.releaseTouchGesture then
							NAgui.releaseTouchGesture(bar, touchMode, pointer);
						end;
						disconnectConn(endConn);
						if ctrl._arrowHold and ctrl._arrowHold.stop == stop then
							ctrl._arrowHold = nil;
						end;
						ctrl.scheduleRefresh();
					end;

					ctrl._arrowHold = {
						stop = stop
					};
					ctrl.scrollBy(delta);
					endConn = Services.UserInputService.InputEnded:Connect(function(endedInput)
						if endedInput.UserInputType == Enum.UserInputType.MouseButton1
							or (endedInput.UserInputType == Enum.UserInputType.Touch and endedInput == pointer) then
							stop();
						end;
					end);

					Spawn(function()
						const startedAt = tick();
						while active do
							if tick() - startedAt >= ctrl.repeatDelay then
								ctrl.scrollBy(delta);
								Wait(ctrl.repeatRate);
							else
								Wait(0.03);
							end;
						end
					end);
				end;

				ctrl._widgetConns.up = upButton.InputBegan:Connect(function(input)
					startArrowHold(-(ctrl.step or registry.step), input);
				end);
				ctrl._widgetConns.down = downButton.InputBegan:Connect(function(input)
					startArrowHold(ctrl.step or registry.step, input);
				end);
				ctrl._widgetConns.track = track.InputBegan:Connect(function(input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					const pointerPos = input.Position and (ctrl.axis == "X" and input.Position.X or input.Position.Y);
					if not pointerPos then
						return;
					end;
					const thumbStart = ctrl.axis == "X" and thumb.AbsolutePosition.X or thumb.AbsolutePosition.Y;
					const thumbEnd = thumbStart + (ctrl.axis == "X" and thumb.AbsoluteSize.X or thumb.AbsoluteSize.Y);
					if pointerPos >= thumbStart and pointerPos <= thumbEnd then
						return;
					end;
					ctrl.stopArrowHold();
					ctrl.stopThumbDrag();
					if pointerPos < thumbStart then
						ctrl.pageStep(-1);
					else
						ctrl.pageStep(1);
					end;
				end);
				ctrl._widgetConns.thumb = thumb.InputBegan:Connect(function(input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					ctrl.stopArrowHold();
					ctrl.stopThumbDrag();

					local active = true;
					const pointer = input.UserInputType == Enum.UserInputType.Touch and input or nil;
					local touchLocked = false;
					local moveConn;
					local endConn;
					const offset = input.Position and ((ctrl.axis == "X" and input.Position.X or input.Position.Y) - (ctrl.axis == "X" and thumb.AbsolutePosition.X or thumb.AbsolutePosition.Y)) or 0;
					const touchMode = ctrl.name .. "-scroll-thumb";

					if pointer and NAgui.tryLockTouchGesture and not NAgui.tryLockTouchGesture(bar, touchMode, pointer) then
						return;
					end;
					touchLocked = pointer ~= nil;

					const function stop()
						if not active then
							return;
						end;
						active = false;
						if touchLocked and NAgui.releaseTouchGesture then
							NAgui.releaseTouchGesture(bar, touchMode, pointer);
						end;
						disconnectConn(moveConn);
						disconnectConn(endConn);
						if ctrl._thumbDrag and ctrl._thumbDrag.stop == stop then
							ctrl._thumbDrag = nil;
						end;
						ctrl.scheduleRefresh();
					end;

					ctrl._thumbDrag = {
						stop = stop
					};
					moveConn = Services.UserInputService.InputChanged:Connect(function(changedInput)
						if not active then
							return;
						end;
						const inputType = changedInput.UserInputType;
						if inputType ~= Enum.UserInputType.MouseMovement
							and not (inputType == Enum.UserInputType.Touch and changedInput == pointer) then
							return;
						end;
						const target = ctrl.getTarget();
						if not target then
							stop();
							return;
						end;
						const trackMain = ctrl.axis == "X" and track.AbsoluteSize.X or track.AbsoluteSize.Y;
						const thumbMain = ctrl.axis == "X" and thumb.AbsoluteSize.X or thumb.AbsoluteSize.Y;
						const trackTravel = math.max(0, trackMain - thumbMain);
						const inputPos = ctrl.axis == "X" and changedInput.Position.X or changedInput.Position.Y;
						const trackPos = ctrl.axis == "X" and track.AbsolutePosition.X or track.AbsolutePosition.Y;
						const rawPos = inputPos - trackPos - offset;
						const thumbPos = math.clamp(rawPos, 0, trackTravel);
						const percent = trackTravel > 0 and (thumbPos / trackTravel) or 0;
						ctrl.scrollTo(percent * ctrl.getMaxPosition(target));
					end);
					endConn = Services.UserInputService.InputEnded:Connect(function(endedInput)
						if endedInput.UserInputType == Enum.UserInputType.MouseButton1
							or (endedInput.UserInputType == Enum.UserInputType.Touch and endedInput == pointer) then
							stop();
						end;
					end);
				end);
				ctrl._widgetConns.ancestry = bar.AncestryChanged:Connect(function(_, parent)
					if not parent then
						ctrl.stopArrowHold();
						ctrl.stopThumbDrag();
						disconnectAll(ctrl._widgetConns);
						ctrl._widgetRoot = nil;
					else
						ctrl.scheduleRefresh();
					end;
				end);
			end;

			ctrl._installed = true;
			ctrl.setTarget(ctrl.getTarget());
			return ctrl;
		end;

		return ctrl;
	end;

	function registry.refreshAll()
		for _, ctrl in registry.controllers do
			if ctrl and ctrl.install and ctrl._installed ~= true then
				pcall(ctrl.install)
			elseif ctrl and ctrl.scheduleRefresh then
				pcall(ctrl.scheduleRefresh)
			end
		end
	end

	const function settingsWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.SettingsCustomScrollBar,
			upButton = mgr.SettingsCustomScrollUp,
			downButton = mgr.SettingsCustomScrollDown,
			track = mgr.SettingsCustomScrollTrack,
			thumb = mgr.SettingsCustomScrollThumb
		};
	end;

	const function chatWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.ChatCustomScrollBar,
			upButton = mgr.ChatCustomScrollUp,
			downButton = mgr.ChatCustomScrollDown,
			track = mgr.ChatCustomScrollTrack,
			thumb = mgr.ChatCustomScrollThumb
		};
	end;

	const function commandsWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.CommandsCustomScrollBar,
			upButton = mgr.CommandsCustomScrollUp,
			downButton = mgr.CommandsCustomScrollDown,
			track = mgr.CommandsCustomScrollTrack,
			thumb = mgr.CommandsCustomScrollThumb
		};
	end;

	const function commandKeybindWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.CommandKeybindsCustomScrollBar,
			upButton = mgr.CommandKeybindsCustomScrollUp,
			downButton = mgr.CommandKeybindsCustomScrollDown,
			track = mgr.CommandKeybindsCustomScrollTrack,
			thumb = mgr.CommandKeybindsCustomScrollThumb
		};
	end;

	const function waypointWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.WaypointCustomScrollBar,
			upButton = mgr.WaypointCustomScrollUp,
			downButton = mgr.WaypointCustomScrollDown,
			track = mgr.WaypointCustomScrollTrack,
			thumb = mgr.WaypointCustomScrollThumb
		};
	end;

	const function bindersWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.BindersCustomScrollBar,
			upButton = mgr.BindersCustomScrollUp,
			downButton = mgr.BindersCustomScrollDown,
			track = mgr.BindersCustomScrollTrack,
			thumb = mgr.BindersCustomScrollThumb
		};
	end;

	const function consoleWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.ConsoleCustomScrollBar,
			upButton = mgr.ConsoleCustomScrollUp,
			downButton = mgr.ConsoleCustomScrollDown,
			track = mgr.ConsoleCustomScrollTrack,
			thumb = mgr.ConsoleCustomScrollThumb
		};
	end;

	const function scriptHubWidgets()
		const container = NAUIMANAGER and NAUIMANAGER.ScriptHubContainer
		const bar = container and container:FindFirstChild("CustomScrollBar")
		const track = bar and bar:FindFirstChild("Track")
		if not (bar and track) then
			return nil
		end
		return {
			bar = bar,
			upButton = bar:FindFirstChild("Up"),
			downButton = bar:FindFirstChild("Down"),
			track = track,
			thumb = track:FindFirstChild("Thumb")
		}
	end

	const function subplaceViewerWidgets()
		const container = NAUIMANAGER and NAUIMANAGER.SubplaceViewerContainer
		const bar = container and container:FindFirstChild("CustomScrollBar")
		const track = bar and bar:FindFirstChild("Track")
		if not (bar and track) then
			return nil
		end
		return {
			bar = bar,
			upButton = bar:FindFirstChild("Up"),
			downButton = bar:FindFirstChild("Down"),
			track = track,
			thumb = track:FindFirstChild("Thumb")
		}
	end

	const function serverListWidgets()
		const container = NAUIMANAGER and NAUIMANAGER.ServerListContainer
		const bar = container and container:FindFirstChild("CustomScrollBar")
		const track = bar and bar:FindFirstChild("Track")
		if not (bar and track) then
			return nil
		end
		return {
			bar = bar,
			upButton = bar:FindFirstChild("Up"),
			downButton = bar:FindFirstChild("Down"),
			track = track,
			thumb = track:FindFirstChild("Thumb")
		}
	end

	const function pluginsWidgets(axis)
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		if axis == "X" then
			return {
				bar = mgr.PluginsCustomHorizontalScrollBar,
				upButton = mgr.PluginsCustomScrollLeft,
				downButton = mgr.PluginsCustomScrollRight,
				track = mgr.PluginsCustomHorizontalScrollTrack,
				thumb = mgr.PluginsCustomHorizontalScrollThumb
			};
		end;
		return {
			bar = mgr.PluginsCustomScrollBar,
			upButton = mgr.PluginsCustomScrollUp,
			downButton = mgr.PluginsCustomScrollDown,
			track = mgr.PluginsCustomScrollTrack,
			thumb = mgr.PluginsCustomScrollThumb
		};
	end;

	const function alignBarToTarget(_, target, widgets)
		const bar = widgets and widgets.bar;
		if not (target and bar and bar.Parent and target.Parent == bar.Parent) then
			return;
		end;
		local scale = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(bar.Parent) or 1;
		if not scale or scale <= 0 then
			scale = 1;
		end;
		const parentY = bar.Parent.AbsolutePosition and bar.Parent.AbsolutePosition.Y or 0;
		const offsetY = math.floor(((((target.AbsolutePosition and target.AbsolutePosition.Y) or parentY) - parentY) / scale) + 0.5);
		const height = math.max(0, math.floor((((target.AbsoluteSize and target.AbsoluteSize.Y) or 0) / scale) + 0.5));
		bar.Position = UDim2.new(bar.Position.X.Scale, bar.Position.X.Offset, 0, offsetY);
		bar.Size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, 0, height);
	end;

	const function alignHorizontalBarToTarget(_, target, widgets)
		const bar = widgets and widgets.bar;
		if not (target and bar and bar.Parent and target.Parent == bar.Parent) then
			return;
		end;
		bar.Position = UDim2.new(target.Position.X.Scale, target.Position.X.Offset, bar.Position.Y.Scale, bar.Position.Y.Offset);
		bar.Size = UDim2.new(target.Size.X.Scale, target.Size.X.Offset, bar.Size.Y.Scale, bar.Size.Y.Offset);
	end;

	NAmanage.SettingsScroll = registry.create("settings", {
		getWidgets = settingsWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.SettingsList or nil;
		end,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("SettingsFrame")
		end
	});

	NAmanage.ChatScroll = registry.create("chat", {
		getWidgets = chatWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.chatLogs or nil;
		end,
		layoutForTarget = alignBarToTarget,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("chatLogsFrame")
		end
	});

	const function naChatMessageWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.NAchatMessageCustomScrollBar,
			upButton = mgr.NAchatMessageCustomScrollUp,
			downButton = mgr.NAchatMessageCustomScrollDown,
			track = mgr.NAchatMessageCustomScrollTrack,
			thumb = mgr.NAchatMessageCustomScrollThumb
		};
	end;

	const function naChatUsersWidgets()
		const mgr = NAUIMANAGER;
		if not mgr then
			return nil;
		end;
		return {
			bar = mgr.NAchatUsersCustomScrollBar,
			upButton = mgr.NAchatUsersCustomScrollUp,
			downButton = mgr.NAchatUsersCustomScrollDown,
			track = mgr.NAchatUsersCustomScrollTrack,
			thumb = mgr.NAchatUsersCustomScrollThumb
		};
	end;

	NAmanage.NAChatMessagesScroll = registry.create("na_chat_messages", {
		getWidgets = naChatMessageWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.NAchatChatScroll or nil;
		end,
		layoutForTarget = alignBarToTarget,
		isActive = function()
			const frame = NAUIMANAGER and NAUIMANAGER.NAchatFrame;
			return frame and frame.Visible == true;
		end
	});

	NAmanage.NAChatUsersScroll = registry.create("na_chat_users", {
		getWidgets = naChatUsersWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.NAchatUsersScroll or nil;
		end,
		layoutForTarget = alignBarToTarget,
		isActive = function()
			const frame = NAUIMANAGER and NAUIMANAGER.NAchatFrame;
			return frame and frame.Visible == true;
		end
	});

	NAmanage.CommandsScroll = registry.create("commands", {
		getWidgets = commandsWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.commandsList or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("commandsFrame")
		end
	});

	NAmanage.CommandKeybindsScroll = registry.create("command_keybinds", {
		getWidgets = commandKeybindWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.CommandKeybindsList or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("CommandKeybindsFrame")
		end
	});

	NAmanage.WaypointScroll = registry.create("waypoints", {
		getWidgets = waypointWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.WaypointList or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("WaypointFrame")
		end
	});

	NAmanage.BindersScroll = registry.create("binders", {
		getWidgets = bindersWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.BindersList or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("BindersFrame")
		end
	});

	NAmanage.ConsoleScroll = registry.create("console", {
		getWidgets = consoleWidgets,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.NAconsoleLogs or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("NAconsoleFrame")
		end
	});

	NAmanage.ScriptHubScroll = registry.create("script_hub", {
		getWidgets = scriptHubWidgets,
		getTarget = function()
			const container = NAUIMANAGER and NAUIMANAGER.ScriptHubContainer
			return container and container:FindFirstChild("Results") or nil
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("ScriptHubFrame")
		end
	})

	NAmanage.SubplaceViewerScroll = registry.create("subplace_viewer", {
		getWidgets = subplaceViewerWidgets,
		getTarget = function()
			const container = NAUIMANAGER and NAUIMANAGER.SubplaceViewerContainer
			return container and container:FindFirstChild("List") or nil
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("SubplaceViewerFrame")
		end
	})

	NAmanage.ServerListScroll = registry.create("server_list", {
		getWidgets = serverListWidgets,
		getTarget = function()
			const container = NAUIMANAGER and NAUIMANAGER.ServerListContainer
			return container and container:FindFirstChild("List") or nil
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("ServerListFrame")
		end
	})

	NAmanage.PluginsScroll = registry.create("plugins_v", {
		getWidgets = function()
			return pluginsWidgets("Y");
		end,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.PluginsList or nil;
		end,
		layoutForTarget = alignBarToTarget,
		fitTargetToBar = true,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("PluginsFrame")
		end
	});

	NAmanage.PluginsHorizontalScroll = registry.create("plugins_h", {
		axis = "X",
		getWidgets = function()
			return pluginsWidgets("X");
		end,
		getTarget = function()
			return NAUIMANAGER and NAUIMANAGER.PluginsList or nil;
		end,
		layoutForTarget = alignHorizontalBarToTarget,
		isActive = function()
			return NAmanage.IsUIWindowVisible and NAmanage.IsUIWindowVisible("PluginsFrame")
		end,
		step = 96
	});
end;
if NAmanage.SettingsScroll and NAmanage.SettingsScroll.install then
	NAmanage.SettingsScroll.install();
end;
if NAmanage.ChatScroll and NAmanage.ChatScroll.install then
	NAmanage.ChatScroll.install();
end;
if NAmanage.NAChatMessagesScroll and NAmanage.NAChatMessagesScroll.install then
	NAmanage.NAChatMessagesScroll.install();
end;
if NAmanage.NAChatUsersScroll and NAmanage.NAChatUsersScroll.install then
	NAmanage.NAChatUsersScroll.install();
end;
if NAmanage.CommandsScroll and NAmanage.CommandsScroll.install then
	NAmanage.CommandsScroll.install();
end;
if NAmanage.CommandKeybindsScroll and NAmanage.CommandKeybindsScroll.install then
	NAmanage.CommandKeybindsScroll.install();
end;
if NAmanage.WaypointScroll and NAmanage.WaypointScroll.install then
	NAmanage.WaypointScroll.install();
end;
if NAmanage.BindersScroll and NAmanage.BindersScroll.install then
	NAmanage.BindersScroll.install();
end;
if NAmanage.ConsoleScroll and NAmanage.ConsoleScroll.install then
	NAmanage.ConsoleScroll.install();
end;
if NAmanage.ScriptHubScroll and NAmanage.ScriptHubScroll.install then
	NAmanage.ScriptHubScroll.install();
end;
if NAmanage.SubplaceViewerScroll and NAmanage.SubplaceViewerScroll.install then
	NAmanage.SubplaceViewerScroll.install();
end;
if NAmanage.PluginsScroll and NAmanage.PluginsScroll.install then
	NAmanage.PluginsScroll.install();
end;
if NAmanage.PluginsHorizontalScroll and NAmanage.PluginsHorizontalScroll.install then
	NAmanage.PluginsHorizontalScroll.install();
end;
NAStuff.settingsAllDirty = true;
NAmanage.markAllTabDirty = function(tabName)
	if not tabName or not NA_TABS or tabName == NA_TABS.TAB_ALL then
		return;
	end;
	NAStuff.settingsAllDirty = true;
	const info = TabManager.tabs and TabManager.tabs[tabName];
	if info then
		info.elementsDirty = true;
	end;
end;
NAmanage.getAllTabWrapper = __NA_SPLIT_LAZY("part-020.lua", 135234, 136112, 0, "NA-split/common/part-020.lua:3636");
NAmanage.registerElementForCurrentTab = __NA_SPLIT_LAZY("part-020.lua", 136156, 136903, 0, "NA-split/common/part-020.lua:3669");
NAmanage.clearAllTabWrappers = __NA_SPLIT_LAZY("part-020.lua", 136938, 137894, 0, "NA-split/common/part-020.lua:3691");
NAmanage.restoreAllTabElements = function()
	const allInfo = TabManager.tabs and NA_TABS.TAB_ALL and TabManager.tabs[NA_TABS.TAB_ALL] or nil;
	if allInfo and allInfo.page then
		NAmanage.clearAllTabWrappers(allInfo.page);
	end;
end;
NAmanage.collectTabElements = __NA_SPLIT_LAZY("part-020.lua", 138167, 139471, 0, "NA-split/common/part-020.lua:3727");
NAmanage.mountTabElements = __NA_SPLIT_LAZY("part-020.lua", 139503, 140126, 0, "NA-split/common/part-020.lua:3766");
NAmanage.prepareAllTabDisplay = __NA_SPLIT_LAZY("part-020.lua", 140162, 141871, 0, "NA-split/common/part-020.lua:3787");
NAmanage.updateTabVisual = __NA_SPLIT_LAZY("part-020.lua", 141902, 142856, 0, "NA-split/common/part-020.lua:3840");
NAgui.getActiveTab = function()
	return TabManager.current;
end;

NAgui._settingsTabContexts = NAgui._settingsTabContexts or setmetatable({}, { __mode = "k" })
NAgui._settingsMainContextKey = NAgui._settingsMainContextKey or {}
NAgui.getSettingsThreadKey = function()
	return coroutine.running() or NAgui._settingsMainContextKey
end
NAgui.getSettingsTabContext = function()
	const contexts = NAgui._settingsTabContexts
	if type(contexts) ~= "table" then
		return nil
	end
	return contexts[NAgui.getSettingsThreadKey()]
end
NAgui.setSettingsTabContext = function(tabName)
	const contexts = NAgui._settingsTabContexts
	if type(contexts) ~= "table" then
		return
	end
	const key = NAgui.getSettingsThreadKey()
	if tabName == nil then
		contexts[key] = nil
	else
		contexts[key] = tabName
	end
end
NAgui.withSettingsTabContext = function(tabName, callback)
	if type(callback) ~= "function" then
		return nil
	end
	const key = NAgui.getSettingsThreadKey()
	const contexts = NAgui._settingsTabContexts
	const previous = contexts[key]
	contexts[key] = tabName
	const results = table.pack(pcall(callback))
	if previous == nil then
		contexts[key] = nil
	else
		contexts[key] = previous
	end
	if not results[1] then
		error(results[2], 0)
	end
	return Unpack(results, 2, results.n)
end

NAmanage.ClearSettingsTabPage = NAmanage.ClearSettingsTabPage or function(tabName)
	const info = tabName and TabManager and TabManager.tabs and TabManager.tabs[tabName]
	const page = info and info.page
	if typeof(page) ~= "Instance" then
		return false
	end
	for _, child in page:GetChildren() do
		const keep = child:IsA("UIListLayout") or child:IsA("UIPadding") or child:IsA("UIGridLayout") or child:IsA("UIPageLayout")
		if not keep then
			child:Destroy()
		end
	end
	info.elements = {}
	info.layoutIndex = 0
	return true
end

NAmanage.RegisterLazySettingsTab = NAmanage.RegisterLazySettingsTab or function(tabName, builder)
	if type(tabName) ~= "string" or type(builder) ~= "function" then
		return false
	end
	NAmanage.LazySettingsTabs = type(NAmanage.LazySettingsTabs) == "table" and NAmanage.LazySettingsTabs or {}
	NAmanage.LazySettingsTabs[tabName] = {
		builder = builder;
		built = false;
		building = false;
	}
	return true
end

NAmanage.BuildLazySettingsTab = NAmanage.BuildLazySettingsTab or __NA_SPLIT_LAZY("part-020.lua", 145223, 146386, 0, "NA-split/common/part-020.lua:3949")
NAgui.getSettingsTarget = function()
	const tabName = NAgui.getSettingsTabContext() or TabManager.current
	const info = tabName and TabManager.tabs and TabManager.tabs[tabName]
	const page = info and info.page or (NAUIMANAGER and NAUIMANAGER.SettingsList)
	return page, tabName
end

NAgui._nextLayoutOrder = __NA_SPLIT_LAZY("part-020.lua", 146704, 147337, 0, "NA-split/common/part-020.lua:3984");
NAgui.setTab = __NA_SPLIT_LAZY("part-020.lua", 147356, 151503, 0, "NA-split/common/part-020.lua:3999");
NAmanage.SetSearch = NAmanage.SetSearch or {};
NAmanage.SetSearch.state = NAmanage.SetSearch.state or {
	active = false,
	last = "",
	vis = {}
};
function NAmanage.SetSearch.ignore(element)
	if not element or typeof(element) ~= "Instance" then
		return true;
	end;
	if not element:IsA("GuiObject") then
		return true;
	end;
	return element:IsA("UIListLayout") or element:IsA("UIPadding") or element:IsA("UIPageLayout");
end;
NAmanage.SetSearch.scan = __NA_SPLIT_LAZY("part-020.lua", 151947, 152462, 151979, "NA-split/common/part-020.lua:4132");
function NAmanage.SetSearch.tag(element, labelText)
	if not element or typeof(element) ~= "Instance" then
		return;
	end;
	if typeof(labelText) ~= "string" or labelText == "" then
		return;
	end;
	const cleaned = NAmanage.SetSearch.clean(labelText);
	pcall(function()
		NAmanage.SetAttr(element, "NASearchLabel", labelText);
		NAmanage.SetAttr(element, "NASearchText", cleaned);
	end);
end;
NAmanage.SetSearch.label = __NA_SPLIT_LAZY("part-020.lua", 152870, 153711, 152903, "NA-split/common/part-020.lua:4166");
NAmanage.SetSearch.info = __NA_SPLIT_LAZY("part-020.lua", 153715, 154288, 153747, "NA-split/common/part-020.lua:4195");
function NAmanage.SetSearch.norm(text)
	text = text or "";
	if NAgui.normalizeCommandFilter then
		text = NAgui.normalizeCommandFilter(text);
	else
		text = Lower(text);
	end;
	text = GSub(text, "^%s*(.-)%s*$", "%1");
	return text;
end;
function NAmanage.SetSearch.clean(text)
	text = text or "";
	local lowered = Lower(text);
	lowered = GSub(lowered, "<[^>]+>", "");
	lowered = GSub(lowered, "%s+", " ");
	lowered = GSub(lowered, "^%s*(.-)%s*$", "%1");
	return lowered;
end;
NAmanage.SetSearch.collectText = __NA_SPLIT_LAZY("part-020.lua", 154786, 155334, 154825, "NA-split/common/part-020.lua:4231");
function NAmanage.SetSearch.reset()
	for element, original in NAmanage.SetSearch.state.vis do
		if typeof(element) == "Instance" and element:IsA("GuiObject") then
			element.Visible = original;
		end;
	end;
	table.clear(NAmanage.SetSearch.state.vis);
	NAmanage.SetSearch.state.active = false;
	NAmanage.SetSearch.state.last = "";
	if NAUIMANAGER and NAUIMANAGER.SettingsList then
		updateCanvasSize(NAUIMANAGER.SettingsList, NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
	end;
end;
function NAmanage.SetSearch.match(element, query)
	if query == "" then
		return true;
	end;
	const info = NAmanage.SetSearch.info(element);
	if info == "" then
		return false;
	end;
	if Sub(info, 1, #query) == query then
		return true;
	end;
	return Find(info, query, 1, true) ~= nil;
end;
function NAmanage.SetSearch.isSect(element)
	if not element or typeof(element) ~= "Instance" then
		return false;
	end;
	if NAmanage.GetAttr(element, "NASettingsSection") == true then
		return true;
	end;
	return element.Name == "SectionTitle" and element:IsA("GuiObject");
end;
NAmanage.SetSearch.sectVis = __NA_SPLIT_LAZY("part-020.lua", 156443, 157587, 156478, "NA-split/common/part-020.lua:4288");
NAmanage.SetSearch.apply = __NA_SPLIT_LAZY("part-020.lua", 157591, 158681, 157624, "NA-split/common/part-020.lua:4328");
NAmanage.SetSearch.schedule = __NA_SPLIT_LAZY("part-020.lua", 158685, 159300, 158721, "NA-split/common/part-020.lua:4361");
function NAmanage.SetSearch.init()
	const input = NAUIMANAGER.SettingsSearchBox;
	if not input then
		return;
	end;
	NAlib.disconnect("settings_search_text");
	NAlib.connect("settings_search_text", (input:GetPropertyChangedSignal("Text")):Connect(function()
		NAmanage.SetSearch.schedule(input.Text or "");
	end));
	NAmanage.SetSearch.apply(input.Text or "");
end;
NAmanage.SetSearch.init();

originalIO.applyTabIDK=function()
	const baseSetTab = NAgui.setTab
	NAgui.setTab = function(name, opts)
		const page = baseSetTab(name, opts)
		if page then
			NAUIMANAGER.SettingsList = page
		end
		if opts and opts.user == true and NAmanage.BuildLazySettingsTab then
			pcall(NAmanage.BuildLazySettingsTab, name)
		end
		if NAmanage.SetSearch.state.active and NAmanage.SetSearch.state.last ~= "" then
			NAmanage.SetSearch.schedule(NAmanage.SetSearch.state.last, 0)
		end
		return page
	end
end
originalIO.applyTabIDK()

NAgui.addTab=__NA_SPLIT_LAZY("part-020.lua", 160264, 165323, 0, "NA-split/common/part-020.lua:4409")

SpawnCall(function()
	for _,v in NAmanage.QueryDescendants(NAStuff.NASCREENGUI, "UIStroke") do
		NAgui.RegisterColoredStroke(v)
	end
end)

NAmanage.stripChar = function(text, trimWhitespace)
	if not text then
		return ""
	end
	local cleaned = text:gsub("\t", "")
	if trimWhitespace ~= false then
		cleaned = cleaned:gsub("^%s*(.-)%s*$", "%1")
	end
	return cleaned
end

if not NAmanage.hasUIRefs(NAStuff.NASCREENGUI) then
	error("Nameless Admin command input is unavailable for autocomplete", 0)
end

do
	const prev = predictionInput
	predictionInput = NAUIMANAGER.cmdInput:Clone()
	if not predictionInput then
		error("Nameless Admin command input could not be cloned for autocomplete", 0)
	end
	if typeof(prev) == "Instance" and not NAmanage.sameInst(prev, NAUIMANAGER.cmdInput) then
		prev:Destroy()
	end
end
predictionInput.Name = "predictionInput"
predictionInput.TextEditable = false
predictionInput.Active = false
predictionInput.Selectable = false
predictionInput.TextTransparency = 0.55
predictionInput.TextColor3 = Color3.fromRGB(155, 155, 164)
predictionInput.BackgroundTransparency = 1
predictionInput.ZIndex = math.max(1, NAUIMANAGER.cmdInput.ZIndex - 1)
predictionInput.Parent = NAUIMANAGER.cmdInput.Parent
predictionInput.PlaceholderText = ""
predictionInput.Visible = false

NAmanage.SyncCmdPredictionVisual = __NA_SPLIT_LAZY("part-020.lua", 166696, 167650, 0, "NA-split/common/part-020.lua:4603")
NAlib.connect("CmdPredictionVisual", predictionInput:GetPropertyChangedSignal("Text"):Connect(NAmanage.SyncCmdPredictionVisual))
NAlib.connect("CmdPredictionTypedVisual", NAUIMANAGER.cmdInput:GetPropertyChangedSignal("Text"):Connect(NAmanage.SyncCmdPredictionVisual))
NAmanage.SyncCmdPredictionVisual()
NAmanage.ApplyCommandPredictionMode(NAmanage.IsLegacyCommandUI())

opt.NAAUTOSCALER = NAUIMANAGER.AUTOSCALER

	--[[NACaller(function()
		for i,v in NAmanage.QueryDescendants(NAStuff.NASCREENGUI, "Instance") do
			coreGuiProtection[v]=rPlayer.Name
		end
		NAlib.connect("CoreGuiProtection_Main", NAmanage.descAdd(NAStuff.NASCREENGUI, function(v)
			coreGuiProtection[v]=rPlayer.Name
		end))
		coreGuiProtection[NAStuff.NASCREENGUI]=rPlayer.Name

		meta=getrawmetatable(game)
		tostr=meta.__tostring
		setreadonly(meta,false)
		meta.__tostring=newcclosure(function(t)
			if coreGuiProtection[t] and not checkcaller() then
				return coreGuiProtection[t]
			end
			return tostr(t)
		end)
	end)
	if not __lt.cm("RunService", "IsStudio") then
		newGui=__lt.cm("CoreGui", "FindFirstChildWhichIsA", "NAStuff.NASCREENGUI")
		NAlib.connect("CoreGuiProtection_New", NAmanage.descAdd(newGui, function(v)
			coreGuiProtection[v]=rPlayer.Name
		end))
		for i,v in NAStuff.NASCREENGUI:GetChildren() do
			v.Parent=newGui
		end
		NAStuff.NASCREENGUI=newGui
	end]]

cmd.add({"rename"}, {"rename <text>", "Renames the admin UI placeholder to the given name"}, function(...)
	const newName = Concat({...}, " ")
	adminName = newName
	if NAUIMANAGER.cmdInput and NAUIMANAGER.cmdInput.PlaceholderText then
		NAUIMANAGER.cmdInput.PlaceholderText = newName
	end
end, true)

cmd.add({"unname"}, {"unname", "Resets the admin UI placeholder name to default"}, function()
	adminName = _na_env.NATestingVer and "NA Testing" or "Nameless Admin"
	if NAUIMANAGER.cmdInput and NAUIMANAGER.cmdInput.PlaceholderText then
		NAUIMANAGER.cmdInput.PlaceholderText = isAprilFools() and '🤡 '..adminName..curVer..' 🤡' or NAmanage.getSeasonEmoji()..' '..adminName..curVer..' '..NAmanage.getSeasonEmoji()
	end
end)

NAStuff._selectedCommandAddons = NAStuff._selectedCommandAddons or {}
NAStuff._selectedCommandAddons.specificTools = NAStuff._selectedCommandAddons.specificTools or {}
NAStuff._selectedCommandAddons.frozenParts = NAStuff._selectedCommandAddons.frozenParts or {}
NAStuff._selectedCommandAddons.propChanged = NAStuff._selectedCommandAddons.propChanged or {}

NAmanage.ResolveInstPath = NAmanage.ResolveInstPath or __NA_SPLIT_LAZY("part-020.lua", 170204, 172023, 0, "NA-split/common/part-020.lua:4680")


NAmanage.DeleteGuiAtPosition = NAmanage.DeleteGuiAtPosition or __NA_SPLIT_LAZY("part-020.lua", 172093, 173580, 0, "NA-split/common/part-020.lua:4748")

NAmanage.RemoveToolInst = NAmanage.RemoveToolInst or function(tool)
	if typeof(tool) ~= "Instance" then
		return false
	end
	if tool:IsA("Tool") or tool:IsA("HopperBin") then
		pcall(function()
			tool:Destroy()
		end)
		return true
	end
	return false
end

NAmanage.RemoveHeldTools = NAmanage.RemoveHeldTools or function()
	const char = getChar()
	local count = 0
	if not char then
		return 0
	end
	for _, item in char:GetChildren() do
		if NAmanage.RemoveToolInst(item) then
			count += 1
		end
	end
	return count
end

NAmanage.RemoveSpecificToolNow = NAmanage.RemoveSpecificToolNow or function(toolName)
	const wanted = Lower(tostring(toolName or ""))
	if wanted == "" then
		return 0
	end
	const char = getChar()
	const bp = getBp()
	const roots = { bp, char }
	local count = 0
	for _, root in roots do
		if root then
			for _, item in root:GetChildren() do
				if (item:IsA("Tool") or item:IsA("HopperBin")) and Lower(item.Name) == wanted then
					if NAmanage.RemoveToolInst(item) then
						count += 1
					end
				end
			end
		end
	end
	return count
end

NAmanage.SpecificToolMatches = NAmanage.SpecificToolMatches or function(item, wanted)
	return (typeof(item) == "Instance")
		and (item:IsA("Tool") or item:IsA("HopperBin"))
		and Lower(item.Name) == wanted
end

NAmanage.DisconnectSpecificToolRemovalRecord = NAmanage.DisconnectSpecificToolRemovalRecord or function(rec)
	if type(rec) ~= "table" then
		return
	end
	if type(rec.conns) == "table" then
		for i = 1, #rec.conns do
			rec.conns[i] = NAmanage.tryDisconnect(rec.conns[i])
		end
	end
	rec.conn = NAmanage.tryDisconnect(rec.conn)
end

NAmanage.StartSpecificToolRemoval = NAmanage.StartSpecificToolRemoval or __NA_SPLIT_LAZY("part-020.lua", 175331, 177459, 0, "NA-split/common/part-020.lua:4871")

NAmanage.StopSpecificToolRemoval = NAmanage.StopSpecificToolRemoval or function(toolName)
	const wanted = Lower(tostring(toolName or ""))
	const st = NAStuff._selectedCommandAddons
	if wanted == "" then
		return false, "Tool name is required."
	end
	const rec = st.specificTools[wanted]
	if not rec then
		return false, "No removal loop for "..wanted
	end
	NAmanage.DisconnectSpecificToolRemovalRecord(rec)
	st.specificTools[wanted] = nil
	return true, wanted
end

NAmanage.ClearSpecificToolRemoval = NAmanage.ClearSpecificToolRemoval or function()
	const st = NAStuff._selectedCommandAddons
	local count = 0
	for key, rec in st.specificTools do
		NAmanage.DisconnectSpecificToolRemovalRecord(rec)
		st.specificTools[key] = nil
		count += 1
	end
	return count
end

NAmanage.ShouldFreezePart = NAmanage.ShouldFreezePart or __NA_SPLIT_LAZY("part-020.lua", 178312, 178968, 0, "NA-split/common/part-020.lua:4979")

NAmanage.FreezeUnanchoredPart = NAmanage.FreezeUnanchoredPart or __NA_SPLIT_LAZY("part-020.lua", 179038, 179634, 0, "NA-split/common/part-020.lua:4997")

NAmanage.ThawUnanchored = NAmanage.ThawUnanchored or function()
	const st = NAStuff._selectedCommandAddons
	NAlib.disconnect("freeze_unanchored_added")
	local count = 0
	for part, rec in st.frozenParts do
		if rec then
			NAmanage.tryDisconnect(rec.conn)
			if rec.bp then pcall(function() rec.bp:Destroy() end) end
			if rec.bg then pcall(function() rec.bg:Destroy() end) end
		end
		st.frozenParts[part] = nil
		count += 1
	end
	return count
end

NAmanage.FreezeUnanchored = NAmanage.FreezeUnanchored or function()
	local count = 0
	for _, inst in Services.Workspace:QueryDescendants("BasePart") do
		if NAmanage.FreezeUnanchoredPart(inst) then
			count += 1
		end
	end
	NAlib.disconnect("freeze_unanchored_added")
	NAlib.connect("freeze_unanchored_added", Services.Workspace.DescendantAdded:Connect(function(inst)
		if NAmanage.FreezeUnanchoredPart(inst) then
			DebugNotif("Froze new unanchored part: "..inst.Name, 1)
		end
	end))
	return count
end

cmd.add({"autorespawn", "autore", "arespawn"}, {"autorespawn (autore,arespawn)", "Teleports you back to your death position after respawn"}, __NA_SPLIT_LAZY("part-020.lua", 180766, 181779, 0, "NA-split/common/part-020.lua:5052"))

cmd.add({"unautorespawn", "unautore", "unarespawn"}, {"unautorespawn (unautore,unarespawn)", "Stops AutoRespawn"}, function()
	NAStuff._selectedCommandAddons.autoRespawn = false
	NAStuff._selectedCommandAddons.autoRespawnCFrame = nil
	NAlib.disconnect("auto_respawn")
	DebugNotif("AutoRespawn disabled", 2)
end)

cmd.add({"guidelete", "gdel", "guidel"}, {"guidelete (gdel,guidel)", "Deletes GUI under mouse with Backspace/Delete, or under tap on mobile"}, __NA_SPLIT_LAZY("part-020.lua", 182248, 183447, 0, "NA-split/common/part-020.lua:5094"))

cmd.add({"unguidelete", "noguidelete", "ungdel", "unguidel"}, {"unguidelete (noguidelete,ungdel,unguidel)", "Disables GUI delete"}, function()
	NAlib.disconnect("gui_delete")
	DebugNotif("GUI delete disabled", 2)
end)

cmd.add({"deleteselectedtool", "dst", "dstool", "delstool"}, {"deleteselectedtool (dst,dstool,delstool)", "Deletes currently equipped tools"}, function()
	const count = NAmanage.RemoveHeldTools()
	DebugNotif(count > 0 and ("Deleted "..count.." selected tool(s)") or "No selected tool found", 2)
end)

cmd.add({"removespecifictool", "rstool", "rsptool", "rmsptool"}, {"removespecifictool <name> (rstool,rsptool,rmsptool)", "Automatically removes a specific tool from backpack/character"}, function(...)
	const name = Concat({...}, " ")
	local ok, msg = NAmanage.StartSpecificToolRemoval(name)
	DebugNotif(ok and ("Removing tool: "..msg) or msg, ok and 2 or 3)
end, true)

cmd.add({"unremovespecifictool", "unrstool", "unrsptool", "unrmsptool"}, {"unremovespecifictool <name> (unrstool,unrsptool,unrmsptool)", "Stops removing a specific tool"}, function(...)
	const name = Concat({...}, " ")
	local ok, msg = NAmanage.StopSpecificToolRemoval(name)
	DebugNotif(ok and ("Stopped removing tool: "..msg) or msg, ok and 2 or 3)
end, true)

cmd.add({"clearremovespecifictool", "clrrstool", "clearrstool", "crstool"}, {"clearremovespecifictool (clrrstool,clearrstool,crstool)", "Stops all specific tool removal loops"}, function()
	const count = NAmanage.ClearSpecificToolRemoval()
	DebugNotif("Cleared "..count.." specific tool removal loop(s)", 2)
end)

cmd.add({"propertychanged", "changed", "pchanged", "propchanged"}, {"propertychanged <path> <property> <command> [args]", "Runs a command when an instance property changes"}, __NA_SPLIT_LAZY("part-020.lua", 185221, 186394, 0, "NA-split/common/part-020.lua:5151"), true)

cmd.add({"unpropertychanged", "unchanged", "unpchanged", "unpropchanged"}, {"unpropertychanged [path] [property]", "Stops propertychanged listeners"}, __NA_SPLIT_LAZY("part-020.lua", 186557, 187108, 0, "NA-split/common/part-020.lua:5185"), true)

cmd.add({"loop"}, {"loop [delay] <command> [args]", "Directly starts a command loop without opening the loop popup"}, __NA_SPLIT_LAZY("part-020.lua", 187238, 187869, 0, "NA-split/common/part-020.lua:5205"), true)

cmd.add({"unloop"}, {"unloop", "Stops all active command loops"}, function()
	local count = 0
	for _, entry in NAmanage.GetLoops() do
		if entry and entry.key then
			const ok = NAmanage.StopLoop(entry.key)
			if ok then
				count += 1
			end
		end
	end
	DebugNotif("Stopped "..count.." loop(s)", 2)
end)

cmd.add({"repeat"}, {"repeat [amount] [delay] <command> [args]", "Runs a command a repeated amount of times"}, __NA_SPLIT_LAZY("part-020.lua", 188311, 189184, 0, "NA-split/common/part-020.lua:5241"), true)

cmd.add({"freezeunanchored", "freezeua", "fua"}, {"freezeunanchored (freezeua,fua)", "Freezes unanchored non-character parts"}, function()
	const count = NAmanage.FreezeUnanchored()
	DebugNotif("Froze "..count.." unanchored part(s)", 2)
end)

cmd.add({"thawunanchored", "thawua", "unfreezeunanchored", "unfreezeua", "tua"}, {"thawunanchored (thawua,unfreezeua,tua)", "Thaws parts frozen by freezeunanchored"}, function()
	const count = NAmanage.ThawUnanchored()
	DebugNotif("Thawed "..count.." frozen part(s)", 2)
end)

NAStuff.LastInputConns = NAStuff.LastInputConns or {}
NAStuff.PreferredInputConns = NAStuff.PreferredInputConns or {}
NAStuff.LastInputPatched = NAStuff.LastInputPatched or false

originalIO.ApplyLastInputPatch = __NA_SPLIT_LAZY("part-020.lua", 189943, 191397, 0, "NA-split/common/part-020.lua:5298")

originalIO.RevertLastInputPatch = __NA_SPLIT_LAZY("part-020.lua", 191436, 192033, 0, "NA-split/common/part-020.lua:5359")

--[[ GUI FUNCTIONS ]]--
patchedCommandColor = Color3.fromRGB(255, 115, 115)
pluginCommandColor = Color3.fromRGB(255, 196, 125)
cmdIntegrationColor = Color3.fromRGB(120, 180, 255)
iyIntegrationColor = Color3.fromRGB(255, 205, 110)

NAgui.addPatchedLabel=function(text)
	if not text then return text end
	if Lower(text):find("patched", 1, true) then
		return text
	end
	return "[PATCHED] "..text
end

NAgui.txtSize=__NA_SPLIT_LAZY("part-020.lua", 192465, 193022, 0, "NA-split/common/part-020.lua:5403")
NAmanage._commandWorkStates = NAmanage.ensureWeakKeyTable and NAmanage.ensureWeakKeyTable(NAmanage._commandWorkStates) or setmetatable({}, { __mode = "k" })
NAmanage.resetCommandWorkBudget = function()
	const thread = coroutine.running()
	if type(thread) == "thread" then
		const now = os.clock()
		NAmanage._commandWorkStates[thread] = {
			started = now;
			last = now;
			count = 0;
			lowImpact = IsOnMobile == true or (type(NAmanage.IsLowEndUI) == "function" and NAmanage.IsLowEndUI() == true);
		}
	end
end

NAmanage.cmdYield=__NA_SPLIT_LAZY("part-020.lua", 193571, 194488, 0, "NA-split/common/part-020.lua:5439")

NAmanage.sortCommandEntries = __NA_SPLIT_LAZY("part-020.lua", 194523, 195837, 0, "NA-split/common/part-020.lua:5469")

NAStuff.CommandBuildRevision = tonumber(NAStuff.CommandBuildRevision) or 0
NAStuff.CommandBuildSignatureApplied = NAStuff.CommandBuildSignatureApplied or nil

NAmanage.invalidateCommandBuild = NAmanage.invalidateCommandBuild or function()
	NAStuff.CommandBuildRevision = (tonumber(NAStuff.CommandBuildRevision) or 0) + 1
	NAStuff.CommandBuildSignatureCache = nil
	NAStuff.CommandBuildSignatureCacheRevision = nil
	return NAStuff.CommandBuildRevision
end

NAmanage.getCommandBuildSignature = NAmanage.getCommandBuildSignature or __NA_SPLIT_LAZY("part-020.lua", 196380, 197148, 0, "NA-split/common/part-020.lua:5533")

NAmanage.isCommandDataStale = NAmanage.isCommandDataStale or function()
	const currentSignature = NAmanage.getCommandBuildSignature and NAmanage.getCommandBuildSignature() or nil
	return currentSignature ~= (NAStuff.CommandBuildSignatureApplied or nil)
end

NAmanage.buildCommandDataPackage = __NA_SPLIT_LAZY("part-020.lua", 197451, 210530, 0, "NA-split/common/part-020.lua:5556")

NAmanage.buildCommandEntries=function()
	const package = NAmanage.buildCommandDataPackage()
	NAStuff.AutofillMetaByName = package and package.metaByName or {}
	return package and package.entries or {}, package and package.metaByName or {}
end

NAmanage.totalCommandCount=function()
	local count = countDictNA(cmds.Commands)
	if type(NAStuff.CmdIntegrationCommands) == "table" then
		count = count + #NAStuff.CmdIntegrationCommands
	end
	if type(NAStuff.IYIntegrationCommands) == "table" then
		count = count + #NAStuff.IYIntegrationCommands
	end
	return count
end
COMMAND_LIST_TOP_PADDING = 5
COMMAND_OVERSCAN_ROWS = 8
COMMAND_MIN_VISIBLE_ROWS = 18

NAmanage.cmdStatic = function()
	return false
end

NAmanage.vpSize = __NA_SPLIT_LAZY("part-020.lua", 211278, 211863, 0, "NA-split/common/part-020.lua:5961")

NAmanage.virtView = __NA_SPLIT_LAZY("part-020.lua", 211888, 212791, 0, "NA-split/common/part-020.lua:5984")

NAmanage.virtRange = function(tops, heights, firstY, lastY)
	const count = #tops
	local lo, hi, first = 1, count, count + 1
	while lo <= hi do
		const mid = math.floor((lo + hi) / 2)
		if tops[mid] + heights[mid] >= firstY then first = mid; hi = mid - 1 else lo = mid + 1 end
	end
	local last = first - 1
	lo, hi = first, count
	while lo <= hi do
		const mid = math.floor((lo + hi) / 2)
		if tops[mid] <= lastY then last = mid; lo = mid + 1 else hi = mid - 1 end
	end
	return first, last
end

NAmanage.cmdResp = __NA_SPLIT_LAZY("part-020.lua", 213324, 216045, 0, "NA-split/common/part-020.lua:6034")

NAmanage.Commands_ParseInlineArguments = function(raw)
	const out = {}
	raw = tostring(raw or "")
	if raw == "" then
		return out
	end
	if type(ParseArguments) == "function" then
		local okParse, parsed = pcall(ParseArguments, raw)
		if okParse and type(parsed) == "table" then
			for _, value in parsed do
				out[#out + 1] = value
			end
			return out
		end
	end
	for value in raw:gmatch("%S+") do
		out[#out + 1] = value
	end
	return out
end

NAmanage.Commands_RunInline = function(name, rawArguments)
	name = tostring(name or "")
	if name == "" or type(cmd) ~= "table" or type(cmd.run) ~= "function" then
		return
	end
	const runArgs = { name }
	for _, value in NAmanage.Commands_ParseInlineArguments(rawArguments) do
		runArgs[#runArgs + 1] = value
	end
	SpawnCall(function()
		cmd.run(runArgs)
	end)
end
