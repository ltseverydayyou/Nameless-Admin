NAmanage.ESP_PlayerLocatorEnableDrawing = __NA_SPLIT_LAZY("part-018.lua", 43, 8070, 0, "NA-split/common/part-018.lua:1")

NAmanage.ESP_PlayerLocatorEnable = function(force)
	const targetBackend = NAmanage.ESP_PlayerLocatorShouldUseDrawing() and "drawing" or "gui"
	const currentBackend = tostring(NAStuff.ESP_PlayerLocatorBackend or "")
	if NAlib.isConnected("esp_player_locator_loop") and (force or currentBackend ~= targetBackend) then
		NAmanage.ESP_PlayerLocatorDisable()
	end
	if targetBackend == "drawing" then
		NAmanage.ESP_PlayerLocatorEnableDrawing(force)
	else
		NAmanage.ESP_PlayerLocatorEnableGui(force)
	end
end

NAmanage.ESP_PlayerLocatorDisable = function()
	NAStuff.ESP_PlayerLocatorEnabled = false
	NAlib.disconnect("esp_player_locator_loop")
	if NAStuff.ESP_PlayerLocatorArrows then
		for _, holder in NAStuff.ESP_PlayerLocatorArrows do
			NAmanage.ESP_LocatorDisposeHolder(holder)
		end
	end
	NAStuff.ESP_PlayerLocatorArrows = {}
	NAStuff.ESP_PlayerLocatorBackend = nil
	if NAStuff.ESP_PlayerLocatorGui and NAStuff.ESP_PlayerLocatorGui.Parent then
		NAStuff.ESP_PlayerLocatorGui:Destroy()
		NAStuff.ESP_PlayerLocatorGui = nil
	end
end

NAmanage.ItemESPColor = NAmanage.ItemESPColor or function()
	return NAmanage.GetPartESPColor("ESP_PartColor_Item", Color3.fromRGB(90, 255, 135))
end

NAmanage.ItemESPEnsureState = NAmanage.ItemESPEnsureState or function()
	NAStuff.itemESPList = type(NAStuff.itemESPList) == "table" and NAStuff.itemESPList or {}
	NAStuff.itemESPSet = type(NAStuff.itemESPSet) == "table" and NAStuff.itemESPSet or {}
	NAStuff.itemESPToolMap = type(NAStuff.itemESPToolMap) == "table" and NAStuff.itemESPToolMap or {}
	NAStuff.itemESPPartMap = type(NAStuff.itemESPPartMap) == "table" and NAStuff.itemESPPartMap or {}
	return NAStuff.itemESPList, NAStuff.itemESPSet, NAStuff.itemESPToolMap, NAStuff.itemESPPartMap
end

NAmanage.ItemESPRemoveTool = NAmanage.ItemESPRemoveTool or __NA_SPLIT_LAZY("part-018.lua", 9907, 10552, 0, "NA-split/common/part-018.lua:267")

NAmanage.ItemESPTrackTool = NAmanage.ItemESPTrackTool or __NA_SPLIT_LAZY("part-018.lua", 10614, 11826, 0, "NA-split/common/part-018.lua:289")

NAmanage.ItemESPRefresh = NAmanage.ItemESPRefresh or __NA_SPLIT_LAZY("part-018.lua", 11884, 13105, 0, "NA-split/common/part-018.lua:321")

NAmanage.ItemESPEnable = NAmanage.ItemESPEnable or __NA_SPLIT_LAZY("part-018.lua", 13161, 15173, 0, "NA-split/common/part-018.lua:363")

NAmanage.ItemESPDisable = NAmanage.ItemESPDisable or __NA_SPLIT_LAZY("part-018.lua", 15231, 15958, 0, "NA-split/common/part-018.lua:427")

cmd.add({"touchesp","tesp"},{"touchesp"},function()
	NAmanage.EnableEsp("TouchTransmitter", function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Touch", Color3.fromRGB(255,0,0))
	end, NAStuff.touchESPList)
end)

cmd.add({"untouchesp","untesp"},{"untouchesp"},function()
	NAmanage.DisableEsp("TouchTransmitter", NAStuff.touchESPList)
end)

cmd.add({"proximityesp","prxesp","proxiesp"},{"proximityesp"},function()
	NAmanage.EnableEsp("ProximityPrompt", function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Proximity", Color3.fromRGB(0,0,255))
	end, NAStuff.proximityESPList)
end)

cmd.add({"unproximityesp","unprxesp","unproxiesp"},{"unproximityesp"},function()
	NAmanage.DisableEsp("ProximityPrompt", NAStuff.proximityESPList)
end)

cmd.add({"clickesp","cesp"},{"clickesp"},function()
	NAmanage.EnableEsp("ClickDetector", function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Click", Color3.fromRGB(255,165,0))
	end, NAStuff.clickESPList)
end)

cmd.add({"unclickesp","uncesp"},{"unclickesp"},function()
	NAmanage.DisableEsp("ClickDetector", NAStuff.clickESPList)
end)

cmd.add({"itemesp", "toolesp", "iesp"}, {"itemesp", "Highlight dropped in-game tools/items"}, function()
	NAmanage.ItemESPEnable()
end)

cmd.add({"unitemesp", "untoolesp", "uniesp"}, {"unitemesp", "Disable dropped item ESP"}, function()
	NAmanage.ItemESPDisable()
end)

cmd.add({"sitesp","ssp"},{"sitesp"},function()
	NAmanage.EnableEsp("Seat", function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Seat", Color3.fromRGB(0,255,0))
	end, NAStuff.siteESPList)
end)

cmd.add({"unsitesp","unssp"},{"unsitesp"},function()
	NAmanage.DisableEsp("Seat", NAStuff.siteESPList)
end)

cmd.add({"vehiclesitesp","vsitesp","vsp"},{"vehiclesitesp"},function()
	NAmanage.EnableEsp("VehicleSeat", function()
		return NAmanage.GetPartESPColor("ESP_PartColor_VehicleSeat", Color3.fromRGB(255,0,255))
	end, NAStuff.vehicleSiteESPList)
end)

cmd.add({"unvehiclesitesp","unvsitesp","unvsp"},{"unvehiclesitesp"},function()
	NAmanage.DisableEsp("VehicleSeat", NAStuff.vehicleSiteESPList)
end)

cmd.add({"pesp","esppart","partesp"},{"pesp {partname}"},function(...)
	const name = Concat({...}," ")
	if name=="" then
		NAmanage.DisableNameEsp("exact")
	else
		NAmanage.EnableNameEsp("exact", nil, name)
	end
end,true)

cmd.add({"unpesp","unesppart","unpartesp"},{"unpesp [name|All]","Remove exact-name part ESP by name or All"},__NA_SPLIT_LAZY("part-018.lua", 18425, 20282, 0, "NA-split/common/part-018.lua:514"),true)

cmd.add({"pespfind","partespfind","esppartfind"},{"pespfind {partname}"},function(...)
	const name = Concat({...}," ")
	if name=="" then
		NAmanage.DisableNameEsp("partial")
	else
		NAmanage.EnableNameEsp("partial", nil, name)
	end
end,true)

cmd.add({"unpespfind","unpartespfind","unesppartfind"},{"unpespfind [name|All]","Remove partial-name part ESP by name or All"},__NA_SPLIT_LAZY("part-018.lua", 20672, 22541, 0, "NA-split/common/part-018.lua:597"),true)

cmd.add({"unanchored","unanchoredesp","uaesp"},{"unanchored"},function()
	NAmanage.EnableUnanchoredEsp(function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Unanchored", Color3.fromRGB(255,220,0))
	end)
end)

cmd.add({"ununanchored","ununanchoredesp","unuaesp"},{"ununanchored"},function()
	NAmanage.DisableUnanchoredEsp()
end)

cmd.add({"collisionesp","colesp"},{"collisionesp"},function()
	NAmanage.EnableCollisionEsp(true, function()
		return NAmanage.GetPartESPColor("ESP_PartColor_CollisionTrue", Color3.fromRGB(0,200,255))
	end)
end)

cmd.add({"uncollisionesp","uncolesp"},{"uncollisionesp"},function()
	NAmanage.DisableCollisionEsp(true)
end)

cmd.add({"nocollisionesp","ncolesp"},{"nocollisionesp"},function()
	NAmanage.EnableCollisionEsp(false, function()
		return NAmanage.GetPartESPColor("ESP_PartColor_CollisionFalse", Color3.fromRGB(255,120,120))
	end)
end)

cmd.add({"unnocollisionesp","unncolesp"},{"unnocollisionesp"},function()
	NAmanage.DisableCollisionEsp(false)
end)

NAmanage.PropertyESP_EnsureState = __NA_SPLIT_LAZY("part-018.lua", 23611, 24287, 0, "NA-split/common/part-018.lua:701")

NAmanage.PropertyESP_NormalizeText = function(value)
	local textValue = tostring(value or "")
	textValue = GSub(textValue, "^%s+", "")
	textValue = GSub(textValue, "%s+$", "")
	return Lower(textValue)
end

NAmanage.PropertyESP_ClassMatches = function(obj, className)
	if typeof(obj) ~= "Instance" then
		return false
	end
	className = tostring(className or "")
	if className == "" then
		return true
	end
	local ok, result = pcall(function()
		return obj:IsA(className)
	end)
	return ok and result == true
end

NAmanage.PropertyESP_ValueMatches = __NA_SPLIT_LAZY("part-018.lua", 24860, 26047, 0, "NA-split/common/part-018.lua:731")

NAmanage.PropertyESP_ResolveTarget = function(obj)
	if typeof(obj) ~= "Instance" then
		return nil
	end
	if obj:IsA("BasePart") or obj:IsA("Model") then
		return obj
	end
	return obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstAncestorWhichIsA("Model")
end

NAmanage.PropertyESP_CurrentColor = function(record)
	const colorValue = record and record.color
	const resolved = (type(colorValue) == "function") and colorValue() or colorValue
	if typeof(resolved) == "Color3" then
		return resolved
	end
	return NAmanage.GetPartESPColor("ESP_PartColor_Property", Color3.fromRGB(190, 120, 255))
end

NAmanage.PropertyESP_RemoveTarget = __NA_SPLIT_LAZY("part-018.lua", 26710, 27397, 0, "NA-split/common/part-018.lua:782")

NAmanage.PropertyESP_AddTarget = __NA_SPLIT_LAZY("part-018.lua", 27435, 28367, 0, "NA-split/common/part-018.lua:808")

NAmanage.PropertyESP_UpdateObject = __NA_SPLIT_LAZY("part-018.lua", 28408, 29332, 0, "NA-split/common/part-018.lua:837")

NAmanage.PropertyESP_UpdateAllRecords = function(obj)
	const queries = NAStuff and NAStuff.propertyESPQueries
	if type(queries) ~= "table" then
		return
	end
	for _, record in queries do
		NAmanage.PropertyESP_UpdateObject(obj, record)
	end
end

NAmanage.PropertyESP_RemoveObjectFromAll = function(obj)
	const queries = NAStuff and NAStuff.propertyESPQueries
	if type(queries) ~= "table" then
		return
	end
	for _, record in queries do
		NAmanage.PropertyESP_RemoveTarget(record, obj)
	end
end

NAmanage.PropertyESP_HasQueries = function()
	const queries = NAStuff and NAStuff.propertyESPQueries
	return type(queries) == "table" and next(queries) ~= nil
end

NAmanage.PropertyESP_StartWatchers = __NA_SPLIT_LAZY("part-018.lua", 30058, 30612, 0, "NA-split/common/part-018.lua:893")

NAmanage.PropertyESP_StopWatchersIfIdle = function()
	if NAmanage.PropertyESP_HasQueries() then
		return
	end
	if NAStuff.espTriggers["__propertyesp"] then
		NAStuff.espTriggers["__propertyesp"]:Disconnect()
		NAStuff.espTriggers["__propertyesp"] = nil
	end
	NAmanage.PartESP_StopSweep("__propertyesp_sweep")
	NAmanage.ESP_CancelScanToken("__propertyesp_scan")
end

NAmanage.PropertyESP_MakeKey = function(propertyName, valueText, className)
	return NAmanage.PropertyESP_NormalizeText(propertyName).."="..NAmanage.PropertyESP_NormalizeText(valueText).."@"..NAmanage.PropertyESP_NormalizeText(className)
end

NAmanage.PropertyESP_Enable = __NA_SPLIT_LAZY("part-018.lua", 31271, 33531, 0, "NA-split/common/part-018.lua:926")

NAmanage.PropertyESP_Disable = __NA_SPLIT_LAZY("part-018.lua", 33567, 34966, 0, "NA-split/common/part-018.lua:991")

NAmanage.PropertyESP_ParseArgs = __NA_SPLIT_LAZY("part-018.lua", 35004, 36298, 0, "NA-split/common/part-018.lua:1034")

NAmanage.PropertyESP_CompactPartShapeText = function(value)
	return GSub(GSub(NAmanage.PropertyESP_NormalizeText(value), "[%s_%-]+", ""), "part$", "")
end

NAmanage.PropertyESP_GetPartShapeItems = function()
	const items = {}
	local ok, enumItems = pcall(function()
		return Enum.PartType:GetEnumItems()
	end)
	if ok and type(enumItems) == "table" then
		for _, enumItem in enumItems do
			if typeof(enumItem) == "EnumItem" then
				Insert(items, enumItem)
			end
		end
	end
	return items
end

NAmanage.PropertyESP_PartShapeAlias = function(compact)
	const map = {
		sphere = "Ball";
		spherical = "Ball";
		cube = "Block";
		brick = "Block";
		box = "Block";
		block = "Block";
		ball = "Ball";
		cylinder = "Cylinder";
		wedge = "Wedge";
		corner = "CornerWedge";
		cornerwedge = "CornerWedge";
	}
	return map[compact]
end

NAmanage.PropertyESP_TextDistance = __NA_SPLIT_LAZY("part-018.lua", 37201, 37790, 0, "NA-split/common/part-018.lua:1109")

NAmanage.PropertyESP_ResolvePartShape = __NA_SPLIT_LAZY("part-018.lua", 37835, 39277, 0, "NA-split/common/part-018.lua:1135")

NAmanage.PropertyESP_NormalizePartShape = NAmanage.PropertyESP_ResolvePartShape

NAmanage.PropertyESP_EnableShape = function(shapeName)
	shapeName = NAmanage.PropertyESP_ResolvePartShape(shapeName)
	if not shapeName then
		return false
	end
	NAStuff.ESP_LastShapeESP = shapeName
	return NAmanage.PropertyESP_Enable("Shape", shapeName, "Part", "Shape = "..shapeName, function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Property", Color3.fromRGB(190, 120, 255))
	end)
end

NAmanage.PropertyESP_OpenPartShapePicker = function()
	const buttons = {}
	for _, partType in NAmanage.PropertyESP_GetPartShapeItems() do
		const shapeName = tostring(partType.Name or "")
		if shapeName ~= "" then
			Insert(buttons, {
				Text = shapeName,
				Callback = function()
					NAmanage.PropertyESP_EnableShape(shapeName)
				end
			})
		end
	end
	if #buttons <= 0 then
		DoNotif("PartType enum list is unavailable.", 3)
		return
	end
	Window({
		Title = "Shape ESP Options",
		Buttons = buttons
	})
end

cmd.add({"propertyesp", "propesp", "espproperty", "propertyfinder", "findproperty"}, {"propertyesp <Property> <Value> [class:ClassName]", "ESP instances with a matching readable property value"}, __NA_SPLIT_LAZY("part-018.lua", 40508, 41180, 0, "NA-split/common/part-018.lua:1219"), true)

cmd.add({"unpropertyesp", "unpropesp", "unespproperty", "unpropertyfinder", "unfindproperty"}, {"unpropertyesp [Property] [Value|All]", "Disable property ESP entries"}, __NA_SPLIT_LAZY("part-018.lua", 41361, 41952, 0, "NA-split/common/part-018.lua:1234"), true)

cmd.add({"shapeesp", "shapesp", "partshapeesp", "shapefinder", "shapefinderesp"}, {"shapeesp [Block|Ball|Cylinder|Wedge|CornerWedge]", "ESP Part instances with the selected Shape"}, function(...)
	const rawShape = GSub(GSub(Concat({...}, " "), "^%s+", ""), "%s+$", "")
	if rawShape == "" then
		NAmanage.PropertyESP_OpenPartShapePicker()
		return
	end
	const shapeName = NAmanage.PropertyESP_ResolvePartShape(rawShape)
	if not shapeName then
		DoNotif("No matching part shape for: "..rawShape, 3)
		return
	end
	NAmanage.PropertyESP_EnableShape(shapeName)
end, true)

cmd.add({"unshapeesp", "unshapesp", "unpartshapeesp", "unshapefinder", "unshapefinderesp"}, {"unshapeesp [shape|All]", "Disable Shape ESP entries"}, __NA_SPLIT_LAZY("part-018.lua", 42695, 43330, 0, "NA-split/common/part-018.lua:1264"), true)

cmd.add({"esplocator","locator","trackesp"},{"esplocator",""},function()
	NAmanage.ESP_SetLocatorEnabled(true)
end)

cmd.add({"unesplocator","unlocator","untrackesp"},{"unesplocator",""},function()
	NAmanage.ESP_SetLocatorEnabled(false)
end)

originalIO.folderESPMode=function()
	return (Lower(tostring(NAStuff.ESP_FolderMode or "parts")) == "models") and "models" or "parts"
end

originalIO.modelESPMode=function()
	return (Lower(tostring(NAStuff.ESP_ModelMode or "parts")) == "models") and "models" or "parts"
end

originalIO.espSortNameMatches=function(matches, needle)
	table.sort(matches, function(a, b)
		const la, lb = Lower(a.Name), Lower(b.Name)
		const pa = Find(la, needle, 1, true) or math.huge
		const pb = Find(lb, needle, 1, true) or math.huge
		if pa == pb then
			if #la == #lb then
				return la < lb
			end
			return #la < #lb
		end
		return pa < pb
	end)
end

originalIO.espDisplayName=function(instance)
	if typeof(instance) ~= "Instance" then
		return tostring(instance)
	end
	local ok, fullName = pcall(function()
		return instance:GetFullName()
	end)
	if ok and type(fullName) == "string" and fullName ~= "" then
		return fullName
	end
	return instance.Name
end

originalIO.espCollectNameMatches=__NA_SPLIT_LAZY("part-018.lua", 44606, 45241, 0, "NA-split/common/part-018.lua:1328")

NAmanage.FolderESP_Enable = __NA_SPLIT_LAZY("part-018.lua", 45274, 50037, 0, "NA-split/common/part-018.lua:1352")

NAmanage.FolderESP_Disable = __NA_SPLIT_LAZY("part-018.lua", 50071, 51328, 0, "NA-split/common/part-018.lua:1516")

NAmanage.FolderESP_RefreshActive = function()
	const members = NAStuff.folderESPMembers
	if type(members) ~= "table" then
		return
	end
	const tracked = {}
	for folder, _ in members do
		if typeof(folder) == "Instance" and folder:IsA("Folder") then
			tracked[#tracked + 1] = folder
		else
			members[folder] = nil
		end
	end
	for _, folder in tracked do
		NAmanage.FolderESP_Disable(folder)
		NAmanage.FolderESP_Enable(folder)
	end
end

NAmanage.ModelESP_EnsureRules = function()
	if type(NAStuff.modelESPRules) ~= "table" then
		NAStuff.modelESPRules = {}
	end
	if type(NAStuff.modelESPRuleWatchers) ~= "table" then
		NAStuff.modelESPRuleWatchers = NAmanage.ensureWeakTable(nil, "k")
	end
	return NAStuff.modelESPRules
end

NAmanage.ModelESP_RuleMatches = function(rule, model)
	if type(rule) ~= "table" or typeof(model) ~= "Instance" or not model:IsA("Model") then
		return false
	end
	const term = Lower(tostring(rule.term or ""))
	if term == "" then
		return false
	end
	const name = Lower(model.Name)
	if rule.mode == "partial" then
		return Find(name, term, 1, true) ~= nil
	end
	return name == term
end

NAmanage.ModelESP_ModelMatchesAnyRule = function(model)
	const rules = NAmanage.ModelESP_EnsureRules()
	for _, rule in rules do
		if NAmanage.ModelESP_RuleMatches(rule, model) then
			return true
		end
	end
	return false
end

NAmanage.ModelESP_ApplyRulesToModel = function(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent then
		return
	end
	if NAmanage.ModelESP_ModelMatchesAnyRule(model) then
		if model:FindFirstChildWhichIsA("BasePart", true) then
			NAmanage.ModelESP_Enable(model)
		end
	elseif type(NAStuff.modelESPMap) == "table" and NAStuff.modelESPMap[model] ~= nil then
		NAmanage.ModelESP_Disable(model)
	end
end

NAmanage.ModelESP_AttachRuleWatcher = __NA_SPLIT_LAZY("part-018.lua", 53212, 54124, 0, "NA-split/common/part-018.lua:1641")

NAmanage.ModelESP_StopRuleWatchIfIdle = __NA_SPLIT_LAZY("part-018.lua", 54169, 54822, 0, "NA-split/common/part-018.lua:1673")

NAmanage.ModelESP_StartRuleWatch = __NA_SPLIT_LAZY("part-018.lua", 54862, 56072, 0, "NA-split/common/part-018.lua:1698")

NAmanage.ModelESP_AddRule = __NA_SPLIT_LAZY("part-018.lua", 56105, 57195, 0, "NA-split/common/part-018.lua:1741")

NAmanage.ModelESP_RemoveRule = __NA_SPLIT_LAZY("part-018.lua", 57231, 58069, 0, "NA-split/common/part-018.lua:1780")

NAmanage.ModelESP_ClearRules = function()
	const rules = NAmanage.ModelESP_EnsureRules()
	table.clear(rules)
	const tracked = {}
	for _, model in (NAStuff.modelESPModels or {}) do
		tracked[#tracked + 1] = model
	end
	local removed = 0
	for _, model in tracked do
		if NAmanage.ModelESP_Disable(model) then
			removed += 1
		end
	end
	NAmanage.ModelESP_StopRuleWatchIfIdle(true)
	return removed
end

NAmanage.ModelESP_Enable = __NA_SPLIT_LAZY("part-018.lua", 58518, 62919, 0, "NA-split/common/part-018.lua:1828")

NAmanage.ModelESP_Disable = __NA_SPLIT_LAZY("part-018.lua", 62952, 64392, 0, "NA-split/common/part-018.lua:1977")

NAmanage.ModelESP_RefreshActive = function()
	const models = NAStuff.modelESPModels
	const map = NAStuff.modelESPMap
	if type(models) ~= "table" or type(map) ~= "table" then
		return
	end
	for i = #models, 1, -1 do
		const model = models[i]
		if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent or not model:FindFirstChildWhichIsA("BasePart", true) then
			NAmanage.ModelESP_Disable(model)
		else
			NAmanage.ModelESP_Disable(model)
			NAmanage.ModelESP_Enable(model)
		end
	end
end

cmd.add({"folderesp","fesp"},{"folderesp {folderName}","Highlights folder contents (parts or models)"},__NA_SPLIT_LAZY("part-018.lua", 65026, 66666, 0, "NA-split/common/part-018.lua:2055"),true)


cmd.add({"unfolderesp","unfesp"},{"unfolderesp [folderName]","Disables folder ESP for a folder or all"},__NA_SPLIT_LAZY("part-018.lua", 66783, 69338, 0, "NA-split/common/part-018.lua:2125"),true)


cmd.add({"viewpart", "viewp", "vpart"}, {"viewpart {partName} (viewp, vpart)", "Focuses camera on a part, model, or folder"},__NA_SPLIT_LAZY("part-018.lua", 69476, 70081, 0, "NA-split/common/part-018.lua:2237"),true)

cmd.add({"unviewpart", "unviewp"}, {"unviewpart (unviewp)", "Resets the camera to the local humanoid"}, function()
	const camera = Services.Workspace.CurrentCamera
	const humanoid = getHum()
	if humanoid then
		camera.CameraSubject = humanoid
	end
end)

cmd.add({"viewpartfind", "viewpfind", "vpartfind"}, {"viewpartfind {name} (viewpfind, vpartfind)", "Focuses camera on a part, model, or folder with name containing the given text"}, __NA_SPLIT_LAZY("part-018.lua", 70536, 71119, 0, "NA-split/common/part-018.lua:2267"), true)

cmd.add({"unviewpart", "unviewp"}, {"unviewpart (unviewp)", "Resets the camera to the local humanoid"}, function()
	const cam = Services.Workspace.CurrentCamera
	const hum = getHum()
	if hum then
		cam.CameraSubject = hum
	end
end)

cmd.add({"console", "debug"}, {"console [roblox|custom] (debug)", "Opens developer console"}, function(mode)
	const consoleButtons = {
		{
			Text = "Roblox Console",
			Value = "roblox",
			Callback = function()
				__lt.cm("StarterGui", "SetCore", "DevConsoleVisible", true)
			end
		},
		{
			Text = "Custom Console",
			Value = "custom",
			Callback = function()
				NAgui.consoleeee()
			end
		}
	}

	NAmanage.RunPicker({
		Title = "Select Console",
		Buttons = consoleButtons
	}, mode)
end)

cmd.add({"oldconsole", "olddebug"}, {"oldconsole", "opens old version of the developer console"}, function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/OldConsole.lua")
end)

cmd.add({"exportconsole", "consoleexport", "conexport"}, {"exportconsole [txt|json] (consoleexport, conexport)", "Exports the current NA Console records with timestamps, duplicate counts, and structured context"}, function(formatName)
	local ok, path, count = NAmanage.NAConsoleExport(formatName or "txt")
	if not ok then
		return DoNotif(tostring(path), 4)
	end
	DoNotif("Exported "..tostring(count or 0).." console entries to "..tostring(path), 3)
end, true)

NAmanage.HB_Defaults=function()
	return {
		size = 10;
		transparency = 0.9;
		color = { R = 0; G = 0; B = 0 };
		material = "Neon";
		noCollide = true;
		massless = true;
	}
end

NAmanage.HB_Coerce=__NA_SPLIT_LAZY("part-018.lua", 72781, 73697, 0, "NA-split/common/part-018.lua:2344")

NAmanage.HB_ColorFromOpt=function(opt)
	if typeof(opt) == "Color3" then
		return opt
	end
	if type(opt) == "table" then
		const r = tonumber(opt.R or opt.r or opt[1])
		const g = tonumber(opt.G or opt.g or opt[2])
		const b = tonumber(opt.B or opt.b or opt[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return BrickColor.new("Really black").Color
end

NAmanage.HB_ResolveMaterial=__NA_SPLIT_LAZY("part-018.lua", 74175, 75000, 0, "NA-split/common/part-018.lua:2383")

NAStuff.HitboxOptions = NAmanage.HB_Coerce(NAStuff.HitboxOptions or (NAmanage.NASettingsGet and NAmanage.NASettingsGet("hitboxOptions")))

function NAmanage.GetHitboxOpts()
	NAStuff.HitboxOptions = NAmanage.HB_Coerce(NAStuff.HitboxOptions)
	return NAStuff.HitboxOptions
end

function NAmanage.SetHitboxOpt(key, value)
	local opts = NAmanage.HB_Coerce(NAStuff.HitboxOptions)
	opts[key] = value
	opts = NAmanage.HB_Coerce(opts)
	NAStuff.HitboxOptions = opts
	if NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "hitboxOptions", opts)
	end
	if NAmanage.HitboxUpdateActive then
		NAmanage.HitboxUpdateActive(opts)
	end
	return opts
end

NAmanage.HitboxUpdateActive = __NA_SPLIT_LAZY("part-018.lua", 75670, 78079, 75706, "NA-split/common/part-018.lua:2437")

cmd.add({"hitbox","hbox"}, {"hitbox <player|npc:filter> [size] [limb]","Resize a selected body part or All"}, __NA_SPLIT_LAZY("part-018.lua", 78194, 93246, 0, "NA-split/common/part-018.lua:2510"), true);

cmd.add({"unhitbox","unhbox"}, {"unhitbox <player|npc:filter>",""}, __NA_SPLIT_LAZY("part-018.lua", 93327, 99188, 0, "NA-split/common/part-018.lua:3091"), true)

if type(NAStuff.PST) == "table" and type(NAStuff.PST.conn) == "table" then
	for _, cs in NAStuff.PST.conn do
		if type(cs) == "table" then
			for _, c in cs do
				if c then pcall(function() c:Disconnect() end) end
			end
		elseif cs then
			pcall(function() cs:Disconnect() end)
		end
	end
end

NAlib.disconnect("partsizeExact")
NAlib.disconnect("partsizeFind")
NAlib.disconnect("partsizeWatch")
NAlib.disconnect("partsizeFlush")
NAlib.disconnect("partsizeClean")

NAStuff.PST = {
	orig = {},
	exact = {},
	partial = {},
	exactSet = {},
	partialSet = {},
	sizeE = {},
	sizeP = {},
	conn = {},
	busy = {},
	pend = {},
	queue = {},
	qSet = {},
	qHead = 1,
}

NAmanage.PST_Defaults = function()
	return {
		transparency = 0.5,
		color = { R = 0, G = 0, B = 0 },
		material = "Neon",
		noCollide = true,
		massless = false,
		changeColor = false,
		changeMaterial = false,
	}
end

NAmanage.PST_ColorFromOpt = function(opt)
	if typeof(opt) == "Color3" then
		return opt
	end
	if type(opt) == "table" then
		const r = tonumber(opt.R or opt.r or opt[1])
		const g = tonumber(opt.G or opt.g or opt[2])
		const b = tonumber(opt.B or opt.b or opt[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return BrickColor.new("Really black").Color
end

NAmanage.PST_ResolveMaterial = __NA_SPLIT_LAZY("part-018.lua", 100603, 101489, 0, "NA-split/common/part-018.lua:3435")

NAmanage.PST_Coerce = __NA_SPLIT_LAZY("part-018.lua", 101516, 102492, 0, "NA-split/common/part-018.lua:3466")

NAStuff.PartSizeOptions = NAmanage.PST_Coerce(NAStuff.PartSizeOptions or (NAmanage.NASettingsGet and NAmanage.NASettingsGet("partSizeOptions")))

NAmanage.GetPartSizeOpts = function()
	NAStuff.PartSizeOptions = NAmanage.PST_Coerce(NAStuff.PartSizeOptions)
	return NAStuff.PartSizeOptions
end

NAmanage.SetPartSizeOpt = function(key, value)
	local opts = NAmanage.PST_Coerce(NAStuff.PartSizeOptions)
	opts[key] = value
	opts = NAmanage.PST_Coerce(opts)
	NAStuff.PartSizeOptions = opts
	if NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "partSizeOptions", opts)
	end
	if NAmanage.PST_UpdateActive then
		NAmanage.PST_UpdateActive(opts)
	end
	return opts
end

NAmanage.PST_AddStore = function(store, set, p)
	if not (store and set and p) then return end
	if not set[p] then
		set[p] = true
		Insert(store, p)
	end
end

NAmanage.PST_RemoveStore = function(store, set, p)
	if not (store and set and p) then return end
	set[p] = nil
	for i = #store, 1, -1 do
		if store[i] == p then
			table.remove(store, i)
		end
	end
end

NAmanage.cachePart = function(p)
	if not (p and p.Parent) then return end
	if not NAStuff.PST.orig[p] then
		NAStuff.PST.orig[p] = {
			Size = p.Size,
			Transparency = p.Transparency,
			CanCollide = p.CanCollide,
			BrickColor = p.BrickColor,
			Material = p.Material,
			Massless = p.Massless,
		}
	end
end

NAmanage.PST_RestoreRaw = __NA_SPLIT_LAZY("part-018.lua", 103919, 104474, 0, "NA-split/common/part-018.lua:3544")

NAmanage.PST_Unwatch = function(p)
	const cs = NAStuff.PST.conn[p]
	if type(cs) == "table" then
		for _, c in cs do
			if c then pcall(function() c:Disconnect() end) end
		end
	elseif cs then
		pcall(function() cs:Disconnect() end)
	end
	NAStuff.PST.conn[p] = nil
	NAStuff.PST.busy[p] = nil
	NAStuff.PST.pend[p] = nil
end

NAmanage.PST_RemovePart = function(p, restore)
	NAmanage.PST_RemoveStore(NAStuff.PST.exact, NAStuff.PST.exactSet, p)
	NAmanage.PST_RemoveStore(NAStuff.PST.partial, NAStuff.PST.partialSet, p)
	if restore then
		NAmanage.PST_RestoreRaw(p)
	end
	NAmanage.PST_Unwatch(p)
end

NAmanage.PST_MatchExact = function(p)
	local obj = p
	while obj do
		const sz = NAStuff.PST.sizeE[Lower(obj.Name)]
		if sz then
			return sz
		end
		obj = obj.Parent
	end
end

NAmanage.PST_MatchPartial = function(p)
	local obj = p
	while obj do
		const nm = Lower(obj.Name)
		for term, sz in NAStuff.PST.sizeP do
			if Find(nm, term, 1, true) then
				return sz
			end
		end
		obj = obj.Parent
	end
end

NAmanage.PST_Target = function(p)
	local sz = NAmanage.PST_MatchExact(p)
	if sz then
		return sz, "exact"
	end
	sz = NAmanage.PST_MatchPartial(p)
	if sz then
		return sz, "partial"
	end
end

NAmanage.PST_Apply = __NA_SPLIT_LAZY("part-018.lua", 105748, 106994, 0, "NA-split/common/part-018.lua:3619")

NAmanage.PST_Refresh = function(p)
	if not (p and p.Parent and p:IsA("BasePart")) then
		NAmanage.PST_RemovePart(p, false)
		return
	end
	local sz, kind = NAmanage.PST_Target(p)
	if not sz then
		NAmanage.PST_RemovePart(p, true)
		return
	end
	if kind == "exact" then
		NAmanage.PST_AddStore(NAStuff.PST.exact, NAStuff.PST.exactSet, p)
	elseif kind == "partial" then
		NAmanage.PST_AddStore(NAStuff.PST.partial, NAStuff.PST.partialSet, p)
	end
	NAmanage.PST_Apply(p, sz)
	NAmanage.PST_Watch(p)
end

NAmanage.PST_Watch = __NA_SPLIT_LAZY("part-018.lua", 107538, 108245, 0, "NA-split/common/part-018.lua:3673")

NAmanage.resizePart = function(p, sizeVec, store, set)
	if not (p and p.Parent and p:IsA("BasePart")) then return end
	NAmanage.PST_AddStore(store, set, p)
	NAmanage.PST_Apply(p, sizeVec)
	NAmanage.PST_Watch(p)
end

NAmanage.PST_Active = function()
	return next(NAStuff.PST.sizeE) ~= nil or next(NAStuff.PST.sizeP) ~= nil
end

NAmanage.PST_ClearQueue = function()
	if type(NAStuff.PST.queue) == "table" then table.clear(NAStuff.PST.queue) end
	if type(NAStuff.PST.qSet) == "table" then table.clear(NAStuff.PST.qSet) end
	NAStuff.PST.qHead = 1
end

NAmanage.PST_StartFlush = __NA_SPLIT_LAZY("part-018.lua", 108841, 110065, 0, "NA-split/common/part-018.lua:3717")

NAmanage.PST_Queue = function(p)
	if not (p and p.Parent and p:IsA("BasePart")) then return end
	if not NAmanage.PST_Active() then return end
	if type(NAStuff.PST.queue) ~= "table" then NAStuff.PST.queue = {} end
	if type(NAStuff.PST.qSet) ~= "table" then NAStuff.PST.qSet = {} end
	if NAStuff.PST.qSet[p] then return end
	NAStuff.PST.qSet[p] = true
	Insert(NAStuff.PST.queue, p)
	NAmanage.PST_StartFlush()
end

NAmanage.PST_EnsureWatch = function()
	if NAlib.isConnected("partsizeWatch") then return end
	NAlib.connect("partsizeWatch", NAmanage.wsSub({
		classAdded = "BasePart",
		added = function(obj)
			NAmanage.PST_Queue(obj)
		end,
	}))
end

NAmanage.PST_UpdateWatch = function()
	if NAmanage.PST_Active() then
		NAmanage.PST_EnsureWatch()
	else
		NAlib.disconnect("partsizeWatch")
		NAlib.disconnect("partsizeFlush")
		NAmanage.PST_ClearQueue()
	end
end

NAmanage.PST_UpdateActive = function(newOpts)
	NAStuff.PartSizeOptions = NAmanage.PST_Coerce(newOpts or NAmanage.GetPartSizeOpts())
	const seen = {}
	for _, p in NAStuff.PST.exact do
		if p and not seen[p] then
			seen[p] = true
			NAmanage.PST_Refresh(p)
		end
	end
	for _, p in NAStuff.PST.partial do
		if p and not seen[p] then
			seen[p] = true
			NAmanage.PST_Refresh(p)
		end
	end
end

NAmanage.PST_ScanAll = function()
	for _, obj in NAmanage.QueryDescendants(Services.Workspace, "BasePart") do
		NAmanage.PST_Queue(obj)
	end
end

cmd.add({"partsize","psize","sizepart"},{"partsize {name} {size}", "Grow a part or model named exactly <name> to the cube size you choose."},function(nameArg, sizeArg)
	const term = Lower(tostring(nameArg or "")):match("^%s*(.-)%s*$") or ""
	local n = tonumber(sizeArg)
	if term == "" then DoNotif("Invalid name", 2) return end
	if not n then DoNotif("Invalid size", 2) return end
	n = math.clamp(n, 0.1, 10000)
	NAStuff.PST.sizeE[term] = Vector3.new(n, n, n)
	NAmanage.PST_ScanAll()
	NAmanage.PST_UpdateWatch()
end, true)

cmd.add({"partsizefind","psizefind","sizefind","partsizef"},{"partsizefind {term} {size}", "Grow every part or model whose name contains <term> to the cube size you choose."},function(termArg, sizeArg)
	const term = Lower(tostring(termArg or "")):match("^%s*(.-)%s*$") or ""
	local n = tonumber(sizeArg)
	if term == "" then DoNotif("Invalid term", 2) return end
	if not n then DoNotif("Invalid size", 2) return end
	n = math.clamp(n, 0.1, 10000)
	NAStuff.PST.sizeP[term] = Vector3.new(n, n, n)
	NAmanage.PST_ScanAll()
	NAmanage.PST_UpdateWatch()
end, true)

cmd.add({"unpartsize","unsizepart","unpsize"},{"unpartsize", "Undo partsize—return those parts back to their original size and collision."},__NA_SPLIT_LAZY("part-018.lua", 112771, 114427, 0, "NA-split/common/part-018.lua:3840"), true)

cmd.add({"unpartsizefind","unsizefind","unpsizefind"},{"unpartsizefind", "Undo partsizefind—return those resized parts back to their original size and collision."},__NA_SPLIT_LAZY("part-018.lua", 114605, 116291, 0, "NA-split/common/part-018.lua:3918"), true)

cmd.add({"breakcars", "bcars"}, {"breakcars (bcars)", "Breaks any car"}, __NA_SPLIT_LAZY("part-018.lua", 116376, 120394, 0, "NA-split/common/part-018.lua:3996"))

NAmanage.NetworkClaimGetState = function()
	local state = NAStuff._networkClaimState
	if type(state) ~= "table" then
		state = {
			enabled = false;
			radius = 200;
			all = false;
			lastScan = 0;
			changedRules = NAmanage.ensureWeakKeyTable(nil);
			previousPhysics = nil;
			radiusCaptured = false;
			previousSimulationRadius = nil;
			previousMaximumSimulationRadius = nil;
		}
		NAStuff._networkClaimState = state
	end
	state.changedRules = NAmanage.ensureWeakKeyTable(state.changedRules)
	return state
end

NAmanage.NetworkClaimGetHidden = function(inst, property)
	if type(gethiddenproperty) == "function" then
		local ok, value = pcall(gethiddenproperty, inst, property)
		if ok then
			return true, value
		end
	end
	local ok, value = pcall(function()
		return inst[property]
	end)
	return ok, value
end

NAmanage.NetworkClaimApplyRadius = __NA_SPLIT_LAZY("part-018.lua", 121285, 121990, 0, "NA-split/common/part-018.lua:4163")

NAmanage.NetworkClaimRestoreRadius = __NA_SPLIT_LAZY("part-018.lua", 122032, 122553, 0, "NA-split/common/part-018.lua:4187")

NAmanage.NetworkClaimSetPhysics = __NA_SPLIT_LAZY("part-018.lua", 122592, 123366, 0, "NA-split/common/part-018.lua:4206")

NAmanage.NetworkClaimRestorePhysics = __NA_SPLIT_LAZY("part-018.lua", 123409, 123924, 0, "NA-split/common/part-018.lua:4239")

NAmanage.NetworkClaimScan = __NA_SPLIT_LAZY("part-018.lua", 123957, 126716, 0, "NA-split/common/part-018.lua:4263")

NAmanage.NetworkClaimStart = __NA_SPLIT_LAZY("part-018.lua", 126750, 127452, 0, "NA-split/common/part-018.lua:4336")

NAmanage.NetworkClaimStop = __NA_SPLIT_LAZY("part-018.lua", 127485, 128135, 0, "NA-split/common/part-018.lua:4362")

NAmanage.RegisterUnloadCleanup("network_claim_restore", function()
	NAmanage.NetworkClaimStop(false)
end, 115)

cmd.add({"netclaim", "claimnetwork", "networkclaim"},{"netclaim [radius|all] (claimnetwork, networkclaim)","Try to acquire network ownership using SimulationRadius, automatic ownership, and awake physics without moving your character"},function(...)
	NAmanage.NetworkClaimStart(...)
end,true)

cmd.add({"unnetclaim", "unclaimnetwork", "unnetworkclaim"},{"unnetclaim (unclaimnetwork, unnetworkclaim)","Stop network ownership attempts and restore changed ownership rules, radius, and physics settings"},function()
	NAmanage.NetworkClaimStop(true)
end)

cmd.add({"setsimradius", "ssr", "simrad"},{"setsimradius <number>","Set sim radius using available methods. Usage: setsimradius <radius>"},__NA_SPLIT_LAZY("part-018.lua", 128954, 129749, 0, "NA-split/common/part-018.lua:4392"),true)

cmd.add({"infjump", "infinitejump"}, {"infjump (infinitejump)", "Enables infinite jumping"}, __NA_SPLIT_LAZY("part-018.lua", 129853, 130563, 0, "NA-split/common/part-018.lua:4431"))

cmd.add({"uninfjump", "uninfinitejump"}, {"uninfjump (uninfinitejump)", "Disables infinite jumping"}, function()
	Wait()
	DebugNotif("Infinite Jump Disabled", 2)

	NAlib.disconnect("infjump_jump")
	NAlib.disconnect("infjump_char")
end)

cmd.add({"flyjump"},{"flyjump","Allows you to hold space to fly up"},function()
	Wait()
	DebugNotif("FlyJump Enabled", 3)

	NAlib.disconnect("flyjump")
	NAlib.connect("flyjump", Services.UserInputService.JumpRequest:Connect(function()
		const hum = getHum()
		if hum then
			NAmanage.LaunchHumanoid(hum)
		end
	end))
end)

cmd.add({"unflyjump","noflyjump"},{"unflyjump (noflyjump)","Disables flyjump"},function()
	Wait()
	DebugNotif("FlyJump Disabled", 3)

	NAlib.disconnect("flyjump")
end)

cmd.add({"xray", "xrayon"}, {"xray (xrayon)", "Enables X-ray vision to see through walls"}, function()
	Wait()
	DebugNotif("X-ray enabled")
	originalIO.togXray(true)
end)

cmd.add({"unxray", "xrayoff"}, {"unxray (xrayoff)", "Disables X-ray vision"}, function()
	Wait()
	DebugNotif("X-ray disabled")
	originalIO.togXray(false)
end)

NAmanage.Echolocation = NAmanage.Echolocation or {}

NAmanage.Echolocation.GetState = __NA_SPLIT_LAZY("part-018.lua", 131758, 134387, 0, "NA-split/common/part-018.lua:4505")

NAmanage.Echolocation.SafeSet = function(inst, prop, value)
	if typeof(inst) ~= "Instance" then
		return false
	end
	local ok = pcall(function()
		inst[prop] = value
	end)
	if not ok and NAlib and type(NAlib.setProperty) == "function" then
		ok = pcall(NAlib.setProperty, inst, prop, value)
	end
	return ok
end

NAmanage.Echolocation.SafeGet = function(inst, prop)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	local ok, value = pcall(function()
		return inst[prop]
	end)
	if ok then
		return value
	end
	return nil
end

NAmanage.Echolocation.DisableConflictingLighting = function()
	if type(NAmanage._ensureL) ~= "function" then
		return
	end
	local st = NAmanage._ensureL()
	if type(st) ~= "table" then
		return
	end
	for _, name in { "disableTimeLoops", "disableFB", "disableNB", "disableShader" } do
		if type(st[name]) == "function" then
			pcall(st[name])
		end
	end
	if type(st.disableNF) == "function" then
		pcall(st.disableNF, true)
	end
	if type(st.disableNM) == "function" then
		pcall(st.disableNM)
	end
end

NAmanage.Echolocation.CaptureLighting = __NA_SPLIT_LAZY("part-018.lua", 135510, 136307, 0, "NA-split/common/part-018.lua:4629")

NAmanage.Echolocation.ApplyDarkness = function()
	local state = NAmanage.Echolocation.GetState()
	if not state.enabled or not Services.Lighting or type(state.lightingTarget) ~= "table" then
		return
	end
	for prop, value in state.lightingTarget do
		if NAmanage.Echolocation.SafeGet(Services.Lighting, prop) ~= value then
			NAmanage.Echolocation.SafeSet(Services.Lighting, prop, value)
		end
	end
end

NAmanage.Echolocation.RestoreLighting = function()
	local state = NAmanage.Echolocation.GetState()
	if Services.Lighting and type(state.lightingBackup) == "table" then
		for prop, value in state.lightingBackup do
			NAmanage.Echolocation.SafeSet(Services.Lighting, prop, value)
		end
	end
	state.lightingBackup = nil
	state.lightingTarget = nil
end

NAmanage.Echolocation.EnsureVisualRoot = function()
	local state = NAmanage.Echolocation.GetState()
	if typeof(state.visualRoot) == "Instance" and state.visualRoot.Parent then
		return state.visualRoot
	end
	local folder = InstanceNew("Folder")
	folder.Name = "\0"
	folder.Parent = Services.Workspace
	state.visualRoot = folder
	return folder
end

NAmanage.Echolocation.UpdateOverlapFilter = __NA_SPLIT_LAZY("part-018.lua", 137492, 138173, 0, "NA-split/common/part-018.lua:4694")

NAmanage.Echolocation.EnsureSelfHighlight = __NA_SPLIT_LAZY("part-018.lua", 138222, 138882, 0, "NA-split/common/part-018.lua:4715")

NAmanage.Echolocation.CreateWaveSlot = __NA_SPLIT_LAZY("part-018.lua", 138926, 140123, 0, "NA-split/common/part-018.lua:4733")

NAmanage.Echolocation.AcquireWaveSlot = __NA_SPLIT_LAZY("part-018.lua", 140168, 141851, 0, "NA-split/common/part-018.lua:4779")

NAmanage.Echolocation.ReleaseWaveSlot = function(slot)
	if type(slot) ~= "table" then
		return
	end
	slot.active = false
	slot.pulse = nil
	for i = 1, #(slot.rings or {}) do
		pcall(function()
			slot.rings[i].Transparency = 1
		end)
	end
end

NAmanage.Echolocation.CreateHighlightSlot = __NA_SPLIT_LAZY("part-018.lua", 142157, 142888, 0, "NA-split/common/part-018.lua:4848")

NAmanage.Echolocation.EnsurePatchVisual = __NA_SPLIT_LAZY("part-018.lua", 142935, 143500, 0, "NA-split/common/part-018.lua:4872")

NAmanage.Echolocation.ReleaseHighlightSlot = __NA_SPLIT_LAZY("part-018.lua", 143550, 144885, 0, "NA-split/common/part-018.lua:4894")

NAmanage.Echolocation.RefreshMovingSource = __NA_SPLIT_LAZY("part-018.lua", 144934, 145699, 0, "NA-split/common/part-018.lua:4942")

NAmanage.Echolocation.GetPhysicalSourceKey = function(sourceObject, fallback)
	if typeof(sourceObject) == "Instance" and sourceObject.Parent then
		if tostring(sourceObject.ClassName or "") == "Attachment" then
			local parent = sourceObject.Parent
			if parent and parent:IsA("BasePart") then
				return parent
			end
		end
		if sourceObject:IsA("BasePart") or sourceObject:IsA("Model") then
			return sourceObject
		end
	end
	return typeof(fallback) == "Instance" and fallback or nil
end

NAmanage.Echolocation.ResolveTarget = __NA_SPLIT_LAZY("part-018.lua", 146248, 147023, 0, "NA-split/common/part-018.lua:4982")

NAmanage.Echolocation.ShouldUseSurfacePatch = __NA_SPLIT_LAZY("part-018.lua", 147074, 147933, 0, "NA-split/common/part-018.lua:5007")

NAmanage.Echolocation.GetSurfacePatch = __NA_SPLIT_LAZY("part-018.lua", 147978, 151341, 0, "NA-split/common/part-018.lua:5033")

NAmanage.Echolocation.ApplySlotVisual = __NA_SPLIT_LAZY("part-018.lua", 151386, 153481, 0, "NA-split/common/part-018.lua:5103")

NAmanage.Echolocation.TouchTarget = __NA_SPLIT_LAZY("part-018.lua", 153522, 156734, 0, "NA-split/common/part-018.lua:5170")

NAmanage.Echolocation.UpdateHighlights = __NA_SPLIT_LAZY("part-018.lua", 156780, 158382, 0, "NA-split/common/part-018.lua:5268")

NAmanage.Echolocation.IsPartReachedByPulse = __NA_SPLIT_LAZY("part-018.lua", 158432, 159521, 0, "NA-split/common/part-018.lua:5305")

NAmanage.Echolocation.QueryPulse = __NA_SPLIT_LAZY("part-018.lua", 159561, 160574, 0, "NA-split/common/part-018.lua:5332")

NAmanage.Echolocation.RemovePulseAt = function(index)
	local state = NAmanage.Echolocation.GetState()
	index = math.floor(tonumber(index) or 0)
	if index < 1 or index > #state.pulses then
		return nil
	end
	local pulse = table.remove(state.pulses, index)
	if type(pulse) == "table" then
		NAmanage.Echolocation.ReleaseWaveSlot(pulse.slot)
		pulse.slot = nil
	end
	return pulse
end

NAmanage.Echolocation.TrimPulseCapacity = __NA_SPLIT_LAZY("part-018.lua", 161017, 162512, 0, "NA-split/common/part-018.lua:5376")

NAmanage.Echolocation.Emit = __NA_SPLIT_LAZY("part-018.lua", 162546, 163715, 0, "NA-split/common/part-018.lua:5426")

NAmanage.Echolocation.UpdatePulses = __NA_SPLIT_LAZY("part-018.lua", 163757, 164879, 0, "NA-split/common/part-018.lua:5465")


NAmanage.Echolocation.GetWorldPosition = __NA_SPLIT_LAZY("part-018.lua", 164927, 165755, 0, "NA-split/common/part-018.lua:5495")

NAmanage.Echolocation.ResolveClassicSoundOrigin = __NA_SPLIT_LAZY("part-018.lua", 165810, 166801, 0, "NA-split/common/part-018.lua:5531")

NAmanage.Echolocation.ResolveEmitterOrigin = __NA_SPLIT_LAZY("part-018.lua", 166851, 167578, 0, "NA-split/common/part-018.lua:5561")

NAmanage.Echolocation.FindAudioPlayers = __NA_SPLIT_LAZY("part-018.lua", 167624, 168784, 0, "NA-split/common/part-018.lua:5581")

NAmanage.Echolocation.FindPlayingAudioPlayers = function(node)
	return NAmanage.Echolocation.FindAudioPlayers(node, 0, {}, {}, true)
end

NAmanage.Echolocation.FindPlayingAudioPlayer = function(node, depth, visited)
	local players = NAmanage.Echolocation.FindAudioPlayers(node, depth or 0, visited or {}, {}, true)
	return players[1]
end

NAmanage.Echolocation.GetEmitterDistanceCap = __NA_SPLIT_LAZY("part-018.lua", 169183, 169716, 0, "NA-split/common/part-018.lua:5626")

NAmanage.Echolocation.SourcePulseAllowed = function(sourceKey, now, moved)
	local state = NAmanage.Echolocation.GetState()
	if sourceKey == nil then
		return true
	end
	now = tonumber(now) or os.clock()
	local last = tonumber(state.sourceSoundPulseAt[sourceKey]) or 0
	local cooldown = math.max(0.03, tonumber(state.config.soundSourceMergeCooldown) or 0.09)
	if moved ~= true and now - last < cooldown then
		return false
	end
	state.sourceSoundPulseAt[sourceKey] = now
	return true
end

NAmanage.Echolocation.RevealSourceObject = __NA_SPLIT_LAZY("part-018.lua", 170267, 171215, 0, "NA-split/common/part-018.lua:5662")

NAmanage.Echolocation.EmitClassicSound = __NA_SPLIT_LAZY("part-018.lua", 171261, 174219, 0, "NA-split/common/part-018.lua:5688")

NAmanage.Echolocation.EmitAudioEmitter = __NA_SPLIT_LAZY("part-018.lua", 174265, 176714, 0, "NA-split/common/part-018.lua:5750")

NAmanage.Echolocation.BindEmitterAudioPlayers = __NA_SPLIT_LAZY("part-018.lua", 176767, 178311, 0, "NA-split/common/part-018.lua:5805")

NAmanage.Echolocation.TrackAudioSource = __NA_SPLIT_LAZY("part-018.lua", 178357, 180724, 0, "NA-split/common/part-018.lua:5848")

NAmanage.Echolocation.InitializeAudioSources = __NA_SPLIT_LAZY("part-018.lua", 180776, 182312, 0, "NA-split/common/part-018.lua:5926")

NAmanage.Echolocation.UpdateAudioSources = __NA_SPLIT_LAZY("part-018.lua", 182360, 183622, 0, "NA-split/common/part-018.lua:5967")

NAmanage.Echolocation.GetFootOrigin = function(root, humanoid)
	if not root then
		return nil
	end
	local offset = 2.5
	if humanoid then
		offset = math.max(1.5, (tonumber(humanoid.HipHeight) or 2) + ((root.Size and root.Size.Y or 2) * 0.5))
	end
	return root.Position - Vector3.new(0, offset, 0)
end

NAmanage.Echolocation.UpdateCharacter = __NA_SPLIT_LAZY("part-018.lua", 183980, 186417, 0, "NA-split/common/part-018.lua:6018")

NAmanage.Echolocation.Update = function()
	local state = NAmanage.Echolocation.GetState()
	if not state.enabled then
		return
	end
	local now = os.clock()
	NAmanage.Echolocation.UpdateCharacter(now)
	NAmanage.Echolocation.UpdateAudioSources(now)
	NAmanage.Echolocation.UpdatePulses(now)
	NAmanage.Echolocation.UpdateHighlights(now)
	if now - (tonumber(state.lastDarknessAt) or 0) >= 0.2 then
		state.lastDarknessAt = now
		NAmanage.Echolocation.ApplyDarkness()
	end
end

NAmanage.Echolocation.Start = __NA_SPLIT_LAZY("part-018.lua", 186939, 188384, 0, "NA-split/common/part-018.lua:6099")

NAmanage.Echolocation.Stop = __NA_SPLIT_LAZY("part-018.lua", 188418, 189818, 0, "NA-split/common/part-018.lua:6137")

NAmanage.RegisterUnloadCleanup("echolocation_restore", function()
	NAmanage.Echolocation.Stop(false)
end, 120)

cmd.add({"echolocation", "echo", "echolocate"}, {"echolocation (echo, echolocate)", "[BETA] Darkens the world and reveals geometry and entities from movement, landings, and spatial Sound/AudioEmitter sources"}, function()
	NAmanage.Echolocation.Start(true)
end)

cmd.add({"unecholocation", "unecho", "noecho"}, {"unecholocation (unecho, noecho)", "Disable echolocation and restore Lighting"}, function()
	NAmanage.Echolocation.Stop(true)
end)

cmd.add({"echoping", "eping", "sonarping"}, {"echoping (eping, sonarping)", "Emit a strong manual echolocation ping"}, __NA_SPLIT_LAZY("part-018.lua", 190510, 191055, 0, "NA-split/common/part-018.lua:6189"))

NAmanage._ensureL=__NA_SPLIT_LAZY("part-018.lua", 191079, 194223, 0, "NA-split/common/part-018.lua:6204")
