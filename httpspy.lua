local env = getfenv()
local host = type(shared) == "table" and shared or env
local key = "__NAHttpSpyV2"
local hub = rawget(host, key)

if type(hub) ~= "table" or hub.ver ~= 2 then
	hub = { ver = 2, slots = {}, byfn = {}, rules = {} }
	rawset(host, key, hub)
end

if hub.live and type(hub.live.Stop) == "function" then
	pcall(hub.live.Stop)
end

local function svc(name)
	if type(cloneref) == "function" then
		return cloneref(game:GetService(name))
	end
	return game:GetService(name)
end

local http = svc("HttpService")
local input = svc("UserInputService")
local steps = svc("RunService")
local unpack = table.unpack or unpack
local pack = table.pack or function(...)
	return { n = select("#", ...), ... }
end
local spy = {
	on = true, paused = false, guard = false, redact = true,
	logs = {}, cons = {}, rows = {}, caps = {}, count = 0,
	dirty = true, filter = 1, query = "", limit = 200,
	busy = setmetatable({}, { __mode = "k" }),
}
hub.live = spy

local function clip(val, cap)
	if type(val) ~= "string" then
		return val
	end
	cap = cap or 8192
	if #val > cap then
		return val:sub(1, cap) .. "\n[truncated; " .. #val .. " bytes total]"
	end
	return val
end

local function scalar(val)
	local typ = type(val)
	if typ == "string" then
		return val
	elseif typ == "number" or typ == "boolean" or typ == "nil" then
		return tostring(val)
	end
	local kind = typeof(val)
	if kind == "EnumItem" then
		local ok, text = pcall(tostring, val)
		if ok then
			return text
		end
	end
	return "<" .. kind .. ">"
end

local function snap(val, bag, depth, seen)
	bag = bag or { bytes = 24576, nodes = 128 }
	depth = depth or 0
	seen = seen or {}
	local typ = type(val)
	if typ == "string" then
		local cap = math.min(8192, math.max(0, bag.bytes))
		if #val > cap then
			bag.cut = true
		end
		bag.bytes = bag.bytes - math.min(#val, cap)
		return clip(val, cap)
	elseif typ == "number" then
		return val == val and math.abs(val) ~= math.huge and val or scalar(val)
	elseif typ == "nil" or typ == "boolean" then
		return val
	elseif typ ~= "table" then
		return scalar(val)
	elseif seen[val] then
		return "[cycle]"
	elseif depth >= 5 or bag.nodes <= 0 then
		bag.cut = true
		return "[table truncated]"
	end
	seen[val] = true
	local out = {}
	for k, v in next, val do
		if bag.nodes <= 0 or bag.bytes <= 0 then
			bag.cut = true
			out["[truncated]"] = true
			break
		end
		bag.nodes = bag.nodes - 1
		local name = clip(scalar(k), math.min(256, bag.bytes))
		bag.bytes = math.max(0, bag.bytes - #name)
		out[name] = snap(v, bag, depth + 1, seen)
	end
	seen[val] = nil
	return out
end

local function field(tab, ...)
	if type(tab) == "table" then
		for i = 1, select("#", ...) do
			local val = rawget(tab, select(i, ...))
			if val ~= nil then
				return val
			end
		end
	end
end

local function decode(str)
	return (str:gsub("%%(%x%x)", function(hex)
		return string.char(tonumber(hex, 16))
	end))
end

local function urlparts(url)
	if type(url) ~= "string" then
		return "", "", ""
	end
	local scheme, auth, rest = url:match("^([%a][%w+.-]*)://([^/?#]*)(.*)")
	if not auth then
		return "", "", ""
	end
	auth = decode(auth):lower()
	local site = auth:match("@([^@]*)$") or auth
	site = site:match("^(%b[])") or site:match("^([^:]+)") or ""
	site = site:gsub("%.$", "")
	return site, scheme:lower(), rest, auth
end

local function domain(str)
	str = str:lower():match("^%s*(.-)%s*$")
	local site
	if str:find("://", 1, true) then
		site = urlparts(str)
	else
		site = urlparts("https://" .. str)
	end
	if site == "" or site:find("[%s%c@%%]") then
		return nil
	end
	return site
end

local function matches(site, rule)
	return site == rule or (#site > #rule and site:sub(-#rule - 1) == "." .. rule)
end

local function blocked(site)
	for rule in next, hub.rules do
		if matches(site, rule) then
			return rule
		end
	end
end

local function secret(name)
	name = name:lower():gsub("[%s_%-%.]", "")
	return name:find("token", 1, true) ~= nil
		or name:find("password", 1, true) ~= nil
		or name:find("secret", 1, true) ~= nil
		or name:find("apikey", 1, true) ~= nil or name:find("session", 1, true) ~= nil
		or name == "authorization" or name == "cookie" or name == "cookies" or name == "setcookie"
		or name == "roblosecurity" or name == "hwid" or name == "hardwareid"
		or name == "key" or name == "auth"
end

local function mask(str)
	if str:match("^%s*[%[{]") and type(http.JSONDecode) == "function" then
		local ok, data = pcall(http.JSONDecode, http, str)
		if ok and type(data) == "table" then
			local left = 128
			local function scrub(tab, depth)
				for k, v in next, tab do
					left = left - 1
					if type(k) == "string" and secret(k) then
						tab[k] = "[redacted]"
					elseif type(v) == "table" then
						if depth >= 8 or left <= 0 then
							tab[k] = "[truncated while masking]"
						else
							scrub(v, depth + 1)
						end
					end
				end
			end
			scrub(data, 0)
			local good, json = pcall(http.JSONEncode, http, data)
			if good and type(json) == "string" then
				str = json
			else
				return "[JSON hidden while masking; disable masking to inspect]"
			end
		else
			return "[JSON hidden while masking; disable masking to inspect]"
		end
	end
	str = str:gsub("([%?&][^=&#%s]+)=([^&#%s]*)", function(name, val)
		if secret(decode(name:sub(2))) then
			return name .. "=[redacted]"
		end
		return name .. "=" .. val
	end)
	str = str:gsub('("[^"\r\n]+")(%s*:%s*)("[^"\r\n]*")', function(name, sep, val)
		return name .. sep .. (secret(name:sub(2, -2)) and '"[redacted]"' or val)
	end)
	str = str:gsub("([%w_.%-]+)=([^&%s;]+)", function(name, val)
		return name .. "=" .. (secret(name) and "[redacted]" or val)
	end)
	str = str:gsub("(/[Ww][Ee][Bb][Hh][Oo][Oo][Kk][Ss]/%d+/)[%w_%-]+", "%1[redacted]")
	str = str:gsub("([Bb][Ee][Aa][Rr][Ee][Rr]%s+)[%w_.%-]+", "%1[redacted]")
	str = str:gsub("(_|WARNING:[^\r\n\"']*)", "[redacted Roblox cookie]")
	str = str:gsub("([%a][%w+.-]*://)[^/%s@]+@", "%1[redacted]@")
	return str
end

local function show(val, hide, depth, name)
	depth = depth or 0
	if hide and name and secret(name) then
		return "[redacted]"
	elseif type(val) ~= "table" then
		local str = scalar(val)
		str = hide and mask(str) or str
		if utf8 and type(utf8.len) == "function" then
			local ok, size = pcall(utf8.len, str)
			if not ok or not size then
				str = str:gsub("[\128-\255]", function(char)
					return ("\\x%02X"):format(char:byte())
				end)
			end
		end
		return (str:gsub("[%z\1-\8\11\12\14-\31\127]", function(char)
			return ("\\x%02X"):format(char:byte())
		end))
	end
	local keys, lines = {}, {}
	for k in next, val do
		keys[#keys + 1] = k
	end
	table.sort(keys)
	for i = 1, #keys do
		local k = keys[i]
		lines[#lines + 1] = string.rep("  ", depth) .. k .. ": " .. show(val[k], hide, depth + 1, k)
	end
	return #lines > 0 and table.concat(lines, "\n") or "{}"
end

local function flags(rec)
	local site, scheme, path, auth = urlparts(rec.url)
	path = decode(path):lower()
	rec.host = site
	rec.flags = {}
	rec.risk = 0
	local function add(text, risk)
		rec.flags[#rec.flags + 1] = text
		rec.risk = math.max(rec.risk, risk)
	end
	if scheme == "http" then
		add("Unencrypted HTTP", 1)
	end
	if auth and auth:find("@", 1, true) then
		add("URL contains user information", 1)
	end
	if site:match("^%d+%.%d+%.%d+%.%d+$") and not site:match("^127%.") then
		add("Numeric destination address", 1)
	end
	local webhook = (matches(site, "discord.com") or matches(site, "discordapp.com"))
		and (path:match("^/api/webhooks/") or path:match("^/api/v%d+/webhooks/"))
	if webhook then
		add("Discord webhook destination", 1)
	end
	local collect = matches(site, "webhook.site") or matches(site, "requestbin.com")
		or matches(site, "pipedream.net") or matches(site, "requestcatcher.com")
	if collect then
		add("Request collection service", 1)
	end
	if matches(site, "ipify.org") or matches(site, "ipinfo.io") or matches(site, "ip-api.com") then
		add("Public IP lookup", 1)
	end
	local text = decode(show(rec.req, false) .. "\n" .. rec.url):lower()
	if text:find("roblosecurity", 1, true) or text:find("_|warning:", 1, true) then
		add("Roblox session cookie indicator", 2)
	end
	local haskey = false
	local function scan(val)
		if type(val) == "table" then
			for k, v in next, val do
				if secret(k) and v ~= "" then
					haskey = true
				end
				scan(v)
			end
		elseif type(val) == "string" then
			local name = val:match("^([%w_.%-]+)%s*=")
			if name and secret(name) then
				haskey = true
			end
			for k in val:gmatch('["%s&?]([%w_.%-]+)["%s]*[:=]') do
				if secret(k) then
					haskey = true
					break
				end
			end
		end
	end
	scan(rec.req)
	if haskey then
		add("Authentication or secret fields present", (webhook or collect) and 2 or 1)
	end
	if text:find("hwid", 1, true) or text:find("hardwareid", 1, true) then
		add("Device identifier indicator", (webhook or collect) and 2 or 1)
	end
	if rec.cut then
		add("Request snapshot truncated; inspection is incomplete", 1)
	end
	return rec
end

local function parse(slot, args)
	local mode, base = slot.mode, slot.recv and 2 or 1
	if slot.recv then
		local obj = args[1]
		if obj ~= slot.recv then
			if type(compareinstances) ~= "function" or not compareinstances(obj, slot.recv) then
				return nil
			end
		end
	end
	local req
	if mode == "request" or mode == "stream" then
		local data = args[base + (mode == "stream" and 1 or 0)]
		req = {
			Url = field(data, "Url", "URL", "url"),
			Method = field(data, "Method", "method") or "GET",
			Headers = field(data, "Headers", "headers"),
			Cookies = field(data, "Cookies", "cookies"),
			Body = field(data, "Body", "body"),
			Options = data,
		}
	else
		local post = mode == "post" or mode == "postasync"
		req = { Url = args[base], Method = post and "POST" or "GET" }
		if post then
			req.Body = args[base + 1]
			req.ContentType = args[base + 2]
			if mode == "postasync" then
				req.Compress = args[base + 3]
				req.Headers = args[base + 4]
			end
		else
			req.NoCache = args[base + 1]
			if mode == "getasync" then
				req.Headers = args[base + 2]
			end
		end
	end
	local opaque = type(req.Url) ~= "string"
	local url = opaque and ("<unresolved URL: " .. typeof(req.Url) .. ">") or clip(req.Url, 4096)
	local method = type(req.Method) == "string" and clip(req.Method:upper(), 24) or "?"
	local bag = { bytes = 24576, nodes = 128 }
	local saved = snap(req, bag)
	local rec = flags({
		url = url, method = method, api = slot.name, req = saved, cut = bag.cut,
		stream = mode == "stream",
	})
	if opaque then
		rec.flags[#rec.flags + 1] = "URL cannot be inspected without evaluating request options"
		rec.risk = 2
	end
	return rec
end

local function begin(slot, args)
	local rec = parse(slot, args)
	if not rec then
		return nil
	end
	spy.count = spy.count + 1
	rec.id = spy.count
	rec.time = os.date("!%Y-%m-%dT%H:%M:%SZ")
	rec.start = os.clock()
	rec.state = "PENDING"
	rec.keep = not spy.paused
	if type(checkcaller) == "function" then
		local ok, val = pcall(checkcaller)
		rec.origin = ok and (val and "Executor" or "Game") or "Unknown"
	end
	if type(getcallingscript) == "function" then
		local ok, obj = pcall(getcallingscript)
		if ok and typeof(obj) == "Instance" then
			local good, name = pcall(obj.GetFullName, obj)
			rec.caller = good and clip(name, 512) or "<script>"
		end
	end
	if debug and type(debug.traceback) == "function" then
		local ok, trace = pcall(debug.traceback, "", 4)
		rec.trace = ok and clip(trace, 2048) or nil
	end
	local rule = blocked(rec.host)
	if rule or (spy.guard and rec.risk >= 2) then
		rec.blocked = true
		rec.reason = rule and ("Domain rule: " .. rule) or "Guard: high risk indicators"
		rec.keep = true
	end
	if rec.keep then
		spy.logs[#spy.logs + 1] = rec
		if #spy.logs > spy.limit then
			local old = table.remove(spy.logs, 1)
			if spy.pick == old then
				spy.pick = nil
			end
		end
		spy.dirty = true
	end
	return rec
end

local function finish(rec, out)
	if not rec or not spy.on then
		return
	end
	rec.ms = math.floor((os.clock() - rec.start) * 1000 + 0.5)
	rec.start = nil
	if rec.blocked then
		rec.state = "BLOCKED"
		rec.err = rec.reason
	elseif not out[1] then
		rec.state = "ERROR"
		rec.err = snap(out[2])
	else
		rec.res = snap(out[2])
		rec.state = rec.stream and "STREAM" or "DONE"
		if type(out[2]) == "table" then
			rec.code = field(out[2], "StatusCode", "Status", "status_code")
			if type(rec.code) ~= "number" and type(rec.code) ~= "string" then
				rec.code = nil
			end
			if field(out[2], "Success", "success") == false
				or (tonumber(rec.code) or 0) >= 400 then
				rec.state = "ERROR"
			end
		end
	end
	spy.dirty = true
end

local function run(slot, ...)
	local thread = coroutine.running() or spy
	if not spy.on or spy.busy[thread] then
		return slot.old(...)
	end
	local args = pack(...)
	spy.busy[thread] = true
	local ok, rec = pcall(begin, slot, args)
	if not ok then
		rec = nil
	end
	local out
	if rec and rec.blocked then
		out = pack(false, "HTTP Spy blocked request: " .. rec.reason)
	else
		out = pack(pcall(slot.old, unpack(args, 1, args.n)))
	end
	spy.busy[thread] = nil
	pcall(finish, rec, out)
	if not out[1] then
		error(out[2], 0)
	end
	return unpack(out, 2, out.n)
end

local function wrap(slot, isname)
	local fn
	if isname then
		fn = function(self, ...)
			if slot.call then
				local method = getnamecallmethod():lower()
				local spec = slot.specs[method]
				if spec then
					return slot.call({
						old = slot.old, mode = spec.mode, recv = spec.recv,
						name = spec.name .. " [namecall]",
					}, self, ...)
				end
			end
			return slot.old(self, ...)
		end
	else
		fn = function(...)
			if slot.call then
				return slot.call(slot, ...)
			end
			return slot.old(...)
		end
	end
	return type(newcclosure) == "function" and newcclosure(fn) or fn
end

local function install(fn, name, mode, recv)
	if type(fn) ~= "function" then
		return
	end
	local slot = hub.byfn[fn]
	if slot then
		slot.call = run
		spy.caps[#spy.caps + 1] = name .. " (shared hook)"
		return
	end
	if type(hookfunction) ~= "function" then
		spy.caps[#spy.caps + 1] = name .. ": hookfunction unavailable"
		return
	end
	slot = { name = name, mode = mode, recv = recv }
	local ok, old = pcall(function()
		return hookfunction(fn, wrap(slot))
	end)
	if ok and type(old) == "function" then
		slot.old = old
		slot.call = run
		hub.byfn[fn] = slot
		hub.slots[#hub.slots + 1] = slot
		spy.caps[#spy.caps + 1] = name .. " (hooked)"
	else
		spy.caps[#spy.caps + 1] = name .. ": hook failed"
	end
end

local function link(signal, fn)
	local con = signal:Connect(fn)
	spy.cons[#spy.cons + 1] = con
	return con
end

function spy.Stop()
	if not spy.on then
		return
	end
	spy.on = false
	for i = 1, #hub.slots do
		if hub.slots[i].call == run then
			hub.slots[i].call = nil
		end
	end
	if hub.nc and hub.nc.call == run then
		hub.nc.call = nil
	end
	for i = 1, #spy.cons do
		spy.cons[i]:Disconnect()
	end
	if spy.camcon then
		spy.camcon:Disconnect()
		spy.camcon = nil
	end
	spy.cons = {}
	spy.logs = {}
	spy.rows = {}
	spy.pick = nil
	if hub.live == spy then
		hub.live = nil
	end
	if spy.gui then
		spy.gui:Destroy()
		spy.gui = nil
	end
end

local colors = {
	bg = Color3.fromRGB(23, 25, 33),
	panel = Color3.fromRGB(31, 34, 44),
	button = Color3.fromRGB(44, 48, 61),
	text = Color3.fromRGB(235, 239, 248),
	muted = Color3.fromRGB(158, 169, 190),
	accent = Color3.fromRGB(84, 142, 237),
	warn = Color3.fromRGB(241, 187, 81),
	bad = Color3.fromRGB(242, 105, 117),
}
local ui = {}
local filters = { "All", "Flagged", "Blocked", "Errors" }
local create, refresh, resize

create = function(class, parent, props)
	local obj = Instance.new(class)
	if obj:IsA("GuiObject") then
		obj.BorderSizePixel = 0
		obj.BackgroundColor3 = colors.panel
	end
	if class == "TextLabel" or class == "TextButton" or class == "TextBox" then
		obj.Font = Enum.Font.Gotham
		obj.TextSize = 13
		obj.TextColor3 = colors.text
		obj.Text = ""
		obj.RichText = false
	end
	for k, v in next, props or {} do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

local function round(obj)
	create("UICorner", obj, { CornerRadius = UDim.new(0, 6) })
end

local function pad(obj, size)
	create("UIPadding", obj, {
		PaddingLeft = UDim.new(0, size), PaddingRight = UDim.new(0, size),
		PaddingTop = UDim.new(0, size), PaddingBottom = UDim.new(0, size),
	})
end

local function button(parent, text, fn)
	local obj = create("TextButton", parent, {
		Text = text, BackgroundColor3 = colors.button,
		Size = UDim2.fromOffset(80, 30), AutoButtonColor = true, TextWrapped = true,
	})
	round(obj)
	link(obj.Activated, fn)
	return obj
end

local function notice(text)
	if ui.status then
		ui.status.Text = text
		spy.note = os.clock() + 5
	end
end

local function format(rec)
	if not rec then
		return "Select a request to inspect its payload, response, caller, and flags."
	end
	local hide = spy.redact
	return table.concat({
		"#" .. rec.id .. "  " .. rec.method .. "  " .. rec.state,
		show(rec.url, hide),
		"Host: " .. rec.host,
		"API: " .. rec.api,
		"Time: " .. rec.time .. "  |  " .. (rec.ms and rec.ms .. " ms" or "pending"),
		"Status: " .. scalar(rec.code),
		"Origin: " .. (rec.origin or "Unknown") .. "  |  Caller: " .. (rec.caller or "Unavailable"),
		"\nFLAGS\n" .. (#rec.flags > 0 and table.concat(rec.flags, "\n") or "No indicators in captured fields"),
		rec.reason and ("\nBLOCK RULE\n" .. rec.reason) or "",
		"\nREQUEST\n" .. show(rec.req, hide),
		"\nRESPONSE\n" .. show(rec.res, hide),
		rec.err and ("\nERROR\n" .. show(rec.err, hide)) or "",
		rec.stream and "\nStream creation only; stream messages are outside this HTTP log." or "",
		"\nCALL STACK\n" .. show(rec.trace or "Unavailable", hide),
	}, "\n")
end

local function copy(text)
	if type(setclipboard) ~= "function" and type(toclipboard) ~= "function" then
		notice("Clipboard is unavailable in this executor.")
		return
	end
	local fn = type(setclipboard) == "function" and setclipboard or toclipboard
	local ok = pcall(fn, text)
	notice(ok and "Copied." or "Clipboard failed.")
end

local function rule(str)
	local site = domain(str)
	if not site then
		notice("Enter a valid host or HTTP URL.")
		return
	end
	local old = blocked(site)
	if old then
		hub.rules[old] = nil
		notice("Removed rule: " .. old)
	else
		hub.rules[site] = true
		notice("Blocking " .. site .. " and its subdomains.")
	end
	spy.dirty = true
end

local function coverage()
	local rules = {}
	for site in next, hub.rules do
		rules[#rules + 1] = site
	end
	table.sort(rules)
	return table.concat({
		"HTTP SPY COVERAGE",
		"Start the spy before running the script you want to inspect.",
		"Captured payloads, bodies, and tables are bounded; truncation is marked.",
		"Monitor observes requests. Guard blocks high risk indicators before sending.",
		"Flags are heuristics, not proof of malicious intent.",
		"Pausing stops ordinary recording; blocking rules and Guard stay active.",
		"Native traffic, server requests, executor-added headers, automatic redirects,",
		"and separate Actor VMs are outside these Lua hooks.",
		"Closing detaches capture. Forwarding hooks are reused on the next run.",
		"Logs stay in this client; export only writes a local file or clipboard.",
		"Masking hides common secret fields. Raw logs remain available with masking off.",
		"\nAPI COVERAGE",
		table.concat(spy.caps, "\n"),
		"\nBLOCKED HOSTS (including subdomains)",
		#rules > 0 and table.concat(rules, "\n") or "None",
		"\nEnter a host or select a request, then use Block / Unblock to toggle its rule.",
		"Rules last for this client session, including spy reruns.",
	}, "\n")
end

local function build()
	spy.gui = create("ScreenGui", nil, {
		Name = "NAHttpSpy", ResetOnSpawn = false, IgnoreGuiInset = true,
		DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local gui = spy.gui
	local root = create("Frame", gui, {
		Name = "HttpSpy", BackgroundColor3 = colors.bg,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(960, 630), Active = true,
	})
	ui.root = root
	round(root)
	local top = create("Frame", root, { Size = UDim2.new(1, 0, 0, 36), Active = true })
	round(top)
	create("TextLabel", top, {
		Text = "HTTP Spy", Font = Enum.Font.GothamBold, TextSize = 16,
		BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -170, 1, 0), TextXAlignment = Enum.TextXAlignment.Left,
	})
	local info = button(top, "Info", function()
		spy.info = not spy.info
		spy.dirty = true
	end)
	info.Size = UDim2.fromOffset(46, 26)
	info.Position = UDim2.new(1, -130, 0, 5)
	local mini = button(top, "-", function()
		spy.mini = not spy.mini
		resize()
	end)
	mini.Size = UDim2.fromOffset(32, 26)
	mini.Position = UDim2.new(1, -78, 0, 5)
	local exit = button(top, "X", spy.Stop)
	exit.Size = UDim2.fromOffset(32, 26)
	exit.Position = UDim2.new(1, -40, 0, 5)
	exit.TextColor3 = colors.bad
	ui.content = create("Frame", root, {
		Position = UDim2.fromOffset(8, 44), Size = UDim2.new(1, -16, 1, -72),
		BackgroundTransparency = 1,
	})
	local content = ui.content
	local tools = create("Frame", content, { Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1 })
	create("UIGridLayout", tools, {
		CellSize = UDim2.new(0.25, -3, 0, 30), CellPadding = UDim2.fromOffset(4, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	ui.pause = button(tools, "Capture: ON", function()
		spy.paused = not spy.paused
		spy.dirty = true
	end)
	ui.guard = button(tools, "Guard: OFF", function()
		spy.guard = not spy.guard
		notice(spy.guard and "Guard blocks high risk indicators. Domain rules also apply." or "Guard off. Domain rules still apply.")
		spy.dirty = true
	end)
	ui.filter = button(tools, "All", function()
		spy.filter = spy.filter % #filters + 1
		spy.dirty = true
	end)
	button(tools, "Clear", function()
		spy.logs = {}
		spy.pick = nil
		spy.dirty = true
	end)
	button(tools, "Copy entry", function()
		if spy.pick then
			copy(format(spy.pick))
		else
			notice("Select a request first.")
		end
	end)
	ui.block = button(tools, "Block host", function()
		if spy.pick and spy.pick.host ~= "" then
			rule(spy.pick.host)
		else
			notice("Select a request with a valid host first.")
		end
	end)
	button(tools, "Export", function()
		local text = { "NA HTTP Spy\n" .. os.date("!%Y-%m-%dT%H:%M:%SZ"), coverage() }
		for i = 1, #spy.logs do
			text[#text + 1] = "\n----------------\n" .. format(spy.logs[i])
		end
		text = table.concat(text, "\n")
		if type(writefile) == "function" then
			spy.exports = (spy.exports or 0) + 1
			local name = os.date("!NA-HTTPSpy-%Y%m%d-%H%M%S-") .. spy.exports .. ".txt"
			local ok = pcall(writefile, name, text)
			if ok then
				notice("Saved: " .. name)
				return
			end
		end
		copy(text)
	end)
	ui.redact = button(tools, "Secrets: hidden", function()
		spy.redact = not spy.redact
		spy.dirty = true
	end)
	local search = create("TextBox", content, {
		Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, 0, 0, 30),
		PlaceholderText = "Search URL, method, API, caller, or flag", ClearTextOnFocus = false,
		PlaceholderColor3 = colors.muted, TextXAlignment = Enum.TextXAlignment.Left,
	})
	round(search)
	pad(search, 7)
	link(search:GetPropertyChangedSignal("Text"), function()
		spy.query = search.Text:lower()
		spy.dirty = true
	end)
	ui.rule = create("TextBox", content, {
		Position = UDim2.fromOffset(0, 110), Size = UDim2.new(0.7, -4, 0, 30),
		PlaceholderText = "Host or URL to block / unblock", ClearTextOnFocus = false,
		PlaceholderColor3 = colors.muted, TextXAlignment = Enum.TextXAlignment.Left,
	})
	round(ui.rule)
	pad(ui.rule, 7)
	local toggle = button(content, "Block / Unblock", function()
		rule(ui.rule.Text)
	end)
	toggle.Position = UDim2.new(0.7, 4, 0, 110)
	toggle.Size = UDim2.new(0.3, -4, 0, 30)
	toggle.TextSize = 11
	link(ui.rule.FocusLost, function(enter)
		if enter then
			rule(ui.rule.Text)
		end
	end)
	ui.body = create("Frame", content, {
		Position = UDim2.fromOffset(0, 148), Size = UDim2.new(1, 0, 1, -148),
		BackgroundTransparency = 1,
	})
	ui.list = create("ScrollingFrame", ui.body, {
		ScrollBarThickness = 4, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
	})
	round(ui.list)
	pad(ui.list, 5)
	create("UIListLayout", ui.list, { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder })
	ui.details = create("ScrollingFrame", ui.body, {
		ScrollBarThickness = 4, CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
	})
	round(ui.details)
	pad(ui.details, 8)
	ui.text = create("TextLabel", ui.details, {
		Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		Font = Enum.Font.Code, TextSize = 13, BackgroundTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
	})
	ui.status = create("TextLabel", root, {
		Position = UDim2.new(0, 10, 1, -24), Size = UDim2.new(1, -20, 0, 20),
		BackgroundTransparency = 1, TextSize = 11, TextColor3 = colors.muted,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	local drag
	link(top.InputBegan, function(obj)
		if obj.UserInputType == Enum.UserInputType.MouseButton1 or obj.UserInputType == Enum.UserInputType.Touch then
			drag = {
				input = obj, start = obj.Position,
				center = root.AbsolutePosition + root.AbsoluteSize * 0.5,
			}
		end
	end)
	link(input.InputChanged, function(obj)
		if drag and (obj == drag.input or obj.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = obj.Position - drag.start
			local cam = workspace.CurrentCamera
			local view = cam and cam.ViewportSize or Vector2.new(800, 600)
			local half = root.AbsoluteSize * 0.5
			root.Position = UDim2.fromOffset(
				math.clamp(drag.center.X + delta.X, half.X, math.max(half.X, view.X - half.X)),
				math.clamp(drag.center.Y + delta.Y, half.Y, math.max(half.Y, view.Y - half.Y))
			)
		end
	end)
	link(input.InputEnded, function(obj)
		if drag and obj == drag.input then
			drag = nil
		end
	end)
	link(gui.Destroying, spy.Stop)
	local protect = rawget(host, "__lt_ui_protector")
	if type(protect) == "table" and type(protect.protectUI) == "function" then
		pcall(protect.protectUI, gui, { name = "HttpSpy", watch = false })
	end
	if not gui.Parent and type(gethui) == "function" then
		local ok, parent = pcall(gethui)
		if ok and typeof(parent) == "Instance" then
			pcall(function()
				gui.Parent = parent
			end)
		end
	end
	if not gui.Parent then
		local ok = pcall(function()
			gui.Parent = svc("CoreGui")
		end)
		if not ok or not gui.Parent then
			gui.Parent = svc("Players").LocalPlayer:WaitForChild("PlayerGui")
		end
	end
end

resize = function()
	local cam = workspace.CurrentCamera
	local view = cam and cam.ViewportSize or Vector2.new(800, 600)
	local width = math.max(240, math.min(980, view.X - 20))
	local height = math.max(300, math.min(680, view.Y - 20))
	ui.root.Size = UDim2.fromOffset(width, spy.mini and 36 or height)
	ui.content.Visible = not spy.mini
	ui.status.Visible = not spy.mini
	local small = width < 640
	ui.list.Position = UDim2.fromOffset(0, 0)
	ui.list.Size = small and UDim2.new(1, 0, 0.42, -4) or UDim2.new(0.43, -4, 1, 0)
	ui.details.Position = small and UDim2.new(0, 0, 0.42, 4) or UDim2.new(0.43, 4, 0, 0)
	ui.details.Size = small and UDim2.new(1, 0, 0.58, -4) or UDim2.new(0.57, -4, 1, 0)
	ui.root.Position = UDim2.fromScale(0.5, 0.5)
	spy.dirty = true
end

refresh = function()
	ui.pause.Text = spy.paused and "Capture: OFF" or "Capture: ON"
	ui.guard.Text = spy.guard and "Guard: ON" or "Guard: OFF"
	ui.guard.TextColor3 = spy.guard and colors.warn or colors.text
	ui.filter.Text = filters[spy.filter]
	ui.redact.Text = spy.redact and "Secrets: hidden" or "Secrets: shown"
	ui.block.Text = spy.pick and blocked(spy.pick.host) and "Unblock host" or "Block host"
	local visible, flagged, denied = 0, 0, 0
	for i = #spy.logs, 1, -1 do
		local rec = spy.logs[i]
		flagged = flagged + (rec.risk > 0 and 1 or 0)
		denied = denied + (rec.blocked and 1 or 0)
		local match = spy.filter == 1 or (spy.filter == 2 and rec.risk > 0)
			or (spy.filter == 3 and rec.blocked) or (spy.filter == 4 and rec.state == "ERROR")
		local hay = (rec.url .. " " .. rec.method .. " " .. rec.api .. " "
			.. (rec.caller or "") .. " " .. table.concat(rec.flags, " ")):lower()
		if match and (spy.query == "" or hay:find(spy.query, 1, true)) then
			visible = visible + 1
			local row = spy.rows[visible]
			if not row then
				row = {}
				row.obj = button(ui.list, "", function()
					spy.pick = row.rec
					spy.info = false
					spy.dirty = true
					ui.details.CanvasPosition = Vector2.new()
				end)
				row.obj.Size = UDim2.new(1, -4, 0, 56)
				row.obj.Font = Enum.Font.Code
				row.obj.TextSize = 12
				row.obj.TextWrapped = false
				row.obj.TextXAlignment = Enum.TextXAlignment.Left
				row.obj.TextYAlignment = Enum.TextYAlignment.Center
				row.obj.TextTruncate = Enum.TextTruncate.AtEnd
				pad(row.obj, 6)
				spy.rows[visible] = row
			end
			row.rec = rec
			row.obj.Visible = true
			row.obj.LayoutOrder = visible
			row.obj.BackgroundColor3 = spy.pick == rec and colors.accent or colors.button
			row.obj.TextColor3 = rec.blocked and colors.bad or (rec.risk > 0 and colors.warn or colors.text)
			row.obj.Text = "#" .. rec.id .. "  " .. rec.method .. "  "
				.. (rec.code and scalar(rec.code) .. " " or "") .. rec.state
				.. "  " .. (rec.ms and rec.ms .. "ms" or "") .. "\n"
				.. show(rec.url, spy.redact)
		end
	end
	for i = visible + 1, #spy.rows do
		spy.rows[i].obj.Visible = false
		spy.rows[i].rec = nil
	end
	ui.text.Text = spy.info and coverage() or format(spy.pick)
	if not spy.note or os.clock() >= spy.note then
		ui.status.Text = visible .. "/" .. #spy.logs .. " stored | " .. flagged .. " flagged | "
			.. denied .. " blocked | limit " .. spy.limit
	end
	spy.dirty = false
end

function spy.SetRule(site, value)
	site = type(site) == "string" and domain(site)
	if not site then
		return false
	end
	hub.rules[site] = value and true or nil
	spy.dirty = true
	return true
end

function spy.SetGuard(value)
	spy.guard = value == true
	spy.dirty = true
end

function spy.Pause(value)
	spy.paused = value == true
	spy.dirty = true
end

function spy.Clear()
	spy.logs = {}
	spy.pick = nil
	spy.dirty = true
end

function spy.GetLogs()
	local out = {}
	for i = 1, #spy.logs do
		out[i] = snap(spy.logs[i], { bytes = 65536, nodes = 768 })
	end
	return out
end

local ok, err = pcall(build)
if not ok then
	spy.Stop()
	error("HTTP Spy UI failed: " .. scalar(err), 0)
end

local names = { "request", "http_request", "httprequest" }
for i = 1, #names do
	install(env[names[i]], names[i], "request")
end
for _, name in next, { "syn", "http", "fluxus", "krnl" } do
	local lib = env[name]
	if type(lib) == "table" then
		install(lib.request, name .. ".request", "request")
	end
end
install(env.httpget, "httpget", "get")
install(env.httppost, "httppost", "post")

local specs = {}
local apis = {
	{ game, "HttpGet", "get" },
	{ game, "HttpGetAsync", "get" },
	{ game, "HttpPost", "post" },
	{ game, "HttpPostAsync", "post" },
	{ http, "GetAsync", "getasync" },
	{ http, "PostAsync", "postasync" },
	{ http, "RequestAsync", "request" },
	{ http, "CreateWebStreamClient", "stream" },
}
for i = 1, #apis do
	local api = apis[i]
	local name = (api[1] == game and "game." or "HttpService.") .. api[2]
	specs[api[2]:lower()] = { mode = api[3], recv = api[1], name = name }
	local good, fn = pcall(function()
		return api[1][api[2]]
	end)
	if good and type(fn) == "function" then
		install(fn, name, api[3], api[1])
	else
		spy.caps[#spy.caps + 1] = name .. ": unavailable"
	end
end

if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
	local slot = hub.nc
	if not slot then
		slot = { specs = specs }
		local good, old = pcall(function()
			return hookmetamethod(game, "__namecall", wrap(slot, true))
		end)
		if good and type(old) == "function" then
			slot.old = old
			hub.nc = slot
		else
			spy.caps[#spy.caps + 1] = "__namecall: hook failed"
			slot = nil
		end
	end
	if slot then
		slot.specs = specs
		slot.call = run
		spy.caps[#spy.caps + 1] = "__namecall (hooked)"
	end
else
	spy.caps[#spy.caps + 1] = "__namecall: unavailable"
end

local function camera()
	if spy.camcon then
		spy.camcon:Disconnect()
		spy.camcon = nil
	end
	local cam = workspace.CurrentCamera
	if cam then
		spy.camcon = cam:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	end
	resize()
end
link(workspace:GetPropertyChangedSignal("CurrentCamera"), camera)
camera()
spy.info = true
refresh()

local elapsed = 0
link(steps.Heartbeat, function(dt)
	elapsed = elapsed + dt
	if elapsed >= 0.2 then
		elapsed = 0
		if spy.dirty or (spy.note and os.clock() >= spy.note) then
			spy.note = spy.note and os.clock() < spy.note and spy.note or nil
			local good, msg = pcall(refresh)
			if not good then
				notice("Display error: " .. clip(scalar(msg), 100))
			end
		end
	end
end)

return spy
