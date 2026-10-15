do
	const cfgs = {
		product = {
			title = "Developer Products";
			page = "Products";
			tab = "Products";
			method = "SignalPromptProductPurchaseFinished";
			event = "PromptProductPurchaseFinished";
			request = "PromptProductPurchaseRequested";
			info = Enum.InfoType.Product;
		};
		pass = {
			title = "Game Passes";
			page = "GamePasses";
			tab = "Game Passes";
			method = "SignalPromptGamePassPurchaseFinished";
			event = "PromptGamePassPurchaseFinished";
			request = "PromptGamePassPurchaseRequested";
			info = Enum.InfoType.GamePass;
		};
	}
	const live = {}
	const kinds = { "product", "pass" }
	local liveWin
	local bound
	local tab = "product"
	const colors = {
		panel = Color3.fromRGB(31, 32, 42);
		text = Color3.fromRGB(245, 246, 250);
		muted = Color3.fromRGB(160, 167, 184);
		accent = Color3.fromRGB(115, 72, 195);
		danger = Color3.fromRGB(135, 46, 62);
	}
	const modes = { "Auto", "Native", "Local" }
	const ctrl = {}
	ctrl.__index = ctrl
	const win = {}
	win.__index = win
	const sizing = {
		key = "Purchases"; baseWidth = 820; baseHeight = 640;
		minWidth = 460; minHeight = 360; mobileMinWidth = 280; mobileMinHeight = 280;
		center = true;
	}
	const function saveSize(frame)
		if not frame or NAmanage.GetAttr(frame, "NAMenuMaximized") == true then return end
		NAmanage.ExecutorWindowSizing.Save(frame, "NAPurchasesSavedSizeX", "NAPurchasesSavedSizeY")
	end

	const function idNum(value)
		if type(value) == "string" then
			value = value:match("^%s*(%d+)%s*$")
		end
		const id = tonumber(value)
		if not id or id ~= id or id < 1 or id > 9007199254740991 or id % 1 ~= 0 then
			return nil
		end
		return id
	end

	const function short(value, limit)
		const text = tostring(value or ""):gsub("%c", " ")
		return #text > (limit or 140) and text:sub(1, (limit or 140) - 3).."..." or text
	end

	function ctrl:alive()
		return self.on and self.hub.on and self.gui and self.gui.Parent ~= nil
	end

	function ctrl:bind(signal, fn, row)
		const conn = signal:Connect(fn)
		self.cons[conn] = true
		if row then row.cons[conn] = true end
		return conn
	end

	function ctrl:note(text)
		if self:alive() then self.ui.status.Text = short(text, 200) end
	end

	function ctrl:delay()
		local secs = tonumber(self.ui.delay.Text)
		if not secs or secs ~= secs or math.abs(secs) == math.huge then secs = 0.25 end
		return math.clamp(secs, 0.05, 60)
	end

	function ctrl:draw(row)
		if not self:alive() or self.rows[row.id] ~= row then return end
		const info = row.info
		row.name.Text = info.name or ("ID "..tostring(row.id))
		const price = info.sale == false and "Offsale" or (info.price ~= nil and (tostring(info.price).." R$") or "Price N/A")
		row.meta.Text = "ID "..tostring(row.id).."  |  "..price.."  |  "..(row.origin or "Catalog")
		row.result.Text = short(row.last or "Ready", 120)..(row.sends > 0 and ("  |  "..row.sends.." sent") or "")
		row.result.TextColor3 = row.failed and Color3.fromRGB(255, 142, 151) or colors.muted
		row.auto.Text = self.auto[row.id] and "Auto ON" or "Auto"
		row.auto.BackgroundColor3 = self.auto[row.id] and colors.danger or colors.panel
		const icon = idNum(info.icon)
		const image = self.kind == "pass" and ("rbxthumb://type=GamePass&id="..tostring(row.id).."&w=150&h=150") or (icon and ("rbxthumb://type=Asset&id="..tostring(icon).."&w=150&h=150") or "")
		row.icon.Image = image
		row.icon.Visible = image ~= ""
		const left = image ~= "" and 70 or 12
		row.name.Position = UDim2.fromOffset(left, 10)
		row.name.Size = UDim2.new(1, -left - 12, 0, 24)
		row.meta.Position = UDim2.fromOffset(left, 36)
		row.meta.Size = UDim2.new(1, -left - 12, 0, 20)
	end

	function ctrl:filter()
		if not self:alive() then return end
		const query = string.lower(self.ui.search.Text)
		local count, active = 0, 0
		for _, id in self.ids do
			const row = self.rows[id]
			const visible = query == "" or string.find(string.lower(row.info.name or ""), query, 1, true) ~= nil or string.find(tostring(id), query, 1, true) ~= nil
			row.frame.Visible = visible
			if visible then count += 1 end
			if self.auto[id] then active += 1 end
		end
		self.ui.count.Text = string.format("%d / %d items  |  %d auto", count, #self.ids, active)
		self.ui.empty.Visible = count == 0
		self.ui.empty.Text = #self.ids == 0 and "No items yet. Add an ID or open a purchase prompt in the game." or "No matching items."
		self.hub:tabs()
	end

	function ctrl:stop(quiet)
		self.worker = nil
		self.batch = false
		self.head = 1
		table.clear(self.todo)
		table.clear(self.pending)
		table.clear(self.auto)
		for _, row in self.rows do self:draw(row) end
		self:filter()
		if not quiet then self:note("Stopped all auto runs and queued signals.") end
	end

	function ctrl:close()
		if not self.on then return end
		self.on = false
		self.rev += 1
		self:stop(true)
		for conn in self.cons do pcall(conn.Disconnect, conn) end
		table.clear(self.cons)
		for _, row in self.rows do pcall(row.frame.Destroy, row.frame) end
		table.clear(self.rows)
		table.clear(self.ids)
		table.clear(self.meta)
		table.clear(self.sent)
		self.lookup = nil
		if live[self.kind] == self then live[self.kind] = nil end
	end

	function ctrl:fire(value)
		const id = idNum(value)
		if not id then return false, "Invalid item ID" end
		if not self:alive() then return false, "Window closed" end
		const target = self.kind == "product" and self.player.UserId or self.player
		const mode = modes[self.mode]
		self.sent[id] = os.clock() + 1
		local err = self.nativeErr or "Native signal unavailable"
		if mode ~= "Local" and (mode == "Native" or self.native ~= false) then
			const ok, result = pcall(function()
				__lt.cm("MarketplaceService", self.cfg.method, target, id, true)
			end)
			if ok then
				self.native = true
				return true, "Sent using native signal"
			end
			err = tostring(result)
			self.nativeErr = err
			self.native = false
		end
		if mode ~= "Native" and type(firesignal) == "function" then
			const ok, result = pcall(function()
				firesignal(Services.MarketplaceService[self.cfg.event], target, id, true)
			end)
			if ok then return true, "Sent to local listeners" end
			err = tostring(result)
		elseif mode == "Local" then
			err = "This executor does not support firesignal"
		end
		self.sent[id] = nil
		return false, short(err)
	end

	function ctrl:nextId()
		const id = self.todo[self.head]
		if id then
			self.head += 1
			self.pending[id] = nil
			return id
		end
		table.clear(self.todo)
		self.head = 1
		self.batch = false
		for _ = 1, #self.ids do
			self.turn = self.turn % #self.ids + 1
			const nextId = self.ids[self.turn]
			if self.auto[nextId] then return nextId end
		end
		return nil
	end

	function ctrl:kick()
		if self.worker or not self:alive() then return end
		const token = {}
		self.worker = token
		SpawnCall(function()
			while self:alive() and self.worker == token do
				const id = self:nextId()
				if not id then break end
				const ok, msg = self:fire(id)
				if not self:alive() or self.worker ~= token then break end
				const row = self.rows[id]
				if row then
					row.failed = not ok
					row.last = msg
					if ok then row.sends += 1 else self.auto[id] = nil end
					self:draw(row)
				end
				self:note((ok and "ID " or "Failed ID ")..tostring(id)..": "..msg)
				if not ok then self:filter() end
				const untilAt = os.clock() + self:delay()
				repeat
					Wait(math.max(0.001, math.min(0.1, untilAt - os.clock())))
				until not self:alive() or self.worker ~= token or os.clock() >= untilAt
			end
			if self.worker == token then self.worker = nil end
		end)
	end

	function ctrl:queue(id)
		if not self:alive() or not self.rows[id] or self.pending[id] then return end
		self.pending[id] = true
		self.todo[#self.todo + 1] = id
	end

	function ctrl:runAll()
		if self.batch then self:note("A batch is running. Stop All cancels it.") return end
		local count = 0
		for _, id in self.ids do
			if self.rows[id].frame.Visible then self:queue(id) count += 1 end
		end
		if count == 0 then self:note("No matching items to run.") return end
		self.batch = true
		self:note("Queued "..tostring(count).." visible item(s).")
		self:kick()
	end

	const function child(parent, name)
		const obj = parent and parent:FindFirstChild(name)
		assert(obj, "Purchase UI is missing "..name)
		return obj
	end

	function ctrl:action(btn, fn, row)
		self:bind(btn.Activated, function()
			if self:alive() then fn() end
		end, row)
	end

	function ctrl:row(info, origin)
		const id = idNum(info.id)
		if not id or not self:alive() then return nil end
		local row = self.rows[id]
		if row then
			for key, value in info do row.info[key] = value end
			if origin ~= "Catalog" then row.keep = true row.origin = origin end
			self:draw(row)
			return row
		end
		row = { id = id; info = info; origin = origin; keep = origin ~= "Catalog"; cons = {}; sends = 0; }
		self.rows[id] = row
		self.ids[#self.ids + 1] = id
		row.frame = self.ui.template:Clone()
		row.frame.Name = "Item_"..tostring(id)
		row.frame.LayoutOrder = #self.ids
		row.frame.Visible = true
		row.frame.Parent = self.ui.list
		row.icon = child(row.frame, "Icon")
		row.name = child(row.frame, "ItemName")
		row.meta = child(row.frame, "Meta")
		row.result = child(row.frame, "Result")
		row.run = child(row.frame, "Run")
		row.auto = child(row.frame, "Auto")
		row.copy = child(row.frame, "Copy")
		if NAgui.RegisterStrokesFrom then NAgui.RegisterStrokesFrom(row.frame) end
		self:action(row.run, function()
			self:queue(id)
			self:kick()
		end, row)
		self:action(row.auto, function()
			self.auto[id] = not self.auto[id] or nil
			self:draw(row)
			self:filter()
			self:kick()
		end, row)
		self:action(row.copy, function()
			if type(setclipboard) ~= "function" then self:note("Clipboard is unavailable.") return end
			const ok, err = pcall(setclipboard, tostring(id))
			self:note(ok and ("Copied ID "..tostring(id)..".") or ("Copy failed: "..short(err)))
		end, row)
		self:draw(row)
		self.ui.empty.Visible = false
		if not self.fetching then self:filter() end
		return row
	end

	function ctrl:drop(id)
		const row = self.rows[id]
		if not row then return end
		for conn in row.cons do
			pcall(conn.Disconnect, conn)
			self.cons[conn] = nil
		end
		self.rows[id] = nil
		self.auto[id] = nil
		self.sent[id] = nil
		row.frame:Destroy()
		const index = table.find(self.ids, id)
		if index then table.remove(self.ids, index) end
	end

	function ctrl:info(id)
		const row = self.rows[id]
		if not row or row.lookup then return end
		row.lookup = true
		self.meta[#self.meta + 1] = row
		if self.lookup then return end
		const token = {}
		self.lookup = token
		SpawnCall(function()
			while self:alive() and self.lookup == token and #self.meta > 0 do
				const item = table.remove(self.meta, 1)
				local ok, data = pcall(function()
					return __lt.cm("MarketplaceService", "GetProductInfoAsync", item.id, self.cfg.info)
				end)
				if not ok and self:alive() and self.lookup == token then
					ok, data = pcall(function()
						return __lt.cm("MarketplaceService", "GetProductInfo", item.id, self.cfg.info)
					end)
				end
				if not self:alive() or self.lookup ~= token then break end
				if self.rows[item.id] == item then
					item.lookup = nil
					if ok and type(data) == "table" then
						self:row({ id = item.id; name = data.Name; price = data.PriceInRobux; sale = data.IsForSale; icon = data.IconImageAssetId; }, item.origin)
						self:filter()
					else
						self:note("Info lookup failed for ID "..item.id..": "..short(data))
					end
				end
				Wait(0.05)
			end
			if self.lookup == token then self.lookup = nil end
		end)
	end

	function ctrl:add(value)
		const id = idNum(value)
		if not id then self:note("Enter a positive whole-number item ID.") return end
		const row = self:row({ id = id }, "Manual")
		if not row then return end
		self.ui.search.Text = ""
		self:info(id)
		self:note("Added ID "..tostring(id)..".")
	end

	function ctrl:capture(who, value, result, opened)
		if not self:alive() then return end
		const mine = who == self.player or (type(who) == "number" and who == self.player.UserId)
		if not mine then return end
		const id = idNum(value)
		if not id or (not opened and (self.sent[id] or 0) > os.clock()) then return end
		local row = self.rows[id]
		if not row then
			if self.extra >= 300 then self:note("Captured ID limit reached. Reopen this window to clear it.") return end
			self.extra += 1
		end
		row = self:row({ id = id }, "Captured")
		if not row then return end
		row.last = (opened and "Prompt opened" or (result and "Prompt closed: accepted" or "Prompt closed: cancelled")).." at "..os.date("%H:%M:%S")
		row.failed = false
		self:draw(row)
		self:info(id)
	end

	function ctrl:listen()
		for _, data in { { self.cfg.event, false }, { self.cfg.request, true } } do
			const opened = data[2]
			pcall(function()
				self:bind(Services.MarketplaceService[data[1]], function(who, id, result)
					self:capture(who, id, result, opened)
				end)
			end)
		end
	end

	function ctrl:fetch(rev)
		const items, seen = {}, {}
		if self.kind == "product" then
			const pages = __lt.cm("MarketplaceService", "GetDeveloperProductsAsync")
			while self:alive() and self.rev == rev do
				const ok, page = pcall(pages.GetCurrentPage, pages)
				if not ok or type(page) ~= "table" then return items, "Could not read a product page: "..short(page) end
				local added = 0
				for _, data in page do
					const id = idNum(data.ProductId or data.DeveloperProductId)
					if id and not seen[id] then
						seen[id] = true
						added += 1
						items[#items + 1] = { id = id; name = data.Name; price = data.PriceInRobux; sale = data.IsForSale; icon = data.IconImageAssetId; }
					end
				end
				if pages.IsFinished then return items end
				if added == 0 then return items, "Product pagination returned a repeated or empty page" end
				const nextOk, err = pcall(pages.AdvanceToNextPageAsync, pages)
				if not nextOk then return items, "Product pagination failed: "..short(err) end
				Wait()
			end
		else
			const base = "https://apis.roblox.com/game-passes/v1/universes/"..tostring(GameId).."/game-passes?passView=Full&pageSize=100"
			const tokens = {}
			local cursor = nil
			repeat
				if not self:alive() or self.rev ~= rev then break end
				const url = base..(cursor and ("&pageToken="..__lt.cm("HttpService", "UrlEncode", cursor)) or "")
				const ok, data = pcall(NAmanage.FetchRobloxApiJSON, url, { Timeout = 5 })
				const page = ok and type(data) == "table" and (data.gamePasses or data.data)
				if type(page) ~= "table" then return items, "Could not fetch a game pass page: "..short(data) end
				for _, pass in page do
					const id = idNum(pass.id)
					if id and not seen[id] then
						seen[id] = true
						items[#items + 1] = { id = id; name = pass.displayName or pass.name; price = pass.price or pass.displayPrice; sale = pass.isForSale; icon = pass.iconImageAssetId or pass.iconImageAssetID or pass.imageAssetId; }
					end
				end
				cursor = data.nextPageToken or data.nextPageCursor
				if cursor == "" then cursor = nil end
				if cursor and (type(cursor) ~= "string" or tokens[cursor]) then return items, "Game pass pagination returned a repeated or invalid token" end
				if cursor then tokens[cursor] = true Wait() end
			until not cursor
		end
		return items
	end

	function ctrl:refresh()
		if self.fetching or not self:alive() then return end
		self.loaded = true
		self:stop(true)
		self.native = nil
		self.nativeErr = nil
		self.fetching = true
		self.rev += 1
		const rev = self.rev
		self:note("Loading "..string.lower(self.cfg.title).."...")
		SpawnCall(function()
			local ok, items, err = pcall(self.fetch, self, rev)
			if not self:alive() or self.rev ~= rev then return end
			if not ok then err = tostring(items) items = {} end
			const seen = {}
			for index, info in items do
				if not self:alive() or self.rev ~= rev then return end
				seen[info.id] = true
				self:row(info, "Catalog")
				if index % 8 == 0 then Wait() end
			end
			if not err then
				const stale = {}
				for id, row in self.rows do
					if not seen[id] and not row.keep then stale[#stale + 1] = id end
				end
				for _, id in stale do self:drop(id) end
			end
			if not self:alive() or self.rev ~= rev then return end
			self.fetching = false
			self:filter()
			self:note(err and ("Loaded "..#items.." items; "..short(err)) or ("Loaded "..#items.." items. Listening for purchase prompts."))
		end)
	end

	function ctrl:create(page)
		const content = child(page, "Content")
		const controls = child(content, "Controls")
		const body = child(content, "Body")
		const ui = self.ui
		ui.page = page
		page.CanvasPosition = Vector2.new(0, 0)
		ui.search = child(controls, "Search")
		ui.id = child(controls, "ID")
		ui.delay = child(controls, "Delay")
		ui.method = child(controls, "Method")
		ui.list = child(body, "List")
		ui.empty = child(body, "Empty")
		ui.status = child(content, "Status")
		ui.count = child(content, "Count")
		ui.template = child(child(content, "Templates"), "Row")
		ui.search.Text = ""
		ui.id.Text = ""
		ui.delay.Text = "0.25"
		ui.method.Text = "Auto method"
		ui.list.CanvasPosition = Vector2.new(0, 0)
		ui.count.Text = "0 / 0 items  |  0 auto"
		ui.empty.Visible = true
		self:note("Fake purchase signals; no Robux are spent.")
		self:action(child(controls, "Refresh"), function() self:refresh() end)
		self:action(child(controls, "RunAll"), function() self:runAll() end)
		self:action(child(controls, "StopAll"), function() self.hub:stop() end)
		self:action(child(controls, "Add"), function() self:add(ui.id.Text) end)
		self:action(ui.method, function()
			self.mode = self.mode % #modes + 1
			self.native = nil
			self.nativeErr = nil
			ui.method.Text = modes[self.mode].." method"
			self:note(self.mode == 1 and "Auto uses the native signal, with a local fallback." or (self.mode == 2 and "Native sends the matching marketplace completion signal." or "Local fires only local completion listeners."))
		end)
		self:bind(ui.search:GetPropertyChangedSignal("Text"), function() self:filter() end)
		self:bind(ui.delay.FocusLost, function()
			const text = tostring(self:delay())
			if ui.delay.Text ~= text then ui.delay.Text = text end
		end)
		self:bind(ui.id.FocusLost, function(enter) if enter then self:add(ui.id.Text) end end)
		self:listen()
	end

	function win:bind(signal, fn)
		const conn = signal:Connect(fn)
		self.cons[conn] = true
		return conn
	end

	function win:tabs()
		if not self.on then return end
		for _, kind in kinds do
			const page = live[kind]
			const btn = self.buttons[kind]
			if page and btn then
				local count = 0
				for _ in page.auto do count += 1 end
				btn.Text = page.cfg.tab..(count > 0 and (" ("..count.." auto)") or "")
				btn.BackgroundColor3 = self.kind == kind and colors.accent or colors.panel
			end
		end
	end

	function win:select(kind)
		if not self.on then return end
		self.kind = kind
		tab = kind
		for _, key in kinds do live[key].ui.page.Visible = key == kind end
		self:tabs()
		const page = live[kind]
		if not page.loaded then page:refresh() end
	end

	function win:stop()
		for _, kind in kinds do
			if live[kind] then live[kind]:stop() end
		end
	end

	function win:close()
		if not self.on then return end
		self.on = false
		saveSize(self.gui)
		for _, kind in kinds do
			if live[kind] then live[kind]:close() end
		end
		for conn in self.cons do pcall(conn.Disconnect, conn) end
		table.clear(self.cons)
		if NAgui.pruneRegisteredStrokes then NAgui.pruneRegisteredStrokes(true) end
		NAlib.disconnect("MarketPurchasesUI")
		if liveWin == self then liveWin = nil end
		if self.gui and self.gui.Visible then pcall(function() self.gui.Visible = false end) end
	end

	NAmanage.PurchaseWindow_Init = function()
		const frame = NAUIMANAGER and NAUIMANAGER.PurchaseFrame
		if not (frame and frame.Parent) then return false end
		const mini = NAmanage.GetAttr(frame, "NAMenuMinimized") == true
		if bound ~= frame or mini then
			const wide, tall = NAmanage.ExecutorWindowSizing.GetSaved(frame, "NAMenuStoredSizeX", "NAMenuStoredSizeY")
			NAgui.menu(frame)
			if mini and wide and tall then
				const size = UDim2.fromOffset(wide, tall)
				if frame.Size ~= size then frame.Size = size end
				saveSize(frame)
			end
			if NAgui.RegisterStrokesFrom then NAgui.RegisterStrokesFrom(frame) end
			bound = frame
		end
		NAStuff.LazyMenuBound_PurchaseFrame = frame
		const metrics = NAmanage.ExecutorWindowSizing.GetSize(sizing.baseWidth, sizing.baseHeight, sizing)
		NAgui.resizeable(frame, Vector2.new(metrics.minWidth, metrics.minHeight), Vector2.new(1400, 1000))
		return true
	end

	function win:create()
		assert(NAmanage.PurchaseWindow_Init(), "Purchase window is unavailable; update NAUI/NAUITEST")
		self.gui = NAUIMANAGER.PurchaseFrame
		const body = child(self.gui, "Container")
		const tabs = child(body, "Tabs")
		const pages = child(body, "Pages")
		for _, kind in kinds do
			const cfg = cfgs[kind]
			const page = setmetatable({
				kind = kind; cfg = cfg; player = Services.Players.LocalPlayer; hub = self; gui = self.gui;
				on = true; rev = 0; extra = 0; mode = 1; turn = 0; head = 1;
				ui = {}; rows = {}; ids = {}; cons = {}; auto = {}; sent = {};
				todo = {}; pending = {}; meta = {};
			}, ctrl)
			live[kind] = page
			page:create(child(pages, cfg.page))
			self.buttons[kind] = child(tabs, cfg.page)
			self:bind(self.buttons[kind].Activated, function() self:select(kind) end)
		end
		self:bind(self.gui:GetPropertyChangedSignal("Size"), function() saveSize(self.gui) end)
		self:bind(self.gui:GetPropertyChangedSignal("Visible"), function()
			if not self.gui.Visible then self:close() end
		end)
		self:bind(self.gui.Destroying, function() self:close() end)
		self:bind(self.gui.AncestryChanged, function()
			if not self.gui.Parent then self:close() end
		end)
		NAlib.connect("MarketPurchasesUI", { Connected = true; Disconnect = function() self:close() end; })
	end

	const function open(kind, value)
		kind = cfgs[kind] and kind or tab
		const frame = NAUIMANAGER and NAUIMANAGER.PurchaseFrame
		if not (frame and frame.Parent) then
			DoNotif("Purchase window is unavailable. Update NAUI/NAUITEST.", 6, "Purchases")
			return false
		end
		if liveWin and not liveWin.gui.Parent then liveWin:close() end
		if not liveWin then
			NAlib.disconnect("MarketPurchasesUI")
			liveWin = setmetatable({ on = true; cons = {}; buttons = {}; }, win)
			const ok, err = pcall(liveWin.create, liveWin)
			if not ok then
				liveWin:close()
				DoNotif("Could not open purchases: "..short(err), 6, "Purchases")
				return false
			end
			if NAmanage.GetAttr(liveWin.gui, "NAPurchasesDefaultSized") ~= true then
				NAmanage.ExecutorWindowSizing.Apply(liveWin.gui, sizing)
			end
		end
		if NAmanage.WindowAppearance and NAmanage.WindowAppearance.applyFrame then
			pcall(NAmanage.WindowAppearance.applyFrame, liveWin.gui)
		end
		if not liveWin.gui.Visible then liveWin.gui.Visible = true end
		liveWin:select(kind)
		if value and value ~= "" then live[kind]:add(value) end
		if NAmanage.OnUIWindowShown then pcall(NAmanage.OnUIWindowShown, liveWin.gui) end
		if NAmanage.centerFrame then
			Defer(function()
				if frame.Parent and frame.Visible then pcall(NAmanage.centerFrame, frame) end
			end)
		end
		return true
	end

	NAmanage.PurchaseWindow_Open = open
	NAmanage.PurchaseWindow_Toggle = function()
		const frame = NAUIMANAGER and NAUIMANAGER.PurchaseFrame
		if frame and frame.Visible then
			frame.Visible = false
			return true
		end
		return open()
	end

	NAmanage.RegisterUnloadCleanup("market_windows", function()
		if liveWin then liveWin:close() end
	end)

	cmd.add({"devproducts","products"},{"devproducts [id] (products)","Open the Products tab, capture prompts, and send fake purchase completion signals"},function(id)
		open("product", id)
	end)

	cmd.add({"gamepasses","passes"},{"gamepasses [id] (passes)","Open the Game Passes tab, capture prompts, and send fake purchase completion signals"},function(id)
		open("pass", id)
	end)
end

cmd.add({"listen"}, {"listen <player>", "Listen to your target's voice chat"}, function(plr)
	const trg = getPlr(plr)

	for _, plr in next, trg do
		const Root = getRoot(plr.Character)
		if Root then
			__lt.cm("SoundService", "SetListener", Enum.ListenerType.ObjectPosition, Root)
		end
	end
end,true)

cmd.add({"vcworld","vcdefault"},{"vcworld <on/off>","Toggle default spatial voice routing"},function(mode)
	const vcs = SafeGetService("VoiceChatService")
	const m = Lower(tostring(mode or ""))
	if m ~= "on" and m ~= "off" then
		DoNotif("Usage: vcworld <on/off>",2)
		return
	end
	const target = (m == "on")
	NAlib.setProperty(vcs,"EnableDefaultVoice",target)
end,true)

cmd.add({"unlisten"}, {"unlisten", "Stops listening"}, function()
	__lt.cm("SoundService", "SetListener", Enum.ListenerType.Camera)
end)

cmd.add({"gear"}, {"gear [id]", "This is client sided and will probably not work"}, __NA_SPLIT_LAZY("part-015.lua", 25585, 26519, 0, "NA-split/common/part-015.lua:712"))

if IsOnPC then
	cmd.add({"lockmouse", "lockm"}, {"lockmouse (lockm)", "Default Mouse Behaviour (idk any description)"}, function()
		NAgui.doModal(false)
	end)
	cmd.add({"unlockmouse", "unlockm"}, {"unlockmouse (unlockm)", "Unlocks your mouse (fr this time)"}, function()
		NAgui.doModal(true)
	end)
	cmd.add({"lockmouse2", "lockm2"}, {"lockmouse2 (lockm2)", "Locks your mouse in the center"}, function()
		Services.UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	end)

	cmd.add({"unlockmouse2", "unlockm2"}, {"unlockmouse2 (unlockm2)", "Unlocks your mouse"}, function()
		Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end)

	NAStuff.MouseTools = type(NAStuff.MouseTools) == "table" and NAStuff.MouseTools or {}
	NAStuff.MouseTools.defaults = type(NAStuff.MouseTools.defaults) == "table" and NAStuff.MouseTools.defaults or {}
	NAStuff.MouseTools.bindName = "NA_MouseTools_Enforcer"
	NAStuff.MouseTools.mode = nil
	NAStuff.MouseTools.getMouse = function()
		NAStuff.MouseTools.mouse = NAmanage.GetMouse(Services.Players.LocalPlayer)
		return NAStuff.MouseTools.mouse
	end
	NAStuff.MouseTools.captureDefault = function(property, getter)
		if NAStuff.MouseTools.defaults[property] ~= nil then
			return
		end
		NAStuff.MouseTools.captureOK, NAStuff.MouseTools.captureValue = pcall(getter)
		if NAStuff.MouseTools.captureOK then
			NAStuff.MouseTools.defaults[property] = { value = NAStuff.MouseTools.captureValue }
		end
	end
	NAStuff.MouseTools.captureDefaults = __NA_SPLIT_LAZY("part-015.lua", 28058, 28923, 0, "NA-split/common/part-015.lua:789")
	NAStuff.MouseTools.restoreProperty = function(property, setter)
		if NAStuff.MouseTools.defaults[property] == nil then
			return false
		end
		NAStuff.MouseTools.restoreOK = pcall(setter, NAStuff.MouseTools.defaults[property].value)
		return NAStuff.MouseTools.restoreOK
	end
	NAStuff.MouseTools.setModal = function(value)
		NAStuff.MouseTools.modalOK = pcall(function()
			if type(NAgui.doModal) == "function" then
				NAgui.doModal(value == true)
			elseif NAUIMANAGER and NAUIMANAGER.ModalFixer then
				NAUIMANAGER.ModalFixer.Modal = value == true
			end
		end)
		return NAStuff.MouseTools.modalOK
	end
	NAStuff.MouseTools.restoreIcon = function()
		return NAStuff.MouseTools.restoreProperty("MouseIcon", function(value)
			Services.UserInputService.MouseIcon = value
			NAStuff.MouseTools.getMouse()
			if NAStuff.MouseTools.mouse then
				NAStuff.MouseTools.mouse.Icon = value
			end
		end)
	end
	NAStuff.MouseTools.stop = function()
		pcall(Services.RunService.UnbindFromRenderStep, Services.RunService, NAStuff.MouseTools.bindName)
	end
	NAStuff.MouseTools.applyCurrent = __NA_SPLIT_LAZY("part-015.lua", 30036, 31146, 0, "NA-split/common/part-015.lua:842")
	NAStuff.MouseTools.start = __NA_SPLIT_LAZY("part-015.lua", 31177, 32233, 0, "NA-split/common/part-015.lua:877")
	NAStuff.MouseTools.restore = __NA_SPLIT_LAZY("part-015.lua", 32266, 33494, 0, "NA-split/common/part-015.lua:904")

	NAmanage.RegisterUnloadCleanup("mouse_tools_restore", function()
		NAStuff.MouseTools.restore(false)
	end, 100)

	cmd.add({"cursorvisible", "mousevisible"}, {"cursorvisible (mousevisible)", "Forces the mouse cursor to remain visible without changing its lock mode"}, function()
		NAStuff.MouseTools.start("visible", "Mouse cursor visibility is now enforced")
	end)

	cmd.add({"cursorfree", "mousefree"}, {"cursorfree (mousefree)", "Forces the mouse cursor to remain visible and unlocked"}, function()
		NAStuff.MouseTools.start("free", "Mouse cursor is now visible and unlocked")
	end)

	cmd.add({"cursorreset", "mousereset"}, {"cursorreset (mousereset)", "Forces Roblox's default visible and unlocked cursor"}, function()
		NAStuff.MouseTools.start("reset", "Roblox's default cursor is now enforced")
	end)

	cmd.add({"cursorrestore", "mouserestore"}, {"cursorrestore (mouserestore)", "Stops cursor enforcement and restores the saved game cursor state"}, function()
		NAStuff.MouseTools.restore(true)
	end)
end


NAmanage.SetWeldReplicationRoot = function(Root, TargetPart)
	local setter = (opt and opt.hiddenprop) or sethiddenproperty or set_hidden_property or set_hidden_prop
	if type(setter) ~= "function" then return end

	pcall(setter, Root, "PhysicsRepRootPart", TargetPart)
	if not InstanceHandle then return end
	local ok, reference = pcall(function()
		return InstanceHandle.new(TargetPart)
	end)
	if ok then
		pcall(setter, Root, "PhysicsRepRootRef", reference)
	end
end

NAmanage.AcquireWeldReplicationRoot = __NA_SPLIT_LAZY("part-015.lua", 35057, 35776, 0, "NA-split/common/part-015.lua:977")

NAmanage.ReleaseWeldReplicationRoot = __NA_SPLIT_LAZY("part-015.lua", 35819, 36663, 0, "NA-split/common/part-015.lua:1002")

NAmanage.WeldToPlayerPart = NAmanage.WeldToPlayerPart or __NA_SPLIT_LAZY("part-015.lua", 36725, 39318, 0, "NA-split/common/part-015.lua:1029")

platformParts = {}
headsitWeld = nil

stopHeadSit = __NA_SPLIT_LAZY("part-015.lua", 39364, 40017, 39384, "NA-split/common/part-015.lua:1136")

NAmanage.RegisterUnloadCleanup("headsit_cleanup", function()
	stopHeadSit(false)
end, 60)

cmd.add({"headsit"}, {"headsit <player|npc:filter>", "Sit on a player or NPC's head"}, __NA_SPLIT_LAZY("part-015.lua", 40204, 41359, 0, "NA-split/common/part-015.lua:1171"), true)

cmd.add({"unheadsit"}, {"unheadsit", "Stop the headsit command."}, function()
	stopHeadSit(true)
end)

piggybackWeld = nil

function stopPiggyback()
	NAlib.disconnect("piggyback_died")
	NAlib.disconnect("piggyback_jump")
	NAlib.disconnect("piggyback_state")

	if piggybackWeld then
		piggybackWeld:Destroy()
		piggybackWeld = nil
	end

	const char = getChar()
	const hum = char and getHum(char)
	if hum then
		hum.Sit = false
	end
end

NAmanage.RegisterUnloadCleanup("piggyback_cleanup", function()
	stopPiggyback()
end, 60)

cmd.add({"piggyback", "pback"}, {"piggyback <player> (pback)", "Attach to a player's back while sitting"}, __NA_SPLIT_LAZY("part-015.lua", 42031, 43249, 0, "NA-split/common/part-015.lua:1240"), true)

cmd.add({"unpiggyback", "unpback"}, {"unpiggyback (unpback)", "Stop piggybacking a player"}, function()
	stopPiggyback()
end)

NAmanage.wallTpFlat = NAmanage.wallTpFlat or function(v)
	if typeof(v) ~= "Vector3" then
		return nil
	end
	v = Vector3.new(v.X, 0, v.Z)
	if v.Magnitude <= 0.05 then
		return nil
	end
	return v.Unit
end

NAmanage.wallTpCollideRay = NAmanage.wallTpCollideRay or function(params, root)
	if not params then
		return
	end

	pcall(function()
		params.RespectCanCollide = true
	end)

	const grp = root and NAlib.isProperty(root, "CollisionGroup")
	if type(grp) == "string" and grp ~= "" then
		pcall(function()
			params.CollisionGroup = grp
		end)
	end
end

NAmanage.wallTpHumModel = NAmanage.wallTpHumModel or function(inst)
	const RawWorkspace = __lt.gs("Workspace")
	if not (inst and typeof(inst) == "Instance") then
		return nil
	end

	local cur = inst
	while cur and cur ~= RawWorkspace do
		if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") then
			return cur
		end
		cur = cur.Parent
	end

	return nil
end

NAmanage.wallTpValidPart = NAmanage.wallTpValidPart or function(part, char)
	if not (part and part:IsA("BasePart")) then
		return false
	end

	if char and part:IsDescendantOf(char) then
		return false
	end

	if NAlib.isProperty(part, "CanCollide") ~= true then
		return false
	end

	const humModel = NAmanage.wallTpHumModel(part)
	if humModel then
		return false
	end

	return true
end

NAmanage.wallTpTop = __NA_SPLIT_LAZY("part-015.lua", 44787, 47601, 0, "NA-split/common/part-015.lua:1354")

NAmanage.wallTpHit = __NA_SPLIT_LAZY("part-015.lua", 47627, 49786, 0, "NA-split/common/part-015.lua:1454")
NAmanage.wallTpStop = NAmanage.wallTpStop or function(silent)
	NAlib.disconnect("walltp_loop")
	NAStuff.wallTpState = nil
	if not silent then
		DoNotif("WallTP disabled", 2)
	end
end

cmd.add({"walltp","wtp"},{"walltp","Toggles wall top teleport (BETA)"},__NA_SPLIT_LAZY("part-015.lua", 50052, 51787, 0, "NA-split/common/part-015.lua:1547"))

cmd.add({"unwalltp","nowalltp"},{"unwalltp (nowalltp)","Disables wall top teleport"},function()
	NAmanage.wallTpStop()
end)

cmd.add({"wallhop"},{"wallhop","wallhop helper"},__NA_SPLIT_LAZY("part-015.lua", 51971, 53715, 0, "NA-split/common/part-015.lua:1621"))

cmd.add({"unwallhop"},{"unwallhop","disable wallhop helper"},function()
	NAlib.disconnect("wallhop_loop")
end)

cmd.add({"joinvoice", "joinvc"},{"joinvoice","let's you use vc if you were suspended"},function()
	__lt.cm("VoiceChatService", "joinVoice")
end)

cmd.add({"jump"},{"jump","jump."},function()
	const char = getChar()
	const hum = getHum(char)
	const root = char and getRoot(char)
	if not hum or not root then return end

	NAmanage.LaunchHumanoid(hum, root)
end)

cmd.add({"loopjump","bhop"},{"loopjump (bhop)","Continuously jump."},function()
	NAlib.disconnect("loopjump")
	NAlib.connect("loopjump",Services.RunService.RenderStepped:Connect(function()
		const h=getHum()
		if h and h:GetState()~=Enum.HumanoidStateType.Freefall and h.FloorMaterial~=Enum.Material.Air then
			NAmanage.LaunchHumanoid(h)
		end
	end))
end)

cmd.add({"unloopjump","unbhop"},{"unloopjump (unbhop)","Stop continuous jumping."},function()
	NAlib.disconnect("loopjump")
end)

NAStuff.jb = NAStuff.jb or {}
NAStuff.jb.on = NAStuff.jb.on == true
NAStuff.jb.amt = tonumber(NAStuff.jb.amt) or 0
NAStuff.jb.req = 0
NAStuff.jb.ground = false
NAStuff.jb.ready = false
NAStuff.jb.busy = false
NAStuff.jb.seq = tonumber(NAStuff.jb.seq) or 0

NAmanage.JBVel = function(rt)
	if not rt then return nil end
	local ok, v = pcall(function()
		return rt.AssemblyLinearVelocity
	end)
	if ok and typeof(v) == "Vector3" then
		return v
	end
	ok, v = pcall(function()
		return rt.Velocity
	end)
	if ok and typeof(v) == "Vector3" then
		return v
	end
	return nil
end

NAmanage.JBSet = function(rt, v)
	if not rt or typeof(v) ~= "Vector3" then return false end
	local ok = NAlib.setProperty and NAlib.setProperty(rt, "AssemblyLinearVelocity", v)
	if ok then return true end
	ok = pcall(function()
		rt.AssemblyLinearVelocity = v
	end)
	if ok then return true end
	return pcall(function()
		rt.Velocity = v
	end)
end

NAmanage.JBAlive = function()
	const c = getChar()
	const h = c and getHum(c) or getHum()
	const r = c and getRoot(c)
	if not h or not r or h.Health <= 0 then return nil end
	return c, h, r
end

NAmanage.JBGround = function(h)
	if not h then return false end
	local ok, st = pcall(function()
		return h:GetState()
	end)
	if not ok or st == Enum.HumanoidStateType.Freefall then
		return false
	end
	local ok2, fl = pcall(function()
		return h.FloorMaterial
	end)
	return ok2 and fl ~= Enum.Material.Air
end

NAmanage.JBApply = __NA_SPLIT_LAZY("part-015.lua", 56219, 57346, 0, "NA-split/common/part-015.lua:1767")

NAmanage.JBStep = function()
	const st = NAStuff.jb
	if type(st) ~= "table" or not st.on then return end

	local _, h, r = NAmanage.JBAlive()
	if not h or not r then return end

	const g = NAmanage.JBGround(h)
	if g then
		if not st.ground then
			st.ready = true
			st.busy = false
		end
		st.ground = true

		const now = tick()
		const want = h.Jump == true or now - (tonumber(st.req) or 0) <= 0.18
		if want and st.ready then
			NAmanage.JBApply(h, r)
		end
	else
		st.ground = false
	end
end

NAmanage.JBHook = __NA_SPLIT_LAZY("part-015.lua", 57891, 58925, 0, "NA-split/common/part-015.lua:1842")

cmd.add({"jumpboost","jboost"},{"jumpboost <number> (jboost)","Adds extra jump velocity without changing JumpPower"},__NA_SPLIT_LAZY("part-015.lua", 59047, 59724, 0, "NA-split/common/part-015.lua:1882"), true)

cmd.add({"unjumpboost","unjboost"},{"unjumpboost (unjboost)","Disables extra jump boost"},__NA_SPLIT_LAZY("part-015.lua", 59826, 60346, 0, "NA-split/common/part-015.lua:1911"))

cmd.add({"trussjump","tj","trussj"},{"trussjump","Boost off trusses when you jump"},__NA_SPLIT_LAZY("part-015.lua", 60436, 61706, 0, "NA-split/common/part-015.lua:1932"),true)

cmd.add({"untrussjump","untj","untrussj"},{"untrussjump","Disable trussjump"},function()
	NAlib.disconnect("trussjump_spawn") NAlib.disconnect("trussjump_jump")
end)

cmd.add({"chattranslate","ctranslate","chatt"},{"chattranslate","the very old chat translator came back after years"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/translatoooor");
end)

standParts = {}
headstandWeld = nil

originalIO.stopHeadstand = function()
	NAlib.disconnect("headstand_follow")
	NAlib.disconnect("headstand_died")
	if headstandWeld then
		headstandWeld:Destroy()
		headstandWeld = nil
	end
	for _, part in standParts do
		pcall(function() part:Destroy() end)
	end
	standParts = {}
end

cmd.add({"headstand"}, {"headstand <player|npc:filter>", "Stand on a player or NPC's head."}, __NA_SPLIT_LAZY("part-015.lua", 62546, 63167, 0, "NA-split/common/part-015.lua:1994"), true)

cmd.add({"unheadstand"}, {"unheadstand", "Stop the headstand command."}, function()
	originalIO.stopHeadstand()
end)

_na_env.NamelessWs = nil
_na_env.NamelessSpeed = nil
NAStuff.loopws = false

NAmanage.GetVelocityWalkSpeedValue = function()
	const offsetState = NAStuff.OffsetWalkState
	if type(offsetState) == "table" and offsetState.active == true then
		const offsetSpeed = tonumber(offsetState.speed)
		if offsetSpeed and offsetSpeed > 0 then
			return offsetSpeed
		end
	end
	return tonumber(_na_env.NamelessSpeed)
end

NAmanage.IsCharacterFullyNoClip = function(char)
	if typeof(char) ~= "Instance" then
		return false
	end
	local parts = 0
	for _, part in char:QueryDescendants("BasePart") do
		parts += 1
		if NAlib.isProperty(part, "CanCollide") ~= false then
			return false
		end
	end
	return parts > 0
end

NAmanage.GetVelocityWalkSpeedMoveDirection = __NA_SPLIT_LAZY("part-015.lua", 64078, 65829, 0, "NA-split/common/part-015.lua:2048")

NAmanage.GetVelocityWalkSpeedState = function()
	NAStuff.velocityWalkSpeed = NAStuff.velocityWalkSpeed or {}
	return NAStuff.velocityWalkSpeed
end

NAmanage.ClearVelocityWalkSpeedClampState = function()
	const state = NAmanage.GetVelocityWalkSpeedState()
	state.clampRoot = nil
	state.clampHum = nil
	state.clampAxes = nil
	state.clampPlanarDirection = nil
end

NAmanage.SetVelocityWalkSpeedClampState = function(root, hum, axes, planarDirection)
	const state = NAmanage.GetVelocityWalkSpeedState()
	state.clampRoot = root
	state.clampHum = hum
	state.clampAxes = axes
	if typeof(planarDirection) == "Vector3" then
		const flatDir = Vector3.new(planarDirection.X, 0, planarDirection.Z)
		state.clampPlanarDirection = flatDir.Magnitude > 0.05 and flatDir.Unit or nil
	else
		state.clampPlanarDirection = nil
	end
end

NAmanage.ClampVelocityWalkSpeedVector = __NA_SPLIT_LAZY("part-015.lua", 66717, 67833, 0, "NA-split/common/part-015.lua:2121")

NAmanage.ClampVelocityWalkSpeedRoot = __NA_SPLIT_LAZY("part-015.lua", 67876, 68682, 0, "NA-split/common/part-015.lua:2146")

NAmanage.EnsureVelocityWalkSpeedClampLoop = function()
	if NAlib.isConnected("na_velocityws_cap") then
		return
	end
	const clampSignal = Services.RunService.Heartbeat
	NAlib.connect("na_velocityws_cap", clampSignal:Connect(function()
		NAmanage.ClampVelocityWalkSpeedRoot()
	end))
end

NAmanage.DestroyVelocityWalkSpeedHelper = __NA_SPLIT_LAZY("part-015.lua", 69026, 69629, 0, "NA-split/common/part-015.lua:2181")

NAmanage.GetVelocityWalkSpeedAssemblyMass = function(root)
	const mass = tonumber(root and root.AssemblyMass) or 0
	if mass > 0 then
		return mass
	end
	const char = root and root.Parent
	if typeof(char) ~= "Instance" then
		return 1
	end
	local total = 0
	for _, part in char:QueryDescendants("BasePart") do
		local ok, partMass = pcall(function()
			return part:GetMass()
		end)
		if ok and tonumber(partMass) then
			total += partMass
		end
	end
	return math.max(total, 1)
end

NAmanage.GetVelocityWalkSpeedForce = __NA_SPLIT_LAZY("part-015.lua", 70173, 70729, 0, "NA-split/common/part-015.lua:2231")

NAmanage.SetVelocityWalkSpeedHelperActive = __NA_SPLIT_LAZY("part-015.lua", 70778, 71375, 0, "NA-split/common/part-015.lua:2241")

NAmanage.RebuildVelocityWalkSpeedHelper = function()
	const speed = NAmanage.GetVelocityWalkSpeedValue()
	if NAStuff.SafeSpeedMethod == false or not speed or speed <= 0 then
		return
	end
	NAmanage.DestroyVelocityWalkSpeedHelper()
	NAmanage.RefreshVelocityWalkSpeed()
end

NAmanage.MarkVelocityWalkSpeedPlanarDrive = function(root, velocity)
	if not root or typeof(velocity) ~= "Vector3" then
		return
	end
	const flatVelocity = Vector3.new(velocity.X, 0, velocity.Z)
	if flatVelocity.Magnitude <= 0.05 then
		return
	end
	const state = NAmanage.GetVelocityWalkSpeedState()
	state.lastPlanarDriveRoot = root
	state.lastPlanarDriveSpeed = flatVelocity.Magnitude
	state.lastPlanarDriveTime = os.clock()
end

NAmanage.BrakeVelocityWalkSpeedPlanarDrift = __NA_SPLIT_LAZY("part-015.lua", 72154, 73956, 0, "NA-split/common/part-015.lua:2285")

NAmanage.GetVelocityWalkSpeedWallAdjustedVelocity = __NA_SPLIT_LAZY("part-015.lua", 74013, 75800, 0, "NA-split/common/part-015.lua:2339")

NAmanage.EnsureVelocityWalkSpeedHelper = __NA_SPLIT_LAZY("part-015.lua", 75846, 76967, 0, "NA-split/common/part-015.lua:2385")

NAmanage.StopVelocityWalkSpeed = function()
	NAlib.disconnect("na_velocityws_apply")
	NAmanage.ClearVelocityWalkSpeedClampState()
	NAmanage.DestroyVelocityWalkSpeedHelper()
end

NAmanage.StopLegacyLoopWalkSpeed = function()
	NAlib.disconnect("loopws_apply")
	NAlib.disconnect("loopws_char")
end

NAmanage.StartLegacyLoopWalkSpeed = __NA_SPLIT_LAZY("part-015.lua", 77315, 78007, 0, "NA-split/common/part-015.lua:2449")

NAmanage.RefreshVelocityWalkSpeed = __NA_SPLIT_LAZY("part-015.lua", 78048, 80899, 0, "NA-split/common/part-015.lua:2475")

NAmanage.SyncSpeedMethodState = __NA_SPLIT_LAZY("part-015.lua", 80936, 82103, 0, "NA-split/common/part-015.lua:2551")

cmd.add({"loopwalkspeed", "loopws", "lws"}, {"loopwalkspeed <number> (loopws,lws)", "Loop walkspeed"}, function(...)
	const val = tonumber(...) or 16
	if NAStuff.SafeSpeedMethod ~= false then
		_na_env.NamelessSpeed = val
		NAStuff.loopws = false
		_na_env.NamelessWs = nil
		NAmanage.RefreshVelocityWalkSpeed()
		return
	end
	_na_env.NamelessWs = val
	NAStuff.loopws = true
	NAmanage.StartLegacyLoopWalkSpeed(val)
end, true)

cmd.add({"unloopwalkspeed", "unloopws", "unlws", "unspeed"}, {"unloopwalkspeed", "Disable loop walkspeed"}, function()
	if NAStuff.SafeSpeedMethod ~= false then
		_na_env.NamelessSpeed = nil
		NAmanage.StopVelocityWalkSpeed()
		return
	end
	NAStuff.loopws = false
	_na_env.NamelessWs = nil
	NAmanage.StopLegacyLoopWalkSpeed()
end)

_na_env.NamelessJP = nil
NAStuff.loopjp = false

cmd.add({"loopjumppower", "loopjp", "ljp"}, {"loopjumppower <number> (loopjp,ljp)", "Loop JumpPower"}, __NA_SPLIT_LAZY("part-015.lua", 83047, 84295, 0, "NA-split/common/part-015.lua:2617"), true)

cmd.add({"unloopjumppower", "unloopjp", "unljp"}, {"unloopjumppower (unloopjp,unljp)", "Disable loop jump power"}, function()
	NAStuff.loopjp = false
	NAlib.disconnect("loopjp_apply")
	NAlib.disconnect("loopjp_mode")
	NAlib.disconnect("loopjp_char")
end)

cmd.add({"stopanimations", "stopanims", "stopanim", "noanim"}, {"stopanimations (stopanims,stopanim,noanim)", "Stops running animations"}, function()
	const char = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
	const hum = getHum()
	if not hum then return end

	for _, track in hum:GetPlayingAnimationTracks() do
		track:Stop()
	end
end)

cmd.add({"refreshanimations", "refreshanimation", "refreshanims", "refreshanim"}, {"refreshanimations (refreshanimation,refreshanims,refreshanim)", "Reload character animations"}, function()
	const char=getChar()
	if not char then
		DoNotif("Character unavailable",2)
		return
	end
	const humanoid=getPlrHum(char)
	const animate=char:FindFirstChild("Animate")
	if not humanoid or not animate then
		DoNotif("Failed to locate Animate or Humanoid",3)
		return
	end
	animate.Disabled=true
	pcall(function()
		for _,track in humanoid:GetPlayingAnimationTracks() do
			track:Stop()
		end
	end)
	animate.Disabled=false
	DoNotif("Animations refreshed",2)
end)

loopwave = false

cmd.add({"loopwaveat", "loopwat"}, {"loopwaveat <player|npc:filter> (loopwat)", "Wave to a player or NPC in a loop"}, __NA_SPLIT_LAZY("part-015.lua", 85759, 86956, 0, "NA-split/common/part-015.lua:2704"), true)

cmd.add({"unloopwaveat", "unloopwat"}, {"unloopwaveat (unloopwat)", "Stops the loopwaveat command"}, function()
	loopwave = false
end)

cmd.add({"tools", "gears"}, {"tools (gears)", "Copies tools from ReplicatedStorage and Lighting"}, function()
	function copyTools(source)
		for _, className in { "Tool", "HopperBin" } do
			for _, item in NAmanage.QueryDescendants(source, className) do
				item:Clone().Parent = getBp()
			end
		end
	end

	copyTools(Services.Lighting)
	copyTools(Services.ReplicatedStorage)

	Wait()
	DebugNotif("Copied tools from ReplicatedStorage and Lighting", 3)
end)

NAStuff.tviewBillboards = NAStuff.tviewBillboards or {}
NAStuff.tviewAddConn = NAStuff.tviewAddConn or nil
NAStuff.tviewRemoveConn = NAStuff.tviewRemoveConn or nil
NAStuff.tviewGlobalMode = NAStuff.tviewGlobalMode or nil
NAStuff.TOOLVIEW_IDLE_COLOR = NAStuff.TOOLVIEW_IDLE_COLOR or Color3.fromRGB(80, 80, 80)
NAStuff.TOOLVIEW_EQUIPPED_COLOR = NAStuff.TOOLVIEW_EQUIPPED_COLOR or Color3.fromRGB(60, 170, 70)

if toolConnections then
	for _, conn in toolConnections do
		pcall(function() if conn and conn.Disconnect then conn:Disconnect() end end)
	end
else
	toolConnections = {}
end

idkwhyididntmakethisbruh = nil

NAmanage.tvCleanupVisual=function(data)
	if data.renderConnKey then NAlib.disconnect(data.renderConnKey) data.renderConnKey = nil data.renderConn = nil elseif data.renderConn then data.renderConn:Disconnect() data.renderConn = nil end
	if data.headConn then data.headConn:Disconnect() data.headConn = nil end
	if data.bb then data.bb:Destroy() data.bb = nil end
	data.container = nil
	data.char = nil
	data.head = nil
	data.lastToolSnapshot = nil
end

NAmanage.tvDetach=function(plr)
	const data = NAStuff.tviewBillboards[plr]
	if not data then return end
	NAmanage.tvCleanupVisual(data)
	if data.charAddedConn then data.charAddedConn:Disconnect() data.charAddedConn = nil end
	if data.charRemovingConn then data.charRemovingConn:Disconnect() data.charRemovingConn = nil end
	if data.ancestryConn then data.ancestryConn:Disconnect() data.ancestryConn = nil end
	NAStuff.tviewBillboards[plr] = nil
end

NAmanage.tvAttach=__NA_SPLIT_LAZY("part-015.lua", 89152, 93617, 0, "NA-split/common/part-015.lua:2794")

NAmanage.tvEnsure=__NA_SPLIT_LAZY("part-015.lua", 93640, 94206, 0, "NA-split/common/part-015.lua:2936")

cmd.add({"toolview", "tview"}, {"toolview <player> (tview)", "3D tool viewer above a player's head"}, __NA_SPLIT_LAZY("part-015.lua", 94313, 95312, 0, "NA-split/common/part-015.lua:2960"), true)

cmd.add({"untoolview", "untview"}, {"untview <player> (untview)", "Removes the tool viewer above a player's head"}, __NA_SPLIT_LAZY("part-015.lua", 95440, 96174, 0, "NA-split/common/part-015.lua:2991"), true)

cmd.add({"toolview2", "tview2"}, {"toolview2 (tview2)", "Live-updating tool viewer"}, __NA_SPLIT_LAZY("part-015.lua", 96272, 107262, 0, "NA-split/common/part-015.lua:3012"))


cmd.add({"waveat", "wat"}, {"waveat <player|npc:filter> (wat)", "Wave to a player or NPC"}, __NA_SPLIT_LAZY("part-015.lua", 107362, 108491, 0, "NA-split/common/part-015.lua:3371"), true)

bang, bangAnim, bangLoop, bangDied, bangParts = nil, nil, nil, nil, {}
headbangWeld = nil

originalIO.stopHeadbang = function()
	if headbangWeld then
		headbangWeld:Destroy()
		headbangWeld = nil
	end
	NAlib.disconnect("headbang_loop")
	if bang then bang:Stop() bang = nil end
	if bangAnim then bangAnim:Destroy() bangAnim = nil end
	if bangDied then bangDied:Disconnect() bangDied = nil end
	for _, part in bangParts do pcall(function() part:Destroy() end) end
	bangParts = {}
end

cmd.addRestricted({"headbang", "mouthbang", "headfuck", "mouthfuck", "facebang", "facefuck", "hb", "mb"}, {"headbang <player> (mouthbang,headfuck,mouthfuck,facebang,facefuck,hb,mb)", "Bang them in the mouth because you are gay"}, function(h, d)
	originalIO.stopHeadbang()
	const speed = d or 10
	const players = h and h ~= "" and getPlr(h) or {}
	const plr = players[1]
	if h and h ~= "" and not plr then return DoNotif("No targets found", 2) end
	const targetChar = plr and plr.Character
	const targetHead = targetChar and getHead(targetChar)
	if not targetHead then return end

	bangAnim = InstanceNew("Animation")
	bangAnim.AnimationId = not IsR15(Services.Players.LocalPlayer) and "rbxassetid://148840371" or "rbxassetid://5918726674"
	const humanoid = getHum()
	if not humanoid then return end
	bang = humanoid:LoadAnimation(bangAnim)
	bang:Play(0.1, 1, 1)
	bang:AdjustSpeed(speed)

	headbangWeld = NAmanage.WeldToPlayerPart(targetHead, CFrame.new(0, 1, -1.1), LocalPlayer, nil)
	if not headbangWeld then return originalIO.stopHeadbang() end
	bangDied = NAmanage.ConnectHumanoidDeath(humanoid, originalIO.stopHeadbang)
end, true)

cmd.addRestricted({"unheadbang", "unmouthbang", "unhb", "unmb"}, {"unheadbang (unmouthbang,unhb,unmb)", "Stops headbang"}, function()
	originalIO.stopHeadbang()
end)

jerkAnim, jerkTrack, jerkLoop, jerkDied, jerkParts = nil, nil, nil, nil, {}
jerkWeld = nil

originalIO.stopJerkUser = function()
	if jerkWeld then jerkWeld:Destroy() jerkWeld = nil end
	NAlib.disconnect("jerkuser_loop")
	if jerkTrack then jerkTrack:Stop() jerkTrack = nil end
	if jerkAnim then jerkAnim:Destroy() jerkAnim = nil end
	if jerkDied then jerkDied:Disconnect() jerkDied = nil end
	const humanoid = getHum()
	if humanoid then humanoid.Sit = false end
	for _, part in jerkParts do pcall(function() part:Destroy() end) end
	jerkParts = {}
end

cmd.addRestricted({"jerkuser", "jorkuser", "handjob", "hjob", "handj"}, {"jerkuser <player> (jorkuser, handjob, hjob, handj)", "Lay under them and vibe"}, function(h, d)
	if not IsR6() then DoNotif("command requires R6",3) return end
	originalIO.stopJerkUser()
	const players = getPlr(h)
	if #players == 0 then return end
	const targetChar = players[1].Character
	const targetRoot = targetChar and getRoot(targetChar)
	const char = getChar()
	const humanoid = char and getHum(char)
	if not targetRoot or not humanoid then return end

	jerkAnim = InstanceNew("Animation")
	jerkAnim.AnimationId = "rbxassetid://95383980"
	jerkTrack = humanoid:LoadAnimation(jerkAnim)
	jerkTrack.Looped = true
	jerkTrack:Play()
	humanoid.Sit = true

	const jerkOffset = CFrame.new(0, -2.5, -0.25) * CFrame.Angles(math.pi * 0.5, 0, math.pi)
	jerkWeld = NAmanage.WeldToPlayerPart(targetRoot, jerkOffset, LocalPlayer, nil)
	if not jerkWeld then return originalIO.stopJerkUser() end
	jerkDied = NAmanage.ConnectHumanoidDeath(humanoid, originalIO.stopJerkUser)
end, true)

cmd.addRestricted({"unjerkuser", "unjorkuser", "unhandjob", "unhjob", "unhandj"}, {"unjerkuser (unjorkuser, unhandjob, unhjob, unhandj)", "Stop the jerk user action"}, function()
	originalIO.stopJerkUser()
end)

suckLOOP = nil
suckANIM = nil
suckDIED = nil
doSUCKING = nil
SUCKYSUCKY = {}
suckWeld = nil

originalIO.stopSuck = function()
	if suckWeld then suckWeld:Destroy() suckWeld = nil end
	if doSUCKING then doSUCKING:Stop() doSUCKING = nil end
	if suckANIM then suckANIM:Destroy() suckANIM = nil end
	if suckDIED then suckDIED:Disconnect() suckDIED = nil end
	for _, p in SUCKYSUCKY do pcall(function() p:Destroy() end) end
	SUCKYSUCKY = {}
	suckLOOP = nil
end

cmd.addRestricted({"suck","dicksuck"},{"suck <player> <number>","suck it"},function(h,d)
	originalIO.stopSuck()
	const speed = d or 10
	const targets = getPlr(h)
	if #targets == 0 then return end
	const targetChar = targets[1].Character
	const targetRoot = targetChar and getRoot(targetChar)
	if not targetRoot then return end

	suckANIM = InstanceNew("Animation")
	suckANIM.AnimationId = not IsR15(Services.Players.LocalPlayer) and "rbxassetid://189854234" or "rbxassetid://5918726674"
	const hum = getHum()
	if not hum then return end
	doSUCKING = hum:LoadAnimation(suckANIM)
	doSUCKING:Play(0.1,1,1)
	doSUCKING:AdjustSpeed(speed)

	const suckOffset = CFrame.new(0,-2.3,-1.3) * CFrame.Angles(0,math.pi,0)
	suckWeld = NAmanage.WeldToPlayerPart(targetRoot, suckOffset, LocalPlayer, nil)
	if not suckWeld then return originalIO.stopSuck() end
	suckDIED = NAmanage.ConnectHumanoidDeath(hum, originalIO.stopSuck)
end,true)

cmd.addRestricted({"unsuck","undicksuck"},{"unsuck","no more fun"},function()
	originalIO.stopSuck()
end)

cmd.add({"improvetextures"},{"improvetextures","Switches Textures"},function()
	opt.hiddenprop(SafeGetService("MaterialService"), "Use2022Materials", true)
end)

cmd.add({"undotextures"},{"undotextures","Switches Textures"},function()
	opt.hiddenprop(SafeGetService("MaterialService"), "Use2022Materials", false)
end)

cmd.add({"serverlist","serverlister","slist"},{"serverlist (serverlister,slist)","open the native server browser"},function()
	if type(NAmanage.ServerList_Toggle) == "function" then
		NAmanage.ServerList_Toggle()
	else
		DoNotif("Server List is unavailable.", 3, "Nameless Admin")
	end
end)

cmd.add({"keyboard"},{"keyboard","provides a keyboard gui for mobile users"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/VirtualKeyboard.lua");
end)

cmd.add({"autoclicker"},{"autoclicker","provides a autoclicker gui"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/AutoClicker.luau");
end)

cmd.add({"backpack"},{"backpack","provides a custom backpack gui"},function()
	NAmanage.RunURL("https://gitlab.com/ltseverydayyou/uuuuuuu/-/raw/main/mobileBACKPACK.lua");
end)

cmd.add({"unloadbackpack","unbackpack"},{"unloadbackpack (unbackpack)","unloads the custom backpack gui"},function()
	local env = (getgenv and getgenv()) or _G
	local unload = type(env) == "table" and rawget(env, "__NA_MobileBackpackUnload") or nil
	if type(unload) ~= "function" then
		DoNotif("Custom backpack is not loaded.", 2)
		return
	end
	local ok, err = pcall(unload)
	if ok then
		DoNotif("Custom backpack unloaded.", 2)
	else
		DoNotif("Failed to unload custom backpack: "..tostring(err), 4)
	end
end)

-- patched
cmd.addPatched({"reserveserver","privateserver","ps","rs"},{"reserveserver [code/link] [instanceId] | reserveserver debug [placeId] [seed]","Teleports to a reserved server or creates one if code is missing"},function(code,instanceArg,debugInput)
	const md5={}
	const hmac={}
	const base64={}
	do
		const T={
			0xd76aa478,0xe8c7b756,0x242070db,0xc1bdceee,0xf57c0faf,0x4787c62a,0xa8304613,0xfd469501,
			0x698098d8,0x8b44f7af,0xffff5bb1,0x895cd7be,0x6b901122,0xfd987193,0xa679438e,0x49b40821,
			0xf61e2562,0xc040b340,0x265e5a51,0xe9b6c7aa,0xd62f105d,0x02441453,0xd8a1e681,0xe7d3fbc8,
			0x21e1cde6,0xc33707d6,0xf4d50d87,0x455a14ed,0xa9e3e905,0xfcefa3f8,0x676f02d9,0x8d2a4c8a,
			0xfffa3942,0x8771f681,0x6d9d6122,0xfde5380c,0xa4beea44,0x4bdecfa9,0xf6bb4b60,0xbebfbc70,
			0x289b7ec6,0xeaa127fa,0xd4ef3085,0x04881d05,0xd9d4d039,0xe6db99e5,0x1fa27cf8,0xc4ac5665,
			0xf4292244,0x432aff97,0xab9423a7,0xfc93a039,0x655b59c3,0x8f0ccc92,0xffeff47d,0x85845dd1,
			0x6fa87e4f,0xfe2ce6e0,0xa3014314,0x4e0811a1,0xf7537e82,0xbd3af235,0x2ad7d2bb,0xeb86d391
		}
		const function add(a,b)
			const lsw=bit32.band(a,0xFFFF)+bit32.band(b,0xFFFF)
			const msw=bit32.rshift(a,16)+bit32.rshift(b,16)+bit32.rshift(lsw,16)
			return bit32.bor(bit32.lshift(msw,16),bit32.band(lsw,0xFFFF))
		end
		const function rol(x,n) return bit32.bor(bit32.lshift(x,n),bit32.rshift(x,32-n)) end
		const function F(x,y,z) return bit32.bor(bit32.band(x,y),bit32.band(bit32.bnot(x),z)) end
		const function G(x,y,z) return bit32.bor(bit32.band(x,z),bit32.band(y,bit32.bnot(z))) end
		const function H(x,y,z) return bit32.bxor(x,bit32.bxor(y,z)) end
		const function I(x,y,z) return bit32.bxor(y,bit32.bor(x,bit32.bnot(z))) end
		function md5.sum(message)
			local a,b,c,d=0x67452301,0xefcdab89,0x98badcfe,0x10325476
			const message_len=#message
			local padded_message=message.."\128"
			while #padded_message%64~=56 do
				padded_message=padded_message.."\0"
			end
			local len_bytes=""
			const len_bits=message_len*8
			for i=0,7 do
				len_bytes=len_bytes..string.char(bit32.band(bit32.rshift(len_bits,i*8),0xFF))
			end
			padded_message=padded_message..len_bytes
			for i=1,#padded_message,64 do
				const chunk=padded_message:sub(i,i+63)
				const X={}
				for j=0,15 do
					local b1,b2,b3,b4=chunk:byte(j*4+1,j*4+4)
					X[j]=bit32.bor(b1,bit32.lshift(b2,8),bit32.lshift(b3,16),bit32.lshift(b4,24))
				end
				const aa,bb,cc,dd=a,b,c,d
				const s={7,12,17,22,5,9,14,20,4,11,16,23,6,10,15,21}
				for j=0,63 do
					local f,k,si
					if j<16 then f=F(b,c,d) k=j si=j%4
					elseif j<32 then f=G(b,c,d) k=(1+5*j)%16 si=4+(j%4)
					elseif j<48 then f=H(b,c,d) k=(5+3*j)%16 si=8+(j%4)
					else f=I(b,c,d) k=(7*j)%16 si=12+(j%4) end
					local t=add(a,f)
					t=add(t,X[k])
					t=add(t,T[j+1])
					t=rol(t,s[si+1])
					const nb=add(b,t)
					a,b,c,d=d,nb,b,c
				end
				a=add(a,aa) b=add(b,bb) c=add(c,cc) d=add(d,dd)
			end
			const function to_le(n)
				local s=""
				for i=0,3 do s=s..string.char(bit32.band(bit32.rshift(n,i*8),0xFF)) end
				return s
			end
			return to_le(a)..to_le(b)..to_le(c)..to_le(d)
		end
	end
	function hmac.new(key,msg,hash_func)
		if #key>64 then key=hash_func(key) end
		local o="" local i=""
		for n=1,64 do
			const by=(n<=#key and string.byte(key,n)) or 0
			o=o..string.char(bit32.bxor(by,0x5C))
			i=i..string.char(bit32.bxor(by,0x36))
		end
		return hash_func(o..hash_func(i..msg))
	end
	do
		const b="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		function base64.encode(data)
			return ((data:gsub(".",function(x)
				local r,bv="",x:byte()
				for i=8,1,-1 do r=r..(bv%2^i-bv%2^(i-1)>0 and "1" or "0") end
				return r
			end).."0000"):gsub("%d%d%d?%d?%d?%d?",function(x)
				if #x<6 then return "" end
				local c=0
				for i=1,6 do c=c+((x:sub(i,i)=="1") and 2^(6-i) or 0) end
				return b:sub(c+1,c+1)
			end)..({"","==","="})[#data%3+1])
		end
	end
	const function isLikelyAccessCode(s)
		if not s then return false end
		if #s<20 then return false end
		if not s:match("%d$") then return false end
		if s:find("[_%-]") then return true end
		return s:find("[A-Za-z]")~=nil
	end
	const function normalizePrivateServerInput(raw)
		raw=tostring(raw or ""):match("^%s*(.-)%s*$")
		if raw=="" then return nil,nil end
		local accessPart, instancePart = raw:match("^(%S+)%s+([%w%-]+)$")
		if accessPart and instancePart and isLikelyAccessCode(accessPart) then
			return accessPart,"accessCode",instancePart
		end
		local linkCode=raw:match("[?&]privateServerLinkCode=([^&%s]+)") or raw:match("[?&]linkCode=([^&%s]+)")
		if linkCode and Services.HttpService and Services.HttpService.UrlDecode then
			local ok,decoded=pcall(function() return Services.HttpService:UrlDecode(linkCode) end)
			if ok and decoded and decoded~="" then linkCode=decoded end
		end
		if linkCode and linkCode~="" then
			return linkCode,"linkCode"
		end
		if isLikelyAccessCode(raw) then
			local explicitInstance=instanceArg and tostring(instanceArg):match("^%s*(.-)%s*$") or nil
			if explicitInstance=="" then explicitInstance=nil end
			return raw,"accessCode",explicitInstance
		end
		return raw,"seed"
	end
	const function uuidFromBytes(bytes)
		const hex={}
		for i=1,16 do
			hex[i]=Format("%02x",string.byte(bytes,i) or 0)
		end
		const s=Concat(hex,"")
		return s:sub(1,8).."-"..s:sub(9,12).."-"..s:sub(13,16).."-"..s:sub(17,20).."-"..s:sub(21,32)
	end
	const function GenerateAccessCode(placeId,seed)
		local firstBytes
		if seed and seed~="" then
			const dig=md5.sum(tostring(seed)..":"..tostring(placeId))
			const t={}
			for i=1,16 do t[i]=string.byte(dig,i) end
			t[7]=bit32.bor(bit32.band(t[7],0x0F),0x40)
			t[9]=bit32.bor(bit32.band(t[9],0x3F),0x80)
			firstBytes=string.char(Unpack(t))
		else
			const uuid={}
			for i=1,16 do uuid[i]=math.random(0,255) end
			uuid[7]=bit32.bor(bit32.band(uuid[7],0x0F),0x40)
			uuid[9]=bit32.bor(bit32.band(uuid[9],0x3F),0x80)
			firstBytes=""
			for i=1,16 do firstBytes=firstBytes..string.char(uuid[i]) end
		end
		local pid=placeId
		local placeIdBytes=""
		for _=1,8 do placeIdBytes=placeIdBytes..string.char(pid%256) pid=math.floor(pid/256) end
		const content=firstBytes..placeIdBytes
		const key="e4Yn8ckbCJtw2sv7qmbg"
		const sig=hmac.new(key,content,md5.sum)
		local final=base64.encode(sig..content)
		final=final:gsub("%+","-"):gsub("/","_")
		local pad=0
		final=final:gsub("=",function() pad=pad+1 return "" end)
		return final..tostring(pad),uuidFromBytes(firstBytes)
	end
	const function buildLaunchParams(placeInfo,accessCode,variant)
		const pid=placeInfo and placeInfo.PlaceId or game.PlaceId
		const instanceId=placeInfo and placeInfo.GeneratedInstanceId
		if variant=="linkOnly" then
			return {linkCode=accessCode}
		elseif variant=="accessPlace" then
			return {placeId=pid,accessCode=accessCode}
		elseif variant=="accessOnly" then
			return {accessCode=accessCode}
		elseif variant=="reservedPlace" then
			return {placeId=pid,reservedServerAccessCode=accessCode}
		elseif variant=="reservedOnly" then
			return {reservedServerAccessCode=accessCode}
		elseif variant=="instancePlace" then
			return {placeId=pid,gameInstanceId=instanceId}
		elseif variant=="instanceOnly" then
			return {gameInstanceId=instanceId}
		elseif variant=="instanceAccess" then
			return {placeId=pid,gameInstanceId=instanceId,accessCode=accessCode}
		elseif variant=="instanceReserved" then
			return {placeId=pid,gameInstanceId=instanceId,reservedServerAccessCode=accessCode}
		elseif variant=="instanceLink" then
			return {placeId=pid,gameInstanceId=instanceId,linkCode=accessCode}
		end
		return {placeId=pid,linkCode=accessCode}
	end
	const function encodeDebugPayload(placeInfo,accessCode,codeKind,variant)
		const launchParams=buildLaunchParams(placeInfo,accessCode,variant)
		const events={}
		for _,event in (NAStuff.ExperienceDebugEvents or {}) do
			events[#events+1]={t=event.t,name=event.name,values=event.values}
		end
		const payload={
			mode="reserveserver",
			variant=variant,
			codeKind=codeKind,
			placeId=placeInfo and placeInfo.PlaceId or game.PlaceId,
			gameInstanceId=placeInfo and placeInfo.GeneratedInstanceId or nil,
			accessCode=accessCode,
			launchParams=launchParams,
			jobId=tostring(game.JobId or ""),
			currentPlaceId=game.PlaceId,
			gameId=game.GameId,
			events=events,
		}
		local okSnapshot,snapshotText=NAmanage.ExperienceDebugSnapshot("Reserved server copy debug")
		if okSnapshot then
			payload.snapshot=snapshotText
		end
		local okJson,json=pcall(function()
			return Services.HttpService:JSONEncode(payload)
		end)
		if okJson then
			return json
		end
		return NAmanage.ExperienceDebugValue(payload)
	end
	const function copyDebugPayload(placeInfo,accessCode,codeKind,variant)
		const payload=encodeDebugPayload(placeInfo,accessCode,codeKind,variant)
		if type(setclipboard)=="function" then
			local ok,err=pcall(setclipboard,payload)
			if ok then
				DoNotif("Reserved server debug payload copied.",4)
				return true
			end
			DoNotif("Clipboard failed: "..tostring(err),4)
		else
			DoNotif(payload,8)
		end
		return false
	end
	const function attemptTeleport(placeInfo,accessCode,codeKind,variant,opts)
		variant=variant or "linkPlace"
		opts=type(opts)=="table" and opts or {}
		if variant:find("instance") and not (placeInfo and placeInfo.GeneratedInstanceId) then
			DoNotif("No generated instance id is available for this code. Generate a new code without pasting one first.",5)
			return
		end
		const launchParams=buildLaunchParams(placeInfo,accessCode,variant)
		NAmanage.ExperienceDebugConnect()
		NAmanage.ExperienceDebugSnapshot("Before "..variant)
		const launchOpts={
			placeName = placeInfo and placeInfo.Name or nil;
			action = "JOINING RESERVED SERVER";
			detail = codeKind == "linkCode" and "Using reserved server link code" or "Using reserved server access code";
		}
		if opts.source then launchOpts.source=opts.source end
		if opts.callback then launchOpts.callback=opts.callback end
		local ok,err=NAmanage.LaunchExperience(launchParams,launchOpts)
		if ok then
			DoNotif(Format("LaunchExperience %s using %s: %s",variant,codeKind=="linkCode" and "link code" or "access code",accessCode),4)
			Spawn(function()
				Wait(1)
				NAmanage.ExperienceDebugSnapshot("After "..variant.." +1s")
				if opts.copyAfter then
					copyDebugPayload(placeInfo,accessCode,codeKind,variant)
				end
				Wait(4)
				NAmanage.ExperienceDebugSnapshot("After "..variant.." +5s")
				if opts.copyAfter5 then
					copyDebugPayload(placeInfo,accessCode,codeKind,variant)
				end
			end)
		else
			DoNotif("LaunchExperience "..variant.." failed: "..tostring(err),5)
			NAmanage.ExperienceDebugSnapshot("Failed "..variant)
		end
	end
	const function copyCode(accessCode)
		if setclipboard then setclipboard(accessCode) DoNotif("Reserved server code copied to clipboard") return true end
		DoNotif("Clipboard unavailable")
		return false
	end
	const codeMode=Lower(tostring(code or ""))
	const debugMode=codeMode=="debug" or codeMode=="debugrun"
	const debugRun=codeMode=="debugrun"
	const debugPlaceId=debugMode and (tonumber(instanceArg) or PlaceId) or nil
	local providedRaw
	if debugMode then
		providedRaw=debugInput and tostring(debugInput) or nil
		instanceArg=nil
	else
		providedRaw=code and tostring(code) or nil
	end
	if providedRaw and #providedRaw<1 then providedRaw=nil end
	const assetService=SafeGetService("AssetService")
	local places={}
	local fetchErr
	if debugMode then
		places[#places+1]={Name=Format("Debug Place %d",debugPlaceId),PlaceId=debugPlaceId}
	elseif assetService then
		local ok,pages=pcall(function() return __lt.cm("AssetService", "GetGamePlacesAsync") end)
		if ok and pages then
			while true do
				for _,place in pages:GetCurrentPage() do
					places[#places+1]={Name=place.Name or "",PlaceId=place.PlaceId}
				end
				if pages.IsFinished then break end
				local advOk,advErr=pcall(function() pages:AdvanceToNextPageAsync() end)
				if not advOk then fetchErr=advErr break end
			end
		else
			fetchErr=pages
		end
	else
		fetchErr="AssetService unavailable"
	end
	const marketplace=SafeGetService("MarketplaceService")
	local currentPlaceName=Format("Place %d",game.PlaceId)
	if marketplace then
		local ok,info=pcall(function() return __lt.cm("MarketplaceService", "GetProductInfo", game.PlaceId) end)
		if ok and info and info.Name and info.Name~="" then currentPlaceName=info.Name end
	end
	const seen,processed={},{}
	for _,info in places do
		if info.PlaceId and not seen[info.PlaceId] then
			seen[info.PlaceId]=true
			if not info.Name or info.Name=="" then info.Name=Format("Place %d",info.PlaceId) end
			processed[#processed+1]=info
		end
	end
	places=processed
	if debugMode then
		-- Keep debug mode focused on the requested place id.
	elseif not seen[game.PlaceId] then
		Insert(places,1,{Name=currentPlaceName,PlaceId=game.PlaceId})
	else
		for _,info in places do if info.PlaceId==game.PlaceId then info.Name=currentPlaceName break end end
	end
	if fetchErr then DoNotif("Some places may be missing: "..tostring(fetchErr)) end
	const function resolveName(info) return (info and info.Name and info.Name~="") and info.Name or Format("Place %d",info and info.PlaceId or game.PlaceId) end
	const function showOptions(selectedInfo)
		if not selectedInfo then DoNotif("Invalid place selection") return end
		local codeToUse,codeKind,providedInstanceId=normalizePrivateServerInput(providedRaw)
		local generatedInstanceId
		if codeKind=="seed" then
			codeToUse,generatedInstanceId=GenerateAccessCode(selectedInfo.PlaceId,codeToUse)
			codeKind="accessCode"
		elseif not codeToUse then
			codeToUse,generatedInstanceId=GenerateAccessCode(selectedInfo.PlaceId,nil)
			codeKind="accessCode"
		end
		selectedInfo.GeneratedInstanceId=generatedInstanceId or providedInstanceId
		const instanceIdToUse=selectedInfo.GeneratedInstanceId
		const defaultVariant=instanceIdToUse and "instanceAccess" or "linkPlace"
		const placeLabel=resolveName(selectedInfo)
		const description=Format("Place: %s\nPlaceId: %d\n%s: %s%s",placeLabel,selectedInfo.PlaceId,codeKind=="linkCode" and "LinkCode" or "AccessCode",codeToUse,instanceIdToUse and ("\nGameInstanceId: "..instanceIdToUse) or "")
		const buttons={}
		const function defaultJoin(opts)
			if codeKind=="accessCode" and not instanceIdToUse then
				DoNotif("Pasted access codes need a gameInstanceId. Use: reserveserver <accessCode> <gameInstanceId>",6)
				return
			end
			attemptTeleport(selectedInfo,codeToUse,codeKind,defaultVariant,opts)
		end
		const function copyCurrentDebug()
			copyDebugPayload(selectedInfo,codeToUse,codeKind,defaultVariant)
		end
		const function addVariantButton(text,variant,opts)
			opts=type(opts)=="table" and opts or {}
			if variant:find("instance",1,true) and not instanceIdToUse then
				return
			end
			buttons[#buttons+1]={Text=text,Callback=function()
				attemptTeleport(selectedInfo,codeToUse,codeKind,variant,opts)
			end}
		end
		buttons[#buttons+1]={Text="Copy & Join",Callback=function() copyCode(codeToUse) defaultJoin() end}
		buttons[#buttons+1]={Text=instanceIdToUse and "Join instance + access" or "Join linkCode",Callback=defaultJoin}
		buttons[#buttons+1]={Text="Copy debug payload",Callback=copyCurrentDebug}
		addVariantButton("Join linkCode","linkPlace")
		addVariantButton("Join link FromSource","linkPlace",{source="NamelessAdminReserveServer"})
		addVariantButton("Join link Callback","linkPlace",{source="NamelessAdminReserveServer",callback=function(...)
			NAmanage.ExperienceDebugRecord("Launch callback",NAmanage.ExperienceDebugValue({...}))
			NAmanage.ExperienceDebugSnapshot("Launch callback")
		end})
		addVariantButton("Try link only","linkOnly")
		addVariantButton("Try access + place","accessPlace")
		addVariantButton("Try access only","accessOnly")
		addVariantButton("Try reserved + place","reservedPlace")
		addVariantButton("Try reserved only","reservedOnly")
		addVariantButton("Try instance + place","instancePlace")
		addVariantButton("Try instance only","instanceOnly")
		addVariantButton("Try instance + access","instanceAccess")
		addVariantButton("Try instance + reserved","instanceReserved")
		addVariantButton("Try instance + link","instanceLink")
		buttons[#buttons+1]={Text="Debug snapshot",Callback=function() NAmanage.ExperienceDebugConnect() NAmanage.ExperienceDebugSnapshot("Reserved server debug") end}
		if debugMode then
			buttons[#buttons+1]={Text="Copy code + id",Callback=function()
				const text=Format("%s %s",tostring(codeToUse),tostring(instanceIdToUse or ""))
				if type(setclipboard)=="function" then
					pcall(setclipboard,text)
					DoNotif("Reserved server code/id copied.",4)
				else
					DoNotif(text,8)
				end
			end}
		end
		buttons[#buttons+1]={Text="Cancel",Callback=function() DoNotif("Cancelled reserved server request") end}
		Popup({Title="Reserved Server Ready",Description=description,Buttons=buttons})
		if debugRun then
			copyCurrentDebug()
			defaultJoin({copyAfter=true,copyAfter5=true})
		end
	end
	const buttons={}
	for _,info in places do
		const label=Format("%s (%d)",resolveName(info),info.PlaceId)
		buttons[#buttons+1]={Text=label,Callback=function() showOptions(info) end}
	end
	buttons[#buttons+1]={Text="Cancel",Callback=function() DoNotif("Cancelled reserved server request") end}
	Popup({Title="Select Place",Description=debugMode and "Debug mode: choose the generated test target." or (providedRaw and "Choose the place for the reserved server code." or "Choose a place to create a reserved server."),Buttons=buttons})
end)

HumanModCons = {}

ToolLoopCons = {}
MultiToolCons = {}

originalIO.stopEquipToolLoop=function(silent)
	if ToolLoopCons.loop then
		ToolLoopCons.loop:Disconnect()
		ToolLoopCons.loop = nil
	end
	NAlib.disconnect("equiptool_loop")

	if not silent then
		if ToolLoopCons.display then
			DoNotif(Format("Loop equip disabled for \"%s\".", ToolLoopCons.display), 2)
		else
			DoNotif("Loop equip disabled.", 2)
		end
	end

	ToolLoopCons.filter = nil
	ToolLoopCons.display = nil
	ToolLoopCons.warned = nil
end

originalIO.gatherPlayerTools=__NA_SPLIT_LAZY("part-015.lua", 133899, 134564, 0, "NA-split/common/part-015.lua:4017")

originalIO.safeToolImage=function(inst, props)
	for _, propName in props do
		local ok, value = pcall(function()
			return inst[propName]
		end)
		if ok then
			if typeof(value) == "number" then
				value = "rbxassetid://"..value
			end
			if typeof(value) == "string" and value ~= "" then
				return value
			end
		end
	end
end

originalIO.findToolImage=__NA_SPLIT_LAZY("part-015.lua", 134940, 135930, 0, "NA-split/common/part-015.lua:4069")

originalIO.findToolByName=function(tools, query)
	if type(query) ~= "string" or query == "" then
		return nil
	end

	const lowerQuery = Lower(query)
	local partial
	for _, tool in tools do
		const lowerName = Lower(tool.Name)
		if lowerName == lowerQuery then
			return tool
		end
		if not partial and lowerName:find(lowerQuery, 1, true) then
			partial = tool
		end
	end
	return partial
end

originalIO.equipToolInstance=__NA_SPLIT_LAZY("part-015.lua", 136376, 137623, 0, "NA-split/common/part-015.lua:4119")

originalIO.buildToolButtons=function(tools, action)
	const buttons = {}
	for _, toolRef in tools do
		const imageId = originalIO.findToolImage(toolRef) or ""
		const toolName = toolRef.Name
		buttons[#buttons + 1] = {
			Text = toolName,
			Image = imageId,
			Callback = function()
				action(toolRef)
			end
		}
	end
	buttons[#buttons + 1] = { Text = "Cancel", Callback = function() end }
	return buttons
end

originalIO.startLoopForTool=__NA_SPLIT_LAZY("part-015.lua", 138085, 139525, 0, "NA-split/common/part-015.lua:4190")

originalIO.stopMultiTool=__NA_SPLIT_LAZY("part-015.lua", 139555, 140157, 0, "NA-split/common/part-015.lua:4248")
