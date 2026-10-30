NAmanage.WaitAvatarAppearance = function(player, char)
	const deadline = os.clock() + 6
	while player.Character == char and os.clock() < deadline do
		local loaded = true
		pcall(function() loaded = player:HasAppearanceLoaded() end)
		if loaded then break end
		task.wait(0.1)
	end
end

NAmanage.NewAvatarPicker = function()
	const E = { bags = {}, jobs = {}, cache = {}, cards = {}, page = 1, req = 0, draw = 0, dead = false }
	E.valid = function(id)
		id = tonumber(id)
		return id and id > 0 and id <= 9007199254740991 and id % 1 == 0 and id or nil
	end
	E.item = function(v)
		if type(v) ~= "table" then return nil end
		const id = E.valid(v.Id or v.id)
		if not id then return nil end
		return { id = id, name = tostring(v.Name or v.name or ("Item "..id)):sub(1, 100) }
	end
	E.on = function(group, signal, fn)
		const conn = signal:Connect(fn)
		E.bags[group] = E.bags[group] or {}
		table.insert(E.bags[group], conn)
		return conn
	end
	E.clean = function(group)
		const list = E.bags[group]
		E.bags[group] = nil
		for _, conn in list or {} do pcall(function() conn:Disconnect() end) end
	end
	E.cancel = function(key)
		const thread = E.jobs[key]
		E.jobs[key] = nil
		if type(thread) == "thread" and thread ~= coroutine.running() and coroutine.status(thread) ~= "dead" then pcall(task.cancel, thread) end
	end
	E.msg = function(value)
		if E.status and E.status.Parent then E.status.Text = tostring(value) end
		E.lastMsg = tostring(value)
	end
	E.run = function(key, fn)
		E.cancel(key)
		local thread
		thread = task.defer(function()
			const ok, err = pcall(fn)
			if E.jobs[key] == thread then E.jobs[key] = nil end
			if not ok and not E.dead then
				if key == "Query" then E.busy = false E.cancel("Timeout") end
				E.msg(tostring(err))
			end
		end)
		E.jobs[key] = thread
		return thread
	end
	E.dropPages = function()
		const pages = E.pages
		E.pages = nil
		if typeof(pages) == "Instance" then pcall(function() pages:Destroy() end) end
	end
	E.paint = function()
		for id, btn in E.cards do
			const color = E.selected and E.selected.id == id and E.accent or E.panel
			if btn.Parent and btn.BackgroundColor3 ~= color then btn.BackgroundColor3 = color end
		end
	end
	E.unbindUI = function()
		E.req += 1 E.draw += 1 E.busy = false
		for _, key in { "Query", "Timeout", "SearchDelay", "Draw" } do E.cancel(key) end
		E.dropPages()
		E.clean("Rows") E.clean("UI") E.clean("Camera") E.clean("Theme")
		E.stroke = nil
		for _, btn in E.cards do pcall(function() btn:Destroy() end) end
		E.cards = {}
		if E.resize then pcall(E.resize) E.resize = nil end
		if E.drag then pcall(E.drag) E.drag = nil end
		if E.frame and E.frame.Parent then
			E.frame.Visible = false
			if NAgui.cleanupMenu then pcall(NAgui.cleanupMenu, E.frame) end
		end
	end
	return E
end

NAmanage.BindAvatarPickerUI = function(E, spec)
	const AES = SafeGetService("AvatarEditorService")
	const WS = SafeGetService("Workspace")
	E.render = function()
		E.draw += 1
		const token = E.draw
		E.run("Draw", function()
			E.clean("Rows")
			for _, obj in E.list:GetChildren() do if obj:IsA("GuiObject") then obj:Destroy() end end
			E.cards = {}
			const rows = E.cache[E.page] or {}
			E.list.CanvasPosition = Vector2.zero
			for i, item in rows do
				if E.dead or token ~= E.draw or not E.frame.Parent then return end
				const card = E.template:Clone()
				card.Name = "Item"..item.id
				card.LayoutOrder = i
				card.Visible = true
				card.BackgroundColor3 = E.panel
				card.ItemName.Text = item.name
				card.Preview.Image = "rbxthumb://type="..(item.bundle and "BundleThumbnail" or "Asset").."&id="..item.id.."&w=150&h=150"
				card.Parent = E.list
				const look = NAmanage.WindowAppearance
				if look and look.setElementSurface then look.setElementSurface(card, 0, E.frame) end
				E.cards[item.id] = card
				E.on("Rows", card.Activated, function() E.selected = item E.refresh() end)
				if i % 10 == 0 then task.wait() end
			end
			if E.dead or token ~= E.draw then return end
			E.prev.Active = E.cache[E.page - 1] ~= nil
			E.prev.AutoButtonColor = E.prev.Active
			E.next.Active = E.cache[E.page + 1] ~= nil or not E.finished
			E.next.AutoButtonColor = E.next.Active
			E.refresh()
			E.msg(#rows > 0 and ("Page "..E.page.." · "..#rows.." results") or "No results. Try another search.")
		end)
	end
	E.tint = function()
		const color = typeof(NAUISTROKER) == "Color3" and NAUISTROKER or E.accent
		E.accent = color
		if E.list and E.list.ScrollBarImageColor3 ~= color then E.list.ScrollBarImageColor3 = color end
		E.refresh()
	end
	E.style = function()
		if not E.frame or not E.frame.Parent then return end
		const look = NAmanage.WindowAppearance
		if look and look.applyFrame then look.applyFrame(E.frame) end
		const stroke = E.frame:FindFirstChildWhichIsA("UIStroke")
		if E.stroke ~= stroke then
			E.clean("Theme")
			E.stroke = stroke
			if stroke then E.on("Theme", stroke:GetPropertyChangedSignal("Color"), E.tint) end
		end
		E.tint()
	end
	E.fetch = function(nextPage, force)
		if E.dead or not E.frame or not E.frame.Visible then return end
		const query = E.search.Text:match("^%s*(.-)%s*$"):sub(1, 100)
		const filter = spec.filter()
		if nextPage and E.cache[E.page + 1] then E.page += 1 E.render() return end
		if not nextPage and not force and query == E.query and filter == E.filter and E.cache[E.page] then E.render() return end
		if E.busy and nextPage then return end
		if nextPage and E.finished then E.msg("You reached the last page.") return end
		E.req += 1
		const token = E.req
		E.busy = true
		E.msg(nextPage and "Loading more results..." or "Searching the catalog...")
		E.cancel("Timeout")
		E.run("Query", function()
			const delay = math.max(0, (E.lastQuery or 0) + 0.8 - os.clock())
			if delay > 0 then task.wait(delay) end
			if E.dead or E.req ~= token then return end
			E.lastQuery = os.clock()
			local pages = E.pages
			local index
			if not nextPage then
				E.dropPages()
				const params = CatalogSearchParams.new()
				params.IncludeOffSale = true
				params.SearchKeyword = query
				params.Limit = 30
				spec.params(params)
				pages = AES:SearchCatalogAsync(params)
				index = 1
			else
				if not pages then E.busy = false return end
				pages:AdvanceToNextPageAsync()
				index = (E.lastPage or 1) + 1
			end
			if E.dead or E.req ~= token then
				if pages and pages ~= E.pages then pcall(function() pages:Destroy() end) end
				return
			end
			if not nextPage then E.cache = {} E.selected = nil end
			E.pages, E.query, E.filter = pages, query, filter
			const rows, seen = {}, {}
			for _, row in pages:GetCurrentPage() do
				const item = spec.item(row)
				if item and not seen[item.id] then seen[item.id] = true table.insert(rows, item) end
			end
			E.cache[index] = rows
			E.cache[index - 20] = nil
			E.page, E.lastPage = index, index
			E.finished = pages.IsFinished
			E.busy = false
			E.cancel("Timeout")
			E.render()
		end)
		E.jobs.Timeout = task.delay(12, function()
			E.jobs.Timeout = nil
			if not E.dead and E.req == token and E.busy then
				E.req += 1 E.busy = false E.cancel("Query") E.dropPages()
				E.msg("The catalog took too long. Try searching again.")
			end
		end)
	end
	E.layout = function()
		if not E.frame or not E.body then return end
		const size = E.frame.Size
		const scale = size.X.Scale == 0 and size.X.Offset > 0 and E.frame.AbsoluteSize.X / size.X.Offset or (NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(E.body) or 1)
		const width = math.max(240, E.body.AbsoluteSize.X / math.max(scale, 0.01))
		const height = E.body.AbsoluteSize.Y / math.max(scale, 0.01)
		const side = width >= 500 and height < 300
		const short = height < 340
		const rows = math.ceil(spec.choices / (spec.choices == 8 and 8 or 6))
		const selectH = short and 20 or 24
		const actionH = short and 22 or 26
		const infoY = 20 + rows * (selectH + 4)
		const actionY = infoY + 18
		const footer = actionY + 2 * (actionH + 4)
		E.list.Position = UDim2.fromOffset(0, 56)
		E.list.Size = side and UDim2.new(0.6, -8, 1, -56) or UDim2.new(1, 0, 1, -62 - footer)
		E.bottom.Position = side and UDim2.new(0.6, 0, 0, 56) or UDim2.new(0, 0, 1, -footer)
		E.bottom.Size = side and UDim2.new(0.4, 0, 1, -56) or UDim2.new(1, 0, 0, footer)
		E.selectors.Size = UDim2.new(1, 0, 0, rows * (selectH + 4))
		const count = spec.choices == 8 and 8 or 6
		for i, btn in E.slotBtns do
			btn.Position = UDim2.new(((i - 1) % count) / count, 0, 0, math.floor((i - 1) / count) * (selectH + 4))
			btn.Size = UDim2.new(1 / count, -3, 0, selectH)
			btn.TextSize = spec.choices == 8 and 11 or 10
		end
		E.slotInfo.Position = UDim2.fromOffset(0, infoY)
		E.slotInfo.Size = UDim2.new(1, 0, 0, 16)
		for i, btn in E.actions do
			btn.Position = UDim2.new(((i - 1) % 3) / 3, 0, 0, actionY + math.floor((i - 1) / 3) * (actionH + 4))
			btn.Size = UDim2.new(1 / 3, -3, 0, actionH)
		end
		const listW = side and width * 0.6 - 8 or width
		const cols = math.clamp(math.floor((listW - 6) / 88), 2, 12)
		E.grid.FillDirectionMaxCells = cols
		E.grid.CellSize = UDim2.new(1 / cols, -(6 * (cols - 1) + 6) / cols, 0, short and 82 or 90)
	end
	E.fit = function()
		if not E.frame or not E.frame.Parent then return end
		const sizing = NAmanage.ExecutorWindowSizing
		if sizing and NAmanage.GetAttr(E.frame, "NAMenuMaximized") ~= true then
			const _, metrics = sizing.Apply(E.frame, { key = spec.key, baseWidth = 680, baseHeight = 560, minWidth = 300, minHeight = 340, mobileMinWidth = 280, mobileMinHeight = 300, viewportRatio = 0.92 })
			if metrics then
				if metrics.mobile and E.profile ~= tostring(metrics.viewport) then E.frame.Size = UDim2.fromOffset(metrics.capWidth, metrics.capHeight) end
				E.profile = tostring(metrics.viewport)
				if not E.resize and NAgui.resizeable then E.resize = NAgui.resizeable(E.frame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(5000, 5000)) end
			end
		end
		E.layout()
	end
	E.create = function()
		if E.frame and E.frame.Parent then return end
		const frame = NAUIMANAGER and NAUIMANAGER[spec.key.."Frame"]
		if not frame then error("Update NAUI/NAUITEST to load the "..spec.title.." window.") end
		E.accent = typeof(NAUISTROKER) == "Color3" and NAUISTROKER or Color3.fromRGB(155, 100, 255)
		E.panel = Color3.fromRGB(31, 32, 42)
		E.frame, E.body = frame, frame.Container
		const body = E.body
		E.search, E.status, E.prev, E.next = body.Search, body.Status, body.Previous, body.Next
		E.list, E.grid, E.bottom = body.Results, body.Results.Grid, body.Controls
		E.template = frame.Templates.Card
		E.pick, E.slotInfo, E.selectors = E.bottom.Selected, E.bottom.Current, E.bottom.Selectors
		E.slotBtns, E.actions = {}, {}
		const function click(btn, fn)
			E.on("UI", btn.Activated, function()
				const ok, err = pcall(fn)
				if not ok then E.msg(tostring(err)) end
			end)
		end
		for i = 1, spec.choices do
			const btn = E.selectors["Choice"..i]
			E.slotBtns[i] = btn
			click(btn, function() spec.choose(i) end)
		end
		for i, fn in spec.actions do
			const btn = E.bottom["Action"..i]
			E.actions[i] = btn
			click(btn, fn)
		end
		click(body.SearchButton, function() E.fetch(false, true) end)
		click(E.prev, function() if E.cache[E.page - 1] then E.page -= 1 E.render() end end)
		click(E.next, function() E.fetch(true) end)
		if spec.mode then click(body.Mode, spec.mode) end
		E.on("UI", E.search.FocusLost, function(enter) if enter then E.fetch(false, true) end end)
		E.on("UI", E.search:GetPropertyChangedSignal("Text"), function()
			E.run("SearchDelay", function() task.wait(0.45) if not E.dead then E.fetch(false) end end)
		end)
		E.on("UI", frame:GetPropertyChangedSignal("AbsoluteSize"), E.layout)
		E.on("UI", frame:GetPropertyChangedSignal("Visible"), function()
			if not frame.Visible then
				E.req += 1 E.draw += 1 E.busy = false
				for _, key in { "Query", "Timeout", "SearchDelay", "Draw", "Play" } do E.cancel(key) end
				E.stop() E.dropPages()
			end
		end)
		E.on("UI", WS:GetPropertyChangedSignal("CurrentCamera"), function()
			E.clean("Camera")
			const cam = WS.CurrentCamera
			if cam then E.on("Camera", cam:GetPropertyChangedSignal("ViewportSize"), E.fit) end
			E.fit()
		end)
		const cam = WS.CurrentCamera
		if cam then E.on("Camera", cam:GetPropertyChangedSignal("ViewportSize"), E.fit) end
		if NAgui.menu then NAgui.menu(frame) end
		if NAgui.draggerV2 then E.drag = NAgui.draggerV2(frame, frame.Topbar) end
		E.on("UI", frame.Destroying, function() if not E.dead then E.destroy() end end)
		E.style()
		E.fit()
		if NAgui.RegisterStrokesFromAsync then NAgui.RegisterStrokesFromAsync(frame) end
	end
	E.open = function(force)
		E.create()
		local show = force
		if type(show) ~= "boolean" then show = not E.frame.Visible end
		E.frame.Visible = show
		if show then
			E.style()
			E.fit()
			if NAmanage.centerFrame then NAmanage.centerFrame(E.frame) end
			if NAmanage.OnUIWindowShown then NAmanage.OnUIWindowShown(E.frame) end
			E.refresh()
			if E.pages and E.cache[E.page] then E.render() else E.fetch(false, true) end
		end
		return true
	end
end

NAmanage.InitEmotePicker = function()
	if NAStuff.EmotePicker and not NAStuff.EmotePicker.dead then return NAStuff.EmotePicker end
	const Players = SafeGetService("Players")
	const Http = SafeGetService("HttpService")
	const Gui = SafeGetService("GuiService")
	const Starter = SafeGetService("StarterGui")
	const player = Players.LocalPlayer
	const E = NAmanage.NewAvatarPicker()
	E.over, E.slot = {}, 1
	NAStuff.EmotePicker = E
	E.path = (NAfiles.NAFILEPATH or "Nameless-Admin").."/EmotePicker.json"
	E.load = function()
		if type(readfile) ~= "function" then return end
		for _, path in { E.path, E.path..".bak" } do
			const ok, raw = pcall(readfile, path)
			if ok and type(raw) == "string" and #raw < 16000 then
				const good, data = pcall(Http.JSONDecode, Http, raw)
				if good and type(data) == "table" and data.version == 1 and type(data.slots) == "table" then
					for i = 1, 8 do
						local row = data.slots[tostring(i)]
						if row == nil then row = data.slots[i] end
						if row == false then E.over[i] = false
						else E.over[i] = E.item(row) end
					end
					return
				end
			end
		end
	end
	E.save = function()
		if type(writefile) ~= "function" then return false end
		const data = { version = 1, slots = {} }
		for i = 1, 8 do if E.over[i] ~= nil then data.slots[tostring(i)] = E.over[i] end end
		const ok, raw = pcall(Http.JSONEncode, Http, data)
		if not ok then return false end
		if type(makefolder) == "function" then pcall(makefolder, NAfiles.NAFILEPATH or "Nameless-Admin") end
		if type(readfile) == "function" then
			local old
			pcall(function() old = readfile(E.path) end)
			if type(old) == "string" and #old < 16000 then
				const valid, prior = pcall(Http.JSONDecode, Http, old)
				if valid and type(prior) == "table" and prior.version == 1 then pcall(writefile, E.path..".bak", old) end
			end
		end
		return pcall(writefile, E.path, raw)
	end
	E.rig = function()
		const h = E.hum
		if not h or not h.Parent or not E.desc or not E.desc.Parent then return false, "Your character is still loading." end
		if h.RigType ~= Enum.HumanoidRigType.R15 then return false, "Emotes need an R15 character." end
		if h.Health <= 0 then return false, "Wait for your character to respawn." end
		return true
	end
	E.maps = function(a, b)
		for name, ids in a do
			const other = b[name]
			if type(other) ~= "table" or #ids ~= #other then return false end
			for i, id in ids do if id ~= other[i] then return false end end
		end
		for name in b do if a[name] == nil then return false end end
		return true
	end
	E.slots = function(rows)
		const out = {}
		for i, v in rows do
			if type(v) == "string" then out[i] = v
			elseif type(v) == "table" then
				const slot = tonumber(v.Slot or v.position or i)
				const name = v.Name or v.name
				if slot and slot >= 1 and slot <= 8 and slot % 1 == 0 and type(name) == "string" then out[slot] = name end
			end
		end
		return out
	end
	E.plan = function(extra)
		const map, wheel, names = {}, {}, {}
		for name, ids in E.baseMap or {} do map[name] = table.clone(ids) end
		for slot, name in E.baseSlot or {} do names[slot] = name end
		const function add(item)
			local key = item.name
			if map[key] and (#map[key] ~= 1 or map[key][1] ~= item.id) then key ..= " ("..item.id..")" end
			map[key] = { item.id }
			return key
		end
		for i = 1, 8 do
			const row = E.over[i]
			if row == false then names[i] = nil
			elseif row then names[i] = add(row) end
		end
		local playKey
		if extra then playKey = add(extra) end
		for i = 1, 8 do if names[i] then table.insert(wheel, { Slot = i, Name = names[i] }) end end
		return map, wheel, names, playKey
	end
	E.apply = function(extra)
		const ready, why = E.rig()
		if not ready then return false, why end
		const map, wheel, _, key = E.plan(extra)
		const ok, err = pcall(function()
			if not E.maps(map, E.desc:GetEmotes()) then E.desc:SetEmotes(map) end
			const before = E.slots(E.desc:GetEquippedEmotes())
			const after = E.slots(wheel)
			local same = true
			for i = 1, 8 do if before[i] ~= after[i] then same = false break end end
			if not same then E.desc:SetEquippedEmotes(wheel) end
		end)
		if not ok then return false, tostring(err) end
		return true, key
	end
	E.stop = function()
		E.playing = false
		const track = E.track
		E.track = nil
		if track then pcall(function() track:Stop(0.15) end) end
	end
	E.restore = function(save)
		E.stop()
		E.over = {}
		const ok, err = E.apply()
		if save ~= false then E.save() end
		E.refresh()
		E.msg(ok and "Your original wheel is restored." or err)
		return ok
	end
	E.bindChar = function(char)
		E.run("Char", function()
			NAmanage.WaitAvatarAppearance(player, char)
			const hum = char and (char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 8))
			const desc = hum and (hum:FindFirstChildOfClass("HumanoidDescription") or hum:WaitForChild("HumanoidDescription", 8))
			if E.dead or player.Character ~= char or not hum or not desc then return end
			if E.desc ~= desc then
				E.stop()
				E.clean("Hum")
				E.hum, E.desc, E.char = hum, desc, char
				E.baseMap = desc:GetEmotes()
				E.baseEq = desc:GetEquippedEmotes()
				E.baseSlot = E.slots(E.baseEq)
				pcall(function()
					E.on("Hum", hum.EmoteTriggered, function(ok, track)
						if E.playing and ok and typeof(track) == "Instance" and track:IsA("AnimationTrack") then E.track = track end
					end)
				end)
			end
			if next(E.over) then E.apply() end
			E.refresh()
		end)
	end
	E.setSlot = function()
		if not E.selected then E.msg("Select an emote first.") return false end
		const ready, why = E.rig()
		if not ready then E.msg(why) return false end
		const old = E.over[E.slot]
		E.over[E.slot] = table.clone(E.selected)
		const ok, err = E.apply()
		if not ok then E.over[E.slot] = old E.msg(err) return false end
		const saved = E.save()
		E.refresh()
		E.msg(E.selected.name.." added to slot "..E.slot..(saved and ". Saved for startup and respawn." or ". File saving is unavailable."))
		return true
	end
	E.clearSlot = function()
		const ready, why = E.rig()
		if not ready then E.msg(why) return false end
		const old = E.over[E.slot]
		E.over[E.slot] = false
		const ok, err = E.apply()
		if not ok then E.over[E.slot] = old E.msg(err) return false end
		E.save()
		E.refresh()
		E.msg("Slot "..E.slot.." cleared.")
		return true
	end
	E.play = function()
		if not E.selected then E.msg("Select an emote first.") return false end
		const ready, why = E.rig()
		if not ready then E.msg(why) return false end
		const item = table.clone(E.selected)
		E.run("Play", function()
			E.stop()
			const ok, key = E.apply(item)
			if not ok then E.msg(key) return end
			const hum = E.hum
			const anim = hum:FindFirstChildOfClass("Animator")
			const before = {}
			if anim then for _, track in anim:GetPlayingAnimationTracks() do before[track] = true end end
			E.playing = true
			local good, played = pcall(function() return hum:PlayEmoteAsync(key) end)
			if not good then good, played = pcall(function() return hum:PlayEmote(key) end) end
			task.wait(0.08)
			if not E.track and good and played and anim then
				for _, track in anim:GetPlayingAnimationTracks() do
					if not before[track] and track.Priority.Value >= Enum.AnimationPriority.Action.Value then E.track = track break end
				end
			end
			E.playing = false
			if E.dead then E.stop() return end
			E.msg(good and played and ("Playing "..item.name..".") or "This emote could not play on your character.")
		end)
		return true
	end
	E.wheel = function()
		const ready, why = E.rig()
		if not ready then E.msg(why) return false end
		const ok, err = E.apply()
		if not ok then E.msg(err) return false end
		local good, enabled = pcall(Starter.GetCoreGuiEnabled, Starter, Enum.CoreGuiType.EmotesMenu)
		if good and not enabled then
			if E.coreWas == nil then E.coreWas = enabled end
			pcall(Starter.SetCoreGuiEnabled, Starter, Enum.CoreGuiType.EmotesMenu, true)
		end
		local opened, result = pcall(Gui.SetEmotesMenuOpen, Gui, true)
		E.msg(opened and "Emote wheel opened." or tostring(result))
		return opened
	end
	E.refresh = function()
		if not E.frame or not E.frame.Parent then return end
		const _, _, names = E.plan()
		E.pick.Text = E.selected and E.selected.name or "Select an emote"
		E.slotInfo.Text = "Slot "..E.slot..": "..(names[E.slot] or "Empty")
		for i, btn in E.slotBtns do
			const color = i == E.slot and E.accent or E.panel
			if btn.BackgroundColor3 ~= color then btn.BackgroundColor3 = color end
			btn.Text = tostring(i)..(names[i] and " •" or "")
		end
		for id, btn in E.cards do
			if btn.Parent then
				const color = E.selected and E.selected.id == id and E.accent or E.panel
				if btn.BackgroundColor3 ~= color then btn.BackgroundColor3 = color end
			end
		end
	end
	NAmanage.BindAvatarPickerUI(E, {
		key = "EmotePicker", title = "Emote Picker", choices = 8,
		filter = function() return "Emotes" end,
		params = function(params) params.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation } end,
		item = E.item,
		choose = function(i) E.slot = i E.refresh() end,
		actions = { E.play, E.setSlot, E.wheel, function() E.cancel("Play") E.stop() E.apply() E.msg("Stopped.") end, E.clearSlot, E.restore },
	})
	E.destroy = function()
		if E.dead then return end
		E.dead = true E.req += 1 E.draw += 1
		E.stop()
		for key in E.jobs do E.cancel(key) end
		if E.desc and E.desc.Parent and E.baseMap then
			pcall(function() E.desc:SetEmotes(E.baseMap) E.desc:SetEquippedEmotes(E.baseEq) end)
		end
		if E.coreWas ~= nil then pcall(Starter.SetCoreGuiEnabled, Starter, Enum.CoreGuiType.EmotesMenu, E.coreWas) end
		E.unbindUI()
		local groups = {}
		for key in E.bags do table.insert(groups, key) end
		for _, key in groups do E.clean(key) end
		E.cache = {} E.cards = {}
		E.hum, E.desc, E.char = nil, nil, nil
		if E.life then E.life.Connected = false end
	end
	E.load()
	E.on("Life", player.CharacterAdded, E.bindChar)
	E.on("Life", player.CharacterAppearanceLoaded, E.bindChar)
	E.on("Life", player.CharacterRemoving, function(char)
		if E.char == char then E.cancel("Char") E.cancel("Play") E.stop() E.clean("Hum") E.hum, E.desc, E.char = nil, nil, nil end
	end)
	E.on("Life", NAStuff.NASCREENGUI.Destroying, E.destroy)
	E.life = { Connected = true, Disconnect = function(self) self.Connected = false E.destroy() end }
	NAlib.connect("NAEmotePicker", E.life)
	if player.Character then E.bindChar(player.Character) end
	return E
end

NAmanage.OpenEmotePicker = function(force)
	const ok, result = pcall(function() return NAmanage.InitEmotePicker().open(force) end)
	if not ok then DoNotif("Couldn't open the emote picker: "..tostring(result), 5) end
	return ok and result or false
end

cmd.add({ "emotes", "emotepicker", "emotewheel" }, { "emotes", "Browse catalog emotes, play them, and choose your eight wheel slots" }, function() NAmanage.OpenEmotePicker() end, false, { category = "Avatar" })
cmd.add({ "restoreemotes" }, { "restoreemotes", "Restore the emote wheel you had before using the picker" }, function()
	const picker = NAStuff.EmotePicker
	if picker and not picker.dead then picker.restore()
	else DoNotif("Your emote wheel hasn't been changed by the picker.", 3) end
end, false, { category = "Avatar" })
