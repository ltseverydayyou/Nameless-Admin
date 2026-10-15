if type(NAmanage.queueCommandDataBuild) == "function" then
	NAmanage.queueCommandDataBuild({ force = true; startup = true; })
else
	NAgui.loadCMDS({ force = true })
end
NAgui.searchCommands()
Defer(function()
	if type(NAmanage.ApplyCmdAutofillVisibility) == "function" then
		NAmanage.ApplyCmdAutofillVisibility({ refresh = false })
	end
end)

NAgui.autoFILLLL=function()
	if not NAUIMANAGER.cmdInput then return end
	if not NAmanage.isCmdBarActive() then
		if predictionInput then
			predictionInput.Text = ""
		end
		NAStuff.lastCmdAutofillCompletion = ""
		NAgui.hideFill()
		return
	end
	const ctx = NAmanage.getCmdAutofillContext(NAUIMANAGER.cmdInput.Text or "")
	const query = ctx.query or ""
	lastSearchText = query
	gen += 1
	NAmanage.performSearch(query, ctx)
end

if NAUIMANAGER.cmdInput then
	NAlib.disconnect("cmdbar_input_focused")
	NAlib.connect("cmdbar_input_focused", NAUIMANAGER.cmdInput.Focused:Connect(function()
		NAStuff.cmdSearchSuspendUntil = 0
		Delay(0, NAgui.autoFILLLL)
	end))
	NAlib.disconnect("cmdbar_input_soft_click")
	NAlib.connect("cmdbar_input_soft_click", NAUIMANAGER.cmdInput.InputBegan:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
			and NAmanage.CmdInputUseSoftFocus and NAmanage.CmdInputUseSoftFocus() then
			NAgui.barSelect(0.12)
			NAmanage.CmdSoftInputStart()
		end
	end))
end

--[[ OPEN THE COMMAND BAR ]]--
--[[mouse.KeyDown:Connect(function(k)
	if k:lower()==opt.prefix then
		Wait();
		NAgui.barSelect()
		cmdInput.Text=''
		cmdInput:CaptureFocus()
	end
end)]]
NAlib.disconnect("cmdbar_hotkeys")
NAStuff.prefixKeyAliasMap = NAStuff.prefixKeyAliasMap or {
	[";"] = "Semicolon",
	[","] = "Comma",
	["."] = "Period",
	["/"] = "Slash",
	["\\"] = "BackSlash",
	["`"] = "Backquote",
	["-"] = "Minus",
	["="] = "Equals",
	["["] = "LeftBracket",
	["]"] = "RightBracket",
	["'"] = "Quote",
}
NAStuff.prefixDigitMap = NAStuff.prefixDigitMap or {
	["0"] = Enum.KeyCode.Zero,
	["1"] = Enum.KeyCode.One,
	["2"] = Enum.KeyCode.Two,
	["3"] = Enum.KeyCode.Three,
	["4"] = Enum.KeyCode.Four,
	["5"] = Enum.KeyCode.Five,
	["6"] = Enum.KeyCode.Six,
	["7"] = Enum.KeyCode.Seven,
	["8"] = Enum.KeyCode.Eight,
	["9"] = Enum.KeyCode.Nine,
}
NAStuff.cachedPrefixChar = NAStuff.cachedPrefixChar or nil
NAStuff.cachedPrefixKey = NAStuff.cachedPrefixKey or nil
NAStuff.pfxMap = NAStuff.pfxMap or (function()
	const lookup = {}
	local ok, enumItems = pcall(function()
		return Enum.KeyCode:GetEnumItems()
	end)
	if ok and type(enumItems) == "table" then
		for _, keyCode in enumItems do
			const keyName = Lower(tostring(keyCode.Name or ""))
			if keyName ~= "" then
				lookup[keyName] = keyCode
			end
			const keyValue = tonumber(keyCode.Value)
			if keyValue then
				lookup[keyValue] = keyCode
			end
		end
	end
	return lookup
end)()
originalIO.resolvePrefixKey=__NA_SPLIT_LAZY("part-023.lua", 2980, 4384, 0, "NA-split/common/part-023.lua:102")
NAlib.connect("cmdbar_soft_repeat_end", Services.UserInputService.InputEnded:Connect(function(i, g)
	if not (NAmanage.isCmdSoftInputActive and NAmanage.isCmdSoftInputActive()) then
		return
	end
	if not i or i.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	const repeatKey = NAStuff and NAStuff.cmdInputSoftRepeatKey or nil
	if i.KeyCode == Enum.KeyCode.Backspace
		or i.KeyCode == Enum.KeyCode.Delete
		or (repeatKey ~= nil and i.KeyCode == repeatKey) then
		if NAmanage.CmdInputStopKeyRepeat then
			NAmanage.CmdInputStopKeyRepeat()
		end
	end
end))
NAlib.connect("cmdbar_hotkeys", Services.UserInputService.InputBegan:Connect(function(i, g)
	if NAmanage.HandleCmdSoftInput and NAmanage.HandleCmdSoftInput(i, g) then
		return
	end
	if not i or i.UserInputType ~= Enum.UserInputType.Keyboard then
		return
	end
	if i.KeyCode == Enum.KeyCode.Tab
		and (__lt.cm("UserInputService", "GetFocusedTextBox") == (NAUIMANAGER and NAUIMANAGER.cmdInput)) then
		NAmanage.CmdInputApplyPrediction()
		return
	end
	if g then return end
	const k = originalIO.resolvePrefixKey()
	if not k or i.KeyCode ~= k then
		return
	end
	const cmdInput = NAUIMANAGER and NAUIMANAGER.cmdInput
	if not cmdInput then
		return
	end
	const now = os.clock()
	if NAStuff._cmdbarFocusPending then
		return
	end
	const lastFocusHotkey = tonumber(NAStuff._cmdbarFocusHotkeyTick) or 0
	if (now - lastFocusHotkey) < 0.12 then
		return
	end
	NAStuff._cmdbarFocusHotkeyTick = now
	NAStuff._cmdbarFocusPending = true
	Defer(function()
		const box = NAUIMANAGER and NAUIMANAGER.cmdInput
		if not box then
			NAStuff._cmdbarFocusPending = false
			return
		end
		const focused = NAgui.activateCmdInput({
			clear = true,
			prefixChar = tostring(opt.prefix or ""):sub(1, 1)
		})
		if not focused and type(DoNotif) == "function" then
			DoNotif("Command bar focus delayed.", 1.5)
		end
		NAStuff._cmdbarFocusPending = false
	end)
end))

--[[ CLOSE THE COMMAND BAR ]]--
NAlib.disconnect("cmdbar_input_focuslost")
NAlib.connect("cmdbar_input_focuslost", NAUIMANAGER.cmdInput.FocusLost:Connect(function(enter)
	if NAmanage.isCmdSoftInputActive and NAmanage.isCmdSoftInputActive() then
		return
	end
	if IsOnMobile and NAStuff.cmdFocusGuardUntil and os.clock() < NAStuff.cmdFocusGuardUntil then
		return
	end
	if IsOnMobile and NAStuff.autofillRefocusGuard > 0 and os.clock() < NAStuff.autofillRefocusGuard then
		return
	end
	if IsOnMobile and NAStuff.cmdFocusGuardUntil then
		const sinceGuardStart = os.clock() - (NAStuff.cmdFocusGuardUntil - 0.45)
		if sinceGuardStart > 0 and sinceGuardStart < 0.55 then
			return
		end
	end
	if NAStuff.autofillSelecting then
		return
	end
	if enter then
		NAStuff.cmdSearchSuspendUntil = os.clock() + 0.35
		gen += 1
		local txt = NAmanage.stripChar(NAUIMANAGER.cmdInput.Text or "")
		if txt and #txt > 0 then
			const prefix = tostring(opt.prefix or "")
			if prefix ~= "" then
				const escapedPrefix = (NAmanage.StreamerEscapePattern and NAmanage.StreamerEscapePattern(prefix)) or prefix:gsub("([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
				txt = txt:gsub("^%s*"..escapedPrefix.."+%s*", "")
			end
			if txt ~= "" then
				Defer(function()
					NAlib.parseCommand(prefix..txt)
				end)
			end
		end
	end
	if predictionInput then
		predictionInput.Text = ""
	end
	local checkDelay = 0.05
	if IsOnMobile and NAStuff.autofillRefocusGuard > 0 then
		checkDelay = math.max(0.22, NAStuff.autofillRefocusGuard - os.clock())
	end
	Wait(checkDelay)
	if NAmanage.isCmdSoftInputActive and NAmanage.isCmdSoftInputActive() then
		return
	end
	if not NAUIMANAGER.cmdInput:IsFocused() then NAgui.barDeselect() end
end))

NAlib.disconnect("cmdbar_input_text")
NAlib.connect("cmdbar_input_text", NAUIMANAGER.cmdInput:GetPropertyChangedSignal("Text"):Connect(function()
	if not NAUIMANAGER.cmdInput then
		return
	end

	const suspendedUntil = tonumber(NAStuff.cmdSearchSuspendUntil) or 0
	if suspendedUntil > 0 and os.clock() < suspendedUntil then
		return
	end

	const box = NAUIMANAGER.cmdInput
	const t = box.Text
	const c = NAmanage.stripChar(t, false)
	if c ~= t then
		box.Text = c
		if NAmanage.CmdInputSetCursor then
			NAmanage.CmdInputSetCursor(box, #c + 1)
		else
			box.CursorPosition = #c + 1
		end
	end
	NAgui.searchCommands()
	if NAmanage.CmdInputUpdateSoftVisual then
		NAmanage.CmdInputUpdateSoftVisual()
	end
end))

if NAUIMANAGER.filterBox then
	NAlib.disconnect("waypoint_filter_text")
	NAlib.connect("waypoint_filter_text", NAUIMANAGER.filterBox:GetPropertyChangedSignal("Text"):Connect(NAmanage.UpdateWaypointList))
end
if NAUIMANAGER.WaypointSetBtn then
	NAlib.disconnect("waypoint_set_custom_btn")
	MouseButtonFix(NAUIMANAGER.WaypointSetBtn, function()
		NAmanage.WaypointSetFromUI()
	end)
end
if NAUIMANAGER.WaypointCurrentBtn then
	NAlib.disconnect("waypoint_current_fill_btn")
	MouseButtonFix(NAUIMANAGER.WaypointCurrentBtn, function()
		NAmanage.WaypointFillCurrentUI()
	end)
end
if NAUIMANAGER.WaypointCoordBox then
	NAlib.disconnect("waypoint_coord_enter")
	NAlib.connect("waypoint_coord_enter", NAUIMANAGER.WaypointCoordBox.FocusLost:Connect(function(enterPressed)
		if enterPressed and NAUIMANAGER.WaypointNameBox and NAUIMANAGER.WaypointNameBox.Text ~= "" then
			NAmanage.WaypointSetFromUI()
		end
	end))
end

NAmanage.ExecutorLSP_GetData = __NA_SPLIT_LAZY("part-023.lua", 9822, 655369, 0, "NA-split/common/part-023.lua:325")

NAStuff.ExecutorKeywordSet = NAStuff.ExecutorKeywordSet or {
	["and"] = true, ["break"] = true, ["continue"] = true, ["do"] = true, ["else"] = true, ["elseif"] = true,
	["end"] = true, ["false"] = true, ["for"] = true, ["function"] = true, ["if"] = true, ["in"] = true,
	["local"] = true, ["nil"] = true, ["not"] = true, ["or"] = true, ["repeat"] = true, ["return"] = true,
	["then"] = true, ["true"] = true, ["until"] = true, ["while"] = true, ["export"] = true, ["type"] = true,
	["typeof"] = true, ["as"] = true,
}
NAStuff.ExecutorGlobalSet = NAStuff.ExecutorGlobalSet or {
	["game"] = true, ["workspace"] = true, ["script"] = true, ["shared"] = true, ["plugin"] = true, ["Enum"] = true,
	["Color3"] = true, ["Vector2"] = true, ["Vector3"] = true, ["CFrame"] = true, ["UDim"] = true, ["UDim2"] = true,
	["Instance"] = true, ["TweenInfo"] = true, ["Ray"] = true, ["Rect"] = true, ["Region3"] = true, ["Random"] = true,
	["DateTime"] = true, ["NumberRange"] = true, ["NumberSequence"] = true, ["ColorSequence"] = true,
	["BrickColor"] = true, ["Axes"] = true, ["Faces"] = true, ["Font"] = true, ["math"] = true, ["string"] = true,
	["table"] = true, ["task"] = true, ["debug"] = true, ["coroutine"] = true, ["os"] = true, ["utf8"] = true,
	["vector"] = true,
	["pairs"] = true, ["ipairs"] = true, ["next"] = true, ["print"] = true, ["warn"] = true, ["error"] = true,
	["assert"] = true, ["pcall"] = true, ["xpcall"] = true, ["select"] = true, ["rawequal"] = true,
	["rawget"] = true, ["rawset"] = true, ["rawlen"] = true, ["setmetatable"] = true, ["getmetatable"] = true,
	["loadstring"] = true, ["load"] = true, ["require"] = true, ["tonumber"] = true, ["tostring"] = true,
	["type"] = true, ["typeof"] = true, ["unpack"] = true, ["wait"] = true, ["delay"] = true, ["spawn"] = true,
	["tick"] = true, ["time"] = true, ["elapsedTime"] = true, ["gcinfo"] = true, ["collectgarbage"] = true,
	["getfenv"] = true, ["setfenv"] = true, ["newproxy"] = true, ["settings"] = true, ["UserSettings"] = true,
}
NAStuff.ExecutorTypeSet = NAStuff.ExecutorTypeSet or {
	["any"] = true, ["boolean"] = true, ["buffer"] = true, ["nil"] = true, ["number"] = true,
	["string"] = true, ["thread"] = true, ["unknown"] = true, ["never"] = true, ["userdata"] = true,
}

NAmanage.ExecutorLSP_EnsureIndex = __NA_SPLIT_LAZY("part-023.lua", 657684, 658893, 0, "NA-split/common/part-023.lua:10340")

NAmanage.ExecutorLSP_SameInstance = __NA_SPLIT_LAZY("part-023.lua", 658934, 659493, 0, "NA-split/common/part-023.lua:10384")

NAmanage.ExecutorLSP_NormalizeType = __NA_SPLIT_LAZY("part-023.lua", 659535, 660051, 0, "NA-split/common/part-023.lua:10399")

NAmanage.ExecutorLSP_GetMemberMap = __NA_SPLIT_LAZY("part-023.lua", 660092, 661025, 0, "NA-split/common/part-023.lua:10414")

NAmanage.ExecutorLSP_GetLibraryMap = __NA_SPLIT_LAZY("part-023.lua", 661067, 661624, 0, "NA-split/common/part-023.lua:10447")

NAmanage.ExecutorLSP_GetLocalSymbols = __NA_SPLIT_LAZY("part-023.lua", 661668, 664036, 0, "NA-split/common/part-023.lua:10463")

NAmanage.ExecutorLSP_InferExprType = __NA_SPLIT_LAZY("part-023.lua", 664078, 666011, 0, "NA-split/common/part-023.lua:10514")

NAmanage.ExecutorLSP_MakeCompletion = function(label, kind, detail, replaceStart, replaceEnd, opts)
	opts = type(opts) == "table" and opts or {}
	return {
		label = label,
		kind = kind or "Value",
		detail = detail or "",
		replaceStart = replaceStart,
		replaceEnd = replaceEnd,
		callable = opts.callable == true,
		stringOnly = opts.stringOnly == true,
	}
end

NAmanage.ExecutorLSP_GetCompletions = __NA_SPLIT_LAZY("part-023.lua", 666432, 670751, 0, "NA-split/common/part-023.lua:10575")

NAmanage.ExecutorLSP_GetSignature = __NA_SPLIT_LAZY("part-023.lua", 670792, 671998, 0, "NA-split/common/part-023.lua:10660")

NAmanage.ExecutorLSP_Tokenize = __NA_SPLIT_LAZY("part-023.lua", 672035, 674287, 0, "NA-split/common/part-023.lua:10687")

NAmanage.ExecutorLSP_BuildHighlightLayers = __NA_SPLIT_LAZY("part-023.lua", 674336, 676959, 0, "NA-split/common/part-023.lua:10747")

NAmanage.ExecutorSplitEditorLines = NAmanage.ExecutorSplitEditorLines or function(source)
	source = tostring(source or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
	const out = {}
	for line in (source.."\n"):gmatch("(.-)\n") do
		out[#out + 1] = line
	end
	if #out == 0 then
		out[1] = ""
	end
	return out
end

NAmanage.ExecutorJoinEditorLines = NAmanage.ExecutorJoinEditorLines or function(lines)
	if type(lines) ~= "table" or #lines == 0 then
		return ""
	end
	return Concat(lines, "\n")
end

NAmanage.ExecutorRepairTabText = NAmanage.ExecutorRepairTabText or __NA_SPLIT_LAZY("part-023.lua", 677540, 678481, 0, "NA-split/common/part-023.lua:10814")

NAmanage.ExecutorSliceEditorLines = NAmanage.ExecutorSliceEditorLines or function(lines, firstLine, lastLine)
	const out = {}
	firstLine = math.max(1, tonumber(firstLine) or 1)
	lastLine = math.max(firstLine, tonumber(lastLine) or firstLine)
	for line = firstLine, lastLine do
		out[#out + 1] = tostring(lines[line] or "")
	end
	if #out == 0 then
		out[1] = ""
	end
	return Concat(out, "\n")
end

NAmanage.ExecutorReplaceEditorLineRange = NAmanage.ExecutorReplaceEditorLineRange or __NA_SPLIT_LAZY("part-023.lua", 678981, 679705, 0, "NA-split/common/part-023.lua:10858")

NAmanage.ExecutorStripLuauLineForIndent = NAmanage.ExecutorStripLuauLineForIndent or __NA_SPLIT_LAZY("part-023.lua", 679795, 681684, 0, "NA-split/common/part-023.lua:10879")

NAmanage.ExecutorSplitLuauStatementLine = NAmanage.ExecutorSplitLuauStatementLine or __NA_SPLIT_LAZY("part-023.lua", 681774, 683442, 0, "NA-split/common/part-023.lua:10961")

NAmanage.ExecutorFormatLuauLineSpacing = NAmanage.ExecutorFormatLuauLineSpacing or __NA_SPLIT_LAZY("part-023.lua", 683530, 686933, 0, "NA-split/common/part-023.lua:11034")

NAmanage.ExecutorLuauParenBalance = NAmanage.ExecutorLuauParenBalance or __NA_SPLIT_LAZY("part-023.lua", 687011, 687663, 0, "NA-split/common/part-023.lua:11169")

NAmanage.ExecutorCollapseLuauShortCalls = NAmanage.ExecutorCollapseLuauShortCalls or __NA_SPLIT_LAZY("part-023.lua", 687753, 689679, 0, "NA-split/common/part-023.lua:11204")

NAmanage.ExecutorFormatLuauSource = __NA_SPLIT_LAZY("part-023.lua", 689720, 692822, 0, "NA-split/common/part-023.lua:11271")
NAmanage.ExecutorMergeEditorChunks = NAmanage.ExecutorMergeEditorChunks or function(chunks)
	if type(chunks) ~= "table" or #chunks == 0 then
		return ""
	end
	return Concat(chunks, "")
end

NAmanage.ExecutorNormalizeTab = NAmanage.ExecutorNormalizeTab or __NA_SPLIT_LAZY("part-023.lua", 693087, 693641, 0, "NA-split/common/part-023.lua:11381")

NAmanage.ExecutorGetTabText = NAmanage.ExecutorGetTabText or function(tab)
	tab = NAmanage.ExecutorNormalizeTab(tab)
	if not tab then
		return ""
	end
	if tab.textDirty == true or type(tab.text) ~= "string" then
		tab.text = NAmanage.ExecutorJoinEditorLines(tab.lines)
		tab.chunks = { tab.text }
		tab.textDirty = false
	end
	return tostring(tab.text or "")
end

NAmanage.ExecutorPlaceSettingsPanel = NAmanage.ExecutorPlaceSettingsPanel or function(settingsPanel)
	settingsPanel.AnchorPoint = Vector2.new(1, 0)
	settingsPanel.Position = UDim2.new(1, -10, 0, 42)
end

NAmanage.ExecutorBindSetting = NAmanage.ExecutorBindSetting or function(toggle, hit, cfg, key, applySettings)
	const function flip()
		cfg[key] = not cfg[key]
		applySettings()
	end
	toggle.MouseButton1Click:Connect(flip)
	if hit then
		hit.MouseButton1Click:Connect(flip)
	end
end

NAStuff.ExecutorCodec = NAStuff.ExecutorCodec or {}
NAStuff.ExecutorCodec.Alphabet92 = " !#$%&()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmnopqrstuvwxyz{|}~"
NAStuff.ExecutorCodec.Base64Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

NAStuff.ExecutorCodec.Base64Encode = NAStuff.ExecutorCodec.Base64Encode or __NA_SPLIT_LAZY("part-023.lua", 694894, 695596, 0, "NA-split/common/part-023.lua:11435")

NAStuff.ExecutorCodec.Base64Decode = NAStuff.ExecutorCodec.Base64Decode or __NA_SPLIT_LAZY("part-023.lua", 695676, 696677, 0, "NA-split/common/part-023.lua:11456")

NAStuff.ExecutorCodec.HexDecode = NAStuff.ExecutorCodec.HexDecode or function(source)
	source = tostring(source or ""):gsub("%s+", "")
	if source == "" or #source % 2 ~= 0 or source:find("[^%x]") then
		return nil, "invalid hex"
	end
	const out = {}
	for i = 1, #source, 2 do
		out[#out + 1] = string.char(tonumber(source:sub(i, i + 1), 16))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.HexEncode = NAStuff.ExecutorCodec.HexEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		out[i] = string.format("%02X", string.byte(source, i))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Base64UrlEncode = NAStuff.ExecutorCodec.Base64UrlEncode or function(source)
	return (NAStuff.ExecutorCodec.Base64Encode(source):gsub("%+", "-"):gsub("/", "_"):gsub("=+$", ""))
end

NAStuff.ExecutorCodec.Base64UrlDecode = NAStuff.ExecutorCodec.Base64UrlDecode or function(source)
	source = tostring(source or ""):gsub("%s+", ""):gsub("-", "+"):gsub("_", "/")
	if source == "" or source:find("[^%w%+/%=]") then return nil, "invalid Base64URL" end
	while #source % 4 ~= 0 do source ..= "=" end
	return NAStuff.ExecutorCodec.Base64Decode(source)
end

NAStuff.ExecutorCodec.Base32Alphabet = NAStuff.ExecutorCodec.Base32Alphabet or "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

NAStuff.ExecutorCodec.Base32Encode = NAStuff.ExecutorCodec.Base32Encode or __NA_SPLIT_LAZY("part-023.lua", 698166, 698853, 0, "NA-split/common/part-023.lua:11521")

NAStuff.ExecutorCodec.Base32Decode = NAStuff.ExecutorCodec.Base32Decode or __NA_SPLIT_LAZY("part-023.lua", 698933, 699645, 0, "NA-split/common/part-023.lua:11547")

NAStuff.ExecutorCodec.PercentEncode = NAStuff.ExecutorCodec.PercentEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		out[i] = string.format("%%%02X", string.byte(source, i))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.PercentDecode = NAStuff.ExecutorCodec.PercentDecode or function(source)
	source = tostring(source or ""):gsub("%s+", "")
	if source == "" or #source % 3 ~= 0 then return nil, "invalid percent encoding" end
	const out = {}
	for i = 1, #source, 3 do
		if source:sub(i, i) ~= "%" then return nil, "invalid percent encoding" end
		const hex = source:sub(i + 1, i + 2)
		if not hex:match("^%x%x$") then return nil, "invalid percent byte" end
		out[#out + 1] = string.char(tonumber(hex, 16))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.DecimalEncode = NAStuff.ExecutorCodec.DecimalEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = tostring(string.byte(source, i)) end
	return table.concat(out, ",")
end

NAStuff.ExecutorCodec.DecimalDecode = NAStuff.ExecutorCodec.DecimalDecode or function(source)
	const out = {}
	for token in tostring(source or ""):gmatch("[^,%s]+") do
		const value = tonumber(token)
		if not value or value < 0 or value > 255 or value % 1 ~= 0 then return nil, "invalid decimal byte" end
		out[#out + 1] = string.char(value)
	end
	if #out == 0 then return nil, "empty decimal stream" end
	return table.concat(out)
end

NAStuff.ExecutorCodec.BinaryEncode = NAStuff.ExecutorCodec.BinaryEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		local value = string.byte(source, i)
		local bits = ""
		for bit = 7, 0, -1 do
			const unit = 2 ^ bit
			if value >= unit then bits ..= "1"; value -= unit else bits ..= "0" end
		end
		out[i] = bits
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.BinaryDecode = NAStuff.ExecutorCodec.BinaryDecode or function(source)
	source = tostring(source or ""):gsub("%s+", "")
	if source == "" or #source % 8 ~= 0 or source:find("[^01]") then return nil, "invalid binary stream" end
	const out = {}
	for i = 1, #source, 8 do
		out[#out + 1] = string.char(tonumber(source:sub(i, i + 7), 2))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.OctalEncode = NAStuff.ExecutorCodec.OctalEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.format("%03o", string.byte(source, i)) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.OctalDecode = NAStuff.ExecutorCodec.OctalDecode or function(source)
	source = tostring(source or ""):gsub("%s+", "")
	if source == "" or #source % 3 ~= 0 or source:find("[^0-7]") then return nil, "invalid octal stream" end
	const out = {}
	for i = 1, #source, 3 do
		const value = tonumber(source:sub(i, i + 2), 8)
		if not value or value > 255 then return nil, "invalid octal byte" end
		out[#out + 1] = string.char(value)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Rot13 = NAStuff.ExecutorCodec.Rot13 or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		local byte = string.byte(source, i)
		if byte >= 65 and byte <= 90 then byte = 65 + ((byte - 65 + 13) % 26)
		elseif byte >= 97 and byte <= 122 then byte = 97 + ((byte - 97 + 13) % 26) end
		out[i] = string.char(byte)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.ByteShift = NAStuff.ExecutorCodec.ByteShift or function(source, amount)
	source = tostring(source or "")
	amount = math.floor(tonumber(amount) or 0)
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.char((string.byte(source, i) + amount) % 256) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Complement = NAStuff.ExecutorCodec.Complement or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.char(255 - string.byte(source, i)) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.NibbleSwap = NAStuff.ExecutorCodec.NibbleSwap or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const byte = string.byte(source, i)
		out[i] = string.char((byte % 16) * 16 + math.floor(byte / 16))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.RotateLeft = NAStuff.ExecutorCodec.RotateLeft or function(source, amount)
	source = tostring(source or "")
	amount = math.floor(tonumber(amount) or 3) % 8
	if amount == 0 then return source end
	const high = 2 ^ amount
	const low = 2 ^ (8 - amount)
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const byte = string.byte(source, i)
		out[i] = string.char(((byte * high) % 256) + math.floor(byte / low))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.RotateRight = NAStuff.ExecutorCodec.RotateRight or function(source, amount)
	source = tostring(source or "")
	amount = math.floor(tonumber(amount) or 3) % 8
	if amount == 0 then return source end
	return NAStuff.ExecutorCodec.RotateLeft(source, 8 - amount)
end

NAStuff.ExecutorCodec.RepeatXor = NAStuff.ExecutorCodec.RepeatXor or function(source, key)
	source = tostring(source or "")
	key = tostring(key or "")
	if key == "" then key = "NA" end
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		out[i] = string.char(NAStuff.ExecutorCodec.XorByte(string.byte(source, i), string.byte(key, ((i - 1) % #key) + 1)))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.DeltaEncode = NAStuff.ExecutorCodec.DeltaEncode or function(source)
	source = tostring(source or "")
	if source == "" then return "" end
	const out = type(table.create) == "function" and table.create(#source) or {}
	local previous = 0
	for i = 1, #source do
		const byte = string.byte(source, i)
		out[i] = string.char((byte - previous) % 256)
		previous = byte
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.DeltaDecode = NAStuff.ExecutorCodec.DeltaDecode or function(source)
	source = tostring(source or "")
	if source == "" then return "" end
	const out = type(table.create) == "function" and table.create(#source) or {}
	local previous = 0
	for i = 1, #source do
		previous = (previous + string.byte(source, i)) % 256
		out[i] = string.char(previous)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.RLEEncode = NAStuff.ExecutorCodec.RLEEncode or function(source)
	source = tostring(source or "")
	if source == "" then return "" end
	const out = {}
	local i = 1
	while i <= #source do
		const byte = string.byte(source, i)
		local count = 1
		while i + count <= #source and count < 255 and string.byte(source, i + count) == byte do count += 1 end
		out[#out + 1] = string.char(count, byte)
		i += count
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.RLEDecode = NAStuff.ExecutorCodec.RLEDecode or function(source)
	source = tostring(source or "")
	if #source % 2 ~= 0 then return nil, "invalid RLE stream" end
	const out = {}
	for i = 1, #source, 2 do
		const count = string.byte(source, i)
		const char = source:sub(i + 1, i + 1)
		out[#out + 1] = string.rep(char, count)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Z85Alphabet = NAStuff.ExecutorCodec.Z85Alphabet or "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#"

NAStuff.ExecutorCodec.Z85Encode = NAStuff.ExecutorCodec.Z85Encode or __NA_SPLIT_LAZY("part-023.lua", 707764, 708476, 0, "NA-split/common/part-023.lua:11779")

NAStuff.ExecutorCodec.Z85Decode = NAStuff.ExecutorCodec.Z85Decode or __NA_SPLIT_LAZY("part-023.lua", 708550, 709451, 0, "NA-split/common/part-023.lua:11799")

NAStuff.ExecutorCodec.Base4Encode = NAStuff.ExecutorCodec.Base4Encode or function(source)
	source = tostring(source or "")
	const alphabet = "0123"
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		local value = string.byte(source, i)
		local chunk = ""
		for power = 3, 0, -1 do
			const unit = 4 ^ power
			const digit = math.floor(value / unit) % 4
			chunk ..= alphabet:sub(digit + 1, digit + 1)
		end
		out[i] = chunk
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Base4Decode = NAStuff.ExecutorCodec.Base4Decode or function(source)
	source = tostring(source or ""):gsub("%s+", "")
	if source == "" or #source % 4 ~= 0 or source:find("[^0-3]") then return nil, "invalid Base4 stream" end
	const out = {}
	for i = 1, #source, 4 do
		local value = 0
		for j = 0, 3 do value = value * 4 + tonumber(source:sub(i + j, i + j)) end
		out[#out + 1] = string.char(value)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Base36Alphabet = NAStuff.ExecutorCodec.Base36Alphabet or "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ"

NAStuff.ExecutorCodec.Base36Encode = NAStuff.ExecutorCodec.Base36Encode or function(source)
	source = tostring(source or "")
	const alphabet = NAStuff.ExecutorCodec.Base36Alphabet
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const value = string.byte(source, i)
		const a = math.floor(value / 36)
		const b = value % 36
		out[i] = alphabet:sub(a + 1, a + 1)..alphabet:sub(b + 1, b + 1)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Base36Decode = NAStuff.ExecutorCodec.Base36Decode or __NA_SPLIT_LAZY("part-023.lua", 711141, 711799, 0, "NA-split/common/part-023.lua:11871")

NAStuff.ExecutorCodec.Base62Alphabet = NAStuff.ExecutorCodec.Base62Alphabet or "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

NAStuff.ExecutorCodec.Base62Encode = NAStuff.ExecutorCodec.Base62Encode or function(source)
	source = tostring(source or "")
	const alphabet = NAStuff.ExecutorCodec.Base62Alphabet
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const value = string.byte(source, i)
		const a = math.floor(value / 62)
		const b = value % 62
		out[i] = alphabet:sub(a + 1, a + 1)..alphabet:sub(b + 1, b + 1)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Base62Decode = NAStuff.ExecutorCodec.Base62Decode or __NA_SPLIT_LAZY("part-023.lua", 712519, 713169, 0, "NA-split/common/part-023.lua:11904")

NAStuff.ExecutorCodec.PairSwap = NAStuff.ExecutorCodec.PairSwap or function(source)
	source = tostring(source or "")
	const out = {}
	for i = 1, #source, 2 do
		const a = source:sub(i, i)
		const b = source:sub(i + 1, i + 1)
		if b ~= "" then out[#out + 1] = b..a else out[#out + 1] = a end
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.IndexShift = NAStuff.ExecutorCodec.IndexShift or function(source, decode)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const amount = i % 256
		const byte = string.byte(source, i)
		out[i] = string.char((byte + (decode and -amount or amount)) % 256)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.AffineEncode = NAStuff.ExecutorCodec.AffineEncode or function(source, add)
	source = tostring(source or "")
	add = math.floor(tonumber(add) or 37) % 256
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.char((string.byte(source, i) * 5 + add) % 256) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.AffineDecode = NAStuff.ExecutorCodec.AffineDecode or function(source, add)
	source = tostring(source or "")
	add = math.floor(tonumber(add) or 37) % 256
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.char(((string.byte(source, i) - add) * 205) % 256) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.BitReverse = NAStuff.ExecutorCodec.BitReverse or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		local value = string.byte(source, i)
		local reversed = 0
		for _ = 1, 8 do
			reversed = reversed * 2 + (value % 2)
			value = math.floor(value / 2)
		end
		out[i] = string.char(reversed)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.XorByte = NAStuff.ExecutorCodec.XorByte or function(a, b)
	if type(bit32) == "table" and type(bit32.bxor) == "function" then
		return bit32.bxor(a, b)
	end
	local result = 0
	local place = 1
	while a > 0 or b > 0 do
		const aa = a % 2
		const bb = b % 2
		if aa ~= bb then result += place end
		a = math.floor(a / 2)
		b = math.floor(b / 2)
		place *= 2
	end
	return result
end

NAStuff.ExecutorCodec.IndexXor = NAStuff.ExecutorCodec.IndexXor or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do out[i] = string.char(NAStuff.ExecutorCodec.XorByte(string.byte(source, i), i % 256)) end
	return table.concat(out)
end

NAStuff.ExecutorCodec.GrayEncode = NAStuff.ExecutorCodec.GrayEncode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		const byte = string.byte(source, i)
		out[i] = string.char(NAStuff.ExecutorCodec.XorByte(byte, math.floor(byte / 2)))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.GrayDecode = NAStuff.ExecutorCodec.GrayDecode or function(source)
	source = tostring(source or "")
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		local gray = string.byte(source, i)
		local value = gray
		while gray > 0 do
			gray = math.floor(gray / 2)
			value = NAStuff.ExecutorCodec.XorByte(value, gray)
		end
		out[i] = string.char(value)
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.Xor = NAStuff.ExecutorCodec.Xor or function(source, key)
	source = tostring(source or "")
	key = math.clamp(math.floor(tonumber(key) or 91), 0, 255)
	const out = type(table.create) == "function" and table.create(#source) or {}
	for i = 1, #source do
		out[i] = string.char(NAStuff.ExecutorCodec.XorByte(string.byte(source, i), key))
	end
	return table.concat(out)
end

NAStuff.ExecutorCodec.LZW92Encode = NAStuff.ExecutorCodec.LZW92Encode or __NA_SPLIT_LAZY("part-023.lua", 717252, 718233, 0, "NA-split/common/part-023.lua:12034")

NAStuff.ExecutorCodec.LZW92Decode = NAStuff.ExecutorCodec.LZW92Decode or __NA_SPLIT_LAZY("part-023.lua", 718311, 719624, 0, "NA-split/common/part-023.lua:12070")

NAStuff.ExecutorCodec.DecodeLuaEscapes = NAStuff.ExecutorCodec.DecodeLuaEscapes or __NA_SPLIT_LAZY("part-023.lua", 719712, 721172, 0, "NA-split/common/part-023.lua:12111")

NAStuff.ExecutorCodec.DecodeCharList = NAStuff.ExecutorCodec.DecodeCharList or function(numbers)
	const out = {}
	for token in tostring(numbers or ""):gmatch("[^,%s]+") do
		const value = tonumber(token)
		if not value or value < 0 or value > 255 or value % 1 ~= 0 then return nil end
		out[#out + 1] = string.char(value)
	end
	if #out == 0 then return nil end
	return table.concat(out)
end

NAStuff.ExecutorCodec.TextScore = NAStuff.ExecutorCodec.TextScore or function(source)
	source = tostring(source or "")
	if source == "" then return 0 end
	local good = 0
	for i = 1, #source do
		const byte = string.byte(source, i)
		if byte == 9 or byte == 10 or byte == 13 or (byte >= 32 and byte <= 126) then good += 1 end
	end
	return good / #source
end

NAStuff.ExecutorCodec.StripLeadingJunk = NAStuff.ExecutorCodec.StripLeadingJunk or __NA_SPLIT_LAZY("part-023.lua", 722032, 722966, 0, "NA-split/common/part-023.lua:12170")

NAStuff.ExecutorCodec.TryFullLayer = NAStuff.ExecutorCodec.TryFullLayer or __NA_SPLIT_LAZY("part-023.lua", 723046, 737292, 0, "NA-split/common/part-023.lua:12202")

NAStuff.ExecutorCodec.AutoDeobfuscate = NAStuff.ExecutorCodec.AutoDeobfuscate or __NA_SPLIT_LAZY("part-023.lua", 737378, 737943, 0, "NA-split/common/part-023.lua:12453")

NAStuff.ExecutorCodec.MakeBase64Decoder = NAStuff.ExecutorCodec.MakeBase64Decoder or __NA_SPLIT_LAZY("part-023.lua", 738033, 738554, 0, "NA-split/common/part-023.lua:12471")

NAStuff.ExecutorCodec.MakeBase64UrlDecoder = NAStuff.ExecutorCodec.MakeBase64UrlDecoder or function(tail)
	return 'P=P:gsub("-","+"):gsub("_","/") while #P%4~=0 do P=P.."=" end '..NAStuff.ExecutorCodec.MakeBase64Decoder(tail)
end

NAStuff.ExecutorCodec.MakeBase32Decoder = NAStuff.ExecutorCodec.MakeBase32Decoder or function(tail)
	return 'local A="ABCDEFGHIJKLMNOPQRSTUVWXYZ234567" local I={} for i=1,#A do I[A:sub(i,i)]=i-1 end P=P:gsub("=+$","") local O={} local B,N=0,0 for i=1,#P do local V=I[P:sub(i,i)] B=B*32+V N=N+5 while N>=8 do N=N-8 local Q=2^N O[#O+1]=string.char(math.floor(B/Q)%256) B=B%Q end end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeHexDecoder = NAStuff.ExecutorCodec.MakeHexDecoder or function(tail)
	return 'local O={} for i=1,#P,2 do O[#O+1]=string.char(tonumber(P:sub(i,i+1),16)) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakePercentDecoder = NAStuff.ExecutorCodec.MakePercentDecoder or function(tail)
	return 'local O={} for i=1,#P,3 do O[#O+1]=string.char(tonumber(P:sub(i+1,i+2),16)) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeDecimalDecoder = NAStuff.ExecutorCodec.MakeDecimalDecoder or function(tail)
	return 'local O={} for N in P:gmatch("[^,]+") do O[#O+1]=string.char(tonumber(N)) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeBinaryDecoder = NAStuff.ExecutorCodec.MakeBinaryDecoder or function(tail)
	return 'local O={} for i=1,#P,8 do O[#O+1]=string.char(tonumber(P:sub(i,i+7),2)) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeOctalDecoder = NAStuff.ExecutorCodec.MakeOctalDecoder or function(tail)
	return 'local O={} for i=1,#P,3 do O[#O+1]=string.char(tonumber(P:sub(i,i+2),8)) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeZ85Decoder = NAStuff.ExecutorCodec.MakeZ85Decoder or function(tail)
	return 'local A="0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#" local I={} for i=1,#A do I[A:sub(i,i)]=i-1 end local O={} for i=1,#P,5 do local V=0 for j=0,4 do V=V*85+I[P:sub(i+j,i+j)] end O[#O+1]=string.char(math.floor(V/16777216)%256,math.floor(V/65536)%256,math.floor(V/256)%256,V%256) end local D=table.concat(O):sub(1,L) '..tail
end

NAStuff.ExecutorCodec.MakeBase4Decoder = NAStuff.ExecutorCodec.MakeBase4Decoder or function(tail)
	return 'local O={} for i=1,#P,4 do local V=0 for j=0,3 do V=V*4+tonumber(P:sub(i+j,i+j)) end O[#O+1]=string.char(V) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeBase36Decoder = NAStuff.ExecutorCodec.MakeBase36Decoder or function(tail)
	return 'local A="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ" local I={} for i=1,#A do I[A:sub(i,i)]=i-1 end local O={} for i=1,#P,2 do O[#O+1]=string.char(I[P:sub(i,i)]*36+I[P:sub(i+1,i+1)]) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakeBase62Decoder = NAStuff.ExecutorCodec.MakeBase62Decoder or function(tail)
	return 'local A="0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz" local I={} for i=1,#A do I[A:sub(i,i)]=i-1 end local O={} for i=1,#P,2 do O[#O+1]=string.char(I[P:sub(i,i)]*62+I[P:sub(i+1,i+1)]) end local D=table.concat(O) '..tail
end

NAStuff.ExecutorCodec.MakePairSwapDecoder = NAStuff.ExecutorCodec.MakePairSwapDecoder or function(tail)
	return 'local T={} for i=1,#D,2 do local a,b=D:sub(i,i),D:sub(i+1,i+1) T[#T+1]=b~="" and b..a or a end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeIndexXorDecoder = NAStuff.ExecutorCodec.MakeIndexXorDecoder or function(tail)
	return 'local X=(bit32 and bit32.bxor) or (bit and bit.bxor) or function(a,b)local r,p=0,1 while a>0 or b>0 do local aa,bb=a%2,b%2 if aa~=bb then r=r+p end a=math.floor(a/2)b=math.floor(b/2)p=p*2 end return r end local T={} for i=1,#D do T[i]=string.char(X(string.byte(D,i),i%256)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeIndexShiftDecoder = NAStuff.ExecutorCodec.MakeIndexShiftDecoder or function(tail)
	return 'local T={} for i=1,#D do T[i]=string.char((string.byte(D,i)-(i%256))%256) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeAffineDecoder = NAStuff.ExecutorCodec.MakeAffineDecoder or function(tail)
	return 'local T={} for i=1,#D do T[i]=string.char(((string.byte(D,i)-K)*205)%256) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeBitReverseDecoder = NAStuff.ExecutorCodec.MakeBitReverseDecoder or function(tail)
	return 'local T={} for i=1,#D do local b,r=string.byte(D,i),0 for j=1,8 do r=r*2+(b%2)b=math.floor(b/2) end T[i]=string.char(r) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeGrayDecoder = NAStuff.ExecutorCodec.MakeGrayDecoder or function(tail)
	return 'local X=(bit32 and bit32.bxor) or (bit and bit.bxor) or function(a,b)local r,p=0,1 while a>0 or b>0 do local aa,bb=a%2,b%2 if aa~=bb then r=r+p end a=math.floor(a/2)b=math.floor(b/2)p=p*2 end return r end local T={} for i=1,#D do local g=string.byte(D,i)local v=g while g>0 do g=math.floor(g/2)v=X(v,g) end T[i]=string.char(v) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeXorDecoder = NAStuff.ExecutorCodec.MakeXorDecoder or function(tail)
	return 'local X=(bit32 and bit32.bxor) or (bit and bit.bxor) or function(a,b)local r,p=0,1 while a>0 or b>0 do local aa,bb=a%2,b%2 if aa~=bb then r=r+p end a=math.floor(a/2)b=math.floor(b/2)p=p*2 end return r end local T={} for i=1,#D do T[i]=string.char(X(string.byte(D,i),K)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeRepeatXorDecoder = NAStuff.ExecutorCodec.MakeRepeatXorDecoder or function(tail)
	return 'local X=(bit32 and bit32.bxor) or (bit and bit.bxor) or function(a,b)local r,p=0,1 while a>0 or b>0 do local aa,bb=a%2,b%2 if aa~=bb then r=r+p end a=math.floor(a/2)b=math.floor(b/2)p=p*2 end return r end local T={} for i=1,#D do T[i]=string.char(X(string.byte(D,i),string.byte(K,((i-1)%#K)+1))) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeRot13Decoder = NAStuff.ExecutorCodec.MakeRot13Decoder or function(tail)
	return 'local T={} for i=1,#D do local b=string.byte(D,i) if b>=65 and b<=90 then b=65+((b-65+13)%26) elseif b>=97 and b<=122 then b=97+((b-97+13)%26) end T[i]=string.char(b) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeShiftDecoder = NAStuff.ExecutorCodec.MakeShiftDecoder or function(tail)
	return 'local T={} for i=1,#D do T[i]=string.char((string.byte(D,i)-K)%256) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeComplementDecoder = NAStuff.ExecutorCodec.MakeComplementDecoder or function(tail)
	return 'local T={} for i=1,#D do T[i]=string.char(255-string.byte(D,i)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeNibbleDecoder = NAStuff.ExecutorCodec.MakeNibbleDecoder or function(tail)
	return 'local T={} for i=1,#D do local b=string.byte(D,i) T[i]=string.char((b%16)*16+math.floor(b/16)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeRotateDecoder = NAStuff.ExecutorCodec.MakeRotateDecoder or function(tail)
	return 'local T={} local S=8-(K%8) local H=2^S local L=2^(8-S) for i=1,#D do local b=string.byte(D,i) T[i]=string.char(((b*H)%256)+math.floor(b/L)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeDeltaDecoder = NAStuff.ExecutorCodec.MakeDeltaDecoder or function(tail)
	return 'local T={} local V=0 for i=1,#D do V=(V+string.byte(D,i))%256 T[i]=string.char(V) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeRLEDecoder = NAStuff.ExecutorCodec.MakeRLEDecoder or function(tail)
	return 'local T={} for i=1,#D,2 do T[#T+1]=string.rep(D:sub(i+1,i+1),string.byte(D,i)) end D=table.concat(T) '..tail
end

NAStuff.ExecutorCodec.MakeLZWDecoder = NAStuff.ExecutorCodec.MakeLZWDecoder or __NA_SPLIT_LAZY("part-023.lua", 746315, 746836, 0, "NA-split/common/part-023.lua:12579")

NAStuff.ExecutorCodec.MakeDirectLZWDecoder = NAStuff.ExecutorCodec.MakeDirectLZWDecoder or function(tail)
	return 'local D=P '..NAStuff.ExecutorCodec.MakeLZWDecoder(tail)
end

NAStuff.ExecutorCodec.UniversalRunTail = NAStuff.ExecutorCodec.UniversalRunTail or 'local F=loadstring or load;if not F then error("dynamic loader unavailable") end;local C,E=F(D);if not C then error(E or "compile failed") end;C()'

NAStuff.ExecutorCodec.MakeJavaScriptCamouflage = NAStuff.ExecutorCodec.MakeJavaScriptCamouflage or __NA_SPLIT_LAZY("part-023.lua", 747355, 748703, 0, "NA-split/common/part-023.lua:12589")

NAStuff.ExecutorCodec.MakePythonCamouflage = NAStuff.ExecutorCodec.MakePythonCamouflage or __NA_SPLIT_LAZY("part-023.lua", 748799, 750194, 0, "NA-split/common/part-023.lua:12599")

NAStuff.ExecutorCodec.PrometheusRemote = type(NAStuff.ExecutorCodec.PrometheusRemote) == "table" and NAStuff.ExecutorCodec.PrometheusRemote or {
	BaseUrl = "https://raw.githubusercontent.com/prometheus-lua/Prometheus/v0.2.11.1/src/",
	Modules = {},
	Sources = {},
	Loading = {},
	LoadErrors = {},
	Runtime = nil,
	Build = "v0.2.11.1-r6",
}
if NAStuff.ExecutorCodec.PrometheusRemote.Build ~= "v0.2.11.1-r6" then
	NAStuff.ExecutorCodec.PrometheusRemote.BaseUrl = "https://raw.githubusercontent.com/prometheus-lua/Prometheus/v0.2.11.1/src/"
	NAStuff.ExecutorCodec.PrometheusRemote.Modules = {}
	NAStuff.ExecutorCodec.PrometheusRemote.Sources = {}
	NAStuff.ExecutorCodec.PrometheusRemote.Loading = {}
	NAStuff.ExecutorCodec.PrometheusRemote.LoadErrors = {}
	NAStuff.ExecutorCodec.PrometheusRemote.Runtime = nil
	NAStuff.ExecutorCodec.PrometheusRemote.Build = "v0.2.11.1-r6"
else
	NAStuff.ExecutorCodec.PrometheusRemote.BaseUrl = "https://raw.githubusercontent.com/prometheus-lua/Prometheus/v0.2.11.1/src/"
	NAStuff.ExecutorCodec.PrometheusRemote.Modules = type(NAStuff.ExecutorCodec.PrometheusRemote.Modules) == "table" and NAStuff.ExecutorCodec.PrometheusRemote.Modules or {}
	NAStuff.ExecutorCodec.PrometheusRemote.Sources = type(NAStuff.ExecutorCodec.PrometheusRemote.Sources) == "table" and NAStuff.ExecutorCodec.PrometheusRemote.Sources or {}
	NAStuff.ExecutorCodec.PrometheusRemote.Loading = type(NAStuff.ExecutorCodec.PrometheusRemote.Loading) == "table" and NAStuff.ExecutorCodec.PrometheusRemote.Loading or {}
	NAStuff.ExecutorCodec.PrometheusRemote.LoadErrors = type(NAStuff.ExecutorCodec.PrometheusRemote.LoadErrors) == "table" and NAStuff.ExecutorCodec.PrometheusRemote.LoadErrors or {}
end

NAStuff.ExecutorCodec.PrometheusHttpGet = NAStuff.ExecutorCodec.PrometheusHttpGet or function(url)
	if type(_na_boot) == "table" and type(_na_boot.httpGet) == "function" then
		return _na_boot.httpGet(url, { maxAttempts = 3; timeout = 12; })
	end
	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if ok and type(body) == "string" and body ~= "" then
		return body
	end
	error("Prometheus source download failed: "..tostring(body or "empty response"), 0)
end

NAStuff.ExecutorCodec.PrometheusBuildMath = __NA_SPLIT_LAZY("part-023.lua", 752465, 753644, 0, "NA-split/common/part-023.lua:12647")

NAStuff.ExecutorCodec.PrometheusGetRuntime = __NA_SPLIT_LAZY("part-023.lua", 753694, 755336, 0, "NA-split/common/part-023.lua:12698")

NAStuff.ExecutorCodec.PrometheusRequire = __NA_SPLIT_LAZY("part-023.lua", 755383, 758761, 0, "NA-split/common/part-023.lua:12744")

NAStuff.ExecutorCodec.PrometheusObfuscate = __NA_SPLIT_LAZY("part-023.lua", 758810, 762629, 0, "NA-split/common/part-023.lua:12845")

NAStuff.ExecutorCodec.Obfuscate = NAStuff.ExecutorCodec.Obfuscate or __NA_SPLIT_LAZY("part-023.lua", 762703, 776217, 0, "NA-split/common/part-023.lua:12939")

NAmanage.Executor_Init = NAmanage.Executor_Init or __NA_SPLIT_LAZY("part-023.lua", 776273, 924308, 0, "NA-split/common/part-023.lua:13092")

NAmanage.Executor_Toggle = NAmanage.Executor_Toggle or __NA_SPLIT_LAZY("part-023.lua", 924368, 925649, 0, "NA-split/common/part-023.lua:16776")
