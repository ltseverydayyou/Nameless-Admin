NAmanage.StreamerScanContainerAsync = __NA_SPLIT_LAZY("part-002.lua", 39, 584, 0, "NA-split/common/part-002.lua:1")

NAmanage.StreamerWatchContainer = function(container)
	NAmanage.StreamerScanContainerAsync(container)
end

NAmanage.StreamerApplyProp = __NA_SPLIT_LAZY("part-002.lua", 729, 1313, 0, "NA-split/common/part-002.lua:20")

NAmanage.StreamerReleaseProp = function(inst, rec, prop)
	const orig, applied = prop .. "Original", prop .. "Applied"
	const current = NAlib.isProperty(inst, prop)
	if rec[orig] ~= nil and current ~= nil and current == rec[applied] and current ~= rec[orig] then
		if not NAlib.setProperty(inst, prop, rec[orig]) then return false end
	end
	rec[orig], rec[applied], rec.props[prop] = nil, nil, nil
	return true
end

NAmanage.StreamerApplyCharacterVisual = __NA_SPLIT_LAZY("part-002.lua", 1783, 3800, 0, "NA-split/common/part-002.lua:46")

NAmanage.StreamerApplyHumanoid = __NA_SPLIT_LAZY("part-002.lua", 3838, 4581, 0, "NA-split/common/part-002.lua:89")

NAmanage.StreamerHandleCharacterDesc = __NA_SPLIT_LAZY("part-002.lua", 4625, 5311, 0, "NA-split/common/part-002.lua:105")

NAmanage.StreamerHandleCharacter = __NA_SPLIT_LAZY("part-002.lua", 5351, 6969, 0, "NA-split/common/part-002.lua:122")

NAmanage.StreamerApplyTextProp = __NA_SPLIT_LAZY("part-002.lua", 7007, 7931, 0, "NA-split/common/part-002.lua:155")

NAmanage.StreamerBoxProps = {
	Text = true, PlaceholderText = true, PlaceholderColor3 = true, RichText = true,
	TextTransparency = true, TextStrokeTransparency = true, FontFace = true, TextSize = true,
	TextColor3 = true, TextStrokeColor3 = true, TextWrapped = true, TextScaled = true,
	TextXAlignment = true, TextYAlignment = true, LineHeight = true, TextTruncate = true,
	TextDirection = true, MaxVisibleGraphemes = true, ZIndex = true, ShowNativeInput = true,
}

NAmanage.StreamerApplyTextBox = __NA_SPLIT_LAZY("part-002.lua", 8442, 10832, 0, "NA-split/common/part-002.lua:183")

NAmanage.StreamerApplyImageProp = __NA_SPLIT_LAZY("part-002.lua", 10871, 11389, 0, "NA-split/common/part-002.lua:239")

NAmanage.StreamerScrubInstance = __NA_SPLIT_LAZY("part-002.lua", 11427, 11953, 0, "NA-split/common/part-002.lua:250")

NAmanage.StreamerRestoreInstance = __NA_SPLIT_LAZY("part-002.lua", 11993, 13331, 0, "NA-split/common/part-002.lua:262")

NAmanage.StreamerGetRoots = __NA_SPLIT_LAZY("part-002.lua", 13364, 14015, 0, "NA-split/common/part-002.lua:300")

NAmanage.StreamerScrubAll = function(token, opts)
	const state = NAmanage.StreamerGetState()
	if state.scanJob == token then return end
	state.scanJob = token
	Spawn(function()
		for _, root in state.roots or {} do
			if not NAmanage.StreamerIsRunActive(token) then break end
			NAmanage.StreamerScanContainer(root, token, opts)
		end
		if state.scanJob == token then state.scanJob = nil end
	end)
end

NAmanage.StreamerSortRestorePending = function(pending) return pending end
NAmanage.StreamerGetPriorityRoots = function() return NAmanage.StreamerGetRoots() end
NAmanage.StreamerRestorePriority = function(opts)
	const roots = opts and opts.roots or NAmanage.StreamerGetPriorityRoots()
	local count = 0
	for inst in NAmanage.StreamerGetState().cache do
		for _, root in roots do
			if inst == root or inst:IsDescendantOf(root) then NAmanage.StreamerRestoreInstance(inst); count += 1; break end
		end
	end
	return count
end

NAmanage.StreamerRestoreAll = __NA_SPLIT_LAZY("part-002.lua", 15002, 16415, 0, "NA-split/common/part-002.lua:343")

NAmanage.StreamerWatchPlayer = __NA_SPLIT_LAZY("part-002.lua", 16451, 17815, 0, "NA-split/common/part-002.lua:375")

NAmanage.StreamerHandleAdded = function(inst)
	if not NAmanage.StreamerIsRunActive() then return end
	if NAmanage.StreamerIsTarget(inst) then NAmanage.StreamerScrubInstance(inst)
	elseif NAmanage.StreamerIsContainer(inst) then NAmanage.StreamerScanContainerAsync(inst) end
end

NAmanage.setStreamerMode = __NA_SPLIT_LAZY("part-002.lua", 18131, 21300, 0, "NA-split/common/part-002.lua:412")

NAStuff.CmdBar2 = {
	defaultWidth = 340;
	defaultHeight = 78;
	minWidth = 200;
	maxWidth = 500;
	minHeight = 70;
	maxHeight = 160;
	topHeight = 26;
	bodyOffsetY = 34;
	bodyBottomPadding = 8;
	bodyMinHeight = 24;
}

function NAmanage.CmdBar2ClampValue(value, minValue, maxValue, fallback)
	local numberValue = tonumber(value)
	if not numberValue then
		return fallback
	end
	numberValue = math.floor(numberValue + 0.5)
	if numberValue < minValue then
		return minValue
	elseif numberValue > maxValue then
		return maxValue
	end
	return numberValue
end

function NAmanage.CmdBar2ComputeBodyHeight(totalHeight)
	const cfg = NAStuff.CmdBar2 or {}
	const available = totalHeight - (cfg.bodyOffsetY or 0) - (cfg.bodyBottomPadding or 0)
	if available < (cfg.bodyMinHeight or 0) then
		return cfg.bodyMinHeight or 0
	end
	return available
end

CustomFunctionSupport = isfile and isfolder and writefile and readfile and listfiles and appendfile;
FileSupport = isfile and isfolder and writefile and readfile and makefolder;

IsOnMobile=(function()
	const platform=__lt.cm("UserInputService", "GetPlatform")
	if platform==Enum.Platform.IOS or platform==Enum.Platform.Android or platform==Enum.Platform.AndroidTV or platform==Enum.Platform.Chromecast or platform==Enum.Platform.MetaOS then
		return true
	end
	if platform==Enum.Platform.None then
		return Services.UserInputService.TouchEnabled and not (Services.UserInputService.KeyboardEnabled or Services.UserInputService.MouseEnabled)
	end
	return false
end)()
IsOnPC=(function()
	const platform=__lt.cm("UserInputService", "GetPlatform")
	if platform==Enum.Platform.Windows or platform==Enum.Platform.OSX or platform==Enum.Platform.Linux or platform==Enum.Platform.SteamOS or platform==Enum.Platform.UWP or platform==Enum.Platform.DOS or platform==Enum.Platform.BeOS then
		return true
	end
	if platform==Enum.Platform.None then
		return Services.UserInputService.KeyboardEnabled or Services.UserInputService.MouseEnabled
	end
	return false
end)()

--[[ Character helpers ]]--
NA_GRAB_BODY = (function()
	const T = {};
	const _cache = setmetatable({}, {
		__mode = "k"
	});
	local overrideModel = nil;
	local overrideConn = nil;
	local selectingOverride = false;
	local lastOverridePickAt = 0;
	const OVERRIDE_PICK_COOLDOWN = 1.25;
	local setOverrideModel;
	local pickOverrideModel;
	const function asChar(obj)
		if not obj or typeof(obj) ~= "Instance" then
			return nil;
		end;
		if obj:IsA("Player") then
			return obj.Character;
		end;
		if obj:IsA("Model") then
			return obj;
		end;
		return nil;
	end;
	const function firstPart(model)
		if not model then
			return nil
		end
		const q = { model }
		local qi, qn = 1, 1
		while qi <= qn do
			const inst = q[qi]
			qi += 1
			if inst:IsA("BasePart") then
				return inst
			end
			const ch = inst:GetChildren()
			for i = 1, #ch do
				qn += 1
				q[qn] = ch[i]
			end
		end
		return nil
	end
	setOverrideModel = function(model)
		if overrideConn then
			overrideConn:Disconnect();
			overrideConn = nil;
		end;
		overrideModel = model;
		if model then
			overrideConn = model.AncestryChanged:Connect(function(_, parent)
				if not parent then
					if overrideConn then
						overrideConn:Disconnect();
						overrideConn = nil;
					end;
					overrideModel = nil;
					selectingOverride = false;
					if Services.Players and Services.Players.LocalPlayer and Services.Workspace then
						const lp = Services.Players.LocalPlayer;
						const cur = lp.Character;
						if cur and cur.Parent and (not cur:IsDescendantOf(Services.Workspace)) then
							Spawn(function()
								pickOverrideModel();
							end);
						end;
					end;
				end;
			end);
		end;
	end;
	pickOverrideModel = function(force)
		if selectingOverride then
			return overrideModel;
		end;
		if not (Window and Services.Players and Services.Players.LocalPlayer and Services.Workspace) then
			return overrideModel;
		end;
		const lp = Services.Players.LocalPlayer;
		const cur = lp.Character;
		if not cur then
			return overrideModel;
		end;
		if not force and cur:IsDescendantOf(Services.Workspace) then
			return overrideModel;
		end;
		selectingOverride = true;
		const btns = {};
		const cands = {};
		const seen = {};
		for _, plr in __lt.cm("Players", "GetPlayers") do
			const ch = plr.Character;
			if ch and ch:IsDescendantOf(Services.Workspace) and (not seen[ch]) then
				seen[ch] = true;
				Insert(cands, ch);
			end;
		end;
		if CheckIfNPC then
			const q = { Services.Workspace }
			local qi, qn = 1, 1
			while qi <= qn do
				const inst = q[qi]
				qi += 1

				if inst:IsA("Model") and not seen[inst] and CheckIfNPC(inst) then
					seen[inst] = true
					Insert(cands, inst)
				end

				const ch = inst:GetChildren()
				for i = 1, #ch do
					qn += 1
					q[qn] = ch[i]
				end
			end
		end
		const nCnt = {};
		for i = 1, #cands do
			const m = cands[i];
			const n = m.Name;
			nCnt[n] = (nCnt[n] or 0) + 1;
		end;
		const nUse = {};
		local done = false;
		const function fin()
			if done then
				return;
			end;
			done = true;
			selectingOverride = false;
		end;
		if #cands == 0 then
			Insert(btns, {
				Text = "No characters found",
				Callback = function()
					setOverrideModel(nil);
					fin();
				end
			});
		else
			for i = 1, #cands do
				const m = cands[i];
				const n = m.Name;
				local suffix = "";
				if nCnt[n] and nCnt[n] > 1 then
					nUse[n] = (nUse[n] or 0) + 1;
					suffix = " (" .. nUse[n] .. ")";
				end;
				Insert(btns, {
					Text = n .. suffix,
					Callback = function()
						setOverrideModel(m);
						fin();
					end
				});
			end;
		end;
		Insert(btns, {
			Text = "Cancel",
			Callback = function()
				setOverrideModel(nil);
				fin();
			end
		});
		Window({
			WindowTitle = "Select Character",
			Duration = nil,
			Text = "Choose a character or NPC model",
			Buttons = btns
		});
		return overrideModel;
	end;
	const function rebuild(model, rec)
		rec.head = nil
		rec.root = nil
		rec.torso = nil
		rec.humanoid = nil
		if not model then
			rec.dirty = false
			return rec
		end
		const q = { model }
		local qi, qn = 1, 1
		while qi <= qn do
			const inst = q[qi]
			qi += 1
			if inst:IsA("Humanoid") or inst:IsA("AnimationController") then
				rec.humanoid = rec.humanoid or inst
			elseif inst:IsA("BasePart") then
				const name = inst.Name:lower()
				if not rec.root and name:find("root", 1, true) then
					rec.root = inst
				elseif not rec.torso and name:find("torso", 1, true) then
					rec.torso = inst
				elseif not rec.head and name:find("head", 1, true) then
					rec.head = inst
				end
			end
			if rec.head and rec.root and rec.torso and rec.humanoid then
				break
			end
			const ch = inst:GetChildren()
			for i = 1, #ch do
				qn += 1
				q[qn] = ch[i]
			end
		end
		rec.dirty = false
		return rec
	end
	const function ensure(obj)
		local model = asChar(obj);
		if obj == Services.Players.LocalPlayer then
			if overrideModel then
				model = overrideModel;
			elseif model and model.Parent and (not model:IsDescendantOf(Services.Workspace)) then
				const now = os.clock()
				if now - lastOverridePickAt >= OVERRIDE_PICK_COOLDOWN then
					lastOverridePickAt = now
					model = pickOverrideModel(true) or model;
				end
			end;
		elseif not model then
			model = overrideModel;
		end;
		if not model then
			return nil;
		end;
		local rec = _cache[model];
		if not rec then
			rec = {
				dirty = true
			};
			_cache[model] = rec;

			const function applyCandidate(inst)
				if not inst then
					return
				end
				if not rec.humanoid and (inst:IsA("Humanoid") or inst:IsA("AnimationController")) then
					rec.humanoid = inst
					return
				end
				if not inst:IsA("BasePart") then
					return
				end
				const name = inst.Name:lower()
				if not rec.root and name:find("root", 1, true) then
					rec.root = inst
					return
				end
				if not rec.torso and name:find("torso", 1, true) then
					rec.torso = inst
					return
				end
				if not rec.head and name:find("head", 1, true) then
					rec.head = inst
				end
			end

			rec.a = NAmanage.descAdd(model, function(d)
				applyCandidate(d)
			end);

			rec.r = NAmanage.descRem(model, function(d)
				local removedTracked = false
				if rec.head == d then
					rec.head = nil;
					removedTracked = true
				end;
				if rec.root == d then
					rec.root = nil;
					removedTracked = true
				end;
				if rec.torso == d then
					rec.torso = nil;
					removedTracked = true
				end;
				if rec.humanoid == d then
					rec.humanoid = nil;
					removedTracked = true
				end;
				if removedTracked then
					rec.dirty = true;
				end
			end);

			rec.c = model.AncestryChanged:Connect(function(_, parent)
				if not parent then
					if rec.a then
						rec.a:Disconnect();
						rec.a = nil;
					end;
					if rec.r then
						rec.r:Disconnect();
						rec.r = nil;
					end;
					if rec.c then
						rec.c:Disconnect();
						rec.c = nil;
					end;
					_cache[model] = nil;
				end;
			end);
		end;
		if rec.dirty or rec.humanoid and rec.humanoid.Parent == nil then
			rebuild(model, rec);
		end;
		return rec, model;
	end;
	T.ensure = ensure;
	T.firstPart = firstPart;
	T.asChar = asChar;
	T.pickOverride = function()
		selectingOverride = false;
		setOverrideModel(nil);
		return pickOverrideModel(true);
	end;
	return T;
end)();

function getRoot(char)
	local rec, model = NA_GRAB_BODY.ensure(char)
	if not rec then return nil end
	return rec.root or (model and NA_GRAB_BODY.firstPart(model)) or nil
end

function getTorso(char)
	local rec, model = NA_GRAB_BODY.ensure(char)
	if not rec then return nil end
	return rec.torso or (model and NA_GRAB_BODY.firstPart(model)) or nil
end

function getHead(char)
	local rec, model = NA_GRAB_BODY.ensure(char)
	if not rec then return nil end
	return rec.head or (model and NA_GRAB_BODY.firstPart(model)) or nil
end

function getChar()
	const plr = Services.Players.LocalPlayer
	if not plr then return nil end
	local rec, model = NA_GRAB_BODY.ensure(plr)
	return model
end

function getPlrChar(plr)
	return NA_GRAB_BODY.asChar(plr)
end

function getBp()
	const plr = Services.Players.LocalPlayer
	return plr and plr:FindFirstChildOfClass("Backpack") or nil
end

getHum = __NA_SPLIT_LAZY("part-002.lua", 31856, 32863, 31871, "NA-split/common/part-002.lua:894")

NAmanage.GetJumpLaunchVelocity = function(hum)
	if not hum then return nil end

	const jumpPower = tonumber(NAlib.isProperty(hum, "JumpPower"))
	if hum.UseJumpPower ~= false and jumpPower and jumpPower > 0 then
		return jumpPower
	end

	const jumpHeight = tonumber(NAlib.isProperty(hum, "JumpHeight"))
	if jumpHeight and jumpHeight > 0 then
		return math.sqrt(2 * Services.Workspace.Gravity * jumpHeight)
	end

	return jumpPower
end

NAmanage.GetJumpHeightFromJumpPower = function(jumpPower)
	const power = tonumber(jumpPower)
	if not power then return nil end

	local gravity = tonumber(Services.Workspace.Gravity) or 196.2
	if gravity <= 0 then
		gravity = 196.2
	end

	return (power * power) / (2 * gravity)
end

NAmanage.PrepareHumanoidForLaunch = __NA_SPLIT_LAZY("part-002.lua", 33648, 34276, 0, "NA-split/common/part-002.lua:969")

NAmanage.LaunchHumanoid = __NA_SPLIT_LAZY("part-002.lua", 34307, 35412, 0, "NA-split/common/part-002.lua:999")

function getPlrHum(plr)
	return getHum(plr)
end

function IsR15(plr)
	plr=(plr or Services.Players.LocalPlayer)
	if plr then
		const h=getPlrHum(plr)
		if h and h.RigType==Enum.HumanoidRigType.R15 then return true end
	end
	return false
end

function IsR6(plr)
	plr=(plr or Services.Players.LocalPlayer)
	if plr then
		const h=getPlrHum(plr)
		if h and h.RigType==Enum.HumanoidRigType.R6 then return true end
	end
	return false
end

Foreach = function(Table, Func, Loop)
	for Index, Value in next, Table do
		pcall(function()
			if Loop and typeof(Value) == 'table' then
				for Index2, Value2 in next, Value do
					Func(Index2, Value2)
				end
			else
				Func(Index, Value)
			end
		end)
	end
end

CheckIfNPC = __NA_SPLIT_LAZY("part-002.lua", 36167, 36919, 0, "NA-split/common/part-002.lua:1076")

NAmanage.IsValidESPModel = __NA_SPLIT_LAZY("part-002.lua", 36951, 37574, 0, "NA-split/common/part-002.lua:1109")

FindInTable = function(tbl,val)
	if tbl==nil then return false end
	for _,v in tbl do
		if v==val then return true end
	end
	return false
end

updateCanvasSize = __NA_SPLIT_LAZY("part-002.lua", 37749, 39333, 0, "NA-split/common/part-002.lua:1141")

NAmanage.GetUIScaleFactor = function(inst)
	local scale = 1
	local current = inst
	while current do
		const uiScale = current:FindFirstChildOfClass("UIScale")
		if uiScale and uiScale.Scale then
			const uiScaleValue = tonumber(uiScale.Scale)
			if uiScaleValue and uiScaleValue > 0 then
				scale *= uiScaleValue
			end
		end
		current = current.Parent
	end
	return scale
end

NAmanage.GetLogicalAbsoluteSize = function(inst)
	if not inst then
		return Vector2.new()
	end
	const size = inst.AbsoluteSize or Vector2.new()
	local scale = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(inst) or 1
	if not scale or scale <= 0 then
		scale = 1
	end
	return Vector2.new(size.X / scale, size.Y / scale)
end

NAmanage.GetCanvasPositionScale = function(sf, axis)
	local fallback = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(sf) or 1
	if not fallback or fallback <= 0 then
		fallback = 1
	end
	return fallback
end

NAmanage.GetLogicalCanvasPosition = function(sf)
	if not sf then
		return Vector2.new()
	end
	const pos = sf.CanvasPosition or Vector2.new()
	const sx = NAmanage.GetCanvasPositionScale and NAmanage.GetCanvasPositionScale(sf, "X") or 1
	const sy = NAmanage.GetCanvasPositionScale and NAmanage.GetCanvasPositionScale(sf, "Y") or 1
	return Vector2.new((tonumber(pos.X) or 0) / math.max(sx, 0.01), (tonumber(pos.Y) or 0) / math.max(sy, 0.01))
end

NAmanage.SetLogicalCanvasPosition = function(sf, x, y)
	if not sf then
		return
	end
	const sx = NAmanage.GetCanvasPositionScale and NAmanage.GetCanvasPositionScale(sf, "X") or 1
	const sy = NAmanage.GetCanvasPositionScale and NAmanage.GetCanvasPositionScale(sf, "Y") or 1
	const pos = Vector2.new((tonumber(x) or 0) * math.max(sx, 0.01), (tonumber(y) or 0) * math.max(sy, 0.01))
	if sf.CanvasPosition ~= pos then
		sf.CanvasPosition = pos
	end
end

NAmanage.GetLogicalWindowSize = __NA_SPLIT_LAZY("part-002.lua", 41250, 42001, 0, "NA-split/common/part-002.lua:1248")

NAmanage.CreateNAFreecam=__NA_SPLIT_LAZY("part-002.lua", 42031, 54420, 0, "NA-split/common/part-002.lua:1274")

NAFreecam = NAmanage.CreateNAFreecam()

--[[ legacy NAFreecam implementation (disabled)
NAFreecam = {}
do
	pi = math.pi
	clamp = math.clamp
	exp = math.exp
	rad = math.rad
	sqrt = math.sqrt
	tan = math.tan

	Camera = Workspace.CurrentCamera

	Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		if Workspace.CurrentCamera then
			Camera = Workspace.CurrentCamera
		end
	end)

	Spring = {} do
		Spring.__index = Spring

		function Spring.new(freq, pos)
			self = setmetatable({}, Spring)
			self.f = freq
			self.p = pos
			self.v = pos*0
			return self
		end

		function Spring:Update(dt, goal)
			f = self.f*2*pi
			p0 = self.p
			v0 = self.v

			offset = goal - p0
			decay = exp(-f*dt)

			p1 = goal + (v0*dt - offset*(f*dt + 1))*decay
			v1 = (f*dt*(offset*f - v0) + v0)*decay

			self.p = p1
			self.v = v1

			return p1
		end

		function Spring:SetFreq(freq)
			self.f = freq
		end

		function Spring:Reset(pos)
			self.p = pos
			self.v = pos*0
		end
	end

	cameraPos = Vector3.new(0, 0, 0)
	cameraRot = Vector2.new()
	cameraFov = 70

	velSpring = Spring.new(1.5, Vector3.new(0, 0, 0))
	panSpring = Spring.new(1.0, Vector2.new())
	fovSpring = Spring.new(4.0, 0)

	NAV_GAIN = Vector3.new(1, 1, 1)*64
	PAN_GAIN = Vector2.new(0.75, 1)*8
	FOV_GAIN = 300
	PITCH_LIMIT = rad(90)

	DEFAULT_FPS = 60
	PAN_MOUSE_SPEED = Vector2.new(1, 1)*(pi/64)
	PAN_MOUSE_SPEED_DT = PAN_MOUSE_SPEED/DEFAULT_FPS
	FOV_WHEEL_SPEED = 1.0
	FOV_WHEEL_SPEED_DT = FOV_WHEEL_SPEED/DEFAULT_FPS

	NAV_ADJ_SPEED = 0.75
	NAV_MIN_SPEED = 0.01
	NAV_MAX_SPEED = 4.0
	NAV_SHIFT_MUL = 0.25

	keyboard = {
		[Enum.KeyCode.W] = 0,
		[Enum.KeyCode.A] = 0,
		[Enum.KeyCode.S] = 0,
		[Enum.KeyCode.D] = 0,
		[Enum.KeyCode.Q] = 0,
		[Enum.KeyCode.E] = 0,
		[Enum.KeyCode.Up] = 0,
		[Enum.KeyCode.Down] = 0,
	}

	mouse = {
		Delta = Vector2.new(),
		MouseWheel = 0,
	}

	navSpeed = 1

	function zeroInput()
		for key in keyboard do
			keyboard[key] = 0
		end
		mouse.Delta = Vector2.new()
		mouse.MouseWheel = 0
	end

	capturing = false

	function onKeypress(_, inputState, input)
		if input.KeyCode and keyboard[input.KeyCode] ~= nil then
			if inputState == Enum.UserInputState.Begin then
				keyboard[input.KeyCode] = 1
			elseif inputState == Enum.UserInputState.End then
				keyboard[input.KeyCode] = 0
			end
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end

	function onMousePan(_, inputState, input)
		if inputState == Enum.UserInputState.Change then
			delta = input.Delta
			mouse.Delta = Vector2.new(-delta.Y, -delta.X)
		end
		return Enum.ContextActionResult.Sink
	end

	function onMouseWheel(_, inputState, input)
		if inputState == Enum.UserInputState.Change then
			mouse.MouseWheel = input.Position.Z
		end
		return Enum.ContextActionResult.Sink
	end

	function inputVel(dt)
		navSpeed = clamp(navSpeed + dt*(keyboard[Enum.KeyCode.Up] - keyboard[Enum.KeyCode.Down])*NAV_ADJ_SPEED, NAV_MIN_SPEED, NAV_MAX_SPEED)

		kKeyboard = Vector3.new(
			(keyboard[Enum.KeyCode.D] - keyboard[Enum.KeyCode.A]),
			(keyboard[Enum.KeyCode.E] - keyboard[Enum.KeyCode.Q]),
			-(keyboard[Enum.KeyCode.W] - keyboard[Enum.KeyCode.S])
		)

		shift = __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.LeftShift) or __lt.cm("UserInputService", "IsKeyDown", Enum.KeyCode.RightShift)

		return kKeyboard*(navSpeed*(shift and NAV_SHIFT_MUL or 1))
	end

	function inputPan(dt)
		kMouse = mouse.Delta*PAN_MOUSE_SPEED
		if dt > 0 then
			kMouse = (mouse.Delta/dt)*PAN_MOUSE_SPEED_DT
		end
		mouse.Delta = Vector2.new()
		return kMouse
	end

	function inputFov(dt)
		kMouse = mouse.MouseWheel*FOV_WHEEL_SPEED
		if dt > 0 then
			kMouse = (mouse.MouseWheel/dt)*FOV_WHEEL_SPEED_DT
		end
		mouse.MouseWheel = 0
		return kMouse
	end

	enabled = false
	storedState = {}

	function stepFreecam(dt)
		if not Camera then
			return
		end

		vel = velSpring:Update(dt, inputVel(dt))
		pan = panSpring:Update(dt, inputPan(dt))
		fovStep = fovSpring:Update(dt, inputFov(dt))

		zoomFactor = sqrt(tan(rad(70/2))/tan(rad(cameraFov/2)))
		cameraFov = clamp(cameraFov + fovStep*FOV_GAIN*(dt/zoomFactor), 1, 120)

		cameraRot = cameraRot + pan*PAN_GAIN*(dt/zoomFactor)
		cameraRot = Vector2.new(clamp(cameraRot.X, -PITCH_LIMIT, PITCH_LIMIT), cameraRot.Y%(2*pi))

		cf = CFrame.new(cameraPos)*CFrame.fromOrientation(cameraRot.X, cameraRot.Y, 0)*CFrame.new(vel*NAV_GAIN*dt)

		cameraPos = cf.Position

		Camera.CFrame = cf
		Camera.Focus = cf
		Camera.FieldOfView = cameraFov
	end

	function NAFreecam.Start(initialSpeed)
		if enabled or not Camera then
			return
		end

		enabled = true

		if initialSpeed ~= nil then
			scaled = tonumber(initialSpeed)
			if scaled then
				navSpeed = clamp(scaled, NAV_MIN_SPEED, NAV_MAX_SPEED)
			end
		end

		storedState.cameraType = Camera.CameraType
		storedState.cameraCFrame = Camera.CFrame
		storedState.cameraFocus = Camera.Focus
		storedState.cameraFov = Camera.FieldOfView
		storedState.mouseIconEnabled = UserInputService.MouseIconEnabled
		storedState.mouseBehavior = UserInputService.MouseBehavior

		cframe = Camera.CFrame
		x, y, _ = cframe:ToOrientation()
		cameraPos = cframe.Position
		cameraRot = Vector2.new(x, y)
		cameraFov = Camera.FieldOfView

		velSpring:Reset(Vector3.new(0, 0, 0))
		panSpring:Reset(Vector2.new())
		fovSpring:Reset(0)

		Camera.CameraType = Enum.CameraType.Fixed
		UserInputService.MouseIconEnabled = false
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

		if not capturing and ContextActionService then
			freecamKeyboardAction = NAmanage.GetSessionActionName("FreecamKeyboard")
			freecamMousePanAction = NAmanage.GetSessionActionName("FreecamMousePan")
			freecamMouseWheelAction = NAmanage.GetSessionActionName("FreecamMouseWheel")
			capturing = true
			__lt.cm("ContextActionService", "BindActionAtPriority", freecamKeyboardAction, onKeypress, false, Enum.ContextActionPriority.High.Value,
				Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
				Enum.KeyCode.Q, Enum.KeyCode.E,
				Enum.KeyCode.Up, Enum.KeyCode.Down
			)
			__lt.cm("ContextActionService", "BindActionAtPriority", freecamMousePanAction, onMousePan, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseMovement)
			__lt.cm("ContextActionService", "BindActionAtPriority", freecamMouseWheelAction, onMouseWheel, false, Enum.ContextActionPriority.High.Value, Enum.UserInputType.MouseWheel)
		end

		freecamRenderBind = NAmanage.GetSessionActionName("FreecamRenderStep")
		__lt.cm("RunService", "BindToRenderStep", freecamRenderBind, Enum.RenderPriority.Camera.Value, stepFreecam)
	end

	function NAFreecam.Stop()
		if not enabled then
			return
		end

		enabled = false
		freecamRenderBind = NAmanage.GetSessionActionName("FreecamRenderStep")
		__lt.cm("RunService", "UnbindFromRenderStep", freecamRenderBind)

		if capturing and ContextActionService then
			freecamKeyboardAction = NAmanage.GetSessionActionName("FreecamKeyboard")
			freecamMousePanAction = NAmanage.GetSessionActionName("FreecamMousePan")
			freecamMouseWheelAction = NAmanage.GetSessionActionName("FreecamMouseWheel")
			capturing = false
			__lt.cm("ContextActionService", "UnbindAction", freecamKeyboardAction)
			__lt.cm("ContextActionService", "UnbindAction", freecamMousePanAction)
			__lt.cm("ContextActionService", "UnbindAction", freecamMouseWheelAction)
		end

		zeroInput()

		if Camera and storedState.cameraType then
			Camera.CameraType = storedState.cameraType
			Camera.CFrame = storedState.cameraCFrame
			Camera.Focus = storedState.cameraFocus
			Camera.FieldOfView = storedState.cameraFov
		end

		if storedState.mouseIconEnabled ~= nil then
			UserInputService.MouseIconEnabled = storedState.mouseIconEnabled
		end
		if storedState.mouseBehavior ~= nil then
			UserInputService.MouseBehavior = storedState.mouseBehavior
		end
	end

	function NAFreecam.Toggle(initialSpeed)
		if enabled then
			NAFreecam.Stop()
		else
			NAFreecam.Start(initialSpeed)
		end
	end

	function NAFreecam.IsEnabled()
		return enabled
	end
end
]]

originalIO = {}

originalIO.captureIO=function(name)
	const fn = rawget(_G, name)
	if type(fn) == "function" then
		originalIO[name] = fn
	end
end

if not originalIO.__captured then
	originalIO.__captured = true
	originalIO.captureIO('readfile')
	originalIO.captureIO('writefile')
	originalIO.captureIO('appendfile')
	originalIO.captureIO('listfiles')
	originalIO.captureIO('makefolder')
	originalIO.captureIO('delfile')
	originalIO.captureIO('delfolder')
	originalIO.captureIO('isfile')
	originalIO.captureIO('isfolder')
end

originalIO.pathVariants=__NA_SPLIT_LAZY("part-002.lua", 63302, 63934, 0, "NA-split/common/part-002.lua:2027")

originalIO.resolveWithListfiles=__NA_SPLIT_LAZY("part-002.lua", 63971, 64672, 0, "NA-split/common/part-002.lua:2055")

if identifyexecutor and identifyexecutor():lower()=="xeno" then
	if not _na_env["__NA_SOLARA_PATH_FIX__"] then
		_na_env["__NA_SOLARA_PATH_FIX__"] = true

		const function wrapWithFallback(fn, returnsBool, allowListResolve)
			if type(fn) ~= "function" then
				return nil
			end
			return function(path, ...)
				if type(path) ~= "string" then
					local ok, result = pcall(fn, path, ...)
					if ok then
						return result
					end
					if returnsBool then
						return false
					end
					error(result)
				end

				for _, candidate in originalIO.pathVariants(path) do
					local ok, result = pcall(fn, candidate, ...)
					if ok then
						return result
					end
				end

				if allowListResolve then
					const resolved = originalIO.resolveWithListfiles(path)
					if resolved then
						for _, candidate in resolved do
							local ok, result = pcall(fn, candidate, ...)
							if ok then
								return result
							end
						end
					end
				end

				if returnsBool then
					return false
				end
				error(("failed to access %s"):format(path))
			end
		end

		if originalIO.readfile then
			readfile = wrapWithFallback(originalIO.readfile, false, true)
		end
		if originalIO.writefile then
			writefile = wrapWithFallback(originalIO.writefile, false, true)
		end
		if originalIO.appendfile then
			appendfile = wrapWithFallback(originalIO.appendfile, false, true)
		end
		if originalIO.listfiles then
			listfiles = wrapWithFallback(originalIO.listfiles, false, false)
		end
		if originalIO.makefolder then
			makefolder = wrapWithFallback(originalIO.makefolder, false, true)
		end
		if originalIO.delfile then
			delfile = wrapWithFallback(originalIO.delfile, false, true)
		end
		if originalIO.delfolder then
			delfolder = wrapWithFallback(originalIO.delfolder, false, true)
		end
		if originalIO.isfile then
			isfile = wrapWithFallback(originalIO.isfile, true, true)
		end
		if originalIO.isfolder then
			isfolder = wrapWithFallback(originalIO.isfolder, true, true)
		end
	end
end

Waypoints = {}
Bindings = Bindings or {}
CommandKeybinds = CommandKeybinds or {}
CommandKeybindOptions = CommandKeybindOptions or {}
InstancesTbl = { click = {}; proxy = {}; touch = {}; }
InstancesTbl.wsAdd = InstancesTbl.wsAdd or {}
InstancesTbl.wsRem = InstancesTbl.wsRem or {}
NAmanage._wsHEnabledAdd = NAmanage._wsHEnabledAdd or {}
NAmanage._wsHEnabledRem = NAmanage._wsHEnabledRem or {}
NAmanage._wsHFilterAdd = NAmanage._wsHFilterAdd or {}
NAmanage._wsHFilterRem = NAmanage._wsHFilterRem or {}
NAmanage._wsHClassAdd = NAmanage._wsHClassAdd or {}
NAmanage._wsHClassRem = NAmanage._wsHClassRem or {}
NAmanage._wsHCounts = NAmanage._wsHCounts or { add = 0, rem = 0 }
do
	local cAdd, cRem = 0, 0
	for _, fn in InstancesTbl.wsAdd do
		if type(fn) == "function" then
			cAdd += 1
		end
	end
	for _, fn in InstancesTbl.wsRem do
		if type(fn) == "function" then
			cRem += 1
		end
	end
	NAmanage._wsHCounts.add = cAdd
	NAmanage._wsHCounts.rem = cRem
end

NAmanage._wsHEvalGate = function(gate)
	if gate == nil then
		return true
	end
	if type(gate) == "boolean" then
		return gate == true
	end
	if type(gate) == "function" then
		local ok, active = pcall(gate)
		return ok and active == true
	end
	return false
end

NAmanage._wsHIsActive = function(kind, key)
	const addKind = not (kind == "rem" or kind == "remove" or kind == "removing")
	const handler = addKind and InstancesTbl.wsAdd[key] or InstancesTbl.wsRem[key]
	if type(handler) ~= "function" then
		return false
	end
	const gates = addKind and NAmanage._wsHEnabledAdd or NAmanage._wsHEnabledRem
	return NAmanage._wsHEvalGate(gates and gates[key])
end

NAmanage._wsHPasses = __NA_SPLIT_LAZY("part-002.lua", 68437, 69160, 0, "NA-split/common/part-002.lua:2214")

NAmanage.hasWsH = __NA_SPLIT_LAZY("part-002.lua", 69183, 69809, 0, "NA-split/common/part-002.lua:2238")

NAmanage.setWsH = __NA_SPLIT_LAZY("part-002.lua", 69832, 72226, 0, "NA-split/common/part-002.lua:2262")

NAmanage.clrWsH = __NA_SPLIT_LAZY("part-002.lua", 72249, 72941, 0, "NA-split/common/part-002.lua:2318")

opt={
	prefix=NAStuff.prefixCheck;
	NAupdDate='unknown'; --month,day,year
	githubUrl = '';
	loader='';
	NAUILOADER='';
	NAAUTOSCALER=nil;
	cmdIntegrationUrl = "https://raw.githubusercontent.com/yeku/cmd/refs/heads/main/Source.luau";
	iyIntegrationUrl = "https://raw.githubusercontent.com/edgeiy/infiniteyield/master/source";
	NAREQUEST = nil;
	queueteleport=(syn and (syn.queue_on_teleport or syn.queueonteleport)) or queue_on_teleport or queueonteleport or (fluxus and (fluxus.queue_on_teleport or fluxus.queueonteleport)) or function() end;
	hiddenprop=(sethiddenproperty or set_hidden_property or set_hidden_prop) or function() end;
	ctrlModule = nil;
	chatTranslateEnabled = true;
	chatTranslateTarget = "en";
	settingsTranslateTarget = "en";
	translateProvider = "google";
	translateApiKey = "";
	translateUseDeepLFree = true;
	translateFallbackGoogle = false;
	translateLibreEndpoint = "";
	translateLibreApiKey = "";
	translateMyMemoryEmail = "";
	translateMyMemoryKey = "";
	--saveTag = false;
}

NAmanage.HttpDefaults = NAmanage.HttpDefaults or {
	maxAttempts = 5,
	timeout = 10,
	baseDelay = 0.65,
	maxDelay = 8,
}

NAmanage.HttpLowerHeaders = NAmanage.HttpLowerHeaders or function(headers)
	const out = {}
	if type(headers) == "table" then
		for key, value in headers do
			out[Lower(tostring(key))] = value
		end
	end
	return out
end

NAmanage.HttpResponseStatus = NAmanage.HttpResponseStatus or function(response)
	if type(response) ~= "table" then
		return nil
	end
	return tonumber(response.StatusCode or response.statusCode or response.Status or response.status or response.Code or response.code)
end

NAmanage.HttpResponseBody = NAmanage.HttpResponseBody or function(response)
	if type(response) == "string" then
		return response
	end
	if type(response) ~= "table" then
		return nil
	end
	const body = response.Body or response.body or response.Data or response.data or response.Text or response.text or response.Content or response.content or response.ResponseBody or response.responseBody or response.Response or response.response
	return type(body) == "string" and body or nil
end

NAmanage.HttpRetryAfter = NAmanage.HttpRetryAfter or __NA_SPLIT_LAZY("part-002.lua", 75164, 75925, 0, "NA-split/common/part-002.lua:2402")

NAmanage.HttpShouldRetry = NAmanage.HttpShouldRetry or __NA_SPLIT_LAZY("part-002.lua", 75985, 76562, 0, "NA-split/common/part-002.lua:2424")

NAmanage.HttpDelayForAttempt = NAmanage.HttpDelayForAttempt or __NA_SPLIT_LAZY("part-002.lua", 76630, 77155, 0, "NA-split/common/part-002.lua:2438")

NAmanage.GetExecutorRequest = NAmanage.GetExecutorRequest or __NA_SPLIT_LAZY("part-002.lua", 77221, 78196, 0, "NA-split/common/part-002.lua:2449")

NAmanage.HttpCloneRequest = NAmanage.HttpCloneRequest or __NA_SPLIT_LAZY("part-002.lua", 78258, 79415, 0, "NA-split/common/part-002.lua:2470")

NAmanage.HttpRequestRaw = NAmanage.HttpRequestRaw or __NA_SPLIT_LAZY("part-002.lua", 79473, 80461, 0, "NA-split/common/part-002.lua:2516")

NAmanage.HttpRequest = NAmanage.HttpRequest or __NA_SPLIT_LAZY("part-002.lua", 80513, 81883, 0, "NA-split/common/part-002.lua:2550")

NAmanage.HttpGet = NAmanage.HttpGet or __NA_SPLIT_LAZY("part-002.lua", 81927, 83486, 0, "NA-split/common/part-002.lua:2589")

NAmanage.HttpGetOrError = NAmanage.HttpGetOrError or function(url, opts)
	local ok, body, err = NAmanage.HttpGet(url, opts)
	if ok and type(body) == "string" then
		return body
	end
	error(tostring(err or "HTTP request failed"), 2)
end

NAmanage.HttpPost = NAmanage.HttpPost or function(url, body, opts)
	opts = type(opts) == "table" and opts or {}
	const headers = opts.Headers or opts.headers or {
		["Content-Type"] = opts.contentType or "application/json",
		["Accept"] = "*/*",
	}
	return NAmanage.HttpRequest({
		Url = url,
		Method = "POST",
		Headers = headers,
		Body = body,
		Timeout = opts.Timeout or opts.timeout or NAmanage.HttpDefaults.timeout,
		FollowRedirects = opts.FollowRedirects ~= false,
		SslVerify = opts.SslVerify == true,
	}, opts)
end

if opt then
	opt.NARAWREQUEST = NAmanage.GetExecutorRequest()
	opt.NAREQUEST = function(requestData)
		local ok, response, err = NAmanage.HttpRequest(requestData)
		if ok then
			return response
		end
		if response ~= nil then
			return response
		end
		return {
			StatusCode = 0,
			Status = 0,
			Body = tostring(err or "request failed"),
			Error = tostring(err or "request failed"),
		}
	end
end

cmd={}
NAmanage.btCount = 0

NAmanage.btGetExecutorInfo=__NA_SPLIT_LAZY("part-002.lua", 84760, 85476, 0, "NA-split/common/part-002.lua:2685")

NAmanage.btEnabled=function()
	if type(NAmanage._btOverride) == "boolean" then
		return NAmanage._btOverride
	end
	if NAmanage.NASettingsGet then
		const value = NAmanage.NASettingsGet("bloxtrapRPC")
		if type(value) == "boolean" then
			return value
		end
	end
	if NAStuff and typeof(NAStuff.NASettingsData) == "table" then
		const stored = NAStuff.NASettingsData.bloxtrapRPC
		if type(stored) == "boolean" then
			return stored
		end
	end
	return false
end

NAmanage.btSetEnabled=function(value)
	NAmanage._btOverride = value == true
	if NAmanage.NASettingsSet then
		NAmanage.NASettingsSet("bloxtrapRPC", value == true)
	end
end

NAmanage.WebhookOptionDefaults = NAmanage.WebhookOptionDefaults or {
	enabled = true;
	username = "Nameless Admin";
	avatarUrl = "";
	useEmbeds = true;
	titlePrefix = "Nameless Admin";
	footerText = "Nameless Admin";
	thumbnailUrl = "";
	imageUrl = "";
	includeTimestamp = true;
	includeServerInfo = true;
	blockMentions = true;
	silent = false;
	tts = false;
	separateCooldowns = true;
}

NAmanage.WebhookColorDefaults = NAmanage.WebhookColorDefaults or {
	join = "57F287";
	leave = "ED4245";
	chat = "5865F2";
	command = "FEE75C";
	main = "7C3AED";
	test = "EB459E";
}

NAmanage.WebhookTemplateDefaults = NAmanage.WebhookTemplateDefaults or {
	join = "**{player}** joined the server.";
	leave = "**{player}** left the server.";
	chat = "**{player}:** {message}";
	command = "**{player}** ran `{command}`";
}

NAmanage.NormalizeWebhookHex = NAmanage.NormalizeWebhookHex or function(value, fallback)
	local hex = tostring(value or ""):gsub("#", ""):gsub("[^%x]", ""):upper()
	if #hex == 3 then
		hex = hex:sub(1, 1)..hex:sub(1, 1)..hex:sub(2, 2)..hex:sub(2, 2)..hex:sub(3, 3)..hex:sub(3, 3)
	end
	if #hex ~= 6 or tonumber(hex, 16) == nil then
		return tostring(fallback or "7C3AED"):gsub("#", ""):upper()
	end
	return hex
end

NAmanage.NormalizeWebhookConfig = NAmanage.NormalizeWebhookConfig or __NA_SPLIT_LAZY("part-002.lua", 87480, 90780, 0, "NA-split/common/part-002.lua:2786")

NAmanage.ApplySavedWebhookTables = NAmanage.ApplySavedWebhookTables or __NA_SPLIT_LAZY("part-002.lua", 90856, 91410, 0, "NA-split/common/part-002.lua:2844")

NAmanage.InitializeIntegration=__NA_SPLIT_LAZY("part-002.lua", 91446, 96456, 0, "NA-split/common/part-002.lua:2865")
NAmanage.InitializeIntegration()

NAmanage.btSend=__NA_SPLIT_LAZY("part-002.lua", 96511, 97067, 0, "NA-split/common/part-002.lua:2971")

NAmanage.btUpdate=__NA_SPLIT_LAZY("part-002.lua", 97090, 99406, 0, "NA-split/common/part-002.lua:2997")

NAmanage.btBump=function()
	NAmanage.btCount = (NAmanage.btCount or 0) + 1
	NAmanage.btUpdate()
end

Defer(function()
	NAmanage.btUpdate()
end)

NAmanage.CmdIntegrationModes = NAmanage.CmdIntegrationModes or { "NA First", "Cmd First", "Explicit Only" }

NAmanage.CmdIntegrationNormalizeMode = function(value)
	value = tostring(value or "NA First")
	for _, mode in NAmanage.CmdIntegrationModes do
		if Lower(mode) == Lower(value) then
			return mode
		end
	end
	return "NA First"
end

NAmanage.CmdIntegrationGetMethod = function(bridge, names)
	if type(bridge) ~= "table" then
		return nil
	end
	for _, name in names do
		const callback = bridge[name]
		if type(callback) == "function" then
			return callback
		end
	end
	return nil
end

NAmanage.CmdIntegrationFindExistingBridge = function()
	for _, target in { _na_env, _na_shared, _na_boot.runtimeEnv, _na_boot.hostEnv } do
		if type(target) == "table" then
			const bridge = rawget(target, "CmdIntegration") or rawget(target, "CmdBridge") or rawget(target, "CmdIntegrationBridge")
			if type(bridge) == "table" then
				return bridge
			end
		end
	end
	return nil
end

NAmanage.CmdIntegrationDisconnectSubscriptions = __NA_SPLIT_LAZY("part-002.lua", 100628, 101221, 0, "NA-split/common/part-002.lua:3121")

NAmanage.CmdIntegrationRefresh = __NA_SPLIT_LAZY("part-002.lua", 101259, 103804, 0, "NA-split/common/part-002.lua:3140")

NAmanage.CmdIntegrationHasCommand = __NA_SPLIT_LAZY("part-002.lua", 103845, 104602, 0, "NA-split/common/part-002.lua:3220")

NAmanage.CmdIntegrationBuildHost = __NA_SPLIT_LAZY("part-002.lua", 104642, 108349, 0, "NA-split/common/part-002.lua:3244")

NAmanage.CmdIntegrationRemoveGateway = function(bridge)
	bridge = bridge or NAStuff.CmdIntegrationBridge
	const gateway = NAStuff.CmdIntegrationGatewayName
	if not gateway then
		return false
	end
	const removeMethod = NAmanage.CmdIntegrationGetMethod(bridge, { "RemoveCommand", "removeCommand" })
	if type(removeMethod) == "function" then
		pcall(removeMethod, gateway)
	end
	NAStuff.CmdIntegrationGatewayName = nil
	return true
end

NAmanage.CmdIntegrationInstallGateway = __NA_SPLIT_LAZY("part-002.lua", 108843, 110382, 0, "NA-split/common/part-002.lua:3385")

NAmanage.CmdIntegrationAttach = __NA_SPLIT_LAZY("part-002.lua", 110419, 112576, 0, "NA-split/common/part-002.lua:3426")

NAmanage.CmdIntegrationApplyBridge = __NA_SPLIT_LAZY("part-002.lua", 112618, 114430, 0, "NA-split/common/part-002.lua:3475")

NAmanage.disconnectCmdIntegration = __NA_SPLIT_LAZY("part-002.lua", 114471, 115503, 0, "NA-split/common/part-002.lua:3515")

NAmanage.loadCmdIntegration=__NA_SPLIT_LAZY("part-002.lua", 115536, 125673, 0, "NA-split/common/part-002.lua:3545")

NAmanage._naIsCmdCommandEntry=function(data)
	return type(data) == "table"
		and type(data[1]) == "table"
		and type(data[5]) == "function"
end

NAmanage._naIsCmdCommandsTable=function(tbl)
	if type(tbl) ~= "table" then
		return false
	end
	local seen = 0
	for key, value in tbl do
		if type(key) ~= "string" then
			return false
		end
		if NAmanage._naIsCmdCommandEntry(value) then
			seen += 1
			if seen >= 3 then
				return true
			end
		end
	end
	return seen > 0
end

NAmanage.detectCmdManualLoad=__NA_SPLIT_LAZY("part-002.lua", 126205, 129295, 0, "NA-split/common/part-002.lua:3808")

NAmanage.IYIntegrationModes = NAmanage.IYIntegrationModes or { "NA First", "IY First", "Explicit Only" }

NAmanage.IYIntegrationNormalizeMode = function(value)
	value = tostring(value or "NA First")
	for _, mode in NAmanage.IYIntegrationModes do
		if Lower(mode) == Lower(value) then
			return mode
		end
	end
	return "NA First"
end

NAmanage.IYIntegrationGetMethod = function(bridge, names)
	if type(bridge) ~= "table" then return nil end
	for _, name in names do
		const callback = bridge[name]
		if type(callback) == "function" then return callback end
	end
	return nil
end

NAmanage.IYIntegrationFindExistingBridge = __NA_SPLIT_LAZY("part-002.lua", 129942, 130711, 0, "NA-split/common/part-002.lua:3909")

NAmanage.IYIntegrationFindUI = __NA_SPLIT_LAZY("part-002.lua", 130747, 131932, 0, "NA-split/common/part-002.lua:3923")

NAmanage.IYIntegrationParseDisplayCommand = __NA_SPLIT_LAZY("part-002.lua", 131981, 133172, 0, "NA-split/common/part-002.lua:3950")

NAmanage.IYIntegrationBuildUIBridge = __NA_SPLIT_LAZY("part-002.lua", 133215, 142623, 0, "NA-split/common/part-002.lua:3986")

NAmanage.IYIntegrationBuildRuntimeBridge = __NA_SPLIT_LAZY("part-002.lua", 142671, 147243, 0, "NA-split/common/part-002.lua:4200")

NAmanage.IYIntegrationDisconnectSubscriptions = __NA_SPLIT_LAZY("part-002.lua", 147296, 147854, 0, "NA-split/common/part-002.lua:4292")

NAmanage.IYIntegrationRefresh = __NA_SPLIT_LAZY("part-002.lua", 147891, 149721, 0, "NA-split/common/part-002.lua:4305")

NAmanage.IYIntegrationHasCommand = function(name)
	name = Lower(tostring(name or ""))
	if name == "" then return false end
	const bridge = NAStuff.IYIntegrationBridge
	const hasMethod = NAmanage.IYIntegrationGetMethod(bridge, { "HasCommand", "hasCommand" })
	if type(hasMethod) == "function" then local ok, found = pcall(hasMethod, name); if ok then return found == true end end
	return type(NAStuff.IYIntegrationCommandSet) == "table" and NAStuff.IYIntegrationCommandSet[name] ~= nil
end

NAmanage.IYIntegrationRemoveGateway = function(bridge)
	bridge = bridge or NAStuff.IYIntegrationBridge
	const gateway = NAStuff.IYIntegrationGatewayName
	if not gateway then return false end
	const removeMethod = NAmanage.IYIntegrationGetMethod(bridge, { "RemoveCommand", "removeCommand" })
	if type(removeMethod) == "function" then pcall(removeMethod, gateway) end
	NAStuff.IYIntegrationGatewayName = nil
	return true
end

NAmanage.IYIntegrationInstallGateway = __NA_SPLIT_LAZY("part-002.lua", 150698, 151851, 0, "NA-split/common/part-002.lua:4356")

NAmanage.IYIntegrationAttach = __NA_SPLIT_LAZY("part-002.lua", 151887, 152832, 0, "NA-split/common/part-002.lua:4375")

NAmanage.IYIntegrationApplyBridge = __NA_SPLIT_LAZY("part-002.lua", 152873, 153798, 0, "NA-split/common/part-002.lua:4393")

NAmanage.disconnectIYIntegration = __NA_SPLIT_LAZY("part-002.lua", 153838, 154827, 0, "NA-split/common/part-002.lua:4408")

NAmanage.detectIYManualLoad = __NA_SPLIT_LAZY("part-002.lua", 154862, 155446, 0, "NA-split/common/part-002.lua:4430")

NAmanage.loadIYIntegration = __NA_SPLIT_LAZY("part-002.lua", 155480, 159016, 0, "NA-split/common/part-002.lua:4441")

NAmanage.resolveTweenDuration=function(scale)
	local base = tonumber(NAStuff.tweenSpeed) or 1
	if base <= 0 then
		base = 1
	end
	scale = tonumber(scale) or 1
	if scale <= 0 then
		scale = 1
	end
	return math.max(0.05, base * scale)
end
NAmanage.tpDelay=function()
	const interval = tonumber(NAStuff.tpDelay) or 0.2
	return math.clamp(interval, 0, 5)
end
NAmanage._loaderStatus = NAmanage._loaderStatus or {}

NAmanage.loaderWarn=function(label, detail)
	warn(Format('[%s loader] %s: %s', adminName, label, detail))
end

NAmanage.GetExternalLagProbe = NAmanage.GetExternalLagProbe or __NA_SPLIT_LAZY("part-002.lua", 159626, 160163, 0, "NA-split/common/part-002.lua:4525")

NAmanage.MarkExternalLagProbe = NAmanage.MarkExternalLagProbe or function(name)
	const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe() or nil
	if type(probe) == "table" and type(probe.mark) == "function" then
		pcall(probe.mark, tostring(name or "mark"))
	end
end

function NAmanage.waitForScreenGui(timeoutSeconds)
	const t = tonumber(timeoutSeconds) or 5
	const deadline = tick() + math.max(t, 0)

	repeat
		const gui = NAmanage.getUI and NAmanage.getUI() or nil
		if gui then
			NAStuff.NASCREENGUI = gui
			return gui
		end
		Wait(0.05)
	until tick() >= deadline

	return nil
end

NAmanage.runLoader = __NA_SPLIT_LAZY("part-002.lua", 160800, 162066, 160827, "NA-split/common/part-002.lua:4574")

NAmanage.clampNumber=function(value, minValue, maxValue, fallback)
	local n = tonumber(value)
	if n == nil then return fallback end
	if minValue and n < minValue then n = minValue end
	if maxValue and n > maxValue then n = maxValue end
	return n
end

NAmanage.WebhookTrim = NAmanage.WebhookTrim or function(value)
	return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

NAmanage.WebhookClampText = NAmanage.WebhookClampText or function(value, maxLength)
	const textValue = tostring(value or "")
	maxLength = math.max(1, math.floor(tonumber(maxLength) or 2000))
	if #textValue > maxLength then
		return textValue:sub(1, math.max(1, maxLength - 3)).."..."
	end
	return textValue
end

NAmanage.WebhookColorNumber = NAmanage.WebhookColorNumber or function(value, fallback)
	const normalized = NAmanage.NormalizeWebhookHex(value, fallback)
	return tonumber(normalized, 16) or tonumber(tostring(fallback or "7C3AED"), 16) or 8131565
end

NAmanage.WebhookIsoTimestamp = NAmanage.WebhookIsoTimestamp or function()
	local ok, result = pcall(function()
		return DateTime.now():ToIsoDate()
	end)
	if ok and type(result) == "string" then
		return result
	end
	return nil
end

NAmanage.WebhookContext = NAmanage.WebhookContext or __NA_SPLIT_LAZY("part-002.lua", 163331, 164405, 0, "NA-split/common/part-002.lua:4659")

NAmanage.ApplyWebhookTemplate = NAmanage.ApplyWebhookTemplate or function(template, context)
	template = tostring(template or "")
	context = type(context) == "table" and context or NAmanage.WebhookContext()
	const result = template:gsub("{([%w_]+)}", function(key)
		const value = context[key]
		if value == nil then
			return "{"..key.."}"
		end
		return tostring(value)
	end)
	return result
end

NAmanage.BuildWebhookEventText = NAmanage.BuildWebhookEventText or __NA_SPLIT_LAZY("part-002.lua", 164888, 165420, 0, "NA-split/common/part-002.lua:4705")

NAmanage.WebhookEventTitle = NAmanage.WebhookEventTitle or function(kind)
	const titles = {
		join = "Player Joined";
		leave = "Player Left";
		joinleave = "Join / Leave Log";
		chat = "Chat Log";
		command = "Command Log";
		commands = "Command Log";
		main = "Manual Message";
		message = "Manual Message";
		msg = "Manual Message";
		test = "Webhook Test";
	}
	return titles[kind] or "Integration Event"
end

NAmanage.WebhookServerField = NAmanage.WebhookServerField or __NA_SPLIT_LAZY("part-002.lua", 165915, 166624, 0, "NA-split/common/part-002.lua:4734")

NAmanage.BuildIntegrationWebhookPayload = NAmanage.BuildIntegrationWebhookPayload or __NA_SPLIT_LAZY("part-002.lua", 166714, 170158, 0, "NA-split/common/part-002.lua:4755")

NAmanage.GetIntegrationWebhookTargets = NAmanage.GetIntegrationWebhookTargets or __NA_SPLIT_LAZY("part-002.lua", 170244, 171519, 0, "NA-split/common/part-002.lua:4853")

NAmanage.SendIntegrationWebhook=__NA_SPLIT_LAZY("part-002.lua", 171556, 173837, 0, "NA-split/common/part-002.lua:4897")

NAmanage.WebhookJoinLeave=__NA_SPLIT_LAZY("part-002.lua", 173868, 174910, 0, "NA-split/common/part-002.lua:4959")

NAmanage.WebhookChat=__NA_SPLIT_LAZY("part-002.lua", 174936, 175545, 0, "NA-split/common/part-002.lua:4985")

NAmanage.WebhookCommand=__NA_SPLIT_LAZY("part-002.lua", 175574, 176333, 0, "NA-split/common/part-002.lua:5001")

NAmanage.HealthPing=function(url)
	if type(url) ~= "string" or url == "" then
		return false, "missing url"
	end
	const start = os.clock()
	local ok, _, err = NAmanage.HttpGet(url, { timeout = 5, maxAttempts = 3 })
	const elapsed = os.clock() - start
	if ok then
		return true, elapsed
	end
	return false, err or "error", elapsed
end

NAmanage.HealthPingAll=__NA_SPLIT_LAZY("part-002.lua", 176709, 177222, 0, "NA-split/common/part-002.lua:5032")

NAmanage.ComposeServerNote=__NA_SPLIT_LAZY("part-002.lua", 177254, 177808, 0, "NA-split/common/part-002.lua:5049")

NAmanage._loaderQueue = NAmanage._loaderQueue or {}
NAmanage._loaderQueueHead = tonumber(NAmanage._loaderQueueHead) or 1
NAmanage._loaderQueueTail = tonumber(NAmanage._loaderQueueTail) or 0
NAmanage._loaderQueueRunning = tonumber(NAmanage._loaderQueueRunning) or 0
NAmanage._loaderQueueHeavyRunning = tonumber(NAmanage._loaderQueueHeavyRunning) or 0
NAmanage._loaderQueuePumping = NAmanage._loaderQueuePumping == true

NAmanage._loaderQueueProfile = NAmanage._loaderQueueProfile or __NA_SPLIT_LAZY("part-002.lua", 178302, 179064, 0, "NA-split/common/part-002.lua:5075")

NAmanage.pumpLoaderQueue = __NA_SPLIT_LAZY("part-002.lua", 179069, 180919, 179102, "NA-split/common/part-002.lua:5087")

function NAmanage.scheduleLoader(label, callback, opts)
	if type(callback) ~= "function" then return false end
	opts = opts or {}
	NAmanage._loaderQueueTail = (tonumber(NAmanage._loaderQueueTail) or 0) + 1
	NAmanage._loaderQueue[NAmanage._loaderQueueTail] = {
		label = label,
		callback = callback,
		opts = opts,
		spacing = opts.spacing,
		heavy = opts.heavy == true,
	}
	if not (NAStuff and NAStuff.StartupInitializersReady == false) then
		NAmanage.pumpLoaderQueue()
	end
end

NAmanage.spawnStartupLoader = NAmanage.spawnStartupLoader or __NA_SPLIT_LAZY("part-002.lua", 181483, 183044, 0, "NA-split/common/part-002.lua:5154")

searchIndex = {}
cmds = nil
defaultBarCommands = { "settings", "commands", "cmdloop", "adonisbypass", "discord" }
shouldShowDefaultAutofill = false
prevVisible, results = {}, {}
lastSearchText, gen = "", 0
searchInputTarget = nil
aliasExactCache, aliasPrefixCache = {}, {}
savedExactCache, savedPrefixCache = {}, {}
aliasOwnerByAlias, savedOwnerByAlias = {}, {}

NAmanage.defaultCommandMatches=__NA_SPLIT_LAZY("part-002.lua", 183454, 184174, 0, "NA-split/common/part-002.lua:5215")
NAImageAssets = {
	Icon = "NAnew.png";
	nilsongamer99 = "nilsongamer99.png";
	Sheet = "sheet.png";
	ShadeGradientFlipped = "shadeGradientFlipped.png";
	DotCrosshair = "DotCrosshair.png";
	Inlet = "Inlet.png";
	Stud = "oldStud.png";
	bk = "SkyBk.png";
	dn = "SkyDn.png";
	ft = "SkyFt.png";
	lf = "SkyLf.png";
	rt = "SkyRt.png";
	up = "SkyUp.png";
	ResizeVertical = "Vertical16x16.png";
	ResizeHorizontal = "Horizontal16x16.png";
	ResizeDiagonal1 = "Diagonal116x16.png";
	ResizeDiagonal2 = "Diagonal216x16.png";
}
NAStuff._rf = NAStuff._rf or readfile
NAStuff._wf = NAStuff._wf or writefile
NAStuff._iff = NAStuff._iff or isfile
NAStuff._df = NAStuff._df or delfile

NAStuff.dotBad = NAStuff.dotBad or false

NAmanage.stripExt=function(p)
	if type(p) ~= "string" then
		return p
	end
	return (p:gsub("([^/]+)%.[^/]+$", "%1"))
end

NAmanage.isInvalidPathErr=function(e)
	return type(e) == "string" and e:find("Invalid path", 1, true) ~= nil
end

if type(NAStuff._wf) == "function" then
	_na_env.writefile = function(p, data, ...)
		if type(p) ~= "string" then
			return NAStuff._wf(p, data, ...)
		end

		const pNoExt = NAmanage.stripExt(p)
		local ok, err = pcall(NAStuff._wf, p, data, ...)
		if ok then
			NAStuff.dotBad = false
			return
		end

		if pNoExt ~= p and NAmanage.isInvalidPathErr(err) then
			local ok2, err2 = pcall(NAStuff._wf, pNoExt, data, ...)
			if ok2 then
				NAStuff.dotBad = true
				return
			end
			error(err2 or err)
		end

		error(err)
	end
end

if type(NAStuff._rf) == "function" then
	_na_env.readfile = function(p, ...)
		if type(p) ~= "string" then
			return NAStuff._rf(p, ...)
		end

		const pNoExt = NAmanage.stripExt(p)
		local ok, res = pcall(NAStuff._rf, p, ...)
		if ok and res ~= nil then
			NAStuff.dotBad = false
			return res
		end

		if pNoExt ~= p then
			local ok2, res2 = pcall(NAStuff._rf, pNoExt, ...)
			if ok2 then
				NAStuff.dotBad = true
				return res2
			end
		end

		return nil
	end
end

if type(NAStuff._iff) == "function" then
	_na_env.isfile = function(p, ...)
		if type(p) ~= "string" then
			local ok, res = pcall(NAStuff._iff, p, ...)
			return ok and res or false
		end

		const pNoExt = NAmanage.stripExt(p)

		local ok, res = pcall(NAStuff._iff, p, ...)
		if ok and res then
			return true
		end

		if pNoExt ~= p then
			local ok2, res2 = pcall(NAStuff._iff, pNoExt, ...)
			if ok2 and res2 then
				NAStuff.dotBad = true
				return true
			end
		end

		return false
	end
end

if type(NAStuff._df) == "function" then
	_na_env.delfile = function(p, ...)
		if type(p) ~= "string" then
			return NAStuff._df(p, ...)
		end

		const pNoExt = NAmanage.stripExt(p)

		local ok, err = pcall(NAStuff._df, p, ...)
		if ok then
			NAStuff.dotBad = false
			return
		end

		if pNoExt ~= p and NAmanage.isInvalidPathErr(err) then
			local ok2, err2 = pcall(NAStuff._df, pNoExt, ...)
			if ok2 then
				NAStuff.dotBad = true
				return
			end
			error(err2 or err)
		end

		error(err)
	end
end
NAfiles = {
	NAFILEPATH = "Nameless-Admin";
	NANOMEDIAPATH = "Nameless-Admin/.nomedia";
	NAWAYPOINTFILEPATH = "Nameless-Admin/Waypoints";
	NAPLUGINFILEPATH = "Nameless-Admin/Plugins";
	NAIYPLUGINFILEPATH = "Nameless-Admin/PluginsIY";
	NAASSETSFILEPATH = "Nameless-Admin/Assets";
	NASCRIPTIMAGEPATH = "Nameless-Admin/ScriptImages";
	NAMAINSETTINGSPATH = "Nameless-Admin/Settings.json";
	NAPREFIXPATH = "Nameless-Admin/Prefix.txt";
	NABUTTONSIZEPATH = "Nameless-Admin/ButtonSize.txt";
	NAUISIZEPATH = "Nameless-Admin/UIScale.txt";
	NAQOTPATH = "Nameless-Admin/QueueOnTeleport.txt";
	NAALIASPATH = "Nameless-Admin/Aliases.json";
	NAUSERBUTTONSPATH = "Nameless-Admin/UserButtons.json";
	NAAUTOEXECPATH = "Nameless-Admin/AutoExecCommands.json";
	NAPREDICTIONPATH = "Nameless-Admin/Prediction.txt";
	NASTROKETHINGY = "Nameless-Admin/NAUIStroker.txt";
	NAJOINLEAVE = "Nameless-Admin/JoinLeave.json";
	NAJOINLEAVELOG = "Nameless-Admin/JoinLeaveLog.txt";
	NACHATLOGS = "Nameless-Admin/ChatLogs.txt";
	NATOPBAR = "Nameless-Admin/TopBarApp.txt";
	NANOTIFSTOGGLE = "Nameless-Admin/NotifsTgl.txt";
	NABINDERS = "Nameless-Admin/Binders.json";
	NAESPSETTINGSPATH = "Nameless-Admin/ESPSettings.json";
	NATOPBARMODE = "Nameless-Admin/TopbarMode.txt";
	NATEXTCHATSETTINGSPATH = "Nameless-Admin/TextChatSettings.json";
	NACUSTOMFONTPATH = "Nameless-Admin/CustomFont";
	NACUSTOMICONPATH = "Nameless-Admin/CustomIcon";
	NAWINDOWBACKGROUNDPATH = "Nameless-Admin/WindowBackgrounds";
	NACOMMANDKEYBINDS = "Nameless-Admin/CommandKeybinds.json";
	NANOTEPADPATH = "Nameless-Admin/NA-Notepad";
	NAFLYBINDSPATH = "Nameless-Admin/FlyBinds.json";
	NAFFLAGSPATH = "Nameless-Admin/NAFFlags.json";
	NAFFLAGSCONFIGPATH = "Nameless-Admin/NAFFlagsConfig.json";
}

NAmanage.isFileAccessErr=NAmanage.isFileAccessErr or function(err)
	const msg = Lower(tostring(err or ""))
	return msg:find("access is denied", 1, true) ~= nil
		or msg:find("permission denied", 1, true) ~= nil
		or msg:find("unauthorized", 1, true) ~= nil
		or msg:find("operation not permitted", 1, true) ~= nil
		or msg:find("create_directories", 1, true) ~= nil
end

NAmanage.noteFileWriteIssue=NAmanage.noteFileWriteIssue or __NA_SPLIT_LAZY("part-002.lua", 189465, 189990, 0, "NA-split/common/part-002.lua:5429")

NAmanage.NotifyFileWriteIssue=NAmanage.NotifyFileWriteIssue or __NA_SPLIT_LAZY("part-002.lua", 190058, 190571, 0, "NA-split/common/part-002.lua:5445")

NAmanage.safeIsFolder=NAmanage.safeIsFolder or function(path)
	if type(isfolder) ~= "function" or type(path) ~= "string" then
		return false
	end
	local ok, res = pcall(isfolder, path)
	if ok then
		return res == true
	end
	if NAmanage.isFileAccessErr(res) then
		NAmanage.noteFileWriteIssue("check folder", path, res)
	end
	return false
end

NAmanage.safeIsFile=NAmanage.safeIsFile or function(path)
	if type(isfile) ~= "function" or type(path) ~= "string" then
		return false
	end
	local ok, res = pcall(isfile, path)
	if ok then
		return res == true
	end
	if NAmanage.isFileAccessErr(res) then
		NAmanage.noteFileWriteIssue("check file", path, res)
	end
	return false
end

NAmanage.safeMakeFolder=NAmanage.safeMakeFolder or __NA_SPLIT_LAZY("part-002.lua", 191331, 192047, 0, "NA-split/common/part-002.lua:5486")

NAmanage.safeWriteFile=NAmanage.safeWriteFile or __NA_SPLIT_LAZY("part-002.lua", 192101, 192624, 0, "NA-split/common/part-002.lua:5516")

NAmanage.safeDeleteFile=NAmanage.safeDeleteFile or function(path)
	if not (FileSupport and type(delfile) == "function" and type(path) == "string") then
		return false, "no file support or invalid path"
	end
	if NAStuff.FileWriteBlocked then
		const issue = NAStuff.FileWriteIssue
		return false, issue and issue.err or "file writes blocked"
	end
	local ok, err = pcall(delfile, path)
	if ok then
		return true
	end
	if NAmanage.isFileAccessErr(err) then
		return NAmanage.noteFileWriteIssue("delete file", path, err)
	end
	return false, err
end

NAmanage._jsonSafeState = type(NAmanage._jsonSafeState) == "table" and NAmanage._jsonSafeState or {
	read = {};
	decode = {};
	candidates = {};
}

NAmanage.safeReadFile=NAmanage.safeReadFile or __NA_SPLIT_LAZY("part-002.lua", 193393, 194024, 0, "NA-split/common/part-002.lua:5558")

NAmanage.safeJsonDecode=NAmanage.safeJsonDecode or function(raw)
	if type(raw) ~= "string" or raw == "" then
		return false, nil, "empty json"
	end
	NAmanage._jsonSafeState.decode.ok, NAmanage._jsonSafeState.decode.value = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
	if NAmanage._jsonSafeState.decode.ok and type(NAmanage._jsonSafeState.decode.value) == "table" then
		return true, NAmanage._jsonSafeState.decode.value
	end
	return false, nil, NAmanage._jsonSafeState.decode.value or "invalid json"
end
