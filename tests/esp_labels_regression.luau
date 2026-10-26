local runtime = require("./runtime")
local base, cases = getfenv(), 0
local function expect(value, message) cases += 1; assert(value, message) end
local flags = { "AccountAge", "CreatedDate", "UserId", "RigType", "WalkSpeed", "MoveSpeed", "Jump", "Tool" }
local function setup(saved)
	local ctx = setmetatable({}, { __index = base })
	local test = { clock = 0; unix = 20000000; tasks = {}; clean = {}; ui = {}; reads = 0; humReads = 0; file = saved }
	local function noop() end
	local function color(r, g, b) return { R = r; G = g; B = b; kind = "Color3" } end
	ctx.Color3 = { new = color; fromRGB = function(r, g, b) return color(r / 255, g / 255, b / 255) end }
	ctx.typeof = function(value) return type(value) == "table" and value.kind or typeof(value) end
	ctx.os = { clock = function() return test.clock end; time = function() return test.unix end }
	ctx.DateTime = { fromIsoDate = function(value) if value ~= "2000-01-01T00:00:00Z" then error("Invalid date") end; return { UnixTimestamp = 20000000 - 123 * 86400 } end }
	ctx.Concat, ctx.Format, ctx.Lower = table.concat, string.format, string.lower
	ctx.FileSupport, ctx.ESPenabled, ctx.ESPPlayersEnabled = true, true, true
	ctx.NAfiles = { NAESPSETTINGSPATH = "esp.json" }
	ctx.NAStuff, ctx.espCONS = {}, {}
	ctx.Spawn = function(fn) table.insert(test.tasks, fn) end
	ctx.Defer = function(fn) fn() end
	ctx.NAgui = setmetatable({}, { __index = function() return function(value) return value end end })
	ctx.NAgui.addToggle = function(title, default, fn) test.ui[title] = { value = default; run = fn } end
	ctx.NAgui.espUsesDrawing = function() return test.drawing == true end
	ctx.NAgui.espUsesCharacterBox = function() return false end
	ctx.NAgui.isInstanceInViewport = function() return true end
	ctx.NAgui.isWorldPositionInViewport = function() return true end
	ctx.NAgui.applyLabelStyle = function(label) test.styled = label.Text end
	ctx.NAmanage = setmetatable({
		ESPSettingsState = { loaded = false };
		ensureWeakKeyTable = function() return setmetatable({}, { __mode = "k" }) end;
		RegisterUnloadCleanup = function(key, fn) test.clean[key] = fn end;
		safeIsFile = function() return test.file ~= nil end;
		safeReadJsonFileWithRecovery = function() return test.file ~= nil, test.file, "esp.json" end;
		safeWriteJsonFileWithRecovery = function(_, value) test.file = value; return true end;
		UserButtonColorToTable = function(value) return { value.R * 255, value.G * 255, value.B * 255 } end;
		IsValidESPModel = function() return true end;
		ESP_ShouldShowLabel = function() return true end;
		ESP_IsWithinDistance = function(dist, limit) return limit == 0 or dist <= limit end;
		DrawingTextSupported = function() return true end;
		ESP_GetPlayerLabelOverrideText = function() return test.override end;
		HttpGetOrError = function(url)
			test.reads += 1
			if test.during then test.during() end
			if test.fail then error("HTTP unavailable") end
			return url:match("(%d+)$")
		end;
	}, { __index = function() return noop end })
	ctx.NAmanage.ESP_GetPlayerLabelOverrideText = function() return test.override end
	ctx.Services = { Players = { LocalPlayer = { Name = "Local" } }; Workspace = {}; HttpService = {
		JSONEncode = function(_, value) return value end;
		JSONDecode = function(_, value) return { id = tonumber(value); created = "2000-01-01T00:00:00Z" } end;
	} }
	local vec = setmetatable({}, { __sub = function() return { Magnitude = 20 } end })
	local root = { Position = vec; AssemblyLinearVelocity = { Magnitude = 12.345 } }
	local hum = { Health = 75; MaxHealth = 100; RigType = { Name = "R15" }; WalkSpeed = 16; UseJumpPower = true; JumpPower = 50; JumpHeight = 7.2 }
	local model = { Name = "NPC"; hum = hum }
	function model:FindFirstChildOfClass() return self.tool end
	local owner = { Parent = true; UserId = 42; AccountAge = 1200; Name = "Tester"; Character = model }
	ctx.getPlrHum = function(target) test.humReads += 1; return target.hum end
	ctx.getRoot, ctx.getHead = function() return root end, function() return root end
	ctx.nameChecker = function(player) return player.Name end
	ctx.NAmanage.ESP_EnsureLabel = function(target)
		local data = ctx.espCONS[target]
		data.textLabel = data.textLabel or { Text = "" }
	end
	ctx.NAmanage.ESP_UpdateDrawingLabel = function(_, text) test.drawText = text; return true end
	ctx.NAmanage.ESP_DestroyLabel = function() test.destroyed = true end
	local api = runtime(ctx)
	test.api, test.ctx, test.owner, test.model, test.root = api, ctx, owner, model, root
	function test:text(player, npc) return api.ESP_BuildLabelText(model, player or owner, 20, "Blue", npc == true, root) end
	function test:drain() while #self.tasks > 0 do table.remove(self.tasks, 1)() end end
	function test:render(drawing)
		self.drawing = drawing
		ctx.espCONS[model] = { ownerPlayer = owner; isNPC = false; boxEnabled = false; boxTable = {}; next = 0 }
		ctx.NAStuff.ESP_BoxMaxDistance = 1
		api.ESP_UpdateOne(model, test.clock, root)
		return drawing and test.drawText or ctx.espCONS[model].textLabel.Text
	end
	return test
end

local test = setup()
for _, flag in flags do expect(test.ctx.NAStuff["ESP_Show"..flag] == false, "new field is enabled by default") end
expect(test:text() == "Tester | 75/100 HP | Blue | 20 studs", "default label changed")
expect(test.reads == 0 and #test.tasks == 0, "default label started a profile request")
expect(test:render(false) == test:render(true), "Drawing and Billboard labels differ")
for _, field in test.ui do expect(field.value == false, "new toggle is on by default") end
local titles = { "Account Age (days)", "Account Creation Date", "User ID", "Rig Type", "Walk Speed", "Movement Speed", "Jump Power/Height", "Equipped Tool" }
for i, flag in flags do
	test.ui["Show "..titles[i].." In Label"].run(true)
	expect(test.file["ESP_Show"..flag] == true, "toggle was not saved")
	local restored = setup(test.file)
	expect(restored.ctx.NAStuff["ESP_Show"..flag] == true, "toggle did not survive reload")
	test.ui["Show "..titles[i].." In Label"].run(false)
end
test = setup({ ESP_ShowName = false; ESP_ShowHealth = false; ESP_ShowTeamText = false; ESP_ShowDistance = false })
expect(test:text() == "" and test.humReads == 0, "disabled label still did character work")
test.ctx.NAStuff.ESP_ShowUserId = true
expect(test:text() == "ID: 42", "extra fields need an existing core field")
expect(test.humReads == 0, "user ID option scanned the Humanoid")
expect(test:text(test.owner, true) == "", "player-only fields appeared on an NPC")
for _, flag in flags do test.ctx.NAStuff["ESP_Show"..flag] = true end
test.model.tool = { Name = "Test\nTool" }
local text = test:text()
expect(text:find("Age: 1200d", 1, true) ~= nil, "account age was not displayed")
expect(text:find("Rig: R15 | Walk: 16.0 | Move: 12.3 studs/s", 1, true) ~= nil, "movement fields are wrong")
expect(text:find("Jump power: 50.0 | Tool: Test Tool", 1, true) ~= nil, "jump or tool fields are wrong")
expect(#test.tasks == 1, "creation date did not start one background lookup")
test:text(); test:text()
expect(#test.tasks == 1, "profile lookup was duplicated")
test:drain()
expect(test.reads == 1, "profile lookup ran more than once")
text = test:text()
expect(text:find("Age: 123d | Created: 2000-01-01 | ID: 42", 1, true) ~= nil, "profile date or calculated age is wrong")
expect(#string.split(text, "\n") == 3, "extra fields did not split into compact lines")
test.unix += 86400
expect(test:text():find("Age: 124d", 1, true) ~= nil and test.reads == 1, "cached age did not advance without another lookup")
test.model.hum.UseJumpPower = false
expect(test:text():find("Jump height: 7.2", 1, true) ~= nil, "jump-height characters showed jump power")
expect(test:render(false) == test:render(true), "new fields differ between render modes")
expect(test.styled == test:text(), "label bounds were measured before updating its text")
test.model.hum = nil
text = test:text()
expect(text:find("Rig:", 1, true) == nil and text:find("ID: 42", 1, true) ~= nil, "missing Humanoid broke the label")

test = setup()
test.owner.AccountAge = 0
test.ctx.NAStuff.ESP_ShowAccountAge = true
expect(test:text():find("Age: ...", 1, true) ~= nil, "unknown remote age was shown as zero")
local second = { UserId = 43; Parent = true; AccountAge = 0; Name = "Other" }
test:text(second)
expect(#test.tasks == 1, "profile requests were not serialized")
test:drain(); test:text(second)
expect(#test.tasks == 0, "profile request spacing was ignored")
test.clock += 0.36
test:text(second)
expect(#test.tasks == 1, "waiting player never received a lookup")
test:drain()
expect(test.reads == 2, "second player lookup failed")

test = setup()
test.fail, test.owner.AccountAge, test.ctx.NAStuff.ESP_ShowAccountAge = true, 0, true
test:text(); test:drain()
expect(test:text():find("Age: N/A", 1, true) ~= nil, "failed lookup displayed invented age")
test.clock += 1
test:text()
expect(#test.tasks == 0, "failed lookup retried every frame")
test.clock += 300
test.fail = false
test:text(); test:drain()
expect(test:text():find("Age: 123d", 1, true) ~= nil, "failed lookup never recovered")

test = setup()
test.owner.AccountAge, test.ctx.NAStuff.ESP_ShowAccountAge = 0, true
test:text()
test.clean.esp_account_info()
test:drain()
expect(test.reads == 0, "queued profile work ran after unload")
print(tostring(cases).." ESP label, opt-in, persistence, render-mode, profile-cache and cleanup checks passed")
