--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE-MIT.html
]]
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
	local messageTemplate = chatFrame and chatFrame:FindFirstChild("NAChatMessageTemplate")
	local conversationStyle = chatFrame and chatFrame:GetAttribute("NAChatConversationLayout") == true

	NAlib.disconnect("NAChatResponsive")
	NAlib.disconnect("NAChatWindowState")
	if chatFrame then
		local pending = false
		local queued = false
		local function refreshChatResponsive()
			pending = true
			if queued then return end
			queued = true
			Defer(function()
				queued = false
				if chatFrame.Parent then pending = not NAmanage.NAChat_ApplyResponsive(true) end
			end)
		end
		NAmanage.NAChat_ApplyResponsive(false)
		if NAmanage.NAChat_UpdateConversationLayout then
			NAlib.connect("NAChatResponsive", chatFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				NAmanage.NAChat_UpdateConversationLayout(chatFrame)
			end))
		end
		if NAStuff.NASCREENGUI then
			NAlib.connect("NAChatResponsive", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(refreshChatResponsive))
		end
		if NAUIMANAGER.AUTOSCALER then
			NAlib.connect("NAChatResponsive", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(refreshChatResponsive))
		end
		NAlib.connect("NAChatWindowState", chatFrame:GetPropertyChangedSignal("Size"):Connect(function()
			if NAmanage.GetAttr(chatFrame, "NAMenuTransition") == true or NAmanage.GetAttr(chatFrame, "NAMenuMinimized") == true then return end
			if NAmanage.GetAttr(chatFrame, "NAMenuMaximized") ~= true then
				NAmanage.ExecutorWindowSizing.Save(chatFrame, "NANAChatSavedSizeX", "NANAChatSavedSizeY")
			end
		end))
		NAlib.connect("NAChatWindowState", chatFrame:GetAttributeChangedSignal(NAmanage.GetSessionAttrKey("NAMenuTransition")):Connect(function()
			if NAmanage.GetAttr(chatFrame, "NAMenuTransition") == true or NAmanage.GetAttr(chatFrame, "NAMenuMinimized") == true then return end
			if pending then refreshChatResponsive() end
		end))
		NAmanage.NAChatNormalizeZIndex()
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
		if button:GetAttribute("NAChatNav") == true then
			button.BackgroundTransparency = selected and .14 or 1
			const title = button:FindFirstChild("NavLabel")
			const glyph = button:FindFirstChild("NavIcon")
			if title then title.TextColor3 = selected and Color3.fromRGB(247,248,255) or Color3.fromRGB(196,204,222) end
			if glyph then glyph.TextColor3 = selected and Color3.fromRGB(222,212,255) or Color3.fromRGB(167,178,197) end
			return
		end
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
		disconnectBtn = reconnectBtn:Clone()
		disconnectBtn.Name = "DisconnectButton"
		disconnectBtn.Visible = false
		disconnectBtn.Parent = reconnectBtn.Parent
		NAUIMANAGER.NAchatDisconnectButton = disconnectBtn
	end

	local function refreshDisconnectButton()
		styleChatToggle(disconnectBtn, isChatDisconnectedPreference(), "Connect", "Disconnect")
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
			activeChannelId = nil,
			sidebarMode = "public",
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
		NAChat.dmRecords = {}
		NAChat.drafts = {}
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
			if not scrollFrame then return 0, 0, 0, getUIScale() end
			const scale = math.max(0.01, NAmanage.GetUIScaleFactor(scrollFrame))
			const canvasY = math.max(0, scrollFrame.AbsoluteCanvasSize.Y / scale)
			const windowY = NAmanage.GetLogicalWindowSize(scrollFrame).Y
			const currentY = NAmanage.GetLogicalCanvasPosition(scrollFrame).Y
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
				sf.CanvasSize = UDim2.new(0, 0, 0, y / math.max(0.01, NAmanage.GetUIScaleFactor(sf)) + 8)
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
				if not st or st.prog or (NAmanage._scaleScrollPending and NAmanage._scaleScrollPending[sf]) then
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
			NAmanage.SetLogicalCanvasPosition(scrollFrame, 0, targetY)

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
				scheduledY = NAmanage.GetLogicalCanvasPosition(scrollFrame).Y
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
					currentY = NAmanage.GetLogicalCanvasPosition(scrollFrame).Y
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
			if h >= 24 then return ("%dd %dh %dm"):format(math.floor(h/24),h%24,m) end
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

			local color = baseStatusColor
			if typeof(color) ~= "Color3" then
				color = STATUS_COLORS.info
			end
			if typeof(color) ~= "Color3" then
				color = Color3.new(0.78, 0.78, 0.82)
			end
			const function updateLabel(label, value)
				if not label then return end
				if label.Text ~= value then label.Text = value end
				if typeof(color) == "Color3" and label.TextColor3 ~= color then
					label.TextColor3 = color
				end
			end
			updateLabel(statusLabel, text)
			const settingsStatus = NAStuff.NAChatRuntime and NAStuff.NAChatRuntime.SettingsStatus
			updateLabel(settingsStatus, baseStatusText or "")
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
		local INTEGRATION_URL = (type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatIntegrationUrl")) or "https://ltseverydayyou.github.io/Open-Cheating-Network/Client/NewClient.luau"
		local connect

		originalIO.setStatus = function(t, c)
			if t then
				baseStatusText = t
			end
			if typeof(c) == "Color3" then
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
				if typeof(color) == "Color3" then baseStatusColor = color end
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
		NAStuff.NAChatRuntime.SettingsStatus = NAUIMANAGER.NAchatSettingsPage and NAUIMANAGER.NAchatSettingsPage:FindFirstChild("ChatStatus")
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
		local settingsPage = nil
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
			if NAChat.currentDMTarget then return ("DM to %s..."):format(tostring(NAChat.currentDMTarget)) end
			if tostring(NAChat.activeConversation):match("^dm:") then return "Choose a user to send a DM" end
			if NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
				local channel=NAChat.groupChannel and NAChat.groupChannel(NAChat.groupRecords[tostring(NAChat.activeGroupId)],NAChat.activeChannelId)
				return channel and (channel.canSend~=false and ("Message #"..tostring(channel.name or "general").."...") or "You cannot send messages in this channel") or "No accessible channel"
		end
			if NAChat.currentDMTarget then
				return ("DM to %s..."):format(tostring(NAChat.currentDMTarget))
		end
			return "Message public chat (/w name)..."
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
			local bar = NAUIMANAGER and NAUIMANAGER.NAchatMessageBar
			local context=bar and bar:FindFirstChild("ComposeContext")
			local cancel=bar and bar:FindFirstChild("CancelCompose")
			if context and cancel then
				local mode = composeEditEntry and "Editing message" or (composeReplyEntry and ("Replying to "..formatChatIdentity(composeReplyEntry.displayName,composeReplyEntry.username))) or (NAChat.currentDMTarget and ("Private message to @"..NAChat.currentDMTarget))
				context.Text = mode or ""
				context.Visible = mode ~= nil
				cancel.Visible = mode ~= nil
				if statusLabel then statusLabel.Visible = true end
				if bar then bar.Size=UDim2.new(1,-4,0,mode and 94 or 72) end
				if chatScroll then chatScroll.Size=UDim2.new(1,-4,1,mode and -149 or -127) end
				if NAmanage.NAChat_UpdateConversationLayout then NAmanage.NAChat_UpdateConversationLayout(chatFrame) end
			end
		end

		local function clearComposeMode()
			composeReplyEntry = nil
			composeEditEntry = nil
			refreshComposePlaceholder()
		end

		NAChat.dateKey=function(timestamp)
			local value=tonumber(timestamp)
			return value and value>0 and os.date("%Y-%m-%d",math.floor(value)) or nil
		end
		NAChat.dateLabel=function(timestamp)
			local key=NAChat.dateKey(timestamp)
			if not key then return nil end
			local now=os.time()
			if key==NAChat.dateKey(now) then return "Today" end
			local yesterday=os.date("*t",now);yesterday.day-=1
			if key==NAChat.dateKey(os.time(yesterday)) then return "Yesterday" end
			return os.date("%B %d, %Y",math.floor(timestamp))
		end
		NAChat.sortDates=function(history)
			table.sort(history,function(a,b)
				local at,bt=tonumber(a.timestamp) or 0,tonumber(b.timestamp) or 0
				return at==bt and (tonumber(a.order)or 0)<(tonumber(b.order)or 0) or at<bt
			end)
			local previous
			for _,entry in history do
				local label
				if entry.kind=="chat" then
					local key=NAChat.dateKey(entry.timestamp)
					if key and previous~=key then label=NAChat.dateLabel(entry.timestamp) end
					previous=key or previous
				end
				if entry.dateLabel~=label then
					entry.dateLabel=label;entry.virtualHeight=nil;entry._naEstimateRevision=nil;entry._naHeightRevision=nil;entry._naRenderRevision=nil
				end
			end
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
				local stop=utf8.offset(replyMessage,94)
				if stop then
					replyMessage=replyMessage:sub(1,stop-1).."..."
				end
				replyMessage = escapeChatRichText(replyMessage)
				replyLine = '<font color="#9EA3B8">↪ '..replySender..": "..replyMessage.."</font>\n"
			end

			local editedMark = entry.edited and ' <font color="#9A9EAF">(edited)</font>' or ""
			if entry.pinned then editedMark..=' <font color="#E5C47B">[Pinned]</font>' end
			local chips={}
			for _,emoji in NAChat.reactionTypes or {} do
				local data=type(entry.reactions)=="table" and entry.reactions[emoji[1]]
				local count=type(data)=="table" and tonumber(data.count) or 0
				if count and count>0 then
					chips[#chips+1]='<font color="'..(data.own and "#C9B6FF" or "#AFB7C7")..'">'..emoji[2].." "..tostring(count).."</font>"
				end
			end
			if #chips>0 then editedMark..="\n"..table.concat(chips,"    ") end
			if conversationStyle and not NAmanage.NAChat_GetCompactMessages() then
				local gid=NAChat.groupScope(entry.conversationKey)
				local group=gid and NAChat.groupRecords[gid]
				local role,hex,rank=NAChat.topRole(group,entry.username)
				if role=="Owner" and prefix=="[OWNER] " then prefix="" end
				local badge=rank>0 and ('  <font size="11" color="#'..hex..'">'..escapeChatRichText(role)..'</font>') or ""
				local header = '<font color="#'..hex..'"><b>'..prefix..sender..'</b></font>'..badge
				return header..(timePrefix ~= "" and "   "..timePrefix or "").."\n"..replyLine..displayText..editedMark
			end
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
			local dateOffset=entry.dateLabel and 23 or 0
			local dateRow=lbl:FindFirstChild("DateSeparator")
			if entry.dateLabel and not dateRow and chatFrame:FindFirstChild("NAChatDateTemplate") then
				dateRow=chatFrame.NAChatDateTemplate:Clone()
				dateRow.Name="DateSeparator";dateRow.Parent=lbl
			end
			if dateRow then dateRow.Visible=entry.dateLabel~=nil;dateRow.Caption.Text=entry.dateLabel or "" end
			local avatarUserId = NAmanage.NAChat_GetEntryAvatarUserId(entry)
			local avatar = lbl:FindFirstChild("Avatar")
			if entry.kind=="chat" then
				if not avatar then
					avatar = InstanceNew("ImageLabel", lbl)
					avatar.Name = "Avatar"
					avatar.BackgroundTransparency = 1
					avatar.BorderSizePixel = 0
					avatar.ScaleType = Enum.ScaleType.Crop
					avatar.ZIndex = (tonumber(lbl.ZIndex) or 1) + 2
					local avatarCorner = InstanceNew("UICorner", avatar)
					avatarCorner.CornerRadius = UDim.new(1, 0)
					if not conversationStyle then ensureChatStroke(avatar, CHAT_ACCENT, 0.48) end
				end
				local avatarSize = compact and 26 or (conversationStyle and 34 or 30)
				avatar.Visible = true
				avatar.AnchorPoint = conversationStyle and not compact and Vector2.zero or Vector2.new(0,.5)
				avatar.Size = UDim2.fromOffset(avatarSize,avatarSize)
				avatar.Position = conversationStyle and not compact and UDim2.fromOffset(9,5+dateOffset) or UDim2.new(0,8,.5,dateOffset/2)
				avatar:SetAttribute("PortraitName",entry.displayName)
				NAChat.paintAvatar(avatar,entry.username,avatarUserId,true,entry.disguised)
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

			local roomy = conversationStyle and not compact
			local textLeft = entry.kind=="chat" and (compact and 42 or (roomy and 54 or 46)) or 10
			messageLabel.AnchorPoint = roomy and Vector2.zero or Vector2.new(0,.5)
			messageLabel.Position = roomy and UDim2.fromOffset(textLeft,4+dateOffset) or UDim2.new(0,textLeft,.5,dateOffset/2)
			messageLabel.Size = UDim2.new(1, -(textLeft + 10), 1, -8-dateOffset)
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
			textTarget.TextYAlignment = roomy and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center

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
			messageLabel.Size = UDim2.new(1, -(textLeft + 10), 1, -8-dateOffset)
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
			button.FontFace = NAmanage.uiBoldFont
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
			local key=entry.conversationKey
			local gid,cid=NAChat.groupScope(key)
			local svc=NAChat.service
			local scopeGroup=gid and NAChat.groupRecords[gid]
			if entry.messageId and svc and not key:match("^dm:") and NAChat.scopeAvailable(key) then
				if svc.ToggleReaction then actions[#actions+1]={"React",function()NAChat.openUtility("reactions",nil,entry)end,false} end
				if svc.SetPinned and (scopeGroup and NAChat.groupPermission(scopeGroup,"moderate_messages") or not scopeGroup and NAChat.serverIsAdmin) then
					actions[#actions+1]={entry.pinned and "Unpin message" or "Pin message",function()NAChat.utilityRequest("SetPinned",entry.messageId,not entry.pinned,gid,cid)end,false}
				end
			end
			if not entry.own and entry.username and inputBox then actions[#actions+1]={"Mention",function()
				local name=tostring(entry.username)
				if NAChat.validAvatarName(name) then inputBox.Text=inputBox.Text.." @"..name.." ";inputBox:CaptureFocus()end
			end,false} end
			local moderationTarget = tostring(entry.moderationUsername or entry.authorUsername or entry.username or "")
			if entry.username then actions[#actions+1]={"View profile",function()NAChat.showProfile(entry.username,{displayName=entry.displayName,userId=entry.avatarUserId or entry.userId})end,false} end
			if entry.messageId then actions[#actions + 1] = {"Reply", function()
				NAChat.currentDMTarget = nil
				composeEditEntry = nil
				composeReplyEntry = entry
				refreshComposePlaceholder()
				if inputBox then
					pcall(function() inputBox:CaptureFocus() end)
				end
			end, false} end
			if not entry.own and tostring(entry.username or "") ~= "" then
				actions[#actions + 1] = {"DM", function()
					NAChat.openDM(tostring(entry.username))
					originalIO.setStatus(("NA Chat: DM -> %s"):format(tostring(entry.username)), STATUS_COLORS.blue)
					if inputBox then
						pcall(function() inputBox:CaptureFocus() end)
					end
				end, false}
			end
			if NAChat.serverIsAdmin and not entry.own and moderationTarget~="" then
				actions[#actions+1]={"Moderate user",function()
					if NAChat.openModeration then NAChat.openModeration(moderationTarget) end
				end,false}
			end
			if entry.own and entry.messageId then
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
			end
			local group = NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local owner = group and NAChat.groupOwner and NAChat.groupOwner(group)
			if (entry.own or (group and (owner or (group.permissions and group.permissions.moderate_messages==true))) or (not group and NAChat.serverIsAdmin)) and entry.messageId then
				actions[#actions + 1] = {"Delete", function()
					local svc = NAChat.service
					if svc and type(svc.DeleteMessage) == "function" then
						local groupId,channelId = NAChat.groupScope(entry.conversationKey)
						local ok, result = pcall(svc.DeleteMessage, entry.messageId, groupId,channelId)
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

			local menu = InstanceNew("ScrollingFrame", chatFrame)
			messageContextMenu = menu
			menu.Name = "NAChatMessageMenu"
			const menuHeight = #actions * 31 + 8
			menu.CanvasSize = UDim2.fromOffset(0, menuHeight)
			menu.ScrollingDirection = Enum.ScrollingDirection.Y
			menu.ScrollBarThickness = 3
			menu.BackgroundColor3 = CHAT_SURFACE
			menu.BackgroundTransparency = 0.02
			menu.BorderSizePixel = 0
			menu.ZIndex = 301
			local corner = InstanceNew("UICorner", menu)
			corner.CornerRadius = UDim.new(0, 8)
			ensureChatStroke(menu, CHAT_ACCENT, 0.28)

			const framePos = chatFrame.AbsolutePosition
			const scale = math.max(NAmanage.GetUIScaleFactor(chatFrame), 0.01)
			const frameSize = chatFrame.AbsoluteSize / scale
			const height = math.clamp(frameSize.Y - 50, 1, menuHeight)
			const width = math.clamp(frameSize.X - 12, 1, 156)
			const px = inputPosition and (inputPosition.X - framePos.X) / scale or 20
			const py = inputPosition and (inputPosition.Y - framePos.Y) / scale or 80
			const x = math.clamp(px, 6, math.max(6, frameSize.X - width - 6))
			const y = math.clamp(py, 44, math.max(44, frameSize.Y - height - 6))
			menu.Size = UDim2.fromOffset(width, height)
			menu.Position = UDim2.fromOffset(x, y)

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
				NAmanage.NAChat_SetSurface(lbl,conversationStyle and 1 or .05)
				if entry._naRenderRevision ~= rt.RenderRevision then refreshChatEntry(entry) end
				if entry.frame ~= lbl or not lbl.Parent or (gen and rt.VirtualGeneration ~= gen) then return nil end
				return lbl
			end
			if entry.frame then NAmanage.NAChat_ReleaseLabel(entry) end
			const lbl = messageTemplate and messageTemplate:Clone() or InstanceNew("TextButton")
			lbl.Name = "NAChatMessage"
			lbl.Visible = false
			lbl.Size = UDim2.new(1,-6,0,tonumber(entry.virtualHeight) or 24)
			lbl.Position = UDim2.new(0,3,0,math.max(0,tonumber(rowY) or 0))
			lbl.BackgroundColor3 = CHAT_SURFACE
			lbl.BackgroundTransparency = conversationStyle and 1 or .05
			lbl.BorderSizePixel = 0
			lbl.ClipsDescendants = true
			lbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json",Enum.FontWeight.Regular,Enum.FontStyle.Normal)
			lbl.Text = ""
			lbl.LayoutOrder = entry.order or 0
			lbl.AutoButtonColor = false
			lbl:SetAttribute("NAChatMessageRow",true)
			if not conversationStyle then
				const cr = InstanceNew("UICorner",lbl)
				cr.CornerRadius = UDim.new(0,8)
				ensureChatStroke(lbl,Color3.fromRGB(69,72,96),0.72)
			end
			entry.frame = lbl
			lbl.Parent = chatScroll
			NAmanage.NAChat_SetSurface(lbl,conversationStyle and 1 or .05)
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

		local function conversationKey(groupId,channelId)
			if not groupId then return "public" end
			local channel=tostring(channelId or "general")
			return "group:"..tostring(groupId)..(channel~="general" and (":"..channel) or "")
		end
		NAChat.groupScope=function(key)
			local group,channel=tostring(key or ""):match("^group:([^:]+):?(.*)$")
			return group,group and (channel=="" and "general" or channel) or nil
		end
		NAChat.groupFeatures=function(group)
			local svc=NAChat.service
			return group and type(group.channels)=="table" and type(group.roles)=="table" and type(group.permissions)=="table" and svc and type(svc.CreateGroupChannel)=="function" and type(svc.UpdateGroupChannel)=="function" and type(svc.SetGroupMemberRoles)=="function" and type(svc.GroupModerate)=="function" and type(svc.UpdateGroupAutoMod)=="function"
		end
		NAChat.groupChannelList=function(group)
			if not group then return {} end
			if NAChat.groupFeatures(group) then return group.channels end
			return {{id="general",name="general",messages=group.messages or {},canSend=true}}
		end
		NAChat.groupChannel=function(group,id)
			if not group or not id then return nil end
			for _,channel in NAChat.groupChannelList(group) do if tostring(channel.id)==tostring(id) then return channel end end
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
			local avatarInset = entry.kind=="chat" and 42 or 0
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
			local hasAvatar=entry.kind=="chat"
			local minHeight = compact and (hasAvatar and 36 or 20) or (conversationStyle and entry.kind == "chat" and 46 or (hasAvatar and 40 or 24))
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
			const height = math.max(minHeight,math.ceil(measuredY+padding))+(entry.dateLabel and 23 or 0)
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
			local hasAvatar=entry.kind=="chat"
			local base = compact and (hasAvatar and 36 or 20) or (conversationStyle and entry.kind == "chat" and 46 or (hasAvatar and 40 or 24))
			local width = NAmanage.NAChat_GetMessageMeasureWidth(entry)
			local textSize = NAmanage.NAChat_GetMessageTextSize()
			local charsPerLine = math.max(8, math.floor(width / math.max(5, textSize * 0.54)))
			local lines = 0
			for line in (virtualMeasureText(entry).."\n"):gmatch("(.-)\n") do
				lines += math.max(1, math.ceil(#line / charsPerLine))
			end
			const height = (conversationStyle and math.max(base,8+lines*(textSize+2)) or math.max(base,base+math.max(0,lines-1)*(textSize+2)))+(entry.dateLabel and 23 or 0)
			entry._naEstimateRevision,entry._naEstimateHeight = rt.RenderRevision,height
			return height
		end

		NAmanage.NAChat_BuildVirtualLayout = function(history)
			const rt = NAStuff.NAChatRuntime
			NAChat.sortDates(history)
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
				if forceBottom then
					rt.VirtualBottomFix = {convo = convo, y = NAmanage.NAChat_GetCanvasY()}
					if not rt.VirtualBottomQueued then
						rt.VirtualBottomQueued = true
						task.defer(function()
							task.wait()
							rt.VirtualBottomQueued = false
							const fix = rt.VirtualBottomFix
							rt.VirtualBottomFix = nil
							if not fix or NAStuff.NAChatRuntime ~= rt or not chatScroll.Parent or NAChat.activeTab ~= "chat" or NAChat.activeConversation ~= fix.convo then return end
							if NAmanage._scaleScrollPending and NAmanage._scaleScrollPending[chatScroll] then return end
							const scale = math.max(0.01, NAmanage.GetUIScaleFactor(chatScroll))
							if NAmanage.NAChat_GetCanvasY() < fix.y - 2 / scale then return end
							const maxY = math.max(0, (chatScroll.AbsoluteCanvasSize.Y - chatScroll.AbsoluteWindowSize.Y) / scale)
							rt.VirtualSettingCanvas = true
							NAmanage.NAChat_SetCanvasY(maxY)
							rt.VirtualSettingCanvas = false
							const st = NAChat.scrollSt[chatScroll]
							if st then st.locked = false end
						end)
					end
				end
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
			if NAmanage._scaleScrollPending and NAmanage._scaleScrollPending[chatScroll] then
				if forceBottom then rt.VirtualForceBottom = true end
				return
			end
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
				if NAmanage._scaleScrollPending and NAmanage._scaleScrollPending[chatScroll] then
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
			entry.conversationKey = key
			entry.timestamp = tonumber(entry.timestamp) or (entry.kind~="chat" and os.time() or nil)
			NAmanage.StreamerTrackIdentity(entry)
			history[#history + 1] = entry
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
			if entry.messageId then
				messageEntriesById[tostring(entry.messageId)] = entry
			end
			if #history > MAX_CHAT_HISTORY then
				NAChat.sortDates(history)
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

		local function upsertPublicChatRecord(record, key)
			key = key or "public"
			if type(record) ~= "table" then
				return nil
			end

			local messageId = tostring(record.messageId or record.message_id or "")
			local messageText = tostring(record.message or "")
			if messageText == "" or (messageId == "" and key == "public") then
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
			if not disguised and NAChat.avatarNameRecord and NAChat.validAvatarId(canonicalUserId) then
				local known=NAChat.avatarNameRecord(canonicalUsername)
				if known then known.uid=canonicalUserId end
			end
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
			local existing = messageId ~= "" and messageEntriesById[messageId] or nil
			if existing and existing.conversationKey ~= key then return nil end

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
				if type(record.reactions)=="table" then existing.reactions=record.reactions end
				if record.pinned~=nil then existing.pinned=record.pinned==true end
				existing.own = own
				existing.rainbow = rainbow
				existing.useOwnChatColor = own and not rainbow
				existing.timestamp = tonumber(record.timestamp) or existing.timestamp
				refreshChatEntry(existing)
				return existing
			end

			appendConversationMessage(key, nil, rainbow and Color3.fromRGB(255, 255, 255) or colorFromHex(chatColor), messageText, {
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
				messageId = messageId ~= "" and messageId or nil,
				reply = type(record.reply) == "table" and record.reply or nil,
				edited = record.edited == true,
				reactions = type(record.reactions)=="table" and record.reactions or {},
				pinned = record.pinned==true,
				own = own,
				rainbow = rainbow,
				useOwnChatColor = own and not rainbow,
				timestamp = tonumber(record.timestamp),
			})
			return messageId ~= "" and messageEntriesById[messageId] or nil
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

		NAChat.clearHistory = function(key)
			for _, entry in conversationHistory[key] or {} do
				if entry.messageId and messageEntriesById[tostring(entry.messageId)] == entry then
					messageEntriesById[tostring(entry.messageId)] = nil
				end
				NAStuff.NAChatRuntime.VirtualActive[entry] = nil
				NAmanage.NAChat_ReleaseLabel(entry)
			end
			conversationHistory[key] = {}
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
		end

		local function syncGroupChannel(groupId,channel)
			if type(channel)~="table" or not channel.id or type(channel.messages)~="table" then return end
			local key=conversationKey(groupId,channel.id)
			local old = conversationHistory[key] or {}
			conversationHistory[key] = {}
			local keep, ordered = {}, {}
			for _, record in channel.messages do
				if type(record) == "table" then
					local entry = table.clone(record)
					entry.username = entry.username or entry.from
					entry.messageId = entry.messageId or entry.message_id or entry.id
					local before = #(conversationHistory[key] or {})
					local updated = upsertPublicChatRecord(entry,key)
					if not updated and #(conversationHistory[key] or {}) > before then
						updated = conversationHistory[key][#conversationHistory[key]]
					end
					if updated and not keep[updated] then
						keep[updated] = true
						ordered[#ordered+1] = updated
					end
				end
			end
			for _, entry in old do
				if not keep[entry] then
					if entry.messageId and messageEntriesById[tostring(entry.messageId)] == entry then messageEntriesById[tostring(entry.messageId)] = nil end
					NAStuff.NAChatRuntime.VirtualActive[entry] = nil
					NAmanage.NAChat_ReleaseLabel(entry)
					if composeReplyEntry == entry or composeEditEntry == entry then clearComposeMode() end
				end
			end
			while #ordered > MAX_CHAT_HISTORY do
				local entry=table.remove(ordered,1)
				if entry.messageId and messageEntriesById[tostring(entry.messageId)]==entry then messageEntriesById[tostring(entry.messageId)]=nil end
				NAmanage.NAChat_ReleaseLabel(entry)
			end
			conversationHistory[key] = ordered
			NAStuff.NAChatRuntime.VirtualLayoutDirty = true
			if NAChat.activeConversation==key and NAmanage.NAChat_QueueVirtualRefresh then NAmanage.NAChat_QueueVirtualRefresh(false) end
		end
		NAChat.clearGroupHistory=function(groupId,allowed)
			local keys={}
			for key in NAChat.unread or {} do
				if NAChat.groupScope(key)==tostring(groupId) and (not allowed or not allowed[key]) then NAChat.unread[key]=nil end
			end
			for key in conversationHistory do
				local id=NAChat.groupScope(key)
				if id==tostring(groupId) and (not allowed or not allowed[key]) then keys[#keys+1]=key end
			end
			for _,key in keys do
				if NAChat.activeConversation==key then
					clearComposeMode()
					if inputBox then inputBox.Text="" end
				end
				NAChat.clearHistory(key);conversationHistory[key]=nil;NAChat.drafts[key]=nil
			end
		end
		local function syncGroupHistory(group)
			if type(group)~="table" or not group.id then return end
			local allowed={}
			for _,channel in NAChat.groupChannelList(group) do
				if type(channel)=="table" and channel.id then
					allowed[conversationKey(group.id,channel.id)]=true
					syncGroupChannel(group.id,channel)
				end
			end
			NAChat.clearGroupHistory(group.id,allowed)
		end

		local function ensureChatSettingsPage()
			if settingsPage and settingsPage.Parent then return settingsPage end
			const page = NAUIMANAGER.NAchatSettingsPage
			const appearance = page and page:FindFirstChild("Appearance")
			if not appearance then return nil end
			settingsPage = page
			const input, input2 = appearance.PrimaryColor, appearance.GradientColor
			const preview, previewText = appearance.ColorPreview, appearance.ColorPreviewText
			const apply, reset = appearance.Apply, appearance.Reset
			input.Text = "#"..getSavedChatColorHex()
			const saved2 = NAmanage.NAChat_GetSavedColor2Hex()
			input2.Text = saved2 and ("#"..saved2) or ""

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

			local function bindSettingToggle(button, name, key, defaultValue, onChanged)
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

			bindSettingToggle(appearance.Timestamps, "Timestamps", "naChatShowTimestamps", false, function()
				NAmanage.NAChat_InvalidateVirtualHeights()
				renderConversation(false)
			end)
			bindSettingToggle(appearance.CompactMessages, "Compact messages", "naChatCompactMessages", false, function()
				NAmanage.NAChat_InvalidateVirtualHeights()
				renderConversation(false)
			end)
			bindSettingToggle(appearance.SystemMessages, "System messages", "naChatShowSystemMessages", true)

			const fontButton = appearance.MessageSize
			local function refreshFontButton()
				fontButton.Text = "Message size  •  "..tostring(NAmanage.NAChat_GetMessageTextSize())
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
			return page
		end


		NAChat.groupIcons = {"users","message-circle","hash","gamepad-2","star","shield"}
		NAChat.groupIconFallback = {users="circle-person",["message-circle"]="we-chat",hash="hash",["gamepad-2"]="gamepad",star="star",shield="gear"}

		NAChat.groupOwner = function(group)
			local player = Players.LocalPlayer
			return group and player and Lower(tostring(group.owner or "")) == Lower(tostring(player.Name or ""))
		end

		NAChat.groupCount = function(group)
			return math.max(0, math.floor(tonumber(group and group.memberCount) or (group and type(group.members) == "table" and #group.members or 0)))
		end

		NAChat.groupIcon = function(group)
			local icon = tostring(group and group.icon or "users")
			return table.find(NAChat.groupIcons,icon) and icon or "users"
		end

		NAChat.groupColor = function(group)
			local hex = tostring(group and group.color or "78AAFF"):gsub("^#",""):upper()
			return hex:match("^%x%x%x%x%x%x$") and hex or "78AAFF"
		end

		NAChat.drawGroupGlyph = function(frame, kind, color)
			if not frame then return end
			local icon = frame:FindFirstChildWhichIsA("TextLabel")
			frame.BackgroundColor3 = colorFromHex(color):Lerp(Color3.fromRGB(25,29,39),.52)
			if icon then NAmanage.SetIcon(icon,kind,{fallback=NAChat.groupIconFallback[kind],size=19,color=Color3.fromRGB(242,245,251)}) end
		end

		local function makeConversationButton(parent, text, selected, group)
			local template = chatFrame:FindFirstChild("NAChatGroupRowTemplate")
			if not template then
				local button = InstanceNew("TextButton", parent)
				button.Size = UDim2.new(1,-4,0,38)
				button.BackgroundColor3 = selected and Color3.fromRGB(72,54,126) or CHAT_OFF
				button.TextColor3 = Color3.fromRGB(235,238,246)
				button.Text = text
				button.FontFace = NAmanage.uiBoldFont
				button.TextSize = 12
				return button
			end
			local button = template:Clone()
			button.Name = "Conversation"
			button.Visible = true
			button.GroupTitle.Text = text
			button.GroupDetail.Text = group and group.private and ("Private conversation"..(group.unread and group.unread>0 and ("  -  "..tostring(group.unread).." new") or "")) or group and ("%d %s%s"):format(NAChat.groupCount(group),NAChat.groupCount(group)==1 and "member" or "members",NAChat.groupOwner(group) and "  -  Owner" or "") or "Global conversation"
			button.SelectedIcon.Visible = selected
			button.BackgroundColor3 = selected and Color3.fromRGB(54,50,82) or Color3.fromRGB(35,41,54)
			NAChat.drawGroupGlyph(button.GroupGlyph,group and NAChat.groupIcon(group) or "hash",group and NAChat.groupColor(group) or "78AAFF")
			button.Parent = parent
			return button
		end

		local function updateGroupButton()
			local button = NAChat.groupButton
			if not button then return end
			local group = NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local dm = NAChat.currentDMTarget
			local activeChannel=group and NAChat.groupChannel(group,NAChat.activeChannelId)
			local name = dm and ("@"..dm) or (group and ("# "..tostring(activeChannel and activeChannel.name or "No channel")) or "Public chat")
			local label = button:FindFirstChild("ChannelName")
			local detail = button:FindFirstChild("ChannelDetail")
			if label and detail then
				label.Text = name
				detail.Text=dm and "Direct message" or (group and (tostring(group.name or "Group").."  /  "..(activeChannel and activeChannel.private and "Private" or "Text")) or "Global conversation")
				button.Text = ""
				NAChat.drawGroupGlyph(button:FindFirstChild("ChannelGlyph"),dm and "message-circle" or (group and NAChat.groupIcon(group) or "hash"),dm and "E4AF78" or (group and NAChat.groupColor(group) or "78AAFF"))
			else
				button.Text = name
			end
		end

		NAChat.refreshGroupDetails = function()
			local popup = NAChat.groupPopup
			if not popup or not popup.Visible then return end
			local group = NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local owner = NAChat.groupOwner(group)
			local memberHolder = popup:FindFirstChild("GroupMembers")
			local settings = popup:FindFirstChild("GroupSettings")
			if settings then
				settings.Visible = group ~= nil and owner == true
				local id = group and tostring(group.id)
				local snapshot = group and (tostring(group.name or "").."|"..NAChat.groupIcon(group).."|"..NAChat.groupColor(group))
				if settings.Visible and (NAChat.groupDraftId ~= id or NAChat.groupDraftSnapshot ~= snapshot) then
					NAChat.groupDraftId, NAChat.groupDraftSnapshot = id, snapshot
					settings.NameInput.Text = tostring(group.name or "")
					settings.ColorInput.Text = NAChat.groupColor(group)
					NAChat.groupDraftIcon = NAChat.groupIcon(group)
					NAmanage.SetIcon(settings.IconPicker.Icon,NAChat.groupDraftIcon,{size=18,fallback=NAChat.groupIconFallback[NAChat.groupDraftIcon]})
				end
				if not settings.Visible then NAChat.groupDraftId=nil end
			end
			if not memberHolder then return end
			memberHolder.Visible = group ~= nil
			for _, child in memberHolder:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
			if not group then return end
			local title = InstanceNew("TextLabel",memberHolder)
			title.Name="MembersTitle"; title.BackgroundTransparency=1; title.Size=UDim2.new(1,0,0,24)
			title.TextColor3=Color3.fromRGB(171,183,201); title.TextSize=12; title.FontFace=NAmanage.uiBoldFont
			title.TextXAlignment=Enum.TextXAlignment.Left; title.Text=("Group members (%d)"):format(NAChat.groupCount(group)); title.LayoutOrder=0
			local template = chatFrame:FindFirstChild("NAChatGroupMemberTemplate")
			if not template or type(group.members) ~= "table" then return end
			for i, member in group.members do
				local name = type(member)=="table" and tostring(member.username or member.name or "") or tostring(member)
				if name ~= "" then
					local row=template:Clone(); row.Name="GroupMember"; row.LayoutOrder=i; row.Visible=true
					local isOwner=Lower(name)==Lower(tostring(group.owner or ""))
					local display,uid=NAChat.identity(name,group)
					row.MemberName.Text=display..(isOwner and "  •  Owner" or "")
					NAChat.paintAvatar(row.Avatar,name,uid,true)
					row.RemoveMember.Visible=owner==true and not isOwner
					if not row.RemoveMember.Visible then row.MemberName.Size=UDim2.new(1,-46,1,0) end
					row.Parent=memberHolder
					if row.RemoveMember.Visible then
						MouseButtonFix(row.RemoveMember,function()
							if row.RemoveMember.Text~="Confirm?" then
								row.RemoveMember.Text="Confirm?"
								task.delay(3,function() if row.Parent then row.RemoveMember.Text="Remove" end end)
								return
							end
							local svc=NAChat.service
							if svc and type(svc.RemoveGroupMember)=="function" then
								local ok,res=pcall(svc.RemoveGroupMember,tostring(group.id),name)
								if not (ok and res~=false) then originalIO.setStatus("NA Chat: member removal failed",STATUS_COLORS.err) end
							else originalIO.setStatus("NA Chat: group management unavailable",STATUS_COLORS.err) end
						end)
					end
				end
			end
		end


		NAChat.groupPermission=function(group,key)
			return group and (NAChat.groupOwner(group)==true or (type(group.permissions)=="table" and group.permissions[key]==true)) or false
		end
		NAChat.groupRank=function(group,name)
			if Lower(tostring(group.owner or ""))==Lower(tostring(name or "")) then return 1000000 end
			local ids=group.memberRoles and group.memberRoles[name] or {}
			local rank=0
			for _,role in group.roles or {} do
				if table.find(ids,tostring(role.id)) then rank=math.max(rank,tonumber(role.position)or 0)end
			end
			return rank
		end
		NAChat.groupRoleControl=function(group,role)
			local player=Players.LocalPlayer
			if not player or not role then return false end
			if NAChat.groupOwner(group) then return true end
			local myRoles=group.memberRoles and group.memberRoles[player.Name] or {}
			if role.fixed or table.find(myRoles,tostring(role.id)) or (tonumber(role.position)or 0)>=NAChat.groupRank(group,player.Name) then return false end
			for key,value in role.permissions or {} do if value and not NAChat.groupPermission(group,key) then return false end end
			return NAChat.groupPermission(group,"manage_roles")
		end
		NAChat.groupTargetControl=function(group,name)
			local player=Players.LocalPlayer
			if not player or Lower(player.Name)==Lower(name) or Lower(tostring(group.owner or ""))==Lower(name) then return false end
			return NAChat.groupOwner(group) or NAChat.groupRank(group,name)<NAChat.groupRank(group,player.Name)
		end
		NAChat.roleNames=function(group,name)
			local ids=type(group.memberRoles)=="table" and group.memberRoles[name] or {}
			local result={}
			for _,r in group.roles or {} do
				if type(ids)=="table" and table.find(ids,tostring(r.id)) then result[#result+1]=tostring(r.name or "Role") end
			end
			return #result>0 and table.concat(result,", ") or (tostring(group.owner)==name and "Owner" or "Member")
		end
		NAChat.layout=function()
			if NAmanage.NAChat_UpdateConversationLayout then NAmanage.NAChat_UpdateConversationLayout(chatFrame) end
		end
		NAChat.unread={}
		NAChat.alerts={}
		NAChat.people={}
		NAChat.headshots={}
		NAChat.headOrder={}
		NAChat.avatarNames={}
		NAChat.avatarNameOrder={}
		NAChat.avatarQueue={}
		NAChat.avatarWorkers=0
		NAChat.validAvatarId=function(value)
			local uid=tonumber(value)
			return uid and uid>0 and uid<2^53 and uid%1==0 and uid or nil
		end
		NAChat.validAvatarName=function(name)
			return type(name)=="string" and #name>=1 and #name<=20 and name:match("^[%w_]+$")~=nil
		end
		NAChat.avatarNameRecord=function(name)
			if not NAChat.validAvatarName(name) then return nil end
			local key=Lower(name)
			local rec=NAChat.avatarNames[key]
			if not rec then
				if #NAChat.avatarNameOrder>=512 then
					NAChat.avatarNames[table.remove(NAChat.avatarNameOrder,1)]=nil
				end
				rec={waiting=setmetatable({},{__mode="k"})}
				NAChat.avatarNames[key]=rec
				table.insert(NAChat.avatarNameOrder,key)
			end
			return rec,key
		end
		NAChat.queueAvatar=function(fn)
			table.insert(NAChat.avatarQueue,fn)
			while NAChat.avatarWorkers<3 and #NAChat.avatarQueue>0 do
				NAChat.avatarWorkers+=1
				task.spawn(function()
					while #NAChat.avatarQueue>0 do
						local work=table.remove(NAChat.avatarQueue,1)
						pcall(work)
						task.wait(.1)
					end
					NAChat.avatarWorkers-=1
				end)
			end
		end
		NAChat.indexPeople=function()
			local people={}
			for _,p in NAChat.users or {} do
				if type(p)=="table" and p.username and not p.hidden then people[Lower(p.username)]=p end
			end
			NAChat.people=people
			if NAChat.refreshServerRail then NAChat.refreshServerRail(false) end
			if NAChat.cardName then NAChat.showProfile(NAChat.cardName,NAChat.cardHint,true) end
		end
		NAChat.identity=function(name,group,hint)
			local p=NAChat.people[Lower(name)]
			local saved=group and group.memberProfiles and group.memberProfiles[name]
			local data=p or saved or hint or {}
			local display=tostring(data.displayName or (saved and saved.displayName) or (hint and hint.displayName) or "")
			local cached=NAChat.avatarNames[Lower(name)]
			local uid=NAChat.validAvatarId(p and (p.userId or p.avatarUserId)) or NAChat.validAvatarId(saved and (saved.userId or saved.avatarUserId)) or NAChat.validAvatarId(hint and (hint.userId or hint.avatarUserId)) or (cached and cached.uid)
			if name==Players.LocalPlayer.Name then uid=Players.LocalPlayer.UserId;display=Players.LocalPlayer.DisplayName end
			return display~="" and display or name,uid,p
		end
		NAChat.topRole=function(group,name)
			if not group then return "Member","E0E4F0",0 end
			if group.owner==name then return "Owner","FFD28B",1000000 end
			local ids=group.memberRoles and group.memberRoles[name] or {}
			local best
			for _,r in group.roles or {} do
				if table.find(ids,r.id) and (not best or r.position>best.position) then best=r end
			end
			if best then
				local c=colorFromHex(best.color)
				if c.R*.3+c.G*.59+c.B*.11<.56 then c=c:Lerp(Color3.new(1,1,1),.45) end
				return tostring(best.name),c:ToHex(),best.position
			end
			return "Member","E0E4F0",0
		end
		NAChat.paintAvatar=function(img,name,uid,clickable,disguised)
			if not img then return end
			name=tostring(name or "")
			uid=NAChat.validAvatarId(uid)
			local nameRec,key
			if not disguised then
				nameRec,key=NAChat.avatarNameRecord(name)
				if nameRec then
					if uid then nameRec.uid=uid else uid=nameRec.uid end
				end
			end
			local binding=disguised and "disguise:"..name or "user:"..name
			img:SetAttribute("PortraitBinding",binding)
			local layer=img:FindFirstChild("ProfileHit")
			if not layer then
				layer=InstanceNew("TextButton",img)
				layer.Name="ProfileHit";layer.Size=UDim2.fromScale(1,1);layer.BorderSizePixel=0
				layer.AutoButtonColor=false;layer.FontFace=NAmanage.uiBoldFont;layer.TextSize=14
				layer.TextColor3=Color3.fromRGB(228,225,255);layer.BackgroundColor3=Color3.fromRGB(66,59,103)
				InstanceNew("UICorner",layer).CornerRadius=UDim.new(1,0)
				local function loaded()
					local ready=img.Image~="" and img.IsLoaded
					layer.BackgroundTransparency=ready and 1 or 0
					layer.TextTransparency=ready and 1 or 0
				end
				img:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
				img:GetPropertyChangedSignal("Image"):Connect(loaded)
				MouseButtonFix(layer,function()
					local who=img:GetAttribute("ProfileName")
					if who and who~="" then NAChat.showProfile(who,{userId=img:GetAttribute("PortraitId"),displayName=img:GetAttribute("PortraitName")}) end
				end)
			end
			layer.ZIndex=img.ZIndex+1
			layer.Text=string.upper((name:gsub("^QA_","")):match("[%w]") or "?")
			layer.Active=clickable==true;layer.Selectable=clickable==true;layer.Interactable=clickable==true
			img:SetAttribute("ProfileName",clickable and name or nil)
			img:SetAttribute("PortraitId",uid)
			img.Visible=true
			local function readyCheck()
				if not layer.Parent or img:GetAttribute("PortraitId")~=uid then return true end
				if img.IsLoaded and img.Image~="" then
					layer.BackgroundTransparency=1;layer.TextTransparency=1
					return true
				end
				return false
			end
			local function show(url)
				if img.Image~=url then img.Image=url end
				local ready=url~="" and img.IsLoaded
				layer.BackgroundTransparency=ready and 1 or 0
				layer.TextTransparency=ready and 1 or 0
			end
			if not uid then
				show("")
				if not nameRec then return end
				nameRec.waiting[img]={binding=binding,clickable=clickable,name=name}
				if nameRec.loading or os.clock()<(nameRec.retry or 0) then return end
				nameRec.loading=true
				NAChat.queueAvatar(function()
					local function resolve()
						local found=nameRec.uid
						for _,waitTime in {0,1.5,4} do
							if found then break end
							if waitTime>0 then task.wait(waitTime) end
							local ok,result=pcall(Players.GetUserIdFromNameAsync,Players,name)
							found=ok and NAChat.validAvatarId(result) or nil
						end
						nameRec.loading=false
						if found then
							nameRec.uid=found
							local pending=nameRec.waiting
							nameRec.waiting=setmetatable({},{__mode="k"})
							for view,request in pending do
								if view.Parent and view:GetAttribute("PortraitBinding")==request.binding and not view:GetAttribute("PortraitId") then
									NAChat.paintAvatar(view,request.name,found,request.clickable)
								end
							end
						else
							nameRec.retry=os.clock()+60
							table.clear(nameRec.waiting)
						end
					end
					resolve()
				end)
				return
			end
			if nameRec then
				for view,request in nameRec.waiting do
					if view~=img and view.Parent and view:GetAttribute("PortraitBinding")==request.binding and not view:GetAttribute("PortraitId") then
						nameRec.waiting[view]=nil
						task.defer(function()
							if view.Parent and view:GetAttribute("PortraitBinding")==request.binding and not view:GetAttribute("PortraitId") then
								NAChat.paintAvatar(view,request.name,uid,request.clickable)
							end
						end)
					end
				end
			end
			local cache=NAChat.headshots
			local rec=cache[uid]
			if not rec then
				if #NAChat.headOrder>=128 then cache[table.remove(NAChat.headOrder,1)]=nil end
				table.insert(NAChat.headOrder,uid)
				rec={url=("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(uid),waiting=setmetatable({},{__mode="k"})}
				cache[uid]=rec
			end
			show(rec.url)
			if layer.TextTransparency==0 and not layer:GetAttribute("Checking") then
				layer:SetAttribute("Checking",true)
				task.spawn(function()
					for _,delayTime in {.15,.5,1.5,4} do
						task.wait(delayTime)
						if readyCheck() then break end
					end
					if layer.Parent then layer:SetAttribute("Checking",nil) end
				end)
			end
			if rec.done then return end
			rec.waiting[img]=true
			if rec.loading or os.clock()<(rec.retry or 0) then return end
			rec.loading=true
			NAChat.queueAvatar(function()
				for _,waitTime in {0,1.5,4} do
					if waitTime>0 then task.wait(waitTime) end
					local ok,url,ready=pcall(Players.GetUserThumbnailAsync,Players,uid,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
					if ok and ready and type(url)=="string" and url~="" then
						rec.url=url;rec.done=true
						for view in rec.waiting do
							if view.Parent and view:GetAttribute("PortraitId")==uid then view.Image=url end
						end
						break
					end
				end
				rec.loading=false
				if not rec.done then rec.retry=os.clock()+30 end
				table.clear(rec.waiting)
			end)
		end
		NAChat.reportedExecutorLabel=function()
			for _,identify in {identifyexecutor,getexecutorname} do
				if type(identify)=="function" then
					local ok,name=pcall(identify)
					if ok and type(name)=="string" then
						name=name:match("^%s*(.-)%s*$") or ""
						local lowered=Lower(name)
						if #name>0 and #name<=40 and name:match("^[%w][%w _%.%-%+]*$") and lowered~="unknown" and lowered~="none" and lowered~="other" and lowered~="nil" then return name end
					end
				end
			end
			return nil
		end
		NAChat.executorSharingEnabled=function()
			return NAmanage.NAChat_GetSetting("naChatExecutorSharing",true)==true
		end
		NAChat.applyExecutorPreference=function()
			local wanted=NAChat.executorSharingEnabled()
			local reported=wanted and not NAChat.isHidden and NAChat.reportedExecutorLabel() or nil
			local sidebar=chatFrame:FindFirstChild("ChannelSidebar")
			local profile=sidebar and sidebar:FindFirstChild("MyProfile")
			local hint=profile and profile:FindFirstChild("Hint")
			if hint then hint.Text=not wanted and "Executor sharing off" or (NAChat.isHidden and "Executor hidden" or (reported and "Executor sharing on" or "Executor unavailable")) end
			local svc=NAChat.service
			if not svc or type(svc.SetExecutorPresence)~="function" then return false end
			local ok,sent=pcall(svc.SetExecutorPresence,reported~=nil,reported)
			return ok and sent==true
		end
		NAChat.hideProfile=function()
			NAChat.cardName=nil;NAChat.cardHint=nil
			local overlay=chatFrame:FindFirstChild("ProfileOverlay")
			if overlay then overlay.Visible=false end
		end
		NAChat.showProfile=function(name,hint,refresh)
			local overlay=chatFrame:FindFirstChild("ProfileOverlay")
			if not overlay or not name or name=="" then return end
			hideMessageContextMenu()
			local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local display,uid,p=NAChat.identity(name,group,hint)
			if group and not table.find(group.members or {},name) then group=nil end
			local mine=name==Players.LocalPlayer.Name
			local card=overlay.Card
			NAChat.cardName=name;NAChat.cardHint=hint
			local _,hex=NAChat.topRole(group,name)
			card.Display.Text=display;card.Display.TextColor3=colorFromHex(hex)
			card.Handle.Text="@"..name
			card.Status.Text=(p and "Online" or "Offline")..(p and (p.executor or "")~="" and "   /   "..p.executor or "")
			card.Status.TextColor3=p and Color3.fromRGB(117,222,178) or Color3.fromRGB(162,170,192)
			card.Roles.Text=group and NAChat.roleNames(group,name) or (mine and "My profile" or "NA Chat")
			card.Roles.TextColor3=colorFromHex(hex)
			card.Stripe.BackgroundColor3=group and colorFromHex(NAChat.groupColor(group)) or Color3.fromRGB(124,101,206)
			NAChat.paintAvatar(card.Avatar,name,uid,false)
			card.Message.Visible=not mine
			card.Manage.Visible=not mine and group~=nil and NAChat.groupTargetControl(group,name) and (NAChat.groupPermission(group,"manage_roles") or NAChat.groupPermission(group,"timeout_members") or NAChat.groupPermission(group,"kick_members") or NAChat.groupPermission(group,"ban_members"))
			card.Label.Visible=mine;card.Share.Visible=mine;card.Note.Visible=mine
			local reported=mine and NAChat.reportedExecutorLabel() or nil
			card.Label.Text="Reported    /    "..(reported or "Unavailable")
			card.Label.Active=false;card.Label.Selectable=false;card.Label.Interactable=false
			card.Label.AutoButtonColor=false
			local enabled=NAChat.executorSharingEnabled()
			card.Share.Text=enabled and "Sharing on  /  Turn off" or "Sharing off  /  Turn on"
			card.Share.Active=mine;card.Share.Selectable=mine;card.Share.Interactable=mine
			card.Share.BackgroundColor3=enabled and Color3.fromRGB(86,71,157) or Color3.fromRGB(126,60,78)
			card.Note.Text=not enabled and "Your reported executor is private. This preference is saved." or (NAChat.isHidden and "Sharing is paused while hidden. Turn off to keep it private." or (reported and "Your reported executor is public while connected. Turn off anytime. Not verified." or "No reported executor is available. Nothing is shared."))
			card.Alerts.Visible=mine
			local id=tostring(NAChat.activeGroupId or "public")
			card.Alerts.Text=(group and "Server alerts" or "DM alerts").."    /    "..(NAChat.alerts[id] or (group and "Mentions" or (isDmNotifyEnabled() and "All" or "Muted")))
			local profile=NAChat.publicProfiles and NAChat.publicProfiles[Lower(name)] or {}
			if not mine and NAChat.blockedUsers and NAChat.blockedUsers[Lower(name)] then card.Message.Visible=false end
			local customStatus=tostring(profile.status or "")
			local bio=tostring(profile.bio or "")
			local extra=(customStatus~="" and 30 or 0)+(bio~="" and 84 or 0)
			local height=mine and 378 or (card.Manage.Visible and 265 or 221)
			local tools=card:FindFirstChild("ProfileTools")
			if tools then
				tools.Visible=(mine and NAChat.service and NAChat.service.UpdateProfile~=nil or not mine and NAChat.service and NAChat.service.SetUserBlocked~=nil)==true
				tools.Text=mine and "Edit profile / privacy" or ((NAChat.blockedUsers and NAChat.blockedUsers[Lower(name)]) and "Unblock user" or "Block user")
				tools.Position=UDim2.fromOffset(14,mine and 329 or (card.Manage.Visible and 210 or 168))
			end
			local details=card:FindFirstChild("CustomProfile")
			if not details then
				details=InstanceNew("TextLabel",card);details.Name="CustomProfile";details.BackgroundTransparency=1;details.TextColor3=Color3.fromRGB(178,184,199);details.TextSize=12;details.FontFace=NAmanage.uiBoldFont;details.TextWrapped=true;details.TextXAlignment=Enum.TextXAlignment.Left;details.TextYAlignment=Enum.TextYAlignment.Top;details.ZIndex=96
			end
			details.Visible=extra>0;details.Position=UDim2.fromOffset(14,height);details.Size=UDim2.new(1,-28,0,extra);details.Text=customStatus..(bio~="" and ("\n"..bio) or "")
			height+=extra
			if not refresh and NAChat.service and NAChat.service.RequestProfile then NAChat.utilityRequest("RequestProfile",name)end
			card.Size=UDim2.new(1,-22,1,-22);card.Bounds.MaxSize=Vector2.new(324,height)
			card.CanvasSize=UDim2.fromOffset(0,height)
			if not refresh then card.CanvasPosition=Vector2.zero end
			overlay.Visible=true
		end
		NAChat.reactionTypes={{"like","👍"},{"heart","❤"},{"laugh","😂"},{"wow","😮"},{"sad","😢"},{"fire","🔥"},{"check","✅"}}
		NAChat.blockedUsers={}
		NAChat.publicProfiles={}
		NAChat.profileOrder={}
		NAChat.utilityRequest=function(method,...)
			local svc=NAChat.service
			if not svc or type(svc[method])~="function" then return false end
			local ok,result=pcall(svc[method],...)
			if not ok or result~=true then originalIO.setStatus("NA Chat: request failed",STATUS_COLORS.err);return false end
			return true
		end
		NAChat.scopeAvailable=function(key)
			if key=="public" or key:match("^dm:") then return true end
			local gid,cid=NAChat.groupScope(key)
			return gid and NAChat.groupChannel(NAChat.groupRecords[gid],cid)~=nil
		end
		NAChat.closeUtility=function()
			local overlay=chatFrame:FindFirstChild("ChatUtilityOverlay")
			if overlay then
				overlay.Visible=false
				for _,child in overlay.Card.List:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
			end
			NAChat.utilityMode=nil;NAChat.utilityEntry=nil;NAChat.utilityResults=nil;NAChat.utilityScope=nil;NAChat.utilityTarget=nil
		end
		NAChat.openUtility=function(mode,target,entry,keep)
			local overlay=chatFrame:FindFirstChild("ChatUtilityOverlay")
			if not overlay then return end
			if not keep then
				NAChat.utilityScope=entry and entry.conversationKey or NAChat.activeConversation
				NAChat.utilityQuery="";NAChat.utilityResults=nil
			end
			local key=NAChat.utilityScope or NAChat.activeConversation
			if not NAChat.scopeAvailable(key) then NAChat.closeUtility();return end
			local gid,cid=NAChat.groupScope(key)
			local group=gid and NAChat.groupRecords[gid]
			local svc=NAChat.service
			local list=overlay.Card.List
			for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
			list.CanvasPosition=Vector2.zero
			NAChat.utilityMode=mode;NAChat.utilityTarget=target;NAChat.utilityEntry=entry
			NAChat.utilityDirty=false
			overlay.Visible=true
			local titles={tools="Conversation tools",search="Search messages",pins="Pinned messages",reactions="Add a reaction",blocks="Blocked users",profile="Edit my profile",invite="Join by invite"}
			overlay.Card.Title.Text=titles[mode] or "Chat tools"
			local order=0
			local function mount(template)
				local base=chatFrame:FindFirstChild(template)
				if not base then return nil end
				order+=1;local row=base:Clone();row.LayoutOrder=order;row.Visible=true;row.Parent=list;return row
			end
			local function info(value)
				local row=mount("NAChatSettingTextTemplate")
				row.Text=tostring(value or "");row.RichText=false
				row.Size=UDim2.new(1,-14,0,math.max(28,math.ceil(#row.Text/30)*15+8))
				return row
			end
			local function action(label,fn)
				local row=mount("NAChatSettingActionTemplate");row.Text=label
				MouseButtonFix(row,fn);return row
			end
			local function field(label,value,placeholder)
				local row=mount("NAChatSettingFieldTemplate");row.Caption.Text=label;row.Value.Text=value or "";row.Value.PlaceholderText=placeholder or "";return row.Value
			end
			local function result(record)
				local name=tostring(record.displayName or record.username or "Unknown")
				local at=tonumber(record.timestamp)
				local row=mount("NAChatSettingItemTemplate")
				row.Caption.Text=name..(at and (" / "..os.date("%m/%d %H:%M",math.floor(at))) or "")
				row.Detail.Text=tostring(record.message or record.raw or "");row.Detail.RichText=false
				row.Detail.TextWrapped=true;row.Detail.TextTruncate=Enum.TextTruncate.None
				local n=math.min(8,math.max(2,math.ceil(#row.Detail.Text/32)))
				row.Detail.Size=UDim2.new(1,-23,0,16*n);row.Size=UDim2.new(1,-14,0,28+16*n)
				MouseButtonFix(row,function()
					if NAChat.activeConversation~=key then NAChat.closeUtility();return end
					local id=tostring(record.messageId or record.message_id or record.id or "")
					local msg=messageEntriesById[id]
					if not msg or msg.conversationKey~=key then return end
					local idx=table.find(conversationHistory[key] or {},msg)
					local rt=NAStuff.NAChatRuntime
					if idx and rt.VirtualOffsets[idx] then NAChat.closeUtility();NAmanage.NAChat_SetCanvasY(rt.VirtualOffsets[idx]);NAmanage.NAChat_QueueVirtualRefresh(false) end
				end)
			end
			if mode=="tools" then
				action("Search messages",function()NAChat.openUtility("search")end)
				if svc and svc.SetPinned and not key:match("^dm:") then action("Pinned messages",function()NAChat.openUtility("pins")end)end
				if group and svc and svc.SetChannelFavorite then
					local favorite=table.find(group.favorites or {},cid)~=nil
					action(favorite and "Remove channel favorite" or "Favorite this channel",function()NAChat.utilityRequest("SetChannelFavorite",gid,cid,not favorite);NAChat.closeUtility()end)
				end
				if svc and svc.RequestBlockList then action("Blocked users",function()NAChat.openUtility("blocks")end) end
				if svc and svc.RedeemInviteCode then action("Join by invite code",function()NAChat.openUtility("invite")end)end
			elseif mode=="search" then
				local query=field("Search in this conversation",NAChat.utilityQuery or "","Enter a word or phrase")
				action("Search",function()
					local q=query.Text:match("^%s*(.-)%s*$") or ""
					if q=="" or #q>100 then return end
					NAChat.utilityQuery=q;NAChat.utilityResults=nil
					if key:match("^dm:") or not (svc and svc.SearchMessages) then
						local matches={}
						for _,v in conversationHistory[key] or {} do
							if v.raw and (Lower(v.raw):find(Lower(q),1,true) or Lower(tostring(v.username or "")):find(Lower(q),1,true)) then matches[#matches+1]=v end
						end
						NAChat.utilityResults=matches;NAChat.openUtility("search",nil,nil,true)
					elseif NAChat.utilityRequest("SearchMessages",q,gid,cid) then NAChat.openUtility("search",nil,nil,true) end
				end)
				if NAChat.utilityResults then
					info(("%d results"):format(#NAChat.utilityResults))
					for _,record in NAChat.utilityResults do result(record) end
				elseif NAChat.utilityQuery~="" then info("Searching...") end
			elseif mode=="pins" then
				local count=0
				local records=NAChat.utilityResults or conversationHistory[key] or {}
				for _,record in records do if record.pinned then count+=1;result(record) end end
				if count==0 then info(NAChat.utilityResults and "No pinned messages." or "No pins in currently loaded messages.") end
				if not keep and svc and svc.SearchMessages then
					NAChat.utilityQuery="is:pinned"
					NAChat.utilityRequest("SearchMessages","is:pinned",gid,cid)
				end
			elseif mode=="reactions" and entry and entry.messageId then
				for _,emoji in NAChat.reactionTypes do
					local data=type(entry.reactions)=="table" and entry.reactions[emoji[1]]
					local count=type(data)=="table" and tonumber(data.count) or 0
					action(emoji[2].."   "..emoji[1].."   "..tostring(count or 0)..(type(data)=="table" and data.own and "  /  Yours" or ""),function()
						if NAChat.scopeAvailable(key) then NAChat.utilityRequest("ToggleReaction",entry.messageId,emoji[1],gid,cid) end
						NAChat.closeUtility()
					end)
				end
			elseif mode=="blocks" then
				info("Blocking prevents direct messages between accounts.")
				local username=field("Block a user","","Roblox username")
				action("Block user",function()
					local name=username.Text:match("^%s*(.-)%s*$") or ""
					if NAChat.validAvatarName(name) then NAChat.utilityRequest("SetUserBlocked",name,true) end
				end)
				for _,blocked in NAChat.blockedUsers do
					local name=blocked.username
					action("Unblock @"..name,function()NAChat.utilityRequest("SetUserBlocked",name,false)end)
				end
				if not keep then NAChat.utilityRequest("RequestBlockList") end
			elseif mode=="profile" then
				local name=Players.LocalPlayer.Name
				local data=NAChat.publicProfiles[Lower(name)] or {}
				local status=field("Status (80 characters)",tostring(data.status or ""),"Custom status")
				local bio=field("Bio (240 characters)",tostring(data.bio or ""),"About me")
				bio.MultiLine=true;bio.TextWrapped=true;bio.Parent.Size=UDim2.new(1,-4,0,108);bio.Size=UDim2.new(1,-14,0,78)
				for _,box in {status,bio} do box:GetPropertyChangedSignal("Text"):Connect(function()NAChat.utilityDirty=true end)end
				action("Save profile",function()
					if #status.Text>80 or #bio.Text>240 then return end
					if NAChat.utilityRequest("UpdateProfile",{status=status.Text,bio=bio.Text}) then NAChat.closeUtility() end
				end)
				action("Blocked users",function()NAChat.openUtility("blocks")end)
				if not keep then NAChat.utilityRequest("RequestProfile",name)end
			elseif mode=="invite" then
				local code=field("Invite code","","Paste invite code")
				action("Join server",function()
					local value=code.Text:match("^%s*(.-)%s*$") or ""
					if value~="" and #value<=160 and NAChat.utilityRequest("RedeemInviteCode",value) then NAChat.closeUtility()end
				end)
			end
		end
		NAChat.bindProfile=function()
			local overlay=chatFrame:FindFirstChild("ProfileOverlay")
			if not overlay then return end
			local card=overlay.Card
			local sidebar=chatFrame.ChannelSidebar
			local drawer=NAUIMANAGER.NAchatContent.MemberDrawer
			local me=Players.LocalPlayer
			NAChat.paintAvatar(sidebar.MyProfile.Avatar,me.Name,me.UserId,false)
			sidebar.MyProfile.Handle.Text="@"..me.Name
			local settings=settingsPage or NAUIMANAGER.NAchatContent:FindFirstChild("NAChatSettings")
			if settings and settings:FindFirstChild("Privacy") then MouseButtonFix(settings.Privacy,function()NAChat.showProfile(me.Name)end) end
			MouseButtonFix(sidebar.MyProfile,function()NAChat.showProfile(me.Name)end)
			MouseButtonFix(card.Close,NAChat.hideProfile)
			MouseButtonFix(overlay.Dismiss,NAChat.hideProfile)
			MouseButtonFix(card.Message,function()
				local name=NAChat.cardName;NAChat.hideProfile()
				if name and name~=me.Name then NAChat.openDM(name) end
			end)
			MouseButtonFix(card.Manage,function()
				local name=NAChat.cardName;NAChat.hideProfile()
				if name then NAChat.openServerSettings("Members",name) end
			end)
			local utility=chatFrame:FindFirstChild("ChatUtilityOverlay")
			if utility then
				MouseButtonFix(utility.Card.Close,NAChat.closeUtility)
				MouseButtonFix(utility.Dismiss,NAChat.closeUtility)
				local tools=NAUIMANAGER.NAchatToolsBar
				local tool=tools and tools:FindFirstChild("ChatUtility")
				if tool then
					chatFrame:SetAttribute("NAChatUtilityAvailable",true)
					MouseButtonFix(tool,function()NAChat.openUtility("tools")end)
				end
			end
			if card:FindFirstChild("ProfileTools") then MouseButtonFix(card.ProfileTools,function()
				local name=NAChat.cardName
				if name==me.Name then NAChat.hideProfile();NAChat.openUtility("profile")
				elseif name and NAChat.service and NAChat.service.SetUserBlocked then
					local blocked=NAChat.blockedUsers[Lower(name)]~=nil
					if blocked then NAChat.utilityRequest("SetUserBlocked",name,false)
					else
						if card.ProfileTools.Text~="Confirm block?" then card.ProfileTools.Text="Confirm block?";task.delay(4,function()if card.Parent and card.ProfileTools.Text=="Confirm block?" then card.ProfileTools.Text="Block user"end end);return end
						NAChat.utilityRequest("SetUserBlocked",name,true)
					end
				end
			end)end
			MouseButtonFix(card.Share,function()
				local enable=not NAChat.executorSharingEnabled()
				NAmanage.NAChat_SetSetting("naChatExecutorSharing",enable)
				local sent=NAChat.applyExecutorPreference()
				NAChat.showProfile(me.Name,nil,true)
				if not sent then card.Note.Text=enable and "Preference saved. Sharing resumes on connection." or "Preference saved. Off will be applied on connection." end
			end)
			MouseButtonFix(card.Alerts,function()
				local key=tostring(NAChat.activeGroupId or "public")
				if key=="public" then
					local enabled=not isDmNotifyEnabled()
					NAmanage.NAChat_SetSetting("naChatDmNotify",enabled)
					NAStuff.dmNotificationsEnabled=enabled
					NAChat.showProfile(me.Name,nil,true)
					return
				end
				local modes={"Mentions","All","Muted"}
				NAChat.alerts[key]=modes[(table.find(modes,NAChat.alerts[key]) or 1)%#modes+1]
				NAChat.showProfile(me.Name,nil,true)
			end)
			drawer.Search:GetPropertyChangedSignal("Text"):Connect(function()NAChat.refreshMemberDrawer()end)
			MouseButtonFix(drawer.Close,function()NAChat.toggleMemberDrawer()end)
		end
		NAChat.refreshMemberDrawer=function()
			local drawer=NAUIMANAGER.NAchatContent:FindFirstChild("MemberDrawer")
			local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			if not drawer or not group or not drawer.Visible then return end
			local template=chatFrame:FindFirstChild("NAChatMemberTileTemplate")
			if not template or not drawer:FindFirstChild("Search") then return end
			local rows={}
			local query=Lower(drawer.Search.Text):gsub("^@","")
			local online=0
			for _,member in group.members or {} do
				local name=type(member)=="table" and tostring(member.username or member.name or "") or tostring(member)
				local display,uid,p=NAChat.identity(name,group,type(member)=="table" and member or nil)
				local role,hex,rank=NAChat.topRole(group,name)
				if p then online+=1 end
				if name~="" and Lower(display.." "..name.." "..NAChat.roleNames(group,name)):find(query,1,true) then
					table.insert(rows,{name=name,display=display,uid=uid,p=p,role=role,hex=hex,rank=rank})
				end
			end
			table.sort(rows,function(a,b)
				if a.rank~=b.rank then return a.rank>b.rank end
				if a.role~=b.role then return a.role<b.role end
				if (a.p~=nil)~=(b.p~=nil) then return a.p~=nil end
				return Lower(a.name)<Lower(b.name)
			end)
			drawer.Title.Text=("%d online / %d"):format(online,NAChat.groupCount(group))
			local signature={tostring(group.id),query}
			for _,person in rows do
				signature[#signature+1]=table.concat({person.name,person.display,tostring(person.uid),person.role,person.hex,person.p and "1" or "0"},"|")
			end
			local key=table.concat(signature,"/")
			if NAChat.drawerSignature==key then return end
			NAChat.drawerSignature=key
			drawer.List.CanvasPosition=Vector2.zero
			for _,item in drawer.List:GetChildren() do if item:IsA("GuiObject") then item:Destroy() end end
			local last
			for i,person in rows do
				if person.role~=last then
					last=person.role
					local h=chatFrame.NAChatCategoryTemplate:Clone()
					h.Text=string.upper(last);h.TextColor3=colorFromHex(person.hex);h.LayoutOrder=i*2;h.Visible=true;h.Parent=drawer.List
				end
				local row=template:Clone();row.Name="MemberTile";row.Visible=true;row.LayoutOrder=i*2+1
				row.MemberName.Text=person.display;row.MemberName.TextColor3=colorFromHex(person.hex)
				row.Role.Text="@"..person.name
				row.Dot.BackgroundColor3=person.p and Color3.fromRGB(83,208,149) or Color3.fromRGB(121,130,148)
				row.BackgroundTransparency=.55
				NAChat.paintAvatar(row.Avatar,person.name,person.uid,false)
				row.Parent=drawer.List
				MouseButtonFix(row,function()NAChat.showProfile(person.name)end)
			end
			if #rows==0 then
				local empty=chatFrame.NAChatCategoryTemplate:Clone();empty.Text="No matching members";empty.Visible=true;empty.Parent=drawer.List
			end
		end
		NAChat.orderedChannels=function(group)
			local channels=table.clone(NAChat.groupChannelList(group))
			table.sort(channels,function(a,b)
				local ac,bc=tostring(a.category or ""),tostring(b.category or "")
				if ac~=bc then return ac<bc end
				if tostring(a.id)==tostring(b.id) then return false end
				if tostring(a.id)=="general" then return true elseif tostring(b.id)=="general" then return false end
				local ap,bp=tonumber(a.position) or 10000,tonumber(b.position) or 10000
				if ap~=bp then return ap<bp end
				return Lower(tostring(a.name or ""))<Lower(tostring(b.name or ""))
			end)
			return channels
		end
		NAChat.refreshServerRail=function(force)
			local sidebar=chatFrame:FindFirstChild("ChannelSidebar")
			local rail=chatFrame:FindFirstChild("Tabs")
			if not sidebar or not rail then return end
			local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local list=sidebar.ChannelList
			local search=Lower(tostring(sidebar.Search.Text or ""))
			local mode=NAChat.sidebarMode or "public"
			local online=0
			for _,m in group and group.members or {} do
				local username=type(m)=="table" and m.username or m
				if NAChat.people[Lower(tostring(username))] then online+=1 end
			end
			local dots={}
			for key,count in NAChat.unread do
				local gid=NAChat.groupScope(key)
				if gid and count>0 then dots[gid]=true end
			end
			local home=rail:FindFirstChild("ChatTab");if home then home.BackgroundTransparency=mode=="public" and .14 or 1 end
			local dmRail=rail:FindFirstChild("DirectMessages");if dmRail then dmRail.BackgroundColor3=mode=="dm" and Color3.fromRGB(66,56,108) or Color3.fromRGB(35,41,54) end
			local groupIds={};for id in NAChat.groupRecords do groupIds[#groupIds+1]=id end
			table.sort(groupIds,function(a,b)return Lower(tostring(NAChat.groupRecords[a].name or ""))<Lower(tostring(NAChat.groupRecords[b].name or ""))end)
			local signature={mode,tostring(NAChat.activeGroupId),tostring(NAChat.activeChannelId),tostring(NAChat.currentDMTarget),search}
			signature[#signature+1]=tostring(online)
			for key,count in NAChat.unread do signature[#signature+1]=key..tostring(count) end
			for _,id in groupIds do local g=NAChat.groupRecords[id];signature[#signature+1]=id..tostring(g.name)..NAChat.groupColor(g)..NAChat.groupIcon(g) end
			for id,dm in NAChat.dmRecords do
				local display,uid,p=NAChat.identity(dm.name)
				signature[#signature+1]=id..tostring(dm.unread or 0)..display..tostring(uid)..tostring(p~=nil)
			end
			for _,channel in NAChat.groupChannelList(group) do signature[#signature+1]=tostring(channel.id)..tostring(channel.name)..tostring(channel.category)..tostring(channel.private)..tostring(channel.canSend)..tostring(channel.position) end
			if group then signature[#signature+1]=table.concat(group.favorites or {},",")end
			if group then signature[#signature+1]=tostring(NAChat.groupCount(group))..tostring(NAChat.groupPermission(group,"manage_channels"))..tostring(NAChat.groupPermission(group,"invite_members")) end
			local sig=table.concat(signature,"|")
			if group and sidebar:FindFirstChild("MyProfile") then sidebar.MyProfile.Hint.Text="Profile & server alerts" elseif sidebar:FindFirstChild("MyProfile") then sidebar.MyProfile.Hint.Text="Profile & privacy" end
			if not force and NAChat.railSignature==sig then NAChat.refreshMemberDrawer();return end
			NAChat.railSignature=sig
			local dmTotal=0
			for _,dm in NAChat.dmRecords do dmTotal+=dm.unread or 0 end
			if dmRail and dmRail:FindFirstChild("Unread") then dmRail.Unread.Visible=dmTotal>0 end
			local template=chatFrame:FindFirstChild("NAChatServerRailTemplate")
			if template then
				for _,child in rail:GetChildren() do if child.Name=="ServerRailItem" then child:Destroy() end end
				for i,id in groupIds do
					local g=NAChat.groupRecords[id]
					local b=template:Clone();b.Name="ServerRailItem";b.LayoutOrder=10+i;b.Visible=true
					b.BackgroundColor3=NAChat.activeGroupId==id and Color3.fromRGB(66,56,108) or Color3.fromRGB(35,41,54)
					if b:FindFirstChild("Unread") then b.Unread.Visible=dots[id]==true end
					NAChat.drawGroupGlyph(b.ServerGlyph,NAChat.groupIcon(g),NAChat.groupColor(g))
					b.Parent=rail
					MouseButtonFix(b,function()if sidebar.Search.Text~="" then sidebar.Search.Text="" end;NAChat.switchConversation(id)end)
				end
			end
			for _,child in list:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
			sidebar.Header.Title.Text=group and tostring(group.name or "Group") or (mode=="dm" and "Direct messages" or "Nameless Admin")
			sidebar.Header.Detail.Text=group and ("%d online / %d members"):format(online,NAChat.groupCount(group)) or (mode=="dm" and "Private conversations" or "Global conversation")
			sidebar.Search.PlaceholderText=group and "Find a channel" or "Find a conversation"
			sidebar.Footer.Members.Text=group and "Members" or "Find users"
			sidebar.Footer.Settings.Text=group and "Settings" or "Settings"
			local order=0
			local function heading(caption)
				local t=chatFrame:FindFirstChild("NAChatCategoryTemplate")
				if not t then return end
				order+=1;local h=t:Clone();h.Name="Category";h.Text=caption;h.LayoutOrder=order;h.Visible=true;h.Parent=list
			end
			local function channelRow(name,selected,iconName,locked,onSelect,count,dm)
				local display,uid
				if dm then display,uid=NAChat.identity(dm.name) end
				if search~="" and not Lower(name.." "..(display or "")):find(search,1,true) then return end
				local t=chatFrame:FindFirstChild("NAChatChannelRowTemplate")
				if not t then return end
				order+=1
				local b=t:Clone();b.Name="ChannelRow";b.LayoutOrder=order;b.Visible=true
				b.ChannelTitle.Text=name;b.BackgroundColor3=selected and Color3.fromRGB(58,62,81) or Color3.fromRGB(35,41,54)
				b.BackgroundTransparency=selected and 0 or .68
				if count and count>0 then
					b.ChannelTitle.Text=name.."   • "..count
					b.ChannelTitle.TextColor3=Color3.fromRGB(205,187,255)
				end
				if dm then
					b.Size=UDim2.new(1,-2,0,44)
					b.ChannelIcon.Visible=false
					b.ChannelTitle.Visible=false
					local tile=chatFrame.NAChatMemberTileTemplate:Clone()
					tile.Visible=true;tile.Interactable=false;tile.BackgroundTransparency=1
					tile.Position=UDim2.fromOffset(0,2);tile.Parent=b
					tile.MemberName.Text=display..(count and count>0 and ("  • "..count) or "")
					tile.Role.Text="@"..dm.name
					tile.Dot.BackgroundColor3=NAChat.people[Lower(dm.name)] and Color3.fromRGB(83,208,149) or Color3.fromRGB(121,130,148)
					NAChat.paintAvatar(tile.Avatar,dm.name,uid,false)
				end
				b.LockIcon.Visible=locked==true
				NAmanage.SetIcon(b.ChannelIcon,iconName,{fallback=iconName=="hash" and "grid" or "we-chat",size=17})
				if locked then NAmanage.SetIcon(b.LockIcon,"lock",{fallback="gear",size=13}) end
				b.Parent=list
				MouseButtonFix(b,onSelect)
			end
			if group then
				local channels=NAChat.orderedChannels(group)
				local favoriteHeading=false
				for _,channel in channels do
					if table.find(group.favorites or {},tostring(channel.id)) and (search=="" or Lower(tostring(channel.name)):find(search,1,true)) then
						if not favoriteHeading then heading("FAVORITES");favoriteHeading=true end
						channelRow(tostring(channel.name),tostring(channel.id)==tostring(NAChat.activeChannelId),"star",channel.private==true,function()NAChat.switchConversation(group.id,channel.id)end,NAChat.unread[conversationKey(group.id,channel.id)])
					end
				end
				local currentCategory=nil
				for _,channel in channels do
					local name=tostring(channel.name or "general")
					if search=="" or Lower(name):find(search,1,true) then
						local category=tostring(channel.category or "")
						if currentCategory~=category then currentCategory=category;heading(category~="" and string.upper(category) or "TEXT CHANNELS") end
						channelRow(name,tostring(channel.id)==tostring(NAChat.activeChannelId),channel.canSend==false and "lock" or "hash",channel.private==true,function()NAChat.switchConversation(group.id,channel.id)end,NAChat.unread[conversationKey(group.id,channel.id)])
					end
				end
			else
				if mode~="dm" then
					heading("GLOBAL")
					channelRow("public-chat",NAChat.activeConversation=="public","hash",false,function()NAChat.switchConversation(nil)end)
				end
				heading("DIRECT MESSAGES")
				local dms={};for _,dm in NAChat.dmRecords do dms[#dms+1]=dm end
				table.sort(dms,function(a,b)return Lower(a.name)<Lower(b.name)end)
				for _,dm in dms do
					channelRow("@"..dm.name,NAChat.currentDMTarget and Lower(NAChat.currentDMTarget)==Lower(dm.name),"message-circle",false,function()NAChat.openDM(dm.name)end,dm.unread,dm)
				end
				if #dms==0 then heading("Start from Find users") end
			end
			updateGroupButton()
			NAChat.layout()
			NAChat.refreshMemberDrawer()
		end
		NAChat.bindServerRail=function()
			local sidebar=chatFrame:FindFirstChild("ChannelSidebar")
			local rail=chatFrame:FindFirstChild("Tabs")
			local menu=chatFrame:FindFirstChild("ServerActionsMenu")
			local body=NAUIMANAGER and NAUIMANAGER.NAchatContent
			local tools=NAUIMANAGER and NAUIMANAGER.NAchatToolsBar
			if not sidebar or not rail or not tools or not menu then return end
			NAChat.toggleSidebar=function()
			chatFrame:SetAttribute("NAChatMembersOpen",false)
				chatFrame:SetAttribute("NAChatSidebarOpen",not chatFrame:GetAttribute("NAChatSidebarOpen"))
				NAChat.layout()
			end
			NAChat.toggleMemberDrawer=function()
				if not NAChat.activeGroupId then NAChat.switchTab("users");return end
				chatFrame:SetAttribute("NAChatMembersOpen",not chatFrame:GetAttribute("NAChatMembersOpen"))
				chatFrame:SetAttribute("NAChatSidebarOpen",false);NAChat.layout();NAChat.refreshMemberDrawer()
			end
			NAChat.toggleServerMenu=function()
				local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
				if not group then if NAChat.groupPopup then NAChat.groupPopup.Visible=not NAChat.groupPopup.Visible;NAChat.refreshGroupPicker() end;return end
				menu.Invite.Visible=NAChat.groupPermission(group,"invite_members")
				menu.CreateChannel.Visible=NAChat.groupFeatures(group)==true and NAChat.groupPermission(group,"manage_channels")
				menu.Visible=not menu.Visible
			end
			MouseButtonFix(sidebar.Header,function()NAChat.toggleServerMenu()end)
			MouseButtonFix(sidebar.Footer.Members,function()NAChat.toggleMemberDrawer()end)
			MouseButtonFix(sidebar.Footer.Settings,function()
				if NAChat.activeGroupId then NAChat.openServerSettings("Profile") else NAChat.switchTab("settings") end
			end)
			local nav=tools:FindFirstChild("ToggleChannels");if nav then MouseButtonFix(nav,NAChat.toggleSidebar)end
			local mem=tools:FindFirstChild("ToggleMembers");if mem then MouseButtonFix(mem,NAChat.toggleMemberDrawer)end
			sidebar.Search:GetPropertyChangedSignal("Text"):Connect(function()NAChat.refreshServerRail(true)end)
			MouseButtonFix(rail.DirectMessages,function()
				local selected=NAChat.currentDMTarget
				if not selected then for _,dm in NAChat.dmRecords do selected=dm.name;break end end
				if selected then NAChat.openDM(selected)else
					NAChat.switchConversation(nil);NAChat.sidebarMode="dm";NAChat.activeConversation="dm:_none";NAChat.currentDMTarget=nil
					if inputBox then inputBox.Text="";inputBox.PlaceholderText="Choose a user to send a DM" end
					chatFrame:SetAttribute("NAChatSidebarOpen",true);NAChat.refreshServerRail(true);renderConversation(true)
				end
			end)
			MouseButtonFix(rail.NewGroup,function()
				NAChat.switchConversation(nil)
				if NAChat.groupPopup then NAChat.groupPopup.Visible=true;NAChat.refreshGroupPicker();if NAChat.groupNameInput then NAChat.groupNameInput:CaptureFocus()end end
			end)
			for name,section in {Invite="Invites",Settings="Profile",CreateChannel="Channels",Permissions="Profile"} do
				MouseButtonFix(menu[name],function()menu.Visible=false;if name=="CreateChannel"then NAChat.settingsChannel=nil end;NAChat.openServerSettings(section)end)
			end
			MouseButtonFix(menu.Leave,function()
				local id=NAChat.activeGroupId;local svc=NAChat.service
				if id and svc and svc.LeaveGroup then
					if menu.Leave.Text~="Confirm leave?" then menu.Leave.Text="Confirm leave?";task.delay(4,function()if menu.Parent then menu.Leave.Text="Leave server"end end);return end
					menu.Leave.Text="Leave server";menu.Visible=false;svc.LeaveGroup(id)
				end
			end)
			NAChat.refreshServerRail(true)
		end


		NAChat.permissionDefinitions={
			{"manage_group","Manage server profile"},{"manage_roles","Manage roles / assign permissions"},{"manage_channels","Manage channels"},{"invite_members","Invite members"},{"moderate_messages","Moderate messages"},{"timeout_members","Timeout members"},{"kick_members","Kick members"},{"ban_members","Ban members"},{"manage_automod","Manage AutoMod"},{"view_audit","View audit log"},{"send_messages","Send messages"},{"view_channels","View channels"}
		}
		NAChat.settingsPermission=function(group,section)
			if not group then return false end
			if section=="Profile" or section=="Members" then return true end
			if section=="Invites" then return NAChat.groupPermission(group,"invite_members") end
			if not NAChat.groupFeatures(group) then return false end
			if section=="Channels" or section=="Roles" then return true end
			if section=="AutoMod" then return NAChat.groupPermission(group,"manage_automod") and type(group.automod)=="table" end
			if section=="Audit" then return NAChat.groupPermission(group,"view_audit") and type(group.audit)=="table" end
			if section=="Bans" then return NAChat.groupPermission(group,"ban_members") or NAChat.groupPermission(group,"timeout_members") end
			return false
		end
		NAChat.refreshServerSettings=function(force)
			local view=chatFrame:FindFirstChild("ServerSettingsView")
			local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			if not view or NAChat.activeTab~="groupSettings" then return end
			if not group then NAChat.switchTab("chat");return end
			local section=NAChat.settingsSection or "Profile"
			if not NAChat.settingsPermission(group,section) then section="Profile";NAChat.settingsSection=section;force=true end
			for _,b in view.Sections:GetChildren() do
				if b:IsA("TextButton") then b.Visible=NAChat.settingsPermission(group,b.Name);b.BackgroundColor3=b.Name==section and Color3.fromRGB(71,61,122) or Color3.fromRGB(35,41,54) end
			end
			task.defer(function()
				local nav=view:FindFirstChild("Sections")
				local current=nav and nav:FindFirstChild(section)
				if not current or not current.Visible or not view.Visible then return end
				local horizontal=nav.ScrollingDirection==Enum.ScrollingDirection.X
				local start=horizontal and current.AbsolutePosition.X-nav.AbsolutePosition.X or current.AbsolutePosition.Y-nav.AbsolutePosition.Y
				local width=horizontal and nav.AbsoluteSize.X or nav.AbsoluteSize.Y
				local size=horizontal and current.AbsoluteSize.X or current.AbsoluteSize.Y
				local pos=horizontal and nav.CanvasPosition.X or nav.CanvasPosition.Y
				pos+=math.min(0,start)+math.max(0,start+size-width)
				nav.CanvasPosition=horizontal and Vector2.new(math.max(0,pos),0) or Vector2.new(0,math.max(0,pos))
			end)
			local revision={tostring(group.id),section,tostring(group.name),tostring(group.description),tostring(group.icon),tostring(group.color),tostring(group.banner),tostring(group.bannerColor)}
			for _,def in NAChat.permissionDefinitions do revision[#revision+1]=tostring(NAChat.groupPermission(group,def[1])) end
			for _,r in group.roles or {} do
				revision[#revision+1]=tostring(r.id)..tostring(r.position)..tostring(r.name)..tostring(r.color)
				for _,def in NAChat.permissionDefinitions do revision[#revision+1]=tostring(r.permissions and r.permissions[def[1]])end
			end
			for _,c in NAChat.groupChannelList(group) do revision[#revision+1]=tostring(c.id)..tostring(c.name)..tostring(c.category)..tostring(c.private)..tostring(c.position)..table.concat(c.roleIds or {},",")..table.concat(c.memberNames or {},",") end
			for _,m in group.members or {} do local name=type(m)=="table" and tostring(m.username or m.name or "") or tostring(m);revision[#revision+1]=name..NAChat.roleNames(group,name) end
			if group.automod then revision[#revision+1]=table.concat(group.automod.words or {},",")..tostring(group.automod.spamEnabled)..tostring(group.automod.spamLimit) end
			for _,name in group.pending or {} do revision[#revision+1]=tostring(name) end
			for _,invite in group.inviteCodes or {} do revision[#revision+1]=tostring(invite.code)..tostring(invite.expiresAt)..tostring(invite.uses)..tostring(invite.maxUses)end
			for _,entry in group.audit or {} do revision[#revision+1]=tostring(entry.timestamp)..tostring(entry.action)..tostring(entry.actor)..tostring(entry.target)end
			for _,entry in group.bans or {} do revision[#revision+1]=tostring(entry.username)..tostring(entry.at)end
			for _,entry in group.timeouts or {} do revision[#revision+1]=tostring(entry.username)..tostring(entry["until"])end
			local sig=table.concat(revision,"|")
			local access={}
			for _,def in NAChat.permissionDefinitions do access[#access+1]=tostring(NAChat.groupPermission(group,def[1])) end
			for _,room in NAChat.groupChannelList(group) do access[#access+1]=tostring(room.id) end
			access=table.concat(access,"|")
			if access~=NAChat.settingsAccess then force=true;NAChat.settingsAccess=access end
			if not force and NAChat.settingsRevision==sig then return end
			if not force and NAChat.settingsDirty and not NAChat.settingsAwaiting then return end
			NAChat.settingsRevision=sig;NAChat.settingsAwaiting=false;NAChat.settingsDirty=false
			view.Header.Text=tostring(group.name or "Server").." / "..({Profile="Profile",Channels="Channels",Members="Members",Roles="Roles",Invites="Invites",AutoMod="AutoMod",Audit="Audit log",Bans="Bans"})[section]
			view.Header.TextColor3=Color3.fromRGB(237,241,249)
			local editor=view.Editor
			for _,child in editor:GetChildren() do if child:IsA("GuiObject") then child:Destroy() end end
			if force then editor.CanvasPosition=Vector2.zero end
			local order=0
			local function mount(templateName)
				local template=chatFrame:FindFirstChild(templateName)
				if not template then return nil end
				order+=1;local row=template:Clone();row.Name="SettingsRow";row.LayoutOrder=order;row.Visible=true;row.Parent=editor
				return row
			end
			local function title(value)local row=mount("NAChatSettingTitleTemplate");if row then row.Text=tostring(value) end;return row end
			local function info(value)local row=mount("NAChatSettingTextTemplate");if row then row.Text=tostring(value);row.Size=UDim2.new(1,-14,0,math.max(29,math.ceil(#row.Text/40)*16+10)) end;return row end
			local function field(label,value,placeholder)
				local row=mount("NAChatSettingFieldTemplate");if not row then return end
				row.Caption.Text=label;row.Value.Text=tostring(value or "");row.Value.PlaceholderText=placeholder or ""
				row.Value:GetPropertyChangedSignal("Text"):Connect(function()NAChat.settingsDirty=true end)
				return row.Value
			end
			local function action(label,fn,danger)
				local row=mount("NAChatSettingActionTemplate");if not row then return end
				row.Text=label
				row.BackgroundColor3=danger and Color3.fromRGB(83,46,57) or Color3.fromRGB(87,74,148)
				MouseButtonFix(row,function()
					if danger and row.Text~="Confirm?" then row.Text="Confirm?";task.delay(4,function()if row.Parent then row.Text=label end end);return end
					row.Text=label;fn()
				end)
				return row
			end
			local function item(label,detail,fn)
				local row=mount("NAChatSettingItemTemplate");if not row then return end
				row.Caption.Text=tostring(label);row.Detail.Text=tostring(detail or "")
				if fn then MouseButtonFix(row,fn)else row.Active=false;row.AutoButtonColor=false end
				return row
			end
			local function toggle(label,enabled,onChange,disabled)
				local row=mount("NAChatSettingToggleTemplate");if not row then return end
				local value=enabled==true
				row.Caption.Text=label
				local function draw()
					row.Switch.BackgroundColor3=value and Color3.fromRGB(52,127,99) or Color3.fromRGB(69,75,89)
					row.Switch.Thumb.Position=UDim2.fromOffset(value and 24 or 3,3)
				end
				draw()
				if not disabled then MouseButtonFix(row,function()value=not value;draw();NAChat.settingsDirty=true;if onChange then onChange(value)end end)
				else row.AutoButtonColor=false;row.Active=false;row.Caption.TextColor3=Color3.fromRGB(150,156,175);row.Caption.Text=label.."  ·  Locked" end
				return row
			end
			local function feedback(message,errorState)
				view.Header.Text=tostring(message)
				view.Header.TextColor3=errorState and Color3.fromRGB(255,154,166) or Color3.fromRGB(171,215,193)
				originalIO.setStatus("NA Chat: "..tostring(message),errorState and STATUS_COLORS.err or STATUS_COLORS.info)
			end
			local function request(method,...)
				local svc=NAChat.service
				if not svc or type(svc[method])~="function" then feedback("Update requires the new server",true);return false end
				NAChat.settingsAwaiting=true
				local ok,result=pcall(svc[method],tostring(group.id),...)
				if not ok or result~=true then NAChat.settingsAwaiting=false;feedback("Request failed",true);return false end
				NAChat.settingsDirty=false;feedback("Request sent",false)
				task.delay(5,function()if NAChat.settingsAwaiting then NAChat.settingsAwaiting=false end end)
				return true
			end
			local function trim(value)return tostring(value or ""):match("^%s*(.-)%s*$") or "" end
			local function hex(value)local v=trim(value):gsub("^#",""):upper();return v:match("^%x%x%x%x%x%x$") and v or nil end
			local function words(value)
				local out,seen={},{}
				for part in tostring(value or ""):gmatch("[^,\n]+") do local v=trim(part);if v~="" and not seen[Lower(v)]then seen[Lower(v)]=true;out[#out+1]=v end end
				return out
			end
			local function chooseRole(id)
				NAChat.settingsRole=id
				NAChat.refreshServerSettings(true)
			end
			local roleRows=table.clone(group.roles or {})
			table.sort(roleRows,function(a,b)return (tonumber(a.position)or 0)>(tonumber(b.position)or 0)end)
			if section=="Profile" then
				title("Server profile")
				action("My profile and server alerts",function()NAChat.showProfile(Players.LocalPlayer.Name)end)
				local preview=mount("NAChatServerProfileTemplate")
				local icon=NAChat.groupIcon(group);local banner=tostring(group.banner or "none")
				local bannerColor=hex(group.bannerColor or group.color or "78AAFF") or "78AAFF"
				local function redraw(name,color)
					if not preview then return end
					preview.ServerName.Text=name;preview.MemberCount.Text=("%d members"):format(NAChat.groupCount(group))
					NAChat.drawGroupGlyph(preview.ProfileIcon,icon,color or NAChat.groupColor(group))
					local surface=preview.Banner;surface.BackgroundColor3=colorFromHex(bannerColor);surface.ClipsDescendants=true
					for _,child in surface:GetChildren() do if child.Name=="BannerDetail" then child:Destroy() end end
					if banner=="gradient" then
						local gradient=InstanceNew("UIGradient",surface);gradient.Name="BannerDetail";gradient.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(94,103,143));gradient.Rotation=18
					elseif banner=="waves" or banner=="grid" then
						for n=1,5 do
							local line=InstanceNew("Frame",surface);line.Name="BannerDetail";line.BorderSizePixel=0;line.BackgroundColor3=Color3.fromRGB(255,255,255);line.BackgroundTransparency=.8
							if banner=="waves" then line.Size=UDim2.new(.31,0,1.3,0);line.Position=UDim2.new((n-1)*.26,-22,-.13,0);line.Rotation=20;local corner=InstanceNew("UICorner",line);corner.CornerRadius=UDim.new(1,0)
							else line.Size=UDim2.new(1,0,0,1);line.Position=UDim2.new(0,0,n/6,0) end
						end
					end
				end
				redraw(tostring(group.name or "Group"),NAChat.groupColor(group))
				info(tostring(group.description or "")~="" and group.description or "No description yet.")
				if NAChat.groupPermission(group,"manage_group") then
					local name=field("Server name",group.name,"Name")
					local advanced=NAChat.groupFeatures(group)==true
					local description=advanced and field("Description",group.description,"A short description") or nil
					local color=field("Icon color",NAChat.groupColor(group),"Hex color")
					local bannerHex=advanced and field("Banner color",bannerColor,"Hex color") or nil
					local iconButton,bannerButton
					iconButton=action("Icon: "..icon,function()
						local index=table.find(NAChat.groupIcons,icon) or 1;icon=NAChat.groupIcons[index%#NAChat.groupIcons+1];iconButton.Text="Icon: "..icon;NAChat.settingsDirty=true;redraw(name.Text,hex(color.Text) or NAChat.groupColor(group))
					end)
					if advanced then bannerButton=action("Banner: "..banner,function()
						local presets={"none","gradient","waves","grid"};local i=table.find(presets,banner)or 1;banner=presets[i%#presets+1];bannerButton.Text="Banner: "..banner;NAChat.settingsDirty=true;redraw(name.Text,hex(color.Text) or NAChat.groupColor(group))
					end) end
					for _,f in {name,color,bannerHex} do if f then f:GetPropertyChangedSignal("Text"):Connect(function()bannerColor=bannerHex and hex(bannerHex.Text)or bannerColor;redraw(name.Text,hex(color.Text)or NAChat.groupColor(group))end)end end
					action("Save server profile",function()
						local chosen=hex(color.Text);local chosenBanner=bannerHex and hex(bannerHex.Text) or bannerColor
						if trim(name.Text)=="" or not chosen or not chosenBanner then feedback("Name and valid hex colors required",true);return end
						local payload={name=trim(name.Text),icon=icon,color=chosen}
						if advanced then payload.description=trim(description.Text);payload.banner=banner;payload.bannerColor=chosenBanner end
						request("UpdateGroup",payload)
					end)
				end
				title("Your permissions")
				if NAChat.groupFeatures(group) then for _,def in NAChat.permissionDefinitions do toggle(def[2],NAChat.groupPermission(group,def[1]),nil,true) end else info("Advanced permissions require the updated chat server and client.") end
			elseif section=="Channels" then
				title("Channels")
				local canManage=NAChat.groupPermission(group,"manage_channels")
				local ordered=NAChat.orderedChannels(group)
				for _,channel in ordered do
					local label="# "..tostring(channel.name or "Channel")
					item(label,(channel.private and "Private" or "Visible to members")..(tostring(channel.category or "")~="" and (" | "..channel.category) or ""),function()NAChat.settingsChannel=tostring(channel.id);NAChat.refreshServerSettings(true)end)
				end
				if canManage then
					action("Create channel",function()NAChat.settingsChannel=false;NAChat.refreshServerSettings(true)end)
					local selected=NAChat.settingsChannel and NAChat.groupChannel(group,NAChat.settingsChannel)
					if selected and tostring(selected.id)=="general" then info("General is the permanent default channel and cannot be changed.") end
					if (selected and tostring(selected.id)~="general") or NAChat.settingsChannel==false then
						title(selected and ("Edit #"..tostring(selected.name)) or "New channel")
						if selected and selected.position~=nil then
							local index=table.find(ordered,selected)
							local previous=index and ordered[index-1]
							local following=index and ordered[index+1]
							local function move(other)
								if other and tostring(other.id)~="general" and other.category==selected.category then request("UpdateGroupChannel",tostring(selected.id),{position=other.position})end
							end
							if previous and tostring(previous.id)~="general" and previous.category==selected.category then action("Move channel up",function()move(previous)end)end
							if following and following.category==selected.category then action("Move channel down",function()move(following)end)end
						end
						local name=field("Channel name",selected and selected.name or "","Channel name")
						local category=field("Category",selected and selected.category or "","Leave blank for uncategorized")
						local private=selected and selected.private==true or false
						local allowed={}
						for _,id in selected and selected.roleIds or {} do allowed[tostring(id)]=true end
						toggle("Private channel",private,function(v)private=v end,selected and tostring(selected.id)=="general")
						info("Private channels are visible only to selected roles and members.")
						for _,role in roleRows do
							if tostring(role.id)~="everyone"then
								local rid=tostring(role.id)
								toggle("Allow role: "..tostring(role.name),allowed[rid]==true,function(v)allowed[rid]=v end)
							end
						end
						local members=field("Allow individual members",selected and table.concat(selected.memberNames or {},", ") or "","Comma-separated usernames")
						action(selected and "Save channel" or "Create channel",function()
							if trim(name.Text)=="" then feedback("Enter a channel name",true);return end
							local roleIds={};for id,on in allowed do if on then roleIds[#roleIds+1]=id end end
							local payload={name=trim(name.Text),category=trim(category.Text),private=private,roleIds=private and roleIds or {},memberNames=private and words(members.Text) or {}}
							if selected then request("UpdateGroupChannel",tostring(selected.id),payload)else request("CreateGroupChannel",payload)end
						end)
						if selected and tostring(selected.id)~="general" then action("Delete channel",function()NAChat.settingsChannel=nil;request("DeleteGroupChannel",tostring(selected.id))end,true)end
					end
				end
			elseif section=="Roles" then
				title("Roles")
				info("Higher role positions control lower roles. Server checks permission grants and hierarchy.")
				local canManage=NAChat.groupPermission(group,"manage_roles")
				local selected=nil
				for _,role in roleRows do
					local id=tostring(role.id)
					if NAChat.settingsRole==id then selected=role end
					local tile=item(tostring(role.name or "Role"),("Position %d%s"):format(tonumber(role.position)or 0,role.fixed and " / Default" or ""),function()chooseRole(id)end)
					if tile then
						tile.Caption.TextColor3=colorFromHex(role.color):Lerp(Color3.new(1,1,1),.28)
						if NAChat.settingsRole==id then tile.BackgroundColor3=Color3.fromRGB(61,56,94) end
					end
				end
				if canManage then action("Create role",function()chooseRole(false)end)end
				if selected or NAChat.settingsRole==false then
					title(selected and ("Role: "..tostring(selected.name)) or "New role")
					local name=field("Role name",selected and selected.name or "","Role name")
					local color=field("Role color",selected and selected.color or "78AAFF","Hex color")
					local position=selected and field("Position",selected.position or 0,"Higher number = higher rank")
					local perms=table.clone(selected and selected.permissions or {})
					for _,def in NAChat.permissionDefinitions do perms[def[1]]=perms[def[1]]==true end
					local canEdit=canManage and (not selected or NAChat.groupRoleControl(group,selected))
					if selected and selected.fixed then name.TextEditable=false;color.TextEditable=false;if position then position.TextEditable=false end end
					if not canEdit then name.TextEditable=false;color.TextEditable=false;if position then position.TextEditable=false end end
					for _,def in NAChat.permissionDefinitions do
						local key=def[1]
						toggle(def[2],perms[key]==true,function(v)perms[key]=v end,not canEdit or not NAChat.groupPermission(group,key))
					end
					if canEdit then action(selected and "Save role" or "Create role",function()
						local h=hex(color.Text);if trim(name.Text)=="" or not h then feedback("Role name and hex color required",true);return end
						local payload={name=trim(name.Text),color=h,permissions=perms}
						if selected then
							local pos=tonumber(position and position.Text)
							if not pos or pos~=math.floor(pos) or (selected.fixed and pos~=0) or (not selected.fixed and (pos<1 or pos>1000 or pos>=NAChat.groupRank(group,Players.LocalPlayer.Name))) then feedback("Invalid role position for your hierarchy",true);return end
							payload.position=pos;request("UpdateGroupRole",tostring(selected.id),payload)
						else request("CreateGroupRole",payload)end
					end)
					if selected and not selected.fixed then action("Delete role",function()NAChat.settingsRole=nil;request("DeleteGroupRole",tostring(selected.id))end,true)end end
				end
			elseif section=="Members" then
				title(NAChat.settingsMember and "Member actions" or ("Members (%d)"):format(NAChat.groupCount(group)))
				if NAChat.settingsMember then action("Show all members",function()NAChat.settingsMember=nil;NAChat.refreshServerSettings(true)end) end
				local chosen
				for _,member in group.members or {} do
					local name=type(member)=="table" and tostring(member.username or member.name or "") or tostring(member)
					if name~="" then
						if NAChat.settingsMember==name then chosen=name end
						if not NAChat.settingsMember or name==NAChat.settingsMember then
							local display=NAChat.identity(name,group)
							local tile=item(display.."  @"..name,NAChat.roleNames(group,name),function()NAChat.settingsMember=name;NAChat.refreshServerSettings(true)end)
							local _,color=NAChat.topRole(group,name)
							if tile then tile.Caption.TextColor3=colorFromHex(color) end
						end
					end
				end
				if chosen then
					title("Manage @"..chosen)
					local isOwner=Lower(chosen)==Lower(tostring(group.owner or ""))
					local canTarget=NAChat.groupTargetControl(group,chosen)
					if not canTarget and not isOwner then info("You cannot manage a member at or above your role, or yourself.") end
					if isOwner then info("The server owner's permissions cannot be changed.")end
					if canTarget and NAChat.groupFeatures(group) and NAChat.groupPermission(group,"manage_roles") then
						local assigned={}
						for _,id in (group.memberRoles and group.memberRoles[chosen]) or {} do assigned[tostring(id)]=true end
						local canAssign=true
						for _,role in roleRows do if assigned[tostring(role.id)] and not NAChat.groupRoleControl(group,role) then canAssign=false end end
						for _,role in roleRows do
							local rid=tostring(role.id)
							if not role.fixed and rid~="everyone" then toggle("Assign "..tostring(role.name),assigned[rid]==true,function(v)assigned[rid]=v end,not canAssign or not NAChat.groupRoleControl(group,role))end
						end
						if canAssign then action("Save member roles",function()
							local ids={};for id,on in assigned do if on and id~="everyone" then ids[#ids+1]=id end end
							request("SetGroupMemberRoles",chosen,ids)
						end)else info("A current role is outside your management authority.")end
					end
					if canTarget and NAChat.groupFeatures(group) and (NAChat.groupPermission(group,"timeout_members") or NAChat.groupPermission(group,"kick_members") or NAChat.groupPermission(group,"ban_members")) then
						title("Moderation")
						local reason=field("Reason","","Optional reason")
						local function presets(target,values)
							local row=mount("NAChatSettingTextTemplate")
							row.Text="";row.Size=UDim2.new(1,-14,0,36)
							for n,v in values do
								local b=chatFrame.NAChatSettingActionTemplate:Clone()
								b.Text=v;b.Name="Preset";b.Visible=true;b.TextSize=12
								b.BackgroundColor3=Color3.fromRGB(52,54,78)
								b.Size=UDim2.new(1/#values,-4,1,0);b.Position=UDim2.fromScale((n-1)/#values,0)
								b.Parent=row;MouseButtonFix(b,function()target.Text=v end)
							end
						end
						presets(reason,{"Spam","Abuse","Flooding"})
						if NAChat.groupPermission(group,"timeout_members") then
						local duration=field("Timeout duration","5m","30s, 5m, 1h or 1d")
						presets(duration,{"30s","5m","1h","1d"})
							action("Timeout member",function()
								local amount,suffix=Lower(trim(duration.Text)):match("^(%d+)%s*(%a*)$")
								local mult=({s=1,m=60,h=3600,d=86400,[""]=1})[suffix or ""]
								local seconds=tonumber(amount)and mult and tonumber(amount)*mult
								if not seconds or seconds<1 or seconds>2592000 then feedback("Enter 1s to 30d",true);return end
								request("GroupModerate","timeout",chosen,seconds,trim(reason.Text))
							end)
							action("Remove timeout",function()request("GroupModerate","untimeout",chosen,nil,trim(reason.Text))end)
						end
						if NAChat.groupPermission(group,"kick_members") then action("Kick member",function()request("GroupModerate","kick",chosen,nil,trim(reason.Text))end,true)end
						if NAChat.groupPermission(group,"ban_members") then action("Ban member",function()request("GroupModerate","ban",chosen,nil,trim(reason.Text))end,true)end
					end
				end
			elseif section=="Invites" then
				title("Invites")
				local target=field("Invite username","","Username")
				action("Send invitation",function()local name=trim(target.Text);if name~=""then request("InviteToGroup",name)end end)
				title("Pending invitations")
				if #(group.pending or {})==0 then info("No pending invitations.")end
				for _,name in group.pending or {} do action("Revoke @"..tostring(name),function()request("RevokeGroupInvite",tostring(name))end,true)end
				if NAChat.service and NAChat.service.CreateInviteCode then
					title("Invite codes")
					local duration=3600
					local durations={{900,"15 minutes"},{3600,"1 hour"},{86400,"1 day"},{604800,"7 days"}}
					local preset
					preset=action("Expires in: 1 hour",function()
						local index=1
						for i,v in durations do if v[1]==duration then index=i;break end end
						local nextPreset=durations[index%#durations+1];duration=nextPreset[1];preset.Text="Expires in: "..nextPreset[2]
					end)
					local uses=field("Maximum uses","5","1 to 25")
					action("Generate invite code",function()
						local value=tonumber(uses.Text)
						if value and value%1==0 and value>=1 and value<=25 then request("CreateInviteCode",duration,value) else feedback("Enter 1 to 25 uses",true)end
					end)
					for _,invite in group.inviteCodes or {} do
						local code=tostring(invite.code or "")
						if code~="" then
							local at=tonumber(invite.expiresAt)
							item(code,("%d/%d uses%s"):format(tonumber(invite.uses)or 0,tonumber(invite.maxUses)or 0,at and (" / "..os.date("%m/%d %H:%M",math.floor(at))) or ""),function()
								local copy=setclipboard or toclipboard
								if type(copy)=="function" then pcall(copy,code);feedback("Invite code copied",false)else feedback("Select and copy the displayed code",false)end
							end)
							action("Revoke invite code",function()request("RevokeInviteCode",code)end,true)
						end
					end
				end
			elseif section=="AutoMod" then
				title("Safety / AutoMod")
				info("Global filters stay on. Separate blocked phrases with commas. Rules also apply to edits and private rooms.")
				local model=group.automod or {}
				local blocked=field("Blocked words",table.concat(model.words or {},", "),"Comma-separated phrases")
				blocked.MultiLine=true;blocked.TextWrapped=true;blocked.Parent.Size=UDim2.new(1,-4,0,96);blocked.Size=UDim2.new(1,-14,0,68)
				local spam=model.spamEnabled==true
				toggle("Spam protection",spam,function(v)spam=v end)
				local limit=field("Messages per 5 seconds",model.spamLimit or 6,"3 to 20")
				action("Save AutoMod rules",function()
					local count=tonumber(trim(limit.Text));if not count or count~=math.floor(count) or count<3 or count>20 then feedback("Enter a message limit from 3 to 20",true);return end
					request("UpdateGroupAutoMod",{words=words(blocked.Text),spamEnabled=spam,spamLimit=count})
				end)
			elseif section=="Audit" then
				title("Audit log")
				local entries=group.audit or {}
				if #entries==0 then info("No recent moderation actions.")end
				for i=math.min(#entries,100),1,-1 do
					local e=entries[i];if type(e)=="table"then
						local at=tonumber(e.timestamp)
						local room=e.channelId and NAChat.groupChannel(group,e.channelId)
						local scope=room and ("  #"..room.name) or ""
						item(tostring(e.action or "Action"):gsub("_"," ")..scope.."  ·  "..tostring(e.target or ""),tostring(e.actor or "System")..(at and ("  ·  "..os.date("%m/%d %H:%M",math.floor(at)))or ""))
					end
				end
			elseif section=="Bans" then
				title("Banned members")
				local bans=group.bans or {}
				if #bans==0 then info("No banned members.")end
				for _,b in bans do
					local name=tostring(b.username or "")
					item(name,tostring(b.reason or "No reason"))
					if NAChat.groupPermission(group,"ban_members") then action("Unban @"..name,function()request("GroupModerate","unban",name,nil,"")end,true)end
				end
				title("Active timeouts")
				for _,b in group.timeouts or {} do
					local name=tostring(b.username or "");local untilAt=tonumber(b["until"])or 0
					item(name,tostring(b.reason or "").." | "..tostring(math.max(0,math.ceil(untilAt-os.time()))).."s left")
					if NAChat.groupPermission(group,"timeout_members")then action("Remove timeout @"..name,function()request("GroupModerate","untimeout",name,nil,"")end,true)end
				end
			end
		end
		NAChat.openServerSettings=function(section,member)
			local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
			local view=chatFrame:FindFirstChild("ServerSettingsView")
			if not group or not view then return end
			if NAChat.settingsGroupId~=tostring(group.id) then
				NAChat.settingsGroupId=tostring(group.id);NAChat.settingsChannel=nil;NAChat.settingsRole=nil;NAChat.settingsMember=nil
			end
			if section=="Members" then NAChat.settingsMember=member end
			NAChat.settingsSection=NAChat.settingsPermission(group,section) and section or "Profile"
			local menu=chatFrame:FindFirstChild("ServerActionsMenu");if menu then menu.Visible=false end
			chatFrame:SetAttribute("NAChatSidebarOpen",false);chatFrame:SetAttribute("NAChatMembersOpen",false)
			NAChat.switchTab("groupSettings")
			NAChat.refreshServerSettings(true)
		end
		NAChat.bindServerSettings=function()
			local window=chatFrame:FindFirstChild("ServerSettingsView")
			if not window then return end
			MouseButtonFix(window.Back,function()NAChat.switchTab("chat");NAChat.refreshServerRail(true)end)
			for _,button in window.Sections:GetChildren()do
				if button:IsA("TextButton")then MouseButtonFix(button,function()NAChat.settingsSection=button.Name;NAChat.refreshServerSettings(true)end)end
			end
		end

		NAChat.refreshGroupPicker = function()
			if NAChat.refreshServerRail then NAChat.refreshServerRail(false) end
			updateGroupButton()
			if not NAChat.groupListFrame or not NAChat.groupPopup or not NAChat.groupPopup.Visible then return end
			for _, child in NAChat.groupListFrame:GetChildren() do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end

			local publicButton = makeConversationButton(NAChat.groupListFrame, "Public chat", NAChat.activeConversation=="public")
			publicButton.LayoutOrder=0
			MouseButtonFix(publicButton, function()
				if NAChat.switchConversation then
					NAChat.switchConversation(nil)
				end
			end)

			local dms={}
			for _, dm in NAChat.dmRecords do dms[#dms+1]=dm end
			table.sort(dms,function(a,b) return Lower(a.name)<Lower(b.name) end)
			for index,dm in dms do
				local row=makeConversationButton(NAChat.groupListFrame,"@"..dm.name,NAChat.currentDMTarget and Lower(NAChat.currentDMTarget)==Lower(dm.name),{private=true,icon="message-circle",color="E4AF78",unread=dm.unread})
				row.LayoutOrder=index
				MouseButtonFix(row,function() NAChat.openDM(dm.name) end)
			end
			local ids = {}
			for id in NAChat.groupRecords do
				Insert(ids, id)
			end
			table.sort(ids, function(a, b)
				return tostring(NAChat.groupRecords[a].name or "") < tostring(NAChat.groupRecords[b].name or "")
			end)
			for index, id in ids do
				local group = NAChat.groupRecords[id]
				local button = makeConversationButton(NAChat.groupListFrame, tostring(group.name or "Group"), tostring(NAChat.activeGroupId or "") == tostring(id), group)
				button.LayoutOrder=#dms+index
				MouseButtonFix(button, function()
					if NAChat.switchConversation then
						NAChat.switchConversation(id)
					end
				end)
			end

			updateGroupButton()
			NAChat.refreshGroupDetails()
		end

		NAChat.saveDraft=function()
			if NAChat.clearTyping then NAChat.clearTyping() end
			if inputBox then
				NAChat.drafts[NAChat.activeConversation]=(not composeEditEntry and not composeReplyEntry and inputBox.Text) or ""
			end
		end
		NAChat.restoreDraft=function()
			if inputBox then inputBox.Text=NAChat.drafts[NAChat.activeConversation] or "" end
		end
		NAChat.openDM=function(name)
			if NAChat.utilityMode then NAChat.closeUtility()end
			if NAChat.blockedUsers and NAChat.blockedUsers[Lower(tostring(name or ""))] then originalIO.setStatus("NA Chat: this user is blocked",STATUS_COLORS.info);return end
		NAChat.hideProfile()
			name=tostring(name or "")
			if name=="" then return end
			local key="dm:"..Lower(name)
			NAChat.saveDraft()
			clearComposeMode()
			hideMessageContextMenu()
			local record=NAChat.dmRecords[key] or {name=name}
			record.unread=0
			NAChat.dmRecords[key]=record
			NAChat.activeConversation=key
			NAChat.activeGroupId=nil
			NAChat.activeChannelId=nil
			NAChat.sidebarMode="dm"
			NAChat.currentDMTarget=name
			chatFrame:SetAttribute("NAChatGroupMode",false)
			chatFrame:SetAttribute("NAChatMembersOpen",false)
			chatFrame:SetAttribute("NAChatSidebarOpen",false)
			refreshComposePlaceholder()
			NAChat.restoreDraft()
			if NAChat.groupInviteInput then NAChat.groupInviteInput.Parent.Visible=false end
			if NAChat.groupLeaveButton then NAChat.groupLeaveButton.Visible=false end
			if NAChat.groupPopup then NAChat.groupPopup.Visible=false end
			updateGroupButton()
			local menu=chatFrame:FindFirstChild("ServerActionsMenu");if menu then menu.Visible=false end
			NAChat.layout()
			if NAChat.activeTab~="chat" then NAChat.switchTab("chat") end
			if NAChat.refreshServerRail then NAChat.refreshServerRail() end
			renderConversation(true)
		end
		NAChat.switchConversation = function(groupId,channelId)
			if NAChat.utilityMode then NAChat.closeUtility()end
		NAChat.hideProfile()
			local normalized = groupId and tostring(groupId) or nil
			if normalized and not NAChat.groupRecords[normalized] then return end
			NAChat.saveDraft()
			clearComposeMode()
			hideMessageContextMenu()
			NAChat.activeGroupId = normalized
			local group=normalized and NAChat.groupRecords[normalized]
			if group and chatFrame:FindFirstChild("Container") and chatFrame.Container:FindFirstChild("MemberDrawer") and chatFrame.Container.MemberDrawer:FindFirstChild("Search") then chatFrame.Container.MemberDrawer.Search.Text="" end
			local channel=group and NAChat.groupChannel(group,channelId or "general")
			if group and not channel then channel=NAChat.groupChannelList(group)[1] end
			NAChat.activeChannelId=channel and tostring(channel.id) or nil
			NAChat.activeConversation=conversationKey(normalized,normalized and (NAChat.activeChannelId or "_unavailable") or nil)
			NAChat.unread[NAChat.activeConversation]=nil
			NAChat.sidebarMode=normalized and "group" or "public"
			chatFrame:SetAttribute("NAChatGroupMode",normalized~=nil)
			chatFrame:SetAttribute("NAChatMembersOpen",false)
			chatFrame:SetAttribute("NAChatSidebarOpen",false)
			NAChat.currentDMTarget = nil
			refreshComposePlaceholder()
			NAChat.restoreDraft()
			if NAChat.groupInviteInput then
				NAChat.groupInviteInput.Parent.Visible = normalized ~= nil
			end
			if NAChat.groupLeaveButton then
				NAChat.groupLeaveButton.Visible = normalized ~= nil
			end
			updateGroupButton()
			if NAChat.groupPopup then
				NAChat.groupPopup.Visible = false
			end
			local menu=chatFrame:FindFirstChild("ServerActionsMenu");if menu then menu.Visible=false end
			NAChat.layout()
			if NAChat.activeTab ~= "chat" then
				NAChat.switchTab("chat")
			else
				renderConversation()
			end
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

		local function bindGroupUi()
			const bar, body = NAUIMANAGER.NAchatToolsBar, NAUIMANAGER.NAchatContent
			const button = bar and bar:FindFirstChild("NAChatGroups")
			const popup = body and body:FindFirstChild("NAChatGroupPopup")
			const prompt = chatFrame:FindFirstChild("NAChatInvitePrompt")
			if not (button and popup and prompt) then return end
			NAChat.groupButton = button
			NAChat.groupPopup = popup
			NAChat.groupListFrame = popup.GroupList
			NAChat.groupNameInput = popup.CreateRow.GroupNameInput
			NAChat.groupInviteInput = popup.InviteRow.GroupInviteInput
			NAChat.groupInviteButton = popup.InviteRow.InviteGroup
			NAChat.groupLeaveButton = popup.LeaveGroup
			local settings=popup:FindFirstChild("GroupSettings")
			if settings then
				MouseButtonFix(settings.IconPicker,function()
					local index=table.find(NAChat.groupIcons,NAChat.groupDraftIcon) or 1
					NAChat.groupDraftIcon=NAChat.groupIcons[index % #NAChat.groupIcons + 1]
					NAmanage.SetIcon(settings.IconPicker.Icon,NAChat.groupDraftIcon,{size=18,fallback=NAChat.groupIconFallback[NAChat.groupDraftIcon]})
				end)
				MouseButtonFix(settings.Save,function()
					local group=NAChat.activeGroupId and NAChat.groupRecords[tostring(NAChat.activeGroupId)]
					if not group or not NAChat.groupOwner(group) then return end
					local svc=NAChat.service
					local name=tostring(settings.NameInput.Text):match("^%s*(.-)%s*$")
					local color=tostring(settings.ColorInput.Text):gsub("^#",""):upper()
					if not color:match("^%x%x%x%x%x%x$") or not name or name=="" then
						originalIO.setStatus("NA Chat: enter a group name and 6-digit hex color",STATUS_COLORS.err); return
					end
					if svc and type(svc.UpdateGroup)=="function" then
						local ok,res=pcall(svc.UpdateGroup,tostring(group.id),{name=name,icon=NAChat.groupDraftIcon or "users",color=color})
						if not (ok and res~=false) then originalIO.setStatus("NA Chat: group update failed",STATUS_COLORS.err) end
					else originalIO.setStatus("NA Chat: group management unavailable",STATUS_COLORS.err) end
				end)
			end
			NAChat.groupInvitePrompt = prompt
			NAChat.groupInvitePromptTitle = prompt.Title
			NAChat.groupInvitePromptText = prompt.Message
			NAChat.groupInviteAcceptButton = prompt.AcceptGroupInvite
			NAChat.groupInviteDeclineButton = prompt.DeclineGroupInvite
			const createButton = popup.CreateRow.CreateGroup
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

			MouseButtonFix(NAChat.groupLeaveButton, function()
				local svc = NAChat.service
				if svc and svc.LeaveGroup and NAChat.activeGroupId then
					local ok, result = pcall(svc.LeaveGroup, NAChat.activeGroupId)
					if not ok or result == false then
						originalIO.setStatus("NA Chat: leave failed", STATUS_COLORS.err)
					end
				end
			end)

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

			updateGroupButton()
			NAChat.refreshGroupInvitePrompt()
			NAChat.refreshGroupPicker()
			MouseButtonFix(NAChat.groupButton, function()
				if chatFrame:FindFirstChild("ChannelSidebar") then
					if chatFrame.AbsoluteSize.X < 620 and NAChat.toggleSidebar then NAChat.toggleSidebar() elseif NAChat.toggleServerMenu then NAChat.toggleServerMenu() end
					return
				end
				if NAChat.groupPopup then
					NAChat.groupPopup.Visible = not NAChat.groupPopup.Visible
					if NAChat.groupPopup.Visible then
						NAChat.refreshGroupPicker()
					end
				end
			end)
		end

		bindGroupUi()
		NAChat.bindServerRail()
		NAChat.bindProfile()
		NAChat.bindServerSettings()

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

			const compact = NAmanage.GetLogicalWindowSize(usersScroll).X < 320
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
					tostring(compact),
				}, "\0")

				local fr = NAChat.userFrames[uidKey]
				if fr and fr.Parent and NAChat.userFrameState[uidKey] == rowSignature then
					fr.Position = UDim2.new(0, 3, 0, rowY)
					NAmanage.NAChat_SetSurface(fr,conversationStyle and 1 or .03)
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
					if not conversationStyle then ensureChatStroke(fr, Color3.fromRGB(72,75,99), .58) end
					local avatar = InstanceNew("ImageLabel", fr)
					avatar.Name = "Avatar"
					avatar.BackgroundTransparency = 1
					avatar.AnchorPoint = Vector2.new(0, 0.5)
					avatar.Position = UDim2.new(0, 6, 0.5, 0)
					avatar.Image = ""
					local avatarCorner = InstanceNew("UICorner", avatar)
					avatarCorner.CornerRadius = UDim.new(1, 0)
					if not conversationStyle then ensureChatStroke(avatar, CHAT_ACCENT, .35) end
					local nameLbl = InstanceNew("TextLabel", fr)
					nameLbl.Name = "NameLabel"
					nameLbl.BackgroundTransparency = 1
					nameLbl.TextXAlignment = Enum.TextXAlignment.Left
					nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
					nameLbl.AutoLocalize = false
					nameLbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					nameLbl.TextSize = 14
					local gameLbl = InstanceNew("TextLabel", fr)
					gameLbl.Name = "GameLabel"
					gameLbl.BackgroundTransparency = 1
					gameLbl.TextXAlignment = Enum.TextXAlignment.Left
					gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
					gameLbl.AutoLocalize = false
					gameLbl.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
					gameLbl.TextSize = 12
					local execLbl = InstanceNew("TextLabel", fr)
					execLbl.Name = "ExecutorLabel"
					execLbl.BackgroundTransparency = 1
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

				if avatar then
					avatar:SetAttribute("PortraitName",displayName)
					NAChat.paintAvatar(avatar,serverUsername or fallbackUsername or canonicalUsername,userId,true)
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
					if execLine=="" then execLine="Online" end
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
						joinBtn.FontFace = NAmanage.uiBoldFont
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

				local dmBtn = fr:FindFirstChild("DMButton")
				if isSelf then
					if dmBtn then
						dmBtn:Destroy()
						dmBtn = nil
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
						dmBtn.FontFace = NAmanage.uiBoldFont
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
								NAChat.openDM(uname)
								originalIO.setStatus(("NA Chat: DM -> %s"):format(uname), STATUS_COLORS.blue)
							end
							NAChat.switchTab("chat")
						end)
					end
					dmBtn:SetAttribute("NAChatTargetName", tostring(canonicalUsername or ""))
				end
				const avatarSize = compact and 26 or 38
				if avatar then avatar.Size = UDim2.fromOffset(avatarSize, avatarSize) end
				const left = avatarSize + 12
				const stacked = compact and joinBtn ~= nil and dmBtn ~= nil
				local right = 6
				if joinBtn then
					const width = compact and 48 or 76
					joinBtn.Size = UDim2.fromOffset(width, 26)
					joinBtn.Position = UDim2.new(1, -right - width, 0.5, stacked and 2 or -13)
					right += width + 6
				end
				if dmBtn then
					const width = compact and 48 or 58
					dmBtn.Size = UDim2.fromOffset(width, 26)
					dmBtn.Position = UDim2.new(1, -(stacked and 6 or right) - width, 0.5, stacked and -28 or -13)
					if not stacked then right += width + 6 end
				end
				if nameLbl then
					nameLbl.Position = UDim2.fromOffset(left, 5)
					nameLbl.Size = UDim2.new(1, -left - right, 0, 18)
				end
				if gameLbl then
					gameLbl.Position = UDim2.fromOffset(left, 24)
					gameLbl.Size = UDim2.new(1, -left - right, 0, 16)
				end
				if execLbl then
					execLbl.Position = UDim2.fromOffset(left, 42)
					execLbl.Size = UDim2.new(1, -left - right, 0, 15)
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
			if newHidden then
				NAChat.people={};NAChat.lastUserSig=nil
				NAChat.hideProfile()
			end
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
			NAChat.applyExecutorPreference()
			refreshStatus()
		end

		NAChat.switchTab = function(tab)
			if NAChat.utilityMode then NAChat.closeUtility() end
			const page = tab == "settings" and ensureChatSettingsPage() or settingsPage
			if tab == "settings" and not page then
				DoNotif("NA Chat settings need the current UI.", 3)
				return
			end
			NAChat.activeTab = tab
			if tab~="chat" then chatFrame:SetAttribute("NAChatSidebarOpen",false) end
			chatFrame:SetAttribute("NAChatGroupSettingsOpen",tab=="groupSettings")
			if tab~="chat" then chatFrame:SetAttribute("NAChatMembersOpen",false) end
			if NAmanage.NAChat_UpdateConversationLayout then NAmanage.NAChat_UpdateConversationLayout(chatFrame) end
			hideMessageContextMenu()
			if page then page.Visible = tab == "settings" end

			styleChatTab(chatTab, tab == "chat")
			styleChatTab(usersTab, tab == "users")
			styleChatTab(adminTab, tab == "admin")
			styleChatTab(settingsBtn, tab == "settings")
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
			if NAUIMANAGER.NAchatToolsBar then NAUIMANAGER.NAchatToolsBar.Visible = tab == "chat" end
			if NAUIMANAGER.NAchatMessageBar then NAUIMANAGER.NAchatMessageBar.Visible = tab == "chat" end
			if tab ~= "chat" and inputBox and inputBox:IsFocused() then inputBox:ReleaseFocus() end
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
			local canonical = "https://ltseverydayyou.github.io/Open-Cheating-Network/Client/NewClient.luau"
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
				local ok, body, err = NAAssetsLoading.fetchCachedScript("NAChatIntegrationV5", url, true)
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
				for con, fn in pairs(cbs) do
					if con.Connected then
						task.spawn(fn, ...)
					end
				end
			end

			function sig:Destroy()
				for con in pairs(cbs) do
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
				NAAssetsLoading.writeCachedScript("NAChatIntegrationV5", sourceUrl, payload)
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
			if reconnectAttempts == 1 and tostring(reason or "") == "registration_timeout" then
				delaySeconds = 3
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
				NAmanage.TrackScaledScroll(chatScroll, function(bottom)
					const st = NAChat.scrollSt[chatScroll]
					if st then st.locked = not bottom end
					NAmanage.NAChat_QueueVirtualRefresh(bottom or NAStuff.NAChatRuntime.VirtualForceBottom)
				end, true)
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
				NAmanage.TrackScaledScroll(usersScroll, queueUsersViewportRefresh)
				usersScroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
					queueUsersViewportRefresh()
				end)
				usersScroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					queueUsersViewportRefresh()
				end)
			end

			if NAChat.service.OnReactionUpdated then
				NAChat.service.OnReactionUpdated.Event:Connect(function(data)
					if type(data)~="table" then return end
					local entry=messageEntriesById[tostring(data.messageId or "")]
					local key=data.groupId and tostring(data.groupId)~="" and conversationKey(data.groupId,data.channelId) or "public"
					if not entry or entry.conversationKey~=key or not NAChat.scopeAvailable(key) then return end
					entry.reactions=type(data.reactions)=="table" and data.reactions or {};entry.virtualHeight=nil;entry._naEstimateRevision=nil;entry._naHeightRevision=nil;entry._naRenderRevision=nil
					refreshChatEntry(entry);NAStuff.NAChatRuntime.VirtualLayoutDirty=true
					if NAChat.activeConversation==key then NAmanage.NAChat_QueueVirtualRefresh(false)end
				end)
			end
			if NAChat.service.OnPinUpdated then
				NAChat.service.OnPinUpdated.Event:Connect(function(data)
					if type(data)~="table" then return end
					local entry=messageEntriesById[tostring(data.messageId or "")]
					local key=data.groupId and tostring(data.groupId)~="" and conversationKey(data.groupId,data.channelId) or "public"
					if not entry or entry.conversationKey~=key or not NAChat.scopeAvailable(key) then return end
					entry.pinned=data.pinned==true;entry.virtualHeight=nil;entry._naEstimateRevision=nil;entry._naHeightRevision=nil;entry._naRenderRevision=nil
					refreshChatEntry(entry);NAStuff.NAChatRuntime.VirtualLayoutDirty=true
					if NAChat.activeConversation==key then NAmanage.NAChat_QueueVirtualRefresh(false)end
					if NAChat.utilityMode=="pins" and NAChat.utilityScope==key then
						NAChat.utilityResults=nil
						NAChat.utilityQuery="is:pinned"
						NAChat.openUtility("pins",nil,nil,true)
						NAChat.utilityRequest("SearchMessages","is:pinned",data.groupId,data.channelId)
					end
				end)
			end
			if NAChat.service.OnSearchResults then
				NAChat.service.OnSearchResults.Event:Connect(function(data)
					if type(data)~="table" or (NAChat.utilityMode~="search" and NAChat.utilityMode~="pins") or data.query~=NAChat.utilityQuery then return end
					local key=data.groupId and tostring(data.groupId)~="" and conversationKey(data.groupId,data.channelId) or "public"
					if NAChat.utilityScope~=key or NAChat.activeConversation~=key or not NAChat.scopeAvailable(key) then return end
					NAChat.utilityResults=type(data.messages)=="table" and data.messages or {}
					NAChat.openUtility(NAChat.utilityMode,nil,nil,true)
				end)
			end
			local function profileReceived(data)
				local profile=type(data)=="table" and data.profile
				if type(profile)~="table" or not NAChat.validAvatarName(profile.username) then return end
				local key=Lower(profile.username)
				if not NAChat.publicProfiles[key] then
					if #NAChat.profileOrder>=128 then NAChat.publicProfiles[table.remove(NAChat.profileOrder,1)]=nil end
					table.insert(NAChat.profileOrder,key)
				end
				NAChat.publicProfiles[key]=profile
				if NAChat.cardName and Lower(NAChat.cardName)==key then NAChat.showProfile(NAChat.cardName,NAChat.cardHint,true)end
				if NAChat.utilityMode=="profile" and key==Lower(Players.LocalPlayer.Name) then
					local overlay=chatFrame:FindFirstChild("ChatUtilityOverlay")
					local dirty=false
					for _,row in overlay and overlay.Card.List:GetChildren() or {} do
						local value=row:FindFirstChild("Value")
						if value and value:IsFocused() then dirty=true end
					end
					if not dirty and not NAChat.utilityDirty then NAChat.openUtility("profile",nil,nil,true)end
				end
			end
			for _,name in {"OnProfileUpdated","OnUserProfile"} do if NAChat.service[name] then NAChat.service[name].Event:Connect(profileReceived)end end
			if NAChat.service.OnBlockList then
				NAChat.service.OnBlockList.Event:Connect(function(data)
					if type(data)~="table" or type(data.users)~="table" then return end
					local blocked={}
					for _,item in data.users do if type(item)=="table" and NAChat.validAvatarName(item.username) then blocked[Lower(item.username)]=item end end
					NAChat.blockedUsers=blocked
					if NAChat.currentDMTarget and blocked[Lower(NAChat.currentDMTarget)] then NAChat.switchConversation(nil)end
					if NAChat.cardName then NAChat.showProfile(NAChat.cardName,NAChat.cardHint,true)end
					if NAChat.utilityMode=="blocks" then NAChat.openUtility("blocks",nil,nil,true)end
				end)
			end
			if NAChat.service.OnChatHistory then
				NAChat.service.OnChatHistory.Event:Connect(function(records)
					syncPublicChatHistory(records)
				end)
			end

			NAChat.service.OnChatMessage.Event:Connect(function(name, msg, messageTimestamp, userId, isAdmin, gameStatus, displayName, messageId, reply, edited, chatColor, chatColor2, authorUsername, authorUserId, disguised, showAdminTag, rainbowMessages,reactions,pinned)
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
					edited = edited == true,reactions=reactions,pinned=pinned,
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
				NAChat.service.OnMessageEdited.Event:Connect(function(messageId, message, _, username, userId, displayName, isAdmin, reply, chatColor, chatColor2, disguised, showAdminTag, rainbowMessages, groupId,channelId)
					local id = tostring(messageId or "")
					local entry = messageEntriesById[id]
					if not entry or entry.conversationKey ~= conversationKey(groupId,channelId) then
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

					for _, other in conversationHistory[entry.conversationKey or "public"] or {} do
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

			local function removeChatMessageById(messageId,groupId,channelId)
				local id = tostring(messageId or "")
				local entry = messageEntriesById[id]
				if not entry or entry.conversationKey ~= conversationKey(groupId,channelId) then
					return
				end
				messageEntriesById[id] = nil
				local history = conversationHistory[entry.conversationKey or "public"] or {}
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
				if NAChat.activeConversation == (entry.conversationKey or "public") and NAmanage.NAChat_QueueVirtualRefresh then
					NAmanage.NAChat_QueueVirtualRefresh(false)
				end
			end

			if NAChat.service.OnMessageDeleted then
				NAChat.service.OnMessageDeleted.Event:Connect(function(messageId,_,_,_,groupId,channelId)
					removeChatMessageById(messageId,groupId,channelId)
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
				appendConversationMessage(NAChat.activeConversation or "public", ("[System]: %s"):format(escapeChatRichText(m)), STATUS_COLORS.info, m)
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
				NAChat.service.OnPrivateMessage.Event:Connect(function(fromName,toName,text,timestamp)
					local lp=Players.LocalPlayer
					local me=lp and Lower(lp.Name) or ""
					local sender,receiver=tostring(fromName or ""),tostring(toName or "")
					local own=Lower(sender)==me
					if me=="" or (not own and Lower(receiver)~=me) then return end
					local target=own and receiver or sender
					local msg=tostring(text or "")
					if target=="" or msg=="" or NAChat.mutedUsers[Lower(sender)] or NAChat.blockedUsers[Lower(target)] then return end
					local key="dm:"..Lower(target)
					local record=NAChat.dmRecords[key] or {name=target,unread=0}
					NAChat.dmRecords[key]=record
					local display,id=NAChat.identity(sender)
					appendConversationMessage(key,nil,colorFromHex("B9D2FF"),msg,{kind="chat",username=sender,authorUsername=sender,displayName=display,userId=id,avatarUserId=id,own=own,timestamp=tonumber(timestamp),chatColor="B9D2FF",showAdminTag=false})
					local viewing=chatFrame.Visible and NAChat.activeTab=="chat" and NAChat.activeConversation==key
					if not own and not viewing then
						record.unread=math.min(99,(record.unread or 0)+1)
						if isDmNotifyEnabled() and type(DoNotif)=="function" then
							DoNotif({Title=adminName,Description="DM from @"..sender,Duration=6,Buttons={{Text="Open",Callback=function()
								NAChat.openDM(sender)
								if type(NAgui.nachat)=="function" then pcall(NAgui.nachat) end
							end}}})
						end
					end
					if NAChat.refreshGroupPicker then NAChat.refreshGroupPicker() end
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
					local previousGroups=NAChat.groupRecords
					NAChat.groupRecords = {}
					for _, group in list or {} do
						if type(group) == "table" and group.id then
							local id = tostring(group.id)
							NAChat.groupRecords[id] = group
							syncGroupHistory(group)
						end
					end
					for id in previousGroups do
						if not NAChat.groupRecords[id] then NAChat.clearGroupHistory(id) end
					end
					if NAChat.activeGroupId and not NAChat.groupRecords[tostring(NAChat.activeGroupId)] then
						NAChat.switchConversation(nil)
					elseif NAChat.activeGroupId and not NAChat.groupChannel(NAChat.groupRecords[tostring(NAChat.activeGroupId)],NAChat.activeChannelId) then
						NAChat.switchConversation(NAChat.activeGroupId)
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
					if NAChat.cardName and tostring(NAChat.activeGroupId)==id then NAChat.hideProfile() end
					if NAChat.refreshGroupPicker then
						NAChat.refreshGroupPicker()
					end
					if tostring(NAChat.activeGroupId or "") == id then
					if NAChat.settingsMember and not table.find(group.members or {},NAChat.settingsMember) then NAChat.settingsMember=nil;NAChat.settingsDirty=false end
						if not NAChat.groupChannel(group,NAChat.activeChannelId) then NAChat.switchConversation(id) else renderConversation(true) end
						if NAChat.refreshServerSettings then NAChat.refreshServerSettings(false) end
					end
				end)
			end

			if NAChat.service.OnGroupRemoved then
				NAChat.service.OnGroupRemoved.Event:Connect(function(groupId)
					local id = tostring(groupId or "")
					NAChat.groupRecords[id] = nil
					NAChat.clearGroupHistory(id)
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
				NAChat.service.OnGroupMessage.Event:Connect(function(groupId, groupName, fromName, text, timestamp, displayName, userId, isAdmin, chatColor, chatColor2, authorUsername, authorUserId, disguised, showAdminTag, rainbowMessages, messageId, reply, edited, editedAt, channelId,reactions,pinned)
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
					if not NAChat.groupChannel(NAChat.groupRecords[id],channelId or "general") then return end
					local known = messageId and messageEntriesById[tostring(messageId)]
					upsertPublicChatRecord({
						username=sender, displayName=senderDisplayName, userId=senderId,
						authorUsername=canonicalUsername, authorUserId=canonicalUserId,
						admin=isNAadmin, disguised=isDisguised, showAdminTag=showAdminTag,
						chatColor=chatColor, chatColor2=chatColor2, rainbowMessages=rainbowMessages,
						message=msgText, messageId=messageId, timestamp=timestamp,
						reply=reply, edited=edited == true or editedAt ~= nil,reactions=reactions,pinned=pinned,
					}, conversationKey(id,channelId))
					local key=conversationKey(id,channelId)
					local viewing=chatFrame.Visible and NAChat.activeTab=="chat" and NAChat.activeConversation==key
					if not known and not own and not viewing then
						NAChat.unread[key]=math.min(99,(NAChat.unread[key] or 0)+1)
						NAChat.refreshServerRail()
						local mode=NAChat.alerts[id] or "Mentions"
						if type(DoNotif)=="function" and (mode=="All" or (mode=="Mentions" and mentioned)) then
							local channel=NAChat.groupChannel(NAChat.groupRecords[id],channelId or "general")
							DoNotif(formatChatIdentity(senderDisplayName,sender).."  ·  "..tostring(groupName or "Group").." / #"..tostring(channel and channel.name or "general"),3)
						end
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
				if changed then NAChat.indexPeople() end

				refreshStatus()

				local newSet, reliable = buildServerSet(NAChat.users)
				updateServerJoinState(newSet, reliable)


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
					if changed then NAChat.indexPeople() end

					refreshStatus()

					local newSet, reliable = buildServerSet(NAChat.users)
					updateServerJoinState(newSet, reliable)


					if changed and not isChatUiSuppressed() and NAChat.activeTab == "users" then
						queueUsersListRefresh()
					end
				end)
			end

			NAChat.service.OnConnected.Event:Connect(function(name, _, hidden, _, isAdmin)
				resetReconnectBackoff()
				NAChat.utilityRequest("RequestBlockList")
				NAChat.utilityRequest("RequestProfile",Players.LocalPlayer.Name)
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
				local errorCode=type(data)=="table" and tostring(data.code or data.error or "") or ""
				if errorCode:match("^group_") or (NAChat.activeTab=="groupSettings" and NAChat.settingsAwaiting) then
					NAChat.settingsAwaiting=false;NAChat.settingsDirty=true
					local view=chatFrame:FindFirstChild("ServerSettingsView")
					if view and view.Visible then view.Header.Text=errText;view.Header.TextColor3=Color3.fromRGB(255,154,166) end
					originalIO.setStatus("NA Chat: "..errText,STATUS_COLORS.err)
					appendConversationMessage(NAChat.activeConversation or "public",escapeChatRichText(errText),STATUS_COLORS.err,errText)
					return
				end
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
					appendConversationMessage(NAChat.activeConversation or "public", escapeChatRichText(msg), STATUS_COLORS.err)
					if isBan then
						NAChat.banNoticeShown = true
					end
				end
				refreshStatus()
			end)
		end

		NAChat.resolveEndpoint = function()
			local override = type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatServerUrl")
			if type(override) == "string" and override ~= "" then
				return override
			end
			local url = type(__NAChatEnv) == "table" and rawget(__NAChatEnv, "NAChatEndpointConfigUrl")
			if type(url) ~= "string" or url == "" then
				url = "https://ltseverydayyou.github.io/Open-Cheating-Network/Client/endpoint.txt"
			end
			local suffix = url:find("?", 1, true) and "&" or "?"
			local ok, body = NAAssetsLoading.httpGetNoSkipWithTimeout(url..suffix.."na_endpoint="..tostring(os.time()).."-"..tostring(os.clock()), 8)
			if not ok or type(body) ~= "string" then
				return nil
			end
			for line in body:gmatch("[^\r\n]+") do
				line = line:gsub("^%s+", ""):gsub("%s+$", "")
				if line ~= "" and line:sub(1, 1) ~= "#" then
					line = line:gsub("^https://", "wss://"):gsub("^http://", "ws://"):gsub("/healthz/?$", ""):gsub("/+$", "")
					if not line:match("^wss?://[%w%.%-]+:?%d*/?[%w%-]*$") then
						return nil
					end
					return line:match("/axxum$") and line or line.."/axxum"
				end
			end
			return nil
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
					NAChat.resolvedEndpoint = NAChat.resolveEndpoint()
					if not NAChat.runtimeActive() then
						return
					end
					if not NAChat.resolvedEndpoint then
						NAChat.setStatus("NA Chat: endpoint unavailable", STATUS_COLORS.err)
						NAChat.connecting = false
						queueReconnect("endpoint_unavailable")
						return
					end
					local initCallOk, initResult, initMessage = pcall(NAChat.service.Init, {
						serverUrl = NAChat.resolvedEndpoint,
						endpointDiscovery = false,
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
			if NAChat.activeConversation~="public" then return end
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

		NAChat.clearTyping=clearTyping
		NAChat.clearDMTarget = function(reason)
			local hadTarget = NAChat.currentDMTarget ~= nil
			if hadTarget then NAChat.switchConversation(nil) else refreshComposePlaceholder() end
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
					return false
				end

				if NAmanage._c29:_m(t) then
					clearTyping()
					return false
				end
			end

			local low = Lower(t)

			if low == "/cancel" then
				clearComposeMode()
				clearTyping()
				return true
			end

			if composeEditEntry then
				if composeEditEntry.conversationKey ~= NAChat.activeConversation then return false end
				local editing=composeEditEntry
				local svc = NAChat.service
				local groupId,channelId=NAChat.groupScope(composeEditEntry.conversationKey)
				local ok = svc and type(svc.EditMessage) == "function" and svc.EditMessage(composeEditEntry.messageId, t, groupId,channelId) or false
				if ok then
					if composeEditEntry==editing then clearComposeMode() end
				else
					originalIO.setStatus("NA Chat: failed to edit message", STATUS_COLORS.err)
				end
				clearTyping()
				return ok
			end

			if composeReplyEntry then
				local replying=composeReplyEntry
				local svc = NAChat.service
				local ok = false
				if composeReplyEntry.messageId and composeReplyEntry.conversationKey == NAChat.activeConversation then
					if NAChat.activeGroupId and svc and type(svc.SendGroupMessage) == "function" then
						ok = svc.SendGroupMessage(NAChat.activeGroupId, t, composeReplyEntry.messageId,NAChat.activeChannelId)
					elseif not NAChat.activeGroupId and svc and type(svc.SendMessage) == "function" then
						ok = svc.SendMessage(t, composeReplyEntry.messageId)
					end
				end
				if ok then
					if composeReplyEntry==replying then clearComposeMode() end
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
						NAChat.openDM(resolved)
						originalIO.setStatus(("NA Chat: DM -> %s"):format(resolved), STATUS_COLORS.blue)
					else
						originalIO.setStatus(("NA Chat: user '%s' not found"):format(shortTarget), STATUS_COLORS.err)
					end
					clearTyping()
					return true
				end
			end

			local ok = false
			local svc=NAChat.service
			local dmTarget,dmMsg=t:match("^/%a+%s+(%S+)%s+(.+)$")
			local cmdName=Lower(t:match("^/(%a+)%s+") or "")
			if dmTarget and dmMsg and (cmdName=="w" or cmdName=="whisper" or cmdName=="dm") then
				if svc and type(svc.SendPrivateMessage)=="function" then
					local resolved=findUserByPrefix(dmTarget) or dmTarget
					ok=svc.SendPrivateMessage(resolved,dmMsg)
				end
			elseif NAChat.currentDMTarget or tostring(NAChat.activeConversation):match("^dm:") then
				if NAChat.currentDMTarget and not NAChat.blockedUsers[Lower(NAChat.currentDMTarget)] and svc and type(svc.SendPrivateMessage)=="function" then ok=svc.SendPrivateMessage(NAChat.currentDMTarget,t) end
			elseif NAChat.activeGroupId then
				local channel=NAChat.groupChannel(NAChat.groupRecords[tostring(NAChat.activeGroupId)],NAChat.activeChannelId)
				if channel and channel.canSend~=false and svc and type(svc.SendGroupMessage)=="function" then ok=svc.SendGroupMessage(NAChat.activeGroupId,t,nil,NAChat.activeChannelId) end
			elseif NAChat.activeConversation=="public" and svc and type(svc.SendMessage)=="function" then
				ok=svc.SendMessage(t)
			end

			if not ok then
				originalIO.setStatus("NA Chat: failed to send", STATUS_COLORS.err)
			end

			clearTyping()
			return ok
		end

		NAChat.sendQueued=function(text,convo,edit,reply)
			local function restore()
				if convo==NAChat.activeConversation and edit==composeEditEntry and reply==composeReplyEntry then
					if inputBox and inputBox.Text=="" then inputBox.Text=text end
				elseif not edit and not reply and text~="" and (not NAChat.drafts[convo] or NAChat.drafts[convo]=="") then
					local group,channel=NAChat.groupScope(convo)
					if not group or NAChat.groupChannel(NAChat.groupRecords[group],channel) then NAChat.drafts[convo]=text end
				end
			end
			if convo~=NAChat.activeConversation or edit~=composeEditEntry or reply~=composeReplyEntry then restore(); return false end
			local ok=sendMessage(text)
			if not ok then restore() end
			return ok
		end
		do
			local bar=NAUIMANAGER and NAUIMANAGER.NAchatMessageBar
			local cancel=bar and bar:FindFirstChild("CancelCompose")
			if cancel then
				MouseButtonFix(cancel,function()
					if inputBox then inputBox.Text="" end
					if NAChat.currentDMTarget then NAChat.switchConversation(nil) else clearComposeMode() end
					clearTyping()
				end)
			end
		end
		if sendBtn then
			MouseButtonFix(sendBtn, function()
				local pendingText = inputBox and inputBox.Text or ""
				local convo,edit,reply=NAChat.activeConversation,composeEditEntry,composeReplyEntry
				if inputBox then
					inputBox.Text = ""
				end
				Defer(function()
					NAChat.sendQueued(pendingText,convo,edit,reply)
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
					local convo,edit,reply=NAChat.activeConversation,composeEditEntry,composeReplyEntry
					inputBox.Text = ""
					Defer(function()
						NAChat.sendQueued(pendingText,convo,edit,reply)
					end)
				end
			end)
		end

		if clearBtn and chatScroll then
			MouseButtonFix(clearBtn, function()
				clearComposeMode()
				NAChat.clearHistory(NAChat.activeConversation)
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
				if chatFrame:FindFirstChild("ChannelSidebar") then NAChat.switchConversation(nil) else NAChat.switchTab("chat") end
			end)
		end

		if usersTab and MouseButtonFix then
			MouseButtonFix(usersTab, function()
				NAChat.switchTab("users")
			end)
		end

		if settingsBtn and MouseButtonFix then
			styleChatTab(settingsBtn, false)
			MouseButtonFix(settingsBtn, function()
				NAChat.switchTab("settings")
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
					NAChat.people={};NAChat.unread={};NAChat.lastUserSig=nil;NAChat.drawerSignature=nil;NAChat.hideProfile()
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
				if not NAChat.runtimeActive() then break end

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
				const container = NAUIMANAGER and NAUIMANAGER.NAchatContent
				const page = container and container:FindFirstChild("AdminFrame")
				if page and usersScroll then
					adminFrame = page
					const userBox = page.AdminUserInput
					const durBox = page.AdminMuteDurationInput
					const reasonBox = page.AdminMuteReasonInput
					const muteBtn = page.AdminMuteButton
					const banBtn = page.AdminBanButton
					const unmuteBtn = page.AdminUnmuteButton
					const unbanBtn = page.AdminUnbanButton
					const hwidBanBtn = page.AdminHWIDBanButton
					const hwidUnbanBtn = page.AdminHWIDUnbanButton
					const purgeCountBox = page.AdminPurgeCountInput
					const purgeBtn = page.AdminPurgeButton
					const adminTagToggleBtn = page.AdminTagToggleButton
					const adminRainbowToggleBtn = page.AdminRainbowToggleButton
					local unitFrame=page:FindFirstChild("DurationUnits")
					local presets=page:FindFirstChild("DurationPresets")
					local summary=page:FindFirstChild("DurationSummary")
					local unit=unitFrame and 60 or 1
					local units={Seconds=1,Minutes=60,Hours=3600,Days=86400}
					local function durationSeconds()
						local raw=tostring(durBox.Text or ""):lower():match("^%s*(.-)%s*$")
						local number,suffix=raw:match("^(%d+)%s*(%a+)$")
						local multiplier=unit
						if number then
							multiplier=({s=1,sec=1,second=1,seconds=1,m=60,min=60,minute=60,minutes=60,h=3600,hr=3600,hour=3600,hours=3600,d=86400,day=86400,days=86400})[suffix]
						else number=raw:match("^(%d+)$") end
						local amount=tonumber(number)
						if not amount or not multiplier then return nil end
						local duration=amount*multiplier
						if duration<1 or duration>2592000 or duration~=math.floor(duration) then return nil end
						return duration
					end
					local function updateDuration()
						if unitFrame then
							for name,mult in units do
								local b=unitFrame:FindFirstChild(name)
								if b then b.BackgroundColor3=mult==unit and Color3.fromRGB(87,74,148) or Color3.fromRGB(35,41,54) end
							end
						end
						local secs=durationSeconds()
						if summary then
							summary.Text=secs and ("Mute for "..formatDurationSeconds(secs).." ("..secs.." seconds)") or "Enter a duration between 1 second and 30 days"
							summary.TextColor3=secs and Color3.fromRGB(171,183,201) or Color3.fromRGB(255,154,166)
						end
					end
					if unitFrame then
						for name,mult in units do
							local b=unitFrame:FindFirstChild(name)
							if b then MouseButtonFix(b,function() local n=durBox.Text:match("^%s*(%d+)"); if n then durBox.Text=n end; unit=mult; updateDuration() end) end
						end
					end
					if presets then
						for name,preset in {ThirtySeconds={30,1},FiveMinutes={5,60},OneHour={1,3600},OneDay={1,86400}} do
							local b=presets:FindFirstChild(name)
							if b then MouseButtonFix(b,function() unit=preset[2]; durBox.Text=tostring(preset[1]); updateDuration() end) end
						end
					end
					local reasons=page:FindFirstChild("ReasonPresets")
					if reasons then for _,b in reasons:GetChildren() do if b:IsA("TextButton") then MouseButtonFix(b,function() reasonBox.Text=b.Text end) end end end
					durBox:GetPropertyChangedSignal("Text"):Connect(updateDuration)
					updateDuration()
					NAChat.openModeration=function(target)
						if not NAChat.serverIsAdmin then return end
						userBox.Text=tostring(target or "")
						page.CanvasPosition=Vector2.zero
						NAChat.switchTab("admin")
					end
					local confirmations={}
					local function confirmAction(button, key)
						local existing=confirmations[button]
						if existing and existing.key==key and os.clock()-existing.at<4 then
							button.Text=existing.text; confirmations[button]=nil; return true
						end
						local rec={key=key,at=os.clock(),text=existing and existing.text or button.Text}
						confirmations[button]=rec
						button.Text="Confirm?"
						task.delay(4,function() if confirmations[button]==rec then confirmations[button]=nil; if button.Parent then button.Text=rec.text end end end)
						return false
					end

					refreshAdminAppearanceSettingsUI = function()
						local tagEnabled = NAmanage.NAChat_GetShowAdminTag()
						local rainbowEnabled = NAmanage.NAChat_GetAdminRainbowMessages()
						adminTagToggleBtn.Text = tagEnabled and "Admin tag: On" or "Admin tag: Off"
						adminTagToggleBtn.BackgroundColor3 = tagEnabled and CHAT_ON or CHAT_OFF
						adminRainbowToggleBtn.Text = rainbowEnabled and "Rainbow messages: On" or "Rainbow messages: Off"
						adminRainbowToggleBtn.BackgroundColor3 = rainbowEnabled and CHAT_ON or CHAT_OFF
					end
					refreshAdminAppearanceSettingsUI()

					const banScroll = page.AdminBanList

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

					const muteRows = {}
					local function updateBanList()
						if not banScroll then
							return
						end
						for _, child in banScroll:GetChildren() do
							if child:IsA("Frame") then
								child:Destroy()
							end
						end

						table.clear(muteRows)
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
							lbl.FontFace = NAmanage.uiBoldFont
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
						const nowEpoch = os.time()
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
								if untilEpoch then muteRows[lbl] = entry end

								local unmuteBtnRow = InstanceNew("TextButton", row)
								lbl.Size = UDim2.new(1, -76, 1, 0)
								unmuteBtnRow.Size = UDim2.fromOffset(62, 26)
								unmuteBtnRow.AnchorPoint = Vector2.new(1, 0.5)
								unmuteBtnRow.Position = UDim2.new(1, -6, 0.5, 0)
								unmuteBtnRow.BackgroundColor3 = Color3.fromRGB(57, 76, 113)
								unmuteBtnRow.BackgroundTransparency = 0.04
								unmuteBtnRow.AutoButtonColor = false
								unmuteBtnRow.TextColor3 = Color3.fromRGB(255, 255, 255)
								unmuteBtnRow.FontFace = NAmanage.uiBoldFont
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
								unbanBtn.FontFace = NAmanage.uiBoldFont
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
									removeBtn.FontFace = NAmanage.uiBoldFont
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

					end

					adminFrameUpdateBanList = updateBanList

					if not adminListTickerActive then
						adminListTickerActive = true
						Spawn(function()
							while adminFrame and adminFrame.Parent do
								Wait(1)
								if adminFrame and adminFrame.Visible and chatFrame.Visible and NAmanage.GetAttr(chatFrame, "NAMenuMinimized") ~= true then
									const now = os.time()
									for label, entry in muteRows do
										const remaining = entry.untilEpoch - now
										if remaining <= 0 then
											updateBanList()
											break
										end
										const reason = entry.reason
										const text = entry.username.." - "..formatDurationSeconds(remaining).." left"..(reason ~= "" and (" - "..reason) or "")
										if label.Text ~= text then label.Text = text end
									end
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
							if not NAChat.serverIsAdmin then return nil end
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
								local auto = NAChat.currentDMTarget or (usersSearchBox and findUserByPrefix(usersSearchBox.Text))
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

							local duration = durationSeconds()
							if not duration then originalIO.setStatus("NA Chat: invalid mute duration",STATUS_COLORS.err); return end
							local reason = ""
							if reasonBox then
								reason = tostring(reasonBox.Text or ""):match("^%s*(.-)%s*$") or ""
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								svc.SendAdminAction("mute", targetName, duration, reason ~= "" and reason or nil)
							end
						end)

						local kickBtn=page:FindFirstChild("AdminKickButton")
						if kickBtn then MouseButtonFix(kickBtn,function()
							local target=resolveTargetOrWarn("disconnect")
							local svc=NAChat.service
							if target and confirmAction(kickBtn,Lower(target)) and svc and svc.SendAdminAction then svc.SendAdminAction("kick",target) end
						end) end
						MouseButtonFix(banBtn, function()
							local targetName = resolveTargetOrWarn("ban")
							if not targetName then
								return
							end
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								if confirmAction(banBtn,Lower(targetName)) then svc.SendAdminAction("ban", targetName) end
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
								if confirmAction(hwidBanBtn,Lower(targetName)) then svc.SendAdminAction("hwid_ban", targetName) end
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
							if not NAChat.serverIsAdmin then return end
							local count = math.floor(tonumber(purgeCountBox.Text) or 1)
							count = math.clamp(count, 1, 1000)
							purgeCountBox.Text = tostring(count)
							local svc = NAChat.service
							if svc and svc.SendAdminAction then
								if confirmAction(purgeBtn,tostring(count)) then svc.SendAdminAction("purge", "", nil, nil, count) end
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
				if adminTab and adminFrame then
					adminTab.Visible = true
					if not adminTabBound and MouseButtonFix then
						adminTabBound = true
						MouseButtonFix(adminTab, function()
							NAChat.switchTab("admin")
						end)
					end
				end
			else
				if NAChat.activeTab == "admin" then
					NAChat.switchTab("chat")
				end
				local tabsContainer = chatFrame and chatFrame:FindFirstChild("Tabs")
				local tab = tabsContainer and tabsContainer:FindFirstChild("AdminTab")
				if tab then
					tab.Visible = false
				end
				if adminFrame then
					adminFrame.Visible = false
				end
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

		NAChat.switchTab("chat")
		originalIO.setHiddenState(initialHidden, true)
		resetReconnectBackoff()
		refreshDisconnectButton()
		connect()
	end
end
originalIO.runNACHAT()
