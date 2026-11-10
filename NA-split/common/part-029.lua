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

NAmanage.Spoof_stop = function(message)
	const state = NAStuff.NASpoofState
	NAmanage.Spoof_restoreTransforms(state)
	NAmanage.Spoof_restoreVelocity(state)
	NAmanage.Spoof_restoreAllHumanoid(state)
	for key, connection in state.Connections do
		if connection then
			pcall(function()
				connection:Disconnect()
			end)
		end
		state.Connections[key] = nil
	end
	if Services.RunService and Services.RunService.UnbindFromRenderStep then
		pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, state.RenderName)
	end
	state.CharacterTransform.Enabled = false
	state.CharacterTransform.SpoofedCFrame = nil
	state.Velocity.Enabled = false
	state.PartTransform.Enabled = false
	state.PartTransform.Root = nil
	state.PartTransform.SpoofedCFrame = nil
	state.Pose.Enabled = false
	table.clear(state.Pose.Motors)
	state.Started = false
	if message and type(DoNotif) == "function" then
		DoNotif(message, 3)
	end
end

NAmanage.Spoof_start = function()
	const state = NAStuff.NASpoofState
	if state.Started then
		return true
	end
	const runService = Services.RunService
	if not runService then
		return false
	end
	state.Started = true
	const preSignal = runService.PreSimulation or runService.Stepped
	state.Connections.PreSimulation = preSignal:Connect(function()
		const root = getRoot(getChar())
		const hum = getHum(getChar())
		if root and state.Velocity.Enabled then
			pcall(function()
				root.AssemblyLinearVelocity = state.Velocity.Linear
				root.AssemblyAngularVelocity = state.Velocity.Angular
			end)
		end
		if hum then
			for property, entry in state.HumanoidMasks do
				NAmanage.Spoof_rememberHumanoidOriginal(state, hum, property)
				NAmanage.Spoof_setHumanoidProperty(hum, property, entry.Real)
			end
		end
	end)
	state.Connections.Heartbeat = runService.Heartbeat:Connect(function()
		const char = getChar()
		const root = getRoot(char)
		if root and state.Velocity.Enabled then
			local okLinear, linear = pcall(function()
				return root.AssemblyLinearVelocity
			end)
			local okAngular, angular = pcall(function()
				return root.AssemblyAngularVelocity
			end)
			if okLinear then
				state.Velocity.Linear = linear
			end
			if okAngular then
				state.Velocity.Angular = angular
			end
		end
		if root and state.CharacterTransform.Enabled then
			const observed = root.CFrame
			if not NAmanage.UG_cframeNear(observed, state.CharacterTransform.SpoofedCFrame, 0.08) then
				state.CharacterTransform.LocalCFrame = observed
			end
			const base = state.CharacterTransform.LocalCFrame or observed
			const spoofed = NAmanage.Spoof_serverCFrame(base, state.CharacterTransform.Offset, state.CharacterTransform.Rotation)
			state.CharacterTransform.SpoofedCFrame = spoofed
			root.CFrame = spoofed
		end
		const partState = state.PartTransform
		if partState.Enabled and partState.Root and partState.Root.Parent then
			const observed = partState.Root.CFrame
			if not NAmanage.UG_cframeNear(observed, partState.SpoofedCFrame, 0.08) then
				partState.LocalCFrame = observed
			end
			const base = partState.LocalCFrame or observed
			const spoofed = NAmanage.Spoof_serverCFrame(base, partState.Offset, partState.Rotation)
			partState.SpoofedCFrame = spoofed
			partState.Root.CFrame = spoofed
		end
		if root and state.Velocity.Enabled then
			pcall(function()
				root.AssemblyLinearVelocity = state.Velocity.MaskLinear
				root.AssemblyAngularVelocity = state.Velocity.MaskAngular
			end)
		end
		const hum = getHum(char)
		if hum then
			for property, entry in state.HumanoidMasks do
				NAmanage.Spoof_rememberHumanoidOriginal(state, hum, property)
				NAmanage.Spoof_setHumanoidProperty(hum, property, entry.Mask)
			end
		end
	end)
	if runService.UnbindFromRenderStep then
		pcall(runService.UnbindFromRenderStep, runService, state.RenderName)
	end
	__lt.cm("RunService", "BindToRenderStep", state.RenderName, Enum.RenderPriority.First.Value, function()
		const char = getChar()
		const root = getRoot(char)
		if root and state.CharacterTransform.Enabled and typeof(state.CharacterTransform.LocalCFrame) == "CFrame" then
			root.CFrame = state.CharacterTransform.LocalCFrame
		end
		const partState = state.PartTransform
		if partState.Enabled and partState.Root and partState.Root.Parent and typeof(partState.LocalCFrame) == "CFrame" then
			partState.Root.CFrame = partState.LocalCFrame
		end
		if root and state.Velocity.Enabled then
			pcall(function()
				root.AssemblyLinearVelocity = state.Velocity.Linear
				root.AssemblyAngularVelocity = state.Velocity.Angular
			end)
		end
		const hum = getHum(char)
		if hum then
			for property, entry in state.HumanoidMasks do
				NAmanage.Spoof_rememberHumanoidOriginal(state, hum, property)
				NAmanage.Spoof_setHumanoidProperty(hum, property, entry.Real)
			end
		end
		if state.Pose.Enabled then
			if char ~= state.Pose.Character then
				NAmanage.Spoof_capturePose(state)
			end
			for motor, transform in state.Pose.Motors do
				if motor and motor.Parent then
					motor.Transform = transform
				else
					state.Pose.Motors[motor] = nil
				end
			end
		end
	end)
	return true
end

NAmanage.Spoof_transformFromNumbers = function(values)
	const x = values[1] or 0
	const y = values[2] or 0
	const z = values[3] or 0
	const pitch = math.rad(values[4] or 0)
	const yaw = math.rad(values[5] or 0)
	const roll = math.rad(values[6] or 0)
	return Vector3.new(x, y, z), CFrame.Angles(pitch, yaw, roll)
end

cmd.register({
	name = "spooftransform",
	aliases = { "stf" },
	description = "Spoofs replicated character position/rotation while restoring the local render transform",
	usage = "spooftransform [x y z pitch yaw roll]",
	requiresArguments = true,
	callback = function(...)
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		const values = NAmanage.Spoof_parseNumbers(...)
		if #values < 3 then
			DoNotif("Usage: spooftransform x y z [pitch yaw roll]", 3)
			return
		end
		const root = getRoot(getChar())
		if not root then
			DoNotif("Character root unavailable", 2)
			return
		end
		const state = NAStuff.NASpoofState
		local offset, rotation = NAmanage.Spoof_transformFromNumbers(values)
		state.CharacterTransform.Offset = offset
		state.CharacterTransform.Rotation = rotation
		state.CharacterTransform.LocalCFrame = root.CFrame
		state.CharacterTransform.SpoofedCFrame = nil
		state.CharacterTransform.Enabled = true
		DoNotif("Character transform spoof enabled", 2)
	end,
})

cmd.register({
	name = "unspooftransform",
	aliases = { "unstf" },
	description = "Disables character transform spoofing",
	callback = function()
		const state = NAStuff.NASpoofState
		const root = getRoot(getChar())
		if root and typeof(state.CharacterTransform.LocalCFrame) == "CFrame" then
			root.CFrame = state.CharacterTransform.LocalCFrame
		end
		state.CharacterTransform.Enabled = false
		state.CharacterTransform.SpoofedCFrame = nil
		DoNotif("Character transform spoof disabled", 2)
	end,
})

cmd.register({
	name = "spoofwalk",
	aliases = { "swalk" },
	description = "Uses one WalkSpeed for local simulation while exposing another around replication",
	usage = "spoofwalk [realSpeed maskedSpeed]",
	requiresArguments = true,
	callback = function(...)
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		const values = NAmanage.Spoof_parseNumbers(...)
		const real = values[1]
		if not real then
			DoNotif("Usage: spoofwalk realSpeed [maskedSpeed]", 3)
			return
		end
		const hum = getHum(getChar())
		if not hum then
			DoNotif("Humanoid unavailable", 2)
			return
		end
		const state = NAStuff.NASpoofState
		NAmanage.Spoof_rememberHumanoidOriginal(state, hum, "WalkSpeed")
		const bucket = state.HumanoidOriginal[hum]
		const mask = values[2] == nil and ((bucket and bucket.WalkSpeed) or hum.WalkSpeed) or values[2]
		state.HumanoidMasks.WalkSpeed = {Real = real; Mask = mask;}
		DoNotif(("WalkSpeed spoof: simulation %.3f / masked %.3f"):format(real, mask), 3)
	end,
})

cmd.register({
	name = "unspoofwalk",
	aliases = { "unswalk" },
	description = "Disables WalkSpeed masking and restores the original value",
	callback = function()
		NAmanage.Spoof_restoreHumanoidProperty(NAStuff.NASpoofState, "WalkSpeed")
		DoNotif("WalkSpeed spoof disabled", 2)
	end,
})

cmd.register({
	name = "spoofvelocity",
	aliases = { "svel" },
	description = "Preserves local simulation velocity while exposing masked linear/angular assembly velocity",
	usage = "spoofvelocity [linX linY linZ angX angY angZ]",
	callback = function(...)
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		const root = getRoot(getChar())
		if not root then
			DoNotif("Character root unavailable", 2)
			return
		end
		const values = NAmanage.Spoof_parseNumbers(...)
		const state = NAStuff.NASpoofState
		state.Velocity.Linear = root.AssemblyLinearVelocity
		state.Velocity.Angular = root.AssemblyAngularVelocity
		state.Velocity.MaskLinear = Vector3.new(values[1] or 0, values[2] or 0, values[3] or 0)
		state.Velocity.MaskAngular = Vector3.new(values[4] or 0, values[5] or 0, values[6] or 0)
		state.Velocity.Enabled = true
		DoNotif("Velocity spoof enabled", 2)
	end,
})

cmd.register({
	name = "unspoofvelocity",
	aliases = { "unsvel" },
	description = "Disables linear/angular velocity spoofing",
	callback = function()
		const state = NAStuff.NASpoofState
		NAmanage.Spoof_restoreVelocity(state)
		state.Velocity.Enabled = false
		DoNotif("Velocity spoof disabled", 2)
	end,
})

cmd.register({
	name = "spoofpart",
	aliases = { "spart", "spoofvehicle" },
	description = "Spoofs the unanchored assembly under your cursor while restoring it locally",
	usage = "spoofpart [x y z pitch yaw roll]",
	requiresArguments = true,
	callback = function(...)
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		const values = NAmanage.Spoof_parseNumbers(...)
		if #values < 3 then
			DoNotif("Usage: spoofpart x y z [pitch yaw roll]", 3)
			return
		end
		const mouse = NAmanage.GetMouse(player)
		const target = mouse and mouse.Target
		if not target or not target:IsA("BasePart") then
			DoNotif("Point at an unanchored part or vehicle first", 3)
			return
		end
		const char = getChar()
		if char and target:IsDescendantOf(char) then
			DoNotif("Target must not be your character", 2)
			return
		end
		const assemblyRoot = target.AssemblyRootPart or target
		if assemblyRoot.Anchored then
			DoNotif("Target assembly is anchored", 2)
			return
		end
		const state = NAStuff.NASpoofState
		local offset, rotation = NAmanage.Spoof_transformFromNumbers(values)
		state.PartTransform.Root = assemblyRoot
		state.PartTransform.Offset = offset
		state.PartTransform.Rotation = rotation
		state.PartTransform.LocalCFrame = assemblyRoot.CFrame
		state.PartTransform.SpoofedCFrame = nil
		state.PartTransform.Enabled = true
		DoNotif("Part/vehicle transform spoof enabled", 2)
	end,
})

cmd.register({
	name = "unspoofpart",
	aliases = { "unspart", "unspoofvehicle" },
	description = "Disables the current part/vehicle transform spoof",
	callback = function()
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
	end,
})

cmd.register({
	name = "posesplit",
	aliases = { "spose" },
	description = "Freezes the locally rendered Motor6D pose while animation tracks continue",
	callback = function()
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		const state = NAStuff.NASpoofState
		NAmanage.Spoof_capturePose(state)
		state.Pose.Enabled = true
		DoNotif("Local pose split enabled", 2)
	end,
})

cmd.register({
	name = "unposesplit",
	aliases = { "unspose" },
	description = "Disables the local pose split",
	callback = function()
		const state = NAStuff.NASpoofState
		state.Pose.Enabled = false
		table.clear(state.Pose.Motors)
		DoNotif("Local pose split disabled", 2)
	end,
})

cmd.register({
	name = "humspoof",
	aliases = { "shum" },
	description = "Masks selected Humanoid physics properties between simulation and replication",
	usage = "humspoof [property realValue maskValue]",
	requiresArguments = true,
	callback = function(property, realValue, maskValue)
		if not NAmanage.Spoof_start() then
			DoNotif("Unable to start spoof scheduler", 2)
			return
		end
		property = tostring(property or "")
		if not NAStuff.NASpoofHumanoidAllowed[property] then
			DoNotif("Unsupported Humanoid property", 3)
			return
		end
		const real = NAmanage.Spoof_parseHumanoidValue(property, realValue)
		const mask = NAmanage.Spoof_parseHumanoidValue(property, maskValue)
		if real == nil or mask == nil then
			DoNotif("Invalid values for "..property, 3)
			return
		end
		const hum = getHum(getChar())
		if not hum then
			DoNotif("Humanoid unavailable", 2)
			return
		end
		const state = NAStuff.NASpoofState
		NAmanage.Spoof_rememberHumanoidOriginal(state, hum, property)
		state.HumanoidMasks[property] = {Real = real; Mask = mask;}
		DoNotif(property.." masking enabled", 2)
	end,
})

cmd.register({
	name = "unhumspoof",
	aliases = { "unshum" },
	description = "Disables one Humanoid property mask or all masks",
	usage = "unhumspoof [property|all]",
	callback = function(property)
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
	end,
})

cmd.register({
	name = "spoofstatus",
	aliases = { "sstatus" },
	description = "Shows currently enabled spoof features",
	callback = function()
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
	end,
})

cmd.register({
	name = "unloadspoofs",
	aliases = { "unspoofall" },
	description = "Stops every spoof feature and restores saved state",
	callback = function()
		NAmanage.Spoof_stop("Spoof state restored")
	end,
})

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

NAgui.nachat = function()
	local frame = NAUIMANAGER and NAUIMANAGER.NAchatFrame
	if not frame then
		return
	end
	if not frame.Visible then frame.Visible = true end
	local initialized = false
	local openedOnce = false
	if frame.GetAttribute and NAmanage and type(NAmanage.GetAttr) == "function" then
		initialized = NAmanage.GetAttr(frame, "NANAChatDefaultSized") == true
		openedOnce = NAmanage.GetAttr(frame, "NANAChatOpenedOnce") == true
	end
	if not initialized and NAmanage and type(NAmanage.NAChat_ApplyResponsive) == "function" then
		pcall(NAmanage.NAChat_ApplyResponsive, false)
	end
	if NAmanage and type(NAmanage.centerFrame) == "function" then
		Defer(function()
			if frame.Parent and frame.Visible then pcall(NAmanage.centerFrame, frame) end
		end)
	end
	if not openedOnce and frame.SetAttribute and NAmanage and type(NAmanage.SetAttr) == "function" then
		NAmanage.SetAttr(frame, "NANAChatOpenedOnce", true)
	end
	if NAmanage and NAmanage.CustomScroll and NAmanage.CustomScroll.refreshAll then
		pcall(NAmanage.CustomScroll.refreshAll)
	end
end

if cmd and type(cmd.register) == "function" then
	cmd.register({
		name = "nachat",
		aliases = { "nachatui", "nachatbox" },
		description = "Open the Nameless Admin chat UI",
		callback = function()
			NAgui.nachat()
		end,
	})
end
originalIO.runNACHAT=function()
	local Players = (Services and Services.Players) or (SafeGetService and SafeGetService("Players"))
	local RunService = (Services and Services.RunService) or (SafeGetService and SafeGetService("RunService"))
	if not Players then
		warn("[NA Chat] Players service unavailable; chat startup skipped")
		return
	end
	local chatFrame = NAUIMANAGER and NAUIMANAGER.NAchatFrame
	local chatScroll = NAUIMANAGER and NAUIMANAGER.NAchatChatScroll
	local chatLayout = NAUIMANAGER and NAUIMANAGER.NAchatListLayout
	local usersScroll = NAUIMANAGER and NAUIMANAGER.NAchatUsersScroll
	local usersLayout = NAUIMANAGER and NAUIMANAGER.NAchatUserListLayout
	local usersSearchBox = NAUIMANAGER and NAUIMANAGER.NAchatUsersSearch
	local inputBox = NAUIMANAGER and NAUIMANAGER.NAchatInput
	local sendBtn = NAUIMANAGER and NAUIMANAGER.NAchatSendButton
	local clearBtn = NAUIMANAGER and NAUIMANAGER.NAchatClearButton
	local statusLabel = NAUIMANAGER and NAUIMANAGER.NAchatStatusLabel
	local reconnectBtn = NAUIMANAGER and NAUIMANAGER.NAchatReconnectButton
	local chatTab = NAUIMANAGER and NAUIMANAGER.NAchatChatTab
	local usersTab = NAUIMANAGER and NAUIMANAGER.NAchatUsersTab
	local adminTab = nil
	local adminFrame = nil
	local adminFrameUpdateBanList = nil
	local refreshAdminTabUI = nil
	local adminTabBound = false
	local adminListTickerActive = false
	local visibilityBtn = NAUIMANAGER and NAUIMANAGER.NAchatVisibility
	local gameActivityBtn = NAUIMANAGER and NAUIMANAGER.NAchatGameActivity
	local dmNotifBtn = NAUIMANAGER and NAUIMANAGER.NAchatDmNotifyButton
	local settingsBtn = NAUIMANAGER and NAUIMANAGER.NAchatSettingsButton
	local disconnectBtn = NAUIMANAGER and NAUIMANAGER.NAchatDisconnectButton

	if chatFrame then
		local topbar = chatFrame:FindFirstChild("Topbar")
		local oldSettingsBtn = settingsBtn
		if oldSettingsBtn then
			oldSettingsBtn.Visible = false
		end
		if topbar then
			settingsBtn = topbar:FindFirstChild("ChatSettings")
			if not settingsBtn then
				settingsBtn = InstanceNew("TextButton", topbar)
				settingsBtn.Name = "ChatSettings"
				settingsBtn.AnchorPoint = Vector2.new(1, 0.5)
				settingsBtn.Position = UDim2.new(1, -112, 0, 19)
				settingsBtn.Size = UDim2.new(0, 28, 0, 28)
				settingsBtn.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
				settingsBtn.BackgroundTransparency = 0.12
				settingsBtn.BorderSizePixel = 0
				NAmanage.SetIcon(settingsBtn, "settings")
				settingsBtn.TextSize = 16
				settingsBtn.TextColor3 = Color3.fromRGB(232, 234, 242)
				settingsBtn.AutoButtonColor = false
				settingsBtn.ZIndex = 290
				local c = InstanceNew("UICorner", settingsBtn)
				c.CornerRadius = UDim.new(0, 5)
				local st = InstanceNew("UIStroke", settingsBtn)
				st.Name = "UIStroker"
				st.Thickness = 1
				st.Color = Color3.fromRGB(155, 100, 255)
				st.Transparency = 0.38
				st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			end
		end
	end

	local function syncAdminFrameLayout()
		if not (adminFrame and chatScroll) then
			return
		end
		adminFrame.AnchorPoint = chatScroll.AnchorPoint or Vector2.new(0.5, 0)
		adminFrame.Size = chatScroll.Size
		adminFrame.Position = chatScroll.Position

		local logicalWidth = tonumber(adminFrame.AbsoluteSize.X) or 0
		local logicalHeight = tonumber(adminFrame.AbsoluteSize.Y) or 0
		if NAmanage and type(NAmanage.GetLogicalWindowSize) == "function" then
			local okLogical, logicalSize = pcall(NAmanage.GetLogicalWindowSize, adminFrame)
			if okLogical and logicalSize then
				logicalWidth = tonumber(logicalSize.X) or logicalWidth
				logicalHeight = tonumber(logicalSize.Y) or logicalHeight
			end
		end

		local title = adminFrame:FindFirstChild("AdminTitle")
		local subtitle = adminFrame:FindFirstChild("AdminSubtitle")
		local userBox = adminFrame:FindFirstChild("AdminUserInput")
		local durBox = adminFrame:FindFirstChild("AdminMuteDurationInput")
		local reasonBox = adminFrame:FindFirstChild("AdminMuteReasonInput")
		local muteBtn = adminFrame:FindFirstChild("AdminMuteButton")
		local banBtn = adminFrame:FindFirstChild("AdminBanButton")
		local unmuteBtn = adminFrame:FindFirstChild("AdminUnmuteButton")
		local unbanBtn = adminFrame:FindFirstChild("AdminUnbanButton")
		local hwidBanBtn = adminFrame:FindFirstChild("AdminHWIDBanButton")
		local hwidUnbanBtn = adminFrame:FindFirstChild("AdminHWIDUnbanButton")
		local purgeCountBox = adminFrame:FindFirstChild("AdminPurgeCountInput")
		local purgeBtn = adminFrame:FindFirstChild("AdminPurgeButton")
		local tagToggleBtn = adminFrame:FindFirstChild("AdminTagToggleButton")
		local rainbowToggleBtn = adminFrame:FindFirstChild("AdminRainbowToggleButton")
		local accessLabel = adminFrame:FindFirstChild("AdminAccessLabel")
		local banScroll = adminFrame:FindFirstChild("AdminBanList")

		if not (userBox and durBox and reasonBox and muteBtn and banBtn and unmuteBtn and unbanBtn
			and hwidBanBtn and hwidUnbanBtn and purgeCountBox and purgeBtn and tagToggleBtn and rainbowToggleBtn and accessLabel and banScroll) then
			return
		end

		local compactHeight = logicalHeight > 0 and logicalHeight < 340
		local wideEnough = logicalWidth <= 0 or logicalWidth >= 620
		if compactHeight and wideEnough then
			if title then
				title.Position = UDim2.new(0, 12, 0, 6)
				title.Size = UDim2.new(1, -24, 0, 20)
				title.TextSize = 14
			end
			local showSubtitle = logicalHeight >= 285
			if subtitle then
				subtitle.Visible = showSubtitle
				subtitle.Position = UDim2.new(0, 12, 0, 25)
				subtitle.Size = UDim2.new(1, -24, 0, 15)
				subtitle.TextSize = 11
			end
			local row1Y = showSubtitle and 43 or 30
			local row2Y = row1Y + 36
			local rowHeight = 30

			userBox.Position = UDim2.new(0, 10, 0, row1Y)
			userBox.Size = UDim2.new(0.34, -12, 0, rowHeight)
			durBox.Position = UDim2.new(0.34, 0, 0, row1Y)
			durBox.Size = UDim2.new(0.16, -4, 0, rowHeight)
			muteBtn.Position = UDim2.new(0.50, 4, 0, row1Y)
			muteBtn.Size = UDim2.new(0.125, -5, 0, rowHeight)
			banBtn.Position = UDim2.new(0.625, 3, 0, row1Y)
			banBtn.Size = UDim2.new(0.125, -5, 0, rowHeight)
			unmuteBtn.Position = UDim2.new(0.75, 2, 0, row1Y)
			unmuteBtn.Size = UDim2.new(0.125, -5, 0, rowHeight)
			unbanBtn.Position = UDim2.new(0.875, 1, 0, row1Y)
			unbanBtn.Size = UDim2.new(0.125, -11, 0, rowHeight)

			reasonBox.Position = UDim2.new(0, 10, 0, row2Y)
			reasonBox.Size = UDim2.new(0.36, -8, 0, rowHeight)
			hwidBanBtn.Position = UDim2.new(0.36, 6, 0, row2Y)
			hwidBanBtn.Size = UDim2.new(0.15, -4, 0, rowHeight)
			hwidUnbanBtn.Position = UDim2.new(0.51, 4, 0, row2Y)
			hwidUnbanBtn.Size = UDim2.new(0.17, -4, 0, rowHeight)
			purgeCountBox.Position = UDim2.new(0.68, 2, 0, row2Y)
			purgeCountBox.Size = UDim2.new(0.14, -4, 0, rowHeight)
			purgeBtn.Position = UDim2.new(0.82, 0, 0, row2Y)
			purgeBtn.Size = UDim2.new(0.18, -10, 0, rowHeight)

			local toggleY = row2Y + 35
			tagToggleBtn.Position = UDim2.new(0, 10, 0, toggleY)
			tagToggleBtn.Size = UDim2.new(0.5, -15, 0, rowHeight)
			rainbowToggleBtn.Position = UDim2.new(0.5, 5, 0, toggleY)
			rainbowToggleBtn.Size = UDim2.new(0.5, -15, 0, rowHeight)
			local labelY = toggleY + 35
			accessLabel.Position = UDim2.new(0, 12, 0, labelY)
			accessLabel.Size = UDim2.new(1, -24, 0, 18)
			local listY = labelY + 21
			banScroll.Position = UDim2.new(0, 10, 0, listY)
			banScroll.Size = UDim2.new(1, -20, 1, -(listY + 6))
		else
			if title then
				title.Position = UDim2.new(0, 12, 0, 10)
				title.Size = UDim2.new(1, -24, 0, 24)
				title.TextSize = 16
			end
			if subtitle then
				subtitle.Visible = true
				subtitle.Position = UDim2.new(0, 12, 0, 34)
				subtitle.Size = UDim2.new(1, -24, 0, 18)
				subtitle.TextSize = 12
			end
			userBox.Position = UDim2.new(0, 10, 0, 58)
			userBox.Size = UDim2.new(0.36, -12, 0, 32)
			durBox.Position = UDim2.new(0.36, 0, 0, 58)
			durBox.Size = UDim2.new(0.18, -6, 0, 32)
			muteBtn.Position = UDim2.new(0.54, 6, 0, 58)
			muteBtn.Size = UDim2.new(0.11, -4, 0, 32)
			banBtn.Position = UDim2.new(0.65, 2, 0, 58)
			banBtn.Size = UDim2.new(0.11, -4, 0, 32)
			unmuteBtn.Position = UDim2.new(0.76, -2, 0, 58)
			unmuteBtn.Size = UDim2.new(0.11, -4, 0, 32)
			unbanBtn.Position = UDim2.new(0.87, -2, 0, 58)
			unbanBtn.Size = UDim2.new(0.11, -4, 0, 32)
			reasonBox.Position = UDim2.new(0, 10, 0, 96)
			reasonBox.Size = UDim2.new(1, -20, 0, 32)
			hwidBanBtn.Position = UDim2.new(0, 10, 0, 134)
			hwidBanBtn.Size = UDim2.new(0.2, -4, 0, 32)
			hwidUnbanBtn.Position = UDim2.new(0.2, 8, 0, 134)
			hwidUnbanBtn.Size = UDim2.new(0.22, -4, 0, 32)
			purgeCountBox.Position = UDim2.new(0.42, 6, 0, 134)
			purgeCountBox.Size = UDim2.new(0.22, -4, 0, 32)
			purgeBtn.Position = UDim2.new(0.64, 4, 0, 134)
			purgeBtn.Size = UDim2.new(0.36, -14, 0, 32)
			tagToggleBtn.Position = UDim2.new(0, 10, 0, 172)
			tagToggleBtn.Size = UDim2.new(0.5, -15, 0, 32)
			rainbowToggleBtn.Position = UDim2.new(0.5, 5, 0, 172)
			rainbowToggleBtn.Size = UDim2.new(0.5, -15, 0, 32)
			accessLabel.Position = UDim2.new(0, 12, 0, 210)
			accessLabel.Size = UDim2.new(1, -24, 0, 20)
			banScroll.Position = UDim2.new(0, 10, 0, 236)
			banScroll.Size = UDim2.new(1, -20, 1, -242)
		end
	end

	local function refreshChatResponsive(center)
		Defer(function()
			if chatFrame and chatFrame.Parent and NAmanage and type(NAmanage.NAChat_ApplyResponsive) == "function" then
				pcall(NAmanage.NAChat_ApplyResponsive, center == true)
			end
			syncAdminFrameLayout()
		end)
	end

	refreshChatResponsive(false)
	NAlib.disconnect("NAChatResponsive")
	if Services.Workspace and Services.Workspace.CurrentCamera then
		NAlib.connect("NAChatResponsive", Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			refreshChatResponsive(true)
		end))
	end
	if NAStuff and NAStuff.NASCREENGUI then
		NAlib.connect("NAChatResponsive", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			refreshChatResponsive(true)
		end))
	end
	if NAUIMANAGER and NAUIMANAGER.AUTOSCALER then
		NAlib.connect("NAChatResponsive", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(function()
			refreshChatResponsive(true)
		end))
	end

	NAlib.disconnect("NAChatWindowState")
	if chatFrame and NAmanage and NAmanage.ExecutorWindowSizing and type(NAmanage.ExecutorWindowSizing.Save) == "function" then
		NAlib.connect("NAChatWindowState", chatFrame:GetPropertyChangedSignal("Size"):Connect(function()
			Defer(function()
				if chatFrame and chatFrame.Parent then
					if NAmanage.GetAttr and NAmanage.GetAttr(chatFrame, "NAMenuMinimized") == true then
						return
					end
					NAmanage.ExecutorWindowSizing.Save(chatFrame, "NANAChatSavedSizeX", "NANAChatSavedSizeY")
				end
			end)
		end))
	end

	if NAmanage and type(NAmanage.NAChatNormalizeZIndex) == "function" then
		pcall(NAmanage.NAChatNormalizeZIndex)
	end

	local CHAT_ACCENT = NAUISTROKER or Color3.fromRGB(155, 100, 255)
	local CHAT_SURFACE = Color3.fromRGB(29, 31, 42)
	local CHAT_SURFACE_MUTED = Color3.fromRGB(37, 39, 51)
	local CHAT_ON = Color3.fromRGB(36, 111, 83)
	local CHAT_OFF = Color3.fromRGB(38, 40, 52)
	local CHAT_WARN = Color3.fromRGB(133, 78, 42)
	local CHAT_DANGER = Color3.fromRGB(126, 52, 66)

	local function ensureChatStroke(item, color, transparency)
		if not item then return nil end
		local stroke = item:FindFirstChild("NAChatStroke")
		if not stroke then
			stroke = InstanceNew("UIStroke", item)
			stroke.Name = "NAChatStroke"
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		end
		stroke.Thickness = 1
		stroke.Color = color or CHAT_ACCENT
		stroke.Transparency = transparency == nil and 0.48 or transparency
		if NAgui and type(NAgui.RegisterColoredStroke) == "function" then
			pcall(NAgui.RegisterColoredStroke, stroke)
		end
		return stroke
	end

	local function styleChatTab(button, selected)
		if not button then return end
		button.AutoButtonColor = false
		button.BackgroundColor3 = selected and Color3.fromRGB(72, 54, 126) or CHAT_OFF
		button.BackgroundTransparency = selected and 0.04 or 0.08
		button.TextColor3 = selected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(196, 199, 214)
		button.TextSize = 12
		local corner = button:FindFirstChildOfClass("UICorner")
		if corner then corner.CornerRadius = UDim.new(0, 7) end
		ensureChatStroke(button, selected and CHAT_ACCENT or Color3.fromRGB(83, 85, 105), selected and 0.12 or 0.6)
	end

	local function styleChatToggle(button, enabled, onText, offText)
		if not button then return end
		button.AutoButtonColor = false
		button.BackgroundColor3 = enabled and CHAT_ON or CHAT_OFF
		button.BackgroundTransparency = 0.04
		button.TextColor3 = enabled and Color3.fromRGB(220, 255, 238) or Color3.fromRGB(194, 197, 211)
		button.Text = enabled and onText or offText
		button.TextSize = 12
		ensureChatStroke(button, enabled and Color3.fromRGB(89, 210, 151) or Color3.fromRGB(83, 85, 105), enabled and 0.12 or 0.58)
	end

	local function isChatDisconnectedPreference()
		if NAmanage and type(NAmanage.NASettingsGet) == "function" then
			local ok, value = pcall(NAmanage.NASettingsGet, "naChatDisconnected")
			if ok then
				return value == true
			end
		end
		return false
	end

	if not disconnectBtn and reconnectBtn and reconnectBtn.Parent then
		local ok, clone = pcall(function() return reconnectBtn:Clone() end)
		if ok and clone then
			disconnectBtn = clone
			disconnectBtn.Name = "DisconnectButton"
			disconnectBtn.Size = UDim2.new(0, 104, 0, 18)
			disconnectBtn.Position = UDim2.new(1, -82, 0, 6)
			disconnectBtn.TextSize = 11
			disconnectBtn.Parent = reconnectBtn.Parent
			if statusLabel then
				statusLabel.Size = UDim2.new(1, -196, 0, 14)
			end
			if NAUIMANAGER then
				NAUIMANAGER.NAchatDisconnectButton = disconnectBtn
			end
		end
	end

	local function refreshDisconnectButton()
		styleChatToggle(disconnectBtn, isChatDisconnectedPreference(), "Disconnect • On", "Disconnect • Off")
	end

	if chatFrame then
		local NAChat = {
			service = nil,
			connecting = false,
			wired = false,
			isHidden = false,
			serverIsAdmin = false,
			activeTab = "chat",
			users = {},
			currentDMTarget = nil,
			activeConversation = "public",
			activeGroupId = nil,
		}
		local conversationHistory = { public = {} }
		NAmanage.StreamerGetChatNames = function(add)
			if not chatFrame.Parent then return end
			for _, info in NAChat.users do
				if type(info) == "table" then add(info.username); add(info.displayName) end
			end
			for _, history in conversationHistory do
				for _, entry in history do
					add(entry.username); add(entry.displayName); add(entry.authorUsername); add(entry.moderationUsername)
					if type(entry.reply) == "table" then add(entry.reply.username); add(entry.reply.displayName) end
				end
			end
		end
		NAChat.groupRecords = {}
		NAChat.groupButton = nil
		NAChat.groupPopup = nil
		NAChat.groupListFrame = nil
		NAChat.groupNameInput = nil
		NAChat.groupInviteInput = nil
		NAChat.groupInviteButton = nil
		NAChat.groupLeaveButton = nil
		NAChat.groupInvitePrompt = nil
		NAChat.groupInvitePromptTitle = nil
		NAChat.groupInvitePromptText = nil
		NAChat.groupInviteAcceptButton = nil
		NAChat.groupInviteDeclineButton = nil
		NAChat.pendingGroupInvites = {}
		NAChat.pendingGroupInviteOrder = {}
		NAChat.activeGroupInviteId = nil
		NAChat.switchConversation = nil
		NAChat.refreshGroupPicker = nil
		NAChat.refreshGroupInvitePrompt = nil
		local function isChatUiSuppressed()
			return NAChat.isHidden and not NAChat.serverIsAdmin
		end

		local function getUIScale()
			local scaleObj = NAUIMANAGER and NAUIMANAGER.AUTOSCALER
			local scale = (scaleObj and tonumber(scaleObj.Scale)) or 1
			if not scale or scale <= 0 then
				scale = 1
			end
			return scale
		end

		local function scrollMetrics(scrollFrame)
			if not scrollFrame then
				return 0, 0, 0, getUIScale()
			end

			local scale = getUIScale()

			local canvasY = 0
			pcall(function()
				local cs = scrollFrame.CanvasSize
				canvasY = (cs and cs.Y and cs.Y.Offset) or 0
			end)
			if canvasY <= 0 then
				pcall(function()
					local absCanvas = scrollFrame.AbsoluteCanvasSize
					if typeof(absCanvas) == "Vector2" then
						canvasY = absCanvas.Y / scale
					end
				end)
			end

			local windowY = 0
			pcall(function()
				local absWindow = scrollFrame.AbsoluteWindowSize
				if typeof(absWindow) == "Vector2" then
					windowY = absWindow.Y / scale
				end
			end)
			if windowY <= 0 then
				pcall(function()
					local absSize = scrollFrame.AbsoluteSize
					if typeof(absSize) == "Vector2" then
						windowY = absSize.Y / scale
					end
				end)
			end

			local currentY = 0
			pcall(function()
				currentY = (scrollFrame.CanvasPosition and scrollFrame.CanvasPosition.Y) or 0
			end)

			return canvasY, windowY, currentY, scale
		end

		local function shouldAutoScroll(scrollFrame)
			local canvasY, windowY, currentY, scale = scrollMetrics(scrollFrame)
			if canvasY <= 0 or windowY <= 0 then
				return true
			end

			local threshold = 8 / scale
			if canvasY <= windowY + (1 / scale) then
				return true
			end

			local distanceFromBottom = canvasY - (currentY + windowY)
			return distanceFromBottom <= threshold
		end

		NAChat.scrollSt = setmetatable({}, { __mode = "k" })
		NAChat.scrollToBottomSoon = nil

		local function bindAutoScroll(sf, layout)
			if not sf or not layout or sf:GetAttribute("NAChatAutoBound") then
				return
			end
			sf:SetAttribute("NAChatAutoBound", true)

			NAChat.scrollSt[sf] = { locked = false, pending = false, prog = false }

			local function upd()
				if sf:GetAttribute("NAManualCanvasSize") == true or not (sf and sf.Parent and layout and layout.Parent) then
					return
				end
				local y = 0
				pcall(function()
					y = layout.AbsoluteContentSize.Y
				end)
				sf.CanvasSize = UDim2.new(0, 0, 0, y + 8)
				if NAmanage.CustomScroll and NAmanage.CustomScroll.refreshByTarget then
					NAmanage.CustomScroll.refreshByTarget(sf)
				end
				local st = NAChat.scrollSt[sf]
				if st and not st.locked and NAChat.scrollToBottomSoon then
					NAChat.scrollToBottomSoon(sf)
				end
			end

			upd()
			layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(upd)

			sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				local st = NAChat.scrollSt[sf]
				if not st or st.prog then
					return
				end

				local canvasY, windowY, currentY, scale = scrollMetrics(sf)
				if canvasY <= 0 or windowY <= 0 then
					st.locked = false
					return
				end

				local th = 14 / (scale > 0 and scale or 1)
				local dist = canvasY - (currentY + windowY)
				st.locked = dist > th
			end)
		end

		local function canAutoScroll(sf)
			local st = sf and NAChat.scrollSt[sf]
			return not (st and st.locked)
		end

		local function scrollToBottom(scrollFrame)
			if not scrollFrame or not canAutoScroll(scrollFrame) then
				return
			end

			local st = NAChat.scrollSt[scrollFrame]
			if st then
				st.prog = true
			end

			local canvasY, windowY = scrollMetrics(scrollFrame)
			local targetY = math.max(0, canvasY - windowY)
			scrollFrame.CanvasPosition = Vector2.new(0, targetY)

			if st then
				Defer(function()
					Wait()
					if scrollFrame and scrollFrame.Parent then
						st.prog = false
					end
				end)
			end
		end

		NAChat.scrollToBottomSoon = function(scrollFrame)
			if not scrollFrame or not canAutoScroll(scrollFrame) then
				return
			end

			local st = NAChat.scrollSt[scrollFrame]
			if st and st.pending then
				return
			end
			if scrollFrame == chatScroll and scrollFrame:GetAttribute("NAManualCanvasSize") == true then
				if shouldAutoScroll(scrollFrame) and NAmanage.NAChat_QueueVirtualRefresh then
					NAmanage.NAChat_QueueVirtualRefresh(true)
				end
				return
			end
			if st then
				st.pending = true
			end

			local scheduledY = 0
			pcall(function()
				scheduledY = (scrollFrame.CanvasPosition and scrollFrame.CanvasPosition.Y) or 0
			end)

			Defer(function()
				if not (scrollFrame and scrollFrame.Parent) then
					if st then st.pending = false end
					return
				end
				Wait()
				Wait()
				if not (scrollFrame and scrollFrame.Parent) then
					if st then st.pending = false end
					return
				end
				if not canAutoScroll(scrollFrame) then
					if st then st.pending = false end
					return
				end

				local currentY = 0
				pcall(function()
					currentY = (scrollFrame.CanvasPosition and scrollFrame.CanvasPosition.Y) or 0
				end)

				local _, _, _, scale = scrollMetrics(scrollFrame)
				local cancelDelta = 6 / (scale > 0 and scale or 1)
				if currentY < (scheduledY - cancelDelta) then
					if st then st.pending = false end
					return
				end

				scrollToBottom(scrollFrame)
				if st then st.pending = false end
			end)
		end
		originalIO.NAChatAuto = originalIO.NAChatAuto or {}
		originalIO.NAChatAuto.botSoon = NAChat.scrollToBottomSoon
		NAChat.permanentFailureReason = nil
		NAChat.usersUpdateGeneration = 0
		NAChat.usersFetchInFlight = false
		NAChat.userSearchTerm = ""
		NAChat.serverUsers = {}
		NAChat.serverUsersInit = false
		NAChat.serverJoinNoticeAt = {}
		NAChat.serverUserMissingAt = {}
		NAChat.lastUserSig = nil
		NAChat.lastUsersUpdateAt = 0
		NAChat.userFrames = {}
		NAChat.userFrameState = {}
		NAChat.usersViewCache = {
			source = nil,
			search = nil,
			rows = {},
			present = {},
			dirty = true,
		}
		NAChat.usersViewportQueued = false

		local STATUS_COLORS = {
			ok = Color3.fromRGB(120, 200, 140),
			err = Color3.fromRGB(200, 120, 120),
			info = Color3.fromRGB(200, 200, 210),
			blue = Color3.fromRGB(120, 170, 255)
		}

		NAChat.typingUsersByName = {}
		NAChat.typingUsersById = {}
		NAChat.verifiedNameCache = {}
		NAChat.verifiedNameFetchInFlight = {}
		NAChat.queuedUsersRefresh = false
		NAChat.queuedStatusRefresh = false
		NAChat.mutedUsers = {}
		NAChat.clearDMTarget = nil
		NAChat.mentionCooldowns = {}
		NAChat.bannedFromChat = false
		NAChat.banNoticeShown = false
		NAChat.muteUntil = nil
		NAChat.muteReason = nil
		NAChat.muteCountdownActive = false

		local function formatDurationSeconds(seconds)
			local s = math.max(0, math.floor(tonumber(seconds) or 0))
			if s < 60 then
				return ("%ds"):format(s)
			end
			local m = math.floor(s / 60)
			s = s % 60
			if m < 60 then
				return ("%dm%02ds"):format(m, s)
			end
			local h = math.floor(m / 60)
			m = m % 60
			return ("%dh%02dm%02ds"):format(h, m, s)
		end

		local function getMuteRemainingSeconds()
			if type(NAChat.muteUntil) ~= "number" then
				return nil
			end
			local now = os.time()
			if now >= NAChat.muteUntil then
				NAChat.muteUntil = nil
				NAChat.muteReason = nil
				return nil
			end
			return NAChat.muteUntil - now
		end

		local function isMuteMessage(text)
			local normalized = tostring(text or ""):lower()
			return normalized ~= "" and normalized:find("muted") ~= nil and normalized:find("na chat") ~= nil
		end

		local function ensureMuteCountdown()
			if NAChat.muteCountdownActive then
				return
			end
			if not getMuteRemainingSeconds() then
				return
			end
			NAChat.muteCountdownActive = true
			Spawn(function()
				while true do
					local left = getMuteRemainingSeconds()
					if not left then
						break
					end
					refreshStatus()
					Wait(1)
				end
				NAChat.muteCountdownActive = false
				refreshStatus()
			end)
		end

		local function isBanMessage(text)
			local normalized = tostring(text or ""):lower()
			if normalized == "" then
				return false
			end
			return normalized:find("you are banned") ~= nil
				or normalized:find("banned from na chat") ~= nil
				or (normalized:find("banned") and normalized:find("na chat"))
		end

		local function markBannedState()
			if NAChat.bannedFromChat then
				return
			end
			NAChat.bannedFromChat = true
			NAChat.bannedFromChat = true
			originalIO.setStatus("NA Chat: Banned", STATUS_COLORS.err)
		end
		local MENTION_COOLDOWN_SECONDS = 10
		local adminState = {
			banned = {},
			muted = {},
			hwidBanned = {},
			dmLog = {},
		}
		local baseStatusText = "NA Chat: Connecting..."
		local baseStatusColor = STATUS_COLORS.info
		local updateStatusLabel
		local updateUsersList
		local refreshStatus

		local function isDmNotifyEnabled()
			local ok, settings = pcall(NAmanage.NASettingsEnsure)
			if ok and settings then
				local val = settings.naChatDmNotify
				if type(val) == "boolean" then
					return val
				end
			end
			return true
		end

		local function queueUsersListRefresh()
			NAChat.usersViewCache.dirty = true
			NAChat.usersViewCache.pending = true
			NAChat.usersUpdateGeneration += 1
			if NAChat.queuedUsersRefresh or NAChat.usersViewportQueued or NAChat.usersViewCache.rendering then return end
			NAChat.queuedUsersRefresh = true
			Defer(function()
				NAChat.usersViewCache.pending = false
				if type(updateUsersList)=="function" and not isChatUiSuppressed() and NAChat.activeTab=="users" then updateUsersList(NAChat.users or {}) end
				NAChat.queuedUsersRefresh = false
				if NAChat.usersViewCache.pending then queueUsersListRefresh() end
			end)
		end

		local function queueUsersViewportRefresh()
			NAChat.usersViewCache.pending = true
			NAChat.usersUpdateGeneration += 1
			if NAChat.queuedUsersRefresh or NAChat.usersViewportQueued or NAChat.usersViewCache.rendering then return end
			NAChat.usersViewportQueued = true
			Defer(function()
				NAChat.usersViewCache.pending = false
				if type(updateUsersList)=="function" and not isChatUiSuppressed() and NAChat.activeTab=="users" then updateUsersList(NAChat.users or {}) end
				NAChat.usersViewportQueued = false
				if NAChat.usersViewCache.pending then queueUsersViewportRefresh() end
			end)
		end

		local function queueStatusLabelRefresh()
			if NAChat.queuedStatusRefresh then
				return
			end
			NAChat.queuedStatusRefresh = true
			Delay(0.1, function()
				NAChat.queuedStatusRefresh = false
				if type(updateStatusLabel) == "function" then
					updateStatusLabel()
				end
			end)
		end

		local function getVerifiedUsernameCached(userId)
			if type(userId) ~= "number" then
				return nil
			end
			local cached = NAChat.verifiedNameCache[userId]
			if type(cached) == "string" and cached ~= "" then
				return cached
			end
			return nil
		end

		local function fetchVerifiedUsernameAsync(userId)
			if type(userId) ~= "number" or userId <= 0 then
				return
			end
			if getVerifiedUsernameCached(userId) then
				return
			end
			if NAChat.verifiedNameFetchInFlight[userId] then
				return
			end
			NAChat.verifiedNameFetchInFlight[userId] = true
			Spawn(function()
				local ok, name = pcall(function()
					return Players:GetNameFromUserIdAsync(userId)
				end)
				if ok and type(name) == "string" and name ~= "" then
					NAChat.verifiedNameCache[userId] = name
				end
				NAChat.verifiedNameFetchInFlight[userId] = nil
				queueUsersListRefresh()
				queueStatusLabelRefresh()
			end)
		end

		local function getVerifiedUsername(userId, fallback)
			local cached = getVerifiedUsernameCached(userId)
			if cached then
				return cached
			end
			local fallbackText = tostring(fallback or "")
			if type(userId) == "number"
				and (fallbackText == "" or fallbackText == tostring(userId) or fallbackText == "Unknown") then
				fetchVerifiedUsernameAsync(userId)
			end
			return fallback
		end

		local function getVerifiedUsernameBlocking(userId, fallback)
			local cached = getVerifiedUsernameCached(userId)
			if cached then
				return cached
			end
			if type(userId) ~= "number" or userId <= 0 then
				return fallback
			end
			local ok, name = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)
			if ok and type(name) == "string" and name ~= "" then
				NAChat.verifiedNameCache[userId] = name
				return name
			end
			return fallback
		end

		updateStatusLabel = function()
			if not statusLabel then
				return
			end

			local now = os.clock()
			local names = {}

			local seen = {}

			for name, expires in NAChat.typingUsersByName do
				if type(expires) ~= "number" or expires <= now then
					NAChat.typingUsersByName[name] = nil
				else
					local display = tostring(name)
					if display ~= "" and not seen[display] then
						seen[display] = true
						Insert(names, display)
					end
				end
			end

			for userId, expires in NAChat.typingUsersById do
				if type(expires) ~= "number" or expires <= now then
					NAChat.typingUsersById[userId] = nil
				else
					local display = getVerifiedUsername(userId, tostring(userId))
					if display ~= "" and not seen[display] then
						seen[display] = true
						Insert(names, display)
					end
				end
			end

			local text = baseStatusText or ""
			if #names > 0 then
				local who
				if #names == 1 then
					who = names[1]
				elseif #names == 2 then
					who = names[1].." and "..names[2]
				else
					who = names[1].." and others"
				end
				if text ~= "" then
					text = text.."  •  "
				end
				text = text..who.." is typing..."
			end

			statusLabel.Text = text
			statusLabel.TextColor3 = baseStatusColor or statusLabel.TextColor3
		end

		local function normalizeRichTextEntities(text)
			text = tostring(text or "")
			if text == "" then
				return text
			end
			text = text:gsub("&amp;lt;", "&lt;")
			text = text:gsub("&amp;gt;", "&gt;")
			text = text:gsub("&amp;quot;", "&quot;")
			text = text:gsub("&amp;apos;", "&apos;")
			text = text:gsub("&amp;amp;", "&amp;")
			return text
		end

		local function formatMessageWithMentions(rawText)
			local plain = tostring(rawText or "")
			if plain == "" then
				return "", false
			end

			local safe = originalIO.escapeRichTextText and originalIO.escapeRichTextText(plain) or plain
			safe = normalizeRichTextEntities(safe)

			local lp = Players.LocalPlayer
			if not lp then
				return safe, false
			end

			local lowerNames = {}
			lowerNames[Lower(lp.Name)] = true
			local disp = lp.DisplayName
			if disp and disp ~= "" then
				lowerNames[Lower(disp)] = true
			end

			local wasMentioned = false

			local function repl(token)
				local namePart = token:sub(2)
				if lowerNames[Lower(namePart)] then
					wasMentioned = true
					return '<font color="#FFD966">'..token..'</font>'
				end
				return token
			end

			local withMarkup = safe:gsub("(@[%w_]+)", repl)
			return withMarkup, wasMentioned
		end

		local __NAChatEnv = _na_boot.hostEnv
		local INTEGRATION_URL = (type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatIntegrationUrl")) or "https://ltseverydayyou.gitlab.io/Open-Cheating-Network/Client/NewClient.luau"
		local connect

		originalIO.setStatus = function(t, c)
			if t then
				baseStatusText = t
			end
			if c then
				baseStatusColor = c
			end
			updateStatusLabel()
		end

		NAChat.runToken = NAmanage and NAmanage._runToken
		NAChat.statusSetter = originalIO.setStatus
		NAChat.runtimeActive = function()
			if NAChat.runToken == nil then
				return true
			end
			return type(NAmanage) == "table"
				and type(NAmanage.IsActiveRun) == "function"
				and NAmanage.IsActiveRun(NAChat.runToken)
		end
		NAChat.setStatus = function(t, c)
			if not NAChat.runtimeActive() or type(NAChat.statusSetter) ~= "function" then
				return false
			end
			NAChat.statusSetter(t, c)
			return true
		end

		refreshStatus = function()
			if not statusLabel then
				return
			end
			if isChatDisconnectedPreference() then
				baseStatusText = "NA Chat: Disconnected (disabled)"
				baseStatusColor = STATUS_COLORS.info
				updateStatusLabel()
				return
			end
			local function applyStatus(text, color)
				baseStatusText = text or baseStatusText
				baseStatusColor = color or baseStatusColor
				if type(updateStatusLabel) == "function" then
					updateStatusLabel()
				end
			end

			local svc = NAChat.service
			local isConn = false

			if svc and svc.IsConnected then
				local ok, res = pcall(svc.IsConnected)
				if ok and res then
					isConn = true
				end
			end

			local muteLeft = getMuteRemainingSeconds()
			local muteSuffix = ""
			if muteLeft then
				muteSuffix = " (muted "..formatDurationSeconds(muteLeft).." left)"
				if type(NAChat.muteReason) == "string" and NAChat.muteReason ~= "" then
					muteSuffix = muteSuffix.." - "..NAChat.muteReason
				end
			end

			if isConn then
				local ct = #NAChat.users
				if NAChat.isHidden then
					applyStatus(Format("NA Chat: %d online (hidden)%s", ct, muteSuffix), STATUS_COLORS.ok)
				else
					applyStatus(Format("NA Chat: %d online%s", ct, muteSuffix), STATUS_COLORS.ok)
				end
			elseif NAChat.isHidden then
				applyStatus("NA Chat: Hidden"..muteSuffix, STATUS_COLORS.info)
			elseif NAChat.connecting then
				applyStatus("NA Chat: Connecting...", STATUS_COLORS.info)
			else
				applyStatus("NA Chat: Disconnected", STATUS_COLORS.err)
			end
		end

		NAStuff.NAChatRuntime = type(NAStuff.NAChatRuntime) == "table" and NAStuff.NAChatRuntime or {}
		NAStuff.NAChatRuntime.SettingsColor2Input = nil
		NAStuff.NAChatRuntime.VirtualQueued = false
		NAStuff.NAChatRuntime.VirtualRendering = false
		NAStuff.NAChatRuntime.VirtualPending = false
		NAStuff.NAChatRuntime.VirtualForceBottom = false
		NAStuff.NAChatRuntime.VirtualGeneration = 0
		NAStuff.NAChatRuntime.VirtualLayoutDirty = true
		NAStuff.NAChatRuntime.VirtualLayoutHistory = nil
		NAStuff.NAChatRuntime.VirtualOffsets = {}
		NAStuff.NAChatRuntime.VirtualHeights = {}
		NAStuff.NAChatRuntime.VirtualCount = 0
		NAStuff.NAChatRuntime.VirtualTotalHeight = 0
		NAStuff.NAChatRuntime.VirtualActive = {}
		NAStuff.NAChatRuntime.VirtualLastRefresh = 0
		NAStuff.NAChatRuntime.RenderRevision = (tonumber(NAStuff.NAChatRuntime.RenderRevision) or 0) + 1
		NAStuff.NAChatRuntime.RowGap = 6

		local chatMessageOrder = 0
		local MAX_CHAT_HISTORY = 1000
		local renderedConversation = "public"
		local messageEntriesById = {}
		local rainbowLabels = setmetatable({}, {__mode = "k"})
		local function ensureRainbowLoop()
			if NAlib.isConnected("NAChatRainbowMessages") then
				return
			end
			local lastRainbowUpdate = 0
			NAlib.connect("NAChatRainbowMessages", RunService.Heartbeat:Connect(function()
				local t = tick()
				if (t - lastRainbowUpdate) < 0.05 then
					return
				end
				lastRainbowUpdate = t
				local color = Color3.fromRGB(
					math.sin(t * 0.5) * 127 + 128,
					math.sin(t * 0.5 + 2 * math.pi / 3) * 127 + 128,
					math.sin(t * 0.5 + 4 * math.pi / 3) * 127 + 128
				)
				local active = false
				for lbl in rainbowLabels do
					if lbl and lbl.Parent then
						active = true
						lbl.TextColor3 = color
					else
						rainbowLabels[lbl] = nil
					end
				end
				if not active then
					NAlib.disconnect("NAChatRainbowMessages")
				end
			end))
		end
		local messageContextMenu = nil
		local messageMenuOutsideConn = nil
		local composeReplyEntry = nil
		local composeEditEntry = nil
		local settingsPopup = nil
		local settingsColorInput = nil
		local refreshRegularMessageColors
		local refreshGameActivityButton
		local pushAdminPresentation
		local refreshAdminAppearanceSettingsUI

		NAmanage.NAChat_GetSetting = function(key, defaultValue)
			if NAmanage and type(NAmanage.NASettingsGet) == "function" then
				local ok, value = pcall(NAmanage.NASettingsGet, key)
				if ok and value ~= nil then
					return value
				end
			end
			return defaultValue
		end

		NAmanage.NAChat_SetSetting = function(key, value)
			if NAmanage and type(NAmanage.NASettingsSet) == "function" then
				pcall(NAmanage.NASettingsSet, key, value)
			end
		end

		NAmanage.NAChat_GetMessageTextSize = function()
			return math.clamp(math.floor((tonumber(NAmanage.NAChat_GetSetting("naChatMessageTextSize", 14)) or 14) + 0.5), 11, 20)
		end

		NAmanage.NAChat_GetCompactMessages = function()
			return NAmanage.NAChat_GetSetting("naChatCompactMessages", false) == true
		end

		NAmanage.NAChat_GetShowTimestamps = function()
			return NAmanage.NAChat_GetSetting("naChatShowTimestamps", false) == true
		end

		NAmanage.NAChat_GetShowSystemMessages = function()
			return NAmanage.NAChat_GetSetting("naChatShowSystemMessages", true) ~= false
		end

		NAmanage.NAChat_GetShowAdminTag = function()
			return NAmanage.NAChat_GetSetting("naChatShowAdminTag", true) ~= false
		end

		NAmanage.NAChat_GetAdminRainbowMessages = function()
			return NAmanage.NAChat_GetSetting("naChatAdminRainbowMessages", true) ~= false
		end

		pushAdminPresentation = function(showTagOverride, rainbowOverride)
			local svc = NAChat.service
			if not NAChat.serverIsAdmin then
				return false, "not_admin"
			end
			if not (svc and type(svc.SetAdminPresentation) == "function") then
				return false, "service_unavailable"
			end
			local showTag = showTagOverride
			if showTag == nil then
				showTag = NAmanage.NAChat_GetShowAdminTag()
			end
			local rainbow = rainbowOverride
			if rainbow == nil then
				rainbow = NAmanage.NAChat_GetAdminRainbowMessages()
			end
			local ok, result = pcall(svc.SetAdminPresentation, showTag == true, rainbow == true)
			if not ok then
				return false, tostring(result)
			end
			if result == false then
				return false, "send_failed"
			end
			return true
		end

		local function getSavedChatColorHex()
			local value = "78AAFF"
			if NAmanage and type(NAmanage.NASettingsGet) == "function" then
				local ok, saved = pcall(NAmanage.NASettingsGet, "naChatMessageColor")
				if ok and type(saved) == "string" then
					value = saved
				end
			end
			value = tostring(value or "78AAFF"):gsub("#", ""):upper()
			if #value ~= 6 or not value:match("^[%x]+$") then
				value = "78AAFF"
			end
			return value
		end

		local function colorFromHex(value)
			value = tostring(value or "78AAFF"):gsub("#", "")
			local r = tonumber(value:sub(1, 2), 16) or 120
			local g = tonumber(value:sub(3, 4), 16) or 170
			local b = tonumber(value:sub(5, 6), 16) or 255
			return Color3.fromRGB(r, g, b)
		end

		local function getSavedChatColor()
			return colorFromHex(getSavedChatColorHex())
		end

		NAmanage.NAChat_GetSavedColor2Hex = function()
			local value = NAmanage.NAChat_GetSetting("naChatMessageColor2", "")
			value = tostring(value or ""):gsub("#", ""):upper()
			if value == "" then
				return nil
			end
			if #value ~= 6 or not value:match("^[%x]+$") then
				return nil
			end
			if value == getSavedChatColorHex() then
				return nil
			end
			return value
		end

		NAmanage.NAChat_ClearGradient = function(target)
			if not target then
				return
			end
			local gradient = target:FindFirstChild("NAChatMessageGradient")
			if gradient and gradient:IsA("UIGradient") then
				gradient:Destroy()
			end
		end

		NAmanage.NAChat_DestroyGradientText = function(lbl)
			if not lbl then
				return
			end
			local child = lbl:FindFirstChild("NAChatGradientText")
			if child then
				child:Destroy()
			end
			lbl.TextTransparency = 0
		end

		NAmanage.NAChat_EnsureGradientText = function(lbl)
			local child = lbl and lbl:FindFirstChild("NAChatGradientText")
			if child and child:IsA("TextLabel") then
				return child
			end
			if child then child:Destroy() end
			child = InstanceNew("TextLabel", lbl)
			child.Name = "NAChatGradientText"
			child.BackgroundTransparency = 1
			child.BorderSizePixel = 0
			child.Position = UDim2.new(0, 0, 0, 0)
			child.Size = UDim2.new(1, 0, 1, 0)
			child.FontFace = lbl.FontFace
			child.TextSize = lbl.TextSize
			child.TextWrapped = true
			child.RichText = true
			child.TextXAlignment = Enum.TextXAlignment.Left
			child.TextYAlignment = Enum.TextYAlignment.Center
			child.TextColor3 = Color3.fromRGB(255, 255, 255)
			child.ZIndex = (tonumber(lbl.ZIndex) or 1) + 1
			lbl.TextTransparency = 1
			return child
		end

		NAmanage.NAChat_ApplyColor = function(target, color1Hex, color2Hex, fallbackColor)
			if not target then
				return
			end
			local primary = type(color1Hex) == "string" and color1Hex ~= "" and colorFromHex(color1Hex) or fallbackColor or Color3.fromRGB(224, 224, 234)
			local secondary = type(color2Hex) == "string" and color2Hex ~= "" and colorFromHex(color2Hex) or nil
			if secondary then
				local gradient = target:FindFirstChild("NAChatMessageGradient")
				if not (gradient and gradient:IsA("UIGradient")) then
					if gradient then gradient:Destroy() end
					gradient = InstanceNew("UIGradient", target)
					gradient.Name = "NAChatMessageGradient"
				end
				gradient.Rotation = 0
				gradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, primary),
					ColorSequenceKeypoint.new(1, secondary),
				})
				target.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				NAmanage.NAChat_ClearGradient(target)
				target.TextColor3 = primary
			end
		end

		local function escapeChatRichText(value)
			value = tostring(value or "")
			if originalIO.escapeRichTextText then
				return originalIO.escapeRichTextText(value)
			end
			return value:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
		end

		local function formatChatIdentity(displayName, username)
			displayName = tostring(displayName or "")
			username = tostring(username or "?")
			if displayName ~= "" and username ~= "" and displayName ~= username then
				return ("%s (@%s)"):format(displayName, username)
			end
			return username ~= "" and username or (displayName ~= "" and displayName or "?")
		end

		NAmanage.NAChat_GetEntryAvatarUserId = function(entry)
			if type(entry) ~= "table" then
				return nil
			end
			local userId
			if entry.disguised then
				userId = tonumber(entry.avatarUserId or entry.userId)
			else
				userId = tonumber(entry.authorUserId or entry.avatarUserId or entry.userId)
			end
			if userId and userId > 0 then
				return userId
			end
			return nil
		end

		local function defaultInputPlaceholder()
			if NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
				return "Message #"..tostring(NAChat.groupRecords[tostring(NAChat.activeGroupId)].name or "group").."..."
		end
			if NAChat.currentDMTarget then
				return ("DM to %s..."):format(tostring(NAChat.currentDMTarget))
		end
			return "Send a message (/w name)..."
		end

		local function refreshComposePlaceholder()
			if not inputBox then
				return
			end
			if composeEditEntry then
				inputBox.PlaceholderText = "Edit your message..."
			elseif composeReplyEntry then
				inputBox.PlaceholderText = "Reply to "..formatChatIdentity(composeReplyEntry.displayName, composeReplyEntry.username).."..."
			else
				inputBox.PlaceholderText = defaultInputPlaceholder()
			end
		end

		local function clearComposeMode()
			composeReplyEntry = nil
			composeEditEntry = nil
			refreshComposePlaceholder()
		end

		local function buildChatEntryText(entry)
			local timePrefix = ""
			if NAmanage.NAChat_GetShowTimestamps() and tonumber(entry.timestamp) then
				timePrefix = '<font color="#777D91">['..os.date("%H:%M", tonumber(entry.timestamp))..']</font> '
			end
			if entry.kind ~= "chat" then
				return timePrefix..tostring(entry.text or "")
			end

			local messageText = tostring(entry.raw or "")
			local displayText = formatMessageWithMentions(messageText)
			if type(displayText) ~= "string" or displayText == "" then
				displayText = escapeChatRichText(messageText)
			end
			if (entry.isOwner or entry.isAdmin) and messageText:find("@everyone", 1, true) then
				displayText = displayText:gsub("@everyone", '<font color="#FFD966">@everyone</font>')
			end

			local prefix = ""
			if entry.showAdminTag ~= false then
				if entry.isOwner then
					prefix = "[OWNER] "
				elseif entry.isAdmin then
					prefix = "[ADMIN] "
				end
			end

			local sender = escapeChatRichText(formatChatIdentity(entry.displayName, entry.username))
			local replyLine = ""
			if type(entry.reply) == "table" then
				local replySender = escapeChatRichText(formatChatIdentity(entry.reply.displayName, entry.reply.username))
				local replyMessage = tostring(entry.reply.message or "")
				if #replyMessage > 96 then
					replyMessage = replyMessage:sub(1, 93).."..."
				end
				replyMessage = escapeChatRichText(replyMessage)
				replyLine = '<font color="#9EA3B8">↪ '..replySender..": "..replyMessage.."</font>\n"
			end

			local editedMark = entry.edited and ' <font color="#9A9EAF">(edited)</font>' or ""
			return timePrefix..replyLine.."<b>"..prefix..sender.."</b>: "..displayText..editedMark
		end

		local syncChatEntryTranslation

		NAmanage.NAChat_SetSurface = function(item, value)
			const appearance = NAmanage.WindowAppearance
			if appearance and type(appearance.setElementSurface) == "function" then
				appearance.setElementSurface(item, value, chatFrame)
			elseif item.BackgroundTransparency ~= value then
				item.BackgroundTransparency = value
			end
		end

		local function refreshChatEntry(entry)
			const rev=NAStuff.NAChatRuntime.RenderRevision
			NAmanage.StreamerTrackIdentity(entry)
			local lbl = entry and entry.frame
			entry._naEstimateRevision = nil
			if not (lbl and lbl.Parent) then
				entry.virtualHeight = nil
				NAStuff.NAChatRuntime.VirtualLayoutDirty = true
				return
			end

			local compact = NAmanage.NAChat_GetCompactMessages()
			local avatarUserId = NAmanage.NAChat_GetEntryAvatarUserId(entry)
			local avatar = lbl:FindFirstChild("Avatar")
			if avatarUserId then
				if not avatar then
					avatar = InstanceNew("ImageLabel", lbl)
					avatar.Name = "Avatar"
					avatar.BackgroundTransparency = 1
					avatar.BorderSizePixel = 0
					avatar.ScaleType = Enum.ScaleType.Crop
					avatar.ZIndex = (tonumber(lbl.ZIndex) or 1) + 2
					local avatarCorner = InstanceNew("UICorner", avatar)
					avatarCorner.CornerRadius = UDim.new(1, 0)
					ensureChatStroke(avatar, CHAT_ACCENT, 0.48)
				end
				local avatarSize = compact and 26 or 30
				avatar.Visible = true
				avatar.AnchorPoint = Vector2.new(0, 0.5)
				avatar.Size = UDim2.new(0, avatarSize, 0, avatarSize)
				avatar.Position = UDim2.new(0, 8, 0.5, 0)
				if tonumber(avatar:GetAttribute("NAChatAvatarUserId")) ~= avatarUserId then
					avatar:SetAttribute("NAChatAvatarUserId", avatarUserId)
					avatar.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(avatarUserId)
				end
			elseif avatar then
				avatar.Visible = false
			end

			local messageLabel = lbl:FindFirstChild("MessageText")
			if not messageLabel then
				messageLabel = InstanceNew("TextLabel", lbl)
				messageLabel.Name = "MessageText"
				messageLabel.BackgroundTransparency = 1
				messageLabel.BorderSizePixel = 0
				messageLabel.TextWrapped = true
				messageLabel.RichText = true
				messageLabel.TextXAlignment = Enum.TextXAlignment.Left
				messageLabel.TextYAlignment = Enum.TextYAlignment.Center
				messageLabel.ZIndex = (tonumber(lbl.ZIndex) or 1) + 1
			end

			local textLeft = avatarUserId and (compact and 42 or 46) or 10
			messageLabel.AnchorPoint = Vector2.new(0, 0.5)
			messageLabel.Position = UDim2.new(0, textLeft, 0.5, 0)
			messageLabel.Size = UDim2.new(1, -(textLeft + 10), 1, -8)
			messageLabel.FontFace = lbl.FontFace
			messageLabel.TextSize = NAmanage.NAChat_GetMessageTextSize()

			local primaryHex, secondaryHex, fallbackColor
			if entry.rainbow then
				primaryHex, secondaryHex, fallbackColor = nil, nil, nil
			elseif entry.useOwnChatColor or entry.useChatColor then
				primaryHex = getSavedChatColorHex()
				secondaryHex = NAmanage.NAChat_GetSavedColor2Hex()
				fallbackColor = getSavedChatColor()
			elseif type(entry.chatColor) == "string" then
				primaryHex = entry.chatColor
				secondaryHex = type(entry.chatColor2) == "string" and entry.chatColor2 ~= "" and entry.chatColor2 or nil
				fallbackColor = colorFromHex(entry.chatColor)
			else
				fallbackColor = entry.color or Color3.fromRGB(224, 224, 234)
			end

			local useGradient = not entry.rainbow and type(secondaryHex) == "string" and secondaryHex ~= ""
			local textTarget
			if useGradient then
				textTarget = NAmanage.NAChat_EnsureGradientText(messageLabel)
			else
				NAmanage.NAChat_DestroyGradientText(messageLabel)
				textTarget = messageLabel
			end

			textTarget.Text = buildChatEntryText(entry)
			textTarget.TextSize = NAmanage.NAChat_GetMessageTextSize()
			textTarget.FontFace = lbl.FontFace
			textTarget.TextWrapped = true
			textTarget.RichText = true
			textTarget.TextXAlignment = Enum.TextXAlignment.Left
			textTarget.TextYAlignment = Enum.TextYAlignment.Center

			if entry.rainbow then
				NAmanage.NAChat_ClearGradient(messageLabel)
				rainbowLabels[messageLabel] = true
				ensureRainbowLoop()
				messageLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				rainbowLabels[messageLabel] = nil
				NAmanage.NAChat_ApplyColor(textTarget, primaryHex, secondaryHex, fallbackColor)
			end

			local newHeight = NAmanage.NAChat_MeasureEntryHeight and NAmanage.NAChat_MeasureEntryHeight(entry)
				or (avatarUserId and (compact and 36 or 40) or (compact and 20 or 24))
			if entry.frame ~= lbl or not lbl.Parent then return end
			local previousHeight = tonumber(entry.virtualHeight)
			entry.virtualHeight = newHeight
			entry._naRenderRevision = rev
			lbl.Size = UDim2.new(1, -6, 0, newHeight)
			messageLabel.Size = UDim2.new(1, -(textLeft + 10), 1, -8)
			if textTarget ~= messageLabel then
				textTarget.Size = UDim2.new(1, 0, 1, 0)
			end
			if previousHeight and math.abs(previousHeight - newHeight) >= 1 then
				NAStuff.NAChatRuntime.VirtualLayoutDirty = true
				if NAmanage.NAChat_QueueVirtualRefresh then
					NAmanage.NAChat_QueueVirtualRefresh(false)
				end
			end
			if syncChatEntryTranslation then
				syncChatEntryTranslation(entry)
			end
		end

		syncChatEntryTranslation = function(entry)
			local lbl = entry and entry.frame
			local tr = NAStuff.ChatTranslator
			if not (lbl and lbl.Parent and tr and type(tr.registerMessage) == "function") then
				return
			end
			local messageLabel = lbl:FindFirstChild("MessageText")
			if not messageLabel then
				return
			end
			local target = messageLabel:FindFirstChild("NAChatGradientText") or messageLabel
			local info = type(entry.translationInfo) == "table" and entry.translationInfo or {}
			entry.translationInfo = info
			info.onDisplay = function(activeLabel)
				if entry.frame ~= lbl or not lbl.Parent or not activeLabel or not activeLabel.Parent or not activeLabel:IsDescendantOf(lbl) then
					return
				end
				local previousHeight = tonumber(entry.virtualHeight)
				local newHeight = NAmanage.NAChat_MeasureEntryHeight and NAmanage.NAChat_MeasureEntryHeight(entry) or previousHeight
				if entry.frame ~= lbl or not lbl.Parent then return end
				if newHeight and newHeight > 0 then
					entry.virtualHeight = newHeight
					local frame = entry.frame
					if frame and frame.Parent then
						frame.Size = UDim2.new(1, -6, 0, newHeight)
						local textLabel = frame:FindFirstChild("MessageText")
						local gradient = textLabel and textLabel:FindFirstChild("NAChatGradientText")
						if gradient then
							gradient.Size = UDim2.new(1, 0, 1, 0)
						end
					end
					if previousHeight and math.abs(previousHeight - newHeight) >= 1 then
						NAStuff.NAChatRuntime.VirtualLayoutDirty = true
						if NAmanage.NAChat_QueueVirtualRefresh then
							NAmanage.NAChat_QueueVirtualRefresh(false)
						end
					end
				end
			end
			entry.translationInfo = tr:registerMessage(target, buildChatEntryText(entry), entry.raw or entry.text or "", info) or info
		end

		local function hideMessageContextMenu()
			if messageMenuOutsideConn then
				pcall(function() messageMenuOutsideConn:Disconnect() end)
				messageMenuOutsideConn = nil
			end
			if messageContextMenu then
				pcall(function() messageContextMenu:Destroy() end)
				messageContextMenu = nil
			end
		end

		local function makeMessageMenuButton(parent, text, order, callback, danger)
			local button = InstanceNew("TextButton", parent)
			button.Name = "Action"..tostring(order)
			button.Size = UDim2.new(1, -8, 0, 29)
			button.Position = UDim2.new(0, 4, 0, 4 + ((order - 1) * 31))
			button.BackgroundColor3 = danger and CHAT_DANGER or CHAT_OFF
			button.BackgroundTransparency = 0.04
			button.BorderSizePixel = 0
			button.TextColor3 = danger and Color3.fromRGB(255, 224, 230) or Color3.fromRGB(235, 236, 246)
			button.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			button.TextSize = 12
			button.Text = text
			button.AutoButtonColor = false
			button.ZIndex = 302
			local corner = InstanceNew("UICorner", button)
			corner.CornerRadius = UDim.new(0, 6)
			ensureChatStroke(button, danger and Color3.fromRGB(205, 91, 111) or Color3.fromRGB(83, 85, 105), 0.45)
			MouseButtonFix(button, function()
				hideMessageContextMenu()
				callback()
			end)
			return button
		end

		local function openMessageContextMenu(entry, inputPosition)
			if not (entry and entry.kind == "chat" and chatFrame) then
				return
			end
			hideMessageContextMenu()

			local actions = {}
			local moderationTarget = tostring(entry.moderationUsername or entry.authorUsername or entry.username or "")
			actions[#actions + 1] = {"Reply", function()
				NAChat.currentDMTarget = nil
				composeEditEntry = nil
				composeReplyEntry = entry
				refreshComposePlaceholder()
				if inputBox then
					pcall(function() inputBox:CaptureFocus() end)
				end
			end, false}
			if not entry.own and tostring(entry.username or "") ~= "" then
				actions[#actions + 1] = {"DM", function()
					clearComposeMode()
					NAChat.currentDMTarget = tostring(entry.username)
					refreshComposePlaceholder()
					originalIO.setStatus(("NA Chat: DM -> %s"):format(tostring(entry.username)), STATUS_COLORS.blue)
					if inputBox then
						pcall(function() inputBox:CaptureFocus() end)
					end
				end, false}
			end
			if NAChat.serverIsAdmin and (not entry.own) and moderationTarget ~= "" then
				actions[#actions + 1] = {"Kick", function()
					local svc = NAChat.service
					if svc and type(svc.SendAdminAction) == "function" then
						svc.SendAdminAction("kick", moderationTarget)
					end
				end, true}
				actions[#actions + 1] = {"Mute 5m", function()
					local svc = NAChat.service
					if svc and type(svc.SendAdminAction) == "function" then
						svc.SendAdminAction("mute", moderationTarget, 300)
					end
				end, false}
				actions[#actions + 1] = {"Ban", function()
					local svc = NAChat.service
					if svc and type(svc.SendAdminAction) == "function" then
						svc.SendAdminAction("ban", moderationTarget)
					end
				end, true}
				actions[#actions + 1] = {"HWID Ban", function()
					local svc = NAChat.service
					if svc and type(svc.SendAdminAction) == "function" then
						svc.SendAdminAction("hwid_ban", moderationTarget)
					end
				end, true}
			end
			if (entry.own or NAChat.serverIsAdmin) and entry.messageId then
				actions[#actions + 1] = {"Edit", function()
					NAChat.currentDMTarget = nil
					composeReplyEntry = nil
					composeEditEntry = entry
					if inputBox then
						inputBox.Text = tostring(entry.raw or "")
						refreshComposePlaceholder()
						pcall(function() inputBox:CaptureFocus() end)
					end
				end, false}
				actions[#actions + 1] = {"Delete", function()
					local svc = NAChat.service
					if svc and type(svc.DeleteMessage) == "function" then
						local ok, result = pcall(svc.DeleteMessage, entry.messageId)
						if not (ok and result == true) then
							originalIO.setStatus("NA Chat: failed to delete message", STATUS_COLORS.err)
						end
					end
				end, true}
			end
			actions[#actions + 1] = {"Copy", function()
				local clip = setclipboard or toclipboard
				if type(clip) == "function" then
					pcall(clip, tostring(entry.raw or ""))
				else
					originalIO.setStatus("NA Chat: clipboard unavailable", STATUS_COLORS.info)
				end
			end, false}

			local menu = InstanceNew("Frame", chatFrame)
			messageContextMenu = menu
			menu.Name = "NAChatMessageMenu"
			menu.Size = UDim2.new(0, 156, 0, (#actions * 31) + 8)
			menu.BackgroundColor3 = CHAT_SURFACE
			menu.BackgroundTransparency = 0.02
			menu.BorderSizePixel = 0
			menu.ZIndex = 301
			local corner = InstanceNew("UICorner", menu)
			corner.CornerRadius = UDim.new(0, 8)
			ensureChatStroke(menu, CHAT_ACCENT, 0.28)

			local framePos = chatFrame.AbsolutePosition
			local frameSize = chatFrame.AbsoluteSize
			local px = tonumber(inputPosition and inputPosition.X) or (framePos.X + 20)
			local py = tonumber(inputPosition and inputPosition.Y) or (framePos.Y + 80)
			local x = math.clamp(px - framePos.X, 6, math.max(6, frameSize.X - 162))
			local y = math.clamp(py - framePos.Y, 6, math.max(6, frameSize.Y - ((#actions * 31) + 14)))
			menu.Position = UDim2.new(0, x, 0, y)

			for index, action in actions do
				makeMessageMenuButton(menu, action[1], index, action[2], action[3])
			end

			local UIS = Services.UserInputService
			if UIS then
				messageMenuOutsideConn = UIS.InputBegan:Connect(function(input)
					if not messageContextMenu then
						return
					end
					if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
						return
					end
					Defer(function()
						local pos = input.Position
						local ap = messageContextMenu and messageContextMenu.AbsolutePosition
						local as = messageContextMenu and messageContextMenu.AbsoluteSize
						if not (ap and as and pos.X >= ap.X and pos.X <= ap.X + as.X and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y) then
							hideMessageContextMenu()
						end
					end)
				end)
			end
		end

		local function bindMessageContextMenu(entry, lbl)
			if not (entry and entry.kind == "chat" and lbl) then
				return
			end
			lbl.Active = true
			local pressToken = 0
			lbl.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton2 then
					pressToken += 1
					openMessageContextMenu(entry, input.Position)
					return
				end
				if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
					return
				end
				pressToken += 1
				local token = pressToken
				local startPos = input.Position
				Delay(0.45, function()
					if token == pressToken and lbl and lbl.Parent and input.UserInputState ~= Enum.UserInputState.End then
						openMessageContextMenu(entry, startPos)
					end
				end)
			end)
			lbl.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					pressToken += 1
				end
			end)
		end

		NAmanage.NAChat_MakeLabel = function(entry, rowY, gen)
			if not (entry and chatScroll and chatScroll.Parent) then return nil end
			const rt = NAStuff.NAChatRuntime
			if gen and rt.VirtualGeneration ~= gen then return nil end
			if entry.frame and entry.frame.Parent == chatScroll then
				const lbl = entry.frame
				lbl.Position = UDim2.new(0,3,0,math.max(0,tonumber(rowY) or 0))
				NAmanage.NAChat_SetSurface(lbl,0.05)
				if entry._naRenderRevision ~= rt.RenderRevision then refreshChatEntry(entry) end
				if entry.frame ~= lbl or not lbl.Parent or (gen and rt.VirtualGeneration ~= gen) then return nil end
				return lbl
			end
			if entry.frame then NAmanage.NAChat_ReleaseLabel(entry) end
			const lbl = InstanceNew("TextButton")
			lbl.Name = "NAChatMessage"
			lbl.Visible = false
			lbl.Size = UDim2.new(1,-6,0,tonumber(entry.virtualHeight) or 24)
			lbl.Position = UDim2.new(0,3,0,math.max(0,tonumber(rowY) or 0))
			lbl.BackgroundColor3 = CHAT_SURFACE
			lbl.BackgroundTransparency = 0.05
			lbl.BorderSizePixel = 0
			lbl.ClipsDescendants = true
			lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal)
			lbl.Text = ""
			lbl.LayoutOrder = entry.order or 0
			lbl.AutoButtonColor = false
			lbl:SetAttribute("NAChatMessageRow",true)
			const cr = InstanceNew("UICorner",lbl)
			cr.CornerRadius = UDim.new(0,8)
			ensureChatStroke(lbl,Color3.fromRGB(69,72,96),0.72)
			entry.frame = lbl
			lbl.Parent = chatScroll
			NAmanage.NAChat_SetSurface(lbl,0.05)
			bindMessageContextMenu(entry,lbl)
			refreshChatEntry(entry)
			if entry.frame ~= lbl or not lbl.Parent or (gen and rt.VirtualGeneration ~= gen) then return nil end
			return lbl
		end

		NAmanage.NAChat_ReleaseLabel = function(entry)
			const frame = entry and entry.frame
			if not frame then return end
			entry.frame = nil
			const label = frame:FindFirstChild("MessageText")
			if label then rainbowLabels[label] = nil end
			const info = entry.translationInfo
			if type(info) == "table" then
				const bound = info.boundLabel
				if bound and bound:IsDescendantOf(frame) then
					const tr = NAStuff.ChatTranslator
					if tr and tr.messages and tr.messages[bound] == info then tr.messages[bound] = nil end
					info.boundLabel = nil
				end
				info.onDisplay = nil
			end
			frame:Destroy()
		end

		local function conversationKey(groupId)
			return groupId and ("group:"..tostring(groupId)) or "public"
		end

		local function clearConversationView()
			hideMessageContextMenu()
			NAStuff.NAChatRuntime.VirtualGeneration += 1
			for _, history in conversationHistory do
				for _, entry in history do
					NAmanage.NAChat_ReleaseLabel(entry)
				end
			end
			NAStuff.NAChatRuntime.VirtualActive = {}
			if chatScroll then
				for _, child in chatScroll:GetChildren() do
					if child:IsA("TextLabel") or child:IsA("TextButton") then
						rainbowLabels[child] = nil
						pcall(function() child:Destroy() end)
					end
				end
			end
			renderedConversation = nil
		end

		NAmanage.NAChat_GetViewportHeight = function()
			if not chatScroll then
				return 1
			end
			local viewportHeight = math.max(1, chatScroll.AbsoluteSize.Y)
			if NAmanage and type(NAmanage.GetLogicalWindowSize) == "function" then
				local okLogical, logicalSize = pcall(NAmanage.GetLogicalWindowSize, chatScroll)
				if okLogical and logicalSize and tonumber(logicalSize.Y) then
					viewportHeight = math.max(1, tonumber(logicalSize.Y))
				end
			end
			return viewportHeight
		end

		NAmanage.NAChat_GetCanvasY = function()
			if not chatScroll then
				return 0
			end
			local logicalPos = NAmanage and NAmanage.GetLogicalCanvasPosition and NAmanage.GetLogicalCanvasPosition(chatScroll) or chatScroll.CanvasPosition
			return math.max(0, tonumber(logicalPos and logicalPos.Y) or 0)
		end

		NAmanage.NAChat_SetCanvasY = function(value)
			if not chatScroll then
				return
			end
			value = math.max(0, tonumber(value) or 0)
			if NAmanage and NAmanage.SetLogicalCanvasPosition then
				NAmanage.SetLogicalCanvasPosition(chatScroll, 0, value)
			else
				chatScroll.CanvasPosition = Vector2.new(0, value)
			end
		end

		NAmanage.NAChat_GetMessageMeasureWidth = function(entry)
			local width = 320
			if chatScroll then
				local logicalSize = nil
				if NAmanage and type(NAmanage.GetLogicalWindowSize) == "function" then
					local ok, value = pcall(NAmanage.GetLogicalWindowSize, chatScroll)
					if ok and value then
						logicalSize = value
					end
				end
				if logicalSize and tonumber(logicalSize.X) then
					width = tonumber(logicalSize.X)
				elseif chatScroll.AbsoluteSize then
					local scale = getUIScale()
					width = (tonumber(chatScroll.AbsoluteSize.X) or width) / math.max(scale, 0.01)
				end
			end
			local avatarInset = NAmanage.NAChat_GetEntryAvatarUserId(entry) and 42 or 0
			return math.max(80, width - 30 - avatarInset)
		end

		local function virtualMeasureText(entry)
			local value = tostring(buildChatEntryText(entry) or "")
			local tr = NAStuff.ChatTranslator
			local info = entry and entry.translationInfo
			if tr and type(tr.isEnabled) == "function" and tr:isEnabled() and type(info) == "table" and type(info.translationLine) == "string" and info.translationLine ~= "" and info.target == tr.chatTarget then
				value ..= "\n"..info.translationLine
			end
			if NAStuff.StreamerModeEnabled then value = NAmanage.StreamerMaskText(value, true) end
			value = value:gsub("<[^>]->", "")
			value = value:gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
			return value
		end

		NAmanage.NAChat_MeasureEntryHeight = function(entry)
			local compact = NAmanage.NAChat_GetCompactMessages()
			local hasAvatar = NAmanage.NAChat_GetEntryAvatarUserId(entry) ~= nil
			local minHeight = hasAvatar and (compact and 36 or 40) or (compact and 20 or 24)
			local padding = 8
			local width = NAmanage.NAChat_GetMessageMeasureWidth(entry)
			local textSize = NAmanage.NAChat_GetMessageTextSize()
			const rt = NAStuff.NAChatRuntime
			const rev=rt.RenderRevision
			const content = virtualMeasureText(entry)
			if entry._naHeightRevision == rev and entry._naHeightText == content and entry._naHeightWidth == width and entry._naHeightSize == textSize and entry._naHeightMin == minHeight then return entry._naHeightValue end
			local measuredY = 0
			local textService = Services.TextService
			if textService then
				const scale = math.max(0.01, NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(chatScroll) or 1)
				local ok, bounds = pcall(textService.GetTextSize, textService, content, math.max(1, textSize * scale), Enum.Font.Roboto, Vector2.new(math.max(1, width * scale), 1000000))
				if ok and bounds then
					measuredY = (tonumber(bounds.Y) or 0) / scale
				end
			end
			if measuredY <= 0 then
				local charsPerLine = math.max(8, math.floor(width / math.max(5, textSize * 0.54)))
				local lines = 0
				for line in (content.."\n"):gmatch("(.-)\n") do
					lines += math.max(1, math.ceil(#line / charsPerLine))
				end
				measuredY = math.max(textSize, lines * (textSize + 2))
			end
			const height = math.max(minHeight,math.ceil(measuredY+padding))
			entry._naHeightRevision,entry._naHeightText = rev,content
			entry._naHeightWidth,entry._naHeightSize,entry._naHeightMin = width,textSize,minHeight
			entry._naHeightValue = height
			return height
		end

		NAmanage.NAChat_EstimatedHeight = function(entry)
			local cached = tonumber(entry and entry.virtualHeight)
			if cached and cached > 0 then
				return cached
			end
			const rt = NAStuff.NAChatRuntime
			if entry._naEstimateRevision == rt.RenderRevision and entry._naEstimateHeight then return entry._naEstimateHeight end
			local compact = NAmanage.NAChat_GetCompactMessages()
			local hasAvatar = NAmanage.NAChat_GetEntryAvatarUserId(entry) ~= nil
			local base = hasAvatar and (compact and 36 or 40) or (compact and 20 or 24)
			local width = NAmanage.NAChat_GetMessageMeasureWidth(entry)
			local textSize = NAmanage.NAChat_GetMessageTextSize()
			local charsPerLine = math.max(8, math.floor(width / math.max(5, textSize * 0.54)))
			local lines = 0
			for line in (virtualMeasureText(entry).."\n"):gmatch("(.-)\n") do
				lines += math.max(1, math.ceil(#line / charsPerLine))
			end
			const height = math.max(base,base+math.max(0,lines-1)*(textSize+2))
			entry._naEstimateRevision,entry._naEstimateHeight = rt.RenderRevision,height
			return height
		end

		NAmanage.NAChat_BuildVirtualLayout = function(history)
			const rt = NAStuff.NAChatRuntime
			const tops, heights = {}, {}
			local total = 0
			for i, entry in history do
				const height = NAmanage.NAChat_EstimatedHeight(entry)
				tops[i], heights[i] = total, height
				total += height + (i < #history and rt.RowGap or 0)
			end
			rt.VirtualOffsets, rt.VirtualHeights = tops, heights
			rt.VirtualEntries = table.clone(history)
			rt.VirtualTotalHeight = total
			rt.VirtualLayoutHistory = history
			rt.VirtualCount = #history
			rt.VirtualLayoutDirty = false
		end

		NAmanage.NAChat_UpdateVirtualized = function(forceBottom)
			if not chatScroll or not chatScroll.Parent or NAChat.activeTab ~= "chat" then return false end
			const rt = NAStuff.NAChatRuntime
			if rt.VirtualRendering then
				NAmanage.NAChat_QueueVirtualRefresh(forceBottom)
				return false
			end
			rt.VirtualRendering = true
			const ok, err = pcall(function()
				const gen = rt.VirtualGeneration
				const convo = NAChat.activeConversation
				const history = conversationHistory[convo] or {}
				const count = #history
				const function valid()
					if NAStuff.NAChatRuntime ~= rt or rt.VirtualGeneration ~= gen or NAChat.activeTab ~= "chat" or NAChat.activeConversation ~= convo or not chatScroll.Parent or (conversationHistory[convo] and conversationHistory[convo] ~= history) or #history ~= count then
						rt.VirtualLayoutDirty = true
						return false
					end
					return true
				end
				if NAmanage.GetAttr(chatScroll,"NAManualCanvasSize") ~= true then
					NAmanage.SetAttr(chatScroll,"NAManualCanvasSize",true)
					chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
					if chatLayout and chatLayout.Parent == chatScroll then
						rt.RowGap = math.max(0,chatLayout.Padding.Offset+chatLayout.Padding.Scale*NAmanage.NAChat_GetViewportHeight())
						chatLayout.Parent = nil
					end
				end
				const view = NAmanage.NAChat_GetViewportHeight()
				const startY = NAmanage.NAChat_GetCanvasY()
				local y = startY
				local pin,pinGap
				if rt.VirtualLayoutHistory == history and rt.VirtualEntries then
					const i = NAmanage.virtRange(rt.VirtualOffsets,rt.VirtualHeights,y,y)
					pin = rt.VirtualEntries[i]
					if pin then pinGap = y-rt.VirtualOffsets[i] end
				end
				local changed = rt.VirtualLayoutDirty or rt.VirtualLayoutHistory ~= history or rt.VirtualCount ~= count
				if changed then NAmanage.NAChat_BuildVirtualLayout(history) end
				if not valid() then return end
				const pinIndex = pin and table.find(history,pin)
				const function resolveY()
					if forceBottom then
						y = math.max(0,rt.VirtualTotalHeight-view)
					elseif pinIndex and changed then
						y = rt.VirtualOffsets[pinIndex]+math.min(pinGap,rt.VirtualHeights[pinIndex]-1)
					end
					y = math.clamp(y,0,math.max(0,rt.VirtualTotalHeight-view))
				end
				resolveY()
				const buffer = math.max(160,math.min(480,view*0.75))
				local first,last
				const measured = {}
				for pass=1,3 do
					first,last = NAmanage.virtRange(rt.VirtualOffsets,rt.VirtualHeights,math.max(0,y-buffer),y+view+buffer)
					local resized = false
					for i=first,last do
						if not valid() then return end
						const entry = history[i]
						if entry and not measured[entry] and (not entry.virtualHeight or entry._naHeightRevision ~= rt.RenderRevision) then
							measured[entry] = true
							const height = NAmanage.NAChat_MeasureEntryHeight(entry)
							if not valid() then return end
							entry.virtualHeight = height
							if height ~= rt.VirtualHeights[i] then resized = true end
						end
					end
					if not resized then break end
					changed = true
					NAmanage.NAChat_BuildVirtualLayout(history)
					if not valid() then return end
					resolveY()
				end
				first,last = NAmanage.virtRange(rt.VirtualOffsets,rt.VirtualHeights,math.max(0,y-buffer),y+view+buffer)
				const wanted = {}
				for i=first,last do if history[i] then wanted[history[i]] = true end end
				const active = rt.VirtualActive
				for entry in active do
					if not wanted[entry] then
						NAmanage.NAChat_ReleaseLabel(entry)
						active[entry] = nil
					end
				end
				local resized = false
				for i=first,last do
					if not valid() then return end
					const entry = history[i]
					if entry then
						active[entry] = true
						NAmanage.NAChat_MakeLabel(entry,rt.VirtualOffsets[i],gen)
						if not valid() then return end
						if entry.virtualHeight ~= rt.VirtualHeights[i] then resized = true end
					end
				end
				if resized then
					changed = true
					NAmanage.NAChat_BuildVirtualLayout(history)
					if not valid() then return end
					resolveY()
				end
				if math.abs(NAmanage.NAChat_GetCanvasY()-startY)>0.5 then
					NAmanage.NAChat_QueueVirtualRefresh(false)
					return
				end
				const owned = {}
				for i=first,last do
					const entry = history[i]
					const frame = entry and entry.frame
					if frame and frame.Parent == chatScroll then
						frame.Position = UDim2.new(0,3,0,rt.VirtualOffsets[i])
						frame.Size = UDim2.new(1,-6,0,rt.VirtualHeights[i])
						owned[frame] = true
					end
				end
				for _,frame in chatScroll:GetChildren() do
					if frame:GetAttribute("NAChatMessageRow")==true and not owned[frame] then frame:Destroy() end
				end
				rt.VirtualSettingCanvas = true
				const size = UDim2.new(0,0,0,rt.VirtualTotalHeight)
				if chatScroll.CanvasSize ~= size then chatScroll.CanvasSize = size end
				if forceBottom or changed then NAmanage.NAChat_SetCanvasY(y) end
				rt.VirtualSettingCanvas = false
				if not valid() then return end
				for frame in owned do frame.Visible = true end
				if resized then NAmanage.NAChat_QueueVirtualRefresh(forceBottom) end
				if NAmanage.CustomScroll and NAmanage.CustomScroll.refreshByTarget then NAmanage.CustomScroll.refreshByTarget(chatScroll) end
			end)
			rt.VirtualRendering = false
			rt.VirtualSettingCanvas = false
			if not ok then
				rt.VirtualLayoutDirty = true
				warn("[NA Chat] Message render failed:",tostring(err))
			end
			if rt.VirtualPending and not rt.VirtualQueued then NAmanage.NAChat_QueueVirtualRefresh(false) end
			return ok
		end

		NAmanage.NAChat_QueueVirtualRefresh = function(forceBottom)
			const rt = NAStuff.NAChatRuntime
			rt.VirtualGeneration += 1
			rt.VirtualPending = true
			if forceBottom then
				rt.VirtualForceBottom = true
				rt.VirtualForceY = NAmanage.NAChat_GetCanvasY()
			end
			if rt.VirtualQueued or rt.VirtualRendering then return end
			rt.VirtualQueued = true
			Defer(function()
				if not chatScroll or not chatScroll.Parent or NAStuff.NAChatRuntime ~= rt then
					rt.VirtualQueued = false
					return
				end
				const bottom = rt.VirtualForceBottom and NAmanage.NAChat_GetCanvasY()>=(rt.VirtualForceY or 0)-1
				rt.VirtualForceBottom = false
				rt.VirtualPending = false
				rt.VirtualLastRefresh = os.clock()
				NAmanage.NAChat_UpdateVirtualized(bottom)
				rt.VirtualQueued = false
				if rt.VirtualPending then NAmanage.NAChat_QueueVirtualRefresh(false) end
			end)
		end

		NAmanage.NAChat_InvalidateVirtualHeights = function()
			NAStuff.NAChatRuntime.RenderRevision += 1
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
			for _, history in conversationHistory do
				for _, entry in history do
					entry.virtualHeight = nil
					entry._naRenderRevision = nil
					entry._naHeightRevision = nil
					entry._naEstimateRevision = nil
				end
			end
		end

		NAmanage.StreamerChatChanged = function()
			if not chatFrame.Parent then return end
			NAmanage.NAChat_InvalidateVirtualHeights()
			NAmanage.NAChat_QueueVirtualRefresh(false)
		end

		local function renderConversation(force)
			local key = NAChat.activeConversation
			local changed = renderedConversation ~= key
			if force or changed then
				clearConversationView()
				renderedConversation = key
				NAStuff.NAChatRuntime.VirtualLayoutDirty = true
				NAStuff.NAChatRuntime.VirtualLayoutHistory = nil
			end
			NAmanage.NAChat_QueueVirtualRefresh(force or changed)
		end

		local function appendConversationMessage(key, text, color, rawMessage, metadata)
			local history = conversationHistory[key]
			if not history then
				history = {}
				conversationHistory[key] = history
			end
			chatMessageOrder += 1
			local entry = type(metadata) == "table" and metadata or {}
			entry.text = text
			entry.color = color
			entry.raw = rawMessage
			entry.order = chatMessageOrder
			entry.timestamp = tonumber(entry.timestamp) or os.time()
			NAmanage.StreamerTrackIdentity(entry)
			history[#history + 1] = entry
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
			if entry.messageId then
				messageEntriesById[tostring(entry.messageId)] = entry
			end
			if #history > MAX_CHAT_HISTORY then
				local removed = table.remove(history, 1)
				if removed then
					if removed.messageId then
						messageEntriesById[tostring(removed.messageId)] = nil
					end
					NAStuff.NAChatRuntime.VirtualActive[removed] = nil
					if removed.frame then
						local messageLabel = removed.frame:FindFirstChild("MessageText")
						if messageLabel then
							rainbowLabels[messageLabel] = nil
						end
						pcall(function() removed.frame:Destroy() end)
						removed.frame = nil
					end
				end
			end
			if key == NAChat.activeConversation and renderedConversation == key then
				local keepBottom = shouldAutoScroll(chatScroll)
				if keepBottom then
					local st = NAChat.scrollSt[chatScroll]
					if st then
						st.locked = false
					end
				end
				NAmanage.NAChat_QueueVirtualRefresh(keepBottom)
			end
			return entry.frame
		end

		local function upsertPublicChatRecord(record)
			if type(record) ~= "table" then
				return nil
			end

			local messageId = tostring(record.messageId or record.message_id or "")
			local messageText = tostring(record.message or "")
			if messageId == "" or messageText == "" then
				return nil
			end

			local senderName = tostring(record.username or "?")
			if NAChat.mutedUsers[Lower(senderName)] then
				return nil
			end

			local senderDisplayName = tostring(record.displayName or record.display_name or "")
			local senderId = tonumber(record.userId or record.user_id)
			local canonicalUsername = tostring(record.authorUsername or record.author_username or senderName)
			local canonicalUserId = tonumber(record.authorUserId or record.author_user_id) or senderId
			local isOwner = canonicalUserId == 11761417 or canonicalUserId == 530829101
			local isNAadmin = record.admin == true or record.isAdmin == true
			local disguised = record.disguised == true
			local showAdminTag = record.showAdminTag
			if showAdminTag == nil then showAdminTag = isOwner or isNAadmin end
			showAdminTag = showAdminTag == true and not disguised
			local rainbow = record.rainbowMessages
			if rainbow == nil then rainbow = isOwner or isNAadmin end
			rainbow = rainbow == true and not disguised
			local chatColor = tostring(record.chatColor or record.chat_color or "78AAFF")
			local chatColor2 = record.chatColor2 or record.chat_color2
			chatColor2 = type(chatColor2) == "string" and chatColor2 ~= "" and tostring(chatColor2) or nil
			local lp = Players.LocalPlayer
			local own = lp and ((canonicalUserId and tonumber(lp.UserId) == canonicalUserId) or Lower(tostring(lp.Name or "")) == Lower(canonicalUsername)) or false
			local existing = messageEntriesById[messageId]

			if existing then
				existing.kind = "chat"
				existing.raw = messageText
				existing.username = senderName
				existing.displayName = senderDisplayName
				existing.userId = senderId
				existing.authorUsername = canonicalUsername
				existing.authorUserId = canonicalUserId
				existing.moderationUsername = canonicalUsername
				existing.isOwner = isOwner
				existing.isAdmin = isNAadmin
				existing.disguised = disguised
				existing.showAdminTag = showAdminTag
				existing.avatarUserId = senderId
				existing.game = record.game
				existing.chatColor = chatColor
				existing.chatColor2 = chatColor2
				existing.reply = type(record.reply) == "table" and record.reply or nil
				existing.edited = record.edited == true
				existing.own = own
				existing.rainbow = rainbow
				existing.useOwnChatColor = own and not rainbow
				existing.timestamp = tonumber(record.timestamp) or existing.timestamp
				refreshChatEntry(existing)
				return existing
			end

			appendConversationMessage("public", nil, rainbow and Color3.fromRGB(255, 255, 255) or colorFromHex(chatColor), messageText, {
				kind = "chat",
				username = senderName,
				displayName = senderDisplayName,
				userId = senderId,
				authorUsername = canonicalUsername,
				authorUserId = canonicalUserId,
				moderationUsername = canonicalUsername,
				isOwner = isOwner,
				isAdmin = isNAadmin,
				disguised = disguised,
				showAdminTag = showAdminTag,
				avatarUserId = senderId,
				game = record.game,
				chatColor = chatColor,
				chatColor2 = chatColor2,
				messageId = messageId,
				reply = type(record.reply) == "table" and record.reply or nil,
				edited = record.edited == true,
				own = own,
				rainbow = rainbow,
				useOwnChatColor = own and not rainbow,
				timestamp = tonumber(record.timestamp),
			})
			return messageEntriesById[messageId]
		end

		local function syncPublicChatHistory(records)
			if type(records) ~= "table" then
				return
			end

			local rerenderPublic = NAChat.activeConversation == "public"
			if rerenderPublic then
				renderedConversation = nil
			end

			for _, record in records do
				upsertPublicChatRecord(record)
			end

			local history = conversationHistory.public or {}
			table.sort(history, function(a, b)
				local at = tonumber(a.timestamp) or 0
				local bt = tonumber(b.timestamp) or 0
				if at == bt then
					return (tonumber(a.order) or 0) < (tonumber(b.order) or 0)
				end
				return at < bt
			end)
			for index, entry in history do
				entry.order = index
			end
			chatMessageOrder = math.max(chatMessageOrder, #history)

			if rerenderPublic then
				renderConversation(true)
			end
		end

		refreshRegularMessageColors = function()
			for _, history in conversationHistory do
				for _, entry in history do
					if (entry.useOwnChatColor or entry.useChatColor) and not entry.rainbow then
						refreshChatEntry(entry)
					end
				end
			end
		end

		NAlib.disconnect("NAChatRainbowMessages")

		local function syncGroupHistory(group)
			if type(group) ~= "table" or not group.id then
				return
			end
			local key = conversationKey(group.id)
			local history = {}
			local lp = Players.LocalPlayer
			for _, entry in group.messages or {} do
				if type(entry) == "table" then
					local sender = tostring(entry.from or "?")
					local displayName = tostring(entry.displayName or "")
					local userId = tonumber(entry.userId)
					local canonicalUserId = tonumber(entry.authorUserId or entry.author_user_id) or userId
					local message = tostring(entry.message or "")
					if message ~= "" then
						local isOwner = canonicalUserId == 11761417 or canonicalUserId == 530829101
						local isAdmin = entry.admin == true
						local disguised = entry.disguised == true
						local showAdminTag = entry.showAdminTag
						if showAdminTag == nil then showAdminTag = isOwner or isAdmin end
						showAdminTag = showAdminTag == true and not disguised
						local rainbow = entry.rainbowMessages
						if rainbow == nil then rainbow = isOwner or isAdmin end
						rainbow = rainbow == true and not disguised
						local own = lp and ((canonicalUserId and tonumber(lp.UserId) == canonicalUserId) or Lower(tostring(lp.Name or "")) == Lower(sender)) or false
						local formatted = formatMessageWithMentions(message)
						if type(formatted) ~= "string" or formatted == "" then
							formatted = escapeChatRichText(message)
						end
						local prefix = showAdminTag and (isOwner and "[OWNER] " or (isAdmin and "[ADMIN] " or "")) or ""
						chatMessageOrder += 1
						history[#history + 1] = {
							text = "<b>"..prefix..escapeChatRichText(formatChatIdentity(displayName, sender)).."</b>: "..formatted,
							color = colorFromHex(entry.chatColor or "78AAFF"),
							avatarUserId = disguised and userId or canonicalUserId,
							disguised = disguised,
							showAdminTag = showAdminTag,
							chatColor = tostring(entry.chatColor or "78AAFF"),
							chatColor2 = type(entry.chatColor2) == "string" and entry.chatColor2 ~= "" and tostring(entry.chatColor2) or nil,
							raw = message,
							order = chatMessageOrder,
							rainbow = rainbow,
							useOwnChatColor = own and not rainbow,
						}
					end
				end
			end
			conversationHistory[key] = history
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
		end


		local function hideChatSettingsPopup()
			if settingsPopup then
				settingsPopup.Visible = false
			end
		end

		local function ensureChatSettingsPopup()
			if settingsPopup and settingsPopup.Parent then
				return settingsPopup
			end
			if not chatFrame then
				return nil
			end
			local popup = InstanceNew("Frame", chatFrame)
			settingsPopup = popup
			popup.Name = "NAChatSettingsPopup"
			popup.AnchorPoint = Vector2.new(1, 0)
			popup.Position = UDim2.new(1, -10, 0, 42)
			popup.Size = UDim2.new(1, -20, 0, 366)
			popup.BackgroundColor3 = CHAT_SURFACE
			popup.BackgroundTransparency = 0.02
			popup.BorderSizePixel = 0
			popup.ZIndex = 280
			popup.Visible = false
			local corner = InstanceNew("UICorner", popup)
			corner.CornerRadius = UDim.new(0, 8)
			ensureChatStroke(popup, CHAT_ACCENT, 0.28)

			local title = InstanceNew("TextLabel", popup)
			title.BackgroundTransparency = 1
			title.Position = UDim2.new(0, 10, 0, 8)
			title.Size = UDim2.new(1, -20, 0, 20)
			title.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			title.TextSize = 13
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.TextColor3 = Color3.fromRGB(238, 239, 250)
			title.Text = "Message appearance"
			title.ZIndex = 281

			local hint = InstanceNew("TextLabel", popup)
			hint.BackgroundTransparency = 1
			hint.Position = UDim2.new(0, 10, 0, 29)
			hint.Size = UDim2.new(1, -20, 0, 30)
			hint.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			hint.TextSize = 11
			hint.TextXAlignment = Enum.TextXAlignment.Left
			hint.TextColor3 = Color3.fromRGB(165, 169, 188)
			hint.TextWrapped = true
			hint.TextYAlignment = Enum.TextYAlignment.Top
			hint.Text = "Choose a solid color or optional gradient. Admin/owner RGB stays unchanged."
			hint.ZIndex = 281

			local function parseColor(value)
				local text = tostring(value or ""):gsub("%s+", "")
				local r, g, b = text:match("^(%d+),(%d+),(%d+)$")
				if r then
					r, g, b = tonumber(r), tonumber(g), tonumber(b)
					if not r or not g or not b or r < 0 or r > 255 or g < 0 or g > 255 or b < 0 or b > 255 then
						return nil
					end
					r, g, b = math.floor(r), math.floor(g), math.floor(b)
					return ("%02X%02X%02X"):format(r, g, b), Color3.fromRGB(r, g, b)
				end
				local hex = text:gsub("#", ""):upper()
				if #hex ~= 6 or not hex:match("^[%x]+$") then
					return nil
				end
				return hex, colorFromHex(hex)
			end

			local input = InstanceNew("TextBox", popup)
			settingsColorInput = input
			input.Position = UDim2.new(0, 10, 0, 65)
			input.Size = UDim2.new(1, -20, 0, 28)
			input.BackgroundColor3 = CHAT_OFF
			input.BackgroundTransparency = 0.02
			input.BorderSizePixel = 0
			input.TextColor3 = Color3.fromRGB(235, 236, 246)
			input.PlaceholderColor3 = Color3.fromRGB(145, 149, 168)
			input.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			input.TextSize = 13
			input.ClearTextOnFocus = false
			input.PlaceholderText = "Primary: #RRGGBB or 0,255,0"
			input.Text = "#"..getSavedChatColorHex()
			input.ZIndex = 281
			local inputCorner = InstanceNew("UICorner", input)
			inputCorner.CornerRadius = UDim.new(0, 6)
			ensureChatStroke(input, Color3.fromRGB(83, 85, 105), 0.45)

			local input2 = InstanceNew("TextBox", popup)
			NAStuff.NAChatRuntime.SettingsColor2Input = input2
			input2.Position = UDim2.new(0, 10, 0, 99)
			input2.Size = UDim2.new(1, -20, 0, 28)
			input2.BackgroundColor3 = CHAT_OFF
			input2.BackgroundTransparency = 0.02
			input2.BorderSizePixel = 0
			input2.TextColor3 = Color3.fromRGB(235, 236, 246)
			input2.PlaceholderColor3 = Color3.fromRGB(145, 149, 168)
			input2.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			input2.TextSize = 13
			input2.ClearTextOnFocus = false
			input2.PlaceholderText = "Gradient end (blank = solid)"
			local saved2 = NAmanage.NAChat_GetSavedColor2Hex()
			input2.Text = saved2 and ("#"..saved2) or ""
			input2.ZIndex = 281
			local input2Corner = InstanceNew("UICorner", input2)
			input2Corner.CornerRadius = UDim.new(0, 6)
			ensureChatStroke(input2, Color3.fromRGB(83, 85, 105), 0.45)

			local preview = InstanceNew("Frame", popup)
			preview.Name = "ColorPreview"
			preview.Position = UDim2.new(0, 10, 0, 135)
			preview.Size = UDim2.new(0, 28, 0, 28)
			preview.BorderSizePixel = 0
			preview.BackgroundColor3 = getSavedChatColor()
			preview.ZIndex = 281
			local previewCorner = InstanceNew("UICorner", preview)
			previewCorner.CornerRadius = UDim.new(0, 6)
			ensureChatStroke(preview, Color3.fromRGB(105, 108, 128), 0.22)

			local previewText = InstanceNew("TextLabel", popup)
			previewText.Name = "ColorPreviewText"
			previewText.BackgroundTransparency = 1
			previewText.Position = UDim2.new(0, 47, 0, 135)
			previewText.Size = UDim2.new(1, -57, 0, 28)
			previewText.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			previewText.TextSize = 12
			previewText.TextXAlignment = Enum.TextXAlignment.Left
			previewText.TextColor3 = Color3.fromRGB(205, 208, 223)
			previewText.ZIndex = 281

			local apply = InstanceNew("TextButton", popup)
			apply.Position = UDim2.new(0, 10, 0, 176)
			apply.Size = UDim2.new(0.5, -15, 0, 28)
			apply.BackgroundColor3 = CHAT_ON
			apply.BorderSizePixel = 0
			apply.TextColor3 = Color3.fromRGB(220, 255, 238)
			apply.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			apply.TextSize = 12
			apply.Text = "Apply"
			apply.ZIndex = 281
			local applyCorner = InstanceNew("UICorner", apply)
			applyCorner.CornerRadius = UDim.new(0, 6)

			local reset = InstanceNew("TextButton", popup)
			reset.AnchorPoint = Vector2.new(1, 0)
			reset.Position = UDim2.new(1, -10, 0, 176)
			reset.Size = UDim2.new(0.5, -15, 0, 28)
			reset.BackgroundColor3 = CHAT_OFF
			reset.BorderSizePixel = 0
			reset.TextColor3 = Color3.fromRGB(220, 222, 235)
			reset.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			reset.TextSize = 12
			reset.Text = "Reset"
			reset.ZIndex = 281
			local resetCorner = InstanceNew("UICorner", reset)
			resetCorner.CornerRadius = UDim.new(0, 6)

			local function makeSettingToggle(name, y, key, defaultValue, onChanged)
				local button = InstanceNew("TextButton", popup)
				button.Name = name:gsub("%s+", "")
				button.Position = UDim2.new(0, 10, 0, y)
				button.Size = UDim2.new(1, -20, 0, 30)
				button.BorderSizePixel = 0
				button.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				button.TextSize = 12
				button.TextXAlignment = Enum.TextXAlignment.Left
				button.ZIndex = 281
				local pad = InstanceNew("UIPadding", button)
				pad.PaddingLeft = UDim.new(0, 10)
				local corner = InstanceNew("UICorner", button)
				corner.CornerRadius = UDim.new(0, 6)
				local function refresh()
					local enabled = NAmanage.NAChat_GetSetting(key, defaultValue) == true
					button.Text = name..(enabled and "  •  On" or "  •  Off")
					button.BackgroundColor3 = enabled and CHAT_ON or CHAT_OFF
					button.TextColor3 = enabled and Color3.fromRGB(220, 255, 238) or Color3.fromRGB(220, 222, 235)
				end
				MouseButtonFix(button, function()
					local enabled = not (NAmanage.NAChat_GetSetting(key, defaultValue) == true)
					NAmanage.NAChat_SetSetting(key, enabled)
					refresh()
					if onChanged then onChanged(enabled) end
				end)
				refresh()
				return button
			end

			makeSettingToggle("Timestamps", 214, "naChatShowTimestamps", false, function()
				NAmanage.NAChat_InvalidateVirtualHeights()
				renderConversation(false)
			end)
			makeSettingToggle("Compact messages", 250, "naChatCompactMessages", false, function()
				NAmanage.NAChat_InvalidateVirtualHeights()
				renderConversation(false)
			end)
			makeSettingToggle("System messages", 286, "naChatShowSystemMessages", true)

			local fontButton = InstanceNew("TextButton", popup)
			fontButton.Position = UDim2.new(0, 10, 0, 322)
			fontButton.Size = UDim2.new(1, -20, 0, 30)
			fontButton.BackgroundColor3 = CHAT_OFF
			fontButton.BorderSizePixel = 0
			fontButton.TextColor3 = Color3.fromRGB(220, 222, 235)
			fontButton.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			fontButton.TextSize = 12
			fontButton.TextXAlignment = Enum.TextXAlignment.Left
			fontButton.ZIndex = 281
			local fontPad = InstanceNew("UIPadding", fontButton)
			fontPad.PaddingLeft = UDim.new(0, 10)
			local fontCorner = InstanceNew("UICorner", fontButton)
			fontCorner.CornerRadius = UDim.new(0, 6)
			local function refreshFontButton()
				fontButton.Text = "Message size  •  "..tostring(NAmanage.NAChat_GetMessageTextSize()).."  (tap to increase)"
			end
			MouseButtonFix(fontButton, function()
				local size = NAmanage.NAChat_GetMessageTextSize() + 1
				if size > 20 then size = 11 end
				NAmanage.NAChat_SetSetting("naChatMessageTextSize", size)
				refreshFontButton()
				NAmanage.NAChat_InvalidateVirtualHeights()
				renderConversation(false)
			end)
			refreshFontButton()

			local function refreshPreview()
				local hex1, color1 = parseColor(input.Text)
				local raw2 = tostring(input2.Text or ""):gsub("%s+", "")
				local hex2, color2
				if raw2 ~= "" then
					hex2, color2 = parseColor(raw2)
				end
				local oldGradient = preview:FindFirstChild("NAChatSettingsGradient")
				if oldGradient then oldGradient:Destroy() end
				if hex1 and color1 and (raw2 == "" or (hex2 and color2)) then
					preview.BackgroundColor3 = color1
					if color2 and hex2 ~= hex1 then
						local gradient = InstanceNew("UIGradient", preview)
						gradient.Name = "NAChatSettingsGradient"
						gradient.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, color1),
							ColorSequenceKeypoint.new(1, color2),
						})
						previewText.Text = "#"..hex1.." → #"..hex2
					else
						previewText.Text = "#"..hex1
					end
					previewText.TextColor3 = Color3.fromRGB(205, 208, 223)
				else
					preview.BackgroundColor3 = CHAT_DANGER
					previewText.Text = "Invalid color"
					previewText.TextColor3 = Color3.fromRGB(255, 190, 198)
				end
			end

			local function saveColors(value1, value2)
				local hex1 = parseColor(value1)
				if not hex1 then
					originalIO.setStatus("NA Chat: invalid primary color", STATUS_COLORS.err)
					refreshPreview()
					return
				end
				local raw2 = tostring(value2 or ""):gsub("%s+", "")
				local hex2 = nil
				if raw2 ~= "" then
					hex2 = parseColor(raw2)
					if not hex2 then
						originalIO.setStatus("NA Chat: invalid gradient color", STATUS_COLORS.err)
						refreshPreview()
						return
					end
					if hex2 == hex1 then
						hex2 = nil
					end
				end
				NAmanage.NAChat_SetSetting("naChatMessageColor", hex1)
				NAmanage.NAChat_SetSetting("naChatMessageColor2", hex2 or "")
				input.Text = "#"..getSavedChatColorHex()
				local saved2 = NAmanage.NAChat_GetSavedColor2Hex()
				input2.Text = saved2 and ("#"..saved2) or ""
				if NAChat.service and type(NAChat.service.SetChatColor) == "function" then
					pcall(NAChat.service.SetChatColor, getSavedChatColorHex(), saved2)
				end
				if refreshRegularMessageColors then
					refreshRegularMessageColors()
				end
				refreshPreview()
				originalIO.setStatus(saved2 and "NA Chat: message gradient saved" or "NA Chat: message color saved", STATUS_COLORS.info)
			end

			input:GetPropertyChangedSignal("Text"):Connect(refreshPreview)
			input2:GetPropertyChangedSignal("Text"):Connect(refreshPreview)
			MouseButtonFix(apply, function()
				saveColors(input.Text, input2.Text)
			end)
			MouseButtonFix(reset, function()
				saveColors("78AAFF", "")
			end)
			refreshPreview()
			return popup
		end

		local function toggleChatSettingsPopup()
			local popup = ensureChatSettingsPopup()
			if not popup then
				return
			end
			popup.Visible = not popup.Visible
			if popup.Visible and settingsColorInput then
				settingsColorInput.Text = "#"..getSavedChatColorHex()
				if NAStuff.NAChatRuntime.SettingsColor2Input then
					local saved2 = NAmanage.NAChat_GetSavedColor2Hex()
					NAStuff.NAChatRuntime.SettingsColor2Input.Text = saved2 and ("#"..saved2) or ""
				end
			end
		end

		local function makeConversationButton(parent, text, selected)
			local button = InstanceNew("TextButton", parent)
			button.Size = UDim2.new(1, -4, 0, 30)
			button.BackgroundColor3 = selected and Color3.fromRGB(72, 54, 126) or CHAT_OFF
			button.BackgroundTransparency = 0.04
			button.TextColor3 = selected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(224, 226, 238)
			button.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
			button.TextSize = 12
			button.TextXAlignment = Enum.TextXAlignment.Left
			button.Text = text
			button.AutoButtonColor = false
			button.ZIndex = (tonumber(parent.ZIndex) or 1) + 1
			local corner = InstanceNew("UICorner", button)
			corner.CornerRadius = UDim.new(0, 7)
			local padding = InstanceNew("UIPadding", button)
			padding.PaddingLeft = UDim.new(0, 10)
			ensureChatStroke(button, selected and CHAT_ACCENT or Color3.fromRGB(83, 85, 105), selected and 0.12 or 0.58)
			return button
		end

		local function updateGroupButton()
			if not NAChat.groupButton then
				return
			end
			if NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
				local group = NAChat.groupRecords[tostring(NAChat.activeGroupId)]
				NAChat.groupButton.Text = "# "..tostring(group.name or "Group")
			else
				NAChat.groupButton.Text = "Public Chat"
			end
		end

		NAChat.refreshGroupPicker = function()
			if not NAChat.groupListFrame then
				return
			end
			for _, child in NAChat.groupListFrame:GetChildren() do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			local publicButton = makeConversationButton(NAChat.groupListFrame, "Public Chat", not NAChat.activeGroupId)
			MouseButtonFix(publicButton, function()
				if NAChat.switchConversation then
					NAChat.switchConversation(nil)
				end
			end)

			local ids = {}
			for id in NAChat.groupRecords do
				Insert(ids, id)
			end
			table.sort(ids, function(a, b)
				return tostring(NAChat.groupRecords[a].name or "") < tostring(NAChat.groupRecords[b].name or "")
			end)
			for _, id in ids do
				local group = NAChat.groupRecords[id]
				local count = type(group.members) == "table" and #group.members or 0
				local label = ("# %s  (%d)"):format(tostring(group.name or "Group"), count)
				local button = makeConversationButton(NAChat.groupListFrame, label, tostring(NAChat.activeGroupId or "") == tostring(id))
				MouseButtonFix(button, function()
					if NAChat.switchConversation then
						NAChat.switchConversation(id)
					end
				end)
			end

			local buttonCount = 1 + #ids
			local listHeight = math.min(112, math.max(30, (buttonCount * 30) + (math.max(0, buttonCount - 1) * 5)))
			NAChat.groupListFrame.Size = UDim2.new(1, -20, 0, listHeight)
			local createY = 36 + listHeight + 6
			if NAChat.groupNameInput then
				NAChat.groupNameInput.Position = UDim2.new(0, 10, 0, createY)
			end
			local createButton = NAChat.groupPopup and NAChat.groupPopup:FindFirstChild("CreateGroup")
			if createButton then
				createButton.Position = UDim2.new(1, -76, 0, createY)
			end
			local inviteY = createY + 40
			if NAChat.groupInviteInput then
				NAChat.groupInviteInput.Position = UDim2.new(0, 10, 0, inviteY)
			end
			if NAChat.groupInviteButton then
				NAChat.groupInviteButton.Position = UDim2.new(1, -76, 0, inviteY)
			end
			local leaveY = inviteY + 40
			if NAChat.groupLeaveButton then
				NAChat.groupLeaveButton.Position = UDim2.new(0, 10, 0, leaveY)
				NAChat.groupLeaveButton.Size = UDim2.new(1, -20, 0, 30)
				NAChat.groupLeaveButton.Text = "Leave group"
			end
			if NAChat.groupPopup then
				local bottomY = NAChat.activeGroupId and (leaveY + 40) or (createY + 40)
				NAChat.groupPopup.Size = UDim2.new(1, -16, 0, bottomY)
			end
			updateGroupButton()
		end

		NAChat.switchConversation = function(groupId)
			local normalized = groupId and tostring(groupId) or nil
			if normalized and not NAChat.groupRecords[normalized] then
				return
			end
			clearComposeMode()
			hideMessageContextMenu()
			hideChatSettingsPopup()
			NAChat.activeGroupId = normalized
			NAChat.activeConversation = conversationKey(normalized)
			NAChat.currentDMTarget = nil
			if inputBox then
				if normalized and NAChat.groupRecords[normalized] then
					inputBox.PlaceholderText = "Message #"..tostring(NAChat.groupRecords[normalized].name or "group").."..."
				else
					inputBox.PlaceholderText = "Send a message (/w name)..."
				end
			end
			if NAChat.groupInviteInput then
				NAChat.groupInviteInput.Visible = normalized ~= nil
			end
			if NAChat.groupInviteButton then
				NAChat.groupInviteButton.Visible = normalized ~= nil
			end
			if NAChat.groupLeaveButton then
				NAChat.groupLeaveButton.Visible = normalized ~= nil
			end
			updateGroupButton()
			if NAChat.groupPopup then
				NAChat.groupPopup.Visible = false
			end
			if NAChat.activeTab ~= "chat" then
				NAChat.activeTab = "chat"
				if chatTab then
					styleChatTab(chatTab, true)
				end
				if usersTab then
					styleChatTab(usersTab, false)
				end
				if adminTab then
					styleChatTab(adminTab, false)
				end
					if chatScroll then chatScroll.Visible = true end
				if usersScroll then usersScroll.Visible = false end
				if adminFrame then adminFrame.Visible = false end
				if usersSearchBox then usersSearchBox.Visible = false end
			end
			renderConversation()
			if NAChat.refreshGroupPicker then
				NAChat.refreshGroupPicker()
			end
		end

		local function removePendingGroupInvite(groupId)
			local id = tostring(groupId or "")
			NAChat.pendingGroupInvites[id] = nil
			for index = #NAChat.pendingGroupInviteOrder, 1, -1 do
				if NAChat.pendingGroupInviteOrder[index] == id then
					table.remove(NAChat.pendingGroupInviteOrder, index)
				end
			end
			if NAChat.activeGroupInviteId == id then
				NAChat.activeGroupInviteId = nil
			end
			if NAChat.refreshGroupInvitePrompt then
				NAChat.refreshGroupInvitePrompt()
			end
		end

		NAChat.refreshGroupInvitePrompt = function()
			if not NAChat.groupInvitePrompt then
				return
			end
			if not NAChat.activeGroupInviteId or not NAChat.pendingGroupInvites[NAChat.activeGroupInviteId] then
				NAChat.activeGroupInviteId = nil
				for _, id in NAChat.pendingGroupInviteOrder do
					if NAChat.pendingGroupInvites[id] then
						NAChat.activeGroupInviteId = id
						break
					end
				end
			end
			local group = NAChat.activeGroupInviteId and NAChat.pendingGroupInvites[NAChat.activeGroupInviteId]
			if not group then
				NAChat.groupInvitePrompt.Visible = false
				return
			end
			NAChat.groupInvitePrompt.Visible = true
			if NAChat.groupInvitePromptTitle then
				NAChat.groupInvitePromptTitle.Text = "Group invitation"
			end
			if NAChat.groupInvitePromptText then
				local owner = tostring(group.owner or "Someone")
				local name = tostring(group.name or "Group")
				NAChat.groupInvitePromptText.Text = ("%s invited you to join #%s. Join this group chat?"):format(owner, name)
			end
		end

		local function buildGroupUi()
			if type(MouseButtonFix) ~= "function" then
				return
			end
			local parent = NAChatToolsBar or NAChatTabs or chatFrame
			if not parent then
				return
			end
			NAChat.groupButton = parent:FindFirstChild("NAChatGroups")
			if not NAChat.groupButton then
				NAChat.groupButton = InstanceNew("TextButton", parent)
				NAChat.groupButton.Name = "NAChatGroups"
				NAChat.groupButton.Size = UDim2.new(0, 88, 0, 30)
				NAChat.groupButton.BackgroundColor3 = CHAT_OFF
				NAChat.groupButton.BackgroundTransparency = 0.04
				NAChat.groupButton.TextColor3 = Color3.fromRGB(224, 226, 238)
				NAChat.groupButton.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				NAChat.groupButton.TextSize = 12
				NAChat.groupButton.Text = "Public Chat"
				NAChat.groupButton.AutoButtonColor = false
				local corner = InstanceNew("UICorner", NAChat.groupButton)
				corner.CornerRadius = UDim.new(0, 7)
				ensureChatStroke(NAChat.groupButton, CHAT_ACCENT, 0.22)
			end

			NAChat.groupPopup = chatFrame:FindFirstChild("NAChatGroupPopup")
			if not NAChat.groupPopup then
				NAChat.groupPopup = InstanceNew("Frame", chatFrame)
				NAChat.groupPopup.Name = "NAChatGroupPopup"
				NAChat.groupPopup.Size = UDim2.new(1, -16, 0, 194)
				NAChat.groupPopup.Position = UDim2.new(0, 8, 0, 82)
				NAChat.groupPopup.BackgroundColor3 = CHAT_SURFACE
				NAChat.groupPopup.BackgroundTransparency = 0.02
				NAChat.groupPopup.Visible = false
				NAChat.groupPopup.ZIndex = 200
				local popupCorner = InstanceNew("UICorner", NAChat.groupPopup)
				popupCorner.CornerRadius = UDim.new(0, 9)
				ensureChatStroke(NAChat.groupPopup, CHAT_ACCENT, 0.08)

				local title = InstanceNew("TextLabel", NAChat.groupPopup)
				title.Size = UDim2.new(1, -20, 0, 24)
				title.Position = UDim2.new(0, 10, 0, 8)
				title.BackgroundTransparency = 1
				title.Text = "Conversations"
				title.TextColor3 = Color3.fromRGB(238, 239, 250)
				title.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				title.TextSize = 14
				title.TextXAlignment = Enum.TextXAlignment.Left
				title.ZIndex = 201

				NAChat.groupListFrame = InstanceNew("ScrollingFrame", NAChat.groupPopup)
				NAChat.groupListFrame.Name = "GroupList"
				NAChat.groupListFrame.Size = UDim2.new(1, -20, 0, 112)
				NAChat.groupListFrame.Position = UDim2.new(0, 10, 0, 36)
				NAChat.groupListFrame.BackgroundTransparency = 1
				NAChat.groupListFrame.BorderSizePixel = 0
				NAChat.groupListFrame.ScrollBarThickness = 4
				NAChat.groupListFrame.ScrollBarImageColor3 = CHAT_ACCENT
				NAChat.groupListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
				NAChat.groupListFrame.ZIndex = 201
				local groupLayout = InstanceNew("UIListLayout", NAChat.groupListFrame)
				groupLayout.Padding = UDim.new(0, 5)
				groupLayout.SortOrder = Enum.SortOrder.LayoutOrder
				groupLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
					NAChat.groupListFrame.CanvasSize = UDim2.new(0, 0, 0, groupLayout.AbsoluteContentSize.Y + 4)
				end)

				NAChat.groupNameInput = InstanceNew("TextBox", NAChat.groupPopup)
				NAChat.groupNameInput.Name = "GroupNameInput"
				NAChat.groupNameInput.Size = UDim2.new(1, -86, 0, 30)
				NAChat.groupNameInput.Position = UDim2.new(0, 10, 0, 154)
				NAChat.groupNameInput.BackgroundColor3 = CHAT_OFF
				NAChat.groupNameInput.BackgroundTransparency = 0.04
				NAChat.groupNameInput.TextColor3 = Color3.fromRGB(232, 234, 244)
				NAChat.groupNameInput.PlaceholderColor3 = Color3.fromRGB(150, 153, 173)
				NAChat.groupNameInput.PlaceholderText = "New group name"
				NAChat.groupNameInput.Text = ""
				NAChat.groupNameInput.TextSize = 12
				NAChat.groupNameInput.ClearTextOnFocus = false
				NAChat.groupNameInput.ZIndex = 201
				local nameCorner = InstanceNew("UICorner", NAChat.groupNameInput)
				nameCorner.CornerRadius = UDim.new(0, 7)
				ensureChatStroke(NAChat.groupNameInput, Color3.fromRGB(83, 85, 105), 0.45)

				local createButton = makeConversationButton(NAChat.groupPopup, "Create", false)
				createButton.Name = "CreateGroup"
				createButton.Size = UDim2.new(0, 66, 0, 30)
				createButton.Position = UDim2.new(1, -76, 0, 154)
				createButton.ZIndex = 202
				MouseButtonFix(createButton, function()
					local name = tostring(NAChat.groupNameInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
					local svc = NAChat.service
					if name == "" then
						return
					end
					if svc and svc.CreateGroup then
						local ok, result = pcall(svc.CreateGroup, name, {})
						if ok and result ~= false then
							NAChat.groupNameInput.Text = ""
						else
							originalIO.setStatus("NA Chat: group creation failed", STATUS_COLORS.err)
						end
					else
						originalIO.setStatus("NA Chat: group support unavailable", STATUS_COLORS.err)
					end
				end)

				NAChat.groupInviteInput = InstanceNew("TextBox", NAChat.groupPopup)
				NAChat.groupInviteInput.Name = "GroupInviteInput"
				NAChat.groupInviteInput.Size = UDim2.new(1, -86, 0, 30)
				NAChat.groupInviteInput.Position = UDim2.new(0, 10, 0, 194)
				NAChat.groupInviteInput.BackgroundColor3 = CHAT_OFF
				NAChat.groupInviteInput.BackgroundTransparency = 0.04
				NAChat.groupInviteInput.TextColor3 = Color3.fromRGB(232, 234, 244)
				NAChat.groupInviteInput.PlaceholderColor3 = Color3.fromRGB(150, 153, 173)
				NAChat.groupInviteInput.PlaceholderText = "Invite username"
				NAChat.groupInviteInput.Text = ""
				NAChat.groupInviteInput.TextSize = 12
				NAChat.groupInviteInput.ClearTextOnFocus = false
				NAChat.groupInviteInput.Visible = false
				NAChat.groupInviteInput.ZIndex = 201
				local inviteCorner = InstanceNew("UICorner", NAChat.groupInviteInput)
				inviteCorner.CornerRadius = UDim.new(0, 7)
				ensureChatStroke(NAChat.groupInviteInput, Color3.fromRGB(83, 85, 105), 0.45)

				NAChat.groupInviteButton = makeConversationButton(NAChat.groupPopup, "Invite", false)
				NAChat.groupInviteButton.Name = "InviteGroup"
				NAChat.groupInviteButton.Size = UDim2.new(0, 66, 0, 30)
				NAChat.groupInviteButton.Position = UDim2.new(1, -76, 0, 194)
				NAChat.groupInviteButton.Visible = false
				NAChat.groupInviteButton.ZIndex = 202
				MouseButtonFix(NAChat.groupInviteButton, function()
					local svc = NAChat.service
					local target = tostring(NAChat.groupInviteInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
					if svc and svc.InviteToGroup and NAChat.activeGroupId and target ~= "" then
						local ok, result = pcall(svc.InviteToGroup, NAChat.activeGroupId, target)
						if ok and result ~= false then
							NAChat.groupInviteInput.Text = ""
						else
							originalIO.setStatus("NA Chat: invite failed", STATUS_COLORS.err)
						end
					end
				end)

				NAChat.groupLeaveButton = makeConversationButton(NAChat.groupPopup, "Leave", false)
				NAChat.groupLeaveButton.Name = "LeaveGroup"
				NAChat.groupLeaveButton.Size = UDim2.new(0, 66, 0, 30)
				NAChat.groupLeaveButton.Position = UDim2.new(1, -76, 0, 234)
				NAChat.groupLeaveButton.Visible = false
				NAChat.groupLeaveButton.ZIndex = 202
				MouseButtonFix(NAChat.groupLeaveButton, function()
					local svc = NAChat.service
					if svc and svc.LeaveGroup and NAChat.activeGroupId then
						local ok, result = pcall(svc.LeaveGroup, NAChat.activeGroupId)
						if not ok or result == false then
							originalIO.setStatus("NA Chat: leave failed", STATUS_COLORS.err)
						end
					end
				end)
			end

			if not NAChat.groupInvitePrompt then
				NAChat.groupInvitePrompt = InstanceNew("Frame", chatFrame)
				NAChat.groupInvitePrompt.Name = "NAChatInvitePrompt"
				NAChat.groupInvitePrompt.Size = UDim2.new(0, 280, 0, 126)
				NAChat.groupInvitePrompt.Position = UDim2.new(1, -288, 0, 82)
				NAChat.groupInvitePrompt.BackgroundColor3 = CHAT_SURFACE
				NAChat.groupInvitePrompt.BackgroundTransparency = 0.02
				NAChat.groupInvitePrompt.Visible = false
				NAChat.groupInvitePrompt.ZIndex = 210
				local promptCorner = InstanceNew("UICorner", NAChat.groupInvitePrompt)
				promptCorner.CornerRadius = UDim.new(0, 9)
				ensureChatStroke(NAChat.groupInvitePrompt, CHAT_ACCENT, 0.08)

				NAChat.groupInvitePromptTitle = InstanceNew("TextLabel", NAChat.groupInvitePrompt)
				NAChat.groupInvitePromptTitle.Size = UDim2.new(1, -20, 0, 22)
				NAChat.groupInvitePromptTitle.Position = UDim2.new(0, 10, 0, 8)
				NAChat.groupInvitePromptTitle.BackgroundTransparency = 1
				NAChat.groupInvitePromptTitle.TextColor3 = Color3.fromRGB(238, 239, 250)
				NAChat.groupInvitePromptTitle.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
				NAChat.groupInvitePromptTitle.TextSize = 14
				NAChat.groupInvitePromptTitle.TextXAlignment = Enum.TextXAlignment.Left
				NAChat.groupInvitePromptTitle.ZIndex = 211

				NAChat.groupInvitePromptText = InstanceNew("TextLabel", NAChat.groupInvitePrompt)
				NAChat.groupInvitePromptText.Size = UDim2.new(1, -20, 0, 48)
				NAChat.groupInvitePromptText.Position = UDim2.new(0, 10, 0, 34)
				NAChat.groupInvitePromptText.BackgroundTransparency = 1
				NAChat.groupInvitePromptText.TextColor3 = Color3.fromRGB(205, 208, 224)
				NAChat.groupInvitePromptText.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
				NAChat.groupInvitePromptText.TextSize = 12
				NAChat.groupInvitePromptText.TextWrapped = true
				NAChat.groupInvitePromptText.TextXAlignment = Enum.TextXAlignment.Left
				NAChat.groupInvitePromptText.TextYAlignment = Enum.TextYAlignment.Top
				NAChat.groupInvitePromptText.ZIndex = 211

				NAChat.groupInviteDeclineButton = makeConversationButton(NAChat.groupInvitePrompt, "Decline", false)
				NAChat.groupInviteDeclineButton.Name = "DeclineGroupInvite"
				NAChat.groupInviteDeclineButton.Size = UDim2.new(0, 112, 0, 28)
				NAChat.groupInviteDeclineButton.Position = UDim2.new(1, -122, 1, -38)
				NAChat.groupInviteDeclineButton.TextXAlignment = Enum.TextXAlignment.Center
				NAChat.groupInviteDeclineButton.ZIndex = 212
				MouseButtonFix(NAChat.groupInviteDeclineButton, function()
					local id = NAChat.activeGroupInviteId
					local svc = NAChat.service
					if not id or not svc or not svc.DeclineGroupInvite then
						return
					end
					local ok, result = pcall(svc.DeclineGroupInvite, id)
					if ok and result ~= false then
						removePendingGroupInvite(id)
					else
						originalIO.setStatus("NA Chat: invite decline failed", STATUS_COLORS.err)
					end
				end)

				NAChat.groupInviteAcceptButton = makeConversationButton(NAChat.groupInvitePrompt, "Accept", true)
				NAChat.groupInviteAcceptButton.Name = "AcceptGroupInvite"
				NAChat.groupInviteAcceptButton.Size = UDim2.new(0, 112, 0, 28)
				NAChat.groupInviteAcceptButton.Position = UDim2.new(0, 10, 1, -38)
				NAChat.groupInviteAcceptButton.TextXAlignment = Enum.TextXAlignment.Center
				NAChat.groupInviteAcceptButton.ZIndex = 212
				MouseButtonFix(NAChat.groupInviteAcceptButton, function()
					local id = NAChat.activeGroupInviteId
					local svc = NAChat.service
					if not id or not svc or not svc.AcceptGroupInvite then
						return
					end
					local ok, result = pcall(svc.AcceptGroupInvite, id)
					if ok and result ~= false then
						removePendingGroupInvite(id)
					else
						originalIO.setStatus("NA Chat: invite accept failed", STATUS_COLORS.err)
					end
				end)
			end

			updateGroupButton()
			NAChat.refreshGroupInvitePrompt()
			NAChat.refreshGroupPicker()
			MouseButtonFix(NAChat.groupButton, function()
				if NAChat.groupPopup then
					NAChat.groupPopup.Visible = not NAChat.groupPopup.Visible
					if NAChat.groupPopup.Visible then
						NAChat.refreshGroupPicker()
					end
				end
			end)
		end

		buildGroupUi()

		local function buildServerSet(list)
			local set = {}
			local reliable = false
			if type(list) ~= "table" then
				return set, reliable
			end

			local lp = Players.LocalPlayer
			local myJob = tostring(game.JobId or "")
			local myPlace = game.PlaceId

			for _, info in list do
				if type(info) == "table" then
					local uid = tonumber(info.userId)
					local pid = tonumber(info.placeId)
					local jid = tostring(info.jobId or "")
					local name = getVerifiedUsername(uid, tostring(info.username or "Unknown"))
					if pid and jid ~= "" then
						reliable = true
					end

					if uid and pid == myPlace and jid ~= "" and jid == myJob then
						if not (lp and uid == lp.UserId) then
							set[uid] = name
						end
					end
				end
			end

			return set, reliable
		end

		local function updateServerJoinState(newSet, reliable)
			if not reliable then
				return
			end

			local now = os.clock()
			if not NAChat.serverUsersInit then
				NAChat.serverUsers = newSet
				NAChat.serverUsersInit = true
				for uid in newSet do
					NAChat.serverJoinNoticeAt[uid] = now
				end
				return
			end

			for uid, name in newSet do
				NAChat.serverUserMissingAt[uid] = nil
				if not NAChat.serverUsers[uid] and (not NAChat.serverJoinNoticeAt[uid] or now - NAChat.serverJoinNoticeAt[uid] >= 30) then
					NAChat.serverJoinNoticeAt[uid] = now
					if DoNotif then
						DoNotif(("NA Chat: %s joined your server."):format(name), 5)
					else
						appendConversationMessage("public", ("[NA Chat] %s joined your server."):format(name), STATUS_COLORS.info, name)
					end
				end
				NAChat.serverUsers[uid] = name
			end

			for uid in NAChat.serverUsers do
				if not newSet[uid] then
					local missingAt = NAChat.serverUserMissingAt[uid] or now
					NAChat.serverUserMissingAt[uid] = missingAt
					if now - missingAt >= 15 then
						NAChat.serverUsers[uid] = nil
						NAChat.serverUserMissingAt[uid] = nil
					end
				end
			end
		end

		local function makeUserSignature(list)
			if type(list) ~= "table" then
				return ""
			end
			local tmp = {}
			for _, info in list do
				if type(info) == "table" then
					local uid = tonumber(info.userId) or 0
					local uname = tostring(info.username or "")
					local hiddenFlag = (info.hidden == true) and 1 or 0
					local activityFlag = ((info.activityHidden == true) or (info.activity_hidden == true)) and 1 or 0
					local pid = tonumber(info.placeId) or 0
					local jid = tostring(info.jobId or "")
					local adminFlag = (info.admin == true) and 1 or 0
					local gameStr = tostring(info.game or "")
					local executorStr = tostring(info.executor or "")
					local executorVersionStr = tostring(info.executorVersion or info.executor_version or "")
					local deviceStr = tostring(info.device or "")
					tmp[#tmp+1] = uid.."|"..uname.."|"..hiddenFlag.."|"..activityFlag.."|"..pid.."|"..jid.."|"..adminFlag.."|"..gameStr.."|"..executorStr.."|"..executorVersionStr.."|"..deviceStr
				end
			end
			table.sort(tmp)
			return Concat(tmp, ";")
		end

		local function requestUsersList()
			if isChatUiSuppressed() or not NAChat.service or NAChat.usersFetchInFlight then
				return
			end

			local svc = NAChat.service
			NAChat.usersFetchInFlight = true

			local ok, res = false, nil
			if NAChat.serverIsAdmin and svc.GetUsersAdmin then
				ok, res = pcall(svc.GetUsersAdmin)
			elseif svc.GetUsers then
				ok, res = pcall(svc.GetUsers)
			else
				NAChat.usersFetchInFlight = false
				return
			end

			if not ok or res == false then
				NAChat.usersFetchInFlight = false
			end
		end

		NAmanage.NAChat_RenderUsersList = function(list)
			if not usersScroll then
				return
			end

			for _, spacerName in {"NAChatVirtualTop", "NAChatVirtualBottom"} do
				local spacer = usersScroll:FindFirstChild(spacerName)
				if spacer then
					spacer:Destroy()
				end
			end

			local hiddenNotice = usersScroll:FindFirstChild("NAChatHiddenNotice")
			if hiddenNotice and hiddenNotice:IsA("Frame") then
				hiddenNotice:Destroy()
			end

			NAmanage.SetAttr(usersScroll, "NAManualCanvasSize", true)
			usersScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
			if usersLayout and usersLayout.Parent == usersScroll then usersLayout.Parent = nil end
			NAChat.usersUpdateGeneration += 1
			local myGeneration = NAChat.usersUpdateGeneration

			if isChatUiSuppressed() then
				NAChat.usersViewCache.dirty = true
				NAChat.usersViewCache.source = nil
				for _, v in usersScroll:GetChildren() do
					if v:IsA("Frame") then
						v:Destroy()
					end
				end
				NAChat.userFrames = {}
				NAChat.userFrameState = {}
				NAChat.usersViewCache.canvasHeight = 40
				const canvas = UDim2.new(0, 0, 0, 40)
				if usersScroll.CanvasSize ~= canvas then usersScroll.CanvasSize = canvas end
				NAmanage.SetLogicalCanvasPosition(usersScroll, 0, 0)

				local fr = InstanceNew("Frame", usersScroll)
				fr.ClipsDescendants = true
				fr.Name = "NAChatHiddenNotice"
				fr:SetAttribute("NAChatHiddenNotice", true)
				fr.BackgroundTransparency = 1
				fr.Size = UDim2.new(1, -6, 0, 40)
				local lbl = InstanceNew("TextLabel", fr)
				lbl.BackgroundTransparency = 1
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.Text = "Hidden mode - user list disabled"
				lbl.TextColor3 = Color3.fromRGB(200, 200, 210)
				lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
				lbl.TextSize = 14
				lbl.TextWrapped = true
				return
			end

			if type(list) ~= "table" then
				return
			end

			local cacheNeedsRebuild = NAChat.usersViewCache.dirty
				or NAChat.usersViewCache.source ~= list
				or NAChat.usersViewCache.search ~= NAChat.userSearchTerm
			if cacheNeedsRebuild then
				local rows = {}
				local present = {}
				local filteredSeen = {}
				for _, info in list do
					if NAChat.usersUpdateGeneration ~= myGeneration then return end
					local serverUsername = (type(info) == "table" and info.username) or tostring(info)
					local userId = type(info) == "table" and tonumber(info.userId) or nil
					local displayName = type(info) == "table" and tostring(info.displayName or "") or ""
					local fallbackUsername = tostring(serverUsername or "")
					local verifiedUsername = getVerifiedUsernameCached(userId)
					if NAChat.usersUpdateGeneration ~= myGeneration then return end
					local canonicalUsername = verifiedUsername or fallbackUsername
					local gameStatus = type(info) == "table" and tostring(info.game or "") or ""
					local executorName = type(info) == "table" and tostring(info.executor or "") or ""
					local executorVersion = type(info) == "table" and tostring(info.executorVersion or info.executor_version or "") or ""
					local deviceType = type(info) == "table" and Lower(tostring(info.device or "")) or ""
					local keyBase = Lower(tostring(canonicalUsername or ""))
					local uidKey = userId and ("id:"..tostring(userId)) or ("n:"..keyBase)
					if not filteredSeen[uidKey] then
						filteredSeen[uidKey] = true
						present[uidKey] = true
						local matchesSearch = true
						if NAChat.userSearchTerm ~= "" then
							local haystack = Lower(tostring(canonicalUsername or "").." "..displayName.." "..fallbackUsername.." "..gameStatus.." "..executorName.." "..executorVersion.." "..deviceType)
							matchesSearch = Find(haystack, NAChat.userSearchTerm, 1, true) ~= nil
						end
						if matchesSearch then
							rows[#rows + 1] = {
								info = info,
								serverUsername = serverUsername,
								userId = userId,
								displayName = displayName,
								fallbackUsername = fallbackUsername,
								verifiedUsername = verifiedUsername,
								canonicalUsername = canonicalUsername,
								gameStatus = gameStatus,
								executorName = executorName,
								executorVersion = executorVersion,
								deviceType = deviceType,
								keyBase = keyBase,
								uidKey = uidKey,
							}
						end
					end
				end
				NAChat.usersViewCache.source = list
				NAChat.usersViewCache.search = NAChat.userSearchTerm
				NAChat.usersViewCache.rows = rows
				NAChat.usersViewCache.present = present
				NAChat.usersViewCache.dirty = false
			end
			local filteredRows = NAChat.usersViewCache.rows
			local presentKeys = NAChat.usersViewCache.present
			local filteredTotal = #filteredRows

			local rowHeight = 64
			local viewportHeight = math.max(1, usersScroll.AbsoluteSize.Y)
			if NAmanage and type(NAmanage.GetLogicalWindowSize) == "function" then
				local okLogical, logicalSize = pcall(NAmanage.GetLogicalWindowSize, usersScroll)
				if okLogical and logicalSize and tonumber(logicalSize.Y) then
					viewportHeight = math.max(1, tonumber(logicalSize.Y))
				end
			end
			local rowGap = 0
			if usersLayout then
				pcall(function()
					const padding = usersLayout.Padding
					rowGap = math.max(0, math.floor((padding.Offset + padding.Scale * viewportHeight) + 0.5))
				end)
			end
			local rowPitch = math.max(1, rowHeight + rowGap)
			local totalHeight = filteredTotal > 0 and (filteredTotal * rowHeight + math.max(0, filteredTotal - 1) * rowGap) or 0
			local canvasChanged = tonumber(NAChat.usersViewCache.canvasHeight) ~= totalHeight
			if canvasChanged then
				NAChat.usersViewCache.canvasHeight = totalHeight
				usersScroll.CanvasSize = UDim2.new(0, 0, 0, totalHeight)
			end

			local logicalPos = NAmanage and NAmanage.GetLogicalCanvasPosition and NAmanage.GetLogicalCanvasPosition(usersScroll) or usersScroll.CanvasPosition
			local currentY = math.clamp(tonumber(logicalPos and logicalPos.Y) or 0, 0, math.max(0, totalHeight - viewportHeight))

			local bufferRows = 5
			local virtualFirst = filteredTotal > 0 and math.max(1, math.floor(currentY / rowPitch) + 1 - bufferRows) or 1
			local virtualLast = filteredTotal > 0 and math.min(filteredTotal, math.ceil((currentY + viewportHeight) / rowPitch) + bufferRows) or 0

			local alive = {}

			for matchOrdinal=virtualFirst,virtualLast do
				const row=filteredRows[matchOrdinal]
				if row then alive[row.uidKey]=true end
			end
			for key,fr in NAChat.userFrames do
				if not alive[key] then
					if fr then fr:Destroy() end
					NAChat.userFrames[key],NAChat.userFrameState[key]=nil,nil
				end
			end

			for matchOrdinal = virtualFirst, virtualLast do
				if NAChat.usersUpdateGeneration ~= myGeneration then return end
				local row = filteredRows[matchOrdinal]
				if not row then
					continue
				end
				local info = row.info
				local serverUsername = row.serverUsername
				local userId = row.userId
				local displayName = row.displayName
				local fallbackUsername = row.fallbackUsername
				local verifiedUsername = row.verifiedUsername
				local canonicalUsername = row.canonicalUsername
				local gameStatus = row.gameStatus
				local executorName = row.executorName
				local executorVersion = row.executorVersion
				local deviceType = row.deviceType
				local keyBase = row.keyBase
				local uidKey = row.uidKey
				local isAdmin = type(info) == "table" and (info.admin == true) or false
				local showAdminTag = type(info) ~= "table" or info.showAdminTag ~= false
				local placeId = type(info) == "table" and info.placeId or nil
				local jobId = type(info) == "table" and info.jobId or nil
				local isHiddenUser = type(info) == "table" and (info.hidden == true) or false
				local activityHidden = type(info) == "table" and ((info.activityHidden == true) or (info.activity_hidden == true)) or false

				alive[uidKey] = true
				local rowY = (matchOrdinal - 1) * rowPitch
				if not verifiedUsername and userId and fallbackUsername == "" then
					fetchVerifiedUsernameAsync(userId)
				end

				local pidNum = tonumber(placeId)
				local jobStr = tostring(jobId or "")
				local canJoin = (pidNum ~= nil and pidNum > 0) and jobStr ~= ""
				local isSelf = userId and Players.LocalPlayer and (userId == Players.LocalPlayer.UserId)
				local rowSignature = table.concat({
					tostring(canonicalUsername or ""),
					tostring(displayName or ""),
					tostring(isAdmin),
					tostring(showAdminTag),
					tostring(gameStatus or ""),
					tostring(executorName or ""),
					tostring(executorVersion or ""),
					tostring(deviceType or ""),
					tostring(placeId or ""),
					jobStr,
					tostring(isHiddenUser),
					tostring(activityHidden),
					tostring(canJoin and not isSelf),
				}, "\0")

				local fr = NAChat.userFrames[uidKey]
				if fr and fr.Parent and NAChat.userFrameState[uidKey] == rowSignature then
					fr.Position = UDim2.new(0, 3, 0, rowY)
					NAmanage.NAChat_SetSurface(fr,0.03)
					for _,name in {"JoinButton","DMButton"} do
						const button=fr:FindFirstChild(name)
						if button then NAmanage.NAChat_SetSurface(button,0.04) end
					end
					fr.Visible=true
					continue
				end

				if not (fr and fr.Parent) then
					if fr then fr:Destroy() end
					fr = InstanceNew("Frame")
					fr.Visible = false
					fr.ClipsDescendants = true
					NAChat.userFrames[uidKey] = fr
					local cr = InstanceNew("UICorner", fr)
					cr.CornerRadius = UDim.new(0, 9)
					ensureChatStroke(fr, Color3.fromRGB(72, 75, 99), 0.58)
					local avatar = InstanceNew("ImageLabel", fr)
					avatar.Name = "Avatar"
					avatar.BackgroundTransparency = 1
					avatar.Size = UDim2.new(0, 38, 0, 38)
					avatar.Position = UDim2.new(0, 8, 0.5, -19)
					avatar.Image = ""
					local avatarCorner = InstanceNew("UICorner", avatar)
					avatarCorner.CornerRadius = UDim.new(1, 0)
					ensureChatStroke(avatar, CHAT_ACCENT, 0.35)
					local nameLbl = InstanceNew("TextLabel", fr)
					nameLbl.Name = "NameLabel"
					nameLbl.BackgroundTransparency = 1
					nameLbl.Size = UDim2.new(1, -190, 0, 18)
					nameLbl.Position = UDim2.new(0, 58, 0, 5)
					nameLbl.TextXAlignment = Enum.TextXAlignment.Left
					nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
					nameLbl.AutoLocalize = false
					nameLbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					nameLbl.TextSize = 14
					local gameLbl = InstanceNew("TextLabel", fr)
					gameLbl.Name = "GameLabel"
					gameLbl.BackgroundTransparency = 1
					gameLbl.Size = UDim2.new(1, -190, 0, 16)
					gameLbl.Position = UDim2.new(0, 58, 0, 24)
					gameLbl.TextXAlignment = Enum.TextXAlignment.Left
					gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
					gameLbl.AutoLocalize = false
					gameLbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					gameLbl.TextSize = 12
					local execLbl = InstanceNew("TextLabel", fr)
					execLbl.Name = "ExecutorLabel"
					execLbl.BackgroundTransparency = 1
					execLbl.Size = UDim2.new(1, -190, 0, 15)
					execLbl.Position = UDim2.new(0, 58, 0, 42)
					execLbl.TextXAlignment = Enum.TextXAlignment.Left
					execLbl.TextTruncate = Enum.TextTruncate.AtEnd
					execLbl.AutoLocalize = false
					execLbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					execLbl.TextSize = 11
				end
				fr.Name = keyBase
				fr.Visible = false
				fr:SetAttribute("NAChatUserId", userId)
				fr.BackgroundColor3 = CHAT_SURFACE
				fr.Size = UDim2.new(1, -6, 0, rowHeight)
				fr.Position = UDim2.new(0, 3, 0, rowY)
				NAmanage.NAChat_SetSurface(fr,0.03)

				local avatar = fr:FindFirstChild("Avatar")
				local nameLbl = fr:FindFirstChild("NameLabel")
				local gameLbl = fr:FindFirstChild("GameLabel")
				local execLbl = fr:FindFirstChild("ExecutorLabel")

				if avatar and userId and (avatar.Image == nil or avatar.Image == "") then
					avatar.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(userId)
				end

				local isOwner = userId == 11761417 or userId == 530829101

				if nameLbl then
					local prefix = ""
					if isHiddenUser then
						prefix = prefix.."[HIDDEN] "
					end
					if showAdminTag then
						if isOwner then
							prefix = prefix.."[OWNER] "
						elseif isAdmin then
							prefix = prefix.."[ADMIN] "
						end
					end

					nameLbl.TextColor3 = (showAdminTag and (isAdmin or isOwner)) and Color3.fromRGB(255, 214, 126) or Color3.fromRGB(235, 236, 246)
					if isHiddenUser then
						nameLbl.TextColor3 = Color3.fromRGB(200, 200, 210)
					end
					local display = tostring(canonicalUsername or "")
					if displayName ~= "" and canonicalUsername ~= "" and displayName ~= canonicalUsername then
						display = ("%s (@%s)"):format(displayName, canonicalUsername)
					end
					local deviceIcon = ""
					if deviceType == "mobile" then
						deviceIcon = "📱 "
					elseif deviceType == "desktop" then
						deviceIcon = "💻 "
					elseif deviceType == "console" then
						deviceIcon = "🎮 "
					end
					nameLbl.Text = deviceIcon..prefix..display
				end

				if gameLbl then
					gameLbl.TextColor3 = Color3.fromRGB(156, 160, 181)
					local line = (gameStatus ~= "" and gameStatus) or "Game: Unknown"
					if activityHidden then
						line = line.." (activity hidden)"
					end
					if isHiddenUser then
						line = line.." (invisible)"
					end
					gameLbl.Text = line
				end

				if execLbl then
					execLbl.TextColor3 = Color3.fromRGB(132, 137, 160)
					local execLine = tostring(executorName or "")
					if execLine == "" then
						execLine = "Unknown executor"
					end
					if tostring(executorVersion or "") ~= "" then
						execLine = execLine.."  •  "..tostring(executorVersion)
					end
					execLbl.Text = execLine
				end

				local joinBtn = fr:FindFirstChild("JoinButton")
				if not canJoin or isSelf then
					if joinBtn then
						joinBtn:Destroy()
						joinBtn = nil
					end
				else
					if not joinBtn then
						joinBtn = InstanceNew("TextButton", fr)
						joinBtn.Name = "JoinButton"
						joinBtn.Size = UDim2.new(0, 76, 0, 26)
						joinBtn.Position = UDim2.new(1, -82, 0.5, -13)
						joinBtn.BackgroundColor3 = CHAT_ON
						joinBtn.BackgroundTransparency = 0.04
						joinBtn.TextColor3 = Color3.fromRGB(220, 255, 238)
						joinBtn.AutoButtonColor = false
						joinBtn.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						joinBtn.TextSize = 13
						joinBtn.Text = "Join"
						local jbCorner = InstanceNew("UICorner", joinBtn)
						jbCorner.CornerRadius = UDim.new(0, 7)
						ensureChatStroke(joinBtn, Color3.fromRGB(89, 210, 151), 0.22)
						MouseButtonFix(joinBtn, function()
							local pid = tonumber(joinBtn:GetAttribute("NAChatPlaceId"))
							local jid = tostring(joinBtn:GetAttribute("NAChatJobId") or "")
							local targetName = tostring(joinBtn:GetAttribute("NAChatTargetName") or "user")
							if not (pid and pid > 0 and jid ~= "") then
								if DoNotif then
									DoNotif("Join data is unavailable for "..targetName, 3)
								end
								return
							end
							local lp = Players.LocalPlayer
							local teleportService = (Services and Services.TeleportService) or (SafeGetService and SafeGetService("TeleportService"))
							if not (lp and teleportService) then
								if DoNotif then
									DoNotif("TeleportService unavailable", 3)
								end
								return
							end
							if tonumber(game.PlaceId) == pid and tostring(game.JobId) == jid then
								if DoNotif then
									DoNotif("You are already in "..targetName.."'s server", 3)
								end
								return
							end
							local ok, err = pcall(function()
								teleportService:TeleportToPlaceInstance(pid, jid, lp)
							end)
							if not ok and DoNotif then
								DoNotif("Failed to join "..targetName..": "..tostring(err), 4)
							end
						end)
					end
					joinBtn:SetAttribute("NAChatPlaceId", pidNum)
					joinBtn:SetAttribute("NAChatJobId", jobStr)
					joinBtn:SetAttribute("NAChatTargetName", tostring(canonicalUsername or "user"))
				end

				local hasJoin = joinBtn ~= nil

				local dmBtn = fr:FindFirstChild("DMButton")
				if isSelf then
					if dmBtn then
						dmBtn:Destroy()
					end
				else
					if not dmBtn then
						dmBtn = InstanceNew("TextButton", fr)
						dmBtn.Name = "DMButton"
						dmBtn.Size = UDim2.new(0, 58, 0, 26)
						dmBtn.Position = UDim2.new(1, -148, 0.5, -13)
						dmBtn.BackgroundColor3 = Color3.fromRGB(63, 55, 108)
						dmBtn.BackgroundTransparency = 0.04
						dmBtn.TextColor3 = Color3.fromRGB(236, 230, 255)
						dmBtn.AutoButtonColor = false
						dmBtn.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						dmBtn.TextSize = 13
						dmBtn.Text = "DM"
						local dmCorner = InstanceNew("UICorner", dmBtn)
						dmCorner.CornerRadius = UDim.new(0, 7)
						ensureChatStroke(dmBtn, CHAT_ACCENT, 0.22)
						MouseButtonFix(dmBtn, function()
							local uname = tostring(dmBtn:GetAttribute("NAChatTargetName") or "")
							if uname == "" then
								return
							end
							if NAChat.currentDMTarget == uname then
								NAChat.clearDMTarget("NA Chat: DM cleared")
							else
								clearComposeMode()
								NAChat.currentDMTarget = uname
								if inputBox then
									inputBox.PlaceholderText = ("DM to %s..."):format(uname)
								end
								originalIO.setStatus(("NA Chat: DM -> %s"):format(uname), STATUS_COLORS.blue)
							end
						end)
					end
					dmBtn:SetAttribute("NAChatTargetName", tostring(canonicalUsername or ""))
					if hasJoin then
						dmBtn.Position = UDim2.new(1, -148, 0.5, -13)
					else
						dmBtn.Position = UDim2.new(1, -64, 0.5, -13)
					end
				end

				if NAChat.usersUpdateGeneration ~= myGeneration then return end
				NAmanage.NAChat_SetSurface(fr,0.03)
				for _,name in {"JoinButton","DMButton"} do
					const button=fr:FindFirstChild(name)
					if button then NAmanage.NAChat_SetSurface(button,0.04) end
				end
				NAChat.userFrameState[uidKey]=rowSignature
				if fr.Parent ~= usersScroll then fr.Parent=usersScroll end
				fr.Visible=true
			end

			if NAChat.usersUpdateGeneration ~= myGeneration then
				return
			end

			for key, fr in NAChat.userFrames do
				if not presentKeys[key] or not (fr and fr.Parent) then
					if fr and fr.Parent then
						fr:Destroy()
					end
					NAChat.userFrames[key] = nil
					NAChat.userFrameState[key] = nil
				elseif not alive[key] then
					fr:Destroy()
					NAChat.userFrames[key] = nil
					NAChat.userFrameState[key] = nil
				end
			end
			if canvasChanged and NAmanage.CustomScroll and NAmanage.CustomScroll.refreshByTarget then
				NAmanage.CustomScroll.refreshByTarget(usersScroll)
			end

		end

		updateUsersList = function(list)
			if NAChat.usersViewCache.rendering then
				NAChat.usersUpdateGeneration += 1
				NAChat.usersViewCache.pendingList = list
				return
			end
			NAChat.usersViewCache.rendering = true
			const ok,err = pcall(NAmanage.NAChat_RenderUsersList,list)
			NAChat.usersViewCache.rendering = false
			if not ok then warn("[NA Chat] User render failed:",tostring(err)) end
			const pending = NAChat.usersViewCache.pendingList
			NAChat.usersViewCache.pendingList = nil
			if pending then
				Defer(function() updateUsersList(pending) end)
			elseif NAChat.usersViewCache.pending and not NAChat.queuedUsersRefresh and not NAChat.usersViewportQueued then
				queueUsersViewportRefresh()
			end
		end

		originalIO.setHiddenState = function(newHidden, skipRemote)
			NAChat.isHidden = newHidden
			local freezeUI = isChatUiSuppressed()
			if NAmanage and type(NAmanage.NASettingsSet) == "function" then
				pcall(NAmanage.NASettingsSet, "naChatHidden", newHidden)
			end
			if visibilityBtn then
				styleChatToggle(visibilityBtn, not newHidden, "Visibility  •  Visible", "Visibility  •  Hidden")
			end
			if inputBox then
				inputBox.TextEditable = not freezeUI
				inputBox.TextTransparency = freezeUI and 0.5 or 0
			end
			if usersSearchBox then
				usersSearchBox.TextEditable = not freezeUI
				usersSearchBox.TextTransparency = freezeUI and 0.5 or 0
				if freezeUI then
					usersSearchBox.Text = ""
					NAChat.userSearchTerm = ""
				end
			end
			if sendBtn then
				sendBtn.AutoButtonColor = not freezeUI
				sendBtn.TextTransparency = freezeUI and 0.5 or 0
			end
			if freezeUI then
				updateUsersList({})
			elseif NAChat.activeTab == "users" then
				requestUsersList()
			end
			if not newHidden and usersScroll then
				for _, child in usersScroll:GetChildren() do
					if child:IsA("Frame") and child:GetAttribute("NAChatHiddenNotice") == true then
						child:Destroy()
					end
				end
			end
			if not skipRemote and NAChat.service and NAChat.service.SetHidden then
				NAChat.service.SetHidden(newHidden)
			end
			refreshStatus()
		end

		local function switchTab(tab)
			NAChat.activeTab = tab
			hideMessageContextMenu()
			hideChatSettingsPopup()

			styleChatTab(chatTab, tab == "chat")
			styleChatTab(usersTab, tab == "users")
			styleChatTab(adminTab, tab == "admin")
			styleChatTab(settingsBtn, false)
			styleChatToggle(dmNotifBtn, isDmNotifyEnabled(), "DM Notifications  •  On", "DM Notifications  •  Off")
			local activityEnabled = true
			if type(_G.NAChatGameActivityEnabled) == "function" then
				local okActivity, savedActivity = pcall(_G.NAChatGameActivityEnabled)
				if okActivity and type(savedActivity) == "boolean" then
					activityEnabled = savedActivity
				end
			end
			styleChatToggle(gameActivityBtn, activityEnabled, "Activity  •  On", "Activity  •  Off")
			refreshDisconnectButton()

			if chatScroll then
				chatScroll.Visible = (tab == "chat")
			end
			if usersScroll then
				usersScroll.Visible = (tab == "users")
			end
			if adminFrame then
				adminFrame.Visible = (tab == "admin")
			end
			if NAChat.groupButton then
				NAChat.groupButton.Visible = (tab == "chat")
			end
			if NAChat.groupPopup and tab ~= "chat" then
				NAChat.groupPopup.Visible = false
			end

			if usersSearchBox then
				usersSearchBox.Visible = (tab == "users") and not isChatUiSuppressed()
			end
			if NAmanage and NAmanage.NAChatMessagesScroll and NAmanage.NAChatMessagesScroll.scheduleRefresh then
				NAmanage.NAChatMessagesScroll.scheduleRefresh()
			end
			if NAmanage and NAmanage.NAChatUsersScroll and NAmanage.NAChatUsersScroll.scheduleRefresh then
				NAmanage.NAChatUsersScroll.scheduleRefresh()
			end

			if tab == "users" then
				if isChatUiSuppressed() then
					updateUsersList({})
				else
					if type(NAChat.users) == "table" and #NAChat.users > 0 then
						updateUsersList(NAChat.users)
					end
					requestUsersList()
				end
			end

			if tab == "chat" then
				renderConversation()
			end

			if tab == "admin" then
				local svc = NAChat.service
				if svc and svc.SendAdminAction then
					svc.SendAdminAction("refresh", "")
				end
			end
		end

		local function fetchIntegrationBody()
			local canonical = "https://ltseverydayyou.gitlab.io/Open-Cheating-Network/Client/NewClient.luau"
			local configured = tostring(INTEGRATION_URL or "")
			local urls = {}
			if configured ~= "" then
				urls[#urls + 1] = configured
			end
			if configured ~= canonical then
				urls[#urls + 1] = canonical
			end
			local errors = {}
			for _, url in urls do
				local ok, body, err = NAAssetsLoading.fetchCachedScript("NAChatIntegration", url)
				if ok and type(body) == "string" and body ~= "" then
					return true, body, url
				end
				errors[#errors + 1] = url..": "..tostring(err or body or "fetch failed")
			end
			return false, table.concat(errors, " | ")
		end

		local function newChatSignal()
			local cbs = {}
			local sig = {}
			local evt = {}

			function evt:Connect(fn)
				assert(type(fn) == "function", "Expected a function")
				local con = {Connected = true}
				function con:Disconnect()
					if self.Connected then
						self.Connected = false
						cbs[self] = nil
					end
				end
				cbs[con] = fn
				return con
			end

			function evt:Once(fn)
				local con
				con = self:Connect(function(...)
					con:Disconnect()
					fn(...)
				end)
				return con
			end

			function evt:Wait()
				local thread = coroutine.running()
				local con
				con = self:Connect(function(...)
					con:Disconnect()
					task.spawn(thread, ...)
				end)
				return coroutine.yield()
			end

			function sig:Fire(...)
				for con, fn in cbs do
					if con.Connected then
						task.spawn(fn, ...)
					end
				end
			end

			function sig:Destroy()
				for con in cbs do
					con:Disconnect()
				end
			end

			sig.Event = evt
			return sig
		end

		local function adaptChatEvents(svc)
			local changed = 0
			for name, ev in svc do
				if type(name) == "string" and name:sub(1, 2) == "On" and typeof(ev) == "Instance" and ev:IsA("BindableEvent") then
					local ok = pcall(function()
						ev.Sandboxed = true
						ev:Fire()
					end)
					if not ok then
						svc[name] = newChatSignal()
						pcall(function()
							ev:Destroy()
						end)
						changed += 1
					end
				end
			end
			if changed > 0 then
				warn("[NA Chat] Using sandbox-safe events (" .. changed .. ")")
			end
		end

		local function loadService()
			if NAChat.service then
				return true
			end

			local ok, payload, sourceUrl = fetchIntegrationBody()
			if not ok then
				local detail = tostring(payload or "fetch failed")
				originalIO.setStatus("NA Chat: integration fetch failed", STATUS_COLORS.err)
				warn("[NA Chat] IntegrationService fetch failed: "..detail)
				return false
			end

			local okLoad, res = pcall(function()
				local chunk, err = loadstring(payload, "@NAChatIntegration")
				assert(chunk, err or "loadstring failed")
				return chunk()
			end)

			if okLoad and type(res) == "table" then
			adaptChatEvents(res)
				local resolver = type(__lt) == "table" and __lt or nil
				local cloneRef = type(cloneref) == "function" and cloneref or nil
				if type(res.SetServiceResolver) == "function" and resolver then
					local okInject, injectErr = pcall(res.SetServiceResolver, resolver, cloneRef)
					if not okInject then
						warn("[NA Chat] ServiceResolver injection failed: "..tostring(injectErr))
					end
				end
				NAAssetsLoading.writeCachedScript("NAChatIntegration", sourceUrl, payload)
				NAChat.service = res
				return true
			end

			warn("[NA Chat] IntegrationService load failed: "..tostring(res))
			originalIO.setStatus("NA Chat unavailable", STATUS_COLORS.err)
			return false
		end

		local reconnectBackoff = {8, 20, 45, 90}
		local reconnectAttempts = 0
		local reconnectToken = 0
		local reconnectScheduled = false

		local function resetReconnectBackoff()
			reconnectAttempts = 0
			reconnectToken = reconnectToken + 1
			reconnectScheduled = false
		end

		local function queueReconnect(reason)
			if isChatDisconnectedPreference() then
				resetReconnectBackoff()
				return
			end
			if reconnectScheduled then
				return
			end
			if reconnectAttempts >= #reconnectBackoff then
				originalIO.setStatus("NA Chat: offline (auto-reconnect paused)", STATUS_COLORS.err)
				if DoNotif then
					DoNotif("NA Chat reconnect paused. Press Reconnect to try again.", 3)
				end
				return
			end

			reconnectAttempts = reconnectAttempts + 1
			local token = reconnectToken
			local delaySeconds = reconnectBackoff[math.min(reconnectAttempts, #reconnectBackoff)]
			if tostring(reason or "") == "registration_timeout" then
				delaySeconds = math.max(delaySeconds, 30)
			end
			reconnectScheduled = true

			Delay(delaySeconds, function()
				if token ~= reconnectToken then
					return
				end
				reconnectScheduled = false
				if NAChat.connecting then
					return
				end
				if NAChat.service and NAChat.service.IsConnected and NAChat.service.IsConnected() then
					resetReconnectBackoff()
					return
				end
				local svc = NAChat.service
				if svc and type(svc.Disconnect) == "function" then
					pcall(svc.Disconnect)
				end
				NAChat.connecting = false
				connect()
			end)
		end

		local lastSysText, lastSysTime = nil, 0
		local lastErrText, lastErrTime = nil, 0

		local function wireEvents()
			if NAChat.wired or not NAChat.service then
				return
			end
			NAChat.wired = true

			if usersSearchBox then
				usersSearchBox.ClearTextOnFocus = false
				usersSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
					local nextTerm = Lower(usersSearchBox.Text or "")
					if nextTerm ~= NAChat.userSearchTerm then
						NAChat.userSearchTerm = nextTerm
						if not isChatUiSuppressed() then
							queueUsersListRefresh()
						end
					end
				end)
			end

			if chatScroll then
				NAmanage.SetAttr(chatScroll, "NAManualCanvasSize", true)
				bindAutoScroll(chatScroll, chatLayout)
				pcall(function()
					chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
				end)
				if chatLayout and chatLayout.Parent == chatScroll then
					pcall(function()
						local padding = chatLayout.Padding
						NAStuff.NAChatRuntime.RowGap = math.max(0, math.floor((padding.Offset + padding.Scale * NAmanage.NAChat_GetViewportHeight()) + 0.5))
					end)
					chatLayout.Parent = nil
				end
				chatScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					if NAStuff.NAChatRuntime.VirtualSettingCanvas then return end
					NAmanage.NAChat_QueueVirtualRefresh(false)
				end)
				NAStuff.NAChatRuntime.VirtualWidth = NAmanage.GetLogicalWindowSize(chatScroll).X
				NAStuff.NAChatRuntime.VirtualScale = NAmanage.GetUIScaleFactor(chatScroll)
				chatScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					const width = NAmanage.GetLogicalWindowSize(chatScroll).X
					const scale = NAmanage.GetUIScaleFactor(chatScroll)
					if NAStuff.NAChatRuntime.VirtualWidth ~= width or NAStuff.NAChatRuntime.VirtualScale ~= scale then
						NAStuff.NAChatRuntime.VirtualWidth = width
						NAStuff.NAChatRuntime.VirtualScale = scale
						NAmanage.NAChat_InvalidateVirtualHeights()
					end
					NAmanage.NAChat_QueueVirtualRefresh(false)
				end)
			end
			if usersScroll then
				NAmanage.SetAttr(usersScroll, "NAManualCanvasSize", true)
				pcall(function()
					usersScroll.AutomaticCanvasSize = Enum.AutomaticSize.None
				end)
				if usersLayout and usersLayout.Parent == usersScroll then
					usersLayout.Parent = nil
				end
				usersScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					queueUsersViewportRefresh()
				end)
				usersScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					queueUsersViewportRefresh()
				end)
			end

			if NAChat.service.OnChatHistory then
				NAChat.service.OnChatHistory.Event:Connect(function(records)
					syncPublicChatHistory(records)
				end)
			end

			NAChat.service.OnChatMessage.Event:Connect(function(name, msg, messageTimestamp, userId, isAdmin, gameStatus, displayName, messageId, reply, edited, chatColor, chatColor2, authorUsername, authorUserId, disguised, showAdminTag, rainbowMessages)
				local rawSenderName = tostring(name or "?")
				local messageText = tostring(msg or "")
				local senderId = tonumber(userId)
				local senderName = rawSenderName
				local senderDisplayName = tostring(displayName or "")
				local canonicalUsername = tostring(authorUsername or senderName)
				local canonicalUserId = tonumber(authorUserId) or senderId
				local isOwner = canonicalUserId == 11761417 or canonicalUserId == 530829101
				local isNAadmin = isAdmin == true
				local _, mentioned = formatMessageWithMentions(messageText)

				if (isOwner or isNAadmin) and messageText:find("@everyone", 1, true) then
					mentioned = true
				end

				if NAChat.mutedUsers[Lower(senderName)] then
					return
				end

				local lp = Players.LocalPlayer
				local own = false
				if lp then
					own = (canonicalUserId ~= nil and tonumber(lp.UserId) == canonicalUserId)
						or Lower(tostring(lp.Name or "")) == Lower(canonicalUsername)
				end

				upsertPublicChatRecord({
					messageId = messageId and tostring(messageId) or nil,
					username = senderName,
					displayName = senderDisplayName,
					message = messageText,
					timestamp = messageTimestamp,
					userId = senderId,
					authorUsername = canonicalUsername,
					authorUserId = canonicalUserId,
					admin = isNAadmin,
					disguised = disguised == true,
					showAdminTag = showAdminTag,
					rainbowMessages = rainbowMessages,
					game = gameStatus,
					chatColor = tostring(chatColor or "78AAFF"),
					chatColor2 = type(chatColor2) == "string" and chatColor2 ~= "" and tostring(chatColor2) or nil,
					reply = type(reply) == "table" and reply or nil,
					edited = edited == true,
				})

				if mentioned and DoNotif then
					local now = os.clock()
					local canNotify = true
					if not (isOwner or isNAadmin) then
						local key = senderId and ("id:"..tostring(senderId)) or senderName
						local last = NAChat.mentionCooldowns[key] or 0
						if (now - last) < MENTION_COOLDOWN_SECONDS then
							canNotify = false
						else
							NAChat.mentionCooldowns[key] = now
						end
					end
					if canNotify then
						DoNotif(("%s mentioned you in NA Chat."):format(formatChatIdentity(senderDisplayName, senderName)), 3)
					end
				end
			end)

			if NAChat.service.OnMessageEdited then
				NAChat.service.OnMessageEdited.Event:Connect(function(messageId, message, _, username, userId, displayName, isAdmin, reply, chatColor, chatColor2, disguised, showAdminTag, rainbowMessages)
					local id = tostring(messageId or "")
					local entry = messageEntriesById[id]
					if not entry then
						return
					end
					entry.raw = tostring(message or entry.raw or "")
					entry.edited = true
					if username ~= nil then entry.username = tostring(username) end
					if displayName ~= nil then entry.displayName = tostring(displayName) end
					if userId ~= nil then entry.userId = tonumber(userId) or entry.userId end
					if isAdmin ~= nil then entry.isAdmin = isAdmin == true end
					if disguised ~= nil then entry.disguised = disguised == true end
					if showAdminTag ~= nil then entry.showAdminTag = showAdminTag == true end
					if rainbowMessages ~= nil then entry.rainbow = rainbowMessages == true end
					if entry.disguised then entry.avatarUserId = entry.userId end
					if chatColor ~= nil then entry.chatColor = tostring(chatColor) end
					entry.chatColor2 = type(chatColor2) == "string" and chatColor2 ~= "" and tostring(chatColor2) or nil
					if type(reply) == "table" then entry.reply = reply end
					refreshChatEntry(entry)

					for _, other in conversationHistory.public or {} do
						if type(other.reply) == "table" and tostring(other.reply.messageId or "") == id then
							other.reply.message = entry.raw
							other.reply.edited = true
							other.reply.username = entry.username
							other.reply.displayName = entry.displayName
							refreshChatEntry(other)
						end
					end
				end)
			end

			local function removeChatMessageById(messageId)
				local id = tostring(messageId or "")
				local entry = messageEntriesById[id]
				if not entry then
					return
				end
				messageEntriesById[id] = nil
				local history = conversationHistory.public or {}
				for index = #history, 1, -1 do
					if history[index] == entry then
						table.remove(history, index)
						break
					end
				end
				if entry.frame then
					local messageLabel = entry.frame:FindFirstChild("MessageText")
					if messageLabel then
						rainbowLabels[messageLabel] = nil
					end
					NAStuff.NAChatRuntime.VirtualActive[entry] = nil
					pcall(function() entry.frame:Destroy() end)
					entry.frame = nil
				end
				NAStuff.NAChatRuntime.VirtualLayoutDirty = true
				if composeReplyEntry == entry or composeEditEntry == entry then
					clearComposeMode()
				end
				for _, other in history do
					if type(other.reply) == "table" and tostring(other.reply.messageId or "") == id then
						other.reply.message = "[deleted message]"
						refreshChatEntry(other)
					end
				end
				if NAChat.activeConversation == "public" and NAmanage.NAChat_QueueVirtualRefresh then
					NAmanage.NAChat_QueueVirtualRefresh(false)
				end
			end

			if NAChat.service.OnMessageDeleted then
				NAChat.service.OnMessageDeleted.Event:Connect(function(messageId)
					removeChatMessageById(messageId)
					hideMessageContextMenu()
				end)
			end

			if NAChat.service.OnMessagesPurged then
				NAChat.service.OnMessagesPurged.Event:Connect(function(messageIds)
					if type(messageIds) == "table" then
						for _, messageId in messageIds do
							removeChatMessageById(messageId)
						end
					end
					hideMessageContextMenu()
				end)
			end

			NAChat.service.OnSystemMessage.Event:Connect(function(msg)
				if not NAmanage.NAChat_GetShowSystemMessages() then
					return
				end
				local m = tostring(msg or "System message")
				local isBan = isBanMessage(m)
				if isBan then
					markBannedState()
					if NAChat.banNoticeShown then
						return
					end
				end
				local now = os.clock()
				if lastSysText == m and (now - lastSysTime) < 2 then
					return
				end
				lastSysText, lastSysTime = m, now
				appendConversationMessage("public", ("[System]: %s"):format(m), STATUS_COLORS.info, m)
				if isBan then
					NAChat.banNoticeShown = true
				end
			end)

			if NAChat.service.OnTyping then
				NAChat.service.OnTyping.Event:Connect(function(fromName, isTyping)
					fromName = tostring(fromName or "")
					if fromName == "" then
						return
					end
					local lp = Players.LocalPlayer
					local fromId = tonumber(fromName)
					if lp then
						if fromId and fromId == lp.UserId then
							return
						end
						if (not fromId) and fromName == lp.Name then
							return
						end
					end
					if fromId then
						if isTyping then
							NAChat.typingUsersById[fromId] = os.clock() + 6
						else
							NAChat.typingUsersById[fromId] = nil
						end
					else
						if isTyping then
							NAChat.typingUsersByName[fromName] = os.clock() + 6
						else
							NAChat.typingUsersByName[fromName] = nil
						end
					end
					updateStatusLabel()
				end)
			end

			if NAChat.service.OnActivityState then
				NAChat.service.OnActivityState.Event:Connect(function(visible)
					local enabled = visible == true
					if NAmanage and type(NAmanage.NASettingsSet) == "function" then
						pcall(NAmanage.NASettingsSet, "naChatGameActivity", enabled)
					end
					if refreshGameActivityButton then
						refreshGameActivityButton(enabled)
					end
				end)
			end

			if NAChat.service.OnAdminDisguise then
				NAChat.service.OnAdminDisguise.Event:Connect(function(enabled, username, displayName)
					if enabled then
						originalIO.setStatus(("NA Chat: disguised as %s"):format(formatChatIdentity(tostring(displayName or ""), tostring(username or "?"))), STATUS_COLORS.info)
					else
						originalIO.setStatus("NA Chat: disguise disabled", STATUS_COLORS.info)
					end
					requestUsersList()
				end)
			end

			if NAChat.service.OnAdminPresentation then
				NAChat.service.OnAdminPresentation.Event:Connect(function(showTag, rainbowMessages)
					if type(showTag) == "boolean" then
						NAmanage.NAChat_SetSetting("naChatShowAdminTag", showTag)
					end
					if type(rainbowMessages) == "boolean" then
						NAmanage.NAChat_SetSetting("naChatAdminRainbowMessages", rainbowMessages)
					end
					if refreshAdminAppearanceSettingsUI then
						refreshAdminAppearanceSettingsUI()
					end
				end)
			end

			if NAChat.service.OnAdminState then
				NAChat.service.OnAdminState.Event:Connect(function(state)
					if type(state) ~= "table" then
						return
					end

					local banned = {}
					if type(state.banned) == "table" then
						for _, name in state.banned do
							if type(name) == "string" and name ~= "" then
								Insert(banned, name)
							end
						end
					end
					adminState.banned = banned

					local muted = {}
					if type(state.muted) == "table" then
						for _, entry in state.muted do
							if type(entry) == "table" then
								local uname = tostring(entry.username or entry.user or entry.name or "")
								local untilEpoch = tonumber(entry["until"] or entry.muted_until or entry.mutedUntil or entry.expires or entry.expiresAt)
								local reason = tostring(entry.reason or "")
								if uname ~= "" then
									Insert(muted, { username = uname, untilEpoch = untilEpoch, reason = reason })
								end
							elseif type(entry) == "string" and entry ~= "" then
								Insert(muted, { username = entry, untilEpoch = nil, reason = "" })
							end
						end
					end
					adminState.muted = muted

					local hwidBanned = {}
					if type(state.hwidBanned) == "table" then
						for _, entry in state.hwidBanned do
							if type(entry) == "table" then
								local fingerprint = tostring(entry.fingerprint or entry.hwidHash or entry.hash or "")
								if #fingerprint > 16 then
									fingerprint = fingerprint:sub(1, 16)
								end
								local users = {}
								if type(entry.users) == "table" then
									for _, uname in entry.users do
										uname = tostring(uname or "")
										if uname ~= "" then
											Insert(users, uname)
										end
									end
								end
								if fingerprint ~= "" or #users > 0 then
									Insert(hwidBanned, {
										fingerprint = fingerprint,
										users = users,
									})
								end
							elseif type(entry) == "string" and entry ~= "" then
								Insert(hwidBanned, {
									fingerprint = entry:sub(1, 16),
									users = {},
								})
							end
						end
					end
					adminState.hwidBanned = hwidBanned

					if adminFrame and adminFrameUpdateBanList then
						adminFrameUpdateBanList()
					end
				end)
			end

			if NAChat.service.OnPrivateMessage then
				NAChat.service.OnPrivateMessage.Event:Connect(function(fromName, toName, text)
					local lp = Players.LocalPlayer
					local me = lp and lp.Name or ""
					fromName = tostring(fromName or "?")
					toName = tostring(toName or "?")
					local msgText = tostring(text or "")

					local base, mentioned = formatMessageWithMentions(msgText)
					if base == "" then base = msgText end

					local label
					if toName == me then
						label = ("[DM FROM %s]: %s"):format(fromName, base)
						local chatVisible = chatFrame and chatFrame.Visible
						if not chatVisible and isDmNotifyEnabled() then
							local function openChatView()
								if chatTab then
									switchTab("chat")
								end
								if type(NAgui) == "table" and type(NAgui.nachat) == "function" then
									pcall(NAgui.nachat)
								end
							end

							local payload = {
								Title = adminName,
								Description = ("DM from %s"):format(fromName),
								Duration = 10,
								Buttons = {
									{
										Text = "Open",
										Callback = openChatView,
									},
								},
							}

							if type(DoNotif) == "function" then
								DoNotif(payload)
							elseif type(Notify) == "function" then
								Notify(payload)
							end
						end
					elseif fromName == me then
						label = ("[DM TO %s]: %s"):format(toName, base)
					else
						label = ("[DM %s -> %s]: %s"):format(fromName, toName, base)
					end

					appendConversationMessage("public", label, Color3.fromRGB(250, 220, 140), msgText)
				end)
			end

			if NAChat.service.OnAdminDMHistory then
				NAChat.service.OnAdminDMHistory.Event:Connect(function(list)
					if NAChat.serverIsAdmin and type(list) == "table" then
						local dmLog = {}
						local first = math.max(1, #list - 249)
						for index = first, #list do
							local entry = list[index]
							if type(entry) == "table" and tostring(entry.message or "") ~= "" then
								Insert(dmLog, {
									from = tostring(entry.from or "?"),
									to = tostring(entry.to or "?"),
									message = tostring(entry.message),
									timestamp = tonumber(entry.timestamp),
								})
							end
						end
						adminState.dmLog = dmLog
						if adminFrame and adminFrameUpdateBanList then
							adminFrameUpdateBanList()
						end
					end
				end)
			end

			if NAChat.service.OnAdminPrivateMessage then
				NAChat.service.OnAdminPrivateMessage.Event:Connect(function(fromName, toName, text, timestamp)
					if NAChat.serverIsAdmin then
						local msgText = tostring(text or "")
						if msgText ~= "" then
							local dmLog = adminState.dmLog or {}
							Insert(dmLog, {
								from = tostring(fromName or "?"),
								to = tostring(toName or "?"),
								message = msgText,
								timestamp = tonumber(timestamp),
							})
							while #dmLog > 250 do
								table.remove(dmLog, 1)
							end
							adminState.dmLog = dmLog
							if adminFrame and adminFrameUpdateBanList then
								adminFrameUpdateBanList()
							end
						end
					end
				end)
			end

			if NAChat.service.OnGroupList then
				NAChat.service.OnGroupList.Event:Connect(function(list)
					NAChat.groupRecords = {}
					for _, group in list or {} do
						if type(group) == "table" and group.id then
							local id = tostring(group.id)
							NAChat.groupRecords[id] = group
							syncGroupHistory(group)
						end
					end
					if NAChat.activeGroupId and not NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
						NAChat.switchConversation(nil)
					elseif NAChat.refreshGroupPicker then
						NAChat.refreshGroupPicker()
					end
				end)
			end

			if NAChat.service.OnGroupUpdated then
				NAChat.service.OnGroupUpdated.Event:Connect(function(group)
					if type(group) ~= "table" or not group.id then
						return
					end
					local id = tostring(group.id)
					NAChat.groupRecords[id] = group
					syncGroupHistory(group)
					if NAChat.refreshGroupPicker then
						NAChat.refreshGroupPicker()
					end
					if tostring(NAChat.activeGroupId or "") == id then
						renderConversation(true)
					end
				end)
			end

			if NAChat.service.OnGroupRemoved then
				NAChat.service.OnGroupRemoved.Event:Connect(function(groupId)
					local id = tostring(groupId or "")
					NAChat.groupRecords[id] = nil
					conversationHistory[conversationKey(id)] = nil
					removePendingGroupInvite(id)
					if tostring(NAChat.activeGroupId or "") == id then
						NAChat.switchConversation(nil)
					end
					if NAChat.refreshGroupPicker then
						NAChat.refreshGroupPicker()
					end
				end)
			end

			if NAChat.service.OnGroupInvite then
				NAChat.service.OnGroupInvite.Event:Connect(function(group)
					if type(group) ~= "table" or not group.id then
						return
					end
					local id = tostring(group.id)
					if not NAChat.pendingGroupInvites[id] then
						NAChat.pendingGroupInviteOrder[#NAChat.pendingGroupInviteOrder + 1] = id
					end
					NAChat.pendingGroupInvites[id] = group
					if NAChat.refreshGroupInvitePrompt then
						NAChat.refreshGroupInvitePrompt()
					end
					if type(DoNotif) == "function" then
						DoNotif(("Group invite from %s"):format(tostring(group.owner or "someone")), 4)
					end
				end)
			end

			if NAChat.service.OnGroupMessage then
				NAChat.service.OnGroupMessage.Event:Connect(function(groupId, groupName, fromName, text, _, displayName, userId, isAdmin, chatColor, chatColor2, authorUsername, authorUserId, disguised, showAdminTag, rainbowMessages)
					local id = tostring(groupId or "")
					local sender = tostring(fromName or "?")
					local senderDisplayName = tostring(displayName or "")
					local senderId = tonumber(userId)
					local canonicalUsername = tostring(authorUsername or sender)
					local canonicalUserId = tonumber(authorUserId) or senderId
					local msgText = tostring(text or "")
					if id == "" or msgText == "" then
						return
					end
					local formatted, mentioned = formatMessageWithMentions(msgText)
					if formatted == "" then
						formatted = escapeChatRichText(msgText)
					end
					local isOwner = canonicalUserId == 11761417 or canonicalUserId == 530829101 or canonicalUserId == 2502806181
					local isNAadmin = isAdmin == true
					local isDisguised = disguised == true
					if showAdminTag == nil then showAdminTag = isOwner or isNAadmin end
					showAdminTag = showAdminTag == true and not isDisguised
					if rainbowMessages == nil then rainbowMessages = isOwner or isNAadmin end
					rainbowMessages = rainbowMessages == true and not isDisguised
					local lp = Players.LocalPlayer
					local own = lp and ((canonicalUserId and tonumber(lp.UserId) == canonicalUserId) or Lower(tostring(lp.Name or "")) == Lower(canonicalUsername)) or false
					local prefix = showAdminTag and (isOwner and "[OWNER] " or (isNAadmin and "[ADMIN] " or "")) or ""
					appendConversationMessage(conversationKey(id), "<b>"..prefix..escapeChatRichText(formatChatIdentity(senderDisplayName, sender)).."</b>: "..formatted, colorFromHex(chatColor or "78AAFF"), msgText, {
						avatarUserId = isDisguised and senderId or canonicalUserId,
						disguised = isDisguised,
						showAdminTag = showAdminTag,
						chatColor = tostring(chatColor or "78AAFF"),
						chatColor2 = type(chatColor2) == "string" and chatColor2 ~= "" and tostring(chatColor2) or nil,
						rainbow = rainbowMessages,
						useOwnChatColor = own and not rainbowMessages,
					})
					if mentioned and type(DoNotif) == "function" then
						DoNotif(("%s mentioned you in #%s."):format(formatChatIdentity(senderDisplayName, sender), tostring(groupName or "group")), 3)
					end
				end)
			end


			if NAChat.service.OnAnnouncement then
				NAChat.service.OnAnnouncement.Event:Connect(function(fromName, text)
					fromName = tostring(fromName or "Admin")
					local msgText = tostring(text or "")

					local title = ("Announcement from %s"):format(fromName)

					if type(DoPopup) == "function" then
						DoPopup(msgText, title)
					elseif type(DoWindow) == "function" then
						DoWindow(msgText, title)
					else
						appendConversationMessage("public", ("[Announcement] %s: %s"):format(fromName, msgText), STATUS_COLORS.info, msgText)
					end
				end)
			end

			if NAChat.service.OnNotify then
				NAChat.service.OnNotify.Event:Connect(function(fromName, text, duration)
					fromName = tostring(fromName or "Admin")
					local msgText = tostring(text or "")
					local dur = tonumber(duration) or 5

					local title = ("from %s"):format(fromName)

					if type(DoNotif) == "function" then
						DoNotif(msgText, dur, title)
					elseif type(Notify) == "function" then
						Notify({ Title = title, Description = msgText, Duration = dur })
					else
						appendConversationMessage("public", ("[Notify] %s: %s"):format(fromName, msgText), STATUS_COLORS.info, msgText)
					end
				end)
			end

			if NAChat.service.OnNotify2 then
				NAChat.service.OnNotify2.Event:Connect(function(fromName, text)
					fromName = tostring(fromName or "Admin")
					local msgText = tostring(text or "")
					local title = ("from %s"):format(fromName)

					if type(DoWindow) == "function" then
						DoWindow(msgText, title)
					elseif type(Window) == "function" then
						Window({ Title = title, Description = msgText })
					else
						appendConversationMessage("public", ("[Window] %s: %s"):format(fromName, msgText), STATUS_COLORS.info, msgText)
					end
				end)
			end

			if NAChat.service.OnNotify3 then
				NAChat.service.OnNotify3.Event:Connect(function(fromName, text)
					fromName = tostring(fromName or "Admin")
					local msgText = tostring(text or "")
					local title = ("from %s"):format(fromName)

					if type(DoPopup) == "function" then
						DoPopup(msgText, title)
					elseif type(Popup) == "function" then
						Popup({ Title = title, Description = msgText })
					else
						appendConversationMessage("public", ("[Popup] %s: %s"):format(fromName, msgText), STATUS_COLORS.info, msgText)
					end
				end)
			end

			NAChat.service.OnUserListUpdate.Event:Connect(function(list)
				if NAChat.serverIsAdmin and NAChat.service and NAChat.service.OnUserListUpdateAdmin then
					NAChat.usersFetchInFlight = false
					return
				end
				NAChat.users = list or {}
				for _, info in NAChat.users do NAmanage.StreamerTrackIdentity(info) end
				NAChat.usersFetchInFlight = false
				NAChat.lastUsersUpdateAt = os.clock()

				local newSig = makeUserSignature(NAChat.users)
				local changed = (newSig ~= NAChat.lastUserSig)
				NAChat.lastUserSig = newSig

				refreshStatus()

				local newSet, reliable = buildServerSet(NAChat.users)
				updateServerJoinState(newSet, reliable)

				if NAChat.currentDMTarget then
					local stillHere = false
					for _, info in NAChat.users or {} do
						if type(info) == "table" then
							local uid = tonumber(info.userId)
							local uname = getVerifiedUsername(uid, tostring(info.username or ""))
							if uname == NAChat.currentDMTarget then
								stillHere = true
								break
							end
						end
					end
					if not stillHere then
						local hadTarget = NAChat.currentDMTarget ~= nil
						NAChat.currentDMTarget = nil
						if inputBox then
							inputBox.PlaceholderText = "Send a message (/w name)..."
						end
						if hadTarget then
							originalIO.setStatus("NA Chat: DM target left", STATUS_COLORS.info)
						end
					end
				end

				if changed and not isChatUiSuppressed() and NAChat.activeTab == "users" then
					queueUsersListRefresh()
				end
			end)

			if NAChat.service.OnUserListUpdateAdmin then
				NAChat.service.OnUserListUpdateAdmin.Event:Connect(function(list)
					if not NAChat.serverIsAdmin then
						NAChat.usersFetchInFlight = false
						return
					end
					NAChat.users = list or {}
					for _, info in NAChat.users do NAmanage.StreamerTrackIdentity(info) end
					NAChat.usersFetchInFlight = false
					NAChat.lastUsersUpdateAt = os.clock()

					local newSig = makeUserSignature(NAChat.users)
					local changed = (newSig ~= NAChat.lastUserSig)
					NAChat.lastUserSig = newSig

					refreshStatus()

					local newSet, reliable = buildServerSet(NAChat.users)
					updateServerJoinState(newSet, reliable)

					if NAChat.currentDMTarget then
						local stillHere = false
						for _, info in NAChat.users or {} do
							if type(info) == "table" then
								local uid = tonumber(info.userId)
								local uname = getVerifiedUsername(uid, tostring(info.username or ""))
								if uname == NAChat.currentDMTarget then
									stillHere = true
									break
								end
							end
						end
						if not stillHere then
							local hadTarget = NAChat.currentDMTarget ~= nil
							NAChat.currentDMTarget = nil
							if inputBox then
								inputBox.PlaceholderText = "Send a message (/w name)..."
							end
							if hadTarget then
								originalIO.setStatus("NA Chat: DM target left", STATUS_COLORS.info)
							end
						end
					end

					if changed and not isChatUiSuppressed() and NAChat.activeTab == "users" then
						queueUsersListRefresh()
					end
				end)
			end

			if NAChat.service.OnRemoteCommand then
				NAChat.service.OnRemoteCommand.Event:Connect(function(fromId, fromName, argList, target)
					local lp = Players.LocalPlayer
					if not lp then
						return
					end
					local myId = lp.UserId

					local runForMe = false
					if target == nil or target == "" or target == "all" then
						runForMe = true
					else
						local tNum = tonumber(target)
						if tNum and tNum == myId then
							runForMe = true
						end
					end

					if not runForMe then
						return
					end

					if type(argList) ~= "table" or #argList == 0 then
						return
					end

					local args = {}
					for i, v in argList do
						args[i] = tostring(v)
					end

					SpawnCall(function()
						local ok = pcall(function()
							cmd.run(args)
						end)
					end)
				end)
			end

			NAChat.service.OnConnected.Event:Connect(function(name, _, hidden, _, isAdmin)
				resetReconnectBackoff()
				NAChat.connecting = false
				NAChat.serverIsAdmin = (isAdmin == true)
				if type(refreshAdminTabUI) == "function" then
					refreshAdminTabUI()
				end
				if refreshAdminAppearanceSettingsUI then
					pcall(refreshAdminAppearanceSettingsUI)
				end
				NAChat.isHidden = hidden or false
				originalIO.setHiddenState(NAChat.isHidden, true)
				local lp = Players.LocalPlayer
				local myName = (lp and lp.Name) or tostring(name or "?")
				appendConversationMessage("public", ("[NA Chat] Connected as %s"):format(myName), STATUS_COLORS.ok)
				local activityEnabled = true
				if type(_G.NAChatGameActivityEnabled) == "function" then
					local okActivity, savedActivity = pcall(_G.NAChatGameActivityEnabled)
					if okActivity and type(savedActivity) == "boolean" then
						activityEnabled = savedActivity
					end
				end
				if refreshGameActivityButton then
					refreshGameActivityButton(activityEnabled)
				end
				if NAChat.service and type(NAChat.service.SetActivityHidden) == "function" then
					pcall(NAChat.service.SetActivityHidden, not activityEnabled)
				end
				requestUsersList()
				if NAChat.service.RequestGroups then
					pcall(NAChat.service.RequestGroups)
				end
				refreshStatus()
			end)

			NAChat.service.OnDisconnected.Event:Connect(function()
				NAChat.connecting = false
				NAChat.serverIsAdmin = false
				if type(refreshAdminTabUI) == "function" then
					refreshAdminTabUI()
				end
				if NAChat.bannedFromChat then
					refreshStatus()
					return
				end
				if isChatDisconnectedPreference() then
					originalIO.setStatus("NA Chat: Disconnected (disabled)", STATUS_COLORS.info)
					return
				end
				appendConversationMessage("public", "[NA Chat] Disconnected", STATUS_COLORS.err)
				refreshStatus()
				queueReconnect("disconnected")
			end)

			NAChat.service.OnError.Event:Connect(function(err, _, data)
				local errText = tostring(err or "Unknown error")
				local isBan = isBanMessage(errText)
				local isMute = false
				if type(data) == "table" and (data.code == "muted" or data.error == "muted") then
					isMute = true
					local untilEpoch = tonumber(data["until"] or data.muted_until or data.mutedUntil)
					if untilEpoch and untilEpoch > 0 then
						NAChat.muteUntil = untilEpoch
						local r = tostring(data.reason or "")
						NAChat.muteReason = r ~= "" and r or nil
						ensureMuteCountdown()
					end
				elseif isMuteMessage(errText) then
					isMute = true
				end
				if isBan then
					markBannedState()
				elseif isMute then
					local left = getMuteRemainingSeconds()
					local text = "NA Chat: Muted"
					if left then
						text = text.." ("..formatDurationSeconds(left).." left)"
					end
					if type(NAChat.muteReason) == "string" and NAChat.muteReason ~= "" then
						text = text.." - "..NAChat.muteReason
					end
					originalIO.setStatus(text, STATUS_COLORS.err)
				else
					originalIO.setStatus("NA Chat error", STATUS_COLORS.err)
				end
				local msg = "[NA Chat] "..errText
				local now = os.clock()
				if lastErrText ~= msg or (now - (lastErrTime or 0)) > 15 then
					lastErrText, lastErrTime = msg, now
					appendConversationMessage("public", msg, STATUS_COLORS.err)
					if isBan then
						NAChat.banNoticeShown = true
					end
				end
				refreshStatus()
			end)
		end

		connect = function()
			if not NAChat.runtimeActive() then
				return
			end
			if isChatDisconnectedPreference() then
				NAChat.connecting = false
				resetReconnectBackoff()
				NAChat.setStatus("NA Chat: Disconnected (disabled)", STATUS_COLORS.info)
				return
			end
			if NAChat.permanentFailureReason then
				NAChat.permanentFailureReason = nil
			end
			if NAChat.connecting then
				return
			end
			NAChat.connecting = true
			Defer(function()
				if not NAChat.runtimeActive() then
					return
				end
				NAChat.setStatus("NA Chat: Connecting...", STATUS_COLORS.info)

				if not loadService() then
					if not NAChat.runtimeActive() then
						return
					end
					NAChat.connecting = false
					queueReconnect()
					return
				end
				if not NAChat.runtimeActive() then
					return
				end

				local wireOk, wireErr = pcall(wireEvents)
				if not NAChat.runtimeActive() then
					return
				end
				if not wireOk then
					NAChat.wired = false
					NAChat.connecting = false
					warn("[NA Chat] event wiring failed: "..tostring(wireErr))
					NAChat.setStatus("NA Chat: UI wiring failed", STATUS_COLORS.err)
					queueReconnect()
					return
				end

				local okInit, initErr = true, nil
				if NAChat.service and NAChat.service.Init then
					local initCallOk, initResult, initMessage = pcall(NAChat.service.Init, {
						serverUrl = (type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatServerUrl")) or "wss://sydney-nextel-heath-thriller.trycloudflare.com/axxum",
						endpointConfigUrl = (type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatEndpointConfigUrl")) or "https://ltseverydayyou.gitlab.io/Open-Cheating-Network/Client/endpoint.txt",
						endpointDiscovery = not (type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatServerUrl")),
						endpointRefreshInterval = 15,
						heartbeatInterval = 10,
						reconnectDelay = 6,
						autoReconnect = false,
						hidden = NAChat.isHidden,
						chatColor = getSavedChatColorHex(),
						chatColor2 = NAmanage.NAChat_GetSavedColor2Hex()
					})
					if initCallOk then
						okInit, initErr = initResult, initMessage
					else
						okInit, initErr = false, initResult
					end
				end
				if not NAChat.runtimeActive() then
					return
				end

				if not okInit then
					NAChat.setStatus("NA Chat: connect failed (Init)", STATUS_COLORS.err)

					local permanent = false
					NAChat.permanentFailureReason = nil

					local reason = tostring(initErr or "unknown IntegrationService error")
					local msg
					if reason == "websocket_not_available" then
						msg = "[NA Chat] Init failed: WebSocket not available in this executor"
					else
						msg = "[NA Chat] Init failed: "..reason
					end

					local now = os.clock()
					if lastErrText ~= msg or (now - (lastErrTime or 0)) > 15 then
						lastErrText, lastErrTime = msg, now
						appendConversationMessage("public", msg, STATUS_COLORS.err)
					end
					NAChat.connecting = false

					if not permanent then
						queueReconnect(reason)
					end
					return
				end

				NAChat.setStatus("NA Chat: Waiting for server...", STATUS_COLORS.info)
			end)
		end

		local myTyping = false
		local lastTypeTime = 0

		local function noteLocalTyping()
			lastTypeTime = os.clock()
			if myTyping then
				return
			end
			myTyping = true
			if NAChat.service and NAChat.service.SendTyping then
				pcall(NAChat.service.SendTyping, true)
			end
			Spawn(function()
				local stamp = lastTypeTime
				Wait(5)
				if stamp == lastTypeTime and myTyping then
					myTyping = false
					if NAChat.service and NAChat.service.SendTyping then
						pcall(NAChat.service.SendTyping, false)
					end
				end
			end)
		end

		local function clearTyping()
			if myTyping and NAChat.service and NAChat.service.SendTyping then
				myTyping = false
				pcall(NAChat.service.SendTyping, false)
			end
		end

		NAChat.clearDMTarget = function(reason)
			local hadTarget = NAChat.currentDMTarget ~= nil
			NAChat.currentDMTarget = nil
			if inputBox then
				if NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
					inputBox.PlaceholderText = "Message #"..tostring(NAChat.groupRecords[tostring(NAChat.activeGroupId)].name or "group").."..."
				else
					inputBox.PlaceholderText = "Send a message (/w name)..."
				end
			end
			if reason and hadTarget then
				originalIO.setStatus(reason, STATUS_COLORS.info)
			end
		end

		local function findUserByPrefix(prefix)
			prefix = tostring(prefix or "")
			if prefix == "" then
				return nil
			end

			local lowerPrefix = prefix:lower()
			local bestMatch = nil

			for _, info in NAChat.users or {} do
				if type(info) == "table" then
					local uid = tonumber(info.userId)
					local uname = getVerifiedUsername(uid, tostring(info.username or ""))
					local display = tostring(info.displayName or "")
					if uname ~= "" then
						local lu = uname:lower()
						if lu == lowerPrefix then
							return uname
						elseif lu:sub(1, #lowerPrefix) == lowerPrefix and bestMatch == nil then
							bestMatch = uname
						end
					end
					if bestMatch == nil and display ~= "" then
						local ld = display:lower()
						if ld == lowerPrefix then
							return uname ~= "" and uname or display
						elseif ld:sub(1, #lowerPrefix) == lowerPrefix and bestMatch == nil then
							bestMatch = uname ~= "" and uname or display
						end
					end
				end
			end

			return bestMatch
		end

		NAmanage.NAChatSlurGuard:Prepare(opt and opt.extraSlurs)
		NAmanage._c29:_i(opt and opt._c29)

		local function sendMessage(t)
			if isChatUiSuppressed() then
				originalIO.setStatus("NA Chat: Hidden (message not sent)", STATUS_COLORS.info)
				return false
			end

			local muteLeft = getMuteRemainingSeconds()
			if muteLeft then
				local text = "NA Chat: Muted ("..formatDurationSeconds(muteLeft).." left)"
				if type(NAChat.muteReason) == "string" and NAChat.muteReason ~= "" then
					text = text.." - "..NAChat.muteReason
				end
				originalIO.setStatus(text, STATUS_COLORS.err)
				ensureMuteCountdown()
				clearTyping()
				return false
			end

			if not t then
				return true
			end

			t = tostring(t):gsub("^%s+", ""):gsub("%s+$", "")
			if t == "" then
				return true
			end

			if not NAChat.serverIsAdmin then
				if NAmanage.NAChatSlurGuard:IsAttempt(t) then
					NAmanage.NAChatSlurGuard:Warn(STATUS_COLORS.err)
					clearTyping()
					return true
				end

				if NAmanage._c29:_m(t) then
					clearTyping()
					return true
				end
			end

			local low = Lower(t)

			if low == "/cancel" then
				clearComposeMode()
				clearTyping()
				return true
			end

			if composeEditEntry then
				local svc = NAChat.service
				local ok = svc and type(svc.EditMessage) == "function" and svc.EditMessage(composeEditEntry.messageId, t) or false
				if ok then
					clearComposeMode()
				else
					originalIO.setStatus("NA Chat: failed to edit message", STATUS_COLORS.err)
				end
				clearTyping()
				return ok
			end

			if composeReplyEntry then
				local svc = NAChat.service
				local ok = svc and type(svc.SendMessage) == "function" and svc.SendMessage(t, composeReplyEntry.messageId) or false
				if ok then
					clearComposeMode()
				else
					originalIO.setStatus("NA Chat: failed to send reply", STATUS_COLORS.err)
				end
				clearTyping()
				return ok
			end

			if low == "/w" or low == "/whisper" or low == "/dm" or low == "/w off" or low == "/whisper off" or low == "/dm off" then
				NAChat.clearDMTarget("NA Chat: DM cleared")
				clearTyping()
				return true
			end

			local shortTarget = t:match("^/%a+%s+(%S+)$")
			if shortTarget then
				local cmdName = (t:match("^/(%a+)%s+") or ""):lower()
				if cmdName == "w" or cmdName == "whisper" or cmdName == "dm" then
					local resolved = findUserByPrefix(shortTarget)
					if resolved then
						clearComposeMode()
						NAChat.currentDMTarget = resolved
						if inputBox then
							inputBox.PlaceholderText = ("DM to %s..."):format(resolved)
						end
						originalIO.setStatus(("NA Chat: DM -> %s"):format(resolved), STATUS_COLORS.blue)
					else
						originalIO.setStatus(("NA Chat: user '%s' not found"):format(shortTarget), STATUS_COLORS.err)
					end
					clearTyping()
					return true
				end
			end

			local ok = false
			local dmTarget, dmMsg = t:match("^/%a+%s+(%S+)%s+(.+)$")
			if dmTarget and dmMsg then
				local cmdName = (t:match("^/(%a+)%s+") or ""):lower()
				if (cmdName == "w" or cmdName == "whisper" or cmdName == "dm") and NAChat.service and NAChat.service.SendPrivateMessage then
					local resolved = findUserByPrefix(dmTarget) or dmTarget
					ok = NAChat.service.SendPrivateMessage(resolved, dmMsg)
				elseif NAChat.currentDMTarget and NAChat.service and NAChat.service.SendPrivateMessage then
					ok = NAChat.service.SendPrivateMessage(NAChat.currentDMTarget, t)
				elseif NAChat.service and NAChat.service.SendMessage then
					ok = NAChat.service.SendMessage(t)
				end
			else
				if NAChat.activeGroupId and NAChat.service and NAChat.service.SendGroupMessage then
					ok = NAChat.service.SendGroupMessage(NAChat.activeGroupId, t)
				elseif NAChat.currentDMTarget and NAChat.service and NAChat.service.SendPrivateMessage then
					ok = NAChat.service.SendPrivateMessage(NAChat.currentDMTarget, t)
				elseif NAChat.service and NAChat.service.SendMessage then
					ok = NAChat.service.SendMessage(t)
				end
			end

			if not ok then
				originalIO.setStatus("NA Chat: failed to send", STATUS_COLORS.err)
			end

			clearTyping()
			return ok
		end

		if sendBtn then
			MouseButtonFix(sendBtn, function()
				local pendingText = inputBox and inputBox.Text or ""
				if inputBox then
					inputBox.Text = ""
				end
				Defer(function()
					local ok = sendMessage(pendingText)
					if ok == false and inputBox and inputBox.Text == "" then
						inputBox.Text = pendingText
					end
				end)
			end)
		end

		if inputBox then
			inputBox.ClearTextOnFocus = false
			inputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local txt = inputBox.Text or ""
				txt = txt:match("^%s*(.-)%s*$") or ""
				if txt ~= "" then
					noteLocalTyping()
				end
			end)
			inputBox.FocusLost:Connect(function(enter)
				if enter then
					local pendingText = inputBox.Text
					inputBox.Text = ""
					Defer(function()
						local ok = sendMessage(pendingText)
						if ok == false and inputBox and inputBox.Text == "" then
							inputBox.Text = pendingText
						end
					end)
				end
			end)
		end

		if clearBtn and chatScroll then
			MouseButtonFix(clearBtn, function()
				clearComposeMode()
				conversationHistory[NAChat.activeConversation] = {}
				renderConversation(true)
			end)
		end

		if reconnectBtn and MouseButtonFix then
			MouseButtonFix(reconnectBtn, function()
				if NAmanage and type(NAmanage.NASettingsSet) == "function" then
					pcall(NAmanage.NASettingsSet, "naChatDisconnected", false)
				end
				refreshDisconnectButton()
				local svc = NAChat.service
				if svc and svc.Disconnect then
					pcall(svc.Disconnect)
				end
				NAChat.connecting = false
				NAChat.serverIsAdmin = false
				NAChat.permanentFailureReason = nil
				resetReconnectBackoff()
				connect()
			end)
		end

		if chatTab and MouseButtonFix then
			MouseButtonFix(chatTab, function()
				switchTab("chat")
			end)
		end

		if usersTab and MouseButtonFix then
			MouseButtonFix(usersTab, function()
				switchTab("users")
			end)
		end

		if settingsBtn and MouseButtonFix then
			styleChatTab(settingsBtn, false)
			MouseButtonFix(settingsBtn, function()
				if NAChat.activeTab ~= "chat" then
					switchTab("chat")
				end
				toggleChatSettingsPopup()
			end)
		end

		if disconnectBtn then
			refreshDisconnectButton()
			MouseButtonFix(disconnectBtn, function()
				local disabled = not isChatDisconnectedPreference()
				if NAmanage and type(NAmanage.NASettingsSet) == "function" then
					pcall(NAmanage.NASettingsSet, "naChatDisconnected", disabled)
				end
				refreshDisconnectButton()
				resetReconnectBackoff()
				if disabled then
					local svc = NAChat.service
					if svc and svc.Disconnect then
						pcall(svc.Disconnect)
					end
					NAChat.users = {}
					NAChat.usersFetchInFlight = false
					if usersScroll then
						updateUsersList({})
					end
					originalIO.setStatus("NA Chat: Disconnected (disabled)", STATUS_COLORS.info)
				else
					NAChat.connecting = false
					connect()
				end
			end)
		end

		if visibilityBtn then
			MouseButtonFix(visibilityBtn, function()
				originalIO.setHiddenState(not NAChat.isHidden, false)
			end)
		end

		if gameActivityBtn then
			local gameActivityDebounce = false

			refreshGameActivityButton = function(enabledOverride)
				local enabled = enabledOverride
				if type(enabled) ~= "boolean" then
					enabled = _G.NAChatGameActivityEnabled()
				end
				styleChatToggle(gameActivityBtn, enabled == true, "Activity  •  On", "Activity  •  Off")
			end

			refreshGameActivityButton()

			MouseButtonFix(gameActivityBtn, function()
				if gameActivityDebounce then
					return
				end
				gameActivityDebounce = true

				local settings = NAmanage.NASettingsEnsure()
				local current = settings.naChatGameActivity
				if type(current) ~= "boolean" then
					current = true
				end
				local enabled = not current
				NAmanage.NASettingsSet("naChatGameActivity", enabled)
				refreshGameActivityButton()

				local okSvc, svc = pcall(function()
					return NAChat.service
				end)
				local targetHidden = not enabled
				local connected = okSvc and svc and type(svc.IsConnected) == "function" and svc.IsConnected() == true
				if connected and type(svc.SetActivityHidden) == "function" then
					local okSet, result = pcall(svc.SetActivityHidden, targetHidden)
					if not (okSet and result == true) then
						originalIO.setStatus("NA Chat: activity preference saved; server update pending", STATUS_COLORS.info)
					end
				elseif not connected then
					originalIO.setStatus("NA Chat: activity preference saved", STATUS_COLORS.info)
				end

				Defer(function()
					Wait(0.2)
					gameActivityDebounce = false
				end)
			end)
		end

		if dmNotifBtn then
			local function refreshDmNotifButton()
				local enabled = isDmNotifyEnabled()
				styleChatToggle(dmNotifBtn, enabled, "DM Notifications  •  On", "DM Notifications  •  Off")
			end

			refreshDmNotifButton()

			MouseButtonFix(dmNotifBtn, function()
				local settings = NAmanage.NASettingsEnsure()
				local current = settings.naChatDmNotify
				if type(current) ~= "boolean" then
					current = true
				end
				local enabled = not current
				NAmanage.NASettingsSet("naChatDmNotify", enabled)
				NAStuff.dmNotificationsEnabled = enabled
				refreshDmNotifButton()
			end)
		end

		Spawn(function()
			while true do
				Wait(15)

				refreshStatus()

				local svc = NAChat.service
				local staleUsers = NAChat.lastUsersUpdateAt <= 0 or (os.clock() - NAChat.lastUsersUpdateAt) >= 30
				if staleUsers and NAChat.activeTab == "users" and svc and svc.IsConnected and svc.IsConnected() and not isChatUiSuppressed() then
					requestUsersList()
				end
			end
		end)

		local initialHidden = false
		if NAmanage and type(NAmanage.NASettingsGet) == "function" then
			local ok, saved = pcall(NAmanage.NASettingsGet, "naChatHidden")
			if ok and saved ~= nil then
				initialHidden = saved == true
			end
		end

		local function isLocalAdmin()
			if NAChat.serverIsAdmin == true then
				return true
			end
			local lp = Players and Players.LocalPlayer
			if not lp then
				return false
			end
			local admins = _na_env and _na_env.NAadminsLol
			if type(admins) ~= "table" then
				return false
			end
			const userId = tonumber(lp.UserId)
			for _, id in admins do
				if userId and userId == tonumber(id) then
					return true
				end
			end
			return false
		end

		local function ensureAdminTabUI()
			if not chatFrame then
				return
			end

			if not adminTab and usersTab and usersTab.Parent then
				adminTab = usersTab.Parent:FindFirstChild("AdminTab")
			end

			if not adminFrame then
				local container = NAUIMANAGER and NAUIMANAGER.NAchatContent
				if container and usersScroll then
					adminFrame = container:FindFirstChild("AdminFrame")
					if not adminFrame then
						adminFrame = InstanceNew("Frame", container)
						adminFrame.Name = "AdminFrame"
						adminFrame.BackgroundColor3 = Color3.fromRGB(24, 26, 36)
						adminFrame.BackgroundTransparency = 0.02
						local adminCorner = InstanceNew("UICorner", adminFrame)
						adminCorner.CornerRadius = UDim.new(0, 10)
						ensureChatStroke(adminFrame, CHAT_ACCENT, 0.42)
					end

					syncAdminFrameLayout()

					for _, child in adminFrame:GetChildren() do
						child:Destroy()
					end

					local title = InstanceNew("TextLabel", adminFrame)
					title.Name = "AdminTitle"
					title.BackgroundTransparency = 1
					title.Size = UDim2.new(1, -12, 0, 24)
					title.Position = UDim2.new(0, 12, 0, 10)
					title.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					title.TextSize = 16
					title.TextXAlignment = Enum.TextXAlignment.Left
					title.TextColor3 = Color3.fromRGB(220, 220, 230)
					title.Text = "Moderation console"

					local subtitle = InstanceNew("TextLabel", adminFrame)
					subtitle.Name = "AdminSubtitle"
					subtitle.BackgroundTransparency = 1
					subtitle.Size = UDim2.new(1, -20, 0, 18)
					subtitle.Position = UDim2.new(0, 12, 0, 34)
					subtitle.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					subtitle.TextSize = 12
					subtitle.TextXAlignment = Enum.TextXAlignment.Left
					subtitle.TextColor3 = Color3.fromRGB(151, 155, 177)
					subtitle.Text = "Manage mutes, bans, device bans, purge, and DM audit"

					local function makeInputBox(parent, placeholder, size, pos)
						local box = InstanceNew("TextBox", parent)
						box.BorderSizePixel = 0
						box.BackgroundColor3 = Color3.fromRGB(34, 36, 49)
						box.BackgroundTransparency = 0.02
						box.TextColor3 = Color3.fromRGB(234, 234, 244)
						box.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
						box.TextSize = 14
						box.PlaceholderColor3 = Color3.fromRGB(142, 146, 167)
						box.TextXAlignment = Enum.TextXAlignment.Left
						box.TextWrapped = false
						box.ClearTextOnFocus = false
						box.Text = ""
						box.Size = size
						box.Position = pos
						box.PlaceholderText = placeholder or ""
						local corner = InstanceNew("UICorner", box)
						corner.CornerRadius = UDim.new(0, 8)
						local stroke = InstanceNew("UIStroke", box)
						stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						stroke.Thickness = 1.5
						stroke.Color = NAUISTROKER or DEFAULT_UI_STROKE_COLOR or Color3.fromRGB(154, 99, 255)
						NAgui.RegisterColoredStroke(stroke)
						NAgui.RegisterStrokesFrom(box)
						return box
					end

					local function makeActionButton(parent, text, pos, size, color)
						local btn = InstanceNew("TextButton", parent)
						btn.BorderSizePixel = 0
						btn.BackgroundTransparency = 0.04
						btn.BackgroundColor3 = color or Color3.fromRGB(54, 54, 64)
						btn.TextColor3 = Color3.fromRGB(234, 234, 244)
						btn.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
						btn.TextSize = 14
						btn.AutoButtonColor = false
						btn.Text = text
						btn.Position = pos
						btn.Size = size
						local c = InstanceNew("UICorner", btn)
						c.CornerRadius = UDim.new(0, 8)
						local s = InstanceNew("UIStroke", btn)
						s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
						s.Thickness = 1.5
						s.Color = NAUISTROKER or DEFAULT_UI_STROKE_COLOR or Color3.fromRGB(154, 99, 255)
						NAgui.RegisterColoredStroke(s)
						NAgui.RegisterStrokesFrom(btn)
						return btn
					end

					local userBox = makeInputBox(
						adminFrame,
						"Username or display name",
						UDim2.new(0.36, -12, 0, 32),
						UDim2.new(0, 10, 0, 58)
					)
					userBox.Name = "AdminUserInput"

					local durBox = makeInputBox(
						adminFrame,
						"Duration (sec)",
						UDim2.new(0.18, -6, 0, 32),
						UDim2.new(0.36, 0, 0, 58)
					)
					durBox.Name = "AdminMuteDurationInput"

					local reasonBox = makeInputBox(
						adminFrame,
						"Reason (optional)",
						UDim2.new(1, -20, 0, 32),
						UDim2.new(0, 10, 0, 96)
					)
					reasonBox.Name = "AdminMuteReasonInput"

					local muteBtn = makeActionButton(
						adminFrame,
						"Mute",
						UDim2.new(0.54, 6, 0, 58),
						UDim2.new(0.11, -4, 0, 32),
						CHAT_ON
					)
					muteBtn.Name = "AdminMuteButton"

					local banBtn = makeActionButton(
						adminFrame,
						"Ban",
						UDim2.new(0.65, 2, 0, 58),
						UDim2.new(0.11, -4, 0, 32),
						CHAT_WARN
					)
					banBtn.Name = "AdminBanButton"

					local unmuteBtn = makeActionButton(
						adminFrame,
						"Unmute",
						UDim2.new(0.76, -2, 0, 58),
						UDim2.new(0.11, -4, 0, 32),
						Color3.fromRGB(57, 76, 113)
					)
					unmuteBtn.Name = "AdminUnmuteButton"

					local unbanBtn = makeActionButton(
						adminFrame,
						"Unban",
						UDim2.new(0.87, -2, 0, 58),
						UDim2.new(0.11, -4, 0, 32),
						CHAT_DANGER
					)
					unbanBtn.Name = "AdminUnbanButton"

					local hwidBanBtn = makeActionButton(
						adminFrame,
						"HWID Ban",
						UDim2.new(0, 10, 0, 134),
						UDim2.new(0.2, -4, 0, 32),
						CHAT_WARN
					)
					hwidBanBtn.Name = "AdminHWIDBanButton"

					local hwidUnbanBtn = makeActionButton(
						adminFrame,
						"HWID Unban",
						UDim2.new(0.2, 8, 0, 134),
						UDim2.new(0.22, -4, 0, 32),
						Color3.fromRGB(57, 76, 113)
					)
					hwidUnbanBtn.Name = "AdminHWIDUnbanButton"

					local purgeCountBox = makeInputBox(
						adminFrame,
						"Purge count",
						UDim2.new(0.22, -4, 0, 32),
						UDim2.new(0.42, 6, 0, 134)
					)
					purgeCountBox.Name = "AdminPurgeCountInput"

					local purgeBtn = makeActionButton(
						adminFrame,
						"Purge",
						UDim2.new(0.64, 4, 0, 134),
						UDim2.new(0.36, -14, 0, 32),
						CHAT_DANGER
					)
					purgeBtn.Name = "AdminPurgeButton"

					local adminTagToggleBtn = makeActionButton(
						adminFrame,
						"Admin tag: On",
						UDim2.new(0, 10, 0, 172),
						UDim2.new(0.5, -15, 0, 32),
						CHAT_ON
					)
					adminTagToggleBtn.Name = "AdminTagToggleButton"

					local adminRainbowToggleBtn = makeActionButton(
						adminFrame,
						"Rainbow messages: On",
						UDim2.new(0.5, 5, 0, 172),
						UDim2.new(0.5, -15, 0, 32),
						CHAT_ON
					)
					adminRainbowToggleBtn.Name = "AdminRainbowToggleButton"

					refreshAdminAppearanceSettingsUI = function()
						local tagEnabled = NAmanage.NAChat_GetShowAdminTag()
						local rainbowEnabled = NAmanage.NAChat_GetAdminRainbowMessages()
						adminTagToggleBtn.Text = tagEnabled and "Admin tag: On" or "Admin tag: Off"
						adminTagToggleBtn.BackgroundColor3 = tagEnabled and CHAT_ON or CHAT_OFF
						adminRainbowToggleBtn.Text = rainbowEnabled and "Rainbow messages: On" or "Rainbow messages: Off"
						adminRainbowToggleBtn.BackgroundColor3 = rainbowEnabled and CHAT_ON or CHAT_OFF
					end
					refreshAdminAppearanceSettingsUI()

					local bannedLabel = InstanceNew("TextLabel", adminFrame)
					bannedLabel.Name = "AdminAccessLabel"
					bannedLabel.BackgroundTransparency = 1
					bannedLabel.Size = UDim2.new(1, -20, 0, 20)
					bannedLabel.Position = UDim2.new(0, 12, 0, 210)
					bannedLabel.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
					bannedLabel.TextSize = 14
					bannedLabel.TextXAlignment = Enum.TextXAlignment.Left
					bannedLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
					bannedLabel.Text = "Access list"

					local banScroll = InstanceNew("ScrollingFrame", adminFrame)
					banScroll.Name = "AdminBanList"
					banScroll.BackgroundTransparency = 1
					banScroll.BorderSizePixel = 0
					banScroll.Size = UDim2.new(1, -20, 1, -242)
					banScroll.Position = UDim2.new(0, 10, 0, 236)
					banScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
					banScroll.ScrollBarThickness = 3
					banScroll.ScrollBarImageColor3 = Color3.fromRGB(104, 104, 114)

					local layout = InstanceNew("UIListLayout", banScroll)
					layout.FillDirection = Enum.FillDirection.Vertical
					layout.SortOrder = Enum.SortOrder.LayoutOrder
					layout.Padding = UDim.new(0, 4)

					local function normalizeName(name)
						return Lower(tostring(name or ""))
					end

					local function addBannedUser(name)
						local candidate = tostring(name or "")
						if candidate == "" then
							return
						end
						local normalized = normalizeName(candidate)
						local list = adminState.banned or {}
						for _, existing in list do
							if normalizeName(existing) == normalized then
								return
							end
						end
						Insert(list, candidate)
						adminState.banned = list
						if adminFrameUpdateBanList then
							adminFrameUpdateBanList()
						end
					end

					local function removeBannedUser(name)
						local candidate = tostring(name or "")
						if candidate == "" then
							return
						end
						local normalized = normalizeName(candidate)
						local list = adminState.banned or {}
						local removed = false
						for i = #list, 1, -1 do
							if normalizeName(list[i]) == normalized then
								table.remove(list, i)
								removed = true
							end
						end
						if removed then
							adminState.banned = list
							if adminFrameUpdateBanList then
								adminFrameUpdateBanList()
							end
						end
					end

					local function updateBanList()
						if not banScroll then
							return
						end
						for _, child in banScroll:GetChildren() do
							if child:IsA("Frame") then
								child:Destroy()
							end
						end

						local order = 0

						local function addHeader(text)
							order += 1
							local header = InstanceNew("Frame", banScroll)
							header.Size = UDim2.new(1, 0, 0, 20)
							header.BackgroundTransparency = 1
							header.LayoutOrder = order
							local lbl = InstanceNew("TextLabel", header)
							lbl.BackgroundTransparency = 1
							lbl.Size = UDim2.new(1, -6, 1, 0)
							lbl.Position = UDim2.new(0, 6, 0, 0)
							lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
							lbl.TextSize = 13
							lbl.TextXAlignment = Enum.TextXAlignment.Left
							lbl.TextColor3 = Color3.fromRGB(171, 176, 201)
							lbl.Text = text
						end

						local function addEmptyRow(text)
							order += 1
							local row = InstanceNew("Frame", banScroll)
							row.Size = UDim2.new(1, 0, 0, 30)
							row.BackgroundColor3 = Color3.fromRGB(31, 33, 45)
							row.BackgroundTransparency = 0.2
							row.LayoutOrder = order
							local emptyCorner = InstanceNew("UICorner", row)
							emptyCorner.CornerRadius = UDim.new(0, 7)
							ensureChatStroke(row, Color3.fromRGB(70, 73, 96), 0.76)
							local lbl = InstanceNew("TextLabel", row)
							lbl.BackgroundTransparency = 1
							lbl.Size = UDim2.new(1, -6, 1, 0)
							lbl.Position = UDim2.new(0, 10, 0, 0)
							lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
							lbl.TextSize = 13
							lbl.TextXAlignment = Enum.TextXAlignment.Left
							lbl.TextColor3 = Color3.fromRGB(180, 180, 194)
							lbl.Text = text
						end

						addHeader("Muted users")
						local nowEpoch = os.time()
						local muted = {}
						for _, entry in adminState.muted or {} do
							if type(entry) == "table" then
								local uname = tostring(entry.username or "")
								local untilEpoch = tonumber(entry.untilEpoch)
								local reason = tostring(entry.reason or "")
								if uname ~= "" then
									if not untilEpoch or untilEpoch > nowEpoch then
										Insert(muted, { username = uname, untilEpoch = untilEpoch, reason = reason })
									end
								end
							end
						end
						table.sort(muted, function(a, b)
							return (tonumber(a.untilEpoch) or math.huge) < (tonumber(b.untilEpoch) or math.huge)
						end)
						if #muted == 0 then
							addEmptyRow("None")
						else
							for _, entry in muted do
								order += 1
								local row = InstanceNew("Frame", banScroll)
								row.Size = UDim2.new(1, 0, 0, 38)
								row.BackgroundColor3 = CHAT_SURFACE_MUTED
								row.BackgroundTransparency = 0.04
								row.LayoutOrder = order
								local rowCorner = InstanceNew("UICorner", row)
								rowCorner.CornerRadius = UDim.new(0, 7)
								ensureChatStroke(row, Color3.fromRGB(73, 76, 101), 0.7)

								local uname = tostring(entry.username or "")
								local untilEpoch = tonumber(entry.untilEpoch)
								local reason = tostring(entry.reason or "")
								local remaining = untilEpoch and (untilEpoch - os.time()) or nil

								local labelText = uname
								if remaining then
									labelText = labelText.." - "..formatDurationSeconds(remaining).." left"
								end
								if reason ~= "" then
									labelText = labelText.." - "..reason
								end

								local lbl = InstanceNew("TextLabel", row)
								lbl.BackgroundTransparency = 1
								lbl.Size = UDim2.new(0.72, -6, 1, 0)
								lbl.Position = UDim2.new(0, 6, 0, 0)
								lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
								lbl.TextSize = 13
								lbl.TextXAlignment = Enum.TextXAlignment.Left
								lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
								lbl.TextWrapped = true
								lbl.Text = labelText

								local unmuteBtnRow = InstanceNew("TextButton", row)
								unmuteBtnRow.Size = UDim2.new(0.22, 0, 0, 24)
								unmuteBtnRow.Position = UDim2.new(0.78, -6, 0.5, -12)
								unmuteBtnRow.BackgroundColor3 = Color3.fromRGB(57, 76, 113)
								unmuteBtnRow.BackgroundTransparency = 0.04
								unmuteBtnRow.AutoButtonColor = false
								unmuteBtnRow.TextColor3 = Color3.fromRGB(255, 255, 255)
								unmuteBtnRow.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
								unmuteBtnRow.TextSize = 12
								unmuteBtnRow.Text = "Unmute"
								local ubCorner = InstanceNew("UICorner", unmuteBtnRow)
								ubCorner.CornerRadius = UDim.new(0, 7)
								ensureChatStroke(unmuteBtnRow, Color3.fromRGB(118, 153, 222), 0.35)

								if MouseButtonFix then
									MouseButtonFix(unmuteBtnRow, function()
										local svc = NAChat.service
										if svc and svc.SendAdminAction then
											svc.SendAdminAction("unmute", uname)
										end
									end)
								end
							end
						end

						addHeader("Banned users")
						local list = adminState.banned or {}
						if #list == 0 then
							addEmptyRow("None")
						else
							for _, name in list do
								order += 1
								local row = InstanceNew("Frame", banScroll)
								row.Size = UDim2.new(1, 0, 0, 34)
								row.BackgroundColor3 = CHAT_SURFACE_MUTED
								row.BackgroundTransparency = 0.04
								row.LayoutOrder = order
								local rowCorner = InstanceNew("UICorner", row)
								rowCorner.CornerRadius = UDim.new(0, 7)
								ensureChatStroke(row, Color3.fromRGB(73, 76, 101), 0.7)

								local lbl = InstanceNew("TextLabel", row)
								lbl.BackgroundTransparency = 1
								lbl.Size = UDim2.new(0.6, -6, 1, 0)
								lbl.Position = UDim2.new(0, 6, 0, 0)
								lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
								lbl.TextSize = 14
								lbl.TextXAlignment = Enum.TextXAlignment.Left
								lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
								lbl.Text = tostring(name)

								local unbanBtn = InstanceNew("TextButton", row)
								unbanBtn.Size = UDim2.new(0.2, 0, 0, 22)
								unbanBtn.Position = UDim2.new(0.8, -6, 0.5, -11)
								unbanBtn.BackgroundColor3 = CHAT_DANGER
								unbanBtn.BackgroundTransparency = 0.04
								unbanBtn.AutoButtonColor = false
								unbanBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
								unbanBtn.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
								unbanBtn.TextSize = 12
								unbanBtn.Text = "Unban"
								local ubCorner = InstanceNew("UICorner", unbanBtn)
								ubCorner.CornerRadius = UDim.new(0, 7)
								ensureChatStroke(unbanBtn, Color3.fromRGB(210, 104, 127), 0.35)

								if MouseButtonFix then
									MouseButtonFix(unbanBtn, function()
										local svc = NAChat.service
										if svc and svc.SendAdminAction then
											svc.SendAdminAction("unban", name)
											removeBannedUser(name)
										end
									end)
								end
							end
						end

						addHeader("HWID bans")
						local hwidList = adminState.hwidBanned or {}
						if #hwidList == 0 then
							addEmptyRow("None")
						else
							for _, entry in hwidList do
								if type(entry) == "table" then
									order += 1
									local row = InstanceNew("Frame", banScroll)
									row.Size = UDim2.new(1, 0, 0, 38)
									row.BackgroundColor3 = CHAT_SURFACE_MUTED
									row.BackgroundTransparency = 0.04
									row.LayoutOrder = order
									local rowCorner = InstanceNew("UICorner", row)
									rowCorner.CornerRadius = UDim.new(0, 7)
									ensureChatStroke(row, Color3.fromRGB(73, 76, 101), 0.7)

									local users = type(entry.users) == "table" and entry.users or {}
									local names = #users > 0 and table.concat(users, ", ") or "Unknown user"
									local fingerprint = tostring(entry.fingerprint or "")
									local labelText = names
									if fingerprint ~= "" then
										labelText = labelText.." - "..fingerprint
									end

									local lbl = InstanceNew("TextLabel", row)
									lbl.BackgroundTransparency = 1
									lbl.Size = UDim2.new(0.72, -6, 1, 0)
									lbl.Position = UDim2.new(0, 6, 0, 0)
									lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
									lbl.TextSize = 13
									lbl.TextXAlignment = Enum.TextXAlignment.Left
									lbl.TextColor3 = Color3.fromRGB(230, 230, 240)
									lbl.TextWrapped = true
									lbl.Text = labelText

									local removeBtn = InstanceNew("TextButton", row)
									removeBtn.Size = UDim2.new(0.22, 0, 0, 24)
									removeBtn.Position = UDim2.new(0.78, -6, 0.5, -12)
									removeBtn.BackgroundColor3 = CHAT_DANGER
									removeBtn.BackgroundTransparency = 0.04
									removeBtn.AutoButtonColor = false
									removeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
									removeBtn.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
									removeBtn.TextSize = 12
									removeBtn.Text = "Unban"
									local removeCorner = InstanceNew("UICorner", removeBtn)
									removeCorner.CornerRadius = UDim.new(0, 7)
									ensureChatStroke(removeBtn, Color3.fromRGB(210, 104, 127), 0.35)

									if MouseButtonFix then
										MouseButtonFix(removeBtn, function()
											local target = fingerprint
											if target == "" and #users > 0 then
												target = tostring(users[1])
											end
											local svc = NAChat.service
											if target ~= "" and svc and svc.SendAdminAction then
												svc.SendAdminAction("unhwid_ban", target)
											end
										end)
									end
								end
							end
						end

						addHeader("Recent DMs (admin audit)")
						local dmLog = adminState.dmLog or {}
						if #dmLog == 0 then
							addEmptyRow("None")
						else
							local first = math.max(1, #dmLog - 49)
							for index = #dmLog, first, -1 do
								local entry = dmLog[index]
								if type(entry) == "table" then
									order += 1
									local row = InstanceNew("Frame", banScroll)
									row.Size = UDim2.new(1, 0, 0, 46)
									row.BackgroundColor3 = Color3.fromRGB(31, 33, 45)
									row.BackgroundTransparency = 0.12
									row.LayoutOrder = order
									local rowCorner = InstanceNew("UICorner", row)
									rowCorner.CornerRadius = UDim.new(0, 7)
									ensureChatStroke(row, Color3.fromRGB(70, 73, 96), 0.76)

									local stamp = tonumber(entry.timestamp)
									local prefix = ""
									if stamp then
										local okDate, formatted = pcall(os.date, "%H:%M", stamp)
										if okDate and formatted then
											prefix = "["..tostring(formatted).."] "
										end
									end
									local text = prefix..tostring(entry.from or "?").." -> "..tostring(entry.to or "?")..": "..tostring(entry.message or "")

									local lbl = InstanceNew("TextLabel", row)
									lbl.BackgroundTransparency = 1
									lbl.Size = UDim2.new(1, -12, 1, -4)
									lbl.Position = UDim2.new(0, 6, 0, 2)
									lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
									lbl.TextSize = 12
									lbl.TextXAlignment = Enum.TextXAlignment.Left
									lbl.TextYAlignment = Enum.TextYAlignment.Center
									lbl.TextColor3 = Color3.fromRGB(218, 218, 231)
									lbl.TextWrapped = true
									lbl.Text = text
								end
							end
						end

						banScroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
					end

					adminFrameUpdateBanList = updateBanList
					syncAdminFrameLayout()
					adminFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
						syncAdminFrameLayout()
					end)

					if not adminListTickerActive then
						adminListTickerActive = true
						Spawn(function()
							while adminFrame and adminFrame.Parent do
								Wait(1)
								if adminFrameUpdateBanList and adminFrame and adminFrame.Parent and adminFrame.Visible and adminState and type(adminState.muted) == "table" and #adminState.muted > 0 then
									adminFrameUpdateBanList()
								end
							end
							adminListTickerActive = false
						end)
					end

					if MouseButtonFix then
						MouseButtonFix(adminTagToggleBtn, function()
							local previous = NAmanage.NAChat_GetShowAdminTag()
							local desired = not previous
							NAmanage.NAChat_SetSetting("naChatShowAdminTag", desired)
							if refreshAdminAppearanceSettingsUI then refreshAdminAppearanceSettingsUI() end
							local sent, sendErr = pushAdminPresentation(desired, nil)
							if not sent then
								NAmanage.NAChat_SetSetting("naChatShowAdminTag", previous)
								if refreshAdminAppearanceSettingsUI then refreshAdminAppearanceSettingsUI() end
								appendConversationMessage("public", "[NA Chat] Failed to update admin tag: "..tostring(sendErr or "unknown error"), STATUS_COLORS.err)
							end
						end)

						MouseButtonFix(adminRainbowToggleBtn, function()
							local previous = NAmanage.NAChat_GetAdminRainbowMessages()
							local desired = not previous
							NAmanage.NAChat_SetSetting("naChatAdminRainbowMessages", desired)
							if refreshAdminAppearanceSettingsUI then refreshAdminAppearanceSettingsUI() end
							local sent, sendErr = pushAdminPresentation(nil, desired)
							if not sent then
								NAmanage.NAChat_SetSetting("naChatAdminRainbowMessages", previous)
								if refreshAdminAppearanceSettingsUI then refreshAdminAppearanceSettingsUI() end
								appendConversationMessage("public", "[NA Chat] Failed to update rainbow messages: "..tostring(sendErr or "unknown error"), STATUS_COLORS.err)
							end
						end)

						local function resolveTargetOrWarn(actionLabel)
							local targetName = userBox.Text or ""
							targetName = targetName:match("^%s*(.-)%s*$") or ""
							if targetName ~= "" then
								local resolved = findUserByPrefix(targetName)
								if resolved then
									targetName = resolved
									userBox.Text = resolved
								end
							end
							if targetName == "" then
								local auto = getAdminActionTarget()
								if auto then
									targetName = auto
									userBox.Text = auto
								end
							end
							if targetName == "" then
								if DoNotif then
									DoNotif("NA Chat admin: enter a username to "..actionLabel..".", 2)
								end
								return nil
							end
							return targetName
						end

						MouseButtonFix(muteBtn, function()
							local targetName = resolveTargetOrWarn("mute")
							if not targetName then
								return
							end

							local duration = tonumber(durBox.Text) or 300
							local reason = ""
							if reasonBox then
								reason = tostring(reasonBox.Text or ""):match("^%s*(.-)%s*$") or ""
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("mute", targetName, duration, reason ~= "" and reason or nil)
							end
						end)

						MouseButtonFix(banBtn, function()
							local targetName = resolveTargetOrWarn("ban")
							if not targetName then
								return
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("ban", targetName)
								addBannedUser(targetName)
							end
						end)

						MouseButtonFix(unbanBtn, function()
							local targetName = resolveTargetOrWarn("unban")
							if not targetName then
								return
							end

							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("unban", targetName)
								removeBannedUser(targetName)
							end
						end)

						MouseButtonFix(unmuteBtn, function()
							local targetName = resolveTargetOrWarn("unmute")
							if not targetName then
								return
							end

							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("unmute", targetName)
							end
						end)

						MouseButtonFix(hwidBanBtn, function()
							local targetName = resolveTargetOrWarn("HWID ban")
							if not targetName then
								return
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("hwid_ban", targetName)
							end
						end)

						MouseButtonFix(hwidUnbanBtn, function()
							local targetName = resolveTargetOrWarn("remove HWID ban")
							if not targetName then
								return
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("unhwid_ban", targetName)
							end
						end)

						MouseButtonFix(purgeBtn, function()
							local count = math.floor(tonumber(purgeCountBox.Text) or 1)
							count = math.clamp(count, 1, 1000)
							purgeCountBox.Text = tostring(count)
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("purge", "", nil, nil, count)
							end
						end)
					end

					updateBanList()
					adminFrame.Visible = (NAChat.activeTab == "admin")
				end
			end
		end

		local function getAdminActionTarget()
			if NAChat.currentDMTarget and NAChat.currentDMTarget ~= "" then
				return NAChat.currentDMTarget
			end
			if usersSearchBox and usersSearchBox.Text and usersSearchBox.Text ~= "" then
				local resolved = findUserByPrefix(usersSearchBox.Text)
				if resolved then
					return resolved
				end
			end
			return nil
		end

		local function findTargets(spec)
			spec = Lower(tostring(spec or ""))
			if spec == "" then
				return nil
			end

			if spec == "all" or spec == "*" then
				return "all"
			end

			local matchId = nil
			local len = #spec

			for _, info in NAChat.users or {} do
				if type(info) == "table" then
					local uname = Lower(tostring(info.username or ""))
					local uid = tonumber(info.userId)
					if uid and Sub(uname, 1, len) == spec then
						matchId = uid
						break
					end
				end
			end

			return matchId
		end

		refreshAdminTabUI = function()
			if isLocalAdmin() then
				ensureAdminTabUI()
				if adminTab then
					adminTab.Visible = true
					if not adminTabBound and MouseButtonFix then
						adminTabBound = true
						MouseButtonFix(adminTab, function()
							switchTab("admin")
						end)
					end
				end
			else
				if NAChat.activeTab == "admin" then
					switchTab("chat")
				end
				local tabsContainer = chatFrame and chatFrame:FindFirstChild("Tabs")
				local tab = tabsContainer and tabsContainer:FindFirstChild("AdminTab")
				if tab then
					tab.Visible = false
				end
				if adminFrame then
					adminFrame.Visible = false
				end
				adminTab = nil
				adminFrame = nil
				adminTabBound = false
				refreshAdminAppearanceSettingsUI = nil
			end
		end
		refreshAdminTabUI()

		if isLocalAdmin() then
		NAmanage.NAChatTakeAnonymousFlag = function(parts)
			local anonymous = false
			for i = #parts, 1, -1 do
				local value = Lower(tostring(parts[i] or ""))
				if value == "--anon" or value == "--anonymous" or value == "-a" then
					table.remove(parts, i)
					anonymous = true
				end
			end
			return anonymous
		end

		cmd.register({
			name = "nadisguise",
			aliases = { "nachatdisguise" },
			description = "Disguise your NA Chat appearance as another Roblox user",
			usage = "nadisguise <roblox username|off> (nachatdisguise)",
			requiresArguments = true,
			callback = function(username)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected() and svc.SetAdminDisguise) then
					return
				end
				username = tostring(username or "")
				if username == "" then
					return
				end
				svc.SetAdminDisguise(username)
			end,
		})

		cmd.register({
			name = "nacmd",
			aliases = { "naremote" },
			description = "Send a command to NA Chat user(s)",
			usage = "nacmd <target> <command> (naremote)",
			requiresArguments = true,
			callback = function(targetSpec, ...)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected()) then
					return
				end

				local args = { ... }
				if #args == 0 then
					return
				end

				local target = findTargets(targetSpec)
				if not target then
					return
				end

				if svc.SendRemoteCommand then
					svc.SendRemoteCommand(target, args)
				end
			end,
		})

		cmd.register({
			name = "naannouncement",
			aliases = { "naannc", "announcement" },
			description = "Send an announcement to all NA Chat users",
			usage = "naannouncement [--anon] <message> (naannc, announcement)",
			requiresArguments = true,
			callback = function(...)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected() and svc.SendAnnouncement) then
					return
				end

				local parts = { ... }
				local anonymous = NAmanage.NAChatTakeAnonymousFlag(parts)
				if #parts == 0 then
					return
				end

				local msg = Concat(parts, " ")
				svc.SendAnnouncement(msg, anonymous)
			end,
		})

		cmd.register({
			name = "nanotify",
			description = "Send a notification to NA Chat user(s)",
			usage = "nanotify <target> [duration] [--anon] <message>",
			requiresArguments = true,
			callback = function(targetSpec, ...)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected() and svc.SendNotify) then
					return
				end

				local parts = { ... }
				local anonymous = NAmanage.NAChatTakeAnonymousFlag(parts)
				if #parts == 0 then
					return
				end

				local target = findTargets(targetSpec)
				if not target then
					return
				end

				local duration = 5
				local msgStart = 1
				local maybeDur = tonumber(parts[1])
				if maybeDur and #parts >= 2 then
					duration = maybeDur
					msgStart = 2
				end

				local msgParts = {}
				for i = msgStart, #parts do
					msgParts[#msgParts + 1] = tostring(parts[i])
				end

				local msg = Concat(msgParts, " ")
				if msg == "" then
					return
				end

				svc.SendNotify(target, msg, duration, anonymous)
			end,
		})

		cmd.register({
			name = "nanotify2",
			description = "Send a window to NA Chat user(s)",
			usage = "nanotify2 <target> [--anon] <message>",
			requiresArguments = true,
			callback = function(targetSpec, ...)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected() and svc.SendNotify2) then
					return
				end

				local parts = { ... }
				local anonymous = NAmanage.NAChatTakeAnonymousFlag(parts)
				if #parts == 0 then
					return
				end

				local target = findTargets(targetSpec)
				if not target then
					return
				end

				local msg = Concat(parts, " ")
				if msg == "" then
					return
				end

				svc.SendNotify2(target, msg, anonymous)
			end,
		})

		cmd.register({
			name = "nanotify3",
			description = "Send a popup to NA Chat user(s)",
			usage = "nanotify3 <target> [--anon] <message>",
			requiresArguments = true,
			callback = function(targetSpec, ...)
				local svc = NAChat.service
				if not (svc and svc.IsConnected and svc.IsConnected() and svc.SendNotify3) then
					return
				end

				local parts = { ... }
				local anonymous = NAmanage.NAChatTakeAnonymousFlag(parts)
				if #parts == 0 then
					return
				end

				local target = findTargets(targetSpec)
				if not target then
					return
				end

				local msg = Concat(parts, " ")
				if msg == "" then
					return
				end

				svc.SendNotify3(target, msg, anonymous)
			end,
		})
		end

		switchTab("chat")
		originalIO.setHiddenState(initialHidden, true)
		resetReconnectBackoff()
		refreshDisconnectButton()
		connect()
	end
end
originalIO.runNACHAT()
