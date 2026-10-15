cmd.add({"fullbright","fullb","fb"},{"fullbright (fullb,fb)","makes dark games bright without destroying effects"},__NA_SPLIT_LAZY("part-019.lua", 116, 5598, 0, "NA-split/common/part-019.lua:1"))

cmd.add({"loopday","lday"},{"loopday","Sunshiiiine!"},__NA_SPLIT_LAZY("part-019.lua", 5658, 6301, 0, "NA-split/common/part-019.lua:92"))

cmd.add({"unloopday","unlday"},{"unloopday","No more sunshine"},function()
	if not Services.Lighting then return end
	const st = _na_env._LState
	if not st then return end
	NAlib.disconnect("time_day")
	const target = (st.fb and st.fb.enabled) and ((st.fb.target and st.fb.target.ClockTime) or 12) or ((st.fb and st.fb.baseline and st.fb.baseline.ClockTime) or (st.safeGet and st.safeGet(Services.Lighting,"ClockTime")) or 12)
	if st.safeSet then st.safeSet(Services.Lighting,"ClockTime",target) else Services.Lighting.ClockTime = target end
end)

cmd.add({"loopfullbright","loopfb","lfb"},{"loopfullbright","Sunshiiiine!"},__NA_SPLIT_LAZY("part-019.lua", 6940, 12379, 0, "NA-split/common/part-019.lua:114"))

cmd.add({"unloopfullbright","unloopfb","unlfb"},{"unloopfullbright","No more sunshine"},__NA_SPLIT_LAZY("part-019.lua", 12473, 14349, 0, "NA-split/common/part-019.lua:205"))

cmd.add({"loopnight","loopn","ln"},{"loopnight","Moonlight."},__NA_SPLIT_LAZY("part-019.lua", 14417, 19772, 0, "NA-split/common/part-019.lua:240"))

cmd.add({"unloopnight","unloopn","unln"},{"unloopnight","No more moonlight."},__NA_SPLIT_LAZY("part-019.lua", 19856, 20651, 0, "NA-split/common/part-019.lua:329"))

cmd.add({"loopnoeffect","lnoeffect","loopne","lne"},{"loopnoeffect","Keeps Lighting and CurrentCamera effects disabled"},__NA_SPLIT_LAZY("part-019.lua", 20778, 24263, 0, "NA-split/common/part-019.lua:350"))

cmd.add({"unloopnoeffect","unlnoeffect","unloopne","unlne"},{"unloopnoeffect","Restores Lighting and CurrentCamera effects"},__NA_SPLIT_LAZY("part-019.lua", 24394, 25008, 0, "NA-split/common/part-019.lua:453"))

cmd.add({"noeffect","cleareffects","disableeffects"},{"noeffect","Disables Lighting and CurrentCamera effects"},__NA_SPLIT_LAZY("part-019.lua", 25126, 26081, 0, "NA-split/common/part-019.lua:481"))

cmd.add({"loopnofog","lnofog","lnf","loopnf"},{"loopnofog","See clearly forever!"},__NA_SPLIT_LAZY("part-019.lua", 26170, 29225, 0, "NA-split/common/part-019.lua:506"))

cmd.add({"unloopnofog","unlnofog","unlnf","unloopnf","unnf"},{"unloopnofog","No more sight."},__NA_SPLIT_LAZY("part-019.lua", 29325, 30040, 0, "NA-split/common/part-019.lua:580"))

cmd.add({"nofog"},{"nofog","Removes all fog from the game"},__NA_SPLIT_LAZY("part-019.lua", 30106, 30835, 0, "NA-split/common/part-019.lua:607"))

cmd.add({"nightmare","nm"},{"nightmare","Make it dark and spooky"},__NA_SPLIT_LAZY("part-019.lua", 30908, 39802, 0, "NA-split/common/part-019.lua:623"))

cmd.add({"unnightmare","unnm"},{"unnightmare (unnm)","Disable nightmare mode"},function()
	if not Services.Lighting then return end
	const st = NAmanage._ensureL()
	if st.disableNM then st.disableNM() end
end)

cmd.add({"brightness"},{"brightness <number>","Changes the brightness lighting property"},function(num)
	loopBrightnessValue = tonumber(num)
	Services.Lighting.Brightness = loopBrightnessValue
end,true)

cmd.add({"loopbrightness","loopbri","loopb"},{"loopbrightness (loopbri,loopb)","Lock the brightness lighting property"},function(num)
	loopBrightnessValue = tonumber(num)
	NAlib.disconnect("loopbrightness")
	Services.Lighting.Brightness = loopBrightnessValue
	NAlib.connect("loopbrightness", __lt.cm("Lighting", "GetPropertyChangedSignal", "Brightness"):Connect(function()
		if Services.Lighting.Brightness ~= loopBrightnessValue then
			Services.Lighting.Brightness = loopBrightnessValue
		end
	end))
end,true)

cmd.add({"unloopbrightness","unloopbri","unloopb"},{"unloopbrightness (unloopbri,unloopb)","Stop locking brightness"},function()
	NAlib.disconnect("loopbrightness")
end)

cmd.add({"globalshadows","gshadows"},{"globalshadows","Enables global shadows"},function()
	Services.Lighting.GlobalShadows=true
end)

cmd.add({"unglobalshadows","nogshadows","ungshadows","noglobalshadows"},{"unglobalshadows (nogshadows,ungshadows,noglobalshadows)","Disables global shadows"},function()
	Services.Lighting.GlobalShadows=false
end)

cmd.add({"gamma", "exposure"},{"gamma (exposure)","gamma vision (real)"},function(num)
	expose = tonumber(num) or 0
	Services.Lighting.ExposureCompensation = expose
end,true)

cmd.add({"loopgamma", "loopexposure"},{"loopgamma (loopexposure)","loop gamma vision (mega real)"},function(num)
	expose = tonumber(num) or 0
	NAlib.disconnect("loopgamma")
	Services.Lighting.ExposureCompensation = expose
	NAlib.connect("loopgamma", __lt.cm("Lighting", "GetPropertyChangedSignal", "ExposureCompensation"):Connect(function()
		if Services.Lighting.ExposureCompensation ~= expose then
			Services.Lighting.ExposureCompensation = expose
		end
	end))
end, true)

cmd.add({"unloopgamma", "unlgamma", "unloopexposure", "unlexposure"},{"unloopgamma (unlgamma, unloopexposure, unlexposure)","stop gamma vision (real)"},function()
	NAlib.disconnect("loopgamma")
end)

cmd.add({"firstp","1stp","firstperson","fp"},{"firstperson (1stp,firstp,fp)","Makes you go in first person mode"},function()
	Player.CameraMode="LockFirstPerson"
end)

cmd.add({"thirdp","3rdp","thirdperson"},{"thirdperson (3rdp,thirdp)","Makes you go in third person mode"},function()
	Player.CameraMaxZoomDistance=math.huge
	Player.CameraMode="Classic"
end)

NAStuff.loopZoomState = NAStuff.loopZoomState or {}
NAStuff.loopZoomState.maxApply = false
NAStuff.loopZoomState.minApply = false

originalIO.applyLoopMaxZoom=__NA_SPLIT_LAZY("part-019.lua", 42694, 43213, 0, "NA-split/common/part-019.lua:854")

originalIO.applyLoopMinZoom=__NA_SPLIT_LAZY("part-019.lua", 43246, 43765, 0, "NA-split/common/part-019.lua:875")

originalIO.startLoopMaxZoom=__NA_SPLIT_LAZY("part-019.lua", 43798, 44319, 0, "NA-split/common/part-019.lua:896")

originalIO.startLoopMinZoom=__NA_SPLIT_LAZY("part-019.lua", 44352, 44873, 0, "NA-split/common/part-019.lua:911")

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

cmd.add({"maxzoom"},{"maxzoom <amount>","Set your maximum camera distance"},function(num)
	const num=tonumber(num) or 128
	Services.Players.LocalPlayer.CameraMaxZoomDistance=num
end,true)

cmd.add({"minzoom"},{"minzoom <amount>","Set your minimum camera distance"},function(...)
	const args={...}
	local num=args[1]

	if num==nil then
		num=0
	else
		num=tonumber(num)
	end
	Services.Players.LocalPlayer.CameraMinZoomDistance=num
end,true)

cmd.add({"loopmaxzoom","lmaxzoom","lmzoom","lmz","forcemaxzoom","fmaxzoom"},{"loopmaxzoom <amount> (lmaxzoom,lmzoom,lmz,forcemaxzoom,fmaxzoom)","Loop your maximum camera distance and restore it when changed"},function(num)
	const num=tonumber(num) or 128
	originalIO.startLoopMaxZoom(num)
end,true)

cmd.add({"unloopmaxzoom","unlmaxzoom","unlmzoom","unlmz","unforcemaxzoom","unfmaxzoom"},{"unloopmaxzoom (unlmaxzoom,unlmzoom,unlmz,unforcemaxzoom,unfmaxzoom)","Stop looping your maximum camera distance"},function()
	if NAStuff.loopZoomState and NAStuff.loopZoomState.max ~= nil then
		originalIO.stopLoopMaxZoom()
		DoNotif("Max zoom loop disabled",2)
	else
		DoNotif("Max zoom loop is already off",2)
	end
end)

cmd.add({"loopminzoom","lminzoom","lnzoom","lnz","forceminzoom","fminzoom"},{"loopminzoom <amount> (lminzoom,lnzoom,lnz,forceminzoom,fminzoom)","Loop your minimum camera distance and restore it when changed"},function(...)
	const args={...}
	local num=args[1]

	if num==nil then
		num=0
	else
		num=tonumber(num) or 0
	end
	originalIO.startLoopMinZoom(num)
end,true)

cmd.add({"unloopminzoom","unlminzoom","unlnzoom","unlnz","unforceminzoom","unfminzoom"},{"unloopminzoom (unlminzoom,unlnzoom,unlnz,unforceminzoom,unfminzoom)","Stop looping your minimum camera distance"},function()
	if NAStuff.loopZoomState and NAStuff.loopZoomState.min ~= nil then
		originalIO.stopLoopMinZoom()
		DoNotif("Min zoom loop disabled",2)
	else
		DoNotif("Min zoom loop is already off",2)
	end
end)

cmd.add({"cameranoclip","camnoclip","cnoclip","nccam"},{"cameranoclip (camnoclip,cnoclip,nccam)","Makes your camera clip through walls"}, __NA_SPLIT_LAZY("part-019.lua", 47393, 50141, 0, "NA-split/common/part-019.lua:994"))

cmd.add({"uncameranoclip","uncamnoclip","uncnoclip","unnccam"},{"uncameranoclip (uncamnoclip,uncnoclip,unnccam)","Restores normal camera"}, __NA_SPLIT_LAZY("part-019.lua", 50287, 51617, 0, "NA-split/common/part-019.lua:1087"))

cmd.add({"oganims"},{"oganims","Old animations from 2007"},function()
	Wait();
	DebugNotif("OG animations set")
	NAmanage.RunURL(('https://pastebin.com/raw/6GNkQUu6'),true)
end)

cmd.add({"fakechat"},{"fakechat","Fake a chat gui"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/fake%20chatte")
end)

cmd.add({"fpscap"},{"fpscap <number>","Sets the fps cap to whatever you want"},function(arg)
	const cap = tonumber(arg)
	if cap then
		setfpscap(math.clamp(cap, 1, 999))
	else
		DoNotif("invalid input",1.3)
	end
end,true)

cmd.add({"toolinvisible", "tinvis"}, {"toolinvisible (tinvis)", "Be invisible while still being able to use tools"}, __NA_SPLIT_LAZY("part-019.lua", 52324, 56003, 0, "NA-split/common/part-019.lua:1145"))

invisBtnlol = nil
invisKeybindConnection = nil
IsInvis = false
InvisibleCharacter = nil
OriginalPosition = nil
InvisBindLol = Enum.KeyCode.E

cmd.add({"invisible", "invis"},{"invisible (invis)", "Sets invisibility to scare people or something"}, __NA_SPLIT_LAZY("part-019.lua", 56262, 59978, 0, "NA-split/common/part-019.lua:1295"))

cmd.add({"visible", "vis"}, {"visible", "turn visible"}, __NA_SPLIT_LAZY("part-019.lua", 60041, 60618, 0, "NA-split/common/part-019.lua:1405"))

cmd.add({"invisbind", "invisiblebind","bindinvis"}, {"invisbind (invisiblebind, bindinvis)", "set a custom keybind for the 'Invisible' command"}, function(...)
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
end,true)

cmd.add({"fireremote", "fremote", "frmt"}, {"fireremote [select|remote name/full name] (fremote, frmt)", "Fire one remote by selection, name, or full path"}, __NA_SPLIT_LAZY("part-019.lua", 61298, 65505, 0, "NA-split/common/part-019.lua:1439"),true)

cmd.add({"fireremotes", "fremotes", "frem"}, {"fireremotes (fremotes, frem)", "Fires every remote with arguments"}, __NA_SPLIT_LAZY("part-019.lua", 65632, 67024, 0, "NA-split/common/part-019.lua:1632"))

cmd.add({"keepna"}, {"keepna", "keep executing "..adminName.." every time you teleport"}, function()
	NAQoTEnabled = true
	NAmanage.NASettingsSet("queueOnTeleport", true)
	DoNotif(adminName.." will now auto-load after teleport (QueueOnTeleport enabled)")
end)

cmd.add({"unkeepna"}, {"unkeepna", "Stop executing "..adminName.." every time you teleport"}, function()
	NAQoTEnabled = false
	NAmanage.NASettingsSet("queueOnTeleport", false)
	DoNotif("QueueOnTeleport has been disabled. "..adminName.." will no longer auto-run after teleport")
end)

do
	const FOVhandler = {mem={parent=nil,o=0,r=Vector3.new(0, 0, 0),u=Vector3.new(0, 0, 0),base={}}, loop=false, cam=nil, refreshConn=nil, loopHoldConn=nil, watchConn=nil}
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

	cmd.add({"fov"}, {"fov <number>", "Sets your FOV to a custom value (1–300)"}, function(num)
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
	end, true)

	cmd.add({"loopfov","lfov"}, {"loopfov <number> (lfov)", "Locks your FOV target (1–300)"}, function(num)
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
	end, true)

	cmd.add({"unloopfov","unlfov"}, {"unloopfov (unlfov)", "Stops FOV loop"}, function()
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
	end)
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

cmd.add({"savetools", "stools"}, {"savetools (stools)", "Saves your tools to memory"}, function()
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
end)

cmd.add({"loadtools", "ltools"}, {"loadtools (ltools)", "Restores your saved tools to your backpack"}, function()
	for _, tool in storedTools do
		if not LocalPlayer.Backpack:FindFirstChild(tool.Name) then
			const clonedTool = tool:Clone()
			clonedTool.Parent = LocalPlayer.Backpack
		end
	end

	DebugNotif("Tools loaded: "..#storedTools,2)
end)

cmd.add({"preventtools", "noequip", "antiequip"}, {"preventtools (noequip,antiequip)", "Prevents any item from being equipped"}, __NA_SPLIT_LAZY("part-019.lua", 76774, 77571, 0, "NA-split/common/part-019.lua:2002"))

cmd.add({"unpreventtools", "unnoequip", "unantiequip"}, {"unpreventtools (unnoequip,unantiequip)", "Self-explanatory"}, function()
	NAlib.disconnect("noequip_char")
	NAlib.disconnect("noequip_hum")
	DebugNotif("Tool prevention off", 2)
end)

cmd.add({"ws", "speed", "walkspeed"}, {"walkspeed <number> (speed,ws)", "Sets your WalkSpeed"}, function(...)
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
end, true)

cmd.add({"jp", "jumppower"}, {"jumppower <number> (jp)", "Sets your JumpPower"}, function(...)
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
end, true)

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

NAmanage.ScanRemotes = __NA_SPLIT_LAZY("part-019.lua", 80162, 81676, 0, "NA-split/common/part-019.lua:2108")

NAmanage.MatchRemotes = __NA_SPLIT_LAZY("part-019.lua", 81705, 82468, 0, "NA-split/common/part-019.lua:2158")

NAmanage.ReleaseRemoteSignals = function(remote)
	const saved = NAStuff.BlockedEventSaved[remote]
	if saved then
		for _, conn in saved.conns or {} do pcall(function() conn:Enable() end) end
		NAStuff.BlockedEventSaved[remote] = nil
	end
end

NAmanage.SyncRemoteSignals = __NA_SPLIT_LAZY("part-019.lua", 82753, 83952, 0, "NA-split/common/part-019.lua:2187")

NAmanage.StartRemoteSignalWorker = __NA_SPLIT_LAZY("part-019.lua", 83992, 84996, 0, "NA-split/common/part-019.lua:2219")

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

NAmanage.pruneBlockedRemoteState = __NA_SPLIT_LAZY("part-019.lua", 85930, 86621, 0, "NA-split/common/part-019.lua:2271")

NAmanage.BlockRemote = __NA_SPLIT_LAZY("part-019.lua", 86649, 89970, 0, "NA-split/common/part-019.lua:2295")

NAmanage.UnblockRemote = __NA_SPLIT_LAZY("part-019.lua", 90000, 90888, 0, "NA-split/common/part-019.lua:2363")

NAmanage.RemoteBlockUnload = function()
	NAStuff.RemoteSignalToken = nil
	for i = #NAStuff.BlockedRemotes, 1, -1 do NAmanage.UnblockRemote(NAStuff.BlockedRemotes[i], true) end
	const state = NAStuff.BlockRemoteHookState
	if state then state.notifyWorkerToken = nil; state.notifyQueue = {} end
end


NAmanage.EnsureHook = __NA_SPLIT_LAZY("part-019.lua", 91222, 102168, 0, "NA-split/common/part-019.lua:2391")

cmd.add({ "blockremote", "blockremotes", "br" }, { "blockremote [name|path|#id]", "Choose matching remotes and block with Hooks, Signals, or Both" }, __NA_SPLIT_LAZY("part-019.lua", 102323, 104547, 0, "NA-split/common/part-019.lua:2704"), true)

cmd.add({ "unblockremote", "unblockremotes", "ubr" }, { "unblockremote [name|path|#id|all]", "Choose a blocked remote to restore, or unblock all" }, __NA_SPLIT_LAZY("part-019.lua", 104708, 105805, 0, "NA-split/common/part-019.lua:2749"), true)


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

NAmanage.StartBypassSpeedLoop = __NA_SPLIT_LAZY("part-019.lua", 106506, 107359, 0, "NA-split/common/part-019.lua:2797")

NAmanage.StopBypassSpeedLoop = function()
	_na_env.NA_BPS_Enabled = false
	NAlib.disconnect("na_bps_apply")
	NAlib.disconnect("na_bps_char")
	DebugNotif("LoopBypassSpeed: OFF", 2, "Bypass Speed")
end

cmd.add({"bypassspeed","bps","bypasswalkspeed","bpws"},{"bypassspeed <number> (bps,bpws)","Set WalkSpeed (bypass variant)"},function(...)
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
end, true)

cmd.add({"loopbypassspeed","lbps","loopbypasswalkspeed","lbws"},{"loopbypassspeed <number|off> (lbps,lbws)","Loop WalkSpeed (bypass variant)"},function(...)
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
end, true)

cmd.add({"unloopbypassspeed","unlbps","unloopbypasswalkspeed","unlbws"},{"unloopbypassspeed (unlbps,unlbws)","Disable loop WalkSpeed (bypass variant)"},function()
	NAmanage.StopBypassSpeedLoop()
end)

cmd.add({"oofspam"},{"oofspam","Spams oof"},__NA_SPLIT_LAZY("part-019.lua", 108755, 109714, 0, "NA-split/common/part-019.lua:2860"))

cmd.add({"httpspy"},{"httpspy","HTTP Spy"},function()
	NAmanage.RunURL('https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/httpspy.lua')
end)

cmd.add({"keystroke"},{"keystroke","Executes a keystroke ui script"},function()
	NAmanage.RunURL("https://system-exodus.com/scripts/misc-releases/Keystrokes.lua",true)
end)

cmd.add({"errorchat"},{"errorchat","Makes the chat error appear when roblox chat is slow"},function()
	for i=1,3 do
		NAlib.LocalPlayerChat("\0","All")
	end
end)

cmd.add({"clearerror", "noerror"}, {"clearerror", "Clears any current error or disconnected UI immediately"}, function()
	__lt.cm("GuiService", "ClearError")
end)

cmd.add({"antierror"}, {"antierror", "Continuously blocks and clears any future error or disconnected UI"}, __NA_SPLIT_LAZY("part-019.lua", 110499, 111342, 0, "NA-split/common/part-019.lua:2910"))

cmd.add({"unantierror", "noantierror"}, {"unantierror", "Disables Anti Error"}, function()
	NAlib.disconnect("antierror")
	if type(NAStuff.AntiErrorState) == "table" then
		NAStuff.AntiErrorState.clearing = false
	end
	DebugNotif("Anti Error is now disabled!",2)
end)

-- [[ Body Mods Section ]] --
do
	originalIO.bodyModsState = originalIO.bodyModsState or {
		boobs = { active = false, size = 1, conn = nil, ox = 0.5, oy = -0.4, oz = nil, rigs = {}, objs = {} },
		ass = { active = false, size = 1, conn = nil, ox = 0.48, oy = nil, oz = nil, rigs = {}, objs = {} },
		pp = { active = false, len = 1, animConn = nil, baseS = nil, baseBL = nil, baseBR = nil, rigs = {}, objs = {} },
		colorConn = nil,
		spawnConn = nil,
		apConn = nil
	}

	const state = originalIO.bodyModsState
	state.boobs.rigs = type(state.boobs.rigs) == "table" and state.boobs.rigs or {}
	state.boobs.objs = type(state.boobs.objs) == "table" and state.boobs.objs or {}
	state.ass.rigs = type(state.ass.rigs) == "table" and state.ass.rigs or {}
	state.ass.objs = type(state.ass.objs) == "table" and state.ass.objs or {}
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

	originalIO.bodyModsCollectParts = __NA_SPLIT_LAZY("part-019.lua", 120477, 121108, 0, "NA-split/common/part-019.lua:3221")

	originalIO.bodyModsSetPart = __NA_SPLIT_LAZY("part-019.lua", 121143, 121893, 0, "NA-split/common/part-019.lua:3247")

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

	originalIO.bodyModsRig = __NA_SPLIT_LAZY("part-019.lua", 122630, 123460, 0, "NA-split/common/part-019.lua:3295")

	originalIO.bodyModsSyncRig = __NA_SPLIT_LAZY("part-019.lua", 123495, 124104, 0, "NA-split/common/part-019.lua:3331")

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

	originalIO.bodyModsWaitFor = function(partNames, timeout)
		const deadline = os.clock() + (timeout or 10)
		while os.clock() < deadline do
			const character = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
			if character then
				for _, name in partNames do
					const part = character:FindFirstChild(name)
					if part then
						return part
					end
				end
			end
			Wait(0.05)
		end
		return nil
	end

	originalIO.bodyModsGetTorso = __NA_SPLIT_LAZY("part-019.lua", 125996, 126636, 0, "NA-split/common/part-019.lua:3419")

	originalIO.bodyModsGetSkinColor = __NA_SPLIT_LAZY("part-019.lua", 126676, 127288, 0, "NA-split/common/part-019.lua:3436")

	originalIO.bodyModsAnyActive = function()
		return state.boobs.active or state.ass.active or state.pp.active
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
						if inst.Name == "Boob" or inst.Name == "Cheek" or inst.Name == "Balls" or (inst.Name == "penis" and inst.Shape == Enum.PartType.Cylinder) then
							if inst.Color ~= skin then
								inst.Color = skin
							end
						elseif inst.Name == "Nipple" or (inst.Name == "penis" and inst.Shape == Enum.PartType.Ball) then
							if inst.Color ~= pinkColor then
								inst.Color = pinkColor
							end
						end
					end
					for _, inst in root:QueryDescendants("Frame") do
						if inst.Name == "Disk" and inst.BackgroundColor3 ~= ringColor then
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
						if inst.Name == "Boob" or inst.Name == "Cheek" or inst.Name == "Balls" or (inst.Name == "penis" and inst.Shape == Enum.PartType.Cylinder) then
							inst.Color = skin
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

	originalIO.bodyModsApplyBoobs = function(size)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return
		end
		const torso = originalIO.bodyModsGetTorso(true)
		if not torso then
			return
		end

		state.boobs.conn = originalIO.bodyModsDisconnectConnection(state.boobs.conn)
		NAlib.disconnect("bodymods_boobs")
		originalIO.bodyModsDestroyList(state.boobs.objs)
		state.boobs.rigs = {}
		state.boobs.objs = {}
		originalIO.bodyModsDestroyOld(character, { Boob = true, Nipple = true })

		const bodyParent = character
		const skin = originalIO.bodyModsGetSkinColor()
		const sizeScale = math.clamp(size / 4, 0.3, 2)
		const baseSize = Vector3.new(1.72, 1.54, 1.42)
		const baseNipple = Vector3.new(0.19, 0.19, 0.19)
		const boobSize = Vector3.new(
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
		state.boobs.ox = math.clamp(torso.Size.X * 0.24 + boobSize.X * 0.145, 0.46, math.max(0.72, torso.Size.X * 0.56))
		state.boobs.oy = torso.Size.Y * 0.14 + boobSize.Y * 0.055
		state.boobs.oz = -(torsoFront + math.max(0.14, (boobSize.Z * 0.5) * 0.66) - 0.025)

		const function offsetToFront(sphereSize, attachSize)
			const sphereRadius = (sphereSize and sphereSize.Z or baseSize.Z) * 0.5
			const attachRadius = (attachSize and attachSize.Z or baseNipple.Z) * 0.5
			return math.max(sphereRadius - attachRadius * 0.5 - 0.005, 0)
		end

		const function createHalf(side)
			const boob = originalIO.bodyModsTrack(state.boobs.objs, originalIO.bodyModsPart(Enum.PartType.Ball, boobSize, skin, "Boob", bodyParent, false))
			const base = CFrame.new(side * state.boobs.ox, state.boobs.oy, state.boobs.oz)
			const cfg = originalIO.bodyModsRigCfg(sizeScale, "heavy")
			const rig = originalIO.bodyModsRig(boob, torso, base, cfg, state.boobs.objs)
			if rig then
				const pivot = (base * CFrame.new(0, 0, boobSize.Z * 0.34)).Position
				originalIO.bodyModsTailBind(rig, pivot, cfg.linearScale, cfg.angularScale)
			end

			const nipple = originalIO.bodyModsTrack(state.boobs.objs, originalIO.bodyModsPart(Enum.PartType.Ball, nippleSize, pinkColor, "Nipple", bodyParent, true))
			const nippleCf = CFrame.new(0, 0, -(offsetToFront(boob.Size, nipple.Size) + popForward))
			nipple.CFrame = boob.CFrame * nippleCf
			originalIO.bodyModsLinkVisual(rig, nipple, nippleCf)

			const areola = InstanceNew("SurfaceGui")
			areola.Name = "Areola"
			areola.Face = Enum.NormalId.Front
			areola.Adornee = boob
			areola.AlwaysOnTop = false
			areola.LightInfluence = 1
			areola.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			areola.PixelsPerStud = 120
			areola.ZOffset = 0.01
			areola.Parent = boob
			originalIO.bodyModsTrack(state.boobs.objs, areola)

			const areolaScale = math.clamp(math.max(nippleSize.Y * 2.55, nippleSize.Z * 2.55) / math.max(boob.Size.Y, boob.Size.Z), 0.22, 0.48)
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

			return rig, boob, nipple
		end

		local leftRig, left, leftNipple = createHalf(-1)
		local rightRig, right, rightNipple = createHalf(1)
		state.boobs.rigs = { leftRig, rightRig }
		state.boobs.size = size
		state.boobs.active = true
		state.boobs.conn = NAlib.reconnect("bodymods_boobs", Services.RunService.RenderStepped:Connect(function(dt)
			const currentChar = originalIO.bodyModsGetCharacter()
			if not currentChar or not currentChar.Parent then
				return
			end
			for _, rig in state.boobs.rigs do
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
		DebugNotif("Boobs "..tostring(size),1.5)
	end

	originalIO.bodyModsRemoveBoobs = function()
		const character = originalIO.bodyModsGetCharacter()
		state.boobs.conn = originalIO.bodyModsDisconnectConnection(state.boobs.conn)
		NAlib.disconnect("bodymods_boobs")
		state.boobs.active = false
		state.boobs.rigs = {}
		const oldObjs = state.boobs.objs
		state.boobs.objs = {}
		const toFade = originalIO.bodyModsCollectParts({ Boob = true, Nipple = true }, oldObjs)
		for _, part in toFade do
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			__lt.cm("TweenService", "Create", part, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		end
		Delay(0.24, function()
			originalIO.bodyModsDestroyList(oldObjs)
			if character then
				originalIO.bodyModsDestroyOld(character, { Boob = true, Nipple = true })
			end
		end)
		originalIO.bodyModsEnsureColorWatcher()
		DebugNotif("Boobs Removed",1.5)
	end

	originalIO.bodyModsApplyAss = function(size)
		const character = originalIO.bodyModsGetCharacter(true)
		const humanoid = originalIO.bodyModsGetHumanoid(true)
		if not character or not humanoid then
			return
		end
		const torso = originalIO.bodyModsGetTorso(false)
		if not torso then
			return
		end

		state.ass.conn = originalIO.bodyModsDisconnectConnection(state.ass.conn)
		NAlib.disconnect("bodymods_ass")
		originalIO.bodyModsDestroyList(state.ass.objs)
		state.ass.rigs = {}
		state.ass.objs = {}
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
		state.ass.ox = math.clamp(torso.Size.X * 0.25 + cheekSize.X * 0.135, 0.46, math.max(0.70, torso.Size.X * 0.55))
		state.ass.oy = (humanoid.RigType == Enum.HumanoidRigType.R15) and (torso.Size.Y * 0.30 + cheekSize.Y * 0.035) or (-(0.66 + cheekSize.Y * 0.05))
		state.ass.oz = torso.Size.Z * 0.42 + radius * 0.41

		const function createCheek(side)
			const cheek = originalIO.bodyModsTrack(state.ass.objs, originalIO.bodyModsPart(Enum.PartType.Ball, cheekSize, skin, "Cheek", bodyParent, false))
			const base = CFrame.new(side * state.ass.ox, state.ass.oy, state.ass.oz)
			const cfg = originalIO.bodyModsRigCfg(sizeScale, "loose")
			const rig = originalIO.bodyModsRig(cheek, torso, base, cfg, state.ass.objs)
			if rig then
				const pivot = (base * CFrame.new(0, 0, -cheekSize.Z * 0.34)).Position
				originalIO.bodyModsTailBind(rig, pivot, cfg.linearScale, cfg.angularScale)
			end
			return rig, cheek
		end


		local leftRig, left = createCheek(-1)
		local rightRig, right = createCheek(1)
		state.ass.rigs = { leftRig, rightRig }
		state.ass.size = size
		state.ass.active = true
		state.ass.conn = NAlib.reconnect("bodymods_ass", Services.RunService.RenderStepped:Connect(function(dt)
			const currentChar = originalIO.bodyModsGetCharacter()
			if not currentChar or not currentChar.Parent then
				return
			end
			for _, rig in state.ass.rigs do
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
		DebugNotif("Ass "..tostring(size),1.5)
	end

	originalIO.bodyModsRemoveAss = function()
		const character = originalIO.bodyModsGetCharacter()
		state.ass.conn = originalIO.bodyModsDisconnectConnection(state.ass.conn)
		NAlib.disconnect("bodymods_ass")
		state.ass.active = false
		state.ass.rigs = {}
		const oldObjs = state.ass.objs
		state.ass.objs = {}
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
		DebugNotif("Ass Removed",1.5)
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
		originalIO.bodyModsDestroyOld(character, { Balls = true, penis = true })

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
		const shaft = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Cylinder, Vector3.new(shaftLength, shaftRadius * 2, shaftRadius * 2), skin, "penis", bodyParent, false))
		const tip = originalIO.bodyModsTrack(state.pp.objs, originalIO.bodyModsPart(Enum.PartType.Ball, Vector3.new(tipRadius * 2.15, tipRadius * 2.05, tipRadius * 2.05), pinkColor, "penis", bodyParent, true))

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
		DebugNotif("penis "..tostring(value),1.5)
	end

	originalIO.bodyModsRemovePP = function()
		const character = originalIO.bodyModsGetCharacter()
		state.pp.animConn = originalIO.bodyModsDisconnectConnection(state.pp.animConn)
		NAlib.disconnect("bodymods_pp")
		state.pp.active = false
		state.pp.rigs = {}
		const oldObjs = state.pp.objs
		state.pp.objs = {}
		const toFade = originalIO.bodyModsCollectParts({ Balls = true, penis = true }, oldObjs)
		for _, part in toFade do
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			__lt.cm("TweenService", "Create", part, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
		end
		Delay(0.24, function()
			originalIO.bodyModsDestroyList(oldObjs)
			if character then
				originalIO.bodyModsDestroyOld(character, { Balls = true, penis = true })
			end
		end)
		state.pp.baseS = nil
		state.pp.baseBL = nil
		state.pp.baseBR = nil
		originalIO.bodyModsEnsureColorWatcher()
		DebugNotif("PP Removed",1.5)
	end

	originalIO.bodyModsReapplyOnSpawn = function(newCharacter)
		Spawn(function()
			const humanoid = newCharacter:WaitForChild("Humanoid", 10)
			if state.boobs.active then
				Spawn(function()
					if originalIO.bodyModsWaitFor({ "UpperTorso", "Torso" }, 10) then
						originalIO.bodyModsApplyBoobs(state.boobs.size or 1)
					end
				end)
			end
			if state.ass.active then
				Spawn(function()
					if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
						if originalIO.bodyModsWaitFor({ "LowerTorso" }, 10) then
							originalIO.bodyModsApplyAss(state.ass.size or 1)
						end
					else
						if originalIO.bodyModsWaitFor({ "Torso" }, 10) then
							originalIO.bodyModsApplyAss(state.ass.size or 1)
						end
					end
				end)
			end
			if state.pp.active then
				Spawn(function()
					if humanoid and humanoid.RigType == Enum.HumanoidRigType.R15 then
						if originalIO.bodyModsWaitFor({ "LowerTorso" }, 10) then
							originalIO.bodyModsApplyPP(state.pp.len or 1)
						end
					else
						if originalIO.bodyModsWaitFor({ "Torso" }, 10) then
							originalIO.bodyModsApplyPP(state.pp.len or 1)
						end
					end
				end)
			end
		end)
	end

	originalIO.bodyModsEnsureSpawnConnection = function()
		if state.spawnConn and state.spawnConn.Connected then
			return
		end
		state.spawnConn = Services.Players.LocalPlayer.CharacterAdded:Connect(originalIO.bodyModsReapplyOnSpawn)
	end

	originalIO.bodyModsEnsurePlayerAppearanceHook = function()
		state.apConn = originalIO.bodyModsDisconnectConnection(state.apConn)
		state.apConn = originalIO.bodyModsConnectAppearanceLoaded(Services.Players.LocalPlayer, originalIO.bodyModsOnAppearanceLoaded)
	end

	originalIO.bodyModsEnsurePlayerAppearanceHook()
	originalIO.bodyModsEnsureSpawnConnection()

	cmd.addRestricted({"boobs","boobies"},{"boobs <size> (boobies)","Boobs"},function(arg)
		local value = tonumber(arg) or state.boobs.size or 1
		value = math.clamp(value, 1, 8)
		originalIO.bodyModsApplyBoobs(value)
	end,true)

	cmd.addRestricted({"unboobs","unboobies","noboobs","noboobies"},{"unboobs (unboobies,noboobs,noboobies)","Boobs"},function()
		originalIO.bodyModsRemoveBoobs()
	end)

	cmd.addRestricted({"ass","booty"},{"ass <size> (booty)","Ass"},function(arg)
		local value = tonumber(arg) or state.ass.size or 1
		value = math.clamp(value, 1, 8)
		originalIO.bodyModsApplyAss(value)
	end,true)

	cmd.addRestricted({"unass","noass"},{"unass (noass)","Ass"},function()
		originalIO.bodyModsRemoveAss()
	end)

	cmd.addRestricted({"penis","pp"},{"penis <length> (pp)","penis"},function(arg)
		local value = tonumber(arg) or state.pp.len or 1
		value = math.clamp(value, 0.5, 6)
		originalIO.bodyModsApplyPP(value)
	end,true)

	cmd.addRestricted({"unpenis","unpp","nopenis","nopp"},{"unpenis (unpp,nopenis,nopp)","penis"},function()
		originalIO.bodyModsRemovePP()
	end)
end

-- [[ NPC SECTION ]] --
cmd.add({"flingnpcs"}, {"flingnpcs", "Flings NPCs"}, function()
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
end)

cmd.add({"npcfollow"}, {"npcfollow", "Makes NPCS follow you"}, function()
	const npcs = {}

	const function disappear(hum)
		if CheckIfNPC(hum.Parent) then
			Insert(npcs,{hum,hum.HipHeight})
			const rootPart = getRoot(hum.Parent)
			const targetPos = getRoot(LocalPlayer.Character).Position
			hum:MoveTo(targetPos)
		end
	end
	for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		disappear(hum)
	end
end)

npcfollowloop = false
cmd.add({"loopnpcfollow"}, {"loopnpcfollow", "Makes NPCS follow you in a loop"}, function()
	npcfollowloop = true

	repeat Wait(0.1)
		const npcs = {}

		const function disappear(hum)
			if CheckIfNPC(hum.Parent) then
				Insert(npcs,{hum,hum.HipHeight})
				const rootPart = getRoot(hum.Parent)
				const targetPos = getRoot(LocalPlayer.Character).Position
				hum:MoveTo(targetPos)
			end
		end
		for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
			disappear(hum)
		end
	until npcfollowloop == false
end)

cmd.add({"unloopnpcfollow"}, {"unloopnpcfollow", "Makes NPCS not follow you in a loop"}, function()
	npcfollowloop = false
end)

cmd.add({"sitnpcs"}, {"sitnpcs", "Makes NPCS sit"}, function()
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
end)

cmd.add({"unsitnpcs"}, {"unsitnpcs", "Makes NPCS unsit"}, function()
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
end)

cmd.add({"killnpcs"}, {"killnpcs", "Kills NPCs"}, function()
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
end)

cmd.add({"npcwalkspeed","npcws"},{"npcwalkspeed <speed>","Sets all NPC WalkSpeed to <speed> (default 16)"},function(speedStr)
	const speed = tonumber(speedStr) or 16
	for _, hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		if CheckIfNPC(hum.Parent) then
			const root = getRoot(hum.Parent)
			if root then hum.WalkSpeed = speed end
		end
	end
end,true)

cmd.add({"npcjumppower","npcjp"},{"npcjumppower <power>","Sets all NPC JumpPower to <power> (default 50)"},function(powerStr)
	const power=tonumber(powerStr) or 50
	for _,hum in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		if CheckIfNPC(hum.Parent) then
			const root=getRoot(hum.Parent)
			if root then hum.JumpPower=power end
		end
	end
end,true)

cmd.add({"bringnpcs"}, {"bringnpcs [distance]", "Brings NPCs"}, __NA_SPLIT_LAZY("part-019.lua", 152497, 153069, 0, "NA-split/common/part-019.lua:4109"))

npcCache = {}
NAStuff._npcBringParts = {}
NAmanage.NPCBringStop = function()
	NAlib.disconnect("loopbringnpcs")
	for hum, cache in NAStuff._npcBringParts do
		cache:Disconnect()
		NAStuff._npcBringParts[hum] = nil
	end
	table.clear(npcCache)
end
NAmanage.RegisterUnloadCleanup("npc_bring_cleanup", NAmanage.NPCBringStop)

cmd.add({"loopbringnpcs", "lbnpcs", "loopbnpcs", "lbringnpcs", "lbringnpc", "loopbringnpc"}, {"loopbringnpcs [distance] (lbnpcs, loopbnpcs, lbringnpcs)", "Loops NPC bringing"}, __NA_SPLIT_LAZY("part-019.lua", 153586, 155004, 0, "NA-split/common/part-019.lua:4141"))

cmd.add({"unloopbringnpcs", "unlbnpcs", "unloopbnpcs", "unlbringnpcs", "unlbringnpc", "unloopbringnpc"}, {"unloopbringnpcs (unlbnpcs, unloopbnpcs, unlbringnpcs)", "Stops NPC bring loop"}, NAmanage.NPCBringStop)

cmd.add({"gotonpcs"}, {"gotonpcs", "Teleports to each NPC"}, function()
	const LocalPlayer = Services.Players.LocalPlayer
	const npcs = {}
	for _, d in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		if CheckIfNPC(d.Parent) then
			const root = getRoot(d.Parent)
			if root then
				Insert(npcs, root)
			end
		end
	end
	SpawnCall(function()
		for _, npcRoot in npcs do
			const char = LocalPlayer.Character
			if char and getRoot(char) then
				getRoot(char).CFrame = npcRoot.CFrame + Vector3.new(0, 3, 0)
			end
		end
	end)
end)

NAStuff.NPCControl = {
	Enabled = false,
	Connection = nil,
	CurrentTarget = nil,
	MoveCooldown = 0
}

NPCControl = NAStuff.NPCControl

cmd.add({"actnpc"}, {"actnpc", "Start acting like an NPC"}, __NA_SPLIT_LAZY("part-019.lua", 155997, 158580, 0, "NA-split/common/part-019.lua:4215"))

cmd.add({"unactnpc", "stopnpc"}, {"unactnpc (stopnpc)", "Stop acting like an NPC"}, function()
	if not NPCControl.Enabled then return end
	NPCControl.Enabled = false
	if NPCControl.Connection then
		NPCControl.Connection:Disconnect()
		NPCControl.Connection = nil
	end
	NAlib.disconnect("actnpc_loop")
end)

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

NAmanage.ClickTouchSetVisualTarget = __NA_SPLIT_LAZY("part-019.lua", 159465, 160034, 0, "NA-split/common/part-019.lua:4323")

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

cmd.add({"clicktouch", "ctouch"}, {"clicktouch (ctouch)", "Click a TouchTransmitter part to fire a touch"}, __NA_SPLIT_LAZY("part-019.lua", 160903, 164287, 0, "NA-split/common/part-019.lua:4370"))

cmd.add({"unclicktouch", "unctouch"}, {"unclicktouch (unctouch)", "Disable clicktouch"}, function()
	NAmanage.ClickTouchStop()
end)

NAStuff.clickkillUI = nil
NAStuff.clickkillEnabled = false

cmd.add({"clickkillnpc", "cknpc"}, {"clickkillnpc (cknpc)", "Click on an NPC to kill it"}, __NA_SPLIT_LAZY("part-019.lua", 164584, 166127, 0, "NA-split/common/part-019.lua:4476"))

cmd.add({"unclickkillnpc", "uncknpc"}, {"unclickkillnpc (uncknpc)", "Disable clickkillnpc"}, function()
	NAStuff.clickkillEnabled = false
	if NAStuff.clickkillUI then NAStuff.clickkillUI:Destroy() end
	NAlib.disconnect("clickkill_mouse")
end)

cmd.add({"voidnpcs", "vnpcs"}, {"voidnpcs (vnpcs)", "Teleports NPC's to void"}, function()
	for _, d in NAmanage.QueryDescendants(Services.Workspace, "Humanoid") do
		if CheckIfNPC(d.Parent) then
			const root = getPlrHum(d.Parent)
			if root then
				root.HipHeight = math.huge
			end
		end
	end
end)

clickVoidUI = nil
clickVoidEnabled = false

cmd.add({"clickvoidnpc", "cvnpc"}, {"clickvoidnpc (cvnpc)", "Click to void NPCs"}, __NA_SPLIT_LAZY("part-019.lua", 166827, 168180, 0, "NA-split/common/part-019.lua:4543"))

cmd.add({"unclickvoidnpc", "uncvnpc"}, {"unclickvoidnpc (uncvnpc)","Disable click-void"}, function()
	clickVoidEnabled = false
	if clickVoidUI then clickVoidUI:Destroy() end
	NAlib.disconnect("clickvoid_mouse")
end)

clickSpeedUI,clickSpeedEnabled=nil,false

cmd.add({"clicknpcws","cnpcws"},{"clicknpcws","Click on an NPC to set its WalkSpeed"},__NA_SPLIT_LAZY("part-019.lua", 168539, 170436, 0, "NA-split/common/part-019.lua:4595"))

cmd.add({"unclicknpcws","uncnpcws"},{"unclicknpcws","Disable clicknpcws"},function()
	clickSpeedEnabled=false
	if clickSpeedUI then clickSpeedUI:Destroy() end
	NAlib.disconnect("clickspeed_mouse")
end)

clickJumpUI,clickJumpEnabled=nil,false

cmd.add({"clicknpcjp","cnpcjp"},{"clicknpcjp","Click on an NPC to set its JumpPower"},__NA_SPLIT_LAZY("part-019.lua", 170779, 172680, 0, "NA-split/common/part-019.lua:4660"))

cmd.add({"unclicknpcjp","uncnpcjp"},{"unclicknpcjp","Disable clicknpcjp"},function()
	clickJumpEnabled=false
	if clickJumpUI then clickJumpUI:Destroy() end
	NAlib.disconnect("clickjump_mouse")
end)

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

	if not NAmanage.waitForScreenGui(0.15) then
		const maxTry = IsOnMobile == true and 3 or 4
		local attempt = 0
		local lastErr = nil
		local forcedRefreshUsed = false

		while not NAmanage.waitForScreenGui(0.05) and attempt < maxTry do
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
	local NAChatToolsBar = NAChatTopbar and NAChatTopbar:FindFirstChild("ToolsBar")
	local NAChatMessageBar = NAChatUIRoot and NAChatUIRoot:FindFirstChild("MessageBar")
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
		NAchatChatScroll = NAChatContainer and NAChatContainer:FindFirstChild("ChatScroll"),
		NAchatUsersScroll = NAChatContainer and NAChatContainer:FindFirstChild("UsersScroll"),
		NAchatUsersSearch = NAChatContainer and NAChatContainer:FindFirstChild("UsersSearch"),
		NAchatListLayout = NAChatContainer and NAChatContainer:FindFirstChild("ChatScroll") and NAChatContainer:FindFirstChild("ChatScroll"):FindFirstChildWhichIsA("UIListLayout"),
		NAchatUserListLayout = NAChatContainer and NAChatContainer:FindFirstChild("UsersScroll") and NAChatContainer:FindFirstChild("UsersScroll"):FindFirstChildWhichIsA("UIListLayout"),
		NAchatInput = NAChatMessageBar and NAChatMessageBar:FindFirstChild("ChatInput"),
		NAchatSendButton = NAChatMessageBar and NAChatMessageBar:FindFirstChild("SendButton"),
		NAchatTranslateButton = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("NAChatTranslate")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("NAChatTranslate")),
		NAchatTranslateInput = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("NAChatTranslateInput")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("NAChatTranslateInput")),
		NAchatClearButton = (NAChatToolsBar and NAChatToolsBar:FindFirstChild("ClearChat")) or (NAChatTopbar and NAChatTopbar:FindFirstChild("ClearChat")),
		NAchatStatusLabel = NAChatMessageBar and NAChatMessageBar:FindFirstChild("ChatStatus"),
		NAchatReconnectButton = NAChatMessageBar and NAChatMessageBar:FindFirstChild("ReconnectButton"),
		NAchatDisconnectButton = NAChatMessageBar and NAChatMessageBar:FindFirstChild("DisconnectButton"),
		NAchatChatTab = NAChatTabs and NAChatTabs:FindFirstChild("ChatTab"),
		NAchatUsersTab = NAChatTabs and NAChatTabs:FindFirstChild("UsersTab"),
		NAchatVisibility = NAChatTabs and NAChatTabs:FindFirstChild("Visibility"),
		NAchatGameActivity = NAChatTabs and NAChatTabs:FindFirstChild("GameActivity"),
		NAchatDmNotifyButton = NAChatTabs and NAChatTabs:FindFirstChild("DMNotifs"),
		NAchatSettingsButton = NAChatTabs and NAChatTabs:FindFirstChild("Settings"),
		NAchatMessageCustomScrollBar = NAChatContainer and NAChatContainer:FindFirstChild("ChatCustomScrollBar"),
		NAchatMessageCustomScrollUp = NAChatContainer and NAChatContainer:FindFirstChild("ChatCustomScrollBar") and NAChatContainer:FindFirstChild("ChatCustomScrollBar"):FindFirstChild("Up"),
		NAchatMessageCustomScrollDown = NAChatContainer and NAChatContainer:FindFirstChild("ChatCustomScrollBar") and NAChatContainer:FindFirstChild("ChatCustomScrollBar"):FindFirstChild("Down"),
		NAchatMessageCustomScrollTrack = NAChatContainer and NAChatContainer:FindFirstChild("ChatCustomScrollBar") and NAChatContainer:FindFirstChild("ChatCustomScrollBar"):FindFirstChild("Track"),
		NAchatMessageCustomScrollThumb = NAChatContainer and NAChatContainer:FindFirstChild("ChatCustomScrollBar") and NAChatContainer:FindFirstChild("ChatCustomScrollBar"):FindFirstChild("Track") and NAChatContainer:FindFirstChild("ChatCustomScrollBar"):FindFirstChild("Track"):FindFirstChild("Thumb"),
		NAchatUsersCustomScrollBar = NAChatContainer and NAChatContainer:FindFirstChild("UsersCustomScrollBar"),
		NAchatUsersCustomScrollUp = NAChatContainer and NAChatContainer:FindFirstChild("UsersCustomScrollBar") and NAChatContainer:FindFirstChild("UsersCustomScrollBar"):FindFirstChild("Up"),
		NAchatUsersCustomScrollDown = NAChatContainer and NAChatContainer:FindFirstChild("UsersCustomScrollBar") and NAChatContainer:FindFirstChild("UsersCustomScrollBar"):FindFirstChild("Down"),
		NAchatUsersCustomScrollTrack = NAChatContainer and NAChatContainer:FindFirstChild("UsersCustomScrollBar") and NAChatContainer:FindFirstChild("UsersCustomScrollBar"):FindFirstChild("Track"),
		NAchatUsersCustomScrollThumb = NAChatContainer and NAChatContainer:FindFirstChild("UsersCustomScrollBar") and NAChatContainer:FindFirstChild("UsersCustomScrollBar"):FindFirstChild("Track") and NAChatContainer:FindFirstChild("UsersCustomScrollBar"):FindFirstChild("Track"):FindFirstChild("Thumb"),
		ChatCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		ChatCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		ChatCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		ChatCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		ChatCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("ChatLogs") and (NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("ChatLogs")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
		NAconsoleFrame = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole"),
		NAconsoleLogs = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs"),
		NAconsoleExample = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Logs")):FindFirstChildWhichIsA("TextLabel"),
		NAcontainer = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container"),
		NAfilter = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("Filter"),
		ConsoleCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		ConsoleCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		ConsoleCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		ConsoleCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		ConsoleCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("soRealConsole") and (NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("soRealConsole")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
		commandsFrame = NAStuff.NASCREENGUI:FindFirstChild("Commands"),
		commandsFilter = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("Filter"),
		commandsList = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List"),
		commandExample = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("List")):FindFirstChild("TextLabel"),
		CommandsCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		CommandsCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		CommandsCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		CommandsCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		CommandsCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("Commands") and (NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("Commands")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
		CommandKeybindsFrame = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds"),
		CommandKeybindsContainer = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container"),
		CommandKeybindsList = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("List"),
		CommandKeybindsCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		CommandKeybindsCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		CommandKeybindsCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		CommandKeybindsCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		CommandKeybindsCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds") and (NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("CommandKeybinds")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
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
		SettingsCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar"),
		SettingsCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		SettingsCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		SettingsCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		SettingsCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("setsettings") and (NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer") and (((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages") and ((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar") and (((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((((NAStuff.NASCREENGUI:FindFirstChild("setsettings")):FindFirstChild("Container")):FindFirstChild("TabContainer")):FindFirstChild("Pages")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
		WaypointFrame = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint"),
		WaypointContainer = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container"),
		WaypointList = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List"),
		filterBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("Filter"),
		WaypointNameBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("NameInput"),
		WaypointCoordBox = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CoordInput"),
		WaypointSetBtn = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("SetBtn"),
		WaypointCurrentBtn = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CurrentBtn"),
		WPFrame = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("List")):FindFirstChild("WP"),
		WaypointCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		WaypointCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		WaypointCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		WaypointCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		WaypointCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint") and (NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("SuchWaypoint")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
		BindersFrame = NAStuff.NASCREENGUI:FindFirstChild("binders"),
		BindersContainer = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container"),
		BindersList = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("List"),
		BindersCustomScrollBar = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar"),
		BindersCustomScrollUp = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Up"),
		BindersCustomScrollDown = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Down"),
		BindersCustomScrollTrack = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track"),
		BindersCustomScrollThumb = NAStuff.NASCREENGUI:FindFirstChild("binders") and (NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container") and ((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar") and (((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track") and ((((NAStuff.NASCREENGUI:FindFirstChild("binders")):FindFirstChild("Container")):FindFirstChild("CustomScrollBar")):FindFirstChild("Track")):FindFirstChild("Thumb"),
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
} do
	if frame then
		NAmanage.ProtectInstance(frame, {
			renameRoot = true,
			enforceName = true,
			nameKey = key,
		})
	end
end

NAmanage.NAChatNormalizeZIndex = __NA_SPLIT_LAZY("part-019.lua", 221343, 223120, 0, "NA-split/common/part-019.lua:5130")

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
NAmanage.ScriptHub.engines = { "RScripts", "RoScripts", "RobloxScripts", "HaxHell", "ScriptBlox" }
NAmanage.ScriptHub.filterModes = { "all", "keyless", "key" }
NAmanage.ScriptHub.catalogModes = { "all", "games", "other" }
NAmanage.ScriptHub.tabModes = { "public", "supported", "saved" }
NAmanage.ScriptHub.tabMode = table.find(NAmanage.ScriptHub.tabModes, NAmanage.ScriptHub.tabMode) and NAmanage.ScriptHub.tabMode or "public"
NAmanage.ScriptHub.engine = table.find(NAmanage.ScriptHub.engines, NAmanage.ScriptHub.engine) and NAmanage.ScriptHub.engine or "RScripts"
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
NAmanage.ExecutorWindowSizing.GetSize = __NA_SPLIT_LAZY("part-019.lua", 229595, 231423, 0, "NA-split/common/part-019.lua:5285")
NAmanage.ExecutorWindowSizing.Save = function(frame, sizeXAttr, sizeYAttr)
	if not (frame and frame.Parent and frame.SetAttribute) then
		return
	end
	if frame.GetAttribute and NAmanage.GetAttr(frame, "NAMenuMinimized") == true then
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
NAmanage.ExecutorWindowSizing.Apply = __NA_SPLIT_LAZY("part-019.lua", 232351, 235011, 0, "NA-split/common/part-019.lua:5349")

NAmanage.NAChat_ApplyResponsive = __NA_SPLIT_LAZY("part-019.lua", 235050, 236126, 0, "NA-split/common/part-019.lua:5402")

NAmanage.ScriptHub_UpdateResponsiveLayout = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if not (ui and ui.frame) then
		return false
	end
	const width = math.max(1, ui.frame.AbsoluteSize.X)
	const previousCompact = hub.compact == true
	const previousPhone = hub.phone == true
	hub.compact = IsOnMobile == true or width < 690
	hub.phone = width < 500
	return previousCompact ~= hub.compact or previousPhone ~= hub.phone
end

NAmanage.ScriptHub_ApplyResponsive = __NA_SPLIT_LAZY("part-019.lua", 236655, 237298, 0, "NA-split/common/part-019.lua:5458")

NAmanage.ScriptHub_GetUI = __NA_SPLIT_LAZY("part-019.lua", 237330, 238673, 0, "NA-split/common/part-019.lua:5485")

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

NAmanage.ScriptHub_UpdateControls = __NA_SPLIT_LAZY("part-019.lua", 239563, 241282, 0, "NA-split/common/part-019.lua:5540")
NAmanage.ScriptHub_UpdateHeader = __NA_SPLIT_LAZY("part-019.lua", 241319, 242797, 0, "NA-split/common/part-019.lua:5575")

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

NAmanage.ScriptHub_SelectEngine = __NA_SPLIT_LAZY("part-019.lua", 243206, 243788, 0, "NA-split/common/part-019.lua:5625")

NAmanage.ScriptHub_ToggleEngineDropdown = __NA_SPLIT_LAZY("part-019.lua", 243835, 246414, 0, "NA-split/common/part-019.lua:5647")

NAmanage.ScriptHub_SaveTabState = function()
	const hub = NAmanage.ScriptHub
	const state = type(hub.tabStates[hub.tabMode]) == "table" and hub.tabStates[hub.tabMode] or {}
	state.entries = hub.entries
	state.query = hub.query
	state.page = hub.page
	state.totalPages = hub.totalPages
	hub.tabStates[hub.tabMode] = state
end

NAmanage.ScriptHub_RestoreTabState = __NA_SPLIT_LAZY("part-019.lua", 246792, 247307, 0, "NA-split/common/part-019.lua:5720")

NAmanage.ScriptHub_SetTab = __NA_SPLIT_LAZY("part-019.lua", 247340, 248074, 0, "NA-split/common/part-019.lua:5733")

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

NAmanage.ScriptHub_Message = __NA_SPLIT_LAZY("part-019.lua", 248512, 249540, 0, "NA-split/common/part-019.lua:5774")

NAmanage.ScriptHub_RequiresKey = __NA_SPLIT_LAZY("part-019.lua", 249578, 250658, 0, "NA-split/common/part-019.lua:5802")

NAmanage.ScriptHub_PassesFilter = function(data)
	if type(data) == "table" and (data.naCatalog == true or data.naSaved == true) then
		return true
	end
	const mode = NAmanage.ScriptHub.filterMode
	const requiresKey = NAmanage.ScriptHub_RequiresKey(data)
	if mode == "keyless" then
		return not requiresKey
	elseif mode == "key" then
		return requiresKey
	end
	return true
end

NAmanage.ScriptHub_GetSourceInfo = __NA_SPLIT_LAZY("part-019.lua", 251089, 252249, 0, "NA-split/common/part-019.lua:5853")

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

NAmanage.ScriptHub_SafeRunEntry = __NA_SPLIT_LAZY("part-019.lua", 252808, 253651, 0, "NA-split/common/part-019.lua:5894")

NAmanage.ScriptHub_RunEntry = __NA_SPLIT_LAZY("part-019.lua", 253686, 254295, 0, "NA-split/common/part-019.lua:5918")

NAmanage.ScriptHub_CopyEntry = __NA_SPLIT_LAZY("part-019.lua", 254331, 254863, 0, "NA-split/common/part-019.lua:5939")

NAmanage.ScriptHub_JoinEntry = __NA_SPLIT_LAZY("part-019.lua", 254899, 256169, 0, "NA-split/common/part-019.lua:5954")

NAmanage.ScriptHub_IsUniversal = function(data)
	if type(data) ~= "table" then
		return false
	end
	return data.isUniversal == true or data.universal == true or Lower(tostring(data.type or "")) == "universal"
end

NAmanage.ScriptHub_NormalizeGameName = function(value)
	return GSub(Lower(tostring(value or "")), "[^%w]", "")
end

NAmanage.ScriptHub_GetPlaceId = __NA_SPLIT_LAZY("part-019.lua", 256547, 257528, 0, "NA-split/common/part-019.lua:6002")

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

NAmanage.ScriptHub_NormalizeImageURL = __NA_SPLIT_LAZY("part-019.lua", 257929, 258505, 0, "NA-split/common/part-019.lua:6055")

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

NAmanage.ScriptHub_ResolveImageURL = __NA_SPLIT_LAZY("part-019.lua", 259029, 260781, 0, "NA-split/common/part-019.lua:6098")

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

NAmanage.ScriptHub_EnsureSavedStorage = __NA_SPLIT_LAZY("part-019.lua", 261388, 261982, 0, "NA-split/common/part-019.lua:6183")

NAmanage.ScriptHub_ReadSavedRecords = __NA_SPLIT_LAZY("part-019.lua", 262025, 262989, 0, "NA-split/common/part-019.lua:6203")

NAmanage.ScriptHub_WriteSavedRecords = __NA_SPLIT_LAZY("part-019.lua", 263033, 264184, 0, "NA-split/common/part-019.lua:6230")

NAmanage.ScriptHub_DeleteSavedEntry = __NA_SPLIT_LAZY("part-019.lua", 264227, 266709, 0, "NA-split/common/part-019.lua:6265")

NAmanage.ScriptHub_GetSaveId = function(data, engine)
	const identity = type(data) == "table" and (data._id or data.id or data.slug or data.rawScriptUrl or data.scriptLink or data.title or data.name) or "script"
	return tostring(engine or "ScriptHub")..":"..tostring(identity or "script")
end

NAmanage.ScriptHub_SaveEntry = __NA_SPLIT_LAZY("part-019.lua", 267044, 270863, 0, "NA-split/common/part-019.lua:6348")

NAmanage.ScriptHub_LoadSaved = __NA_SPLIT_LAZY("part-019.lua", 270899, 273059, 0, "NA-split/common/part-019.lua:6446")

NAmanage.ScriptHub_GetImageTargets = __NA_SPLIT_LAZY("part-019.lua", 273101, 273657, 0, "NA-split/common/part-019.lua:6506")

NAmanage.ScriptHub_GetImageHeaders = __NA_SPLIT_LAZY("part-019.lua", 273699, 274403, 0, "NA-split/common/part-019.lua:6524")

NAmanage.ScriptHub_EnsureImageFolder = __NA_SPLIT_LAZY("part-019.lua", 274447, 275250, 0, "NA-split/common/part-019.lua:6541")

NAmanage.ScriptHub_ClearImageCache = __NA_SPLIT_LAZY("part-019.lua", 275292, 276554, 0, "NA-split/common/part-019.lua:6568")

NAmanage.ScriptHub_ClearImageCache()

NAmanage.ScriptHub_GetImagePath = function(url, generation)
	const hub = NAmanage.ScriptHub
	local fileName = Match(tostring(url), "/([^/%?#]+)") or "image"
	fileName = Match(fileName, "([^?#]+)") or fileName
	fileName = Match(fileName, "(.+)%.") or fileName
	fileName = NAmanage.ScriptHub_SanitizeImageName(fileName)
	return hub.imageCacheDir.."/"..(fileName ~= "" and fileName or "image").."_"..NAmanage.ScriptHub_HashImageURL(url).."_"..tostring(tonumber(generation) or hub.imageGeneration)..".txt"
end
