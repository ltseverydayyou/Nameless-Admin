NAmanage.UG_disable = __NA_SPLIT_LAZY("part-010.lua", 23, 1848, 0, "NA-split/common/part-010.lua:1")

NAmanage.UG_cframeNear = function(a, b, distance)
	return typeof(a) == "CFrame" and typeof(b) == "CFrame"
		and (a.Position - b.Position).Magnitude <= (distance or 0.05)
end

NAmanage.UG_adoptExternalCFrame = __NA_SPLIT_LAZY("part-010.lua", 2067, 2736, 0, "NA-split/common/part-010.lua:74")

NAmanage.UG_enable = __NA_SPLIT_LAZY("part-010.lua", 2762, 6603, 0, "NA-split/common/part-010.lua:97")

cmd.add({"offset","offpos","off"},{"offset [x y z|y]","Offsets and rotates your character for others using the Character-tab customization"},__NA_SPLIT_LAZY("part-010.lua", 6749, 7908, 0, "NA-split/common/part-010.lua:203"))

cmd.add({"upsidedown","flipchar"},{"upsidedown","Flips your character upside down for others using the offset replication method"},__NA_SPLIT_LAZY("part-010.lua", 8045, 9076, 0, "NA-split/common/part-010.lua:242"))

cmd.add({"unoffset","unoffpos","unoff"},{"unoffset","Disables offset customization and restores your character"},__NA_SPLIT_LAZY("part-010.lua", 9195, 10079, 0, "NA-split/common/part-010.lua:272"))

cmd.add({"unupsidedown","unflipchar"},{"unupsidedown","Disables the upside down replication and restores your character"},__NA_SPLIT_LAZY("part-010.lua", 10207, 11129, 0, "NA-split/common/part-010.lua:300"))

clickscareUI = nil
clickscareEnabled = true

cmd.add({"clickscare","clickspook"},{"clickscare (clickspook)","Teleports next to a clicked player for a few seconds"},__NA_SPLIT_LAZY("part-010.lua", 11302, 13344, 0, "NA-split/common/part-010.lua:329"))

cmd.add({"unclickscare","unclickspook"},{"unclickscare (unclickspook)","Disables clickscare"},function()
	clickscareEnabled = false
	if clickscareUI then clickscareUI:Destroy() end
	NAlib.disconnect("clickscare_mouse")
end)

hoverNameGui = nil
hoverNameLabel = nil
hoverNameSelection = nil

NAmanage.cleanupHoverName=function()
	NAlib.disconnect("hovername_track")
	if hoverNameLabel then
		hoverNameLabel:Destroy()
		hoverNameLabel = nil
	end
	if hoverNameGui then
		hoverNameGui:Destroy()
		hoverNameGui = nil
	end
	if hoverNameSelection then
		hoverNameSelection.Adornee = nil
		hoverNameSelection.Parent = nil
		hoverNameSelection:Destroy()
		hoverNameSelection = nil
	end
end

cmd.add({"hovername","namehover"}, {"hovername", "Shows player's username on hover"}, __NA_SPLIT_LAZY("part-010.lua", 14146, 17746, 0, "NA-split/common/part-010.lua:413"))

cmd.add({"unhovername","unnamehover"}, {"unhovername", "Disables hovername"}, function()
	NAmanage.cleanupHoverName()
end)

hoverInventoryGui = nil
hoverInventoryFrame = nil
hoverInventoryLabel = nil
hoverInventorySelection = nil

NAmanage.cleanupHoverInventory=__NA_SPLIT_LAZY("part-010.lua", 18023, 18559, 0, "NA-split/common/part-010.lua:546")

cmd.add({"hoverinventory","hoverinv"}, {"hoverinventory (hoverinv)", "Shows a player's inventory on hover"}, __NA_SPLIT_LAZY("part-010.lua", 18673, 25222, 0, "NA-split/common/part-010.lua:568"))

cmd.add({"unhoverinventory","unhoverinv","nohoverinventory"}, {"unhoverinventory (unhoverinv)", "Disables hoverinventory"}, function()
	NAmanage.cleanupHoverInventory()
end)

cmd.add({"resetfilter", "ref"}, {"resetfilter","If Pedoblox keeps tagging your messages, run this to reset the filter"}, function()
	for Index = 1, 3 do
		__lt.cm("Players", "Chat", Format("/e hi"))
	end
	return "Filter", "Reset"
end)

NAstatsUI = {}
windowCounter = (windowCounter or 0)
windowRegistry = windowRegistry or {}

NAstatsUI.Theme = {
	Colors = {
		Background = Color3.fromRGB(8, 8, 9),
		Primary = Color3.fromRGB(18, 18, 20),
		Secondary = Color3.fromRGB(35, 35, 39),
		Border = Color3.fromRGB(222, 222, 224),
		Accent = Color3.fromRGB(245, 245, 245),
		Text = Color3.fromRGB(255, 255, 255),
		TextMuted = Color3.fromRGB(205, 205, 210),
		TextSubtle = Color3.fromRGB(238, 238, 242),
		Close = Color3.fromRGB(190, 45, 42),
		Minimize = Color3.fromRGB(110, 130, 255),
		Good = Color3.fromRGB(0, 255, 140),
		Warn = Color3.fromRGB(255, 210, 0),
		Bad = Color3.fromRGB(255, 90, 90),
	},
	Fonts = {
		Title = Enum.Font.GothamSemibold,
		Body = Enum.Font.Gotham,
		BodySemibold = Enum.Font.GothamSemibold,
		BodyBold = Enum.Font.GothamBold,
	},
	Radius = {
		Window = UDim.new(0, 16),
		Container = UDim.new(0, 8),
		Button = UDim.new(1, 0),
	},
	Sizes = {
		TopBarHeight = IsOnMobile and 42 or 36,
		ActionButton = IsOnMobile and 30 or 28,
	}
}

NAstatsUI.createInstance = function(className, properties, parent)
	const inst = InstanceNew(className)
	for prop, value in properties do
		inst[prop] = value
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function NAstatsUI.colorToHex(c)
	return Format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
end

NAstatsUI.ensureSingle = __NA_SPLIT_LAZY("part-010.lua", 27085, 27652, 27116, "NA-split/common/part-010.lua:829")

NAstatsUI.createWindow = __NA_SPLIT_LAZY("part-010.lua", 27657, 32528, 27688, "NA-split/common/part-010.lua:852")

NAstatsUI.createStatDisplay = __NA_SPLIT_LAZY("part-010.lua", 32533, 34547, 32569, "NA-split/common/part-010.lua:1022")

NAstatsUI.createStatCommand = __NA_SPLIT_LAZY("part-010.lua", 34552, 35714, 34588, "NA-split/common/part-010.lua:1087")

NAstatsUI.createStatBox = __NA_SPLIT_LAZY("part-010.lua", 35719, 38267, 35751, "NA-split/common/part-010.lua:1122")

NAmanage._fpsTracker = NAmanage._fpsTracker or nil
NAmanage._hbTracker = NAmanage._hbTracker or nil
NAmanage._statCache = NAmanage._statCache or {}
NAmanage._statScan = NAmanage._statScan or {}

NAmanage._makeFpsTracker = NAmanage._makeFpsTracker or __NA_SPLIT_LAZY("part-010.lua", 38527, 39398, 0, "NA-split/common/part-010.lua:1210")

NAmanage.getRealFPS = NAmanage.getRealFPS or function()
	local tr = NAmanage._fpsTracker
	if not tr then
		tr = NAmanage._makeFpsTracker("UI:FPS_TRACKER", Services.RunService.RenderStepped)
		NAmanage._fpsTracker = tr
	end
	return math.max(0, math.floor((tonumber(tr.value) or 0) + 0.5))
end

NAmanage.getHeartbeatFPS = NAmanage.getHeartbeatFPS or function()
	local tr = NAmanage._hbTracker
	if not tr then
		tr = NAmanage._makeFpsTracker("UI:HB_FPS_TRACKER", Services.RunService.Heartbeat)
		NAmanage._hbTracker = tr
	end
	return math.max(0, math.floor((tonumber(tr.value) or 0) + 0.5))
end

NAmanage._statNorm = NAmanage._statNorm or function(v)
	return tostring(v or ""):lower():gsub("[%s_%-/]+", "")
end

NAmanage.getStatsItem = NAmanage.getStatsItem or __NA_SPLIT_LAZY("part-010.lua", 40183, 41475, 0, "NA-split/common/part-010.lua:1276")

NAmanage.getStatsNumber = NAmanage.getStatsNumber or __NA_SPLIT_LAZY("part-010.lua", 41533, 42078, 0, "NA-split/common/part-010.lua:1336")

NAmanage.getStatsText = NAmanage.getStatsText or function(names, suf, digs)
	const val = NAmanage.getStatsNumber(names)
	if not val then
		return "—", nil
	end
	digs = tonumber(digs) or 0
	const fmt = digs > 0 and ("%."..tostring(digs).."f") or "%.0f"
	local txt = Format(fmt, val)
	if suf and suf ~= "" then
		txt = txt.." "..suf
	end
	return txt, val
end

NAmanage.getMemoryMb = NAmanage.getMemoryMb or function()
	local ok, val = pcall(function()
		return Services.Stats and Services.Stats:GetTotalMemoryUsageMb() or nil
	end)
	if ok and type(val) == "number" then
		return val
	end
	return nil
end

NAmanage.getRealPhysicsFPS = NAmanage.getRealPhysicsFPS or function()
	local ok, val = pcall(function()
		return Services.Workspace:GetRealPhysicsFPS()
	end)
	if ok and type(val) == "number" then
		return val
	end
	return nil
end

NAmanage.countInstances = NAmanage.countInstances or __NA_SPLIT_LAZY("part-010.lua", 43006, 43676, 0, "NA-split/common/part-010.lua:1399")

cmd.add({ "ping" }, { "ping", "Shows your network latency" }, __NA_SPLIT_LAZY("part-010.lua", 43743, 44273, 0, "NA-split/common/part-010.lua:1428"))

cmd.add({ "fps" }, { "fps", "Shows your frames per second" }, function()
	const T = NAstatsUI.Theme

	NAstatsUI.createStatCommand({
		key = "FPS",
		title = "FPS",
		subtitle = "Frames per second",
		position = UDim2.new(0.5, 0, 0.36, 0),
		updateFn = function()
			const fps = NAmanage.getRealFPS()
			return tostring(fps), fps
		end,
		colorFn = function(fps)
			if fps >= 55 then
				return T.Colors.Good
			end
			if fps >= 30 then
				return T.Colors.Warn
			end
			return T.Colors.Bad
		end,
	})
end)

cmd.add({ "fpsping", "pingfps", "fpsp", "pfps" }, { "fpsping (pingfps)", "Shows the legacy FPS and ping panel" }, __NA_SPLIT_LAZY("part-010.lua", 44925, 47181, 0, "NA-split/common/part-010.lua:1475"))

cmd.add({ "stats", "devstats", "loadstats" }, { "stats (devstats, loadstats)", "Shows FPS, physics, network and memory stats" }, __NA_SPLIT_LAZY("part-010.lua", 47316, 53577, 0, "NA-split/common/part-010.lua:1559"))

NAmanage.CloseSpeedometerUI = NAmanage.CloseSpeedometerUI or function()
	const existing = windowRegistry["Speedometer"]
	NAlib.disconnect("UI:Speedometer")
	if existing and existing.screenGui then
		existing.screenGui:Destroy()
	end
	windowRegistry["Speedometer"] = nil
end

cmd.add({"speedometer", "sps", "speedo"}, {"speedometer (sps,speedo)", "Toggles a NA-themed speedometer"}, __NA_SPLIT_LAZY("part-010.lua", 53974, 55483, 0, "NA-split/common/part-010.lua:1687"))

cmd.add({"closespeedometer", "stopspeedometer", "nosps", "unspeedo"}, {"closespeedometer (nosps,unspeedo)", "Closes the speedometer"}, function()
	NAmanage.CloseSpeedometerUI()
end)

cmd.add({"commands","cmds"},{"commands","Open the command list"},function()
	NAgui.commands()
end)

cmd.add({"settings"},{"settings","Open the settings menu"},function()
	NAgui.settingss()
end)

cmd.add({"commandkeybinds", "cmdkeybinds", "ckeybinds"}, {"commandkeybinds (cmdkeybinds, ckeybinds)", "Open the command keybinds window"}, function()
	NAgui.commandkeybinds()
end)

NAStuff.NAClientPreviewRig = NAStuff.NAClientPreviewRig or nil

NAmanage.NAClientResolveUserId = __NA_SPLIT_LAZY("part-010.lua", 56163, 56965, 0, "NA-split/common/part-010.lua:1754")

NAmanage.NAClientGetDescription = __NA_SPLIT_LAZY("part-010.lua", 57004, 58028, 0, "NA-split/common/part-010.lua:1783")

NAmanage.NAClientCreateRigFromDescription = function(desc)
	if not desc then
		return nil, "Missing description"
	end
	local ok, rig = pcall(function()
		if type(Services.Players.CreateHumanoidModelFromDescriptionAsync) == "function" then
			return Services.Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
		end
		return Services.Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if ok and rig then
		return rig
	end
	return nil, rig
end

NAmanage.NAClientClearPreview = NAmanage.NAClientClearPreview or function()
	const rig = NAStuff.NAClientPreviewRig
	NAStuff.NAClientPreviewRig = nil
	if typeof(rig) == "Instance" then
		pcall(function()
			rig:Destroy()
		end)
	end
end

NAmanage.NAClientPlacePreview = NAmanage.NAClientPlacePreview or function(rig)
	if typeof(rig) ~= "Instance" then
		return false
	end
	NAmanage.NAClientClearPreview()
	rig.Name = "\0"
	local cf = CFrame.new(0, 5, 0)
	const char = getChar()
	const root = char and getRoot(char)
	if root then
		cf = root.CFrame * CFrame.new(0, 0, -7)
	elseif Services.Workspace.CurrentCamera then
		cf = Services.Workspace.CurrentCamera.CFrame * CFrame.new(0, 0, -10)
	end
	rig:PivotTo(cf)
	rig.Parent = Services.Workspace
	NAStuff.NAClientPreviewRig = rig
	return true
end

NAStuff.NAClientCharState = type(NAStuff.NAClientCharState) == "table" and NAStuff.NAClientCharState or {}

NAmanage.NAClientCharBodyParts = {
	"Head";
	"UpperTorso";
	"LowerTorso";
	"LeftUpperArm";
	"LeftLowerArm";
	"LeftHand";
	"RightUpperArm";
	"RightLowerArm";
	"RightHand";
	"LeftUpperLeg";
	"LeftLowerLeg";
	"LeftFoot";
	"RightUpperLeg";
	"RightLowerLeg";
	"RightFoot";
}

NAmanage.NAClientCharScaleMap = {
	BodyDepthScale = "DepthScale";
	BodyHeightScale = "HeightScale";
	BodyProportionScale = "ProportionScale";
	BodyTypeScale = "BodyTypeScale";
	BodyWidthScale = "WidthScale";
	HeadScale = "HeadScale";
}

NAmanage.NAClientCharacterTarget = function()
	const char = getChar() or (LocalPlayer and LocalPlayer.Character)
	if not char then
		return nil, nil, "Character unavailable"
	end
	const hum = getPlrHum(char) or char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return char, nil, "Humanoid unavailable"
	end
	return char, hum
end

NAmanage.NAClientCharacterSnapshotCurrentAnimations = function(char)
	const animate = char and char:FindFirstChild("Animate")
	if not animate then
		return nil
	end
	const snapshot = {}
	for _, obj in animate:GetDescendants() do
		if obj:IsA("Animation") then
			const parts = {}
			local node = obj
			while node and node ~= animate do
				table.insert(parts, 1, node.Name)
				node = node.Parent
			end
			snapshot[Concat(parts, "/")] = obj.AnimationId
		end
	end
	return snapshot
end

NAmanage.NAClientCharacterRestoreCurrentAnimations = function(char, snapshot)
	const animate = char and char:FindFirstChild("Animate")
	if not animate or type(snapshot) ~= "table" then
		return
	end
	for path, id in snapshot do
		local node = animate
		for name in tostring(path):gmatch("[^/]+") do
			node = node and node:FindFirstChild(name)
		end
		if node and node:IsA("Animation") and node.AnimationId ~= id then
			pcall(function()
				node.AnimationId = id
			end)
		end
	end
end

NAmanage.NAClientCharacterPreserveCurrentAnimations = function(char, snapshot)
	if type(snapshot) ~= "table" then
		return
	end
	NAmanage.NAClientCharacterRestoreCurrentAnimations(char, snapshot)
	const delayFn = type(NAmanage._rawTaskDelay) == "function" and NAmanage._rawTaskDelay or task.delay
	for _, delayTime in {0.15, 0.75} do
		delayFn(delayTime, function()
			if char and char.Parent then
				NAmanage.NAClientCharacterRestoreCurrentAnimations(char, snapshot)
			end
		end)
	end
end

NAmanage.NAClientCharacterClearState = function()
	const state = NAStuff.NAClientCharState
	if typeof(state.originalDescription) == "Instance" then
		pcall(function()
			state.originalDescription:Destroy()
		end)
	end
	state.character = nil
	state.originalDescription = nil
	state.active = false
end

NAmanage.NAClientCharacterCaptureOriginal = __NA_SPLIT_LAZY("part-010.lua", 62251, 62846, 0, "NA-split/common/part-010.lua:1969")

NAmanage.NAClientCreateCharRig = __NA_SPLIT_LAZY("part-010.lua", 62884, 63432, 0, "NA-split/common/part-010.lua:1990")

NAmanage.NAClientCharacterSetScales = function(hum, desc)
	if not hum or not desc or hum.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end
	for valueName, propertyName in NAmanage.NAClientCharScaleMap do
		const scale = hum:FindFirstChild(valueName)
		local value
		pcall(function()
			value = tonumber(desc[propertyName])
		end)
		if scale and scale:IsA("NumberValue") and value ~= nil then
			pcall(function()
				scale.Value = value
			end)
		end
	end
end

NAmanage.NAClientCharClearVisualChildren = function(part)
	for _, child in part:GetChildren() do
		if child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") or child:IsA("FaceControls") then
			pcall(function()
				child:Destroy()
			end)
		end
	end
end

NAmanage.NAClientCharCopyVisualChildren = function(sourcePart, targetPart)
	if not sourcePart or not targetPart then
		return
	end
	NAmanage.NAClientCharClearVisualChildren(targetPart)
	for _, child in sourcePart:GetChildren() do
		if child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") or child:IsA("FaceControls") then
			pcall(function()
				child:Clone().Parent = targetPart
			end)
		end
	end
end

NAmanage.NAClientCharacterApplyBody = __NA_SPLIT_LAZY("part-010.lua", 64687, 66110, 0, "NA-split/common/part-010.lua:2049")

NAmanage.NAClientCharIsAppearanceObject = function(inst)
	return inst:IsA("Accessory")
		or inst:IsA("Clothing")
		or inst:IsA("ShirtGraphic")
		or inst:IsA("BodyColors")
		or inst:IsA("CharacterMesh")
end

NAmanage.NAClientCharacterAttachAccessory = __NA_SPLIT_LAZY("part-010.lua", 66374, 67843, 0, "NA-split/common/part-010.lua:2096")

NAmanage.NAClientCharacterApplyAppearanceObjects = function(source, char)
	for _, child in char:GetChildren() do
		if NAmanage.NAClientCharIsAppearanceObject(child) then
			pcall(function()
				child:Destroy()
			end)
		end
	end

	for _, child in source:GetChildren() do
		if child:IsA("Accessory") then
			NAmanage.NAClientCharacterAttachAccessory(child, char)
		elseif NAmanage.NAClientCharIsAppearanceObject(child) then
			pcall(function()
				child:Clone().Parent = char
			end)
		end
	end
end

NAmanage.NAClientCharacterApplySource = __NA_SPLIT_LAZY("part-010.lua", 68407, 69100, 0, "NA-split/common/part-010.lua:2164")

NAmanage.NAClientCharacterDestroyRigLater = function(rig)
	if typeof(rig) ~= "Instance" then
		return
	end
	const delayFn = type(NAmanage._rawTaskDelay) == "function" and NAmanage._rawTaskDelay or task.delay
	delayFn(1.25, function()
		pcall(function()
			rig:Destroy()
		end)
	end)
end

NAmanage.NAClientCharacterApplyDescription = __NA_SPLIT_LAZY("part-010.lua", 69450, 70161, 0, "NA-split/common/part-010.lua:2203")

NAmanage.NAClientCharacterReset = __NA_SPLIT_LAZY("part-010.lua", 70200, 71097, 0, "NA-split/common/part-010.lua:2226")

cmd.add({"inspectoutfit", "outfitinspect"}, {"inspectoutfit <user/player/userid|outfit:id>", "Open a user's saved outfits and inspect a selected outfit"}, __NA_SPLIT_LAZY("part-010.lua", 71257, 76229, 0, "NA-split/common/part-010.lua:2251"), true)

cmd.add({"avatarpreview", "apreview", "clientavatar"}, {"avatarpreview <me/player/userId/outfitId>", "Creates a client-only avatar preview rig"}, __NA_SPLIT_LAZY("part-010.lua", 76387, 77357, 0, "NA-split/common/part-010.lua:2419"), true)

cmd.add({"char"}, {"char <me/player/userId> | char outfit <outfitId>", "Transforms your client character to a user's avatar appearance"}, __NA_SPLIT_LAZY("part-010.lua", 77507, 78194, 0, "NA-split/common/part-010.lua:2456"), true)

cmd.add({"unchar", "resetchar", "charreset"}, {"unchar (resetchar, charreset)", "Restores your appearance"}, function()
	local ok, err = NAmanage.NAClientCharacterReset()
	if ok then
		DebugNotif("Character appearance restored.")
	else
		DoNotif("Char reset failed: "..tostring(err))
	end
end)

cmd.add({"clearavatarpreview", "unavatarpreview", "capreview"}, {"clearavatarpreview", "Removes the client-only avatar preview rig"}, function()
	NAmanage.NAClientClearPreview()
	DebugNotif("Client avatar preview cleared.")
end)

cmd.add({"waypoints", "wp"},{"waypoints","Open the waypoints menu"},function()
	NAgui.waypointers()
end)

cmd.add({"binders", "binds"},{"binders","Open the event binder menu"},function()
	NAgui.eventbinders()
end)

NAmanage.waypointNameFromArgs=function(...)
	const args = {...}
	const parts = {}
	for i = 1, #args do
		const part = tostring(args[i] or "")
		if part ~= "" then
			Insert(parts, part)
		end
	end
	return (Concat(parts, " "):match("^%s*(.-)%s*$"))
end

NAmanage.WaypointTrim = NAmanage.WaypointTrim or function(text)
	return tostring(text or ""):match("^%s*(.-)%s*$") or ""
end

NAmanage.WaypointParseCoordinates = NAmanage.WaypointParseCoordinates or function(...)
	local raw = NAmanage.WaypointTrim(Concat({...}, " "))
	if raw == "" then
		return nil
	end
	raw = raw:gsub("Vector3%.new", " "):gsub("CFrame%.new", " ")
	raw = raw:gsub("[,%(%){%}%[%]]", " ")
	const nums = {}
	for numText in raw:gmatch("[-+]?%d*%.?%d+") do
		const num = tonumber(numText)
		if num then
			nums[#nums + 1] = num
			if #nums >= 3 then
				break
			end
		end
	end
	if #nums < 3 then
		return nil
	end
	return nums[1], nums[2], nums[3]
end

NAmanage.WaypointFormatNumber = NAmanage.WaypointFormatNumber or function(value)
	local text = Format("%.3f", tonumber(value) or 0)
	text = text:gsub("0+$", ""):gsub("%.$", "")
	if text == "-0" then
		text = "0"
	end
	return text
end

NAmanage.WaypointFormatCFramePosition = NAmanage.WaypointFormatCFramePosition or function(cf)
	if typeof(cf) ~= "CFrame" then
		return ""
	end
	const pos = cf.Position
	return NAmanage.WaypointFormatNumber(pos.X)..", "..NAmanage.WaypointFormatNumber(pos.Y)..", "..NAmanage.WaypointFormatNumber(pos.Z)
end

NAmanage.WaypointEntryToCFrame = NAmanage.WaypointEntryToCFrame or __NA_SPLIT_LAZY("part-010.lua", 80553, 81511, 0, "NA-split/common/part-010.lua:2562")

NAmanage.WaypointCFrameWithPosition = NAmanage.WaypointCFrameWithPosition or function(x, y, z, baseCf)
	x, y, z = tonumber(x), tonumber(y), tonumber(z)
	if not (x and y and z) then
		return nil
	end
	if typeof(baseCf) == "CFrame" then
		const comps = { baseCf:GetComponents() }
		return CFrame.new(x, y, z, comps[4], comps[5], comps[6], comps[7], comps[8], comps[9], comps[10], comps[11], comps[12])
	end
	return CFrame.new(x, y, z)
end

NAmanage.WaypointMakeEntry = NAmanage.WaypointMakeEntry or function(cf)
	if typeof(cf) ~= "CFrame" then
		return nil
	end
	const pos = cf.Position
	return {
		Components = { cf:GetComponents() };
		Position = {
			X = pos.X;
			Y = pos.Y;
			Z = pos.Z;
		};
	}
end

NAmanage.WaypointGetCurrentCFrame = NAmanage.WaypointGetCurrentCFrame or function()
	local char = getChar() or (LocalPlayer and LocalPlayer.Character)
	if not char and LocalPlayer then
		char = LocalPlayer.CharacterAdded:Wait()
	end
	const root = char and getRoot(char)
	if char then
		return (root and NAmanage.UG_clientCFrame(root)) or char:GetPivot()
	end
	return nil
end

NAmanage.WaypointNameAndCoordinatesFromArgs = NAmanage.WaypointNameAndCoordinatesFromArgs or __NA_SPLIT_LAZY("part-010.lua", 82728, 84065, 0, "NA-split/common/part-010.lua:2637")

NAmanage.WaypointSet = NAmanage.WaypointSet or function(name, cf, sourceText)
	name = NAmanage.waypointNameFromArgs(name)
	if not name or name == "" then
		DoNotif("Waypoint name cannot be empty.", 3)
		return false
	end
	if typeof(cf) ~= "CFrame" then
		DoNotif("Waypoint coordinates are invalid.", 3)
		return false
	end
	Waypoints[name] = NAmanage.WaypointMakeEntry(cf)
	NAmanage.SaveWaypoints()
	NAmanage.UpdateWaypointList()
	DebugNotif(("Waypoint '%s' set%s."):format(name, sourceText and (" "..sourceText) or ""))
	return true
end

NAmanage.WaypointSetFromUI = NAmanage.WaypointSetFromUI or __NA_SPLIT_LAZY("part-010.lua", 84685, 85491, 0, "NA-split/common/part-010.lua:2699")

NAmanage.WaypointFillCurrentUI = NAmanage.WaypointFillCurrentUI or function()
	const coordBox = NAUIMANAGER and NAUIMANAGER.WaypointCoordBox
	const cf = NAmanage.WaypointGetCurrentCFrame()
	if not cf then
		return DoNotif("Unable to get your character's position.", 3)
	end
	if coordBox then
		coordBox.Text = NAmanage.WaypointFormatCFramePosition(cf)
	end
	DebugNotif("Current coordinates filled.", 2)
end

NAmanage.WaypointOpenCoordinateEditor = NAmanage.WaypointOpenCoordinateEditor or __NA_SPLIT_LAZY("part-010.lua", 85997, 87096, 0, "NA-split/common/part-010.lua:2731")

NAmanage.WaypointESPGetState = NAmanage.WaypointESPGetState or function()
	if type(NAStuff.WaypointESPState) ~= "table" then
		NAStuff.WaypointESPState = {
			enabled = false;
			markerFolder = nil;
			visualFolder = nil;
			distanceConn = nil;
			visuals = {};
		}
	end
	const state = NAStuff.WaypointESPState
	if type(state.visuals) ~= "table" then
		state.visuals = {}
	end
	return state
end

NAmanage.WaypointESPGetColor = NAmanage.WaypointESPGetColor or function()
	const color = NAStuff.WaypointESP_Color
	if typeof(color) == "Color3" then
		return color
	end
	return Color3.fromRGB(75, 155, 255)
end

NAmanage.WaypointESPGetMaxDistance = NAmanage.WaypointESPGetMaxDistance or function()
	const dist = tonumber(NAStuff.WaypointESP_MaxDistance) or 100000
	if dist <= 0 then
		return 100000
	end
	return math.clamp(dist, 50, 100000)
end

NAmanage.WaypointESPGetIconSize = NAmanage.WaypointESPGetIconSize or function()
	return math.clamp(math.floor((tonumber(NAStuff.WaypointESP_IconSize) or 42) + 0.5), 16, 96)
end

NAmanage.WaypointESPGetTextSize = NAmanage.WaypointESPGetTextSize or function()
	return math.clamp(math.floor((tonumber(NAStuff.WaypointESP_TextSize) or 18) + 0.5), 10, 48)
end

NAmanage.WaypointESPGetRootPosition = NAmanage.WaypointESPGetRootPosition or __NA_SPLIT_LAZY("part-010.lua", 88417, 89414, 0, "NA-split/common/part-010.lua:2803")

NAmanage.WaypointESPBuildLabelText = NAmanage.WaypointESPBuildLabelText or __NA_SPLIT_LAZY("part-010.lua", 89494, 90055, 0, "NA-split/common/part-010.lua:2838")

NAmanage.WaypointESPUpdateDistanceLabels = NAmanage.WaypointESPUpdateDistanceLabels or __NA_SPLIT_LAZY("part-010.lua", 90147, 91114, 0, "NA-split/common/part-010.lua:2855")

NAmanage.WaypointESPStartDistanceLoop = NAmanage.WaypointESPStartDistanceLoop or __NA_SPLIT_LAZY("part-010.lua", 91200, 91910, 0, "NA-split/common/part-010.lua:2885")

NAmanage.WaypointESPGetIconFont = NAmanage.WaypointESPGetIconFont or function()
	const path = BUILDER_ICON_FONT_PATH or "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
	if Font and type(Font.new) == "function" then
		local ok, font = pcall(Font.new, path, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
		if ok and font then
			return font
		end
	end
	return nil
end

NAmanage.WaypointESPApplyLabelFont = NAmanage.WaypointESPApplyLabelFont or function(label, bold)
	if typeof(label) ~= "Instance" then
		return
	end
	if Font and type(Font.new) == "function" then
		local ok, font = pcall(Font.new, "rbxasset://fonts/families/BuilderSans.json", bold and Enum.FontWeight.Bold or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
		if ok and font then
			pcall(function()
				label.FontFace = font
			end)
			return
		end
	end
	pcall(function()
		label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
	end)
end

NAmanage.WaypointESPSessionName = NAmanage.WaypointESPSessionName or __NA_SPLIT_LAZY("part-010.lua", 92963, 93578, 0, "NA-split/common/part-010.lua:2939")

NAmanage.WaypointESPSetSessionName = NAmanage.WaypointESPSetSessionName or function(inst, key)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	const name = NAmanage.WaypointESPSessionName(key)
	if type(name) == "string" and name ~= "" then
		pcall(function()
			inst.Name = name
		end)
	end
	return name
end

NAmanage.WaypointESPDestroy = NAmanage.WaypointESPDestroy or __NA_SPLIT_LAZY("part-010.lua", 93973, 95042, 0, "NA-split/common/part-010.lua:2969")

NAmanage.WaypointESPGetMarkerFolder = NAmanage.WaypointESPGetMarkerFolder or function()
	const state = NAmanage.WaypointESPGetState()
	if typeof(state.markerFolder) == "Instance" and state.markerFolder.Parent then
		return state.markerFolder
	end
	const folder = Instance.new("Folder")
	NAmanage.WaypointESPSetSessionName(folder, "MarkerFolder")
	folder.Parent = Services.Workspace
	state.markerFolder = folder
	return folder
end

NAmanage.WaypointESPGetVisualFolder = NAmanage.WaypointESPGetVisualFolder or __NA_SPLIT_LAZY("part-010.lua", 95567, 96553, 0, "NA-split/common/part-010.lua:3025")

NAmanage.WaypointESPStoreVisual = NAmanage.WaypointESPStoreVisual or __NA_SPLIT_LAZY("part-010.lua", 96627, 97233, 0, "NA-split/common/part-010.lua:3055")

NAmanage.WaypointESPCreateVisual = NAmanage.WaypointESPCreateVisual or __NA_SPLIT_LAZY("part-010.lua", 97309, 103043, 0, "NA-split/common/part-010.lua:3077")

NAmanage.WaypointESPRefresh = NAmanage.WaypointESPRefresh or __NA_SPLIT_LAZY("part-010.lua", 103109, 104140, 0, "NA-split/common/part-010.lua:3228")

NAmanage.WaypointESPApplyOptions = NAmanage.WaypointESPApplyOptions or function()
	const state = NAmanage.WaypointESPGetState()
	if state.enabled == true then
		NAmanage.WaypointESPRefresh(true)
	end
end

NAmanage.WaypointESPSetEnabled = NAmanage.WaypointESPSetEnabled or __NA_SPLIT_LAZY("part-010.lua", 104424, 105052, 0, "NA-split/common/part-010.lua:3273")

cmd.add({"showwaypoints", "showwp", "showwps", "waypointesp", "wpesp"}, {"showwaypoints", "Show saved waypoint ESP markers for this place"}, function()
	NAmanage.WaypointESPSetEnabled(true)
end, true)

cmd.add({"hidewaypoints", "hidewp", "hidewps", "unshowwaypoints", "unwpesp"}, {"hidewaypoints", "Hide saved waypoint ESP markers"}, function()
	NAmanage.WaypointESPSetEnabled(false)
end)

NAmanage.WaypointPathGetState = __NA_SPLIT_LAZY("part-010.lua", 105487, 106156, 0, "NA-split/common/part-010.lua:3301")

NAmanage.WaypointPathSessionName = NAmanage.WaypointPathSessionName or __NA_SPLIT_LAZY("part-010.lua", 106232, 106848, 0, "NA-split/common/part-010.lua:3332")

NAmanage.WaypointPathSetSessionName = NAmanage.WaypointPathSetSessionName or function(inst, key)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	const name = NAmanage.WaypointPathSessionName(key)
	if type(name) == "string" and name ~= "" then
		pcall(function()
			inst.Name = name
		end)
	end
	return name
end

NAmanage.WaypointPathDestroy = __NA_SPLIT_LAZY("part-010.lua", 107216, 108468, 0, "NA-split/common/part-010.lua:3362")

NAmanage.WaypointPathSyncUI = NAmanage.WaypointPathSyncUI or function()
	if type(NAmanage.UpdateWaypointList) ~= "function" then
		return
	end
	Defer(function()
		if type(NAmanage.UpdateWaypointList) == "function" then
			pcall(NAmanage.UpdateWaypointList)
		end
	end)
end

NAmanage.WaypointPathStop = __NA_SPLIT_LAZY("part-010.lua", 108786, 109372, 0, "NA-split/common/part-010.lua:3424")

NAmanage.WaypointPathGetMarkerFolder = NAmanage.WaypointPathGetMarkerFolder or function()
	const state = NAmanage.WaypointPathGetState()
	if typeof(state.markerFolder) == "Instance" and state.markerFolder.Parent then
		return state.markerFolder
	end
	const folder = Instance.new("Folder")
	NAmanage.WaypointPathSetSessionName(folder, "MarkerFolder")
	folder.Parent = Services.Workspace
	state.markerFolder = folder
	return folder
end

NAmanage.WaypointPathGetVisualFolder = NAmanage.WaypointPathGetVisualFolder or __NA_SPLIT_LAZY("part-010.lua", 109903, 110891, 0, "NA-split/common/part-010.lua:3455")

NAmanage.WaypointPathStoreVisual = NAmanage.WaypointPathStoreVisual or __NA_SPLIT_LAZY("part-010.lua", 110967, 111576, 0, "NA-split/common/part-010.lua:3485")

NAmanage.WaypointPathGetRoot = NAmanage.WaypointPathGetRoot or __NA_SPLIT_LAZY("part-010.lua", 111644, 112238, 0, "NA-split/common/part-010.lua:3507")

NAStuff.WaypointPathRevision = "cframe-walk-v4"
NAStuff.WaypointPathMoveStepRate = 1 / 60
NAStuff.WaypointPathMoveMaxSteps = 4
NAStuff.WaypointPathReachRadius = 1.25

NAmanage.WaypointPathGetClientCFrame = function(root)
	if type(NAmanage.UG_clientCFrame) == "function" then
		local ok, cf = pcall(NAmanage.UG_clientCFrame, root)
		if ok and typeof(cf) == "CFrame" then
			return cf
		end
	end
	if root and root:IsA("BasePart") then
		local ok, cf = pcall(function()
			return root.CFrame
		end)
		if ok and typeof(cf) == "CFrame" then
			return cf
		end
	end
	return nil
end

NAmanage.WaypointPathGetClientPosition = function(root)
	const cf = NAmanage.WaypointPathGetClientCFrame(root)
	return typeof(cf) == "CFrame" and cf.Position or nil
end

NAmanage.WaypointPathGetSpeed = function(hum)
	if NAStuff.SafeSpeedMethod ~= false and type(NAmanage.GetVelocityWalkSpeedValue) == "function" then
		local ok, value = pcall(NAmanage.GetVelocityWalkSpeedValue)
		if ok and tonumber(value) ~= nil then
			return math.max(tonumber(value), 0)
		end
	end

	local speed = nil
	if hum then
		speed = tonumber(NAlib.isProperty(hum, "WalkSpeed"))
		if speed == nil then
			pcall(function()
				speed = tonumber(hum.WalkSpeed)
			end)
		end
	end
	return math.max(speed or 16, 0)
end

NAmanage.WaypointPathGetMoveTarget = function(_, logicalTarget, exactTarget)
	if typeof(exactTarget) == "Vector3" then
		return exactTarget
	end
	if typeof(logicalTarget) ~= "Vector3" then
		return nil
	end
	const state = NAmanage.WaypointPathGetState()
	return logicalTarget + Vector3.new(0, tonumber(state.pathHeightOffset) or 0, 0)
end

NAmanage.WaypointPathBuildStepCFrame = __NA_SPLIT_LAZY("part-010.lua", 113951, 114687, 0, "NA-split/common/part-010.lua:3591")

NAmanage.WaypointPathBrakePlanarVelocity = function(root)
	if not (root and root.Parent and root:IsA("BasePart")) then
		return
	end
	const velocity = NAlib.isProperty(root, "AssemblyLinearVelocity") or root.Velocity
	if typeof(velocity) ~= "Vector3" then
		return
	end
	const stopped = Vector3.new(0, velocity.Y, 0)
	if stopped ~= velocity then
		if not NAlib.setProperty(root, "AssemblyLinearVelocity", stopped) then
			root.Velocity = stopped
		end
	end
end

NAmanage.WaypointPathResolve = NAmanage.WaypointPathResolve or function(rawName)
	const name = NAmanage.waypointNameFromArgs(rawName)
	if not name or name == "" then
		return nil, nil, "Usage: pathfindwaypoint <name...>"
	end
	const entry = Waypoints[name]
	if not entry then
		return name, nil, ("No such waypoint '%s'."):format(name)
	end
	const cf = NAmanage.WaypointEntryToCFrame(entry)
	if typeof(cf) ~= "CFrame" then
		return name, nil, ("Waypoint '%s' is invalid."):format(name)
	end
	return name, cf, nil
end

NAmanage.WaypointPathCompute = __NA_SPLIT_LAZY("part-010.lua", 115735, 116950, 0, "NA-split/common/part-010.lua:3641")

NAmanage.WaypointPathCreateVisual = NAmanage.WaypointPathCreateVisual or __NA_SPLIT_LAZY("part-010.lua", 117028, 119906, 0, "NA-split/common/part-010.lua:3676")

NAmanage.WaypointPathApplyTextVisibility = NAmanage.WaypointPathApplyTextVisibility or function()
	const state = NAmanage.WaypointPathGetState()
	const showText = NAStuff.WaypointPath_ShowText == true
	if type(state.visuals) ~= "table" then
		return
	end
	for _, visual in state.visuals do
		if type(visual) == "table" and typeof(visual.billboard) == "Instance" then
			pcall(function()
				visual.billboard.Enabled = showText
			end)
		end
	end
end

NAmanage.WaypointPathDraw = NAmanage.WaypointPathDraw or __NA_SPLIT_LAZY("part-010.lua", 120434, 121098, 0, "NA-split/common/part-010.lua:3775")

NAmanage.WaypointPathRedraw = NAmanage.WaypointPathRedraw or function()
	const state = NAmanage.WaypointPathGetState()
	if state.enabled == true and type(state.lastWaypoints) == "table" then
		return NAmanage.WaypointPathDraw(state.lastName or "Waypoint", state.lastWaypoints)
	end
	return 0
end

NAmanage.WaypointPathShow = NAmanage.WaypointPathShow or __NA_SPLIT_LAZY("part-010.lua", 121465, 122207, 0, "NA-split/common/part-010.lua:3811")

NAmanage.WaypointPathCFrameMoveTo = __NA_SPLIT_LAZY("part-010.lua", 122248, 125955, 0, "NA-split/common/part-010.lua:3833")

NAmanage.WaypointPathNormalizeMode = NAmanage.WaypointPathNormalizeMode or function(mode)
	const m = Lower(tostring(mode or "walk"))
	if m == "walking" or m == "cframe" or m == "cframewalk" or m == "cframe-walk" then
		return "walk"
	elseif m == "tp" or m == "instant" then
		return "teleport"
	elseif m == "tw" then
		return "tween"
	end
	if m == "tween" or m == "teleport" or m == "walk" then
		return m
	end
	return "walk"
end

NAmanage.WaypointPathModeTitle = NAmanage.WaypointPathModeTitle or function(mode)
	mode = NAmanage.WaypointPathNormalizeMode(mode)
	if mode == "tween" then
		return "Tween"
	elseif mode == "teleport" then
		return "Teleport"
	end
	return "Walking"
end

NAmanage.WaypointPathSetRootCFrame = NAmanage.WaypointPathSetRootCFrame or function(root, cf)
	if not (root and root.Parent and typeof(cf) == "CFrame") then
		return false
	end
	if type(NAmanage.UG_setRootCFrame) == "function" then
		local ok, result = pcall(NAmanage.UG_setRootCFrame, root, cf)
		if ok and result ~= false then
			return true
		end
	end
	return pcall(function()
		root.CFrame = cf
	end)
end

NAmanage.WaypointPathTeleportMoveTo = __NA_SPLIT_LAZY("part-010.lua", 127132, 128401, 0, "NA-split/common/part-010.lua:3988")

NAmanage.WaypointPathTweenMoveTo = __NA_SPLIT_LAZY("part-010.lua", 128441, 131296, 0, "NA-split/common/part-010.lua:4020")

NAmanage.WaypointPathMoveTo = function(hum, position, token, timeoutSeconds, exactTarget, mode)
	mode = NAmanage.WaypointPathNormalizeMode(mode)
	if mode == "tween" then
		return NAmanage.WaypointPathTweenMoveTo(hum, position, token, timeoutSeconds, exactTarget)
	elseif mode == "teleport" then
		return NAmanage.WaypointPathTeleportMoveTo(hum, position, token, timeoutSeconds, exactTarget)
	end
	return NAmanage.WaypointPathCFrameMoveTo(hum, position, token, timeoutSeconds, exactTarget)
end

NAmanage.WaypointPathFollow = __NA_SPLIT_LAZY("part-010.lua", 131835, 135754, 0, "NA-split/common/part-010.lua:4100")

NAmanage.WaypointPathLoopStart = NAmanage.WaypointPathLoopStart or __NA_SPLIT_LAZY("part-010.lua", 135826, 138383, 0, "NA-split/common/part-010.lua:4218")

NAmanage.WaypointPathLoopStop = NAmanage.WaypointPathLoopStop or function(silent)
	const state = NAmanage.WaypointPathGetState()
	const wasLooping = state.looping == true
	if wasLooping then
		NAmanage.WaypointPathStop(true)
	end
	if silent ~= true then
		DebugNotif(wasLooping and "Loop path stopped." or "No loop path is active.", 2)
	end
	return wasLooping
end

NAmanage.WaypointPathToggle = NAmanage.WaypointPathToggle or function(rawName)
	const name = NAmanage.waypointNameFromArgs(rawName)
	if not name or name == "" then
		DoNotif("Usage: pathfindwaypoint <name...>", 3)
		return
	end
	const state = NAmanage.WaypointPathGetState()
	if (state.following == true and state.followTarget == name)
		or (state.looping == true and state.loopTarget == name) then
		NAmanage.WaypointPathStop(false)
		return
	end
	NAmanage.WaypointPathFollow(name)
end

NAmanage.WaypointPathIsModeToken = NAmanage.WaypointPathIsModeToken or function(value)
	const raw = Lower(tostring(value or ""))
	return raw == "tween" or raw == "tw" or raw == "teleport" or raw == "tp" or raw == "instant"
		or raw == "walk" or raw == "walking" or raw == "cframe" or raw == "cframewalk" or raw == "cframe-walk"
end

NAmanage.WaypointPathParseLoopArgs = NAmanage.WaypointPathParseLoopArgs or function(...)
	const args = {...}
	local mode = nil
	if #args > 0 and NAmanage.WaypointPathIsModeToken(args[1]) then
		mode = NAmanage.WaypointPathNormalizeMode(args[1])
		table.remove(args, 1)
	end
	if #args > 0 and NAmanage.WaypointPathIsModeToken(args[#args]) then
		mode = NAmanage.WaypointPathNormalizeMode(args[#args])
		table.remove(args, #args)
	end
	return NAmanage.waypointNameFromArgs(unpack(args)), mode
end

NAmanage.WaypointPathPromptLoopMode = NAmanage.WaypointPathPromptLoopMode or __NA_SPLIT_LAZY("part-010.lua", 140194, 140725, 0, "NA-split/common/part-010.lua:4338")

cmd.add({"showpathwaypoint", "showpathwp", "pathwaypoint", "pathwp", "showwppath"}, {"showpathwaypoint <name...>", "Show PathfindingService route nodes to a saved waypoint"}, function(...)
	const name = NAmanage.waypointNameFromArgs(...)
	if not name or name == "" then
		DoNotif("Usage: showpathwaypoint <name...>", 3)
		return
	end
	NAmanage.WaypointPathShow(name)
end, true)

cmd.add({"hidepathwaypoint", "hidepathwp", "unpathwaypoint", "unpathwp", "stoppathwaypoint", "stoppathwp"}, {"hidepathwaypoint", "Hide waypoint path route nodes and stop waypoint pathfinding"}, function()
	NAmanage.WaypointPathStop(false)
end)

cmd.add({"pathfindwaypoint", "pathfindwp", "pfwaypoint", "pfwp"}, {"pathfindwaypoint <name...>", "Pathfind to a saved waypoint and show the route nodes"}, function(...)
	const name = NAmanage.waypointNameFromArgs(...)
	if not name or name == "" then
		DoNotif("Usage: pathfindwaypoint <name...>", 3)
		return
	end
	NAmanage.WaypointPathFollow(name)
end, true)

cmd.add({"looppath", "looppathwaypoint", "loopwaypoint", "loopwp"}, {"looppath [tween|teleport|walk] <waypoint name...>", "Continuously path to a saved waypoint after death or respawn"}, function(...)
	local name, mode = NAmanage.WaypointPathParseLoopArgs(...)
	if not name or name == "" then
		DoNotif("Usage: looppath [tween|teleport|walk] <waypoint name...>", 3)
		return
	end
	if mode then
		NAmanage.WaypointPathLoopStart(name, mode)
	else
		NAmanage.WaypointPathPromptLoopMode(name)
	end
end, true)

cmd.add({"looptweenpath", "looptweenwp", "tweenlooppath"}, {"looptweenpath <waypoint name...>", "Loop path to a waypoint using tween movement"}, function(...)
	const name = NAmanage.waypointNameFromArgs(...)
	if not name or name == "" then
		DoNotif("Usage: looptweenpath <waypoint name...>", 3)
		return
	end
	NAmanage.WaypointPathLoopStart(name, "tween")
end, true)

cmd.add({"loopteleportpath", "looptppath", "looptpwp", "tplooppath"}, {"loopteleportpath <waypoint name...>", "Loop path to a waypoint by teleporting between route nodes"}, function(...)
	const name = NAmanage.waypointNameFromArgs(...)
	if not name or name == "" then
		DoNotif("Usage: loopteleportpath <waypoint name...>", 3)
		return
	end
	NAmanage.WaypointPathLoopStart(name, "teleport")
end, true)

cmd.add({"loopwalkpath", "loopwalkwp", "walklooppath"}, {"loopwalkpath <waypoint name...>", "Loop path to a waypoint using walking movement"}, function(...)
	const name = NAmanage.waypointNameFromArgs(...)
	if not name or name == "" then
		DoNotif("Usage: loopwalkpath <waypoint name...>", 3)
		return
	end
	NAmanage.WaypointPathLoopStart(name, "walk")
end, true)

cmd.add({"unlooppath", "stoplooppath", "nolooppath", "unloopwp"}, {"unlooppath", "Stop persistent waypoint pathfinding"}, function()
	NAmanage.WaypointPathLoopStop(false)
end)

cmd.add({"looppathtweenspeed", "looppathspeed", "pathloopspeed"}, {"looppathtweenspeed <speed>", "Set loop path tween speed in studs per second"}, function(speed)
	const rawValue = tonumber(speed)
	if not rawValue then
		DoNotif("Usage: looppathtweenspeed <1-500>", 3)
		return
	end
	const value = math.clamp(rawValue, 1, 500)
	NAStuff.WaypointPath_TweenSpeed = value
	if type(NAmanage.SaveESPSettings) == "function" then
		pcall(NAmanage.SaveESPSettings)
	end
	DebugNotif(("Loop path tween speed set to %s studs/s."):format(tostring(value)), 2)
end, true)

cmd.add({"looppathteleportdelay", "looppathtpdelay", "pathloopdelay"}, {"looppathteleportdelay <seconds>", "Set loop path teleport delay between route nodes"}, function(delay)
	const rawValue = tonumber(delay)
	if not rawValue then
		DoNotif("Usage: looppathteleportdelay <0-10>", 3)
		return
	end
	const value = math.clamp(rawValue, 0, 10)
	NAStuff.WaypointPath_TeleportDelay = value
	if type(NAmanage.SaveESPSettings) == "function" then
		pcall(NAmanage.SaveESPSettings)
	end
	DebugNotif(("Loop path teleport delay set to %s seconds."):format(tostring(value)), 2)
end, true)

cmd.add({"setwaypoint","setwp"},{"setwaypoint <name...> [x y z]", "Store your current position, or create/update with custom coordinates"},__NA_SPLIT_LAZY("part-010.lua", 144904, 145568, 0, "NA-split/common/part-010.lua:4448"),true)

cmd.add({"setwaypointpos","setwppos","waypointpos","wppos","editwaypoint","editwp"},{"setwaypointpos <name...> <x> <y> <z>", "Create or edit a waypoint using custom coordinates"},function(...)
	local name, x, y, z = NAmanage.WaypointNameAndCoordinatesFromArgs(...)
	if not name or name == "" or not (x and y and z) then
		DoNotif("Usage: setwaypointpos <name...> <x> <y> <z>")
		return
	end
	const cf = NAmanage.WaypointCFrameWithPosition(x, y, z, NAmanage.WaypointEntryToCFrame(Waypoints[name]))
	NAmanage.WaypointSet(name, cf, "from custom coordinates")
end,true)

cmd.add({"gotowaypoint","gotowp"},{"gotowaypoint <name...>", "Teleport to a saved waypoint"},__NA_SPLIT_LAZY("part-010.lua", 146249, 147051, 0, "NA-split/common/part-010.lua:4478"),true)

cmd.add({"removewaypoint","removewp","rwp"},{"removewaypoint <name...>", "Remove a saved waypoint"},__NA_SPLIT_LAZY("part-010.lua", 147162, 147826, 0, "NA-split/common/part-010.lua:4509"),true)

debugUI, debugDock, isMinimized = nil, nil, false

cmd.add({"chardebug","cdebug"},{"chardebug (cdebug)","debug your character"},__NA_SPLIT_LAZY("part-010.lua", 147967, 177931, 0, "NA-split/common/part-010.lua:4532"))

cmd.add({"unchardebug","uncdebug"},{"unchardebug (uncdebug)","disable character debug"},function()
	if debugUI then
		debugUI:Destroy()
		debugUI = nil
	end
	if debugDock then
		debugDock:Destroy()
		debugDock = nil
	end
	isMinimized = false
	NAlib.disconnect("CharDebug")
	__lt.cm("RunService", "UnbindFromRenderStep", "CharDebug")
end)

cmd.addRestricted({"naked"}, {"naked", "no clothing gang"}, function()
	for _,clothes in LocalPlayer.Character:GetChildren() do
		if clothes:IsA("Shirt") or clothes:IsA("Pants") or clothes:IsA("ShirtGraphic") then
			clothes:Destroy()
		end
	end
end)

Somersault = {btn=nil, key="x", twopi=math.pi*2, flipping=false}

cmd.add({"somersault", "frontflip"}, {"somersault (frontflip)", "Makes you do a clean front flip"}, __NA_SPLIT_LAZY("part-010.lua", 178718, 181320, 0, "NA-split/common/part-010.lua:5138"), false)

cmd.add({"unsomersault", "unfrontflip"}, {"unsomersault (unfrontflip)", "Disable somersault button and keybind"}, function(...)
	if Somersault.btn then
		Somersault.btn:Destroy()
		Somersault.btn = nil
	end
	NAlib.disconnect("somersault_key")
end, false)

StaffRoles = {"owner", "admin", "staff", "mod", "founder", "manager", "dev", "president", "leader", "supervis", "chairman", "executive", "director", "management", "chairwoman", "chairperson"}

IsStaff = __NA_SPLIT_LAZY("part-010.lua", 181792, 182464, 181808, "NA-split/common/part-010.lua:5237")

groupRole = function(player)
	const info = {Role = "Guest", IsStaff = false}
	local isStaff, role = IsStaff(player)
	if role ~= nil and role ~= "" then
		info.Role = role
	end
	info.IsStaff = isStaff
	return info
end
NAmanage.IsStaff = IsStaff

NAStuff.StaffwatchState = NAStuff.StaffwatchState or {
	markers = {};
	charConnections = {};
	notified = {};
	staffPlayers = {};
}
NAStuff.StaffwatchState.staffPlayers = type(NAStuff.StaffwatchState.staffPlayers) == "table" and NAStuff.StaffwatchState.staffPlayers or {}
if NAStuff.StaffwatchIgnoreLocal == nil then
	NAStuff.StaffwatchIgnoreLocal = true
end
if NAStuff.StaffwatchHighlightEnabled == nil then
	NAStuff.StaffwatchHighlightEnabled = true
end
if NAStuff.StaffwatchOverrideESP == nil then
	NAStuff.StaffwatchOverrideESP = true
end

NAmanage.StaffwatchKey = function(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then
		return nil
	end
	return tostring(player.UserId)
end

NAmanage.StaffwatchMarkerText = function(info)
	local role = type(info) == "table" and tostring(info.Role or "") or ""
	if role == "" or role == "Guest" then
		role = "Staff"
	end
	return "STAFF\n"..role
end

NAmanage.StaffwatchStoreVisual = function(inst, fallback)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	pcall(function()
		NAmanage.SetAttr(inst, "NA_StaffwatchVisual", true)
	end)
	if type(NAmanage.Helper_StoreInstance) == "function" then
		local ok, parent = pcall(NAmanage.Helper_StoreInstance, inst)
		if ok and parent then
			return parent
		end
	end
	if not inst.Parent then
		inst.Parent = fallback or Services.Workspace.CurrentCamera
	end
	return inst.Parent
end

NAmanage.StaffwatchClearMarker = __NA_SPLIT_LAZY("part-010.lua", 184205, 184940, 0, "NA-split/common/part-010.lua:5326")

NAmanage.StaffwatchClearPlayer = __NA_SPLIT_LAZY("part-010.lua", 184978, 186392, 0, "NA-split/common/part-010.lua:5356")

NAmanage.StaffwatchClearAll = __NA_SPLIT_LAZY("part-010.lua", 186427, 186953, 0, "NA-split/common/part-010.lua:5404")

NAmanage.StaffwatchClearHighlights = function()
	const state = NAStuff.StaffwatchState
	if type(state) ~= "table" then
		return
	end
	for _, marker in state.markers or {} do
		if type(marker) == "table" and typeof(marker.highlight) == "Instance" then
			pcall(function()
				marker.highlight:Destroy()
			end)
			marker.highlight = nil
		end
	end
end

NAmanage.StaffwatchRefreshMarkers = function()
	if not (NAStuff.StaffwatchState and NAStuff.StaffwatchState.active) then
		return
	end
	for _, player in Services.Players:GetPlayers() do
		NAmanage.StaffwatchHandlePlayer(player, false)
	end
end

NAmanage.StaffwatchEnsureMarker = __NA_SPLIT_LAZY("part-010.lua", 187613, 192362, 0, "NA-split/common/part-010.lua:5447")

NAmanage.StaffwatchNotify = __NA_SPLIT_LAZY("part-010.lua", 192395, 193078, 0, "NA-split/common/part-010.lua:5586")

NAmanage.StaffwatchHandlePlayer = __NA_SPLIT_LAZY("part-010.lua", 193117, 194168, 0, "NA-split/common/part-010.lua:5606")

NAStuff.RolewatchData = NAStuff.RolewatchData or {Group = 0, Role = "", RoleLower = "", Leave = false}
NAStuff.RolewatchConnection = NAStuff.RolewatchConnection or nil

function NAmanage.joinRolewatchName(...)
	const pieces = {}
	for i = 1, select("#", ...) do
		const part = select(i, ...)
		if type(part) == "string" and part ~= "" then
			pieces[#pieces + 1] = part
		end
	end
	if #pieces == 0 then
		return nil
	end
	const combined = Concat(pieces, " "):match("^%s*(.-)%s*$")
	return combined ~= "" and combined or nil
end

NAmanage.handleRolewatchPlayer = __NA_SPLIT_LAZY("part-010.lua", 194719, 195748, 194758, "NA-split/common/part-010.lua:5657")

function NAmanage.ensureRolewatchListener()
	if NAStuff.RolewatchConnection then
		return
	end
	NAStuff.RolewatchConnection = Services.Players.PlayerAdded:Connect(NAmanage.handleRolewatchPlayer)
end

NAmanage.ensureRolewatchListener()

cmd.add({"rolewatch"}, {"rolewatch <groupId> <role name>", "Notify if someone from a watched group joins with a specific role"}, function(groupIdArg, ...)
	const groupId = tonumber(groupIdArg)
	const roleName = NAmanage.joinRolewatchName(...)
	if not groupId or not roleName then
		DoNotif("Usage: rolewatch <groupId> <role name>", 4, "Rolewatch")
		return
	end
	const data = NAStuff.RolewatchData
	data.Group = groupId
	data.Role = roleName
	data.RoleLower = roleName:lower()
	DoNotif(Format("Watching group %d for role \"%s\".", groupId, roleName), 3, "Rolewatch")
end, true)

cmd.add({"rolewatchstop"}, {"rolewatchstop", "Disable Rolewatch monitoring"}, function()
	const data = NAStuff.RolewatchData
	data.Group = 0
	data.Role = ""
	data.RoleLower = ""
	data.Leave = false
	DoNotif("Rolewatch disabled.", 3, "Rolewatch")
end)

cmd.add({"rolewatchleave", "unrolewatch"}, {"rolewatchleave (unrolewatch)", "Toggle leaving the server if the watched role joins"}, function()
	const data = NAStuff.RolewatchData
	data.Leave = not data.Leave
	const stateText = data.Leave and "Leave enabled. You will leave if the watched role joins." or "Leave disabled."
	DoNotif(stateText, 3, "Rolewatch")
end)

cmd.add({"joingroup", "groupjoin"}, {"joingroup [groupId] (groupjoin)", "Open the Pedoblox join prompt for a group"}, __NA_SPLIT_LAZY("part-010.lua", 197341, 198417, 0, "NA-split/common/part-010.lua:5733"))

cmd.add({"trackstaff", "staffwatch"}, {"trackstaff (staffwatch)", "Track, highlight, and notify when a staff member joins the server"}, __NA_SPLIT_LAZY("part-010.lua", 198559, 200067, 0, "NA-split/common/part-010.lua:5770"))

cmd.add({"stoptrackstaff", "untrackstaff", "unstaffwatch"}, {"stoptrackstaff (untrackstaff, unstaffwatch)", "Stop tracking staff members"}, function()
	NAmanage.StaffwatchClearAll()
	DoNotif("Tracking disabled", 3, "Staffwatch")
end)

NAStuff.AntiStaffState = NAStuff.AntiStaffState or {
	active = false;
	mode = "serverhop";
	triggered = false;
	token = 0;
}

NAmanage.AntiStaffNormalizeMode = function(mode)
	const normalized = Lower(tostring(mode or "")):gsub("[%s_%-%+]+", "")
	if normalized == "" or normalized == "serverhop" or normalized == "hop" or normalized == "shop" or normalized == "advanced" or normalized == "advancedserverhop" then
		return "serverhop"
	end
	if normalized == "leave" or normalized == "exit" or normalized == "shutdown" then
		return "leave"
	end
	return nil
end

NAmanage.AntiStaffStop = function()
	NAlib.disconnect("antiStaffNotifier")
	local state = NAStuff.AntiStaffState
	if type(state) ~= "table" then
		state = { active = false; mode = "serverhop"; triggered = false; token = 0; }
		NAStuff.AntiStaffState = state
	end
	state.active = false
	state.triggered = false
	state.token = (tonumber(state.token) or 0) + 1
end

NAmanage.AntiStaffAct = __NA_SPLIT_LAZY("part-010.lua", 201291, 202967, 0, "NA-split/common/part-010.lua:5847")

NAmanage.AntiStaffHandlePlayer = function(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or not player.Parent then
		return false
	end
	if player == LocalPlayer and NAStuff.StaffwatchIgnoreLocal ~= false then
		return false
	end
	local ok, info = pcall(groupRole, player)
	if not ok or type(info) ~= "table" or info.IsStaff ~= true then
		return false
	end
	return NAmanage.AntiStaffAct(player, info)
end

NAmanage.AntiStaffStart = __NA_SPLIT_LAZY("part-010.lua", 203440, 204907, 0, "NA-split/common/part-010.lua:5916")

cmd.add({"antistaff", "staffescape", "staffavoid"}, {"antistaff [leave/serverhop] (staffescape, staffavoid)", "Automatically leave or advanced-serverhop when staff is detected"}, function(mode)
	NAmanage.AntiStaffStart(mode)
end)

cmd.add({"unantistaff", "unstaffescape", "unstaffavoid"}, {"unantistaff (unstaffescape, unstaffavoid)", "Disable automatic staff avoidance"}, function()
	NAmanage.AntiStaffStop()
	DoNotif("Disabled", 3, "Anti Staff")
end)

NAStuff.Rewind = NAStuff.Rewind or {
	Enabled = false;
	Key = Enum.KeyCode.R;
	Seconds = 120;
	Speed = 1;
	History = {};
	IsRewinding = false;
	LastCharacter = nil;
	AnimateOriginalDisabled = nil;
	MobileActive = false;
	MobileGui = nil;
	MobileButton = nil;
}

NAmanage.RewindState = __NA_SPLIT_LAZY("part-010.lua", 205674, 206345, 0, "NA-split/common/part-010.lua:5988")

NAmanage.RewindSyncMobileButton = function()
	const state = NAmanage.RewindState()
	const button = state.MobileButton
	if typeof(button) ~= "Instance" or not button.Parent then
		return
	end
	const active = state.MobileActive == true
	button.Text = active and "STOP" or "REW"
	button.BackgroundColor3 = active and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(30, 30, 30)
end

NAmanage.RewindSetMobileActive = function(active)
	const state = NAmanage.RewindState()
	state.MobileActive = active == true and state.Enabled == true
	NAmanage.RewindSyncMobileButton()
end

NAmanage.RewindDestroyMobileButton = function()
	const state = NAmanage.RewindState()
	state.MobileActive = false
	if typeof(state.MobileGui) == "Instance" then
		pcall(function()
			state.MobileGui:Destroy()
		end)
	end
	state.MobileGui = nil
	state.MobileButton = nil
end
