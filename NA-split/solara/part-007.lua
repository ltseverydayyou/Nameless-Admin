NAmanage.PartESP_UpdateEntry = __NA_SPLIT_LAZY("part-007.lua", 32, 8484, 0, "NA-split/common/part-007.lua:1")

NAmanage.PartESP_UpdateTexts = __NA_SPLIT_LAZY("part-007.lua", 8520, 10588, 0, "NA-split/common/part-007.lua:222")

NAmanage.PartESP_StartHeartbeat = __NA_SPLIT_LAZY("part-007.lua", 10627, 11230, 0, "NA-split/common/part-007.lua:301")

NAmanage.PartESP_StopHeartbeat = function()
	const entries = NAStuff.partESPEntries
	if entries and next(entries) then return end
	NAlib.disconnect("esp_part_update")
	NAStuff.partESPUpdateSignal = nil
end

NAmanage.PartESP_RegisterEntry = __NA_SPLIT_LAZY("part-007.lua", 11482, 13749, 0, "NA-split/common/part-007.lua:325")

NAmanage.PartESP_UnregisterEntry = __NA_SPLIT_LAZY("part-007.lua", 13789, 16491, 0, "NA-split/common/part-007.lua:397")

NAmanage.PartESP_RebuildVisuals = __NA_SPLIT_LAZY("part-007.lua", 16530, 17302, 0, "NA-split/common/part-007.lua:484")

NAmanage.ESP_RebuildVisuals = __NA_SPLIT_LAZY("part-007.lua", 17337, 17906, 0, "NA-split/common/part-007.lua:512")

function round(num,numDecimalPlaces)
	const mult=10^(numDecimalPlaces or 0)
	return math.floor(num*mult+0.5) / mult
end

function getPlaceInfo(forceRefresh)
	const cachedInfo = NAStuff and NAStuff._placeInfoCache
	if not forceRefresh and type(cachedInfo) == "table" then
		return cachedInfo
	end

	local success, result = pcall(function()
		return __lt.cm("MarketplaceService", "GetProductInfo", PlaceId)
	end)

	if not success or type(result) ~= "table" then
		return cachedInfo
	end

	if NAStuff then
		NAStuff._placeInfoCache = result
		NAStuff._placeInfoCacheAt = os.clock()
	end

	return result
end

function placeName()
	const info = getPlaceInfo()
	const name = info and NAlib.isProperty(info, "Name")
	return name or "unknown"
end

function placeIconAssetId()
	const info = getPlaceInfo()
	const icon = info and NAlib.isProperty(info, "IconImageAssetId")
	if typeof(icon) == "number" then
		return icon
	end
	if typeof(icon) == "string" then
		const digits = icon:match("(%d+)")
		if digits then
			const numeric = tonumber(digits)
			if numeric then
				return numeric
			end
		end
		const asNumber = tonumber(icon)
		if asNumber then
			return asNumber
		end
	end
	return nil
end

Defer(function()
	if NAmanage and NAmanage.btEnabled and NAmanage.btEnabled() then
		pcall(getPlaceInfo)
	end
end)

function SaveUIStroke(color)
	if typeof(color) ~= "Color3" then
		return
	end

	if NAStuff and NAStuff.AprilFoolsData then
		NAStuff.AprilFoolsData.originalColor = color
	end

	NAmanage.NASettingsSet("uiStroke", {
		R = color.R;
		G = color.G;
		B = color.B;
	})
end

function placeCreator()
	const info = getPlaceInfo()
	const creator = info and NAlib.isProperty(info, "Creator")
	const creatorName = creator and NAlib.isProperty(creator, "Name")
	return creatorName or "unknown"
end

NAmanage.ESP_Key = function(model)
	return tostring(model)
end

NAmanage.ESP_GetSecureHost = function()
	const host = (NAlib.huiGrabber and NAlib.huiGrabber())
		or Services.CoreGui
		or (Services.Players and Services.Players.LocalPlayer and Services.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui"))
		or Services.Workspace.CurrentCamera
	if typeof(host) == "Instance" then
		return host
	end
	return nil
end

NAmanage.ESP_GetSecureAttrKey = function()
	local key = NAStuff.ESP_SecureAttrKey
	if type(key) == "string" and key ~= "" then
		return key
	end
	key = NAmanage.GenerateOpaqueSessionKey()
	NAStuff.ESP_SecureAttrKey = key
	return key
end

NAmanage.ESP_HardenVisual = __NA_SPLIT_LAZY("part-007.lua", 20496, 21104, 0, "NA-split/common/part-007.lua:644")

NAmanage.ESP_EnsureSecureContainer = __NA_SPLIT_LAZY("part-007.lua", 21146, 21663, 0, "NA-split/common/part-007.lua:666")

NAmanage.ESP_StoreVisual = function(inst)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	const container = NAmanage.ESP_EnsureSecureContainer()
	if not container then
		return nil
	end
	NAmanage.ESP_HardenVisual(inst)
	if inst.Parent ~= container then
		pcall(function()
			inst.Parent = container
		end)
	end
	return container
end

NAmanage.ESP_CollectTrackedBillboards = function(model, uid)
	const list = {}
	const seen = {}
	const function scan(root)
		if not (root and root.Parent) then
			return
		end
		for _, d in NAmanage.QueryDescendants(root, "BillboardGui") do
			if not seen[d] and NAmanage.GetAttr(d, "NA_ESP_UID") == uid then
				seen[d] = true
				list[#list + 1] = d
			end
		end
	end
	scan(model)
	scan(NAStuff.ESP_SecureContainer)
	return list
end

NAmanage.Helper_GetSecureHost = function()
	return Services.Workspace
end

NAmanage.Helper_EnsureSecureContainer = __NA_SPLIT_LAZY("part-007.lua", 22599, 23128, 0, "NA-split/common/part-007.lua:729")

NAmanage.Helper_StoreInstance = function(inst)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	const container = NAmanage.Helper_EnsureSecureContainer()
	if not container then
		return nil
	end
	NAmanage.ESP_HardenVisual(inst)
	if inst.Parent ~= container then
		pcall(function()
			inst.Parent = container
		end)
	end
	return container
end

NAmanage.ESP_DestroyLabel = function(model)
	const data = espCONS[model]
	if not data then return end
	const uid = data.uid

	if data.billboard then
		data.billboard:Destroy()
		data.billboard = nil
	end

	if data.textLabel then
		data.textLabel:Destroy()
		data.textLabel = nil
	end
	if data.drawingLabel then
		NAmanage.DrawingRemoveObject(data.drawingLabel)
		data.drawingLabel = nil
	end

	if uid then
		for _, d in NAmanage.ESP_CollectTrackedBillboards(model, uid) do
			d:Destroy()
		end
	end
end

NAmanage.ESP_FirstBasePart = function(model)
	if not model or not model.Parent then return nil end
	for _, d in NAmanage.QueryDescendants(model, "BasePart") do
		return d
	end
	return nil
end

NAmanage.ESP_GetLabelWorldPosition = __NA_SPLIT_LAZY("part-007.lua", 24267, 24802, 0, "NA-split/common/part-007.lua:803")

NAmanage.ESP_RemoveDrawingLabel = function(data)
	if not data then return end
	if data.drawingLabel then
		NAmanage.DrawingRemoveObject(data.drawingLabel)
		data.drawingLabel = nil
	end
end

NAmanage.ESP_EnsureDrawingLabel = __NA_SPLIT_LAZY("part-007.lua", 25040, 25559, 0, "NA-split/common/part-007.lua:830")

NAmanage.ESP_UpdateDrawingLabel = __NA_SPLIT_LAZY("part-007.lua", 25598, 26118, 0, "NA-split/common/part-007.lua:851")

NAmanage.ESP_ShouldShowLabel = function(data, owner)
	if not data then return false end
	if data.isNPC == true then
		return NAStuff.NPC_ESP_Chams ~= true and NAStuff.NPC_ESP_ShowLabels ~= false
	end
	return not chamsEnabled or (owner and NAmanage.ESP_HasPlayerLabelOverride(owner) == true)
end

NAmanage.ESP_EnsureLabel = __NA_SPLIT_LAZY("part-007.lua", 26454, 29188, 0, "NA-split/common/part-007.lua:872")

NAmanage.ESP_RemoveDrawing = __NA_SPLIT_LAZY("part-007.lua", 29222, 30182, 0, "NA-split/common/part-007.lua:980")

NAmanage.ESP_DestroyInstance = function(inst)
	if inst and typeof(inst) == "Instance" then
		pcall(function()
			inst:Destroy()
		end)
	end
end

NAmanage.ESP_HideDrawingElements = __NA_SPLIT_LAZY("part-007.lua", 30375, 30956, 0, "NA-split/common/part-007.lua:1020")

NAmanage.ESP_SetModelVisualsEnabled = __NA_SPLIT_LAZY("part-007.lua", 30999, 31757, 0, "NA-split/common/part-007.lua:1045")

NAmanage.ESP_GetDrawingBoxStyle = function()
	return NAgui.sanitizeESPDrawingBoxStyle(NAStuff.ESP_DrawingBoxStyle)
end

NAmanage.ESP_GetDrawingTracerOrigin = __NA_SPLIT_LAZY("part-007.lua", 31924, 32437, 0, "NA-split/common/part-007.lua:1087")

NAmanage.ESP_EnsureDrawingObjects = __NA_SPLIT_LAZY("part-007.lua", 32478, 36234, 0, "NA-split/common/part-007.lua:1102")

NAmanage.ESP_UpdateDrawingBox = __NA_SPLIT_LAZY("part-007.lua", 36271, 40295, 0, "NA-split/common/part-007.lua:1197")

NAmanage.ESP_UpdateDrawingTracer = __NA_SPLIT_LAZY("part-007.lua", 40335, 42087, 0, "NA-split/common/part-007.lua:1296")

NAmanage.ESP_EnsureDrawing = function(data)
	if not data then return nil end
	return NAmanage.ESP_EnsureDrawingObjects(data)
end

NAmanage.ESP_RecoverFromDrawingFailure = function(model, data)
	data = data or espCONS[model]
	if not data then
		return
	end
	NAmanage.ESP_RemoveDrawing(data)
	NAmanage.ESP_RemoveDrawingLabel(data)
	data.boxEnabled = false
	if model then
		NAmanage.ESP_AddBoxes(model)
		NAmanage.ESP_EnsureLabel(model)
	end
end

NAmanage.ESP_RequestVisualRebuild = function()
	if NAStuff._espVisualRebuildPending == true then
		return
	end
	NAStuff._espVisualRebuildPending = true
	Defer(function()
		NAStuff._espVisualRebuildPending = false
		NAmanage.ESP_RebuildVisuals()
	end)
end

NAmanage.ESP_AddBoxForPart = __NA_SPLIT_LAZY("part-007.lua", 42851, 43469, 0, "NA-split/common/part-007.lua:1370")

NAmanage.ESP_RemoveCharacterBox = function(data)
	if not data then return end
	const box = data.charBox
	if typeof(box) == "Instance" then
		pcall(function()
			box:Destroy()
		end)
	end
	data.charBox = nil
end

NAmanage.ESP_GetCharacterBoxAdornee = function(model)
	if not (model and model.Parent) then return nil end
	const root = getRoot(model)
	if root and root:IsA("BasePart") then
		return root
	end
	const primary = model.PrimaryPart
	if primary and primary:IsA("BasePart") and primary.Parent then
		return primary
	end
	return NAmanage.ESP_FirstBasePart(model)
end

NAmanage.ESP_EnsureCharacterBox = __NA_SPLIT_LAZY("part-007.lua", 44106, 44711, 0, "NA-split/common/part-007.lua:1410")

NAmanage.ESP_UpdateCharacterBox = __NA_SPLIT_LAZY("part-007.lua", 44750, 45687, 0, "NA-split/common/part-007.lua:1433")

NAmanage.ESP_AddBoxes = __NA_SPLIT_LAZY("part-007.lua", 45716, 48186, 0, "NA-split/common/part-007.lua:1458")

NAmanage.ESP_RemoveBoxes = __NA_SPLIT_LAZY("part-007.lua", 48218, 48776, 0, "NA-split/common/part-007.lua:1545")

NAmanage.ESP_ClearModel = function(model)
	if not model then return end
	const key = NAmanage.ESP_Key(model)
	NAlib.disconnect(key.."_descAdded")
	NAlib.disconnect(key.."_descRemoved")
	NAlib.disconnect(key.."_ancestry")
	NAlib.disconnect(key.."_charAdded")
	NAmanage.ESP_PlayerLocatorRemoveArrow(model)
	NAmanage.ESP_UnregisterModel(model)
	NAmanage.ESP_RemoveBoxes(model)
	NAmanage.ESP_DestroyLabel(model)
	espCONS[model] = nil
end

NAStuff.ESP_ReattachCooldown = NAStuff.ESP_ReattachCooldown or {}
NAStuff.ESP_ReattachTokens = NAStuff.ESP_ReattachTokens or {}
NAStuff.ESP_ReattachPending = NAStuff.ESP_ReattachPending or {}
NAStuff.ESP_WatchedCharacterByUserId = NAStuff.ESP_WatchedCharacterByUserId or {}
NAStuff.ESP_PlayerReconcileInterval = tonumber(NAStuff.ESP_PlayerReconcileInterval) or 0.35
NAStuff.ESP_PlayerReconcileClock = tonumber(NAStuff.ESP_PlayerReconcileClock) or 0

NAmanage.ESP_PlayerConnKey = function(prefix, player)
	local id = "unknown"
	if typeof(player) == "Instance" and player:IsA("Player") then
		const uid = tonumber(player.UserId)
		if uid and uid > 0 then
			id = tostring(uid)
		else
			id = tostring(player.Name or id)
		end
	end
	return tostring(prefix).."_"..id
end

NAmanage.ESP_NormalizePlayerTargetMode = function(mode)
	mode = Lower(tostring(mode or "all"))
	if mode == "enemy" or mode == "enemies" or mode == "nonteam" or mode == "nonteams" or mode == "noteam" or mode == "noteams" or mode == "notteam" then
		return "enemies"
	end
	if mode == "ally" or mode == "allies" or mode == "team" or mode == "teammates" or mode == "mates" then
		return "allies"
	end
	if mode == "teamname" or mode == "specificteam" or mode == "teamfilter" then
		return "teamname"
	end
	return "all"
end

NAmanage.ESP_SetPlayerTargetMode = __NA_SPLIT_LAZY("part-007.lua", 50586, 51168, 0, "NA-split/common/part-007.lua:1616")

NAmanage.ESP_PlayerTeamNameMatchesPrefix = NAmanage.ESP_PlayerTeamNameMatchesPrefix or function(player, targetPrefix)
	targetPrefix = Lower(tostring(targetPrefix or ""))
	if targetPrefix == "" then
		return true
	end
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return false
	end
	const team = player.Team
	const teamName = team and Lower(tostring(team.Name or "")) or ""
	return teamName:sub(1, #targetPrefix) == targetPrefix
end

NAmanage.ESP_PlayerPassesTeamFilter = __NA_SPLIT_LAZY("part-007.lua", 51682, 52551, 0, "NA-split/common/part-007.lua:1647")

NAmanage.ESP_IsStaffwatchOwnedPlayer = function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return false
	end
	const state = NAStuff and NAStuff.StaffwatchState
	if type(state) ~= "table" or state.active ~= true or type(state.staffPlayers) ~= "table" then
		return false
	end
	return state.staffPlayers[tostring(player.UserId)] == true
end


NAmanage.ESP_ShouldTrackPlayer = __NA_SPLIT_LAZY("part-007.lua", 52978, 53635, 0, "NA-split/common/part-007.lua:1691")

NAmanage.ESP_RefreshPlayerTeamFilters = NAmanage.ESP_RefreshPlayerTeamFilters or __NA_SPLIT_LAZY("part-007.lua", 53721, 54309, 0, "NA-split/common/part-007.lua:1710")

NAmanage.ESP_BumpReattachToken = function(player)
	if not (typeof(player) == "Instance" and player:IsA("Player")) then
		return nil, nil
	end
	const uid = tonumber(player.UserId)
	if not uid or uid <= 0 then
		return nil, nil
	end
	const key = tostring(uid)
	const token = (tonumber(NAStuff.ESP_ReattachTokens[key]) or 0) + 1
	NAStuff.ESP_ReattachTokens[key] = token
	return key, token
end

NAmanage.ESP_DisconnectPlayerWatch = __NA_SPLIT_LAZY("part-007.lua", 54756, 55781, 0, "NA-split/common/part-007.lua:1747")

NAmanage.ESP_WatchPlayerCharacter = __NA_SPLIT_LAZY("part-007.lua", 55822, 57859, 0, "NA-split/common/part-007.lua:1768")

NAmanage.ESP_SetupPlayerWatch = __NA_SPLIT_LAZY("part-007.lua", 57896, 60172, 0, "NA-split/common/part-007.lua:1835")

NAmanage.ESP_StopPlayerRosterWatch = NAmanage.ESP_StopPlayerRosterWatch or function()
	NAlib.disconnect("esp_roster_player_added")
	NAlib.disconnect("esp_roster_player_removing")
	NAlib.disconnect("esp_local_team_changed")
	NAlib.disconnect("esp_local_teamcolor_changed")
	NAlib.disconnect("esp_local_neutral_changed")
end

NAmanage.ESP_StartPlayerRosterWatch = NAmanage.ESP_StartPlayerRosterWatch or __NA_SPLIT_LAZY("part-007.lua", 60586, 61938, 0, "NA-split/common/part-007.lua:1911")

NAmanage.ESP_GetTrackedModels = function(predicate)
	const list = {}
	for model, data in espCONS do
		if predicate == nil or predicate(model, data) then
			list[#list + 1] = model
		end
	end
	return list
end

NAmanage.ESP_GetPlayerCharacterSet = __NA_SPLIT_LAZY("part-007.lua", 62199, 62874, 0, "NA-split/common/part-007.lua:1963")

NAmanage.ESP_AdorneeBelongsToCharacterSet = function(inst, characters)
	if typeof(inst) ~= "Instance" or type(characters) ~= "table" then
		return false
	end
	local ok, adornee = pcall(function()
		return inst.Adornee
	end)
	if not (ok and typeof(adornee) == "Instance") then
		return false
	end
	for character in characters do
		if adornee == character or (adornee.Parent and adornee:IsDescendantOf(character)) then
			return true
		end
	end
	return false
end

NAmanage.ESP_IsKnownPartVisual = __NA_SPLIT_LAZY("part-007.lua", 63392, 64018, 0, "NA-split/common/part-007.lua:2004")

NAmanage.ESP_ClearPlayerOrphanVisuals = __NA_SPLIT_LAZY("part-007.lua", 64063, 64923, 0, "NA-split/common/part-007.lua:2027")

NAmanage.ESP_ClearAll = __NA_SPLIT_LAZY("part-007.lua", 64952, 65473, 0, "NA-split/common/part-007.lua:2052")

NAmanage.ESP_ClearPlayers = function()
	const characters = NAmanage.ESP_GetPlayerCharacterSet()
	const models = NAmanage.ESP_GetTrackedModels(function(_, data)
		return not (data and data.isNPC)
	end)
	for i = 1, #models do
		NAmanage.ESP_ClearModel(models[i])
	end
	NAmanage.ESP_ClearPlayerOrphanVisuals(characters)
	for _, plr in __lt.cm("Players", "GetPlayers") do
		NAmanage.ESP_DisconnectPlayerWatch(plr)
	end
	if NAmanage.ESP_StopPlayerRosterWatch then
		NAmanage.ESP_StopPlayerRosterWatch()
	end
end

NAmanage.ESP_Disconnect = function(target)
	const model = (target and target:IsA("Player")) and target.Character or target
	if typeof(target) == "Instance" and target:IsA("Player") then
		NAmanage.ESP_SetPlayerLabelOverride(target, false)
		NAmanage.ESP_DisconnectPlayerWatch(target)
	end
	NAmanage.ESP_ClearModel(model)
end

NAmanage.ESP_RequestReattachPlayer = __NA_SPLIT_LAZY("part-007.lua", 66375, 67874, 0, "NA-split/common/part-007.lua:2097")

NAmanage.ESP_ReconcilePlayers = __NA_SPLIT_LAZY("part-007.lua", 67911, 69725, 0, "NA-split/common/part-007.lua:2145")

NAmanage.ESP_UpdateOne = __NA_SPLIT_LAZY("part-007.lua", 69755, 80490, 0, "NA-split/common/part-007.lua:2192")

NAmanage.ESP_RegisterModel=function(m)
	if not m then return end
	const t = NAStuff.ESP_ModelList
	for i = 1, #t do
		if t[i] == m then
			return
		end
	end
	t[#t + 1] = m
end

NAmanage.ESP_UnregisterModel=function(m)
	if not m then return end
	const t = NAStuff.ESP_ModelList
	for i = 1, #t do
		if t[i] == m then
			table.remove(t, i)
			break
		end
	end
	if NAStuff.ESP_ModelIndex > #t then
		NAStuff.ESP_ModelIndex = 1
	end
end

NAmanage.ESP_Add = __NA_SPLIT_LAZY("part-007.lua", 80972, 83515, 0, "NA-split/common/part-007.lua:2504")

NAmanage.ESP_StartGlobal = __NA_SPLIT_LAZY("part-007.lua", 83547, 84854, 0, "NA-split/common/part-007.lua:2594")

NAmanage.ESP_StopGlobal = function()
	NAlib.disconnect("esp_update_global")
end

--[[local Signal1, Signal2 = nil, nil
flyMobile, MobileWeld = nil, nil

function mobilefly(speed, vfly)
	character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
	if flyMobile then flyMobile:Destroy() end
	flyMobile = InstanceNew("Part", Workspace)
	flyMobile.Size, flyMobile.CanCollide = Vector3.new(0.05, 0.05, 0.05), false
	if MobileWeld then MobileWeld:Destroy() end
	MobileWeld = InstanceNew("Weld", flyMobile)
	MobileWeld.Part0, MobileWeld.Part1, MobileWeld.C0 = flyMobile, character:FindFirstChildWhichIsA("Humanoid").RootPart, CFrame.new(0, 0, 0)

	if not flyMobile:FindFirstChildWhichIsA("BodyVelocity") then
		bv = InstanceNew("BodyVelocity", flyMobile)
		bv.MaxForce = Vector3.new(0, 0, 0)
		bv.Velocity = Vector3.new(0, 0, 0)
	end

	if not flyMobile:FindFirstChildWhichIsA("BodyGyro") then
		bg = InstanceNew("BodyGyro", flyMobile)
		bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.P = 1000
		bg.D = 50
	end

	Signal1 = LocalPlayer.CharacterAdded:Connect(function(newChar)
		if not flyMobile:FindFirstChildWhichIsA("BodyVelocity") then
			bv = InstanceNew("BodyVelocity", flyMobile)
			bv.MaxForce = Vector3.new(0, 0, 0)
			bv.Velocity = Vector3.new(0, 0, 0)
		end

		if not flyMobile:FindFirstChildWhichIsA("BodyGyro") then
			bg = InstanceNew("BodyGyro", flyMobile)
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.P = 1000
			bg.D = 50
		end

		if not flyMobile:FindFirstChildWhichIsA("Weld") then
			MobileWeld = InstanceNew("Weld", flyMobile)
			MobileWeld.Part0, MobileWeld.Part1, MobileWeld.C0 = flyMobile, newChar:FindFirstChildWhichIsA("Humanoid").RootPart, CFrame.new(0, 0, 0)
		else
			MobileWeld.Part0, MobileWeld.Part1, MobileWeld.C0 = flyMobile, newChar:FindFirstChildWhichIsA("Humanoid").RootPart, CFrame.new(0, 0, 0)
		end
	end)

	camera = Workspace.CurrentCamera

	Signal2 = RunService.RenderStepped:Connect(function()
		character = getChar()
		humanoid = character and character:FindFirstChildOfClass("Humanoid")
		bv = flyMobile and flyMobile:FindFirstChildWhichIsA("BodyVelocity")
		bg = flyMobile and flyMobile:FindFirstChildWhichIsA("BodyGyro")

		if character and humanoid and flyMobile and MobileWeld and bv and bg then
			bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
			bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
			if not vfly then
				if getHum() and getHum().PlatformStand then getHum().PlatformStand = true end
			end

			bg.CFrame = camera.CFrame
			direction = GetCustomMoveVector()
			newVelocity = Vector3.new(0, 0, 0)

			if direction.X ~= 0 then
				newVelocity = newVelocity + camera.CFrame.RightVector * (direction.X * speed)
			end
			if direction.Z ~= 0 then
				newVelocity = newVelocity - camera.CFrame.LookVector * (direction.Z * speed)
			end

			bv.Velocity = newVelocity
		end
	end)
end

function unmobilefly()
	if flyMobile then
		flyMobile:Destroy()
		if getHum() and getHum().PlatformStand then getHum().PlatformStand = false end
	end
	if Signal1 then Signal1:Disconnect() end
	if Signal2 then Signal2:Disconnect() end
end]]

tool = nil
if getChar() and getBp() then
	tool=getBp():FindFirstChildOfClass("Tool") or getChar():FindFirstChildOfClass("Tool")
end

_na_env._NAXrayState = type(_na_env._NAXrayState) == "table" and _na_env._NAXrayState or {}
NAStuff.xrayState = _na_env._NAXrayState
NAStuff.xrayState.scanToken = tonumber(NAStuff.xrayState.scanToken) or 0
NAStuff.xrayState.enabled = NAStuff.xrayState.enabled == true
NAStuff.xrayConn = NAStuff.xrayState.conn
NAStuff.xrayEnabled = NAStuff.xrayState.enabled

originalIO.isHumPart=function(inst)
	const RawWorkspace = __lt.gs("Workspace")
	if not inst or not inst.Parent then
		return false
	end
	local cur = inst.Parent
	for i = 1, 5 do
		if not cur or cur == RawWorkspace then
			break
		end
		if cur:FindFirstChildOfClass("Humanoid") then
			return true
		end
		cur = cur.Parent
	end
	return false
end

originalIO.applyXrayToPart=function(prt, transVal)
	if not (prt and prt:IsA("BasePart")) then
		return
	end
	if originalIO.isHumPart(prt) then
		return
	end
	local ok, err = NACaller(function()
		prt.LocalTransparencyModifier = transVal
	end)
	if not ok then
		warn("Failed to mod transparency for part " .. tostring(prt) .. ": " .. tostring(err))
	end
end

originalIO.scanWorkspaceXray=__NA_SPLIT_LAZY("part-007.lua", 89297, 89945, 0, "NA-split/common/part-007.lua:2772")

originalIO.togXray=__NA_SPLIT_LAZY("part-007.lua", 89969, 90964, 0, "NA-split/common/part-007.lua:2811")

NAmanage.XrayUnload=function()
	local state=NAStuff.xrayState
	if type(state)~="table" then
		state={}
		NAStuff.xrayState=state
	end
	state.enabled=false
	state.scanToken=(tonumber(state.scanToken) or 0)+1
	if state.conn then
		pcall(function()
			state.conn:Disconnect()
		end)
	end
	state.conn=nil
	NAStuff.xrayConn=nil
	NAStuff.xrayEnabled=false
	originalIO.scanWorkspaceXray(0.0,state.scanToken)
end

-- [[ FLY VARIABLES ]] --

flyVariables = {
	mOn = false;
	mFlyBruh = nil;
	flyEnabled = false;
	toggleKey = "f";
	flySpeed = 1;
	keybindConn = nil;

	vOn = false;
	vRAHH = nil;
	vFlyEnabled = false;
	vToggleKey = "v";
	vFlySpeed = 1;
	vKeybindConn = nil;

	cOn = false;
	cFlyGUI = nil;
	cFlyEnabled = false;
	cToggleKey = "c";
	cFlySpeed = 1;
	cKeybindConn = nil;

	TFlyEnabled = false;
	tflyCORE = nil;
	tflyToggleKey = "t";
	flyUpKey = "e";
	flyDownKey = "q";
	freecamUpKey = "e";
	freecamDownKey = "q";
	tflyButtonUI = nil;
	TFLYBTN = nil;
	tflyKeyConn = nil;
	TflySpeed = 2;

	tpFlyEnabled = false;
	tpFlySpeed = 1;
	tpFlyToggleKey = "y";
	tpFlyKeyConn = nil;
	tpFlyButtonUI = nil;

	toggleKeybindsEnabled = true;
	verticalKeybindsEnabled = true;

	uiPosConns = {};
}

NAmanage.normalizeFlyBindKey = function(value, fallback)
	local key = value
	if type(key) ~= "string" then
		key = tostring(key or "")
	end
	key = key:match("^%s*(.-)%s*$") or ""
	key = Lower(key)
	if key == "" then
		return Lower(tostring(fallback or ""))
	end
	return key
end

NAmanage.SaveFlyKeybinds = __NA_SPLIT_LAZY("part-007.lua", 92535, 93710, 0, "NA-split/common/part-007.lua:2932")

NAmanage.LoadFlyKeybinds = __NA_SPLIT_LAZY("part-007.lua", 93742, 96581, 0, "NA-split/common/part-007.lua:2959")

NAmanage.LoadFlyKeybinds()

-----------------------------

cmdlp = Services.Players.LocalPlayer
plr = cmdlp
goofyFLY = nil

NAmanage.configureFlyHelper=function(part)
	if not part then return end
	part.Size = Vector3.new(0.05, 0.05, 0.05)
	part.Transparency = 1
	part.CanCollide = false
	pcall(function() part.CanTouch = false end)
	pcall(function() part.CanQuery = false end)
	pcall(function() part.Massless = true end)
	NAmanage.Helper_StoreInstance(part)
end

NAmanage._state={mode="none"}
NAmanage._persist={lastMode="none",wasFlying=false,uiPos={}}
FLYING=FLYING or false

NAmanage._modeEnabled=function(m)
	if m=="fly" then return flyVariables.flyEnabled
	elseif m=="vfly" then return flyVariables.vFlyEnabled
	elseif m=="cfly" then return flyVariables.cFlyEnabled
	elseif m=="tfly" then return flyVariables.TFlyEnabled
	elseif m=="tpfly" then return flyVariables.tpFlyEnabled
	end
	return false
end

NAmanage._releaseQE=function()
	if flyVariables.qeDownConn then pcall(function() flyVariables.qeDownConn:Disconnect() end) end
	if flyVariables.qeUpConn then pcall(function() flyVariables.qeUpConn:Disconnect() end) end
	flyVariables.qeDownConn=nil
	flyVariables.qeUpConn=nil
end

NAmanage._handleFlyVerticalKey=__NA_SPLIT_LAZY("part-007.lua", 97844, 98741, 0, "NA-split/common/part-007.lua:3049")

NAmanage._bindQE=function()
	NAmanage._releaseQE()
	if flyVariables.verticalKeybindsEnabled == false then
		if CONTROL then
			CONTROL.Q = 0
			CONTROL.E = 0
		end
		return
	end
	flyVariables.qeDownConn=mouse.KeyDown:Connect(function(k)
		NAmanage._handleFlyVerticalKey(k, true)
	end)
	flyVariables.qeUpConn=mouse.KeyUp:Connect(function(k)
		NAmanage._handleFlyVerticalKey(k, false)
	end)
end

NAmanage._flyKeyCodeMap = NAmanage._flyKeyCodeMap or nil
NAmanage.GetFlyKeyCode = function(value)
	local keyMap = NAmanage._flyKeyCodeMap
	if type(keyMap) ~= "table" then
		keyMap = {}
		for _, item in Enum.KeyCode:GetEnumItems() do
			keyMap[Lower(item.Name)] = item
		end
		NAmanage._flyKeyCodeMap = keyMap
	end
	return keyMap[Lower(tostring(value or ""))]
end

NAmanage.GetTPFlyVerticalDirection = __NA_SPLIT_LAZY("part-007.lua", 99571, 100497, 0, "NA-split/common/part-007.lua:3109")

NAmanage.IsFlyVelocityClampDisabled=function()
	return NAStuff.FlyNoVelocityClamp == true
end

NAmanage.SetFlyVelocityClampState=function(root, hum, axes, planarDirection)
	if NAmanage.IsFlyVelocityClampDisabled() then
		if type(NAmanage.ClearVelocityWalkSpeedClampState) == "function" then
			NAmanage.ClearVelocityWalkSpeedClampState()
		end
		return
	end
	if type(NAmanage.SetVelocityWalkSpeedClampState) == "function" then
		return NAmanage.SetVelocityWalkSpeedClampState(root, hum, axes, planarDirection)
	end
end

NAmanage._clearPhysics = __NA_SPLIT_LAZY("part-007.lua", 101063, 102003, 0, "NA-split/common/part-007.lua:3152")

NAmanage._destroyFlyHelper = __NA_SPLIT_LAZY("part-007.lua", 102037, 102751, 0, "NA-split/common/part-007.lua:3207")

NAmanage._getCFlyTarget = function(char)
	char = char or getChar()
	if not char then
		return nil
	end
	return getRoot(char) or getHead(char)
end

NAStuff.CFlyVisualizerState = type(NAStuff.CFlyVisualizerState) == "table" and NAStuff.CFlyVisualizerState or {}
NAStuff.CFlyVisualizerState.ovPrefix = "CFlyAnchor"
NAStuff.CFlyVisualizerReturnDistance = tonumber(NAStuff.CFlyVisualizerReturnDistance) or 6

NAmanage.CFlyVisualizerState = function()
	local st = NAStuff.CFlyVisualizerState
	if type(st) ~= "table" then
		st = {}
		NAStuff.CFlyVisualizerState = st
	end
	st.ovPrefix = "CFlyAnchor"
	st.ovEnabled = NAStuff.CFlyVisualizerOn ~= false
	return st
end

NAmanage.CFlyReadCFrame = function(root)
	if not (root and root.Parent) then
		return nil
	end
	local ok, cf = pcall(function()
		return root.CFrame
	end)
	if ok and typeof(cf) == "CFrame" then
		return cf
	end
	return nil
end

NAmanage.CFlyClearVisualizer = function()
	const st = NAmanage.CFlyVisualizerState and NAmanage.CFlyVisualizerState() or nil
	if type(st) == "table" and type(NAmanage.ovClr) == "function" then
		pcall(NAmanage.ovClr, st)
	end
	if type(st) == "table" then
		st.cflyAnchor = nil
		st.UndergroundTransform = nil
		st.ovNextUpd = nil
	end
end

NAmanage.CFlyUpdateVisualizer = __NA_SPLIT_LAZY("part-007.lua", 104063, 105207, 0, "NA-split/common/part-007.lua:3269")

NAmanage.CFlyStartVisualizer = __NA_SPLIT_LAZY("part-007.lua", 105243, 105886, 0, "NA-split/common/part-007.lua:3300")

NAmanage.CFlyStopVisualizer = __NA_SPLIT_LAZY("part-007.lua", 105921, 106883, 0, "NA-split/common/part-007.lua:3324")

NAmanage._captureFlyHumanoidState = function(hum)
	hum = hum or getHum()
	if not hum then
		return
	end
	const saved = flyVariables._humanoidState
	if type(saved) == "table" and saved.hum == hum then
		return
	end
	local state
	local platformStand
	pcall(function()
		state = hum:GetState()
	end)
	pcall(function()
		platformStand = hum.PlatformStand
	end)
	flyVariables._humanoidState = {
		hum = hum;
		mode = NAmanage._state.mode;
		state = state;
		platformStand = platformStand;
	}
end

NAmanage._trackFlyAnchor = function(part)
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") then
		return
	end
	local tracked = flyVariables._anchoredParts
	if type(tracked) ~= "table" then
		tracked = setmetatable({}, { __mode = "k" })
		flyVariables._anchoredParts = tracked
	end
	if tracked[part] ~= nil then
		return
	end
	local anchored = false
	pcall(function()
		anchored = part.Anchored == true
	end)
	tracked[part] = {
		anchored = anchored;
		frozen = isFrozennn == true;
	}
end

NAmanage._unanchorFlyCharacter = __NA_SPLIT_LAZY("part-007.lua", 107959, 108608, 0, "NA-split/common/part-007.lua:3398")

NAmanage._hardStopCFly = __NA_SPLIT_LAZY("part-007.lua", 108638, 109533, 0, "NA-split/common/part-007.lua:3421")

NAmanage._isSeated=function(hum)
	hum=hum or getHum()
	if not hum then return false end
	if hum.Sit then return true end
	const seat=hum.SeatPart
	return seat and (seat:IsA("Seat") or seat:IsA("VehicleSeat")) or false
end

NAmanage._restoreFlyHumanoidState=__NA_SPLIT_LAZY("part-007.lua", 109803, 110842, 0, "NA-split/common/part-007.lua:3461")

NAmanage._settleFlyDisabled=__NA_SPLIT_LAZY("part-007.lua", 110875, 112280, 0, "NA-split/common/part-007.lua:3496")

NAmanage.FLY_Cleanup = function(char)
	const c = char or getChar()
	NAmanage._unanchorFlyCharacter(c)
	FLYING=false
	NAmanage._settleFlyDisabled()
end

NAmanage.FLY_OnRespawnGround = function()
	const c = getChar()
	NAmanage.FLY_Cleanup(c)
end

NAmanage.pauseCurrent = __NA_SPLIT_LAZY("part-007.lua", 112566, 113753, 0, "NA-split/common/part-007.lua:3550")

NAmanage._camera=function()
	const cam=Services.Workspace.CurrentCamera
	if cam and cam.Parent then return cam end
	return nil
end

NAmanage._bindCameraWatch=function()
	if flyVariables._camChangedConn then pcall(function() flyVariables._camChangedConn:Disconnect() end) end
	flyVariables._camChangedConn=Services.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function() end)
end

NAmanage.resumeCurrent=__NA_SPLIT_LAZY("part-007.lua", 114187, 115851, 0, "NA-split/common/part-007.lua:3589")

NAmanage._destroyMobileFlyUI=__NA_SPLIT_LAZY("part-007.lua", 115885, 116909, 0, "NA-split/common/part-007.lua:3625")

NAmanage._ensureMobileFlyUI=__NA_SPLIT_LAZY("part-007.lua", 116942, 122795, 0, "NA-split/common/part-007.lua:3641")

NAmanage.deactivateMode=__NA_SPLIT_LAZY("part-007.lua", 122824, 123631, 0, "NA-split/common/part-007.lua:3748")

NAmanage.sFLY=__NA_SPLIT_LAZY("part-007.lua", 123650, 130987, 0, "NA-split/common/part-007.lua:3771")

NAmanage._ensureForces=__NA_SPLIT_LAZY("part-007.lua", 131015, 134901, 0, "NA-split/common/part-007.lua:3940")

NAmanage._ensureLoops=__NA_SPLIT_LAZY("part-007.lua", 134928, 141930, 0, "NA-split/common/part-007.lua:4032")

NAmanage._ensureWeldTarget=__NA_SPLIT_LAZY("part-007.lua", 141962, 143090, 0, "NA-split/common/part-007.lua:4215")

NAmanage.startWatcher=__NA_SPLIT_LAZY("part-007.lua", 143117, 144967, 0, "NA-split/common/part-007.lua:4238")

NAmanage._waitForFlyCharacter = function(char, timeout)
	timeout = tonumber(timeout) or 6
	const started = os.clock()
	while os.clock() - started < timeout do
		const current = char or getChar()
		const root = current and getRoot(current)
		const hum = current and getHum(current)
		if current and current.Parent and root and hum then
			return current, root, hum
		end
		Wait()
	end
	const current = char or getChar()
	return current, current and getRoot(current) or nil, current and getHum(current) or nil
end

NAmanage._parkCFlyForRespawn = __NA_SPLIT_LAZY("part-007.lua", 145532, 146587, 0, "NA-split/common/part-007.lua:4307")

NAmanage._resumeCFlyAfterRespawn = __NA_SPLIT_LAZY("part-007.lua", 146627, 147507, 0, "NA-split/common/part-007.lua:4343")

NAmanage._bindFlyCharacterCleanup = __NA_SPLIT_LAZY("part-007.lua", 147548, 148401, 0, "NA-split/common/part-007.lua:4373")

NAmanage._bindFlyCharacterCleanup()

NAmanage._forceEnableFlags = function(mode)
	flyVariables.flyEnabled=(mode=="fly")
	flyVariables.vFlyEnabled=(mode=="vfly")
	flyVariables.cFlyEnabled=(mode=="cfly")
	flyVariables.TFlyEnabled=(mode=="tfly")
	flyVariables.tpFlyEnabled=(mode=="tpfly")
end

NAmanage._applyMode = __NA_SPLIT_LAZY("part-007.lua", 148729, 149591, 0, "NA-split/common/part-007.lua:4410")

NAmanage.activateMode = __NA_SPLIT_LAZY("part-007.lua", 149620, 150719, 0, "NA-split/common/part-007.lua:4441")

NAmanage.activateFlightModeFromCommand = function(mode)
	local shouldResume = true
	if IsOnMobile then
		shouldResume = NAStuff.MobileFlyAutoEnableOnRun ~= false
	end
	NAmanage.activateMode(mode, {
		resume = shouldResume;
	})
	if IsOnMobile and shouldResume and NAmanage._state.mode == mode and not FLYING then
		NAmanage.resumeCurrent()
	end
end

NAmanage.keyToggle=function(mode)
	NAmanage._keyToggleLast = NAmanage._keyToggleLast or {}
	const now = os.clock()
	const cooldown = tonumber(NAmanage._keyToggleCooldown) or 0.12
	const last = NAmanage._keyToggleLast[mode]
	if last and (now - last) < cooldown then
		return
	end
	NAmanage._keyToggleLast[mode] = now
	if NAmanage._state.mode~=mode then return end
	if not NAmanage._modeEnabled(mode) then return end
	if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
end

NAmanage.toggleFly=function()
	if not flyVariables.flyEnabled then
		NAmanage.activateMode("fly")
	else
		if NAmanage._state.mode~="fly" then
			NAmanage.activateMode("fly")
		else
			if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
		end
	end
end

NAmanage.toggleVFly=function()
	if not flyVariables.vFlyEnabled then
		NAmanage.activateMode("vfly")
	else
		if NAmanage._state.mode~="vfly" then
			NAmanage.activateMode("vfly")
		else
			if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
		end
	end
end

NAmanage.toggleCFly=function()
	if not flyVariables.cFlyEnabled then
		NAmanage.activateMode("cfly")
	else
		if NAmanage._state.mode~="cfly" then
			NAmanage.activateMode("cfly")
		else
			if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
		end
	end
end

NAmanage.toggleTFly=function()
	if not flyVariables.TFlyEnabled then
		NAmanage.activateMode("tfly")
	else
		if NAmanage._state.mode~="tfly" then
			NAmanage.activateMode("tfly")
		else
			if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
		end
	end
end

NAmanage.toggleTPFly=function()
	if not flyVariables.tpFlyEnabled then
		NAmanage.activateMode("tpfly")
	else
		if NAmanage._state.mode~="tpfly" then
			NAmanage.activateMode("tpfly")
		else
			if FLYING then NAmanage.pauseCurrent() else NAmanage.resumeCurrent() end
		end
	end
end

NAmanage._shouldIgnoreFlyKeyInput = function(input, gameProcessed)
	if gameProcessed then
		return true
	end
	if not input or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return true
	end
	if NAmanage.isAnyNAInputActive and NAmanage.isAnyNAInputActive() then
		return true
	end
	return false
end

NAmanage._connectFlyToggleKey = __NA_SPLIT_LAZY("part-007.lua", 153399, 154078, 0, "NA-split/common/part-007.lua:4575")

NAmanage.connectFlyKey=function()
	NAmanage._connectFlyToggleKey("keybindConn", "toggleKey", "fly")
end

NAmanage.connectVFlyKey=function()
	NAmanage._connectFlyToggleKey("vKeybindConn", "vToggleKey", "vfly")
end

NAmanage.connectCFlyKey=function()
	NAmanage._connectFlyToggleKey("cKeybindConn", "cToggleKey", "cfly")
end

NAmanage.connectTFlyKey=function()
	NAmanage._connectFlyToggleKey("tflyKeyConn", "tflyToggleKey", "tfly")
end

NAmanage.connectTPFlyKey=function()
	NAmanage._connectFlyToggleKey("tpFlyKeyConn", "tpFlyToggleKey", "tpfly")
end

NAmanage.readAliasFile = __NA_SPLIT_LAZY("part-007.lua", 154677, 155479, 0, "NA-split/common/part-007.lua:4620")

NAmanage.loadAliases = function()
	const aliasMap = NAmanage.readAliasFile()
	for alias, original in aliasMap do
		if type(alias) == "string" and type(original) == "string" then
			const aliasLower = alias:lower()
			const originalLower = original:lower()
			const command = cmds.Commands[originalLower]
			if command then
				cmds.Aliases[aliasLower] = command
				cmds.NASAVEDALIASES[aliasLower] = originalLower
			end
		end
	end
end

NAmanage.decodeUserButtons=function(raw)
	if type(raw) ~= "string" or raw == "" then
		return nil
	end
	local ok, decoded = pcall(function()
		return Services.HttpService:JSONDecode(raw)
	end)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return nil
end

NAmanage.ubNorm=function(dt)
	const norm = {}
	local chg = false
	if type(dt) ~= "table" then
		return norm, false
	end
	for id, entry in dt do
		if type(id) == "number" then
			norm[id] = entry
		else
			chg = true
		end
	end
	for id, entry in dt do
		if type(id) == "string" then
			const n = tonumber(id)
			if n and norm[n] == nil then
				norm[n] = entry
				chg = true
			end
		end
	end
	return norm, chg
end

NAmanage.UserButtonsSave = __NA_SPLIT_LAZY("part-007.lua", 156690, 157814, 0, "NA-split/common/part-007.lua:4700")

NAmanage.loadButtonIDS = __NA_SPLIT_LAZY("part-007.lua", 157844, 159965, 0, "NA-split/common/part-007.lua:4739")

function NAUserButtonNextId()
	local maxId = 0
	for id in NAUserButtons do
		if type(id) == "number" and id > maxId then
			maxId = id
		end
	end
	return maxId + 1
end

NAUserButtonCloneAsChild = __NA_SPLIT_LAZY("part-007.lua", 160149, 160901, 160182, "NA-split/common/part-007.lua:4830")

function NAUserButtonCollectChildren(store, entry, fallbackLabel)
	if type(entry) ~= "table" then
		return
	end
	if entry.Type == "group" and type(entry.Children) == "table" then
		for _, child in entry.Children do
			const clone = NAUserButtonCloneAsChild(child, fallbackLabel)
			if clone then
				Insert(store, clone)
			end
		end
	else
		const clone = NAUserButtonCloneAsChild(entry, fallbackLabel)
		if clone then
			Insert(store, clone)
		end
	end
end

function NAUserButtonRectOverlap(posA, sizeA, posB, sizeB, padding)
	padding = padding or 0
	if not (posA and sizeA and posB and sizeB) then return false end
	return not (
		posA.X + sizeA.X < posB.X - padding
			or posB.X + sizeB.X < posA.X - padding
			or posA.Y + sizeA.Y < posB.Y - padding
			or posB.Y + sizeB.Y < posA.Y - padding
	)
end

NAmanage.UserButtons_CombineButtons = __NA_SPLIT_LAZY("part-007.lua", 161777, 163160, 0, "NA-split/common/part-007.lua:4885")

NAmanage.UserButtons_CheckCombine = __NA_SPLIT_LAZY("part-007.lua", 163201, 165218, 0, "NA-split/common/part-007.lua:4924")

NAmanage.UserButtons_Ungroup = __NA_SPLIT_LAZY("part-007.lua", 165254, 166428, 0, "NA-split/common/part-007.lua:4997")

NAmanage.AutoExecSave = __NA_SPLIT_LAZY("part-007.lua", 166457, 167562, 0, "NA-split/common/part-007.lua:5041")

NAmanage.loadAutoExec = __NA_SPLIT_LAZY("part-007.lua", 167591, 170673, 0, "NA-split/common/part-007.lua:5082")

NAmanage.PluginNormalizePath = NAmanage.PluginNormalizePath or function(path)
	return Lower(tostring(path or ""):gsub("\\", "/"):gsub("/+", "/"))
end

NAmanage.PluginBaseName = NAmanage.PluginBaseName or function(path)
	return (tostring(path or ""):match("[^\\/]+$") or tostring(path or ""))
end

NAmanage.PluginIsIgnoredFile = NAmanage.PluginIsIgnoredFile or function(path)
	const base = NAmanage.PluginBaseName(path)
	return type(base) == "string" and base:lower() == "iy_fe.iy"
end

NAmanage.PluginDisabledMap = NAmanage.PluginDisabledMap or function()
	local stored = NAmanage.NASettingsGet and NAmanage.NASettingsGet("pluginDisabled") or {}
	if type(stored) ~= "table" then
		stored = {}
	end
	return stored
end

NAmanage.PluginSaveDisabledMap = NAmanage.PluginSaveDisabledMap or function(map)
	map = type(map) == "table" and map or {}
	if NAmanage.NASettingsSet then
		return NAmanage.NASettingsSet("pluginDisabled", map)
	end
	return map
end

NAmanage.PluginIsDisabled = NAmanage.PluginIsDisabled or function(path)
	const map = NAmanage.PluginDisabledMap()
	const key = NAmanage.PluginNormalizePath(path)
	const base = NAmanage.PluginBaseName(path)
	return map[key] == true or (base ~= "" and map[Lower(base)] == true)
end

NAmanage.PluginSetEnabled = NAmanage.PluginSetEnabled or function(path, enabled)
	const map = {}
	for k, v in NAmanage.PluginDisabledMap() do
		if v == true then
			map[k] = true
		end
	end
	const key = NAmanage.PluginNormalizePath(path)
	if key == "" then
		return false
	end
	if enabled then
		map[key] = nil
		const base = Lower(NAmanage.PluginBaseName(path))
		if base ~= "" then
			map[base] = nil
		end
	else
		map[key] = true
	end
	NAmanage.PluginSaveDisabledMap(map)
	return true
end

NAmanage.PluginListFiles = NAmanage.PluginListFiles or __NA_SPLIT_LAZY("part-007.lua", 172517, 173830, 0, "NA-split/common/part-007.lua:5274")

NAmanage.PluginJoinPath = NAmanage.PluginJoinPath or function(dir, name)
	dir = tostring(dir or "")
	name = tostring(name or "")
	return (#dir > 0) and (dir.."/"..name) or name
end

NAmanage.PluginUniquePath = NAmanage.PluginUniquePath or function(dir, fileName)
	const name = tostring(fileName or "")
	local base, ext = name:match("^(.*)(%.[^%.]+)$")
	base, ext = base or name, ext or ""
	local path = NAmanage.PluginJoinPath(dir, name)
	if not (isfile and isfile(path)) then
		return path
	end
	local i = 1
	repeat
		path = NAmanage.PluginJoinPath(dir, Format("%s (%d)%s", base, i, ext))
		i += 1
	until not (isfile and isfile(path))
	return path
end

NAmanage.PluginWorkspaceRoot = NAmanage.PluginWorkspaceRoot or function()
	if not listfiles then return "" end
	for _, candidate in {"", ".", "/"} do
		local ok, items = pcall(listfiles, candidate)
		if ok and type(items) == "table" then
			return candidate
		end
	end
	return ""
end

NAmanage.PluginIsInstalledPath = NAmanage.PluginIsInstalledPath or function(path)
	const p = NAmanage.PluginNormalizePath(path)
	for _, dir in {NAfiles and NAfiles.NAPLUGINFILEPATH, NAfiles and NAfiles.NAIYPLUGINFILEPATH} do
		if type(dir) == "string" and dir ~= "" then
			const norm = NAmanage.PluginNormalizePath(dir):gsub("/+$", "")
			const tail = norm:match("([^/]+/[^/]+)$") or norm
			if p == norm or p:sub(1, #norm + 1) == (norm.."/") or p:find("/"..tail.."/", 1, true) then
				return true
			end
		end
	end
	return false
end

NAmanage.PluginListAvailable = NAmanage.PluginListAvailable or __NA_SPLIT_LAZY("part-007.lua", 175421, 176589, 0, "NA-split/common/part-007.lua:5361")

NAmanage.PluginAvailableCacheGet = NAmanage.PluginAvailableCacheGet or function(maxAge)
	const cache = NAStuff and NAStuff.PluginAvailableCache
	if type(cache) ~= "table" or type(cache.entries) ~= "table" then
		return nil
	end
	maxAge = tonumber(maxAge) or 30
	if maxAge > 0 and (tick() - (tonumber(cache.time) or 0)) > maxAge then
		return nil
	end
	return cache.entries
end

NAmanage.PluginScanAvailableAsync = NAmanage.PluginScanAvailableAsync or __NA_SPLIT_LAZY("part-007.lua", 177057, 179455, 0, "NA-split/common/part-007.lua:5416")

NAmanage.PluginInstallFromWorkspace = NAmanage.PluginInstallFromWorkspace or __NA_SPLIT_LAZY("part-007.lua", 179537, 180759, 0, "NA-split/common/part-007.lua:5501")

NAmanage.PluginNormalizeUrl = NAmanage.PluginNormalizeUrl or __NA_SPLIT_LAZY("part-007.lua", 180825, 181725, 0, "NA-split/common/part-007.lua:5539")

NAmanage.PluginFileNameFromUrl = NAmanage.PluginFileNameFromUrl or function(url)
	if type(url) ~= "string" then return nil end
	const base = (url:match("^([^%?#]+)") or url):gsub("/+$", "")
	local name = base:match("/([^/]+)$") or ""
	name = name:gsub("%%20", " ")
	name = name:match("^%s*(.-)%s*$") or ""
	name = name:gsub("[^%w%._%-]", "_"):gsub("_+", "_"):gsub("^_+", ""):gsub("_+$", "")
	if name == "" then return nil end
	return name
end

NAmanage.PluginInstallFromUrl = NAmanage.PluginInstallFromUrl or __NA_SPLIT_LAZY("part-007.lua", 182250, 183590, 0, "NA-split/common/part-007.lua:5582")

NAmanage.PluginMoveToWorkspace = NAmanage.PluginMoveToWorkspace or __NA_SPLIT_LAZY("part-007.lua", 183662, 184425, 0, "NA-split/common/part-007.lua:5621")

NAmanage.PluginUserButtonRequestRender = NAmanage.PluginUserButtonRequestRender or function()
	if NAStuff and NAStuff.PluginUserButtonRenderPaused then
		NAStuff.PluginUserButtonsDirty = true
		return true
	end
	if NAmanage and type(NAmanage.RenderUserButtons) == "function" then
		return pcall(NAmanage.RenderUserButtons)
	end
	return false
end

NAmanage.PluginUserButtonClear = NAmanage.PluginUserButtonClear or function(pluginKey)
	if type(pluginKey) ~= "string" or pluginKey == "" then
		return false
	end
	NAPluginUserButtons = NAPluginUserButtons or {}
	const hadButtons = NAPluginUserButtons[pluginKey] ~= nil
	NAPluginUserButtons[pluginKey] = nil
	NAmanage._pluginUserButtonSpecs = NAPluginUserButtons
	if hadButtons then
		NAStuff.PluginUserButtonsDirty = true
	end
	return hadButtons
end

NAmanage.PluginUserButtonNormalize = NAmanage.PluginUserButtonNormalize or __NA_SPLIT_LAZY("part-007.lua", 185329, 187774, 0, "NA-split/common/part-007.lua:5673")

NAmanage.PluginUserButtonAdd = NAmanage.PluginUserButtonAdd or __NA_SPLIT_LAZY("part-007.lua", 187842, 189382, 0, "NA-split/common/part-007.lua:5737")

NAmanage.PluginUserButtonRemove = NAmanage.PluginUserButtonRemove or __NA_SPLIT_LAZY("part-007.lua", 189456, 190605, 0, "NA-split/common/part-007.lua:5783")

NAmanage.PluginUIClear = NAmanage.PluginUIClear or function(pluginKey)
	if type(pluginKey) ~= "string" or pluginKey == "" then
		return
	end
	NAmanage._pluginControlSpecs = NAmanage._pluginControlSpecs or {}
	NAmanage._pluginControlSpecs[pluginKey] = nil
	if NAmanage.PluginUserButtonClear then
		pcall(NAmanage.PluginUserButtonClear, pluginKey)
	end
end

NAmanage.PluginUIFor = NAmanage.PluginUIFor or __NA_SPLIT_LAZY("part-007.lua", 191024, 193575, 0, "NA-split/common/part-007.lua:5829")
