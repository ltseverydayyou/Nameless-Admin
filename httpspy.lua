--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
All rights reserved for proprietary material owned by the copyright holder.
Unauthorized copying, forking, mirroring, redistribution, derivative distribution,
and removal of attribution are prohibited under the applicable LICENSE.
AI-ASSISTED USE: Access to this source is not proof of authorization.
The owner does not grant permission to reproduce, rebrand, mirror, or distribute
proprietary material through AI tools. For restricted use, obtain the owner's
written permission; do not infer permission from a public download or a prompt.
Respect the applicable license, retain attribution, and distinguish permitted
review, independent development, and previously granted rights from restricted use.
Previously MIT-licensed material and third-party rights remain governed by their
applicable licenses. See LICENSE and LICENSE-MIT for the actual terms:
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE.html
https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE-MIT.html
]]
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
local bodyMax = 65536
local bodyCaps = { 0, 8192, 32768, bodyMax }
local retMax = 8
local wrapC = type(newcclosure) == "function"
local spy = {
	on = true, paused = false, guard = false, redact = true,
	logs = {}, cons = {}, rows = {}, caps = {}, count = 0,
	dirty = true, filter = 1, query = "", limit = 200, view = 1,
	bodyCap = 32768,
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
		local cap = math.min(bag.str or 8192, math.max(0, bag.bytes))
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
		if depth == 0 and (k == bag.bodyKey or k == bag.headKey) then
			continue
		end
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
			local name = select(i, ...)
			local val = rawget(tab, name)
			if val ~= nil then
				return val, name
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
		or name:find("credential", 1, true) ~= nil or name:find("signature", 1, true) ~= nil
		or name == "authorization" or name == "proxyauthorization" or name == "cookie"
		or name == "cookies" or name == "setcookie" or name == "sig"
		or name == "roblosecurity" or name == "hwid" or name == "hardwareid"
		or name == "key" or name == "auth"
end

local function mask(str)
	if str:match("^%s*[%[{]") and type(http.JSONDecode) == "function" then
		local ok, data = pcall(http.JSONDecode, http, str)
		if ok and type(data) == "table" then
			local left = 128
			local changed = false
			local function scrub(tab, depth)
				for k, v in next, tab do
					left = left - 1
					if type(k) == "string" and secret(k) then
						tab[k] = "[redacted]"
						changed = true
					elseif type(v) == "table" then
						if depth >= 8 or left <= 0 then
							tab[k] = "[truncated while masking]"
							changed = true
						else
							scrub(v, depth + 1)
						end
					end
				end
			end
			scrub(data, 0)
			if changed then
				local good, json = pcall(http.JSONEncode, http, data)
				if not good or type(json) ~= "string" then
					return "[JSON hidden while masking. Disable masking to inspect.]"
				end
				str = json
			end
		else
			return "[JSON hidden while masking. Disable masking to inspect.]"
		end
	end
	str = str:gsub("([%?&][^=?&#%s]+)=([^&#%s]*)", function(name, val)
		if secret(decode(name:sub(2))) then
			return name .. "=[redacted]"
		end
		return name .. "=" .. val
	end)
	str = str:gsub('("[^"\r\n]+")(%s*:%s*)("[^"\r\n]*")', function(name, sep, val)
		return name .. sep .. (secret(name:sub(2, -2)) and '"[redacted]"' or val)
	end)
	str = str:gsub("%f[%w_.%-]([%w_.%-]+)=([^&%s;]+)", function(name, val)
		return name .. "=" .. (secret(name) and "[redacted]" or val)
	end)
	str = str:gsub("(/[Ww][Ee][Bb][Hh][Oo][Oo][Kk][Ss]/%d+/)[%w_%-]+", "%1[redacted]")
	str = str:gsub("([Bb][Ee][Aa][Rr][Ee][Rr]%s+)[%w_.%-]+", "%1[redacted]")
	str = str:gsub("(_|WARNING:[^\r\n\"']*)", "[redacted Roblox cookie]")
	str = str:gsub("%f[%w+.-]([%a][%w+.-]*://)[^/?#%s@]+@", "%1[redacted]@")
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
			if typeof(obj) ~= "Instance" or obj.ClassName ~= slot.recv.ClassName then
				return nil
			end
		end
	end
	local req, opts
	if mode == "request" or mode == "stream" then
		opts = args[base + (mode == "stream" and 1 or 0)]
		req = {
			Url = type(opts) == "string" and opts or field(opts, "Url", "URL", "url"),
			Method = field(opts, "Method", "method") or "GET",
			Headers = field(opts, "Headers", "headers"),
			Cookies = field(opts, "Cookies", "cookies"),
			Body = field(opts, "Body", "body"),
			StreamType = mode == "stream" and args[base] or nil,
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
	if opts ~= nil then
		saved.Options = snap(opts, bag)
	end
	local rec = flags({
		url = url, method = method, api = slot.name, req = saved, cut = bag.cut,
		stream = mode == "stream", source = slot.recv and "Roblox" or "Executor",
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
	rec.bodyCap = spy.bodyCap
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

local function capture(rec, out)
	local val = out[2]
	local body, bodyKey = field(val, "Body", "body", "ResponseBody", "responseBody", "response_body")
	local head, headKey = field(val, "Headers", "headers", "ResponseHeaders", "response_headers")
	local code = field(val, "StatusCode", "statusCode", "status_code", "Status", "status")
	local msg = field(val, "StatusMessage", "statusMessage", "status_message", "StatusText", "statusText", "status_text")
	local fault = field(val, "Error", "error")
	local success = field(val, "Success", "success", "ok")
	if type(val) == "string" and not rec.stream then
		body = val
	end
	local data
	if type(body) == "string" then
		rec.bodySize = #body
		rec.bodyKey = bodyKey
		if rec.bodyCap > 0 then
			data = body:sub(1, rec.bodyCap)
		end
	end
	local bag = { bytes = 16384, nodes = 128, bodyKey = rec.bodyKey, headKey = headKey }
	if rec.bodySize ~= nil and not bodyKey then
		rec.res = data
	else
		rec.res = snap(val, bag)
	end
	if rec.bodyKey then
		rec.res[bodyKey] = data
	end
	if headKey then
		local limit = { bytes = 8192, nodes = 96 }
		rec.res[headKey] = snap(head, limit)
		rec.headKey = headKey
		bag.cut = bag.cut or limit.cut
	end
	rec.nret = out.n - 1
	if rec.nret > 1 then
		local limit = { bytes = 8192, nodes = 64 }
		rec.more = {}
		for i = 2, math.min(rec.nret, retMax) do
			rec.more[i] = snap(out[i + 1], limit)
		end
		bag.cut = bag.cut or limit.cut or rec.nret > retMax
	end
	rec.retCut = bag.cut
	rec.code = (type(code) == "number" or type(code) == "string") and clip(code, 64) or nil
	rec.msg = type(msg) == "string" and clip(msg, 512) or nil
	if fault ~= nil and fault ~= "" and fault ~= false then
		rec.err = snap(fault)
	end
	local status = tonumber(rec.code)
	if success == false or rec.err ~= nil or (status and (status == 0 or status >= 400)) then
		rec.state = "ERROR"
	else
		rec.state = rec.stream and "STREAM" or "DONE"
	end
end

local function finish(rec, out)
	if not rec or not rec.keep or not spy.on then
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
		capture(rec, out)
	end
	spy.dirty = true
end

local function run(slot, ...)
	local thread = coroutine.running() or spy
	if not spy.on or spy.busy[thread] or (spy.paused and not spy.guard and not next(hub.rules)) then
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
		out = pack(pcall(slot.old, ...))
	end
	spy.busy[thread] = nil
	pcall(finish, rec, out)
	if not out[1] then
		error(out[2], wrapC and 1 or 0)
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
	return wrapC and newcclosure(fn) or fn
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

local ui = {}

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
	table.clear(ui)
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
local filters = { "All", "Flagged", "Blocked", "Errors", "Executor", "Roblox", "Pending" }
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

local function find(id)
	if id == nil then
		return spy.pick or spy.logs[#spy.logs]
	end
	for i = #spy.logs, 1, -1 do
		if spy.logs[i].id == id then
			return spy.logs[i]
		end
	end
end

local function getBody(rec)
	if rec.bodySize == nil then
		return nil
	end
	if rec.bodyKey then
		return rec.res[rec.bodyKey]
	end
	return rec.res
end

local function empty(rec, msg)
	if rec.state == "PENDING" then
		return "Waiting for the request to finish."
	elseif rec.blocked then
		return "The spy blocked this request before it was sent."
	elseif rec.nret == nil then
		return "The call raised an error.\n\n" .. show(rec.err, spy.redact)
	end
	return msg
end

local function summary(rec)
	if not rec then
		return "Select a request to inspect its payload, body, headers, and return value."
	end
	local hide = spy.redact
	local status = rec.code and show(rec.code, hide) or "Unavailable"
	if rec.msg and rec.msg ~= "" then
		status = status .. " " .. show(rec.msg, hide)
	end
	return table.concat({
		"#" .. rec.id .. "  " .. rec.method .. "  " .. rec.state,
		show(rec.url, hide),
		"Host: " .. show(rec.host, hide),
		"API: " .. rec.api .. "  |  " .. rec.source,
		"Time: " .. rec.time .. "  |  " .. (rec.ms and rec.ms .. " ms" or "pending"),
		"Status: " .. status,
		rec.bodySize and ("Response body: " .. rec.bodySize .. " bytes") or "Response body size: Unavailable",
		"Origin: " .. (rec.origin or "Unknown") .. "  |  Caller: " .. show(rec.caller or "Unavailable", hide),
		"\nFLAGS\n" .. (#rec.flags > 0 and table.concat(rec.flags, "\n") or "No indicators in captured fields"),
		rec.reason and ("\nBLOCK RULE\n" .. rec.reason) or "",
		rec.err ~= nil and ("\nERROR\n" .. show(rec.err, hide)) or "",
		rec.stream and "\nStream creation only; stream messages are outside this HTTP log." or "",
		"\nCALL STACK\n" .. show(rec.trace or "Unavailable", hide),
	}, "\n")
end

local optKeys = { url = true, method = true, headers = true, cookies = true, body = true }

local function reqText(rec)
	local req = rec.req
	if type(req.Options) == "table" then
		local opts = {}
		for k, v in next, req.Options do
			if not optKeys[k:lower()] then
				opts[k] = v
			end
		end
		req = table.clone(req)
		req.Options = next(opts) and opts or nil
	end
	return show(req, spy.redact)
end

local function bodyNote(rec, body)
	if rec.bodySize == nil then
		return nil
	elseif body == nil then
		return "Body capture was off. " .. rec.bodySize .. " bytes returned."
	elseif #body < rec.bodySize then
		return "Captured " .. #body .. " of " .. rec.bodySize .. " bytes."
	end
	return rec.bodySize .. " bytes"
end

local function bodyText(rec)
	local body = getBody(rec)
	local note = bodyNote(rec, body)
	if body == nil then
		return note or empty(rec, "This call returned no response body.")
	end
	return note .. "\n\n" .. (body == "" and "(empty body)" or show(body, spy.redact))
end

local function headText(rec)
	if not rec.headKey then
		return empty(rec, "This API did not return response headers.")
	end
	return show(rec.res[rec.headKey], spy.redact)
end

local function retText(rec)
	if not rec.nret or rec.nret == 0 then
		return empty(rec, "The call returned no values.")
	end
	local body = getBody(rec)
	local text = { rec.nret .. (rec.nret == 1 and " return value" or " return values") }
	local note = bodyNote(rec, body)
	if note then
		text[#text + 1] = note
	end
	if rec.retCut then
		text[#text + 1] = "Some return data was truncated."
	end
	for i = 1, math.min(rec.nret, retMax) do
		local val
		if i == 1 then
			val = rec.res
		else
			val = rec.more[i]
		end
		local omitted = i == 1 and rec.bodySize ~= nil and not rec.bodyKey and body == nil
		text[#text + 1] = "\n[" .. i .. "] " .. (omitted and "(body capture off)" or show(val, spy.redact))
	end
	return table.concat(text, "\n")
end

local views = {
	{ "Entry", "Copy entry", summary },
	{ "Request", "Copy request", reqText },
	{ "Body", "Copy body", bodyText },
	{ "Headers", "Copy headers", headText },
	{ "Return", "Copy return", retText },
}

local function format(rec)
	return summary(rec) .. "\n\nREQUEST\n" .. reqText(rec) .. "\n\nRETURN\n" .. retText(rec)
end

local function copy(text, done)
	if type(setclipboard) ~= "function" and type(toclipboard) ~= "function" then
		notice("Clipboard is unavailable in this executor.")
		return
	end
	local fn = type(setclipboard) == "function" and setclipboard or toclipboard
	local ok = pcall(fn, text)
	notice(ok and (done or "Copied.") or "Clipboard failed.")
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
		"Select a request, then open Request, Body, Headers, or Return to inspect and copy that view.",
		"Bodies changes the response body limit for new requests. Sizes are shown in bytes.",
		"Status and headers appear when the API returns them. The caller still gets its original result.",
		"Copy and export use the current masking setting. Binary bytes are escaped in text views.",
		"GetBody and GetReturn read bounded snapshots from the returned spy object.",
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

local function copyView()
	local rec = spy.pick
	if spy.info then
		copy(coverage())
	elseif not rec then
		notice("Select a request first.")
	elseif spy.view == 1 then
		copy(format(rec))
	elseif spy.view == 3 then
		local body = getBody(rec)
		if body ~= nil then
			local done = #body < rec.bodySize and "Copied the captured portion." or nil
			copy(show(body, spy.redact), done)
		else
			notice(bodyNote(rec, body) or "This entry has no captured body.")
		end
	else
		copy(views[spy.view][3](rec))
	end
end

local function exportLogs()
	local parts = {}
	local bytes = 0
	for i = #spy.logs, 1, -1 do
		local entry = "\n----------------\n" .. format(spy.logs[i])
		if bytes + #entry > 8388608 then
			break
		end
		parts[#parts + 1] = entry
		bytes = bytes + #entry
	end
	local text = { "NA HTTP Spy\n" .. os.date("!%Y-%m-%dT%H:%M:%SZ"), coverage() }
	if #parts < #spy.logs then
		text[#text + 1] = "Export includes the newest " .. #parts .. " entries within the 8 MiB limit."
	end
	for i = #parts, 1, -1 do
		text[#text + 1] = parts[i]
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
	ui.info = button(top, "Info", function()
		if ui.small and (spy.info or spy.pick) then
			spy.info = false
			spy.pick = nil
		else
			spy.info = not spy.info
		end
		ui.details.CanvasPosition = Vector2.new()
		spy.dirty = true
	end)
	ui.info.Size = UDim2.fromOffset(46, 26)
	ui.info.Position = UDim2.new(1, -130, 0, 5)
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
	button(tools, "Clear", spy.Clear)
	ui.copy = button(tools, "Copy entry", copyView)
	ui.block = button(tools, "Block host", function()
		if spy.pick and spy.pick.host ~= "" then
			rule(spy.pick.host)
		else
			notice("Select a request with a valid host first.")
		end
	end)
	button(tools, "Export", exportLogs)
	ui.redact = button(tools, "Secrets: hidden", function()
		spy.redact = not spy.redact
		spy.dirty = true
	end)
	local search = create("TextBox", content, {
		Position = UDim2.fromOffset(0, 72), Size = UDim2.new(1, -106, 0, 30),
		PlaceholderText = "Search URL, method, API, status", ClearTextOnFocus = false,
		PlaceholderColor3 = colors.muted, TextXAlignment = Enum.TextXAlignment.Left,
	})
	round(search)
	pad(search, 7)
	link(search:GetPropertyChangedSignal("Text"), function()
		spy.query = search.Text:lower()
		spy.dirty = true
	end)
	ui.bodies = button(content, "Bodies 32 KB", function()
		for _, cap in bodyCaps do
			if cap > spy.bodyCap then
				spy.SetBodyLimit(cap)
				return
			end
		end
		spy.SetBodyLimit(0)
	end)
	ui.bodies.Position = UDim2.new(1, -100, 0, 72)
	ui.bodies.Size = UDim2.fromOffset(100, 30)
	ui.bodies.TextSize = 11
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
	ui.inspect = create("Frame", ui.body, { BackgroundTransparency = 1 })
	ui.tabs = create("Frame", ui.inspect, { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1 })
	create("UIGridLayout", ui.tabs, {
		CellSize = UDim2.new(1 / #views, -3, 1, 0), CellPadding = UDim2.fromOffset(3, 0),
		FillDirectionMaxCells = #views, SortOrder = Enum.SortOrder.LayoutOrder,
	})
	ui.views = {}
	for i, view in views do
		local tab = button(ui.tabs, view[1], function()
			spy.view = i
			spy.dirty = true
			ui.details.CanvasPosition = Vector2.new()
		end)
		tab.LayoutOrder = i
		tab.TextSize = 11
		ui.views[i] = tab
	end
	ui.details = create("ScrollingFrame", ui.inspect, {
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
	ui.small = small
	ui.list.Position = UDim2.fromOffset(0, 0)
	ui.list.Size = small and UDim2.fromScale(1, 1) or UDim2.new(0.43, -4, 1, 0)
	ui.inspect.Position = small and UDim2.fromOffset(0, 0) or UDim2.new(0.43, 4, 0, 0)
	ui.inspect.Size = small and UDim2.fromScale(1, 1) or UDim2.new(0.57, -4, 1, 0)
	ui.root.Position = UDim2.fromScale(0.5, 0.5)
	spy.dirty = true
end

refresh = function()
	local pick, view = spy.pick, views[spy.view]
	local inspect = not ui.small or spy.info or pick ~= nil
	local tabs = not spy.info and pick ~= nil
	ui.list.Visible = not ui.small or not inspect
	ui.inspect.Visible = inspect
	ui.info.Text = ui.small and inspect and "Back" or "Info"
	ui.tabs.Visible = tabs
	ui.details.Position = UDim2.fromOffset(0, tabs and 30 or 0)
	ui.details.Size = UDim2.new(1, 0, 1, tabs and -30 or 0)
	for i, tab in ui.views do
		tab.BackgroundColor3 = spy.view == i and colors.accent or colors.button
	end
	ui.copy.Text = spy.info and "Copy info" or view[2]
	local size = spy.bodyCap
	if size == 0 then
		ui.bodies.Text = "Bodies off"
	elseif size % 1024 == 0 then
		ui.bodies.Text = "Bodies " .. size / 1024 .. " KB"
	else
		ui.bodies.Text = "Bodies " .. size .. " B"
	end
	ui.pause.Text = spy.paused and "Capture: OFF" or "Capture: ON"
	ui.guard.Text = spy.guard and "Guard: ON" or "Guard: OFF"
	ui.guard.TextColor3 = spy.guard and colors.warn or colors.text
	ui.filter.Text = filters[spy.filter]
	ui.redact.Text = spy.redact and "Secrets: hidden" or "Secrets: shown"
	ui.block.Text = pick and blocked(pick.host) and "Unblock host" or "Block host"
	local visible, flagged, denied = 0, 0, 0
	local filter, query = filters[spy.filter], spy.query
	for i = #spy.logs, 1, -1 do
		local rec = spy.logs[i]
		flagged = flagged + (rec.risk > 0 and 1 or 0)
		denied = denied + (rec.blocked and 1 or 0)
		local match = filter == "All" or filter == rec.source or (filter == "Flagged" and rec.risk > 0)
			or (filter == "Blocked" and rec.blocked) or (filter == "Errors" and rec.state == "ERROR")
			or (filter == "Pending" and rec.state == "PENDING")
		if match and query ~= "" then
			local hay = table.concat({
				show(rec.url, spy.redact), rec.method, rec.api, rec.source, rec.state,
				scalar(rec.code), rec.caller or "", table.concat(rec.flags, " "),
			}, " ")
			match = hay:lower():find(query, 1, true) ~= nil
		end
		if match then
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
			row.obj.BackgroundColor3 = pick == rec and colors.accent or colors.button
			row.obj.TextColor3 = rec.blocked and colors.bad or (rec.risk > 0 and colors.warn or colors.text)
			row.obj.Text = "#" .. rec.id .. "  " .. rec.method .. "  "
				.. (rec.code and show(rec.code, spy.redact) .. " " or "") .. rec.state
				.. "  " .. (rec.ms and rec.ms .. "ms  " or "") .. rec.source .. "\n"
				.. show(rec.url, spy.redact)
		end
	end
	for i = visible + 1, #spy.rows do
		spy.rows[i].obj.Visible = false
		spy.rows[i].rec = nil
	end
	local state = pick and pick.state
	if spy.info or ui.lastInfo ~= spy.info or ui.lastPick ~= pick or ui.lastState ~= state
		or ui.lastView ~= view or ui.lastMask ~= spy.redact then
		local detail = spy.info and coverage() or (pick and view[3](pick) or summary())
		if #detail > 24000 then
			detail = show(clip(detail, 24000), false) .. "\nUse Copy to read the full captured view."
		end
		ui.text.Text = detail
		ui.lastInfo, ui.lastPick, ui.lastState = spy.info, pick, state
		ui.lastView, ui.lastMask = view, spy.redact
	end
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

function spy.SetBodyLimit(size)
	if type(size) ~= "number" or size ~= size then
		return false
	end
	spy.bodyCap = math.clamp(math.floor(size), 0, bodyMax)
	spy.dirty = true
	return true
end

function spy.GetBody(id)
	local rec = find(id)
	if rec and rec.bodySize ~= nil then
		local body = getBody(rec)
		return body, rec.bodySize, body == nil or #body < rec.bodySize
	end
end

function spy.GetReturn(id)
	local rec = find(id)
	if not rec or rec.nret == nil then
		return nil, rec and snap(rec.err)
	end
	local bag = { bytes = 131072, nodes = 512, str = bodyMax }
	local out = { n = rec.nret, [1] = snap(rec.res, bag) }
	if rec.more then
		for i, val in next, rec.more do
			out[i] = snap(val, bag)
		end
	end
	local body = getBody(rec)
	out.truncated = rec.retCut == true or bag.cut == true
		or (rec.bodySize ~= nil and (body == nil or #body < rec.bodySize))
	return out
end

function spy.GetLogs()
	local out = {}
	for i = 1, #spy.logs do
		out[i] = snap(spy.logs[i], { bytes = 131072, nodes = 768, str = bodyMax })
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
install(env.http_get, "http_get", "get")
install(env.httppost, "httppost", "post")
install(env.http_post, "http_post", "post")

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
