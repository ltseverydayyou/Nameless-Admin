NAmanage.Notepad_Init = __NA_SPLIT_LAZY("part-024.lua", 25, 77311, 0, "NA-split/common/part-024.lua:1")


NAmanage.SubplaceViewer = type(NAmanage.SubplaceViewer) == "table" and NAmanage.SubplaceViewer or {}
NAmanage.SubplaceViewer.root = "Nameless-Admin/SubplaceViewer"
NAmanage.SubplaceViewer.favoritesPath = NAmanage.SubplaceViewer.root.."/Favorites.json"
NAmanage.SubplaceViewer.favorites = type(NAmanage.SubplaceViewer.favorites) == "table" and NAmanage.SubplaceViewer.favorites or {}
NAmanage.SubplaceViewer.places = type(NAmanage.SubplaceViewer.places) == "table" and NAmanage.SubplaceViewer.places or {}
NAmanage.SubplaceViewer.placeIconAssets = type(NAmanage.SubplaceViewer.placeIconAssets) == "table" and NAmanage.SubplaceViewer.placeIconAssets or {}
NAmanage.SubplaceViewer.placeIconRequests = type(NAmanage.SubplaceViewer.placeIconRequests) == "table" and NAmanage.SubplaceViewer.placeIconRequests or {}
NAmanage.SubplaceViewer.teleportUniverseIds = type(NAmanage.SubplaceViewer.teleportUniverseIds) == "table" and NAmanage.SubplaceViewer.teleportUniverseIds or {}
NAmanage.SubplaceViewer.teleportUniverseRequests = type(NAmanage.SubplaceViewer.teleportUniverseRequests) == "table" and NAmanage.SubplaceViewer.teleportUniverseRequests or {}
NAmanage.SubplaceViewer.filter = NAmanage.SubplaceViewer.filter or "all"
NAmanage.SubplaceViewer.sort = NAmanage.SubplaceViewer.sort == "id" and "id" or "name"
NAmanage.SubplaceViewer.loaded = false
NAmanage.SubplaceViewer.loading = false
NAmanage.SubplaceViewer.fetchToken = tonumber(NAmanage.SubplaceViewer.fetchToken) or 0
NAmanage.SubplaceViewer.serverToken = tonumber(NAmanage.SubplaceViewer.serverToken) or 0
NAmanage.SubplaceViewer.serverPage = math.max(math.floor(tonumber(NAmanage.SubplaceViewer.serverPage) or 1), 1)
NAmanage.SubplaceViewer.serverPageSize = math.max(math.floor(tonumber(NAmanage.SubplaceViewer.serverPageSize) or 20), 1)
NAmanage.SubplaceViewer.serverTotalPages = math.max(math.floor(tonumber(NAmanage.SubplaceViewer.serverTotalPages) or 1), 1)
NAmanage.SubplaceViewer.serverApiLoading = false
NAmanage.SubplaceViewer.serverBases = type(NAmanage.SubplaceViewer.serverBases) == "table" and NAmanage.SubplaceViewer.serverBases or {
	"https://games.rotunnel.com";
	"https://games.roproxy.com";
	"https://games.roblox.com";
}
NAmanage.SubplaceViewer.serverWorker = NAmanage.SubplaceViewer.serverWorker or "https://solaraserverhop.ltseverydayyou.workers.dev"
NAmanage.SubplaceViewer.viewMode = NAmanage.SubplaceViewer.viewMode or "places"

NAmanage.SubplaceViewer.teleportGuiToken = tonumber(NAmanage.SubplaceViewer.teleportGuiToken) or 0
NAmanage.SubplaceViewer.teleportGui = nil
NAmanage.SubplaceViewer.teleportHandoffGui = nil

NAmanage.SubplaceViewer_GetPlaceThumbnail = function(placeId, width, height)
	const destinationId = tonumber(placeId) or tonumber(game.PlaceId) or 0
	return "rbxthumb://type=Asset&id="..tostring(destinationId)
		.."&w="..tostring(tonumber(width) or 150)
		.."&h="..tostring(tonumber(height) or 150)
end

NAmanage.SubplaceViewer_GetPlaceIcon = __NA_SPLIT_LAZY("part-024.lua", 80298, 80901, 0, "NA-split/common/part-024.lua:2381")

NAmanage.TeleportGui_GetBackdrop = function(placeId)
	const id = tonumber(placeId) or tonumber(game.PlaceId) or 0
	return "rbxthumb://type=GameThumbnail&id="..tostring(id).."&w=768&h=432"
end

NAmanage.TeleportGui_Protect = __NA_SPLIT_LAZY("part-024.lua", 81135, 81791, 0, "NA-split/common/part-024.lua:2399")

NAmanage.TeleportGui_GetIcon = __NA_SPLIT_LAZY("part-024.lua", 81827, 82565, 0, "NA-split/common/part-024.lua:2423")

NAmanage.TeleportGui_ResolveDestinationIcon = __NA_SPLIT_LAZY("part-024.lua", 82616, 84501, 0, "NA-split/common/part-024.lua:2448")

NAmanage.SubplaceViewer_GetPlaceName = function(placeId)
	const state = NAmanage.SubplaceViewer
	for _, place in state.places do
		if tonumber(place.PlaceId) == tonumber(placeId) then
			return tostring(place.Name or ("Place "..tostring(placeId)))
		end
	end
	if tonumber(placeId) == tonumber(game.PlaceId) then
		return tostring(game.Name)
	end
	return "Place "..tostring(placeId)
end

NAmanage.SubplaceViewer_ClearTeleportGui = __NA_SPLIT_LAZY("part-024.lua", 84949, 85757, 0, "NA-split/common/part-024.lua:2517")

NAmanage.TeleportGui_GetViewportSize = function(gui)
	local viewport = Vector2.new(1280, 720)
	const camera = Services.Workspace and Services.Workspace.CurrentCamera
	if camera then
		local ok, size = pcall(function() return camera.ViewportSize end)
		if ok and typeof(size) == "Vector2" and size.X > 0 and size.Y > 0 then
			viewport = size
		end
	end
	const root = gui and gui:FindFirstChild("Root")
	if root and root.AbsoluteSize.X > 0 and root.AbsoluteSize.Y > 0 then
		viewport = root.AbsoluteSize
	end
	return viewport
end

NAmanage.TeleportGui_ApplyResponsiveLayout = __NA_SPLIT_LAZY("part-024.lua", 86353, 91536, 0, "NA-split/common/part-024.lua:2560")

NAmanage._teleportGuiLayoutConns = NAmanage._teleportGuiLayoutConns or setmetatable({}, { __mode = "k" })
NAmanage.TeleportGui_BindResponsiveLayout = __NA_SPLIT_LAZY("part-024.lua", 91692, 92902, 0, "NA-split/common/part-024.lua:2685")

NAmanage.TeleportGui_ApplyStaticState = __NA_SPLIT_LAZY("part-024.lua", 92947, 97126, 0, "NA-split/common/part-024.lua:2731")

NAmanage.SubplaceViewer_CreateTeleportGui = __NA_SPLIT_LAZY("part-024.lua", 97175, 122695, 0, "NA-split/common/part-024.lua:2800")

NAmanage.SubplaceViewer_PerformTeleport = function(placeId, placeName, action, serverId, detail)
	const lp = (Services.Players and Services.Players.LocalPlayer) or player
	const meta = {
		placeId = placeId;
		placeName = placeName;
		action = action;
		detail = detail;
	}
	if type(serverId) == "string" and serverId ~= "" then
		return NAmanage.TeleportServiceCall("TeleportToPlaceInstance", { placeId, serverId, lp }, meta)
	end
	return NAmanage.TeleportServiceCall("Teleport", { placeId, lp }, meta)
end

NAmanage.SubplaceViewer_HandleArrivingTeleportGui = __NA_SPLIT_LAZY("part-024.lua", 123275, 129683, 0, "NA-split/common/part-024.lua:3383")

Defer(NAmanage.SubplaceViewer_HandleArrivingTeleportGui)

NAmanage.TeleportGui_Create = function(placeId, placeName, action, detail)
	return NAmanage.SubplaceViewer_CreateTeleportGui(placeId, placeName, action, detail)
end

NAmanage.TeleportGui_Clear = function(gui)
	return NAmanage.SubplaceViewer_ClearTeleportGui(gui)
end

NAmanage.TeleportGui_Cancel = function()
	NAStuff.TeleportExperienceFallback = nil
	NAStuff.TeleportGuiCancelUntil = os.clock() + 2
	NAStuff.teleportTransition = false
	NAStuff.teleportTransitionSince = nil
	NAStuff.teleportTransitionToken = nil
	NAStuff._qotQueued = false
	NAStuff.RjreWaitingForTeleport = false
	NAmanage.TeleportGui_Clear()
	if type(NAmanage.GameTeleportGui_Disarm) == "function" then
		NAmanage.GameTeleportGui_Disarm()
	end
	return true
end

NAmanage.TeleportGui_GetPlaceName = function(placeId)
	return NAmanage.SubplaceViewer_GetPlaceName(placeId)
end

NAmanage.TeleportServiceCall = __NA_SPLIT_LAZY("part-024.lua", 130651, 132334, 0, "NA-split/common/part-024.lua:3561")

NAmanage.GameTeleportGui = type(NAmanage.GameTeleportGui) == "table" and NAmanage.GameTeleportGui or {}

NAmanage.TeleportGui_UpdateDestination = __NA_SPLIT_LAZY("part-024.lua", 132487, 135108, 0, "NA-split/common/part-024.lua:3615")

NAmanage.GameTeleportGui_Disarm = __NA_SPLIT_LAZY("part-024.lua", 135147, 135762, 0, "NA-split/common/part-024.lua:3673")

NAmanage.GameTeleportGui_Arm = __NA_SPLIT_LAZY("part-024.lua", 135798, 137087, 0, "NA-split/common/part-024.lua:3693")

NAmanage.GameTeleportGui_Reset = function()
	const state = NAmanage.GameTeleportGui
	state.prearmedGui = nil
	state.lastPlaceId = nil
	state.lastAt = 0
	state.lastGui = nil
	state.inFlight = false
	if NAStuff.CustomTeleportGuiEnabled ~= false and NAStuff.CustomTeleportGuiGameTeleportsEnabled == true and NAStuff.AntiTeleportHooked ~= true then
		Delay(0.25, function()
			if NAStuff.teleportTransition ~= true then
				pcall(NAmanage.GameTeleportGui_Arm)
			end
		end)
	end
end

NAmanage.GameTeleportGui_OnTeleport = __NA_SPLIT_LAZY("part-024.lua", 137626, 139948, 0, "NA-split/common/part-024.lua:3749")

if NAStuff.CustomTeleportGuiGameTeleportsEnabled == true then
	Delay(1.25, function()
		if NAStuff.teleportTransition ~= true then
			pcall(NAmanage.GameTeleportGui_Arm)
		end
	end)
end

NAmanage.SubplaceViewer_UpdateResponsiveLayout = function()
	const state = NAmanage.SubplaceViewer
	const ui = state.ui or NAmanage.SubplaceViewer_GetUI()
	if not (ui and ui.frame) then
		return false
	end
	const width = math.max(1, ui.frame.AbsoluteSize.X)
	const previousCompact = state.compact == true
	const previousPhone = state.phone == true
	state.compact = IsOnMobile == true or width < 660
	state.phone = width < 500
	return previousCompact ~= state.compact or previousPhone ~= state.phone
end

NAmanage.SubplaceViewer_ApplyResponsive = __NA_SPLIT_LAZY("part-024.lua", 140708, 141409, 0, "NA-split/common/part-024.lua:3837")

NAmanage.SubplaceViewer_GetUI = __NA_SPLIT_LAZY("part-024.lua", 141446, 142265, 0, "NA-split/common/part-024.lua:3864")

NAmanage.SubplaceViewer_RefreshScroll = __NA_SPLIT_LAZY("part-024.lua", 142310, 143268, 0, "NA-split/common/part-024.lua:3885")

NAmanage.SubplaceViewer_SaveFavorites = __NA_SPLIT_LAZY("part-024.lua", 143313, 143883, 0, "NA-split/common/part-024.lua:3919")

NAmanage.SubplaceViewer_LoadFavorites = __NA_SPLIT_LAZY("part-024.lua", 143928, 144453, 0, "NA-split/common/part-024.lua:3933")

NAmanage.SubplaceViewer_HttpJson = function(url)
	local ok, body = pcall(_na_boot.httpGet, url, { maxAttempts = 4; timeout = 12 })
	if not ok or type(body) ~= "string" then return nil, body end
	local decodedOk, data = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
	if not decodedOk then return nil, data end
	return data
end

NAmanage.SubplaceViewer_ApplyPlaceIcon = __NA_SPLIT_LAZY("part-024.lua", 144855, 145368, 0, "NA-split/common/part-024.lua:3952")

NAmanage.SubplaceViewer_FetchPlaceIconAssets = __NA_SPLIT_LAZY("part-024.lua", 145420, 146635, 0, "NA-split/common/part-024.lua:3966")

NAmanage.SubplaceViewer_ApplyCachedPlaceIcons = function(places)
	const state = NAmanage.SubplaceViewer
	for _, place in places do
		const cached = state.placeIconAssets[tonumber(place.PlaceId)]
		if type(cached) == "number" then
			place.IconAssetId = cached
		elseif cached == false then
			place.IconAssetId = 0
		end
	end
end

NAmanage.SubplaceViewer_FetchServers = __NA_SPLIT_LAZY("part-024.lua", 147022, 148451, 0, "NA-split/common/part-024.lua:4014")

NAmanage.SubplaceViewer_NormalizeServers = __NA_SPLIT_LAZY("part-024.lua", 148499, 149191, 0, "NA-split/common/part-024.lua:4050")

NAmanage.SubplaceViewer_CollectServers = __NA_SPLIT_LAZY("part-024.lua", 149237, 150692, 0, "NA-split/common/part-024.lua:4072")

NAmanage.SubplaceViewer_TeleportServer = __NA_SPLIT_LAZY("part-024.lua", 150738, 151688, 0, "NA-split/common/part-024.lua:4115")

NAmanage.SubplaceViewer_Hop = __NA_SPLIT_LAZY("part-024.lua", 151723, 154114, 0, "NA-split/common/part-024.lua:4136")

NAmanage.SubplaceViewer_RenderServerResults = __NA_SPLIT_LAZY("part-024.lua", 154165, 166276, 0, "NA-split/common/part-024.lua:4188")

NAmanage.SubplaceViewer_ShowServers = __NA_SPLIT_LAZY("part-024.lua", 166319, 168494, 0, "NA-split/common/part-024.lua:4398")

NAmanage.ServerList = type(NAmanage.ServerList) == "table" and NAmanage.ServerList or {}
NAmanage.ServerList.layout = NAmanage.ServerList.layout == "grid" and "grid" or "list"
NAmanage.ServerList.sort = table.find({"latency","players","uptime","version","fps"}, NAmanage.ServerList.sort) and NAmanage.ServerList.sort or "latency"
NAmanage.ServerList.hideFull = NAmanage.ServerList.hideFull == true
NAmanage.ServerList.servers = type(NAmanage.ServerList.servers) == "table" and NAmanage.ServerList.servers or {}
NAmanage.ServerList.fetchToken = tonumber(NAmanage.ServerList.fetchToken) or 0
NAmanage.ServerList.page = math.max(math.floor(tonumber(NAmanage.ServerList.page) or 1), 1)
NAmanage.ServerList.pageSize = math.max(math.floor(tonumber(NAmanage.ServerList.pageSize) or 20), 1)
NAmanage.ServerList.totalPages = math.max(math.floor(tonumber(NAmanage.ServerList.totalPages) or 1), 1)
NAmanage.ServerList.loading = false
NAmanage.ServerList.enriching = false
NAmanage.ServerList.apiLoading = false
NAmanage.ServerList.bound = false

NAmanage.ServerList_GetUI = __NA_SPLIT_LAZY("part-024.lua", 169576, 171307, 0, "NA-split/common/part-024.lua:4460")

NAmanage.ServerList_EnsurePager = __NA_SPLIT_LAZY("part-024.lua", 171346, 173391, 0, "NA-split/common/part-024.lua:4491")

NAmanage.ServerList_UpdatePager = __NA_SPLIT_LAZY("part-024.lua", 173430, 174263, 0, "NA-split/common/part-024.lua:4545")

NAmanage.ServerList_SetPage = function(page)
	const state = NAmanage.ServerList
	state.page = math.clamp(math.floor(tonumber(page) or 1), 1, math.max(tonumber(state.totalPages) or 1, 1))
	const ui = state.ui or NAmanage.ServerList_GetUI()
	if ui and ui.list then ui.list.CanvasPosition = Vector2.new(0, 0) end
	NAmanage.ServerList_Render()
end

NAmanage.ServerList_ApplyResponsive = __NA_SPLIT_LAZY("part-024.lua", 174659, 175246, 0, "NA-split/common/part-024.lua:4572")

NAmanage.ServerList_HttpJson = function(url)
	if type(NAmanage.SubplaceViewer_HttpJson) == "function" then
		return NAmanage.SubplaceViewer_HttpJson(url)
	end
	if type(NAStuff.srv) == "table" and type(NAStuff.srv.get) == "function" and type(NAStuff.srv.j) == "function" then
		const body = NAStuff.srv:get(url)
		const data = NAStuff.srv:j(body)
		if type(data) == "table" then return data end
	end
	return nil, "request failed"
end

NAmanage.ServerList_FetchPage = __NA_SPLIT_LAZY("part-024.lua", 175729, 177389, 0, "NA-split/common/part-024.lua:4603")

NAmanage.ServerList_Collect = __NA_SPLIT_LAZY("part-024.lua", 177424, 179233, 0, "NA-split/common/part-024.lua:4644")

NAmanage.ServerList_EnsureCurrent = __NA_SPLIT_LAZY("part-024.lua", 179274, 180540, 0, "NA-split/common/part-024.lua:4699")

NAmanage.ServerList_Sort = __NA_SPLIT_LAZY("part-024.lua", 180572, 181835, 0, "NA-split/common/part-024.lua:4733")

NAmanage.ServerList_ApplyLayout = __NA_SPLIT_LAZY("part-024.lua", 181874, 182626, 0, "NA-split/common/part-024.lua:4767")

NAmanage.ServerList_Render = __NA_SPLIT_LAZY("part-024.lua", 182660, 188692, 0, "NA-split/common/part-024.lua:4788")

NAmanage.ServerList_Refresh = __NA_SPLIT_LAZY("part-024.lua", 188727, 191022, 0, "NA-split/common/part-024.lua:4888")

NAmanage.ServerList_Init = __NA_SPLIT_LAZY("part-024.lua", 191054, 194417, 0, "NA-split/common/part-024.lua:4949")

NAmanage.ServerList_Toggle = __NA_SPLIT_LAZY("part-024.lua", 194451, 195132, 0, "NA-split/common/part-024.lua:5015")

Defer(NAmanage.ServerList_Init)

NAmanage.SubplaceViewer_Render = __NA_SPLIT_LAZY("part-024.lua", 195205, 203855, 0, "NA-split/common/part-024.lua:5034")

NAmanage.SubplaceViewer_Fetch = __NA_SPLIT_LAZY("part-024.lua", 203892, 205422, 0, "NA-split/common/part-024.lua:5187")

NAmanage.SubplaceViewer_Init = __NA_SPLIT_LAZY("part-024.lua", 205458, 209363, 0, "NA-split/common/part-024.lua:5228")

NAmanage.SubplaceViewer_Toggle = __NA_SPLIT_LAZY("part-024.lua", 209401, 210005, 0, "NA-split/common/part-024.lua:5313")

NAmanage.Notepad_Toggle = __NA_SPLIT_LAZY("part-024.lua", 210036, 210750, 0, "NA-split/common/part-024.lua:5329")

NAmanage.StandardWindowResponsive = type(NAmanage.StandardWindowResponsive) == "table" and NAmanage.StandardWindowResponsive or {}
NAmanage.StandardWindowResponsive.configs = {
	ChatLogs = { frame = "chatLogsFrame"; baseWidth = 600; baseHeight = 400; minWidth = 420; minHeight = 280; mobileMinWidth = 300; mobileMinHeight = 260; };
	Console = { frame = "NAconsoleFrame"; baseWidth = 560; baseHeight = 380; minWidth = 400; minHeight = 270; mobileMinWidth = 280; mobileMinHeight = 220; };
	CommandKeybinds = { frame = "CommandKeybindsFrame"; baseWidth = 640; baseHeight = 470; minWidth = 460; minHeight = 320; mobileMinWidth = 300; mobileMinHeight = 240; };
	Waypoints = { frame = "WaypointFrame"; baseWidth = 640; baseHeight = 430; minWidth = 460; minHeight = 300; mobileMinWidth = 320; mobileMinHeight = 270; };
	Binders = { frame = "BindersFrame"; baseWidth = 560; baseHeight = 390; minWidth = 400; minHeight = 280; mobileMinWidth = 280; mobileMinHeight = 220; };
	Plugins = { frame = "PluginsFrame"; baseWidth = 620; baseHeight = 440; minWidth = 440; minHeight = 300; mobileMinWidth = 300; mobileMinHeight = 240; };
	Music = { frame = "MusicFrame"; baseWidth = 620; baseHeight = 450; minWidth = 420; minHeight = 290; mobileMinWidth = 300; mobileMinHeight = 240; };
	Purchases = { frame = "PurchaseFrame"; baseWidth = 820; baseHeight = 640; minWidth = 460; minHeight = 360; mobileMinWidth = 280; mobileMinHeight = 280; };
}
NAmanage.StandardWindowResponsive.Apply = __NA_SPLIT_LAZY("part-024.lua", 212233, 212749, 0, "NA-split/common/part-024.lua:5366")
NAmanage.StandardWindowResponsive.Bind = __NA_SPLIT_LAZY("part-024.lua", 212793, 213744, 0, "NA-split/common/part-024.lua:5383")

NAStuff.cmdInputAtInit = NAUIMANAGER and NAUIMANAGER.cmdInput
NAStuff.keepCmdFocus = false
if NAStuff.cmdInputAtInit then
	NAStuff.keepCmdFocus = NAStuff.cmdInputAtInit:IsFocused()
	if not NAStuff.keepCmdFocus and Services.UserInputService.GetFocusedTextBox then
		NAStuff.keepCmdFocus = __lt.cm("UserInputService", "GetFocusedTextBox") == NAStuff.cmdInputAtInit
	end
end
if not NAStuff.keepCmdFocus then
	NAgui.barDeselect(0)
else
	NAStuff.cmdBarSelected = true
	NAmanage.setCmdAutofillClickable(true)
end
NAUIMANAGER.cmdBar.Visible=true

function NAStartupUI(label, spacing, callback)
	if NAmanage.spawnStartupLoader then
		return NAmanage.spawnStartupLoader(label, callback, { spacing = spacing })
	end
	return Spawn(function()
		local ok, err = pcall(callback)
		if not ok then warn(err) end
	end)
end

NAStartupUI("Responsive:StandardWindows", 0, function()
	if NAmanage.StandardWindowResponsive and NAmanage.StandardWindowResponsive.Bind then
		NAmanage.StandardWindowResponsive.Bind()
	end
end)
NAStartupUI("Menu:ChatLogs", 0, function() if NAUIMANAGER.chatLogsFrame then NAgui.menuv3(NAUIMANAGER.chatLogsFrame) end end)
NAStartupUI("Menu:NAChat", 0.005, function() if NAUIMANAGER.NAchatFrame then NAgui.menuv2(NAUIMANAGER.NAchatFrame) end end)
NAStartupUI("Menu:Console", 0.01, function() if NAUIMANAGER.NAconsoleFrame then NAgui.menuv2(NAUIMANAGER.NAconsoleFrame) end end)
NAStartupUI("Menu:Commands", 0.02, function()
	if NAUIMANAGER.commandsFrame then
		NAgui.menu(NAUIMANAGER.commandsFrame)
		if NAmanage.Commands_SyncHiddenState then
			NAmanage.Commands_SyncHiddenState({ responsive = false; syncRows = false })
		end
	end
end)
NAStartupUI("Menu:CommandKeybinds", 0.03, function() if NAUIMANAGER.CommandKeybindsFrame then NAgui.menu(NAUIMANAGER.CommandKeybindsFrame) end end)
NAStartupUI("Menu:Settings", 0.04, function() if NAUIMANAGER.SettingsFrame then NAgui.menu(NAUIMANAGER.SettingsFrame) end end)
NAStartupUI("Menu:Waypoints", 0.05, function() if NAUIMANAGER.WaypointFrame then NAgui.menu(NAUIMANAGER.WaypointFrame) end end)
NAStartupUI("Menu:Binders", 0.06, function() if NAUIMANAGER.BindersFrame then NAgui.menu(NAUIMANAGER.BindersFrame) end end)
NAStartupUI("Menu:PluginsBind", 0.07, function() if NAmanage.PluginsWindow_Bind then NAmanage.PluginsWindow_Bind() end end)
NAStartupUI("Menu:Music", 0.25, function()
	if NAUIMANAGER.MusicFrame then
		if NAmanage.MusicWindowInit then NAmanage.MusicWindowInit() end
		NAgui.menu(NAUIMANAGER.MusicFrame)
	end
end)
NAStartupUI("Menu:Purchases", 0.075, function() if NAmanage.PurchaseWindow_Init then NAmanage.PurchaseWindow_Init() end end)
NAStartupUI("Menu:Executor", 0.08, function() if NAUIMANAGER.ExecutorFrame then NAgui.menu(NAUIMANAGER.ExecutorFrame) end end)
NAStartupUI("Menu:Notepad", 0.09, function() if NAUIMANAGER.NotepadFrame then NAgui.menu(NAUIMANAGER.NotepadFrame) end end)
NAStartupUI("Menu:ScriptHub", 0.1, function() if NAUIMANAGER.ScriptHubFrame then NAgui.menu(NAUIMANAGER.ScriptHubFrame) end end)
NAStartupUI("Menu:SubplaceViewer", 0.1, function() if NAUIMANAGER.SubplaceViewerFrame then NAgui.menu(NAUIMANAGER.SubplaceViewerFrame) end end)
NAStartupUI("Menu:ServerList", 0.105, function() if NAUIMANAGER.ServerListFrame then NAgui.menu(NAUIMANAGER.ServerListFrame) end end)

--[[ GUI RESIZE FUNCTION ]]--

NAStartupUI("Resize:ChatLogs", 0.1, function() if NAUIMANAGER.chatLogsFrame then NAgui.resizeable(NAUIMANAGER.chatLogsFrame) end end)
NAStartupUI("Resize:NAChat", 0.105, function()
	if NAUIMANAGER.NAchatFrame then
		NAgui.resizeable(NAUIMANAGER.NAchatFrame, Vector2.new(520, 360), Vector2.new(1400, 920))
	end
end)
NAStartupUI("Resize:Console", 0.11, function() if NAUIMANAGER.NAconsoleFrame then NAgui.resizeable(NAUIMANAGER.NAconsoleFrame) end end)
NAStartupUI("Resize:Commands", 0.12, function()
	if NAUIMANAGER.commandsFrame then
		NAgui.resizeable(NAUIMANAGER.commandsFrame, Vector2.new(180, 118), Vector2.new(5000, 5000))
		if NAmanage.cmdResp then
			NAmanage.cmdResp(false)
			NAmanage.cmdRespRf = function(center)
				if not (NAUIMANAGER and NAUIMANAGER.commandsFrame and NAUIMANAGER.commandsFrame.Visible) then
					return
				end
				if NAmanage.Commands_SyncHiddenState and not NAmanage.Commands_SyncHiddenState({ center = center == true; responsive = false; syncRows = false }) then
					return
				end
				NAmanage.cmdResp(center == true)
				if NAmanage["syncVisibleCommandRows"] then
					NAmanage["syncVisibleCommandRows"]()
				end
			end
			NAlib.disconnect("NA_CommandsResponsive")
			if NAStuff.NASCREENGUI then
				NAlib.connect("NA_CommandsResponsive", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					NAmanage.cmdRespRf(true)
				end))
			end
			if NAUIMANAGER.AUTOSCALER then
				NAlib.connect("NA_CommandsResponsive", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(function()
					NAmanage.cmdRespRf(true)
				end))
			end
			NAlib.connect("NA_CommandsResponsive", NAUIMANAGER.commandsFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				NAmanage.cmdRespRf(false)
			end))
		end
	end
end)
NAStartupUI("Resize:CommandKeybinds", 0.13, function()
	if NAUIMANAGER.CommandKeybindsFrame then
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(640, 470, { minWidth = 460; minHeight = 320; mobileMinWidth = 300; mobileMinHeight = 240; })
		NAgui.resizeable(NAUIMANAGER.CommandKeybindsFrame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(1400, 920))
	end
end)
NAStartupUI("Resize:Settings", 0.14, function()
	if NAUIMANAGER.SettingsFrame then
		NAgui.resizeable(NAUIMANAGER.SettingsFrame, NAmanage.GetSettingsResizeMin and NAmanage.GetSettingsResizeMin() or nil, Vector2.new(5000, 5000))
		if NAmanage.SettingsTabLayout and type(NAmanage.SettingsTabLayout.Apply) == "function" then
			NAmanage.SettingsTabLayout.Apply()
		end
	end
end)
NAStartupUI("Resize:Waypoints", 0.15, function() if NAUIMANAGER.WaypointFrame then NAgui.resizeable(NAUIMANAGER.WaypointFrame) end end)
NAStartupUI("Resize:Binders", 0.16, function() if NAUIMANAGER.BindersFrame then NAgui.resizeable(NAUIMANAGER.BindersFrame) end end)
NAStartupUI("Resize:Music", 0.3, function()
	if NAUIMANAGER.MusicFrame then
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(620, 450, { minWidth = 420; minHeight = 290; mobileMinWidth = 300; mobileMinHeight = 240; })
		NAgui.resizeable(NAUIMANAGER.MusicFrame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(1100, 820))
	end
end)
NAStartupUI("Resize:ScriptHub", 0.31, function()
	if NAUIMANAGER.ScriptHubFrame then
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(760, 520, { minWidth = 560; minHeight = 360; mobileMinWidth = 280; mobileMinHeight = 230; })
		NAgui.resizeable(NAUIMANAGER.ScriptHubFrame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(5000, 5000))
	end
end)
NAStartupUI("Resize:SubplaceViewer", 0.2, function()
	if NAUIMANAGER.SubplaceViewerFrame then
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(780, 530, { minWidth = 560; minHeight = 360; mobileMinWidth = 280; mobileMinHeight = 230; })
		NAgui.resizeable(NAUIMANAGER.SubplaceViewerFrame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(5000, 5000))
	end
end)
NAStartupUI("Resize:ServerList", 0.205, function()
	if NAUIMANAGER.ServerListFrame then
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(820, 560, { minWidth = 620; minHeight = 420; mobileMinWidth = 340; mobileMinHeight = 300; })
		NAgui.resizeable(NAUIMANAGER.ServerListFrame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(5000, 5000))
	end
end)
NAStartupUI("Resize:Executor", 0.17, function()
	if NAUIMANAGER.ExecutorFrame then
		const exMin = IsOnMobile and Vector2.new(340, 280) or Vector2.new(680, 420)
		NAgui.resizeable(NAUIMANAGER.ExecutorFrame, exMin, Vector2.new(5000, 5000))
	end
end)
NAStartupUI("Resize:Notepad", 0.18, function()
	if NAUIMANAGER.NotepadFrame then
		const npVp = Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		const npSmall = IsOnMobile or npVp.X < 720 or npVp.Y < 520
		const npMin = npSmall and Vector2.new(280, 230) or Vector2.new(460, 340)
		NAgui.resizeable(NAUIMANAGER.NotepadFrame, npMin, Vector2.new(5000, 5000))
	end
end)

NAStuff.ExecutorStartupDeferred = true
NAStuff.NotepadStartupDeferred = true
if NAmanage.pulseLoadingUI then
	NAmanage.pulseLoadingUI("deferring heavy panels", 0.985)
end
if NAStuff.ExecutorPrewarmAfterLoad == true then
	Defer(function()
		Wait(1.25)
		if NAmanage.Executor_Init then
			pcall(NAmanage.Executor_Init)
		end
	end)
end
if NAStuff.NotepadPrewarmAfterLoad == true then
	Defer(function()
		Wait(1.5)
		if NAmanage.Notepad_Init then
			pcall(NAmanage.Notepad_Init)
		end
	end)
end
NAStartupUI("TopbarInit", 0.2, function()
	if NAmanage.Topbar_Init then
		pcall(NAmanage.Topbar_Init)
	end
end)
NAStartupUI("SideSwipeInit", 0.22, function()
	if NAmanage.SideSwipe_Init then
		pcall(NAmanage.SideSwipe_Init)
	end
end)

if NAStuff.uiBootHidden and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI:IsA("ScreenGui") then
	pcall(function()
		NAStuff.NASCREENGUI.Enabled = true
	end)
	NAStuff.uiBootHidden = false
end
if NAmanage.pulseLoadingUI then
	NAmanage.pulseLoadingUI("starting icon and quick controls", 0.99)
end

--[[ CMDS COMMANDS SEARCH FUNCTION ]]--
NAgui.normalizeCommandFilter=function(text)
	text = text or ""
	return Lower(GSub(text, ";", ""))
end

NAgui.sanitizeCommandInfo=__NA_SPLIT_LAZY("part-024.lua", 223398, 224369, 0, "NA-split/common/part-024.lua:5615")

NAgui.filterCommandList = __NA_SPLIT_LAZY("part-024.lua", 224400, 227489, 0, "NA-split/common/part-024.lua:5635")

commandFilterTick = 0
NAlib.disconnect("commands_filter_text")
NAlib.connect("commands_filter_text", NAUIMANAGER.commandsFilter:GetPropertyChangedSignal("Text"):Connect(function()
	commandFilterTick += 1
	const thisTick = commandFilterTick
	Delay(0, function()
		if thisTick ~= commandFilterTick then
			return
		end
		if NAUIMANAGER and NAUIMANAGER.commandsFilter then
			NAgui.filterCommandList(NAUIMANAGER.commandsFilter.Text)
		end
	end)
end))
