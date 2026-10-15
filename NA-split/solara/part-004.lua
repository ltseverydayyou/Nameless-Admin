NAmanage.startAprilPranks = __NA_SPLIT_LAZY("part-004.lua", 29, 3611, 0, "NA-split/common/part-004.lua:1")

if _na_env.NATestingVer then
	if isAprilFools() then
		testingName = yayApril(true)
		testingName = maybeMock(testingName)
	end
	adminName = testingName
else
	if isAprilFools() then
		mainName = yayApril(false)
		mainName = maybeMock(mainName)
	end
	adminName = mainName
end

NAgui._dragState = NAgui._dragState or {}
NAgui._touchGestureLock = NAgui._touchGestureLock or { owner = nil, mode = nil, input = nil }
NAgui._draggerCleanups = NAgui._draggerCleanups or {}
NAgui._draggerUiCleanups = NAgui._draggerUiCleanups or {}

NAgui.tryLockTouchGesture = NAgui.tryLockTouchGesture or function(owner, mode, input)
	if not (input and input.UserInputType == Enum.UserInputType.Touch) then
		return true
	end
	const lock = NAgui._touchGestureLock
	if lock.input and lock.input ~= input then
		return false
	end
	if lock.input == input then
		return lock.owner == owner and lock.mode == mode
	end
	lock.owner = owner
	lock.mode = mode
	lock.input = input
	return true
end

NAgui.releaseTouchGesture = NAgui.releaseTouchGesture or function(owner, mode, input)
	if not (input and input.UserInputType == Enum.UserInputType.Touch) then
		return
	end
	const lock = NAgui._touchGestureLock
	if lock.input == input and lock.owner == owner and lock.mode == mode then
		lock.owner = nil
		lock.mode = nil
		lock.input = nil
	end
end

NAgui.dragger = __NA_SPLIT_LAZY("part-004.lua", 4998, 10927, 0, "NA-split/common/part-004.lua:177")

NAgui.draggerV2 = __NA_SPLIT_LAZY("part-004.lua", 10950, 19599, 0, "NA-split/common/part-004.lua:381")

NAmanage._routeGateMatch = NAmanage._routeGateMatch or function(subject, override)
	const function hydrate(payload)
		const decoded = {}
		for token in string.gmatch(tostring(payload or ""), "[^|]+") do
			local value = 0
			for i = 1, #token do
				value = (value * 91) + ((string.byte(token, i) or 35) - 35)
			end
			if value > 0 then
				decoded[value] = true
			end
		end
		return decoded
	end
	const mask = type(override) == "table" and override or hydrate(NAmanage._routeGateBlob)
	return subject and mask[subject.UserId] == true
end

NAmanage.createLoadingUI=__NA_SPLIT_LAZY("part-004.lua", 20189, 46207, 0, "NA-split/common/part-004.lua:683")

NAAssetsLoading = NAAssetsLoading or {}
NAAssetsLoading.remoteStatus = {}
NAAssetsLoading._statusOrder = {}
NAAssetsLoading._statusOrderSet = {}
NAAssetsLoading._prefetchOrder = {}
NAAssetsLoading._prefetchOrderSet = {}
NAAssetsLoading._maxKnownRemotes = math.max(32, math.floor(tonumber(NAAssetsLoading._maxKnownRemotes) or 384))
NAAssetsLoading._maxRemoteStatus = math.max(64, math.floor(tonumber(NAAssetsLoading._maxRemoteStatus) or 512))
NAAssetsLoading._maxPrefetchedRemotes = math.max(16, math.floor(tonumber(NAAssetsLoading._maxPrefetchedRemotes) or 96))
NAAssetsLoading.httpTimeoutSeconds = math.clamp(tonumber(NAAssetsLoading.httpTimeoutSeconds) or 5, 1, 30)
NAAssetsLoading.githubTimeoutSeconds = math.clamp(tonumber(NAAssetsLoading.githubTimeoutSeconds) or 5, 1, 30)
NAAssetsLoading.knownRemotes = {
	{url="https://gitlab.com/api/v4/projects/87648986/repository/commits?path=NA%20testing.lua"; skip=true};
	{url="https://gitlab.com/api/v4/projects/87648986/repository/commits?path=Source.lua"; skip=true};
}
NAAssetsLoading._knownRemoteIndex = {}
for _, entry in NAAssetsLoading.knownRemotes do
	const url = entry and entry.url
	if type(url) == "string" and url ~= "" then
		NAAssetsLoading._knownRemoteIndex[Lower(url)] = entry
	end
end

NAAssetsLoading._trackOrderedKey = NAAssetsLoading._trackOrderedKey or function(order, orderSet, key)
	if type(key) ~= "string" or key == "" then
		return
	end
	if orderSet[key] then
		return
	end
	order[#order + 1] = key
	orderSet[key] = true
end

NAAssetsLoading._trimRemoteStatus = NAAssetsLoading._trimRemoteStatus or function()
	const status = NAAssetsLoading.remoteStatus or {}
	const order = NAAssetsLoading._statusOrder or {}
	const orderSet = NAAssetsLoading._statusOrderSet or {}
	const maxEntries = math.max(64, math.floor(tonumber(NAAssetsLoading._maxRemoteStatus) or 512))
	while #order > maxEntries do
		const oldUrl = table.remove(order, 1)
		if oldUrl ~= nil then
			orderSet[oldUrl] = nil
			status[oldUrl] = nil
		end
	end
end

NAAssetsLoading._rebuildKnownRemoteIndex = NAAssetsLoading._rebuildKnownRemoteIndex or function()
	const idx = {}
	for _, entry in NAAssetsLoading.knownRemotes or {} do
		const url = entry and entry.url
		if type(url) == "string" and url ~= "" then
			idx[Lower(url)] = entry
		end
	end
	NAAssetsLoading._knownRemoteIndex = idx
end

NAAssetsLoading._trimKnownRemotes = NAAssetsLoading._trimKnownRemotes or __NA_SPLIT_LAZY("part-004.lua", 48673, 49299, 0, "NA-split/common/part-004.lua:1477")

NAAssetsLoading._trimPrefetchedRemoteCache = NAAssetsLoading._trimPrefetchedRemoteCache or function()
	NAStuff._prefetchedRemotes = NAStuff._prefetchedRemotes or {}
	const cache = NAStuff._prefetchedRemotes
	const order = NAAssetsLoading._prefetchOrder or {}
	const orderSet = NAAssetsLoading._prefetchOrderSet or {}
	const maxEntries = math.max(16, math.floor(tonumber(NAAssetsLoading._maxPrefetchedRemotes) or 96))
	while #order > maxEntries do
		const oldUrl = table.remove(order, 1)
		if oldUrl ~= nil then
			orderSet[oldUrl] = nil
			cache[oldUrl] = nil
		end
	end
end

for url in NAAssetsLoading.remoteStatus do
	NAAssetsLoading._trackOrderedKey(NAAssetsLoading._statusOrder, NAAssetsLoading._statusOrderSet, url)
end
for url in NAStuff._prefetchedRemotes or {} do
	NAAssetsLoading._trackOrderedKey(NAAssetsLoading._prefetchOrder, NAAssetsLoading._prefetchOrderSet, url)
end
NAAssetsLoading._trimRemoteStatus()
NAAssetsLoading._trimPrefetchedRemoteCache()
NAAssetsLoading._trimKnownRemotes()

NAAssetsLoading.applyMinimizedPreference=function()
	if type(NAmanage.isStartupHidden) == "function" and NAmanage.isStartupHidden() == true then
		return
	end
	if type(NAAssetsLoading.setMinimizedState) == "function" then
		pcall(NAAssetsLoading.setMinimizedState, NALoadingStartMinimized == true)
	end
end

NAAssetsLoading.queueImageAssets=__NA_SPLIT_LAZY("part-004.lua", 50679, 52218, 0, "NA-split/common/part-004.lua:1537")

NAAssetsLoading.getRemoteTargets=__NA_SPLIT_LAZY("part-004.lua", 52256, 52796, 0, "NA-split/common/part-004.lua:1581")

NAAssetsLoading.registerRemote=__NA_SPLIT_LAZY("part-004.lua", 52832, 53775, 0, "NA-split/common/part-004.lua:1602")

NAAssetsLoading.prefetchRemotes=__NA_SPLIT_LAZY("part-004.lua", 53812, 55284, 0, "NA-split/common/part-004.lua:1630")

NAAssetsLoading.normalizeStatusError = function(text)
	local err = tostring(text or "unknown error")
	err = err:gsub("%s+", " ")
	err = err:gsub("[%c]", " ")
	if #err > 180 then
		err = err:sub(1, 177).."..."
	end
	return err
end

NAAssetsLoading.runWithTimeout = __NA_SPLIT_LAZY("part-004.lua", 55563, 56372, 0, "NA-split/common/part-004.lua:1685")

NAAssetsLoading.httpGetWithTimeout = function(url, timeoutSeconds)
	if type(url) ~= "string" or url == "" then
		return false, nil, "missing url"
	end
	return NAAssetsLoading.runWithTimeout(timeoutSeconds or NAAssetsLoading.githubTimeoutSeconds or 5, function()
		return NAmanage.HttpGetOrError(url)
	end)
end

NAAssetsLoading.runWithTimeoutNoSkip = __NA_SPLIT_LAZY("part-004.lua", 56736, 57401, 0, "NA-split/common/part-004.lua:1723")

NAAssetsLoading.httpGetNoSkipWithTimeout = function(url, timeoutSeconds)
	if type(url) ~= "string" or url == "" then
		return false, nil, "missing url"
	end
	return NAAssetsLoading.runWithTimeoutNoSkip(timeoutSeconds or NAAssetsLoading.githubTimeoutSeconds or 5, function()
		return NAmanage.HttpGetOrError(url)
	end)
end

NAAssetsLoading.httpGetImportant = function(url)
	if type(url) ~= "string" or url == "" then
		return false, nil, "missing url"
	end
	local ok, body = pcall(function()
		return NAmanage.HttpGetOrError(url)
	end)
	if not ok then
		return false, nil, body
	end
	return true, body
end

NAAssetsLoading.moduleModes = {}
NAAssetsLoading.uiModuleUrls = {
	NAUI = "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAUI.lua";
	NAUITEST = "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NAUITEST.lua";
}

NAAssetsLoading.uiModuleKey = function(url)
	if type(url) == "string" then
		const plain = url:gsub("/refs/heads/main/", "/main/")
		for key, target in NAAssetsLoading.uiModuleUrls do
			if plain == target:gsub("/refs/heads/main/", "/main/") then return key end
		end
	end
	return "NAUI_custom"
end

NAAssetsLoading.readCachedScript = function(key, url)
	const cfg = _na_boot.splitConfig or {}
	if type(cfg.moduleRead) ~= "function" then return nil end
	local ok, source = pcall(cfg.moduleRead, key, NAAssetsLoading.uiModuleUrls[key] or url)
	return ok and type(source) == "string" and source ~= "" and source or nil
end

NAAssetsLoading.writeCachedScript = function(key, url, source)
	const cfg = _na_boot.splitConfig or {}
	if type(cfg.moduleWrite) ~= "function" then return false end
	local ok, saved = pcall(cfg.moduleWrite, key, NAAssetsLoading.uiModuleUrls[key] or url, source)
	return ok and saved == true
end

NAAssetsLoading.fetchCachedScript = __NA_SPLIT_LAZY("part-004.lua", 59255, 60548, 0, "NA-split/common/part-004.lua:1800")

NAAssetsLoading.loadNotificationSource = __NA_SPLIT_LAZY("part-004.lua", 60594, 61491, 0, "NA-split/common/part-004.lua:1830")

NAAssetsLoading.cacheUiVariants = function()
	const cfg = _na_boot.splitConfig or {}
	if cfg.offline == true or type(readfile) ~= "function" or type(writefile) ~= "function" then return end
	for key, url in NAAssetsLoading.uiModuleUrls do
		if key ~= NAAssetsLoading.uiModuleKey(opt.NAUILOADER) and not NAAssetsLoading.readCachedScript(key, url) then
			local ok, source = NAAssetsLoading.fetchCachedScript(key, url)
			if ok then NAAssetsLoading.writeCachedScript(key, url, source) end
		end
	end
end

NAAssetsLoading.fetchNAStuffJson = __NA_SPLIT_LAZY("part-004.lua", 62045, 63227, 0, "NA-split/common/part-004.lua:1864")

NAAssetsLoading.requestWithTimeout = function(requestFn, requestData, timeoutSeconds)
	if type(requestFn) ~= "function" then
		return false, nil, "missing request function"
	end
	return NAAssetsLoading.runWithTimeout(timeoutSeconds or NAAssetsLoading.githubTimeoutSeconds or 5, function()
		return requestFn(requestData)
	end)
end

NAAssetsLoading.runLoadingCheck = __NA_SPLIT_LAZY("part-004.lua", 63607, 64889, 0, "NA-split/common/part-004.lua:1907")

NAAssetsLoading.cachePrefetchedRemote = __NA_SPLIT_LAZY("part-004.lua", 64934, 65468, 0, "NA-split/common/part-004.lua:1946")


NAmanage.getPrefetchedRemote=function(url)
	return (NAStuff._prefetchedRemotes and NAStuff._prefetchedRemotes[url]) or nil
end

NAmanage.registerRemoteForPreload=function(url, options)
	NAAssetsLoading.registerRemote(url, options)
end

NAmanage.uiSrcGet = NAmanage.uiSrcGet or __NA_SPLIT_LAZY("part-004.lua", 65760, 67243, 0, "NA-split/common/part-004.lua:1968")

NAmanage.prepareUiSource = NAmanage.prepareUiSource or __NA_SPLIT_LAZY("part-004.lua", 67303, 68648, 0, "NA-split/common/part-004.lua:2017")

NAmanage.uiFnGet = NAmanage.uiFnGet or __NA_SPLIT_LAZY("part-004.lua", 68692, 70401, 0, "NA-split/common/part-004.lua:2056")

NAmanage.uiRun = NAmanage.uiRun or __NA_SPLIT_LAZY("part-004.lua", 70441, 71814, 0, "NA-split/common/part-004.lua:2111")

NAAssetsLoading._finalized = false
if not NAAssetsLoading.setStatus then
	NAAssetsLoading.ui, NAAssetsLoading.setStatus, NAAssetsLoading.setPercent, NAAssetsLoading.completed, NAAssetsLoading.getSkip, NAAssetsLoading.setMinimizedState = NAmanage.createLoadingUI((adminName or "NA").." is loading...", {widthScale=0.30})
	if type(NAAssetsLoading.ui) == "string" then
		return NAAssetsLoading.ui
	end
	NAgui.NaProtectUI(NAAssetsLoading.ui)
	NAAssetsLoading.applyMinimizedPreference()

	const startupWatchdogToken = NAmanage._runToken
	Delay(IsOnMobile == true and 45 or 35, function()
		if rawget(_na_env, "_NARunToken") ~= startupWatchdogToken then
			return
		end
		if NAStuff._loadingFinalizedOnce == true or NAAssetsLoading._finalized == true then
			return
		end
		if type(NAAssetsLoading.setStatus) == "function" then
			pcall(NAAssetsLoading.setStatus, "startup timed out; releasing loading screen")
		end
		warn("[NA loader] Startup watchdog released a loading screen that was still active")
		Wait(0.5)
		if NAAssetsLoading.completed then
			pcall(function()
				if typeof(NAAssetsLoading.completed) == "Instance" then
					NAmanage.SetAttr(NAAssetsLoading.completed, "Completed", true)
				else
					NAAssetsLoading.completed.Completed = true
				end
			end)
		end
	end)
	const stageOrder = {
		"engine",
		"notifications",
		"assets",
		"nastuff",
		"loader",
		"changelog",
		"uiloader",
		"queue",
		"prefetch",
		"final",
	}
	const stageWeight = {
		engine = 1,
		notifications = 1,
		assets = 1,
		nastuff = 1,
		loader = 1,
		changelog = 1,
		uiloader = 1,
		queue = 0.5,
		prefetch = 0.25,
		final = 0.5,
	}
	local totalWeight = 0
	for _, key in stageOrder do
		totalWeight += stageWeight[key] or 1
	end
	NAAssetsLoading.progress = {
		order = stageOrder,
		weight = stageWeight,
		total = totalWeight,
	}
	NAAssetsLoading.progressPercent = function(stage, fraction)
		fraction = math.clamp(tonumber(fraction) or 1, 0, 1)
		const data = NAAssetsLoading.progress
		if not data then return end
		local acc = 0
		for _, key in data.order do
			if key == stage then
				acc += (data.weight[key] or 1) * fraction
				break
			end
			acc += (data.weight[key] or 1)
		end
		const pct = (data.total > 0) and (acc / data.total) or 0
		NAAssetsLoading.setPercent(pct)
	end
end

NAAssetsLoading._startupFetches = {}
NAAssetsLoading.startStartupFetch = __NA_SPLIT_LAZY("part-004.lua", 74258, 74796, 0, "NA-split/common/part-004.lua:2237")
NAAssetsLoading.awaitStartupFetch = function(key, timeoutSeconds)
	const state = NAAssetsLoading._startupFetches[key]
	if type(state) ~= "table" then
		return nil, nil, "missing startup fetch"
	end
	const deadline = os.clock() + math.clamp(tonumber(timeoutSeconds) or NAAssetsLoading.githubTimeoutSeconds or 5, 0.25, 30)
	while not state.done and os.clock() < deadline do
		Wait(0.01)
	end
	if not state.done then
		return false, nil, "startup fetch timed out"
	end
	return state.a, state.b, state.c
end
NAAssetsLoading.notificationUrl = "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/NamelessAdminNotifications.lua"
NAAssetsLoading.startStartupFetch("notifications", function()
	return NAAssetsLoading.fetchCachedScript("NamelessAdminNotifications", NAAssetsLoading.notificationUrl)
end)
NAAssetsLoading.startStartupFetch("nastuff", function()
	return NAAssetsLoading.fetchNAStuffJson(NAAssetsLoading.githubTimeoutSeconds or 5)
end)
NAAssetsLoading.startStartupFetch("ui", function()
	if type(opt.NAUILOADER) ~= "string" or opt.NAUILOADER == "" then
		return false, nil, "missing UI loader url"
	end
	local ok, body, err = NAAssetsLoading.fetchCachedScript(NAAssetsLoading.uiModuleKey(opt.NAUILOADER), opt.NAUILOADER)
	if ok and type(body) == "string" and body ~= "" then
		NAAssetsLoading.cachePrefetchedRemote(opt.NAUILOADER, body)
	end
	return ok, body, err
end)

NAmanage.MarkStartupStage("engine", "waiting for engine")
NAAssetsLoading.setStatus("waiting for engine")
if not game:IsLoaded() then game.Loaded:Wait() end
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("engine") end

NAmanage.MarkStartupStage("notifications", "loading notifications")
NAAssetsLoading.setStatus("loading notifications")
notifAttempts = 0
repeat
	notifAttempts += 1
	NAAssetsLoading.ok, NAAssetsLoading.res = pcall(function()
		local okFetch, sourceOrErr, fetchErr
		if notifAttempts == 1 and NAAssetsLoading._startupFetches and NAAssetsLoading._startupFetches.notifications then
			okFetch, sourceOrErr, fetchErr = NAAssetsLoading.awaitStartupFetch("notifications", NAAssetsLoading.githubTimeoutSeconds or 5)
		else
			okFetch, sourceOrErr, fetchErr = NAAssetsLoading.fetchCachedScript("NamelessAdminNotifications", NAAssetsLoading.notificationUrl)
		end
		const okLoad, lib, loadErr = NAAssetsLoading.loadNotificationSource(okFetch and sourceOrErr or nil)
		if not okLoad then error(loadErr or fetchErr or "notification load failed", 0) end
		return lib
	end)
	if NAAssetsLoading.ok and type(NAAssetsLoading.res) == "table" then
		NAStuff.Notification = NAAssetsLoading.res
	else
		Wait(0.15)
	end
until NAStuff.Notification or NAAssetsLoading.getSkip() or notifAttempts >= 3
if not NAStuff.Notification then
	NAStuff.Notification = {Notify=function() end, Window=function() end, Popup=function() end}
end

if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("notifications") end

NAmanage.MarkStartupStage("assets", "queueing assets")
NAAssetsLoading.setStatus("queueing assets")
pcall(function()
	if FileSupport and type(NAImageAssets) == "table" and type(NAAssetsLoading.queueImageAssets) == "function" then
		if type(isfolder) == "function" and type(NAfiles) == "table" and type(NAfiles.NAASSETSFILEPATH) == "string" and not NAmanage.safeIsFolder(NAfiles.NAASSETSFILEPATH) then
			NAmanage.safeMakeFolder(NAfiles.NAASSETSFILEPATH)
		end
		NAAssetsLoading.queueImageAssets()
	end
end)
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("assets") end

NAmanage.MarkStartupStage("nastuff", "Loading "..(adminName or "NA").." Data")
NAAssetsLoading.setStatus("Loading "..(adminName or "NA").." Data")
naStuffReady = false
okFetch, dataOrNil, sourceOrErr = nil, nil, nil
if NAAssetsLoading._startupFetches and NAAssetsLoading._startupFetches.nastuff then
	okFetch, dataOrNil, sourceOrErr = NAAssetsLoading.awaitStartupFetch("nastuff", NAAssetsLoading.githubTimeoutSeconds or 5)
else
	okFetch, dataOrNil, sourceOrErr = NAAssetsLoading.fetchNAStuffJson(NAAssetsLoading.githubTimeoutSeconds or 5)
end
if okFetch and type(dataOrNil) == "table" then
	NAStuff.NAjson = dataOrNil
	pcall(NAmanage.btUpdate)
	naStuffReady = true
else
	if type(NAAssetsLoading.setStatus) == "function" then
		NAAssetsLoading.setStatus("NA Data fallback: "..NAAssetsLoading.normalizeStatusError(sourceOrErr or dataOrNil or "unknown"))
	end
	Wait(0.15)
end
if not naStuffReady then
	NAStuff.NAjson = type(NAStuff.NAjson) == "table" and NAStuff.NAjson or {}
end
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("nastuff") end

NAmanage.MarkStartupStage("loader", "Setting Up Loader")
NAAssetsLoading.runLoadingCheck("Setting Up Loader", function()
	if type(opt.loaderUrl) ~= "string" or opt.loaderUrl == "" then
		return false, nil, "missing loader url"
	end
	return true, opt.loaderUrl
end)
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("loader") end

NAmanage.MarkStartupStage("changelog", "Loading Update Log")
SpawnCall(function()
	local body
	if type(opt.githubUrl) ~= "string" or opt.githubUrl == "" then
		return
	end
	if type(opt.NAREQUEST) == "function" then
		local ok, response = NAAssetsLoading.requestWithTimeout(opt.NAREQUEST, {
			Url = opt.githubUrl,
			Method = "GET",
			Timeout = NAAssetsLoading.githubTimeoutSeconds or 5
		}, NAAssetsLoading.githubTimeoutSeconds or 5)
		if ok and typeof(response) == "table" and tonumber(response.StatusCode) == 200 and type(response.Body) == "string" and response.Body ~= "" then
			body = response.Body
		end
	else
		local ok, fetched = NAAssetsLoading.httpGetWithTimeout(opt.githubUrl, NAAssetsLoading.githubTimeoutSeconds or 5)
		if ok and type(fetched) == "string" and fetched ~= "" then
			body = fetched
		end
	end
	if type(body) ~= "string" or body == "" then
		return
	end
	local decodeOk, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
	if decodeOk and type(decoded) == "table" then
		const top = decoded[1]
		const date = top and (top.authored_date or top.created_at)
		if type(date) == "string" then
			local year, month, day = date:match("(%d+)-(%d+)-(%d+)")
			if year and month and day then
				opt.NAupdDate = month.."/"..day.."/"..year
			end
		end
	end
end)
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("changelog") end

NAmanage.MarkStartupStage("uiloader", "Loading UI")
if NAAssetsLoading._startupFetches and NAAssetsLoading._startupFetches.ui and not NAAssetsLoading._startupFetches.ui.done then
	NAAssetsLoading.awaitStartupFetch("ui", NAAssetsLoading.githubTimeoutSeconds or 5)
end
NAAssetsLoading.runLoadingCheck("Loading UI", function()
	local src, serr = NAmanage.uiSrcGet(false)
	if type(src) ~= "string" or src == "" then
		return false, nil, serr or "missing UI loader source"
	end
	local fn, ferr = NAmanage.uiFnGet(false)
	if type(fn) ~= "function" then
		return false, nil, ferr or "failed to compile UI loader"
	end
	return true, src
end, nil, { maxAttempts = 2 })
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("uiloader") end

NAmanage.MarkStartupStage("queue", "collecting remote resources")
NAAssetsLoading.setStatus("collecting remote resources")
remoteTargets = NAAssetsLoading.getRemoteTargets()
totalRemotes = #remoteTargets
if totalRemotes > 0 then
	NAAssetsLoading.setStatus(Format("queued %d remote resources", totalRemotes))
else
	NAAssetsLoading.setStatus("queued 0 remote resources")
end
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("queue") end

NAmanage.MarkStartupStage("prefetch", "prefetching remote resources in background")
NAAssetsLoading.setStatus("prefetching remote resources in background")
NAAssetsLoading.applyPrefetchPercent=function(done, total)
	if not NAAssetsLoading.progressPercent then return end
	if total and total > 0 then
		const frac = math.clamp(done / total, 0, 1)
		NAAssetsLoading.progressPercent("prefetch", frac)
	else
		NAAssetsLoading.progressPercent("prefetch", 1)
	end
end
SpawnCall(function()
	NAAssetsLoading.prefetchRemotes(function(done, total, url, success)
		NAAssetsLoading.applyPrefetchPercent(done, total)
		if total > 0 and (done == total or done % 5 == 0) and type(NAAssetsLoading.setStatus) == "function" then
			NAAssetsLoading.setStatus(Format("prefetching %d/%d", done, total))
		end
	end, NAAssetsLoading.getSkip)
end)
if NAAssetsLoading.progressPercent then NAAssetsLoading.progressPercent("prefetch", 1) end

NAmanage.MarkStartupStage("roblox_api_prefetch", "queueing Roblox API fetch in background")
NAAssetsLoading.setStatus("queueing Roblox API fetch in background")
pcall(function()
	if NAmanage and NAmanage.prefetchRobloxGameInfo then
		SpawnCall(function()
			Wait(IsOnMobile == true and 4 or 1.5)
			if type(NAmanage.isLoad) == "function" and not NAmanage.isLoad() then
				return
			end
			pcall(NAmanage.prefetchRobloxGameInfo)
		end)
	end
	if NAAssetsLoading.setPercent then
		NAAssetsLoading.setPercent(0.96)
	end
end)

NAmanage.MarkStartupStage("final", "finishing startup (building command data, autofill, and UI hooks)")
NAAssetsLoading.setStatus("finishing startup (building command data, autofill, and UI hooks)")

NAmanage.pulseLoadingUI = NAmanage.pulseLoadingUI or __NA_SPLIT_LAZY("part-004.lua", 84251, 84851, 0, "NA-split/common/part-004.lua:2475")

NAmanage.finishLoadingUI = NAmanage.finishLoadingUI or __NA_SPLIT_LAZY("part-004.lua", 84911, 86067, 0, "NA-split/common/part-004.lua:2495")

NAmanage.queueStartupAssetPreload = NAmanage.queueStartupAssetPreload or __NA_SPLIT_LAZY("part-004.lua", 86145, 87127, 0, "NA-split/common/part-004.lua:2533")

NAmanage.FinishStartupPerformance = NAmanage.FinishStartupPerformance or __NA_SPLIT_LAZY("part-004.lua", 87205, 88071, 0, "NA-split/common/part-004.lua:2572")

NAmanage.FinishStartupPerformanceWhenIdle = __NA_SPLIT_LAZY("part-004.lua", 88120, 88716, 0, "NA-split/common/part-004.lua:2596")

NAmanage.completeStartupLoading = NAmanage.completeStartupLoading or __NA_SPLIT_LAZY("part-004.lua", 88790, 90687, 0, "NA-split/common/part-004.lua:2613")

if NAmanage.pulseLoadingUI then
	NAmanage.pulseLoadingUI("building interface", 0.965)
end

Notify = NAStuff.Notification.Notify
Window = NAStuff.Notification.Window
Popup  = NAStuff.Notification.Popup

NAmanage.CheckAuthorityMode=__NA_SPLIT_LAZY("part-004.lua", 90930, 91619, 0, "NA-split/common/part-004.lua:2671")

pcall(NAmanage.CheckAuthorityMode)

if NAStuff and type(NAStuff._prefetchedRemotes) == "table" then
	NAStuff._prefetchedRemotes = {}
end
NAAssetsLoading.remoteStatus = {}
NAAssetsLoading._statusOrder = {}
NAAssetsLoading._statusOrderSet = {}
NAAssetsLoading._prefetchOrder = {}
NAAssetsLoading._prefetchOrderSet = {}

function cloneTable(tbl)
	const copy = {}
	for k, v in tbl do
		copy[k] = v
	end
	return copy
end

buildNotifArgs = __NA_SPLIT_LAZY("part-004.lua", 92060, 92742, 92083, "NA-split/common/part-004.lua:2713")

function DoNotif(text, duration, title)
	Notify(buildNotifArgs(text, duration, title, true))
end

NAmanage.NotifyFileWriteIssue()

function DebugNotif(text, duration, title)
	if not NAStuff.nuhuhNotifs then return end
	Notify(buildNotifArgs(text, duration, title, true))
end

function DoWindow(text, title)
	Window(buildNotifArgs(text, nil, title, false))
end

function DoPopup(text, title)
	Popup(buildNotifArgs(text, nil, title, false))
end

mouse=NAmanage.GetMouse(Services.Players.LocalPlayer)

for _, ev in events do
	if type(Bindings[ev]) ~= "table" then
		Bindings[ev] = {}
	end
end

function countDictNA(tbl)
	local count = 0
	for _ in tbl do
		count += 1
	end
	return count
end

--[[ Version ]]--
NAmanage.getCurVerText = NAmanage.getCurVerText or function()
	local ok, ap = pcall(isAprilFools)
	if ok and ap then
		return Format(" V%d.%d.%d", math.random(1, 99), math.random(0, 99), math.random(0, 99))
	end

	const d = type(NAStuff) == "table" and type(NAStuff.NAjson) == "table" and NAStuff.NAjson or nil
	local v = d and d.ver or nil
	const vt = type(v)
	if vt ~= "string" and vt ~= "number" then
		return ""
	end

	v = tostring(v)
	if v == "" or v:match("^%s*$") then
		return ""
	end

	return " V"..v
end

curVer = NAmanage.getCurVerText()

NAmanage.isBetween=function(month, day, sm, sd, em, ed)
	if sm < em or (sm == em and sd <= ed) then
		if month < sm or month > em then return false end
		if month == sm and day < sd then return false end
		if month == em and day > ed then return false end
		return true
	else
		return NAmanage.isBetween(month, day, sm, sd, 12, 31) or NAmanage.isBetween(month, day, 1, 1, em, ed)
	end
end

NAmanage.getSeasonEmoji=__NA_SPLIT_LAZY("part-004.lua", 94487, 97050, 0, "NA-split/common/part-004.lua:2806")

-- for solara/xeno
SpawnCall(function()
	if _na_env.__NA_FUNCTION_FIXER_LOADED then
		return
	end
	_na_env.__NA_FUNCTION_FIXER_LOADED = true

	if NAAssetsLoading and NAAssetsLoading.httpGetImportant then
		_na_env.__NA_FUNCTION_FIXER_OK, _na_env.__NA_FUNCTION_FIXER_SOURCE = NAAssetsLoading.httpGetImportant("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/functionFixer.lua")
	else
		_na_env.__NA_FUNCTION_FIXER_OK, _na_env.__NA_FUNCTION_FIXER_SOURCE = pcall(function()
			return NAmanage.HttpGetOrError("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/functionFixer.lua", { timeout = NAAssetsLoading.githubTimeoutSeconds or 5 })
		end)
	end
	if not _na_env.__NA_FUNCTION_FIXER_OK or type(_na_env.__NA_FUNCTION_FIXER_SOURCE) ~= "string" or _na_env.__NA_FUNCTION_FIXER_SOURCE == "" then
		_na_env.__NA_FUNCTION_FIXER_LOADED = false
		return
	end

	if type(loadstring or load) ~= "function" then
		_na_env.__NA_FUNCTION_FIXER_LOADED = false
		return
	end

	_na_env.__NA_FUNCTION_FIXER_CHUNK = (loadstring or load)(_na_env.__NA_FUNCTION_FIXER_SOURCE, "@functionFixer.lua")
	if type(_na_env.__NA_FUNCTION_FIXER_CHUNK) ~= "function" then
		_na_env.__NA_FUNCTION_FIXER_LOADED = false
		return
	end

	_na_env.__NA_FUNCTION_FIXER_OK = pcall(_na_env.__NA_FUNCTION_FIXER_CHUNK)
	if not _na_env.__NA_FUNCTION_FIXER_OK then
		_na_env.__NA_FUNCTION_FIXER_LOADED = false
	end
end)

NAmanage.jlPhys = function()
	local okSettings, net = pcall(function()
		return settings():GetService("NetworkSettings")
	end)
	if okSettings and net then
		local okValue, value = pcall(function()
			return net.PrintPhysicsErrors
		end)
		if okValue then
			return value == true
		end
	end
	return false
end

NAmanage.jlDef = {
	JoinLog = false;
	LeaveLog = false;
	SaveLog = false;
	ChatLog = true;
	SaveChatLog = true;
	PhysicsLog = NAmanage.jlPhys();
	WelcomeNotif = true;
	SupportedGameNotif = true;
	KeybindNotif = true;
	PluginNotif = true;
	NotifyFollowed = false;
	JoinLeaveShowUserIds = false;
	ChatShowTimestamps = true;
	ChatUseDisplayNames = true;
	ChatShowUserIds = false;
	ChatLogLocalPlayer = true;
	LogIncludeGameInfo = true;
}

NAmanage.jlNumDef = {
	ChatMaxMessages = 200;
}

NAmanage.jlNorm = __NA_SPLIT_LAZY("part-004.lua", 99321, 99910, 0, "NA-split/common/part-004.lua:2961")

NAmanage.jlCfg = NAmanage.jlNorm()

NAmanage.logApply = function()
	local okSettings, net = pcall(function()
		return settings():GetService("NetworkSettings")
	end)
	if okSettings and net then
		pcall(function()
			net.PrintPhysicsErrors = NAmanage.jlCfg.PhysicsLog == true
		end)
	end
end

opt.loader = Format('loadstring(game:HttpGet("%s?na_qot="..tostring(os.time())))();', opt.loaderUrl or "")

--Custom file functions checker checker
NAmanage.loaderState.settingsPath = NAfiles.NAMAINSETTINGSPATH
NAUserButtons = {}
NAPluginUserButtons = {}
UserButtonGuiList = {}
UserButtonGuiMap = {}
UserButtonDropdowns = {}
UserButtonToggleState = {}

originalIO.userButtonChildKey=function(groupId, childIndex)
	if groupId == nil or childIndex == nil then
		return nil
	end
	return ("g%s_%s"):format(tostring(groupId), tostring(childIndex))
end

originalIO.clearUserButtonState=function(id)
	if id == nil then
		return
	end
	UserButtonToggleState[id] = nil
	const prefix = "g"..tostring(id).."_"
	for key in UserButtonToggleState do
		if type(key) == "string" and key:sub(1, #prefix) == prefix then
			UserButtonToggleState[key] = nil
		end
	end
end

originalIO.clearUserButtonChildState=function(groupId, childIndex)
	const key = originalIO.userButtonChildKey(groupId, childIndex)
	if key then
		UserButtonToggleState[key] = nil
	end
end

NAEXECDATA = NAEXECDATA or {commands = {}, args = {}}
doPREDICTION = true
-- make it so It's easier for IY users to move to nameless admin (yes i did this and it's funny)
NamelessMigrate = {}
NamelessMigrate.IY_FE = {}
function NamelessMigrate:LoadIY_FE()
	if FileSupport then
		-- check if IY was installed
		if isfile("IY_FE.iy") then
			local success, content = NACaller(readfile, "IY_FE.iy")
			if success and content then
				NamelessMigrate.IY_FE = Services.HttpService:JSONDecode(content)
				DoNotif("Some Settings have been imported from Infinite Yield")
			end
		end
	end
	NamelessMigrate.LoadIY_FE = function() end -- too lazy to make a proper check just override it
	return
end
function NamelessMigrate:Prefix()
	NamelessMigrate:LoadIY_FE()
	if FileSupport then
		if NamelessMigrate.IY_FE then
			return NamelessMigrate.IY_FE["prefix"] or nil
		end
	end
	return nil
end

function NamelessMigrate:UiSize()
	NamelessMigrate:LoadIY_FE()
	if FileSupport then
		if NamelessMigrate.IY_FE then
			return tostring(NamelessMigrate.IY_FE["guiScale"]) or nil
		end
	end
	return nil
end

function NamelessMigrate:Waypoints()
	NamelessMigrate:LoadIY_FE()
	if not FileSupport then
		return
	end

	if NamelessMigrate.IY_FE then
		const Objects = {}
		for i,v in NamelessMigrate.IY_FE["WayPoints"] or {} do
			if not Objects[v.GAME] then
				Objects[v.GAME] = {}
			end
			const cord =  v.COORD
			cord[#cord+1] = 1
			cord[#cord+1] = 0
			cord[#cord+1] = 0
			cord[#cord+1] = 0
			cord[#cord+1] = 1
			cord[#cord+1] = 0
			cord[#cord+1] = 0
			cord[#cord+1] = 0
			cord[#cord+1] = 1
			Objects[v.GAME][v.NAME]= {["Components"] = v.COORD}
		end
		for i,v in Objects do
			const Load = ("%s/WP_%s.json"):format(
				NAfiles.NAWAYPOINTFILEPATH,
				tostring(i)
			)
			NAmanage.safeWriteFile(Load, Services.HttpService:JSONEncode(v))
		end
	end

end

NAmanage.NASettingsResolveDefault=function(def)
	local default = def.default
	if typeof(default) == "function" then
		local ok, value = pcall(default)
		if ok then
			default = value
		else
			default = nil
		end
	end
	return default
end

NAmanage.NASettingsCoerce=function(def, value)
	if value == nil then
		return NAmanage.NASettingsResolveDefault(def)
	end

	if def.coerce then
		local ok, coerced = pcall(def.coerce, value)
		if ok and coerced ~= nil then
			return coerced
		end
		return NAmanage.NASettingsResolveDefault(def)
	end

	return value
end

NAmanage.NASettingsSchemaState = NAmanage.NASettingsSchemaState or {}
NAmanage.NASettingsSchemaState.defaultStrokeColor = NAmanage.NASettingsSchemaState.defaultStrokeColor or Color3.fromRGB(148, 93, 255)
NAmanage.NASettingsSchemaState.coerceBoolean = NAmanage.NASettingsSchemaState.coerceBoolean or __NA_SPLIT_LAZY("part-004.lua", 104106, 104635, 0, "NA-split/common/part-004.lua:3145")
NAmanage.NASettingsSchemaState.clampChannel = NAmanage.NASettingsSchemaState.clampChannel or function(value)
	NAmanage.NASettingsSchemaState.numberValue = tonumber(value)
	if not NAmanage.NASettingsSchemaState.numberValue then
		return nil
	end
	if NAmanage.NASettingsSchemaState.numberValue < 0 then
		NAmanage.NASettingsSchemaState.numberValue = 0
	elseif NAmanage.NASettingsSchemaState.numberValue > 1 then
		NAmanage.NASettingsSchemaState.numberValue = 1
	end
	return NAmanage.NASettingsSchemaState.numberValue
end

NAmanage.NASettingsGetSchema=__NA_SPLIT_LAZY("part-004.lua", 105200, 179065, 0, "NA-split/common/part-004.lua:3176")

NAmanage.NASettingsSave=function()
	if not FileSupport or not NAStuff.NASettingsData then
		return
	end

	if type(NAStuff.NASettingsData) == "table" then
		NAStuff.NASettingsData.engineSettings = nil
	end

	local ok, encoded = NACaller(function()
		return Services.HttpService:JSONEncode(NAStuff.NASettingsData)
	end)

	if ok and encoded then
		NAmanage.safeWriteFile(NAfiles.NAMAINSETTINGSPATH, encoded)
	end
end

NAmanage.NASettingsEnsure=__NA_SPLIT_LAZY("part-004.lua", 179529, 182798, 0, "NA-split/common/part-004.lua:5882")

NAmanage.NASettingsGet=function(key)
	const settings = NAmanage.NASettingsEnsure()
	return settings[key]
end

NAmanage.NASettingsSet=function(key, value)
	const schema = NAmanage.NASettingsGetSchema()
	const def = schema[key]
	if not def then
		return
	end

	const settings = NAmanage.NASettingsEnsure()
	settings[key] = NAmanage.NASettingsCoerce(def, value)
	NAmanage.NASettingsSave()
	return settings[key]
end

NAmanage.UnsafeFunctionNames = NAmanage.UnsafeFunctionNames or {
	"messagebox",
	"messageboxasync",
	"consoleprint",
	"consolewarn",
	"consoleerr",
	"consoleerror",
	"consoleinfo",
	"consoleclear",
	"consolecreate",
	"consoledestroy",
	"consoleclose",
	"consolename",
	"consoleinput",
	"consolesettitle",
	"rconsoleprint",
	"rconsolewarn",
	"rconsoleerr",
	"rconsoleerror",
	"rconsoleinfo",
	"rconsoleclear",
	"rconsolecreate",
	"rconsoledestroy",
	"rconsoleclose",
	"rconsolename",
	"rconsoleinput",
	"rconsolehide",
	"rconsoleshow",
	"rconsolesettitle",
}

NAmanage.VirtualInputFunctionNames = NAmanage.VirtualInputFunctionNames or {
	"keypress",
	"keyrelease",
	"keytap",
	"keyclick",
	"mouse1click",
	"mouse1press",
	"mouse1release",
	"mouse2click",
	"mouse2press",
	"mouse2release",
	"mousemoveabs",
	"mousemoverel",
	"mousescroll",
}

NAmanage.HWIDFunctionNames = NAmanage.HWIDFunctionNames or {
	"gethwid",
	"get_hwid",
	"get_user_identifier",
}

NAmanage.GetUnsafeFunctionStores = NAmanage.GetUnsafeFunctionStores or __NA_SPLIT_LAZY("part-004.lua", 184312, 185033, 0, "NA-split/common/part-004.lua:6041")

NAmanage.RConsoleFunctionNames = NAmanage.RConsoleFunctionNames or {
	"rconsoleprint",
	"rconsolewarn",
	"rconsoleerr",
	"rconsoleerror",
	"rconsoleinfo",
	"rconsoleclear",
	"rconsolecreate",
	"rconsoledestroy",
	"rconsoleclose",
	"rconsolename",
	"rconsoleinput",
}

NAmanage.RConsoleFunctionSet = NAmanage.RConsoleFunctionSet or {}
for _, name in NAmanage.RConsoleFunctionNames do
	NAmanage.RConsoleFunctionSet[name] = true
end

NAmanage.NAConsoleNormalizeTag = NAmanage.NAConsoleNormalizeTag or function(tag)
	tag = Lower(tostring(tag or "Output"))
	if tag == "warn" or tag == "warning" then
		return "Warn"
	elseif tag == "err" or tag == "error" then
		return "Error"
	elseif tag == "info" then
		return "Info"
	end
	return "Output"
end

NAmanage.NAConsoleTagColor = NAmanage.NAConsoleTagColor or function(tag)
	tag = NAmanage.NAConsoleNormalizeTag(tag)
	if tag == "Error" then
		return "#ff6464"
	elseif tag == "Warn" then
		return "#ffcc00"
	elseif tag == "Info" then
		return "#66ccff"
	end
	return "#cccccc"
end

NAmanage.NAConsoleEscapeRich = NAmanage.NAConsoleEscapeRich or function(value)
	local s = tostring(value or "")
	return ((s:gsub("&", "&amp;")):gsub("<", "&lt;")):gsub(">", "&gt;")
end

NAmanage.NAConsoleNormalizeContext = NAmanage.NAConsoleNormalizeContext or __NA_SPLIT_LAZY("part-004.lua", 186368, 187471, 0, "NA-split/common/part-004.lua:6125")

NAmanage.NAConsoleContextText = NAmanage.NAConsoleContextText or __NA_SPLIT_LAZY("part-004.lua", 187541, 188166, 0, "NA-split/common/part-004.lua:6172")

NAmanage.NAConsoleResolveSource = NAmanage.NAConsoleResolveSource or __NA_SPLIT_LAZY("part-004.lua", 188240, 188797, 0, "NA-split/common/part-004.lua:6199")

NAmanage.NAConsoleTimeInfo = NAmanage.NAConsoleTimeInfo or function(timestamp)
	local numeric = tonumber(timestamp)
	if numeric and numeric > 100000000 then
		numeric = math.floor(numeric)
		local ok, clock = pcall(os.date, "%H:%M:%S", numeric)
		if ok and clock then
			return tostring(clock), numeric
		end
	end
	local ok, clock = pcall(os.date, "%H:%M:%S")
	return (ok and tostring(clock)) or "--:--:--", numeric or (os.time and os.time() or 0)
end

NAmanage.NAConsoleRefreshRecord = NAmanage.NAConsoleRefreshRecord or __NA_SPLIT_LAZY("part-004.lua", 189337, 191748, 0, "NA-split/common/part-004.lua:6227")

NAmanage.NAConsoleRecordMatchesQuery = NAmanage.NAConsoleRecordMatchesQuery or __NA_SPLIT_LAZY("part-004.lua", 191832, 193522, 0, "NA-split/common/part-004.lua:6281")
