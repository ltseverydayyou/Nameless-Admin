NAmanage.GetPhysVals = function(part)
	local props
	pcall(function()
		props = part.CurrentPhysicalProperties
	end)
	local d = 0.7
	local f = 0.3
	local e = 0.5
	local fw = 1
	local ew = 1
	if props then
		d = tonumber(props.Density) or d
		f = tonumber(props.Friction) or f
		e = tonumber(props.Elasticity) or e
		fw = tonumber(props.FrictionWeight) or fw
		ew = tonumber(props.ElasticityWeight) or ew
	end
	return d, f, e, fw, ew
end

NAmanage.GetCharParts = function()
	const char = getChar()
	if not char then
		return {}
	end
	return char:QueryDescendants("BasePart")
end

NAmanage.SetCharDensity = function(density)
	local n = 0
	density = math.clamp(tonumber(density) or 0.7, 0.01, 100)
	for _, part in NAmanage.GetCharParts() do
		pcall(function()
			local _, f, e, fw, ew = NAmanage.GetPhysVals(part)
			part.CustomPhysicalProperties = PhysicalProperties.new(density, f, e, fw, ew)
			n += 1
		end)
	end
	if NAmanage.RebuildVelocityWalkSpeedHelper then
		NAmanage.RebuildVelocityWalkSpeedHelper()
	end
	return n, density
end

NAmanage.GetCharMassInfo = function()
	local total = 0
	local vol = 0
	local n = 0
	for _, part in NAmanage.GetCharParts() do
		local ok, mass = pcall(function()
			return part.Mass
		end)
		if ok and type(mass) == "number" then
			const d = NAmanage.GetPhysVals(part)
			const v = mass / math.max(d, 0.01)
			if v > 0 then
				vol += v
			else
				vol += math.max(part.Size.X * part.Size.Y * part.Size.Z, 0.01)
			end
			total += mass
			n += 1
		end
	end
	return total, vol, n
end

cmd.add({"setmass","mass"},{"setmass <mass>","Sets your character mass as close as Roblox allows"},__NA_SPLIT_LAZY("part-012.lua", 1686, 2335, 0, "NA-split/common/part-012.lua:68"),true)

cmd.add({"seat"}, {"seat", "Finds a seat and automatically sits on it"}, __NA_SPLIT_LAZY("part-012.lua", 2419, 3194, 0, "NA-split/common/part-012.lua:87"))

cmd.add({"vehicleseat", "vseat"}, {"vehicleseat (vseat)", "Sits you in a vehicle seat, useful for trying to find cars in games"}, __NA_SPLIT_LAZY("part-012.lua", 3330, 4171, 0, "NA-split/common/part-012.lua:122"))
cmd.add({"copytools","ctools"},{"copytools <player> (ctools)","Copies the tools the given player has"},function(...)
	const targets = getPlr(NAmanage.PlayerQueryFromArgs(...))
	const lp = Services.Players.LocalPlayer
	if not lp then return end
	const backpack = lp:FindFirstChildOfClass("Backpack")
	if not backpack then return end
	for _,plr in targets do
		const tBackpack = plr:FindFirstChildOfClass("Backpack")
		if tBackpack then
			for _,tool in tBackpack:GetChildren() do
				if tool:IsA("Tool") or tool:IsA("HopperBin") then
					tool:Clone().Parent = backpack
				end
			end
		end
	end
end,true)
cmd.add({"localtime", "yourtime"}, {"localtime (yourtime)", "Shows your current time"}, function()
	const time = os.date("*t")
	const clock = Format("%02d:%02d:%02d", time.hour, time.min, time.sec)
	DoNotif("Your Local Time Is: "..clock)
end)
cmd.add({"localdate", "yourdate"}, {"localdate (yourdate)", "Shows your current date"}, function()
	const time = os.date("*t")
	const dateStr = Format("%02d/%02d/%04d", time.day, time.month, time.year)
	DoNotif("Your Local Date Is: "..dateStr)
end)
cmd.add({"servertime", "svtime"}, {"servertime (svtime)", "Shows the server's current time"}, function()
	const time = os.date("!*t")
	const clock = Format("%02d:%02d:%02d", time.hour, time.min, time.sec)
	DoNotif("Server (UTC) Time Is: "..clock)
end)
cmd.add({"serverdate", "svdate"}, {"serverdate (svdate)", "Shows the server's current date"}, function()
	const time = os.date("!*t")
	const dateStr = Format("%02d/%02d/%04d", time.day, time.month, time.year)
	DoNotif("Server (UTC) Date Is: "..dateStr)
end)
cmd.add({"datetime", "localdatetime"}, {"datetime (localdatetime)", "Shows your full local date and time"}, function()
	const time = os.date("*t")
	const dateTime = Format("%02d/%02d/%04d %02d:%02d:%02d", time.day, time.month, time.year, time.hour, time.min, time.sec)
	DoNotif("Your Local Date & Time: "..dateTime)
end)
cmd.add({"uptime"}, {"uptime", "Shows how long the game/session has been running"}, function()
	const uptime = os.clock() - NASESSIONSTARTEDIDK
	const hours = math.floor(uptime / 3600)
	const minutes = math.floor((uptime % 3600) / 60)
	const seconds = math.floor(uptime % 60)
	const uptimeStr = Format("%02d:%02d:%02d", hours, minutes, seconds)
	DoNotif("Uptime: "..uptimeStr)
end)
cmd.add({"timestamp", "epoch"}, {"timestamp (epoch)", "Shows current Unix timestamp"}, function()
	const timestamp = os.time()
	DoNotif("Current Unix Timestamp: "..timestamp)
end)
cmd.add({"cartornado", "ctornado"}, {"cartornado (ctornado)", "Tornados a car just sit in the car"}, __NA_SPLIT_LAZY("part-012.lua", 6820, 12000, 0, "NA-split/common/part-012.lua:210"))

cmd.add({"unspam","unlag","unchatspam","unanimlag","unremotespam"},{"unspam","Stop all attempts to lag/spam"},function()
	NAlib.disconnect("spam")
end)

cmd.add({"UNCTest","UNC"},{"UNCTest (UNC)","Test how many functions your executor supports"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/UNC%20test")
end)

cmd.add({"vulnerabilitytest","vulntest"},{"vulnerabilitytest (vulntest)","Test if your executor is Vulnerable"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/VulnTest.lua")
end)

cmd.add({"respawn", "re"}, {"respawn (re)", "Respawn your character"}, function()
	respawn()
end)

cmd.add({"antisit"},{"antisit","Prevents the player from sitting"},function()
	const function noSit(character)
		local humanoid = getPlrHum(character)
		while not humanoid do Wait(.1) humanoid = getPlrHum(character) end
		humanoid.Sit = false
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	end

	if LocalPlayer.Character then
		noSit(LocalPlayer.Character)
	end

	NAlib.disconnect("antisit_conn")
	NAlib.connect("antisit_conn", LocalPlayer.CharacterAdded:Connect(noSit))

	DebugNotif("Anti sit enabled", 3)
end)

cmd.add({"unantisit"},{"unantisit","Allows the player to sit again"},function()
	const character = LocalPlayer.Character
	local humanoid = getHum()
	while not humanoid do Wait(.1) humanoid = getHum() end
	humanoid.Sit = false
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)

	NAlib.disconnect("antisit_conn")
	DebugNotif("Anti sit disabled", 3)
end)

NAmanage.AntiKick_EnsureHook = __NA_SPLIT_LAZY("part-012.lua", 13641, 16196, 0, "NA-split/common/part-012.lua:452")

NAmanage.AntiTeleport_EnsureHook = __NA_SPLIT_LAZY("part-012.lua", 16236, 19017, 0, "NA-split/common/part-012.lua:525")

cmd.add({"antikick","nokick","bypasskick","bk"},{"antikick (nokick, bypasskick, bk)","Bypass Kick on Most Games"},__NA_SPLIT_LAZY("part-012.lua", 19136, 19817, 0, "NA-split/common/part-012.lua:598"),true)

cmd.add({"antiteleport","noteleport","blocktp"},{"antiteleport (noteleport, blocktp)","Prevents TeleportService from moving you to another place"},__NA_SPLIT_LAZY("part-012.lua", 19975, 20688, 0, "NA-split/common/part-012.lua:621"),true)

cmd.add({"unantikick","unnokick","unbypasskick","unbk"},{"unantikick","Disables Anti-Kick protection"},__NA_SPLIT_LAZY("part-012.lua", 20802, 21637, 0, "NA-split/common/part-012.lua:644"))

cmd.add({"unantiteleport","unnoteleport","unblocktp"},{"unantiteleport","Disables Anti-Teleport protection"},__NA_SPLIT_LAZY("part-012.lua", 21752, 22677, 0, "NA-split/common/part-012.lua:665"))

NAStuff.ATPC = {
	state = false,
	plr = Services.Players.LocalPlayer,
	gui = nil,
	btn = nil,
	allowed = {},
	old = {},
	parts = {}
}

function AntiOn()
	if type(Get) == "function" then
		local ok, v = pcall(Get, "AntiCFrame")
		if ok then return v end
	end
	return NAStuff.ATPC.state
end

NAStuff.ATPC._syncBtn = function()
	const b = NAStuff.ATPC.btn
	if not b then return end
	if NAStuff.ATPC.state then
		b.Text = "UNACFTP"
		b.BackgroundColor3 = Color3.fromRGB(0,170,0)
	else
		b.Text = "ACFTP"
		b.BackgroundColor3 = Color3.fromRGB(170,0,0)
	end
end

NAStuff.ATPC._buildGUI = __NA_SPLIT_LAZY("part-012.lua", 23295, 24294, 0, "NA-split/common/part-012.lua:718")

NAStuff.ATPC._hookChar = __NA_SPLIT_LAZY("part-012.lua", 24324, 25708, 0, "NA-split/common/part-012.lua:766")

NAStuff.ATPC.Enable = __NA_SPLIT_LAZY("part-012.lua", 25735, 26830, 0, "NA-split/common/part-012.lua:825")

NAStuff.ATPC.Disable = function()
	if not NAStuff.ATPC.state then return end

	NAStuff.ATPC.state = false

	if type(Add) == "function" then
		pcall(Add, "AntiCFrame", false)
	end

	NAlib.disconnect("AntiCFrame")
	NAlib.disconnect("AntiCFrame_charAdded")

	NAStuff.ATPC.allowed = {}
	NAStuff.ATPC.old = {}
	NAStuff.ATPC.parts = {}

	NAStuff.ATPC._syncBtn()
	DoNotif("Anti CFrame Teleport has been disabled")
end

cmd.add({ "anticframeteleport","acframetp","acftp" }, { "anticframeteleport (acframetp,acftp)","Prevents client teleports" }, function()
	NAStuff.ATPC.Enable()
	if IsOnMobile then
		if not NAStuff.ATPC.gui then
			NAStuff.ATPC._buildGUI()
		end
	end
end)

cmd.add({ "unanticframeteleport","unacframetp","unacftp" }, { "unanticframeteleport (unacframetp,unacftp)","Disables Anti CFrame Teleport" }, function()
	NAStuff.ATPC.Disable()
	if NAStuff.ATPC.gui then
		NAStuff.ATPC.gui:Destroy()
		NAStuff.ATPC.gui = nil
		NAStuff.ATPC.btn = nil
	end
end)

cmd.add({"lay"},{"lay","zzzzzzzz"},function()
	const Human=getHum()
	if not Human then return end
	Human.Sit=true
	Wait(.1)
	NAmanage.UG_setRootCFrame(Human.RootPart, (NAmanage.UG_clientCFrame(Human.RootPart) or Human.RootPart.CFrame)*CFrame.Angles(math.pi*.5,0,0))
	for _,v in Human:GetPlayingAnimationTracks() do
		v:Stop()
	end
end)

cmd.add({"trip"},{"trip","get up NOW"},function()
	getHum():ChangeState(0)
	getRoot(getChar()).Velocity=getRoot(getChar()).CFrame.LookVector*25
end)

cmd.add({"permtrip","ptrip"},{"permtrip (ptrip)","Permanent trip that keeps you down"},__NA_SPLIT_LAZY("part-012.lua", 28424, 29890, 0, "NA-split/common/part-012.lua:923"))

cmd.add({"unpermtrip","unptrip"},{"unpermtrip (unptrip)","Disable permanent trip"},function()
	NAStuff.permtrip = false
	NAlib.disconnect("permtrip_step")
	NAlib.disconnect("permtrip_char")

	const STORE = shared.__permtrip
	if STORE and STORE.saved then
		for hum, was in STORE.saved do
			if hum and hum.Parent then
				pcall(function()
					hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, was)
				end)
			end
		end
		STORE.saved = {}
	end
end)

cmd.add({"antitrip", "antiragdoll"}, {"antitrip", "no tripping today bruh"}, __NA_SPLIT_LAZY("part-012.lua", 30446, 32510, 0, "NA-split/common/part-012.lua:994"))

cmd.add({"unantitrip"}, {"unantitrip", "tripping allowed now"}, __NA_SPLIT_LAZY("part-012.lua", 32580, 33176, 0, "NA-split/common/part-012.lua:1049"))

NAmanage.getHumState = function()
	if NAStuff.AllHumanoidStatesExceptNone then
		return NAStuff.AllHumanoidStatesExceptNone
	end

	const states = {}
	for _, state in Enum.HumanoidStateType:GetEnumItems() do
		if state ~= Enum.HumanoidStateType.None then
			Insert(states, state)
		end
	end
	NAStuff.AllHumanoidStatesExceptNone = states
	return states
end

NAmanage.cleanHumStateName = function(name)
	name = tostring(name or "")
	name = name:gsub("^Enum%.HumanoidStateType%.", "")
	name = name:gsub("[%s_%-%./]", "")
	return Lower(name)
end

NAmanage.getHumStateMap = function()
	if NAStuff.HumanoidStateNameMap then
		return NAStuff.HumanoidStateNameMap
	end
	const map = {}
	for _, state in NAmanage.getHumState() do
		map[NAmanage.cleanHumStateName(state.Name)] = state
		map[NAmanage.cleanHumStateName(tostring(state))] = state
		map[tostring(state.Value)] = state
	end
	NAStuff.HumanoidStateNameMap = map
	return map
end

NAmanage.parseHumStates = __NA_SPLIT_LAZY("part-012.lua", 34171, 34903, 0, "NA-split/common/part-012.lua:1111")

NAmanage.HumanoidStateLockHas = function(state)
	if not state then return false end
	const states = NAStuff.HumanoidStateLockStates
	if type(states) ~= "table" then return false end
	for _, v in states do
		if v == state then
			return true
		end
	end
	return false
end

NAStuff.HumanoidStateLockSignals = NAStuff.HumanoidStateLockSignals or {}

NAmanage.HumanoidStateLockClearSignals = function(hum)
	const sigs = NAStuff.HumanoidStateLockSignals
	if type(sigs) ~= "table" then
		NAStuff.HumanoidStateLockSignals = {}
		return
	end
	const function clearOne(h)
		const arr = sigs[h]
		if arr then
			for _, c in arr do
				pcall(function()
					if c and type(c.Disconnect) == "function" then
						c:Disconnect()
					end
				end)
			end
			sigs[h] = nil
		end
	end
	if hum then
		clearOne(hum)
		return
	end
	for h in sigs do
		clearOne(h)
	end
end

NAmanage.HumanoidStateLockFallbackState = function()
	const pref = {
		Enum.HumanoidStateType.Running,
		Enum.HumanoidStateType.Freefall,
		Enum.HumanoidStateType.GettingUp,
		Enum.HumanoidStateType.Physics,
	}
	for _, state in pref do
		if state and not NAmanage.HumanoidStateLockHas(state) then
			return state
		end
	end
	return nil
end

NAmanage.HumanoidStateLockWire = __NA_SPLIT_LAZY("part-012.lua", 36190, 37370, 0, "NA-split/common/part-012.lua:1199")

NAmanage.HumanoidStateLockApply = __NA_SPLIT_LAZY("part-012.lua", 37409, 38512, 0, "NA-split/common/part-012.lua:1240")

NAmanage.HumanoidStateLockRestore = __NA_SPLIT_LAZY("part-012.lua", 38553, 40044, 0, "NA-split/common/part-012.lua:1288")

NAmanage.HumanoidStateLockEnsureHook = __NA_SPLIT_LAZY("part-012.lua", 40088, 41481, 0, "NA-split/common/part-012.lua:1355")

NAmanage.HumanoidStateLockStartLoops = __NA_SPLIT_LAZY("part-012.lua", 41525, 42116, 0, "NA-split/common/part-012.lua:1393")

NAmanage.HumanoidStateLockStart = __NA_SPLIT_LAZY("part-012.lua", 42155, 42974, 0, "NA-split/common/part-012.lua:1413")

NAmanage.HumanoidStateLockStop = __NA_SPLIT_LAZY("part-012.lua", 43012, 43965, 0, "NA-split/common/part-012.lua:1439")

NAmanage.HumanoidStateLockWindow = __NA_SPLIT_LAZY("part-012.lua", 44005, 45256, 0, "NA-split/common/part-012.lua:1472")

cmd.add({"disablehumanoidstate","disablehumanoidstates","disablehumstates"}, {"disablehumanoidstate", "Opens a picker to disable one humanoid state"}, function(...)
	const args = {...}
	if #args == 0 then
		NAmanage.HumanoidStateLockWindow()
		return
	end
	const hum = getHum()
	if not hum then
		DebugNotif("No humanoid found", 2)
		return
	end
	local states, bad = NAmanage.parseHumStates(args)
	if #bad > 0 then
		DebugNotif("Unknown humanoid state: "..tostring(bad[1]), 3)
		return
	end
	NAmanage.HumanoidStateLockStart(states)
	DebugNotif("Humanoid state lock enabled ("..tostring(#states).." states)", 2)
end)

cmd.add({"enablehumanoidstate","enablehumanoidstates","restorehumanoidstate","restorehumstates"}, {"enablehumanoidstate [state/all]", "Restores one humanoid state or all disabled states"}, function(...)
	const args = {...}
	local states, bad = NAmanage.parseHumStates(args)
	if #bad > 0 then
		DebugNotif("Unknown humanoid state: "..tostring(bad[1]), 3)
		return
	end
	const use = #args > 0 and states or nil
	const restored = NAmanage.HumanoidStateLockStop(use)
	DebugNotif("Humanoid state lock disabled ("..restored.." states restored)", 2)
end)

cmd.add({"checkrfe"},{"checkrfe","Checks if the game has respect filtering enabled off"},function()
	DoNotif(SafeGetService("SoundService").RespectFilteringEnabled and "Respect Filtering Enabled is on" or "Respect Filtering Enabled is off")
end)

cmd.add({"sit"},{"sit","Sit your player"},function()
	const hum=getHum()
	if hum then
		hum.Sit=true
	end
end)

cmd.add({"oldroblox"},{"oldroblox","Old skybox and studs"},__NA_SPLIT_LAZY("part-012.lua", 46888, 51953, 0, "NA-split/common/part-012.lua:1560"))

cmd.add({"unoldroblox"},{"unoldroblox","Restore skybox and studs"},__NA_SPLIT_LAZY("part-012.lua", 52026, 55030, 0, "NA-split/common/part-012.lua:1706"))

NAmanage.LoadLegacyYear = __NA_SPLIT_LAZY("part-012.lua", 55062, 55738, 0, "NA-split/common/part-012.lua:1783")

cmd.add({"2012"},{"2012","Makes your Pedoblox CoreGui look like the 2012 CoreGui"},function()
	NAmanage.LoadLegacyYear(2012)
end)

cmd.add({"2013"},{"2013","Makes your Pedoblox CoreGui look like the 2013 CoreGui"},function()
	NAmanage.LoadLegacyYear(2013)
end)

cmd.add({"2014"},{"2014","Makes your Pedoblox CoreGui look like the 2014 CoreGui"},function()
	NAmanage.LoadLegacyYear(2014)
end)

cmd.add({"2015"},{"2015","Makes your Pedoblox CoreGui look like the 2015 CoreGui"},function()
	NAmanage.LoadLegacyYear(2015)
end)

cmd.add({"2016"},{"2016","Makes your Pedoblox CoreGui look like the 2016 CoreGui"},function()
	NAmanage.LoadLegacyYear(2016)
end)

cmd.add({"f3x","fex"},{"f3x (fex)","F3X for client"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/F3X.luau", true, "@F3X.luau")
end)

cmd.add({"telekinesis"},{"telekinesis","tool that controls unanchored parts (depending if you have ownership of that part)"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/Telekinesis.luau", true, "@Telekinesis.luau")
end)


cmd.add({"triggerbot", "tbot"}, {"triggerbot (tbot)", "Executes a script that automatically clicks the mouse when the mouse is on a player"}, __NA_SPLIT_LAZY("part-012.lua", 57000, 60711, 0, "NA-split/common/part-012.lua:1832"))

NAStuff.stationaryRespawn = NAStuff.stationaryRespawn or false
NAStuff.hasPosition = NAStuff.hasPosition or false
NAStuff.spawnPosition = NAStuff.spawnPosition or CFrame.new()

NAStuff.spawnActive = NAStuff.spawnActive or false
NAStuff.spawnStart = NAStuff.spawnStart or 0
NAStuff.lastChar = NAStuff.lastChar or nil

cmd.add({"setspawn","spawnpoint","ss"},{"setspawn (spawnpoint, ss)","Sets your spawn point to the current character's position"},__NA_SPLIT_LAZY("part-012.lua", 61171, 62982, 0, "NA-split/common/part-012.lua:1975"))

cmd.add({"disablespawn","unsetspawn","ds"},{"disablespawn (unsetspawn, ds)","Disables the previously set spawn point"},function()
	DebugNotif("Spawn point has been disabled")
	NAlib.disconnect("spawnCONNECTION")
	NAlib.disconnect("spawnCHARCON")
	NAStuff.stationaryRespawn = false
	NAStuff.hasPosition = false
	NAStuff.spawnActive = false
	NAStuff.spawnStart = 0
	NAStuff.lastChar = nil
	NAStuff.spawnPosition = CFrame.new()
end)

NAStuff.adb_on = NAStuff.adb_on or false
NAStuff.adb_done = NAStuff.adb_done or 0

originalIO.adb_try=__NA_SPLIT_LAZY("part-012.lua", 63536, 64186, 0, "NA-split/common/part-012.lua:2061")

cmd.add({"autoflashback","autodeathpos","deathback","adeath","db"},{"autoflashback","Auto-teleports you to your last death point on respawn"},__NA_SPLIT_LAZY("part-012.lua", 64333, 64855, 0, "NA-split/common/part-012.lua:2095"))

cmd.add({"unautoflashback","undeathback","unadeath","undb"},{"unautoflashback","Disables auto deathpos"},function()
	DebugNotif("Auto deathpos disabled",2)
	NAlib.disconnect("adb_ca")
	NAStuff.adb_on = false
	NAStuff.adb_done = 0
end)

cmd.add({"flashback", "deathpos", "deathtp", "diedtp"}, {"flashback", "Teleports you to your last death point"}, function()
	if deathCFrame then
		const character = getChar()
		if character and getRoot(character) then
			NAmanage.UG_setClientCFrame(getRoot(character), deathCFrame)
		else
			DebugNotif("Could not teleport, root is missing", 3)
		end
	else
		DebugNotif("No available death location to teleport to! You need to die first", 3)
	end
end)

NAStuff.fba_on = NAStuff.fba_on or false
NAStuff.fba_done = NAStuff.fba_done or 0
NAStuff.fba_cf = NAStuff.fba_cf or nil
NAStuff.fba_safe = NAStuff.fba_safe or nil

NAmanage.fbaSafe = NAmanage.fbaSafe or __NA_SPLIT_LAZY("part-012.lua", 65779, 66914, 0, "NA-split/common/part-012.lua:2143")

NAmanage.fbaTarget = NAmanage.fbaTarget or function()
	return NAStuff.fba_cf or NAStuff.fba_safe
end

originalIO.fba_try = __NA_SPLIT_LAZY("part-012.lua", 67046, 67691, 0, "NA-split/common/part-012.lua:2178")

cmd.add({"flashbackalt", "fba", "safeplace"}, {"flashbackalt (fba)", "Teleports you to the 0 HP flashback point"}, function()
	const cf = NAmanage.fbaTarget()
	if not cf then
		return DebugNotif("No alt flashback point saved yet", 3)
	end
	const character = getChar()
	const root = character and getRoot(character)
	if not root then
		return DebugNotif("Could not teleport, root is missing", 3)
	end
	NAmanage.UG_setClientCFrame(root, cf)
end)

cmd.add({"autoflashbackalt", "autodeathposalt", "deathbackalt", "afba"}, {"autoflashbackalt (afba)", "Auto-teleports you to the 0 HP flashback point on respawn"}, __NA_SPLIT_LAZY("part-012.lua", 68317, 68852, 0, "NA-split/common/part-012.lua:2220"))

cmd.add({"unautoflashbackalt", "unafba", "undeathbackalt"}, {"unautoflashbackalt", "Disables auto flashback alt"}, function()
	DebugNotif("Auto flashback alt disabled", 2)
	NAlib.disconnect("fba_ca")
	NAStuff.fba_on = false
	NAStuff.fba_done = 0
end)

cmd.add({"tospawn", "ts"}, {"tospawn (ts)", "Teleports you to a SpawnLocation"}, __NA_SPLIT_LAZY("part-012.lua", 69198, 70002, 0, "NA-split/common/part-012.lua:2246"))

NAStuff.hamsterState = NAStuff.hamsterState or { active = false }

NAmanage.HamsterCleanup = NAmanage.HamsterCleanup or __NA_SPLIT_LAZY("part-012.lua", 70130, 72404, 0, "NA-split/common/part-012.lua:2273")

cmd.add({"hamster"}, {"hamster <number>", "Hamster ball"}, __NA_SPLIT_LAZY("part-012.lua", 72468, 75784, 0, "NA-split/common/part-012.lua:2370"), true)

cmd.add({"unhamster"}, {"unhamster", "Disable hamster ball"}, function()
	if not NAStuff.hamsterState.active and not NAlib.isConnected("hamster_render") then
		return DebugNotif("Hamster is already disabled")
	end

	NAmanage.HamsterCleanup()
end, true)

NAStuff.antiAFKStored = NAStuff.antiAFKStored or {}
NAStuff.antiAFKVIM = NAStuff.antiAFKVIM or nil

cmd.add({"antiafk","noafk"},{"antiafk (noafk)","Prevents you from being kicked for being AFK"},__NA_SPLIT_LAZY("part-012.lua", 76256, 77258, 0, "NA-split/common/part-012.lua:2500"))

cmd.add({"unantiafk","unnoafk"},{"unantiafk (unnoafk)","Allows you to be kicked for being AFK"},__NA_SPLIT_LAZY("part-012.lua", 77360, 78180, 0, "NA-split/common/part-012.lua:2537"))

NAStuff.tpUI = nil
NAStuff.tpTools = {}

NAmanage._raycastFilterType = NAmanage._raycastFilterType or function(params)
	if not params then
		return
	end
	const ok = pcall(function()
		params.FilterType = Enum.RaycastFilterType.Blacklist
	end)
	if not ok then
		pcall(function()
			params.FilterType = Enum.RaycastFilterType.Exclude
		end)
	end
end

NAmanage._raycastFilterList = NAmanage._raycastFilterList or function(excludeList)
	const filter = {}
	const function add(item)
		if typeof(item) == "Instance" then
			Insert(filter, item)
		elseif type(item) == "table" then
			for _, child in item do
				add(child)
			end
		end
	end
	add(excludeList)
	return filter
end

NAmanage._raycastIsExcluded = NAmanage._raycastIsExcluded or function(inst, excludeList)
	if not (inst and typeof(inst) == "Instance") then
		return false
	end
	const function check(item)
		if typeof(item) == "Instance" then
			return inst == item or inst:IsDescendantOf(item)
		elseif type(item) == "table" then
			for _, child in item do
				if check(child) then
					return true
				end
			end
		end
		return false
	end
	return check(excludeList)
end

NAmanage.GetMouseWorldCFrame = NAmanage.GetMouseWorldCFrame or function(mouse, excludeList, maxDistance)
	if not mouse then
		return nil, nil
	end

	local ok, hit = pcall(function()
		return mouse.Hit
	end)
	if ok and typeof(hit) == "CFrame" then
		return hit, nil
	end
	return nil, nil
end

NAmanage.GetMouseTargetPart = NAmanage.GetMouseTargetPart or function(mouse, excludeList, maxDistance)
	if not mouse then
		return nil, nil
	end

	local ok, target = pcall(function()
		return mouse.Target
	end)
	if ok and target and target:IsA("BasePart") and not NAmanage._raycastIsExcluded(target, excludeList) then
		return target, nil
	end
	return nil, nil
end

NAmanage.ResolveHumanoidModelFromPart = NAmanage.ResolveHumanoidModelFromPart or function(part)
	const RawWorkspace = __lt.gs("Workspace")
	local current = part
	while current and current ~= RawWorkspace do
		if current:IsA("Model") then
			const humanoid = current:FindFirstChildOfClass("Humanoid")
			if humanoid then
				return current, humanoid
			end
		end
		current = current.Parent
	end
	return nil, nil
end

NAmanage._tpTargetFromMouse=function(mouse, char)
	if not mouse then
		return nil
	end

	const hit = NAmanage.GetMouseWorldCFrame(mouse, char and { char } or nil, 1024)
	return hit
end

NAmanage.safePivotModel = __NA_SPLIT_LAZY("part-012.lua", 80702, 81951, 0, "NA-split/common/part-012.lua:2680")

NAmanage.clearAllTP = function()
	if NAStuff.tpUI then
		NAStuff.tpUI:Destroy()
		NAStuff.tpUI = nil
	end
	for _, t in NAStuff.tpTools do
		t:Destroy()
	end
	NAStuff.tpTools = {}
	NAlib.disconnect("tp_down")
	NAlib.disconnect("tp_up")
end

NAmanage.makeClickTweenUI = __NA_SPLIT_LAZY("part-012.lua", 82237, 86511, 0, "NA-split/common/part-012.lua:2744")

NAmanage.makeClickTweenTools = __NA_SPLIT_LAZY("part-012.lua", 86547, 88977, 0, "NA-split/common/part-012.lua:2877")

cmd.add({"tptool","clicktptool"},{"tptool [ui|tools]","Create click/tween teleport buttons or backpack tools"},function(mode)
	NAmanage.RunPicker({
		Title = "Choose Teleport Mode",
		Description = "Would you like to use on-screen buttons, or equipable Tools in your Backpack?",
		Buttons = {
			{Text="UI Buttons",Value="ui",Callback=NAmanage.makeClickTweenUI},
			{Text="Backpack Tools",Value="tools",Callback=NAmanage.makeClickTweenTools}
		}
	}, mode)
end)

cmd.add({"unclicktptool","untptool"},{"unclicktptool","Remove teleport buttons or tools"},function()
	NAmanage.clearAllTP()
end)

if IsOnPC then
	cmd.add({"clickteleport","clicktp"},{"clickteleport","Bind-only click teleport (hold bind + left click)"},function()
		DoNotif("Go to Settings > Command Keybinds and bind clickteleport (or clicktp), then hold that bind and left click.", 4, "Click Teleport")
	end)

	cmd.add({"clickdelete","clickdel"},{"clickdelete","Bind-only click delete (hold bind + left click)"},function()
		DoNotif("Go to Settings > Command Keybinds and bind clickdelete (or clickdel), then hold that bind and left click.", 4, "Click Delete")
	end)
end

cmd.add({"thru"},{"thru <distance>","Move forward by distance"},__NA_SPLIT_LAZY("part-012.lua", 90206, 91979, 0, "NA-split/common/part-012.lua:2978"))

cmd.add({"olddex"},{"olddex","Using this you can see the parts / guis / scripts etc with this. A really good and helpful script."},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/DexByMoonMobile")
end)

cmd.add({"dex"},{"dex","Better version of dex"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/DexPlusBackup.luau")
end)

cmd.add({"minimap"},{"minimap","just a minimap lol"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/minimap.luau")
end)

cmd.add({"animationplayer","animplayer", "aplayer","animp"},{"animationplayer","dropdown menu with all the animations the game has to be played"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/AnimPlayer.luau");
end)

cmd.add({"decompiler"},{"decompiler","Choose lua.expert or Luacid to decompile LocalScript/ModuleScript bytecode"},__NA_SPLIT_LAZY("part-012.lua", 92919, 96251, 0, "NA-split/common/part-012.lua:3043"))

cmd.add({"getidfromusername","gidu"},{"getidfromusername (gidu)","Copy a user's UserId by Username"}, function(thingy)
	local idd, label = NAmanage.NAClientResolveUserId(thingy)
	if not idd then return DoNotif("err: unable to resolve user") end
	if not setclipboard then return DoNotif("no setclipboard") end
	setclipboard(tostring(idd))
	DebugNotif("Copied "..tostring(label or thingy).."'s UserId: "..tostring(idd))
end,true)

cmd.add({"getuserfromid","guid"},{"getuserfromid (guid)","Copy a user's Username by ID"}, function(thingy)
	local s,naem=NACaller(function()
		return __lt.cm("Players", "GetNameFromUserIdAsync", thingy)
	end)

	if not s then return DoNotif("err: "..tostring(naem)) end

	if not setclipboard then return DoNotif("no setclipboard") end
	setclipboard(tostring(naem))

	DebugNotif("Copied "..tostring(naem).."'s Username with ID of "..tostring(thingy))
end,true)

cmd.add({"ownerid"},{"ownerid","masks you as the game owner's ID and Username"},__NA_SPLIT_LAZY("part-012.lua", 97247, 98122, 0, "NA-split/common/part-012.lua:3170"))

cmd.add({"userid"},{"userid <id>","changes your UserId to any ID you enter"},__NA_SPLIT_LAZY("part-012.lua", 98205, 99273, 0, "NA-split/common/part-012.lua:3188"))

cmd.add({"username","name"},{"username <name>","changes your Username to any name you enter"},function(...)
	const arg = ({...})[1]
	if not arg or arg == "" then
		return DebugNotif("missing argument",3)
	end
	opt.hiddenprop(LocalPlayer, "Name", arg)
end)

NAmanage.ClientIdSpoofEnsureHook = __NA_SPLIT_LAZY("part-012.lua", 99579, 100866, 0, "NA-split/common/part-012.lua:3239")

NAmanage.ClientIdSpoofDisable = __NA_SPLIT_LAZY("part-012.lua", 100903, 101900, 0, "NA-split/common/part-012.lua:3277")

cmd.add({"spoofclientid","spoofclid"}, {"spoofclientid <value> (spoofclid)", "Spoofs GetClientId() to the value you provide"}, function(value)
	const spoofValue = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if spoofValue == "" then
		DoNotif("Usage: spoofclientid <value>", 2, "ClientID")
		return
	end
	local ok, err = NAmanage.ClientIdSpoofEnsureHook()
	if not ok then
		DoNotif("Failed to spoof ClientID: "..tostring(err), 3, "ClientID")
		return
	end
	NAStuff.ClientIdSpoofValue = spoofValue
	NAStuff.ClientIdSpoofEnabled = true
	DoNotif("ClientID spoofed.", 2, "ClientID")
end, true)

cmd.add({"unspoofclientid","unspoofclid"}, {"unspoofclientid (unspoofclid)", "Restores normal GetClientId() behavior"}, function()
	if NAStuff.ClientIdSpoofEnabled ~= true and NAStuff.ClientIdSpoofHooked ~= true then
		DoNotif("ClientID spoof is not enabled.", 2, "ClientID")
		return
	end
	local ok, err = NAmanage.ClientIdSpoofDisable()
	if ok then
		DoNotif("ClientID spoof disabled.", 2, "ClientID")
	else
		DoNotif("ClientID spoof flag disabled, but restore may be incomplete: "..tostring(err), 3, "ClientID")
	end
end)

cmd.add({"synapsedex","sdex"},{"synapsedex (sdex)","Loads SynapseX's dex explorer"},__NA_SPLIT_LAZY("part-012.lua", 103147, 104507, 0, "NA-split/common/part-012.lua:3337"))

cmd.add({"antifling"},{"antifling","makes other players non-collidable with you"},__NA_SPLIT_LAZY("part-012.lua", 104595, 108099, 0, "NA-split/common/part-012.lua:3397"))

cmd.add({"unantifling"},{"unantifling","restores collision for other players"},__NA_SPLIT_LAZY("part-012.lua", 108184, 108853, 0, "NA-split/common/part-012.lua:3554"))

cmd.add({"antiflingparts","antiunanchoredfling","afparts"},{"antiflingparts [linearVelocity] [angularVelocity]","Disables collision on nearby unanchored non-player parts above the velocity threshold"},__NA_SPLIT_LAZY("part-012.lua", 109060, 115532, 0, "NA-split/common/part-012.lua:3591"))

cmd.add({"unantiflingparts","unantiunanchoredfling","unafparts"},{"unantiflingparts","Restores collision for unanchored parts changed by antiflingparts"},__NA_SPLIT_LAZY("part-012.lua", 115692, 116582, 0, "NA-split/common/part-012.lua:3822"))

cmd.add({"gravitygun"},{"gravitygun","Probably the best gravity gun script thats fe"},function()
	Wait();
	DoNotif("Wait a few seconds for it to load",2.5)
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/Nameless-Admin/-/raw/main/gravity%20gun")
end)

originalIO.setWorkspaceLocked=__NA_SPLIT_LAZY("part-012.lua", 116880, 117411, 0, "NA-split/common/part-012.lua:3868")

cmd.add({"lockws","lockworkspace"},{"lockws (lockworkspace)","Locks the whole workspace"},function()
	originalIO.setWorkspaceLocked(true)
end)

cmd.add({"unlockws","unlockworkspace"},{"unlockws (unlockworkspace)","Unlocks everything in Workspace"},function()
	originalIO.setWorkspaceLocked(false)
end)

vspeedBTN = nil

cmd.add({"vehiclespeed", "vspeed"}, {"vehiclespeed <amount> (vspeed)", "Change the vehicle speed"}, __NA_SPLIT_LAZY("part-012.lua", 117846, 124728, 0, "NA-split/common/part-012.lua:3913"), true)

cmd.add({"unvehiclespeed", "unvspeed"}, {"unvehiclespeed (unvspeed)", "Stops the vehiclespeed command"}, __NA_SPLIT_LAZY("part-012.lua", 124845, 125748, 0, "NA-split/common/part-012.lua:4131"))

active=false
players=Services.Players
camera=Services.Workspace.CurrentCamera

uis=Services.UserInputService

active=false
function UpdateAutoRotate(BOOL)
	humanoid.AutoRotate=BOOL
end

GameSettings = UserSettings():GetService("UserGameSettings")

OriginalRotationType = nil
ShiftLockEnabled = false

function EnableShiftLock()
	if ShiftLockEnabled then return end

	local success, currentRotation = NACaller(function()
		return GameSettings.RotationType
	end)

	if success then
		OriginalRotationType = currentRotation
	end

	NAlib.connect("shiftlock_loop", Services.RunService.RenderStepped:Connect(function()
		NACaller(function()
			GameSettings.RotationType = Enum.RotationType.CameraRelative
		end)
	end))

	ShiftLockEnabled = true
	DebugNotif("ShiftLock Enabled", 2)
end

function DisableShiftLock()
	if not ShiftLockEnabled then return end

	NAlib.disconnect("shiftlock_loop")

	NACaller(function()
		GameSettings.RotationType = OriginalRotationType or Enum.RotationType.MovementRelative
	end)

	ShiftLockEnabled = false
	DebugNotif("ShiftLock Disabled", 2)
end

cmd.add({"shiftlock","sl"}, {"shiftlock (sl)", "Toggles shiftlock"}, function()
	if IsOnMobile then
		NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/shiftlock")
	else
		EnableShiftLock()
	end
end)

cmd.add({"unshiftlock","unsl"}, {"unshiftlock (unsl)", "Disables shiftlock"}, function()
	if IsOnPC then
		DisableShiftLock()
	end
end)

-- if you're reading this use the command 'cmdloop enable' to enable the command loop
-- example 'cmdloop enable shiftlock hidden' (hides notification to display) or set hidden to just anything as long as argument 2 is not empty 💀

cmd.add({"enable"}, {"enable", "Enables a specific CoreGui"}, __NA_SPLIT_LAZY("part-012.lua", 127547, 128963, 0, "NA-split/common/part-012.lua:4236"), true)

cmd.add({"disable"}, {"disable", "Disables a specific CoreGui"}, __NA_SPLIT_LAZY("part-012.lua", 129040, 130488, 0, "NA-split/common/part-012.lua:4294"),true)

cmd.add({"reverb","reverbcontrol"},{"reverb (reverbcontrol)","Manage sound reverb settings"},__NA_SPLIT_LAZY("part-012.lua", 130592, 131289, 0, "NA-split/common/part-012.lua:4352"))

NAStuff.forceReverbState = NAStuff.forceReverbState or { enabled = false, target = nil }

originalIO.stopForceReverb=function()
	NAStuff.forceReverbState.enabled = false
	NAStuff.forceReverbState.target = nil
	NAlib.disconnect("forcereverb_main")
	NAlib.disconnect("forcereverb_prop")
end

originalIO.ensureForceReverb=function()
	if not NAStuff.forceReverbState.enabled or not NAStuff.forceReverbState.target then return end
	const ss = SafeGetService("SoundService")
	if not ss then return end
	if ss.AmbientReverb ~= NAStuff.forceReverbState.target then
		pcall(function() ss.AmbientReverb = NAStuff.forceReverbState.target end)
	end
end

originalIO.bindForceReverbWatcher=function()
	NAlib.disconnect("forcereverb_prop")
	const ss = SafeGetService("SoundService")
	if ss then
		NAlib.connect("forcereverb_prop", __lt.cm("SoundService", "GetPropertyChangedSignal", "AmbientReverb"):Connect(originalIO.ensureForceReverb))
	end
end

originalIO.startForceReverb=__NA_SPLIT_LAZY("part-012.lua", 132283, 132877, 0, "NA-split/common/part-012.lua:4411")

cmd.add({"forcereverb","freverb"},{"forcereverb","Lock ambient reverb and auto-restore if changed"},__NA_SPLIT_LAZY("part-012.lua", 132982, 133611, 0, "NA-split/common/part-012.lua:4429"))

cmd.add({"unforcereverb","ufreverb","ufr","stopforcereverb"},{"unforcereverb (ufreverb, ufr)","Stop forcing ambient reverb"},function()
	if NAStuff.forceReverbState.enabled then
		originalIO.stopForceReverb()
		DoNotif("Reverb force disabled", 2)
	else
		DoNotif("Reverb force is already off", 2)
	end
end)

NAStuff.forceCamState = NAStuff.forceCamState or { enabled = false, target = nil }

originalIO.stopForceCam=function()
	NAStuff.forceCamState.enabled = false
	NAStuff.forceCamState.target = nil
	NAlib.disconnect("forcecam_main")
	NAlib.disconnect("forcecam_camprop")
end

originalIO.ensureForceCam=function()
	if not NAStuff.forceCamState.enabled or not NAStuff.forceCamState.target then return end
	const cam = Services.Workspace.CurrentCamera
	if not cam then return end
	if cam.CameraType ~= NAStuff.forceCamState.target then
		pcall(function() cam.CameraType = NAStuff.forceCamState.target end)
	end
end

originalIO.bindForceCamPropWatcher=function()
	NAlib.disconnect("forcecam_camprop")
	const cam = Services.Workspace.CurrentCamera
	if cam then
		NAlib.connect("forcecam_camprop", cam:GetPropertyChangedSignal("CameraType"):Connect(originalIO.ensureForceCam))
	end
end

originalIO.startForceCam=__NA_SPLIT_LAZY("part-012.lua", 134862, 135437, 0, "NA-split/common/part-012.lua:4496")

cmd.add({"cam","camera","cameratype"},{"cam (camera, cameratype)","Manage camera type settings"},__NA_SPLIT_LAZY("part-012.lua", 135539, 136239, 0, "NA-split/common/part-012.lua:4514"))

cmd.add({"forcecam"},{"forcecam","Lock camera type and auto-restore if changed"},__NA_SPLIT_LAZY("part-012.lua", 136326, 136952, 0, "NA-split/common/part-012.lua:4547"))

cmd.add({"unforcecam","ufcam","ufc","stopforcecam"},{"unforcecam (ufcam, ufc)","Stop forcing camera type"},function()
	if NAStuff.forceCamState.enabled then
		originalIO.stopForceCam()
		DoNotif("Camera force disabled", 2)
	else
		DoNotif("Camera force is already off", 2)
	end
end)

alignmentButtonsGui = nil

cmd.add({"alignmentkeys","alignkeys","ak"},{"alignmentkeys","Enable alignment keys"}, __NA_SPLIT_LAZY("part-012.lua", 137366, 139789, 0, "NA-split/common/part-012.lua:4590"))

cmd.add({"disablealignmentkeys","disablealignkeys","dak"},{"disablealignmentkeys","Disable alignment keys"}, function()
	NAlib.disconnect("align_input")
	if IsOnMobile and alignmentButtonsGui then
		NAlib.disconnect("align_mobile_left")
		NAlib.disconnect("align_mobile_right")
		alignmentButtonsGui:Destroy()
		alignmentButtonsGui = nil
		mobileLeftConn = nil
		mobileRightConn = nil
	end
end)

NAmanage.ESP_EnablePlayerMode = __NA_SPLIT_LAZY("part-012.lua", 140235, 141369, 0, "NA-split/common/part-012.lua:4670")

cmd.add({"esp", "espplayers", "playeresp"}, {"esp (espplayers, playeresp)","locate where the players are"}, function()
	NAmanage.ESP_EnablePlayerMode("all", "", false, "players")
end)

cmd.add({"espall", "allesp", "espallplayers"}, {"espall (allesp)","ESP all players and clear team filtering"}, function()
	NAmanage.ESP_EnablePlayerMode("all", "", false, "all players", { forceAll = true })
end)

cmd.add({"espenemies", "espenemy", "espnonteam", "espnonteams", "espnoteam", "espnoteams", "enemyesp", "enemiesesp", "nonteamesp", "noteamesp"}, {"espenemies (espnonteam, espnoteam)","ESP players outside your team; no-team games fall back to all others"}, function()
	NAmanage.ESP_EnablePlayerMode("enemies", "", false, "enemies")
end)

cmd.add({"espallies", "espally", "espteammates", "espteamates", "allyesp", "alliesesp", "teammateesp"}, {"espallies (espteammates)","ESP players on your current team"}, function()
	NAmanage.ESP_EnablePlayerMode("allies", "", false, "allies")
end)

cmd.add({"espteam", "teamesp", "espteamname", "espbyteam", "locateteam"}, {"espteam <team prefix>","ESP players in a specific team; no args = current team/allies"}, function(...)
	const args = {...}
	const teamPrefix = NAgui.trimText and NAgui.trimText(Concat(args, " ")) or (Concat(args, " "):match("^%s*(.-)%s*$") or "")
	if teamPrefix == "" then
		NAmanage.ESP_EnablePlayerMode("allies", "", false, "current team")
	else
		NAmanage.ESP_EnablePlayerMode("teamname", teamPrefix, false, "team "..teamPrefix)
	end
end, true)

cmd.add({"chams"}, {"chams","ESP but without the text :shock:"}, function()
	NAmanage.ESP_EnablePlayerMode("all", "", true, "players")
end)

cmd.add({"chamsenemies", "chamsenemy", "chamsnonteam", "enemychams", "nonteamchams"}, {"chamsenemies (chamsnonteam)","Chams players outside your team"}, function()
	NAmanage.ESP_EnablePlayerMode("enemies", "", true, "enemies")
end)

cmd.add({"chamsallies", "chamsally", "chamsteammates", "allychams", "teammatechams"}, {"chamsallies (chamsteammates)","Chams players on your current team"}, function()
	NAmanage.ESP_EnablePlayerMode("allies", "", true, "allies")
end)

cmd.add({"chamsteam", "teamchams", "chamsteamname", "chamsbyteam"}, {"chamsteam <team prefix>","Chams players in a specific team; no args = current team/allies"}, function(...)
	const args = {...}
	const teamPrefix = NAgui.trimText and NAgui.trimText(Concat(args, " ")) or (Concat(args, " "):match("^%s*(.-)%s*$") or "")
	if teamPrefix == "" then
		NAmanage.ESP_EnablePlayerMode("allies", "", true, "current team")
	else
		NAmanage.ESP_EnablePlayerMode("teamname", teamPrefix, true, "team "..teamPrefix)
	end
end, true)

NAStuff.LocatedNPCs = type(NAStuff.LocatedNPCs) == "table" and NAStuff.LocatedNPCs or {}

NAmanage.HasLocatedNPCs = function()
	for npc in NAStuff.LocatedNPCs do
		if typeof(npc) == "Instance" and npc:IsA("Model") and npc.Parent then
			return true
		end
		NAStuff.LocatedNPCs[npc] = nil
	end
	return false
end

cmd.add({"locate"}, {"locate <player|npc:filter> ... (optional)", "Locate specific players or NPCs"}, __NA_SPLIT_LAZY("part-012.lua", 144486, 146429, 0, "NA-split/common/part-012.lua:4768"), true, {argumentHint="Examples: player, me, nearest, npc:name, npcs"})
NAStuff.NPC_SCAN_KEY = NAStuff.NPC_SCAN_KEY or "npc_esp_scan"
NAStuff.npcESPList = NAStuff.npcESPList or _na_env.npcESPList
if not NAStuff.npcESPList then
	NAStuff.npcESPList = {}
else
	if getmetatable(NAStuff.npcESPList) then
		setmetatable(NAStuff.npcESPList, nil)
	end
end
_na_env.npcESPList = NAStuff.npcESPList
NAStuff.npcCandidates = NAStuff.npcCandidates or {}
if getmetatable(NAStuff.npcCandidates) then
	setmetatable(NAStuff.npcCandidates, nil)
end

NAmanage.ClearNpcTables = function()
	for inst in NAStuff.npcCandidates do
		NAStuff.npcCandidates[inst] = nil
	end
	for inst in NAStuff.npcESPList do
		NAStuff.npcESPList[inst] = nil
		NAmanage.ESP_Disconnect(inst)
	end
end

NAmanage.AddNpcCandidate = function(inst)
	if inst and inst:IsA("Model") and CheckIfNPC(inst) then
		NAStuff.npcCandidates[inst] = true
	end
end

NAmanage.RemoveNpcCandidate = function(inst)
	if not inst then
		return
	end
	if inst:IsA("Model") then
		NAStuff.npcCandidates[inst] = nil
	end
	if NAStuff.npcESPList[inst] then
		NAStuff.npcESPList[inst] = nil
		NAmanage.ESP_Disconnect(inst)
	end
end

NAmanage.SeedNpcCandidates = function()
	NAStuff.npcCandidates = {}
	for _, inst in NAmanage.QueryDescendants(Services.Workspace, "Model") do
		NAmanage.AddNpcCandidate(inst)
	end
end

NAStuff.NPC_ESP_Filter = tostring(NAStuff.NPC_ESP_Filter or "")

NAmanage.ResolveNPCESPFilter = function(pool, speaker, raw)
	raw = Lower(NAmanage.NPCArgTrim(raw))
	const parsed = NAmanage.ParseNPCPlayerArg(raw)
	if parsed ~= nil then
		raw = parsed
	end
	const tokens = NAmanage.NPCArgSplit(raw)
	if #tokens == 0 then
		return pool
	end
	const out = {}
	const seen = {}
	for _, token in tokens do
		for _, npc in NAmanage.NPCArgFilter(pool, speaker, token) do
			if not seen[npc] then
				seen[npc] = true
				Insert(out, npc)
			end
		end
	end
	return out
end

NAmanage.ESP_EnableNPCMode = __NA_SPLIT_LAZY("part-012.lua", 148441, 151243, 0, "NA-split/common/part-012.lua:4910")

cmd.add({"npcesp","espnpc"},{"npcesp [npc:name|filter] (espnpc)","Locate NPCs with highlights and labels"},function(...)
	NAmanage.ESP_EnableNPCMode(false, ...)
end, true)

cmd.add({"npcchams","chamsnpc"},{"npcchams [npc:name|filter] (chamsnpc)","Highlight NPCs without labels; independent of player chams"},function(...)
	NAmanage.ESP_EnableNPCMode(true, ...)
end, true)

cmd.add({"unnpcesp","unespnpc","unnpcchams","unchamsnpc"},{"unnpcesp (unnpcchams)","Disable NPC ESP or NPC Chams without changing player ESP"},function()
	NPCESPenabled = false
	NAStuff.NPC_ESP_Chams = false
	NAmanage.ESP_RecomputeEnabled()
	if NAlib.isConnected(NAStuff.NPC_SCAN_KEY) then
		NAlib.disconnect(NAStuff.NPC_SCAN_KEY)
	end
	NAmanage.ClearNpcTables()
	NAStuff.npcESPList = {}
	_na_env.npcESPList = NAStuff.npcESPList
	NAStuff.npcCandidates = {}
	NAStuff.NPC_ESP_Filter = ""
	if not (ESPPlayersEnabled or chamsEnabled or NPCESPenabled) then
		NAmanage.ESP_StopGlobal()
	end
end)

cmd.add({"unesp","unchams","unespteam","unespenemies","unespallies","unespplayers","unchamsteam","unchamsenemies","unchamsallies"},{"unesp (unchams)","Disables esp/chams"},function()
	NAStuff.ESP_PlayerTargetMode = "all"
	NAStuff.ESP_TargetTeam = ""
	ESPPlayersEnabled = false
	NAmanage.ESP_RecomputeEnabled()
	chamsEnabled = false
	NAmanage.ESP_ClearPlayerLabelOverrides()
	ESPAutoTrackAll = false
	NAmanage.ESP_ClearPlayers()
	if not (NPCESPenabled or chamsEnabled) then
		NAmanage.ESP_StopGlobal()
	end
end)

cmd.add({"unlocate"},{"unlocate <player|npc:filter> ..."},__NA_SPLIT_LAZY("part-012.lua", 152821, 154463, 0, "NA-split/common/part-012.lua:5044"), true, {argumentHint="Examples: player, npc:name, npcs"})
cmd.add({"vehiclenoclip", "vnoclip"}, {"vehiclenoclip (vnoclip)", "Disables vehicle collision"}, function()
	VVVVVVVVVVVCARRR = {}

	const hum = getHum()
	if not hum then return DoNotif("no humanoid found",2) end
	const seat = hum and hum.SeatPart

	local model = seat.Parent
	while model and not model:IsA("Model") do
		model = model.Parent
	end

	Wait(0.1)
	cmd.run({"noclip"})

	for _, pp in NAmanage.QueryDescendants(model, "BasePart") do
		if pp.CanCollide then
			Insert(VVVVVVVVVVVCARRR, pp)
			pp.CanCollide = false
		end
	end
end)

cmd.add({"vehicleclip", "vclip", "unvnoclip", "unvehiclenoclip"}, {"vehicleclip (vclip, unvnoclip, unvehiclenoclip)", "Enables vehicle collision"}, function()
	cmd.run({"clip"})

	for _, pppp in VVVVVVVVVVVCARRR do
		if pppp and pppp:IsA("BasePart") then
			pppp.CanCollide = true
		end
	end

	VVVVVVVVVVVCARRR = {}
end)

cmd.add({"handlekill", "hkill"}, {"handlekill <player|npc:filter> (hkill)", "Kills a player or NPC using a tool that deals damage on touch"}, __NA_SPLIT_LAZY("part-012.lua", 155564, 158013, 0, "NA-split/common/part-012.lua:5138"), true, {argumentHint="Examples: player, me, nearest, npc:name, npcs"})

cmd.add({"creep"}, {"creep <player|npc:filter>", "Teleports from a player or NPC behind them and under the floor to the top"}, __NA_SPLIT_LAZY("part-012.lua", 158216, 159680, 0, "NA-split/common/part-012.lua:5222"), true)

cmd.add({"netless","net"},{"netless (net)","Executes netless which makes scripts more stable"},__NA_SPLIT_LAZY("part-012.lua", 159787, 160310, 0, "NA-split/common/part-012.lua:5282"))

cmd.add({"reset","die"},{"reset (die)","Makes your health be 0"},function()
	getHum():ChangeState(Enum.HumanoidStateType.Dead)
	getHum().Health=0
end)

cmd.add({"gethealth","currenthealth","hp"},{"gethealth","Shows your current health"},__NA_SPLIT_LAZY("part-012.lua", 160558, 161163, 0, "NA-split/common/part-012.lua:5308"))

NAStuff.AntiBreakEnabled = NAStuff.AntiBreakEnabled or false
NAStuff.AntiBreakSignals = NAStuff.AntiBreakSignals or {}
NAStuff.AntiBreakNoHook = NAStuff.AntiBreakNoHook or false
NAStuff.AntiBreakChar = NAStuff.AntiBreakChar or nil
NAStuff.AntiBreakHum = NAStuff.AntiBreakHum or nil

NAmanage.AntiBreakClearSignals = function(hum)
	const sigs = NAStuff.AntiBreakSignals
	if type(sigs) ~= "table" then
		NAStuff.AntiBreakSignals = {}
		return
	end
	const function clearOne(h)
		const arr = sigs[h]
		if arr then
			for _, c in arr do
				pcall(function()
					if c and type(c.Disconnect) == "function" then
						c:Disconnect()
					end
				end)
			end
			sigs[h] = nil
		end
	end
	if hum then
		clearOne(hum)
		return
	end
	for h in sigs do
		clearOne(h)
	end
end

NAmanage.AntiBreakRefreshCache = function(char, hum)
	const plr = Services.Players.LocalPlayer
	const c = char or (plr and plr.Character) or getChar()
	const h = hum or (c and (c:FindFirstChildOfClass("Humanoid") or c:FindFirstChildOfClass("AnimationController"))) or nil
	NAStuff.AntiBreakChar = c
	NAStuff.AntiBreakHum = h
	return c, h
end

NAmanage.AntiBreakPulse = __NA_SPLIT_LAZY("part-012.lua", 162345, 162913, 0, "NA-split/common/part-012.lua:5372")

NAmanage.AntiBreakWire = __NA_SPLIT_LAZY("part-012.lua", 162943, 163941, 0, "NA-split/common/part-012.lua:5394")

NAmanage.AntiBreakApply = __NA_SPLIT_LAZY("part-012.lua", 163972, 164496, 0, "NA-split/common/part-012.lua:5433")

NAmanage.AntiBreakRestore = __NA_SPLIT_LAZY("part-012.lua", 164529, 165097, 0, "NA-split/common/part-012.lua:5450")

NAmanage.AntiBreakRestoreAll = function()
	const st = shared.__antibreakjoints
	const list = {}
	if st and st.saved then
		for hum in st.saved do
			Insert(list, hum)
		end
	end
	local n = 0
	for _, hum in list do
		n += NAmanage.AntiBreakRestore(hum)
	end
	NAmanage.AntiBreakClearSignals()
	return n
end

NAmanage.AntiBreakHook = __NA_SPLIT_LAZY("part-012.lua", 165449, 167127, 0, "NA-split/common/part-012.lua:5482")

NAmanage.AntiBreakStartWatch = function()
	NAlib.disconnect("antibreak_step")
	NAlib.disconnect("antibreak_loops")
	NAlib.connect("antibreak_loops", Services.RunService.PreSimulation:Connect(function()
		if not NAStuff.AntiBreakEnabled then return end
		local h = NAStuff.AntiBreakHum
		if not h or h.Parent == nil then
			local _, refreshedHum = NAmanage.AntiBreakRefreshCache()
			h = refreshedHum
		end
		if h then
			NAmanage.AntiBreakApply(h)
		end
	end))
end

cmd.add({"antibreakjoints","antibjoints","nobreakjoints"},{"antibreakjoints","Prevents local character joints from breaking when possible"},__NA_SPLIT_LAZY("part-012.lua", 167754, 168515, 0, "NA-split/common/part-012.lua:5546"))

cmd.add({"unantibreakjoints","unantibjoints","breakjointsallowed"},{"unantibreakjoints","Disables AntiBreakJoints"},function()
	NAStuff.AntiBreakEnabled = false
	NAlib.disconnect("antibreak_step")
	NAlib.disconnect("antibreak_loops")
	NAlib.disconnect("antibreak_char")
	NAStuff.AntiBreakChar = nil
	NAStuff.AntiBreakHum = nil
	const n = NAmanage.AntiBreakRestoreAll()
	DebugNotif("AntiBreakJoints disabled ("..tostring(n).." humanoids restored)", 2)
end)

cmd.add({"breakjoints","bjoints"},{"breakjoints","Break your character joints and die"},__NA_SPLIT_LAZY("part-012.lua", 169077, 169661, 0, "NA-split/common/part-012.lua:5579"))


-- ts got patched gg
NAStuff.desyncOn = NAStuff.desyncOn or false
NAStuff.raknetDesyncOn = NAStuff.raknetDesyncOn or false

--[[
cmd.addPatched({"desync", "ngrep"},{"desync (ngrep)","Toggle NextGenReplicator desync / sync (run again to disable)"},function()
	if type(setfflag) ~= "function" then
		DoNotif("Your executor does not support setfflag. Cannot toggle desync", 3)
		return
	end

	if not NAStuff.desyncOn then
		ok, err = pcall(function()
			setfflag("NextGenReplicatorEnabledWrite4", "false")
			setfflag("NextGenReplicatorEnabledWrite4", "true")
		end)

		if ok then
			NAStuff.desyncOn = true
			DoNotif("NextGenReplicator desync / server authority enabled. Run the command again to disable it", 4)
		else
			DoNotif("Failed to apply NextGenReplicator flags: "..tostring(err), 4)
		end
	else
		ok, err = pcall(function()
			setfflag("NextGenReplicatorEnabledWrite4", "true")
			setfflag("NextGenReplicatorEnabledWrite4", "false")
		end)

		if ok then
			NAStuff.desyncOn = false
			DoNotif("NextGenReplicator sync restored (desync disabled)", 3)
		else
			DoNotif("Failed to restore NextGenReplicator flags: "..tostring(err), 4)
		end
	end
end)
]]

NAStuff.desyncOffsetAnchor = typeof(NAStuff.desyncOffsetAnchor) == "CFrame" and NAStuff.desyncOffsetAnchor or nil
NAStuff.desyncOffsetChar = nil
NAStuff.desyncOffsetCurrent = nil
NAStuff.desyncOffsetKey = "na_desync_offset_loop"
NAStuff.desyncOffsetPostKey = "na_desync_offset_post"
NAStuff.desyncOffsetRenderKey = "na_desync_offset_render"
NAStuff.desyncOffsetBindName = (NAmanage.GetSessionActionName and NAmanage.GetSessionActionName("DesyncOffsetBind")) or "NA_DesyncOffsetBind"
NAStuff.desyncOffsetEps = 0.05
NAStuff.desyncOffsetVisualState = type(NAStuff.desyncOffsetVisualState) == "table" and NAStuff.desyncOffsetVisualState or {}
NAStuff.desyncOffsetVisualState.ovPrefix = "DesyncOffset"

NAmanage.DesyncGetRoot = function()
	local char = getChar and getChar() or nil
	if not char and LocalPlayer then
		char = LocalPlayer.Character
	end
	const root = char and getRoot(char) or nil
	return char, root
end

NAmanage.DesyncReadRootCFrame = function(root)
	if not (root and root.Parent) then
		return nil
	end
	local ok, cf = pcall(function()
		return root.CFrame
	end)
	if ok and typeof(cf) == "CFrame" then
		return cf
	end
	return nil
end

NAmanage.DesyncIsLocalObject = function(obj)
	if typeof(obj) ~= "Instance" then
		return false
	end
	local char = getChar and getChar() or nil
	if not char and LocalPlayer then
		char = LocalPlayer.Character
	end
	return char ~= nil and (obj == char or obj:IsDescendantOf(char))
end

NAmanage.DesyncIsLocalRoot = function(root)
	if typeof(root) ~= "Instance" then
		return false
	end
	local char, liveRoot = NAmanage.DesyncGetRoot()
	if not char then
		return false
	end
	return root == liveRoot or root:IsDescendantOf(char)
end

NAmanage.DesyncNearAnchor = function(cf)
	const anchor = NAStuff.desyncOffsetAnchor
	if typeof(cf) ~= "CFrame" or typeof(anchor) ~= "CFrame" then
		return false
	end
	return (cf.Position - anchor.Position).Magnitude <= (tonumber(NAStuff.desyncOffsetEps) or 0.05)
end

NAmanage.DesyncVisualState = function()
	local st = NAStuff.desyncOffsetVisualState
	if type(st) ~= "table" then
		st = {}
		NAStuff.desyncOffsetVisualState = st
	end
	st.ovPrefix = "DesyncOffset"
	return st
end

NAmanage.DesyncClearVisualizer = function()
	const st = NAmanage.DesyncVisualState and NAmanage.DesyncVisualState() or nil
	if type(st) == "table" and type(NAmanage.ovClr) == "function" then
		pcall(NAmanage.ovClr, st)
		st.UndergroundTransform = nil
		st.ovNextUpd = nil
	end
end

NAmanage.DesyncUpdateVisualizer = __NA_SPLIT_LAZY("part-012.lua", 173427, 174455, 0, "NA-split/common/part-012.lua:5722")

NAmanage.DesyncGetClientCFrame = function(root, fallback)
	if NAStuff.desyncOn and NAmanage.DesyncIsLocalRoot(root) then
		const cf = NAStuff.desyncOffsetCurrent
		if typeof(cf) == "CFrame" then
			return cf
		end
	end
	const cf = NAmanage.DesyncReadRootCFrame(root)
	if typeof(cf) == "CFrame" then
		return cf
	end
	if typeof(fallback) == "CFrame" then
		return fallback
	end
	return nil
end

NAmanage.DesyncSetClientCFrame = __NA_SPLIT_LAZY("part-012.lua", 174904, 175510, 0, "NA-split/common/part-012.lua:5770")

NAmanage.DesyncSetRootCFrame = function(root, cf)
	if not (root and root.Parent and typeof(cf) == "CFrame") then
		return false
	end
	return pcall(function()
		root.CFrame = cf
	end)
end

NAmanage.DesyncOffsetStep = __NA_SPLIT_LAZY("part-012.lua", 175740, 176497, 0, "NA-split/common/part-012.lua:5802")

NAmanage.DesyncOffsetRender = function()
	if not NAStuff.desyncOn then
		return
	end

	local _, root = NAmanage.DesyncGetRoot()
	const cf = NAStuff.desyncOffsetCurrent
	if root and root.Parent and typeof(cf) == "CFrame" then
		NAmanage.DesyncSetRootCFrame(root, cf)
		NAmanage.DesyncUpdateVisualizer(false)
	else
		NAmanage.DesyncClearVisualizer()
	end
end

NAmanage.DesyncBindRender = __NA_SPLIT_LAZY("part-012.lua", 176903, 177641, 0, "NA-split/common/part-012.lua:5851")

NAmanage.DesyncUnbindRender = function()
	NAlib.disconnect(NAStuff.desyncOffsetRenderKey)
	if Services.RunService and Services.RunService.UnbindFromRenderStep then
		pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, NAStuff.desyncOffsetBindName)
	end
end

do
	const oldClientCf = NAmanage.UG_clientCFrame
	if type(oldClientCf) == "function" then
		NAmanage.UG_clientCFrame = function(root, fallback)
			if NAStuff.desyncOn and NAmanage.DesyncIsLocalRoot(root) then
				const cf = NAmanage.DesyncGetClientCFrame(root, fallback)
				if typeof(cf) == "CFrame" then
					return cf
				end
			end
			return oldClientCf(root, fallback)
		end
	end

	const oldSetClient = NAmanage.UG_setClientCFrame
	if type(oldSetClient) == "function" then
		NAmanage.UG_setClientCFrame = function(root, cf)
			if NAStuff.desyncOn and NAmanage.DesyncIsLocalRoot(root) then
				return NAmanage.DesyncSetClientCFrame(root, cf)
			end
			return oldSetClient(root, cf)
		end
	end

	const oldSetRoot = NAmanage.UG_setRootCFrame
	if type(oldSetRoot) == "function" then
		NAmanage.UG_setRootCFrame = function(root, cf)
			if NAStuff.desyncOn and NAmanage.DesyncIsLocalRoot(root) then
				return NAmanage.DesyncSetClientCFrame(root, cf)
			end
			return oldSetRoot(root, cf)
		end
	end

	const oldPivot = NAmanage.safePivotModel
	if type(oldPivot) == "function" then
		NAmanage.safePivotModel = function(model, cf)
			if NAStuff.desyncOn and NAmanage.DesyncIsLocalObject(model) and typeof(cf) == "CFrame" then
				local root = (NAmanage.UG_rootForModel and NAmanage.UG_rootForModel(model)) or nil
				if not root and model:IsA("BasePart") then
					root = model
			elseif not root and model:IsA("Model") then
					root = model.PrimaryPart or getRoot(model)
			end
				if root then
					return NAmanage.DesyncSetClientCFrame(root, cf)
				end
			end
			return oldPivot(model, cf)
		end
	end
end

NAmanage.SetOffsetDesync = __NA_SPLIT_LAZY("part-012.lua", 179616, 181531, 0, "NA-split/common/part-012.lua:5935")

cmd.add({"desync", "ngrep"},{"desync (ngrep)","Toggle offset desync / sync (run again to disable)"},function()
	NAmanage.SetOffsetDesync(not NAStuff.desyncOn)
end)

cmd.add({"undesync", "undg", "syncdesync"},{"undesync (undg,syncdesync)","Disable offset desync"},function()
	NAmanage.SetOffsetDesync(false)
end)

NAmanage.getRaknet = function()
	local rk
	if type(_na_boot) == "table" and type(_na_boot.hostEnv) == "table" then
		rk = rawget(_na_boot.hostEnv, "raknet")
	end
	if rk == nil then
		pcall(function()
			rk = raknet
		end)
	end
	return rk
end
