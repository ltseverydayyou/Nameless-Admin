local base, cases = getfenv(), 0
local function expect(value, message) cases += 1; assert(value, message) end
local function instance()
	local obj = newproxy(true)
	getmetatable(obj).__index = { Parent = true }
	return obj
end
local function setup(factory, options, extra, schema)
	local ctx = setmetatable({}, { __index = base })
	local game, obj = instance(), instance()
	local source = "local function synsaveinstance()\nlocal ok, err = true, nil\nend\nreturn synsaveinstance\n"
	getmetatable(game).__index.HttpGet = function() return source end
	local saved, calls, private, files, data = {}, {}, {}, {}, {}
	ctx.game, ctx.oldgame, ctx.workspace = game, game, {}
	ctx.typeof = function(value) return type(value) == "userdata" and "Instance" or typeof(value) end
	ctx.getgenv = function() return private end
	ctx._G = private
	ctx.Main = { SetExport = rawset }
	ctx.Settings = { SaveInstance = { Options = options or {}; ExtraOptionsJson = extra and "extra" or ""; SchemaVersion = schema or 3 } }
	data.extra = extra
	data.list = { CloudLocalizationTable = "LocalizationTable"; Player = false }
	ctx.service = { HttpService = { JSONDecode = function(_, json) if data[json] ~= nil then return data[json] end; error("invalid JSON") end } }
	ctx.service.RunService = { IsStudio = function() return false end }
	ctx.Services = { Workspace = {}; HttpService = ctx.service.HttpService }
	ctx.__lt = { cs = function(name) return ctx.service[name] end }
	ctx.task = { spawn = function(fn) fn() end; wait = function() end }
	ctx.Wait = ctx.task.wait
	ctx.NAStuff = { SaveInstanceConfig = { ignoreList = "CoreGui,CorePackages"; decompileIgnore = "TextChatService"; compressionMode = "zstd" } }
	ctx.NAmanage = {
		HttpGetOrError = function() return source end;
		FormatSaveInstanceFileName = function() return "save" end;
		IOCall = pcall;
	}
	ctx.env = {}
	ctx.isfile = function(path) return files[path] == true end
	ctx.loadstring = function()
		return function()
			return function(opts)
				calls[#calls + 1] = opts
				if saved.fail then error("test save failed") end
				return true
			end
		end
	end
	local api = factory(ctx)
	return { api = api; ctx = ctx; obj = obj; game = game; data = data; calls = calls; files = files; spy = saved }
end

for _, factory in factories do
	local test = setup(factory)
	local api = test.api
	local function merge(...)
		local opts = {}
		for _, layer in { ... } do api.merge(opts, layer) end
		return api.fix(opts)
	end
	local opts = merge({ Decompile = true; Binary = true; DecompileJobless = false }, { noscripts = true; XML = true; decompilejobless = true; ScriptCache = false })
	expect(opts.Decompile == false and opts.Binary == false, "inverted aliases did not override earlier defaults")
	expect(opts.DecompileJobless and opts.scriptcache, "cached-only mode did not enable its required cache")
	expect(opts.noscripts == nil and opts.XML == nil and opts.ScriptCache == nil, "aliases leaked into final options")
	for _, comp in { "none", " NONE ", "off", false } do expect(merge({ CompressionMode = comp }).CompressionMode == false, "compression stayed enabled") end
	expect(merge({ CompressionMode = true }).CompressionMode == "zstd", "true compression did not map to zstd")
	expect(merge({ CompressionMode = "LZ4" }).CompressionMode == "lz4", "compression case was not normalized")
	expect(merge({ DecompileTimeout = -1; BytecodeTimeout = "-1" }).BytecodeTimeout == -1, "unlimited timeout was clamped")
	expect(merge({ timeout = 300.5 }).DecompileTimeout == 300.5, "valid timeout was capped")
	expect(not merge({ Decompile = "false"; ShowProgress = 0 }).ShowStatus, "false values became truthy")
	expect(merge({ Debug = true }).__DEBUG_MODE, "legacy Debug did not use the real option name")
	expect(merge({ Decompile = true; noscripts = true }).Decompile, "canonical name did not take priority within one layer")
	local original = { IgnoreList = { Packages = false; Folder = { Keep = false; Skip = true } }; NotCreatableFixes = { Player = false; CloudLocalizationTable = "LocalizationTable" } }
	opts = merge(original)
	expect(opts.IgnoreList.Packages == false and opts.NotCreatableFixes.Player == false, "false map values were lost")
	opts.IgnoreList.Folder.Skip = false
	expect(original.IgnoreList.Folder.Skip, "merging mutated a caller's nested map")
	for _, bad in { { MadeUpOption = true }, { DecompileTimeout = 0 }, { BytecodeTimeout = math.huge }, { CompressionMode = "gzip" }, { Binary = "maybe" }, { IgnoreList = "CoreGui" }, { Object = "Workspace" }, { [1] = true } } do
		expect(not pcall(merge, bad), "invalid option was silently accepted")
	end
	expect(merge({ DisableCompression = "true" }).CompressionMode == false, "boolean string inversion failed")
	expect(merge({ RemovePlayers = false }).IsolatePlayers, "RemovePlayers alias failed")
	local fn = function() end
	opts = merge({ Callback = fn; __DEBUG_MODE = fn; SourceCache = {}; Anonymous = { Name = "Test"; UserId = 42 } })
	expect(opts.Callback == fn and opts.__DEBUG_MODE == fn and opts.Anonymous.UserId == 42, "advanced option values were destroyed")
	api.wrap({ compressionmode = "none"; binary = false; filepath = "export"; timeout = -1; IgnoreProperties = { "Tags" } })
	opts = test.calls[#test.calls]
	expect(opts.CompressionMode == false and opts.Binary == false and opts.FilePath == "export" and opts.DecompileTimeout == -1, "wrapper changed explicit options")
	api.wrap(test.obj, { FileName = "model"; XML = true })
	opts = test.calls[#test.calls]
	expect(opts.Object == test.obj and opts.FilePath == "model" and not opts.Binary, "single-instance options were lost")
	api.wrap({ test.obj }, { Object = test.game })
	opts = test.calls[#test.calls]
	expect(opts.Object == nil and opts.IsModel and opts.mode == "custom" and opts.ExtraInstances[1] == test.obj, "selection included an unrelated object or place")
	api.wrap(test.game, { Mode = "scripts" })
	opts = test.calls[#test.calls]
	expect(opts.Object == nil and opts.IsModel == false and opts.mode == "full", "game object did not save as a place")
	test.spy.fail = true
	expect(not pcall(api.wrap, {}), "save failure was hidden")
	test.spy.fail = false
	expect(pcall(api.wrap, {}), "save failure left the wrapper locked")
	test.files["taken.rbxlx"] = true
	api.wrap({ FilePath = "taken"; Binary = false; AvoidFileOverwrite = true })
	expect(test.calls[#test.calls].FilePath == "taken_2.rbxlx", "overwrite protection used the wrong output type")
	api.wrap({ FilePath = "taken"; Binary = false; AvoidFileOverwrite = false })
	expect(test.calls[#test.calls].FilePath == "taken", "overwrite protection ignored its off switch")
	if api.kind == "na" then
		local cfg = test.ctx.NAStuff.SaveInstanceConfig
		cfg.compressionMode, cfg.decompileTimeout, cfg.bytecodeTimeout = "none", -1, -1
		cfg.ignoreList, cfg.decompileIgnore, cfg.notCreatableFixes = "", "", ""
		opts = api.build()
		expect(opts.CompressionMode == false and opts.DecompileTimeout == -1 and opts.BytecodeTimeout == -1, "NA settings builder replaced disabled compression or unlimited timeouts")
		expect(next(opts.IgnoreList) == nil and next(opts.DecompileIgnore) == nil, "empty ignore lists were not respected")
		expect(opts.NotCreatableFixes == nil, "blank class fixes replaced upstream defaults")
		cfg.extraOptionsJson = "extra"
		test.data.extra = { decompilejobless = true; XML = true; anonymous = { Name = "Player" }; NotCreatableFixes = test.data.list }
		opts = api.build({ DecompileJobless = false })
		expect(not opts.DecompileJobless and not opts.Binary and opts.Anonymous.Name == "Player" and opts.NotCreatableFixes.Player == false, "NA JSON and explicit overrides used the wrong precedence")
		expect(api.build().DecompileJobless, "NA reset the JSON cached-only override")
		expect(api.schema.saveInstanceDecompileTimeout.coerce(-1) == -1 and api.schema.saveInstanceBytecodeTimeout.coerce(-1) == -1, "saved timeout schema discarded -1")
		expect(api.schema.saveInstanceCompressionMode.coerce(false) == "none", "saved false compression became zstd")
		expect(api.schema.saveInstanceNotCreatableFixes.default == "", "old class-fix list remained the default")
		test.data["{map}"] = test.data.list
		expect(api.parse("{map}").Player == false, "NA list field did not preserve a JSON map")
	else
		local prior = { Decompile = true; Binary = true; DecompileJobless = false; ScriptCache = true; CompressionMode = false; BytecodeTimeout = -1; NotCreatableFixes = { "Player", "PlayerScripts", "PlayerGui", "TouchTransmitter" } }
		local extra = { noscripts = true; XML = true; decompilejobless = true; IgnoreList = { Packages = false } }
		test = setup(factory, prior, extra, 2)
		api = test.api
		expect(api.args.CompressionMode == "none" and api.args.BytecodeTimeout == -1, "persisted Dex settings were not migrated")
		expect(next(api.args.NotCreatableFixes) == nil, "old narrow class fixes were not migrated")
		opts = api.build()
		expect(not opts.Decompile and not opts.Binary and opts.DecompileJobless and opts.IgnoreList.Packages == false, "Dex UI JSON override was overwritten")
		api.wrap({ DecompileScripts = true; XML = false; decompilejobless = false; ScriptCache = false })
		opts = test.calls[#test.calls]
		expect(opts.Decompile and opts.Binary and not opts.DecompileJobless and not opts.scriptcache, "saved options won over explicit aliases")
		expect(opts.NotCreatableFixes == nil, "Dex wrapper restored the old class-fix list")
		test.ctx.Settings.SaveInstance.ExtraOptionsJson = "invalid"
		expect(not pcall(api.wrap, {}), "Dex wrapper silently ignored malformed JSON")
		test.ctx.Settings.SaveInstance.ExtraOptionsJson = ""
		expect(pcall(api.wrap, {}), "invalid JSON left the save lock active")
		test.data["{map}"] = test.data.list
		expect(api.parse("{map}").Player == false, "Dex list field did not preserve a JSON map")
		prior.NotCreatableFixes.CloudLocalizationTable = "LocalizationTable"
		local mixed = setup(factory, prior, nil, 2)
		expect(mixed.api.args.NotCreatableFixes.CloudLocalizationTable == "LocalizationTable", "class-fix migration discarded a custom map entry")
	end
end
print(tostring(cases).." save option, alias, precedence, migration, validation, and wrapper checks passed")
