NAmanage.safeReadJsonFileWithRecovery=NAmanage.safeReadJsonFileWithRecovery or __NA_SPLIT_LAZY("part-003.lua", 80, 1818, 0, "NA-split/common/part-003.lua:1")

NAmanage.safeWriteJsonFileWithRecovery=NAmanage.safeWriteJsonFileWithRecovery or __NA_SPLIT_LAZY("part-003.lua", 1904, 4626, 0, "NA-split/common/part-003.lua:40")

NAmanage.getNAImageFileName = NAmanage.getNAImageFileName or function(keyOrFile)
	if type(keyOrFile) ~= "string" or keyOrFile == "" then
		return nil
	end
	if type(NAImageAssets) == "table" and type(NAImageAssets[keyOrFile]) == "string" then
		return NAImageAssets[keyOrFile]
	end
	return keyOrFile
end

NAmanage.getNAImageAssetSourceUrl = NAmanage.getNAImageAssetSourceUrl or function(keyOrFile)
	const fileName = NAmanage.getNAImageFileName(keyOrFile)
	if type(fileName) ~= "string" or fileName == "" then
		return nil
	end
	return "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAimages/"..fileName
end

NAmanage.getNAImageAssetCandidatePaths = NAmanage.getNAImageAssetCandidatePaths or function(keyOrFile)
	const fileName = NAmanage.getNAImageFileName(keyOrFile)
	if type(fileName) ~= "string" or fileName == "" then
		return {}
	end
	if not (NAfiles and type(NAfiles.NAASSETSFILEPATH) == "string" and NAfiles.NAASSETSFILEPATH ~= "") then
		return {}
	end
	return { NAfiles.NAASSETSFILEPATH.."/"..fileName }
end

NAmanage.getNAImageAssetPath = NAmanage.getNAImageAssetPath or function(keyOrFile, opts)
	opts = type(opts) == "table" and opts or {}
	const candidates = NAmanage.getNAImageAssetCandidatePaths(keyOrFile)
	if #candidates == 0 then
		return nil
	end
	if opts.preferredOnly or type(isfile) ~= "function" then
		return candidates[1]
	end
	for _, path in candidates do
		local okEx, exists = pcall(isfile, path)
		if okEx and exists then
			return path
		end
	end
	return candidates[1]
end

NAmanage.getNAImageAsset = NAmanage.getNAImageAsset or function(keyOrFile, fallback)
	if type(getcustomasset) ~= "function" then
		return fallback
	end
	const candidates = NAmanage.getNAImageAssetCandidatePaths(keyOrFile)
	for _, path in candidates do
		local okAsset, asset = pcall(getcustomasset, path)
		if okAsset and type(asset) == "string" and asset ~= "" then
			return asset
		end
	end
	return fallback
end

NAmanage.initUIEditors=__NA_SPLIT_LAZY("part-003.lua", 6648, 112132, 0, "NA-split/common/part-003.lua:154")

NAScale = 1
NAUIScale = 1
NA_UI_SCALE_MIN = 0.5
NA_UI_SCALE_MAX = 2.5

NAmanage.ClampUIScale = function(value, fallback)
	local n = tonumber(value)
	if not n then
		n = tonumber(fallback)
	end
	if not n then
		n = tonumber(NAUIScale) or 1
	end
	return math.clamp(n, NA_UI_SCALE_MIN, NA_UI_SCALE_MAX)
end

NAmanage.ApplyUIScale = __NA_SPLIT_LAZY("part-003.lua", 112482, 113746, 0, "NA-split/common/part-003.lua:3901")

flingManager = { FlingOldPos = nil; lFlingOldPos = nil; cFlingOldPos = nil; }

flingManager.FlingVelocity = Vector3.new(9e7, 9e8, 9e7)
flingManager.FlingAngularVelocity = Vector3.new(9e8, 9e8, 9e8)
flingManager.MoverFlingVelocity = Vector3.new(9e8, 9e8, 9e8)

flingManager.IsFiniteNumber = function(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

flingManager.IsFiniteVector = function(value)
	return typeof(value) == "Vector3"
		and flingManager.IsFiniteNumber(value.X)
		and flingManager.IsFiniteNumber(value.Y)
		and flingManager.IsFiniteNumber(value.Z)
end

flingManager.SetFlingVelocity = function(part)
	if not part then
		return
	end

	pcall(function() part.AssemblyLinearVelocity = flingManager.FlingVelocity end)
	pcall(function() part.AssemblyAngularVelocity = flingManager.FlingAngularVelocity end)
	pcall(function() part.Velocity = flingManager.FlingVelocity end)
	pcall(function() part.RotVelocity = flingManager.FlingAngularVelocity end)
end

flingManager.SetMoverFlingVelocity = function(mover)
	if not mover then
		return
	end

	pcall(function()
		mover.Velocity = flingManager.MoverFlingVelocity
	end)
end

flingManager.ClearPartVelocity = function(part)
	if not part then
		return
	end

	const zero = Vector3.new(0, 0, 0)
	pcall(function() part.AssemblyLinearVelocity = zero end)
	pcall(function() part.AssemblyAngularVelocity = zero end)
	pcall(function() part.Velocity = zero end)
	pcall(function() part.RotVelocity = zero end)
end

flingManager.GetPartVelocity = __NA_SPLIT_LAZY("part-003.lua", 115347, 115987, 0, "NA-split/common/part-003.lua:3992")

flingManager.GetPlayerCharacter = __NA_SPLIT_LAZY("part-003.lua", 116026, 117034, 0, "NA-split/common/part-003.lua:4021")

NAmanage.GetRobloxApiUrls = __NA_SPLIT_LAZY("part-003.lua", 117067, 117658, 0, "NA-split/common/part-003.lua:4063")

NAmanage.FetchRobloxApiBody = __NA_SPLIT_LAZY("part-003.lua", 117693, 119486, 0, "NA-split/common/part-003.lua:4086")

NAmanage.FetchRobloxApiJSON = function(url, opts)
	const body = NAmanage.FetchRobloxApiBody(url, opts)
	if type(body) ~= "string" or body == "" or not Services.HttpService or not Services.HttpService.JSONDecode then
		return nil
	end

	local ok, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
	if ok and type(decoded) == "table" then
		return decoded
	end
	return nil
end

settingsLight = { range = 30; brightness = 1; color = Color3.new(1,1,1); LIGHTER = nil; }
events = {
	"OnSpawn",
	"OnDeath",
	"OnKill",
	"OnDamage",
	"OnChatted",
	"OnJump",
	"OnEquipItem",
	"OnUnequipItem",
	"OnJoin",
	"OnLeave",
}
NASESSIONSTARTEDIDK = os.clock()
NAlib = NAlib or {}
NAgui={}
NAindex = { _init = false }
NAjobs  = {
	jobs = {},
	hb = {},
	sig = {},
	seq = 0,
	_frame = 0,
	_claimed = {},
	_touchState = {},
	_q = {},
	_qHead = 1,
	_qTail = 0,
	_maxTicksPerStep = 8,
	_zeroMinInterval = 0.005,
	_zeroTargetTicksPerSecond = 180,
	_stepInterval = (1 / 240),
	_maxCatchUpSteps = 12,
	_staggerCap = 0.003,
	_accum = {},
	_batchNext = { prompt = {}, click = {}, remote = {} },
	_promptBatchNext = 0,
	_clickBatchNext = 0,
	_remoteBatchNext = 0,
	_promptBatchFloor = 0.05,
	_clickBatchFloor = 0.05,
	_promptMaxFiresPerBatch = 18,
	_clickMaxFiresPerBatch = 18,
	_promptScanPerBatch = 220,
	_clickScanPerBatch = 220,
	_promptRefireFloor = 0.08,
	_clickRefireFloor = 0.08,
	_promptCursor = 0,
	_clickCursor = 0,
	_lastPromptFire = {},
	_lastClickFire = {}
}
NAutil  = NAutil  or {}
NAsuppress = NAsuppress or { ref = {}, snap = {} }
NACOLOREDELEMENTS={}
NACOLOREDELEMENTS_SET={}

DEFAULT_UI_STROKE_COLOR=Color3.fromRGB(148,93,255)
COLOR_WHITE=Color3.new(1,1,1)
COLOR_BLACK=Color3.new(0,0,0)

NAmanage.FormatAccountAge=__NA_SPLIT_LAZY("part-003.lua", 121295, 121815, 0, "NA-split/common/part-003.lua:4223")

NAgui.RegisterColoredStroke=__NA_SPLIT_LAZY("part-003.lua", 121848, 122521, 0, "NA-split/common/part-003.lua:4241")

NAgui.pruneRegisteredStrokes = __NA_SPLIT_LAZY("part-003.lua", 122557, 123339, 0, "NA-split/common/part-003.lua:4258")

NAgui.RegisterStrokesFrom=function(instance)
	if typeof(instance) ~= "Instance" then return end
	if instance:IsA("UIStroke") then
		NAgui.RegisterColoredStroke(instance)
		return
	end
	for _, descendant in NAmanage.QueryDescendants(instance, "UIStroke") do
		NAgui.RegisterColoredStroke(descendant)
	end
end

NAgui.deferSettingsWork = NAgui.deferSettingsWork or function(fn)
	if type(fn) ~= "function" then
		return nil
	end
	while NAmanage and type(NAmanage.IsSettingsBuildTeleportPaused) == "function" and NAmanage.IsSettingsBuildTeleportPaused() do
		Wait(0.1)
	end
	local ok, err = pcall(fn)
	if not ok then
		warn(err)
	end
	return ok
end

NAgui.RegisterStrokesFromAsync = NAgui.RegisterStrokesFromAsync or function(instance)
	if typeof(instance) ~= "Instance" then return end
	return NAgui.deferSettingsWork(function()
		if instance and instance.Parent and NAgui.RegisterStrokesFrom then
			NAgui.RegisterStrokesFrom(instance)
		end
	end)
end

NAgui.ComputeTabStrokeColor=function(isActive)
	const base=NAUISTROKER or DEFAULT_UI_STROKE_COLOR
	if isActive then
		return base:Lerp(COLOR_WHITE,0.22)
	end
	return base:Lerp(COLOR_BLACK,0.12)
end

NAmanage.getTabStrokeColor = NAgui.ComputeTabStrokeColor

NAmanage.GetBasicInfoSnapshot = __NA_SPLIT_LAZY("part-003.lua", 124627, 136996, 0, "NA-split/common/part-003.lua:4334")

NAmanage.prefetchRobloxGameInfo = __NA_SPLIT_LAZY("part-003.lua", 137035, 140420, 0, "NA-split/common/part-003.lua:4667")
cmdNAnum=0
NAQoTEnabled = nil
NAiconSaveEnabled = nil
NAUISTROKER = DEFAULT_UI_STROKE_COLOR
NATOPBARVISIBLE = true
NATopbarKeepPosition = false
NATopbarPositionRatio = 0
NATopbarDock = "top"
NALoadingStartMinimized = false
NAHideStartup = false
NASideSwipeSide = "left"
NASideSwipeEnabled = false
NADisableLastInput = false

do
	if FileSupport then
		NAmanage.safeMakeFolder(NAfiles.NAFILEPATH)
		local ok, raw = pcall(function()
			if typeof(isfile) == "function" and NAmanage.safeIsFile(NAfiles.NAMAINSETTINGSPATH) then
				return readfile(NAfiles.NAMAINSETTINGSPATH)
			end
			return nil
		end)
		if ok and type(raw) == "string" and raw ~= "" then
			local decodedOk, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
			if decodedOk and typeof(decoded) == "table" then
				const val = decoded.loadingStartMinimized
				const function parseBool(value)
					if type(value) == "boolean" then return value end
					if type(value) == "string" then
						const lowered = value:lower()
						if lowered == "true" or lowered == "1" then return true end
						if lowered == "false" or lowered == "0" then return false end
					end
					if type(value) == "number" then
						return value ~= 0
					end
					return nil
				end
				const parsed = parseBool(val)
				if parsed ~= nil then
					NALoadingStartMinimized = parsed
				end
				const hideParsed = parseBool(decoded.hideStartup)
				if hideParsed ~= nil then
					NAHideStartup = hideParsed
				end
			end
		end
	end
end

if _na_env.NATestingVer then
	opt.loaderUrl="https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NA%20testing.lua"
	opt.githubUrl="https://gitlab.com/api/v4/projects/87648986/repository/commits?per_page=10"
	local __NAUIHost = _na_boot.hostEnv
	opt.NAUILOADER = (type(__NAUIHost) == "table" and rawget(__NAUIHost, "NAChatUIUrl")) or "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAUITEST.lua"
else
	opt.loaderUrl="https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/Source.lua"
	opt.githubUrl="https://gitlab.com/api/v4/projects/87648986/repository/commits?per_page=10"
	opt.NAUILOADER="https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAUI.lua"
end

NAmanage.centerFrame = __NA_SPLIT_LAZY("part-003.lua", 142701, 143906, 0, "NA-split/common/part-003.lua:4817")

NAmanage.guiCHECKINGAHHHHH=function()
	return (NAlib.huiGrabber and NAlib.huiGrabber()) or __lt.cm("CoreGui", "FindFirstChildWhichIsA", "ScreenGui") or Services.CoreGui or Services.Players.LocalPlayer:FindFirstChildWhichIsA("PlayerGui")
end

if not NAlib.huiGrabber() then
	_na_env.gethui=function()
		return NAmanage.guiCHECKINGAHHHHH()
	end
end

do
	const previousPerf = type(NAStuff.StartupPerformance) == "table" and NAStuff.StartupPerformance or nil
	NAStuff.StartupPerformance = {
	started = os.clock();
	maxFrame = 0;
	spikes = {};
	stages = {};
	currentStage = nil;
	stageStarted = nil;
	commandYields = 0;
	instanceYields = 0;
	uiSourceInstances = 0;
	finished = false;
	reloadIndex = (tonumber(previousPerf and previousPerf.reloadIndex) or 0) + 1;
	previousElapsed = previousPerf and previousPerf.elapsed or nil;
	}
end
pcall(function()
	_na_env.__NAStartupPerformance = NAStuff.StartupPerformance
end)

NAmanage.MarkStartupStage = NAmanage.MarkStartupStage or __NA_SPLIT_LAZY("part-003.lua", 144913, 145864, 0, "NA-split/common/part-003.lua:4890")

NAlib.disconnect("NA_startup_performance")
NAlib.connect("NA_startup_performance", Services.RunService.Heartbeat:Connect(function(dt)
	const perf = NAStuff.StartupPerformance
	if type(perf) ~= "table" or perf.finished == true then
		return
	end
	dt = tonumber(dt) or 0
	perf.lastFrameDt = dt
	perf.frames = (tonumber(perf.frames) or 0) + 1
	if dt > 0 and (not perf.minFrame or dt < perf.minFrame) then
		perf.minFrame = dt
	end
	if dt > (tonumber(perf.maxFrame) or 0) then
		perf.maxFrame = dt
	end
	if dt >= 0.08 then
		const spikes = perf.spikes
		if type(spikes) == "table" and #spikes < 24 then
			spikes[#spikes + 1] = {
				dt = dt;
				at = os.clock() - (tonumber(perf.started) or os.clock());
			}
		end
	end
end))

NAmanage.StartupInstanceBudgetStep = NAmanage.StartupInstanceBudgetStep or __NA_SPLIT_LAZY("part-003.lua", 146694, 148414, 0, "NA-split/common/part-003.lua:4948")

NAmanage.IsStartupBuilding = NAmanage.IsStartupBuilding or function()
	const perf = NAStuff and NAStuff.StartupPerformance
	return (type(perf) == "table" and perf.finished ~= true) or NAStuff.SettingsBuildRunning == true
		or not (NAStuff and (NAStuff._loadingFinalizedOnce == true or (NAAssetsLoading and NAAssetsLoading._finalized == true)))
end

NAmanage.GetFastStartupInstanceName = NAmanage.GetFastStartupInstanceName or function()
	return "\0"
end

NAmanage.GetDefaultInstanceName = NAmanage.GetDefaultInstanceName or function()
	if type(NAmanage.IsStartupBuilding) == "function" and NAmanage.IsStartupBuilding() and NAStuff.FastStartupInstanceNames ~= false then
		return NAmanage.GetFastStartupInstanceName()
	end
	return (NAgui.rStringgg and NAgui.rStringgg()) or "\0"
end

InstanceNew = __NA_SPLIT_LAZY("part-003.lua", 149219, 149804, 149239, "NA-split/common/part-003.lua:5009")

NAStuff.NACallerErrors = type(NAStuff.NACallerErrors) == "table" and NAStuff.NACallerErrors or {}
NAStuff.NACallerErrorCount = tonumber(NAStuff.NACallerErrorCount) or 0
NAStuff.NACallerOptions = type(NAStuff.NACallerOptions) == "table" and NAStuff.NACallerOptions or {}
for key, value in {
	popup = true;
	warn = true;
	notify = false;
	notifyDuration = 4;
	log = true;
	history = true;
	includeTraceback = true;
	maxHistory = 50;
	rethrow = false;
	silent = false;
} do
	if NAStuff.NACallerOptions[key] == nil then
		NAStuff.NACallerOptions[key] = value
	end
end

NAmanage.NACallerConfigure = function(nextOptions)
	if type(nextOptions) == "table" then
		for key, value in nextOptions do
			NAStuff.NACallerOptions[key] = value
		end
	end
	const snapshot = {}
	for key, value in NAStuff.NACallerOptions do
		snapshot[key] = value
	end
	return snapshot
end

NAmanage.NACallerGetExecutorInfo = __NA_SPLIT_LAZY("part-003.lua", 150735, 151998, 0, "NA-split/common/part-003.lua:5058")

NAmanage.NACallerGetDebugInfo = __NA_SPLIT_LAZY("part-003.lua", 152035, 153015, 0, "NA-split/common/part-003.lua:5090")

NAmanage.NACallerGetEnvironmentInfo = __NA_SPLIT_LAZY("part-003.lua", 153058, 154081, 0, "NA-split/common/part-003.lua:5116")

NAmanage.NACallerBuildReport = __NA_SPLIT_LAZY("part-003.lua", 154117, 156423, 0, "NA-split/common/part-003.lua:5145")

NAStuff.NACallerFileCount = math.max(tonumber(NAStuff.NACallerFileCount) or 0, tonumber(__NARootErrorState.lastIndex) or 0)

NAmanage.NACallerGetNextLogPath = __NA_SPLIT_LAZY("part-003.lua", 156589, 157443, 0, "NA-split/common/part-003.lua:5202")

NAmanage.NACallerStoreReport = __NA_SPLIT_LAZY("part-003.lua", 157479, 158852, 0, "NA-split/common/part-003.lua:5229")

NAmanage.NACallerReportExternalError = __NA_SPLIT_LAZY("part-003.lua", 158896, 159466, 0, "NA-split/common/part-003.lua:5267")

NAmanage.NACallerShowError = __NA_SPLIT_LAZY("part-003.lua", 159500, 161682, 0, "NA-split/common/part-003.lua:5279")

NACaller = __NA_SPLIT_LAZY("part-003.lua", 161687, 163012, 161704, "NA-split/common/part-003.lua:5337")

if type(__NARootHost) == "table" then
	pcall(rawset, __NARootHost, "NACaller", NACaller)
end

NAmanage.loaderState = NAmanage.loaderState or {
	autoSkip = false;
	loaded = false;
	hideStartup = NAHideStartup == true;
	hideStartupLoaded = false;
	settingsPath = "Nameless-Admin/Settings.json";
}

function getAutoSkipSettingsPath()
	const state = NAmanage.loaderState or {}
	const path = state.settingsPath
	if type(path) == "string" and path ~= "" then
		return path
	end
	if type(NAfiles) == "table" and type(NAfiles.NAMAINSETTINGSPATH) == "string" then
		return NAfiles.NAMAINSETTINGSPATH
	end
	return "Nameless-Admin/Settings.json"
end

getAutoSkipFromSettingsCache = __NA_SPLIT_LAZY("part-003.lua", 163681, 164238, 163718, "NA-split/common/part-003.lua:5405")

function readAutoSkipSettingsFile(path)
	if not (FileSupport and type(isfile) == "function" and NAmanage.safeIsFile(path)) then
		return nil
	end

	local ok, raw = NACaller(readfile, path)
	if not (ok and type(raw) == "string" and raw ~= "") then
		return nil
	end

	local decodeOk, decoded = NACaller(function()
		return Services.HttpService:JSONDecode(raw)
	end)

	if decodeOk and typeof(decoded) == "table" then
		return decoded
	end

	return nil
end

writeAutoSkipSettingsFile = __NA_SPLIT_LAZY("part-003.lua", 164719, 165555, 164753, "NA-split/common/part-003.lua:5448")

NAmanage.getAutoSkipPreference = function()
	const state = NAmanage.loaderState
	local cached, value = getAutoSkipFromSettingsCache(state)
	if cached then
		return value
	end

	if state.loaded then
		return state.autoSkip
	end

	state.loaded = true
	const data = readAutoSkipSettingsFile(getAutoSkipSettingsPath())
	if typeof(data) == "table" and type(data.autoSkipLoading) == "boolean" then
		state.autoSkip = data.autoSkipLoading
	end

	return state.autoSkip
end

NAmanage.setAutoSkipPreference = __NA_SPLIT_LAZY("part-003.lua", 166079, 166747, 0, "NA-split/common/part-003.lua:5501")

NAmanage.getHideStartupFromSettingsCache=__NA_SPLIT_LAZY("part-003.lua", 166793, 167341, 0, "NA-split/common/part-003.lua:5524")

NAmanage.writeHideStartupSettingsFile=__NA_SPLIT_LAZY("part-003.lua", 167384, 168190, 0, "NA-split/common/part-003.lua:5546")

NAmanage.getHideStartupPreference = __NA_SPLIT_LAZY("part-003.lua", 168231, 168970, 0, "NA-split/common/part-003.lua:5579")

NAmanage.setHideStartupPreference = __NA_SPLIT_LAZY("part-003.lua", 169011, 169793, 0, "NA-split/common/part-003.lua:5607")

NAmanage.isStartupHidden = function()
	if type(NAmanage.getHideStartupPreference) == "function" then
		return NAmanage.getHideStartupPreference() == true
	end
	return NAHideStartup == true or (type(NAStuff) == "table" and NAStuff.HideStartup == true)
end

NAmanage.RandomCursedInstanceString = NAmanage.RandomCursedInstanceString or __NA_SPLIT_LAZY("part-003.lua", 170138, 170859, 0, "NA-split/common/part-003.lua:5641")

NAgui.rStringgg=__NA_SPLIT_LAZY("part-003.lua", 170880, 171806, 0, "NA-split/common/part-003.lua:5665")

NAmanage.ProtectedInstances = NAmanage.ProtectedInstances or setmetatable({}, { __mode = "k" })

NAmanage.RandomizeInstanceName = NAmanage.RandomizeInstanceName or function(inst, key)
	if typeof(inst) ~= "Instance" then
		return nil
	end
	const name = (NAgui.rStringgg and NAgui.rStringgg(key)) or "\0"
	pcall(function()
		inst.Name = name
	end)
	return name
end

NAmanage.StartProtectedInstanceWatcher = NAmanage.StartProtectedInstanceWatcher or __NA_SPLIT_LAZY("part-003.lua", 172271, 173399, 0, "NA-split/common/part-003.lua:5713")

NAmanage.ProtectInstance = NAmanage.ProtectInstance or __NA_SPLIT_LAZY("part-003.lua", 173459, 174556, 0, "NA-split/common/part-003.lua:5757")

NAgui.NAProtection=__NA_SPLIT_LAZY("part-003.lua", 174580, 175097, 0, "NA-split/common/part-003.lua:5790")

NAgui.NaProtectUI=__NA_SPLIT_LAZY("part-003.lua", 175120, 177006, 0, "NA-split/common/part-003.lua:5810")

function isAprilFools()
	const d = os.date("*t")
	local aprilMode = type(_na_boot) == "table" and type(_na_boot.hostEnv) == "table" and rawget(_na_boot.hostEnv, "ActivateAprilMode") or nil
	if aprilMode == nil then
		aprilMode = _na_env.ActivateAprilMode
	end
	return (d.month == 4 and d.day == 1) or aprilMode == true
end

yayApril = __NA_SPLIT_LAZY("part-003.lua", 177344, 179585, 177361, "NA-split/common/part-003.lua:5888")

function maybeMock(text)
	return isAprilFools() and MockText(text) or text
end

NAStuff.AprilFoolsData = NAStuff.AprilFoolsData or {}
NAStuff.AprilFoolsData.started = NAStuff.AprilFoolsData.started or false
NAStuff.AprilFoolsData.prankNotifs = NAStuff.AprilFoolsData.prankNotifs or {
	"Breaking news: "..adminName.." now ships with free banana peel DLC",
	"New feature unlocked: invisible UI. Close your eyes to see it",
	"Reminder: every bug today is a surprise feature",
	"Limited time event: type ;help for a coupon that does nothing",
	"Security alert: unauthorized laughter detected",
	"Patch notes: seriousness reduced by 200%",
}
NAStuff.AprilFoolsData.placeholderJokes = NAStuff.AprilFoolsData.placeholderJokes or {
	"Enter a totally real command (promise)",
	"Try ;clown ? We dare you",
	"Command bar is in prank mode, proceed with giggles",
	"Your keyboard is now a whoopee cushion",
	"This placeholder is legally binding. (Not really)",
	"Now with 300% more clown energy",
}
NAStuff.AprilFoolsData.originalColor = NAStuff.AprilFoolsData.originalColor or NAUISTROKER
NAStuff.AprilFoolsData.reverted = NAStuff.AprilFoolsData.reverted or false
NAStuff.AprilFoolsData.prankNotifCooldown = NAStuff.AprilFoolsData.prankNotifCooldown or {
	min = 60,
	max = 120,
}
NAStuff.AprilFoolsData.prankSoundCooldown = NAStuff.AprilFoolsData.prankSoundCooldown or {
	min = 300,
	max = 480,
}
NAStuff.AprilFoolsData.prankOverlayCooldown = NAStuff.AprilFoolsData.prankOverlayCooldown or {
	min = 420,
	max = 720,
}

MockText = function(text)
	const result = {}
	local toggle = true
	for i = 1, #text do
		const char = text:sub(i, i)
		if char:match("%a") then
			local transformed = toggle and char:upper() or char:lower()
			toggle = not toggle
			if math.random() < 0.25 then
				transformed = transformed:upper()
			elseif math.random() < 0.25 then
				transformed = transformed:lower()
			end
			Insert(result, transformed)
		else
			Insert(result, char)
		end
	end
	return Concat(result)
end

NAmanage.AprilPick = NAmanage.AprilPick or function(list)
	if type(list) ~= "table" or #list == 0 then
		return nil
	end
	return list[math.random(1, #list)]
end

NAmanage.nudgeAprilIcon = function()
	if not (isAprilFools() and TextButton) then return end
	const wobble = math.random(-15, 15)
	pcall(function()
		__lt.cm("TweenService", "Create", TextButton, TweenInfo.new(0.35, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Rotation = wobble }):Play()
		Delay(0.35, function()
			__lt.cm("TweenService", "Create", TextButton, TweenInfo.new(0.25, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), { Rotation = 0 }):Play()
		end)
	end)
end
