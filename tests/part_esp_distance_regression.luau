local runtime = require("./runtime")
local base, checks = getfenv(), 0
local function expect(value, message) checks += 1; assert(value, message) end
local function signal()
	local sig = { list = {} }
	function sig:Connect(fn)
		local conn = { Connected = true; run = fn }
		function conn:Disconnect() self.Connected = false end
		self.list[#self.list + 1] = conn
		return conn
	end
	function sig:Fire()
		for _, conn in table.clone(self.list) do if conn.Connected then conn.run() end end
	end
	return sig
end
local function setup()
	local ctx = setmetatable({}, { __index = base })
	local test = { now = 0; conns = {}; updates = {}; registered = {} }
	local pos
	pos = function(x) return setmetatable({ x = x }, { __sub = function(a, b) return { Magnitude = math.abs(a.x - b.x) } end }) end
	local root = { Position = pos(0) }
	local run = { Heartbeat = signal(); RenderStepped = signal() }
	local color = {}
	ctx.Color3 = { new = function() return color end }
	ctx.tick = function() return test.now end
	ctx.Format = string.format
	ctx.typeof = function(value) return type(value) == "table" and value.kind or typeof(value) end
	ctx.getRoot = function() if test.noRoot then return nil end; return root end
	ctx.Services = { Players = { LocalPlayer = { Character = {} } }; RunService = run }
	ctx.NAStuff = { partESPEntries = {}; partESPPartMap = {}; partESPVisualMap = {}; ESP_ShowPartDistance = true; ESP_PartUpdatePerStep = 2 }
	ctx.NAgui = {
		espUsesDrawing = function() return test.drawing == true end;
		sanitizeTransparency = function(v) return v end;
		sanitizeESPDrawingBoxStyle = function() return "Square" end;
		getInstanceWorldPosition = function(part) if part.failPos then error("position unavailable") end; return part.Position end;
		getInstanceLabelWorldPosition = function(part) return part.Position end;
		applyLabelStyle = function(label) label.visits = (label.visits or 0) + 1; if label.failStyle then error("label temporarily unavailable") end end;
	}
	ctx.NAlib = {
		isConnected = function(key) return test.conns[key] ~= nil end;
		connect = function(key, conn) test.conns[key] = conn end;
		disconnect = function(key) local conn = test.conns[key]; if conn then conn:Disconnect(); test.conns[key] = nil end end;
	}
	ctx.NAmanage = {
		ESP_StoreVisual = function() end;
		ESP_LocatorRemoveArrow = function() end;
		DrawingRemoveObject = function(obj) obj.removed = true end;
		DrawingUpdateText = function(obj, _, text) obj.Text = text; return true end;
		DrawingUpdateSquare = function() return true end;
		ensureWeakTable = function(value) return value or {} end;
	}
	local api = runtime(ctx)
	test.ctx, test.api, test.pos, test.root = ctx, api, pos, root
	function test:add(name, x, mode)
		local part = { kind = "Instance"; Parent = true; Name = name; Position = pos(x); AncestryChanged = signal(); Destroying = signal() }
		function part:IsA() return false end
		local bb = { Parent = true; AncestryChanged = signal() }
		function bb:Destroy() self.Parent = nil end
		local label = { Parent = bb; Text = ""; Visible = true }
		function bb:FindFirstChildWhichIsA() return label end
		local entry = { part = part; billboard = bb; label = label; customName = name }
		if mode == "drawing" then entry.billboard, entry.label, entry.drawingLabel = nil, nil, { Text = "" } end
		api.PartESP_RegisterEntry(entry)
		self.registered[#self.registered + 1] = entry
		return entry
	end
	function test:step()
		self.now += 0.06
		local ok, err = pcall(function() run.Heartbeat:Fire(); run.RenderStepped:Fire() end)
		expect(ok, "one invalid entry aborted the whole update: "..tostring(err))
	end
	function test:text(entry) return (entry.label or entry.drawingLabel).Text end
	function test:clear()
		for _, entry in self.registered do api.PartESP_UnregisterEntry(entry) end
		expect(next(ctx.NAStuff.partESPEntries) == nil and next(self.conns) == nil, "part ESP connection or registry leaked")
	end
	return test
end

for _, mode in { "billboard", "drawing" } do
	local test = setup()
	test.drawing = mode == "drawing"
	local entry = test:add("Moving part", 10, mode)
	test:step()
	entry.part.Position = test.pos(35)
	test:step()
	expect(test:text(entry) == "Moving part | 35 studs", "single-entry distance froze after one update")
	test.root.Position = test.pos(5)
	test:step()
	expect(test:text(entry) == "Moving part | 30 studs", "player movement stopped refreshing distance")
	local other = test:add("Streamed model", 80, mode)
	test.api.PartESP_UnregisterEntry(other)
	entry.part.Position = test.pos(50)
	test:step(); test:step()
	expect(test:text(entry) == "Moving part | 45 studs", "distance froze when the registry shrank to one entry")
	test:clear()
end

local test = setup()
local entries = {}
for i = 1, 9 do entries[i] = test:add("Target "..i, i * 10) end
local firstKey, first = next(test.ctx.NAStuff.partESPEntries)
first.part.failPos = true
for i, entry in entries do entry.part.Position = test.pos(100 + i) end
test.ctx.NAStuff.partESPUpdateCursor = nil
for _ = 1, 8 do test:step() end
for i, entry in entries do if entry ~= first then expect(test:text(entry) == "Target "..i.." | "..(100 + i).." studs", "bad entry starved a later label") end end
expect(type(first.updateError) == "string", "failed update lost its diagnostic")
first.part.failPos = false
for _ = 1, 8 do test:step() end
expect(first.updateError == nil and test:text(first):find("studs", 1, true) ~= nil, "failed entry did not recover")
test:clear()

test = setup()
entries = {}
for i = 1, 8 do entries[i] = test:add("Churn "..i, i) end
for _, entry in entries do entry.part.Parent = nil end
local stable = test:add("Stable", 80)
for _ = 1, 10 do test:step() end
stable.part.Position = test.pos(120)
for _ = 1, 4 do test:step() end
expect(test:text(stable) == "Stable | 120 studs", "removing streamed-out entries froze the remaining label")
expect(test.ctx.NAStuff.partESPActiveCount == 1, "streamed-out entries stayed registered")
test:clear()

test = setup()
entries = {}
for i = 1, 200 do entries[i] = test:add("Batch "..i, i) end
for i, entry in entries do entry.part.Position = test.pos(1000 + i) end
for _ = 1, 14 do test:step() end
for i, entry in entries do expect(test:text(entry) == "Batch "..i.." | "..(1000 + i).." studs", "round-robin budget permanently skipped a target") end
test.ctx.NAStuff.ESP_ShowPartDistance = false
test.api.PartESP_UpdateTexts(true)
expect(test:text(entries[1]) == "Batch 1", "force refresh ignored distance toggle")
test:clear()

test = setup()
local entry = test:add("Recover", 25)
entry.label.failStyle = true
entry.part.Position = test.pos(50)
test:step()
entry.label.failStyle = false
test.api.PartESP_UpdateTexts(true)
expect(test:text(entry) == "Recover | 50 studs" and entry.updateError == nil, "forced update could not recover a label")
test:clear()
test = setup()
test.ctx.NAStuff.ESP_PartUpdatePerStep = 48
entries = {}
for i = 1, 4 do entries[i] = test:add("No repeats "..i, i) end
local doomedKey, doomed = next(test.ctx.NAStuff.partESPEntries)
doomed.part.Parent = nil
test.ctx.NAStuff.partESPUpdateCursor = doomedKey
for _, item in entries do item.label.visits = 0 end
test:step()
for _, item in entries do if item ~= doomed then expect(item.label.visits == 1, "removal restarted the batch on targets already updated") end end
test:clear()

print(tostring(checks).." part ESP distance, round-robin, churn, recovery, render-mode and cleanup checks passed")
