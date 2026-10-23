local tag = (...) or "Source.lua"
local base = "http://127.0.0.1:8766/"
local env = getgenv()
local oldBase, oldRequest = env.__NA_SPLIT_BASE_URL, env.request
local prefix = "https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/"
local hits = {}
local function route(url)
	if type(url) == "string" and url:sub(1, #prefix) == prefix then
		local path = url:sub(#prefix + 1)
		hits[path] = (hits[path] or 0) + 1
		return base..path
	end
	return url
end
local oldGet
oldGet = hookfunction(game.HttpGet, function(self, url, ...)
	return oldGet(self, route(url), ...)
end)
if type(oldRequest) == "function" then
	env.request = function(options)
		local copy = table.clone(options)
		copy.Url = route(copy.Url or copy.URL or copy.url)
		return oldRequest(copy)
	end
end
env.__NA_SPLIT_BASE_URL = base.."NA-split/common/"
local ok, result = xpcall(function()
	local source = oldGet(game, base..tag:gsub(" ", "%%20"))
	return assert(loadstring(source, "@local/"..tag))()
end, debug.traceback)
env.request = oldRequest
env.__NA_SPLIT_BASE_URL = oldBase
hookfunction(game.HttpGet, oldGet)
if not ok then error(result, 0) end
local root = rawget(getreg(), "__nameless_admin_private")
local runtime = root and root.testing and root.testing.runtime
assert(runtime and runtime.NAmanage and runtime.NAUIMANAGER, "Local NA runtime did not load")
shared.NAFullTest = { runtime = runtime; hits = hits; tag = tag; base = base }
return { tag = tag; hits = hits; ready = runtime.NAmanage.hasUIRefs(runtime.NAStuff.NASCREENGUI) }
