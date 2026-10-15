NAmanage.NAConsoleExportRecords = NAmanage.NAConsoleExportRecords or __NA_SPLIT_LAZY("part-005.lua", 70, 2670, 0, "NA-split/common/part-005.lua:1")

NAmanage.NAConsoleExport = NAmanage.NAConsoleExport or __NA_SPLIT_LAZY("part-005.lua", 2730, 3363, 0, "NA-split/common/part-005.lua:84")

NAmanage.NAConsoleWrite = NAmanage.NAConsoleWrite or __NA_SPLIT_LAZY("part-005.lua", 3421, 4086, 0, "NA-split/common/part-005.lua:100")

NAmanage.NAConsoleStructuredLog = NAmanage.NAConsoleStructuredLog or __NA_SPLIT_LAZY("part-005.lua", 4160, 4981, 0, "NA-split/common/part-005.lua:124")

NAmanage.NAConsoleClear = NAmanage.NAConsoleClear or function()
	if type(NAmanage._NAConsoleExternalClear) == "function" then
		return NAmanage._NAConsoleExternalClear()
	end
	NAStuff.NAConsoleExternalPending = {}
	return true
end

NAmanage.NAConsoleShow = NAmanage.NAConsoleShow or function()
	if NAgui and NAgui.consoleeee then
		pcall(NAgui.consoleeee)
	elseif NAUIMANAGER and NAUIMANAGER.NAconsoleFrame then
		NAUIMANAGER.NAconsoleFrame.Visible = true
		if NAmanage.centerFrame then
			pcall(NAmanage.centerFrame, NAUIMANAGER.NAconsoleFrame)
		end
	end
	return true
end

NAmanage.NAConsoleHide = NAmanage.NAConsoleHide or function()
	if NAUIMANAGER and NAUIMANAGER.NAconsoleFrame then
		NAUIMANAGER.NAconsoleFrame.Visible = false
	end
	return true
end

NAmanage.NAConsoleSetTitle = NAmanage.NAConsoleSetTitle or function(title)
	NAStuff.NAConsoleTitle = tostring(title or "")
	const frame = NAUIMANAGER and NAUIMANAGER.NAconsoleFrame
	if frame then
		const titleLabel = frame:FindFirstChild("Title", true) or frame:FindFirstChild("TextLabel", true)
		if titleLabel and titleLabel:IsA("TextLabel") then
			titleLabel.Text = NAStuff.NAConsoleTitle
		end
	end
	return true
end

NAmanage.RConsoleJoinArgs = NAmanage.RConsoleJoinArgs or function(...)
	const argc = select("#", ...)
	if argc <= 0 then
		return ""
	end
	const parts = {}
	for i = 1, argc do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	return Concat(parts, " ")
end

NAmanage.GetRConsoleWrapper = NAmanage.GetRConsoleWrapper or __NA_SPLIT_LAZY("part-005.lua", 6537, 7730, 0, "NA-split/common/part-005.lua:197")

NAmanage.SetForceRconsoleNAConsole = NAmanage.SetForceRconsoleNAConsole or __NA_SPLIT_LAZY("part-005.lua", 7810, 9658, 0, "NA-split/common/part-005.lua:241")

NAmanage.SetUnsafeFunctionsDisabled = NAmanage.SetUnsafeFunctionsDisabled or __NA_SPLIT_LAZY("part-005.lua", 9740, 11734, 0, "NA-split/common/part-005.lua:302")

NAmanage.SetFunctionGroupDisabled = NAmanage.SetFunctionGroupDisabled or __NA_SPLIT_LAZY("part-005.lua", 11812, 13675, 0, "NA-split/common/part-005.lua:366")

NAmanage.SetVirtualInputAPIDisabled = NAmanage.SetVirtualInputAPIDisabled or function(state, opts)
	return NAmanage.SetFunctionGroupDisabled(state, opts, {
		stateKey = "VirtualInputAPIDisabled";
		stateStoreKey = "VirtualInputAPIState";
		settingsKey = "disableVirtualInputAPI";
		label = "Virtual input API";
		names = NAmanage.VirtualInputFunctionNames;
	})
end

NAmanage.ApplyHWIDFunctionPolicy = NAmanage.ApplyHWIDFunctionPolicy or __NA_SPLIT_LAZY("part-005.lua", 14127, 15538, 0, "NA-split/common/part-005.lua:437")

NAmanage.SetHWIDFunctionsDisabled = NAmanage.SetHWIDFunctionsDisabled or function(state, opts)
	opts = opts or {}
	state = state == true
	NAStuff.HWIDFunctionsDisabled = state
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "disableHWIDFunctions", state)
	end
	NAmanage.ApplyHWIDFunctionPolicy({ force = true })
	if not opts.silent and DoNotif then
		DoNotif("HWID functions "..(state and "disabled" or "restored"), 2)
	end
	return state
end

NAmanage.SetHWIDSpoofEnabled = NAmanage.SetHWIDSpoofEnabled or function(state, opts)
	opts = opts or {}
	state = state == true
	NAStuff.HWIDSpoofEnabled = state
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "spoofHWID", state)
	end
	NAmanage.ApplyHWIDFunctionPolicy({ force = true })
	if not opts.silent and DoNotif then
		DoNotif("HWID spoof "..(state and "enabled" or "disabled"), 2)
	end
	return state
end

NAmanage.SetHWIDSpoofValue = NAmanage.SetHWIDSpoofValue or function(value, opts)
	opts = opts or {}
	value = tostring(value or "")
	NAStuff.HWIDSpoofValue = value
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "spoofedHWID", value)
	end
	if NAStuff.HWIDSpoofEnabled == true then
		NAmanage.ApplyHWIDFunctionPolicy({ force = true })
	end
	if not opts.silent and DoNotif then
		DoNotif("Spoofed HWID updated", 2)
	end
	return value
end

NAmanage.ApplyClientIDSpoof = NAmanage.ApplyClientIDSpoof or __NA_SPLIT_LAZY("part-005.lua", 17056, 19222, 0, "NA-split/common/part-005.lua:533")

NAmanage.SetClientIDSpoofEnabled = NAmanage.SetClientIDSpoofEnabled or __NA_SPLIT_LAZY("part-005.lua", 19298, 20060, 0, "NA-split/common/part-005.lua:608")

NAmanage.SetClientIDSpoofValue = NAmanage.SetClientIDSpoofValue or function(value, opts)
	opts = opts or {}
	value = tostring(value or "")
	NAStuff.ClientIDSpoofValue = value
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "spoofedClientID", value)
	end
	if not opts.silent and DoNotif then
		DoNotif("Spoofed Client ID updated", 2)
	end
	return value
end

NAmanage.SetSynEnv = NAmanage.SetSynEnv or __NA_SPLIT_LAZY("part-005.lua", 20517, 25846, 0, "NA-split/common/part-005.lua:645")

NAStuff.deltaPrompted = NAmanage.NASettingsGet("deltaPrompted") == true
NAStuff.deltaScriptSource = "loadstring(game:HttpGet(\"https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/DeltaCustomizationModule.luau\"))();"
NAStuff.deltaExecutor = typeof(NAStuff.deltaExecutor) == "boolean" and NAStuff.deltaExecutor or nil

NAmanage.isDeltaExecutor = __NA_SPLIT_LAZY("part-005.lua", 26174, 26778, 26207, "NA-split/common/part-005.lua:789")

function NAmanage.deltaRun()
	local ok, err = pcall(function()
		NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/DeltaCustomizationModule.luau")
	end)
	if ok then
		DoNotif("Loaded the Delta customization helper.", 3)
	else
		DoNotif("Failed to load the Delta customization helper: "..tostring(err), 5)
	end
end

NAmanage.deltaPopup = __NA_SPLIT_LAZY("part-005.lua", 27129, 28245, 27157, "NA-split/common/part-005.lua:821")

NAmanage.deltaPopup()

function NAensureFolder(path)
	if not (FileSupport and type(path) == "string") then
		return false, "no file support or invalid path"
	end
	if NAmanage.safeIsFolder(path) then
		return true
	end
	if type(isfile) == "function" and NAmanage.safeIsFile(path) and type(delfile) == "function" then
		NAmanage.safeDeleteFile(path)
	end

	local ok, err = NAmanage.safeMakeFolder(path)
	if ok then
		return true
	end

	return false, err
end

NAmanage.ensureNoMediaFile = NAmanage.ensureNoMediaFile or function()
	if not (FileSupport and NAfiles and type(NAfiles.NANOMEDIAPATH) == "string") then
		return false
	end
	if type(isfile) == "function" and NAmanage.safeIsFile(NAfiles.NANOMEDIAPATH) then
		return true
	end
	if type(writefile) ~= "function" then
		return false
	end
	const ok = NAmanage.safeWriteFile(NAfiles.NANOMEDIAPATH, "")
	return ok == true
end

-- Creates folder & files for Prefix, Plugins, and etc
if FileSupport then
	const baseOk = NAensureFolder(NAfiles.NAFILEPATH)
	if not baseOk then
		FileSupport = false
	else
		const function ensureDefaultFile(path, data)
			if not NAmanage.safeIsFile(path) then
				NAmanage.safeWriteFile(path, data)
			end
		end
		NAmanage.ensureNoMediaFile()
		if not NAmanage.safeIsFolder(NAfiles.NAWAYPOINTFILEPATH) then
			if NAensureFolder(NAfiles.NAWAYPOINTFILEPATH) then
				-- imagine if it didn't make the folder
				if NAmanage.safeIsFolder(NAfiles.NAWAYPOINTFILEPATH) then
					NamelessMigrate:Waypoints()
				end
			end
		end

		if not NAmanage.safeIsFolder(NAfiles.NAPLUGINFILEPATH) then
			NAensureFolder(NAfiles.NAPLUGINFILEPATH)
		end

		if not NAmanage.safeIsFolder(NAfiles.NAIYPLUGINFILEPATH) then
			NAensureFolder(NAfiles.NAIYPLUGINFILEPATH)
		end

		if not NAmanage.safeIsFolder(NAfiles.NAASSETSFILEPATH) then
			NAensureFolder(NAfiles.NAASSETSFILEPATH)
		end

		ensureDefaultFile(NAfiles.NAALIASPATH, "{}")
		ensureDefaultFile(NAfiles.NAUSERBUTTONSPATH, Services.HttpService:JSONEncode({}))
		ensureDefaultFile(NAfiles.NACOMMANDKEYBINDS, Services.HttpService:JSONEncode({}))
		ensureDefaultFile(NAfiles.NAFLYBINDSPATH, Services.HttpService:JSONEncode({}))
		ensureDefaultFile(NAfiles.NAAUTOEXECPATH, Services.HttpService:JSONEncode({ commands = {}, args = {} }))
		ensureDefaultFile(NAfiles.NAJOINLEAVE, Services.HttpService:JSONEncode(NAmanage.jlDef))
		ensureDefaultFile(NAfiles.NABINDERS, "{}")
		ensureDefaultFile(NAfiles.NATEXTCHATSETTINGSPATH, Services.HttpService:JSONEncode(NAStuff.ChatSettings))
	end

	NAmanage.NASettingsEnsure()
end

InitUIStroke = __NA_SPLIT_LAZY("part-005.lua", 30860, 31501, 30881, "NA-split/common/part-005.lua:941")

NAmanage.topbar_readMode=function()
	const mode = NAmanage.NASettingsGet("topbarMode")
	return mode == "side" and "side" or "bottom"
end

NAmanage.topbar_writeMode=function(m)
	if m ~= "side" then
		m = "bottom"
	end
	NAmanage.NASettingsSet("topbarMode", m)
end

NAmanage.topbar_readDock=function()
	const dock = NAmanage.NASettingsGet("topbarDock")
	return dock == "bottom" and "bottom" or "top"
end

NAmanage.topbar_writeDock=function(dock)
	if dock ~= "bottom" then
		dock = "top"
	end
	NAmanage.NASettingsSet("topbarDock", dock)
end

NAmanage.GetWPPath=function()
	if not game.PlaceId or type(game.PlaceId) ~= "number" then
		repeat Wait() until type(game.PlaceId) == "number"
	end
	return ("%s/WP_%s.json"):format(
		NAfiles.NAWAYPOINTFILEPATH,
		tostring(game.PlaceId)
	)
end

NAmanage.mPosVector = function()
	return Vector2.new(mouse.X, mouse.Y)
end

NAmanage.worlScreen=function(obj)
	const vec = Services.Workspace.CurrentCamera:WorldToScreenPoint(obj.Position)
	return Vector2.new(vec.X, vec.Y)
end

NAmanage.getPlrCursor = __NA_SPLIT_LAZY("part-005.lua", 32584, 33100, 0, "NA-split/common/part-005.lua:1011")

WPPath = NAmanage.GetWPPath()
bindersPath = NAfiles.NABINDERS

NAmanage.ESPSettingsState = type(NAmanage.ESPSettingsState) == "table" and NAmanage.ESPSettingsState or {
	loaded = false;
	loading = false;
	saving = false;
	skippedBeforeLoad = false;
}
NAmanage.ESPSettingsLoaded = NAmanage.ESPSettingsState.loaded == true

NAmanage.LoadESPSettings = __NA_SPLIT_LAZY("part-005.lua", 33465, 53579, 0, "NA-split/common/part-005.lua:1041")

NAmanage.SaveESPSettings = __NA_SPLIT_LAZY("part-005.lua", 53611, 65336, 0, "NA-split/common/part-005.lua:1416")

NAmanage.ESP_LocatorRegisterArrow = function(key, frame, label)
	if not key or not frame then return end
	NAStuff.ESP_LocatorArrows[key] = {
		frame = frame,
		label = label,
	}
end

NAmanage.ESP_LocatorRemoveArrow = function(key)
	const d = NAStuff.ESP_LocatorArrows[key]
	if not d then return end
	if NAmanage.ESP_LocatorDisposeHolder then
		NAmanage.ESP_LocatorDisposeHolder(d)
	end
	NAStuff.ESP_LocatorArrows[key] = nil
end

NAmanage.ESP_LocatorApplyFlags = __NA_SPLIT_LAZY("part-005.lua", 65820, 66871, 0, "NA-split/common/part-005.lua:1585")

NAmanage.ESP_SetLocatorEnabled = function(on)
	NAStuff.ESP_LocatorEnabled = on == true
	if NAStuff.ESP_LocatorEnabled then
		NAmanage.ESP_LocatorEnable(true)
	else
		NAmanage.ESP_LocatorDisable()
	end
	NAmanage.ESP_LocatorApplyFlags()
	NAmanage.SaveESPSettings()
end

NAmanage.ESP_SetLocatorShowText = function(on)
	NAStuff.ESP_LocatorShowText = on == true
	NAmanage.ESP_LocatorApplyFlags()
	NAmanage.SaveESPSettings()
end

NAmanage.ESP_PlayerLocatorRegisterArrow = function(key, frame, label)
	if not key or not frame then return end
	NAStuff.ESP_PlayerLocatorArrows = NAStuff.ESP_PlayerLocatorArrows or {}
	NAStuff.ESP_PlayerLocatorArrows[key] = {
		frame = frame,
		label = label,
	}
end

NAmanage.ESP_PlayerLocatorRemoveArrow = function(key)
	const arrows = NAStuff.ESP_PlayerLocatorArrows
	if not arrows then return end
	const d = arrows[key]
	if not d then return end
	if NAmanage.ESP_LocatorDisposeHolder then
		NAmanage.ESP_LocatorDisposeHolder(d)
	end
	arrows[key] = nil
end

NAmanage.ESP_PlayerLocatorApplyFlags = __NA_SPLIT_LAZY("part-005.lua", 67937, 69092, 0, "NA-split/common/part-005.lua:1665")

NAmanage.ESP_SetPlayerLocatorEnabled = function(on)
	NAStuff.ESP_PlayerLocatorEnabled = on == true
	if NAStuff.ESP_PlayerLocatorEnabled then
		NAmanage.ESP_PlayerLocatorEnable(true)
	else
		NAmanage.ESP_PlayerLocatorDisable()
	end
	NAmanage.ESP_PlayerLocatorApplyFlags()
	NAmanage.SaveESPSettings()
end

NAmanage.ESP_SetPlayerLocatorShowText = function(on)
	NAStuff.ESP_PlayerLocatorShowText = on == true
	NAmanage.ESP_PlayerLocatorApplyFlags()
	NAmanage.SaveESPSettings()
end

NAmanage.ScheduleBinderHookRefresh = NAmanage.ScheduleBinderHookRefresh or function()
	if NAmanage._binderHookRefreshQueued then
		return
	end
	NAmanage._binderHookRefreshQueued = true
	Defer(function()
		NAmanage._binderHookRefreshQueued = false
		if type(NAmanage.RefreshBinderHooks) == "function" then
			NAmanage.RefreshBinderHooks()
		end
	end)
end

NAmanage.SaveBinders=function()
	if FileSupport then
		NAmanage.safeWriteFile(bindersPath, Services.HttpService:JSONEncode(Bindings))
	end
	if type(NAmanage.ScheduleBinderHookRefresh) == "function" then
		NAmanage.ScheduleBinderHookRefresh()
	end
end

NAmanage.BinderEntryText=function(entry)
	if type(entry) == "string" then
		return entry
	end
	if type(entry) == "table" then
		const text = entry.cmd or entry.command or entry.text or entry.value or entry[1]
		if type(text) == "string" then
			return text
		end
	end
	return ""
end

NAmanage.BinderEntryDisabled=function(entry)
	return type(entry) == "table" and (entry.disabled == true or entry.enabled == false)
end

NAmanage.BinderMakeEntry=function(text, disabled)
	text = NAmanage.BinderEntryText(text)
	if disabled == true then
		return { cmd = text; disabled = true }
	end
	return text
end

NAmanage.BinderSetDisabled=function(evName, index, disabled)
	const list = Bindings and Bindings[evName]
	if type(list) ~= "table" then
		return false
	end
	const entry = list[index]
	const text = NAmanage.BinderEntryText(entry)
	if text == "" then
		return false
	end
	list[index] = NAmanage.BinderMakeEntry(text, disabled == true)
	NAmanage.SaveBinders()
	return true
end

NAmanage.BinderCounts=function(evName)
	const list = Bindings and Bindings[evName]
	local active = 0
	local total = 0
	if type(list) ~= "table" then
		return active, total
	end
	for _, entry in list do
		if NAmanage.BinderEntryText(entry) ~= "" then
			total += 1
			if not NAmanage.BinderEntryDisabled(entry) then
				active += 1
			end
		end
	end
	return active, total
end

NAStuff.CKBA = NAStuff.CKBA or {
	ctrl = "Ctrl";
	control = "Ctrl";
	leftcontrol = "Ctrl";
	rightcontrol = "Ctrl";
	lctrl = "Ctrl";
	rctrl = "Ctrl";
	shift = "Shift";
	leftshift = "Shift";
	rightshift = "Shift";
	lshift = "Shift";
	rshift = "Shift";
	alt = "Alt";
	option = "Alt";
	leftalt = "Alt";
	rightalt = "Alt";
	lalt = "Alt";
	ralt = "Alt";
}
NAStuff.CKBO = NAStuff.CKBO or {"Ctrl", "Shift", "Alt"}
NAStuff.CKBM = NAStuff.CKBM or {
	LeftControl = "Ctrl";
	RightControl = "Ctrl";
	LeftShift = "Shift";
	RightShift = "Shift";
	LeftAlt = "Alt";
	RightAlt = "Alt";
}
NAStuff.CKBX = NAStuff.CKBX or {
	leftclick = "LeftClick";
	leftmouse = "LeftClick";
	mouse1 = "LeftClick";
	mousebutton1 = "LeftClick";
	lmb = "LeftClick";
	rightclick = "RightClick";
	rightmouse = "RightClick";
	mouse2 = "RightClick";
	mousebutton2 = "RightClick";
	rmb = "RightClick";
}
NAStuff.CKBL = NAStuff.CKBL or nil

NAmanage.CKBMap = function()
	if NAStuff.CKBL then
		return NAStuff.CKBL
	end
	const lut = {}
	local ok, items = pcall(function()
		return Enum.KeyCode:GetEnumItems()
	end)
	if ok and type(items) == "table" then
		for _, item in items do
			lut[Lower(item.Name)] = item.Name
		end
	end
	for alias, name in NAStuff.CKBX do
		lut[alias] = name
	end
	NAStuff.CKBL = lut
	return lut
end

NAmanage.CKBKey = function(tok)
	if type(tok) ~= "string" or tok == "" then
		return nil
	end
	const lut = NAmanage.CKBMap()
	const name = lut[Lower(tok)]
	if name then
		return name
	end
	local ok, direct = pcall(function()
		return Enum.KeyCode[tok]
	end)
	if ok and direct then
		return direct.Name
	end
	const alias = NAStuff.CKBX[Lower(tok)]
	if alias then
		return alias
	end
	return nil
end

NAmanage.CKBNorm = __NA_SPLIT_LAZY("part-005.lua", 73411, 74569, 0, "NA-split/common/part-005.lua:1893")

NAmanage.CKBBind = __NA_SPLIT_LAZY("part-005.lua", 74593, 75745, 0, "NA-split/common/part-005.lua:1949")

NAmanage.CKBRel = __NA_SPLIT_LAZY("part-005.lua", 75768, 76350, 0, "NA-split/common/part-005.lua:1981")

NAmanage.CKBRes = __NA_SPLIT_LAZY("part-005.lua", 76373, 77082, 0, "NA-split/common/part-005.lua:2009")

NAmanage.CanUseCommandKeybinds = function(showNotif)
	const UIS = Services.UserInputService
	const allowed = UIS and UIS.KeyboardEnabled == true
	if not allowed and showNotif then
		DoNotif("Command Keybinds require keyboard input.", 2)
	end
	return allowed and true or false
end

NAmanage.RunPicker = function(config, choice)
	if choice == nil or tostring(choice) == "" then
		return Window(config)
	end
	const query = Lower(tostring(choice))
	for _, btn in config.Buttons or {} do
		if Lower(tostring(btn.Value or btn.Text or "")) == query then
			return btn.Callback()
		end
	end
	DoNotif("No matching option for "..tostring(config.Title or "command")..": "..tostring(choice), 3)
end

NAmanage.KeybindPreset = __NA_SPLIT_LAZY("part-005.lua", 77822, 80254, 0, "NA-split/common/part-005.lua:2062")

NAmanage.SaveCommandKeybinds=__NA_SPLIT_LAZY("part-005.lua", 80288, 81493, 0, "NA-split/common/part-005.lua:2131")

NAmanage.ApplyCommandKeybinds=__NA_SPLIT_LAZY("part-005.lua", 81528, 93302, 0, "NA-split/common/part-005.lua:2180")

NAmanage.LoadCommandKeybinds=__NA_SPLIT_LAZY("part-005.lua", 93336, 95646, 0, "NA-split/common/part-005.lua:2634")

originalIO.deepCopyTable=function(value)
	if type(value) ~= "table" then return value end
	const copy = {}
	for k, v in value do
		copy[k] = originalIO.deepCopyTable(v)
	end
	return copy
end

originalIO.safeDeleteFile=function(path)
	if type(path) ~= "string" then
		return false, "Invalid file path."
	end
	if not (delfile and isfile) then
		return false, "File deletion not supported by this executor."
	end
	if not isfile(path) then
		return true, "File already removed."
	end
	local ok, err = pcall(delfile, path)
	if not ok then
		return false, err or "Failed to delete file."
	end
	return true, "File deleted."
end

originalIO.safeClearFolder=__NA_SPLIT_LAZY("part-005.lua", 96326, 98279, 0, "NA-split/common/part-005.lua:2743")

NAStuff.clnExtMap = NAStuff.clnExtMap or {
	json = "JSON Source File",
	txt = "Text Source File",
	lua = "Luau Script",
	luau = "Luau Script",
	log = "Log File",
	cfg = "Config File",
	ini = "Config File",
	dat = "Data File",
	png = "PNG Image",
	jpg = "JPEG Image",
	jpeg = "JPEG Image",
	webp = "WebP Image",
	bmp = "Bitmap Image",
	mp3 = "MP3 Audio",
	wav = "WAV Audio",
	ogg = "OGG Audio",
}

function NAmanage.clnBase(path)
	return tostring(path):match("([^/\\]+)$") or tostring(path)
end

function NAmanage.clnDisp(path, kind)
	if kind == "folder" then
		return "Folder"
	end
	const name = NAmanage.clnBase(path)
	const ext = name:match("%.([^%.]+)$")
	if not ext then
		return "File"
	end
	const extLower = Lower(ext)
	return NAStuff.clnExtMap[extLower] or (string.upper(extLower).." File")
end

NAmanage.clnList = __NA_SPLIT_LAZY("part-005.lua", 99123, 100313, 99148, "NA-split/common/part-005.lua:2848")

NAmanage.buildSettingsCleanupButtons = __NA_SPLIT_LAZY("part-005.lua", 100318, 101189, 100363, "NA-split/common/part-005.lua:2894")

NAmanage.openSettingsCleanupPopup = __NA_SPLIT_LAZY("part-005.lua", 101194, 101814, 101236, "NA-split/common/part-005.lua:2927")

opt.chatTranslateEnabled = NAmanage.NASettingsGet("chatTranslate")
opt.chatTranslateTarget = NAmanage.NASettingsGet("chatTranslateTarget")
opt.settingsTranslateTarget = NAmanage.NASettingsGet("settingsTranslateTarget")
NAStuff.AutoExecEnabled = NAmanage.NASettingsGet("autoExecEnabled")
NAStuff.UserButtonsAutoLoad = NAmanage.NASettingsGet("userButtonsAutoLoad")
NAStuff.CmdBar2AutoRun = NAmanage.NASettingsGet("cmdbar2AutoRun")
do
	const savedCmdInputSafeMode = NAmanage.NASettingsGet("cmdInputSafeMode")
	if savedCmdInputSafeMode ~= nil then
		NAStuff.CmdInputSafeMode = savedCmdInputSafeMode ~= false
	else
		NAStuff.CmdInputSafeMode = IsOnPC == true and IsOnMobile ~= true
	end
end
NAStuff.HideCmdAutofill = NAmanage.NASettingsGet("hideCmdAutofill") == true
NAStuff.SFWMode = NAmanage.NASettingsGet("sfwMode") ~= false
NAStuff.LegacyCommandUI = NAmanage.NASettingsGet("legacyCommandUI") == true
NAStuff.LegacyHorizontalSettingsTabs = NAmanage.NASettingsGet("legacyHorizontalSettingsTabs") == true
NAStuff.SettingsSidebarCompactMode = NAmanage.NASettingsGet("compactVerticalSettingsTabs") == true
NAStuff.LoopMethodOptions = { "PostSimulation", "PreSimulation", "RenderStepped", "Heartbeat" }
NAStuff.LoopMethod = NAmanage.NASettingsGet("loopMethod") or "PostSimulation"
NAStuff.ManagementAutoRefresh = NAmanage.NASettingsGet("managementAutoRefresh") == true
NAStuff.ManagementRefreshInterval = math.clamp(tonumber(NAmanage.NASettingsGet("managementRefreshInterval")) or 2, 0.5, 10)
NAStuff.ManagementLogLines = math.clamp(math.floor(tonumber(NAmanage.NASettingsGet("managementLogLines")) or 100), 10, 1000)
NAStuff.ManagementLogFilter = tostring(NAmanage.NASettingsGet("managementLogFilter") or "All")
NAStuff.MCP = type(NAStuff.MCP) == "table" and NAStuff.MCP or {}
NAStuff.MCP.notifyCommands = NAmanage.NASettingsGet("mcpNotifyActivity") ~= false
NAStuff.MCP.notifyReads = NAmanage.NASettingsGet("mcpNotifyReads") ~= false
NAStuff.MCP.allowUIAccess = NAmanage.NASettingsGet("mcpAllowUIAccess") == true
NAStuff.MCP.commandPrediction = NAmanage.NASettingsGet("mcpCommandPrediction") == true
NAStuff.AutoInteractMethod = NAmanage.NASettingsGet("autoInteractMethod") or NAStuff.AutoInteractMethod or "PostSimulation"
NAStuff.AutoFireRemoteMethod = NAmanage.NASettingsGet("autoFireRemoteMethod") or NAStuff.AutoFireRemoteMethod or "PostSimulation"
NAStuff.NetworkPauseDisabled = NAmanage.NASettingsGet("networkPauseDisabled")
NAStuff.UnsafeFunctionsDisabled = NAmanage.NASettingsGet("disableUnsafeFunctions") == true
NAStuff.VirtualInputAPIDisabled = NAmanage.NASettingsGet("disableVirtualInputAPI") == true
NAStuff.HWIDFunctionsDisabled = NAmanage.NASettingsGet("disableHWIDFunctions") == true
NAStuff.HWIDSpoofEnabled = NAmanage.NASettingsGet("spoofHWID") == true
NAStuff.HWIDSpoofValue = tostring(NAmanage.NASettingsGet("spoofedHWID") or "")
NAStuff.ClientIDSpoofEnabled = NAmanage.NASettingsGet("spoofClientID") == true
NAStuff.ClientIDSpoofValue = tostring(NAmanage.NASettingsGet("spoofedClientID") or "")
NAStuff.SynEnvEnabled = NAmanage.NASettingsGet("synEnv") == true
NAStuff.ForceRconsoleNAConsole = NAmanage.NASettingsGet("forceRconsoleNAConsole") ~= false
NAStuff.FriendRequestAutoDismiss = NAmanage.NASettingsGet("friendRequestAutoDismiss")
NAStuff.StreamerModeEnabled = NAmanage.NASettingsGet("streamerMode") == true
NAStuff.PurchasePromptsDisabled = NAmanage.NASettingsGet("purchasePromptsDisabled")
NAStuff.Order66PurchaseBlock = NAmanage.NASettingsGet("order66PurchaseBlock") == true
NAStuff.CmdIntegrationAutoRun = NAmanage.NASettingsGet("cmdIntegrationAutoRun")
NAStuff.CmdIntegrationRoutingMode = NAmanage.CmdIntegrationNormalizeMode(NAmanage.NASettingsGet("cmdIntegrationRoutingMode") or NAStuff.CmdIntegrationRoutingMode)
NAStuff.CmdIntegrationExposeGateway = NAmanage.NASettingsGet("cmdIntegrationExposeGateway") ~= false
NAStuff.CmdIntegrationUseNotifications = NAmanage.NASettingsGet("cmdIntegrationUseNotifications") ~= false
NAStuff.CmdIntegrationMirrorNotifications = NAmanage.NASettingsGet("cmdIntegrationMirrorNotifications") == true
NAStuff.IYIntegrationAutoRun = NAmanage.NASettingsGet("iyIntegrationAutoRun") == true
NAStuff.IYIntegrationRoutingMode = NAmanage.IYIntegrationNormalizeMode(NAmanage.NASettingsGet("iyIntegrationRoutingMode") or NAStuff.IYIntegrationRoutingMode)
NAStuff.IYIntegrationExposeGateway = NAmanage.NASettingsGet("iyIntegrationExposeGateway") ~= false
NAStuff.IYIntegrationMirrorNotifications = NAmanage.NASettingsGet("iyIntegrationMirrorNotifications") == true
NAStuff.AutoPreloadAssets = NAmanage.NASettingsGet("autoPreloadAssets")
NAStuff.LightingStyleAutomation = NAmanage.NASettingsGet("lightingStyleAutomation") == true
NAStuff.LightingStyleAutomationStyle = NAmanage.NASettingsGet("lightingStyleAutomationStyle") or "Soft"
NAStuff.PauseVoxelizerLighting = NAmanage.NASettingsGet("pauseVoxelizerLighting") == true
NAStuff.FastParticleEffects = NAmanage.NASettingsGet("fastParticleEffects") == true
NAStuff.StaffwatchIgnoreLocal = NAmanage.NASettingsGet("staffwatchIgnoreLocal") ~= false
NAStuff.StaffwatchHighlightEnabled = NAmanage.NASettingsGet("staffwatchHighlight") ~= false
NAStuff.StaffwatchOverrideESP = NAmanage.NASettingsGet("staffwatchOverrideESP") ~= false
NAStuff.StaffwatchMarkerColor = NAmanage.NASettingsGet("staffwatchMarkerColor")
NAStuff.SafeSpeedMethod = NAmanage.NASettingsGet("safeSpeedMethod") ~= false
NAStuff.EnhancedPhysicsReplication = NAmanage.NASettingsGet("enhancedPhysicsReplication") == true
NAStuff.SafeJumpMethod = NAmanage.NASettingsGet("safeJumpMethod") ~= false
NAStuff.CustomMovementSounds = NAStuff.CustomMovementSounds or {}
NAStuff.CustomMovementSounds.Enabled = NAmanage.NASettingsGet("customMovementSoundsEnabled") == true
NAStuff.CustomMovementSounds.WalkInput = tostring(NAmanage.NASettingsGet("customMovementSoundsWalk") or "")
NAStuff.CustomMovementSounds.JumpInput = tostring(NAmanage.NASettingsGet("customMovementSoundsJump") or "")
NAStuff.CustomMovementSounds.FallInput = tostring(NAmanage.NASettingsGet("customMovementSoundsFall") or "")
NAStuff.CustomMovementSounds.LandInput = tostring(NAmanage.NASettingsGet("customMovementSoundsLand") or "")
NAStuff.CustomMovementSounds.Volume = math.clamp(tonumber(NAmanage.NASettingsGet("customMovementSoundsVolume")) or 1, 0, 10)
NAStuff.AssetLoadMode = NAmanage.NASettingsGet("assetLoadMode") or NAStuff.AssetLoadMode
NAStuff.SaveInstanceConfig = {
	safeMode = NAmanage.NASettingsGet("saveInstanceSafeMode") == true;
	shutdownWhenDone = NAmanage.NASettingsGet("saveInstanceShutdownWhenDone") == true;
	antiIdle = NAmanage.NASettingsGet("saveInstanceAntiIdle") ~= false;
	showStatus = NAmanage.NASettingsGet("saveInstanceShowStatus") ~= false;
	readMe = NAmanage.NASettingsGet("saveInstanceReadMe") ~= false;
	debugMode = NAmanage.NASettingsGet("saveInstanceDebugMode") == true;
	debugLog = NAmanage.NASettingsGet("saveInstanceDebugLog") == true;
	anonymous = NAmanage.NASettingsGet("saveInstanceAnonymous") == true;
	mode = tostring(NAmanage.NASettingsGet("saveInstanceMode") or "optimized");
	decompile = NAmanage.NASettingsGet("saveInstanceDecompile") ~= false;
	scriptCache = NAmanage.NASettingsGet("saveInstanceScriptCache") ~= false;
	decompileTimeout = math.clamp(tonumber(NAmanage.NASettingsGet("saveInstanceDecompileTimeout")) or 10, 1, 120);
	decompileJobless = NAmanage.NASettingsGet("saveInstanceDecompileJobless") == true;
	saveBytecode = NAmanage.NASettingsGet("saveInstanceSaveBytecode") == true;
	decompilePrepass = NAmanage.NASettingsGet("saveInstanceDecompilePrepass") == true;
	prepassConcurrency = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("saveInstancePrepassConcurrency")) or 24) + 0.5), 1, 128);
	prepassRateGap = math.max(0, tonumber(NAmanage.NASettingsGet("saveInstancePrepassRateGap")) or 0.12);
	prepassApiUrl = tostring(NAmanage.NASettingsGet("saveInstancePrepassApiUrl") or "https://api.lua.expert/decompile");
	prepassMaxScripts = math.max(1, math.floor((tonumber(NAmanage.NASettingsGet("saveInstancePrepassMaxScripts")) or 6000) + 0.5));
	saveCacheInterval = math.max(0, math.floor((tonumber(NAmanage.NASettingsGet("saveInstanceSaveCacheInterval")) or 56320) + 0.5));
	nilInstances = NAmanage.NASettingsGet("saveInstanceNilInstances") == true;
	ignoreDefaultProperties = NAmanage.NASettingsGet("saveInstanceIgnoreDefaultProperties") ~= false;
	ignoreNotArchivable = NAmanage.NASettingsGet("saveInstanceIgnoreNotArchivable") ~= false;
	ignorePropertiesOfNotScriptsOnScriptsMode = NAmanage.NASettingsGet("saveInstanceIgnorePropertiesOfNotScriptsOnScriptsMode") == true;
	ignoreSpecialProperties = NAmanage.NASettingsGet("saveInstanceIgnoreSpecialProperties") == true;
	useUGCValidationService = NAmanage.NASettingsGet("saveInstanceUseUGCValidationService") ~= false;
	isolateStarterPlayer = NAmanage.NASettingsGet("saveInstanceIsolateStarterPlayer") == true;
	isolatePlayers = NAmanage.NASettingsGet("saveInstanceIsolatePlayers") == true;
	isolateLocalPlayer = NAmanage.NASettingsGet("saveInstanceIsolateLocalPlayer") == true;
	isolateLocalPlayerCharacter = NAmanage.NASettingsGet("saveInstanceIsolateLocalPlayerCharacter") == true;
	savePlayerCharacters = NAmanage.NASettingsGet("saveInstanceSavePlayerCharacters") == true;
	saveNotCreatable = NAmanage.NASettingsGet("saveInstanceSaveNotCreatable") == true;
	alternativeWritefile = NAmanage.NASettingsGet("saveInstanceAlternativeWritefile") ~= false;
	ignoreDefaultPlayerScripts = NAmanage.NASettingsGet("saveInstanceIgnoreDefaultPlayerScripts") ~= false;
	ignoreSharedStrings = NAmanage.NASettingsGet("saveInstanceIgnoreSharedStrings") ~= false;
	sharedStringOverwrite = NAmanage.NASettingsGet("saveInstanceSharedStringOverwrite") == true;
	treatUnionsAsParts = NAmanage.NASettingsGet("saveInstanceTreatUnionsAsParts") == true;
	setStreaming = NAmanage.NASettingsGet("saveInstanceSetStreaming") == true;
	streamingAreaSize = math.max(1, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingAreaSize")) or 10000);
	streamingRadius = math.max(1, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingRadius")) or 1024);
	streamingTimeout = math.max(1, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingTimeout")) or 20);
	streamingConcurrency = math.max(0, math.floor((tonumber(NAmanage.NASettingsGet("saveInstanceStreamingConcurrency")) or 0) + 0.5));
	streamingSlices = math.max(1, math.floor((tonumber(NAmanage.NASettingsGet("saveInstanceStreamingSlices")) or 2) + 0.5));
	streamingMaxTime = math.max(0, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingMaxTime")) or 0);
	streamingChunkWait = math.max(1, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingChunkWait")) or 12);
	streamingSettleTime = math.max(0, tonumber(NAmanage.NASettingsGet("saveInstanceStreamingSettleTime")) or 5);
	neutralizeLighting = NAmanage.NASettingsGet("saveInstanceNeutralizeLighting") == true;
	exportObj = NAmanage.NASettingsGet("saveInstanceExportObj") == true;
	decompileIgnore = tostring(NAmanage.NASettingsGet("saveInstanceDecompileIgnore") or "Chat,CoreGui,CorePackages");
	ignoreList = tostring(NAmanage.NASettingsGet("saveInstanceIgnoreList") or "CoreGui,CorePackages");
	ignoreProperties = tostring(NAmanage.NASettingsGet("saveInstanceIgnoreProperties") or "");
	notCreatableFixes = tostring(NAmanage.NASettingsGet("saveInstanceNotCreatableFixes") or "Player,PlayerScripts,PlayerGui,TouchTransmitter");
	extraOptionsJson = tostring(NAmanage.NASettingsGet("saveInstanceExtraOptionsJson") or "");
	fileNameFormat = tostring(NAmanage.NASettingsGet("saveInstanceFileNameFormat") or "{placeName}_{timestamp}");
}

pcall(NAmanage.SetAssetLoadMode, NAStuff.AssetLoadMode)
pcall(NAmanage.SetUnsafeFunctionsDisabled, NAStuff.UnsafeFunctionsDisabled == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.SetVirtualInputAPIDisabled, NAStuff.VirtualInputAPIDisabled == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.SetHWIDFunctionsDisabled, NAStuff.HWIDFunctionsDisabled == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.SetClientIDSpoofEnabled, NAStuff.ClientIDSpoofEnabled == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.SetSynEnv, NAStuff.SynEnvEnabled == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.SetForceRconsoleNAConsole, NAStuff.ForceRconsoleNAConsole == true, {
	save = false;
	silent = true;
	force = true;
})
pcall(NAmanage.setStreamerMode, NAStuff.StreamerModeEnabled == true, {
	save = false;
	silent = true;
	force = true;
})

NAmanage.loadIntegration=__NA_SPLIT_LAZY("part-005.lua", 114522, 118397, 0, "NA-split/common/part-005.lua:3120")
NAmanage.loadIntegration()

NAStuff.CmdBar2Width = NAmanage.CmdBar2ClampValue(NAmanage.NASettingsGet("cmdbar2Width"), NAStuff.CmdBar2.minWidth, NAStuff.CmdBar2.maxWidth, NAStuff.CmdBar2.defaultWidth)
NAStuff.CmdBar2Height = NAmanage.CmdBar2ClampValue(NAmanage.NASettingsGet("cmdbar2Height"), NAStuff.CmdBar2.minHeight, NAStuff.CmdBar2.maxHeight, NAStuff.CmdBar2.defaultHeight)
_na_env.NAFreecamKeybindEnabled = NAmanage.NASettingsGet("freecamKeybind")
_na_env.NADebugDontRenderKeybindEnabled = NAmanage.NASettingsGet("debugDontRenderKeybind") == true
NAStuff.tpDelay = math.clamp(tonumber(NAmanage.NASettingsGet("tpDelay")) or 0.2, 0, 5)
NAStuff.FreecamSpeed = math.clamp(tonumber(NAmanage.NASettingsGet("freecamSpeed")) or 5, 0.05, 20)
if NAFreecam and NAFreecam.SetSpeed then
	NAFreecam.SetSpeed(math.clamp(NAStuff.FreecamSpeed / 5, 0.01, 4))
end
NAStuff.MobileFlyAutoEnableOnRun = NAmanage.NASettingsGet("mobileFlyAutoEnableOnRun") ~= false
NAStuff.FlyNoVelocityClamp = NAmanage.NASettingsGet("flyNoVelocityClamp") == true
NAStuff.CFlyVisualizerOn = NAmanage.NASettingsGet("cFlyVisualizer") ~= false
NAStuff.LowEndMode = NAmanage.NASettingsGet("lowEndUiMode") == true
NAStuff.CustomTeleportGuiEnabled = NAmanage.NASettingsGet("customTeleportGui") ~= false
NAStuff.CustomTeleportGuiGameTeleportsEnabled = NAmanage.NASettingsGet("customTeleportGuiGameTeleports") == true
NAStuff.PluginAutoLoad = NAmanage.NASettingsGet("pluginAutoLoad") ~= false
NAStuff.PluginSettingsUIEnabled = NAmanage.NASettingsGet("pluginAllowSettingsUI") ~= false
NAHideStartup = NAmanage.NASettingsGet("hideStartup") == true
NAStuff.HideStartup = NAHideStartup

NAStuff.AutoInteractDistanceEnabled = true
NAStuff.AutoInteractExtraRange = 5
NAStuff.AutoInteractDefaultInterval = math.clamp(tonumber(NAStuff.AutoInteractDefaultInterval) or 0.1, 0, 1)
NAStuff.AutoFireRemoteDefaultInterval = math.clamp(tonumber(NAStuff.AutoFireRemoteDefaultInterval) or NAStuff.AutoInteractDefaultInterval or 0.1, 0, 1)
do
	local n = tonumber(NAmanage.NASettingsGet("clickTouchMaxDistance"))
	if n == nil then
		n = tonumber(NAStuff.ClickTouchMaxDistance) or 1024
	end
	n = math.floor(n + 0.5)
	NAStuff.ClickTouchMaxDistance = (n <= 0) and 0 or math.clamp(n, 50, 5000)
end
NAStuff.ClickTouchScreenRadius = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("clickTouchScreenRadius")) or NAStuff.ClickTouchScreenRadius or 18) + 0.5), 2, 80)
NAStuff.ClickTouchBlockedByCollide = NAmanage.NASettingsGet("clickTouchBlockedByCollide") == true
NAStuff.ClickTouchIgnoreNonCollideBlockers = NAmanage.NASettingsGet("clickTouchIgnoreNonCollideBlockers") ~= false
NAStuff.ClickTouchInvisibleFallback = NAmanage.NASettingsGet("clickTouchInvisibleFallback") ~= false
NAStuff.ClickTouchAlwaysOnTop = NAmanage.NASettingsGet("clickTouchAlwaysOnTop") == true
NAStuff.RobloxDevConsoleCopyButtonsEnabled = NAStuff.RobloxDevConsoleCopyButtonsEnabled ~= false
NAStuff.NAConsoleMasterEnabled = NAStuff.NAConsoleMasterEnabled ~= false
NAStuff.DevConsoleTimestamps = NAStuff.DevConsoleTimestamps ~= false
NAStuff.DevConsoleCollapseDuplicates = NAStuff.DevConsoleCollapseDuplicates ~= false
NAStuff.DevConsoleShowSource = NAStuff.DevConsoleShowSource ~= false
NAStuff.DevConsoleCopyContext = NAStuff.DevConsoleCopyContext ~= false
NAStuff.CrosshairColor = NAStuff.CrosshairColor or Color3.new(1, 1, 1)
NAStuff.CrosshairEnabled = NAStuff.CrosshairEnabled == true
NAStuff.CrosshairSize = NAStuff.CrosshairSize or 8
NAStuff.CrosshairThickness = NAStuff.CrosshairThickness or 2
NAStuff.CrosshairGap = math.clamp(tonumber(NAStuff.CrosshairGap) or 2, 0, 30)
NAStuff.CrosshairShowCenter = NAStuff.CrosshairShowCenter ~= false
NAStuff.MobileCamSensEnabled = NAStuff.MobileCamSensEnabled == true
NAStuff.MobileCamSensitivity = math.clamp(tonumber(NAStuff.MobileCamSensitivity) or 1, 0.2, 4)
NAStuff.OffVisOn = NAStuff.OffVisOn ~= false
NAStuff.OffsetCustomization = NAmanage.NASettingsGet("offsetCustomization")
if type(NAStuff.OffsetCustomization) ~= "table" then
	NAStuff.OffsetCustomization = {
		positionX = 0;
		positionY = -15;
		positionZ = 0;
		rotationX = 0;
		rotationY = 0;
		rotationZ = 0;
		preset = "Custom";
	}
end
NAStuff.OffVisAcc = NAStuff.OffVisAcc ~= false
NAStuff.OffVisFTr = math.clamp(tonumber(NAStuff.OffVisFTr) or 0.82, 0, 1)
NAStuff.OffVisOTr = math.clamp(tonumber(NAStuff.OffVisOTr) or 0.15, 0, 1)
NAStuff.DevConsoleLogLimit = math.clamp(math.floor((tonumber(NAStuff.DevConsoleLogLimit) or 1200) + 0.5), 200, 5000)
NAStuff.DevConsoleQueueLimit = math.clamp(math.floor((tonumber(NAStuff.DevConsoleQueueLimit) or 600) + 0.5), 100, 4000)
NAStuff.DevConsoleOverscan = math.clamp(math.floor((tonumber(NAStuff.DevConsoleOverscan) or 320) + 0.5), 60, 2000)

if FileSupport then
	NAStuff.prefixCheck = NAmanage.NASettingsGet("prefix")
	NAsavedScale = NAmanage.NASettingsGet("buttonSize")
	NAUISavedScale = NAmanage.NASettingsGet("uiScale")
	NAQoTEnabled = NAmanage.NASettingsGet("queueOnTeleport")
	NAStuff.nuhuhNotifs = NAmanage.NASettingsGet("notifsToggle")
	const savedTweenSpeed = NAmanage.NASettingsGet("tweenSpeed")
	if type(savedTweenSpeed) == "number" and savedTweenSpeed > 0 then
		NAStuff.tweenSpeed = savedTweenSpeed
	end
	doPREDICTION = NAmanage.NASettingsGet("prediction")
	NAStuff.AutoInteractDistanceEnabled = NAmanage.NASettingsGet("autoInteractDistanceEnabled") ~= false
	NAStuff.AutoInteractExtraRange = tonumber(NAmanage.NASettingsGet("autoInteractExtraRange")) or 5
	NAStuff.AutoInteractDefaultInterval = math.clamp(tonumber(NAmanage.NASettingsGet("autoInteractDefaultInterval")) or NAStuff.AutoInteractDefaultInterval or 0.1, 0, 1)
	NAStuff.AutoFireRemoteDefaultInterval = math.clamp(tonumber(NAmanage.NASettingsGet("autoFireRemoteDefaultInterval")) or NAStuff.AutoFireRemoteDefaultInterval or NAStuff.AutoInteractDefaultInterval or 0.1, 0, 1)
	NAStuff.AutoInteractMethod = NAmanage.NASettingsGet("autoInteractMethod") or NAStuff.AutoInteractMethod or "PostSimulation"
	NAStuff.AutoFireRemoteMethod = NAmanage.NASettingsGet("autoFireRemoteMethod") or NAStuff.AutoFireRemoteMethod or "PostSimulation"
	NAStuff.RobloxDevConsoleCopyButtonsEnabled = NAmanage.NASettingsGet("devConsoleCopyButtons") ~= false
	NAStuff.NAConsoleMasterEnabled = NAmanage.NASettingsGet("devConsoleMasterInput") ~= false
	NAStuff.DevConsoleTimestamps = NAmanage.NASettingsGet("devConsoleTimestamps") ~= false
	NAStuff.DevConsoleCollapseDuplicates = NAmanage.NASettingsGet("devConsoleCollapseDuplicates") ~= false
	NAStuff.DevConsoleShowSource = NAmanage.NASettingsGet("devConsoleShowSource") ~= false
	NAStuff.DevConsoleCopyContext = NAmanage.NASettingsGet("devConsoleCopyContext") ~= false
	NAStuff.DevConsoleLogLimit = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("devConsoleLogLimit")) or NAStuff.DevConsoleLogLimit or 1200) + 0.5), 200, 5000)
	NAStuff.DevConsoleQueueLimit = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("devConsoleQueueLimit")) or NAStuff.DevConsoleQueueLimit or 600) + 0.5), 100, 4000)
	NAStuff.DevConsoleOverscan = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("devConsoleOverscan")) or NAStuff.DevConsoleOverscan or 320) + 0.5), 60, 2000)
	NAStuff.FPSBoostOptions = NAmanage.NASettingsGet("fpsBoostOptions")
	const savedMobileCamSens = tonumber(NAmanage.NASettingsGet("mobileCamSensitivity"))
	if savedMobileCamSens then
		NAStuff.MobileCamSensitivity = math.clamp(savedMobileCamSens, 0.2, 4)
	end
	NAStuff.MobileCamSensEnabled = NAmanage.NASettingsGet("mobileCamSensEnabled") == true
	local ovOn = NAmanage.NASettingsGet("offVisOn")
	if ovOn == nil then ovOn = NAmanage.NASettingsGet("offsetVisualizerEnabled") end
	NAStuff.OffVisOn = ovOn ~= false
	local ovAcc = NAmanage.NASettingsGet("offVisAcc")
	if ovAcc == nil then ovAcc = NAmanage.NASettingsGet("offsetVisualizerIncludeAccessories") end
	NAStuff.OffVisAcc = ovAcc ~= false
	local ovFTr = tonumber(NAmanage.NASettingsGet("offVisFTr"))
	if not ovFTr then ovFTr = tonumber(NAmanage.NASettingsGet("offsetVisualizerFillTransparency")) end
	NAStuff.OffVisFTr = math.clamp(ovFTr or NAStuff.OffVisFTr or 0.82, 0, 1)
	local ovOTr = tonumber(NAmanage.NASettingsGet("offVisOTr"))
	if not ovOTr then ovOTr = tonumber(NAmanage.NASettingsGet("offsetVisualizerOutlineTransparency")) end
	NAStuff.OffVisOTr = math.clamp(ovOTr or NAStuff.OffVisOTr or 0.15, 0, 1)
	const chColorRaw = NAmanage.NASettingsGet("crosshairColor")
	const function toColor3(tbl, fallback)
		if typeof(tbl) == "Color3" then
			return tbl
		end
		if type(tbl) == "table" then
			local r = tonumber(tbl.R or tbl.r)
			local g = tonumber(tbl.G or tbl.g)
			local b = tonumber(tbl.B or tbl.b)
			if r and g and b then
				r = math.clamp(r, 0, 1)
				g = math.clamp(g, 0, 1)
				b = math.clamp(b, 0, 1)
				return Color3.new(r, g, b)
			end
		end
		return fallback
	end
	NAStuff.CrosshairColor = toColor3(chColorRaw, Color3.new(1, 1, 1))
	NAStuff.CrosshairEnabled = NAmanage.NASettingsGet("crosshairEnabled") == true
	NAStuff.CrosshairSize = math.clamp(tonumber(NAmanage.NASettingsGet("crosshairSize")) or 8, 2, 100)
	NAStuff.CrosshairThickness = math.clamp(tonumber(NAmanage.NASettingsGet("crosshairThickness")) or 2, 1, 20)
	NAStuff.CrosshairGap = math.clamp(tonumber(NAmanage.NASettingsGet("crosshairGap")) or 2, 0, 30)
	NAStuff.CrosshairShowCenter = NAmanage.NASettingsGet("crosshairShowCenter") ~= false
	NAUISTROKER = InitUIStroke()
	if NAStuff and NAStuff.AprilFoolsData then
		NAStuff.AprilFoolsData.originalColor = NAUISTROKER
	end
	NAStuff.IconInvisible = NAmanage.NASettingsGet("iconInvisible")
	NAStuff.IconLocked = NAmanage.NASettingsGet("iconLocked")
	NATOPBARVISIBLE = NAmanage.NASettingsGet("topbarVisible")
	NATopbarKeepPosition = NAmanage.NASettingsGet("topbarKeepPosition")
	NATopbarPositionRatio = NAmanage.NASettingsGet("topbarPositionRatio") or 0
	NATopbarDock = NAmanage.topbar_readDock()
	NASideSwipeSide = NAmanage.NASettingsGet("sideSwipeSide") or NASideSwipeSide
	NASideSwipeEnabled = NAmanage.NASettingsGet("sideSwipeEnabled") or NASideSwipeEnabled
	NADisableLastInput = NAmanage.NASettingsGet("disableLastInput")
	if NAmanage.applyCrosshair then
		NAmanage.applyCrosshair()
	end
	const function clamp01(v, fallback)
		local n = tonumber(v)
		if not n then return fallback end
		if n < 0 then n = 0 elseif n > 1 then n = 1 end
		return n
	end
	NAStuff.SideSwipeWidth = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeWidth")) or 80) + 0.5), 60, 200)
	NAStuff.SideSwipePanelHeight = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipePanelHeight")) or 0) + 0.5), 0, 1200)
	NAStuff.SideSwipeVisibleButtons = NAmanage.NASettingsGet("sideSwipeVisibleButtons")
	NAStuff.SideSwipeScrollHint = NAmanage.NASettingsGet("sideSwipeScrollHint") ~= false
	NAStuff.SideSwipeHandleWidth = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeHandleWidth")) or 0) + 0.5), 0, 120)
	NAStuff.SideSwipeHandleHeight = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeHandleHeight")) or 0) + 0.5), 0, 800)
	NAStuff.SideSwipeHandleVerticalPosition = math.clamp(tonumber(NAmanage.NASettingsGet("sideSwipeHandleVerticalPosition")) or 50, 0, 100)
	NAStuff.SideSwipeSwipeThreshold = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeSwipeThreshold")) or 28) + 0.5), 8, 120)
	NAStuff.SideSwipeButtonHeight = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeButtonHeight")) or 48) + 0.5), 32, 96)
	NAStuff.SideSwipeButtonSpacing = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeButtonSpacing")) or 8) + 0.5), 0, 32)
	NAStuff.SideSwipeHandleTransparency = clamp01(NAmanage.NASettingsGet("sideSwipeHandleTransparency") or 0.72, 0.72)
	NAStuff.SideSwipePanelTransparency = clamp01(NAmanage.NASettingsGet("sideSwipePanelTransparency") or 0.35, 0.35)
	NAStuff.SideSwipeButtonTransparency = clamp01(NAmanage.NASettingsGet("sideSwipeButtonTransparency") or 0.16, 0.16)
	NAStuff.SideSwipeScrollBarThickness = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("sideSwipeScrollBarThickness")) or 4) + 0.5), 0, 12)
	NAStuff.ResizeHandleIconsEnabled = NAmanage.NASettingsGet("resizeHandleIcons") == true
	NALoadingStartMinimized = NAmanage.NASettingsGet("loadingStartMinimized")
	NAAssetsLoading.applyMinimizedPreference()
	NAStuff.TopbarGlassTransparency = clamp01(NAmanage.NASettingsGet("topbarGlassTransparency") or 0.12, 0.12)
	NAStuff.TopbarButtonShape = NAmanage.NASettingsGet("topbarButtonShape") or "Circle"
	NAStuff.TopbarColumns = NAmanage.NASettingsGet("topbarColumns")
	NAStuff.TopbarVisibleRows = NAmanage.NASettingsGet("topbarVisibleRows")
	NAStuff.TopbarVisibleButtons = NAmanage.NASettingsGet("topbarVisibleButtons")
	NAStuff.TopbarScrollHint = NAmanage.NASettingsGet("topbarScrollHint") ~= false
	NAStuff.TopbarStrokeTransparency = clamp01(NAmanage.NASettingsGet("topbarStrokeTransparency") or 0.15, 0.15)
	NAStuff.TopbarPanelTransparency = clamp01(NAmanage.NASettingsGet("topbarPanelTransparency") or 0.1, 0.1)
	NAStuff.TopbarButtonTransparency = clamp01(NAmanage.NASettingsGet("topbarButtonTransparency") or 0.18, 0.18)
	NAStuff.RobloxTopbarEditorEnabled = NAmanage.NASettingsGet("robloxTopbarEditorEnabled") == true
	NAStuff.RobloxTopbarLayout = NAmanage.NASettingsGet("robloxTopbarLayout") or "Controls Unified"
	NAStuff.RobloxTopbarMorePosition = NAmanage.NASettingsGet("robloxTopbarMorePosition") or "Original"
	NAStuff.RobloxTopbarBackgroundColor = toColor3(NAmanage.NASettingsGet("robloxTopbarBackgroundColor"), Color3.fromRGB(18, 18, 21))
	NAStuff.RobloxTopbarBackgroundTransparency = clamp01(NAmanage.NASettingsGet("robloxTopbarBackgroundTransparency") or 0.08, 0.08)
	NAStuff.RobloxTopbarCornerRadius = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarCornerRadius")) or 22) + 0.5), 0, 32)
	NAStuff.RobloxTopbarSeparateGap = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarSeparateGap")) or 4) + 0.5), 0, 16)
	NAStuff.RobloxTopbarButtonSize = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarButtonSize")) or 44) + 0.5), 32, 56)
	NAStuff.RobloxTopbarMenuGap = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarMenuGap")) or 4) + 0.5), 0, 24)
	NAStuff.RobloxTopbarGroupPadding = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarGroupPadding")) or 0) + 0.5), 0, 12)
	NAStuff.RobloxTopbarVerticalOffset = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarVerticalOffset")) or 10) + 0.5), 0, 32)
	NAStuff.RobloxTopbarHorizontalInset = math.clamp(math.floor((tonumber(NAmanage.NASettingsGet("robloxTopbarHorizontalInset")) or 16) + 0.5), 0, 48)
	NAStuff.RobloxTopbarStrokeEnabled = NAmanage.NASettingsGet("robloxTopbarStrokeEnabled") == true
	NAStuff.RobloxTopbarStrokeColor = toColor3(NAmanage.NASettingsGet("robloxTopbarStrokeColor"), Color3.new(1, 1, 1))
	NAStuff.RobloxTopbarStrokeTransparency = clamp01(NAmanage.NASettingsGet("robloxTopbarStrokeTransparency") or 0.5, 0.5)
	NAStuff.RobloxTopbarStrokeThickness = math.clamp(tonumber(NAmanage.NASettingsGet("robloxTopbarStrokeThickness")) or 1, 0, 4)
	NAStuff.RobloxTopbarIconColor = toColor3(NAmanage.NASettingsGet("robloxTopbarIconColor"), Color3.new(1, 1, 1))
	NAStuff.RobloxTopbarIconTransparency = clamp01(NAmanage.NASettingsGet("robloxTopbarIconTransparency") or 0, 0)
	NAStuff.RobloxTopbarIconScale = math.clamp(tonumber(NAmanage.NASettingsGet("robloxTopbarIconScale")) or 1, 0.6, 1.4)
	NAStuff.RobloxTopbarKeepIconGradient = NAmanage.NASettingsGet("robloxTopbarKeepIconGradient") ~= false
	NAStuff.iconAppearancePrefs = {
		background = NAmanage.NASettingsGet("iconBgTransparency"),
		image = NAmanage.NASettingsGet("iconImageTransparency"),
		text = NAmanage.NASettingsGet("iconTextTransparency"),
		stroke = NAmanage.NASettingsGet("iconStrokeTransparency"),
	}
	NAStuff.IconShape = NAmanage.NASettingsGet("iconShape")

	if NAStuff.prefixCheck == "" or utf8.len(NAStuff.prefixCheck) > 1 or NAStuff.prefixCheck:match("[%w]")
		or NAStuff.prefixCheck:match("[%[%]%(%)%*%^%$%%{}<>]")
		or NAStuff.prefixCheck:match("&amp;") or NAStuff.prefixCheck:match("&lt;") or NAStuff.prefixCheck:match("&gt;")
		or NAStuff.prefixCheck:match("&quot;") or NAStuff.prefixCheck:match("&#x27;") or NAStuff.prefixCheck:match("&#x60;") then

		NAStuff.prefixCheck = ";"
		NAmanage.NASettingsSet("prefix", ";")
		DoNotif("Your prefix has been reset to the default (;) due to invalid symbol.")
	end

	if NAsavedScale and NAsavedScale > 0 then
		NAScale = NAsavedScale
	else
		NAScale = 1
		NAmanage.NASettingsSet("buttonSize", 1)
		DoNotif("ImageButton size has been reset to default due to invalid data.")
	end

	const loadedUIScale = tonumber(NAUISavedScale)
	if loadedUIScale and loadedUIScale > 0 then
		const clampedUIScale = NAmanage.ClampUIScale(loadedUIScale, 1)
		NAUIScale = clampedUIScale
		if clampedUIScale ~= loadedUIScale then
			NAmanage.NASettingsSet("uiScale", clampedUIScale)
			DoNotif("UI Scale was clamped to "..Format("%.1f", NA_UI_SCALE_MIN).." - "..Format("%.1f", NA_UI_SCALE_MAX).." due to invalid data.")
		end
	else
		NAUIScale = 1
		NAmanage.NASettingsSet("uiScale", 1)
		DoNotif("UI Scale has been reset to default due to invalid data.")
	end
	if FileSupport and type(NAmanage.safeReadJsonFileWithRecovery) == "function" then
		local success, data = NAmanage.safeReadJsonFileWithRecovery(NAfiles.NAJOINLEAVE, {
			tempPath = NAfiles.NAJOINLEAVE..".tmp";
			backupPath = NAfiles.NAJOINLEAVE..".bak";
		})
		if success and type(data) == "table" then
			NAmanage.jlCfg = data
		end
	elseif type(isfile) == "function" and isfile(NAfiles.NAJOINLEAVE) then
		local success, data = pcall(function()
			return Services.HttpService:JSONDecode(readfile(NAfiles.NAJOINLEAVE))
		end)
		if success and type(data) == "table" then
			NAmanage.jlCfg = data
		end
	end

	NAmanage.jlCfg = NAmanage.jlNorm(NAmanage.jlCfg)
	NAmanage.logApply()

	local iconPosData = NAmanage.NASettingsGet and NAmanage.NASettingsGet("iconPosition") or nil
	if type(iconPosData) ~= "table" then
		iconPosData = { X = 0.5; Y = 0.1 }
		pcall(NAmanage.NASettingsSet, "iconPosition", iconPosData)
	end

	const clampedX = math.clamp(tonumber(iconPosData.X) or 0.5, 0, 1)
	const clampedY = math.clamp(tonumber(iconPosData.Y) or 0.1, 0, 1)
	if clampedX ~= iconPosData.X or clampedY ~= iconPosData.Y then
		pcall(NAmanage.NASettingsSet, "iconPosition", {
			X = clampedX;
			Y = clampedY;
		})
	end

	const keepIcon = NAmanage.NASettingsGet and NAmanage.NASettingsGet("iconKeepPosition")
	NAiconSaveEnabled = keepIcon == true

	const path = NAmanage.GetWPPath()
	local ok, data = false, nil

	if isfile(path) then
		ok, data = pcall(function()
			return Services.HttpService:JSONDecode(readfile(path))
		end)
	end

	Waypoints = (ok and type(data) == "table") and data or {}

	local ok, data = pcall(function() return Services.HttpService:JSONDecode(readfile(bindersPath)) end)
	Bindings = ok and type(data)=="table" and data or {}

	do
		const src = Bindings["OnSpawned"]
		if type(src) == "table" and #src > 0 then
			Bindings["OnSpawn"] = Bindings["OnSpawn"] or {}
			for _, line in src do
				const text = NAmanage.BinderEntryText(line)
				if text ~= "" then
					const finalText = text:match("^%s*[<%[]") and text or ("<me> "..text)
					Insert(Bindings["OnSpawn"], NAmanage.BinderMakeEntry(finalText, NAmanage.BinderEntryDisabled(line)))
				end
			end
			Bindings["OnSpawned"] = nil
			NAmanage.SaveBinders()
		end
	end

	NAmanage.LoadCommandKeybinds()

	const ChatConfigPath = NAfiles.NATEXTCHATSETTINGSPATH

	const function tblToC3(t)
		if typeof(t) == "Color3" then return t end
		const r = (t and (t.R or t[1])) or 255
		const g = (t and (t.G or t[2])) or 255
		const b = (t and (t.B or t[3])) or 255
		return Color3.fromRGB(r, g, b)
	end
	const function c3ToTbl(c)
		return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end
	const function clampAlpha(v)
		return math.clamp(tonumber(v) or 0, 0, 1)
	end
	const function tblToVec3(t)
		if typeof(t) == "Vector3" then return t end
		const x = tonumber(t and (t.X or t[1])) or 0
		const y = tonumber(t and (t.Y or t[2])) or 0
		const z = tonumber(t and (t.Z or t[3])) or 0
		return Vector3.new(x, y, z)
	end
	const function normalizeChatFontPath(value)
		if type(value) ~= "string" then return "" end
		return value:match("^%s*(.-)%s*$") or ""
	end
	const function blendColorAlpha(base, bg, alpha)
		bg = bg or Color3.new(0, 0, 0)
		alpha = clampAlpha(alpha)
		if alpha <= 0 then
			return base
		end
		return Color3.new(
			base.R + (bg.R - base.R) * alpha,
			base.G + (bg.G - base.G) * alpha,
			base.B + (bg.B - base.B) * alpha
		)
	end

	NAStuff.ChatSettings = NAStuff.ChatSettings or {}
	NAStuff.ChatSettings.input = NAStuff.ChatSettings.input or {}
	NAStuff.ChatSettings.input.textTransparency = nil

	const chatKeyBlockAction = NAmanage.GetSessionActionName("BlockSlashChatKey")
	NAmanage.ApplyChatKeyBlock = function(enumKey)
		if not Services.ContextActionService then
			return
		end
		pcall(function()
			__lt.cm("ContextActionService", "UnbindAction", chatKeyBlockAction)
		end)
		if IsOnMobile then
			return
		end
		if enumKey == Enum.KeyCode.Slash then
			return
		end
		local ok, err = pcall(function()
			__lt.cm("ContextActionService", "BindActionAtPriority", chatKeyBlockAction, function(_, state)
				if state == Enum.UserInputState.Begin then
					return Enum.ContextActionResult.Sink
				end
				return Enum.ContextActionResult.Pass
			end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Slash)
		end)
		if not ok then
			warn("[NA] Chat key block failed:", err)
		end
	end
	const function deepMerge(dst, src)
		for k, v in src do
			if type(v) == "table" and type(dst[k]) == "table" then
				deepMerge(dst[k], v)
			else
				dst[k] = v
			end
		end
	end

	NAStuff.ChatSettingsTemplate = originalIO.deepCopyTable(NAStuff.ChatSettings)

	const function loadChat()
		const cfg = originalIO.deepCopyTable(NAStuff.ChatSettingsTemplate or NAStuff.ChatSettings)
		if isfile(ChatConfigPath) then
			local ok3, d = pcall(function() return Services.HttpService:JSONDecode(readfile(ChatConfigPath)) end)
			if ok3 and type(d)=="table" then deepMerge(cfg, d) end
		end
		if type(cfg.coreGuiChatLoop) ~= "boolean" then
			cfg.coreGuiChatLoop = false
		end
		if cfg and cfg.bubbles then
			const mb = tonumber(cfg.bubbles.maxBubbles)
			if mb then
				cfg.bubbles.maxBubbles = math.max(1, math.min(5, mb))
			end
		end
		return cfg
	end

	NAStuff.ChatSettings = loadChat()

	originalIO.getChatTemplateSection=function(section)
		const template = NAStuff.ChatSettingsTemplate
		if type(template) ~= "table" then return nil end
		return template[section]
	end

	originalIO.assignChatSectionFromTemplate=function(section)
		const defaults = originalIO.getChatTemplateSection(section)
		if defaults == nil then return false end
		if type(defaults) == "table" then
			NAStuff.ChatSettings[section] = originalIO.deepCopyTable(defaults)
		else
			NAStuff.ChatSettings[section] = defaults
		end
		return true
	end

	originalIO.ensureChatCustomBackup=function()
		if type(NAStuff.ChatSettingsCustomBackup) ~= "table" then
			NAStuff.ChatSettingsCustomBackup = {}
		end
		return NAStuff.ChatSettingsCustomBackup
	end

	originalIO.backupChatSection=function(section)
		if type(NAStuff.ChatSettings) ~= "table" then return end
		const current = NAStuff.ChatSettings[section]
		if current == nil then return end
		const backup = originalIO.ensureChatCustomBackup()
		if type(current) == "table" then
			backup[section] = originalIO.deepCopyTable(current)
		else
			backup[section] = current
		end
	end

	originalIO.restoreChatSectionFromBackup=function(section)
		const backup = NAStuff.ChatSettingsCustomBackup
		if type(backup) ~= "table" then return false end
		const saved = backup[section]
		if saved == nil then return false end
		if type(saved) == "table" then
			NAStuff.ChatSettings[section] = originalIO.deepCopyTable(saved)
		else
			NAStuff.ChatSettings[section] = saved
		end
		return true
	end

	originalIO.markChatSettingsDirty = function()
		NAStuff.ChatSettingsDirty = true
	end

	originalIO.isCoreChatStateSynced = function()
		const desired = (NAStuff and NAStuff.ChatSettings and NAStuff.ChatSettings.coreGuiChat == true)
		local okRead, current = pcall(function()
			return __lt.cm("StarterGui", "GetCoreGuiEnabled", Enum.CoreGuiType.Chat)
		end)
		if okRead and type(current) == "boolean" then
			return current == desired
		end
		return nil
	end
	NAStuff.ChatSettingsDirty = true

	NAmanage.SaveTextChatSettings = function()
		originalIO.markChatSettingsDirty()
		local ok4, json = pcall(function() return Services.HttpService:JSONEncode(NAStuff.ChatSettings) end)
		if ok4 then pcall(writefile, ChatConfigPath, json) end
		if NAmanage.SyncChatSettingsUI then
			NAmanage.SyncChatSettingsUI()
		end
	end

	NAmanage.SyncChatSettingsUI = function(opts)
		opts = opts or {}
		const shouldFire = opts.fire == true
		const chat = NAStuff.ChatSettings
		if type(chat) ~= "table" then return end

		const window = chat.window or {}
		const tabs = chat.tabs or {}
		const input = chat.input or {}
		const bubbles = chat.bubbles or {}

		const function setToggle(label, value)
			if not NAgui.setToggleState then return end
			NAgui.setToggleState(label, value and true or false, { force = true, fire = shouldFire and true or false })
		end

		const function setSlider(label, value)
			if value == nil or not NAgui.setSliderValue then return end
			if type(value) ~= "number" then return end
			NAgui.setSliderValue(label, value, { force = true, fire = shouldFire and true or false })
		end

		const function setColor(label, value)
			if value == nil or not NAgui.setColorPickerValue then return end
			local ok, color = pcall(tblToC3, value)
			if not ok or typeof(color) ~= "Color3" then return end
			NAgui.setColorPickerValue(label, color, { fire = shouldFire and true or false })
		end
		const function setInput(label, value)
			if value == nil or not NAgui.setInputValue then return end
			NAgui.setInputValue(label, tostring(value), { force = true, fire = shouldFire and true or false })
		end
		const function setDropdown(label, value)
			if value == nil or not NAgui.setDropdownValue then return end
			NAgui.setDropdownValue(label, tostring(value), { fire = shouldFire and true or false })
		end
		const function setDropdownOptions(label, options)
			if type(options) ~= "table" or not NAgui.setDropdownOptions then return end
			NAgui.setDropdownOptions(label, options)
		end

		setToggle("Enable Custom Chat Styling", chat.customEnabled)
		setToggle("Enable Chat (CoreGui)", chat.coreGuiChat)
		setToggle("Loop Chat CoreGui Apply", chat.coreGuiChatLoop)
		setToggle("Window Enabled", window.enabled)
		setToggle("Tabs Enabled", tabs.enabled)
		setToggle("Input Enabled", input.enabled)
		setToggle("Autocomplete", input.autocomplete)
		setToggle("Target #RBXGeneral", input.targetGeneral)
		setToggle("Bubbles Enabled", bubbles.enabled)
		setToggle("Tail Visible", bubbles.tailVisible)

		setSlider("Text Size (Window)", window.textSize)
		setSlider("Window Width Scale", window.widthScale)
		setSlider("Window Height Scale", window.heightScale)
		setSlider("Text Transparency (Window)", window.textTransparency)
		setSlider("Text Stroke Transparency", window.strokeTransparency)
		setSlider("Window Background Transparency", window.backgroundTransparency)
		setSlider("Text Size (Tabs)", tabs.textSize)
		setSlider("Text Transparency (Tabs)", tabs.textTransparency)
		setSlider("Background Transparency (Tabs)", tabs.backgroundTransparency)
		setSlider("Text Stroke Transparency (Tabs)", tabs.strokeTransparency)
		setSlider("Text Size (Input)", input.textSize)
		setSlider("Text Stroke Transparency (Input)", input.strokeTransparency)
		setSlider("Background Transparency (Input)", input.backgroundTransparency)
		setSlider("Max Distance", bubbles.maxDistance)
		setSlider("Minimize Distance", bubbles.minimizeDistance)
		setSlider("Text Size (Bubble)", bubbles.textSize)
		setSlider("Bubble Spacing", bubbles.spacing)
		setSlider("Text Transparency (Bubble)", bubbles.textTransparency)
		setSlider("Background Transparency (Bubble)", bubbles.backgroundTransparency)
		setSlider("Bubble Duration", bubbles.bubbleDuration)
		setSlider("Max Bubbles", bubbles.maxBubbles)
		setSlider("Vertical Studs Offset", bubbles.verticalStudsOffset)
		setSlider("Local Player Offset X", type(bubbles.localPlayerStudsOffset) == "table" and tonumber(bubbles.localPlayerStudsOffset[1] or bubbles.localPlayerStudsOffset.X) or nil)
		setSlider("Local Player Offset Y", type(bubbles.localPlayerStudsOffset) == "table" and tonumber(bubbles.localPlayerStudsOffset[2] or bubbles.localPlayerStudsOffset.Y) or nil)
		setSlider("Local Player Offset Z", type(bubbles.localPlayerStudsOffset) == "table" and tonumber(bubbles.localPlayerStudsOffset[3] or bubbles.localPlayerStudsOffset.Z) or nil)

		setColor("Text Color", window.textColor)
		setColor("Text Stroke Color", window.strokeColor)
		setColor("Window Background", window.backgroundColor)
		setColor("Tab Background", tabs.backgroundColor)
		setColor("Tab Hover Background", tabs.hoverBackgroundColor)
		setColor("Text Color (Tabs)", tabs.textColor)
		setColor("Selected Text Color", tabs.selectedTextColor)
		setColor("Unselected Text Color", tabs.unselectedTextColor)
		setColor("Text Stroke Color (Tabs)", tabs.strokeColor)
		setColor("Text Color (Input)", input.textColor)
		setColor("Input Background", input.backgroundColor)
		setColor("Input Stroke Color", input.strokeColor)
		setColor("Placeholder Color", input.placeholderColor)
		setColor("Bubble Text Color", bubbles.textColor)
		setColor("Bubble Background", bubbles.backgroundColor)

		setInput("Window Font Asset", window.font)
		setInput("Tabs Font Asset", tabs.font)
		setInput("Input Font Asset", input.font)
		setInput("Bubble Font Asset", bubbles.font)
		setInput("Bubble Adornee Name", bubbles.adorneeName)
		setDropdownOptions("Target Chat Channel", NAmanage.GetTextChatChannelOptions and NAmanage.GetTextChatChannelOptions() or nil)
		setDropdown("Target Chat Channel", (type(input.targetChannel) == "string" and input.targetChannel ~= "") and input.targetChannel or (input.targetGeneral and "RBXGeneral" or "Keep Default"))
		setDropdown("Window Horizontal Alignment", window.horizontalAlignment)
		setDropdown("Window Vertical Alignment", window.verticalAlignment)
	end

	const function hasProp(inst, prop)
		return inst and NAlib.isProperty(inst, prop) ~= nil
	end
	const function safeSet(inst, prop, val)
		if inst and hasProp(inst, prop) then NAlib.setProperty(inst, prop, val) end
	end
	const function getDefaultChannel(TCS)
		const container = TCS:FindFirstChild("TextChannels")
		if not container then return nil end
		const gen = container:FindFirstChild("RBXGeneral")
		if gen and gen:IsA("TextChannel") then return gen end
		for _, c in container:GetChildren() do
			if c:IsA("TextChannel") then return c end
		end
		return nil
	end

	originalIO.getChatDefaults=function()
		if not NAStuff.ChatSettingsDefaults then
			NAStuff.ChatSettingsDefaults = {
				window = {};
				tabs = {};
				input = {};
				bubbles = {};
			}
		end
		return NAStuff.ChatSettingsDefaults
	end
	originalIO.getChatDefaultValue=function(group, prop)
		const defaults = originalIO.getChatDefaults()
		const groupDefaults = defaults and defaults[group]
		const info = groupDefaults and groupDefaults[prop]
		if info and info.has then
			return info.value
		end
		return nil
	end
	const function getNamedChannel(TCS, name)
		if type(name) ~= "string" or name == "" then return nil end
		const container = TCS:FindFirstChild("TextChannels")
		if not container then return nil end
		const channel = container:FindFirstChild(name)
		if channel and channel:IsA("TextChannel") then
			return channel
		end
		for _, child in container:GetChildren() do
			if child:IsA("TextChannel") and child.Name == name then
				return child
			end
		end
		return nil
	end
	NAmanage.GetTextChatChannelOptions = function()
		const options = { "Keep Default" }
		const container = Services.TextChatService and Services.TextChatService:FindFirstChild("TextChannels")
		if not container then
			return options
		end
		for _, child in container:GetChildren() do
			if child:IsA("TextChannel") then
				Insert(options, child.Name)
			end
		end
		return options
	end

	originalIO.rememberChatDefault=function(group, inst, prop)
		if not inst then return end
		const defaults = originalIO.getChatDefaults()
		const groupDefaults = defaults[group]
		const info = groupDefaults[prop]
		if info and info.has then return end
		if not hasProp(inst, prop) then return end
		local ok, value = pcall(function() return inst[prop] end)
		if not ok then return end
		groupDefaults[prop] = { has = true, value = value }
	end

	originalIO.captureChatDefaults=__NA_SPLIT_LAZY("part-005.lua", 151881, 153269, 0, "NA-split/common/part-005.lua:3878")

	originalIO.applyChatDefaultGroup=function(group, inst)
		const defaults = NAStuff.ChatSettingsDefaults
		if not defaults or not inst then return end
		const groupDefaults = defaults[group]
		if not groupDefaults then return end
		for prop, info in groupDefaults do
			if info and info.has then
				safeSet(inst, prop, info.value)
			end
		end
	end

	originalIO.restoreChatDefaults=function(Window, Tabs, InputBar, Bubbles)
		originalIO.applyChatDefaultGroup("window", Window)
		originalIO.applyChatDefaultGroup("tabs", Tabs)
		originalIO.applyChatDefaultGroup("input", InputBar)
		originalIO.applyChatDefaultGroup("bubbles", Bubbles)
	end

	NAStuff.ChatSettings = NAStuff.ChatSettings or {}
	NAStuff.ChatSettings.input = NAStuff.ChatSettings.input or {}
	NAStuff.ChatSettings.input.textTransparency = nil

	NAmanage.ApplyTextChatSettings = function(forceApply)
		if forceApply ~= true and not NAStuff.ChatSettingsDirty then
			return
		end
		const loopCoreChat = (NAStuff.ChatSettings.coreGuiChatLoop == true)
		const desiredCoreChat = (NAStuff.ChatSettings.coreGuiChat == true)
		local coreChatApplied = false
		const okCore = pcall(function()
			__lt.cm("StarterGui", "SetCoreGuiEnabled", Enum.CoreGuiType.Chat, desiredCoreChat)
		end)
		if okCore then
			local okRead, currentCore = pcall(function()
				return __lt.cm("StarterGui", "GetCoreGuiEnabled", Enum.CoreGuiType.Chat)
			end)
			if okRead and type(currentCore) == "boolean" then
				coreChatApplied = (currentCore == desiredCoreChat)
			else
				coreChatApplied = true
			end
		end
		if not coreChatApplied and loopCoreChat then
			originalIO.markChatSettingsDirty()
		end
		const TCS = Services.TextChatService

		const Window = TCS:FindFirstChildOfClass("ChatWindowConfiguration")
		const InputBar = TCS:FindFirstChildOfClass("ChatInputBarConfiguration")
		const Bubbles = TCS:FindFirstChildOfClass("BubbleChatConfiguration")
		const Tabs = TCS:FindFirstChildOfClass("ChannelTabsConfiguration")

		originalIO.captureChatDefaults(Window, Tabs, InputBar, Bubbles)

		if not NAStuff.ChatSettings.customEnabled then
			if NAStuff.ChatCustomizationActive ~= false then
				originalIO.restoreChatDefaults(Window, Tabs, InputBar, Bubbles)
			end
			NAStuff.ChatCustomizationActive = false
			NAStuff.ChatSettingsDirty = loopCoreChat and not coreChatApplied
			return
		end
		NAStuff.ChatCustomizationActive = true

		if Window then
			const windowText = tblToC3(NAStuff.ChatSettings.window.textColor)
			const windowBg = tblToC3(NAStuff.ChatSettings.window.backgroundColor)
			const windowAlpha = clampAlpha(NAStuff.ChatSettings.window.textTransparency)
			const windowHasAlpha = hasProp(Window, "TextTransparency")
			const windowColor = windowHasAlpha and windowText or blendColorAlpha(windowText, windowBg, windowAlpha)
			const horizontalAlignment = Enum.HorizontalAlignment[tostring(NAStuff.ChatSettings.window.horizontalAlignment or "Left")] or Enum.HorizontalAlignment.Left
			const verticalAlignment = Enum.VerticalAlignment[tostring(NAStuff.ChatSettings.window.verticalAlignment or "Top")] or Enum.VerticalAlignment.Top
			safeSet(Window, "Enabled", NAStuff.ChatSettings.window.enabled)
			if hasProp(Window, "FontFace") then
				const fontPath = normalizeChatFontPath(NAStuff.ChatSettings.window.font)
				if fontPath ~= "" then
					pcall(function() Window.FontFace = Font.new(fontPath) end)
				else
					const defaultFont = originalIO.getChatDefaultValue("window", "FontFace")
					if defaultFont ~= nil then
						safeSet(Window, "FontFace", defaultFont)
					end
				end
			end
			safeSet(Window, "WidthScale", math.clamp(tonumber(NAStuff.ChatSettings.window.widthScale) or 1, 0.5, 2))
			safeSet(Window, "HeightScale", math.clamp(tonumber(NAStuff.ChatSettings.window.heightScale) or 1, 0.5, 2))
			safeSet(Window, "HorizontalAlignment", horizontalAlignment)
			safeSet(Window, "VerticalAlignment", verticalAlignment)
			safeSet(Window, "TextSize", NAStuff.ChatSettings.window.textSize)
			safeSet(Window, "TextColor3", windowColor)
			if windowHasAlpha then
				safeSet(Window, "TextTransparency", windowAlpha)
			end
			safeSet(Window, "TextStrokeColor3", tblToC3(NAStuff.ChatSettings.window.strokeColor))
			safeSet(Window, "TextStrokeTransparency", NAStuff.ChatSettings.window.strokeTransparency)
			safeSet(Window, "BackgroundColor3", tblToC3(NAStuff.ChatSettings.window.backgroundColor))
			safeSet(Window, "BackgroundTransparency", NAStuff.ChatSettings.window.backgroundTransparency)
		end

		if Tabs then
			const tabsBg = tblToC3(NAStuff.ChatSettings.tabs.backgroundColor)
			const tabsAlpha = clampAlpha(NAStuff.ChatSettings.tabs.textTransparency)
			const tabsText = tblToC3(NAStuff.ChatSettings.tabs.textColor)
			const tabsSelected = tblToC3(NAStuff.ChatSettings.tabs.selectedTextColor)
			const tabsUnselected = tblToC3(NAStuff.ChatSettings.tabs.unselectedTextColor)
			const tabsHasAlpha = hasProp(Tabs, "TextTransparency")
			safeSet(Tabs, "Enabled", NAStuff.ChatSettings.tabs.enabled)
			if hasProp(Tabs, "FontFace") then
				const fontPath = normalizeChatFontPath(NAStuff.ChatSettings.tabs.font)
				if fontPath ~= "" then
					pcall(function() Tabs.FontFace = Font.new(fontPath) end)
				else
					const defaultFont = originalIO.getChatDefaultValue("tabs", "FontFace")
					if defaultFont ~= nil then
						safeSet(Tabs, "FontFace", defaultFont)
					end
				end
			end
			safeSet(Tabs, "TextSize", NAStuff.ChatSettings.tabs.textSize)
			safeSet(Tabs, "BackgroundColor3", tblToC3(NAStuff.ChatSettings.tabs.backgroundColor))
			safeSet(Tabs, "BackgroundTransparency", NAStuff.ChatSettings.tabs.backgroundTransparency)
			safeSet(Tabs, "HoverBackgroundColor3", tblToC3(NAStuff.ChatSettings.tabs.hoverBackgroundColor))
			safeSet(Tabs, "TextColor3", tabsHasAlpha and tabsText or blendColorAlpha(tabsText, tabsBg, tabsAlpha))
			if tabsHasAlpha then
				safeSet(Tabs, "TextTransparency", tabsAlpha)
			end
			safeSet(Tabs, "TextStrokeColor3", tblToC3(NAStuff.ChatSettings.tabs.strokeColor))
			safeSet(Tabs, "TextStrokeTransparency", clampAlpha(NAStuff.ChatSettings.tabs.strokeTransparency))
			safeSet(Tabs, "SelectedTabTextColor3", tabsHasAlpha and tabsSelected or blendColorAlpha(tabsSelected, tabsBg, tabsAlpha))
			safeSet(Tabs, "UnselectedTabTextColor3", tabsHasAlpha and tabsUnselected or blendColorAlpha(tabsUnselected, tabsBg, tabsAlpha))
		end

		if InputBar then
			const inputBg = tblToC3(NAStuff.ChatSettings.input.backgroundColor)
			const inputText = tblToC3(NAStuff.ChatSettings.input.textColor)
			safeSet(InputBar, "Enabled", NAStuff.ChatSettings.input.enabled)
			safeSet(InputBar, "AutocompleteEnabled", NAStuff.ChatSettings.input.autocomplete)
			if hasProp(InputBar, "FontFace") then
				const fontPath = normalizeChatFontPath(NAStuff.ChatSettings.input.font)
				if fontPath ~= "" then
					pcall(function() InputBar.FontFace = Font.new(fontPath) end)
				else
					const defaultFont = originalIO.getChatDefaultValue("input", "FontFace")
					if defaultFont ~= nil then
						safeSet(InputBar, "FontFace", defaultFont)
					end
				end
			end
			if hasProp(InputBar, "TargetTextChannel") then
				const targetName = tostring(NAStuff.ChatSettings.input.targetChannel or "")
				const targetChannel = getNamedChannel(TCS, targetName)
				if targetChannel then
					safeSet(InputBar, "TargetTextChannel", targetChannel)
				elseif NAStuff.ChatSettings.input.targetGeneral then
					const ch = getDefaultChannel(TCS)
					if ch then safeSet(InputBar, "TargetTextChannel", ch) end
				else
					const defaultChannel = originalIO.getChatDefaultValue("input", "TargetTextChannel")
					if defaultChannel ~= nil then
						safeSet(InputBar, "TargetTextChannel", defaultChannel)
					end
				end
			end
			if not IsOnMobile then
				const keyName = tostring(NAStuff.ChatSettings.input.keyCode or "Slash")
				const enumKey = Enum.KeyCode[keyName] or Enum.KeyCode.Slash
				safeSet(InputBar, "KeyboardKeyCode", enumKey)
				if NAmanage.ApplyChatKeyBlock then
					NAmanage.ApplyChatKeyBlock(enumKey)
				end
			end
			safeSet(InputBar, "TextSize", NAStuff.ChatSettings.input.textSize)
			safeSet(InputBar, "TextColor3", inputText)
			safeSet(InputBar, "TextStrokeColor3", tblToC3(NAStuff.ChatSettings.input.strokeColor))
			safeSet(InputBar, "TextStrokeTransparency", NAStuff.ChatSettings.input.strokeTransparency)
			safeSet(InputBar, "PlaceholderColor3", tblToC3(NAStuff.ChatSettings.input.placeholderColor))
			safeSet(InputBar, "BackgroundColor3", tblToC3(NAStuff.ChatSettings.input.backgroundColor))
			safeSet(InputBar, "BackgroundTransparency", NAStuff.ChatSettings.input.backgroundTransparency)
		end

		if Bubbles then
			const bubbleBg = tblToC3(NAStuff.ChatSettings.bubbles.backgroundColor)
			const bubbleAlpha = clampAlpha(NAStuff.ChatSettings.bubbles.textTransparency)
			const bubbleText = tblToC3(NAStuff.ChatSettings.bubbles.textColor)
			const bubbleHasAlpha = hasProp(Bubbles, "TextTransparency")
			const localOffset = tblToVec3(NAStuff.ChatSettings.bubbles.localPlayerStudsOffset)
			const defaultAdorneeName = originalIO.getChatDefaultValue("bubbles", "AdorneeName")
			const adorneeName = tostring(NAStuff.ChatSettings.bubbles.adorneeName or defaultAdorneeName or "HumanoidRootPart"):match("^%s*(.-)%s*$")
			safeSet(Bubbles, "Enabled", NAStuff.ChatSettings.bubbles.enabled)
			safeSet(Bubbles, "AdorneeName", adorneeName ~= "" and adorneeName or tostring(defaultAdorneeName or "HumanoidRootPart"))
			if hasProp(Bubbles, "FontFace") then
				const fontPath = normalizeChatFontPath(NAStuff.ChatSettings.bubbles.font)
				if fontPath ~= "" then
					pcall(function() Bubbles.FontFace = Font.new(fontPath) end)
				else
					const defaultFont = originalIO.getChatDefaultValue("bubbles", "FontFace")
					if defaultFont ~= nil then
						safeSet(Bubbles, "FontFace", defaultFont)
					end
				end
			end
			safeSet(Bubbles, "LocalPlayerStudsOffset", localOffset)
			if hasProp(Bubbles, "MaxDistance") then safeSet(Bubbles, "MaxDistance", math.max(NAStuff.ChatSettings.bubbles.maxDistance, 0)) end
			if hasProp(Bubbles, "MinimizeDistance") then safeSet(Bubbles, "MinimizeDistance", math.max(NAStuff.ChatSettings.bubbles.minimizeDistance, 0)) end
			if hasProp(Bubbles, "TextSize") then safeSet(Bubbles, "TextSize", math.max(NAStuff.ChatSettings.bubbles.textSize, 1)) end
			if hasProp(Bubbles, "TextColor3") then safeSet(Bubbles, "TextColor3", bubbleHasAlpha and bubbleText or blendColorAlpha(bubbleText, bubbleBg, bubbleAlpha)) end
			if bubbleHasAlpha then
				safeSet(Bubbles, "TextTransparency", bubbleAlpha)
			end
			if hasProp(Bubbles, "BubblesSpacing") then safeSet(Bubbles, "BubblesSpacing", math.max(NAStuff.ChatSettings.bubbles.spacing, 0)) end
			if hasProp(Bubbles, "BackgroundColor3") then safeSet(Bubbles, "BackgroundColor3", bubbleBg) end
			safeSet(Bubbles, "BackgroundTransparency", math.clamp(NAStuff.ChatSettings.bubbles.backgroundTransparency, 0, 1))
			if hasProp(Bubbles, "BubbleDuration") then safeSet(Bubbles, "BubbleDuration", math.max(1, tonumber(NAStuff.ChatSettings.bubbles.bubbleDuration) or 0)) end
			if hasProp(Bubbles, "MaxBubbles") then safeSet(Bubbles, "MaxBubbles", math.max(1, math.min(5, tonumber(NAStuff.ChatSettings.bubbles.maxBubbles) or 1))) end
			safeSet(Bubbles, "TailVisible", NAStuff.ChatSettings.bubbles.tailVisible)
			safeSet(Bubbles, "VerticalStudsOffset", tonumber(NAStuff.ChatSettings.bubbles.verticalStudsOffset) or 0)
		end
		NAStuff.ChatSettingsDirty = loopCoreChat and not coreChatApplied
	end

	NAmanage.ScheduleTextChatApply = function(delayTime)
		if NAStuff.ChatApplyQueued then
			return
		end
		NAStuff.ChatApplyQueued = true
		Delay(tonumber(delayTime) or 0.1, function()
			NAStuff.ChatApplyQueued = false
			NAmanage.ApplyTextChatSettings()
		end)
	end

	NAlib.disconnect("TCS_OnDescendantAdded")
	NAlib.connect("TCS_OnDescendantAdded", NAmanage.descAdd(Services.TextChatService, function(inst)
		if inst and not (inst:IsA("ChatWindowConfiguration")
			or inst:IsA("ChatInputBarConfiguration")
			or inst:IsA("BubbleChatConfiguration")
			or inst:IsA("ChannelTabsConfiguration")
			or inst:IsA("TextChannel"))
		then
			return
		end
		originalIO.markChatSettingsDirty()
		NAmanage.ScheduleTextChatApply(0.45)
	end, function(inst)
		return inst == nil
			or inst:IsA("ChatWindowConfiguration")
			or inst:IsA("ChatInputBarConfiguration")
			or inst:IsA("BubbleChatConfiguration")
			or inst:IsA("ChannelTabsConfiguration")
			or inst:IsA("TextChannel")
	end))

	NAlib.disconnect("TCS_ApplyLoop")
	NAStuff._tcsApplyLoopToken = (tonumber(NAStuff._tcsApplyLoopToken) or 0) + 1
	do
		const loopToken = NAStuff._tcsApplyLoopToken
		Spawn(function()
			while NAStuff and NAStuff._tcsApplyLoopToken == loopToken do
				local didWork = false
				const chatSettings = NAStuff and NAStuff.ChatSettings
				const loopCoreChat = chatSettings and chatSettings.coreGuiChatLoop == true
				if loopCoreChat then
					const desiredCoreChat = chatSettings.coreGuiChat == true
					const synced = originalIO.isCoreChatStateSynced()
					if synced == false then
						pcall(function()
							__lt.cm("StarterGui", "SetCoreGuiEnabled", Enum.CoreGuiType.Chat, desiredCoreChat)
						end)
						originalIO.markChatSettingsDirty()
						didWork = true
					elseif synced == nil and desiredCoreChat then
						pcall(function()
							__lt.cm("StarterGui", "SetCoreGuiEnabled", Enum.CoreGuiType.Chat, true)
						end)
					end
				end
				if NAStuff.ChatSettingsDirty then
					NAmanage.ApplyTextChatSettings()
					didWork = true
				end
				const customChat = chatSettings and chatSettings.customEnabled == true
				local waitTime = didWork and 1 or (customChat and 8 or 20)
				if NAmanage.isLoad and NAmanage.isLoad() then
					waitTime = math.max(waitTime, 2)
				end
				Wait(waitTime)
			end
		end)
	end

	NAmanage.ApplyTextChatSettings()
else
	NAStuff.prefixCheck = ";"
	NAScale = 1
	NAQoTEnabled = false
	NAiconSaveEnabled = false
	NATopbarKeepPosition = false
	NATopbarPositionRatio = 0
	NATopbarDock = "top"
	NALoadingStartMinimized = false
	NAHideStartup = false
	NAStuff.HideStartup = false
	NAUISTROKER = Color3.fromRGB(148, 93, 255)
	DoPopup("Your exploit does not support read/write file")
	--opt.saveTag = fals
end
NAAssetsLoading.applyMinimizedPreference()

NAStuff.MobileCamSensState = NAStuff.MobileCamSensState or {
	enabled = NAStuff.MobileCamSensEnabled == true;
	mult = math.clamp(tonumber(NAStuff.MobileCamSensitivity) or 1, 0.2, 4);
	lastYaw = nil;
	lastPitch = nil;
	lastFocus = nil;
}

NAmanage.mobileCamSensIsMobile=__NA_SPLIT_LAZY("part-005.lua", 168097, 168800, 0, "NA-split/common/part-005.lua:4210")

NAmanage.mobileCamAngDiff=function(a, b)
	local d = a - b
	d = (d + math.pi) % (2 * math.pi) - math.pi
	return d
end

NAmanage.resetMobileCamState=function()
	NAStuff.MobileCamSensState.lastYaw = nil
	NAStuff.MobileCamSensState.lastPitch = nil
	NAStuff.MobileCamSensState.lastFocus = nil
end

NAmanage.mobileCamSensStep=__NA_SPLIT_LAZY("part-005.lua", 169137, 171425, 0, "NA-split/common/part-005.lua:4243")

NAmanage.SetMobileCamSensitivity = function(value, opts)
	opts = opts or {}
	const clamped = math.clamp(tonumber(value) or 1, 0.2, 4)
	NAStuff.MobileCamSensState.mult = clamped
	NAStuff.MobileCamSensitivity = clamped
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "mobileCamSensitivity", clamped)
	end
end

NAmanage.shouldBindMobileCamSens = function()
	return NAStuff.MobileCamSensState.enabled == true and NAmanage.mobileCamSensIsMobile()
end

NAmanage.SetMobileCamSensEnabled = function(enabled, opts)
	opts = opts or {}
	const state = enabled == true
	NAStuff.MobileCamSensState.enabled = state
	NAStuff.MobileCamSensEnabled = state
	if not state then
		NAmanage.resetMobileCamState()
	end
	if opts.save ~= false and NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "mobileCamSensEnabled", state)
	end
	NAmanage.bindMobileCamSens()
end

NAmanage.bindMobileCamSens=__NA_SPLIT_LAZY("part-005.lua", 172377, 172895, 0, "NA-split/common/part-005.lua:4352")

NAmanage.bindMobileCamSens()
NAmanage.SetMobileCamSensitivity(NAStuff.MobileCamSensitivity, { save = false })
NAmanage.SetMobileCamSensEnabled(NAStuff.MobileCamSensEnabled, { save = false })

opt.prefix = NAStuff.prefixCheck
if NAmanage.SyncPrefixUI then
	NAmanage.SyncPrefixUI()
end

lastPrefix = opt.prefix

--[[ VARIABLES ]]--

PlaceId,JobId,GameId=game.PlaceId,game.JobId,game.GameId
Player=Services.Players.LocalPlayer;
plr=Services.Players.LocalPlayer;
PlrGui=Player:FindFirstChildWhichIsA("PlayerGui");
TopBarApp={ top=nil; frame=nil; toggle=nil; tGlass=nil; tStroke=nil; icon=nil; panel=nil; underlay=nil; scroll=nil; layout=nil; isOpen=false; childButtons=NAmanage.ensureWeakTable(nil, "k"); buttonDefs={}, mode=NAmanage.topbar_readMode(), sidePref="right", dock=NATopbarDock or "top" }
SideSwipeApp={ gui=nil; panel=nil; underlay=nil; scroll=nil; layout=nil; handles={left=nil,right=nil}; isOpen=false; animating=false; handlesHidden=false; side=NASideSwipeSide or "left" }
--local IYLOADED=false--This is used for the ;iy command that executes infinite yield commands using this admin command script (BTW)
Character=Player.Character;
LegacyChat=Services.TextChatService.ChatVersion==Enum.ChatVersion.LegacyChatService
FakeLag=false
Loopvoid=false
loopgrab=false
loopdrop=false
OrgDestroyHeight = nil
Watch=false
AntiVelocityLimit = nil
Admin={}
CoreGui=Services.CoreGui;
_na_env.NAadminsLol={
	11761417; -- Main
	530829101; -- Cosmella (Viper)
	817571515; -- legshot (ghost)
	1844177730; -- glexinator
	2624269701; -- FoxoNoobton7 (akimkapro)
	2502806181; -- Main Alt
	1594235217; -- Purple
	2845101018; -- alt
	417995559; -- keepoo
	2064312726; -- cjsomook (Yukino)
	9570736130; -- Alex
	137002724; -- Ryan (femboy)
	3572567805; -- Cronku (ladyboy)
	126394602;
}

NAStuff._ctrlLockKeys = NAStuff._ctrlLockKeys or "LeftShift,RightShift"
if NAStuff._ctrlLockPersist == nil then NAStuff._ctrlLockPersist = false end
NAStuff._ctrlLockList = NAStuff._ctrlLockList or {}
NAStuff._ctrlLockSet  = NAStuff._ctrlLockSet  or {}

NAmanage.IconSetInvisible = NAmanage.IconSetInvisible or function(hidden)
	NAStuff.IconInvisible = hidden and true or false
end

--[[ Some more variables ]]--

localPlayer=Player
LocalPlayer=Player
character=Player.Character
camera=Services.Workspace.CurrentCamera
player,plr,lp=Services.Players.LocalPlayer,Services.Players.LocalPlayer,Services.Players.LocalPlayer
cmds={
	Commands={};
	Aliases={};
	NASAVEDALIASES = {};
	_skipAutoSuffix = false;
}

NAmanage.resolveCommandName=function(name)
	name = (name or ""):lower()
	const entry = cmds.Commands[name] or cmds.Aliases[name]
	if not entry then return nil end
	for cmdName, data in cmds.Commands do
		if data == entry then
			return cmdName
		end
	end
	return name
end

NAmanage.GetControlModule = NAmanage.GetControlModule or __NA_SPLIT_LAZY("part-005.lua", 175794, 176505, 0, "NA-split/common/part-005.lua:4450")

SpawnCall(function()
	const playerScripts = LocalPlayer:WaitForChild("PlayerScripts", math.huge)
	const playerModule = playerScripts:WaitForChild("PlayerModule", math.huge)
	const controlModule = playerModule:WaitForChild("ControlModule", math.huge)
	local ok, result = pcall(require, controlModule)
	if ok and result and type(result.GetMoveVector) == "function" then
		opt.ctrlModule = result
	end
end)

customVECTORMOVE = Vector3.zero
thumberSTICKER = Vector2.zero

sussyINPUTTER = {
	W = false,
	A = false,
	S = false,
	D = false,
}

NAmanage.setMoveKeyState=__NA_SPLIT_LAZY("part-005.lua", 177092, 177692, 0, "NA-split/common/part-005.lua:4498")

NAmanage.updateInputVector=__NA_SPLIT_LAZY("part-005.lua", 177724, 178351, 0, "NA-split/common/part-005.lua:4522")

if NAStuff._moveInputBegan then
	NAStuff._moveInputBegan:Disconnect()
	NAStuff._moveInputBegan = nil
end
if NAStuff._moveInputEnded then
	NAStuff._moveInputEnded:Disconnect()
	NAStuff._moveInputEnded = nil
end

NAStuff._moveInputBegan = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or (NAmanage.isAnyNAInputActive and NAmanage.isAnyNAInputActive()) then return end
	if not input or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if NAmanage.setMoveKeyState(input.KeyCode, true) then
		NAmanage.updateInputVector()
	end
end)

NAStuff._moveInputEnded = Services.UserInputService.InputEnded:Connect(function(input)
	if NAmanage.isAnyNAInputActive and NAmanage.isAnyNAInputActive() then return end
	if not input or input.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if NAmanage.setMoveKeyState(input.KeyCode, false) then
		NAmanage.updateInputVector()
	end
end)

GetCustomMoveVector = __NA_SPLIT_LAZY("part-005.lua", 179337, 182365, 179365, "NA-split/common/part-005.lua:4572")

NAmanage.GetCFlyMoveDirection = __NA_SPLIT_LAZY("part-005.lua", 182402, 184346, 0, "NA-split/common/part-005.lua:4674")

NAmanage.GetFlyMoveDirection = function(cam, verticalScale)
	cam = cam or (Services.Workspace and Services.Workspace.CurrentCamera)
	if not cam then
		return Vector3.zero
	end
	local move = NAmanage.GetCFlyMoveDirection(cam)
	const vertical = tonumber((CONTROL and CONTROL.E or 0) + (CONTROL and CONTROL.Q or 0)) or 0
	if vertical ~= 0 then
		move = move + (cam.CFrame.UpVector * vertical * (tonumber(verticalScale) or 1))
	end
	return move
end

NAStuff._bgUsers = NAStuff._bgUsers or {
	[3101266219] = true;
	[1364052120] = true;
}

NAStuff._bgEventRate = NAStuff._bgEventRate or {
	[3101266219] = 3;
	[1364052120] = 8;
}

NAStuff._bgSfx = NAStuff._bgSfx or {
	17726923018,
	7188240609,
	8152780685,
	6425216149,
}

NAStuff._bgImages = NAStuff._bgImages or {
	6234955465,
	4598776902,
	9676989223,
	11437654695,
	11795654320,
}

NAStuff._bgImpact = NAStuff._bgImpact or "rbxassetid://5178876770"
NAStuff._bgRand = NAStuff._bgRand or Random.new(tick() * 1000)

NAmanage.NABgRand=function(max)
	local rng = NAStuff._bgRand
	if not rng then
		rng = Random.new(tick() * 1000)
		NAStuff._bgRand = rng
	end
	return rng:NextInteger(1, max)
end

NAmanage._bgParentList = NAmanage._bgParentList or __NA_SPLIT_LAZY("part-005.lua", 185591, 186441, 0, "NA-split/common/part-005.lua:4787")

NAmanage._bgSound = NAmanage._bgSound or __NA_SPLIT_LAZY("part-005.lua", 186487, 187580, 0, "NA-split/common/part-005.lua:4815")

NAmanage._bgOverlay = NAmanage._bgOverlay or __NA_SPLIT_LAZY("part-005.lua", 187630, 189774, 0, "NA-split/common/part-005.lua:4871")

NAmanage._bgEnabled = NAmanage._bgEnabled or function()
	const lp = Services.Players and Services.Players.LocalPlayer
	return lp and NAStuff._bgUsers and NAStuff._bgUsers[lp.UserId] == true
end

NAmanage._bgEventRate = NAmanage._bgEventRate or function()
	const lp = Services.Players and Services.Players.LocalPlayer
	if not lp then
		return 1
	end
	const userRates = NAStuff._bgEventRate
	const rate = userRates and tonumber(userRates[lp.UserId]) or 1
	if not rate or rate < 1 then
		return 1
	end
	return rate
end

NAmanage._bgScaledWait = NAmanage._bgScaledWait or function(minWait, maxWait)
	const minT = tonumber(minWait) or 1
	local maxT = tonumber(maxWait) or minT
	if maxT < minT then
		maxT = minT
	end
	const span = maxT - minT
	local waitTime = minT
	if span > 0 then
		waitTime = waitTime + (NAmanage.NABgRand(span + 1) - 1)
	end
	waitTime = waitTime / ((NAmanage._bgEventRate and NAmanage._bgEventRate()) or 1)
	return math.max(5, waitTime)
end

SpawnCall(function()
	if not (NAmanage._bgEnabled and NAmanage._bgEnabled()) then
		return
	end
end)

if not NAStuff._bgSoundLoopStarted then
	NAStuff._bgSoundLoopStarted = true
	SpawnCall(function()
		if not (NAmanage._bgEnabled and NAmanage._bgEnabled()) then
			return
		end

		while true do
			local waitTime
			if isAprilFools and isAprilFools() then
				const aprilData = NAStuff and NAStuff.AprilFoolsData or {}
				const soundCooldown = aprilData.prankSoundCooldown or {}
				waitTime = NAmanage._bgScaledWait(tonumber(soundCooldown.min) or 300, tonumber(soundCooldown.max) or 480) -- 5-8 minutes (AF mode), scaled per user
			else
				waitTime = NAmanage._bgScaledWait(180, 300) -- 3-5 minutes, scaled per user
			end
			Wait(waitTime)
			SpawnCall(NAmanage._bgSound)
		end
	end)
end

if not NAStuff._bgOverlayLoopStarted then
	NAStuff._bgOverlayLoopStarted = true
	SpawnCall(function()
		if not (NAmanage._bgEnabled and NAmanage._bgEnabled()) then
			return
		end

		while true do
			local waitTime
			if isAprilFools and isAprilFools() then
				const aprilData = NAStuff and NAStuff.AprilFoolsData or {}
				const overlayCooldown = aprilData.prankOverlayCooldown or {}
				waitTime = NAmanage._bgScaledWait(tonumber(overlayCooldown.min) or 420, tonumber(overlayCooldown.max) or 720) -- 7-12 minutes (AF mode), scaled per user
			else
				waitTime = NAmanage._bgScaledWait(300, 900) -- 5-15 minutes, scaled per user
			end
			Wait(waitTime)
			SpawnCall(NAmanage._bgOverlay)
		end
	end)
end

bringc={}

--[[ Welcome Messages ]]--
msg = {
	"Hey!",
	"Hello!",
	"Hi there!",
	"Howdy!",
	"Yo!",
	"Sup!",
	"Heyo!",
	"Hiya!",
	"Hey, buddy!",
	"Nice to see you!",
	"Good to have you here!",
	"Glad you're here!",
	"Welcome aboard!",
	"Pleasure to meet you!",
	"What's up?",
	"How's it going?",
	"What's crackin'?",
	"What's poppin'?",
	"Hey, superstar!",
	"Hey, champ!",
	"Hey, legend!",
	"Welcome, friend!",
	"Welcome to the fam!",
	"Welcome to the party!",

	"Hola!",
	"Bonjour!",
	"Ciao!",
	"Namaste!",
	"G'day mate!",
	"Salutations!",
	"Greetings!",
	"Peace!",
	"Salute!",
}

--[[ Prediction ]]--
function levenshtein(s, t)
	const lenS, lenT = #s, #t
	if lenS == 0 then return lenT end
	if lenT == 0 then return lenS end

	const d = {}

	for i = 0, lenS do
		d[i] = {}
		d[i][0] = i
	end
	for j = 1, lenT do
		d[0][j] = j
	end

	for i = 1, lenS do
		for j = 1, lenT do
			const cost = (s:sub(i, i) == t:sub(j, j)) and 0 or 1
			d[i][j] = math.min(
				d[i - 1][j] + 1,
				d[i][j - 1] + 1,
				d[i - 1][j - 1] + cost
			)
		end
	end

	return d[lenS][lenT]
end

function didYouMean(input)
	local bestMatch = nil
	local lowestDistance = math.huge

	const function cc(collection)
		for name in collection do
			const distance = levenshtein(input, name)
			if distance < lowestDistance then
				lowestDistance = distance
				bestMatch = name
			end
		end
	end

	cc(cmds.Commands)
	cc(cmds.Aliases)
	cc(cmds.NASAVEDALIASES)

	return bestMatch
end

NAmanage.stripMarkup=function(s)
	s = GSub(s,"<[^>]+>","")
	s = GSub(s,"%[[^%]]+%]","")
	s = GSub(s,"%([^%)]+%)","")
	s = GSub(s,"{[^}]+}","")
	s = GSub(s,"【[^】]+】","")
	s = GSub(s,"〖[^〗]+〗","")
	s = GSub(s,"«[^»]+»","")
	s = GSub(s,"‹[^›]+›","")
	s = GSub(s,"「[^」]+」","")
	s = GSub(s,"『[^』]+』","")
	s = GSub(s,"（[^）]+）","")
	s = GSub(s,"〔[^〕]+〕","")
	s = GSub(s,"‖[^‖]+‖","")
	s = GSub(s,"%s+"," ")
	return GSub(s,"^%s*(.-)%s*$","%1")
end

--[[pqwodwjvxnskdsfo = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
function randomahhfunctionthatyouwontgetit(data)
	data = data:gsub('[^'..pqwodwjvxnskdsfo..'=]', '')
	return (data:gsub('.', function(x)
		if (x == '=') then return '' end
		r, f = '', (pqwodwjvxnskdsfo:find(x) - 1)
		for i = 6, 1, -1 do
			r = r..(f % 2^i - f % 2^(i - 1) > 0 and '1' or '0')
		end
		return r
	end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
		if (#x ~= 8) then return '' end
		c = 0
		for i = 1, 8 do
			c = c + (x:sub(i, i) == '1' and 2^(8 - i) or 0)
		end
		return string.char(c)
	end))
end]]
function isRelAdmin(Player)
	if not Player then
		return false
	end
	const admins = _na_env and _na_env.NAadminsLol
	if type(admins) ~= "table" then
		return false
	end
	for _, id in admins do
		if Player.UserId == id then
			return true
		end
	end
	return false
end

NAmanage.rebuildIndex=__NA_SPLIT_LAZY("part-005.lua", 195300, 196780, 0, "NA-split/common/part-005.lua:5182")

NAmanage.rebuildSearchAliasCache = function()
	table.clear(aliasOwnerByAlias)
	table.clear(savedOwnerByAlias)
	const dataToName = {}
	for cmdName, data in cmds.Commands or {} do
		dataToName[data] = cmdName
	end
	for alias, data in cmds.Aliases or {} do
		const owner = dataToName[data]
		if owner then
			aliasOwnerByAlias[alias] = owner
		end
	end
	for alias, original in cmds.NASAVEDALIASES or {} do
		if type(original) == "string" and original ~= "" then
			savedOwnerByAlias[alias] = original
		end
	end
end

NAmanage.applyCommandDataPackage = NAmanage.applyCommandDataPackage or __NA_SPLIT_LAZY("part-005.lua", 197390, 198537, 0, "NA-split/common/part-005.lua:5252")

NAmanage.ControlLock_FromString = __NA_SPLIT_LAZY("part-005.lua", 198576, 199087, 0, "NA-split/common/part-005.lua:5286")

NAmanage.ControlLock_ToString = function()
	NAStuff._ctrlLockKeys = Concat(NAStuff._ctrlLockList, ",")
	return NAStuff._ctrlLockKeys
end

NAmanage.ControlLock_Apply = function(keys)
	if not IsOnPC then DebugNotif("PC-only feature") return end
	const player = Services.Players.LocalPlayer
	const mlc = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"):WaitForChild("CameraModule"):WaitForChild("MouseLockController")
	const boundKeys = mlc:WaitForChild("BoundKeys")
	boundKeys.Value = keys
	DebugNotif("Shiftlock keys set to "..keys)
end

NAmanage.ControlLock_AddKey = function(keyName)
	if not keyName or keyName == "" then return end
	if not NAStuff._ctrlLockSet[keyName] then
		Insert(NAStuff._ctrlLockList, keyName)
		NAStuff._ctrlLockSet[keyName] = true
		NAmanage.ControlLock_ToString()
		NAmanage.ControlLock_Apply(NAStuff._ctrlLockKeys)
		DebugNotif("Added "..keyName.." to Shiftlock keys")
	else
		DebugNotif(keyName.." already in list")
	end
end

NAmanage.ControlLock_RemoveKey = function(keyName)
	if not keyName or keyName == "" then return end
	if NAStuff._ctrlLockSet[keyName] then
		const idx = Discover(NAStuff._ctrlLockList, keyName)
		if idx then table.remove(NAStuff._ctrlLockList, idx) end
		NAStuff._ctrlLockSet[keyName] = nil
		NAmanage.ControlLock_ToString()
		NAmanage.ControlLock_Apply(NAStuff._ctrlLockKeys)
		DebugNotif("Removed "..keyName.." from Shiftlock keys")
	else
		DebugNotif(keyName.." not in list")
	end
end

NAmanage.ControlLock_ClearToDefault = function()
	NAStuff._ctrlLockList = {"LeftShift","RightShift"}
	NAStuff._ctrlLockSet = {LeftShift=true, RightShift=true}
	NAmanage.ControlLock_ToString()
	NAmanage.ControlLock_Apply(NAStuff._ctrlLockKeys)
end

NAmanage.ControlLock_Bind = function()
	NAlib.disconnect("controllock_persist")
	if NAStuff._ctrlLockPersist and IsOnPC then
		NAlib.connect("controllock_persist", Services.Players.LocalPlayer.CharacterAdded:Connect(function()
			NAmanage.ControlLock_Apply(NAStuff._ctrlLockKeys)
		end))
	end
end

function nameChecker(p)
	if not NAlib.isProperty(p, "DisplayName") then
		return p.Name
	end

	const displayName = p.DisplayName
	if displayName:lower() == p.Name:lower() then
		return '@'..p.Name
	else
		return displayName..' (@'..p.Name..')'
	end
end

function ParseArguments(input)
	if not input or input:match("^%s*$") then
		return nil
	end

	const args = {}
	for arg in string.gmatch(input, "[^%s]+") do
		Insert(args, arg)
	end
	return args
end

NAmanage.CommandArgumentAutofillFixedIndex = {
	addalias = 2;
	addbutton = 2;
	ab = 2;
	addautoexec = 2;
	aaexec = 2;
	addae = 2;
	addauto = 2;
	aexecadd = 2;
	cmdloop = 2;
	commandloop = 2;
	ifundone = 2;
	ifnotdone = 2;
	ifnew = 2;
	propertychanged = 4;
	changed = 4;
	pchanged = 4;
	propchanged = 4;
}

NAmanage.commandArgumentAutofillIndex = __NA_SPLIT_LAZY("part-005.lua", 202000, 202569, 0, "NA-split/common/part-005.lua:5405")

NAmanage.getCmdAutofillContext = __NA_SPLIT_LAZY("part-005.lua", 202607, 204484, 0, "NA-split/common/part-005.lua:5432")

NAmanage.composeCmdAutofillText = function(ctx, commandName)
	const name = NAmanage.stripChar(tostring(commandName or ""))
	if name == "" then
		return ""
	end
	if ctx and (ctx.mode == "command-argument" or ctx.mode == "cmdloop-command" or ctx.suffix ~= "" or ctx.prefix ~= "") then
		return (ctx.prefix or "")..name..(ctx.suffix or "")
	end
	return name
end

NAgui.MakeSwitchRow=__NA_SPLIT_LAZY("part-005.lua", 204880, 207025, 0, "NA-split/common/part-005.lua:5509")

NAmanage._normPlayer = function(p)
	if typeof(p) == "Instance" and p:IsA("Player") then return p end
	if type(p) == "string" then
		const targets = NAmanage.getPlr and NAmanage.getPlr("exactuser:"..p) or {}
		return targets[1]
	end
	return nil
end

NAmanage._makeCtx = __NA_SPLIT_LAZY("part-005.lua", 207308, 208639, 0, "NA-split/common/part-005.lua:5597")

NAmanage._parseSelectorPrefix = __NA_SPLIT_LAZY("part-005.lua", 208676, 209642, 0, "NA-split/common/part-005.lua:5642")

NAmanage._selectorPasses = __NA_SPLIT_LAZY("part-005.lua", 209674, 211158, 0, "NA-split/common/part-005.lua:5679")

NAmanage._expandTokens = __NA_SPLIT_LAZY("part-005.lua", 211188, 212652, 0, "NA-split/common/part-005.lua:5728")

NAmanage.ExecuteBindings = __NA_SPLIT_LAZY("part-005.lua", 212684, 213442, 0, "NA-split/common/part-005.lua:5751")

NAmanage.BinderTrim = function(text)
	if type(text) ~= "string" then
		return ""
	end
	return text:match("^%s*(.-)%s*$") or ""
end

NAmanage.BinderSplitSequence = function(raw)
	const steps = {}
	const text = NAmanage.BinderTrim(raw)
	if text == "" then
		return steps
	end

	for part in text:gmatch("[^;\n]+") do
		const step = NAmanage.BinderTrim(part)
		if step ~= "" then
			Insert(steps, step)
		end
	end

	if #steps == 0 and text ~= "" then
		Insert(steps, text)
	end

	return steps
end

NAmanage.BinderWaitFromStep = function(step)
	const trimmed = NAmanage.BinderTrim(step)
	if trimmed == "" then
		return nil
	end

	const lower = Lower(trimmed)
	const num = lower:match("^wait%s+([%-]?[%d%.]+)$")
		or lower:match("^delay%s+([%-]?[%d%.]+)$")
		or lower:match("^pause%s+([%-]?[%d%.]+)$")

	if not num then
		return nil
	end

	local seconds = tonumber(num)
	if not seconds then
		return nil
	end
	if seconds < 0 then
		seconds = 0
	end
	return seconds
end

NAmanage.BinderRunSequence = function(raw)
	const steps = NAmanage.BinderSplitSequence(raw)
	if #steps == 0 then
		return false, "No steps provided"
	end

	for _, step in steps do
		const waitTime = NAmanage.BinderWaitFromStep(step)
		if waitTime ~= nil then
			Wait(waitTime)
		else
			const args = ParseArguments(step)
			if args and args[1] then
				cmd.run(args)
			end
		end
	end

	return true
end

NAmanage.BinderHasEntries = function(evName)
	const list = Bindings and Bindings[evName]
	if type(list) ~= "table" then
		return false
	end
	for _, entry in list do
		if NAmanage.BinderEntryText(entry) ~= "" then
			return true
		end
	end
	return false
end

NAmanage.BinderNeedsToolHooks = function()
	return NAmanage.BinderHasEntries("OnEquipItem")
		or NAmanage.BinderHasEntries("OnUnequipItem")
end

NAmanage.BinderNeedsHumanoidHooks = function()
	return NAmanage.BinderHasEntries("OnDeath")
		or NAmanage.BinderHasEntries("OnKill")
		or NAmanage.BinderHasEntries("OnDamage")
		or NAmanage.BinderHasEntries("OnJump")
end

NAmanage.BinderNeedsCharacterHooks = function()
	return NAmanage.BinderHasEntries("OnSpawn")
		or NAmanage.BinderNeedsToolHooks()
		or NAmanage.BinderNeedsHumanoidHooks()
end

loadedResults = __NA_SPLIT_LAZY("part-005.lua", 215721, 216475, 215743, "NA-split/common/part-005.lua:5882")

NAmanage.prepareTeleportCleanup = NAmanage.prepareTeleportCleanup or __NA_SPLIT_LAZY("part-005.lua", 216549, 217629, 0, "NA-split/common/part-005.lua:5919")

NAmanage.queueNA = function()
	if NAStuff._qotQueued then return true end
	if type(opt.queueteleport) ~= "function" or type(opt.loader) ~= "string" or opt.loader == "" then return false end
	NAStuff._qotQueued = true
	const ok, res = pcall(opt.queueteleport, opt.loader)
	if not ok or res == false then
		NAStuff._qotQueued = false
		return false
	end
	return true
end

NAStuff.onTP = LocalPlayer.OnTeleport
if NAStuff.onTP and typeof(NAStuff.onTP) == "RBXScriptSignal" then
	if NAStuff.onTPConnection then
		pcall(function() NAStuff.onTPConnection:Disconnect() end)
	end
	NAStuff.onTPConnected = true
	pcall(function()
		NAStuff.onTPConnection = NAStuff.onTP:Connect(function(...)
			const tpState = select(1, ...)
			const stateName = (typeof(tpState) == "EnumItem" and tpState.Name) or tostring(tpState or "")
			if stateName == "Failed" then
				NAStuff.teleportTransition = false
				NAStuff.teleportTransitionSince = nil
				NAStuff._qotQueued = false
				NAStuff._qotAprilQueued = false
				if type(NAmanage.TeleportGui_Clear) == "function" then
					pcall(NAmanage.TeleportGui_Clear)
				end
				if type(NAmanage.GameTeleportGui_Reset) == "function" then
					pcall(NAmanage.GameTeleportGui_Reset)
				end
				if type(NAmanage.TryExperienceFallback) == "function" then
					local fallbackOk, fallbackErr = NAmanage.TryExperienceFallback("LocalPlayer.OnTeleport Failed")
					if not fallbackOk and fallbackErr and fallbackErr ~= "No pending ExperienceService fallback" then
						DebugNotif("ExperienceService fallback failed: "..tostring(fallbackErr), 4)
					end
				end
				return
			end
			if stateName == "RequestedFromServer" or stateName == "Started" or stateName == "WaitingForServer" or stateName == "InProgress" then
				if type(NAmanage.GameTeleportGui_OnTeleport) == "function" then
					pcall(NAmanage.GameTeleportGui_OnTeleport, tpState, select(2, ...), select(3, ...))
				end
				NAmanage.prepareTeleportCleanup()
				if NAQoTEnabled then
					NAmanage.queueNA()
				end
				if not NAStuff._qotAprilQueued and isAprilFools() and type(opt.queueteleport) == "function" then
					NAStuff._qotAprilQueued = true
					pcall(opt.queueteleport, [[
						local env = (getgenv and getgenv()) or _G or {}
						env.ActivateAprilMode = true
					]])
				end
			end
		end)
	end)
end

if Services.TeleportService then
	NAStuff.teleportTransitionFailHook = true
	pcall(function()
		NAlib.disconnect("na_teleport_transition_fail")
		NAlib.connect("na_teleport_transition_fail", Services.TeleportService.TeleportInitFailed:Connect(function(player, result, errorMessage)
			const lp = Services.Players and Services.Players.LocalPlayer
			if lp and player == lp then
				NAStuff.teleportTransition = false
				NAStuff.teleportTransitionSince = nil
				NAStuff._qotQueued = false
				NAStuff._qotAprilQueued = false
				if type(NAmanage.TeleportGui_Clear) == "function" then
					pcall(NAmanage.TeleportGui_Clear)
				end
				if type(NAmanage.GameTeleportGui_Reset) == "function" then
					pcall(NAmanage.GameTeleportGui_Reset)
				end
				if type(NAmanage.TryExperienceFallback) == "function" then
					local fallbackOk, fallbackErr = NAmanage.TryExperienceFallback("TeleportInitFailed: "..tostring(result).." "..tostring(errorMessage))
					if not fallbackOk and fallbackErr and fallbackErr ~= "No pending ExperienceService fallback" then
						DebugNotif("ExperienceService fallback failed: "..tostring(fallbackErr), 4)
					end
				end
			end
		end))
	end)
end

NAmanage.cloneArgsArray=function(source)
	const out = {}
	if source then
		for i, v in source do
			out[i] = v
		end
	end
	return out
end

NAStuff._doneCommands = NAStuff._doneCommands or {}

NAmanage.commandPrimaryName = function(commandData, fallback)
	if commandData then
		for name, data in cmds.Commands or {} do
			if data == commandData then
				return name
			end
		end
	end
	return Lower(tostring(fallback or ""))
end

NAmanage.commandDoneKey = __NA_SPLIT_LAZY("part-005.lua", 221670, 222235, 0, "NA-split/common/part-005.lua:6079")

NAmanage.markCommandDone = function(rawArgs)
	const key = NAmanage.commandDoneKey(rawArgs)
	if key and key ~= "" then
		NAStuff._doneCommands[key] = true
	end
end

NAmanage.markCommandUndone = function(rawArgs)
	local _, primary = NAmanage.commandDoneKey(rawArgs)
	if not primary or primary == "" then
		return
	end
	if Sub(primary, 1, 2) ~= "un" then
		return
	end
	const base = Sub(primary, 3)
	if base == "" then
		return
	end
	for key in NAStuff._doneCommands do
		if key == base or Sub(key, 1, #base + 1) == base.." " then
			NAStuff._doneCommands[key] = nil
		end
	end
end

NAmanage.commandWasDone = function(rawArgs)
	const key = NAmanage.commandDoneKey(rawArgs)
	return key and NAStuff._doneCommands[key] == true
end

NAmanage.updateLastCommand=function(rawArgs)
	if type(rawArgs) ~= "table" then return end
	const first = rawArgs[1]
	if type(first) ~= "string" then return end
	const lowerFirst = Lower(first)
	if lowerFirst == "lastcommand" or lowerFirst == "lastcmd" then
		return
	end
	if NAStuff._lastCommand then
		NAStuff._prevCommand = NAmanage.cloneArgsArray(NAStuff._lastCommand)
	else
		NAStuff._prevCommand = nil
	end
	NAStuff._lastCommand = rawArgs
end

NAmanage.tryIYIntegration=__NA_SPLIT_LAZY("part-005.lua", 223488, 225463, 0, "NA-split/common/part-005.lua:6144")

NAmanage.tryCmdIntegration=__NA_SPLIT_LAZY("part-005.lua", 225495, 227912, 0, "NA-split/common/part-005.lua:6184")

--[[ COMMAND FUNCTIONS ]]--
commandcount=0
NAmanage.makeUniqueAlias=__NA_SPLIT_LAZY("part-005.lua", 227987, 229011, 0, "NA-split/common/part-005.lua:6246")
Loops = {}
NAmanage.ensurePatchedInfo=__NA_SPLIT_LAZY("part-005.lua", 229053, 229760, 0, "NA-split/common/part-005.lua:6277")

NAmanage.wrapPatchedFunc=function(func)
	if type(func) ~= "function" then
		return function()
			DoNotif("This command is patched and may not work. It could work again later or never be fixed; patched commands may be removed from NA if they stay patched.", 5)
		end
	end
	return function(...)
		DoNotif("This command is patched and may not work. It could work again later or never be fixed; patched commands may be removed from NA if they stay patched.", 5)
		return func(...)
	end
end

NAmanage.CmdArgDetect = NAmanage.CmdArgDetect or {}
NAmanage.CmdArgDetect.trim = NAmanage.CmdArgDetect.trim or function(text)
	text = tostring(text or "")
	text = text:gsub("^%s+", "")
	text = text:gsub("%s+$", "")
	return text
end

NAmanage.CmdArgDetect.aliasSet = NAmanage.CmdArgDetect.aliasSet or function(aliases)
	NAmanage.CmdArgDetect._aliasSet = NAmanage.CmdArgDetect._aliasSet or {}
	table.clear(NAmanage.CmdArgDetect._aliasSet)
	if type(aliases) == "table" then
		for i = 2, #aliases do
			if type(aliases[i]) == "string" and aliases[i] ~= "" then
				NAmanage.CmdArgDetect._aliasSet[Lower(aliases[i])] = true
			end
		end
	end
	return NAmanage.CmdArgDetect._aliasSet
end

NAmanage.CmdArgDetect.inner = NAmanage.CmdArgDetect.inner or function(block)
	if type(block) ~= "string" or #block < 2 then
		return ""
	end
	return NAmanage.CmdArgDetect.trim(Sub(block, 2, #block - 1))
end

NAmanage.CmdArgDetect.isBadgeBlock = NAmanage.CmdArgDetect.isBadgeBlock or function(inner)
	inner = Lower(NAmanage.CmdArgDetect.trim(inner))
	return inner == "patched" or inner == "na" or inner == "iy"
end

NAmanage.CmdArgDetect.isAliasParen = NAmanage.CmdArgDetect.isAliasParen or __NA_SPLIT_LAZY("part-005.lua", 231469, 232207, 0, "NA-split/common/part-005.lua:6350")

NAmanage.CmdArgDetect.has = NAmanage.CmdArgDetect.has or __NA_SPLIT_LAZY("part-005.lua", 232269, 233125, 0, "NA-split/common/part-005.lua:6377")

NAmanage.inferRequiresArguments=__NA_SPLIT_LAZY("part-005.lua", 233162, 233703, 0, "NA-split/common/part-005.lua:6406")

NAStuff.CommandBuildRevision = tonumber(NAStuff.CommandBuildRevision) or 0
NAmanage.invalidateCommandBuild = NAmanage.invalidateCommandBuild or function()
	NAStuff.CommandBuildRevision = (tonumber(NAStuff.CommandBuildRevision) or 0) + 1
	NAStuff.CommandBuildSignatureCache = nil
	NAStuff.CommandBuildSignatureCacheRevision = nil
	return NAStuff.CommandBuildRevision
end

NAmanage.StartupCommandBudgetStep = NAmanage.StartupCommandBudgetStep or __NA_SPLIT_LAZY("part-005.lua", 234160, 235700, 0, "NA-split/common/part-005.lua:6429")

NAmanage.IsSFWRestrictedCommand = function(data)
	return type(data) == "table"
		and type(data[4]) == "table"
		and data[4].sfwRestricted == true
end

NAStuff.SFWHiddenCommands = {
	Commands = {};
	Aliases = {};
}

NAmanage.RefreshSFWCommandRegistry = __NA_SPLIT_LAZY("part-005.lua", 235968, 237679, 0, "NA-split/common/part-005.lua:6480")

NAmanage.SetSFWMode = function(enabled, opts)
	opts = type(opts) == "table" and opts or {}
	NAStuff.SFWMode = enabled ~= false
	if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
		pcall(NAmanage.NASettingsSet, "sfwMode", NAStuff.SFWMode)
	end
	NAmanage.RefreshSFWCommandRegistry({ refresh = opts.refresh ~= false })
	if opts.notify == true then
		DoNotif("SFW Mode "..(NAStuff.SFWMode and "Enabled" or "Disabled"), 2)
	end
	return NAStuff.SFWMode
end

cmd.add = __NA_SPLIT_LAZY("part-005.lua", 238183, 240547, 0, "NA-split/common/part-005.lua:6557")

cmd.addRestricted = function(aliases, info, func, requiresArguments, meta)
	if type(requiresArguments) == "table" and meta == nil then
		meta = requiresArguments
		requiresArguments = nil
	end
	meta = type(meta) == "table" and meta or {}
	meta.sfwRestricted = true
	return cmd.add(aliases, info, func, requiresArguments, meta)
end

cmd.addPatched = function(aliases, info, func, requiresArguments)
	return cmd.add(aliases, NAmanage.ensurePatchedInfo(info), NAmanage.wrapPatchedFunc(func), requiresArguments, { patched = true })
end

NAmanage._unloadCleanups = type(NAmanage._unloadCleanups) == "table" and NAmanage._unloadCleanups or {}

NAmanage.RegisterUnloadCleanup = function(key, callback, priority)
	if type(key) ~= "string" or key == "" or type(callback) ~= "function" then
		return false
	end
	NAmanage._unloadCleanups[key] = {
		callback = callback,
		priority = tonumber(priority) or 0,
	}
	return true
end

NAmanage.UnregisterUnloadCleanup = function(key)
	if type(key) == "string" then
		NAmanage._unloadCleanups[key] = nil
	end
end
