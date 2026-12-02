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
		if bound ~= frame then
			NAgui.menu(frame)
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
		const function closeIfHidden()
			if not self.gui.Visible and NAmanage.GetAttr(self.gui, "NAMenuMinimized") ~= true then self:close() end
		end
		self:bind(self.gui:GetPropertyChangedSignal("Visible"), closeIfHidden)
		self:bind(self.gui:GetAttributeChangedSignal(NAmanage.GetSessionAttrKey("NAMenuMinimized")), closeIfHidden)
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
		NAgui.setWindowVisible(liveWin.gui, true)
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
		if NAgui.isWindowOpen(frame) then
			NAgui.closeWindow(frame)
			return true
		end
		return open()
	end

	NAmanage.RegisterUnloadCleanup("market_windows", function()
		if liveWin then liveWin:close() end
	end)

	cmd.register({
		name = "devproducts",
		aliases = { "products" },
		description = "Open the Products tab, capture prompts, and send fake purchase completion signals",
		usage = "devproducts [id] (products)",
		callback = function(id)
			open("product", id)
		end,
	})

	cmd.register({
		name = "gamepasses",
		aliases = { "passes" },
		description = "Open the Game Passes tab, capture prompts, and send fake purchase completion signals",
		usage = "gamepasses [id] (passes)",
		callback = function(id)
			open("pass", id)
		end,
	})
end

cmd.register({
	name = "listen",
	description = "Listen to your target's voice chat",
	usage = "listen <player>",
	requiresArguments = true,
	callback = function(plr)
		const trg = getPlr(plr)

		for _, plr in next, trg do
			const Root = getRoot(plr.Character)
			if Root then
				__lt.cm("SoundService", "SetListener", Enum.ListenerType.ObjectPosition, Root)
			end
		end
	end,
})

cmd.register({
	name = "vcworld",
	aliases = { "vcdefault" },
	description = "Toggle default spatial voice routing",
	usage = "vcworld <on/off>",
	requiresArguments = true,
	callback = function(mode)
		const vcs = SafeGetService("VoiceChatService")
		const m = Lower(tostring(mode or ""))
		if m ~= "on" and m ~= "off" then
			DoNotif("Usage: vcworld <on/off>",2)
			return
		end
		const target = (m == "on")
		NAlib.setProperty(vcs,"EnableDefaultVoice",target)
	end,
})

cmd.register({
	name = "unlisten",
	description = "Stops listening",
	callback = function()
		__lt.cm("SoundService", "SetListener", Enum.ListenerType.Camera)
	end,
})

cmd.register({
	name = "gear",
	description = "This is client sided and will probably not work",
	usage = "gear [id]",
	callback = function(assetId)
		assetId = tostring(assetId or ""):match("%d+")
		if not assetId or assetId == "" then
			DoNotif("Please provide a gear asset ID.", 3)
			return
		end

		local ok, objects = pcall(function()
			return game:GetObjects("rbxassetid://"..assetId)
		end)
		if not ok or not objects or #objects == 0 then
			DoNotif("Failed to load gear "..assetId, 3)
			return
		end

		local gear
		for _, object in objects do
			if typeof(object) == "Instance" then
				if object:IsA("Tool") then
					gear = object
					break
				end

				const nestedTool = object:FindFirstChildWhichIsA("Tool", true)
				if nestedTool then
					gear = nestedTool
					break
				end
			end
		end

		if not gear then
			DoNotif("Asset "..assetId.." did not contain a gear tool.", 3)
			return
		end

		const backpack = getBp()
		if not backpack then
			DoNotif("Unable to access your backpack.", 3)
			return
		end

		gear.Parent = backpack
	end,
})

if IsOnPC then
	cmd.register({
		name = "lockmouse",
		aliases = { "lockm" },
		description = "Default Mouse Behaviour (idk any description)",
		usage = "lockmouse (lockm)",
		callback = function()
			NAgui.doModal(false)
		end,
	})
	cmd.register({
		name = "unlockmouse",
		aliases = { "unlockm" },
		description = "Unlocks your mouse (fr this time)",
		usage = "unlockmouse (unlockm)",
		callback = function()
			NAgui.doModal(true)
		end,
	})
	cmd.register({
		name = "lockmouse2",
		aliases = { "lockm2" },
		description = "Locks your mouse in the center",
		usage = "lockmouse2 (lockm2)",
		callback = function()
			Services.UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		end,
	})

	cmd.register({
		name = "unlockmouse2",
		aliases = { "unlockm2" },
		description = "Unlocks your mouse",
		usage = "unlockmouse2 (unlockm2)",
		callback = function()
			Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end,
	})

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
	NAStuff.MouseTools.captureDefaults = function()
		NAStuff.MouseTools.captureDefault("MouseIconEnabled", function()
			return Services.UserInputService.MouseIconEnabled
		end)
		NAStuff.MouseTools.captureDefault("MouseBehavior", function()
			return Services.UserInputService.MouseBehavior
		end)
		NAStuff.MouseTools.captureDefault("MouseIcon", function()
			NAStuff.MouseTools.getMouse()
			if NAStuff.MouseTools.mouse then
				return NAStuff.MouseTools.mouse.Icon
			end
			return Services.UserInputService.MouseIcon
		end)
		NAStuff.MouseTools.captureDefault("OverrideMouseIconBehavior", function()
			return Services.UserInputService.OverrideMouseIconBehavior
		end)
		NAStuff.MouseTools.captureDefault("NAModal", function()
			if not NAUIMANAGER or not NAUIMANAGER.ModalFixer then
				error("NA modal is unavailable")
			end
			return NAUIMANAGER.ModalFixer.Modal
		end)
	end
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
	NAStuff.MouseTools.applyCurrent = function()
		if NAStuff.MouseTools.mode == nil then
			return
		end
		pcall(function()
			if Services.UserInputService.OverrideMouseIconBehavior ~= Enum.OverrideMouseIconBehavior.ForceShow then
				Services.UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceShow
			end
		end)
		pcall(function()
			if Services.UserInputService.MouseIconEnabled ~= true then
				Services.UserInputService.MouseIconEnabled = true
			end
		end)
		if NAStuff.MouseTools.mode == "reset" then
			pcall(function()
				if Services.UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
					Services.UserInputService.MouseBehavior = Enum.MouseBehavior.Default
				end
			end)
		end
		if NAStuff.MouseTools.mode == "reset" then
			pcall(function()
				if Services.UserInputService.MouseIcon ~= "" then
					Services.UserInputService.MouseIcon = ""
				end
			end)
			pcall(function()
				NAStuff.MouseTools.getMouse()
				if NAStuff.MouseTools.mouse and NAStuff.MouseTools.mouse.Icon ~= "" then
					NAStuff.MouseTools.mouse.Icon = ""
				end
			end)
		end
	end
	NAStuff.MouseTools.start = function(mode, successMessage)
		NAStuff.MouseTools.captureDefaults()
		NAStuff.MouseTools.stop()
		if mode ~= "reset" then
			NAStuff.MouseTools.restoreIcon()
		end
		if mode == "visible" then
			NAStuff.MouseTools.restoreProperty("MouseBehavior", function(value)
				Services.UserInputService.MouseBehavior = value
			end)
			NAStuff.MouseTools.restoreProperty("NAModal", function(value)
				NAStuff.MouseTools.setModal(value)
			end)
		else
			NAStuff.MouseTools.setModal(true)
		end
		NAStuff.MouseTools.mode = mode
		NAStuff.MouseTools.applyCurrent()
		NAStuff.MouseTools.bindOK, NAStuff.MouseTools.bindError = pcall(Services.RunService.BindToRenderStep, Services.RunService, NAStuff.MouseTools.bindName, Enum.RenderPriority.Last.Value + 1, NAStuff.MouseTools.applyCurrent)
		if not NAStuff.MouseTools.bindOK then
			NAStuff.MouseTools.mode = nil
			DoNotif("Mouse command failed: "..tostring(NAStuff.MouseTools.bindError), 3, "Mouse Tools")
			return false
		end
		DoNotif(successMessage, 2, "Mouse Tools")
		return true
	end
	NAStuff.MouseTools.restore = function(notify)
		NAStuff.MouseTools.stop()
		NAStuff.MouseTools.mode = nil
		NAStuff.MouseTools.restored = 0
		if NAStuff.MouseTools.restoreProperty("OverrideMouseIconBehavior", function(value)
			Services.UserInputService.OverrideMouseIconBehavior = value
		end) then
			NAStuff.MouseTools.restored += 1
		end
		if NAStuff.MouseTools.restoreProperty("NAModal", function(value)
			NAStuff.MouseTools.setModal(value)
		end) then
			NAStuff.MouseTools.restored += 1
		end
		if NAStuff.MouseTools.restoreProperty("MouseIconEnabled", function(value)
			Services.UserInputService.MouseIconEnabled = value
		end) then
			NAStuff.MouseTools.restored += 1
		end
		if NAStuff.MouseTools.restoreProperty("MouseBehavior", function(value)
			Services.UserInputService.MouseBehavior = value
		end) then
			NAStuff.MouseTools.restored += 1
		end
		if NAStuff.MouseTools.restoreIcon() then
			NAStuff.MouseTools.restored += 1
		end
		table.clear(NAStuff.MouseTools.defaults)
		if notify ~= false then
			if NAStuff.MouseTools.restored > 0 then
				DoNotif("Restored the saved game cursor state", 2, "Mouse Tools")
			else
				DoNotif("No saved cursor state is available", 2, "Mouse Tools")
			end
		end
	end

	NAmanage.RegisterUnloadCleanup("mouse_tools_restore", function()
		NAStuff.MouseTools.restore(false)
	end, 100)

	cmd.register({
		name = "cursorvisible",
		aliases = { "mousevisible" },
		description = "Forces the mouse cursor to remain visible without changing its lock mode",
		usage = "cursorvisible (mousevisible)",
		callback = function()
			NAStuff.MouseTools.start("visible", "Mouse cursor visibility is now enforced")
		end,
	})

	cmd.register({
		name = "cursorfree",
		aliases = { "mousefree" },
		description = "Forces the mouse cursor to remain visible and unlocked",
		usage = "cursorfree (mousefree)",
		callback = function()
			NAStuff.MouseTools.start("free", "Mouse cursor is now visible and unlocked")
		end,
	})

	cmd.register({
		name = "cursorreset",
		aliases = { "mousereset" },
		description = "Forces Roblox's default visible and unlocked cursor",
		usage = "cursorreset (mousereset)",
		callback = function()
			NAStuff.MouseTools.start("reset", "Roblox's default cursor is now enforced")
		end,
	})

	cmd.register({
		name = "cursorrestore",
		aliases = { "mouserestore" },
		description = "Stops cursor enforcement and restores the saved game cursor state",
		usage = "cursorrestore (mouserestore)",
		callback = function()
			NAStuff.MouseTools.restore(true)
		end,
	})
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

NAmanage.AcquireWeldReplicationRoot = function(Root)
	local Character = Root.Parent
	if Character then
		for _, accessory in Character:QueryDescendants("Accessory") do
			local constraint = accessory:FindFirstChildWhichIsA("RigidConstraint", true)
			if constraint and constraint.Enabled then
				constraint.Enabled = false
				task.delay(0.05, function()
					if constraint.Parent then
						constraint.Enabled = true
					end
				end)
			end
		end
	end

	NAStuff.weldReplicationState = NAStuff.weldReplicationState or setmetatable({}, { __mode = "k" })
	local states = NAStuff.weldReplicationState
	local state = states[Root]
	if not state then
		state = { Users = 0 }
		local getter = gethiddenproperty or get_hidden_property or gethiddenprop or get_hidden_prop
		if type(getter) == "function" then
			local ok, value = pcall(getter, Root, "PhysicsRepRootPart")
			if ok then
				state.Part = value
				state.HasPart = true
			end
			ok, value = pcall(getter, Root, "PhysicsRepRootRef")
			if ok then
				state.Reference = value
				state.HasReference = true
			end
		end
		states[Root] = state
	end
	state.Users += 1
	return state
end

NAmanage.ReleaseWeldReplicationRoot = function(Root, state)
	if not state or state.Users <= 0 then return end
	state.Users -= 1
	if state.Users > 0 then return end
	local states = NAStuff.weldReplicationState
	if not states or states[Root] ~= state then return end
	states[Root] = nil

	local setter = (opt and opt.hiddenprop) or sethiddenproperty or set_hidden_property or set_hidden_prop
	if type(setter) ~= "function" then return end
	if state.HasPart then
		pcall(setter, Root, "PhysicsRepRootPart", state.Part)
	else
		pcall(setter, Root, "PhysicsRepRootPart", Root)
	end
	if state.HasReference then
		pcall(setter, Root, "PhysicsRepRootRef", state.Reference)
	elseif InstanceHandle then
		local ok, reference = pcall(function()
			return InstanceHandle.new(Root)
		end)
		if ok then
			pcall(setter, Root, "PhysicsRepRootRef", reference)
		end
	end
end

NAmanage.WeldToPlayerPart = NAmanage.WeldToPlayerPart or function(TargetPart, Offset, Speaker, AnimationId)
	local Character = Speaker == LocalPlayer and getChar() or getPlrChar(Speaker)
	if not Character then return nil end

	local Root = getRoot(Character)
	local Humanoid = getHum(Character)
	if not Root or not Humanoid then return nil end

	local AnimTrack = nil
	if AnimationId then
		local Animator = Character:FindFirstChildWhichIsA("Animator", true)
		if Animator then
			local Animation = InstanceNew("Animation")
			Animation.AnimationId = "rbxassetid://" .. tostring(AnimationId)
			AnimTrack = Animator:LoadAnimation(Animation)
			AnimTrack:Play()
		end
	end

	local Weld = { Connected = true }
	local Connection = nil
	local Destroyed = false
	local replicationState = NAmanage.AcquireWeldReplicationRoot(Root)
	NAStuff.weldState = NAStuff.weldState or setmetatable({}, { __mode = "k" })
	const states = NAStuff.weldState
	local state = states[Root]
	if not state then
		state = {
			Users = 0;
			Parts = {};
		}
		states[Root] = state
	end
	state.Users += 1

	for _, v in Character:GetDescendants() do
		if v:IsA("BasePart") then
			if not state.Parts[v] then
				state.Parts[v] = {
					CanCollide = v.CanCollide;
					Massless = v.Massless;
				}
			end
			v.CanCollide = false
			v.Massless = true
		end
	end

	Connection = Services.RunService.Heartbeat:Connect(function()
		if Destroyed then return end
		if not Character.Parent or not TargetPart.Parent then
			Weld:Destroy()
			return
		end

		Root.CFrame = TargetPart.CFrame * Offset
		Root.AssemblyLinearVelocity = Vector3.zero
		Root.AssemblyAngularVelocity = Vector3.zero

		NAmanage.SetWeldReplicationRoot(Root, TargetPart)
	end)

	function Weld:Destroy()
		if Destroyed then return end
		Destroyed = true
		Weld.Connected = false

		if Connection then
			Connection:Disconnect()
			Connection = nil
		end
		if AnimTrack then
			AnimTrack:Stop()
			AnimTrack:Destroy()
			AnimTrack = nil
		end

		NAmanage.ReleaseWeldReplicationRoot(Root, replicationState)
		state.Users -= 1
		if state.Users <= 0 then
			if states[Root] == state then
				states[Root] = nil
			end
			for part, props in state.Parts do
				if part and part.Parent then
					pcall(function()
						part.CanCollide = props.CanCollide
						part.Massless = props.Massless
					end)
				end
			end
			state.Parts = {}
		end

		if Root and Root.Parent then
			Root.AssemblyLinearVelocity = Vector3.zero
			Root.AssemblyAngularVelocity = Vector3.zero
		end
	end

	Weld.Disconnect = Weld.Destroy
	return Weld
end

platformParts = {}
headsitWeld = nil

function stopHeadSit(launchHumanoid)
	NAStuff.headsitActive = false
	NAStuff.headsitToken = (tonumber(NAStuff.headsitToken) or 0) + 1

	NAlib.disconnect("headsit_follow")
	NAlib.disconnect("headsit_died")
	NAlib.disconnect("headsit_jump")
	NAlib.disconnect("headsit_state")

	if headsitWeld then
		headsitWeld:Destroy()
		headsitWeld = nil
	end

	for _, part in platformParts do
		pcall(function()
			part:Destroy()
		end)
	end
	platformParts = {}

	const char = getChar()
	const hum = char and getHum(char)
	if hum then
		hum.Sit = false
		if launchHumanoid then
			NAmanage.LaunchHumanoid(hum, getRoot(char))
		end
	end
end

NAmanage.RegisterUnloadCleanup("headsit_cleanup", function()
	stopHeadSit(false)
end, 60)

cmd.register({
	name = "headsit",
	description = "Sit on a player or NPC's head",
	usage = "headsit <player|npc:filter>",
	requiresArguments = true,
	callback = function(...)
		const query = Concat({...}, " ")
		const targets = getPlr(query)
		const plr = targets and targets[1]
		if not plr then return end

		stopHeadSit(false)

		const char = getChar()
		const hum = char and getHum(char)
		const targetChar = NAmanage.PlayerArgChar(plr)
		const targetHead = targetChar and getHead(targetChar)
		if not char or not char.Parent
			or not hum or not hum.Parent or hum.Health <= 0
			or not targetHead or not targetHead.Parent then
			return
		end

		NAStuff.headsitActive = true
		hum.Sit = true
		headsitWeld = NAmanage.WeldToPlayerPart(targetHead, CFrame.new(0, 1.6, 0.4), LocalPlayer, nil)
		if not headsitWeld then
			NAStuff.headsitActive = false
			hum.Sit = false
			return
		end

		NAlib.connect("headsit_died", NAmanage.ConnectHumanoidDeath(hum, function()
			stopHeadSit(false)
		end))
		NAlib.connect("headsit_jump", hum:GetPropertyChangedSignal("Jump"):Connect(function()
			if hum.Jump then
				stopHeadSit(false)
			end
		end))
		NAlib.connect("headsit_state", hum.StateChanged:Connect(function(_, state)
			if state == Enum.HumanoidStateType.Jumping then
				stopHeadSit(false)
			end
		end))
	end,
})

cmd.register({
	name = "unheadsit",
	description = "Stop the headsit command.",
	callback = function()
		stopHeadSit(true)
	end,
})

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

cmd.register({
	name = "piggyback",
	aliases = { "pback" },
	description = "Attach to a player's back while sitting",
	usage = "piggyback <player> (pback)",
	requiresArguments = true,
	callback = function(...)
		const query = Concat({...}, " ")
		const targets = getPlr(query)
		const plr = targets and targets[1]
		if not plr then return end

		stopPiggyback()

		const char = getChar()
		const hum = char and getHum(char)
		const targetChar = NAmanage.PlayerArgChar(plr)
		const targetPart = targetChar and (
			targetChar:FindFirstChild("UpperTorso")
			or targetChar:FindFirstChild("Torso")
			or getRoot(targetChar)
		)
		if not char or not char.Parent
			or not hum or not hum.Parent or hum.Health <= 0
			or not targetPart or not targetPart.Parent then
			return
		end

		hum.Sit = true
		piggybackWeld = NAmanage.WeldToPlayerPart(targetPart, CFrame.new(0, 0.25, 1.15) * CFrame.Angles(0, math.pi, 0), LocalPlayer, nil)
		if not piggybackWeld then
			hum.Sit = false
			return
		end

		NAlib.connect("piggyback_died", NAmanage.ConnectHumanoidDeath(hum, function()
			stopPiggyback()
		end))
		NAlib.connect("piggyback_jump", hum:GetPropertyChangedSignal("Jump"):Connect(function()
			if hum.Jump then
				stopPiggyback()
			end
		end))
		NAlib.connect("piggyback_state", hum.StateChanged:Connect(function(_, state)
			if state == Enum.HumanoidStateType.Jumping then
				stopPiggyback()
			end
		end))
	end,
})

cmd.register({
	name = "unpiggyback",
	aliases = { "unpback" },
	description = "Stop piggybacking a player",
	usage = "unpiggyback (unpback)",
	callback = function()
		stopPiggyback()
	end,
})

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

NAmanage.wallTpTop = function(part, hit)
	if not (NAmanage.wallTpValidPart(part) and hit and hit.Position) then
		return nil
	end

	const cf = part.CFrame
	const sz = part.Size
	const topY = part.Position.Y + (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z) * 0.5
	const params = RaycastParams.new()
	const ok = pcall(function()
		params.FilterType = Enum.RaycastFilterType.Include
	end)
	if not ok then
		pcall(function()
			params.FilterType = Enum.RaycastFilterType.Whitelist
		end)
	end
	NAmanage.wallTpCollideRay(params)
	params.FilterDescendantsInstances = { part }
	params.IgnoreWater = true

	const points = {}
	const used = {}
	const function addPoint(v)
		if typeof(v) ~= "Vector3" then
			return
		end
		const key = Format("%.2f:%.2f", v.X, v.Z)
		if not used[key] then
			used[key] = true
			points[#points + 1] = v
		end
	end

	const function addAxis(axis, dist)
		axis = NAmanage.wallTpFlat(axis)
		if not axis then
			return
		end
		addPoint(hit.Position + axis * dist)
		addPoint(hit.Position - axis * dist)
		addPoint(hit.Position + axis * (dist * 2))
		addPoint(hit.Position - axis * (dist * 2))
	end

	const n = NAmanage.wallTpFlat(hit.Normal)
	const step = math.clamp(math.max(sz.X, sz.Z, sz.Y) * 0.04, 0.2, 1.75)
	addPoint(hit.Position)
	if n then
		addPoint(hit.Position - n * step)
		addPoint(hit.Position + n * step)
		addPoint(hit.Position - n * (step * 2))
	end
	addAxis(cf.RightVector, step)
	addAxis(cf.LookVector, step)
	addAxis(cf.UpVector, step)

	local bestPos, bestY
	const y = math.max(48, sz.Magnitude + 12)
	for _, point in points do
		const res = Services.Workspace:Raycast(Vector3.new(point.X, topY + y, point.Z), Vector3.new(0, -(y * 2 + 8), 0), params)
		if res and res.Position and res.Instance == part then
			const ry = res.Position.Y
			if not bestY or ry > bestY then
				bestPos = res.Position
				bestY = ry
			end
		end
	end

	if bestPos and bestY then
		return bestPos, bestY
	end

	const localHit = cf:PointToObjectSpace(hit.Position)
	const clampX = math.clamp(localHit.X, -sz.X * 0.5, sz.X * 0.5)
	const clampY = math.clamp(localHit.Y, -sz.Y * 0.5, sz.Y * 0.5)
	const clampZ = math.clamp(localHit.Z, -sz.Z * 0.5, sz.Z * 0.5)
	const candidates = {
		Vector3.new(clampX, sz.Y * 0.5, clampZ),
		Vector3.new(clampX, clampY, sz.Z * 0.5),
		Vector3.new(clampX, clampY, -sz.Z * 0.5),
		Vector3.new(sz.X * 0.5, clampY, clampZ),
		Vector3.new(-sz.X * 0.5, clampY, clampZ),
	}
	for _, v in candidates do
		const p = cf:PointToWorldSpace(v)
		if not bestY or p.Y > bestY then
			bestPos = p
			bestY = p.Y
		end
	end

	if bestPos and bestY then
		return bestPos, bestY
	end

	return Vector3.new(hit.Position.X, topY, hit.Position.Z), topY
end

NAmanage.wallTpHit = function(char, root, hum)
	if not (Services.Workspace and Services.Workspace.Raycast and char and root) then
		return nil
	end

	const params = RaycastParams.new()
	NAmanage._raycastFilterType(params)
	NAmanage.wallTpCollideRay(params, root)
	params.IgnoreWater = true

	const excludes = NAmanage._raycastFilterList(char)
	const rs = NAlib.isProperty(root, "Size") or Vector3.new(2, 2, 1)
	const dist = math.max(2.25, math.max(rs.X, rs.Z) * 0.5 + 0.85)
	const dirs = {}
	const mv = hum and NAmanage.wallTpFlat(hum.MoveDirection) or nil
	const look = NAmanage.wallTpFlat(root.CFrame.LookVector)
	const right = NAmanage.wallTpFlat(root.CFrame.RightVector)
	if mv then dirs[#dirs + 1] = mv end
	if look then
		dirs[#dirs + 1] = look
		dirs[#dirs + 1] = -look
	end
	if right then
		dirs[#dirs + 1] = right
		dirs[#dirs + 1] = -right
	end
	if #dirs == 0 then
		return nil
	end

	const function cast(org, dir)
		const mag = dir.Magnitude
		if mag <= 0.05 then
			return nil
		end

		const unit = dir.Unit
		local from = org
		local left = mag
		for _ = 1, 8 do
			params.FilterDescendantsInstances = excludes
			const res = Services.Workspace:Raycast(from, unit * left, params)
			if not res then
				return nil
			end

			const part = res.Instance
			if NAmanage.wallTpValidPart(part, char) and math.abs((res.Normal or Vector3.zero).Y) < 0.6 then
				return res
			end

			const skip = NAmanage.wallTpHumModel(part) or part
			if not skip then
				return nil
			end

			excludes[#excludes + 1] = skip
			const used = (res.Position - from).Magnitude + 0.05
			left -= used
			if left <= 0.05 then
				return nil
			end
			from = res.Position + unit * 0.05
		end

		return nil
	end

	const offs = { -math.min(rs.Y * 0.35, 1), 0, math.min(rs.Y * 0.35, 1.25) }
	local best, bestD
	for _, off in offs do
		const org = root.Position + Vector3.new(0, off, 0)
		for _, dir in dirs do
			const res = cast(org, dir * dist)
			if res then
				const d = (res.Position - org).Magnitude
				if not bestD or d < bestD then
					best = res
					bestD = d
				end
			end
		end
	end
	return best
end
NAmanage.wallTpStop = NAmanage.wallTpStop or function(silent)
	NAlib.disconnect("walltp_loop")
	NAStuff.wallTpState = nil
	if not silent then
		DoNotif("WallTP disabled", 2)
	end
end

cmd.register({
	name = "walltp",
	aliases = { "wtp" },
	description = "Toggles wall top teleport (BETA)",
	callback = function()
		if NAlib.isConnected("walltp_loop") then
			NAmanage.wallTpStop()
			return
		end

		const st = { acc = 0, last = nil, t = 0 }
		NAStuff.wallTpState = st

		NAlib.reconnect("walltp_loop", Services.RunService.Heartbeat:Connect(function(dt)
			st.acc += dt
			if st.acc < 0.06 then
				return
			end
			st.acc = 0

			const char = getChar()
			const root = char and getRoot(char)
			const hum = char and getHum(char)
			if not (char and root and hum and hum.Health > 0) then
				return
			end

			const hit = NAmanage.wallTpHit(char, root, hum)
			if not hit then
				st.last = nil
				return
			end

			const part = hit.Instance
			if not (part and part:IsA("BasePart")) then
				return
			end

			const now = os.clock()
			if st.last == part and now - st.t < 0.4 then
				return
			end

			local top, topY = NAmanage.wallTpTop(part, hit)
			if not (top and topY) then
				return
			end
			if root.Position.Y > topY + 1.5 then
				return
			end

			st.last = part
			st.t = now

			const rs = NAlib.isProperty(root, "Size") or Vector3.new(2, 2, 1)
			const hip = tonumber(hum.HipHeight) or 2
			const pad = math.max(hip + rs.Y * 0.5 + 0.35, rs.Y + 1)
			const pos = top + Vector3.new(0, pad, 0)
			const look = NAmanage.wallTpFlat(root.CFrame.LookVector) or Vector3.new(0, 0, -1)
			const cf = CFrame.new(pos, pos + look)

			pcall(function() root.AssemblyLinearVelocity = Vector3.zero end)
			pcall(function() root.AssemblyAngularVelocity = Vector3.zero end)
			pcall(function() root.Velocity = Vector3.zero end)
			pcall(function() root.RotVelocity = Vector3.zero end)

			if not NAmanage.safePivotModel(char, cf) then
				NAmanage.UG_setRootCFrame(root, cf)
			end
		end))

		DoNotif("WallTP enabled", 2)
	end,
})

cmd.register({
	name = "unwalltp",
	aliases = { "nowalltp" },
	description = "Disables wall top teleport",
	usage = "unwalltp (nowalltp)",
	callback = function()
		NAmanage.wallTpStop()
	end,
})

cmd.register({
	name = "wallhop",
	description = "wallhop helper",
	callback = function()
		const char = getChar()
		const root = getRoot(char)
		const hum = getHum()

		NAlib.disconnect("wallhop_loop")

		local canHop = true

		NAlib.connect("wallhop_loop", Services.RunService.PreSimulation:Connect(function()
			if not char or not root or not hum or hum.Health <= 0 then
				NAlib.disconnect("wallhop_loop")
				return
			end

			const params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Blacklist
			params.FilterDescendantsInstances = {char}

			const origin = root.Position + Vector3.new(0, -1, 0)
			const direction = root.CFrame.LookVector * 1.5
			const wallResult = Services.Workspace:Raycast(origin, direction, params)

			if wallResult and hum.FloorMaterial == Enum.Material.Air then
				const hitPart = wallResult.Instance
				const topPoint = wallResult.Position + Vector3.new(0, 0.1, 0)
				const upperCheck = Services.Workspace:Raycast(topPoint, Vector3.new(0, 2, 0), params)

				if upperCheck and upperCheck.Instance ~= hitPart then
					if root.Velocity.Y < -1 and canHop then
						canHop = false

						const originalYaw = root.Orientation.Y
						const flickAngle = 35 * (math.random(0,1) == 0 and -1 or 1)
						const newYaw = originalYaw + flickAngle

						NAmanage.UG_setRootCFrame(root, CFrame.new((NAmanage.UG_clientPosition(root) or root.Position)) * CFrame.Angles(0, math.rad(newYaw), 0))
						NAmanage.LaunchHumanoid(hum, root)

						Delay(0.1, function()
							if root and root.Parent then
								NAmanage.UG_setRootCFrame(root, CFrame.new((NAmanage.UG_clientPosition(root) or root.Position)) * CFrame.Angles(0, math.rad(originalYaw), 0))
							end
						end)
					end
				end
			end

			if root.Velocity.Y > 0 then
				canHop = true
			end
		end))
	end,
})

cmd.register({
	name = "unwallhop",
	description = "disable wallhop helper",
	callback = function()
		NAlib.disconnect("wallhop_loop")
	end,
})

cmd.register({
	name = "joinvoice",
	aliases = { "joinvc" },
	description = "let's you use vc if you were suspended",
	callback = function()
		__lt.cm("VoiceChatService", "joinVoice")
	end,
})

cmd.register({
	name = "jump",
	description = "jump.",
	callback = function()
		const char = getChar()
		const hum = getHum(char)
		const root = char and getRoot(char)
		if not hum or not root then return end

		NAmanage.LaunchHumanoid(hum, root)
	end,
})

cmd.register({
	name = "loopjump",
	aliases = { "bhop" },
	description = "Continuously jump.",
	usage = "loopjump (bhop)",
	callback = function()
		NAlib.disconnect("loopjump")
		NAlib.connect("loopjump",Services.RunService.RenderStepped:Connect(function()
			const h=getHum()
			if h and h:GetState()~=Enum.HumanoidStateType.Freefall and h.FloorMaterial~=Enum.Material.Air then
				NAmanage.LaunchHumanoid(h)
			end
		end))
	end,
})

cmd.register({
	name = "unloopjump",
	aliases = { "unbhop" },
	description = "Stop continuous jumping.",
	usage = "unloopjump (unbhop)",
	callback = function()
		NAlib.disconnect("loopjump")
	end,
})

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

NAmanage.JBApply = function(h, r)
	const st = NAStuff.jb
	if type(st) ~= "table" or not st.on or not st.ready or st.busy then return end

	const n = tonumber(st.amt) or 0
	if n == 0 then return end

	if not h or not r then
		local _, h2, r2 = NAmanage.JBAlive()
		h = h or h2
		r = r or r2
	end
	if not h or not r or h.Health <= 0 then return end

	st.ready = false
	st.busy = true
	st.seq = (tonumber(st.seq) or 0) + 1

	const seq = st.seq
	local base = 0
	pcall(function()
		base = tonumber(NAmanage.GetJumpLaunchVelocity(h)) or 0
	end)

	NAmanage.LaunchHumanoid(h, r)

	const target = base + n
	const function set()
		local _, h2, r2 = NAmanage.JBAlive()
		if not h2 or not r2 or h2.Health <= 0 then return false end
		const v = NAmanage.JBVel(r2)
		if not v then return false end
		if v.Y < target then
			NAmanage.JBSet(r2, Vector3.new(v.X, target, v.Z))
		end
		return true
	end

	set()

	Spawn(function()
		for i = 1, 3 do
			Services.RunService.RenderStepped:Wait()
			const st2 = NAStuff.jb
			if type(st2) ~= "table" or not st2.on or st2.seq ~= seq then return end
			set()
		end
	end)
end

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

NAmanage.JBHook = function()
	NAlib.disconnect("jumpboost")
	NAlib.disconnect("jumpboost_input")
	NAlib.disconnect("jumpboost_char")

	const st = NAStuff.jb
	if type(st) ~= "table" or not st.on then return end

	st.ground = false
	st.ready = false
	st.busy = false
	st.seq = (tonumber(st.seq) or 0) + 1

	if Services.UserInputService and Services.UserInputService.JumpRequest then
		NAlib.connect("jumpboost_input", Services.UserInputService.JumpRequest:Connect(function()
			const st2 = NAStuff.jb
			if type(st2) == "table" and st2.on then
				st2.req = tick()
			end
		end))
	end

	NAlib.connect("jumpboost", Services.RunService.RenderStepped:Connect(function()
		NACaller(NAmanage.JBStep)
	end))

	const lp = Services.Players.LocalPlayer
	if lp then
		NAlib.connect("jumpboost_char", lp.CharacterAdded:Connect(function()
			const st2 = NAStuff.jb
			if type(st2) == "table" then
				st2.ground = false
				st2.ready = false
				st2.busy = false
				st2.seq = (tonumber(st2.seq) or 0) + 1
			end
		end))
	end
end

cmd.register({
	name = "jumpboost",
	aliases = { "jboost" },
	description = "Adds extra jump velocity without changing JumpPower",
	usage = "jumpboost <number> (jboost)",
	requiresArguments = true,
	callback = function(...)
		const a = {...}
		const n = math.clamp(tonumber(a[1]) or 1, -500, 500)

		NAStuff.jb = NAStuff.jb or {}
		NAStuff.jb.on = n ~= 0
		NAStuff.jb.amt = n
		NAStuff.jb.req = 0
		NAStuff.jb.ground = false
		NAStuff.jb.ready = false
		NAStuff.jb.busy = false
		NAStuff.jb.seq = (tonumber(NAStuff.jb.seq) or 0) + 1

		NAlib.disconnect("jumpboost")
		NAlib.disconnect("jumpboost_input")
		NAlib.disconnect("jumpboost_char")
		NAlib.disconnect("jumpboost_jump")
		NAlib.disconnect("jumpboost_state")
		NAlib.disconnect("jumpboost_step")

		if n == 0 then
			DoNotif("JumpBoost off", 2)
			return
		end

		NAmanage.JBHook()
		DoNotif("JumpBoost +"..tostring(n), 2)
	end,
})

cmd.register({
	name = "unjumpboost",
	aliases = { "unjboost" },
	description = "Disables extra jump boost",
	usage = "unjumpboost (unjboost)",
	callback = function()
		if type(NAStuff.jb) == "table" then
			NAStuff.jb.on = false
			NAStuff.jb.amt = 0
			NAStuff.jb.req = 0
			NAStuff.jb.ground = false
			NAStuff.jb.ready = false
			NAStuff.jb.busy = false
			NAStuff.jb.seq = (tonumber(NAStuff.jb.seq) or 0) + 1
		end

		NAlib.disconnect("jumpboost")
		NAlib.disconnect("jumpboost_input")
		NAlib.disconnect("jumpboost_char")
		NAlib.disconnect("jumpboost_jump")
		NAlib.disconnect("jumpboost_state")
		NAlib.disconnect("jumpboost_step")

		DoNotif("JumpBoost off", 2)
	end,
})

cmd.register({
	name = "trussjump",
	aliases = { "tj", "trussj" },
	description = "Boost off trusses when you jump",
	requiresArguments = true,
	callback = function() -- totally didn't stole this idea from FE2 lmao
		NAlib.disconnect("trussjump_spawn") NAlib.disconnect("trussjump_jump")
		const function hook()
			const hm=getHum()
			if not hm then return false end
			NAlib.disconnect("trussjump_jump")
			NAlib.connect("trussjump_jump",hm.Jumping:Connect(function(isJump)
				NACaller(function()
					const char=getChar()
					const rt=char and getRoot(char)
					const h=getHum()
					if isJump and h and rt and h:GetState()==Enum.HumanoidStateType.Jumping then
						h:SetStateEnabled(Enum.HumanoidStateType.Climbing,false)
						const hor=Vector3.new(rt.Velocity.X,0,rt.Velocity.Z)
						rt.Velocity=hor+Vector3.new(0,h.JumpPower*1.1,0)
						Delay(0.2,function() h:SetStateEnabled(Enum.HumanoidStateType.Climbing,true) end)
					end
				end)
			end))
			return true
		end
		local attempts=5
		while attempts>0 and not hook() do
			attempts-=1
			Wait(1)
		end
		if not getHum() then DoNotif("failed to hook to Humanoid",2) end
		NAlib.connect("trussjump_spawn",LocalPlayer.CharacterAdded:Connect(function()
			local attempts2=5
			while attempts2>0 and not hook() do
				attempts2-=1
				Wait(1)
			end
			if not getHum() then DoNotif("failed to hook to Humanoid",2) end
		end))
		DebugNotif("Trussjump enabled",2)
	end,
})

cmd.register({
	name = "untrussjump",
	aliases = { "untj", "untrussj" },
	description = "Disable trussjump",
	callback = function()
		NAlib.disconnect("trussjump_spawn") NAlib.disconnect("trussjump_jump")
	end,
})

cmd.register({
	name = "chattranslate",
	aliases = { "ctranslate", "chatt" },
	description = "the very old chat translator came back after years",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.gitlab.io/uuuuuuu/translatoooor");
	end,
})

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

cmd.register({
	name = "headstand",
	description = "Stand on a player or NPC's head.",
	usage = "headstand <player|npc:filter>",
	requiresArguments = true,
	callback = function(p)
		originalIO.stopHeadstand()

		const targets = getPlr(p)
		if #targets == 0 then return end

		const plr = targets[1]
		const char = getChar()
		const hum = char and getHum(char)
		const targetChar = NAmanage.PlayerArgChar(plr)
		const targetRoot = targetChar and getRoot(targetChar)
		if not char or not hum or not targetRoot then return end

		headstandWeld = NAmanage.WeldToPlayerPart(targetRoot, CFrame.new(0, 4.6, 0.4), LocalPlayer, nil)
		if not headstandWeld then return end

		NAlib.connect("headstand_died", NAmanage.ConnectHumanoidDeath(hum, function()
			originalIO.stopHeadstand()
		end))
	end,
})

cmd.register({
	name = "unheadstand",
	description = "Stop the headstand command.",
	callback = function()
		originalIO.stopHeadstand()
	end,
})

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

NAmanage.GetVelocityWalkSpeedMoveDirection = function(root, hum)
	local moveVec = Vector3.zero
	const inputUpdatedAt = tonumber(NAStuff._moveInputLastUpdate)
	const recentlyChangedInput = inputUpdatedAt and os.clock() - inputUpdatedAt <= 0.18
	if typeof(GetCustomMoveVector) == "function" then
		moveVec = GetCustomMoveVector(false)
	end
	const flatMoveVec = typeof(moveVec) == "Vector3" and Vector3.new(moveVec.X, 0, moveVec.Z) or Vector3.zero
	if flatMoveVec.Magnitude <= 0.05 and NAStuff._moveInputKeyboardActive ~= true and recentlyChangedInput then
		return Vector3.zero
	end
	if typeof(moveVec) == "Vector3" then
		const flatInput = flatMoveVec
		if flatInput.Magnitude > 0.05 then
			const basisCF = Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.CFrame or (root and root.CFrame)
			if basisCF then
				local right = Vector3.new(basisCF.RightVector.X, 0, basisCF.RightVector.Z)
				local look = Vector3.new(basisCF.LookVector.X, 0, basisCF.LookVector.Z)
				if look.Magnitude <= 0.05 and root then
					look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
					right = Vector3.new(root.CFrame.RightVector.X, 0, root.CFrame.RightVector.Z)
				end
				local desired = Vector3.zero
				if right.Magnitude > 0.05 then
					desired += right.Unit * flatInput.X
				end
				if look.Magnitude > 0.05 then
					desired += look.Unit * -flatInput.Z
				end
				if desired.Magnitude > 0.05 then
					return desired.Unit
				end
			end
		end
	end
	if hum then
		const humMove = NAlib.isProperty(hum, "MoveDirection")
		if typeof(humMove) == "Vector3" then
			const flatHum = Vector3.new(humMove.X, 0, humMove.Z)
			if flatHum.Magnitude > 0.05 then
				return flatHum.Unit
			end
		end
	end
	return Vector3.zero
end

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

NAmanage.ClampVelocityWalkSpeedVector = function(velocity, cap, axes, planarDirection)
	if typeof(velocity) ~= "Vector3" or not cap or cap < 0 or typeof(axes) ~= "Vector3" then
		return velocity
	end
	local newVelocity = velocity
	const useX = math.abs(axes.X) > 0.05
	const useY = math.abs(axes.Y) > 0.05
	const useZ = math.abs(axes.Z) > 0.05
	if planarDirection and (useX or useZ) then
		const flatVelocity = Vector3.new(newVelocity.X, 0, newVelocity.Z)
		if flatVelocity.Magnitude > 0 then
			const alignedSpeed = math.clamp(flatVelocity:Dot(planarDirection), -cap, cap)
			const alignedVelocity = planarDirection * alignedSpeed
			newVelocity = Vector3.new(alignedVelocity.X, newVelocity.Y, alignedVelocity.Z)
		end
	end
	const cappedPart = Vector3.new(useX and newVelocity.X or 0, useY and newVelocity.Y or 0, useZ and newVelocity.Z or 0)
	const speed = cappedPart.Magnitude
	if speed > cap then
		const capped = speed > 0 and cappedPart.Unit * cap or Vector3.zero
		newVelocity = Vector3.new(useX and capped.X or newVelocity.X, useY and capped.Y or newVelocity.Y, useZ and capped.Z or newVelocity.Z)
	end
	return newVelocity
end

NAmanage.ClampVelocityWalkSpeedRoot = function()
	const state = NAmanage.GetVelocityWalkSpeedState()
	const root = state.clampRoot
	const hum = state.clampHum
	const axes = state.clampAxes
	const planarDirection = state.clampPlanarDirection
	if not root or not hum or not axes or not root.Parent or not hum.Parent then
		return
	end
	const cap = tonumber(NAlib.isProperty(hum, "WalkSpeed"))
	if not cap or cap < 0 then
		return
	end
	const velocity = NAlib.isProperty(root, "AssemblyLinearVelocity") or root.Velocity
	if typeof(velocity) ~= "Vector3" then
		return
	end
	const newVelocity = NAmanage.ClampVelocityWalkSpeedVector(velocity, cap, axes, planarDirection)
	if newVelocity ~= velocity then
		if not NAlib.setProperty(root, "AssemblyLinearVelocity", newVelocity) then
			root.Velocity = newVelocity
		end
	end
end

NAmanage.EnsureVelocityWalkSpeedClampLoop = function()
	if NAlib.isConnected("na_velocityws_cap") then
		return
	end
	const clampSignal = Services.RunService.Heartbeat
	NAlib.connect("na_velocityws_cap", clampSignal:Connect(function()
		NAmanage.ClampVelocityWalkSpeedRoot()
	end))
end

NAmanage.DestroyVelocityWalkSpeedHelper = function()
	const state = NAmanage.GetVelocityWalkSpeedState()
	NAmanage.ClearVelocityWalkSpeedClampState()
	if state.bv then
		pcall(function()
			state.bv:Destroy()
		end)
	end
	if state.weld then
		pcall(function()
			state.weld:Destroy()
		end)
	end
	if state.part then
		pcall(function()
			state.part:Destroy()
		end)
	end
	state.bv = nil
	state.weld = nil
	state.part = nil
	state.lastPlanarDriveRoot = nil
	state.lastPlanarDriveSpeed = nil
	state.lastPlanarDriveTime = nil
	state.planarBrakeRoot = nil
	state.planarBrakeDriveTime = nil
	state.planarBrakeUntil = nil
end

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

NAmanage.GetVelocityWalkSpeedForce = function(root, velocity)
	const mass = math.max(NAmanage.GetVelocityWalkSpeedAssemblyMass(root), 1)
	const flatSpeed = typeof(velocity) == "Vector3" and Vector3.new(velocity.X, 0, velocity.Z).Magnitude or 0
	const verticalSpeed = typeof(velocity) == "Vector3" and math.abs(velocity.Y) or 0
	const forceCap = 9e9
	const planarForce = math.clamp(mass * (12000 + flatSpeed * 950), 25000, forceCap)
	const verticalForce = math.clamp(mass * (14000 + verticalSpeed * 1100), 30000, forceCap)
	return flatSpeed, verticalSpeed, planarForce, verticalForce
end

NAmanage.SetVelocityWalkSpeedHelperActive = function(velocity, enabled, root)
	const state = NAmanage.GetVelocityWalkSpeedState()
	const bv = state.bv
	if not bv or bv.Parent == nil then
		return
	end
	pcall(function()
		bv.Velocity = velocity or Vector3.zero
		if enabled and root then
			local flatSpeed, verticalSpeed, planarForce, verticalForce = NAmanage.GetVelocityWalkSpeedForce(root, velocity)
			bv.MaxForce = Vector3.new(
				flatSpeed > 0.05 and planarForce or 0,
				verticalSpeed > 0.05 and verticalForce or 0,
				flatSpeed > 0.05 and planarForce or 0
			)
		else
			bv.MaxForce = Vector3.zero
		end
	end)
end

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

NAmanage.BrakeVelocityWalkSpeedPlanarDrift = function(root, hum)
	if not root or not root.Parent then
		return
	end
	const state = NAmanage.GetVelocityWalkSpeedState()
	const lastTime = tonumber(state.lastPlanarDriveTime)
	if state.lastPlanarDriveRoot ~= root or not lastTime then
		return
	end
	const clockNow = os.clock()
	if clockNow - lastTime > 0.35 then
		return
	end
	if state.planarBrakeRoot ~= root or state.planarBrakeDriveTime ~= lastTime then
		state.planarBrakeRoot = root
		state.planarBrakeDriveTime = lastTime
		state.planarBrakeUntil = clockNow + 0.16
	end
	if clockNow > (tonumber(state.planarBrakeUntil) or 0) then
		state.planarBrakeRoot = nil
		state.planarBrakeDriveTime = nil
		state.planarBrakeUntil = nil
		return
	end
	const floorMaterial = hum and NAlib.isProperty(hum, "FloorMaterial")
	if floorMaterial == Enum.Material.Air then
		return
	end
	const velocity = NAlib.isProperty(root, "AssemblyLinearVelocity") or root.Velocity
	if typeof(velocity) ~= "Vector3" then
		return
	end
	const flatSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	if flatSpeed <= 0.05 then
		return
	end
	local expectedSpeed = tonumber(hum and NAlib.isProperty(hum, "WalkSpeed")) or 0
	if expectedSpeed < 0 then
		expectedSpeed = 0
	end
	local newVelocity = Vector3.new(0, velocity.Y, 0)
	if flatSpeed > expectedSpeed then
		const flatVelocity = Vector3.new(velocity.X, 0, velocity.Z)
		const cappedVelocity = flatVelocity.Magnitude > 0 and flatVelocity.Unit * expectedSpeed or Vector3.zero
		newVelocity = Vector3.new(cappedVelocity.X, velocity.Y, cappedVelocity.Z)
		state.planarBrakeRoot = nil
		state.planarBrakeDriveTime = nil
		state.planarBrakeUntil = nil
	end
	if not NAlib.setProperty(root, "AssemblyLinearVelocity", newVelocity) then
		root.Velocity = newVelocity
	end
end

NAmanage.GetVelocityWalkSpeedWallAdjustedVelocity = function(root, desiredVelocity, ignoreList)
	if not root or not root.Parent or typeof(desiredVelocity) ~= "Vector3" or desiredVelocity.Magnitude <= 0 then
		return desiredVelocity
	end
	if NAmanage.IsCharacterFullyNoClip(root.Parent) then
		return desiredVelocity
	end
	local flatDesired = Vector3.new(desiredVelocity.X, 0, desiredVelocity.Z)
	if flatDesired.Magnitude <= 0 then
		return desiredVelocity
	end
	const params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Blacklist
	params.FilterDescendantsInstances = ignoreList or { root.Parent }
	const rootSize = root.Size
	const halfX = math.abs(rootSize.X) * 0.5
	const halfZ = math.abs(rootSize.Z) * 0.5
	const buffer = 0.12
	const look = flatDesired.Unit
	const localLook = root.CFrame:VectorToObjectSpace(look)
	const reach = math.abs(localLook.X) * halfX + math.abs(localLook.Z) * halfZ
	const stopDistance = reach + buffer
	const direction = look * math.clamp(stopDistance + math.clamp(flatDesired.Magnitude * 0.012, 0.05, 0.25), 0.75, 2.1)
	const origins = {
		root.Position,
		root.Position + Vector3.new(0, 1.5, 0),
	}
	for i = 1, #origins do
		const result = Services.Workspace:Raycast(origins[i], direction, params)
		if result and result.Instance and result.Instance.CanCollide and result.Distance <= stopDistance then
			local flatNormal = Vector3.new(result.Normal.X, 0, result.Normal.Z)
			if flatNormal.Magnitude > 0.05 and math.abs(result.Normal.Y) < 0.45 then
				flatNormal = flatNormal.Unit
				const dot = flatDesired:Dot(flatNormal)
				if dot < 0 then
					flatDesired = flatDesired - flatNormal * dot
				end
			end
		end
	end
	if flatDesired.Magnitude < 0.05 then
		return Vector3.zero
	end
	return Vector3.new(flatDesired.X, 0, flatDesired.Z)
end

NAmanage.EnsureVelocityWalkSpeedHelper = function(root)
	if not root or not root.Parent then
		return nil
	end
	const state = NAmanage.GetVelocityWalkSpeedState()
	local part = state.part
	if not part or part.Parent == nil then
		part = InstanceNew("Part", Services.Workspace)
		NAmanage.configureFlyHelper(part)
		pcall(function()
			part.Anchored = false
			part.CFrame = root.CFrame
		end)
		state.part = part
		state.weld = nil
		state.bv = nil
	end
	local weld = state.weld
	if not weld or weld.Parent ~= part then
		if weld then
			pcall(function()
				weld:Destroy()
			end)
		end
		weld = InstanceNew("Weld", part)
		state.weld = weld
	end
	local bv = state.bv
	if not bv or bv.Parent ~= part then
		if bv then
			pcall(function()
				bv:Destroy()
			end)
		end
		bv = InstanceNew("BodyVelocity", part)
		bv.P = 1.2e4
		bv.Velocity = Vector3.zero
		bv.MaxForce = Vector3.zero
		state.bv = bv
	end
	pcall(function()
		if weld.Part0 ~= part then
			weld.Part0 = part
		end
		if weld.Part1 ~= root then
			weld.Part1 = root
			part.CFrame = root.CFrame
		end
		weld.C0 = CFrame.new()
	end)
	return state
end

NAmanage.StopVelocityWalkSpeed = function()
	NAlib.disconnect("na_velocityws_apply")
	NAmanage.ClearVelocityWalkSpeedClampState()
	NAmanage.DestroyVelocityWalkSpeedHelper()
end

NAmanage.StopLegacyLoopWalkSpeed = function()
	NAlib.disconnect("loopws_apply")
	NAlib.disconnect("loopws_char")
end

NAmanage.StartLegacyLoopWalkSpeed = function(val)
	if not val then
		return
	end
	NAmanage.StopLegacyLoopWalkSpeed()
	const function applyWS()
		const hum = getHum()
		if hum then
			hum.WalkSpeed = val
			NAlib.disconnect("loopws_apply")
			NAlib.connect("loopws_apply", hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
				if NAStuff.loopws and NAStuff.SafeSpeedMethod == false and hum.Parent and hum.WalkSpeed ~= val then
					hum.WalkSpeed = val
				end
			end))
		end
	end
	applyWS()
	NAlib.connect("loopws_char", LocalPlayer.CharacterAdded:Connect(function()
		while not getHum() do Wait(.1) end
		if NAStuff.loopws and NAStuff.SafeSpeedMethod == false then
			applyWS()
		end
	end))
end

NAmanage.RefreshVelocityWalkSpeed = function()
	const targetSpeed = NAmanage.GetVelocityWalkSpeedValue()
	if not targetSpeed or targetSpeed <= 0 then
		NAmanage.StopVelocityWalkSpeed()
		return
	end
	if NAlib.isConnected("na_velocityws_apply") then
		return
	end
	NAmanage.EnsureVelocityWalkSpeedClampLoop()
	NAlib.connect("na_velocityws_apply", Services.RunService.PreSimulation:Connect(function()
		const speed = NAmanage.GetVelocityWalkSpeedValue()
		if not speed or speed <= 0 then
			NAmanage.ClearVelocityWalkSpeedClampState()
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false)
			return
		end
		const hum = getHum()
		if not hum or hum.Health <= 0 or hum.Sit then
			NAmanage.ClearVelocityWalkSpeedClampState()
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false)
			return
		end
		const root = hum.RootPart or getRoot(hum.Parent)
		if not root then
			NAmanage.ClearVelocityWalkSpeedClampState()
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false)
			return
		end
		if FLYING and NAmanage._state and NAmanage._state.mode ~= "none" then
			NAmanage.ClearVelocityWalkSpeedClampState()
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false, root)
			return
		end
		const helperState = NAmanage.EnsureVelocityWalkSpeedHelper(root)
		if not helperState then
			return
		end
		if hum:GetState() == Enum.HumanoidStateType.Climbing then
			local climbInput = hum.MoveDirection.Y
			if math.abs(climbInput) <= 0.05 then
				const mv = GetCustomMoveVector()
				if math.abs(mv.Y) > 0.05 then
					climbInput = mv.Y
				else
					climbInput = -mv.Z
				end
			end
			if math.abs(climbInput) <= 0.05 then
				NAmanage.ClearVelocityWalkSpeedClampState()
				NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false, root)
				return
			end
			NAmanage.SetVelocityWalkSpeedClampState(root, hum, Vector3.new(0, 1, 0))
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.new(0, math.clamp(climbInput, -1, 1) * speed, 0), true, root)
			return
		end
		const flatDirection = NAmanage.GetVelocityWalkSpeedMoveDirection(root, hum)
		if flatDirection.Magnitude <= 0 then
			NAmanage.ClearVelocityWalkSpeedClampState()
			NAmanage.SetVelocityWalkSpeedHelperActive(Vector3.zero, false, root)
			NAmanage.BrakeVelocityWalkSpeedPlanarDrift(root, hum)
			return
		end
		const desiredVelocity = flatDirection * speed
		const adjustedVelocity = NAmanage.GetVelocityWalkSpeedWallAdjustedVelocity(root, desiredVelocity, {
			hum.Parent,
			helperState.part,
		})
		NAmanage.SetVelocityWalkSpeedClampState(root, hum, Vector3.new(1, 0, 1), adjustedVelocity)
		NAmanage.SetVelocityWalkSpeedHelperActive(adjustedVelocity, adjustedVelocity.Magnitude > 0.05, root)
		NAmanage.MarkVelocityWalkSpeedPlanarDrive(root, adjustedVelocity)
		NAmanage.ClampVelocityWalkSpeedRoot()
	end))
end

NAmanage.SyncSpeedMethodState = function()
	NAmanage.StopVelocityWalkSpeed()
	NAmanage.StopLegacyLoopWalkSpeed()
	const offsetState = NAStuff.OffsetWalkState
	const offsetActive = type(offsetState) == "table" and offsetState.active == true and tonumber(offsetState.speed) and tonumber(offsetState.speed) > 0
	if NAStuff.SafeSpeedMethod ~= false then
		if NAStuff.loopws and tonumber(_na_env.NamelessWs) then
			_na_env.NamelessSpeed = tonumber(_na_env.NamelessWs)
		end
		NAStuff.loopws = false
		_na_env.NamelessWs = nil
		if offsetActive then
			const hum = getHum()
			if hum and tonumber(offsetState.originalWalkSpeed) then
				pcall(function()
					hum.WalkSpeed = offsetState.originalWalkSpeed
				end)
			end
		end
		NAmanage.RefreshVelocityWalkSpeed()
		return
	end
	if offsetActive then
		const hum = getHum()
		if hum then
			pcall(function()
				hum.WalkSpeed = tonumber(offsetState.speed)
			end)
		end
		return
	end
	if NAStuff.loopws and tonumber(_na_env.NamelessWs) then
		NAmanage.StartLegacyLoopWalkSpeed(tonumber(_na_env.NamelessWs))
	elseif tonumber(_na_env.NamelessSpeed) then
		NAmanage.ApplyWalkSpeed(tonumber(_na_env.NamelessSpeed))
	end
end

cmd.register({
	name = "loopwalkspeed",
	aliases = { "loopws", "lws" },
	description = "Loop walkspeed",
	usage = "loopwalkspeed <number> (loopws,lws)",
	requiresArguments = true,
	callback = function(...)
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
	end,
})

cmd.register({
	name = "unloopwalkspeed",
	aliases = { "unloopws", "unlws", "unspeed" },
	description = "Disable loop walkspeed",
	callback = function()
		if NAStuff.SafeSpeedMethod ~= false then
			_na_env.NamelessSpeed = nil
			NAmanage.StopVelocityWalkSpeed()
			return
		end
		NAStuff.loopws = false
		_na_env.NamelessWs = nil
		NAmanage.StopLegacyLoopWalkSpeed()
	end,
})

_na_env.NamelessJP = nil
NAStuff.loopjp = false

cmd.register({
	name = "loopjumppower",
	aliases = { "loopjp", "ljp" },
	description = "Loop JumpPower",
	usage = "loopjumppower <number> (loopjp,ljp)",
	requiresArguments = true,
	callback = function(...)
		const val = tonumber(...) or 50
		_na_env.NamelessJP = val
		NAStuff.loopjp = true

		NAlib.disconnect("loopjp_apply")
		NAlib.disconnect("loopjp_mode")
		NAlib.disconnect("loopjp_char")

		const function applyJP()
			const hum = getHum()
			if not hum then return end

			NAlib.disconnect("loopjp_apply")
			NAlib.disconnect("loopjp_mode")

			const function syncJumpValue()
				if not NAStuff.loopjp or not hum.Parent then return end

				if hum.UseJumpPower then
					if hum.JumpPower ~= val then
						hum.JumpPower = val
					end
				else
					const jumpHeight = NAmanage.GetJumpHeightFromJumpPower(val) or val
					if hum.JumpHeight ~= jumpHeight then
						hum.JumpHeight = jumpHeight
					end
				end
			end

			syncJumpValue()

			NAlib.connect("loopjp_apply", hum:GetPropertyChangedSignal("JumpPower"):Connect(syncJumpValue))
			NAlib.connect("loopjp_apply", hum:GetPropertyChangedSignal("JumpHeight"):Connect(syncJumpValue))
			NAlib.connect("loopjp_mode", hum:GetPropertyChangedSignal("UseJumpPower"):Connect(syncJumpValue))
		end

		applyJP()

		NAlib.connect("loopjp_char", LocalPlayer.CharacterAdded:Connect(function()
			while not getHum() do Wait(.1) end
			if NAStuff.loopjp then applyJP() end
		end))
	end,
})

cmd.register({
	name = "unloopjumppower",
	aliases = { "unloopjp", "unljp" },
	description = "Disable loop jump power",
	usage = "unloopjumppower (unloopjp,unljp)",
	callback = function()
		NAStuff.loopjp = false
		NAlib.disconnect("loopjp_apply")
		NAlib.disconnect("loopjp_mode")
		NAlib.disconnect("loopjp_char")
	end,
})

cmd.register({
	name = "stopanimations",
	aliases = { "stopanims", "stopanim", "noanim" },
	description = "Stops running animations",
	usage = "stopanimations (stopanims,stopanim,noanim)",
	callback = function()
		const char = Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character
		const hum = getHum()
		if not hum then return end

		for _, track in hum:GetPlayingAnimationTracks() do
			track:Stop()
		end
	end,
})

cmd.register({
	name = "refreshanimations",
	aliases = { "refreshanimation", "refreshanims", "refreshanim" },
	description = "Reload character animations",
	usage = "refreshanimations (refreshanimation,refreshanims,refreshanim)",
	callback = function()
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
	end,
})

loopwave = false

cmd.register({
	name = "loopwaveat",
	aliases = { "loopwat" },
	description = "Wave to a player or NPC in a loop",
	usage = "loopwaveat <player|npc:filter> (loopwat)",
	requiresArguments = true,
	callback = function(...)
		loopwave = true
		const playerName = (...)
		const targets = getPlr(playerName)
		for _, plr in next, targets do
			const char = getChar()
			const root = char and getRoot(char)
			const hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (root and hum) then return end
			const oldCFrame = NAmanage.UG_clientCFrame(root) or root.CFrame
			repeat
				Wait(0.2)
				if getChar() ~= char or not root.Parent or not hum.Parent then break end
				const targetChar = NAmanage.PlayerArgChar(plr)
				const targetRoot = targetChar and getRoot(targetChar)
				if not targetRoot then break end
				const targetCFrame = targetRoot.CFrame
				const waveAnim = InstanceNew("Animation")
				if hum.RigType == Enum.HumanoidRigType.R15 then
					waveAnim.AnimationId = "rbxassetid://507770239"
				else
					waveAnim.AnimationId = "rbxassetid://128777973"
				end
				NAmanage.UG_setRootCFrame(root, targetCFrame * CFrame.new(0, 0, -3))
				const charPos = root.Position
				const tpos = targetRoot.Position
				const newCFrame = CFrame.new(charPos, Vector3.new(tpos.X, charPos.Y, tpos.Z))
				NAmanage.UG_pivotModel(char, newCFrame)
				const wave = hum:LoadAnimation(waveAnim)
				wave:Play(-1, 5, -1)
				Wait(1.6)
				wave:Stop()
			until not loopwave
			if root.Parent then NAmanage.UG_setClientCFrame(root, oldCFrame) end
		end
	end,
})

cmd.register({
	name = "unloopwaveat",
	aliases = { "unloopwat" },
	description = "Stops the loopwaveat command",
	usage = "unloopwaveat (unloopwat)",
	callback = function()
		loopwave = false
	end,
})

cmd.register({
	name = "tools",
	aliases = { "gears" },
	description = "Copies tools from ReplicatedStorage and Lighting",
	usage = "tools (gears)",
	callback = function()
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
	end,
})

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

NAmanage.tvAttach=function(plr, data, char)
	NAmanage.tvCleanupVisual(data)
	if not char or not plr.Parent then return end

	local head = getHead(char)
	if not head then
		if data.headConn then data.headConn:Disconnect() end
		data.headConn = NAmanage.childAdd(char, function(child)
			if child:IsA("BasePart") and child.Name == "Head" then
				if data.headConn then data.headConn:Disconnect() data.headConn = nil end
				NAmanage.tvAttach(plr, data, char)
			end
		end, function(child)
			return child and child:IsA("BasePart") and child.Name == "Head"
		end)
		return
	end

	const bb = InstanceNew("BillboardGui")
	bb.Name = "ToolViewDisplay"
	bb.Size = UDim2.new(0, 0, 0, 0)
	bb.StudsOffset = Vector3.new(0, 2.5, 0)
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.ResetOnSpawn = false
	bb.Parent = head

	const container = InstanceNew("Frame")
	container.BackgroundTransparency = 1
	container.Size = UDim2.new(0, 0, 0, 50)
	container.AutomaticSize = Enum.AutomaticSize.X
	container.ClipsDescendants = false
	container.Parent = bb

	const layout = InstanceNew("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 6)
	layout.Parent = container

	const function makeToolBtn(tool, isEquipped)
		const hasImg = tool.TextureId and tool.TextureId ~= ""
		const btn = hasImg and InstanceNew("ImageButton") or InstanceNew("TextButton")
		btn.Size = UDim2.new(0, 50, 0, 50)
		btn.Name = tool.Name
		btn.BackgroundColor3 = isEquipped and NAStuff.TOOLVIEW_EQUIPPED_COLOR or NAStuff.TOOLVIEW_IDLE_COLOR
		btn.AutoButtonColor = false
		btn.ZIndex = 5
		InstanceNew("UICorner", btn).CornerRadius = UDim.new(0, 6)
		if hasImg then
			btn.Image = tool.TextureId
		else
			btn.Text = tool.Name
			btn.TextScaled = true
			btn.TextColor3 = Color3.new(1, 1, 1)
			btn.Font = Enum.Font.SourceSans
		end
		return btn
	end

	const function refresh()
		for _, child in container:GetChildren() do
			if child:IsA("GuiButton") then child:Destroy() end
		end

		const bp = plr:FindFirstChildOfClass("Backpack") or plr:FindFirstChild("Backpack")
		if bp then
			for _, t in bp:GetChildren() do
				if t:IsA("Tool") then makeToolBtn(t, false).Parent = container end
			end
		end

		const activeChar = getPlrChar(plr) or plr.Character
		if activeChar then
			for _, t in activeChar:GetChildren() do
				if t:IsA("Tool") then makeToolBtn(t, true).Parent = container end
			end
		end
	end

	const function getToolSnapshot()
		const snapshot = {}
		const function add(t, isEquipped)
			if t:IsA("Tool") then
				Insert(snapshot, (isEquipped and "C:" or "B:") .. t.Name)
			end
		end
		const bp = plr:FindFirstChildOfClass("Backpack") or plr:FindFirstChild("Backpack")
		if bp then
			for _, t in bp:GetChildren() do add(t, false) end
		end
		const activeChar = getPlrChar(plr) or plr.Character
		if activeChar then
			for _, t in activeChar:GetChildren() do add(t, true) end
		end
		table.sort(snapshot)
		return snapshot
	end

	refresh()
	data.lastToolSnapshot = getToolSnapshot()
	data.renderConnKey = "toolviewer_visual_"..tostring(plr.UserId or plr.Name)

	data.renderConn = NAlib.reconnect(data.renderConnKey, Services.RunService.RenderStepped:Connect(function()
		if not plr.Parent then NAmanage.tvCleanupVisual(data) return end
		const activeChar = plr.Character or getPlrChar(plr)
		if activeChar ~= char then NAmanage.tvCleanupVisual(data) return end
		const currentHead = getHead(activeChar)
		if not currentHead then NAmanage.tvCleanupVisual(data) return end
		if currentHead ~= head then
			head = currentHead
			bb.Adornee = head
			bb.Parent = head
		end
		if not head:IsDescendantOf(Services.Workspace) then NAmanage.tvCleanupVisual(data) return end

		const currentSnapshot = getToolSnapshot()
		const previous = data.lastToolSnapshot or {}
		local changed = false
		if #currentSnapshot ~= #previous then
			changed = true
		else
			for i = 1, #currentSnapshot do
				if currentSnapshot[i] ~= previous[i] then changed = true break end
			end
		end
		if changed then
			data.lastToolSnapshot = currentSnapshot
			refresh()
		end
		const width = container.AbsoluteSize.X
		const height = container.AbsoluteSize.Y
		bb.Size = UDim2.new(0, width, 0, height)
	end))

	data.bb = bb
	data.container = container
	data.char = char
	data.head = head
end

NAmanage.tvEnsure=function(plr)
	NAmanage.tvDetach(plr)
	if not plr then return end

	const data = {}
	NAStuff.tviewBillboards[plr] = data

	const function onCharAdded(char)
		NAmanage.tvAttach(plr, data, char)
	end

	data.charAddedConn = plr.CharacterAdded:Connect(onCharAdded)
	data.charRemovingConn = plr.CharacterRemoving:Connect(function()
		NAmanage.tvCleanupVisual(data)
	end)
	data.ancestryConn = plr.AncestryChanged:Connect(function(_, parent)
		if not parent then
			NAmanage.tvDetach(plr)
		end
	end)

	onCharAdded(getPlrChar(plr) or plr.Character)
end

cmd.register({
	name = "toolview",
	aliases = { "tview" },
	description = "3D tool viewer above a player's head",
	usage = "toolview <player> (tview)",
	requiresArguments = true,
	callback = function(...)
		const args = {...}
		const firstArg = args[1]
		const lowerFirst = type(firstArg) == "string" and Lower(firstArg)
		const isGlobal = lowerFirst == "all" or lowerFirst == "others"
		const targets = getPlr(NAmanage.PlayerQueryFromArgs(Unpack(args)))
		if #targets == 0 and not isGlobal then
			DoNotif("No players found", 2)
			return
		end

		for _, plr in targets do
			if plr and plr.Parent then
				NAmanage.tvEnsure(plr)
			end
		end

		if isGlobal then
			if NAStuff.tviewAddConn then NAStuff.tviewAddConn:Disconnect() end
			if NAStuff.tviewRemoveConn then NAStuff.tviewRemoveConn:Disconnect() end
			NAStuff.tviewGlobalMode = lowerFirst
			NAStuff.tviewAddConn = Services.Players.PlayerAdded:Connect(function(plr)
				if NAStuff.tviewGlobalMode == "others" and plr == Services.Players.LocalPlayer then return end
				NAmanage.tvEnsure(plr)
			end)
			NAStuff.tviewRemoveConn = Services.Players.PlayerRemoving:Connect(function(plr)
				NAmanage.tvDetach(plr)
			end)
		end
	end,
})

cmd.register({
	name = "untoolview",
	aliases = { "untview" },
	description = "Removes the tool viewer above a player's head",
	usage = "untview <player> (untview)",
	requiresArguments = true,
	callback = function(...)
		const args = {...}
		const firstArg = args[1]
		const lowerFirst = type(firstArg) == "string" and Lower(firstArg)
		const targets = getPlr(NAmanage.PlayerQueryFromArgs(Unpack(args)))
		if #targets == 0 and not (lowerFirst == "all" or lowerFirst == "others") then
			DoNotif("No players found", 2)
			return
		end

		for _, plr in targets do
			NAmanage.tvDetach(plr)
		end

		if lowerFirst == "all" or lowerFirst == "others" or lowerFirst == NAStuff.tviewGlobalMode then
			if NAStuff.tviewAddConn then NAStuff.tviewAddConn:Disconnect() NAStuff.tviewAddConn = nil end
			if NAStuff.tviewRemoveConn then NAStuff.tviewRemoveConn:Disconnect() NAStuff.tviewRemoveConn = nil end
			NAStuff.tviewGlobalMode = nil
		end
	end,
})

cmd.register({
	name = "toolview2",
	aliases = { "tview2" },
	description = "Live-updating tool viewer",
	usage = "toolview2 (tview2)",
	callback = function()
		if renderConn then renderConn:Disconnect() end
		NAlib.disconnect("toolviewer_render")
		renderConn = nil
		if playerAddConn then playerAddConn:Disconnect() end
		if playerRemoveConn then playerRemoveConn:Disconnect() end
		for _, c in toolConnections do NACaller(function() if c and c.Disconnect then c:Disconnect() end end) end
		toolConnections = {}

		if idkwhyididntmakethisbruh then idkwhyididntmakethisbruh:Destroy() idkwhyididntmakethisbruh = nil end

		idkwhyididntmakethisbruh = InstanceNew("ScreenGui")
		NAgui.NaProtectUI(idkwhyididntmakethisbruh)
		idkwhyididntmakethisbruh.Name = "ToolViewGui"
		idkwhyididntmakethisbruh.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

		const main = InstanceNew("Frame")
		main.Name = "Main"
		main.Size = UDim2.new(0.4, 0, 0.5, 0)
		main.Position = UDim2.new(0.5, 0, 0.5, 0)
		main.AnchorPoint = Vector2.new(0.5, 0.5)
		main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
		main.BorderSizePixel = 0
		main.ZIndex = 10
		main.Active = true
		main.Selectable = true
		main.Parent = idkwhyididntmakethisbruh
		InstanceNew("UICorner", main).CornerRadius = UDim.new(0, 6)

		const topbar = InstanceNew("Frame")
		topbar.Size = UDim2.new(1, 0, 0, 35)
		topbar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
		topbar.BorderSizePixel = 0
		topbar.ZIndex = 11
		topbar.Active = true
		topbar.Selectable = true
		topbar.Parent = main
		InstanceNew("UICorner", topbar).CornerRadius = UDim.new(0, 6)

		const title = InstanceNew("TextLabel")
		title.Text = "Tool Viewer"
		title.Size = UDim2.new(1, -70, 1, 0)
		title.Position = UDim2.new(0, 10, 0, 0)
		title.BackgroundTransparency = 1
		title.TextColor3 = Color3.new(1, 1, 1)
		title.Font = Enum.Font.SourceSansBold
		title.TextSize = 18
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.ZIndex = 11
		title.Parent = topbar

		const closeBtn = InstanceNew("TextButton")
		closeBtn.Size = UDim2.new(0, 30, 1, 0)
		closeBtn.Position = UDim2.new(1, -35, 0, 0)
		closeBtn.Text = "X"
		closeBtn.Font = Enum.Font.SourceSansBold
		closeBtn.TextSize = 16
		closeBtn.TextColor3 = Color3.new(1, 1, 1)
		closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
		closeBtn.ZIndex = 11
		closeBtn.Parent = topbar
		InstanceNew("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

		const minimizeBtn = InstanceNew("TextButton")
		minimizeBtn.Size = UDim2.new(0, 30, 1, 0)
		minimizeBtn.Position = UDim2.new(1, -70, 0, 0)
		minimizeBtn.Text = "-"
		minimizeBtn.Font = Enum.Font.SourceSansBold
		minimizeBtn.TextSize = 16
		minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
		minimizeBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
		minimizeBtn.ZIndex = 11
		minimizeBtn.Parent = topbar
		InstanceNew("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

		const scroll = InstanceNew("ScrollingFrame")
		scroll.Name = "Content"
		scroll.Size = UDim2.new(1, 0, 1, -35)
		scroll.Position = UDim2.new(0, 0, 0, 35)
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.ScrollBarThickness = 6
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ZIndex = 10
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.Parent = main

		const list = InstanceNew("UIListLayout")
		list.Padding = UDim.new(0, 12)
		list.SortOrder = Enum.SortOrder.LayoutOrder
		list.Parent = scroll

		const sections = {}
		const pendingUpdates = {}
		local isOpen = true

		const function untrackConn(conn)
			for i = #toolConnections, 1, -1 do
				if toolConnections[i] == conn then
					table.remove(toolConnections, i)
				end
			end
		end

		const function disconnectAll(list)
			for i = #list, 1, -1 do
				const conn = list[i]
				NACaller(function()
					if conn and conn.Disconnect then conn:Disconnect() end
				end)
				untrackConn(conn)
				list[i] = nil
			end
		end

		const function registerConn(store, conn)
			if conn then
				Insert(store, conn)
				Insert(toolConnections, conn)
			end
		end

		const function makeToolBtn(tool, isEquipped)
			const hasImg = tool.TextureId and tool.TextureId ~= ""
			const btn = hasImg and InstanceNew("ImageButton") or InstanceNew("TextButton")
			btn.Size = UDim2.new(0, 50, 0, 50)
			btn.Name = tool.Name
			btn.BackgroundColor3 = isEquipped and NAStuff.TOOLVIEW_EQUIPPED_COLOR or NAStuff.TOOLVIEW_IDLE_COLOR
			btn.AutoButtonColor = false
			btn.ZIndex = 10
			InstanceNew("UICorner", btn).CornerRadius = UDim.new(0, 6)

			if hasImg then
				btn.Image = tool.TextureId
			else
				btn.Text = tool.Name
				btn.TextScaled = true
				btn.TextColor3 = Color3.new(1, 1, 1)
				btn.Font = Enum.Font.SourceSans
			end

			return btn
		end

		const function updateTools(plr)
			const sec = sections[plr]
			if not sec or not sec.Holder or not sec.Holder.Parent then return end

			for _, btn in sec.Holder:GetChildren() do
				if btn:IsA("GuiButton") then btn:Destroy() end
			end

			if not plr then return end

			const tools = {}

			const bp = plr:FindFirstChildOfClass("Backpack") or plr:FindFirstChild("Backpack")
			if bp then
				for _, t in bp:GetChildren() do
					if t:IsA("Tool") then Insert(tools, t) end
				end
			end

			const char = NAmanage.PlayerArgChar(plr)
			if char then
				for _, t in char:GetChildren() do
					if t:IsA("Tool") then Insert(tools, t) end
				end
			end

			table.sort(tools, function(a, b)
				return Lower((a and a.Name) or "") < Lower((b and b.Name) or "")
			end)

			for _, t in tools do
				if t then
					makeToolBtn(t, char and t.Parent == char).Parent = sec.Holder
				end
			end
		end

		const function queueUpdate(plr)
			if not isOpen or pendingUpdates[plr] then return end
			pendingUpdates[plr] = true
			task.defer(function()
				pendingUpdates[plr] = nil
				if isOpen and sections[plr] then
					updateTools(plr)
				end
			end)
		end

		const function createSection(plr)
			if not plr then return end
			if sections[plr] then
				updateTools(plr)
				return
			end

			const frame = InstanceNew("Frame")
			frame.Size = UDim2.new(1, -10, 0, 100)
			frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
			frame.BorderSizePixel = 0
			frame.ZIndex = 10
			frame.Parent = scroll
			InstanceNew("UICorner", frame).CornerRadius = UDim.new(0, 6)

			const name = InstanceNew("TextLabel")
			name.Size = UDim2.new(1, -10, 0, 30)
			name.Position = UDim2.new(0, 5, 0, 5)
			name.BackgroundTransparency = 1
			name.Text = nameChecker(plr)
			name.Font = Enum.Font.SourceSansSemibold
			name.TextSize = 18
			name.TextColor3 = Color3.new(1, 1, 1)
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.ZIndex = 10
			name.Parent = frame

			const holder = InstanceNew("ScrollingFrame")
			holder.Name = "ToolHolder"
			holder.Position = UDim2.new(0, 5, 0, 35)
			holder.Size = UDim2.new(1, -10, 0, 55)
			holder.CanvasSize = UDim2.new(0, 0, 0, 0)
			holder.ScrollBarThickness = 4
			holder.ScrollingDirection = Enum.ScrollingDirection.X
			holder.AutomaticCanvasSize = Enum.AutomaticSize.X
			holder.BackgroundTransparency = 1
			holder.BorderSizePixel = 0
			holder.ZIndex = 10
			holder.Parent = frame

			const hList = InstanceNew("UIListLayout")
			hList.Padding = UDim.new(0, 6)
			hList.FillDirection = Enum.FillDirection.Horizontal
			hList.SortOrder = Enum.SortOrder.LayoutOrder
			hList.Parent = holder

			const sec = {
				Frame = frame,
				Holder = holder,
				charConns = {},
				backpackConns = {},
				playerConns = {}
			}
			sections[plr] = sec

			const function connectBackpack(bp)
				disconnectAll(sec.backpackConns)
				if typeof(bp) ~= "Instance" then return end
				registerConn(sec.backpackConns, NAmanage.childAdd(bp, function(item)
					if item:IsA("Tool") then queueUpdate(plr) end
				end, function(item)
					return item and item:IsA("Tool")
				end))
				registerConn(sec.backpackConns, NAmanage.childRem(bp, function(item)
					if item:IsA("Tool") then queueUpdate(plr) end
				end, function(item)
					return item and item:IsA("Tool")
				end))
			end

			const function connectCharacter(char)
				disconnectAll(sec.charConns)
				if typeof(char) ~= "Instance" then return end
				registerConn(sec.charConns, NAmanage.childAdd(char, function(item)
					if item:IsA("Tool") then queueUpdate(plr) end
				end, function(item)
					return item and item:IsA("Tool")
				end))
				registerConn(sec.charConns, NAmanage.childRem(char, function(item)
					if item:IsA("Tool") then queueUpdate(plr) end
				end, function(item)
					return item and item:IsA("Tool")
				end))
			end

			registerConn(sec.playerConns, NAmanage.childAdd(plr, function(child)
				if typeof(child) == "Instance" and child:IsA("Backpack") then
					connectBackpack(child)
					queueUpdate(plr)
				end
			end, function(child)
				return typeof(child) == "Instance" and child:IsA("Backpack")
			end))
			registerConn(sec.playerConns, NAmanage.childRem(plr, function(child)
				if typeof(child) == "Instance" and child:IsA("Backpack") then
					disconnectAll(sec.backpackConns)
					queueUpdate(plr)
				end
			end, function(child)
				return typeof(child) == "Instance" and child:IsA("Backpack")
			end))
			registerConn(sec.playerConns, plr.CharacterAdded:Connect(function(char)
				connectCharacter(char)
				queueUpdate(plr)
			end))
			registerConn(sec.playerConns, plr.CharacterRemoving:Connect(function()
				disconnectAll(sec.charConns)
				queueUpdate(plr)
			end))

			connectBackpack(plr:FindFirstChildOfClass("Backpack") or plr:FindFirstChild("Backpack"))
			connectCharacter(plr.Character or getPlrChar(plr))
			updateTools(plr)
		end

		const function removeSection(plr)
			const sec = sections[plr]
			if not sec then return end
			pendingUpdates[plr] = nil
			disconnectAll(sec.charConns)
			disconnectAll(sec.backpackConns)
			disconnectAll(sec.playerConns)
			if sec.Frame then sec.Frame:Destroy() end
			sections[plr] = nil
		end

		for _, plr in __lt.cm("Players", "GetPlayers") do
			createSection(plr)
		end

		playerAddConn = Services.Players.PlayerAdded:Connect(function(plr)
			createSection(plr)
		end)
		playerRemoveConn = Services.Players.PlayerRemoving:Connect(function(plr)
			removeSection(plr)
		end)

		local minimized = false
		MouseButtonFix(minimizeBtn, function()
			minimized = not minimized
			scroll.Visible = not minimized
			main.Size = minimized and UDim2.new(0.4, 0, 0.05, 0) or UDim2.new(0.4, 0, 0.5, 0)
		end)

		MouseButtonFix(closeBtn, function()
			isOpen = false
			if renderConn then renderConn:Disconnect() end
			NAlib.disconnect("toolviewer_render")
			renderConn = nil
			if playerAddConn then playerAddConn:Disconnect() end
			if playerRemoveConn then playerRemoveConn:Disconnect() end
			const toRemove = {}
			for plr in sections do
				Insert(toRemove, plr)
			end
			for _, plr in toRemove do
				removeSection(plr)
			end
			for _, c in toolConnections do NACaller(function() if c and c.Disconnect then c:Disconnect() end end) end
			toolConnections = {}
			if idkwhyididntmakethisbruh then idkwhyididntmakethisbruh:Destroy() idkwhyididntmakethisbruh = nil end
		end)

		NAgui.dragger(main,topbar)
	end,
})


cmd.register({
	name = "waveat",
	aliases = { "wat" },
	description = "Wave to a player or NPC",
	usage = "waveat <player|npc:filter> (wat)",
	requiresArguments = true,
	callback = function(...)
		const playerName = (...)
		const targets = getPlr(playerName)
		if #targets == 0 then return end
		const plr = targets[1]
		const char = getChar()
		const humanoid = char and char:FindFirstChildOfClass("Humanoid")
		const localRoot = char and getRoot(char)
		if not (localRoot and humanoid) then return end
		const oldCFrame = NAmanage.UG_clientCFrame(localRoot) or localRoot.CFrame
		const targetRoot = NAmanage.PlayerArgRoot(plr)
		if targetRoot then
			NAmanage.UG_setClientCFrame(localRoot, targetRoot.CFrame * CFrame.new(0, 0, -3))
			const charPos = localRoot.Position
			const pos = targetRoot.Position
			const newCFrame = CFrame.new(charPos, Vector3.new(pos.X, charPos.Y, pos.Z))
			NAmanage.UG_pivotModel(char, newCFrame)
			const waveAnim = InstanceNew("Animation")
			if humanoid.RigType == Enum.HumanoidRigType.R15 then
				waveAnim.AnimationId = "rbxassetid://507770239"
			else
				waveAnim.AnimationId = "rbxassetid://128777973"
			end
			const wave = humanoid:LoadAnimation(waveAnim)
			wave:Play(-1, 5, -1)
			Wait(1.6)
			wave:Stop()
			NAmanage.UG_setClientCFrame(localRoot, oldCFrame)
		end
	end,
})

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

cmd.register({
	name = "headbang",
	aliases = { "mouthbang", "headfuck", "mouthfuck", "facebang", "facefuck", "hb", "mb" },
	description = "Bang them in the mouth because you are gay",
	usage = "headbang <player> (mouthbang,headfuck,mouthfuck,facebang,facefuck,hb,mb)",
	requiresArguments = true,
	sfwRestricted = true,
	callback = function(h, d)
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
	end,
})

cmd.register({
	name = "unheadbang",
	aliases = { "unmouthbang", "unhb", "unmb" },
	description = "Stops headbang",
	usage = "unheadbang (unmouthbang,unhb,unmb)",
	sfwRestricted = true,
	callback = function()
		originalIO.stopHeadbang()
	end,
})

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

cmd.register({
	name = "jerkuser",
	aliases = { "jorkuser", "handjob", "hjob", "handj" },
	description = "Lay under them and vibe",
	usage = "jerkuser <player> (jorkuser, handjob, hjob, handj)",
	requiresArguments = true,
	sfwRestricted = true,
	callback = function(h, d)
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
	end,
})

cmd.register({
	name = "unjerkuser",
	aliases = { "unjorkuser", "unhandjob", "unhjob", "unhandj" },
	description = "Stop the jerk user action",
	usage = "unjerkuser (unjorkuser, unhandjob, unhjob, unhandj)",
	sfwRestricted = true,
	callback = function()
		originalIO.stopJerkUser()
	end,
})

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

cmd.register({
	name = "suck",
	aliases = { "dicksuck" },
	description = "suck it",
	usage = "suck <player> <number>",
	requiresArguments = true,
	sfwRestricted = true,
	callback = function(h,d)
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
	end,
})

cmd.register({
	name = "unsuck",
	aliases = { "undicksuck" },
	description = "no more fun",
	sfwRestricted = true,
	callback = function()
		originalIO.stopSuck()
	end,
})

cmd.register({
	name = "improvetextures",
	description = "Switches Textures",
	callback = function()
		opt.hiddenprop(SafeGetService("MaterialService"), "Use2022Materials", true)
	end,
})

cmd.register({
	name = "undotextures",
	description = "Switches Textures",
	callback = function()
		opt.hiddenprop(SafeGetService("MaterialService"), "Use2022Materials", false)
	end,
})

cmd.register({
	name = "serverlist",
	aliases = { "serverlister", "slist" },
	description = "open the native server browser",
	usage = "serverlist (serverlister,slist)",
	callback = function()
		if type(NAmanage.ServerList_Toggle) == "function" then
			NAmanage.ServerList_Toggle()
		else
			DoNotif("Server List is unavailable.", 3, "Nameless Admin")
		end
	end,
})

cmd.register({
	name = "keyboard",
	description = "provides a keyboard gui for mobile users",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.gitlab.io/uuuuuuu/VirtualKeyboard.lua");
	end,
})

cmd.register({
	name = "autoclicker",
	description = "provides a autoclicker gui",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.gitlab.io/uuuuuuu/AutoClicker.luau");
	end,
})

cmd.register({
	name = "backpack",
	description = "provides a custom backpack gui",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.gitlab.io/uuuuuuu/mobileBACKPACK.lua");
	end,
})

cmd.register({
	name = "unloadbackpack",
	aliases = { "unbackpack" },
	description = "unloads the custom backpack gui",
	usage = "unloadbackpack (unbackpack)",
	callback = function()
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
	end,
})

-- patched
cmd.register({
	name = "reserveserver",
	aliases = { "privateserver", "ps", "rs" },
	description = "Teleports to a reserved server or creates one if code is missing",
	usage = "reserveserver [code/link] [instanceId] | reserveserver debug [placeId] [seed]",
	patched = true,
	callback = function(code,instanceArg,debugInput)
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
	end,
})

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

originalIO.gatherPlayerTools=function()
	const char = getChar()
	const backpack = getBp()
	const tools = {}

	if not char and not backpack then
		return char, backpack, tools
	end

	const seen = {}
	const function considerTool(tool)
		if typeof(tool) == "Instance" and tool:IsA("Tool") and not seen[tool] then
			seen[tool] = true
			Insert(tools, tool)
		end
	end

	if backpack then
		for _, item in backpack:GetChildren() do
			considerTool(item)
		end
	end

	if char then
		for _, item in char:GetChildren() do
			considerTool(item)
		end
	end

	table.sort(tools, function(a, b)
		return Lower(a.Name) < Lower(b.Name)
	end)

	return char, backpack, tools
end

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

originalIO.findToolImage=function(tool)
	if not tool then
		return nil
	end

	const direct = originalIO.safeToolImage(tool, { "TextureId", "TextureID", "Texture", "Image" })
	if direct then
		return direct
	end

	for _, desc in NAmanage.QueryDescendants(tool, "Instance") do
		local image
		if desc:IsA("Decal") or desc:IsA("Texture") then
			image = originalIO.safeToolImage(desc, { "Texture" })
		elseif desc:IsA("SpecialMesh") or desc:IsA("Mesh") or desc:IsA("DataModelMesh") then
			image = originalIO.safeToolImage(desc, { "TextureId" })
		elseif desc:IsA("MeshPart") or desc:IsA("UnionOperation") or desc:IsA("BasePart") then
			image = originalIO.safeToolImage(desc, { "TextureID", "TextureId" })
		elseif desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
			image = originalIO.safeToolImage(desc, { "Image" })
		else
			image = originalIO.safeToolImage(desc, { "Texture", "TextureId", "TextureID", "Image" })
		end
		if image then
			return image
		end
	end

	return nil
end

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

originalIO.equipToolInstance=function(toolRef)
	if typeof(toolRef) ~= "Instance" or not toolRef:IsA("Tool") then
		DoNotif("Tool is no longer available.", 2)
		return false
	end

	const charNow = getChar()
	if not charNow then
		DoNotif("Could not find your character.", 2)
		return false
	end

	local target = toolRef
	if not (target and target.Parent) then
		const currentBp = getBp()
		if currentBp then
			const found = currentBp:FindFirstChild(toolRef.Name)
			if found and found:IsA("Tool") then
				target = found
			end
		end
	end

	if not target or not target:IsA("Tool") then
		DoNotif("Tool is no longer available.", 2)
		return false
	end

	const targetRef = target
	Defer(function()
		const charLater = getChar()
		if not charLater then
			return
		end

		local toolToEquip = targetRef
		if not (toolToEquip and toolToEquip.Parent) then
			const laterBackpack = getBp()
			if laterBackpack then
				const foundLater = laterBackpack:FindFirstChild(toolRef.Name)
				if foundLater and foundLater:IsA("Tool") then
					toolToEquip = foundLater
				end
			end
		end

		if toolToEquip and toolToEquip:IsA("Tool") and toolToEquip.Parent ~= charLater then
			toolToEquip.Parent = charLater
		end
	end)

	return true
end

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

originalIO.startLoopForTool=function(toolRef)
	if typeof(toolRef) ~= "Instance" or not toolRef:IsA("Tool") then
		DoNotif("Select a valid tool to loop equip.", 2)
		return
	end

	const displayName = toolRef.Name
	const filterLower = Lower(displayName)

	originalIO.stopEquipToolLoop(true)

	ToolLoopCons.filter = filterLower
	ToolLoopCons.display = displayName
	ToolLoopCons.warned = false

	originalIO.equipToolInstance(toolRef)

	ToolLoopCons.loop = NAlib.reconnect("equiptool_loop", Services.RunService.RenderStepped:Connect(function()
		if not ToolLoopCons.filter then
			return
		end

		const currentChar = getChar()
		if not currentChar then
			return
		end

		const currentBackpack = getBp()
		if not currentBackpack then
			return
		end

		const function findMatch(container)
			for _, tool in container:GetChildren() do
				if tool:IsA("Tool") and Lower(tool.Name):find(filterLower, 1, true) then
					return tool
				end
			end
		end

		if findMatch(currentChar) then
			ToolLoopCons.warned = false
			return
		end

		const match = findMatch(currentBackpack)
		if match then
			ToolLoopCons.warned = false
			originalIO.equipToolInstance(match)
		elseif not ToolLoopCons.warned then
			DoNotif(Format("Loop equip: \"%s\" not found.", ToolLoopCons.display), 2)
			ToolLoopCons.warned = true
		end
	end))

	DoNotif(Format("Loop equip enabled for \"%s\". Use unloopequiptool to stop.", displayName), 3)
end

originalIO.stopMultiTool=function(silent)
	const function dropConn(key)
		const conn = MultiToolCons[key]
		if conn then
			MultiToolCons[key] = nil
			NACaller(function()
				if conn and conn.Disconnect then conn:Disconnect() end
			end)
		end
	end

	dropConn("loop")
	dropConn("charChildAdded")
	dropConn("charChildRemoved")
	dropConn("backpackChildAdded")
	dropConn("charAdded")
	dropConn("playerChildAdded")

	MultiToolCons.tracked = nil
	MultiToolCons.equipToken = nil
	MultiToolCons.restacking = nil
	MultiToolCons.enabled = false

	if not silent then
		DoNotif("Multitool disabled.", 2)
	end
end

NAmanage._routeParts[15] = { 140, 133 }
