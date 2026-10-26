local runtime = require("./runtime")
local base = getfenv()

local function signal()
	local sig = { list = {} }
	function sig:Connect(fn)
		local conn = { Connected = true; fn = fn }
		function conn:Disconnect() self.Connected = false end
		table.insert(self.list, conn)
		return conn
	end
	function sig:Fire(...)
		for _, conn in table.clone(self.list) do
			if conn.Connected then conn.fn(...) end
		end
	end
	return sig
end

local function setup(queued)
	local env = setmetatable({}, { __index = base })
	local now, queue, timers, conns, hooks, cleanups = 0, {}, {}, {}, {}, {}
	local pps, uis, gui = { Enabled = true }, { down = false }, { MenuIsOpen = false }
	local keys = { Unknown = {}; E = {}; ButtonX = {} }
	local kinds = { Keyboard = { Name = "Keyboard" }; Gamepad1 = { Name = "Gamepad1" } }
	local input = { UserInputType = kinds.Keyboard; KeyCode = keys.E }
	for _, name in { "PromptShown", "PromptHidden", "PromptButtonHoldBegan", "PromptButtonHoldEnded", "PromptTriggered" } do pps[name] = signal() end
	for _, name in { "InputBegan", "InputEnded", "TextBoxFocused", "WindowFocusReleased", "WindowFocused" } do uis[name] = signal() end
	gui.MenuOpened = signal()
	function pps:GetPropertyChangedSignal() self.changed = self.changed or signal(); return self.changed end
	function uis:GetFocusedTextBox() return self.focus end
	function uis:GetKeysPressed() return self.down and { input } or {} end
	function uis:GetConnectedGamepads() return {} end
	function uis:IsKeyDown() return self.down end
	function uis:IsGamepadButtonDown() return false end
	local vec = setmetatable({}, { __sub = function() return { Magnitude = 0 } end })
	local root = { Position = vec }
	local char = { PrimaryPart = root; FindFirstChild = function() return root end }
	local world = { CurrentCamera = { CFrame = { Position = vec }; WorldToViewportPoint = function() return { Z = 1 }, true end } }
	function world:Raycast() return nil end
	local player = { Character = char; CharacterRemoving = signal() }
	local prompts, cmds, allSigs = {}, {}, {}
	env.Enum = { KeyCode = keys; UserInputType = kinds; RaycastFilterType = { Exclude = {} }; ProximityPromptExclusivity = { AlwaysShow = {} } }
	env.RaycastParams = { new = function() return {} end }
	env.os = { clock = function() return now end }
	env.typeof = function(obj) return type(obj) == "table" and obj.class and "Instance" or typeof(obj) end
	env.rPlayer = player
	env.Services = { Workspace = world; UserInputService = uis; RunService = { Heartbeat = signal() } }
	env.SafeGetService = function(name) return name == "GuiService" and gui or pps end
	env.Spawn = function(fn) if queued then table.insert(queue, fn) else fn() end end
	env.Delay = function(sec, fn) table.insert(timers, { at = now + sec; fn = fn }) end
	env.DebugNotif = function() end
	env.DoNotif = error
	env.NAStuff = {}
	env.InstancesTbl = { proxy = prompts }
	env.NAindex = { init = function() end }
	env.cmd = { add = function(names, _, fn) for _, name in names do cmds[name] = fn end end }
	env.NAlib = {
		connect = function(key, conn) conns[key] = conns[key] or {}; table.insert(conns[key], conn); return conn end;
		disconnect = function(key) for _, conn in conns[key] or {} do conn:Disconnect() end; conns[key] = nil end;
		isConnected = function(key) return conns[key] ~= nil end;
	}
	env.NAmanage = {
		ensureWeakKeyTable = function() return setmetatable({}, { __mode = "k" }) end;
		tryDisconnect = function(conn) if conn then conn:Disconnect() end; return nil end;
		setWsH = function(key, hook) hooks[key] = hook end;
		clrWsH = function(key) hooks[key] = nil end;
		QueryDescendants = function() return prompts end;
		WorkBudgetStep = function() end;
		RegisterUnloadCleanup = function(key, fn) cleanups[key] = fn end;
	}
	local function prompt()
		local props = { HoldDuration = 20; Enabled = true; MaxActivationDistance = 10; RequiresLineOfSight = true; Exclusivity = "OnePerButton"; KeyboardKeyCode = keys.E; GamepadKeyCode = keys.ButtonX }
		local sigs, pp = {}, { class = "ProximityPrompt"; hits = 0; starts = 0; token = 0; Destroying = signal() }
		pp.Parent = { IsA = function(_, name) return name == "BasePart" end; Position = vec }
		function pp:IsA(name) return name == self.class end
		function pp:IsDescendantOf() return self.Parent ~= nil end
		function pp:GetPropertyChangedSignal(key)
			if not sigs[key] then sigs[key] = signal(); table.insert(allSigs, sigs[key]) end
			return sigs[key]
		end
		function pp:InputHoldEnd() self.token += 1; pps.PromptButtonHoldEnded:Fire(self, player) end
		function pp:InputHoldBegin()
			self.starts += 1
			self.token += 1
			local token = self.token
			pps.PromptButtonHoldBegan:Fire(self, player)
			env.Delay(self.HoldDuration, function()
				if self.token == token then self.hits += 1; pps.PromptTriggered:Fire(self, player); self:InputHoldEnd() end
			end)
		end
		setmetatable(pp, {
			__index = props;
			__newindex = function(_, key, value)
				local old = props[key]
				props[key] = value
				if old ~= value and sigs[key] then sigs[key]:Fire() end
			end;
		})
		table.insert(prompts, pp)
		for _, hook in hooks do if hook.enabled() then hook.added(pp) end end
		pps.PromptShown:Fire(pp)
		return pp
	end
	env.fireproximityprompt = function(pp)
		pps.PromptButtonHoldBegan:Fire(pp, player)
		pp.hits += 1
		pps.PromptTriggered:Fire(pp, player)
		pp:InputHoldEnd()
	end
	runtime(env)
	local test = { env = env; cmds = cmds; pps = pps; uis = uis; gui = gui; prompt = prompt; conns = conns; hooks = hooks }
	function test:drain()
		local count = 0
		while #queue > 0 do
			count += 1
			assert(count < 100, "recursive automatic prompt firing")
			table.remove(queue, 1)()
		end
	end
	function test:tick(dt, drain)
		now += dt
		local due = {}
		for i = #timers, 1, -1 do if timers[i].at <= now then table.insert(due, table.remove(timers, i).fn) end end
		for _, fn in due do fn() end
		env.Services.RunService.Heartbeat:Fire(dt)
		if drain ~= false then self:drain() end
	end
	function test:press(down) uis.down = down; (down and uis.InputBegan or uis.InputEnded):Fire(input) end
	function test:unload()
		for _, fn in cleanups do fn() end
		assert(next(conns) == nil and next(hooks) == nil, "prompt connections leaked on unload")
		for _, sig in allSigs do for _, conn in sig.list do assert(not conn.Connected, "property watcher leaked") end end
	end
	return test
end

local modes = {
	{ "fastpp", "unfastpp", "fastProximityPrompts", 20 };
	{ "holdpp", "unholdpp", "holdInteract" };
	{ "ipp", "unipp", "instantProximityPrompts" };
	{ "multipp", "unmultipp", "multiProximityPrompts" };
}
local orders = {}
local function permute(order, used)
	if #order == #modes then table.insert(orders, table.clone(order)); return end
	for i = 1, #modes do
		if not used[i] then used[i] = true; table.insert(order, i); permute(order, used); table.remove(order); used[i] = nil end
	end
end
permute({}, {})

local cases = 0
for _, queued in { false, true } do
	for _, order in orders do
		for _, stop in orders do
			local test = setup(queued)
			local pp = test.prompt()
			local active = {}
			test.cmds.ppwalls()
			test.cmds.ppdistance(3)
			local function check()
				for i, mode in modes do assert(test.env.NAStuff[mode[3]].active == (active[i] == true), mode[1].." was cancelled by another command") end
				assert(pp.HoldDuration == (active[1] and 1 or 20), "fastpp multiplier was lost")
				assert(pp.MaxActivationDistance == 30 and not pp.RequiresLineOfSight, "range or wall settings were lost")
			end
			for _, i in order do local mode = modes[i]; test.cmds[mode[1]](mode[4]); active[i] = true; check() end
			for _, i in order do local mode = modes[i]; test.cmds[mode[1]](mode[4]); check() end
			local late = test.prompt()
			assert(late.HoldDuration == 1 and late.MaxActivationDistance == 30 and not late.RequiresLineOfSight, "new prompt missed active settings")
			for _, i in stop do test.cmds[modes[i][2]](); active[i] = nil; check() end
			test.cmds.unppwalls()
			test.cmds.unppdistance()
			assert(pp.RequiresLineOfSight and pp.MaxActivationDistance == 10 and pp.Exclusivity == "OnePerButton", "original prompt values were not restored")
			test:unload()
			cases += 1
		end
		local test = setup(queued)
		local pp, other = test.prompt(), test.prompt()
		for _, i in order do local mode = modes[i]; test.cmds[mode[1]](mode[4]) end
		test:press(true)
		test:tick(0.04, false)
		local starts = pp.starts + other.starts
		if queued then
			pp:InputHoldEnd()
			other:InputHoldEnd()
			test:tick(0.2, false)
			assert(pp.starts + other.starts == starts, "holdpp restarted a pending automatic prompt")
		end
		test:drain()
		assert(pp.hits == 1 and other.hits == 1, "combined modes did not fire each prompt once: "..tostring(queued).."/"..table.concat(order, ",").."/"..pp.hits..","..other.hits)
		test.pps.PromptButtonHoldBegan:Fire(pp, test.env.rPlayer)
		assert(not test.env.NAStuff.holdInteract.prompts[pp].holding, "automatic hold event left holdpp stuck holding")
		test:tick(0.3)
		assert(pp.hits == 2 and other.hits == 2, "holdpp stopped repeating with ipp")
		test:press(false)
		local hits = pp.hits + other.hits
		test:tick(1)
		assert(pp.hits + other.hits == hits, "prompt kept firing after key release")
		test.cmds.unipp()
		test.cmds.unmultipp()
		test:press(true)
		test:tick(0.04)
		local before = pp.hits
		test:tick(0.5)
		assert(pp.hits == before, "holdpp skipped the fastpp hold duration")
		test:tick(0.51)
		assert(pp.hits == before + 1, "holdpp ignored the fastpp hold duration")
		test:press(false)
		test:unload()
		cases += 1
	end
end
print(tostring(cases).." prompt combination, ordering, firing, restoration, and cleanup cases passed")
