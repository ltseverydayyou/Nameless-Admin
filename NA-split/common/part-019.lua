--[[
Nameless Admin | Copyright (c) 2027 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE-MIT.html
]]
cmd.register({
	name = "fullbright",
	aliases = { "fullb", "fb" },
	description = "makes dark games bright without destroying effects",
	usage = "fullbright (fullb,fb)",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		const function ensureFB()
			st.fb = st.fb or {init=false,enabled=false,baseline={},target={Brightness=1,ClockTime=12,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
			if st.fb.baseline.Brightness == nil then st.fb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or 2 end
			if st.fb.baseline.ClockTime == nil then st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12 end
			if st.fb.baseline.FogEnd == nil then st.fb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or 100000 end
			if st.fb.baseline.GlobalShadows == nil then const v=st.safeGet(Services.Lighting,"GlobalShadows") st.fb.baseline.GlobalShadows = v~=nil and v or true end
			if st.fb.baseline.Ambient == nil then st.fb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or Color3.fromRGB(128,128,128) end
			if not st.initFB then
				st.initFB = function()
					st.hook("fb_brightness", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"Brightness") ~= st.fb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness) end
							else
								st.fb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or st.fb.baseline.Brightness
							end
						end) end)
					st.hook("fb_clocktime", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "ClockTime"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"ClockTime") ~= st.fb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime) end
							else
								st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or st.fb.baseline.ClockTime
							end
						end) end)
					st.hook("fb_fogend", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "FogEnd"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"FogEnd") ~= st.fb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd) end
							else
								st.fb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or st.fb.baseline.FogEnd
							end
						end) end)
					st.hook("fb_shadows", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "GlobalShadows"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"GlobalShadows") ~= st.fb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows) end
							else
								const v=st.safeGet(Services.Lighting,"GlobalShadows") if v~=nil then st.fb.baseline.GlobalShadows=v end
							end
						end) end)
					st.hook("fb_ambient", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Ambient"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"Ambient") ~= st.fb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient) end
							else
								st.fb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or st.fb.baseline.Ambient
							end
						end) end)
					st.hook("fb_loop", function() return Services.RunService.RenderStepped:Connect(function()
							if not (st.fb and st.fb.enabled) then return end
							if st.safeGet(Services.Lighting,"Brightness") ~= st.fb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness) end
							if st.safeGet(Services.Lighting,"ClockTime") ~= st.fb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime) end
							if st.safeGet(Services.Lighting,"FogEnd") ~= st.fb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd) end
							const gs = st.safeGet(Services.Lighting,"GlobalShadows")
							if gs~=nil and gs ~= st.fb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows) end
							if st.safeGet(Services.Lighting,"Ambient") ~= st.fb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient) end
						end) end)
				end
			end
			if not st.applyFB then
				st.applyFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient)
				end
			end
			if not st.restoreFB then
				st.restoreFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.baseline.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.baseline.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.baseline.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.baseline.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.baseline.Ambient)
				end
			end
			if not st.toggleFB then
				st.toggleFB = function(on)
					st.initFB()
					st.fb.enabled = on
					if on then st.applyFB() else st.restoreFB() end
					_na_env.FullBrightExecuted = true
					_na_env.FullBrightEnabled = st.fb.enabled
				end
			end
		end
		ensureFB()
		if not st.fb.enabled then st.cancelFor("fb") end
		st.toggleFB(not st.fb.enabled)
	end,
})

cmd.register({
	name = "loopday",
	aliases = { "lday" },
	description = "Sunshiiiine!",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		st.fb = st.fb or {enabled=false,baseline={},target={Brightness=1,ClockTime=12,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
		st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12
		st.cancelFor("day")
		NAlib.disconnect("time_day")
		st.safeSet(Services.Lighting,"ClockTime",14)
		NAlib.connect("time_day", __lt.cm("Lighting", "GetPropertyChangedSignal", "ClockTime"):Connect(function()
			if st.safeGet(Services.Lighting,"ClockTime") ~= 14 then st.safeSet(Services.Lighting,"ClockTime",14) end
		end))
	end,
})

cmd.register({
	name = "unloopday",
	aliases = { "unlday" },
	description = "No more sunshine",
	callback = function()
		if not Services.Lighting then return end
		const st = _na_env._LState
		if not st then return end
		NAlib.disconnect("time_day")
		const target = (st.fb and st.fb.enabled) and ((st.fb.target and st.fb.target.ClockTime) or 12) or ((st.fb and st.fb.baseline and st.fb.baseline.ClockTime) or (st.safeGet and st.safeGet(Services.Lighting,"ClockTime")) or 12)
		if st.safeSet then st.safeSet(Services.Lighting,"ClockTime",target) else Services.Lighting.ClockTime = target end
	end,
})

cmd.register({
	name = "loopfullbright",
	aliases = { "loopfb", "lfb" },
	description = "Sunshiiiine!",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		const function ensureFB()
			st.fb = st.fb or {init=false,enabled=false,baseline={},target={Brightness=1,ClockTime=12,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
			if st.fb.baseline.Brightness == nil then st.fb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or 2 end
			if st.fb.baseline.ClockTime == nil then st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12 end
			if st.fb.baseline.FogEnd == nil then st.fb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or 100000 end
			if st.fb.baseline.GlobalShadows == nil then const v=st.safeGet(Services.Lighting,"GlobalShadows") st.fb.baseline.GlobalShadows = v~=nil and v or true end
			if st.fb.baseline.Ambient == nil then st.fb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or Color3.fromRGB(128,128,128) end
			if not st.initFB then
				st.initFB = function()
					st.hook("fb_brightness", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"Brightness") ~= st.fb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness) end
							else
								st.fb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or st.fb.baseline.Brightness
							end
						end) end)
					st.hook("fb_clocktime", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "ClockTime"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"ClockTime") ~= st.fb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime) end
							else
								st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or st.fb.baseline.ClockTime
							end
						end) end)
					st.hook("fb_fogend", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "FogEnd"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"FogEnd") ~= st.fb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd) end
							else
								st.fb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or st.fb.baseline.FogEnd
							end
						end) end)
					st.hook("fb_shadows", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "GlobalShadows"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"GlobalShadows") ~= st.fb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows) end
							else
								const v=st.safeGet(Services.Lighting,"GlobalShadows") if v~=nil then st.fb.baseline.GlobalShadows=v end
							end
						end) end)
					st.hook("fb_ambient", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Ambient"):Connect(function()
							if st.fb and st.fb.enabled then
								if st.safeGet(Services.Lighting,"Ambient") ~= st.fb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient) end
							else
								st.fb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or st.fb.baseline.Ambient
							end
						end) end)
					st.hook("fb_loop", function() return Services.RunService.RenderStepped:Connect(function()
							if not (st.fb and st.fb.enabled) then return end
							if st.safeGet(Services.Lighting,"Brightness") ~= st.fb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness) end
							if st.safeGet(Services.Lighting,"ClockTime") ~= st.fb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime) end
							if st.safeGet(Services.Lighting,"FogEnd") ~= st.fb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd) end
							const gs = st.safeGet(Services.Lighting,"GlobalShadows")
							if gs~=nil and gs ~= st.fb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows) end
							if st.safeGet(Services.Lighting,"Ambient") ~= st.fb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient) end
						end) end)
				end
			end
			if not st.applyFB then
				st.applyFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient)
				end
			end
			if not st.restoreFB then
				st.restoreFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.baseline.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.baseline.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.baseline.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.baseline.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.baseline.Ambient)
				end
			end
			if not st.toggleFB then
				st.toggleFB = function(on)
					st.initFB()
					st.fb.enabled = on
					if on then st.applyFB() else st.restoreFB() end
					_na_env.FullBrightExecuted = true
					_na_env.FullBrightEnabled = st.fb.enabled
				end
			end
		end
		ensureFB()
		st.cancelFor("fb")
		st.toggleFB(true)
	end,
})

cmd.register({
	name = "unloopfullbright",
	aliases = { "unloopfb", "unlfb" },
	description = "No more sunshine",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		const function ensureFB()
			st.fb = st.fb or {init=false,enabled=false,baseline={},target={Brightness=1,ClockTime=12,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
			if st.fb.baseline.Brightness == nil then st.fb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or 2 end
			if st.fb.baseline.ClockTime == nil then st.fb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12 end
			if st.fb.baseline.FogEnd == nil then st.fb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or 100000 end
			if st.fb.baseline.GlobalShadows == nil then const v=st.safeGet(Services.Lighting,"GlobalShadows") st.fb.baseline.GlobalShadows = v~=nil and v or true end
			if st.fb.baseline.Ambient == nil then st.fb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or Color3.fromRGB(128,128,128) end
			if not st.applyFB then
				st.applyFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.target.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.target.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.target.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.target.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.target.Ambient)
				end
			end
			if not st.restoreFB then
				st.restoreFB = function()
					st.safeSet(Services.Lighting,"Brightness",st.fb.baseline.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.fb.baseline.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.fb.baseline.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.fb.baseline.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.fb.baseline.Ambient)
				end
			end
		end
		ensureFB()
		if st.fb and st.fb.enabled then
			st.toggleFB(false)
		end
	end,
})

cmd.register({
	name = "loopnight",
	aliases = { "loopn", "ln" },
	description = "Moonlight.",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		st.cancelFor("night")
		const function ensureNB()
			st.nb = st.nb or {init=false,enabled=false,baseline={},target={Brightness=1,ClockTime=0,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
			if st.nb.baseline.Brightness == nil then st.nb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or 2 end
			if st.nb.baseline.ClockTime == nil then st.nb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12 end
			if st.nb.baseline.FogEnd == nil then st.nb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or 100000 end
			if st.nb.baseline.GlobalShadows == nil then const v=st.safeGet(Services.Lighting,"GlobalShadows") st.nb.baseline.GlobalShadows = v~=nil and v or true end
			if st.nb.baseline.Ambient == nil then st.nb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or Color3.fromRGB(128,128,128) end
			if not st.initNB then
				st.initNB = function()
					st.hook("nb_brightness", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
							if st.nb and st.nb.enabled then
								if st.safeGet(Services.Lighting,"Brightness") ~= st.nb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.nb.target.Brightness) end
							else
								st.nb.baseline.Brightness = st.safeGet(Services.Lighting,"Brightness") or st.nb.baseline.Brightness
							end
						end) end)
					st.hook("nb_clocktime", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "ClockTime"):Connect(function()
							if st.nb and st.nb.enabled then
								if st.safeGet(Services.Lighting,"ClockTime") ~= st.nb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.nb.target.ClockTime) end
							else
								st.nb.baseline.ClockTime = st.safeGet(Services.Lighting,"ClockTime") or st.nb.baseline.ClockTime
							end
						end) end)
					st.hook("nb_fogend", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "FogEnd"):Connect(function()
							if st.nb and st.nb.enabled then
								if st.safeGet(Services.Lighting,"FogEnd") ~= st.nb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.nb.target.FogEnd) end
							else
								st.nb.baseline.FogEnd = st.safeGet(Services.Lighting,"FogEnd") or st.nb.baseline.FogEnd
							end
						end) end)
					st.hook("nb_shadows", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "GlobalShadows"):Connect(function()
							if st.nb and st.nb.enabled then
								if st.safeGet(Services.Lighting,"GlobalShadows") ~= st.nb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.nb.target.GlobalShadows) end
							else
								const v=st.safeGet(Services.Lighting,"GlobalShadows") if v~=nil then st.nb.baseline.GlobalShadows=v end
							end
						end) end)
					st.hook("nb_ambient", function() return __lt.cm("Lighting", "GetPropertyChangedSignal", "Ambient"):Connect(function()
							if st.nb and st.nb.enabled then
								if st.safeGet(Services.Lighting,"Ambient") ~= st.nb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.nb.target.Ambient) end
							else
								st.nb.baseline.Ambient = st.safeGet(Services.Lighting,"Ambient") or st.nb.baseline.Ambient
							end
						end) end)
					st.hook("nb_loop", function() return Services.RunService.RenderStepped:Connect(function()
							if not (st.nb and st.nb.enabled) then return end
							if st.safeGet(Services.Lighting,"Brightness") ~= st.nb.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.nb.target.Brightness) end
							if st.safeGet(Services.Lighting,"ClockTime") ~= st.nb.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.nb.target.ClockTime) end
							if st.safeGet(Services.Lighting,"FogEnd") ~= st.nb.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.nb.target.FogEnd) end
							const gs = st.safeGet(Services.Lighting,"GlobalShadows")
							if gs~=nil and gs ~= st.nb.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.nb.target.GlobalShadows) end
							if st.safeGet(Services.Lighting,"Ambient") ~= st.nb.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.nb.target.Ambient) end
						end) end)
				end
			end
			if not st.applyNB then
				st.applyNB = function()
					st.safeSet(Services.Lighting,"Brightness",st.nb.target.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.nb.target.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.nb.target.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.nb.target.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.nb.target.Ambient)
				end
			end
			if not st.restoreNB then
				st.restoreNB = function()
					st.safeSet(Services.Lighting,"Brightness",st.nb.baseline.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.nb.baseline.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.nb.baseline.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.nb.baseline.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.nb.baseline.Ambient)
				end
			end
			if not st.toggleNB then
				st.toggleNB = function(on)
					st.initNB()
					st.nb.enabled = on
					if on then st.applyNB() else st.restoreNB() end
				end
			end
		end
		ensureNB()
		st.toggleNB(true)
	end,
})

cmd.register({
	name = "unloopnight",
	aliases = { "unloopn", "unln" },
	description = "No more moonlight.",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		const function ensureNB()
			st.nb = st.nb or {init=false,enabled=false,baseline={},target={Brightness=1,ClockTime=0,FogEnd=786543,GlobalShadows=false,Ambient=Color3.fromRGB(178,178,178)}}
			if not st.restoreNB then
				st.restoreNB = function()
					st.safeSet(Services.Lighting,"Brightness",st.nb.baseline.Brightness)
					st.safeSet(Services.Lighting,"ClockTime",st.nb.baseline.ClockTime)
					st.safeSet(Services.Lighting,"FogEnd",st.nb.baseline.FogEnd)
					st.safeSet(Services.Lighting,"GlobalShadows",st.nb.baseline.GlobalShadows)
					st.safeSet(Services.Lighting,"Ambient",st.nb.baseline.Ambient)
				end
			end
		end
		ensureNB()
		if st.nb and st.nb.enabled then
			st.toggleNB(false)
		end
	end,
})

NAmanage.NoEffects = {}

do
	const post = {Enabled = false}
	const atmo = {Density = 0, Haze = 0, Glare = 0}
	const fog = {FogStart = 0, FogEnd = 786543}
	NAmanage.NoEffects.Props = function(inst)
		if inst:IsA("PostEffect") then return post end
		if inst:IsA("Atmosphere") then return atmo end
		if inst == Services.Lighting then return fog end
		return nil
	end
end

NAmanage.NoEffects.Stop = function()
	const st = _na_env._LState
	const ne = st and st.ne
	if not ne or not ne.stop then return false end
	ne.stop()
	return true
end

NAmanage.StartClearLighting = function(mode)
	const light, world = Services.Lighting, Services.Workspace
	if not (light and world) then return false end
	const st = NAmanage._ensureL()
	const fogOnly = mode == "nf"
	const field = fogOnly and "nf" or "ne"
	const current = st[field]
	if current and current.enabled then
		if current.scan then current.scan() end
		return true
	end
	if fogOnly then
		NAmanage.NoEffects.Stop()
	else
		NAmanage.NoFog.Stop()
		st.cancelFor("ne")
	end
	if st.disableNM then st.disableNM() end
	const ne = {enabled = true, sticky = fogOnly, cache = {}, conns = {}, camConns = {}}
	st[field] = ne
	const function scope(inst)
		return inst == light or inst:IsDescendantOf(light)
			or (ne.camera ~= nil and inst:IsDescendantOf(ne.camera))
	end
	const function drop(inst, restore)
		const rec = ne.cache[inst]
		if not rec then return end
		ne.cache[inst] = nil
		for _, conn in rec.conns do conn:Disconnect() end
		table.clear(rec.conns)
		const keepFog = fogOnly and inst == light and ((st.fb and st.fb.enabled) or (st.nb and st.nb.enabled))
		if restore and not keepFog then
			for prop, value in rec.saved do
				if st.safeGet(inst, prop) ~= value then
					st.safeSet(inst, prop, value)
				end
			end
		end
	end
	const function watch(inst)
		if not ne.enabled or ne.cache[inst] or not scope(inst) then return end
		const props = NAmanage.NoEffects.Props(inst)
		if not props then return end
		const rec = {saved = {}, conns = {}}
		ne.cache[inst] = rec
		for prop, target in props do
			const value = st.safeGet(inst, prop)
			if value ~= nil then
				rec.saved[prop] = value
				const function enforce()
					if not ne.enabled or ne.cache[inst] ~= rec then return end
					if not scope(inst) then
						drop(inst, true)
						return
					end
					if st.safeGet(inst, prop) ~= target then
						st.safeSet(inst, prop, target)
					end
				end
				rec.conns[#rec.conns + 1] = inst:GetPropertyChangedSignal(prop):Connect(enforce)
				enforce()
			end
		end
	end
	const function removed(inst)
		if not ne.cache[inst] then return end
		task.defer(function()
			if ne.enabled and ne.cache[inst] and not scope(inst) then
				drop(inst, true)
			end
		end)
	end
	const function scan(root)
		if not root then return end
		watch(root)
		for _, inst in NAmanage.QueryDescendants(root, "PostEffect, Atmosphere") do watch(inst) end
	end
	const function camera()
		if not ne.enabled then return end
		const cam = world.CurrentCamera
		if ne.camera ~= cam then
			for _, conn in ne.camConns do conn:Disconnect() end
			table.clear(ne.camConns)
			ne.camera = cam
			for inst in ne.cache do
				if not scope(inst) then drop(inst, true) end
			end
			if cam then
				ne.camConns[1] = cam.DescendantAdded:Connect(watch)
				ne.camConns[2] = cam.DescendantRemoving:Connect(removed)
			end
		end
		scan(cam)
	end
	ne.scan = function()
		if not ne.enabled then return end
		scan(light)
		camera()
	end
	ne.stop = function()
		ne.enabled, ne.sticky = false, false
		for _, conn in ne.conns do conn:Disconnect() end
		for _, conn in ne.camConns do conn:Disconnect() end
		table.clear(ne.conns)
		table.clear(ne.camConns)
		for inst in ne.cache do drop(inst, true) end
		ne.camera, ne.scan, ne.stop = nil, nil, nil
		if st[field] == ne then st[field] = nil end
	end
	ne.conns[1] = light.DescendantAdded:Connect(watch)
	ne.conns[2] = light.DescendantRemoving:Connect(removed)
	ne.conns[3] = world:GetPropertyChangedSignal("CurrentCamera"):Connect(camera)
	ne.scan()
	return true
end

NAmanage.NoEffects.Start = function()
	return NAmanage.StartClearLighting("ne")
end

NAmanage.NoFog = {}

NAmanage.NoFog.Start = function()
	return NAmanage.StartClearLighting("nf")
end

NAmanage.NoFog.Stop = function()
	const st = _na_env._LState
	const nf = st and st.nf
	if not nf or not nf.stop then return false end
	nf.stop()
	return true
end

NAmanage.NoEffects.Clear = function()
	if not Services.Lighting then return end
	const st = NAmanage._ensureL()
	const function clear(inst)
		for prop, target in NAmanage.NoEffects.Props(inst) or {} do
			if st.safeGet(inst, prop) ~= target then
				st.safeSet(inst, prop, target)
			end
		end
	end
	for _, root in {Services.Lighting, Services.Workspace.CurrentCamera} do
		if root then
			clear(root)
			for _, inst in root:GetDescendants() do clear(inst) end
		end
	end
end

NAmanage.RegisterUnloadCleanup("noeffects_restore", function()
	NAmanage.NoEffects.Stop()
end, 120)

cmd.register({
	name = "loopnoeffect",
	aliases = { "loopnoeffects", "lnoeffect", "loopne", "lne" },
	description = "Keeps effects and fog disabled until unloopnoeffect",
	callback = function()
		NAmanage.NoEffects.Start()
	end,
})

cmd.register({
	name = "unloopnoeffect",
	aliases = { "unloopnoeffects", "unlnoeffect", "unloopne", "unlne" },
	description = "Stops disabling effects and restores their previous settings",
	callback = function()
		NAmanage.NoEffects.Stop()
	end,
})

cmd.register({
	name = "noeffect",
	aliases = { "noeffects", "cleareffects", "disableeffects" },
	description = "Disables Lighting and CurrentCamera effects and fog once",
	callback = function()
		NAmanage.NoEffects.Clear()
	end,
})

NAmanage.RegisterUnloadCleanup("nofog_restore", function()
	NAmanage.NoFog.Stop()
end, 120)

cmd.register({
	name = "loopnofog",
	aliases = { "lnofog", "lnf", "loopnf" },
	description = "Keeps fog and haze disabled, including effects added later",
	callback = function()
		NAmanage.NoFog.Start()
	end,
})

cmd.register({
	name = "unloopnofog",
	aliases = { "unlnofog", "unlnf", "unloopnf", "unnf" },
	description = "Stops clearing fog and restores the previous settings",
	callback = function()
		NAmanage.NoFog.Stop()
	end,
})

cmd.register({
	name = "nofog",
	description = "Removes all fog from the game",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		const function disableEffect(inst)
			if inst and inst:IsA("PostEffect") then st.safeSet(inst,"Enabled",false) end
			if inst and inst:IsA("Atmosphere") then
				if st.safeGet(inst,"Density")~=nil then st.safeSet(inst,"Density",0) end
				if st.safeGet(inst,"Haze")~=nil then st.safeSet(inst,"Haze",0) end
				if st.safeGet(inst,"Glare")~=nil then st.safeSet(inst,"Glare",0) end
			end
		end
		st.safeSet(Services.Lighting,"FogEnd",786543)
		if st.safeGet(Services.Lighting,"FogStart")~=nil then st.safeSet(Services.Lighting,"FogStart",0) end
		for _,v in NAmanage.QueryDescendants(Services.Lighting, "Instance") do disableEffect(v) end
	end,
})

cmd.register({
	name = "nightmare",
	aliases = { "nm" },
	description = "Make it dark and spooky",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		if not st.disableNM then
			const prevCancel = st.cancelFor
			st.disableNM = function()
				NAlib.disconnect("nm_brightness")
				NAlib.disconnect("nm_clocktime")
				NAlib.disconnect("nm_fogstart")
				NAlib.disconnect("nm_fogend")
				NAlib.disconnect("nm_shadows")
				NAlib.disconnect("nm_ambient")
				NAlib.disconnect("nm_loop")
				if st.nm and st.nm.enabled then
					if st.restoreNM then st.restoreNM() end
					st.nm.enabled = false
				end
			end
			st.cancelFor = function(mode)
				if prevCancel then prevCancel(mode) end
				if mode=="nm" then
					st.disableTimeLoops()
					if st.disableNB then st.disableNB() end
					st.disableFB()
					st.disableNF(true)
					st.disableNM()
				end
			end
		end
		st.cancelFor("nm")
		st.nm = st.nm or {enabled=false,baseline={},target={Brightness=0.4,ClockTime=0,FogStart=0,FogEnd=28,GlobalShadows=true,Ambient=Color3.fromRGB(50,50,65)},effects={}}
		const function ensureEffect(className, key)
			const name = "NA_nm_"..key
			local inst = __lt.cm("Lighting", "FindFirstChild", name)
			if not inst then inst = InstanceNew(className); inst.Name = name; inst.Parent = Services.Lighting end
			st.nm.effects[key] = inst
			return inst
		end
		if not st.captureNM then
			st.captureNM = function()
				st.nm.baseline = {
					Brightness = st.safeGet(Services.Lighting,"Brightness") or 2,
					ClockTime = st.safeGet(Services.Lighting,"ClockTime") or 12,
					FogStart = st.safeGet(Services.Lighting,"FogStart"),
					FogEnd = st.safeGet(Services.Lighting,"FogEnd") or 100000,
					GlobalShadows = st.safeGet(Services.Lighting,"GlobalShadows"),
					Ambient = st.safeGet(Services.Lighting,"Ambient") or Color3.fromRGB(128,128,128)
				}
			end
		end
		if not st.applyNM then
			st.applyNM = function()
				st.captureNM()
				st.safeSet(Services.Lighting,"Brightness",st.nm.target.Brightness)
				st.safeSet(Services.Lighting,"ClockTime",st.nm.target.ClockTime)
				if st.safeGet(Services.Lighting,"FogStart")~=nil then st.safeSet(Services.Lighting,"FogStart",st.nm.target.FogStart) end
				st.safeSet(Services.Lighting,"FogEnd",st.nm.target.FogEnd)
				const gs = st.safeGet(Services.Lighting,"GlobalShadows"); if gs~=nil then st.safeSet(Services.Lighting,"GlobalShadows",st.nm.target.GlobalShadows) end
				st.safeSet(Services.Lighting,"Ambient",st.nm.target.Ambient)
				const cc = ensureEffect("ColorCorrectionEffect","cc")
				st.safeSet(cc,"Enabled",true)
				st.safeSet(cc,"Brightness",-0.05)
				st.safeSet(cc,"Contrast",0.2)
				st.safeSet(cc,"Saturation",-0.25)
				st.safeSet(cc,"TintColor",Color3.fromRGB(180,170,255))
				const bloom = ensureEffect("BloomEffect","bloom")
				st.safeSet(bloom,"Enabled",true)
				st.safeSet(bloom,"Intensity",0.15)
				st.safeSet(bloom,"Size",20)
				const dof = ensureEffect("DepthOfFieldEffect","dof")
				st.safeSet(dof,"Enabled",true)
				st.safeSet(dof,"NearIntensity",0.15)
				st.safeSet(dof,"FarIntensity",0.6)
				st.safeSet(dof,"FocusDistance",25)
				st.safeSet(dof,"InFocusRadius",14)
				const blur = ensureEffect("BlurEffect","blur")
				st.safeSet(blur,"Enabled",true)
				st.safeSet(blur,"Size",1)
			end
		end
		if not st.restoreNM then
			st.restoreNM = function()
				st.safeSet(Services.Lighting,"Brightness",st.nm.baseline.Brightness)
				st.safeSet(Services.Lighting,"ClockTime",st.nm.baseline.ClockTime)
				if st.nm.baseline.FogStart~=nil then st.safeSet(Services.Lighting,"FogStart",st.nm.baseline.FogStart) end
				st.safeSet(Services.Lighting,"FogEnd",st.nm.baseline.FogEnd)
				if st.nm.baseline.GlobalShadows~=nil then st.safeSet(Services.Lighting,"GlobalShadows",st.nm.baseline.GlobalShadows) end
				st.safeSet(Services.Lighting,"Ambient",st.nm.baseline.Ambient)
				for _,inst in st.nm.effects do if inst and inst.Parent then inst:Destroy() end end
				st.nm.effects = {}
			end
		end
		const function rehookNM()
			NAlib.disconnect("nm_brightness")
			NAlib.disconnect("nm_clocktime")
			NAlib.disconnect("nm_fogstart")
			NAlib.disconnect("nm_fogend")
			NAlib.disconnect("nm_shadows")
			NAlib.disconnect("nm_ambient")
			NAlib.disconnect("nm_loop")
			NAlib.connect("nm_brightness", __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
				if st.nm and st.nm.enabled and st.safeGet(Services.Lighting,"Brightness") ~= st.nm.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.nm.target.Brightness) end
			end))
			NAlib.connect("nm_clocktime", __lt.cm("Lighting", "GetPropertyChangedSignal", "ClockTime"):Connect(function()
				if st.nm and st.nm.enabled and st.safeGet(Services.Lighting,"ClockTime") ~= st.nm.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.nm.target.ClockTime) end
			end))
			NAlib.connect("nm_fogstart", __lt.cm("Lighting", "GetPropertyChangedSignal", "FogStart"):Connect(function()
				if st.nm and st.nm.enabled then const fs = st.safeGet(Services.Lighting,"FogStart"); if fs==nil or fs ~= st.nm.target.FogStart then st.safeSet(Services.Lighting,"FogStart",st.nm.target.FogStart) end end
			end))
			NAlib.connect("nm_fogend", __lt.cm("Lighting", "GetPropertyChangedSignal", "FogEnd"):Connect(function()
				if st.nm and st.nm.enabled and st.safeGet(Services.Lighting,"FogEnd") ~= st.nm.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.nm.target.FogEnd) end
			end))
			NAlib.connect("nm_shadows", __lt.cm("Lighting", "GetPropertyChangedSignal", "GlobalShadows"):Connect(function()
				if st.nm and st.nm.enabled then const gs = st.safeGet(Services.Lighting,"GlobalShadows"); if gs==nil or gs ~= st.nm.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.nm.target.GlobalShadows) end end
			end))
			NAlib.connect("nm_ambient", __lt.cm("Lighting", "GetPropertyChangedSignal", "Ambient"):Connect(function()
				if st.nm and st.nm.enabled and st.safeGet(Services.Lighting,"Ambient") ~= st.nm.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.nm.target.Ambient) end
			end))
			NAlib.connect("nm_loop", Services.RunService.RenderStepped:Connect(function()
				if not (st.nm and st.nm.enabled) then return end
				if st.safeGet(Services.Lighting,"Brightness") ~= st.nm.target.Brightness then st.safeSet(Services.Lighting,"Brightness",st.nm.target.Brightness) end
				if st.safeGet(Services.Lighting,"ClockTime") ~= st.nm.target.ClockTime then st.safeSet(Services.Lighting,"ClockTime",st.nm.target.ClockTime) end
				const fs = st.safeGet(Services.Lighting,"FogStart"); if fs==nil or fs ~= st.nm.target.FogStart then st.safeSet(Services.Lighting,"FogStart",st.nm.target.FogStart) end
				if st.safeGet(Services.Lighting,"FogEnd") ~= st.nm.target.FogEnd then st.safeSet(Services.Lighting,"FogEnd",st.nm.target.FogEnd) end
				const gs = st.safeGet(Services.Lighting,"GlobalShadows"); if gs==nil or gs ~= st.nm.target.GlobalShadows then st.safeSet(Services.Lighting,"GlobalShadows",st.nm.target.GlobalShadows) end
				if st.safeGet(Services.Lighting,"Ambient") ~= st.nm.target.Ambient then st.safeSet(Services.Lighting,"Ambient",st.nm.target.Ambient) end
				ensureEffect("ColorCorrectionEffect","cc")
				ensureEffect("BloomEffect","bloom")
				ensureEffect("DepthOfFieldEffect","dof")
				ensureEffect("BlurEffect","blur")
				const cc = st.nm.effects.cc
				if cc then
					if st.safeGet(cc,"Enabled") ~= true then st.safeSet(cc,"Enabled",true) end
					if st.safeGet(cc,"Brightness") ~= -0.05 then st.safeSet(cc,"Brightness",-0.05) end
					if st.safeGet(cc,"Contrast") ~= 0.2 then st.safeSet(cc,"Contrast",0.2) end
					if st.safeGet(cc,"Saturation") ~= -0.25 then st.safeSet(cc,"Saturation",-0.25) end
					if st.safeGet(cc,"TintColor") ~= Color3.fromRGB(180,170,255) then st.safeSet(cc,"TintColor",Color3.fromRGB(180,170,255)) end
				end
				const bloom = st.nm.effects.bloom
				if bloom then
					if st.safeGet(bloom,"Enabled") ~= true then st.safeSet(bloom,"Enabled",true) end
					if st.safeGet(bloom,"Intensity") ~= 0.15 then st.safeSet(bloom,"Intensity",0.15) end
					if st.safeGet(bloom,"Size") ~= 20 then st.safeSet(bloom,"Size",20) end
				end
				const dof = st.nm.effects.dof
				if dof then
					if st.safeGet(dof,"Enabled") ~= true then st.safeSet(dof,"Enabled",true) end
					if st.safeGet(dof,"NearIntensity") ~= 0.15 then st.safeSet(dof,"NearIntensity",0.15) end
					if st.safeGet(dof,"FarIntensity") ~= 0.6 then st.safeSet(dof,"FarIntensity",0.6) end
					if st.safeGet(dof,"FocusDistance") ~= 25 then st.safeSet(dof,"FocusDistance",25) end
					if st.safeGet(dof,"InFocusRadius") ~= 14 then st.safeSet(dof,"InFocusRadius",14) end
				end
				const blur = st.nm.effects.blur
				if blur then
					if st.safeGet(blur,"Enabled") ~= true then st.safeSet(blur,"Enabled",true) end
					if st.safeGet(blur,"Size") ~= 1 then st.safeSet(blur,"Size",1) end
				end
			end))
		end
		st.nm.enabled = true
		st.applyNM()
		rehookNM()
	end,
})

cmd.register({
	name = "unnightmare",
	aliases = { "unnm" },
	description = "Disable nightmare mode",
	usage = "unnightmare (unnm)",
	callback = function()
		if not Services.Lighting then return end
		const st = NAmanage._ensureL()
		if st.disableNM then st.disableNM() end
	end,
})

cmd.register({
	name = "brightness",
	description = "Changes the brightness lighting property",
	usage = "brightness <number>",
	requiresArguments = true,
	callback = function(num)
		loopBrightnessValue = tonumber(num)
		Services.Lighting.Brightness = loopBrightnessValue
	end,
})

cmd.register({
	name = "loopbrightness",
	aliases = { "loopbri", "loopb" },
	description = "Lock the brightness lighting property",
	usage = "loopbrightness (loopbri,loopb)",
	requiresArguments = true,
	callback = function(num)
		loopBrightnessValue = tonumber(num)
		NAlib.disconnect("loopbrightness")
		Services.Lighting.Brightness = loopBrightnessValue
		NAlib.connect("loopbrightness", __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
			if Services.Lighting.Brightness ~= loopBrightnessValue then
				Services.Lighting.Brightness = loopBrightnessValue
			end
		end))
	end,
})

cmd.register({
	name = "unloopbrightness",
	aliases = { "unloopbri", "unloopb" },
	description = "Stop locking brightness",
	usage = "unloopbrightness (unloopbri,unloopb)",
	callback = function()
		NAlib.disconnect("loopbrightness")
	end,
})

cmd.register({
	name = "globalshadows",
	aliases = { "gshadows" },
	description = "Enables global shadows",
	callback = function()
		Services.Lighting.GlobalShadows=true
	end,
})

cmd.register({
	name = "unglobalshadows",
	aliases = { "nogshadows", "ungshadows", "noglobalshadows" },
	description = "Disables global shadows",
	usage = "unglobalshadows (nogshadows,ungshadows,noglobalshadows)",
	callback = function()
		Services.Lighting.GlobalShadows=false
	end,
})

cmd.register({
	name = "gamma",
	aliases = { "exposure" },
	description = "gamma vision (real)",
	usage = "gamma (exposure)",
	requiresArguments = true,
	callback = function(num)
		expose = tonumber(num) or 0
		Services.Lighting.ExposureCompensation = expose
	end,
})

cmd.register({
	name = "loopgamma",
	aliases = { "loopexposure" },
	description = "loop gamma vision (mega real)",
	usage = "loopgamma (loopexposure)",
	requiresArguments = true,
	callback = function(num)
		expose = tonumber(num) or 0
		NAlib.disconnect("loopgamma")
		Services.Lighting.ExposureCompensation = expose
		NAlib.connect("loopgamma", __lt.cm("Lighting", "GetPropertyChangedSignal", "ExposureCompensation"):Connect(function()
			if Services.Lighting.ExposureCompensation ~= expose then
				Services.Lighting.ExposureCompensation = expose
			end
		end))
	end,
})

cmd.register({
	name = "unloopgamma",
	aliases = { "unlgamma", "unloopexposure", "unlexposure" },
	description = "stop gamma vision (real)",
	usage = "unloopgamma (unlgamma, unloopexposure, unlexposure)",
	callback = function()
		NAlib.disconnect("loopgamma")
	end,
})

cmd.register({
	name = "firstp",
	aliases = { "1stp", "firstperson", "fp" },
	description = "Makes you go in first person mode",
	usage = "firstperson (1stp,firstp,fp)",
	callback = function()
		Player.CameraMode="LockFirstPerson"
	end,
})

cmd.register({
	name = "thirdp",
	aliases = { "3rdp", "thirdperson" },
	description = "Makes you go in third person mode",
	usage = "thirdperson (3rdp,thirdp)",
	callback = function()
		Player.CameraMaxZoomDistance=math.huge
		Player.CameraMode="Classic"
	end,
})

NAStuff.loopZoomState = NAStuff.loopZoomState or {}
NAStuff.loopZoomState.maxApply = false
NAStuff.loopZoomState.minApply = false

originalIO.applyLoopMaxZoom=function()
	const z = NAStuff.loopZoomState
	if not z or z.max == nil or z.maxApply then return true end
	const p = Services.Players.LocalPlayer
	if not p then return false end
	if p.CameraMaxZoomDistance ~= z.max then
		z.maxApply = true
		local ok, err = pcall(function()
			p.CameraMaxZoomDistance = z.max
		end)
		z.maxApply = false
		if not ok then
			z.max = nil
			NAlib.disconnect("loopmaxzoom")
			DoNotif("Max zoom loop failed: "..tostring(err),3)
			return false
		end
	end
	return true
end

originalIO.applyLoopMinZoom=function()
	const z = NAStuff.loopZoomState
	if not z or z.min == nil or z.minApply then return true end
	const p = Services.Players.LocalPlayer
	if not p then return false end
	if p.CameraMinZoomDistance ~= z.min then
		z.minApply = true
		local ok, err = pcall(function()
			p.CameraMinZoomDistance = z.min
		end)
		z.minApply = false
		if not ok then
			z.min = nil
			NAlib.disconnect("loopminzoom")
			DoNotif("Min zoom loop failed: "..tostring(err),3)
			return false
		end
	end
	return true
end

originalIO.startLoopMaxZoom=function(num)
	NAStuff.loopZoomState = NAStuff.loopZoomState or {}
	NAStuff.loopZoomState.max = num
	NAStuff.loopZoomState.maxApply = false
	NAlib.disconnect("loopmaxzoom")
	const p = Services.Players.LocalPlayer
	if p then
		if not originalIO.applyLoopMaxZoom() then return end
		if NAStuff.loopZoomState.max ~= nil then
			NAlib.connect("loopmaxzoom", p:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(originalIO.applyLoopMaxZoom))
		end
	end
	DoNotif("Max zoom loop set to "..tostring(num),2)
end

originalIO.startLoopMinZoom=function(num)
	NAStuff.loopZoomState = NAStuff.loopZoomState or {}
	NAStuff.loopZoomState.min = num
	NAStuff.loopZoomState.minApply = false
	NAlib.disconnect("loopminzoom")
	const p = Services.Players.LocalPlayer
	if p then
		if not originalIO.applyLoopMinZoom() then return end
		if NAStuff.loopZoomState.min ~= nil then
			NAlib.connect("loopminzoom", p:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(originalIO.applyLoopMinZoom))
		end
	end
	DoNotif("Min zoom loop set to "..tostring(num),2)
end

originalIO.stopLoopMaxZoom=function()
	if NAStuff.loopZoomState then
		NAStuff.loopZoomState.max = nil
		NAStuff.loopZoomState.maxApply = false
	end
	NAlib.disconnect("loopmaxzoom")
end

originalIO.stopLoopMinZoom=function()
	if NAStuff.loopZoomState then
		NAStuff.loopZoomState.min = nil
		NAStuff.loopZoomState.minApply = false
	end
	NAlib.disconnect("loopminzoom")
end

cmd.register({
	name = "maxzoom",
	description = "Set your maximum camera distance",
	usage = "maxzoom <amount>",
	requiresArguments = true,
	callback = function(num)
		const num=tonumber(num) or 128
		Services.Players.LocalPlayer.CameraMaxZoomDistance=num
	end,
})

cmd.register({
	name = "minzoom",
	description = "Set your minimum camera distance",
	usage = "minzoom <amount>",
	requiresArguments = true,
	callback = function(...)
		const args={...}
		local num=args[1]

		if num==nil then
			num=0
		else
			num=tonumber(num)
		end
		Services.Players.LocalPlayer.CameraMinZoomDistance=num
	end,
})

cmd.register({
	name = "loopmaxzoom",
	aliases = { "lmaxzoom", "lmzoom", "lmz", "forcemaxzoom", "fmaxzoom" },
	description = "Loop your maximum camera distance and restore it when changed",
	usage = "loopmaxzoom <amount> (lmaxzoom,lmzoom,lmz,forcemaxzoom,fmaxzoom)",
	requiresArguments = true,
	callback = function(num)
		const num=tonumber(num) or 128
		originalIO.startLoopMaxZoom(num)
	end,
})

cmd.register({
	name = "unloopmaxzoom",
	aliases = { "unlmaxzoom", "unlmzoom", "unlmz", "unforcemaxzoom", "unfmaxzoom" },
	description = "Stop looping your maximum camera distance",
	usage = "unloopmaxzoom (unlmaxzoom,unlmzoom,unlmz,unforcemaxzoom,unfmaxzoom)",
	callback = function()
		if NAStuff.loopZoomState and NAStuff.loopZoomState.max ~= nil then
			originalIO.stopLoopMaxZoom()
			DoNotif("Max zoom loop disabled",2)
		else
			DoNotif("Max zoom loop is already off",2)
		end
	end,
})

cmd.register({
	name = "loopminzoom",
	aliases = { "lminzoom", "lnzoom", "lnz", "forceminzoom", "fminzoom" },
	description = "Loop your minimum camera distance and restore it when changed",
	usage = "loopminzoom <amount> (lminzoom,lnzoom,lnz,forceminzoom,fminzoom)",
	requiresArguments = true,
	callback = function(...)
		const args={...}
		local num=args[1]

		if num==nil then
			num=0
		else
			num=tonumber(num) or 0
		end
		originalIO.startLoopMinZoom(num)
	end,
})

cmd.register({
	name = "unloopminzoom",
	aliases = { "unlminzoom", "unlnzoom", "unlnz", "unforceminzoom", "unfminzoom" },
	description = "Stop looping your minimum camera distance",
	usage = "unloopminzoom (unlminzoom,unlnzoom,unlnz,unforceminzoom,unfminzoom)",
	callback = function()
		if NAStuff.loopZoomState and NAStuff.loopZoomState.min ~= nil then
			originalIO.stopLoopMinZoom()
			DoNotif("Min zoom loop disabled",2)
		else
			DoNotif("Min zoom loop is already off",2)
		end
	end,
})

cmd.register({
	name = "cameranoclip",
	aliases = { "camnoclip", "cnoclip", "nccam" },
	description = "Makes your camera clip through walls",
	usage = "cameranoclip (camnoclip,cnoclip,nccam)",
	callback = function()
		const player = Services.Players.LocalPlayer
		const camera = Services.Workspace.CurrentCamera

		const SetConstant = (debug and debug.setconstant) or setconstant
		const GetConstants = (debug and debug.getconstants) or getconstants
		const HasAdvancedAccess = (getgc and SetConstant and GetConstants)

		const function useAdvancedMode()
			if not HasAdvancedAccess then return end
			const PlayerModule = player:FindFirstChild("PlayerScripts") and player.PlayerScripts:FindFirstChild("PlayerModule")
			const Popper = PlayerModule and PlayerModule:FindFirstChild("CameraModule") and PlayerModule.CameraModule:FindFirstChild("ZoomController") and PlayerModule.CameraModule.ZoomController:FindFirstChild("Popper")

			if Popper then
				for i, v in getgc() do
					if type(v) == "function" and getfenv(v).script == Popper then
						for i2, v2 in GetConstants(v) do
							if tonumber(v2) == 0.25 then
								SetConstant(v, i2, 0)
							elseif tonumber(v2) == 0 then
								SetConstant(v, i2, 0.25)
							end
						end
					end
				end
			end
		end

		const function useInvisCamMode()
			if NAlib.isConnected("ilovesolara") then
				NAlib.disconnect("ilovesolara")
				player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
				return
			end
			NAlib.connect("ilovesolara", player:GetPropertyChangedSignal("DevCameraOcclusionMode"):Connect(function()
				if player.DevCameraOcclusionMode ~= Enum.DevCameraOcclusionMode.Invisicam then
					player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
				end
			end))
			player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
		end

		const currentMode = NAStuff.cameranoclipMode
		if currentMode == "advanced" then
			useAdvancedMode()
			NAStuff.cameranoclipMode = nil
			return
		elseif currentMode == "invis" then
			useInvisCamMode()
			NAStuff.cameranoclipMode = nil
			return
		elseif NAlib.isConnected("ilovesolara") then
			useInvisCamMode()
			NAStuff.cameranoclipMode = nil
			return
		end

		if not HasAdvancedAccess then
			useInvisCamMode()
			NAStuff.cameranoclipMode = "invis"
			return
		end

		const show = Window or DoWindow
		const buttons = {
			{
				Text = "Invisicam (DevCameraOcclusionMode.Invisicam)",
				Callback = function()
					useInvisCamMode()
					NAStuff.cameranoclipMode = "invis"
				end
			},
			{
				Text = "Current method (Popper getgc tweak)",
				Callback = function()
					useAdvancedMode()
					NAStuff.cameranoclipMode = "advanced"
				end
			},
		}

		if type(show) == "function" then
			show({
				Title = "Camera noclip mode",
				Description = "Choose how cameranoclip should behave.",
				Buttons = buttons
			})
		else
			useAdvancedMode()
			NAStuff.cameranoclipMode = "advanced"
		end
	end,
})

cmd.register({
	name = "uncameranoclip",
	aliases = { "uncamnoclip", "uncnoclip", "unnccam" },
	description = "Restores normal camera",
	usage = "uncameranoclip (uncamnoclip,uncnoclip,unnccam)",
	callback = function()
		const player = Services.Players.LocalPlayer
		const camera = Services.Workspace.CurrentCamera

		const SetConstant = (debug and debug.setconstant) or setconstant
		const GetConstants = (debug and debug.getconstants) or getconstants
		const HasAdvancedAccess = (getgc and SetConstant and GetConstants)

		const mode = NAStuff.cameranoclipMode
		NAStuff.cameranoclipMode = nil

		if mode == "advanced" and HasAdvancedAccess then
			const PlayerModule = player:FindFirstChild("PlayerScripts") and player.PlayerScripts:FindFirstChild("PlayerModule")
			const Popper = PlayerModule and PlayerModule:FindFirstChild("CameraModule") and PlayerModule.CameraModule:FindFirstChild("ZoomController") and PlayerModule.CameraModule.ZoomController:FindFirstChild("Popper")

			if Popper then
				for i, v in getgc() do
					if type(v) == "function" and getfenv(v).script == Popper then
						for i2, v2 in GetConstants(v) do
							if tonumber(v2) == 0.25 then
								SetConstant(v, i2, 0)
							elseif tonumber(v2) == 0 then
								SetConstant(v, i2, 0.25)
							end
						end
					end
				end
			end
		end

		if NAlib.isConnected("ilovesolara") then
			NAlib.disconnect("ilovesolara")
		end

		if player and player.DevCameraOcclusionMode then
			player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
		end
	end,
})

cmd.register({
	name = "oganims",
	description = "Old animations from 2007",
	callback = function()
		Wait();
		DebugNotif("OG animations set")
		NAmanage.RunURL(('https://pastebin.com/raw/6GNkQUu6'),true)
	end,
})

cmd.register({
	name = "fakechat",
	description = "Fake a chat gui",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.github.io/Nameless-Admin/fake%20chatte")
	end,
})

NAmanage.GetArceusFPS = function()
	const cached = type(shared) == "table" and rawget(shared, "__lt_arceus_fps")
	if type(cached) == "table" and type(cached.set) == "function" then return cached end
	const ok, src = NAmanage.HttpGet("https://ltseverydayyou.github.io/uuuuuuu/ArceusFPS.luau", { timeout = 5 })
	if not ok then return nil end
	const compiled, fn = pcall(NAmanage.RawCompile, src, "@ArceusFPS.luau")
	if not compiled or type(fn) ~= "function" then return nil end
	const loaded, ctl = pcall(fn)
	if loaded and type(ctl) == "table" and type(ctl.set) == "function" then return ctl end
end

NAmanage.RegisterUnloadCleanup("fps_cap", function()
	NAStuff.fpsReq = (NAStuff.fpsReq or 0) + 1
	const ctl = NAStuff.fpsCtl
	NAStuff.fpsCtl = nil
	if ctl then ctl.set("NA", nil) end
end)

cmd.register({
	name = "fpscap",
	aliases = { "fpslimit" },
	description = "Set the FPS cap. Use 0 for unlimited",
	usage = "fpscap <number>",
	requiresArguments = true,
	callback = function(arg)
		const cap = tonumber(arg)
		if not cap or cap ~= cap or math.abs(cap) == math.huge then
			return DoNotif("Enter a valid FPS cap.", 3)
		end
		if type(setfpscap) ~= "function" then
			return DoNotif("FPS control is unavailable in this executor.", 3)
		end
		const limit = cap == 0 and 0 or math.clamp(math.floor(cap + 0.5), 1, 999)
		const req = (NAStuff.fpsReq or 0) + 1
		NAStuff.fpsReq = req
		const id = identifyexecutor or getexecutorname
		local okID, name = false, nil
		if type(id) == "function" then okID, name = pcall(id) end
		const v5 = okID and Lower(tostring(name)) == "arceus x v5"
		if v5 then
			const ctl = NAStuff.fpsCtl or NAmanage.GetArceusFPS()
			if NAStuff.fpsReq ~= req then return end
			if ctl then
				const ok, err = ctl.set("NA", limit)
				if ok then NAStuff.fpsCtl = ctl else DoNotif(tostring(err), 3) end
				return
			end
		end
		const ok, err = pcall(setfpscap, limit)
		if not ok then DoNotif(tostring(err), 3)
		elseif v5 then DoNotif("FPS cap applied once. Arceus V5 FPS control could not load.", 4) end
	end,
})

cmd.register({
	name = "unfpscap",
	aliases = { "unfpslimit" },
	description = "Release Nameless Admin's FPS override on Arceus V5",
	callback = function()
		NAStuff.fpsReq = (NAStuff.fpsReq or 0) + 1
		const ctl = NAStuff.fpsCtl
		NAStuff.fpsCtl = nil
		if not ctl then return DoNotif("No Arceus V5 FPS override is active.", 3) end
		const ok, err = ctl.set("NA", nil)
		if not ok then DoNotif(tostring(err), 3) end
	end,
})

cmd.register({
	name = "toolinvisible",
	aliases = { "tinvis" },
	description = "Be invisible while still being able to use tools",
	usage = "toolinvisible (tinvis)",
	callback = function()
		const offset = 1100
		invisible = false
		const grips = {}
		local heldTool
		local gripChanged
		local handle
		local weld
		HH = getHum().HipHeight

		function setDisplayDistance(distance)
			for _, player in __lt.cm("Players", "GetPlayers") do
				if getPlrChar(player) and getPlrHum(player) then
					getPlrHum(player).NameDisplayDistance = distance
					getPlrHum(player).HealthDisplayDistance = distance
				end
			end
		end

		const tool = InstanceNew("Tool", Services.Players.LocalPlayer.Backpack)
		tool.Name = "Turn Invisible"
		tool.RequiresHandle = false
		tool.CanBeDropped = false

		tool.Equipped:Connect(function()
			Wait()
			if not invisible then
				invisible = true
				tool.Name = "Visible Enabled"

				if handle then
					handle:Destroy()
				end
				if weld then
					weld:Destroy()
				end

				handle = InstanceNew("Part", Services.Workspace)
				handle.Name = "Handle"
				handle.Transparency = 1
				handle.CanCollide = false
				handle.Size = Vector3.new(2, 1, 1)

				weld = InstanceNew("Weld", handle)
				weld.Part0 = handle
				weld.Part1 = getRoot(getChar())
				weld.C0 = CFrame.new(0, offset - 1.5, 0)

				setDisplayDistance(offset + 100)
				Services.Workspace.CurrentCamera.CameraSubject = handle
				getRoot(getChar()).CFrame = getRoot(getChar()).CFrame * CFrame.new(0, offset, 0)
				getHum().HipHeight = offset
				getHum():ChangeState(11)

				for _, child in Services.Players.LocalPlayer.Backpack:GetChildren() do
					if child:IsA("Tool") and child ~= tool then
						grips[child] = child.Grip
					end
				end
				if getHum() then
					getHum():SetStateEnabled("Seated", false)
					getHum().Sit = true
				end
			else
				invisible = false
				tool.Name = "Visible Disabled"

				if handle then
					handle:Destroy()
				end
				if weld then
					weld:Destroy()
				end

				for _, child in getChar():GetChildren() do
					if child:IsA("Tool") then
						child.Parent = Services.Players.LocalPlayer.Backpack
					end
				end

				for tool, grip in grips do
					if tool then
						tool.Grip = grip
					end
				end

				heldTool = nil
				setDisplayDistance(100)
				Services.Workspace.CurrentCamera.CameraSubject = getHum()
				getRoot(getChar()).CFrame = getRoot(getChar()).CFrame * CFrame.new(0, -offset, 0)
				getHum().HipHeight = HH

				if getHum() then
					getHum():SetStateEnabled("Seated", true)
					getHum().Sit = false
				end
			end

			tool.Parent = Services.Players.LocalPlayer.Backpack
		end)

		NAmanage.childAdd(getChar(), function(child)
			Wait()
			if invisible and child:IsA("Tool") and child ~= heldTool and child ~= tool then
				heldTool = child
				local lastGrip = heldTool.Grip

				if not grips[heldTool] then
					grips[heldTool] = lastGrip
				end

				for _, track in getHum():GetPlayingAnimationTracks() do
					track:Stop()
				end

				getChar().Animate.Disabled = true
				heldTool.Grip = heldTool.Grip * (CFrame.new(0, offset - 1.5, 1.5) * CFrame.Angles(math.rad(-90), 0, 0))
				heldTool.Parent = Services.Players.LocalPlayer.Backpack
				heldTool.Parent = getChar()

				if gripChanged then
					gripChanged:Disconnect()
				end

				gripChanged = heldTool:GetPropertyChangedSignal("Grip"):Connect(function()
					Wait()
					if not invisible then
						gripChanged:Disconnect()
					end

					if heldTool.Grip ~= lastGrip then
						lastGrip = heldTool.Grip * (CFrame.new(0, offset - 1.5, 1.5) * CFrame.Angles(math.rad(-90), 0, 0))
						heldTool.Grip = lastGrip
						heldTool.Parent = Services.Players.LocalPlayer.Backpack
						heldTool.Parent = getChar()
					end
				end)
			end
		end, function(child)
			return child and child:IsA("Tool")
		end)
	end,
})

invisBtnlol = nil
invisKeybindConnection = nil
IsInvis = false
InvisibleCharacter = nil
OriginalPosition = nil
InvisBindLol = Enum.KeyCode.E

cmd.register({
	name = "invisible",
	aliases = { "invis" },
	description = "Sets invisibility to scare people or something",
	usage = "invisible (invis)",
	callback = function()
		if invisKeybindConnection then
			DebugNotif("Invisibility is already loaded!")
			return
		end

		const Character = Services.Players.LocalPlayer.Character or Services.Players.LocalPlayer.CharacterAdded:Wait()
		Character.Archivable = true
		OriginalPosition = getRoot(Character).CFrame

		const function TurnVisible()
			if not IsInvis then return end
			IsInvis = false
			OriginalPosition = getRoot(InvisibleCharacter).CFrame
			if InvisibleCharacter then
				InvisibleCharacter:Destroy()
				InvisibleCharacter = nil
			end
			Services.Players.LocalPlayer.Character = Character
			Character.Parent = Services.Workspace
			Services.RunService.Heartbeat:Wait()
			const root = getRoot(Character)
			if root then
				NAmanage.UG_setRootCFrame(root, OriginalPosition)
			end
			DebugNotif("Invisibility turned off.")
			__lt.cm("StarterGui", "SetCore", "ResetButtonCallback", true)
		end

		const function ToggleInvisibility()
			if not IsInvis then
				IsInvis = true
				InvisibleCharacter = Character:Clone()
				InvisibleCharacter.Parent = Services.Workspace
				for _, v in InvisibleCharacter:QueryDescendants("BasePart") do
					v.Transparency = v.Name:lower() == "humanoidrootpart" and 1 or 0.5
				end
				const root = getRoot(Character)
				if root then
					OriginalPosition = root.CFrame
					NAmanage.UG_setRootCFrame(root, CFrame.new(0, math.pi * 1000000, 0))
				end
				Wait(0.1)
				Character.Parent = Services.ReplicatedStorage
				const invisRoot = getRoot(InvisibleCharacter)
				if invisRoot then
					invisRoot.CFrame = OriginalPosition
				end
				Services.Players.LocalPlayer.Character = InvisibleCharacter
				Services.Workspace.CurrentCamera.CameraSubject = getPlrHum(InvisibleCharacter)
				DebugNotif("You are now invisible.")
				__lt.cm("StarterGui", "SetCore", "ResetButtonCallback", false)
			else
				TurnVisible()
			end
		end

		if invisKeybindConnection then
			invisKeybindConnection:Disconnect()
			invisKeybindConnection = nil
		end

		invisKeybindConnection = Services.UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == InvisBindLol and not gameProcessed then
				ToggleInvisibility()
			end
		end)

		const humanoid = getPlrHum(Character)
		if humanoid then
			NAmanage.ConnectHumanoidDeath(humanoid, function()
				cmd.run({"vis"})
			end)
		end

		if IsOnMobile then
			if invisBtnlol then invisBtnlol:Destroy() invisBtnlol = nil end
			invisBtnlol = InstanceNew("ScreenGui")
			const TextButton = InstanceNew("TextButton")
			const UICorner = InstanceNew("UICorner")
			UICorner.CornerRadius = UDim.new(0, 6)
			const UIAspectRatioConstraint = InstanceNew("UIAspectRatioConstraint")
			NAgui.NaProtectUI(invisBtnlol)
			invisBtnlol.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			TextButton.Parent = invisBtnlol
			TextButton.BackgroundColor3 = Color3.fromRGB(12, 4, 20)
			TextButton.BackgroundTransparency = 0.14
			TextButton.Position = UDim2.new(0.9, 0, 0.8, 0)
			TextButton.Size = UDim2.new(0.1, 0, 0.1, 0)
			TextButton.Font = Enum.Font.SourceSansBold
			TextButton.Text = "Invisible"
			TextButton.TextColor3 = Color3.new(1, 1, 1)
			TextButton.TextSize = 15
			TextButton.TextWrapped = true
			TextButton.TextScaled = true
			TextButton.Active = true
			UICorner.Parent = TextButton
			UIAspectRatioConstraint.Parent = TextButton
			UIAspectRatioConstraint.AspectRatio = 1
			NAgui.draggerV2(TextButton)
			MouseButtonFix(TextButton, function()
				ToggleInvisibility()
				TextButton.Text = IsInvis and "Visible" or "Invisible"
			end)
		end

		Wait()
		DebugNotif("Invisible loaded. Press "..InvisBindLol.Name.." or use the mobile button",2.5)
	end,
})

cmd.register({
	name = "visible",
	aliases = { "vis" },
	description = "turn visible",
	callback = function()
		if invisKeybindConnection then
			invisKeybindConnection:Disconnect()
			invisKeybindConnection = nil
		end
		if invisBtnlol then
			invisBtnlol:Destroy()
			invisBtnlol = nil
		end
		const Character = Services.Players.LocalPlayer.Character or Services.Players.LocalPlayer.CharacterAdded:Wait()
		if IsInvis then
			IsInvis = false
			if InvisibleCharacter then InvisibleCharacter:Destroy() InvisibleCharacter = nil end
			Services.Players.LocalPlayer.Character = Character
			Character.Parent = Services.Workspace
		end
		DebugNotif("Invisibility Disabled",2)
	end,
})

cmd.register({
	name = "invisbind",
	aliases = { "invisiblebind", "bindinvis" },
	description = "set a custom keybind for the 'Invisible' command",
	usage = "invisbind (invisiblebind, bindinvis)",
	requiresArguments = true,
	callback = function(...)
		const args = {...}
		if args[1] then
			InvisBindLol = Enum.KeyCode[args[1]] or Enum.KeyCode[args[1]:upper()]
			if InvisBindLol then
				DebugNotif("Invis bind set to "..InvisBindLol.Name)
			else
				DebugNotif("Invalid keybind, defaulting to E")
				InvisBindLol = Enum.KeyCode.E
			end
		else
			DebugNotif("No keybind provided")
		end
	end,
})

cmd.register({
	name = "fireremote",
	aliases = { "fremote", "frmt" },
	description = "Fire one remote by selection, name, or full path",
	usage = "fireremote [select|remote name/full name] (fremote, frmt)",
	requiresArguments = true,
	callback = function(...)
		const RawCoreGui = __lt.gs("CoreGui")
		const args = {...}
		local q = Concat(args, " ")
		q = (tostring(q or ""):gsub("^%s+", ""):gsub("%s+$", ""))

		const function isRem(r)
			return typeof(r) == "Instance" and (r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") or r:IsA("RemoteFunction"))
		end

		const function full(r)
			local ok, res = pcall(function()
				return r:GetFullName()
			end)
			return ok and tostring(res or r.Name) or tostring(r and r.Name or "Remote")
		end

		const function norm(v)
			v = tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", "")
			v = Lower(v)
			v = v:gsub("^game%.", "")
			return v
		end

		const function scan()
			const list, seen = {}, {}
			const qlist = {game}
			local qi, qn = 1, 1
			local hit = 0

			while qi <= qn do
				const inst = qlist[qi]
				qlist[qi] = nil
				qi += 1

				if typeof(inst) == "Instance" and inst ~= RawCoreGui then
					if isRem(inst) and not seen[inst] then
						seen[inst] = true
						list[#list + 1] = inst
					end

					local ok, ch = pcall(function()
						return inst:GetChildren()
					end)
					if ok and type(ch) == "table" then
						for i = 1, #ch do
							const c = ch[i]
							if c ~= RawCoreGui then
								qn += 1
								qlist[qn] = c
							end
						end
					end
				end

				hit += 1
				if hit >= 180 then
					hit = 0
					Wait()
				end
			end

			table.sort(list, function(a, b)
				return full(a) < full(b)
			end)

			return list
		end

		const function fire(r)
			if not isRem(r) or not NAmanage.isLiveInstance(r) then
				DebugNotif("Remote is no longer available.", 3, "Fire Remote")
				return
			end

			const name = full(r)
			if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
				local ok, err = pcall(function()
					r:FireServer()
				end)
				if ok then
					DebugNotif("Fired: "..name, 3, "Fire Remote")
				else
					DebugNotif("Failed: "..tostring(err), 3, "Fire Remote")
				end
				return
			end

			Spawn(function()
				local ok, err = pcall(function()
					r:InvokeServer()
				end)
				if ok then
					DebugNotif("Invoked: "..name, 3, "Fire Remote")
				else
					DebugNotif("Failed: "..tostring(err), 3, "Fire Remote")
				end
			end)
		end

		local findOne

		const function open(list, titleText)
			if #list == 0 then
				DebugNotif("No remotes found.", 3, "Fire Remote")
				return
			end

			const buttons = {
				{
					Text = "Fire typed remote",
					Callback = function(input)
						const text = tostring(input or ""):gsub("^%s+", ""):gsub("%s+$", "")
						if text == "" then
							DebugNotif("Enter a remote name or full path.", 3, "Fire Remote")
							return
						end
						findOne(text)
					end
				}
			}

			for _, r in list do
				const rem = r
				buttons[#buttons + 1] = {
					Text = ("%s | %s"):format(rem.Name, full(rem)),
					Callback = function()
						fire(rem)
					end
				}
			end

			Window({
				Title = titleText or "Fire Remote Select",
				Description = "Select one remote, or enter a remote name/full path.",
				InputField = true,
				Buttons = buttons
			})
		end

		findOne = function(text)
			const list = scan()
			const n = norm(text)
			const fullHits, nameHits, fuzzy = {}, {}, {}

			for _, r in list do
				const fn = norm(full(r))
				const rn = norm(r.Name)

				if fn == n then
					fullHits[#fullHits + 1] = r
				elseif rn == n then
					nameHits[#nameHits + 1] = r
				elseif Find(fn, n, 1, true) or Find(rn, n, 1, true) then
					fuzzy[#fuzzy + 1] = r
				end
			end

			if #fullHits == 1 then
				fire(fullHits[1])
				return
			elseif #fullHits > 1 then
				open(fullHits, ("Select remote for full path '%s'"):format(text))
				return
			end

			if #nameHits == 1 then
				fire(nameHits[1])
				return
			elseif #nameHits > 1 then
				open(nameHits, ("Select remote named '%s'"):format(text))
				return
			end

			if #fuzzy == 1 then
				fire(fuzzy[1])
				return
			elseif #fuzzy > 1 then
				open(fuzzy, ("Select remote matching '%s'"):format(text))
				return
			end

			DebugNotif(("No remote matches '%s'"):format(text), 3, "Fire Remote")
		end

		if q == "" or norm(q) == "select" then
			open(scan(), "Fire Remote Select")
			return
		end

		findOne(q)
	end,
})

cmd.register({
	name = "fireremotes",
	aliases = { "fremotes", "frem" },
	description = "Fires every remote with arguments",
	usage = "fireremotes (fremotes, frem)",
	callback = function()
		const RawCoreGui = __lt.gs("CoreGui")
		const remoteList = {}
		local remoteCount = 0
		local failedCount = 0

		const q = {game}
		local qi, qn = 1, 1
		const step = 120
		local n = 0

		while qi <= qn do
			const inst = q[qi]
			qi += 1

			if inst ~= RawCoreGui then
				if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") or inst:IsA("RemoteFunction") then
					remoteList[#remoteList + 1] = inst
				end

				const ch = inst:GetChildren()
				for i = 1, #ch do
					const c = ch[i]
					if c ~= RawCoreGui then
						qn += 1
						q[qn] = c
					end
				end
			end

			n += 1
			if n >= step then
				n = 0
				Wait()
			end
		end

		for i = 1, #remoteList do
			const obj = remoteList[i]
			if obj:IsA("RemoteEvent") or obj:IsA("UnreliableRemoteEvent") then
				const ok = pcall(function()
					obj:FireServer()
				end)
				if ok then
					remoteCount = remoteCount + 1
				else
					failedCount = failedCount + 1
				end
			elseif obj:IsA("RemoteFunction") then
				SpawnCall(function()
					const ok = pcall(function()
						obj:InvokeServer()
					end)
					if ok then
						remoteCount = remoteCount + 1
					else
						failedCount = failedCount + 1
					end
				end)
			end

			if i % 25 == 0 then
				Wait()
			end
		end

		Delay(2, function()
			DebugNotif("Fired " .. remoteCount .. " remotes\nFailed: " .. failedCount .. " remotes")
		end)
	end,
})

cmd.register({
	name = "keepna",
	description = "keep executing "..adminName.." every time you teleport",
	callback = function()
		NAQoTEnabled = true
		NAmanage.NASettingsSet("queueOnTeleport", true)
		DoNotif(adminName.." will now auto-load after teleport (QueueOnTeleport enabled)")
	end,
})

cmd.register({
	name = "unkeepna",
	description = "Stop executing "..adminName.." every time you teleport",
	callback = function()
		NAQoTEnabled = false
		NAmanage.NASettingsSet("queueOnTeleport", false)
		DoNotif("QueueOnTeleport has been disabled. "..adminName.." will no longer auto-run after teleport")
	end,
})

do
	const FOVhandler = {mem={parent=nil,o=0,r=Vector3.new(0, 0, 0),u=Vector3.new(0, 0, 0),base={}}, loop=false, cam=nil, refreshConn=nil, loopHoldConn=nil, watchConn=nil}
	NAmanage.GetLoopFOV = function()
		return FOVhandler.loop and FOVhandler.mem.o or nil
	end
	const FOV_ATTR = {
		o = "NA_FOV_O",
		base1 = "NA_FOV_BASE_1",
		rx = "NA_FOV_R_X",
		ry = "NA_FOV_R_Y",
		rz = "NA_FOV_R_Z",
		ux = "NA_FOV_U_X",
		uy = "NA_FOV_U_Y",
		uz = "NA_FOV_U_Z"
	}
	const ZERO_VECTOR = Vector3.new(0, 0, 0)
	const UNIT_VECTOR = Vector3.new(1,1,1)

	const function getFovNumberAttr(parent, key, default)
		const v = NAmanage.GetAttr(parent, key)
		if type(v) == "number" then
			return v
		end
		return default or 0
	end

	const function setFovNumberAttr(parent, key, value)
		NAmanage.SetAttr(parent, key, tonumber(value) or 0)
	end

	const function getFovVectorAttr(parent, xKey, yKey, zKey)
		return Vector3.new(
			getFovNumberAttr(parent, xKey, 0),
			getFovNumberAttr(parent, yKey, 0),
			getFovNumberAttr(parent, zKey, 0)
		)
	end

	const function setFovVectorAttr(parent, xKey, yKey, zKey, v)
		const vec = v or ZERO_VECTOR
		setFovNumberAttr(parent, xKey, vec.X)
		setFovNumberAttr(parent, yKey, vec.Y)
		setFovNumberAttr(parent, zKey, vec.Z)
	end

	const function syncFovMemFromParent(parent)
		if FOVhandler.mem.parent == parent then
			return
		end
		FOVhandler.mem.parent = parent
		FOVhandler.mem.o = getFovNumberAttr(parent, FOV_ATTR.o, 0)
		FOVhandler.mem.base = {}
		const base1 = NAmanage.GetAttr(parent, FOV_ATTR.base1)
		if type(base1) == "number" then
			FOVhandler.mem.base[1] = base1
		end
		FOVhandler.mem.r = getFovVectorAttr(parent, FOV_ATTR.rx, FOV_ATTR.ry, FOV_ATTR.rz)
		FOVhandler.mem.u = getFovVectorAttr(parent, FOV_ATTR.ux, FOV_ATTR.uy, FOV_ATTR.uz)
	end

	const function disconnectFovRefresh()
		if FOVhandler.refreshConn then
			pcall(function() FOVhandler.refreshConn:Disconnect() end)
			FOVhandler.refreshConn = nil
		end
		if NAlib and NAlib.disconnect then
			pcall(NAlib.disconnect, "fov_refresh")
		end
	end

	const function setFovRefreshConnection(conn)
		disconnectFovRefresh()
		FOVhandler.refreshConn = conn
		if conn and NAlib and NAlib.connect then
			pcall(NAlib.connect, "fov_refresh", conn)
		end
	end

	const function hasFovRefresh()
		if FOVhandler.refreshConn then
			return true
		end
		if NAlib and NAlib.isConnected then
			local ok, result = pcall(NAlib.isConnected, "fov_refresh")
			if ok and result then
				return true
			end
		end
		return false
	end

	const function disconnectLoopHold()
		if FOVhandler.loopHoldConn then
			pcall(function() FOVhandler.loopHoldConn:Disconnect() end)
			FOVhandler.loopHoldConn = nil
		end
		if NAlib and NAlib.disconnect then
			pcall(NAlib.disconnect, "fov_loop_hold")
		end
	end

	const function connectCameraWatcher()
		if FOVhandler.watchConn then
			pcall(function() FOVhandler.watchConn:Disconnect() end)
			FOVhandler.watchConn = nil
		end
		if NAlib and NAlib.disconnect then
			pcall(NAlib.disconnect, "fov_watch_cc")
		end
		local ok, conn = pcall(function()
			return Services.Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
				FOVhandler.cam = Services.Workspace.CurrentCamera
			end)
		end)
		if ok and conn then
			FOVhandler.watchConn = conn
			if NAlib and NAlib.connect then
				pcall(NAlib.connect, "fov_watch_cc", conn)
			end
		end
		FOVhandler.cam = Services.Workspace.CurrentCamera
	end

	originalIO.FOVstep=function()
		const parent = NAmanage.guiCHECKINGAHHHHH(); if not parent then return end
		syncFovMemFromParent(parent)

		const o = FOVhandler.mem.o or 0
		local sum = 0
		for i=1,#FOVhandler.mem.base do
			sum += (tonumber(FOVhandler.mem.base[i]) or 0)
		end
		const target = (o ~= 0 and o) or sum
		const cam = Services.Workspace.CurrentCamera; if not cam then return end

		if cam ~= FOVhandler.cam then
			FOVhandler.cam = cam
			setFovRefreshConnection(cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
				if not FOVhandler.loop then return end
				const t = FOVhandler.mem.o or 0
				if t > 0 then
					const vis = math.clamp(t, 25, 120)
					if cam.FieldOfView ~= vis then cam.FieldOfView = vis end
				end
			end))
		end

		if FOVhandler.loop and target > 0 then
			const vis = math.clamp(target, 25, 120)
			if cam.FieldOfView ~= vis then cam.FieldOfView = vis end
		end

		if target <= 120 or target == 0 then
			if FOVhandler.mem.r.Magnitude > 0 then
				FOVhandler.mem.r = ZERO_VECTOR
				setFovVectorAttr(parent, FOV_ATTR.rx, FOV_ATTR.ry, FOV_ATTR.rz, ZERO_VECTOR)
			end
			if FOVhandler.mem.u.Magnitude > 0 then
				FOVhandler.mem.u = ZERO_VECTOR
				setFovVectorAttr(parent, FOV_ATTR.ux, FOV_ATTR.uy, FOV_ATTR.uz, ZERO_VECTOR)
			end
			return
		end

		const f = math.clamp((target - 120) * 0.005, 0, 0.9)
		const v = Vector3.new(f,f,f)
		if FOVhandler.mem.r ~= v then
			FOVhandler.mem.r = v
			setFovVectorAttr(parent, FOV_ATTR.rx, FOV_ATTR.ry, FOV_ATTR.rz, v)
		end
		if FOVhandler.mem.u ~= v then
			FOVhandler.mem.u = v
			setFovVectorAttr(parent, FOV_ATTR.ux, FOV_ATTR.uy, FOV_ATTR.uz, v)
		end

		const c = cam.CFrame
		const p = c.Position
		const r = c.RightVector
		const u = c.UpVector
		const l = -c.LookVector
		const rs = UNIT_VECTOR - FOVhandler.mem.r
		const us = UNIT_VECTOR - FOVhandler.mem.u
		cam.CFrame = CFrame.fromMatrix(p, Vector3.new(r.X*rs.X, r.Y*rs.Y, r.Z*rs.Z), Vector3.new(u.X*us.X, u.Y*us.Y, u.Z*us.Z), l)
	end

	pcall(function() __lt.cm("RunService", "UnbindFromRenderStep", "FOV_SYS") end)
	__lt.cm("RunService", "BindToRenderStep", "FOV_SYS", Enum.RenderPriority.Camera.Value+1, originalIO.FOVstep)

	connectCameraWatcher()

	cmd.register({
		name = "fov",
		description = "Sets your FOV to a custom value (1–300)",
		usage = "fov <number>",
		requiresArguments = true,
		callback = function(num)
			const t = math.clamp(tonumber(num) or 70, 1, 300)
			const parent = NAmanage.guiCHECKINGAHHHHH(); if not parent then return end
			syncFovMemFromParent(parent)
			if FOVhandler.loop then
				FOVhandler.mem.o = t
				setFovNumberAttr(parent, FOV_ATTR.o, t)
			else
				FOVhandler.mem.base[1] = t
				setFovNumberAttr(parent, FOV_ATTR.base1, t)
			end
			const cam = Services.Workspace.CurrentCamera
			if cam then
				const vis = math.clamp(t, 25, 120)
				__lt.cm("TweenService", "Create", cam, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {FieldOfView = vis}):Play()
			end
		end,
	})

	cmd.register({
		name = "loopfov",
		aliases = { "lfov" },
		description = "Locks your FOV target (1–300)",
		usage = "loopfov <number> (lfov)",
		requiresArguments = true,
		callback = function(num)
			const t = math.clamp(tonumber(num) or 70, 1, 300)
			const parent = NAmanage.guiCHECKINGAHHHHH(); if not parent then return end
			syncFovMemFromParent(parent)
			FOVhandler.mem.o = t
			setFovNumberAttr(parent, FOV_ATTR.o, t)
			FOVhandler.loop = true
			if not hasFovRefresh() then
				FOVhandler.cam = nil
			end
			disconnectLoopHold()
			const cam = Services.Workspace.CurrentCamera
			if cam then
				const vis = math.clamp(t, 25, 120)
				if cam.FieldOfView ~= vis then cam.FieldOfView = vis end
			end
		end,
	})

	cmd.register({
		name = "unloopfov",
		aliases = { "unlfov" },
		description = "Stops FOV loop",
		usage = "unloopfov (unlfov)",
		callback = function()
			FOVhandler.loop = false
			disconnectLoopHold()
			disconnectFovRefresh()
			FOVhandler.mem.o = 0
			FOVhandler.mem.r = ZERO_VECTOR
			FOVhandler.mem.u = ZERO_VECTOR
			const parent = NAmanage.guiCHECKINGAHHHHH()
			if parent then
				syncFovMemFromParent(parent)
				FOVhandler.mem.o = 0
				FOVhandler.mem.r = ZERO_VECTOR
				FOVhandler.mem.u = ZERO_VECTOR
				setFovNumberAttr(parent, FOV_ATTR.o, 0)
				setFovVectorAttr(parent, FOV_ATTR.rx, FOV_ATTR.ry, FOV_ATTR.rz, ZERO_VECTOR)
				setFovVectorAttr(parent, FOV_ATTR.ux, FOV_ATTR.uy, FOV_ATTR.uz, ZERO_VECTOR)
			end
		end,
	})
end

-- deleted
--[[cmd.add({"homebrew"},{"homebrew","Executes homebrew admin"},function()
	_na_env.CustomUI=false
	NAmanage.RunURL(('https://raw.githubusercontent.com/mgamingpro/HomebrewAdmin/master/Main'),true)
end)]]

-- useless
--[[cmd.add({"fatesadmin"},{"fatesadmin","Executes fates admin"},function()
	NAmanage.RunURL("https://raw.githubusercontent.com/fatesc/fates-admin/main/main.lua");
end)]]

storedTools = {}

cmd.register({
	name = "savetools",
	aliases = { "stools" },
	description = "Saves your tools to memory",
	usage = "savetools (stools)",
	callback = function()
		storedTools = {}

		for _, tool in LocalPlayer.Backpack:GetChildren() do
			if tool:IsA("Tool") then
				const clonedTool = tool:Clone()
				Insert(storedTools, clonedTool)
			end
		end

		for _, tool in LocalPlayer.Character:GetChildren() do
			if tool:IsA("Tool") then
				const clonedTool = tool:Clone()
				Insert(storedTools, clonedTool)
			end
		end

		DebugNotif("Tools saved: "..#storedTools,2)
	end,
})

cmd.register({
	name = "loadtools",
	aliases = { "ltools" },
	description = "Restores your saved tools to your backpack",
	usage = "loadtools (ltools)",
	callback = function()
		for _, tool in storedTools do
			if not LocalPlayer.Backpack:FindFirstChild(tool.Name) then
				const clonedTool = tool:Clone()
				clonedTool.Parent = LocalPlayer.Backpack
			end
		end

		DebugNotif("Tools loaded: "..#storedTools,2)
	end,
})

cmd.register({
	name = "preventtools",
	aliases = { "noequip", "antiequip" },
	description = "Prevents any item from being equipped",
	usage = "preventtools (noequip,antiequip)",
	callback = function()
		const p = Services.Players.LocalPlayer
		const c = p.Character

		NAlib.disconnect("noequip_char")
		NAlib.disconnect("noequip_hum")

		const h = getHum()
		if not h then return end

		h:UnequipTools()

		const function onTool(t)
			if t:IsA("Tool") then
				t.Enabled = false
				Defer(function()
					h:UnequipTools()
					DebugNotif("Tool "..t.Name.." blocked", 2)
				end)
			end
		end

		NAlib.connect("noequip_char", NAmanage.childAdd(c, onTool, function(child)
			return child and child:IsA("Tool")
		end, function(inst)
			return inst and (inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector"))
		end))
		NAlib.connect("noequip_hum", NAmanage.childAdd(h, onTool, function(child)
			return child and child:IsA("Tool")
		end))

		DebugNotif("Tool prevention on", 3)
	end,
})

cmd.register({
	name = "unpreventtools",
	aliases = { "unnoequip", "unantiequip" },
	description = "Self-explanatory",
	usage = "unpreventtools (unnoequip,unantiequip)",
	callback = function()
		NAlib.disconnect("noequip_char")
		NAlib.disconnect("noequip_hum")
		DebugNotif("Tool prevention off", 2)
	end,
})

cmd.register({
	name = "ws",
	aliases = { "speed", "walkspeed" },
	description = "Sets your WalkSpeed",
	usage = "walkspeed <number> (speed,ws)",
	requiresArguments = true,
	callback = function(...)
		const a = {...}
		const s = tonumber(a[2] or a[1]) or 16
		if s then
			_na_env.NamelessSpeed = s
			if NAStuff.SafeSpeedMethod ~= false then
				NAmanage.RefreshVelocityWalkSpeed()
			else
				NAmanage.ApplyWalkSpeed(s)
			end
		end
	end,
})

cmd.register({
	name = "jp",
	aliases = { "jumppower" },
	description = "Sets your JumpPower",
	usage = "jumppower <number> (jp)",
	requiresArguments = true,
	callback = function(...)
		const a = {...}
		const j = tonumber(a[1]) or 50
		const h = getHum()
		if j and h then
			if h.UseJumpPower then
				h.JumpPower = j
			else
				h.JumpHeight = NAmanage.GetJumpHeightFromJumpPower(j) or j
			end
		end
	end,
})

NAmanage.isCoreFunc=function(fn)
	local ok, env = pcall(getfenv, fn)
	if not ok or type(env) ~= "table" then return false end
	const sc = rawget(env, "script")
	return typeof(sc) == "Instance" and sc:IsDescendantOf(Services.CoreGui)
end

NAStuff.BlockedRemoteSet = NAStuff.BlockedRemoteSet or setmetatable({}, { __mode = "k" })
NAStuff.BlockedRemoteMethods = NAStuff.BlockedRemoteMethods or setmetatable({}, { __mode = "k" })
NAStuff.BlockedRemoteWatches = NAStuff.BlockedRemoteWatches or setmetatable({}, { __mode = "k" })
NAStuff.RemotePickIds = NAStuff.RemotePickIds or setmetatable({}, { __mode = "k" })
NAStuff.RemoteDead = NAStuff.RemoteDead or setmetatable({}, { __mode = "k" })

NAmanage.IsRemote = function(obj)
	if typeof(obj) ~= "Instance" or NAStuff.RemoteDead[obj] then return false end
	const kind = obj.ClassName
	return kind == "RemoteEvent" or kind == "UnreliableRemoteEvent" or kind == "RemoteFunction"
end

NAmanage.RemotePath = function(obj)
	local ok, name = pcall(function() return obj:GetFullName() end)
	name = ok and tostring(name) or tostring(obj.Name)
	local live, parented = pcall(function() return obj:IsDescendantOf(game) end)
	return if live and parented then name else "[Unparented] "..name
end

NAmanage.RemoteId = function(obj)
	local id = NAStuff.RemotePickIds[obj]
	if not id then
		id = (NAStuff.RemotePickNext or 0) + 1
		NAStuff.RemotePickNext = id
		NAStuff.RemotePickIds[obj] = id
	end
	return id
end

NAmanage.RemoteLabel = function(obj)
	return ("#%d | %s | %s"):format(NAmanage.RemoteId(obj), obj.ClassName, NAmanage.RemotePath(obj))
end

NAmanage.ScanRemotes = function(extra)
	const list, seen, paths = {}, {}, {}
	const selector = "RemoteEvent, UnreliableRemoteEvent, RemoteFunction"
	const function add(obj)
		if NAmanage.IsRemote(obj) and not seen[obj] then
			seen[obj] = true
			list[#list + 1] = obj
			paths[obj] = NAmanage.RemotePath(obj)
			NAmanage.RemoteId(obj)
		end
	end
	local ok, roots = pcall(function() return game:GetChildren() end)
	if ok then
		for _, root in roots do
			add(root)
			const good, found = pcall(function() return root:QueryDescendants(selector) end)
			if good and type(found) == "table" then
				for i = 1, #found do
					add(found[i])
					if i % 128 == 0 then Wait() end
				end
			else
				NAmanage.ForEachDescendantYield(root, add, { streaming = true; yieldEvery = 96 })
			end
			Wait()
		end
	end
	if extra then
		if type(getinstances) == "function" then
			const good, found = pcall(getinstances)
			if good and type(found) == "table" then
				for i = 1, #found do
					add(found[i])
					if i % 128 == 0 then Wait() end
				end
			else
				DebugNotif("The executor could not enumerate unparented instances.", 4, "Remote Block")
			end
		else
			DebugNotif("Unparented discovery needs getinstances support.", 4, "Remote Block")
		end
	end
	table.sort(list, function(a, b)
		if paths[a] ~= paths[b] then return paths[a] < paths[b] end
		if a.ClassName ~= b.ClassName then return a.ClassName < b.ClassName end
		return NAmanage.RemoteId(a) < NAmanage.RemoteId(b)
	end)
	return list
end

NAmanage.MatchRemotes = function(list, query)
	const q = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower():gsub("^game%.", "")
	if q == "" or q == "*" then return list end
	const id = tonumber(q:match("^#(%d+)$"))
	const exact, prefix, fuzzy = {}, {}, {}
	for _, obj in list do
		const name = obj.Name:lower()
		const path = NAmanage.RemotePath(obj):lower()
		if id then
			if NAmanage.RemoteId(obj) == id then exact[#exact + 1] = obj end
		elseif path == q then
			exact[#exact + 1] = obj
		elseif name:sub(1, #q) == q or path:sub(1, #q) == q then
			prefix[#prefix + 1] = obj
		elseif name:find(q, 1, true) or path:find(q, 1, true) then
			fuzzy[#fuzzy + 1] = obj
		end
	end
	return if #exact > 0 then exact elseif #prefix > 0 then prefix else fuzzy
end

NAmanage.ReleaseRemoteSignals = function(remote)
	const saved = NAStuff.BlockedEventSaved[remote]
	if saved then
		for _, conn in saved.conns or {} do pcall(function() conn:Enable() end) end
		NAStuff.BlockedEventSaved[remote] = nil
	end
end

NAmanage.SyncRemoteSignals = function(remote)
	local saved = NAStuff.BlockedEventSaved[remote]
	if not saved then
		saved = { conns = {}; seen = {}; }
		NAStuff.BlockedEventSaved[remote] = saved
	end
	const ok, list = pcall(getconnections, remote.OnClientEvent)
	if not ok or type(list) ~= "table" then return false, "getconnections failed for this remote." end
	saved.unsupported = false
	for _, conn in list do
		const good = pcall(function()
			if conn.ForeignState == true or conn.Enabled == false then return end
			const fn = conn.Function
			if type(fn) == "function" and NAmanage.isCoreFunc(fn) then return end
			if type(fn) ~= "function" and conn.LuaConnection ~= true then return end
			if type(conn.Disable) ~= "function" or type(conn.Enable) ~= "function" then
				saved.unsupported = true
				return
			end
			conn:Disable()
			if conn.Enabled ~= false then saved.unsupported = true; return end
			if not saved.seen[conn] then
				saved.seen[conn] = true
				saved.conns[#saved.conns + 1] = conn
			end
		end)
		if not good then saved.unsupported = true end
	end
	if saved.unsupported then return false, "The executor cannot pause and restore all Lua connections." end
	return true
end

NAmanage.StartRemoteSignalWorker = function()
	if NAStuff.RemoteSignalToken then return end
	const token = {}
	NAStuff.RemoteSignalToken = token
	Defer(function()
		while NAStuff.RemoteSignalToken == token and not NAStuff._unloading do
			local count = 0
			for _, remote in NAStuff.BlockedRemotes do
				const method = NAStuff.BlockedRemoteMethods[remote]
				if (method == "signals" or method == "both") and NAmanage.IsRemote(remote) and remote.ClassName ~= "RemoteFunction" then
					count += 1
					const ok, reason = NAmanage.SyncRemoteSignals(remote)
					const saved = NAStuff.BlockedEventSaved[remote]
					if not ok and saved and not saved.warned then
						saved.warned = true
						DebugNotif(reason.." "..NAmanage.RemoteLabel(remote), 4, "Remote Block")
					elseif ok and saved then saved.warned = nil end
					if count % 16 == 0 then Wait() end
				end
			end
			if count == 0 then break end
			Wait(0.5)
		end
		if NAStuff.RemoteSignalToken == token then NAStuff.RemoteSignalToken = nil end
	end)
end

NAmanage.ReadRemoteInvoke = function(remote)
	if type(getcallbackvalue) == "function" then
		const ok, fn = pcall(getcallbackvalue, remote, "OnClientInvoke")
		if ok then return true, fn end
	end
	return pcall(function() return remote.OnClientInvoke end)
end

NAmanage.WriteRemoteInvoke = function(remote, value)
	const state = NAStuff.BlockRemoteHookState
	if state then state.settingInvoke = true end
	const ok = pcall(function() remote.OnClientInvoke = value end)
	if state then state.settingInvoke = false end
	return ok
end

NAmanage.ReleaseRemoteInvoke = function(remote)
	const saved = NAStuff.BlockedInvokeSaved[remote]
	if type(saved) == "table" then
		const ok, current = NAmanage.ReadRemoteInvoke(remote)
		if not ok or current == saved.wrapper then NAmanage.WriteRemoteInvoke(remote, saved.callback) end
		NAStuff.BlockedInvokeSaved[remote] = nil
	end
end

NAmanage.pruneBlockedRemoteState = function()
	const list = NAStuff.BlockedRemotes
	local at = 0
	for i = 1, #list do
		const remote = list[i]
		if NAmanage.IsRemote(remote) then
			at += 1
			list[at] = remote
		else
			NAmanage.ReleaseRemoteSignals(remote)
			NAmanage.ReleaseRemoteInvoke(remote)
			NAStuff.BlockedRemoteSet[remote] = nil
			NAStuff.BlockedRemoteMethods[remote] = nil
			NAStuff.BlockedRemoteModes[remote] = nil
			NAStuff.BlockedRemoteReturns[remote] = nil
			const conn = NAStuff.BlockedRemoteWatches[remote]
			if conn then pcall(function() conn:Disconnect() end) end
			NAStuff.BlockedRemoteWatches[remote] = nil
		end
	end
	for i = at + 1, #list do list[i] = nil end
	return at
end

NAmanage.BlockRemote = function(remote, mode, method, quiet)
	method = method or NAStuff.RemoteBlockMethod or "both"
	mode = mode or NAStuff.RemoteBlockMode or "fakeok"
	const function fail(message)
		if not quiet then DebugNotif(message, 4, "Remote Block") end
		return false, message
	end
	if not NAmanage.IsRemote(remote) then return fail("Remote is no longer available.") end
	if method ~= "hooks" and method ~= "signals" and method ~= "both" then return fail("Choose hooks, signals, or both.") end
	const event = remote.ClassName ~= "RemoteFunction"
	if method == "signals" and not event then return fail("RemoteFunctions have callbacks rather than event signals. Choose Hooks or Both.") end
	if method ~= "hooks" and event and type(getconnections) ~= "function" then return fail("Signal blocking needs getconnections support. Choose Hooks to block outgoing calls.") end
	local callback
	if not event and not NAStuff.BlockedInvokeSaved[remote] then
		const ok, fn = NAmanage.ReadRemoteInvoke(remote)
		if not ok then return fail("Cannot save OnClientInvoke. The executor needs getcallbackvalue support.") end
		callback = fn
	end
	if method ~= "signals" and not NAmanage.EnsureHook() then return fail("The executor cannot install remote hooks. Choose Signals for incoming events.") end
	const prev = NAStuff.BlockedRemoteMethods[remote]
	if event and method ~= "hooks" then
		const ok, err = NAmanage.SyncRemoteSignals(remote)
		if not ok then
			if prev ~= "signals" and prev ~= "both" then NAmanage.ReleaseRemoteSignals(remote) end
			return fail(err)
		end
	end
	if not NAStuff.BlockedRemoteSet[remote] then NAStuff.BlockedRemotes[#NAStuff.BlockedRemotes + 1] = remote end
	NAStuff.BlockedRemoteSet[remote] = true
	NAStuff.BlockedRemoteModes[remote] = mode
	NAStuff.BlockedRemoteMethods[remote] = method
	if event then
		NAStuff.BlockedSignals[remote.OnClientEvent] = if method ~= "signals" then true else nil
		if method == "hooks" then NAmanage.ReleaseRemoteSignals(remote) else NAmanage.StartRemoteSignalWorker() end
	else
		local saved = NAStuff.BlockedInvokeSaved[remote]
		if not saved then
			saved = { callback = callback }
			saved.wrapper = function(...)
				if not NAStuff.BlockedRemoteSet[remote] then
					if type(saved.callback) == "function" then return saved.callback(...) end
					return nil
				end
				if NAStuff.BlockedRemoteModes[remote] == "error" then error("Blocked remote: "..NAmanage.RemotePath(remote).." [OnClientInvoke]", 0) end
				local value = NAStuff.BlockedRemoteReturns[remote]
				if value == nil then value = NAStuff.RemoteFakeReturn end
				return value
			end
			NAStuff.BlockedInvokeSaved[remote] = saved
			if not NAmanage.WriteRemoteInvoke(remote, saved.wrapper) then
				NAmanage.UnblockRemote(remote, true)
				return fail("The executor could not replace OnClientInvoke.")
			end
		end
	end
	if not NAStuff.BlockedRemoteWatches[remote] then
		const ok, conn = pcall(function()
			return remote.Destroying:Connect(function()
				NAmanage.UnblockRemote(remote, true)
				NAStuff.RemoteDead[remote] = true
			end)
		end)
		if ok then NAStuff.BlockedRemoteWatches[remote] = conn end
	end
	if not quiet then DebugNotif("Blocked: "..NAmanage.RemoteLabel(remote).." ("..method..", "..mode..")", 3, "Remote Block") end
	return true
end

NAmanage.UnblockRemote = function(remote, quiet)
	const index = table.find(NAStuff.BlockedRemotes, remote)
	if not index then return false end
	const name = NAmanage.RemoteLabel(remote)
	NAStuff.BlockedRemoteSet[remote] = nil
	NAStuff.BlockedRemoteMethods[remote] = nil
	if remote.ClassName ~= "RemoteFunction" then NAStuff.BlockedSignals[remote.OnClientEvent] = nil end
	NAmanage.ReleaseRemoteSignals(remote)
	NAmanage.ReleaseRemoteInvoke(remote)
	NAStuff.BlockedRemoteModes[remote] = nil
	NAStuff.BlockedRemoteReturns[remote] = nil
	const conn = NAStuff.BlockedRemoteWatches[remote]
	if conn then pcall(function() conn:Disconnect() end) end
	NAStuff.BlockedRemoteWatches[remote] = nil
	table.remove(NAStuff.BlockedRemotes, index)
	if #NAStuff.BlockedRemotes == 0 then NAStuff.RemoteSignalToken = nil end
	if not quiet then DebugNotif("Unblocked: "..name, 3, "Remote Block") end
	return true
end

NAmanage.RemoteBlockUnload = function()
	NAStuff.RemoteSignalToken = nil
	for i = #NAStuff.BlockedRemotes, 1, -1 do NAmanage.UnblockRemote(NAStuff.BlockedRemotes[i], true) end
	const state = NAStuff.BlockRemoteHookState
	if state then state.notifyWorkerToken = nil; state.notifyQueue = {} end
end


NAmanage.EnsureHook = function()
	local state = NAStuff.BlockRemoteHookState
	if type(state) ~= "table" then
		state = {
			hooked = false;
			namecallHooked = false;
			originals = {};
			targets = {};
			targetSet = {};
		}
		NAStuff.BlockRemoteHookState = state
	end
	if state.namecallHooked == true then
		state.hooked = true
		_na_env.NA_BlockHooked = true
		return true
	end

	local host = type(_na_boot) == "table" and _na_boot.hostEnv or nil
	local function resolve(name, fallback)
		local value = type(host) == "table" and rawget(host, name) or nil
		if type(value) == "function" then
			return value
		end
		return type(fallback) == "function" and fallback or nil
	end

	local hookFn = resolve("hookfunction", hookfunction)
	local hookMeta = resolve("hookmetamethod", hookmetamethod)
	local getNamecall = resolve("getnamecallmethod", getnamecallmethod)
	local newC = resolve("newcclosure", newcclosure)
	local getRawMeta = resolve("getrawmetatable", getrawmetatable)
	if not getRawMeta and type(debug) == "table" and type(debug.getmetatable) == "function" then
		getRawMeta = debug.getmetatable
	end
	local setReadOnly = resolve("setreadonly", setreadonly)
	if not setReadOnly then
		local makeWriteable = resolve("make_writeable", make_writeable)
		local makeReadonly = resolve("make_readonly", make_readonly)
		if makeWriteable and makeReadonly then
			setReadOnly = function(mt, readOnly)
				if readOnly then
					return makeReadonly(mt)
				end
				return makeWriteable(mt)
			end
		end
	end

	state.originals = type(state.originals) == "table" and state.originals or {}
	state.targets = type(state.targets) == "table" and state.targets or {}
	state.targetSet = type(state.targetSet) == "table" and state.targetSet or {}

	const function wrap(fn)
		if type(newC) == "function" then
			local ok, wrapped = pcall(newC, fn)
			if ok and type(wrapped) == "function" then
				return wrapped
			end
		end
		return fn
	end

	const function isBlockedRemote(remote)
		if typeof(remote) ~= "Instance" then
			return false
		end
		return not NAStuff._unloading and NAStuff.BlockedRemoteSet[remote] == true
			and NAStuff.BlockedRemoteMethods[remote] ~= "signals"
	end

	const function blockedMode(remote)
		return NAStuff.BlockedRemoteModes[remote] or "fakeok"
	end

	state.notifyQueue = state.notifyQueue or {}
	state.notifyLast = state.notifyLast or setmetatable({}, { __mode = "k" })
	const function hookDebugNotif(text, duration, title)
		if not NAStuff.nuhuhNotifs or #state.notifyQueue >= 32 then return end
		state.notifyQueue[#state.notifyQueue + 1] = { text = text; duration = duration; title = title }
		if state.notifyWorkerToken then return end
		const token = {}
		state.notifyWorkerToken = token
		const spawn = NAmanage._rawTaskDefer or (type(task) == "table" and task.defer)
		if type(spawn) ~= "function" then state.notifyQueue = {}; state.notifyWorkerToken = nil; return end
		spawn(function()
			while state.notifyWorkerToken == token and #state.notifyQueue > 0 and not NAStuff._unloading do
				const item = table.remove(state.notifyQueue, 1)
				if NAStuff.nuhuhNotifs then pcall(DebugNotif, item.text, item.duration, item.title) end
				Wait(0.05)
			end
			if state.notifyWorkerToken == token then state.notifyWorkerToken = nil end
		end)
	end

	const function blockOutbound(remote, method)
		const mode = blockedMode(remote)
		const now = os.clock()
		if NAStuff.nuhuhNotifs and now - (state.notifyLast[remote] or -math.huge) >= 1 then
			state.notifyLast[remote] = now
			hookDebugNotif(("Blocked -> %s (%s) [%s]"):format(remote:GetFullName(), method, mode == "error" and "ERROR" or "FAKEOK"), 2, "Remote Block")
		end
		if mode == "error" then
			error("Blocked remote: "..remote:GetFullName().." ["..method.."]", 0)
		end
		if method == "InvokeServer" then
			local ret = NAStuff.BlockedRemoteReturns[remote]
			if ret == nil then ret = NAStuff.RemoteFakeReturn end
			return true, ret
		end
		return true, nil
	end

	const function signalRemote(signal)
		for _, remote in NAStuff.BlockedRemotes do
			if typeof(remote) == "Instance" and (remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent")) and signal == remote.OnClientEvent then
				return remote
			end
		end
		return nil
	end

	const function blockSignal(originalCall, self, method, ...)
		if not NAStuff.BlockedSignals[self] then
			return false
		end

		if method == "Connect" or method == "Once" then
			const cb = select(1, ...)
			if type(cb) == "function" and NAmanage.isCoreFunc(cb) then
				return false
			end
			if NAStuff.nuhuhNotifs then
				hookDebugNotif("Blocked OnClientEvent:"..method.."()", 2, "Remote Block")
			end
			local conn = originalCall(self, function() end)
			pcall(function() conn:Disconnect() end)
			return true, conn
		end

		if method == "Wait" then
			const remote = signalRemote(self)
			const mode = remote and blockedMode(remote) or "fakeok"
			if NAStuff.nuhuhNotifs then
				hookDebugNotif("Blocked OnClientEvent:Wait()", 2, "Remote Block")
			end
			if mode == "error" then
				error("Blocked OnClientEvent:Wait()", 0)
			end
			return true, nil
		end

		return false
	end

	const function installFunction(key, target, handler)
		if type(hookFn) ~= "function" or type(target) ~= "function" then
			return false
		end
		if state.targetSet[target] then
			state.targets[key] = target
			return true
		end
		local original
		local replacement = wrap(function(self, ...)
			return handler(original, self, ...)
		end)
		local ok, old = pcall(hookFn, target, replacement)
		if not ok or type(old) ~= "function" then
			return false
		end
		original = old
		state.originals[key] = old
		state.targets[key] = target
		state.targetSet[target] = true
		return true
	end

	const function outboundHandler(method)
		return function(original, self, ...)
			if isBlockedRemote(self) then
				local blocked, ret = blockOutbound(self, method)
				if blocked then return ret end
			end
			return original(self, ...)
		end
	end

	const function signalHandler(method)
		return function(original, self, ...)
			local blocked, ret = blockSignal(original, self, method, ...)
			if blocked then return ret end
			return original(self, ...)
		end
	end

	if type(hookFn) == "function" then
		local remoteEvent = Instance.new("RemoteEvent")
		local remoteFunction = Instance.new("RemoteFunction")
		local unreliable
		pcall(function()
			unreliable = Instance.new("UnreliableRemoteEvent")
		end)

		installFunction("RemoteEvent.FireServer", remoteEvent.FireServer, outboundHandler("FireServer"))
		if unreliable then
			state.hasUnreliable = true
			installFunction("UnreliableRemoteEvent.FireServer", unreliable.FireServer, outboundHandler("FireServer"))
		end
		installFunction("RemoteFunction.InvokeServer", remoteFunction.InvokeServer, outboundHandler("InvokeServer"))
		installFunction("RBXScriptSignal.Connect", remoteEvent.OnClientEvent.Connect, signalHandler("Connect"))
		installFunction("RBXScriptSignal.Once", remoteEvent.OnClientEvent.Once, signalHandler("Once"))
		installFunction("RBXScriptSignal.Wait", remoteEvent.OnClientEvent.Wait, signalHandler("Wait"))

		pcall(function() remoteEvent:Destroy() end)
		pcall(function() remoteFunction:Destroy() end)
		if unreliable then pcall(function() unreliable:Destroy() end) end
	end

	const function directReady()
		return state.targets["RemoteEvent.FireServer"] ~= nil
			and state.targets["RemoteFunction.InvokeServer"] ~= nil
			and (not state.hasUnreliable or state.targets["UnreliableRemoteEvent.FireServer"] ~= nil)
	end
	if not state.newindexHooked then
		local originalNewindex
		const replace = wrap(function(self, key, value)
			const saved = NAStuff.BlockedInvokeSaved[self]
			if not state.settingInvoke and not NAStuff._unloading and key == "OnClientInvoke"
				and type(saved) == "table" and NAStuff.BlockedRemoteSet[self] and value ~= saved.wrapper then
				saved.callback = value
				return originalNewindex(self, key, saved.wrapper)
			end
			return originalNewindex(self, key, value)
		end)
		if type(hookMeta) == "function" then
			const ok, old = pcall(hookMeta, game, "__newindex", replace)
			if ok and type(old) == "function" then originalNewindex = old; state.newindexHooked = true end
		end
		if not state.newindexHooked and type(getRawMeta) == "function" and type(setReadOnly) == "function" then
			const ok, mt = pcall(getRawMeta, game)
			if ok and type(mt) == "table" and type(mt.__newindex) == "function" then
				originalNewindex = mt.__newindex
				pcall(function()
					setReadOnly(mt, false)
					mt.__newindex = replace
					state.newindexHooked = mt.__newindex == replace
					setReadOnly(mt, true)
				end)
			end
		end
		if state.newindexHooked then state.originalNewindex = originalNewindex end
	end

	if type(getNamecall) ~= "function" then
		state.hooked = directReady()
		_na_env.NA_BlockHooked = state.hooked
		return state.hooked
	end

	local originalNamecall
	local replacement = wrap(function(self, ...)
		local method = getNamecall():lower()
		if type(method) == "string" then
			if (method == "fireserver" or method == "invokeserver") and isBlockedRemote(self) then
				local blocked, ret = blockOutbound(self, if method == "fireserver" then "FireServer" else "InvokeServer")
				if blocked then return ret end
			elseif (method == "connect" or method == "once" or method == "wait") and NAStuff.BlockedSignals[self] then
				local blocked, ret = blockSignal(originalNamecall, self, if method == "connect" then "Connect" elseif method == "once" then "Once" else "Wait", ...)
				if blocked then return ret end
			end
		end
		return originalNamecall(self, ...)
	end)

	local installedNamecall = false
	if type(hookMeta) == "function" then
		local ok, old = pcall(hookMeta, game, "__namecall", replacement)
		if ok and type(old) == "function" then
			originalNamecall = old
			installedNamecall = true
		end
	end

	if not installedNamecall and type(getRawMeta) == "function" and type(setReadOnly) == "function" then
		local okMeta, mt = pcall(getRawMeta, game)
		if okMeta and type(mt) == "table" and type(mt.__namecall) == "function" then
			originalNamecall = mt.__namecall
			local changed = false
			pcall(function()
				setReadOnly(mt, false)
				mt.__namecall = replacement
				changed = mt.__namecall == replacement
				setReadOnly(mt, true)
			end)
			installedNamecall = changed
		end
	end

	if not installedNamecall or type(originalNamecall) ~= "function" then
		state.hooked = directReady()
		state.namecallHooked = false
		_na_env.NA_BlockHooked = state.hooked
		return state.hooked
	end

	state.originalNamecall = originalNamecall
	state.namecallHooked = true
	state.hooked = true
	_na_env.NA_BlockHooked = true
	return true
end

cmd.register({
	name = "blockremote",
	aliases = { "blockremotes", "br" },
	description = "Choose matching remotes and block with Hooks, Signals, or Both",
	usage = "blockremote [name|path|#id]",
	requiresArguments = true,
	callback = function(...)
		const query = table.concat({ ... }, " ")
		local openList
		const function choose(list)
			const function block(method, mode)
				local count, failed, reason = 0, 0, nil
				for i = 1, #list do
					const ok, err = NAmanage.BlockRemote(list[i], mode, method, true)
					if ok then count += 1 else failed += 1; reason = err end
					if i % 16 == 0 then Wait() end
				end
				DebugNotif(("Blocked %d remote(s) using %s."):format(count, method)..(failed > 0 and (" %d failed: %s"):format(failed, tostring(reason)) or ""), 4, "Remote Block")
			end
			const function mode(method)
				if method == "signals" then block(method, "fakeok"); return end
				Window({ Title = "Remote Block Response", Buttons = {
					{ Text = "Fake Success", Callback = function() block(method, "fakeok") end },
					{ Text = "Error", Callback = function() block(method, "error") end },
				} })
			end
			Window({ Title = "Remote Blocking Method", Buttons = {
				{ Text = "Both | outgoing hooks + incoming connections", Callback = function() mode("both") end },
				{ Text = "Hooks | outgoing calls + future subscriptions", Callback = function() mode("hooks") end },
				{ Text = "Signals | incoming events (0.5s refresh)", Callback = function() mode("signals") end },
			} })
		end
		openList = function(extra)
			const list = NAmanage.MatchRemotes(NAmanage.ScanRemotes(extra), query)
			const buttons = {}
			if #list > 1 then
				buttons[#buttons + 1] = { Text = ("[ Block ALL %d matches ]"):format(#list), Callback = function() choose(list) end }
			end
			for _, remote in list do
				buttons[#buttons + 1] = { Text = NAmanage.RemoteLabel(remote), Callback = function() choose({ remote }) end }
			end
			buttons[#buttons + 1] = { Text = "[ Refresh remotes ]", Callback = function() openList(extra) end }
			if not extra and type(getinstances) == "function" then
				buttons[#buttons + 1] = { Text = "[ Include unparented remotes ]", Callback = function() openList(true) end }
			end
			if #list == 0 then DebugNotif("No accessible remotes match '"..query.."'. Refresh after they load.", 4, "Remote Block") end
			Window({ Title = "Select remote to BLOCK ("..#list.." matches)", Buttons = buttons })
		end
		openList(false)
	end,
})

cmd.register({
	name = "unblockremote",
	aliases = { "unblockremotes", "ubr" },
	description = "Choose a blocked remote to restore, or unblock all",
	usage = "unblockremote [name|path|#id|all]",
	requiresArguments = true,
	callback = function(...)
		const query = table.concat({ ... }, " "):gsub("^%s+", ""):gsub("%s+$", "")
		NAmanage.pruneBlockedRemoteState()
		const list = table.clone(NAStuff.BlockedRemotes)
		if query:lower() == "all" or query == "*" then
			for _, remote in list do NAmanage.UnblockRemote(remote, true) end
			DebugNotif("Unblocked "..#list.." remote(s).", 3, "Remote Block")
			return
		end
		const found = NAmanage.MatchRemotes(list, query)
		if #found == 0 then DebugNotif("No blocked remotes match '"..query.."'.", 3, "Remote Block"); return end
		if #found == 1 and query ~= "" then NAmanage.UnblockRemote(found[1]); return end
		const buttons = {}
		for _, remote in found do
			buttons[#buttons + 1] = { Text = NAmanage.RemoteLabel(remote), Callback = function() NAmanage.UnblockRemote(remote) end }
		end
		buttons[#buttons + 1] = { Text = "[ Unblock ALL matches ]", Callback = function()
			for _, remote in found do NAmanage.UnblockRemote(remote, true) end
			DebugNotif("Unblocked "..#found.." remote(s).", 3, "Remote Block")
		end }
		Window({ Title = "Blocked Remotes", Buttons = buttons })
	end,
})


NAmanage.EnsureWalkSpeedBypassHook = function()
	if _na_env.NA_WSBP_Hooked then return end
	const mt = getrawmetatable(game)
	const oldIndex = mt.__index
	setreadonly(mt, false)
	mt.__index = newcclosure(function(self, key)
		if key == "WalkSpeed" then
			return 16
		end
		return oldIndex(self, key)
	end)
	setreadonly(mt, true)
	_na_env.NA_WSBP_Hooked = true
	DebugNotif("WalkSpeed bypass installed", 2, "Bypass Speed")
end

NAmanage.ApplyBypassSpeedOnce = function(val)
	const hum = getHum()
	if hum and val and val > 0 then
		hum.WalkSpeed = val
		DebugNotif(("BypassSpeed set to %s"):format(val), 2, "Bypass Speed")
	end
end

NAmanage.StartBypassSpeedLoop = function(val)
	if not val or val <= 0 then return end
	_na_env.NA_BPS_Enabled = true
	_na_env.NA_BPS_Val = val
	NAlib.disconnect("na_bps_apply")
	NAlib.disconnect("na_bps_char")
	const plr = Services.Players.LocalPlayer
	NAmanage.ApplyBypassSpeedOnce(val)
	NAlib.connect("na_bps_apply", Services.RunService.Heartbeat:Connect(function()
		if not _na_env.NA_BPS_Enabled then return end
		const hum = getHum()
		if hum and hum.WalkSpeed ~= _na_env.NA_BPS_Val then
			hum.WalkSpeed = _na_env.NA_BPS_Val
		end
	end))
	NAlib.connect("na_bps_char", plr.CharacterAdded:Connect(function(char)
		NAmanage.EnsureWalkSpeedBypassHook()
		while not getHum() do Wait(.05) end
		if _na_env.NA_BPS_Enabled then
			NAmanage.ApplyBypassSpeedOnce(_na_env.NA_BPS_Val)
		end
	end))
	DebugNotif(("LoopBypassSpeed: %s"):format(val), 2, "Bypass Speed")
end

NAmanage.StopBypassSpeedLoop = function()
	_na_env.NA_BPS_Enabled = false
	NAlib.disconnect("na_bps_apply")
	NAlib.disconnect("na_bps_char")
	DebugNotif("LoopBypassSpeed: OFF", 2, "Bypass Speed")
end

cmd.register({
	name = "bypassspeed",
	aliases = { "bps", "bypasswalkspeed", "bpws" },
	description = "Set WalkSpeed (bypass variant)",
	usage = "bypassspeed <number> (bps,bpws)",
	requiresArguments = true,
	callback = function(...)
		const a = {...}
		const arg = tostring(a[2] or a[1] or "")
		if arg == "" then return end
		if Lower(arg) == "off" then
			NAmanage.StopBypassSpeedLoop()
			return
		end
		const val = tonumber(arg)
		if not val or val <= 0 then return end
		NAmanage.EnsureWalkSpeedBypassHook()
		NAmanage.ApplyBypassSpeedOnce(val)
	end,
})

cmd.register({
	name = "loopbypassspeed",
	aliases = { "lbps", "loopbypasswalkspeed", "lbws" },
	description = "Loop WalkSpeed (bypass variant)",
	usage = "loopbypassspeed <number|off> (lbps,lbws)",
	requiresArguments = true,
	callback = function(...)
		const arg = tostring((...) or "")
		if arg == "" then return end
		if Lower(arg) == "off" then
			NAmanage.StopBypassSpeedLoop()
			return
		end
		const val = tonumber(arg)
		if not val or val <= 0 then return end
		NAmanage.EnsureWalkSpeedBypassHook()
		NAmanage.StartBypassSpeedLoop(val)
	end,
})

cmd.register({
	name = "unloopbypassspeed",
	aliases = { "unlbps", "unloopbypasswalkspeed", "unlbws" },
	description = "Disable loop WalkSpeed (bypass variant)",
	usage = "unloopbypassspeed (unlbps,unlbws)",
	callback = function()
		NAmanage.StopBypassSpeedLoop()
	end,
})

cmd.register({
	name = "oofspam",
	description = "Spams oof",
	callback = function()
		_na_env.enabled = true
		_na_env.speed = 100
		const HRP = Humanoid.RootPart or getRoot(Humanoid.Parent)
		if not Humanoid or not _na_env.enabled then
			if Humanoid and Humanoid.Health <= 0 then
				Humanoid:Destroy()
			end
			return
		end
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
		Humanoid.BreakJointsOnDeath = false
		Humanoid.RequiresNeck = false

		NAlib.connect("oofspam_forcerun", Services.RunService.PreSimulation:Connect(function()
			if not Humanoid then return NAlib.disconnect("oofspam_forcerun") end
			Humanoid:ChangeState(Enum.HumanoidStateType.Running)
		end))

		LocalPlayer.Character = nil
		LocalPlayer.Character = Character
		Wait(Services.Players.RespawnTime + 0.1)

		NAlib.connect("oofspam_loop", Services.RunService.Heartbeat:Connect(function()
			if not _na_env.enabled then
				NAlib.disconnect("oofspam_loop")
				return
			end
			Humanoid:ChangeState(Enum.HumanoidStateType.Dead)
		end))
	end,
})

cmd.register({
	name = "httpspy",
	description = "HTTP Spy",
	callback = function()
		NAmanage.RunURL('https://ltseverydayyou.github.io/Nameless-Admin/httpspy.lua')
	end,
})

cmd.register({
	name = "keystroke",
	description = "Executes a keystroke ui script",
	callback = function()
		NAmanage.RunURL("https://system-exodus.com/scripts/misc-releases/Keystrokes.lua",true)
	end,
})

cmd.register({
	name = "errorchat",
	description = "Makes the chat error appear when roblox chat is slow",
	callback = function()
		for i=1,3 do
			NAlib.LocalPlayerChat("\0","All")
		end
	end,
})

cmd.register({
	name = "clearerror",
	aliases = { "noerror" },
	description = "Clears any current error or disconnected UI immediately",
	callback = function()
		__lt.cm("GuiService", "ClearError")
	end,
})

cmd.register({
	name = "antierror",
	description = "Continuously blocks and clears any future error or disconnected UI",
	callback = function()
		NAlib.disconnect("antierror")
		NAStuff.AntiErrorState = type(NAStuff.AntiErrorState) == "table" and NAStuff.AntiErrorState or {}
		NAStuff.AntiErrorState.clearing = false
		NAlib.connect("antierror", Services.GuiService.ErrorMessageChanged:Connect(function(message)
			const st = NAStuff.AntiErrorState
			if type(st) ~= "table" then
				return
			end
			if st.clearing then
				return
			end
			const msg = tostring(message or "")
			if msg == "" then
				local ok, current = pcall(function()
					return Services.GuiService.ErrorMessage
				end)
				if not ok or tostring(current or "") == "" then
					return
				end
			end
			st.clearing = true
			Spawn(function()
				pcall(function()
					__lt.cm("GuiService", "ClearError")
				end)
				st.clearing = false
			end)
		end))
		DebugNotif("Anti Error is now enabled!", 2)
	end,
})

cmd.register({
	name = "unantierror",
	aliases = { "noantierror" },
	description = "Disables Anti Error",
	callback = function()
		NAlib.disconnect("antierror")
		if type(NAStuff.AntiErrorState) == "table" then
			NAStuff.AntiErrorState.clearing = false
		end
		DebugNotif("Anti Error is now disabled!",2)
	end,
})

-- [[ Body Mods Section ]] --
do
	const chestKey = "\x62\x6f\x6f\x62\x73"
	const hipsKey = "\x61\x73\x73"
	const chestPart = "\x42\x6f\x6f\x62"
	const lowerPart = "\x70\x65\x6e\x69\x73"
	const chestLink = "bodymods_" .. chestKey
	const hipsLink = "bodymods_" .. hipsKey
	const addChest = "bodyModsApply\x42\x6f\x6f\x62\x73"
	const addHips = "bodyModsApply\x41\x73\x73"
	const delChest = "bodyModsRemove\x42\x6f\x6f\x62\x73"
	const delHips = "bodyModsRemove\x41\x73\x73"

	originalIO.bodyModsState = originalIO.bodyModsState or {
		[chestKey] = { active = false, size = 1, conn = nil, ox = 0.5, oy = -0.4, oz = nil, rigs = {}, objs = {} },
		[hipsKey] = { active = false, size = 1, conn = nil, ox = 0.48, oy = nil, oz = nil, rigs = {}, objs = {} },
		pp = { active = false, len = 1, animConn = nil, baseS = nil, baseBL = nil, baseBR = nil, rigs = {}, objs = {} },
		colorConn = nil,
		spawnConn = nil,
		apConn = nil
	}

	const state = originalIO.bodyModsState
	state[chestKey].rigs = type(state[chestKey].rigs) == "table" and state[chestKey].rigs or {}
	state[chestKey].objs = type(state[chestKey].objs) == "table" and state[chestKey].objs or {}
	state[hipsKey].rigs = type(state[hipsKey].rigs) == "table" and state[hipsKey].rigs or {}
	state[hipsKey].objs = type(state[hipsKey].objs) == "table" and state[hipsKey].objs or {}
	state.pp.rigs = type(state.pp.rigs) == "table" and state.pp.rigs or {}
	state.pp.objs = type(state.pp.objs) == "table" and state.pp.objs or {}
	state.folder = (typeof(state.folder) == "Instance" and state.folder.Parent and state.folder) or nil

	const pinkColor = Color3.fromRGB(255, 100, 150)
	const ringColor = Color3.fromRGB(225, 80, 120)
	const BODYMOD_TAIL_STEP = 0.008333333333333333
	const BODYMOD_TAIL_STIFFNESS = 248
	const BODYMOD_TAIL_DAMPING = 12
	const BODYMOD_TAIL_LINEAR_AMPLITUDE = Vector3.new(28, 9, 28)
	const BODYMOD_TAIL_ANGULAR_AMPLITUDE = Vector3.new(0, 8, 0)
	const BODYMOD_TAIL_MOVEMENT_THRESHOLD = 15

	originalIO.bodyModsTailScaleVector = function(value, scale)
		if typeof(scale) == "Vector3" then
			return Vector3.new(value.X * scale.X, value.Y * scale.Y, value.Z * scale.Z)
		end
		local n = tonumber(scale) or 1
		return value * n
	end

	originalIO.bodyModsTailBind = function(rig, pivotPosition, linearScale, angularScale)
		if type(rig) ~= "table" or not rig.root or not rig.target then
			return nil
		end

		local base = rig.base or rig.target.CFrame or CFrame.identity
		local pivot = typeof(pivotPosition) == "Vector3" and pivotPosition or base.Position
		local pivotCFrame = CFrame.new(pivot)
		local pivotOffset = base:ToObjectSpace(pivotCFrame)

		rig.tailPhysics = {
			rootPreviousCFrame = rig.root.CFrame,
			rootPreviousDeltaCFrame = CFrame.identity,
			weldPreviousCFrame = base,
			weldCurrentCFrame = base,
			currentAngle = Vector3.zero,
			angularVelocity = Vector3.zero,
			pivotCFrame = pivotCFrame,
			inversePivotOffsetCFrame = pivotOffset:Inverse(),
			linearAmplitude = originalIO.bodyModsTailScaleVector(BODYMOD_TAIL_LINEAR_AMPLITUDE, linearScale),
			angularAmplitude = originalIO.bodyModsTailScaleVector(BODYMOD_TAIL_ANGULAR_AMPLITUDE, angularScale),
			stiffness = BODYMOD_TAIL_STIFFNESS,
			damping = BODYMOD_TAIL_DAMPING,
			movementDistanceThreshold = BODYMOD_TAIL_MOVEMENT_THRESHOLD,
			accumulator = 0
		}

		rig.target.CFrame = base
		return rig.tailPhysics
	end

	originalIO.bodyModsTailReset = function(rig)
		if type(rig) ~= "table" or not rig.root or not rig.target then
			return
		end
		local sim = rig.tailPhysics
		if type(sim) ~= "table" then
			return
		end
		local base = rig.base or CFrame.identity
		sim.rootPreviousCFrame = rig.root.CFrame
		sim.rootPreviousDeltaCFrame = CFrame.identity
		sim.weldPreviousCFrame = base
		sim.weldCurrentCFrame = base
		sim.currentAngle = Vector3.zero
		sim.angularVelocity = Vector3.zero
		sim.accumulator = 0
		rig.target.CFrame = base
	end

	originalIO.bodyModsTailStep = function(rig)
		local sim = type(rig) == "table" and rig.tailPhysics or nil
		local root = type(rig) == "table" and rig.root or nil
		if type(sim) ~= "table" or not root or not root.Parent then
			return
		end

		local rootCFrame = root.CFrame
		local rootDelta = sim.rootPreviousCFrame:ToObjectSpace(rootCFrame)
		if rootDelta.Position.Magnitude > sim.movementDistanceThreshold then
			rootDelta = rootDelta.Rotation
		end

		local rootDeltaChange = sim.rootPreviousDeltaCFrame:ToObjectSpace(rootDelta)
		local deltaPosition = rootDeltaChange.Position
		local linearAmplitude = sim.linearAmplitude
		local linearInput = Vector3.new(
			deltaPosition.X * linearAmplitude.X,
			deltaPosition.Y * linearAmplitude.Y,
			deltaPosition.Z * linearAmplitude.Z
		)

		local lever = sim.pivotCFrame.Position - sim.weldPreviousCFrame.Position
		local linearTorque = lever:Cross(linearInput)

		local ax, ay, az = rootDeltaChange:ToEulerAnglesXYZ()
		local angularAmplitude = sim.angularAmplitude
		local angularInput = Vector3.new(
			ax * angularAmplitude.X,
			ay * angularAmplitude.Y,
			az * angularAmplitude.Z
		)

		local currentAngle = sim.currentAngle
		local angularVelocity = sim.angularVelocity
		local nextVelocity = angularVelocity - (sim.stiffness * currentAngle + sim.damping * angularVelocity) * BODYMOD_TAIL_STEP
		local nextAngle = currentAngle + nextVelocity * BODYMOD_TAIL_STEP

		sim.currentAngle = nextAngle
		sim.angularVelocity = nextVelocity + linearTorque - angularInput

		local nextCFrame = sim.pivotCFrame
			* CFrame.fromEulerAnglesXYZ(nextAngle.X, nextAngle.Y, nextAngle.Z)
			* sim.inversePivotOffsetCFrame

		sim.rootPreviousCFrame = rootCFrame
		sim.rootPreviousDeltaCFrame = rootDelta
		sim.weldPreviousCFrame = sim.weldCurrentCFrame
		sim.weldCurrentCFrame = nextCFrame
	end

	originalIO.bodyModsTailUpdate = function(rig, dt)
		local sim = type(rig) == "table" and rig.tailPhysics or nil
		if type(sim) ~= "table" or not rig.target then
			return
		end

		dt = math.min(math.max(tonumber(dt) or 0, 0), 0.1)
		sim.accumulator += dt

		while sim.accumulator >= BODYMOD_TAIL_STEP do
			sim.accumulator -= BODYMOD_TAIL_STEP
			originalIO.bodyModsTailStep(rig)
		end

		local alpha = sim.accumulator * 120
		rig.target.CFrame = sim.weldPreviousCFrame:Lerp(sim.weldCurrentCFrame, alpha)
	end

	originalIO.bodyModsDisconnectConnection = function(conn)
		if conn and conn.Connected then
			conn:Disconnect()
		end
		return nil
	end

	originalIO.bodyModsConnectAppearanceLoaded = originalIO.bodyModsConnectAppearanceLoaded or function(object, callback)
		if not object or type(callback) ~= "function" then
			return nil
		end
		local ok, signal = pcall(function()
			return object.CharacterAppearanceLoaded
		end)
		if ok and typeof(signal) == "RBXScriptSignal" then
			return signal:Connect(callback)
		end
		Defer(callback)
		return nil
	end

	originalIO.bodyModsLive = function(inst)
		if typeof(inst) ~= "Instance" then
			return false
		end
		local ok, parent = pcall(function()
			return inst.Parent
		end)
		return ok and parent ~= nil
	end

	originalIO.bodyModsTrack = function(bucket, inst)
		if type(bucket) == "table" and typeof(inst) == "Instance" then
			bucket[#bucket + 1] = inst
		end
		return inst
	end

	originalIO.bodyModsDestroyList = function(list)
		if type(list) ~= "table" then
			return
		end
		for i = #list, 1, -1 do
			const inst = list[i]
			if originalIO.bodyModsLive(inst) then
				pcall(function()
					inst:Destroy()
				end)
			end
			list[i] = nil
		end
	end

	originalIO.bodyModsGetFolder = function()
		local host
		if NAmanage.Helper_EnsureSecureContainer then
			local ok, res = pcall(NAmanage.Helper_EnsureSecureContainer)
			if ok and typeof(res) == "Instance" then
				host = res
			end
		end
		host = host or Services.Workspace
		local folder = state.folder
		if typeof(folder) == "Instance" and folder.Parent then
			if folder.Parent ~= host then
				pcall(function()
					folder.Parent = host
				end)
			end
			return folder
		end
		const found = host:FindFirstChild("NA_BodyMods")
		if found and found:IsA("Folder") then
			state.folder = found
			return found
		end
		folder = InstanceNew("Folder")
		folder.Name = "NA_BodyMods"
		state.folder = folder
		if NAmanage.ESP_HardenVisual then
			pcall(NAmanage.ESP_HardenVisual, folder)
		end
		folder.Parent = host
		return folder
	end

	originalIO.bodyModsIsNamedPart = function(inst, names)
		if typeof(inst) ~= "Instance" or type(names) ~= "table" then
			return false
		end
		local mark
		pcall(function()
			mark = inst:GetAttribute("NA_BodyModPart")
		end)
		return inst:IsA("BasePart") and (names[inst.Name] or (type(mark) == "string" and names[mark]))
	end

	originalIO.bodyModsDestroyOld = function(character, names)
		if type(names) ~= "table" then
			return
		end
		const roots = { character, originalIO.bodyModsGetFolder() }
		for _, root in roots do
			if typeof(root) == "Instance" and root.Parent then
				for _, inst in root:QueryDescendants("BasePart") do
					if originalIO.bodyModsIsNamedPart(inst, names) then
						pcall(function()
							inst:Destroy()
						end)
					end
				end
			end
		end
	end

	originalIO.bodyModsCollectParts = function(names, objs)
		const out = {}
		const seen = {}
		const function add(inst)
			if originalIO.bodyModsIsNamedPart(inst, names) and not seen[inst] then
				seen[inst] = true
				out[#out + 1] = inst
			end
		end
		if type(objs) == "table" then
			for _, inst in objs do
				add(inst)
			end
		end
		const character = originalIO.bodyModsGetCharacter()
		const roots = { character, originalIO.bodyModsGetFolder() }
		for _, root in roots do
			if typeof(root) == "Instance" and root.Parent then
				for _, inst in root:QueryDescendants("BasePart") do
					add(inst)
				end
			end
		end
		return out
	end

	originalIO.bodyModsSetPart = function(part, shape, size, color, name, parent, massless)
		part.Shape = shape
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		pcall(function()
			part.CustomPhysicalProperties = nil
		end)
		part.Name = name
		pcall(function()
			part:SetAttribute("NA_BodyMod", true)
			part:SetAttribute("NA_BodyModPart", name)
			part:SetAttribute("NA_BodyModVisual", true)
			part:SetAttribute("NA_BodyModDeco", massless == true)
		end)
		const character = originalIO.bodyModsGetCharacter()
		part.Parent = parent or character or originalIO.bodyModsGetFolder()
		return part
	end

	originalIO.bodyModsPart = function(shape, size, color, name, parent, massless)
		return originalIO.bodyModsSetPart(InstanceNew("Part"), shape, size, color, name, parent, massless)
	end

	originalIO.bodyModsAttachment = function(parent, name, cf, objs)
		const att = InstanceNew("Attachment")
		att.Name = name
		att.CFrame = cf or CFrame.new()
		att.Parent = parent
		return originalIO.bodyModsTrack(objs, att)
	end

	originalIO.bodyModsNoCollide = function(part, root, objs)
		if not part or not root then
			return nil
		end
		const nc = InstanceNew("NoCollisionConstraint")
		nc.Part0 = part
		nc.Part1 = root
		nc.Parent = part
		return originalIO.bodyModsTrack(objs, nc)
	end

	originalIO.bodyModsRig = function(part, root, localCf, opts, objs)
		opts = type(opts) == "table" and opts or {}
		localCf = localCf or CFrame.new()
		if not part or not root then
			return nil
		end

		const character = originalIO.bodyModsGetCharacter()
		if character and part.Parent ~= character then
			pcall(function()
				part.Parent = character
			end)
		end

		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		pcall(function()
			part.CustomPhysicalProperties = nil
		end)

		const target = originalIO.bodyModsAttachment(root, "NA_BodyModsTailTarget", localCf, objs)
		const rig = {
			part = part,
			root = root,
			target = target,
			base = localCf,
			kids = {},
			cfg = opts
		}
		originalIO.bodyModsSyncRig(rig, true)
		return rig
	end

	originalIO.bodyModsSyncRig = function(rig)
		if type(rig) ~= "table" then
			return
		end
		local root = rig.root or (rig.target and rig.target.Parent)
		local localCf = rig.target and rig.target.CFrame or rig.base or CFrame.new()
		if not root or not root.Parent then
			return
		end
		local worldCf = root.CFrame * localCf
		if rig.part and rig.part.Parent then
			rig.part.CFrame = worldCf
		end
		if type(rig.kids) == "table" then
			for _, link in rig.kids do
				if type(link) == "table" and link.part and link.part.Parent then
					link.part.CFrame = worldCf * (link.cf or CFrame.new())
				end
			end
		end
	end

	originalIO.bodyModsLinkVisual = function(rig, part, cf)
		if type(rig) ~= "table" or not part then
			return nil
		end
		rig.kids = rig.kids or {}
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		pcall(function()
			part.CustomPhysicalProperties = nil
		end)
		const link = { part = part, cf = cf or CFrame.new() }
		rig.kids[#rig.kids + 1] = link
		originalIO.bodyModsSyncRig(rig, true)
		return link
	end

	originalIO.bodyModsWeld = function(part0, part1, objs)
		return nil
	end

	originalIO.bodyModsGetCharacter = function(waitFor)
		const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
		if character or not waitFor then
			return character
		end
		local ok, result = pcall(function()
			return Services.Players.LocalPlayer.Character or Services.Players.LocalPlayer.CharacterAdded:Wait()
		end)
		return ok and result or nil
	end

	originalIO.bodyModsGetHumanoid = function(waitFor)
		const character = originalIO.bodyModsGetCharacter(waitFor)
		if not character then
			return nil
		end
		const humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid or not waitFor then
			return humanoid
		end
		local ok, result = pcall(function()
			return character:WaitForChild("Humanoid", 10)
		end)
		return ok and result or nil
	end

	originalIO.bodyModsWaitFor = function(partNames, timeout, expectedChar)
		const deadline = os.clock() + (timeout or 10)
		while os.clock() < deadline do
			const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
			if expectedChar and character ~= expectedChar then return nil end
			if character then
				for _, name in partNames do
					const part = character:FindFirstChild(name)
					if part and part:IsA("BasePart") then
						return part
					end
				end
			end
			Wait(0.05)
		end
		return nil
	end

	originalIO.bodyModsGetTorso = function(chestMode)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return nil
		end
		const names = if chestMode then {"UpperTorso", "Torso"} elseif humanoid.RigType == Enum.HumanoidRigType.R15 then {"LowerTorso"} else {"Torso"}
		return originalIO.bodyModsWaitFor(names, 5, character)
	end

	originalIO.bodyModsGetSkinColor = function()
		const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
		if not character then
			return Color3.new(1, 0.8, 0.6)
		end
		for _, name in { "LeftUpperArm", "Left Arm", "RightUpperArm", "Right Arm", "LeftUpperLeg", "Left Leg", "UpperTorso", "Torso" } do
			const part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				return part.Color
			end
		end
		return Color3.new(1, 0.8, 0.6)
	end

	originalIO.bodyModsAnyActive = function()
		return state[chestKey].active or state[hipsKey].active or state.pp.active
	end

	originalIO.bodyModsDisconnectColorWatcher = function()
		state.colorConn = originalIO.bodyModsDisconnectConnection(state.colorConn)
		NAlib.disconnect("bodymods_color")
	end

	originalIO.bodyModsEnsureColorWatcher = function()
		if not originalIO.bodyModsAnyActive() then
			originalIO.bodyModsDisconnectColorWatcher()
			return
		end
		if state.colorConn and state.colorConn.Connected then
			return
		end
		state.colorConn = NAlib.reconnect("bodymods_color", Services.RunService.Heartbeat:Connect(function()
			if not originalIO.bodyModsAnyActive() then
				originalIO.bodyModsDisconnectColorWatcher()
				return
			end
			const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
			if not character then
				return
			end
			const skin = originalIO.bodyModsGetSkinColor()
			const roots = { character, state.folder }
			for _, root in roots do
				if typeof(root) == "Instance" and root.Parent then
					for _, inst in root:QueryDescendants("BasePart") do
						if not inst:IsA("BasePart") then continue end
						if inst.Name == chestPart or inst.Name == "Cheek" or inst.Name == "Balls" or (inst.Name == lowerPart and inst:IsA("Part") and inst.Shape == Enum.PartType.Cylinder) then
							if inst.Color ~= skin then
								inst.Color = skin
							end
						elseif inst.Name == "Nipple" or (inst.Name == lowerPart and inst:IsA("Part") and inst.Shape == Enum.PartType.Ball) then
							if inst.Color ~= pinkColor then
								inst.Color = pinkColor
							end
						end
					end
					for _, inst in root:QueryDescendants("Frame") do
						if inst:IsA("Frame") and inst.Name == "Disk" and inst.BackgroundColor3 ~= ringColor then
							inst.BackgroundColor3 = ringColor
						end
					end
				end
			end
		end))
	end

	originalIO.bodyModsOnAppearanceLoaded = function()
		Defer(function()
			const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
			if not character then
				return
			end
			const skin = originalIO.bodyModsGetSkinColor()
			const roots = { character, state.folder }
			for _, root in roots do
				if typeof(root) == "Instance" and root.Parent then
					for _, inst in root:QueryDescendants("BasePart") do
						if not inst:IsA("BasePart") then continue end
						if inst.Name == chestPart or inst.Name == "Cheek" or inst.Name == "Balls" or (inst.Name == lowerPart and inst:IsA("Part") and inst.Shape == Enum.PartType.Cylinder) then
							if inst.Color ~= skin then
								inst.Color = skin
							end
						end
					end
				end
			end
		end)
	end

	originalIO.bodyModsAppear = function(parts, scale, time)
		const tweenInfo = TweenInfo.new(time or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		for _, part in parts do
			if part and part:IsA("BasePart") then
				const target = part.Size
				part.Transparency = 1
				part.Size = target * (scale or 0.2)
				__lt.cm("TweenService", "Create", part, tweenInfo, { Transparency = 0, Size = target }):Play()
			end
		end
	end

	originalIO.bodyModsRigCfg = function(sizeScale, kind)
		local scale = math.clamp(tonumber(sizeScale) or 1, 0.3, 3)
		if kind == "heavy" then
			return { linearScale = 0.72 + scale * 0.08, angularScale = 0.78 + scale * 0.05 }
		elseif kind == "loose" then
			return { linearScale = 0.98 + scale * 0.10, angularScale = 0.96 + scale * 0.08 }
		end
		return { linearScale = 0.86 + scale * 0.08, angularScale = 0.88 + scale * 0.06 }
	end

	originalIO[addChest] = function(size)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return
		end
		const torso = originalIO.bodyModsGetTorso(true)
		if not torso then
			return
		end

		state[chestKey].conn = originalIO.bodyModsDisconnectConnection(state[chestKey].conn)
		NAlib.disconnect(chestLink)
		originalIO.bodyModsDestroyList(state[chestKey].objs)
		state[chestKey].rigs = {}
		state[chestKey].objs = {}
		originalIO.bodyModsDestroyOld(character, { [chestPart] = true, Nipple = true })

		const bodyParent = character
		const skin = originalIO.bodyModsGetSkinColor()
		const sizeScale = math.clamp(size / 4, 0.3, 2)
		const baseSize = Vector3.new(1.72, 1.54, 1.42)
		const baseNipple = Vector3.new(0.19, 0.19, 0.19)
		const chestSize = Vector3.new(
			baseSize.X * size * (1.08 + sizeScale * 0.13),
			baseSize.Y * size * (1.05 + sizeScale * 0.11),
			baseSize.Z * size * (1.04 + sizeScale * 0.15)
		)
		const nippleSize = Vector3.new(
			baseNipple.X * size * (1.05 + sizeScale * 0.10),
			baseNipple.Y * size * (1.05 + sizeScale * 0.10),
			baseNipple.Z * size * (0.98 + sizeScale * 0.09)
		)
		const popForward = 0.035
		const torsoFront = torso.Size.Z * 0.5
		state[chestKey].ox = math.clamp(torso.Size.X * 0.24 + chestSize.X * 0.145, 0.46, math.max(0.72, torso.Size.X * 0.56))
		state[chestKey].oy = torso.Size.Y * 0.14 + chestSize.Y * 0.055
		state[chestKey].oz = -(torsoFront + math.max(0.14, (chestSize.Z * 0.5) * 0.66) - 0.025)

		const function offsetToFront(sphereSize, attachSize)
			const sphereRadius = (sphereSize and sphereSize.Z or baseSize.Z) * 0.5
			const attachRadius = (attachSize and attachSize.Z or baseNipple.Z) * 0.5
			return math.max(sphereRadius - attachRadius * 0.5 - 0.005, 0)
		end

		const function createHalf(side)
			const orb = originalIO.bodyModsTrack(state[chestKey].objs, originalIO.bodyModsPart(Enum.PartType.Ball, chestSize, skin, chestPart, bodyParent, false))
			const base = CFrame.new(side * state[chestKey].ox, state[chestKey].oy, state[chestKey].oz)
			const cfg = originalIO.bodyModsRigCfg(sizeScale, "heavy")
			const rig = originalIO.bodyModsRig(orb, torso, base, cfg, state[chestKey].objs)
			if rig then
				const pivot = (base * CFrame.new(0, 0, chestSize.Z * 0.34)).Position
				originalIO.bodyModsTailBind(rig, pivot, cfg.linearScale, cfg.angularScale)
			end

			const nipple = originalIO.bodyModsTrack(state[chestKey].objs, originalIO.bodyModsPart(Enum.PartType.Ball, nippleSize, pinkColor, "Nipple", bodyParent, true))
			const nippleCf = CFrame.new(0, 0, -(offsetToFront(orb.Size, nipple.Size) + popForward))
			nipple.CFrame = orb.CFrame * nippleCf
			originalIO.bodyModsLinkVisual(rig, nipple, nippleCf)

			const areola = InstanceNew("SurfaceGui")
			areola.Name = "Areola"
			areola.Face = Enum.NormalId.Front
			areola.Adornee = orb
			areola.AlwaysOnTop = false
			areola.LightInfluence = 1
			areola.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			areola.PixelsPerStud = 120
			areola.ZOffset = 0.01
			areola.Parent = orb
			originalIO.bodyModsTrack(state[chestKey].objs, areola)

			const areolaScale = math.clamp(math.max(nippleSize.Y * 2.55, nippleSize.Z * 2.55) / math.max(orb.Size.Y, orb.Size.Z), 0.22, 0.48)
			const disk = InstanceNew("Frame")
			disk.Name = "Disk"
			disk.AnchorPoint = Vector2.new(0.5, 0.5)
			disk.Position = UDim2.fromScale(0.5, 0.5)
			disk.Size = UDim2.fromScale(areolaScale, areolaScale)
			disk.BackgroundColor3 = ringColor
			disk.BorderSizePixel = 0
			disk.Parent = areola

			const corner = InstanceNew("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = disk

			return rig, orb, nipple
		end

		local leftRig, left, leftNipple = createHalf(-1)
		local rightRig, right, rightNipple = createHalf(1)
		state[chestKey].rigs = { leftRig, rightRig }
		state[chestKey].size = size
		state[chestKey].active = true
		state[chestKey].conn = NAlib.reconnect(chestLink, Services.RunService.RenderStepped:Connect(function(dt)
			const currentChar = originalIO.bodyModsGetCharacter()
			if not currentChar or not currentChar.Parent then
				return
			end
			for _, rig in state[chestKey].rigs do
				if rig and rig.root and rig.root.Parent then
					originalIO.bodyModsTailUpdate(rig, dt)
					originalIO.bodyModsSyncRig(rig)
				end
			end
		end))

		originalIO.bodyModsAppear({ left, right, leftNipple, rightNipple }, 0.35, 0.22)
		originalIO.bodyModsEnsureColorWatcher()
		originalIO.bodyModsConnectAppearanceLoaded(Services.Players.LocalPlayer, originalIO.bodyModsOnAppearanceLoaded)
		originalIO.bodyModsEnsureSpawnConnection()
		DebugNotif("\x42\x6f\x6f\x62\x73 "..tostring(size),1.5)
	end

	originalIO[delChest] = function()
		const character = originalIO.bodyModsGetCharacter()
		state[chestKey].conn = originalIO.bodyModsDisconnectConnection(state[chestKey].conn)
		NAlib.disconnect(chestLink)
		state[chestKey].active = false
		state[chestKey].rigs = {}
		const oldObjs = state[chestKey].objs
		state[chestKey].objs = {}
		const toFade = originalIO.bodyModsCollectParts({ [chestPart] = true, Nipple = true }, oldObjs)
		for _, part in toFade do
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			__lt.cm("TweenService", "Create", part, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		end
		Delay(0.24, function()
			originalIO.bodyModsDestroyList(oldObjs)
			if character then
				originalIO.bodyModsDestroyOld(character, { [chestPart] = true, Nipple = true })
			end
		end)
		originalIO.bodyModsEnsureColorWatcher()
		DebugNotif("\x42\x6f\x6f\x62\x73 Removed",1.5)
	end

	originalIO[addHips] = function(size)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return
		end
		const torso = originalIO.bodyModsGetTorso(false)
		if not torso then
			return
		end

		state[hipsKey].conn = originalIO.bodyModsDisconnectConnection(state[hipsKey].conn)
		NAlib.disconnect(hipsLink)
		originalIO.bodyModsDestroyList(state[hipsKey].objs)
		state[hipsKey].rigs = {}
		state[hipsKey].objs = {}
		originalIO.bodyModsDestroyOld(character, { Cheek = true, Hip = true })

		const bodyParent = character
		const skin = originalIO.bodyModsGetSkinColor()
		const sizeScale = math.clamp(size / 4, 0.3, 2)
		const baseSize = Vector3.new(1.58, 1.48, 1.36)
		const cheekSize = Vector3.new(
			baseSize.X * size * (1.06 + sizeScale * 0.10),
			baseSize.Y * size * (1.04 + sizeScale * 0.07),
			baseSize.Z * size * (1.05 + sizeScale * 0.13)
		)
		const radius = cheekSize.Y * 0.5
		state[hipsKey].ox = math.clamp(torso.Size.X * 0.25 + cheekSize.X * 0.135, 0.46, math.max(0.70, torso.Size.X * 0.55))
		state[hipsKey].oy = (humanoid.RigType == Enum.HumanoidRigType.R15) and (torso.Size.Y * 0.30 + cheekSize.Y * 0.035) or (-(0.66 + cheekSize.Y * 0.05))
		state[hipsKey].oz = torso.Size.Z * 0.42 + radius * 0.41

		const function createCheek(side)
			const cheek = originalIO.bodyModsTrack(state[hipsKey].objs, originalIO.bodyModsPart(Enum.PartType.Ball, cheekSize, skin, "Cheek", bodyParent, false))
			const base = CFrame.new(side * state[hipsKey].ox, state[hipsKey].oy, state[hipsKey].oz)
			const cfg = originalIO.bodyModsRigCfg(sizeScale, "loose")
			const rig = originalIO.bodyModsRig(cheek, torso, base, cfg, state[hipsKey].objs)
			if rig then
				const pivot = (base * CFrame.new(0, 0, -cheekSize.Z * 0.34)).Position
				originalIO.bodyModsTailBind(rig, pivot, cfg.linearScale, cfg.angularScale)
			end
			return rig, cheek
		end


		local leftRig, left = createCheek(-1)
		local rightRig, right = createCheek(1)
		state[hipsKey].rigs = { leftRig, rightRig }
		state[hipsKey].size = size
		state[hipsKey].active = true
		state[hipsKey].conn = NAlib.reconnect(hipsLink, Services.RunService.RenderStepped:Connect(function(dt)
			const currentChar = originalIO.bodyModsGetCharacter()
			if not currentChar or not currentChar.Parent then
				return
			end
			for _, rig in state[hipsKey].rigs do
				if rig and rig.root and rig.root.Parent then
					originalIO.bodyModsTailUpdate(rig, dt)
					originalIO.bodyModsSyncRig(rig)
				end
			end
		end))

		originalIO.bodyModsAppear({ left, right }, 0.35, 0.22)
		originalIO.bodyModsEnsureColorWatcher()
		originalIO.bodyModsConnectAppearanceLoaded(Services.Players.LocalPlayer, originalIO.bodyModsOnAppearanceLoaded)
		originalIO.bodyModsEnsureSpawnConnection()
		DebugNotif("\x41\x73\x73 "..tostring(size),1.5)
	end

	originalIO[delHips] = function()
		const character = originalIO.bodyModsGetCharacter()
		state[hipsKey].conn = originalIO.bodyModsDisconnectConnection(state[hipsKey].conn)
		NAlib.disconnect(hipsLink)
		state[hipsKey].active = false
		state[hipsKey].rigs = {}
		const oldObjs = state[hipsKey].objs
		state[hipsKey].objs = {}
		const toFade = originalIO.bodyModsCollectParts({ Cheek = true, Hip = true }, oldObjs)
		for _, part in toFade do
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			__lt.cm("TweenService", "Create", part, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		end
		Delay(0.24, function()
			originalIO.bodyModsDestroyList(oldObjs)
			if character then
				originalIO.bodyModsDestroyOld(character, { Cheek = true, Hip = true })
			end
		end)
		originalIO.bodyModsEnsureColorWatcher()
		DebugNotif("\x41\x73\x73 Removed",1.5)
	end

	originalIO.bodyModsApplyPP = function(length)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return
		end
		const torso = originalIO.bodyModsGetTorso(false)
		if not torso then
			return
		end

		state.pp.animConn = originalIO.bodyModsDisconnectConnection(state.pp.animConn)
		NAlib.disconnect("bodymods_pp")
		originalIO.bodyModsDestroyList(state.pp.objs)
		state.pp.rigs = {}
		state.pp.objs = {}
		originalIO.bodyModsDestroyOld(character, { Balls = true, [lowerPart] = true })

		local value = tonumber(length) or state.pp.len or 1
		value = math.clamp(value, 0.5, 6)
		state.pp.len = value

		const bodyParent = character
		const skin = originalIO.bodyModsGetSkinColor()
		const shaftLength = 1.42 + value * 0.85
		const shaftRadius = math.clamp(0.34 + value * 0.042, 0.35, 0.58)
		const ballRadius = math.clamp(0.49 + value * 0.042, 0.50, 0.78)
		const tipRadius = math.clamp(shaftRadius * 1.24, 0.39, 0.65)
		const lenScale = math.clamp(value / 2, 0.45, 3)
		const offsetY = (humanoid.RigType == Enum.HumanoidRigType.R15) and -0.98 or -1.40
		const scrotumSpread = math.clamp(ballRadius * 0.44, 0.21, 0.36)
		const shaftBaseOffset = (humanoid.RigType == Enum.HumanoidRigType.R15) and 0.46 or 0.62
		const shaftBaseZ = -(torso.Size.Z * 0.5 + shaftRadius * 0.11)
		const shaftForwardBias = math.max(0, shaftLength * 0.5 - shaftRadius * 0.88)

		const leftBall = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Ball, Vector3.new(ballRadius * 2, ballRadius * 2.08, ballRadius * 1.98), skin, "Balls", bodyParent, false))
		const rightBall = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Ball, Vector3.new(ballRadius * 2, ballRadius * 2.08, ballRadius * 1.98), skin, "Balls", bodyParent, false))
		const shaft = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Cylinder, Vector3.new(shaftLength, shaftRadius * 2, shaftRadius * 2), skin, lowerPart, bodyParent, false))
		const tip = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Ball, Vector3.new(tipRadius * 2.15, tipRadius * 2.05, tipRadius * 2.05), pinkColor, lowerPart, bodyParent, true))

		state.pp.baseBL = CFrame.new(-scrotumSpread, offsetY, -0.74 - shaftRadius * 0.46)
		state.pp.baseBR = CFrame.new(scrotumSpread, offsetY, -0.74 - shaftRadius * 0.46)
		state.pp.baseS = CFrame.new(0, offsetY + shaftBaseOffset, shaftBaseZ) * CFrame.Angles(0, math.rad(270), 0) * CFrame.new(-shaftForwardBias, 0, 0)

		const ballCfg = originalIO.bodyModsRigCfg(lenScale, "loose")
		const shaftCfg = originalIO.bodyModsRigCfg(lenScale, "heavy")
		const leftRig = originalIO.bodyModsRig(leftBall, torso, state.pp.baseBL, ballCfg, state.pp.objs)
		const rightRig = originalIO.bodyModsRig(rightBall, torso, state.pp.baseBR, ballCfg, state.pp.objs)
		const shaftRig = originalIO.bodyModsRig(shaft, torso, state.pp.baseS, shaftCfg, state.pp.objs)
		if leftRig then
			const pivot = (state.pp.baseBL * CFrame.new(0, ballRadius * 0.46, ballRadius * 0.16)).Position
			originalIO.bodyModsTailBind(leftRig, pivot, ballCfg.linearScale, ballCfg.angularScale)
		end
		if rightRig then
			const pivot = (state.pp.baseBR * CFrame.new(0, ballRadius * 0.46, ballRadius * 0.16)).Position
			originalIO.bodyModsTailBind(rightRig, pivot, ballCfg.linearScale, ballCfg.angularScale)
		end
		if shaftRig then
			const pivot = (state.pp.baseS * CFrame.new(shaftLength * 0.48, 0, 0)).Position
			originalIO.bodyModsTailBind(shaftRig, pivot, shaftCfg.linearScale, shaftCfg.angularScale)
		end
		const tipCf = CFrame.new(-shaftLength * 0.5, 0, 0)
		tip.CFrame = shaft.CFrame * tipCf
		originalIO.bodyModsLinkVisual(shaftRig, tip, tipCf)

		state.pp.rigs = { shaft = shaftRig, left = leftRig, right = rightRig }
		state.pp.active = true
		state.pp.animConn = NAlib.reconnect("bodymods_pp", Services.RunService.RenderStepped:Connect(function(dt)
			const currentChar = originalIO.bodyModsGetCharacter()
			if not currentChar or not currentChar.Parent then
				return
			end
			if state.pp.rigs then
				for _, rig in { state.pp.rigs.shaft, state.pp.rigs.left, state.pp.rigs.right } do
					if rig and rig.root and rig.root.Parent then
						originalIO.bodyModsTailUpdate(rig, dt)
						originalIO.bodyModsSyncRig(rig)
					end
				end
			end
		end))

		originalIO.bodyModsAppear({ leftBall, rightBall, shaft, tip }, 0.35, 0.22)
		originalIO.bodyModsEnsureColorWatcher()
		originalIO.bodyModsConnectAppearanceLoaded(Services.Players.LocalPlayer, originalIO.bodyModsOnAppearanceLoaded)
		originalIO.bodyModsEnsureSpawnConnection()
		DebugNotif("\x70\x65\x6e\x69\x73 "..tostring(value),1.5)
	end

	originalIO.bodyModsRemovePP = function()
		const character = originalIO.bodyModsGetCharacter()
		state.pp.animConn = originalIO.bodyModsDisconnectConnection(state.pp.animConn)
		NAlib.disconnect("bodymods_pp")
		state.pp.active = false
		state.pp.rigs = {}
		const oldObjs = state.pp.objs
		state.pp.objs = {}
		const toFade = originalIO.bodyModsCollectParts({ Balls = true, [lowerPart] = true }, oldObjs)
		for _, part in toFade do
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			__lt.cm("TweenService", "Create", part, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		end
		Delay(0.24, function()
			originalIO.bodyModsDestroyList(oldObjs)
			if character then
				originalIO.bodyModsDestroyOld(character, { Balls = true, [lowerPart] = true })
			end
		end)
		state.pp.baseS = nil
		state.pp.baseBL = nil
		state.pp.baseBR = nil
		originalIO.bodyModsEnsureColorWatcher()
		DebugNotif("PP Removed",1.5)
	end

	originalIO.bodyModsReapplyOnSpawn = function(newCharacter)
		state.spawnSeq = (state.spawnSeq or 0) + 1
		if not (state[chestKey].active or state[hipsKey].active or state.pp.active) then return end
		const seq = state.spawnSeq
		const function current()
			const player = Services.Players.LocalPlayer
			return state.spawnSeq == seq and player and player.Character == newCharacter and newCharacter.Parent ~= nil
		end
		Defer(function()
			local humanoid
			const deadline = os.clock() + 10
			while current() and os.clock() < deadline do
				humanoid = newCharacter:FindFirstChildOfClass("Humanoid")
				if humanoid then break end
				if not (state[chestKey].active or state[hipsKey].active or state.pp.active) then return end
				Wait(0.05)
			end
			if not humanoid or not current() then return end
			const lowerNames = humanoid.RigType == Enum.HumanoidRigType.R15 and {"LowerTorso"} or {"Torso"}
			if state[chestKey].active then
				Defer(function()
					if current() and originalIO.bodyModsWaitFor({"UpperTorso", "Torso"}, 10, newCharacter) and current() and state[chestKey].active then
						originalIO[addChest](state[chestKey].size or 1)
					end
				end)
			end
			if state[hipsKey].active then
				Defer(function()
					if current() and originalIO.bodyModsWaitFor(lowerNames, 10, newCharacter) and current() and state[hipsKey].active then
						originalIO[addHips](state[hipsKey].size or 1)
					end
				end)
			end
			if state.pp.active then
				Defer(function()
					if current() and originalIO.bodyModsWaitFor(lowerNames, 10, newCharacter) and current() and state.pp.active then
						originalIO.bodyModsApplyPP(state.pp.len or 1)
					end
				end)
			end
		end)
	end

	originalIO.bodyModsEnsureSpawnConnection = function()
		if state.spawnConn and state.spawnConn.Connected then
			return
		end
		state.spawnConn = NAlib.reconnect("bodymods_spawn", Services.Players.LocalPlayer.CharacterAdded:Connect(originalIO.bodyModsReapplyOnSpawn))
	end

	originalIO.bodyModsEnsurePlayerAppearanceHook = function()
		state.apConn = originalIO.bodyModsDisconnectConnection(state.apConn)
		state.apConn = originalIO.bodyModsConnectAppearanceLoaded(Services.Players.LocalPlayer, originalIO.bodyModsOnAppearanceLoaded)
	end

	originalIO.bodyModsEnsurePlayerAppearanceHook()
	originalIO.bodyModsEnsureSpawnConnection()

	cmd.register({
		name = "\x62\x6f\x6f\x62\x73",
		aliases = { "\x62\x6f\x6f\x62\x69\x65\x73" },
		description = "\x42\x6f\x6f\x62\x73",
		usage = "\x62\x6f\x6f\x62\x73 <size> (\x62\x6f\x6f\x62\x69\x65\x73)",
		requiresArguments = true,
		sfwRestricted = true,
		callback = function(arg)
			local value = tonumber(arg) or state[chestKey].size or 1
			value = math.clamp(value, 1, 8)
			originalIO[addChest](value)
		end,
	})

	cmd.register({
		name = "\x75\x6e\x62\x6f\x6f\x62\x73",
		aliases = { "\x75\x6e\x62\x6f\x6f\x62\x69\x65\x73", "\x6e\x6f\x62\x6f\x6f\x62\x73", "\x6e\x6f\x62\x6f\x6f\x62\x69\x65\x73" },
		description = "\x42\x6f\x6f\x62\x73",
		usage = "\x75\x6e\x62\x6f\x6f\x62\x73 (\x75\x6e\x62\x6f\x6f\x62\x69\x65\x73,\x6e\x6f\x62\x6f\x6f\x62\x73,\x6e\x6f\x62\x6f\x6f\x62\x69\x65\x73)",
		sfwRestricted = true,
		callback = function()
			originalIO[delChest]()
		end,
	})

	cmd.register({
		name = "\x61\x73\x73",
		aliases = { "booty" },
		description = "\x41\x73\x73",
		usage = "\x61\x73\x73 <size> (booty)",
		requiresArguments = true,
		sfwRestricted = true,
		callback = function(arg)
			local value = tonumber(arg) or state[hipsKey].size or 1
			value = math.clamp(value, 1, 8)
			originalIO[addHips](value)
		end,
	})

	cmd.register({
		name = "\x75\x6e\x61\x73\x73",
		aliases = { "\x6e\x6f\x61\x73\x73" },
		description = "\x41\x73\x73",
		usage = "\x75\x6e\x61\x73\x73 (\x6e\x6f\x61\x73\x73)",
		sfwRestricted = true,
		callback = function()
			originalIO[delHips]()
		end,
	})

	cmd.register({
		name = "\x70\x65\x6e\x69\x73",
		aliases = { "pp" },
		description = "\x70\x65\x6e\x69\x73",
		usage = "\x70\x65\x6e\x69\x73 <length> (pp)",
		requiresArguments = true,
		sfwRestricted = true,
		callback = function(arg)
			local value = tonumber(arg) or state.pp.len or 1
			value = math.clamp(value, 0.5, 6)
			originalIO.bodyModsApplyPP(value)
		end,
	})

	cmd.register({
		name = "\x75\x6e\x70\x65\x6e\x69\x73",
		aliases = { "unpp", "\x6e\x6f\x70\x65\x6e\x69\x73", "nopp" },
		description = "\x70\x65\x6e\x69\x73",
		usage = "\x75\x6e\x70\x65\x6e\x69\x73 (unpp,\x6e\x6f\x70\x65\x6e\x69\x73,nopp)",
		sfwRestricted = true,
		callback = function()
			originalIO.bodyModsRemovePP()
		end,
	})
end

-- [[ NPC SECTION ]] --
cmd.register({
	name = "flingnpcs",
	description = "Flings NPCs",
	callback = function()
		const npcs = {}

		const function disappear(hum)
			if CheckIfNPC(hum.Parent) then
				Insert(npcs,{hum,hum.HipHeight})
				hum.HipHeight = 1024
			end
		end
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			disappear(hum)
		end
	end,
})

NAmanage.NPCFollowStep = function()
	const char = getChar()
	const root = char and getRoot(char)
	if not root then return end
	const pos = root.Position
	for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		if CheckIfNPC(hum.Parent) then
			hum:MoveTo(pos)
		end
	end
end

cmd.register({
	name = "npcfollow",
	description = "Makes NPCS follow you",
	callback = NAmanage.NPCFollowStep,
})

npcfollowloop = false
cmd.register({
	name = "loopnpcfollow",
	description = "Makes NPCS follow you in a loop",
	callback = function()
		npcfollowloop = true
		repeat
			Wait(0.1)
			NAmanage.NPCFollowStep()
		until not npcfollowloop
	end,
})

cmd.register({
	name = "unloopnpcfollow",
	description = "Makes NPCS not follow you in a loop",
	callback = function()
		npcfollowloop = false
	end,
})

cmd.register({
	name = "sitnpcs",
	description = "Makes NPCS sit",
	callback = function()
		const npcs = {}

		const function disappear(hum)
			if CheckIfNPC(hum.Parent) then
				Insert(npcs,{hum,hum.HipHeight})
				const rootPart = getRoot(hum.Parent)
				if rootPart then
					hum.Sit = true
				end
			end
		end
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			disappear(hum)
		end
	end,
})

cmd.register({
	name = "unsitnpcs",
	description = "Makes NPCS unsit",
	callback = function()
		const npcs = {}

		const function disappear(hum)
			if CheckIfNPC(hum.Parent) then
				Insert(npcs,{hum,hum.HipHeight})
				const rootPart = getRoot(hum.Parent)
				if rootPart then
					hum.Sit = true
				end
			end
		end
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			disappear(hum)
		end
	end,
})

cmd.register({
	name = "killnpcs",
	description = "Kills NPCs",
	callback = function()
		const npcs = {}

		const function disappear(hum)
			if CheckIfNPC(hum.Parent) then
				Insert(npcs,{hum,hum.HipHeight})
				const rootPart = getRoot(hum.Parent)
				if rootPart then
					hum.Health = 0
				end
			end
		end
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			disappear(hum)
		end
	end,
})

cmd.register({
	name = "npcwalkspeed",
	aliases = { "npcws" },
	description = "Sets all NPC WalkSpeed to <speed> (default 16)",
	usage = "npcwalkspeed <speed>",
	requiresArguments = true,
	callback = function(speedStr)
		const speed = tonumber(speedStr) or 16
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			if CheckIfNPC(hum.Parent) then
				const root = getRoot(hum.Parent)
				if root then hum.WalkSpeed = speed end
			end
		end
	end,
})

cmd.register({
	name = "npcjumppower",
	aliases = { "npcjp" },
	description = "Sets all NPC JumpPower to <power> (default 50)",
	usage = "npcjumppower <power>",
	requiresArguments = true,
	callback = function(powerStr)
		const power=tonumber(powerStr) or 50
		for _,hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			if CheckIfNPC(hum.Parent) then
				const root=getRoot(hum.Parent)
				if root then hum.JumpPower=power end
			end
		end
	end,
})

cmd.register({
	name = "bringnpcs",
	description = "Brings NPCs",
	usage = "bringnpcs [distance]",
	callback = function(...)
		const char = getChar()
		const root = char and getRoot(char)
		if not root then return end
		const dist = NAmanage.parseBringDistance({...}, 0)
		const cf = NAmanage.bringOffsetCFrame(root.CFrame, dist)
		for _, model in NAmanage.NPCArgAll() do
			NAmanage.PivotRigRoot(model, cf)
		end
	end,
})

npcCache = {}
NAStuff._npcBringParts = {}
NAmanage.NPCBringStop = function()
	NAlib.disconnect("loopbringnpcs")
	for model, cache in NAStuff._npcBringParts do
		cache:Disconnect()
		NAStuff._npcBringParts[model] = nil
	end
	table.clear(npcCache)
end
NAmanage.RegisterUnloadCleanup("npc_bring_cleanup", NAmanage.NPCBringStop)

cmd.register({
	name = "loopbringnpcs",
	aliases = { "lbnpcs", "loopbnpcs", "lbringnpcs", "lbringnpc", "loopbringnpc" },
	description = "Loops NPC bringing",
	usage = "loopbringnpcs [distance] (lbnpcs, loopbnpcs, lbringnpcs)",
	callback = function(...)
		const args = {...}
		const distance = NAmanage.parseBringDistance(args, 0)
		NAmanage.NPCBringStop()
		for _, model in NAmanage.NPCArgAll() do
			Insert(npcCache, model)
			NAStuff._npcBringParts[model] = NAmanage.CreatePartCache(model)
		end
		NAlib.connect("loopbringnpcs", Services.RunService.PreSimulation:Connect(function()
			const char = getChar()
			const localRoot = char and getRoot(char)
			const cf = localRoot and NAmanage.bringOffsetCFrame(localRoot.CFrame, distance)
			local w = 1
			for _, model in npcCache do
				const cache = NAStuff._npcBringParts[model]
				const hum = model:FindFirstChildOfClass("Humanoid")
				if cache and cache.Connected and model:IsDescendantOf(Services.Workspace)
					and ((hum and hum.Health > 0) or (not hum and NAmanage.HasRigParts(model))) then
					npcCache[w] = model
					w += 1
					if model ~= char then
						if cf then NAmanage.PivotRigRoot(model, cf) end
						for part in cache.parts do
							if part.Parent and part.CanCollide then part.CanCollide = false end
						end
					end
				elseif cache then
					cache:Disconnect()
					NAStuff._npcBringParts[model] = nil
				end
			end
			for i = w, #npcCache do npcCache[i] = nil end
			for model, cache in NAStuff._npcBringParts do
				if not model:IsDescendantOf(Services.Workspace) or not cache.Connected then
					cache:Disconnect()
					NAStuff._npcBringParts[model] = nil
				end
			end
		end))
	end,
})

cmd.register({
	name = "unloopbringnpcs",
	aliases = { "unlbnpcs", "unloopbnpcs", "unlbringnpcs", "unlbringnpc", "unloopbringnpc" },
	description = "Stops NPC bring loop",
	usage = "unloopbringnpcs (unlbnpcs, unloopbnpcs, unlbringnpcs)",
	callback = NAmanage.NPCBringStop,
})

cmd.register({
	name = "gotonpcs",
	description = "Teleports to each NPC",
	callback = function()
		const npcs = NAmanage.NPCArgAll()
		SpawnCall(function()
			const char = getChar()
			if not char then return end
			for _, model in npcs do
				const root = model.Parent and getRoot(model)
				if root then
					NAmanage.PivotRigRoot(char, root.CFrame + Vector3.new(0, 3, 0))
				end
			end
		end)
	end,
})

NAStuff.NPCControl = {
	Enabled = false,
	Connection = nil,
	CurrentTarget = nil,
	MoveCooldown = 0
}

NPCControl = NAStuff.NPCControl

cmd.register({
	name = "actnpc",
	description = "Start acting like an NPC",
	callback = function()
		if NPCControl.Enabled then return end
		NPCControl.Enabled = true

		const function moveToRandom()
			const char = LocalPlayer.Character
			const hum = getHum()
			const root = getRoot(char)
			if not (char and hum and root) then return end

			const randomOffset = Vector3.new(math.random(-30, 30), 0, math.random(-30, 30))
			const targetPos = root.Position + randomOffset

			NPCControl.CurrentTarget = targetPos
			hum:MoveTo(targetPos)

			DebugNotif("Moving to: "..Format("X: %.0f, Y: %.0f, Z: %.0f", targetPos.X, targetPos.Y, targetPos.Z), 1.5)
		end

		NPCControl.Connection = NAlib.reconnect("actnpc_loop", Services.RunService.Heartbeat:Connect(function(dt)
			const char = LocalPlayer.Character
			const hum = getHum()
			const root = getRoot(char)
			if not (char and hum and root) then return end

			NPCControl.MoveCooldown=NPCControl.MoveCooldown - dt
			NPCControl._jumpCooldown = (NPCControl._jumpCooldown or 0) - dt
			NPCControl._moveTimeout = (NPCControl._moveTimeout or 0) + dt

			if hum.Sit then
				DebugNotif("Sitting detected — jumping to escape", 1.5)
				hum.Sit = false
				NAmanage.LaunchHumanoid(hum, root)
				NPCControl._jumpCooldown = 1.5
				return
			end

			if NPCControl.CurrentTarget and (root.Position - NPCControl.CurrentTarget).Magnitude < 2 then
				DebugNotif("Reached target", 1.5)
				NPCControl.CurrentTarget = nil
			end

			if not NPCControl.CurrentTarget or NPCControl._moveTimeout > 5 then
				if NPCControl._moveTimeout > 5 then
					DebugNotif("Stuck — retrying new path", 1.5)
				end
				if NPCControl.MoveCooldown <= 0 then
					moveToRandom()
					NPCControl.MoveCooldown = math.random(2, 4)
					NPCControl._moveTimeout = 0
				end
			end

			const forward = root.CFrame.LookVector
			const origin = root.Position + Vector3.new(0, 2, 0)
			const rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Blacklist
			rayParams.FilterDescendantsInstances = {char}
			const result = Services.Workspace:Raycast(origin, forward * 3 + Vector3.new(0, -2, 0), rayParams)

			if result and NPCControl._jumpCooldown <= 0 then
				const part = result.Instance
				const model = part:FindFirstAncestorOfClass("Model")
				const isPlayerChar = model and __lt.cm("Players", "GetPlayerFromCharacter", model)

				if part.CanCollide and not isPlayerChar then
					if hum:GetState() == Enum.HumanoidStateType.Running then
						DebugNotif("Obstacle detected — jumping", 1.5)
						NAmanage.LaunchHumanoid(hum, root)
						NPCControl._jumpCooldown = 1.5
					end
				end
			end
		end))
	end,
})

cmd.register({
	name = "unactnpc",
	aliases = { "stopnpc" },
	description = "Stop acting like an NPC",
	usage = "unactnpc (stopnpc)",
	callback = function()
		if not NPCControl.Enabled then return end
		NPCControl.Enabled = false
		if NPCControl.Connection then
			NPCControl.Connection:Disconnect()
			NPCControl.Connection = nil
		end
		NAlib.disconnect("actnpc_loop")
	end,
})

NAStuff.clicktouchUI = nil
NAStuff.clicktouchEnabled = false
NAStuff.clicktouchTargetPart = nil
NAStuff.clicktouchTargetTouch = nil

NAmanage.ClickTouchClearVisuals = function()
	NAStuff.clicktouchTargetPart = nil
	NAStuff.clicktouchTargetTouch = nil
	const ui = NAStuff.clicktouchUI
	if not ui then
		return
	end
	const box = ui:FindFirstChild("TargetBox")
	if box then
		box.Adornee = nil
	end
	const label = ui:FindFirstChild("TargetLabel")
	if label then
		label.Text = "No touch target"
	end
end

NAmanage.ClickTouchSetVisualTarget = function(part, ti)
	const ui = NAStuff.clicktouchUI
	if not ui then
		return
	end
	NAStuff.clicktouchTargetPart = part
	NAStuff.clicktouchTargetTouch = ti
	const name = (part and ti) and NAmanage.ClickTouchName(ti, part) or "No touch target"
	const label = ui:FindFirstChild("TargetLabel")
	if label then
		label.Text = name
	end
	const cfg = NAmanage.ClickTouchGetConfig()
	const box = ui:FindFirstChild("TargetBox")
	if box then
		box.Adornee = part
		box.AlwaysOnTop = cfg.alwaysOnTop == true
		if part then
			box.Size = part.Size
		end
	end
end

NAmanage.ClickTouchMouseOverPanel = function(mouse)
	const ui = NAStuff.clicktouchUI
	const panel = ui and ui:FindFirstChild("ToggleButton")
	if not (panel and mouse) then
		return false
	end
	const x = tonumber(mouse.X) or 0
	const y = tonumber(mouse.Y) or 0
	const pos, size = panel.AbsolutePosition, panel.AbsoluteSize
	return x >= pos.X and x <= pos.X + size.X and y >= pos.Y and y <= pos.Y + size.Y
end

NAmanage.ClickTouchStop = function()
	NAStuff.clicktouchEnabled = false
	NAlib.disconnect("clicktouch_mouse")
	NAlib.disconnect("clicktouch_track")
	if NAStuff.clicktouchUI then
		NAStuff.clicktouchUI:Destroy()
		NAStuff.clicktouchUI = nil
	end
	NAStuff.clicktouchTargetPart = nil
	NAStuff.clicktouchTargetTouch = nil
end

cmd.register({
	name = "clicktouch",
	aliases = { "ctouch" },
	description = "Click a TouchTransmitter part to fire a touch",
	usage = "clicktouch (ctouch)",
	callback = function()
		if typeof(firetouchinterest) ~= "function" then
			return DoNotif("firetouchinterest not available", 3)
		end
		NAStuff.clicktouchEnabled = true
		NAindex.init()

		if NAStuff.clicktouchUI then NAStuff.clicktouchUI:Destroy() end
		NAlib.disconnect("clicktouch_mouse")
		NAlib.disconnect("clicktouch_track")

		const Mouse = NAmanage.GetMouse(player)
		NAStuff.clicktouchUI = InstanceNew("ScreenGui")
		NAStuff.clicktouchUI.Name = "NAClickTouch"
		pcall(function()
			NAStuff.clicktouchUI.ResetOnSpawn = false
		end)
		NAgui.NaProtectUI(NAStuff.clicktouchUI)

		const toggleButton = InstanceNew("TextButton")
		toggleButton.Name = "ToggleButton"
		toggleButton.Size = UDim2.new(0, 142, 0, 40)
		toggleButton.Text = "ClickTouch: ON"
		toggleButton.Position = UDim2.new(0.5, -71, 0, 54)
		toggleButton.TextScaled = true
		toggleButton.TextColor3 = Color3.new(1, 1, 1)
		toggleButton.Font = Enum.Font.GothamBold
		toggleButton.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
		toggleButton.BackgroundTransparency = 0.18
		toggleButton.Parent = NAStuff.clicktouchUI

		const uiCorner = InstanceNew("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 6)
		uiCorner.Parent = toggleButton

		const targetLabel = InstanceNew("TextLabel")
		targetLabel.Name = "TargetLabel"
		targetLabel.Size = UDim2.new(0, 300, 0, 26)
		targetLabel.Position = UDim2.new(0.5, -150, 0, 98)
		targetLabel.BackgroundTransparency = 1
		targetLabel.Text = "No touch target"
		targetLabel.TextScaled = true
		targetLabel.TextColor3 = Color3.fromRGB(255, 235, 120)
		targetLabel.TextStrokeTransparency = 0.25
		targetLabel.Font = Enum.Font.GothamBold
		targetLabel.Parent = NAStuff.clicktouchUI

		local okBox, box = pcall(InstanceNew, "BoxHandleAdornment")
		if okBox and box then
			box.Name = "TargetBox"
			box.Color3 = Color3.fromRGB(255, 214, 64)
			box.Transparency = 0.35
			box.ZIndex = 10
			box.AlwaysOnTop = NAStuff.ClickTouchAlwaysOnTop == true
			box.Parent = NAStuff.clicktouchUI
		end

		NAgui.draggerV2(toggleButton)

		MouseButtonFix(toggleButton, function()
			NAStuff.clicktouchEnabled = not NAStuff.clicktouchEnabled
			toggleButton.Text = NAStuff.clicktouchEnabled and "ClickTouch: ON" or "ClickTouch: OFF"
			if not NAStuff.clicktouchEnabled then
				NAmanage.ClickTouchClearVisuals()
			end
		end)

		local lastScan = 0
		NAlib.connect("clicktouch_track", Services.RunService.RenderStepped:Connect(function()
			if not NAStuff.clicktouchEnabled then
				return
			end
			const now = tick()
			if now - lastScan < 0.04 then
				return
			end
			lastScan = now
			local part, ti = NAmanage.ClickTouchPickTarget(Mouse, { player and player.Character })
			if part ~= NAStuff.clicktouchTargetPart or ti ~= NAStuff.clicktouchTargetTouch then
				NAmanage.ClickTouchSetVisualTarget(part, ti)
			end
		end))

		NAlib.connect("clicktouch_mouse", Mouse.Button1Down:Connect(function()
			if not NAStuff.clicktouchEnabled then return end
			if NAmanage.ClickTouchMouseOverPanel(Mouse) then return end
			local part, ti = NAmanage.ClickTouchPickTarget(Mouse, { player and player.Character })
			if part and ti then
				NAmanage.ClickTouchSetVisualTarget(part, ti)
				local ok, err = NAmanage.ClickTouchFire(part)
				if ok then
					DebugNotif("Touched "..NAmanage.ClickTouchName(ti, part), 2)
				else
					DoNotif(tostring(err or "Failed to fire touch"), 3)
				end
			end
		end))
	end,
})

cmd.register({
	name = "unclicktouch",
	aliases = { "unctouch" },
	description = "Disable clicktouch",
	usage = "unclicktouch (unctouch)",
	callback = function()
		NAmanage.ClickTouchStop()
	end,
})

NAStuff.clickkillUI = nil
NAStuff.clickkillEnabled = false

cmd.register({
	name = "clickkillnpc",
	aliases = { "cknpc" },
	description = "Click on an NPC to kill it",
	usage = "clickkillnpc (cknpc)",
	callback = function()
		NAStuff.clickkillEnabled = true

		if NAStuff.clickkillUI then NAStuff.clickkillUI:Destroy() end
		NAlib.disconnect("clickkill_mouse")

		const Mouse = NAmanage.GetMouse(player)

		NAStuff.clickkillUI = InstanceNew("ScreenGui")
		NAgui.NaProtectUI(NAStuff.clickkillUI)

		const toggleButton = InstanceNew("TextButton")
		toggleButton.Size = UDim2.new(0, 120, 0, 40)
		toggleButton.Text = "ClickKill: ON"
		toggleButton.Position = UDim2.new(0.5, -60, 0, 10)
		toggleButton.TextScaled = 16
		toggleButton.TextColor3 = Color3.new(1, 1, 1)
		toggleButton.Font = Enum.Font.GothamBold
		toggleButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
		toggleButton.BackgroundTransparency = 0.2
		toggleButton.Parent = NAStuff.clickkillUI

		const uiCorner = InstanceNew("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 6)
		uiCorner.Parent = toggleButton

		NAgui.draggerV2(toggleButton)

		MouseButtonFix(toggleButton, function()
			NAStuff.clickkillEnabled = not NAStuff.clickkillEnabled
			toggleButton.Text = NAStuff.clickkillEnabled and "ClickKill: ON" or "ClickKill: OFF"
		end)

		NAlib.connect("clickkill_mouse", Mouse.Button1Down:Connect(function()
			if not NAStuff.clickkillEnabled then return end

			const Target = NAmanage.GetMouseTargetPart(Mouse, { player and player.Character }, 1024)
			const Character = NAmanage.ResolveHumanoidModelFromPart(Target)
			if Character and CheckIfNPC(Character) then
				const Humanoid = getPlrHum(Character)
				if Humanoid then
					Humanoid.Health = 0
				end
			end
		end))
	end,
})

cmd.register({
	name = "unclickkillnpc",
	aliases = { "uncknpc" },
	description = "Disable clickkillnpc",
	usage = "unclickkillnpc (uncknpc)",
	callback = function()
		NAStuff.clickkillEnabled = false
		if NAStuff.clickkillUI then NAStuff.clickkillUI:Destroy() end
		NAlib.disconnect("clickkill_mouse")
	end,
})

cmd.register({
	name = "voidnpcs",
	aliases = { "vnpcs" },
	description = "Teleports NPC's to void",
	usage = "voidnpcs (vnpcs)",
	callback = function()
		for _, d in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			if CheckIfNPC(d.Parent) then
				const root = getPlrHum(d.Parent)
				if root then
					root.HipHeight = math.huge
				end
			end
		end
	end,
})

clickVoidUI = nil
clickVoidEnabled = false

cmd.register({
	name = "clickvoidnpc",
	aliases = { "cvnpc" },
	description = "Click to void NPCs",
	usage = "clickvoidnpc (cvnpc)",
	callback = function()
		clickVoidEnabled = true

		if clickVoidUI then clickVoidUI:Destroy() end
		NAlib.disconnect("clickvoid_mouse")

		clickVoidUI = InstanceNew("ScreenGui")
		NAgui.NaProtectUI(clickVoidUI)

		const button = InstanceNew("TextButton")
		button.Size = UDim2.new(0, 120, 0, 40)
		button.Text = "ClickVoid: ON"
		button.Position = UDim2.new(0.5, -60, 0, 10)
		button.TextScaled = true
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Font = Enum.Font.GothamBold
		button.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
		button.BackgroundTransparency = 0.2
		button.Parent = clickVoidUI

		const corner = InstanceNew("UICorner", button)
		corner.CornerRadius = UDim.new(0, 6)
		NAgui.draggerV2(button)

		MouseButtonFix(button, function()
			clickVoidEnabled = not clickVoidEnabled
			button.Text = clickVoidEnabled and "ClickVoid: ON" or "ClickVoid: OFF"
		end)

		const mouse = NAmanage.GetMouse(player)
		NAlib.connect("clickvoid_mouse", mouse.Button1Down:Connect(function()
			if not clickVoidEnabled then return end

			const target = NAmanage.GetMouseTargetPart(mouse, { player and player.Character }, 1024)
			const character = NAmanage.ResolveHumanoidModelFromPart(target)
			if character and CheckIfNPC(character) then
				const root = getPlrHum(character)
				if root then
					root.HipHeight = math.huge
				end
			end
		end))
	end,
})

cmd.register({
	name = "unclickvoidnpc",
	aliases = { "uncvnpc" },
	description = "Disable click-void",
	usage = "unclickvoidnpc (uncvnpc)",
	callback = function()
		clickVoidEnabled = false
		if clickVoidUI then clickVoidUI:Destroy() end
		NAlib.disconnect("clickvoid_mouse")
	end,
})

clickSpeedUI,clickSpeedEnabled=nil,false

cmd.register({
	name = "clicknpcws",
	aliases = { "cnpcws" },
	description = "Click on an NPC to set its WalkSpeed",
	callback = function()
		clickSpeedEnabled=true
		if clickSpeedUI then clickSpeedUI:Destroy() end
		NAlib.disconnect("clickspeed_mouse")
		const player=Services.Players.LocalPlayer
		const mouse=NAmanage.GetMouse(player)
		clickSpeedUI=InstanceNew("ScreenGui")
		NAgui.NaProtectUI(clickSpeedUI)
		const btn=InstanceNew("TextButton")
		btn.Size=UDim2.new(0,120,0,40)
		btn.Position=UDim2.new(0.5,-130,0,10)
		btn.Text="SetSpeed: ON"
		btn.TextSize=16
		btn.TextColor3=Color3.new(1,1,1)
		btn.Font=Enum.Font.GothamBold
		btn.BackgroundColor3=Color3.fromRGB(40,40,40)
		btn.BackgroundTransparency=0.2
		btn.Parent=clickSpeedUI
		const cor1=InstanceNew("UICorner")
		cor1.CornerRadius=UDim.new(0, 6)
		cor1.Parent=btn
		NAgui.draggerV2(btn)
		const tb=InstanceNew("TextBox")
		tb.Size=UDim2.new(0,120,0,40)
		tb.Position=UDim2.new(0.5,10,0,10)
		tb.Text="16"
		tb.PlaceholderText="Speed"
		tb.TextSize=16
		tb.TextColor3=Color3.new(1,1,1)
		tb.Font=Enum.Font.Gotham
		tb.BackgroundColor3=Color3.fromRGB(50,50,50)
		tb.BackgroundTransparency=0.2
		tb.Parent=clickSpeedUI
		const cor2=InstanceNew("UICorner")
		cor2.CornerRadius=UDim.new(0, 6)
		cor2.Parent=tb
		NAgui.draggerV2(tb)
		local speedNumber=16
		tb.FocusLost:Connect(function(enterPressed)
			const n=tonumber(tb.Text)
			if n then speedNumber=n else tb.Text=tostring(speedNumber) end
		end)
		MouseButtonFix(btn,function()
			clickSpeedEnabled=not clickSpeedEnabled
			btn.Text=clickSpeedEnabled and "SetSpeed: ON" or "SetSpeed: OFF"
		end)
		NAlib.connect("clickspeed_mouse",mouse.Button1Down:Connect(function()
			if not clickSpeedEnabled then return end
			const hit=NAmanage.GetMouseTargetPart(mouse, { player and player.Character }, 1024)
			const character=NAmanage.ResolveHumanoidModelFromPart(hit)
			if character and CheckIfNPC(character) then
				const hum=getPlrHum(character)
				if hum then hum.WalkSpeed=speedNumber end
			end
		end))
	end,
})

cmd.register({
	name = "unclicknpcws",
	aliases = { "uncnpcws" },
	description = "Disable clicknpcws",
	callback = function()
		clickSpeedEnabled=false
		if clickSpeedUI then clickSpeedUI:Destroy() end
		NAlib.disconnect("clickspeed_mouse")
	end,
})

clickJumpUI,clickJumpEnabled=nil,false

cmd.register({
	name = "clicknpcjp",
	aliases = { "cnpcjp" },
	description = "Click on an NPC to set its JumpPower",
	callback = function()
		clickJumpEnabled=true
		if clickJumpUI then clickJumpUI:Destroy() end
		NAlib.disconnect("clickjump_mouse")
		const player=Services.Players.LocalPlayer
		const mouse=NAmanage.GetMouse(player)
		clickJumpUI=InstanceNew("ScreenGui")
		NAgui.NaProtectUI(clickJumpUI)
		const btn=InstanceNew("TextButton")
		btn.Size=UDim2.new(0,120,0,40)
		btn.Position=UDim2.new(0.5,-130,0,10)
		btn.Text="SetJump: ON"
		btn.TextSize=16
		btn.TextColor3=Color3.new(1,1,1)
		btn.Font=Enum.Font.GothamBold
		btn.BackgroundColor3=Color3.fromRGB(40,40,40)
		btn.BackgroundTransparency=0.2
		btn.Parent=clickJumpUI
		const cor1=InstanceNew("UICorner")
		cor1.CornerRadius=UDim.new(0, 6)
		cor1.Parent=btn
		NAgui.draggerV2(btn)
		const tb=InstanceNew("TextBox")
		tb.Size=UDim2.new(0,120,0,40)
		tb.Position=UDim2.new(0.5,10,0,10)
		tb.Text="50"
		tb.PlaceholderText="JumpPower"
		tb.TextSize=16
		tb.TextColor3=Color3.new(1,1,1)
		tb.Font=Enum.Font.Gotham
		tb.BackgroundColor3=Color3.fromRGB(50,50,50)
		tb.BackgroundTransparency=0.2
		tb.Parent=clickJumpUI
		const cor2=InstanceNew("UICorner")
		cor2.CornerRadius=UDim.new(0, 6)
		cor2.Parent=tb
		NAgui.draggerV2(tb)
		local jumpPowerNumber=50
		tb.FocusLost:Connect(function(enterPressed)
			const n=tonumber(tb.Text)
			if n then jumpPowerNumber=n else tb.Text=tostring(jumpPowerNumber) end
		end)
		MouseButtonFix(btn,function()
			clickJumpEnabled=not clickJumpEnabled
			btn.Text=clickJumpEnabled and "SetJump: ON" or "SetJump: OFF"
		end)
		NAlib.connect("clickjump_mouse",mouse.Button1Down:Connect(function()
			if not clickJumpEnabled then return end
			const hit=NAmanage.GetMouseTargetPart(mouse, { player and player.Character }, 1024)
			const character=NAmanage.ResolveHumanoidModelFromPart(hit)
			if character and CheckIfNPC(character) then
				const hum=getPlrHum(character)
				if hum then hum.JumpPower=jumpPowerNumber end
			end
		end))
	end,
})

cmd.register({
	name = "unclicknpcjp",
	aliases = { "uncnpcjp" },
	description = "Disable clicknpcjp",
	callback = function()
		clickJumpEnabled=false
		if clickJumpUI then clickJumpUI:Destroy() end
		NAlib.disconnect("clickjump_mouse")
	end,
})

--[[ FUNCTIONALITY ]]--
NAlib.connect("local_player_chatted", LocalPlayer.Chatted:Connect(function(str)
	NAlib.parseCommand(str)
	NAmanage.ExecuteBindings("OnChatted", LocalPlayer, str)
end))

--[[ Admin Player]]
function IsAdminAndRun(Message, Player)
	if not Player then
		return
	end
	const userId = Player.UserId
	const adminMap = type(Admin) == "table" and Admin or {}
	if (userId and adminMap[userId]) or isRelAdmin(Player) then
		NAlib.parseCommand(Message, Player)
	end
end

function CheckPermissions(Player)
	if not Player or not Player.Chatted then
		return
	end
	const chatKey = (NAmanage and NAmanage.lcKey and NAmanage.lcKey("adminPermission_chat", Player)) or ("adminPermission_chat_"..tostring(Player.UserId or Player))
	NAlib.disconnect(chatKey)
	NAlib.connect(chatKey, Player.Chatted:Connect(function(Message)
		IsAdminAndRun(Message,Player)
	end))
end

--[[function Getmodel(id)
	ob23e232323=nil
	s,r=NACaller(function()
		ob23e232323=game:GetObjects(id)[1]
	end)
	if s and ob23e232323 then
		return ob23e232323
	end
	Wait(1)
	warn("retrying")
	return Getmodel(id)
end]]

--[[ GUI VARIABLES ]]--
originalIO.NAfetchUILoaderSource=function()
	if NAmanage and NAmanage.uiSrcGet then
		return NAmanage.uiSrcGet(false)
	end
	return nil, "ui source helper unavailable"
end

do
	if type(NAmanage.pulseLoadingUI) == "function" then
		pcall(NAmanage.pulseLoadingUI, "starting interface loader", 0.970)
	end

	const gui = NAmanage.getUI and NAmanage.getUI() or nil
	if gui then
		NAmanage.NARegisterUI(gui)
	end

	const perf = NAStuff and NAStuff.StartupPerformance
	const uiLoadStart = os.clock()
	if type(perf) == "table" then
		perf.uiLoaderRunStarted = uiLoadStart
	end

	if not gui then
		const maxTry = IsOnMobile == true and 3 or 4
		local attempt = 0
		local lastErr = nil
		local forcedRefreshUsed = false

		while not (NAmanage.getUI and NAmanage.getUI()) and attempt < maxTry do
			attempt += 1

			if type(NAmanage.pulseLoadingUI) == "function" then
				pcall(NAmanage.pulseLoadingUI, "starting interface ("..tostring(attempt).."/"..tostring(maxTry)..")", 0.970 + math.min(attempt, maxTry) * 0.001)
			end

			local okRun, result = false, nil
			const attemptStart = os.clock()

			if NAmanage and NAmanage.uiRun then
				okRun, result = NAmanage.uiRun(false)
				if not okRun and not forcedRefreshUsed then
					forcedRefreshUsed = true
					NAStuff.uiFn = nil
					okRun, result = NAmanage.uiRun(true)
				end
			else
				local src, err = originalIO.NAfetchUILoaderSource()
				if not src then
					okRun, result = false, err
				else
					local fn, lerr = loadstring(src)
					if type(fn) == "function" then
						okRun, result = pcall(fn)
					else
						okRun, result = false, lerr
					end
				end
			end
			if type(perf) == "table" then
				const attempts = type(perf.uiRunAttempts) == "table" and perf.uiRunAttempts or {}
				perf.uiRunAttempts = attempts
				if #attempts < 12 then
					attempts[#attempts + 1] = {
						attempt = attempt;
						ok = okRun == true;
						elapsed = os.clock() - attemptStart;
					}
				end
			end

			if okRun then
				const registerStart = os.clock()
				const loaded = NAmanage.uiObj(result)
				if loaded and NAmanage.NARegisterUI(loaded) then
					if type(perf) == "table" then
						perf.uiRegisterElapsed = (tonumber(perf.uiRegisterElapsed) or 0) + (os.clock() - registerStart)
					end
					break
				end

				const delayedGui = NAmanage.waitForScreenGui(IsOnMobile == true and 0.65 or 0.35)
				if delayedGui and NAmanage.NARegisterUI(delayedGui) then
					if type(perf) == "table" then
						perf.uiRegisterElapsed = (tonumber(perf.uiRegisterElapsed) or 0) + (os.clock() - registerStart)
					end
					break
				end

				if type(perf) == "table" then
					perf.uiRegisterElapsed = (tonumber(perf.uiRegisterElapsed) or 0) + (os.clock() - registerStart)
				end

				lastErr = "UI loader returned " .. typeof(result)
			else
				lastErr = result
			end

			if attempt < maxTry and not NAmanage.waitForScreenGui(0.05) then
				warn(Format("%d | Failed to load UI module: %s | retrying cached loader...", math.random(1, 999999), tostring(lastErr)))
				Wait(0.12 + attempt * 0.08)
			end
		end

		if not NAmanage.waitForScreenGui(0.05) then
			warn(Format("%d | Failed to load UI module after %d attempts: %s", math.random(1, 999999), maxTry, tostring(lastErr)))
		end
	end
	if type(perf) == "table" then
		perf.uiLoaderRunElapsed = os.clock() - uiLoadStart
	end
end
rPlayer = __lt.cm("Players", "FindFirstChildWhichIsA", "Player")
coreGuiProtection = NAmanage.ensureWeakTable(coreGuiProtection, "k")
if not __lt.cm("RunService", "IsStudio") then
else
	repeat Wait() until player:FindFirstChild("AdminUI", true)
	NAStuff.NASCREENGUI = player:FindFirstChild("AdminUI", true)
	if NAStuff.NASCREENGUI and NAStuff.NASCREENGUI:IsA("ScreenGui") then
		NAStuff.uiBootHidden = true
		pcall(function()
			NAStuff.NASCREENGUI.Enabled = false
		end)
	end
end
--repeat Wait() until ScreenGui~=nil -- if it loads late then I'll just add this here

if NAmanage.pulseLoadingUI then
	NAmanage.pulseLoadingUI("waiting for interface", 0.975)
end

do
	const waitStart = os.clock()
	const ready = NAmanage.waitForScreenGui(8)
	const perf = NAStuff and NAStuff.StartupPerformance
	if type(perf) == "table" then
		perf.uiWaitElapsed = os.clock() - waitStart
		perf.uiWaitOk = ready ~= nil
	end
	if not ready then
		warn("[NA loader] UI never became a ScreenGui; stopping before NAUIMANAGER")
		if NAAssetsLoading and type(NAAssetsLoading.setStatus) == "function" then
			pcall(NAAssetsLoading.setStatus, "interface failed to load")
		end
		if NAAssetsLoading and NAAssetsLoading.completed then
			pcall(function()
				if typeof(NAAssetsLoading.completed) == "Instance" then
					NAmanage.SetAttr(NAAssetsLoading.completed, "Completed", true)
				else
					NAAssetsLoading.completed.Completed = true
				end
			end)
		end
		error("Nameless Admin interface did not finish loading", 0)
	end
	NAStuff.NASCREENGUI = ready
end

do
	const gui = NAStuff.NASCREENGUI
	if gui then
		const deadline = tick() + 2
		repeat
			const cmdBar = gui:FindFirstChild("CmdBar")
			const centerBar = cmdBar and cmdBar:FindFirstChild("CenterBar")
			const leftFill = cmdBar and cmdBar:FindFirstChild("LeftFill")
			const rightFill = cmdBar and cmdBar:FindFirstChild("RightFill")
			const autofill = cmdBar and cmdBar:FindFirstChild("Autofill")
			const input = centerBar and centerBar:FindFirstChild("Input")
			if cmdBar and centerBar and leftFill and rightFill and autofill and input then
				break
			end
			Wait(0.02)
		until tick() >= deadline
	end
end

if NAStuff.NASCREENGUI and NAStuff.NASCREENGUI:IsA("ScreenGui") then
	NAStuff.uiBootHidden = true
	pcall(function()
		NAStuff.NASCREENGUI.Enabled = false
	end)
end

uiManagerBuildStart = os.clock()
pcall(function()
	const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe()
	if type(probe) == "table" and type(probe.mark) == "function" then
		probe.mark("ui_manager_start")
	end
end)
if not NAmanage.hasUIRefs(NAStuff.NASCREENGUI) then
	local NAChatUIRoot = NAStuff.NASCREENGUI:FindFirstChild("NAChatUI")
	local NAChatContainer = NAChatUIRoot and NAChatUIRoot:FindFirstChild("Container")
	local NAChatTabs = NAChatUIRoot and NAChatUIRoot:FindFirstChild("Tabs")
	local NAChatTopbar = NAChatUIRoot and NAChatUIRoot:FindFirstChild("Topbar")
	local NAChatToolsBar = (NAChatContainer and NAChatContainer:FindFirstChild("ToolsBar")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("ToolsBar"))
	local NAChatMessageBar = (NAChatContainer and NAChatContainer:FindFirstChild("MessageBar")) or (NAChatUIRoot and NAChatUIRoot:FindFirstChild("MessageBar"))
	local NAChatSettings = NAChatContainer and NAChatContainer:FindFirstChild("NAChatSettings")
	NAUIMANAGER = {
		description = NAStuff.NASCREENGUI:FindFirstChild("Description"),
		AUTOSCALER = NAStuff.NASCREENGUI:FindFirstChild("AutoScale"),
		cmdBar = NAStuff.NASCREENGUI:FindFirstChild("CmdBar"),
		centerBar = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("CenterBar"),
		cmdInput = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("CenterBar") and ((NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("CenterBar")):FindFirstChild("Input"),
		cmdAutofill = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("Autofill"),
		cmdExample = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("Autofill") and ((NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("Autofill")):FindFirstChildWhichIsA("Frame"),
		leftFill = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("LeftFill"),
		rightFill = NAStuff.NASCREENGUI:FindFirstChild("CmdBar") and (NAStuff.NASCREENGUI:FindFirstChild("CmdBar")):FindFirstChild("RightFill"),
		chatLogsFrame = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs"),
		chatLogs = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("Logs"),
		chatExample = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("Logs") and (((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("Logs")):FindFirstChildWhichIsA("TextLabel"),
		NAchatFrame = NAChatUIRoot,
		NAchatContent = NAChatContainer,
		NAchatTabs = NAChatTabs,
		NAchatToolsBar = NAChatToolsBar,
		NAchatMessageBar = NAChatMessageBar,
		NAchatSettingsPage = NAChatSettings,
		NAchatChatScroll = NAChatContainer and NAChatContainer:FindFirstChild("ChatScroll"),
		NAchatUsersScroll = NAChatContainer and NAChatContainer:FindFirstChild("UsersScroll"),
		NAchatUsersSearch = NAChatContainer and NAChatContainer:FindFirstChild("UsersSearch"),
		NAchatListLayout = NAChatContainer and NAChatContainer:FindFirstChild("ChatScroll") and NAChatContainer:FindFirstChild("ChatScroll"):FindFirstChildWhichIsA("UIListLayout"),
		NAchatUserListLayout = NAChatContainer and NAChatContainer:FindFirstChild("UsersScroll") and NAChatContainer:FindFirstChild("UsersScroll"):FindFirstChildWhichIsA("UIListLayout"),
		NAchatInput = NAChatMessageBar and NAChatMessageBar:FindFirstChild("ChatInput"),
		NAchatSendButton = NAChatMessageBar and NAChatMessageBar:FindFirstChild("SendButton"),
		NAchatTranslateButton = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("NAChatTranslate")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("NAChatTranslate", true)),
		NAchatTranslateInput = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("NAChatTranslateInput")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("NAChatTranslateInput", true)),
		NAchatClearButton = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("ClearChat")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("ClearChat")),
		NAchatStatusLabel = NAChatMessageBar and NAChatMessageBar:FindFirstChild("ChatStatus"),
		NAchatReconnectButton = (NAChatSettings and NAChatSettings:FindFirstChild("ReconnectButton")) or (NAChatMessageBar and NAChatMessageBar:FindFirstChild("ReconnectButton")),
		NAchatDisconnectButton = (NAChatSettings and NAChatSettings:FindFirstChild("DisconnectButton")) or (NAChatMessageBar and NAChatMessageBar:FindFirstChild("DisconnectButton")),
		NAchatChatTab = NAChatTabs and NAChatTabs:FindFirstChild("ChatTab"),
		NAchatUsersTab = NAChatTabs and NAChatTabs:FindFirstChild("UsersTab"),
		NAchatVisibility = (NAChatSettings and NAChatSettings:FindFirstChild("Visibility")) or (NAChatTabs and NAChatTabs:FindFirstChild("Visibility")),
		NAchatGameActivity = (NAChatSettings and NAChatSettings:FindFirstChild("GameActivity")) or (NAChatTabs and NAChatTabs:FindFirstChild("GameActivity")),
		NAchatDmNotifyButton = (NAChatSettings and NAChatSettings:FindFirstChild("DMNotifs")) or (NAChatTabs and NAChatTabs:FindFirstChild("DMNotifs")),
		NAchatSettingsButton = NAChatTabs and NAChatTabs:FindFirstChild("Settings"),
		NAconsoleFrame = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole"),
		NAconsoleLogs = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs"),
		NAconsoleExample = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs")):FindFirstChildWhichIsA("TextLabel"),
		NAcontainer = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container"),
		NAfilter = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Filter"),
		commandsFrame = NAStuff.NASCREENGUI:FindFirstChild("Commands"),
		commandsFilter = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("Filter"),
		commandsList = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List"),
		commandExample = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List")):FindFirstChild("TextLabel"),
		CommandKeybindsFrame = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds"),
		CommandKeybindsContainer = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container"),
		CommandKeybindsList = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("List"),
		resizeFrame = NAStuff.NASCREENGUI:FindFirstChild("Resizeable"),
		ModalFixer = NAStuff.NASCREENGUI:FindFirstChildWhichIsA("ImageButton"),
		SettingsFrame = NAStuff.NASCREENGUI:FindFirstChild("setsettings"),
		SettingsContainer = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container"),
		SettingsTabContainer = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer"),
		SettingsTabs = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("TabList"),
		SettingsPages = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages"),
		SettingsList = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List"),
		SettingsSearchBox = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("SearchBox"),
		SettingsTabButton = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("TabList") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("TabList")):FindFirstChild("TabButton"),
		SettingsButton = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Button"),
		SettingsColorPicker = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("ColorPicker"),
		SettingsSectionTitle = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("SectionTitle"),
		SettingsToggle = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Toggle"),
		SettingsInput = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Input"),
		SettingsKeybind = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Keybind"),
		SettingsSlider = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Slider"),
		SettingsDropdown = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("List")):FindFirstChild("Dropdown"),
		WaypointFrame = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint"),
		WaypointContainer = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container"),
		WaypointList = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List"),
		filterBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("Filter"),
		WaypointNameBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("NameInput"),
		WaypointCoordBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CoordInput"),
		WaypointSetBtn = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("SetBtn"),
		WaypointCurrentBtn = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CurrentBtn"),
		WPFrame = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List")):FindFirstChild("WP"),
		BindersFrame = NAStuff.NASCREENGUI:FindFirstChild("binders"),
		BindersContainer = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container"),
		BindersList = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("List"),
		ExecutorFrame = NAStuff.NASCREENGUI:FindFirstChild("Executor"),
		ExecutorContainer = NAStuff.NASCREENGUI:FindFirstChild("Executor") and (NAStuff.NASCREENGUI:FindFirstChild("Executor")):FindFirstChild("Container"),
		NotepadFrame = NAStuff.NASCREENGUI:FindFirstChild("Notepad"),
		NotepadContainer = NAStuff.NASCREENGUI:FindFirstChild("Notepad") and (NAStuff.NASCREENGUI:FindFirstChild("Notepad")):FindFirstChild("Container"),
		PluginsFrame = NAStuff.NASCREENGUI:FindFirstChild("Plugins"),
		PluginsContainer = NAStuff.NASCREENGUI:FindFirstChild("Plugins") and (NAStuff.NASCREENGUI:FindFirstChild("Plugins")):FindFirstChild("Container"),
		PluginsList = NAStuff.NASCREENGUI:FindFirstChild("Plugins") and (NAStuff.NASCREENGUI:FindFirstChild("Plugins")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Plugins")):FindFirstChild("Container")):FindFirstChild("List"),
		PluginsFilter = NAStuff.NASCREENGUI:FindFirstChild("Plugins") and (NAStuff.NASCREENGUI:FindFirstChild("Plugins")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Plugins")):FindFirstChild("Container")):FindFirstChild("Filter"),
		PurchaseFrame = NAStuff.NASCREENGUI:FindFirstChild("Purchases"),
		MusicFrame = NAStuff.NASCREENGUI:FindFirstChild("MusicPlayer"),
		MusicContainer = NAStuff.NASCREENGUI:FindFirstChild("MusicPlayer") and (NAStuff.NASCREENGUI:FindFirstChild("MusicPlayer")):FindFirstChild("Container"),
		ScriptHubFrame = NAStuff.NASCREENGUI:FindFirstChild("ScriptHub"),
		ScriptHubContainer = NAStuff.NASCREENGUI:FindFirstChild("ScriptHub") and (NAStuff.NASCREENGUI:FindFirstChild("ScriptHub")):FindFirstChild("Container"),
		SubplaceViewerFrame = NAStuff.NASCREENGUI:FindFirstChild("SubplaceViewer"),
		SubplaceViewerContainer = NAStuff.NASCREENGUI:FindFirstChild("SubplaceViewer") and (NAStuff.NASCREENGUI:FindFirstChild("SubplaceViewer")):FindFirstChild("Container"),
		ServerListFrame = NAStuff.NASCREENGUI:FindFirstChild("ServerList"),
		ActionRecorderFrame = NAStuff.NASCREENGUI:FindFirstChild("ActionRecorder"),
		InteractionBrowserFrame = NAStuff.NASCREENGUI:FindFirstChild("InteractionBrowser"),
		GameProfilesFrame = NAStuff.NASCREENGUI:FindFirstChild("GameProfiles"),
		AssetBrowserFrame = NAStuff.NASCREENGUI:FindFirstChild("AssetBrowser"),
		EmotePickerFrame = NAStuff.NASCREENGUI:FindFirstChild("EmotePicker"),
		AnimationPickerFrame = NAStuff.NASCREENGUI:FindFirstChild("AnimationPicker"),
		EmotePreviewFrame = NAStuff.NASCREENGUI:FindFirstChild("EmotePreview"),
		AnimationPreviewFrame = NAStuff.NASCREENGUI:FindFirstChild("AnimationPreview"),
		ServerListContainer = NAStuff.NASCREENGUI:FindFirstChild("ServerList") and (NAStuff.NASCREENGUI:FindFirstChild("ServerList")):FindFirstChild("Container")
	};
end

if not NAmanage.hasUIRefs(NAStuff.NASCREENGUI) then
	error("Nameless Admin interface is missing a valid command input", 0)
end

NAgui.NaProtectUI(NAStuff.NASCREENGUI)

if not NAmanage.hasUIRefs(NAStuff.NASCREENGUI) then
	error("Nameless Admin interface protection invalidated the command input", 0)
end

for key, frame in {
	NAChatUI = NAUIMANAGER.NAchatFrame,
	SubplaceViewer = NAUIMANAGER.SubplaceViewerFrame,
	ServerList = NAUIMANAGER.ServerListFrame,
	Purchases = NAUIMANAGER.PurchaseFrame,
	ActionRecorder = NAUIMANAGER.ActionRecorderFrame,
	InteractionBrowser = NAUIMANAGER.InteractionBrowserFrame,
	GameProfiles = NAUIMANAGER.GameProfilesFrame,
	AssetBrowser = NAUIMANAGER.AssetBrowserFrame,
	EmotePicker = NAUIMANAGER.EmotePickerFrame,
	AnimationPicker = NAUIMANAGER.AnimationPickerFrame,
	EmotePreview = NAUIMANAGER.EmotePreviewFrame,
	AnimationPreview = NAUIMANAGER.AnimationPreviewFrame,
} do
	if frame then
		NAmanage.ProtectInstance(frame, {
			renameRoot = true,
			enforceName = true,
			nameKey = key,
		})
	end
end

NAmanage.NAChatNormalizeZIndex = function(added)
	const frame = NAUIMANAGER and NAUIMANAGER.NAchatFrame
	if not (frame and frame.Parent) then return end
	const topbar = frame:FindFirstChild("Topbar")
	const tabs = frame:FindFirstChild("Tabs")
	const container = frame:FindFirstChild("Container")
	const messageBar = NAUIMANAGER.NAchatMessageBar
	const groupPopup = container and container:FindFirstChild("NAChatGroupPopup")
	const sidebar = frame:FindFirstChild("ChannelSidebar")
	const groupSettings = frame:FindFirstChild("ServerSettingsView")
	const serverMenu=frame:FindFirstChild("ServerActionsMenu")
	const drawer = container and container:FindFirstChild("MemberDrawer")
	const invitePrompt = frame:FindFirstChild("NAChatInvitePrompt")
	const messageMenu = frame:FindFirstChild("NAChatMessageMenu")
	const profileOverlay=frame:FindFirstChild("ProfileOverlay")
	const utilityOverlay=frame:FindFirstChild("ChatUtilityOverlay")
	const function apply(item)
		if not (item and item:IsA("GuiObject") and item:IsDescendantOf(frame)) then return end
		local layer = 10
		if utilityOverlay and (item==utilityOverlay or item:IsDescendantOf(utilityOverlay)) then
			layer=item.Name=="Dismiss" and 97 or 98
		elseif profileOverlay and (item==profileOverlay or item:IsDescendantOf(profileOverlay)) then
			layer=item.Name=="Dismiss" and 95 or 96
		elseif messageMenu and (item == messageMenu or item:IsDescendantOf(messageMenu)) then
			layer = 90
		elseif (groupPopup and (item == groupPopup or item:IsDescendantOf(groupPopup))) or (invitePrompt and (item == invitePrompt or item:IsDescendantOf(invitePrompt))) then
			layer = 70
		elseif serverMenu and (item==serverMenu or item:IsDescendantOf(serverMenu)) then
			layer=80
		elseif groupSettings and (item==groupSettings or item:IsDescendantOf(groupSettings)) then
			layer=75
		elseif (sidebar and (item==sidebar or item:IsDescendantOf(sidebar))) or (drawer and (item==drawer or item:IsDescendantOf(drawer))) then
			layer=60
		elseif (topbar and item:IsDescendantOf(topbar)) or (messageBar and item:IsDescendantOf(messageBar)) then
			layer = 50
		elseif tabs and item:IsDescendantOf(tabs) then
			layer = 40
		elseif container and item:IsDescendantOf(container) then
			layer = 30
		end
		if item:GetAttribute("NAWindowBackgroundLayer") == true then layer = 0 end
		if item.ZIndex ~= layer then item.ZIndex = layer end
	end
	if added then
		apply(added)
		return
	end
	if frame.ZIndex ~= 0 then frame.ZIndex = 0 end
	const work = {}
	for _, item in NAmanage.QueryDescendants(frame, "GuiObject") do
		apply(item)
		NAmanage.WorkBudgetStep(work, 64, 0.002)
	end
end

if NAUIMANAGER.NAchatFrame then
	NAlib.disconnect("NAChatZIndex")
	const pending = {}
	local queued = false
	NAStuff.NAChatZIndexConnection = NAlib.connect("NAChatZIndex", NAUIMANAGER.NAchatFrame.DescendantAdded:Connect(function(item)
		if not item:IsA("GuiObject") then return end
		pending[item] = true
		if queued then return end
		queued = true
		Defer(function()
			const work = {}
			while next(pending) do
				const obj = next(pending)
				pending[obj] = nil
				pcall(NAmanage.NAChatNormalizeZIndex, obj)
				NAmanage.WorkBudgetStep(work, 48, 0.002)
			end
			queued = false
		end)
	end))
end
NAmanage.NAChatNormalizeZIndex()
NAmanage.ScriptHub = type(NAmanage.ScriptHub) == "table" and NAmanage.ScriptHub or {}
NAmanage.ScriptHub.engines = { "ScriptBlox", "RobloxScripts", "RoScripts", "RScripts", "HaxHell" }
NAmanage.ScriptHub.filterModes = { "all", "keyless", "key" }
NAmanage.ScriptHub.catalogModes = { "all", "games", "other" }
NAmanage.ScriptHub.tabModes = { "public", "supported", "saved" }
NAmanage.ScriptHub.tabMode = table.find(NAmanage.ScriptHub.tabModes, NAmanage.ScriptHub.tabMode) and NAmanage.ScriptHub.tabMode or "public"
NAmanage.ScriptHub.engine = table.find(NAmanage.ScriptHub.engines, NAmanage.ScriptHub.engine) and NAmanage.ScriptHub.engine or "ScriptBlox"
NAmanage.ScriptHub.filterMode = table.find(NAmanage.ScriptHub.filterModes, NAmanage.ScriptHub.filterMode) and NAmanage.ScriptHub.filterMode or "all"
NAmanage.ScriptHub.catalogMode = table.find(NAmanage.ScriptHub.catalogModes, NAmanage.ScriptHub.catalogMode) and NAmanage.ScriptHub.catalogMode or "all"
NAmanage.ScriptHub.page = math.max(tonumber(NAmanage.ScriptHub.page) or 1, 1)
NAmanage.ScriptHub.totalPages = math.max(tonumber(NAmanage.ScriptHub.totalPages) or 1, 1)
NAmanage.ScriptHub.query = tostring(NAmanage.ScriptHub.query or "")
NAmanage.ScriptHub.entries = type(NAmanage.ScriptHub.entries) == "table" and NAmanage.ScriptHub.entries or {}
NAmanage.ScriptHub.searching = false
NAmanage.ScriptHub.fetchToken = tonumber(NAmanage.ScriptHub.fetchToken) or 0
NAmanage.ScriptHub.imageCacheDir = NAfiles.NASCRIPTIMAGEPATH or "Nameless-Admin/ScriptImages"
NAmanage.ScriptHub.imageAssets = type(NAmanage.ScriptHub.imageAssets) == "table" and NAmanage.ScriptHub.imageAssets or {}
NAmanage.ScriptHub.imagePending = type(NAmanage.ScriptHub.imagePending) == "table" and NAmanage.ScriptHub.imagePending or {}
NAmanage.ScriptHub.imageGeneration = tonumber(NAmanage.ScriptHub.imageGeneration) or 0
NAmanage.ScriptHub.placeIdCache = type(NAmanage.ScriptHub.placeIdCache) == "table" and NAmanage.ScriptHub.placeIdCache or {}
NAmanage.ScriptHub.tabStates = type(NAmanage.ScriptHub.tabStates) == "table" and NAmanage.ScriptHub.tabStates or {}
NAmanage.ScriptHub.tabStates.public = type(NAmanage.ScriptHub.tabStates.public) == "table" and NAmanage.ScriptHub.tabStates.public or {
	entries = NAmanage.ScriptHub.tabMode == "public" and NAmanage.ScriptHub.entries or {};
	query = NAmanage.ScriptHub.tabMode == "public" and NAmanage.ScriptHub.query or "";
	page = NAmanage.ScriptHub.tabMode == "public" and NAmanage.ScriptHub.page or 1;
	totalPages = NAmanage.ScriptHub.tabMode == "public" and NAmanage.ScriptHub.totalPages or 1;
}
NAmanage.ScriptHub.tabStates.supported = type(NAmanage.ScriptHub.tabStates.supported) == "table" and NAmanage.ScriptHub.tabStates.supported or {
	entries = NAmanage.ScriptHub.tabMode == "supported" and NAmanage.ScriptHub.entries or {};
	query = NAmanage.ScriptHub.tabMode == "supported" and NAmanage.ScriptHub.query or "";
	page = NAmanage.ScriptHub.tabMode == "supported" and NAmanage.ScriptHub.page or 1;
	totalPages = NAmanage.ScriptHub.tabMode == "supported" and NAmanage.ScriptHub.totalPages or 1;
}
NAmanage.ScriptHub.tabStates.saved = type(NAmanage.ScriptHub.tabStates.saved) == "table" and NAmanage.ScriptHub.tabStates.saved or {
	entries = NAmanage.ScriptHub.tabMode == "saved" and NAmanage.ScriptHub.entries or {};
	query = NAmanage.ScriptHub.tabMode == "saved" and NAmanage.ScriptHub.query or "";
	page = NAmanage.ScriptHub.tabMode == "saved" and NAmanage.ScriptHub.page or 1;
	totalPages = NAmanage.ScriptHub.tabMode == "saved" and NAmanage.ScriptHub.totalPages or 1;
}
NAmanage.ScriptHub.supportedPageSize = 16
NAmanage.ScriptHub.savedPageSize = 16
NAmanage.ScriptHub.engineDropdown = nil
NAmanage.ScriptHub.searchMenu = nil

NAmanage.ExecutorWindowSizing = type(NAmanage.ExecutorWindowSizing) == "table" and NAmanage.ExecutorWindowSizing or {}
NAmanage.ExecutorWindowSizing.GetScale = function()
	local scale = (NAUIMANAGER and NAUIMANAGER.AUTOSCALER and tonumber(NAUIMANAGER.AUTOSCALER.Scale)) or tonumber(NAUIScale) or 1
	if not scale or scale <= 0 then
		scale = 1
	end
	return scale
end
NAmanage.ExecutorWindowSizing.GetViewport = function()
	const screenGui = NAStuff and NAStuff.NASCREENGUI
	if screenGui and screenGui.AbsoluteSize and screenGui.AbsoluteSize.X > 0 and screenGui.AbsoluteSize.Y > 0 then
		return screenGui.AbsoluteSize
	end
	const cam = Services.Workspace and Services.Workspace.CurrentCamera
	if cam and cam.ViewportSize and cam.ViewportSize.X > 0 and cam.ViewportSize.Y > 0 then
		return cam.ViewportSize
	end
	return Vector2.new(1280, 720)
end
NAmanage.ExecutorWindowSizing.GetLogicalViewport = function()
	const viewport = NAmanage.ExecutorWindowSizing.GetViewport()
	const scale = NAmanage.ExecutorWindowSizing.GetScale()
	return Vector2.new(
		math.max(1, viewport.X / scale),
		math.max(1, viewport.Y / scale)
	)
end
NAmanage.ExecutorWindowSizing.GetSafePad = function()
	const scale = NAmanage.ExecutorWindowSizing.GetScale()
	local x = IsOnMobile and 8 or 12
	local y = IsOnMobile and 8 or 12
	if Services.GuiService and Services.GuiService.GetGuiInset then
		local ok, a, b = pcall(function()
			return Services.GuiService:GetGuiInset()
		end)
		if ok and typeof(a) == "Vector2" and typeof(b) == "Vector2" then
			x += math.max(a.X, b.X) / scale
			y += math.max(a.Y, b.Y) / scale
		end
	end
	return x, y
end
NAmanage.ExecutorWindowSizing.IsTouchCompact = function(vp)
	const touch = Services.UserInputService and Services.UserInputService.TouchEnabled
	const mouse = Services.UserInputService and Services.UserInputService.MouseEnabled
	const key = Services.UserInputService and Services.UserInputService.KeyboardEnabled
	return IsOnMobile or vp.Y < 620 or vp.X < 900 or (touch and not (mouse or key))
end
NAmanage.ExecutorWindowSizing.GetSize = function(baseWidth, baseHeight, config)
	config = type(config) == "table" and config or {}
	const vp = NAmanage.ExecutorWindowSizing.GetLogicalViewport()
	const pad = tonumber(config.screenPadding)
	local padX, padY = pad, pad
	if not pad then padX, padY = NAmanage.ExecutorWindowSizing.GetSafePad() end
	const maxW = math.max(1, math.floor(vp.X - padX * 2 + 0.5))
	const maxH = math.max(1, math.floor(vp.Y - padY * 2 + 0.5))
	const mobile = NAmanage.ExecutorWindowSizing.IsTouchCompact(vp)
	const baseW = math.max(1, tonumber(baseWidth) or 920)
	const baseH = math.max(1, tonumber(baseHeight) or 540)
	const viewportRatio = math.clamp(tonumber(config.viewportRatio) or 0.90, 0.60, 1)
	const maxWidth = tonumber(config.maxWidth)
	const maxHeight = tonumber(config.maxHeight)
	local capW = mobile and math.min(maxWidth or maxW, math.floor(maxW * viewportRatio + 0.5)) or math.min(maxWidth or baseW, maxW)
	local capH = mobile and math.min(maxHeight or maxH, math.floor(maxH * viewportRatio + 0.5)) or math.min(maxHeight or baseH, maxH)
	capW = math.max(1, capW)
	capH = math.max(1, capH)
	local factor = math.min(capW / baseW, capH / baseH, 1)
	if not factor or factor <= 0 then
		factor = 1
	end
	const fill = mobile and config.fillCompact == true
	local width = fill and capW or math.floor(baseW * factor + 0.5)
	local height = fill and capH or math.floor(baseH * factor + 0.5)
	const mobileMinW = tonumber(config.mobileMinWidth) or math.min(baseW * 0.45, 340)
	const mobileMinH = tonumber(config.mobileMinHeight) or math.min(baseH * 0.52, 280)
	const desktopMinW = tonumber(config.minWidth) or math.min(baseW * 0.72, 680)
	const desktopMinH = tonumber(config.minHeight) or math.min(baseH * 0.76, 420)
	const minW = math.min(mobile and mobileMinW or desktopMinW, capW)
	const minH = math.min(mobile and mobileMinH or desktopMinH, capH)
	width = math.clamp(width, minW, capW)
	height = math.clamp(height, minH, capH)
	return {
		viewport = vp;
		width = width;
		height = height;
		capWidth = capW;
		capHeight = capH;
		minWidth = minW;
		minHeight = minH;
		mobile = mobile;
		scale = NAmanage.ExecutorWindowSizing.GetScale();
	}
end
NAmanage.ExecutorWindowSizing.Save = function(frame, sizeXAttr, sizeYAttr)
	if not (frame and frame.Parent and frame.SetAttribute) then
		return
	end
	if frame.GetAttribute and (NAmanage.GetAttr(frame, "NAMenuMinimized") == true
		or NAmanage.GetAttr(frame, "NAMenuTransition") == true
		or NAmanage.GetAttr(frame, "NAMenuMaximized") == true) then
		return
	end
	const width = tonumber(frame.Size.X.Offset) or 0
	const height = tonumber(frame.Size.Y.Offset) or 0
	if width > 0 and height > 0 then
		NAmanage.SetAttr(frame, sizeXAttr, math.floor(width + 0.5))
		NAmanage.SetAttr(frame, sizeYAttr, math.floor(height + 0.5))
	end
end
NAmanage.ExecutorWindowSizing.GetSaved = function(frame, sizeXAttr, sizeYAttr)
	if frame and frame.GetAttribute then
		const width = tonumber(NAmanage.GetAttr(frame, sizeXAttr))
		const height = tonumber(NAmanage.GetAttr(frame, sizeYAttr))
		if width and height and width > 0 and height > 0 then
			return width, height
		end
	end
	return nil
end
NAmanage.ExecutorWindowSizing.Apply = function(frame, config)
	if not (frame and frame.Parent) then
		return false
	end
	if frame.GetAttribute and (NAmanage.GetAttr(frame, "NAMenuMinimized") == true
		or NAmanage.GetAttr(frame, "NAMenuTransition") == true
		or NAmanage.GetAttr(frame, "NAMenuMaximized") == true) then
		return false
	end
	config = type(config) == "table" and config or {}
	const key = tostring(config.key or frame.Name or "Window")
	const sizeXAttr = "NA"..key.."SavedSizeX"
	const sizeYAttr = "NA"..key.."SavedSizeY"
	const initializedAttr = "NA"..key.."DefaultSized"
	const profileAttr = "NA"..key.."ViewportProfile"
	const metrics = NAmanage.ExecutorWindowSizing.GetSize(config.baseWidth, config.baseHeight, config)
	const initialized = frame.GetAttribute and NAmanage.GetAttr(frame, initializedAttr) == true
	const currentWidth = tonumber(frame.Size.X.Offset) or 0
	const currentHeight = tonumber(frame.Size.Y.Offset) or 0
	local savedWidth, savedHeight = NAmanage.ExecutorWindowSizing.GetSaved(frame, sizeXAttr, sizeYAttr)
	local currentProfile = metrics.mobile and "mobile" or "desktop"
	if config.fillCompact == true and metrics.mobile then
		currentProfile = metrics.viewport.X < metrics.viewport.Y and "portrait" or "landscape"
	end
	const previousProfile = frame.GetAttribute and tostring(NAmanage.GetAttr(frame, profileAttr) or "") or ""
	const profileChanged = config.fillCompact == true and currentProfile ~= previousProfile
	if profileChanged or (metrics.mobile and previousProfile ~= currentProfile) then
		savedWidth, savedHeight = nil, nil
	end
	local targetWidth = metrics.width
	local targetHeight = metrics.height
	if savedWidth and savedHeight then
		targetWidth = math.clamp(math.floor(savedWidth + 0.5), metrics.minWidth, metrics.capWidth)
		targetHeight = math.clamp(math.floor(savedHeight + 0.5), metrics.minHeight, metrics.capHeight)
	elseif initialized and not profileChanged and currentWidth > 0 and currentHeight > 0 then
		targetWidth = math.clamp(math.floor(currentWidth + 0.5), metrics.minWidth, metrics.capWidth)
		targetHeight = math.clamp(math.floor(currentHeight + 0.5), metrics.minHeight, metrics.capHeight)
		if metrics.mobile and (targetWidth >= metrics.capWidth * 0.96 or targetWidth / math.max(targetHeight, 1) > 1.95 or targetHeight < metrics.height * 0.82) then
			targetWidth = metrics.width
			targetHeight = metrics.height
		end
	end
	if config.preserveAnchor ~= true then
		frame.AnchorPoint = Vector2.new(0, 0)
	end
	if frame.AbsoluteSize.X ~= math.floor(targetWidth * metrics.scale + 0.5) or frame.AbsoluteSize.Y ~= math.floor(targetHeight * metrics.scale + 0.5) then
		frame.Size = UDim2.fromOffset(targetWidth, targetHeight)
	end
	if frame.SetAttribute then
		NAmanage.SetAttr(frame, initializedAttr, true)
		NAmanage.SetAttr(frame, profileAttr, currentProfile)
	end
	NAmanage.ExecutorWindowSizing.Save(frame, sizeXAttr, sizeYAttr)
	if config.center == true and NAmanage.centerFrame then
		pcall(NAmanage.centerFrame, frame)
	end
	return true, metrics, targetWidth, targetHeight
end

do
	const cfg = {
		key = "NAChat";
		baseWidth = 760;
		baseHeight = 495;
		minWidth = 420;
		minHeight = 230;
		mobileMinWidth = 260;
		mobileMinHeight = 180;
		maxWidth = 1400;
		maxHeight = 920;
		viewportRatio = 0.96;
		screenPadding = 8;
		fillCompact = true;
		preserveAnchor = true;
	}

	NAmanage.NAChat_UpdateConversationLayout = function(frame)
		if not frame or frame:GetAttribute("NAChatConversationLayout") ~= true then return end
		const tabs = frame:FindFirstChild("Tabs")
		const body = frame:FindFirstChild("Container")
		if not tabs or not body then return end
		const scale = math.max(.01,NAmanage.ExecutorWindowSizing.GetScale())
		const width = frame.AbsoluteSize.X > 0 and frame.AbsoluteSize.X/scale or frame.Size.X.Offset
		const sidebar=frame:FindFirstChild("ChannelSidebar")
		if not sidebar then
			const iconOnly = width < 460
		const rail = iconOnly and 46 or (width < 620 and 108 or 132)
		tabs.Size = UDim2.new(0,rail,1,-66)
		body.Position = UDim2.fromOffset(rail+16,58)
		body.Size = UDim2.new(1,-(rail+24),1,-66)
		for _,button in tabs:GetChildren() do
			if button:IsA("TextButton") and button:GetAttribute("NAChatNav") == true then
				const icon,label = button:FindFirstChild("NavIcon"),button:FindFirstChild("NavLabel")
				if label then label.Visible = not iconOnly end
				if icon then
					icon.AnchorPoint = iconOnly and Vector2.new(.5,.5) or Vector2.new(0,.5)
					icon.Position = iconOnly and UDim2.fromScale(.5,.5) or UDim2.new(0,8,.5,0)
				end
			end
		end
			return
		end
		local wide=width>=620
		local group=frame:GetAttribute("NAChatGroupMode")==true
		local settings=frame:GetAttribute("NAChatGroupSettingsOpen")==true
		local sidebarOpen=frame:GetAttribute("NAChatSidebarOpen")==true
		local memberOpen=group and frame:GetAttribute("NAChatMembersOpen")==true and not settings
		local rail=50
		local sideWidth=wide and 198 or math.min(240,math.max(190,width-76))
		tabs.Size=UDim2.new(0,rail,1,-66)
		sidebar.Position=UDim2.fromOffset(64,58)
		sidebar.Size=UDim2.new(0,sideWidth,1,-66)
		sidebar.Visible=not settings and (wide or sidebarOpen)
		local x=wide and 64+sideWidth+8 or 64
		body.Position=UDim2.fromOffset(x,58)
		body.Size=UDim2.new(1,-(x+8),1,-66)
		for _,button in tabs:GetChildren() do
			if button:IsA("TextButton") and button:GetAttribute("NAChatNav")==true then
				local icon,label=button:FindFirstChild("NavIcon"),button:FindFirstChild("NavLabel")
				if label then label.Visible=false end
				if icon then icon.AnchorPoint=Vector2.new(.5,.5);icon.Position=UDim2.fromScale(.5,.5) end
			end
		end
		local tools=body:FindFirstChild("ToolsBar")
		local scroll=body:FindFirstChild("ChatScroll")
		local bar=body:FindFirstChild("MessageBar")
		local drawer=body:FindFirstChild("MemberDrawer")
		local window=frame:FindFirstChild("ServerSettingsView")
		if tools then
			local nav=tools:FindFirstChild("ToggleChannels")
			local members=tools:FindFirstChild("ToggleMembers")
			local channel=tools:FindFirstChild("NAChatGroups")
			local arrow=tools:FindFirstChild("ChannelDropdownIcon")
			local clear=tools:FindFirstChild("ClearChat")
			local utility=tools:FindFirstChild("ChatUtility")
			if utility then utility.Visible=frame:GetAttribute("NAChatUtilityAvailable")==true end
			if nav then nav.Visible=not wide end
			if members then members.Visible=group end
			if clear then clear.Visible=wide or not group end
			local left=wide and 0 or 38
			local right=(clear and clear.Visible and 48 or 0)+(members and members.Visible and 42 or 0)
			if utility and utility.Visible then utility.Position=UDim2.new(1,-right-36,.5,-17);right+=38 end
			if channel then channel.Position=UDim2.fromOffset(left,0);channel.Size=UDim2.new(1,-left-right,1,0) end
			if arrow then arrow.Position=UDim2.new(1,-right-6,.5,0) end
			if channel and channel:FindFirstChild("ChannelGlyph") then
				local slim=width<460
				channel.ChannelGlyph.Visible=not slim
				for _,key in {"ChannelName","ChannelDetail"} do
					local item=channel[key]
					item.Position=UDim2.fromOffset(slim and 4 or 47,item.Position.Y.Offset)
					item.Size=UDim2.new(1,slim and -26 or -80,0,item.Size.Y.Offset)
				end
			end
			if members then members.Position=UDim2.new(1,-(clear and clear.Visible and 88 or 40),.5,-17) end
		end
		local docked=memberOpen and width>=810
		if drawer then
			drawer.Visible=memberOpen
			drawer.Position=docked and UDim2.new(1,-202,0,49) or UDim2.fromOffset(2,49)
			drawer.Size=docked and UDim2.new(0,202,1,-54) or UDim2.new(1,-4,1,-54)
		end
		local context=bar and bar:FindFirstChild("ComposeContext")
		local expanded=context and context.Visible
		local inset=docked and 208 or 4
		if scroll then scroll.Size=UDim2.new(1,-inset,1,expanded and -149 or -127) end
		if bar then bar.Size=UDim2.new(1,-inset,0,expanded and 94 or 72) end
		if window then
			window.Visible=settings
			window.Position=UDim2.fromOffset(64,58);window.Size=UDim2.new(1,-72,1,-66)
			local nav=window:FindFirstChild("Sections")
			local editor=window:FindFirstChild("Editor")
			if nav and editor then
				local vertical=width>=670
				nav.Size=vertical and UDim2.new(0,150,1,-58) or UDim2.new(1,-16,0,38)
				nav.Position=UDim2.fromOffset(8,50)
				nav.AutomaticCanvasSize=vertical and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
				nav.ScrollingDirection=vertical and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
				local list=nav:FindFirstChildWhichIsA("UIListLayout")
				if list then list.FillDirection=vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal end
				for _,button in nav:GetChildren() do if button:IsA("TextButton") then button.Size=vertical and UDim2.new(1,-6,0,34) or UDim2.fromOffset(108,34) end end
				editor.Position=vertical and UDim2.fromOffset(166,50) or UDim2.fromOffset(8,94)
				editor.Size=vertical and UDim2.new(1,-174,1,-58) or UDim2.new(1,-16,1,-102)
			end
		end
	end
	NAmanage.NAChat_GetResizeBounds = function()
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(cfg.baseWidth, cfg.baseHeight, cfg)
		return Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(metrics.capWidth, metrics.capHeight)
	end

	NAmanage.NAChat_ApplyResponsive = function(center)
		const frame = NAUIMANAGER and NAUIMANAGER.NAchatFrame
		if not (frame and frame.Parent) then return false end
		if NAmanage.GetAttr(frame, "NAMenuMinimized") == true or NAmanage.GetAttr(frame, "NAMenuTransition") == true
			or NAmanage.GetAttr(frame, "NAMenuMaximized") == true then
			return false
		end

		const ok, metrics = NAmanage.ExecutorWindowSizing.Apply(frame, cfg)
		if not ok then return false end
		const limit = frame:FindFirstChildOfClass("UISizeConstraint") or InstanceNew("UISizeConstraint", frame)
		const low = Vector2.new(metrics.minWidth, metrics.minHeight)
		if limit.MinSize ~= low then limit.MinSize = low end
		NAmanage.NAChat_UpdateConversationLayout(frame)
		if center == true and frame.Visible then
			Defer(function()
				if frame.Parent and frame.Visible and NAmanage.GetAttr(frame, "NAMenuTransition") ~= true then
					NAmanage.centerFrame(frame)
				end
			end)
		end
		return true
	end
end

NAmanage.ScriptHub_UpdateResponsiveLayout = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if not (ui and ui.frame) then
		return false
	end
	const width = math.max(1, ui.frame.AbsoluteSize.X / NAmanage.ExecutorWindowSizing.GetScale())
	const previousCompact = hub.compact == true
	const previousPhone = hub.phone == true
	hub.compact = IsOnMobile == true or width < 690
	hub.phone = width < 500
	return previousCompact ~= hub.compact or previousPhone ~= hub.phone
end

NAmanage.ScriptHub_ApplyResponsive = function(center)
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const frame = ui and ui.frame
	if not frame then
		return false
	end
	const ok = NAmanage.ExecutorWindowSizing.Apply(frame, {
		key = "ScriptHub";
		baseWidth = 710;
		baseHeight = 475;
		minWidth = 560;
		minHeight = 360;
		mobileMinWidth = 320;
		mobileMinHeight = 300;
		center = center == true;
	})
	if not ok then
		return false
	end
	const changed = NAmanage.ScriptHub_UpdateResponsiveLayout()
	if changed and #hub.entries > 0 and hub.rendering ~= true then
		Defer(NAmanage.ScriptHub_Render)
	end
	return true
end

NAmanage.ScriptHub_GetUI = function()
	const hub = NAmanage.ScriptHub
	const frame = NAUIMANAGER and NAUIMANAGER.ScriptHubFrame
	const container = frame and frame:FindFirstChild("Container")
	const controls = container and container:FindFirstChild("Controls")
	const topbar = frame and frame:FindFirstChild("Topbar")
	const searchRow = container and container:FindFirstChild("SearchRow")
	hub.ui = {
		frame = frame;
		container = container;
		topbar = topbar;
		title = topbar and topbar:FindFirstChild("Title");
		publicTab = topbar and topbar:FindFirstChild("PublicTab");
		supportedTab = topbar and topbar:FindFirstChild("SupportedTab");
		savedTab = topbar and topbar:FindFirstChild("SavedTab");
		engine = topbar and topbar:FindFirstChild("Engine");
		searchRow = searchRow;
		options = searchRow and searchRow:FindFirstChild("SearchOptions");
		searchBox = container and container:FindFirstChild("SearchBox", true);
		search = container and container:FindFirstChild("Search", true);
		controls = controls;
		first = controls and controls:FindFirstChild("First");
		prev = controls and controls:FindFirstChild("Prev");
		pageInfo = controls and controls:FindFirstChild("PageInfo");
		next = controls and controls:FindFirstChild("Next");
		last = controls and controls:FindFirstChild("Last");
		filter = controls and controls:FindFirstChild("Filter");
		results = container and container:FindFirstChild("Results");
	}
	return hub.ui
end

NAmanage.ScriptHub_SetButtonEnabled = function(button, enabled)
	if not (button and button:IsA("GuiButton")) then
		return
	end
	button.Active = enabled == true
	button.AutoButtonColor = false
	button.TextTransparency = enabled and 0 or 0.45
	button.BackgroundTransparency = enabled and 0.2 or 0.55
end

NAmanage.ScriptHub_UpdateTabButton = function(button, selected)
	if not (button and button:IsA("GuiButton")) then
		return
	end
	button.Active = true
	button.AutoButtonColor = true
	button.TextTransparency = 0
	button.BackgroundTransparency = selected and 0.04 or 0.28
	button.BackgroundColor3 = selected and Color3.fromRGB(72, 54, 104) or Color3.fromRGB(29, 30, 40)
	const stroke = button:FindFirstChild("UIStroker")
	if stroke and stroke:IsA("UIStroke") then
		stroke.Transparency = selected and 0.08 or 0.5
	end
end

NAmanage.ScriptHub_UpdateControls = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if not ui then
		return
	end
	const page = math.max(tonumber(hub.page) or 1, 1)
	const total = math.max(tonumber(hub.totalPages) or 1, 1)
	if ui.pageInfo then
		ui.pageInfo.Text = hub.tabMode == "public" and hub.pagesKnown == false and Format("Page %d", page) or Format("Page %d / %d", page, total)
	end
	if ui.filter then
		if hub.tabMode == "supported" then
			ui.filter.Text = hub.catalogMode == "games" and "Catalog: Games" or hub.catalogMode == "other" and "Catalog: Other" or "Catalog: All"
		elseif hub.tabMode == "saved" then
			ui.filter.Text = "Saved: Local"
		else
			ui.filter.Text = hub.filterMode == "keyless" and "Filter: Keyless" or hub.filterMode == "key" and "Filter: Key Req" or "Filter: All"
		end
	end
	const ready = hub.searching ~= true
	NAmanage.ScriptHub_SetButtonEnabled(ui.first, ready and page > 1)
	NAmanage.ScriptHub_SetButtonEnabled(ui.prev, ready and page > 1)
	NAmanage.ScriptHub_SetButtonEnabled(ui.next, ready and page < total)
	NAmanage.ScriptHub_SetButtonEnabled(ui.last, ready and page < total and (hub.tabMode ~= "public" or hub.pagesKnown ~= false))
	NAmanage.ScriptHub_SetButtonEnabled(ui.filter, ready and hub.tabMode ~= "saved")
	NAmanage.ScriptHub_SetButtonEnabled(ui.engine, ready and hub.tabMode == "public")
	NAmanage.ScriptHub_SetButtonEnabled(ui.search, ready)
	if ui.options then
		const opts = hub.searchOpts
		const active = opts and (opts.mode ~= "all" or opts.include ~= "" or opts.exclude ~= "" or hub.tabMode == "public" and opts.hidePaid)
		NAmanage.ScriptHub_SetButtonEnabled(ui.options, ready)
		ui.options.BackgroundColor3 = active and Color3.fromRGB(72, 54, 104) or Color3.fromRGB(31, 32, 42)
	end
	NAmanage.ScriptHub_UpdateTabButton(ui.publicTab, hub.tabMode == "public")
	NAmanage.ScriptHub_UpdateTabButton(ui.supportedTab, hub.tabMode == "supported")
	NAmanage.ScriptHub_UpdateTabButton(ui.savedTab, hub.tabMode == "saved")
	if ui.search then
		ui.search.Text = hub.searching and (hub.tabMode == "supported" and "Loading..." or "Searching...") or "Search"
	end
end
NAmanage.ScriptHub_UpdateHeader = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if not ui then
		return
	end
	if ui.engine then
		local text = hub.phone and hub.engine or ("API: "..hub.engine)
		local icon = "chevron-down"
		if hub.tabMode == "supported" then
			text, icon = "Catalog: NA", nil
		elseif hub.tabMode == "saved" then
			text, icon = "Storage: Local", nil
		end
		NAmanage.SetIcon(ui.engine, icon, {text = text})
	end
	if ui.title then
		ui.title.Text = hub.tabMode == "supported" and "Script Hub - NA Scripts" or hub.tabMode == "saved" and "Script Hub - Saved Scripts" or "Script Hub"
	end
	if ui.supportedTab then
		ui.supportedTab.Text = "NA Scripts"
	end
	if ui.savedTab then
		ui.savedTab.Text = hub.phone and "Saved" or "Saved Scripts"
	end
	if ui.searchBox then
		const mode = hub.searchOpts and hub.searchOpts.mode
		if mode == "game" then
			ui.searchBox.PlaceholderText = "Full game name"
		elseif mode == "script" then
			ui.searchBox.PlaceholderText = "Full script title"
		elseif hub.tabMode == "supported" then
			ui.searchBox.PlaceholderText = "Search NA scripts"
		elseif hub.tabMode == "saved" then
			ui.searchBox.PlaceholderText = "Search saved scripts"
		elseif hub.engine == "RScripts" then
			ui.searchBox.PlaceholderText = "Search for scripts (rscripts.net)"
		elseif hub.engine == "RoScripts" then
			ui.searchBox.PlaceholderText = "Search for scripts (roscripts.io)"
		elseif hub.engine == "RobloxScripts" then
			ui.searchBox.PlaceholderText = "Search for scripts (robloxscripts.com)"
		elseif hub.engine == "HaxHell" then
			ui.searchBox.PlaceholderText = "Search for scripts (haxhell.com)"
		else
			ui.searchBox.PlaceholderText = "Search for scripts (scriptblox.com)"
		end
	end
	NAmanage.ScriptHub_UpdateControls()
end

NAmanage.ScriptHub_CloseSearchOptions = function()
	const hub = NAmanage.ScriptHub
	if hub.searchMenu then
		hub.searchMenu:Destroy()
		hub.searchMenu = nil
	end
end

NAmanage.ScriptHub_CloseEngineDropdown = function()
	const hub = NAmanage.ScriptHub
	if hub.engineDropdown and hub.engineDropdown.Parent then
		hub.engineDropdown:Destroy()
	end
	if hub.ui and hub.ui.frame then
		local dismiss = hub.ui.frame:FindFirstChild("EngineDropdownDismiss")
		if dismiss then dismiss:Destroy() end
	end
	hub.engineDropdown = nil
end

NAmanage.ScriptHub_SelectEngine = function(engine)
	const hub = NAmanage.ScriptHub
	if hub.searching or hub.tabMode ~= "public" or not table.find(hub.engines, engine) then
		return false
	end
	NAmanage.ScriptHub_CloseEngineDropdown()
	if hub.engine == engine then
		NAmanage.ScriptHub_UpdateHeader()
		return true
	end
	hub.engine = engine
	hub.page = 1
	hub.totalPages = 1
	hub.entries = {}
	hub.loaded = false
	hub.query = ""
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if ui and ui.searchBox then ui.searchBox.Text = "" end
	NAmanage.ScriptHub_UpdateHeader()
	NAmanage.ScriptHub_Fetch("", 1)
	return true
end

NAmanage.ScriptHub_ToggleEngineDropdown = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	NAmanage.ScriptHub_CloseSearchOptions()
	if hub.searching or hub.tabMode ~= "public" or not (ui and ui.frame and ui.engine) then
		NAmanage.ScriptHub_CloseEngineDropdown()
		return false
	end
	if hub.engineDropdown and hub.engineDropdown.Parent then
		NAmanage.ScriptHub_CloseEngineDropdown()
		return true
	end
	local dismiss = Instance.new("TextButton", ui.frame)
	dismiss.Name = "EngineDropdownDismiss"
	dismiss.BorderSizePixel = 0
	dismiss.BackgroundTransparency = 1
	dismiss.Size = UDim2.fromScale(1, 1)
	dismiss.Text = ""
	dismiss.AutoButtonColor = false
	dismiss.ZIndex = 209
	dismiss.MouseButton1Click:Connect(NAmanage.ScriptHub_CloseEngineDropdown)
	local menu = Instance.new("Frame", ui.frame)
	menu.Name = "EngineDropdown"
	menu.BorderSizePixel = 0
	menu.BackgroundColor3 = Color3.fromRGB(20, 21, 28)
	menu.BackgroundTransparency = 0.03
	menu.AnchorPoint = Vector2.new(1, 0)
	menu.Position = UDim2.new(1, -10, 0, ui.topbar and (ui.topbar.Position.Y.Offset + ui.topbar.Size.Y.Offset + 4) or 70)
	const width = math.clamp(ui.frame.AbsoluteSize.X / NAmanage.ExecutorWindowSizing.GetScale() - 20, 1, 240)
	menu.Size = UDim2.fromOffset(width, #hub.engines * 30 + 60 + (hub.rsKey and 30 or 0))
	menu.ZIndex = 210
	Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 6)
	local menuStroke = Instance.new("UIStroke", menu)
	menuStroke.Color = Color3.fromRGB(155, 100, 255)
	menuStroke.Transparency = 0.22
	menuStroke.Thickness = 1
	local padding = Instance.new("UIPadding", menu)
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.PaddingLeft = UDim.new(0, 4)
	padding.PaddingRight = UDim.new(0, 4)
	local layout = Instance.new("UIListLayout", menu)
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	for index, engine in hub.engines do
		local option = Instance.new("TextButton", menu)
		option.Name = "API_"..tostring(engine)
		option.LayoutOrder = index
		option.BorderSizePixel = 0
		option.BackgroundColor3 = engine == hub.engine and Color3.fromRGB(72, 54, 104) or Color3.fromRGB(31, 32, 42)
		option.BackgroundTransparency = engine == hub.engine and 0.04 or 0.12
		option.Size = UDim2.new(1, 0, 0, 28)
		option.Text = engine
		option.TextColor3 = Color3.fromRGB(245, 246, 250)
		option.TextSize = 12
		option.FontFace = NAmanage.uiBoldFont
		option.ZIndex = 211
		Instance.new("UICorner", option).CornerRadius = UDim.new(0, 5)
		option.MouseButton1Click:Connect(function()
			NAmanage.ScriptHub_SelectEngine(engine)
		end)
	end

	const keyBox = Instance.new("TextBox", menu)
	keyBox.Name = "RScriptsKey"
	keyBox.LayoutOrder = #hub.engines + 1
	keyBox.Size = UDim2.new(1, 0, 0, 28)
	keyBox.BorderSizePixel = 0
	keyBox.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
	keyBox.TextColor3 = Color3.fromRGB(240, 240, 248)
	keyBox.PlaceholderColor3 = Color3.fromRGB(167, 167, 185)
	keyBox.Font = Enum.Font.Gotham
	keyBox.TextSize = 11
	keyBox.Text = ""
	keyBox.PlaceholderText = hub.rsKey and "Replace RScripts API key" or "RScripts API key (optional)"
	keyBox.ClearTextOnFocus = false
	keyBox.TextTruncate = Enum.TextTruncate.AtEnd
	keyBox.ZIndex = 211
	Instance.new("UICorner", keyBox).CornerRadius = UDim.new(0, 5)
	keyBox.FocusLost:Connect(function(enter)
		if not enter then return end
		const key = keyBox.Text:match("^%s*(.-)%s*$")
		keyBox.Text = ""
		if key == "" then return end
		hub.rsKey = key
		NAmanage.ScriptHub_CloseEngineDropdown()
		DoNotif("RScripts API key set for this session.", 2, "Script Hub")
		if hub.engine == "RScripts" then
			NAmanage.ScriptHub_Fetch(hub.query, 1)
		else
			NAmanage.ScriptHub_SelectEngine("RScripts")
		end
	end)
	const note = Instance.new("TextLabel", menu)
	note.Name = "KeyNote"
	note.LayoutOrder = #hub.engines + 2
	note.BackgroundTransparency = 1
	note.Size = UDim2.new(1, 0, 0, 18)
	note.Text = "Optional key · this session only"
	note.TextColor3 = Color3.fromRGB(167, 167, 185)
	note.Font = Enum.Font.Gotham
	note.TextSize = 10
	note.ZIndex = 211
	if hub.rsKey then
		const clear = Instance.new("TextButton", menu)
		clear.Name = "ClearRScriptsKey"
		clear.LayoutOrder = #hub.engines + 3
		clear.Size = UDim2.new(1, 0, 0, 28)
		clear.BorderSizePixel = 0
		clear.BackgroundColor3 = Color3.fromRGB(72, 39, 46)
		clear.TextColor3 = Color3.fromRGB(245, 235, 238)
		clear.Text = "Clear RScripts API key"
		clear.Font = Enum.Font.Gotham
		clear.TextSize = 11
		clear.ZIndex = 211
		Instance.new("UICorner", clear).CornerRadius = UDim.new(0, 5)
		clear.MouseButton1Click:Connect(function()
			hub.rsKey = nil
			NAmanage.ScriptHub_CloseEngineDropdown()
			if hub.engine == "RScripts" then NAmanage.ScriptHub_Fetch(hub.query, 1) end
		end)
	end
	hub.engineDropdown = menu
	return true
end

NAmanage.ScriptHub_SaveTabState = function()
	const hub = NAmanage.ScriptHub
	const state = type(hub.tabStates[hub.tabMode]) == "table" and hub.tabStates[hub.tabMode] or {}
	state.entries = hub.entries
	state.query = hub.query
	state.page = hub.page
	state.totalPages = hub.totalPages
	state.pagesKnown = hub.pagesKnown
	state.loaded = hub.loaded
	state.searchOpts = hub.searchOpts
	hub.tabStates[hub.tabMode] = state
end

NAmanage.ScriptHub_RestoreTabState = function(tabMode)
	const hub = NAmanage.ScriptHub
	const state = type(hub.tabStates[tabMode]) == "table" and hub.tabStates[tabMode] or {}
	const sameOpts = state.searchOpts == hub.searchOpts
	hub.loaded = sameOpts and state.loaded == true
	hub.entries = hub.loaded and state.entries or {}
	hub.query = tostring(state.query or "")
	hub.page = sameOpts and math.max(math.floor(tonumber(state.page) or 1), 1) or 1
	hub.totalPages = hub.loaded and math.max(math.floor(tonumber(state.totalPages) or 1), 1) or 1
	hub.pagesKnown = not hub.loaded or state.pagesKnown ~= false
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if ui and ui.searchBox then
		ui.searchBox.Text = hub.query
	end
end

NAmanage.ScriptHub_SetTab = function(tabMode)
	const hub = NAmanage.ScriptHub
	NAmanage.ScriptHub_CloseEngineDropdown()
	NAmanage.ScriptHub_CloseSearchOptions()
	if not table.find(hub.tabModes, tabMode) or tabMode == hub.tabMode then
		return false
	end
	NAmanage.ScriptHub_SaveTabState()
	hub.fetchToken += 1
	hub.searching = false
	hub.tabMode = tabMode
	NAmanage.ScriptHub_RestoreTabState(tabMode)
	NAmanage.ScriptHub_ClearImageCache()
	NAmanage.ScriptHub_UpdateHeader()
	if hub.loaded then
		NAmanage.ScriptHub_Render()
	elseif tabMode == "supported" then
		NAmanage.ScriptHub_LoadSupported(hub.query, hub.page)
	elseif tabMode == "saved" then
		NAmanage.ScriptHub_LoadSaved(hub.query, hub.page)
	else
		NAmanage.ScriptHub_Fetch(hub.query, hub.page)
	end
	return true
end

NAmanage.ScriptHub_ClearResults = function()
	NAlib.disconnect("NAScriptHubCards")
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const results = ui and ui.results
	if not results then
		return
	end
	for _, child in results:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	results.CanvasPosition = Vector2.new(0, 0)
end

NAmanage.ScriptHub_Message = function(text, color)
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const results = ui and ui.results
	if not results then
		return
	end
	NAmanage.ScriptHub_ClearResults()
	const template = ui.container and ui.container:FindFirstChild("StatusTemplate")
	const message = template and template:Clone() or InstanceNew("TextLabel")
	message.Name = "ScriptHubMessage"
	message.Visible = true
	message.BackgroundTransparency = 1
	message.BorderSizePixel = 0
	message.Parent = results
	message.Size = UDim2.new(1, -4, 0, 54)
	message.Text = tostring(text or "")
	message.TextWrapped = true
	message.TextColor3 = Color3.fromRGB(240, 240, 248)
	message.TextSize = 14
	message.FontFace = Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

end

NAmanage.ScriptHub_RequiresKey = function(data)
	const engine = type(data) == "table" and data.naProvider or NAmanage.ScriptHub.engine
	if type(data) == "table" and data.naSaved == true then
		return data.requiresKey == true
	end
	if type(data) == "table" and data.naCatalog == true then
		return false
	end
	local value
	if engine == "RScripts" then
		value = data.isKeySystem
		if value == nil then value = data.keySystem end
		if value == nil then value = data.key end
	elseif engine == "HaxHell" then
		const flags = type(data.flags) == "table" and data.flags or {}
		value = flags.keySystem
	else
		value = data.key
	end
	if value == nil and type(data.accessType) == "string" then
		value = Lower(data.accessType) == "key"
	end
	if type(value) == "boolean" then
		return value
	elseif type(value) == "number" then
		return value ~= 0
	elseif type(value) == "string" then
		const normalized = Lower(value)
		if normalized == "" or normalized == "false" or normalized == "0" or normalized == "none" or normalized == "n/a" then
			return false
		end
		if Find(normalized, "no key", 1, true) or Find(normalized, "keyless", 1, true) then
			return false
		end
		return true
	end
	return value ~= nil and value ~= false
end

NAmanage.ScriptHub_IsPaid = function(data)
	const flags = type(data.flags) == "table" and data.flags or {}
	return data.paid == true or data.isPaid == true or flags.isPaid == true or Lower(tostring(data.scriptType or "")) == "paid" or Lower(tostring(data.accessType or "")) == "paid"
end

NAmanage.ScriptHub_PassesFilter = function(data, mode, hidePaid)
	if type(data) == "table" and (data.naCatalog == true or data.naSaved == true) then
		return true
	end
	if hidePaid and NAmanage.ScriptHub_IsPaid(data) then return false end
	if mode == "keyless" then
		return not NAmanage.ScriptHub_RequiresKey(data)
	elseif mode == "key" then
		return NAmanage.ScriptHub_RequiresKey(data)
	end
	return true
end

NAmanage.ScriptHub_GetGameName = function(data)
	const gameData = type(data.game) == "table" and data.game or {}
	const names = table.pack(gameData.name, gameData.title, gameData.gameName, gameData.displayName, data.gameName, data.game)
	for index = 1, names.n do
		const name = names[index]
		if type(name) == "string" and Find(name, "%S") then
			return name
		end
	end
	return ""
end

NAmanage.ScriptHub_SearchText = function(value)
	if type(value) ~= "string" then return "" end
	return Lower(value:gsub("%s+", " "):match("^%s*(.-)%s*$"))
end

NAmanage.ScriptHub_MakeSearch = function(query, opts)
	opts = opts or {}
	const function split(value)
		const terms = {}
		for term in tostring(value or ""):gmatch("[^,\r\n]+") do
			term = NAmanage.ScriptHub_SearchText(term)
			if term ~= "" then Insert(terms, term) end
		end
		return terms
	end
	return {
		mode = opts.mode or "all";
		query = NAmanage.ScriptHub_SearchText(query);
		include = split(opts.include);
		exclude = split(opts.exclude);
		hidePaid = opts.hidePaid == true;
	}
end

NAmanage.ScriptHub_PassesSearch = function(data, spec)
	const exact = spec.query ~= "" and spec.mode ~= "all"
	const keywords = #spec.include > 0 or #spec.exclude > 0
	if not exact and not keywords then return true end
	const searchText = NAmanage.ScriptHub_SearchText
	const title = searchText(data.title or data.name)
	const gameName = searchText(NAmanage.ScriptHub_GetGameName(data))
	const query = spec.query
	if exact and spec.mode == "game" then
		if NAmanage.ScriptHub_IsUniversal(data) then return false end
		const slug = type(data.game) == "table" and searchText(data.game.slug) or ""
		if gameName ~= query and slug ~= GSub(query, " ", "-") then return false end
	elseif exact and spec.mode == "script" then
		if title ~= query and searchText(data.naListingTitle) ~= query then return false end
	end
	if not keywords then return true end
	const desc = searchText(data.description)
	const function has(term)
		return Find(title, term, 1, true) or Find(gameName, term, 1, true) or Find(desc, term, 1, true)
	end
	for _, term in spec.exclude do
		if has(term) then return false end
	end
	for _, term in spec.include do
		if has(term) then return true end
	end
	return #spec.include == 0
end

NAmanage.ScriptHub_GetSourceInfo = function(data)
	if type(data) ~= "table" then return "", false end
	if data.naSaved == true then
		if type(readfile) ~= "function" or type(data.savedPath) ~= "string" or data.savedPath == "" then
			return "", false
		end
		local ok, source = pcall(readfile, data.savedPath)
		return ok and type(source) == "string" and source or "", false
	end
	const engine = data.naProvider or NAmanage.ScriptHub.engine
	const links = type(data.links) == "table" and data.links or {}
	const raw = type(data.source) == "table" and data.source or {}
	local values
	if data.naCatalog == true then
		values = { data.scriptUrl }
	elseif engine == "RScripts" then
		values = { data.rawScript, data.scriptLink, data.raw, data.script }
	elseif engine == "RoScripts" then
		values = { data.loadstring, data.rawUrl, data.script }
	elseif engine == "HaxHell" then
		values = { links.raw, raw.rawUrl, raw.code, data.rawScriptUrl, data.script }
	else
		values = { data.script, data.rawScriptUrl, data.scriptLink, data.raw, data.rawScript }
	end
	for _, value in values do
		if type(value) == "string" and value:find("%S") then
			return value, value:match("^https?://") ~= nil
		end
	end
	return "", false
end

NAmanage.ScriptHub_ResolveSource = function(data)
	local source, isUrl = NAmanage.ScriptHub_GetSourceInfo(data)
	if source == "" then
		return false, nil, "script source unavailable"
	end
	if isUrl then
		local ok, body, err = NAmanage.HttpGet(source, { timeout = 12; maxAttempts = 3; Headers = { Accept = "text/plain,*/*" } })
		if not ok or type(body) ~= "string" or body == "" then
			return false, nil, tostring(err or "failed to download script")
		end
		source = body
	end
	return true, source
end

NAmanage.ScriptHub_SafeRunEntry = function(data)
	local source, isUrl = NAmanage.ScriptHub_GetSourceInfo(data)
	if source == "" then
		DoNotif("Script source unavailable.", 3, "Script Hub")
		return false
	end
	const chunkName = "@NA-ScriptHub/"..tostring(data.title or data.name or "Script")
	if isUrl then
		local okRun, runErr = NAmanage.RunURL(source, false, chunkName)
		if okRun ~= true then
			DoNotif("Safe execution failed: "..tostring(runErr or "unable to queue URL"), 4, "Script Hub")
			return false
		end
	else
		local okRun, runErr = NAmanage.RunSourceInEnv(source, chunkName)
		if okRun ~= true then
			DoNotif("Safe execution failed: "..tostring(runErr or "unable to queue source"), 4, "Script Hub")
			return false
		end
	end
	DoNotif("Safe Execute queued "..tostring(data.title or data.name or "script"), 2, "Script Hub")
	return true
end

NAmanage.ScriptHub_RunEntry = function(data)
	SpawnCall(function()
		local source, isUrl = NAmanage.ScriptHub_GetSourceInfo(data)
		if source == "" then
			DoNotif("Script source unavailable.", 3, "Script Hub")
			return
		end
		local body = source
		if isUrl then
			body = game:HttpGet(source)
		end
		const chunkName = "@NA-ScriptHub/"..tostring(data.title or data.name or "Script")
		local fn, loadErr = NAmanage.RawCompile(body, chunkName)
		if not fn then
			error(tostring(loadErr or "compile error"), 0)
		end
		fn()
		DoNotif("Executed "..tostring(data.title or data.name or "script"), 2, "Script Hub")
	end)
end

NAmanage.ScriptHub_CopyEntry = function(data)
	if type(setclipboard) ~= "function" then
		DoNotif("Clipboard API unavailable.", 3, "Script Hub")
		return
	end
	local source, isUrl = NAmanage.ScriptHub_GetSourceInfo(data)
	if not isUrl then
		DoNotif("No script URL available to copy as a loadstring.", 3, "Script Hub")
		return
	end
	local loader = "loadstring(game:HttpGet("..string.format("%q", source).."))()"
	local okCopy = pcall(setclipboard, loader)
	DoNotif(okCopy and "Loadstring copied." or "Failed to copy loadstring.", 2, "Script Hub")
end

NAmanage.ScriptHub_JoinEntry = function(data)
	const hub = NAmanage.ScriptHub
	const placeId = tonumber(NAmanage.ScriptHub_GetPlaceId(data))
	if not placeId or placeId <= 0 then
		DoNotif("This catalog entry does not have a valid place ID.", 3, "Script Hub")
		return false
	end
	if tonumber((game and game.PlaceId) or PlaceId) == placeId then
		DoNotif("You are already in "..tostring(data.gameName or data.name or "this game")..".", 3, "Script Hub")
		return false
	end
	const now = os.clock()
	if hub.joiningPlaceId == placeId and now - (tonumber(hub.joiningStartedAt) or 0) < 3 then
		DoNotif("A teleport to this game is already being attempted.", 3, "Script Hub")
		return false
	end
	hub.joiningPlaceId = placeId
	hub.joiningStartedAt = now
	if not (cmd and type(cmd.run) == "function") then
		hub.joiningPlaceId = nil
		DoNotif("The teleporttoplace command is unavailable.", 3, "Script Hub")
		return false
	end
	local okRun, runErr = pcall(cmd.run, { "teleporttoplace", tostring(placeId) })
	if not okRun then
		hub.joiningPlaceId = nil
		DoNotif("Could not run teleporttoplace: "..tostring(runErr), 4, "Script Hub")
		return false
	end
	task.delay(3, function()
		if hub.joiningPlaceId == placeId then
			hub.joiningPlaceId = nil
		end
	end)
	return true
end

NAmanage.ScriptHub_IsUniversal = function(data)
	if type(data) ~= "table" then
		return false
	end
	return data.isUniversal == true or data.universal == true or Lower(tostring(data.type or "")) == "universal"
end

NAmanage.ScriptHub_NormalizeGameName = function(value)
	return GSub(Lower(tostring(value or "")), "[^%w]", "")
end

NAmanage.ScriptHub_GetPlaceId = function(data)
	if type(data) ~= "table" or NAmanage.ScriptHub_IsUniversal(data) then
		return nil
	end
	const gameData = type(data.game) == "table" and data.game or {}
	const candidates = {
		data.naResolvedPlaceId,
		type(data.placeIds) == "table" and data.placeIds[1],
		data.placeId,
		data.rootPlaceId,
		data.gameId,
		gameData.placeId,
		gameData.rootPlaceId,
		gameData.gameId,
		gameData.id,
	}
	for _, candidate in candidates do
		const text = tostring(candidate or "")
		if Match(text, "^%d+$") and tonumber(text) and tonumber(text) > 0 then
			return tonumber(text)
		end
	end
	for _, value in {
		data.gameLink,
		data.gameUrl,
		data.url,
		gameData.robloxUrl,
		gameData.gameLink,
		gameData.gameUrl,
		gameData.url,
	} do
		if type(value) == "string" then
			const placeId = Match(value, "roblox%.com/games/(%d+)") or Match(value, "/games/(%d+)")
			if placeId and tonumber(placeId) then
				return tonumber(placeId)
			end
		end
	end
	return nil
end

NAmanage.ScriptHub_SanitizeImageName = function(value)
	return GSub(tostring(value or "image"), "[^%w%._%-]", "_")
end

NAmanage.ScriptHub_HashImageURL = function(value)
	value = tostring(value or "")
	local hash = 0
	for index = 1, #value do
		hash = (hash * 31 + string.byte(value, index)) % 4294967296
	end
	return Format("%08x", hash)
end

NAmanage.ScriptHub_NormalizeImageURL = function(value, base)
	if type(value) ~= "string" then
		return nil
	end
	const trimmed = Match(value, "^%s*(.-)%s*$") or ""
	if trimmed == "" then
		return nil
	end
	if Match(trimmed, "^rbxassetid://") or Match(trimmed, "^rbxthumb://") then
		return trimmed
	end
	if Match(trimmed, "^https?://") then
		return trimmed
	end
	if Sub(trimmed, 1, 2) == "//" then
		return "https:"..trimmed
	end
	if type(base) ~= "string" or base == "" then
		return trimmed
	end
	if Sub(trimmed, 1, 1) == "/" then
		return base..trimmed
	end
	return base.."/"..trimmed
end

NAmanage.ScriptHub_IsMeaningfulImageURL = function(value)
	if type(value) ~= "string" or value == "" then
		return false
	end
	return not Find(Lower(value), "no-script", 1, true)
end

NAmanage.ScriptHub_PickImageURL = function(values, base)
	for _, value in values do
		const normalized = NAmanage.ScriptHub_NormalizeImageURL(value, base)
		if normalized and NAmanage.ScriptHub_IsMeaningfulImageURL(normalized) then
			return normalized
		end
	end
	return nil
end

NAmanage.ScriptHub_ResolveImageURL = function(data)
	const engine = type(data) == "table" and data.naProvider or NAmanage.ScriptHub.engine
	if type(data) ~= "table" then
		return nil
	end
	if data.naSaved == true then
		return NAmanage.ScriptHub_PickImageURL({ data.imageUrl, data.image }, "")
	end
	if data.naCatalog == true then
		return NAmanage.ScriptHub_PickImageURL({ data.imageUrl, data.image }, "")
	end
	const gameData = type(data.game) == "table" and data.game or {}
	if engine == "RScripts" then
		return NAmanage.ScriptHub_PickImageURL({
			data.image,
			data.imageUrl,
			data.thumbnail,
			data.cover,
			data.banner,
			data.img,
			gameData.thumbnailUrl,
			gameData.logoUrl,
			gameData.imgurl,
			gameData.imageUrl,
			gameData.image,
			gameData.thumbnail,
			gameData.cover,
			gameData.banner,
			gameData.gameLogo,
		}, "https://rscripts.net")
	elseif engine == "RoScripts" then
		return NAmanage.ScriptHub_PickImageURL({
			data.image,
			gameData.image,
		}, "https://roscripts.io")
	elseif engine == "RobloxScripts" then
		return NAmanage.ScriptHub_PickImageURL({
			data.image,
			data.imageUrl,
			data.thumbnail,
			gameData.iconUrl,
			gameData.image,
		}, "https://robloxscripts.com")
	elseif engine == "HaxHell" then
		const media = type(data.media) == "table" and data.media or {}
		return NAmanage.ScriptHub_PickImageURL({
			media.thumbnailUrl,
			data.image,
			data.imageUrl,
			data.thumbnail,
			gameData.thumbnailUrl,
			gameData.iconUrl,
			gameData.imageUrl,
			gameData.image,
		}, "https://haxhell.com")
	end
	return NAmanage.ScriptHub_PickImageURL({
		data.image,
		data.imageUrl,
		data.thumbnail,
		data.coverImage,
		data.icon,
		gameData.imageUrl,
		gameData.thumbnail,
		gameData.image,
		gameData.coverImage,
		gameData.icon,
	}, "https://scriptblox.com")
end

NAmanage.ScriptHub_BuildPlaceThumbnail = function(placeId)
	const id = tostring(placeId or "")
	if id == "" or id == "0" then
		return nil
	end
	return "https://www.roblox.com/Thumbs/PlaceThumbnail.ashx?width=420&height=270&format=png&placeId="..id
end

NAmanage.ScriptHub_BuildGameIcon = function(universeId, placeId)
	return NAmanage.ScriptHub_BuildPlaceThumbnail(placeId)
end

NAmanage.ScriptHub_GetSavedPaths = function()
	local base, scriptsDir = NAmanage.ExecutorScriptsBase()
	return base, scriptsDir, base.."/script-hub-saved.json"
end

NAmanage.ScriptHub_EnsureSavedStorage = function()
	if type(writefile) ~= "function" then
		return false
	end
	const base, scriptsDir = NAmanage.ScriptHub_GetSavedPaths()
	if type(NAmanage.safeMakeFolder) == "function" then
		return NAmanage.safeMakeFolder(base) == true and NAmanage.safeMakeFolder(scriptsDir) == true
	end
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return false
	end
	for _, path in { base, scriptsDir } do
		local okFolder, exists = pcall(isfolder, path)
		if not okFolder or not exists and not pcall(makefolder, path) then
			return false
		end
	end
	return true
end

NAmanage.ScriptHub_ReadSavedRecords = function()
	const records = {}
	local _, scriptsDir, indexPath = NAmanage.ScriptHub_GetSavedPaths()
	if type(isfile) ~= "function" or type(readfile) ~= "function" or not isfile(indexPath) then
		return records
	end
	local okRead, raw = pcall(readfile, indexPath)
	if not okRead or type(raw) ~= "string" or raw == "" then
		return records
	end
	local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, raw)
	if not okDecode or type(decoded) ~= "table" then
		return records
	end
	const sourceRecords = type(decoded.entries) == "table" and decoded.entries or decoded
	for _, record in sourceRecords do
		if type(record) == "table" and type(record.savedId) == "string" and type(record.title) == "string" and type(record.fileName) == "string" then
			const path = scriptsDir.."/"..record.fileName
			if isfile(path) then
				record.savedPath = path
				Insert(records, record)
			end
		end
	end
	return records
end

NAmanage.ScriptHub_WriteSavedRecords = function(records)
	if not NAmanage.ScriptHub_EnsureSavedStorage() then
		return false, "saved scripts storage unavailable"
	end
	local _, _, indexPath = NAmanage.ScriptHub_GetSavedPaths()
	const serializable = {}
	for _, record in records do
		if type(record) == "table" then
			Insert(serializable, {
				savedId = record.savedId;
				title = record.title;
				fileName = record.fileName;
				engine = record.engine;
				imageUrl = record.imageUrl;
				gameName = record.gameName;
				placeId = record.placeId;
				isUniversal = record.isUniversal == true;
				requiresKey = record.requiresKey == true;
				verified = record.verified == true;
				description = record.description;
				savedAt = record.savedAt;
			})
		end
	end
	local okEncode, encoded = pcall(Services.HttpService.JSONEncode, Services.HttpService, { version = 1; entries = serializable })
	if not okEncode then
		return false, encoded
	end
	if type(NAmanage.safeWriteFile) == "function" then
		return NAmanage.safeWriteFile(indexPath, encoded) == true
	end
	local okWrite, writeErr = pcall(writefile, indexPath, encoded)
	return okWrite, writeErr
end

NAmanage.ScriptHub_DeleteSavedEntry = function(data, button)
	const hub = NAmanage.ScriptHub
	if hub.tabMode ~= "saved" or type(data) ~= "table" or data.naSaved ~= true or type(data.savedId) ~= "string" then
		return false
	end
	const now = os.clock()
	if not data._deleteConfirmUntil or now > data._deleteConfirmUntil then
		data._deleteConfirmUntil = now + 3
		if button and button.Parent then
			button.Text = "Confirm?"
		end
		const confirmUntil = data._deleteConfirmUntil
		task.delay(3, function()
			if data._deleteConfirmUntil == confirmUntil then
				data._deleteConfirmUntil = nil
				if button and button.Parent then
					button.Text = "Delete"
				end
			end
		end)
		return false
	end
	data._deleteConfirmUntil = nil
	if type(delfile) ~= "function" then
		DoNotif("Filesystem delete access is unavailable.", 4, "Script Hub")
		if button and button.Parent then
			button.Text = "Delete"
		end
		return false
	end
	const records = NAmanage.ScriptHub_ReadSavedRecords()
	const remaining = {}
	local target
	for _, record in records do
		if record.savedId == data.savedId then
			target = record
		else
			Insert(remaining, record)
		end
	end
	if not target then
		DoNotif("This saved script no longer exists.", 3, "Script Hub")
		hub.tabStates.saved.loaded = false
		hub.tabStates.saved.entries = {}
		NAmanage.ScriptHub_LoadSaved(hub.query, hub.page)
		return false
	end
	const fileName = tostring(target.fileName or "")
	if fileName == "" or Match(fileName, "[/\\]") then
		DoNotif("The saved script path is invalid.", 4, "Script Hub")
		if button and button.Parent then
			button.Text = "Delete"
		end
		return false
	end
	local _, scriptsDir = NAmanage.ScriptHub_GetSavedPaths()
	const path = scriptsDir.."/"..fileName
	local okDelete = true
	if type(isfile) == "function" and isfile(path) then
		okDelete = pcall(delfile, path)
	end
	if not okDelete then
		DoNotif("Could not delete the saved script file.", 4, "Script Hub")
		if button and button.Parent then
			button.Text = "Delete"
		end
		return false
	end
	local okIndex, indexErr = NAmanage.ScriptHub_WriteSavedRecords(remaining)
	if not okIndex then
		DoNotif("Deleted the script file, but could not update Saved Scripts: "..tostring(indexErr or "index write failed"), 5, "Script Hub")
	else
		DoNotif("Deleted "..tostring(target.title or data.name or "saved script")..".", 3, "Script Hub")
	end
	hub.tabStates.saved.loaded = false
	hub.tabStates.saved.entries = {}
	NAmanage.ScriptHub_LoadSaved(hub.query, hub.page)
	return okIndex == true
end

NAmanage.ScriptHub_GetSaveId = function(data, engine)
	const identity = type(data) == "table" and (data._id or data.id or data.slug or data.rawScriptUrl or data.scriptLink or data.title or data.name) or "script"
	return tostring(engine or "ScriptHub")..":"..tostring(identity or "script")
end

NAmanage.ScriptHub_SaveEntry = function(data, button)
	const hub = NAmanage.ScriptHub
	if hub.tabMode ~= "public" or type(data) ~= "table" or data.naCatalog == true or data.naSaved == true then
		return false
	end
	if not NAmanage.ScriptHub_EnsureSavedStorage() then
		DoNotif("Filesystem access is required to save scripts.", 4, "Script Hub")
		return false
	end
	const engine = hub.engine
	const savedId = NAmanage.ScriptHub_GetSaveId(data, engine)
	const records = NAmanage.ScriptHub_ReadSavedRecords()
	for _, record in records do
		if record.savedId == savedId then
			DoNotif("This script is already saved.", 3, "Script Hub")
			if button and button.Parent then
				NAmanage.ScriptHub_SetActionText(button, "Saved", "floppy-disk")
			end
			return false
		end
	end
	if button and button.Parent then
		button.Text = "Saving..."
		button.Active = false
	end
	const title = tostring(data.title or data.name or "Saved Script")
	const imageUrl = NAmanage.ScriptHub_ResolveImageURL(data)
	const placeId = NAmanage.ScriptHub_GetPlaceId(data)
	const gameData = type(data.game) == "table" and data.game or {}
	const gameName = tostring(gameData.name or gameData.title or "")
	const requiresKey = NAmanage.ScriptHub_RequiresKey(data)
	const universal = NAmanage.ScriptHub_IsUniversal(data)
	const flags = type(data.flags) == "table" and data.flags or {}
	const verified = data.verified == true or flags.verified == true or type(data.author) == "table" and (data.author.verified == true or data.author.isScripterVerified == true) or type(data.owner) == "table" and data.owner.verified == true
	local description = type(data.description) == "string" and GSub(data.description, "%c", " ") or ""
	if #description > 500 then
		description = Sub(description, 1, 497).."..."
	end
	SpawnCall(function()
		local okSource, source, sourceErr = NAmanage.ScriptHub_ResolveSource(data)
		if not okSource then
			if button and button.Parent then
				NAmanage.ScriptHub_SetActionText(button, "Save", "floppy-disk")
				button.Active = true
			end
			DoNotif("Could not save script: "..tostring(sourceErr or "source unavailable"), 4, "Script Hub")
			return
		end
		local _, scriptsDir = NAmanage.ScriptHub_GetSavedPaths()
		local fileName = NAmanage.ExecutorScriptsSanitizeName(title)
		fileName = NAmanage.ExecutorScriptsStripExt(fileName).."_"..NAmanage.ScriptHub_HashImageURL(savedId)..".luau"
		const path = scriptsDir.."/"..fileName
		local okWrite
		if type(NAmanage.safeWriteFile) == "function" then
			okWrite = NAmanage.safeWriteFile(path, source)
		else
			okWrite = pcall(writefile, path, source)
		end
		if okWrite ~= true then
			if button and button.Parent then
				NAmanage.ScriptHub_SetActionText(button, "Save", "floppy-disk")
				button.Active = true
			end
			DoNotif("Could not write the saved script file.", 4, "Script Hub")
			return
		end
		Insert(records, {
			savedId = savedId;
			title = title;
			fileName = fileName;
			engine = engine;
			imageUrl = imageUrl;
			gameName = gameName;
			placeId = placeId;
			isUniversal = universal;
			requiresKey = requiresKey;
			verified = verified;
			description = description;
			savedAt = os.time();
		})
		local okIndex, indexErr = NAmanage.ScriptHub_WriteSavedRecords(records)
		if not okIndex then
			if button and button.Parent then
				NAmanage.ScriptHub_SetActionText(button, "Save", "floppy-disk")
				button.Active = true
			end
			DoNotif("Saved the script file, but could not update Saved Scripts: "..tostring(indexErr or "index write failed"), 5, "Script Hub")
			return
		end
		hub.tabStates.saved.loaded = false
		hub.tabStates.saved.entries = {}
		if button and button.Parent then
			NAmanage.ScriptHub_SetActionText(button, "Saved", "floppy-disk")
		end
		DoNotif("Saved "..title..".", 3, "Script Hub")
	end)
	return true
end

NAmanage.ScriptHub_LoadSaved = function(query, page)
	const hub = NAmanage.ScriptHub
	if hub.searching or hub.tabMode ~= "saved" then
		return false
	end
	query = GSub(GSub(tostring(query or ""), "^%s+", ""), "%s+$", "")
	page = math.max(math.floor(tonumber(page) or 1), 1)
	hub.query = query
	hub.page = page
	hub.totalPages = 1
	hub.entries = {}
	hub.loaded = false
	hub.searching = true
	hub.fetchToken += 1
	const token = hub.fetchToken
	const spec = NAmanage.ScriptHub_MakeSearch(query, hub.searchOpts)
	NAmanage.ScriptHub_Message("Loading saved scripts...", Color3.fromRGB(65, 62, 82))
	NAmanage.ScriptHub_UpdateControls()
	SpawnCall(function()
		const records = NAmanage.ScriptHub_ReadSavedRecords()
		if token ~= hub.fetchToken then return end
		const normalizedQuery = Lower(query)
		const matches = {}
		for _, record in records do
			const searchable = Lower(tostring(record.title or "").." "..tostring(record.gameName or "").." "..tostring(record.engine or ""))
			if (spec.mode ~= "all" or normalizedQuery == "" or Find(searchable, normalizedQuery, 1, true)) and NAmanage.ScriptHub_PassesSearch(record, spec) then
				Insert(matches, {
					naSaved = true;
					savedId = record.savedId;
					savedPath = record.savedPath;
					name = record.title;
					title = record.title;
					savedEngine = record.engine;
					imageUrl = record.imageUrl;
					gameName = record.gameName;
					game = record.gameName ~= "" and { name = record.gameName; placeId = record.placeId } or nil;
					naResolvedPlaceId = record.placeId;
					isUniversal = record.isUniversal == true;
					requiresKey = record.requiresKey == true;
					verified = record.verified == true;
					description = record.description;
					savedAt = tonumber(record.savedAt) or 0;
				})
			end
		end
		table.sort(matches, function(a, b)
			if a.savedAt ~= b.savedAt then
				return a.savedAt > b.savedAt
			end
			return Lower(a.name) < Lower(b.name)
		end)
		const pageSize = math.max(math.floor(tonumber(hub.savedPageSize) or 16), 1)
		const totalPages = math.max(math.ceil(#matches / pageSize), 1)
		page = math.clamp(page, 1, totalPages)
		const firstIndex = (page - 1) * pageSize + 1
		const pageEntries = {}
		for index = firstIndex, math.min(firstIndex + pageSize - 1, #matches) do
			Insert(pageEntries, matches[index])
		end
		hub.entries = pageEntries
		hub.totalPages = totalPages
		hub.page = page
		hub.loaded = true
		hub.searching = false
		NAmanage.ScriptHub_Render()
	end)
	return true
end

NAmanage.ScriptHub_GetImageTargets = function(url)
	local subdomain, path = Match(tostring(url), "^https?://([%w%-]+)%.roblox%.com(/.*)$")
	if not subdomain then
		subdomain, path = Match(tostring(url), "^https?://([%w%-]+)%.roproxy%.com(/.*)$")
	end
	if not subdomain then
		subdomain, path = Match(tostring(url), "^https?://([%w%-]+)%.rotunnel%.com(/.*)$")
	end
	if not subdomain or not path then
		return { url }
	end
	return {
		"https://"..subdomain..".roproxy.com"..path,
		"https://"..subdomain..".rotunnel.com"..path,
		"https://"..subdomain..".roblox.com"..path,
	}
end

NAmanage.ScriptHub_GetImageHeaders = function(url)
	const host = Match(tostring(url), "^https?://([^/]+)") or ""
	const headers = {
		Accept = "image/avif,image/webp,image/apng,image/svg+xml,image/*,*/*;q=0.8",
	}
	if Find(host, "rscripts.net", 1, true) then
		headers.Referer = "https://rscripts.net"
	elseif Find(host, "roscripts.io", 1, true) then
		headers.Referer = "https://roscripts.io"
	elseif Find(host, "robloxscripts.com", 1, true) then
		headers.Referer = "https://robloxscripts.com"
	elseif Find(host, "rbxcdn.com", 1, true) or Find(host, "roblox.com", 1, true) or Find(host, "roproxy.com", 1, true) or Find(host, "rotunnel.com", 1, true) then
		headers.Referer = "https://www.roblox.com/"
	end
	return headers
end

NAmanage.ScriptHub_EnsureImageFolder = function()
	const hub = NAmanage.ScriptHub
	if type(getcustomasset) ~= "function" or type(writefile) ~= "function" then
		return false
	end
	if type(NAmanage.safeMakeFolder) == "function" then
		NAmanage.safeMakeFolder(NAfiles.NAFILEPATH)
		const ok = NAmanage.safeMakeFolder(hub.imageCacheDir)
		return ok == true
	end
	if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
		return false
	end
	local okRoot, rootExists = pcall(isfolder, NAfiles.NAFILEPATH)
	if not okRoot then
		return false
	end
	if not rootExists and not pcall(makefolder, NAfiles.NAFILEPATH) then
		return false
	end
	local okFolder, folderExists = pcall(isfolder, hub.imageCacheDir)
	if not okFolder then
		return false
	end
	return folderExists or pcall(makefolder, hub.imageCacheDir)
end

NAmanage.ScriptHub_ClearImageCache = function()
	const hub = NAmanage.ScriptHub
	hub.imageGeneration = (tonumber(hub.imageGeneration) or 0) + 1
	hub.imageAssets = {}
	hub.imagePending = {}
	if type(listfiles) ~= "function" or type(delfile) ~= "function" then
		return false
	end
	local folderExists = false
	if type(NAmanage.safeIsFolder) == "function" then
		folderExists = NAmanage.safeIsFolder(hub.imageCacheDir)
	elseif type(isfolder) == "function" then
		local okFolder, value = pcall(isfolder, hub.imageCacheDir)
		folderExists = okFolder and value == true
	end
	if not folderExists then
		return true
	end
	local okList, paths = pcall(listfiles, hub.imageCacheDir)
	if not okList or type(paths) ~= "table" then
		return false
	end
	for _, path in paths do
		if type(path) == "string" and path ~= "" then
			local fileExists = true
			if type(NAmanage.safeIsFile) == "function" then
				fileExists = NAmanage.safeIsFile(path)
			elseif type(isfile) == "function" then
				local okFile, value = pcall(isfile, path)
				fileExists = okFile and value == true
			end
			if fileExists then
				if type(NAmanage.safeDeleteFile) == "function" then
					NAmanage.safeDeleteFile(path)
				else
					pcall(delfile, path)
				end
			end
		end
	end
	return true
end

NAmanage.ScriptHub_ClearImageCache()

NAmanage.ScriptHub_GetImagePath = function(url, generation)
	const hub = NAmanage.ScriptHub
	local fileName = Match(tostring(url), "/([^/%?#]+)") or "image"
	fileName = Match(fileName, "([^?#]+)") or fileName
	fileName = Match(fileName, "(.+)%.") or fileName
	fileName = NAmanage.ScriptHub_SanitizeImageName(fileName)
	return hub.imageCacheDir.."/"..(fileName ~= "" and fileName or "image").."_"..NAmanage.ScriptHub_HashImageURL(url).."_"..tostring(tonumber(generation) or hub.imageGeneration)..".txt"
end

NAmanage._routeParts[19] = { 70, 120, 72, 70, 116, 68, 74, 121, 75, 72, 69, 116, 76 }
