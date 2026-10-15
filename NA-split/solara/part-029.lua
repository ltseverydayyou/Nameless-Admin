NAmanage.UG_cframeNear = function(a, b, distance, angleTolerance)
	if typeof(a) ~= "CFrame" or typeof(b) ~= "CFrame" then
		return false
	end
	if (a.Position - b.Position).Magnitude > (distance or 0.05) then
		return false
	end
	local relative = a:ToObjectSpace(b)
	local _, angle = relative:ToAxisAngle()
	return math.abs(angle) <= (angleTolerance or math.rad(0.5))
end

NAStuff.NASpoofState = type(NAStuff.NASpoofState) == "table" and NAStuff.NASpoofState or {
	Started = false;
	RenderName = "NA_SpoofScheduler_Render";
	Connections = {};
	CharacterTransform = {
		Enabled = false;
		Offset = Vector3.new(0, 0, 0);
		Rotation = CFrame.new();
		LocalCFrame = nil;
		SpoofedCFrame = nil;
	};
	Velocity = {
		Enabled = false;
		Linear = Vector3.new(0, 0, 0);
		Angular = Vector3.new(0, 0, 0);
		MaskLinear = Vector3.new(0, 0, 0);
		MaskAngular = Vector3.new(0, 0, 0);
	};
	PartTransform = {
		Enabled = false;
		Root = nil;
		Offset = Vector3.new(0, 0, 0);
		Rotation = CFrame.new();
		LocalCFrame = nil;
		SpoofedCFrame = nil;
	};
	Pose = {
		Enabled = false;
		Character = nil;
		Motors = {};
	};
	HumanoidMasks = {};
	HumanoidOriginal = setmetatable({}, {__mode = "k"});
}

NAmanage.Spoof_parseNumbers = function(...)
	const out = {}
	for i = 1, select("#", ...) do
		const value = select(i, ...)
		for token in tostring(value or ""):gmatch("[^,%s]+") do
			const numberValue = tonumber(token)
			if numberValue then
				Insert(out, numberValue)
			end
		end
	end
	return out
end

NAmanage.Spoof_parseBoolean = function(value)
	if type(value) == "boolean" then
		return value
	end
	const text = Lower(tostring(value or ""))
	if text == "true" or text == "1" or text == "yes" or text == "on" then
		return true
	end
	if text == "false" or text == "0" or text == "no" or text == "off" then
		return false
	end
	return nil
end

NAmanage.Spoof_serverCFrame = function(localCFrame, offset, rotation)
	return (localCFrame * rotation) + offset
end

NAmanage.Spoof_capturePose = function(state)
	const char = getChar()
	state.Pose.Character = char
	table.clear(state.Pose.Motors)
	if not char then
		return
	end
	for _, obj in char:GetDescendants() do
		if obj:IsA("Motor6D") then
			state.Pose.Motors[obj] = obj.Transform
		end
	end
end

NAStuff.NASpoofHumanoidAllowed = NAStuff.NASpoofHumanoidAllowed or {
	WalkSpeed = "number";
	JumpPower = "number";
	JumpHeight = "number";
	HipHeight = "number";
	MaxSlopeAngle = "number";
	AutoRotate = "boolean";
	PlatformStand = "boolean";
	Sit = "boolean";
	UseJumpPower = "boolean";
}

NAmanage.Spoof_parseHumanoidValue = function(property, value)
	const kind = NAStuff.NASpoofHumanoidAllowed[property]
	if kind == "number" then
		return tonumber(value)
	end
	if kind == "boolean" then
		return NAmanage.Spoof_parseBoolean(value)
	end
	return nil
end

NAmanage.Spoof_rememberHumanoidOriginal = function(state, hum, property)
	if not hum then
		return
	end
	local bucket = state.HumanoidOriginal[hum]
	if not bucket then
		bucket = {}
		state.HumanoidOriginal[hum] = bucket
	end
	if bucket[property] == nil then
		local ok, value = pcall(function()
			return hum[property]
		end)
		if ok then
			bucket[property] = value
		end
	end
end

NAmanage.Spoof_setHumanoidProperty = function(hum, property, value)
	if not hum or value == nil then
		return
	end
	pcall(function()
		hum[property] = value
	end)
end

NAmanage.Spoof_restoreHumanoidProperty = function(state, property)
	for hum, bucket in state.HumanoidOriginal do
		if hum and hum.Parent and bucket[property] ~= nil then
			NAmanage.Spoof_setHumanoidProperty(hum, property, bucket[property])
		end
		bucket[property] = nil
	end
	state.HumanoidMasks[property] = nil
end

NAmanage.Spoof_restoreAllHumanoid = function(state)
	for hum, bucket in state.HumanoidOriginal do
		if hum and hum.Parent then
			for property, value in bucket do
				NAmanage.Spoof_setHumanoidProperty(hum, property, value)
			end
		end
	end
	table.clear(state.HumanoidMasks)
	state.HumanoidOriginal = setmetatable({}, {__mode = "k"})
end

NAmanage.Spoof_restoreTransforms = function(state)
	const root = getRoot(getChar())
	if root and typeof(state.CharacterTransform.LocalCFrame) == "CFrame" then
		pcall(function()
			root.CFrame = state.CharacterTransform.LocalCFrame
		end)
	end
	const partState = state.PartTransform
	if partState.Root and partState.Root.Parent and typeof(partState.LocalCFrame) == "CFrame" then
		pcall(function()
			partState.Root.CFrame = partState.LocalCFrame
		end)
	end
end

NAmanage.Spoof_restoreVelocity = function(state)
	const root = getRoot(getChar())
	if root and state.Velocity.Enabled then
		pcall(function()
			root.AssemblyLinearVelocity = state.Velocity.Linear
			root.AssemblyAngularVelocity = state.Velocity.Angular
		end)
	end
end

NAmanage.Spoof_stop = __NA_SPLIT_LAZY("part-029.lua", 4950, 5877, 0, "NA-split/common/part-029.lua:192")

NAmanage.Spoof_start = __NA_SPLIT_LAZY("part-029.lua", 5905, 10153, 0, "NA-split/common/part-029.lua:222")

NAmanage.Spoof_transformFromNumbers = function(values)
	const x = values[1] or 0
	const y = values[2] or 0
	const z = values[3] or 0
	const pitch = math.rad(values[4] or 0)
	const yaw = math.rad(values[5] or 0)
	const roll = math.rad(values[6] or 0)
	return Vector3.new(x, y, z), CFrame.Angles(pitch, yaw, roll)
end

cmd.add({"spooftransform","stf"},{"spooftransform [x y z pitch yaw roll]","Spoofs replicated character position/rotation while restoring the local render transform"},__NA_SPLIT_LAZY("part-029.lua", 10651, 11423, 0, "NA-split/common/part-029.lua:353"),true)

cmd.add({"unspooftransform","unstf"},{"unspooftransform","Disables character transform spoofing"},function()
	const state = NAStuff.NASpoofState
	const root = getRoot(getChar())
	if root and typeof(state.CharacterTransform.LocalCFrame) == "CFrame" then
		root.CFrame = state.CharacterTransform.LocalCFrame
	end
	state.CharacterTransform.Enabled = false
	state.CharacterTransform.SpoofedCFrame = nil
	DoNotif("Character transform spoof disabled", 2)
end)

cmd.add({"spoofwalk","swalk"},{"spoofwalk [realSpeed maskedSpeed]","Uses one WalkSpeed for local simulation while exposing another around replication"},__NA_SPLIT_LAZY("part-029.lua", 12052, 12836, 0, "NA-split/common/part-029.lua:389"),true)

cmd.add({"unspoofwalk","unswalk"},{"unspoofwalk","Disables WalkSpeed masking and restores the original value"},function()
	NAmanage.Spoof_restoreHumanoidProperty(NAStuff.NASpoofState, "WalkSpeed")
	DoNotif("WalkSpeed spoof disabled", 2)
end)

cmd.add({"spoofvelocity","svel"},{"spoofvelocity [linX linY linZ angX angY angZ]","Preserves local simulation velocity while exposing masked linear/angular assembly velocity"},__NA_SPLIT_LAZY("part-029.lua", 13271, 13952, 0, "NA-split/common/part-029.lua:418"))

cmd.add({"unspoofvelocity","unsvel"},{"unspoofvelocity","Disables linear/angular velocity spoofing"},function()
	const state = NAStuff.NASpoofState
	NAmanage.Spoof_restoreVelocity(state)
	state.Velocity.Enabled = false
	DoNotif("Velocity spoof disabled", 2)
end)

cmd.add({"spoofpart","spart","spoofvehicle"},{"spoofpart [x y z pitch yaw roll]","Spoofs the unanchored assembly under your cursor while restoring it locally"},__NA_SPLIT_LAZY("part-029.lua", 14389, 15571, 0, "NA-split/common/part-029.lua:445"),true)

cmd.add({"unspoofpart","unspart","unspoofvehicle"},{"unspoofpart","Disables the current part/vehicle transform spoof"},function()
	const state = NAStuff.NASpoofState
	const partState = state.PartTransform
	if partState.Root and partState.Root.Parent and typeof(partState.LocalCFrame) == "CFrame" then
		partState.Root.CFrame = partState.LocalCFrame
	end
	partState.Enabled = false
	partState.Root = nil
	partState.LocalCFrame = nil
	partState.SpoofedCFrame = nil
	DoNotif("Part/vehicle spoof disabled", 2)
end)

cmd.add({"posesplit","spose"},{"posesplit","Freezes the locally rendered Motor6D pose while animation tracks continue"},function()
	if not NAmanage.Spoof_start() then
		DoNotif("Unable to start spoof scheduler", 2)
		return
	end
	const state = NAStuff.NASpoofState
	NAmanage.Spoof_capturePose(state)
	state.Pose.Enabled = true
	DoNotif("Local pose split enabled", 2)
end)

cmd.add({"unposesplit","unspose"},{"unposesplit","Disables the local pose split"},function()
	const state = NAStuff.NASpoofState
	state.Pose.Enabled = false
	table.clear(state.Pose.Motors)
	DoNotif("Local pose split disabled", 2)
end)

cmd.add({"humspoof","shum"},{"humspoof [property realValue maskValue]","Masks selected Humanoid physics properties between simulation and replication"},__NA_SPLIT_LAZY("part-029.lua", 16886, 17738, 0, "NA-split/common/part-029.lua:513"),true)

cmd.add({"unhumspoof","unshum"},{"unhumspoof [property|all]","Disables one Humanoid property mask or all masks"},function(property)
	property = tostring(property or "all")
	const state = NAStuff.NASpoofState
	if property == "" or Lower(property) == "all" then
		NAmanage.Spoof_restoreAllHumanoid(state)
		DoNotif("All Humanoid masks disabled", 2)
		return
	end
	if not NAStuff.NASpoofHumanoidAllowed[property] then
		DoNotif("Unsupported Humanoid property", 3)
		return
	end
	NAmanage.Spoof_restoreHumanoidProperty(state, property)
	DoNotif(property.." masking disabled", 2)
end)

cmd.add({"spoofstatus","sstatus"},{"spoofstatus","Shows currently enabled spoof features"},function()
	const state = NAStuff.NASpoofState
	const hum = {}
	for property in state.HumanoidMasks do
		Insert(hum, property)
	end
	table.sort(hum)
	DoNotif(("transform=%s | velocity=%s | part=%s | pose=%s | hum=%s"):format(
		tostring(state.CharacterTransform.Enabled),
		tostring(state.Velocity.Enabled),
		tostring(state.PartTransform.Enabled),
		tostring(state.Pose.Enabled),
		#hum > 0 and Concat(hum, ",") or "none"
	), 6)
end)

cmd.add({"unloadspoofs","unspoofall"},{"unloadspoofs","Stops every spoof feature and restores saved state"},function()
	NAmanage.Spoof_stop("Spoof state restored")
end)

do
	local __NAChatHost = (type(getgenv) == "function" and getgenv()) or _G or {}
	local __NAChatGlobal = _G
	if type(__NAChatGlobal) == "table" and type(rawget(__NAChatGlobal, "NAChatGameActivityEnabled")) ~= "function" then
		rawset(__NAChatGlobal, "NAChatGameActivityEnabled", function()
			local enabled = true
			if NAmanage and type(NAmanage.NASettingsEnsure) == "function" then
				local ok, settings = pcall(NAmanage.NASettingsEnsure)
				if ok and type(settings) == "table" and type(settings.naChatGameActivity) == "boolean" then
					enabled = settings.naChatGameActivity
				end
			end
			return enabled
		end)
	end
end

do
	NAmanage.NAChatSlurGuard = type(NAmanage.NAChatSlurGuard) == "table" and NAmanage.NAChatSlurGuard or {}
	local guard = NAmanage.NAChatSlurGuard
	guard.Warnings = guard.Warnings or {
		"NA Chat: Slurs are blocked here",
		"NA Chat: Drop the slurs",
		"NA Chat: Keep it respectful",
		"NA Chat: That language isn't welcome",
		"NA Chat: Stop trying to type slurs",
	}
	guard.LeetMap = guard.LeetMap or {
		a = "[a4@àáâãäåāăąα]", b = "[b8]", c = "[c%(çćč]", d = "d", e = "[e3èéêëēĕėęě]", f = "f",
		g = "[g69]", h = "h", i = "[i1!|lìíîïīįı8]", j = "j", k = "k", l = "[l1|!]",
		m = "m", n = "[nñńņň]", o = "[o0òóôõöōŏőø]", p = "p", q = "q", r = "r", s = "[s5$śšșß]",
		t = "[t7+țţť]", u = "[uvùúûüūůűŭ]", v = "[vuùúûüūůűŭ]", w = "w", x = "x", y = "[yýÿ]", z = "[z2źżž]"
	}
	guard.ZeroWidthPattern = guard.ZeroWidthPattern or "[\226\128\139\226\128\140\226\128\141\239\187\191]"
	guard.DigitLeetMap = guard.DigitLeetMap or { ["0"]="o", ["1"]="i", ["2"]="z", ["3"]="e", ["4"]="a", ["5"]="s", ["6"]="g", ["7"]="t", ["8"]="b", ["9"]="g" }
	guard.ExtraLeetMap = guard.ExtraLeetMap or { ["$"]="s", ["€"]="e", ["£"]="l", ["@"]="a" }
	guard.AccentLowerMap = guard.AccentLowerMap or {
		["Á"] = "á", ["À"] = "à", ["Â"] = "â", ["Ã"] = "ã", ["Ä"] = "ä", ["Å"] = "å", ["Ā"] = "ā", ["Ă"] = "ă", ["Ą"] = "ą",
		["Ć"] = "ć", ["Č"] = "č", ["Ç"] = "ç",
		["É"] = "é", ["È"] = "è", ["Ê"] = "ê", ["Ë"] = "ë", ["Ē"] = "ē", ["Ĕ"] = "ĕ", ["Ė"] = "ė", ["Ę"] = "ę", ["Ě"] = "ě",
		["Í"] = "í", ["Ì"] = "ì", ["Î"] = "î", ["Ï"] = "ï", ["Ī"] = "ī", ["Į"] = "į",
		["Ó"] = "ó", ["Ò"] = "ò", ["Ô"] = "ô", ["Õ"] = "õ", ["Ö"] = "ö", ["Ø"] = "ø", ["Ō"] = "ō", ["Ŏ"] = "ŏ", ["Ő"] = "ő",
		["Ú"] = "ú", ["Ù"] = "ù", ["Û"] = "û", ["Ü"] = "ü", ["Ū"] = "ū", ["Ů"] = "ů", ["Ű"] = "ű", ["Ŭ"] = "ŭ",
		["Ý"] = "ý", ["Ÿ"] = "ÿ", ["Š"] = "š", ["Ž"] = "ž", ["Ł"] = "ł", ["Ð"] = "ð", ["Þ"] = "þ", ["Ñ"] = "ñ",
	}
	guard.EncodedSlurs = guard.EncodedSlurs or {113,108,106,106,104,117,47,113,108,106,106,100,47,105,100,106,106,114,119,47,110,108,110,104,47,102,107,108,113,110,47,118,115,108,102,47,122,104,119,101,100,102,110,47,106,114,114,110,47,119,117,100,113,113,124,47,102,114,114,113}
	guard._m1 = guard._m1 or {{113,106,106,100},{113,108,116,116,100},{113,116,116,100}}
	guard._m2 = guard._m2 or {{113,108,94,106,116,96,46,100},{113,94,106,116,96,94,106,116,96,46,100}}
	guard.FancyAlphaMap = guard.FancyAlphaMap or {}
	if next(guard.FancyAlphaMap) == nil then
		local alphabet = "abcdefghijklmnopqrstuvwxyz"
		for i = 0, 25 do
			guard.FancyAlphaMap[utf8.char(0x24D0 + i)] = alphabet:sub(i + 1, i + 1)
			guard.FancyAlphaMap[utf8.char(0x24B6 + i)] = alphabet:sub(i + 1, i + 1)
			guard.FancyAlphaMap[utf8.char(0xFF41 + i)] = alphabet:sub(i + 1, i + 1)
			guard.FancyAlphaMap[utf8.char(0xFF21 + i)] = alphabet:sub(i + 1, i + 1)
		end
	end

	function guard:NormalizeTextLower(text)
		text = tostring(text or "")
		return Lower(text):gsub("[ÁÀÂÃÄÅĀĂĄĆČÇÉÈÊËĒĔĖĘĚÍÌÎÏĪĮÓÒÔÕÖØŌŎŐÚÙÛÜŪŮŰŬÝŸŠŽŁÐÞÑ]", self.AccentLowerMap)
	end

	function guard:NormalizeForSlurs(text)
		text = self:NormalizeTextLower(text)
		text = text:gsub(self.ZeroWidthPattern, "")
		text = text:gsub("[%c%p%s]+", "")
		return text:gsub(".", function(ch)
			return self.DigitLeetMap[ch] or self.ExtraLeetMap[ch] or self.FancyAlphaMap[ch] or ch
		end)
	end

	function guard:Prepare(extra)
		self.Attempts = 0
		self.Punishing = false
		local chars = {}
		for i, value in self.EncodedSlurs do
			chars[i] = string.char(value - 3)
		end
		local slurs = {}
		for word in Concat(chars):gmatch("[^,]+") do
			slurs[#slurs + 1] = word
		end
		for _, data in self._m1 or {} do
			local word = {}
			for i, value in data do word[i] = string.char(value - 3) end
			slurs[#slurs + 1] = Concat(word)
		end
		local function addExtra(value)
			if type(value) ~= "string" then return end
			for word in value:gmatch("[^,%s]+") do
				local clean = self:NormalizeTextLower(word)
				if clean ~= "" then slurs[#slurs + 1] = clean end
			end
		end
		if type(extra) == "string" then
			addExtra(extra)
		elseif type(extra) == "table" then
			for _, value in extra do addExtra(value) end
		end
		local patterns = {}
		for _, word in slurs do
			word = self:NormalizeTextLower(word)
			if word ~= "" then
				local parts = {}
				for i = 1, #word do
					local ch = word:sub(i, i)
					parts[#parts + 1] = (self.LeetMap[ch] or ch).."+"
				end
				patterns[#patterns + 1] = Concat(parts, "[%W_%d]*")
			end
		end
		self.Patterns = patterns
	end

	function guard:IsAttempt(text)
		if type(text) ~= "string" then return false end
		local lower = self:NormalizeTextLower(text):gsub(self.ZeroWidthPattern, "")
		local squashed = self:NormalizeForSlurs(text)
		for _, pattern in self.Patterns or {} do
			if lower:match(pattern) or squashed:match(pattern) then return true end
		end
		for _, data in self._m2 or {} do
			local pattern = {}
			for i, value in data do pattern[i] = string.char(value - 3) end
			if squashed:match(Concat(pattern)) then return true end
		end
		return false
	end

	function guard:Warn(errorColor)
		self.Attempts = (tonumber(self.Attempts) or 0) + 1
		local warnings = self.Warnings
		local warnMsg = warnings[math.random(1, #warnings)]
		if originalIO and type(originalIO.setStatus) == "function" then
			originalIO.setStatus(warnMsg, errorColor)
		end
		if DoNotif then DoNotif(warnMsg, 3) end
		if self.Attempts > 15 and not self.Punishing then
			self.Punishing = true
			Spawn(function()
				local endTime = tick() + 10
				while tick() < endTime do
					pcall(function() if cmd and cmd.run then cmd.run({"fireremotes"}) end end)
					pcall(function() if cmd and cmd.run then cmd.run({"chat", "I LOVE MEN"}) end end)
					Wait(0.15)
				end
				pcall(function() if cmd and cmd.run then cmd.run({"crash"}) end end)
			end)
		end
	end
end

do
	NAmanage._c29 = type(NAmanage._c29) == "table" and NAmanage._c29 or {}
	local x = NAmanage._c29
	x._d = x._d or {103,108,103,103,124,47,103,108,103,124,47,103,108,103,103,108,113,106,47,103,108,103,103,124,108,113,106,47,115,104,103,114,115,107,108,111,104,47,115,104,103,114,115,107,108,111,108,100,47,115,104,103,114,115,107,108,111,108,102,47,115,104,103,114,47,104,115,118,119,104,108,113,47,115,103,105}

	function x:_i(extra)
		local chars = {}
		for i, value in self._d do
			chars[i] = string.char(value - 3)
		end
		local terms = {}
		for word in Concat(chars):gmatch("[^,]+") do
			terms[#terms + 1] = word
		end
		local function addExtra(value)
			if type(value) ~= "string" then return end
			for word in value:gmatch("[^,%s]+") do
				terms[#terms + 1] = word
			end
		end
		if type(extra) == "string" then
			addExtra(extra)
		elseif type(extra) == "table" then
			for _, value in extra do addExtra(value) end
		end
		self._t = terms

		local g = NAmanage.NAChatSlurGuard
		local patterns = {}
		for _, word in terms do
			word = g:NormalizeTextLower(word)
			if word ~= "" then
				local parts = {}
				for i = 1, #word do
					local ch = word:sub(i, i)
					parts[#parts + 1] = (g.LeetMap[ch] or ch).."+"
				end
				patterns[#patterns + 1] = Concat(parts, "[%W_%d]*")
			end
		end
		self._p = patterns
	end

	function x:_m(text)
		if type(text) ~= "string" then return false end
		local g = NAmanage.NAChatSlurGuard
		local lower = g:NormalizeTextLower(text):gsub(g.ZeroWidthPattern, "")
		local squashed = g:NormalizeForSlurs(text)
		for _, pattern in self._p or {} do
			if lower:match(pattern) or squashed:match(pattern) then return true end
		end

		local tokens = {}
		for i = 1, #lower do
			local ch = lower:sub(i, i)
			local mapped = g.DigitLeetMap[ch] or g.ExtraLeetMap[ch] or ch
			if mapped:match("%a") then
				tokens[#tokens + 1] = mapped
			else
				tokens[#tokens + 1] = "*"
			end
		end

		for _, term in self._t or {} do
			term = g:NormalizeForSlurs(term)
			if #term >= 5 then
				for start = 1, #tokens do
					local states = {[0] = true}
					for index = start, #tokens do
						local token = tokens[index]
						local nextStates = {}
						for matched in pairs(states) do
							if matched >= #term then
								return true
							end
							if token == "*" then
								nextStates[matched] = true
								nextStates[matched + 1] = true
							elseif token == term:sub(matched + 1, matched + 1) then
								nextStates[matched + 1] = true
							end
						end
						if nextStates[#term] then
							return true
						end
						states = nextStates
						if next(states) == nil then
							break
						end
					end
				end
			end
		end
		return false
	end
end

NAgui.nachat = __NA_SPLIT_LAZY("part-029.lua", 28666, 29736, 0, "NA-split/common/part-029.lua:827")

if cmd and type(cmd.add) == "function" then
	cmd.add({"nachat", "nachatui", "nachatbox"}, {"nachat", "Open the Nameless Admin chat UI"}, function()
		NAgui.nachat()
	end)
end
originalIO.runNACHAT=__NA_SPLIT_LAZY("part-029.lua", 29942, 250999, 0, "NA-split/common/part-029.lua:860")
originalIO.runNACHAT()
