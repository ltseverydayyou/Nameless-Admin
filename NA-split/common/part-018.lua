--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE-MIT.html
]]
NAmanage.ESP_PlayerLocatorEnableDrawing = function(force)
	if not NAmanage.DrawingTriangleSupported(true) then
		NAStuff.ESP_PlayerLocatorEnabled = true
		NAmanage.ESP_PlayerLocatorUseGuiFallback()
		return
	end
	if NAStuff.ESP_PlayerLocatorEnabled and not force and NAlib.isConnected("esp_player_locator_loop") and NAStuff.ESP_PlayerLocatorBackend == "drawing" then return end
	NAStuff.ESP_PlayerLocatorEnabled = true
	NAStuff.ESP_PlayerLocatorBackend = "drawing"

	if NAStuff.ESP_PlayerLocatorGui and NAStuff.ESP_PlayerLocatorGui.Parent then
		NAStuff.ESP_PlayerLocatorGui:Destroy()
		NAStuff.ESP_PlayerLocatorGui = nil
	end

	NAStuff.ESP_PlayerLocatorArrows = NAStuff.ESP_PlayerLocatorArrows or {}
	const arrows = NAStuff.ESP_PlayerLocatorArrows
	const holderState = {}
	local activeCount = 0
	const keys = {}
	local cursor = 1
	local accum = 0
	local lastCleanup = 0

	const function removeHolder(model, holder)
		if not holder then return end
		arrows[model] = nil
		if holderState[holder] then
			holderState[holder] = nil
			activeCount -= 1
		end
		NAmanage.ESP_LocatorDisposeHolder(holder)
	end

	NAStuff.ESP_PlayerLocatorRelease = removeHolder

	const function getHolder(model)
		local holder = arrows[model]
		if type(holder) == "table" and holder.drawingArrow then
			return holder
		end
		removeHolder(model, holder)
		const maxActive = math.clamp(math.floor(tonumber(NAStuff.ESP_PlayerLocatorMaxArrows) or 180), 24, 500)
		if activeCount >= maxActive then
			return nil
		end
		const tri = NAmanage.DrawingCreateTriangle(Color3.new(1, 1, 1), 1)
		if not tri then
			NAmanage.ESP_PlayerLocatorUseGuiFallback()
			return nil
		end
		holder = { drawingArrow = tri }
		arrows[model] = holder
		holderState[holder] = {}
		activeCount += 1
		return holder
	end


	for _, holder in arrows do
		if type(holder) == "table" and holder.drawingArrow then
			activeCount += 1
			holderState[holder] = {}
		end
	end

	NAlib.disconnect("esp_player_locator_loop")
	NAlib.connect("esp_player_locator_loop", Services.RunService.RenderStepped:Connect(function(dt)
		if not NAStuff.ESP_PlayerLocatorEnabled then return end
		accum += tonumber(dt) or 0
		const updateRate = math.clamp(tonumber(NAStuff.ESP_PlayerLocatorUpdateRate) or 18, 8, 60)
		const stepInterval = 1 / updateRate
		if accum < stepInterval then
			return
		end
		accum = 0

		const cam = Services.Workspace.CurrentCamera
		const vp = cam and cam.ViewportSize
		if not vp or vp.X < 16 or vp.Y < 16 then
			const now = os.clock()
			for _, holder in arrows do
				const state = holderState[holder]
				if state and not state.hiddenAt then
					state.hiddenAt = now
					NAmanage.ESP_LocatorHideDrawing(holder)
				end
			end
			return
		end

		const size = math.clamp(tonumber(NAStuff.ESP_PlayerLocatorSize) or 26, 12, 128)
		const textOn = (NAStuff.ESP_PlayerLocatorShowText == true)
		const textSize = math.clamp(tonumber(NAStuff.ESP_PlayerLocatorTextSize) or 14, 10, 48)
		const perStep = math.clamp(math.floor(tonumber(NAStuff.ESP_PlayerLocatorPerStep) or 64), 12, 400)
		const staleSeconds = math.clamp(tonumber(NAStuff.ESP_PlayerLocatorHoldSeconds) or 0.5, 0.15, 3)
		const now = os.clock()

		const lp = Services.Players.LocalPlayer
		const localChar = lp and lp.Character
		const localRoot = localChar and getRoot(localChar)

		const cx, cy = vp.X * 0.5, vp.Y * 0.5
		const margin = math.min(16 + size * 0.5, cx - 1, cy - 1)
		const minX, maxX = margin, vp.X - margin
		const minY, maxY = margin, vp.Y - margin

		if cursor > #keys then
			NAmanage.ESP_LocatorFillKeys(espCONS, keys)
			cursor = 1
		end
		const first, last = cursor, math.min(#keys, cursor + perStep - 1)
		cursor = last + 1
		for i = first, last do
			const model = keys[i]
			const data = espCONS[model]

			if data and data.isNPC ~= true and model and model.Parent and NAmanage.IsValidESPModel(model, false) then
				const targetPart = getRoot(model) or getHead(model) or NAmanage.ESP_FirstBasePart(model)
				const pos = targetPart and targetPart.Position or NAgui.getInstanceWorldPosition(model)
				if pos then
					const v3 = cam:WorldToViewportPoint(pos)
					const x, y, z = v3.X, v3.Y, v3.Z
					const onScreen = (z > 0 and x >= 0 and x <= vp.X and y >= 0 and y <= vp.Y)
					if onScreen then
						const holder = arrows[model]
						const hs = holderState[holder]
						if hs and not hs.hiddenAt then
							hs.hiddenAt = now
							NAmanage.ESP_LocatorHideDrawing(holder)
						end
					else
						const holder = getHolder(model)
						if NAStuff.ESP_PlayerLocatorBackend ~= "drawing" then return end
						if type(holder) == "table" and holder.drawingArrow then
							local owner = data.ownerPlayer
							if not (owner and owner.Parent) then
								owner = __lt.cm("Players", "GetPlayerFromCharacter", model)
								if owner then
									data.ownerPlayer = owner
								end
							end
							const col = (NAStuff.ESP_UseCustomColor == true and NAStuff.ESP_CustomColor)
								or (owner and owner.Team and owner.Team.TeamColor and owner.Team.TeamColor.Color)
								or Color3.new(1, 1, 1)

							local dirX, dirY = NAmanage.ESP_LocatorDirection(cam, pos, v3, vp)

							const sx = (cx - margin) / math.max(1e-4, math.abs(dirX))
							const sy = (cy - margin) / math.max(1e-4, math.abs(dirY))
							const scale = math.min(sx, sy)
							local px = cx + (dirX * scale)
							local py = cy + (dirY * scale)
							if px < minX then px = minX elseif px > maxX then px = maxX end
							if py < minY then py = minY elseif py > maxY then py = maxY end

							if not NAmanage.DrawingUpdateTriangle(holder.drawingArrow, px, py, dirX, dirY, size, col, 1) then
								NAmanage.ESP_PlayerLocatorUseGuiFallback()
								return
							end
							const hs = holderState[holder]
							if hs then hs.hiddenAt = nil end

							if textOn then
								local nm = (owner and nameChecker(owner)) or (model and model.Name) or "Player"
								if localRoot then
									const d = math.floor((localRoot.Position - pos).Magnitude + 0.5)
									nm = nm.." | "..tostring(d).." studs"
								end
								const gap = 8 + math.floor(size * 0.5)
								local lx = px - (dirX * gap)
								local ly = py - (dirY * gap)
								if lx < 4 then lx = 4 elseif lx > (vp.X - 4) then lx = vp.X - 4 end
								if ly < 4 then ly = 4 elseif ly > (vp.Y - 4) then ly = vp.Y - 4 end
								if not NAmanage.ESP_LocatorDrawLabel(holder, nm, col, textSize, lx, ly) then
									NAmanage.ESP_PlayerLocatorUseGuiFallback()
									return
								end
							elseif holder.drawingLabel then
								pcall(function()
									holder.drawingLabel.Visible = false
								end)
							end
						end
					end
				else
					removeHolder(model, arrows[model])
				end
			else
				removeHolder(model, arrows[model])
			end
		end

		if now - lastCleanup >= 0.2 then
			lastCleanup = now
			for model, holder in arrows do
				const hs = holderState[holder]
				const stale = not hs or (hs.hiddenAt and now - hs.hiddenAt > staleSeconds)
				const data = espCONS[model]
				const invalid = (not model) or (not data) or data.isNPC == true or (not model.Parent) or (not NAmanage.IsValidESPModel(model, false))
				const hasArrow = type(holder) == "table" and holder.drawingArrow ~= nil
				if invalid or (not hasArrow) or stale then
					removeHolder(model, holder)
				end
			end
		end
	end))
end

NAmanage.ESP_PlayerLocatorEnable = function(force)
	const targetBackend = NAmanage.ESP_PlayerLocatorShouldUseDrawing() and "drawing" or "gui"
	const currentBackend = tostring(NAStuff.ESP_PlayerLocatorBackend or "")
	if NAlib.isConnected("esp_player_locator_loop") and (force or currentBackend ~= targetBackend) then
		NAmanage.ESP_PlayerLocatorDisable()
	end
	if targetBackend == "drawing" then
		NAmanage.ESP_PlayerLocatorEnableDrawing(force)
	else
		NAmanage.ESP_PlayerLocatorEnableGui(force)
	end
end

NAmanage.ESP_PlayerLocatorDisable = function()
	NAStuff.ESP_PlayerLocatorEnabled = false
	NAlib.disconnect("esp_player_locator_loop")
	if NAStuff.ESP_PlayerLocatorArrows then
		for _, holder in NAStuff.ESP_PlayerLocatorArrows do
			NAmanage.ESP_LocatorDisposeHolder(holder)
		end
	end
	NAStuff.ESP_PlayerLocatorRelease = nil
	NAStuff.ESP_PlayerLocatorArrows = {}
	NAStuff.ESP_PlayerLocatorBackend = nil
	if NAStuff.ESP_PlayerLocatorGui then
		NAStuff.ESP_PlayerLocatorGui:Destroy()
		NAStuff.ESP_PlayerLocatorGui = nil
	end
end

NAmanage.RegisterUnloadCleanup("esp_locators", function()
	NAmanage.ESP_LocatorDisable()
	NAmanage.ESP_PlayerLocatorDisable()
end)

NAmanage.ItemESPColor = NAmanage.ItemESPColor or function()
	return NAmanage.GetPartESPColor("ESP_PartColor_Item", Color3.fromRGB(90, 255, 135))
end

NAmanage.ItemESPEnsureState = NAmanage.ItemESPEnsureState or function()
	NAStuff.itemESPList = type(NAStuff.itemESPList) == "table" and NAStuff.itemESPList or {}
	NAStuff.itemESPSet = type(NAStuff.itemESPSet) == "table" and NAStuff.itemESPSet or {}
	NAStuff.itemESPToolMap = type(NAStuff.itemESPToolMap) == "table" and NAStuff.itemESPToolMap or {}
	NAStuff.itemESPPartMap = type(NAStuff.itemESPPartMap) == "table" and NAStuff.itemESPPartMap or {}
	return NAStuff.itemESPList, NAStuff.itemESPSet, NAStuff.itemESPToolMap, NAStuff.itemESPPartMap
end

NAmanage.ItemESPRemoveTool = NAmanage.ItemESPRemoveTool or function(tool)
	NAmanage.ItemESPEnsureState()
	const part = NAStuff.itemESPToolMap and NAStuff.itemESPToolMap[tool] or nil
	if typeof(part) == "Instance" then
		NAmanage.PartESP_QueueRemove(part)
		NAmanage.RemoveEspFromPart(part)
		if NAStuff.itemESPSet then
			NAStuff.itemESPSet[part] = nil
		end
		if NAStuff.itemESPPartMap then
			NAStuff.itemESPPartMap[part] = nil
		end
		const listMap = NAmanage.ESP_GetListMap(NAStuff.itemESPList)
		if type(listMap) == "table" then
			NAmanage.ESP_ListRemove(NAStuff.itemESPList, listMap, part)
		end
	end
	if NAStuff.itemESPToolMap then
		NAStuff.itemESPToolMap[tool] = nil
	end
end

NAmanage.ItemESPTrackTool = NAmanage.ItemESPTrackTool or function(tool, force)
	NAmanage.ItemESPEnsureState()
	if not NAmanage.isDroppedTool(tool) then
		NAmanage.ItemESPRemoveTool(tool)
		return false
	end
	const part = NAmanage.toolPart(tool)
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") then
		return false
	end
	const previous = NAStuff.itemESPToolMap and NAStuff.itemESPToolMap[tool] or nil
	if previous and previous ~= part then
		NAmanage.ItemESPRemoveTool(tool)
	end
	NAStuff.itemESPToolMap[tool] = part
	NAStuff.itemESPPartMap[part] = tool
	NAStuff.itemESPSet[part] = true
	const listMap = NAmanage.ESP_GetListMap(NAStuff.itemESPList)
	if type(listMap) == "table" then
		NAmanage.ESP_ListAdd(NAStuff.itemESPList, listMap, part)
	end
	if force ~= true and previous == part and type(NAStuff.partESPPartMap) == "table" and NAStuff.partESPPartMap[part] ~= nil then
		return true
	end
	const itemName = tostring(tool.Name or "Item")
	NAmanage.PartESP_QueueCreate(part, NAmanage.ItemESPColor(), NAStuff.ESP_PartTransparency or 0.45, function(p)
		return NAStuff.itemESPSet and NAStuff.itemESPSet[p] == true
			and NAStuff.itemESPPartMap and NAmanage.isDroppedTool(NAStuff.itemESPPartMap[p])
	end, itemName)
	return true
end

NAmanage.ItemESPRefresh = NAmanage.ItemESPRefresh or function(force, fullScan)
	NAmanage.ItemESPEnsureState()
	if NAStuff.itemESPEnabled ~= true then
		return 0
	end
	const seenParts = {}
	local count = 0
	for _, tool in NAmanage.toolList(fullScan == true) do
		if NAmanage.ItemESPTrackTool(tool, force) then
			const part = NAStuff.itemESPToolMap and NAStuff.itemESPToolMap[tool] or nil
			if part then
				seenParts[part] = true
				count += 1
			end
		end
	end
	for i = #(NAStuff.itemESPList or {}), 1, -1 do
		const part = NAStuff.itemESPList[i]
		const tool = NAStuff.itemESPPartMap and NAStuff.itemESPPartMap[part] or nil
		if not (part and part.Parent and seenParts[part] and NAmanage.isDroppedTool(tool)) then
			if tool then
				NAmanage.ItemESPRemoveTool(tool)
			else
				NAmanage.RemoveEspFromPart(part)
				if NAStuff.itemESPSet then
					NAStuff.itemESPSet[part] = nil
				end
				if NAStuff.itemESPPartMap then
					NAStuff.itemESPPartMap[part] = nil
				end
				const listMap = NAmanage.ESP_GetListMap(NAStuff.itemESPList)
				if type(listMap) == "table" then
					NAmanage.ESP_ListRemove(NAStuff.itemESPList, listMap, part)
				else
					table.remove(NAStuff.itemESPList, i)
				end
			end
		end
	end
	return count
end

NAmanage.ItemESPEnable = NAmanage.ItemESPEnable or function()
	NAmanage.ItemESPEnsureState()
	NAStuff.itemESPEnabled = true
	NAmanage.initToolCache()
	const count = NAmanage.ItemESPRefresh(false, true)
	NAlib.disconnect("itemesp_loop")
	local nextRefresh = 0
	local nextFullRefresh = 0
	NAlib.connect("itemesp_loop", Services.RunService.Heartbeat:Connect(function()
		if NAStuff.itemESPEnabled ~= true then
			NAlib.disconnect("itemesp_loop")
			return
		end
		const now = tick()
		if now >= nextRefresh then
			nextRefresh = now + 1
			const fullScan = now >= nextFullRefresh
			if fullScan then
				nextFullRefresh = now + 2
			end
			NAmanage.ItemESPRefresh(false, fullScan)
		end
	end))
	NAlib.disconnect("itemesp_workspace_add")
	NAlib.connect("itemesp_workspace_add", NAmanage.descAdd(Services.Workspace, function(inst)
		if NAStuff.itemESPEnabled ~= true then return end
		if inst:IsA("Tool") then
			NAmanage.addToolCache(inst)
			Defer(function()
				if NAStuff.itemESPEnabled == true then
					NAmanage.ItemESPTrackTool(inst)
				end
			end)
		elseif inst:IsA("BasePart") then
			const tool = inst:FindFirstAncestorWhichIsA("Tool")
			if tool then
				NAmanage.addToolCache(tool)
				Defer(function()
					if NAStuff.itemESPEnabled == true then
						NAmanage.ItemESPTrackTool(tool)
					end
				end)
			end
		end
	end, function(inst)
		return inst and (inst:IsA("Tool") or inst:IsA("BasePart"))
	end))
	NAlib.disconnect("itemesp_workspace_rem")
	NAlib.connect("itemesp_workspace_rem", NAmanage.descRem(Services.Workspace, function(inst)
		if inst:IsA("Tool") then
			NAmanage.ItemESPRemoveTool(inst)
		elseif inst:IsA("BasePart") then
			const tool = NAStuff.itemESPPartMap and NAStuff.itemESPPartMap[inst] or nil
			if tool then
				NAmanage.ItemESPRemoveTool(tool)
			end
		end
	end, function(inst)
		return inst and (inst:IsA("Tool") or inst:IsA("BasePart"))
	end))
	DebugNotif(("Item ESP enabled. Showing %d dropped item%s."):format(count, count == 1 and "" or "s"), 2)
	return count
end

NAmanage.ItemESPDisable = NAmanage.ItemESPDisable or function()
	NAmanage.ItemESPEnsureState()
	NAStuff.itemESPEnabled = false
	NAlib.disconnect("itemesp_loop")
	NAlib.disconnect("itemesp_workspace_add")
	NAlib.disconnect("itemesp_workspace_rem")
	for i = #(NAStuff.itemESPList or {}), 1, -1 do
		const part = NAStuff.itemESPList[i]
		if part then
			NAmanage.PartESP_QueueRemove(part)
			NAmanage.RemoveEspFromPart(part)
		end
		NAStuff.itemESPList[i] = nil
	end
	if type(NAStuff.itemESPSet) == "table" then table.clear(NAStuff.itemESPSet) end
	if type(NAStuff.itemESPToolMap) == "table" then table.clear(NAStuff.itemESPToolMap) end
	if type(NAStuff.itemESPPartMap) == "table" then table.clear(NAStuff.itemESPPartMap) end
	DebugNotif("Item ESP disabled.", 2)
end

cmd.register({
	name = "touchesp",
	aliases = { "tesp" },
	callback = function()
		NAmanage.EnableEsp("TouchTransmitter", function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Touch", Color3.fromRGB(255,0,0))
		end, NAStuff.touchESPList)
	end,
})

cmd.register({
	name = "untouchesp",
	aliases = { "untesp" },
	callback = function()
		NAmanage.DisableEsp("TouchTransmitter", NAStuff.touchESPList)
	end,
})

cmd.register({
	name = "proximityesp",
	aliases = { "prxesp", "proxiesp" },
	callback = function()
		NAmanage.EnableEsp("ProximityPrompt", function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Proximity", Color3.fromRGB(0,0,255))
		end, NAStuff.proximityESPList)
	end,
})

cmd.register({
	name = "unproximityesp",
	aliases = { "unprxesp", "unproxiesp" },
	callback = function()
		NAmanage.DisableEsp("ProximityPrompt", NAStuff.proximityESPList)
	end,
})

cmd.register({
	name = "clickesp",
	aliases = { "cesp" },
	callback = function()
		NAmanage.EnableEsp("ClickDetector", function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Click", Color3.fromRGB(255,165,0))
		end, NAStuff.clickESPList)
	end,
})

cmd.register({
	name = "unclickesp",
	aliases = { "uncesp" },
	callback = function()
		NAmanage.DisableEsp("ClickDetector", NAStuff.clickESPList)
	end,
})

cmd.register({
	name = "itemesp",
	aliases = { "toolesp", "iesp" },
	description = "Highlight dropped in-game tools/items",
	callback = function()
		NAmanage.ItemESPEnable()
	end,
})

cmd.register({
	name = "unitemesp",
	aliases = { "untoolesp", "uniesp" },
	description = "Disable dropped item ESP",
	callback = function()
		NAmanage.ItemESPDisable()
	end,
})

cmd.register({
	name = "sitesp",
	aliases = { "ssp" },
	callback = function()
		NAmanage.EnableEsp("Seat", function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Seat", Color3.fromRGB(0,255,0))
		end, NAStuff.siteESPList)
	end,
})

cmd.register({
	name = "unsitesp",
	aliases = { "unssp" },
	callback = function()
		NAmanage.DisableEsp("Seat", NAStuff.siteESPList)
	end,
})

cmd.register({
	name = "vehiclesitesp",
	aliases = { "vsitesp", "vsp" },
	callback = function()
		NAmanage.EnableEsp("VehicleSeat", function()
			return NAmanage.GetPartESPColor("ESP_PartColor_VehicleSeat", Color3.fromRGB(255,0,255))
		end, NAStuff.vehicleSiteESPList)
	end,
})

cmd.register({
	name = "unvehiclesitesp",
	aliases = { "unvsitesp", "unvsp" },
	callback = function()
		NAmanage.DisableEsp("VehicleSeat", NAStuff.vehicleSiteESPList)
	end,
})

cmd.register({
	name = "pesp",
	aliases = { "esppart", "partesp" },
	usage = "pesp {partname}",
	requiresArguments = true,
	callback = function(...)
		const name = Concat({...}," ")
		if name=="" then
			NAmanage.DisableNameEsp("exact")
		else
			NAmanage.EnableNameEsp("exact", nil, name)
		end
	end,
})

cmd.register({
	name = "unpesp",
	aliases = { "unesppart", "unpartesp" },
	description = "Remove exact-name part ESP by name or All",
	usage = "unpesp [name|All]",
	requiresArguments = true,
	callback = function(...)
		const mode = "exact"
		const parts = NAStuff.nameESPPartLists and NAStuff.nameESPPartLists[mode] or {}
		const partMap = NAStuff.nameESPPartMaps and NAStuff.nameESPPartMaps[mode] or {}
		const terms = NAStuff.espNameLists and NAStuff.espNameLists[mode] or {}
		if type(terms) ~= "table" or #terms == 0 then
			DoNotif("No exact-name ESP terms are active.", 2)
			return
		end

		const filter = Lower(Concat({...}," "))

		const function removeAll()
			NAmanage.DisableNameEsp(mode)
			DoNotif("Cleared all exact-name part ESP.", 2)
		end

		const function removeByTerm(term)
			for i = #terms, 1, -1 do
				if terms[i] == term then
					table.remove(terms, i)
				end
			end
			local i = #parts
			while i >= 1 do
				const p = parts[i]
				if p and p.Parent and NAmanage.NameESP_TermMatchesPart(term, p, mode) then
					NAmanage.RemoveEspFromPart(p)
					const removed = NAmanage.ESP_ListRemove(parts, partMap, p)
					if not removed then
						i -= 1
					end
				else
					i -= 1
				end
			end
			DoNotif("Removed exact-name ESP for '"..term.."'.", 2)
		end

		if filter ~= "" then
			if filter == "all" then
				removeAll()
				return
			end
			local picked = nil
			for _, t in terms do
				if t == filter then picked = t break end
			end
			if not picked then
				for _, t in terms do
					if Match(t, filter) then picked = t break end
				end
			end
			if picked then
				removeByTerm(picked)
			else
				DoNotif("No matching exact-name ESP term for: "..filter, 3)
			end
			return
		end

		const buttons = {}
		Insert(buttons, { Text = "All", Callback = removeAll })
		for _, t in terms do
			Insert(buttons, { Text = t, Callback = function() removeByTerm(t) end })
		end

		Window({
			Title = "Remove Exact Part ESP",
			Description = "Select a term to stop tracking (future spawns included).",
			Buttons = buttons
		})
	end,
})

cmd.register({
	name = "pespfind",
	aliases = { "partespfind", "esppartfind" },
	usage = "pespfind {partname}",
	requiresArguments = true,
	callback = function(...)
		const name = Concat({...}," ")
		if name=="" then
			NAmanage.DisableNameEsp("partial")
		else
			NAmanage.EnableNameEsp("partial", nil, name)
		end
	end,
})

cmd.register({
	name = "unpespfind",
	aliases = { "unpartespfind", "unesppartfind" },
	description = "Remove partial-name part ESP by name or All",
	usage = "unpespfind [name|All]",
	requiresArguments = true,
	callback = function(...)
		const mode = "partial"
		const parts = NAStuff.nameESPPartLists and NAStuff.nameESPPartLists[mode] or {}
		const partMap = NAStuff.nameESPPartMaps and NAStuff.nameESPPartMaps[mode] or {}
		const terms = NAStuff.espNameLists and NAStuff.espNameLists[mode] or {}
		if type(terms) ~= "table" or #terms == 0 then
			DoNotif("No partial-name ESP terms are active.", 2)
			return
		end

		const filter = Lower(Concat({...}," "))

		const function removeAll()
			NAmanage.DisableNameEsp(mode)
			DoNotif("Cleared all partial-name part ESP.", 2)
		end

		const function removeByTerm(term)
			for i = #terms, 1, -1 do
				if terms[i] == term then
					table.remove(terms, i)
				end
			end
			local i = #parts
			while i >= 1 do
				const p = parts[i]
				if p and p.Parent and NAmanage.NameESP_TermMatchesPart(term, p, mode) then
					NAmanage.RemoveEspFromPart(p)
					const removed = NAmanage.ESP_ListRemove(parts, partMap, p)
					if not removed then
						i -= 1
					end
				else
					i -= 1
				end
			end
			DoNotif("Removed partial-name ESP for '"..term.."'.", 2)
		end

		if filter ~= "" then
			if filter == "all" then
				removeAll()
				return
			end
			local picked = nil
			for _, t in terms do
				if t == filter then picked = t break end
			end
			if not picked then
				for _, t in terms do
					if Match(t, filter) then picked = t break end
				end
			end
			if picked then
				removeByTerm(picked)
			else
				DoNotif("No matching partial-name ESP term for: "..filter, 3)
			end
			return
		end

		const buttons = {}
		Insert(buttons, { Text = "All", Callback = removeAll })
		for _, t in terms do
			Insert(buttons, { Text = t, Callback = function() removeByTerm(t) end })
		end

		Window({
			Title = "Remove Partial Part ESP",
			Description = "Select a term to stop tracking (future spawns included).",
			Buttons = buttons
		})
	end,
})

cmd.register({
	name = "unanchored",
	aliases = { "unanchoredesp", "uaesp" },
	callback = function()
		NAmanage.EnableUnanchoredEsp(function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Unanchored", Color3.fromRGB(255,220,0))
		end)
	end,
})

cmd.register({
	name = "ununanchored",
	aliases = { "ununanchoredesp", "unuaesp" },
	callback = function()
		NAmanage.DisableUnanchoredEsp()
	end,
})

cmd.register({
	name = "collisionesp",
	aliases = { "colesp" },
	callback = function()
		NAmanage.EnableCollisionEsp(true, function()
			return NAmanage.GetPartESPColor("ESP_PartColor_CollisionTrue", Color3.fromRGB(0,200,255))
		end)
	end,
})

cmd.register({
	name = "uncollisionesp",
	aliases = { "uncolesp" },
	callback = function()
		NAmanage.DisableCollisionEsp(true)
	end,
})

cmd.register({
	name = "nocollisionesp",
	aliases = { "ncolesp" },
	callback = function()
		NAmanage.EnableCollisionEsp(false, function()
			return NAmanage.GetPartESPColor("ESP_PartColor_CollisionFalse", Color3.fromRGB(255,120,120))
		end)
	end,
})

cmd.register({
	name = "unnocollisionesp",
	aliases = { "unncolesp" },
	callback = function()
		NAmanage.DisableCollisionEsp(false)
	end,
})

NAmanage.PropertyESP_EnsureState = function()
	NAStuff.propertyESPList = type(NAStuff.propertyESPList) == "table" and NAStuff.propertyESPList or {}
	NAStuff.propertyESPSet = NAmanage.ensureWeakTable(NAStuff.propertyESPSet, "k")
	NAStuff.propertyESPMatchCounts = NAmanage.ensureWeakTable(NAStuff.propertyESPMatchCounts, "k")
	NAStuff.propertyESPObjectMaps = type(NAStuff.propertyESPObjectMaps) == "table" and NAStuff.propertyESPObjectMaps or {}
	NAStuff.propertyESPQueries = type(NAStuff.propertyESPQueries) == "table" and NAStuff.propertyESPQueries or {}
	return NAStuff.propertyESPList, NAStuff.propertyESPSet, NAStuff.propertyESPMatchCounts, NAStuff.propertyESPObjectMaps, NAStuff.propertyESPQueries
end

NAmanage.PropertyESP_NormalizeText = function(value)
	local textValue = tostring(value or "")
	textValue = GSub(textValue, "^%s+", "")
	textValue = GSub(textValue, "%s+$", "")
	return Lower(textValue)
end

NAmanage.PropertyESP_ClassMatches = function(obj, className)
	if typeof(obj) ~= "Instance" then
		return false
	end
	className = tostring(className or "")
	if className == "" then
		return true
	end
	local ok, result = pcall(function()
		return obj:IsA(className)
	end)
	return ok and result == true
end

NAmanage.PropertyESP_ValueMatches = function(value, expected)
	const expectedText = NAmanage.PropertyESP_NormalizeText(expected)
	if expectedText == "" then
		return false
	end
	const kind = typeof(value)
	if kind == "EnumItem" then
		const candidates = { tostring(value) }
		pcall(function()
			candidates[#candidates + 1] = value.Name
			candidates[#candidates + 1] = value.EnumType.Name.."."..value.Name
			candidates[#candidates + 1] = "Enum."..value.EnumType.Name.."."..value.Name
		end)
		for _, candidate in candidates do
			if NAmanage.PropertyESP_NormalizeText(candidate) == expectedText then
				return true
			end
		end
		return false
	elseif kind == "boolean" then
		return (value == true and (expectedText == "true" or expectedText == "1" or expectedText == "yes" or expectedText == "on"))
			or (value == false and (expectedText == "false" or expectedText == "0" or expectedText == "no" or expectedText == "off"))
	elseif kind == "number" then
		const n = tonumber(expectedText)
		if n then
			return math.abs(value - n) <= 0.000001
		end
		return NAmanage.PropertyESP_NormalizeText(value) == expectedText
	end
	return NAmanage.PropertyESP_NormalizeText(value) == expectedText
end

NAmanage.PropertyESP_ResolveTarget = function(obj)
	if typeof(obj) ~= "Instance" then
		return nil
	end
	if obj:IsA("BasePart") or obj:IsA("Model") then
		return obj
	end
	return obj:FindFirstAncestorWhichIsA("BasePart") or obj:FindFirstAncestorWhichIsA("Model")
end

NAmanage.PropertyESP_CurrentColor = function(record)
	const colorValue = record and record.color
	const resolved = (type(colorValue) == "function") and colorValue() or colorValue
	if typeof(resolved) == "Color3" then
		return resolved
	end
	return NAmanage.GetPartESPColor("ESP_PartColor_Property", Color3.fromRGB(190, 120, 255))
end

NAmanage.PropertyESP_RemoveTarget = function(record, obj)
	if type(record) ~= "table" then
		return false
	end
	const matches = record.matches
	const target = type(matches) == "table" and matches[obj] or nil
	if target == nil then
		return false
	end
	matches[obj] = nil
	const list, setMap, counts = NAStuff.propertyESPList, NAStuff.propertyESPSet, NAStuff.propertyESPMatchCounts
	const count = tonumber(counts and counts[target]) or 0
	if count <= 1 then
		if counts then
			counts[target] = nil
		end
		if NAmanage.ESP_ListRemove(list, setMap, target) then
			NAmanage.PartESP_QueueRemove(target)
			NAmanage.RemoveEspFromPart(target)
		end
	else
		counts[target] = count - 1
	end
	return true
end

NAmanage.PropertyESP_AddTarget = function(record, obj, target)
	if type(record) ~= "table" or typeof(obj) ~= "Instance" or typeof(target) ~= "Instance" then
		return false
	end
	local list, setMap, counts, objectMaps = NAmanage.PropertyESP_EnsureState()
	local matches = record.matches
	if type(matches) ~= "table" then
		matches = NAmanage.ensureWeakTable(nil, "k")
		record.matches = matches
		objectMaps[record.key] = matches
	end
	const current = matches[obj]
	if current == target then
		return false
	end
	if current ~= nil then
		NAmanage.PropertyESP_RemoveTarget(record, obj)
	end
	matches[obj] = target
	const count = tonumber(counts[target]) or 0
	counts[target] = count + 1
	if count <= 0 and NAmanage.ESP_ListAdd(list, setMap, target) then
		NAmanage.PartESP_QueueCreate(target, NAmanage.PropertyESP_CurrentColor(record), NAStuff.ESP_PartTransparency or 0.45, function(p)
			return setMap[p] ~= nil
		end)
	end
	return true
end

NAmanage.PropertyESP_UpdateObject = function(obj, record)
	if typeof(obj) ~= "Instance" or type(record) ~= "table" then
		return
	end
	if not obj.Parent then
		NAmanage.PropertyESP_RemoveTarget(record, obj)
		return
	end
	if not NAmanage.PropertyESP_ClassMatches(obj, record.className) then
		NAmanage.PropertyESP_RemoveTarget(record, obj)
		return
	end
	const value = NAlib.isProperty(obj, record.propertyName)
	if value == nil then
		NAmanage.PropertyESP_RemoveTarget(record, obj)
		return
	end
	record.propertyFound = true
	if NAmanage.PropertyESP_ValueMatches(value, record.valueText) then
		record.foundMatches = (tonumber(record.foundMatches) or 0) + 1
		const target = NAmanage.PropertyESP_ResolveTarget(obj)
		if target and target.Parent then
			NAmanage.PropertyESP_AddTarget(record, obj, target)
		else
			NAmanage.PropertyESP_RemoveTarget(record, obj)
		end
	else
		NAmanage.PropertyESP_RemoveTarget(record, obj)
	end
end

NAmanage.PropertyESP_UpdateAllRecords = function(obj)
	const queries = NAStuff and NAStuff.propertyESPQueries
	if type(queries) ~= "table" then
		return
	end
	for _, record in queries do
		NAmanage.PropertyESP_UpdateObject(obj, record)
	end
end

NAmanage.PropertyESP_RemoveObjectFromAll = function(obj)
	const queries = NAStuff and NAStuff.propertyESPQueries
	if type(queries) ~= "table" then
		return
	end
	for _, record in queries do
		NAmanage.PropertyESP_RemoveTarget(record, obj)
	end
end

NAmanage.PropertyESP_HasQueries = function()
	const queries = NAStuff and NAStuff.propertyESPQueries
	return type(queries) == "table" and next(queries) ~= nil
end

NAmanage.PropertyESP_StartWatchers = function()
	NAmanage.PropertyESP_EnsureState()
	if not NAStuff.espTriggers["__propertyesp"] then
		NAStuff.espTriggers["__propertyesp"] = NAmanage.wsSub({
			added = function(obj)
				NAmanage.PropertyESP_UpdateAllRecords(obj)
			end,
			removing = function(obj)
				NAmanage.PropertyESP_RemoveObjectFromAll(obj)
			end,
		})
	end
	NAmanage.PartESP_StartSweep("__propertyesp_sweep", function(obj)
		NAmanage.PropertyESP_UpdateAllRecords(obj)
	end, tonumber(NAStuff.ESP_RescanPerStep) or 90, tonumber(NAStuff.ESP_PartSweepInterval) or 4)
end

NAmanage.PropertyESP_StopWatchersIfIdle = function()
	if NAmanage.PropertyESP_HasQueries() then
		return
	end
	if NAStuff.espTriggers["__propertyesp"] then
		NAStuff.espTriggers["__propertyesp"]:Disconnect()
		NAStuff.espTriggers["__propertyesp"] = nil
	end
	NAmanage.PartESP_StopSweep("__propertyesp_sweep")
	NAmanage.ESP_CancelScanToken("__propertyesp_scan")
end

NAmanage.PropertyESP_MakeKey = function(propertyName, valueText, className)
	return NAmanage.PropertyESP_NormalizeText(propertyName).."="..NAmanage.PropertyESP_NormalizeText(valueText).."@"..NAmanage.PropertyESP_NormalizeText(className)
end

NAmanage.PropertyESP_Enable = function(propertyName, valueText, className, label, color, silent)
	propertyName = tostring(propertyName or "")
	valueText = tostring(valueText or "")
	className = tostring(className or "")
	propertyName = GSub(GSub(propertyName, "^%s+", ""), "%s+$", "")
	valueText = GSub(GSub(valueText, "^%s+", ""), "%s+$", "")
	className = GSub(GSub(className, "^%s+", ""), "%s+$", "")
	if propertyName == "" or valueText == "" then
		DoNotif("Usage: propertyesp <Property> <Value> [class:ClassName]", 3)
		return false
	end

	local _, _, _, objectMaps, queries = NAmanage.PropertyESP_EnsureState()
	const key = NAmanage.PropertyESP_MakeKey(propertyName, valueText, className)
	local record = queries[key]
	if type(record) ~= "table" then
		record = {
			key = key;
			matches = NAmanage.ensureWeakTable(nil, "k");
		}
		queries[key] = record
		objectMaps[key] = record.matches
	end
	record.propertyName = propertyName
	record.valueText = valueText
	record.className = className
	record.label = tostring(label or (propertyName.." = "..valueText))
	record.color = color
	record.propertyFound = false
	record.foundMatches = 0

	NAmanage.PropertyESP_StartWatchers()
	const scanKey = "__propertyesp_scan_"..key
	const scanToken = NAmanage.ESP_StartScanToken(scanKey)
	record.scanToken = scanToken
	SpawnCall(function()
		NAmanage.ForEachWorkspaceYield(function(obj)
			if scanToken and scanToken.cancelled then
				return
			end
			NAmanage.PropertyESP_UpdateObject(obj, record)
		end, {
			yieldEvery = tonumber(NAStuff.ESP_ScanBatchSize) or 160,
			delayTime = tonumber(NAStuff.ESP_ScanDelay) or 0,
			cancelToken = scanToken,
		})
		if record.scanToken == scanToken then
			record.scanToken = nil
		end
		if NAStuff.espScanTokens and NAStuff.espScanTokens[scanKey] == scanToken then
			NAStuff.espScanTokens[scanKey] = nil
		end
		if silent ~= true and not (scanToken and scanToken.cancelled) then
			if record.propertyFound ~= true then
				DoNotif("Property not found: "..propertyName, 3)
			elseif (tonumber(record.foundMatches) or 0) <= 0 then
				DoNotif("No property ESP matches for "..record.label..".", 2)
			else
				DoNotif("Property ESP enabled: "..record.label, 2)
			end
		end
	end)
	return true
end

NAmanage.PropertyESP_Disable = function(propertyName, valueText)
	NAmanage.PropertyESP_EnsureState()
	const queries = NAStuff.propertyESPQueries
	local removed = 0
	const propFilter = NAmanage.PropertyESP_NormalizeText(propertyName)
	const valueFilter = NAmanage.PropertyESP_NormalizeText(valueText)
	const keys = {}
	for key, record in queries do
		const propOk = propFilter == "" or NAmanage.PropertyESP_NormalizeText(record.propertyName) == propFilter
		const valueOk = valueFilter == "" or valueFilter == "all" or NAmanage.PropertyESP_NormalizeText(record.valueText) == valueFilter
		if propOk and valueOk then
			keys[#keys + 1] = key
		end
	end
	for i = 1, #keys do
		const key = keys[i]
		const record = queries[key]
		if type(record) == "table" then
			if record.scanToken then
				NAmanage.CancelTokenCancel(record.scanToken)
				record.scanToken = nil
			end
			NAmanage.ESP_CancelScanToken("__propertyesp_scan_"..key)
			const objects = {}
			if type(record.matches) == "table" then
				for obj, _ in record.matches do
					objects[#objects + 1] = obj
				end
			end
			for n = 1, #objects do
				NAmanage.PropertyESP_RemoveTarget(record, objects[n])
			end
			if type(NAStuff.propertyESPObjectMaps) == "table" then
				NAStuff.propertyESPObjectMaps[key] = nil
			end
			queries[key] = nil
			removed += 1
		end
	end
	NAmanage.PropertyESP_StopWatchersIfIdle()
	return removed
end

NAmanage.PropertyESP_ParseArgs = function(...)
	local rawInput = Concat({...}, " ")
	rawInput = GSub(GSub(rawInput, "^%s+", ""), "%s+$", "")
	if rawInput == "" then
		return nil, nil, nil
	end
	local propertyName, valueText, className
	const eq = Find(rawInput, "=", 1, true)
	if eq then
		propertyName = Sub(rawInput, 1, eq - 1)
		valueText = Sub(rawInput, eq + 1)
	else
		local firstWord, restText = Match(rawInput, "^(%S+)%s+(.+)$")
		if firstWord and restText then
			propertyName = firstWord
			valueText = restText
		else
			const args = {...}
			propertyName = tostring(args[1] or "")
			const values = {}
			for i = 2, #args do
				values[#values + 1] = tostring(args[i] or "")
			end
			valueText = Concat(values, " ")
		end
	end
	const classFromValue = Match(valueText, "%s+[Cc][Ll][Aa][Ss][Ss]:([%w_]+)%s*$") or Match(valueText, "%s+[Ii][Ss][Aa]:([%w_]+)%s*$")
	if classFromValue then
		className = classFromValue
		valueText = GSub(valueText, "%s+[Cc][Ll][Aa][Ss][Ss]:[%w_]+%s*$", "")
		valueText = GSub(valueText, "%s+[Ii][Ss][Aa]:[%w_]+%s*$", "")
	else
		className = ""
	end
	propertyName = GSub(GSub(tostring(propertyName or ""), "^%s+", ""), "%s+$", "")
	valueText = GSub(GSub(tostring(valueText or ""), "^%s+", ""), "%s+$", "")
	return propertyName, valueText, className
end

NAmanage.PropertyESP_CompactPartShapeText = function(value)
	return GSub(GSub(NAmanage.PropertyESP_NormalizeText(value), "[%s_%-]+", ""), "part$", "")
end

NAmanage.PropertyESP_GetPartShapeItems = function()
	const items = {}
	local ok, enumItems = pcall(function()
		return Enum.PartType:GetEnumItems()
	end)
	if ok and type(enumItems) == "table" then
		for _, enumItem in enumItems do
			if typeof(enumItem) == "EnumItem" then
				Insert(items, enumItem)
			end
		end
	end
	return items
end

NAmanage.PropertyESP_PartShapeAlias = function(compact)
	const map = {
		sphere = "Ball";
		spherical = "Ball";
		cube = "Block";
		brick = "Block";
		box = "Block";
		block = "Block";
		ball = "Ball";
		cylinder = "Cylinder";
		wedge = "Wedge";
		corner = "CornerWedge";
		cornerwedge = "CornerWedge";
	}
	return map[compact]
end

NAmanage.PropertyESP_TextDistance = function(a, b)
	a = tostring(a or "")
	b = tostring(b or "")
	const la, lb = #a, #b
	if la == 0 then return lb end
	if lb == 0 then return la end
	local prev = {}
	local curr = {}
	for j = 0, lb do
		prev[j] = j
	end
	for i = 1, la do
		curr[0] = i
		const ca = Sub(a, i, i)
		for j = 1, lb do
			const cost = ca == Sub(b, j, j) and 0 or 1
			const deletion = prev[j] + 1
			const insertion = curr[j - 1] + 1
			const substitution = prev[j - 1] + cost
			curr[j] = math.min(deletion, insertion, substitution)
		end
		prev, curr = curr, prev
	end
	return prev[lb]
end

NAmanage.PropertyESP_ResolvePartShape = function(value)
	const compact = NAmanage.PropertyESP_CompactPartShapeText(value)
	if compact == "" then
		return nil
	end
	const aliased = NAmanage.PropertyESP_PartShapeAlias(compact)
	if aliased then
		return aliased
	end
	const items = NAmanage.PropertyESP_GetPartShapeItems()
	for _, enumItem in items do
		const name = tostring(enumItem.Name or "")
		if NAmanage.PropertyESP_CompactPartShapeText(name) == compact then
			return name
		end
		if tostring(enumItem.Value or "") == compact then
			return name
		end
	end
	for _, enumItem in items do
		const name = tostring(enumItem.Name or "")
		const lowerName = NAmanage.PropertyESP_CompactPartShapeText(name)
		if Sub(lowerName, 1, #compact) == compact then
			return name
		end
	end
	for _, enumItem in items do
		const name = tostring(enumItem.Name or "")
		const lowerName = NAmanage.PropertyESP_CompactPartShapeText(name)
		if Find(lowerName, compact, 1, true) then
			return name
		end
	end
	local bestName, bestScore = nil, math.huge
	for _, enumItem in items do
		const name = tostring(enumItem.Name or "")
		const lowerName = NAmanage.PropertyESP_CompactPartShapeText(name)
		const score = NAmanage.PropertyESP_TextDistance(compact, lowerName)
		if score < bestScore then
			bestName, bestScore = name, score
		end
	end
	if bestName and bestScore <= math.max(2, math.floor(#compact * 0.45)) then
		return bestName
	end
	return nil
end

NAmanage.PropertyESP_NormalizePartShape = NAmanage.PropertyESP_ResolvePartShape

NAmanage.PropertyESP_EnableShape = function(shapeName)
	shapeName = NAmanage.PropertyESP_ResolvePartShape(shapeName)
	if not shapeName then
		return false
	end
	NAStuff.ESP_LastShapeESP = shapeName
	return NAmanage.PropertyESP_Enable("Shape", shapeName, "Part", "Shape = "..shapeName, function()
		return NAmanage.GetPartESPColor("ESP_PartColor_Property", Color3.fromRGB(190, 120, 255))
	end)
end

NAmanage.PropertyESP_OpenPartShapePicker = function()
	const buttons = {}
	for _, partType in NAmanage.PropertyESP_GetPartShapeItems() do
		const shapeName = tostring(partType.Name or "")
		if shapeName ~= "" then
			Insert(buttons, {
				Text = shapeName,
				Callback = function()
					NAmanage.PropertyESP_EnableShape(shapeName)
				end
			})
		end
	end
	if #buttons <= 0 then
		DoNotif("PartType enum list is unavailable.", 3)
		return
	end
	Window({
		Title = "Shape ESP Options",
		Buttons = buttons
	})
end

cmd.register({
	name = "propertyesp",
	aliases = { "propesp", "espproperty", "propertyfinder", "findproperty" },
	description = "ESP instances with a matching readable property value",
	usage = "propertyesp <Property> <Value> [class:ClassName]",
	requiresArguments = true,
	callback = function(...)
		local propertyName, valueText, className = NAmanage.PropertyESP_ParseArgs(...)
		if not propertyName or propertyName == "" or not valueText or valueText == "" then
			DoNotif("Usage: propertyesp Shape Block or propertyesp Shape=Block", 3)
			return
		end
		NAStuff.ESP_LastPropertyESP = propertyName.." "..valueText
		if className and className ~= "" then
			NAStuff.ESP_LastPropertyESP = NAStuff.ESP_LastPropertyESP.." class:"..className
		end
		NAmanage.PropertyESP_Enable(propertyName, valueText, className, propertyName.." = "..valueText, function()
			return NAmanage.GetPartESPColor("ESP_PartColor_Property", Color3.fromRGB(190, 120, 255))
		end)
	end,
})

cmd.register({
	name = "unpropertyesp",
	aliases = { "unpropesp", "unespproperty", "unpropertyfinder", "unfindproperty" },
	description = "Disable property ESP entries",
	usage = "unpropertyesp [Property] [Value|All]",
	requiresArguments = true,
	callback = function(...)
		const rawInput = GSub(GSub(Concat({...}, " "), "^%s+", ""), "%s+$", "")
		local removed = 0
		if rawInput == "" or NAmanage.PropertyESP_NormalizeText(rawInput) == "all" then
			removed = NAmanage.PropertyESP_Disable()
		else
			local propertyName, valueText = NAmanage.PropertyESP_ParseArgs(...)
			removed = NAmanage.PropertyESP_Disable(propertyName, valueText)
		end
		if removed > 0 then
			DoNotif("Disabled "..tostring(removed).." property ESP entr"..(removed == 1 and "y" or "ies")..".", 2)
		else
			DoNotif("No matching property ESP entries are active.", 2)
		end
	end,
})

cmd.register({
	name = "shapeesp",
	aliases = { "shapesp", "partshapeesp", "shapefinder", "shapefinderesp" },
	description = "ESP Part instances with the selected Shape",
	usage = "shapeesp [Block|Ball|Cylinder|Wedge|CornerWedge]",
	requiresArguments = true,
	callback = function(...)
		const rawShape = GSub(GSub(Concat({...}, " "), "^%s+", ""), "%s+$", "")
		if rawShape == "" then
			NAmanage.PropertyESP_OpenPartShapePicker()
			return
		end
		const shapeName = NAmanage.PropertyESP_ResolvePartShape(rawShape)
		if not shapeName then
			DoNotif("No matching part shape for: "..rawShape, 3)
			return
		end
		NAmanage.PropertyESP_EnableShape(shapeName)
	end,
})

cmd.register({
	name = "unshapeesp",
	aliases = { "unshapesp", "unpartshapeesp", "unshapefinder", "unshapefinderesp" },
	description = "Disable Shape ESP entries",
	usage = "unshapeesp [shape|All]",
	requiresArguments = true,
	callback = function(...)
		const rawShape = GSub(GSub(Concat({...}, " "), "^%s+", ""), "%s+$", "")
		local removed
		if rawShape == "" or NAmanage.PropertyESP_NormalizeText(rawShape) == "all" then
			removed = NAmanage.PropertyESP_Disable("Shape")
		else
			const shapeName = NAmanage.PropertyESP_NormalizePartShape(rawShape)
			if not shapeName then
				DoNotif("Usage: unshapeesp [Block|Ball|Cylinder|Wedge|CornerWedge|All]", 3)
				return
			end
			removed = NAmanage.PropertyESP_Disable("Shape", shapeName)
		end
		if removed and removed > 0 then
			DoNotif("Disabled Shape ESP.", 2)
		else
			DoNotif("Shape ESP is not active.", 2)
		end
	end,
})

cmd.register({
	name = "esplocator",
	aliases = { "locator", "trackesp" },
	description = "",
	callback = function()
		NAmanage.ESP_SetLocatorEnabled(true)
	end,
})

cmd.register({
	name = "unesplocator",
	aliases = { "unlocator", "untrackesp" },
	description = "",
	callback = function()
		NAmanage.ESP_SetLocatorEnabled(false)
	end,
})

originalIO.folderESPMode=function()
	return (Lower(tostring(NAStuff.ESP_FolderMode or "parts")) == "models") and "models" or "parts"
end

originalIO.modelESPMode=function()
	return (Lower(tostring(NAStuff.ESP_ModelMode or "parts")) == "models") and "models" or "parts"
end

originalIO.espSortNameMatches=function(matches, needle)
	table.sort(matches, function(a, b)
		const la, lb = Lower(a.Name), Lower(b.Name)
		const pa = Find(la, needle, 1, true) or math.huge
		const pb = Find(lb, needle, 1, true) or math.huge
		if pa == pb then
			if #la == #lb then
				return la < lb
			end
			return #la < #lb
		end
		return pa < pb
	end)
end

originalIO.espDisplayName=function(instance)
	if typeof(instance) ~= "Instance" then
		return tostring(instance)
	end
	local ok, fullName = pcall(function()
		return instance:GetFullName()
	end)
	if ok and type(fullName) == "string" and fullName ~= "" then
		return fullName
	end
	return instance.Name
end

originalIO.espCollectNameMatches=function(rawInput, searchToken, filterFn)
	const loweredInput = Lower(rawInput)
	const matches = {}
	local exactMatch
	NAmanage.ForEachWorkspaceYield(function(obj)
		if searchToken.cancelled or exactMatch then
			return
		end
		if filterFn(obj) then
			const lowered = Lower(obj.Name)
			if lowered == loweredInput then
				exactMatch = obj
			elseif Find(lowered, loweredInput, 1, true) then
				Insert(matches, obj)
			end
		end
	end, {
		yieldEvery = tonumber(NAStuff.ESP_ScanBatchSize) or 160,
		delayTime = tonumber(NAStuff.ESP_ScanDelay) or 0,
		cancelToken = searchToken,
	})
	return exactMatch, matches
end

NAmanage.FolderESP_Enable = function(folder)
	if typeof(folder) ~= "Instance" or not folder:IsA("Folder") then
		return
	end

	if not NAStuff.folderESPMembers then NAStuff.folderESPMembers = {} end
	if not NAStuff.folderESPMemberMaps then NAStuff.folderESPMemberMaps = {} end
	if not NAStuff.folderESPKeys then NAStuff.folderESPKeys = {} end
	if not NAStuff.folderESPScanTokens then NAStuff.folderESPScanTokens = {} end
	if not NAStuff.folderESPModes then NAStuff.folderESPModes = {} end

	const mode = originalIO.folderESPMode()
	const function currentColor()
		return NAmanage.GetPartESPColor("ESP_PartColor_Folder", Color3.fromRGB(255,220,0))
	end

	const activeKey = NAStuff.folderESPKeys[folder]
	const lastMode = NAStuff.folderESPModes[folder]
	const isActive = activeKey and NAlib.isConnected(activeKey)
	const existingList = NAStuff.folderESPMembers[folder]
	if isActive and lastMode == mode and type(existingList) == "table" then
		return
	end

	const function topModelFor(instance, rootFolder)
		if not instance or not rootFolder then
			return nil
		end
		local model = instance:IsA("Model") and instance or instance:FindFirstAncestorOfClass("Model")
		while model and model.Parent and model.Parent:IsA("Model") and model.Parent:IsDescendantOf(rootFolder) do
			model = model.Parent
		end
		if model and model:IsDescendantOf(rootFolder) then
			return model
		end
		return nil
	end

	const function modelHasBasePart(model)
		return model and model:FindFirstChildWhichIsA("BasePart", true)
	end

	const function addTarget(list, map, target)
		if not target or not target.Parent then
			return
		end
		if NAmanage.ESP_ListAdd(list, map, target) then
			NAmanage.PartESP_QueueCreate(target, currentColor(), NAStuff.ESP_PartTransparency or 0.45, function(p)
				return map[p] ~= nil
			end)
		end
	end

	const function removeTarget(list, map, target)
		if not target then
			return
		end
		if NAmanage.ESP_ListRemove(list, map, target) then
			NAmanage.PartESP_QueueRemove(target)
			NAmanage.RemoveEspFromPart(target)
		end
	end

	const function handleDesc(rootFolder, list, map, desc)
		if mode == "models" then
			if desc:IsA("Model") then
				const top = topModelFor(desc, rootFolder)
				if top == desc and modelHasBasePart(top) then
					addTarget(list, map, top)
				end
			elseif desc:IsA("BasePart") then
				const top = topModelFor(desc, rootFolder)
				if top and modelHasBasePart(top) then
					addTarget(list, map, top)
				else
					addTarget(list, map, desc)
				end
			end
		elseif desc:IsA("BasePart") then
			addTarget(list, map, desc)
		end
	end

	const function rescanFolder(rootFolder, list, map, token)
		NAmanage.ForEachDescendantYield(rootFolder, function(desc)
			if token and token.cancelled then
				return
			end
			handleDesc(rootFolder, list, map, desc)
		end, {
			yieldEvery = tonumber(NAStuff.ESP_ScanBatchSize) or 160,
			delayTime = tonumber(NAStuff.ESP_ScanDelay) or 0,
			cancelToken = token,
		})
	end

	local list = NAStuff.folderESPMembers[folder]
	if not list then
		list = {}
	end
	local map = NAStuff.folderESPMemberMaps[folder]
	if type(map) ~= "table" then
		map = {}
	end
	for i = #list, 1, -1 do
		NAmanage.RemoveEspFromPart(list[i])
		list[i] = nil
	end
	table.clear(map)
	NAStuff.folderESPMembers[folder] = list
	NAStuff.folderESPMemberMaps[folder] = map
	NAStuff.folderESPModes[folder] = mode

	local key = NAStuff.folderESPKeys[folder]
	if not key then
		key = "esp_folder_"..tostring(folder)
		NAStuff.folderESPKeys[folder] = key
	end

	if NAlib.isConnected(key) then
		NAlib.disconnect(key)
	end

	const prevToken = NAStuff.folderESPScanTokens[folder]
	if prevToken then
		NAmanage.CancelTokenCancel(prevToken)
	end
	const scanToken = NAmanage.NewCancelToken()
	NAStuff.folderESPScanTokens[folder] = scanToken
	SpawnCall(function()
		rescanFolder(folder, list, map, scanToken)
		if NAStuff.folderESPScanTokens and NAStuff.folderESPScanTokens[folder] == scanToken then
			NAStuff.folderESPScanTokens[folder] = nil
		end
	end)

	const function onAdded(obj)
		handleDesc(folder, list, map, obj)
	end

	const function onRemoving(obj)
		if mode == "models" then
			if obj:IsA("Model") then
				removeTarget(list, map, obj)
			elseif obj:IsA("BasePart") then
				const top = topModelFor(obj, folder)
				if top then
					Defer(function()
						if not modelHasBasePart(top) then
							removeTarget(list, map, top)
						end
					end)
				end
				removeTarget(list, map, obj)
			end
		elseif obj:IsA("BasePart") then
			removeTarget(list, map, obj)
		end
	end

	NAlib.connect(key, NAmanage.descAdd(folder, onAdded))
	NAlib.connect(key, NAmanage.descRem(folder, onRemoving))
end

NAmanage.FolderESP_Disable = function(folder)
	if typeof(folder) ~= "Instance" then
		return false
	end

	local removed = false
	const members = NAStuff.folderESPMembers
	const keysCache = NAStuff.folderESPKeys
	const mapsCache = NAStuff.folderESPMemberMaps
	const scanTokens = NAStuff.folderESPScanTokens
	const modeCache = NAStuff.folderESPModes

	if type(keysCache) == "table" then
		const conn = keysCache[folder]
		if conn then
			NAlib.disconnect(conn)
			keysCache[folder] = nil
			removed = true
		end
	end

	if type(scanTokens) == "table" then
		const token = scanTokens[folder]
		if token then
			NAmanage.CancelTokenCancel(token)
			scanTokens[folder] = nil
		end
	end

	if type(members) == "table" then
		const list = members[folder]
		if type(list) == "table" then
			for i = #list, 1, -1 do
				const part = list[i]
				NAmanage.PartESP_QueueRemove(part)
				NAmanage.RemoveEspFromPart(part)
				list[i] = nil
				removed = true
			end
			members[folder] = nil
		end
	end

	if type(mapsCache) == "table" then
		const map = mapsCache[folder]
		if type(map) == "table" then
			table.clear(map)
		end
		mapsCache[folder] = nil
	end

	if type(modeCache) == "table" then
		modeCache[folder] = nil
	end

	return removed
end

NAmanage.FolderESP_RefreshActive = function()
	const members = NAStuff.folderESPMembers
	if type(members) ~= "table" then
		return
	end
	const tracked = {}
	for folder, _ in members do
		if typeof(folder) == "Instance" and folder:IsA("Folder") then
			tracked[#tracked + 1] = folder
		else
			members[folder] = nil
		end
	end
	for _, folder in tracked do
		NAmanage.FolderESP_Disable(folder)
		NAmanage.FolderESP_Enable(folder)
	end
end

NAmanage.ModelESP_EnsureRules = function()
	if type(NAStuff.modelESPRules) ~= "table" then
		NAStuff.modelESPRules = {}
	end
	if type(NAStuff.modelESPRuleWatchers) ~= "table" then
		NAStuff.modelESPRuleWatchers = NAmanage.ensureWeakTable(nil, "k")
	end
	return NAStuff.modelESPRules
end

NAmanage.ModelESP_RuleMatches = function(rule, model)
	if type(rule) ~= "table" or typeof(model) ~= "Instance" or not model:IsA("Model") then
		return false
	end
	const term = Lower(tostring(rule.term or ""))
	if term == "" then
		return false
	end
	const name = Lower(model.Name)
	if rule.mode == "partial" then
		return Find(name, term, 1, true) ~= nil
	end
	return name == term
end

NAmanage.ModelESP_ModelMatchesAnyRule = function(model)
	const rules = NAmanage.ModelESP_EnsureRules()
	for _, rule in rules do
		if NAmanage.ModelESP_RuleMatches(rule, model) then
			return true
		end
	end
	return false
end

NAmanage.ModelESP_ApplyRulesToModel = function(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent then
		return
	end
	if NAmanage.ModelESP_ModelMatchesAnyRule(model) then
		if model:FindFirstChildWhichIsA("BasePart", true) then
			NAmanage.ModelESP_Enable(model)
		end
	elseif type(NAStuff.modelESPMap) == "table" and NAStuff.modelESPMap[model] ~= nil then
		NAmanage.ModelESP_Disable(model)
	end
end

NAmanage.ModelESP_AttachRuleWatcher = function(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return
	end
	NAmanage.ModelESP_EnsureRules()
	const watchers = NAStuff.modelESPRuleWatchers
	if watchers[model] then
		return
	end
	const connections = {}
	local ok, signal = pcall(function()
		return model:GetPropertyChangedSignal("Name")
	end)
	if ok and signal then
		connections[#connections + 1] = signal:Connect(function()
			NAmanage.ModelESP_ApplyRulesToModel(model)
		end)
	end
	connections[#connections + 1] = model.AncestryChanged:Connect(function(_, parentNow)
		if not parentNow then
			const current = NAStuff.modelESPRuleWatchers and NAStuff.modelESPRuleWatchers[model]
			NAStuff.modelESPRuleWatchers[model] = nil
			if type(current) == "table" then
				for _, conn in current do
					pcall(function() conn:Disconnect() end)
				end
			end
		end
	end)
	watchers[model] = connections
end

NAmanage.ModelESP_StopRuleWatchIfIdle = function(force)
	const rules = NAmanage.ModelESP_EnsureRules()
	if force ~= true and #rules > 0 then
		return
	end
	NAlib.disconnect("esp_model_rule_hub")
	const watchers = NAStuff.modelESPRuleWatchers
	if type(watchers) == "table" then
		const models = {}
		for model, _ in watchers do
			models[#models + 1] = model
		end
		for _, model in models do
			const connections = watchers[model]
			watchers[model] = nil
			if type(connections) == "table" then
				for _, conn in connections do
					pcall(function() conn:Disconnect() end)
				end
			end
		end
	end
	NAStuff.modelESPRuleWatchers = NAmanage.ensureWeakTable(nil, "k")
end

NAmanage.ModelESP_StartRuleWatch = function()
	const rules = NAmanage.ModelESP_EnsureRules()
	if #rules == 0 or NAlib.isConnected("esp_model_rule_hub") then
		return
	end
	NAlib.connect("esp_model_rule_hub", NAmanage.wsSub({
		added = function(obj)
			if typeof(obj) ~= "Instance" then
				return
			end
			if obj:IsA("Model") then
				NAmanage.ModelESP_AttachRuleWatcher(obj)
				Defer(function()
					NAmanage.ModelESP_ApplyRulesToModel(obj)
				end)
			elseif obj:IsA("BasePart") then
				local parent = obj.Parent
				while parent and parent ~= Services.Workspace do
					if parent:IsA("Model") then
						NAmanage.ModelESP_AttachRuleWatcher(parent)
						NAmanage.ModelESP_ApplyRulesToModel(parent)
					end
					parent = parent.Parent
				end
			end
		end,
		removing = function(obj)
			if typeof(obj) == "Instance" and obj:IsA("Model") then
				const watchers = NAStuff.modelESPRuleWatchers
				const connections = type(watchers) == "table" and watchers[obj] or nil
				if type(watchers) == "table" then
					watchers[obj] = nil
				end
				if type(connections) == "table" then
					for _, conn in connections do
						pcall(function() conn:Disconnect() end)
					end
				end
			end
		end,
	}))
end

NAmanage.ModelESP_AddRule = function(term, mode)
	term = Lower(tostring(term or "")):gsub("^%s+", ""):gsub("%s+$", "")
	if term == "" then
		return false
	end
	mode = mode == "partial" and "partial" or "exact"
	const rules = NAmanage.ModelESP_EnsureRules()
	local exists = false
	for _, rule in rules do
		if type(rule) == "table" and rule.term == term and rule.mode == mode then
			exists = true
			break
		end
	end
	if not exists then
		rules[#rules + 1] = { term = term, mode = mode }
	end
	NAmanage.ModelESP_StartRuleWatch()
	const token = NAmanage.NewCancelToken()
	SpawnCall(function()
		NAmanage.ForEachWorkspaceYield(function(obj)
			if token.cancelled then
				return
			end
			if obj and obj:IsA("Model") then
				NAmanage.ModelESP_AttachRuleWatcher(obj)
				if NAmanage.ModelESP_RuleMatches({ term = term, mode = mode }, obj) then
					NAmanage.ModelESP_ApplyRulesToModel(obj)
				end
			end
		end, {
			yieldEvery = tonumber(NAStuff.ESP_ScanBatchSize) or 160,
			delayTime = tonumber(NAStuff.ESP_ScanDelay) or 0,
			cancelToken = token,
		})
	end)
	return not exists
end

NAmanage.ModelESP_RemoveRule = function(term, mode)
	term = Lower(tostring(term or "")):gsub("^%s+", ""):gsub("%s+$", "")
	if term == "" then
		return false
	end
	if mode ~= nil then mode = Lower(tostring(mode)) end
	const rules = NAmanage.ModelESP_EnsureRules()
	local removed = false
	for i = #rules, 1, -1 do
		const rule = rules[i]
		if type(rule) == "table" and rule.term == term and (mode == nil or rule.mode == mode) then
			table.remove(rules, i)
			removed = true
		end
	end
	if not removed then
		return false
	end
	const tracked = {}
	for _, model in (NAStuff.modelESPModels or {}) do
		tracked[#tracked + 1] = model
	end
	for _, model in tracked do
		if typeof(model) == "Instance" and model:IsA("Model") then
			NAmanage.ModelESP_ApplyRulesToModel(model)
		end
	end
	NAmanage.ModelESP_StopRuleWatchIfIdle(false)
	return true
end

NAmanage.ModelESP_ClearRules = function()
	const rules = NAmanage.ModelESP_EnsureRules()
	table.clear(rules)
	const tracked = {}
	for _, model in (NAStuff.modelESPModels or {}) do
		tracked[#tracked + 1] = model
	end
	local removed = 0
	for _, model in tracked do
		if NAmanage.ModelESP_Disable(model) then
			removed += 1
		end
	end
	NAmanage.ModelESP_StopRuleWatchIfIdle(true)
	return removed
end

NAmanage.ModelESP_Enable = function(model)
	if typeof(model) ~= "Instance" or not model:IsA("Model") then
		return
	end
	if not model.Parent or not model:FindFirstChildWhichIsA("BasePart", true) then
		DoNotif("Model ESP needs a model with a BasePart: "..originalIO.espDisplayName(model), 3)
		return
	end
	if not NAStuff.modelESPModels then NAStuff.modelESPModels = {} end
	if not NAStuff.modelESPMap then NAStuff.modelESPMap = {} end
	if not NAStuff.modelESPMembers then NAStuff.modelESPMembers = {} end
	if not NAStuff.modelESPMemberMaps then NAStuff.modelESPMemberMaps = {} end
	if not NAStuff.modelESPKeys then NAStuff.modelESPKeys = {} end
	if not NAStuff.modelESPScanTokens then NAStuff.modelESPScanTokens = {} end
	if not NAStuff.modelESPModes then NAStuff.modelESPModes = {} end

	NAmanage.ESP_ListAdd(NAStuff.modelESPModels, NAStuff.modelESPMap, model)

	const mode = originalIO.modelESPMode()
	const function currentColor()
		return NAmanage.GetPartESPColor("ESP_PartColor_Model", Color3.fromRGB(0, 200, 255))
	end

	const activeKey = NAStuff.modelESPKeys[model]
	const lastMode = NAStuff.modelESPModes[model]
	const isActive = activeKey and NAlib.isConnected(activeKey)
	const existingList = NAStuff.modelESPMembers[model]
	if isActive and lastMode == mode and type(existingList) == "table" then
		return
	end

	const function addTarget(list, map, target)
		if not target or not target.Parent then
			return
		end
		if NAmanage.ESP_ListAdd(list, map, target) then
			NAmanage.PartESP_QueueCreate(target, currentColor(), NAStuff.ESP_PartTransparency or 0.45, function(entry)
				return map[entry] ~= nil
			end)
		end
	end

	const function removeTarget(list, map, target)
		if not target then
			return
		end
		if NAmanage.ESP_ListRemove(list, map, target) then
			NAmanage.PartESP_QueueRemove(target)
			NAmanage.RemoveEspFromPart(target)
		end
	end

	const function rescanModel(rootModel, list, map, token)
		if mode == "models" then
			if rootModel.Parent and rootModel:FindFirstChildWhichIsA("BasePart", true) then
				addTarget(list, map, rootModel)
			end
			return
		end
		NAmanage.ForEachDescendantYield(rootModel, function(desc)
			if token and token.cancelled then
				return
			end
			if desc:IsA("BasePart") then
				addTarget(list, map, desc)
			end
		end, {
			yieldEvery = tonumber(NAStuff.ESP_ScanBatchSize) or 160,
			delayTime = tonumber(NAStuff.ESP_ScanDelay) or 0,
			cancelToken = token,
		})
	end

	local list = NAStuff.modelESPMembers[model]
	if not list then
		list = {}
	end
	local map = NAStuff.modelESPMemberMaps[model]
	if type(map) ~= "table" then
		map = {}
	end
	for i = #list, 1, -1 do
		NAmanage.RemoveEspFromPart(list[i])
		list[i] = nil
	end
	table.clear(map)
	NAStuff.modelESPMembers[model] = list
	NAStuff.modelESPMemberMaps[model] = map
	NAStuff.modelESPModes[model] = mode

	local key = NAStuff.modelESPKeys[model]
	if not key then
		key = "esp_model_"..tostring(model)
		NAStuff.modelESPKeys[model] = key
	end

	if NAlib.isConnected(key) then
		NAlib.disconnect(key)
	end

	const prevToken = NAStuff.modelESPScanTokens[model]
	if prevToken then
		NAmanage.CancelTokenCancel(prevToken)
	end
	const scanToken = NAmanage.NewCancelToken()
	NAStuff.modelESPScanTokens[model] = scanToken
	SpawnCall(function()
		rescanModel(model, list, map, scanToken)
		if NAStuff.modelESPScanTokens and NAStuff.modelESPScanTokens[model] == scanToken then
			NAStuff.modelESPScanTokens[model] = nil
		end
	end)

	const function onAdded(obj)
		if mode == "models" then
			if obj:IsA("BasePart") then
				addTarget(list, map, model)
			end
		elseif obj:IsA("BasePart") then
			addTarget(list, map, obj)
		end
	end

	const function onRemoving(obj)
		if mode == "models" then
			if obj:IsA("BasePart") then
				Defer(function()
					if not (model and model.Parent) then
						return
					end
					if not model:FindFirstChildWhichIsA("BasePart", true) then
						removeTarget(list, map, model)
					end
				end)
			end
		elseif obj:IsA("BasePart") then
			removeTarget(list, map, obj)
		end
	end

	NAlib.connect(key, NAmanage.descAdd(model, onAdded))
	NAlib.connect(key, NAmanage.descRem(model, onRemoving))
	NAlib.connect(key, model.AncestryChanged:Connect(function(_, parentNow)
		if not parentNow then
			NAmanage.ModelESP_Disable(model)
		end
	end))
end

NAmanage.ModelESP_Disable = function(model)
	if typeof(model) ~= "Instance" then
		return false
	end

	local removed = false
	const models = NAStuff.modelESPModels
	const modelMap = NAStuff.modelESPMap
	const memberLists = NAStuff.modelESPMembers
	const memberMaps = NAStuff.modelESPMemberMaps
	const keys = NAStuff.modelESPKeys
	const scanTokens = NAStuff.modelESPScanTokens
	const modes = NAStuff.modelESPModes

	if type(scanTokens) == "table" then
		const token = scanTokens[model]
		if token then
			NAmanage.CancelTokenCancel(token)
			scanTokens[model] = nil
		end
	end

	if type(keys) == "table" then
		const key = keys[model]
		if key then
			NAlib.disconnect(key)
			keys[model] = nil
		end
	end

	if type(memberLists) == "table" then
		const list = memberLists[model]
		if type(list) == "table" then
			for i = #list, 1, -1 do
				NAmanage.PartESP_QueueRemove(list[i])
				NAmanage.RemoveEspFromPart(list[i])
				list[i] = nil
				removed = true
			end
		end
		memberLists[model] = nil
	end

	if type(memberMaps) == "table" then
		const map = memberMaps[model]
		if type(map) == "table" then
			table.clear(map)
		end
		memberMaps[model] = nil
	end
	if type(modes) == "table" then
		modes[model] = nil
	end

	NAmanage.RemoveEspFromPart(model)
	if type(models) == "table" and type(modelMap) == "table" and NAmanage.ESP_ListRemove(models, modelMap, model) then
		removed = true
	end
	return removed
end

NAmanage.ModelESP_RefreshActive = function()
	const models = NAStuff.modelESPModels
	const map = NAStuff.modelESPMap
	if type(models) ~= "table" or type(map) ~= "table" then
		return
	end
	for i = #models, 1, -1 do
		const model = models[i]
		if typeof(model) ~= "Instance" or not model:IsA("Model") or not model.Parent or not model:FindFirstChildWhichIsA("BasePart", true) then
			NAmanage.ModelESP_Disable(model)
		else
			NAmanage.ModelESP_Disable(model)
			NAmanage.ModelESP_Enable(model)
		end
	end
end

cmd.register({
	name = "folderesp",
	aliases = { "fesp" },
	description = "Highlights folder contents (parts or models)",
	usage = "folderesp {folderName}",
	requiresArguments = true,
	callback = function(...)
		const rawInput = Concat({...}, " ")
		const name = Lower(rawInput)
		if name == "" then
			return
		end
		if NAStuff.folderSearchToken then
			NAmanage.CancelTokenCancel(NAStuff.folderSearchToken)
		end
		const searchToken = NAmanage.NewCancelToken()
		NAStuff.folderSearchToken = searchToken

		SpawnCall(function()
			local exactFolder, matches = originalIO.espCollectNameMatches(rawInput, searchToken, function(obj)
				return obj and obj:IsA("Folder")
			end)

			if searchToken.cancelled then
				return
			end
			if NAStuff.folderSearchToken == searchToken then
				NAStuff.folderSearchToken = nil
			end

			if exactFolder then
				NAmanage.FolderESP_Enable(exactFolder)
				return
			end

			if #matches == 0 then
				DoNotif(Format("No folders found containing '%s'.", rawInput), 3)
				return
			end

			originalIO.espSortNameMatches(matches, name)

			const buttons = {}
			if #matches > 1 then
				Insert(buttons, {
					Text = "All Matches",
					Callback = function()
						for _, folder in matches do
							if folder and folder:IsA("Folder") then
								NAmanage.FolderESP_Enable(folder)
							end
						end
					end
				})
			end
			for _, folder in matches do
				const folderRef = folder
				Insert(buttons, {
					Text = originalIO.espDisplayName(folderRef),
					Callback = function()
						if folderRef and folderRef:IsA("Folder") then
							NAmanage.FolderESP_Enable(folderRef)
						end
					end
				})
			end

			Window({
				Title = "Folder ESP",
				Description = "Select folder(s) to highlight. Toggle multi-select in the header to pick several.",
				Buttons = buttons
			})
		end)
	end,
})


cmd.register({
	name = "unfolderesp",
	aliases = { "unfesp" },
	description = "Disables folder ESP for a folder or all",
	usage = "unfolderesp [folderName]",
	requiresArguments = true,
	callback = function(...)
		const members = NAStuff.folderESPMembers
		if type(members) ~= "table" then
			DoNotif("No folder ESP entries are active.", 2)
			return
		end

		const function detachFolder(folder)
			return NAmanage.FolderESP_Disable(folder)
		end

		const function collectTrackedFolders()
			const tracked = {}
			for folder, _ in members do
				if typeof(folder) == "Instance" then
					tracked[#tracked + 1] = folder
				else
					members[folder] = nil
				end
			end
			table.sort(tracked, function(a, b)
				return Lower(a.Name) < Lower(b.Name)
			end)
			return tracked
		end

		const function removeAllFolders()
			const tracked = collectTrackedFolders()
			local removed = 0
			for _, folder in tracked do
				if detachFolder(folder) then
					removed += 1
				end
			end
			if removed > 0 then
				DoNotif(Format("Stopped folder ESP for %d folder(s).", removed), 2)
			else
				DoNotif("No folder ESP entries were active.", 2)
			end
		end

		const trackedFolders = collectTrackedFolders()

		local rawInput = Concat({...}, " ")
		rawInput = (type(rawInput) == "string") and rawInput:gsub("^%s+", ""):gsub("%s+$", "") or ""
		const loweredInput = Lower(rawInput)

		if loweredInput ~= "" then
			if loweredInput == "all" or loweredInput == "*" then
				removeAllFolders()
				return
			end

			local picked = nil
			for _, folder in trackedFolders do
				if Lower(folder.Name) == loweredInput then
					picked = folder
					break
				end
			end

			if not picked then
				for _, folder in trackedFolders do
					if Find(Lower(folder.Name), loweredInput, 1, true) then
						picked = folder
						break
					end
				end
			end

			if picked and detachFolder(picked) then
				DoNotif(Format("Stopped folder ESP for '%s'.", picked.Name), 2)
			else
				DoNotif(Format("No folder ESP entry matching '%s'.", rawInput ~= "" and rawInput or loweredInput), 3)
			end
			return
		end

		if #trackedFolders == 0 then
			DoNotif("No folder ESP entries are active.", 2)
			return
		end

		const buttons = {
			{
				Text = "All",
				Callback = removeAllFolders
			}
		}

		for _, folder in trackedFolders do
			const folderRef = folder
			buttons[#buttons + 1] = {
				Text = folderRef.Name,
				Callback = function()
					if detachFolder(folderRef) then
						DoNotif(Format("Stopped folder ESP for '%s'.", folderRef.Name), 2)
					else
						DoNotif("Folder ESP entry was not active.", 2)
					end
				end
			}
		end

		Window({
			Title = "Folder ESP",
			Description = "Select a folder ESP entry to disable.",
			Buttons = buttons
		})
	end,
})


cmd.register({
	name = "viewpart",
	aliases = { "viewp", "vpart" },
	description = "Focuses camera on a part, model, or folder",
	usage = "viewpart {partName} (viewp, vpart)",
	requiresArguments = true,
	callback = function(...)
		const partName = Concat({...}, " "):lower()
		const ws = Services.Workspace
		const camera = ws.CurrentCamera

		for _, obj in NAmanage.QueryDescendants(ws, "Instance") do
			if obj.Name:lower() == partName then
				if obj:IsA("BasePart") then
					camera.CameraSubject = obj
					return
				elseif obj:IsA("Model") or obj:IsA("Folder") then
					for _, child in NAmanage.QueryDescendants(obj, "BasePart") do
						camera.CameraSubject = child
						return
					end
				end
			end
		end

		DebugNotif("No matching part, model, or folder with a BasePart found named '"..partName.."'")
	end,
})

cmd.register({
	name = "unviewpart",
	aliases = { "unviewp" },
	description = "Resets the camera to the local humanoid",
	usage = "unviewpart (unviewp)",
	callback = function()
		const camera = Services.Workspace.CurrentCamera
		const humanoid = getHum()
		if humanoid then
			camera.CameraSubject = humanoid
		end
	end,
})

cmd.register({
	name = "viewpartfind",
	aliases = { "viewpfind", "vpartfind" },
	description = "Focuses camera on a part, model, or folder with name containing the given text",
	usage = "viewpartfind {name} (viewpfind, vpartfind)",
	requiresArguments = true,
	callback = function(...)
		const name = Concat({...}, " "):lower()
		const ws = Services.Workspace
		const cam = ws.CurrentCamera

		for _, obj in NAmanage.QueryDescendants(ws, "Instance") do
			if obj.Name:lower():find(name) then
				if obj:IsA("BasePart") then
					cam.CameraSubject = obj
					return
				elseif obj:IsA("Model") or obj:IsA("Folder") then
					for _, child in NAmanage.QueryDescendants(obj, "BasePart") do
						cam.CameraSubject = child
						return
					end
				end
			end
		end

		DebugNotif("No part, model, or folder containing '"..name.."' with a BasePart found")
	end,
})

cmd.register({
	name = "unviewpart",
	aliases = { "unviewp" },
	description = "Resets the camera to the local humanoid",
	usage = "unviewpart (unviewp)",
	callback = function()
		const cam = Services.Workspace.CurrentCamera
		const hum = getHum()
		if hum then
			cam.CameraSubject = hum
		end
	end,
})

cmd.register({
	name = "console",
	aliases = { "debug" },
	description = "Opens developer console",
	usage = "console [roblox|custom] (debug)",
	callback = function(mode)
		const consoleButtons = {
			{
				Text = "Roblox Console",
				Value = "roblox",
				Callback = function()
					__lt.cm("StarterGui", "SetCore", "DevConsoleVisible", true)
				end
			},
			{
				Text = "Custom Console",
				Value = "custom",
				Callback = function()
					NAgui.consoleeee()
				end
			}
		}

		NAmanage.RunPicker({
			Title = "Select Console",
			Buttons = consoleButtons
		}, mode)
	end,
})

cmd.register({
	name = "oldconsole",
	aliases = { "olddebug" },
	description = "opens old version of the developer console",
	callback = function()
		NAmanage.RunURL("https://ltseverydayyou.github.io/uuuuuuu/OldConsole.lua")
	end,
})

cmd.register({
	name = "exportconsole",
	aliases = { "consoleexport", "conexport" },
	description = "Exports the current NA Console records with timestamps, duplicate counts, and structured context",
	usage = "exportconsole [txt|json] (consoleexport, conexport)",
	requiresArguments = true,
	callback = function(formatName)
		local ok, path, count = NAmanage.NAConsoleExport(formatName or "txt")
		if not ok then
			return DoNotif(tostring(path), 4)
		end
		DoNotif("Exported "..tostring(count or 0).." console entries to "..tostring(path), 3)
	end,
})

NAmanage.HB_Defaults=function()
	return {
		size = 10;
		transparency = 0.9;
		color = { R = 0; G = 0; B = 0 };
		material = "Neon";
		noCollide = true;
		massless = true;
	}
end

NAmanage.HB_Coerce=function(opts)
	const base = NAmanage.HB_Defaults()
	if type(opts) ~= "table" then
		return base
	end
	if typeof(opts.color) == "Color3" then
		base.color = { R = opts.color.R; G = opts.color.G; B = opts.color.B }
	elseif type(opts.color) == "table" then
		base.color = {
			R = math.clamp(opts.color.R or opts.color.r or opts.color[1] or base.color.R, 0, 1);
			G = math.clamp(opts.color.G or opts.color.g or opts.color[2] or base.color.G, 0, 1);
			B = math.clamp(opts.color.B or opts.color.b or opts.color[3] or base.color.B, 0, 1);
		}
	end
	base.size = math.clamp(tonumber(opts.size) or base.size, 0.1, 200)
	base.transparency = math.clamp(tonumber(opts.transparency) or base.transparency, 0, 1)
	if opts.material ~= nil then
		base.material = NAmanage.HB_ResolveMaterial(opts.material)
	end
	base.noCollide = opts.noCollide ~= false
	base.massless = opts.massless ~= false
	return base
end

NAmanage.HB_ColorFromOpt=function(opt)
	if typeof(opt) == "Color3" then
		return opt
	end
	if type(opt) == "table" then
		const r = tonumber(opt.R or opt.r or opt[1])
		const g = tonumber(opt.G or opt.g or opt[2])
		const b = tonumber(opt.B or opt.b or opt[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return BrickColor.new("Really black").Color
end

NAmanage.HB_ResolveMaterial=function(matName)
	const items = Enum.Material:GetEnumItems()
	const defaultMat = "Neon"
	if matName == nil then return defaultMat end
	const input = tostring(matName)
	if input == "" then return defaultMat end
	const lowerInput = input:lower()

	local bestName = nil
	local bestScore = math.huge

	const function score(name)
		const lname = name:lower()
		if lname == lowerInput then return 0 end
		if lname:sub(1, #lowerInput) == lowerInput then return 1 end
		if lname:find(lowerInput, 1, true) then return 2 end
		return 3
	end

	for _, item in items do
		const s = score(item.Name)
		if s < bestScore or (s == bestScore and #item.Name < #(bestName or item.Name)) then
			bestScore = s
			bestName = item.Name
			if s == 0 then
				break
			end
		end
	end

	return bestName or defaultMat
end

NAStuff.HitboxOptions = NAmanage.HB_Coerce(NAStuff.HitboxOptions or (NAmanage.NASettingsGet and NAmanage.NASettingsGet("hitboxOptions")))

function NAmanage.GetHitboxOpts()
	NAStuff.HitboxOptions = NAmanage.HB_Coerce(NAStuff.HitboxOptions)
	return NAStuff.HitboxOptions
end

function NAmanage.SetHitboxOpt(key, value)
	local opts = NAmanage.HB_Coerce(NAStuff.HitboxOptions)
	opts[key] = value
	opts = NAmanage.HB_Coerce(opts)
	NAStuff.HitboxOptions = opts
	if NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "hitboxOptions", opts)
	end
	if NAmanage.HitboxUpdateActive then
		NAmanage.HitboxUpdateActive(opts)
	end
	return opts
end

function NAmanage.HitboxUpdateActive(newOpts)
	const opts = NAmanage.HB_Coerce(newOpts or NAmanage.GetHitboxOpts())
	const function rescan(D)
		if not (D and D.ps) then return end
		for key,_ in D.ps do
			local ch = nil
			if typeof(key) == "Instance" and key:IsA("Player") then
				ch = getPlrChar(key)
			elseif typeof(key) == "Instance" and key:IsA("Model") then
				ch = key
			end
			if ch and ch.Parent then
				for _,bp in ch:GetChildren() do
					if bp:IsA("BasePart") then
						D.ps[key] = D.ps[key] or {}
						D.ps[key][bp] = true
					end
				end
			end
		end
	end
	const function updateCfg(D)
		if not (D and D.cfg) then return end
		rescan(D)
		D.cfg.sz = Vector3.new(opts.size, opts.size, opts.size)
		D.cfg.tr = opts.transparency
		D.cfg.bc = BrickColor.new(NAmanage.HB_ColorFromOpt(opts.color))
		D.cfg.mat = Enum.Material[NAmanage.HB_ResolveMaterial(opts.material or "Neon")] or Enum.Material.Neon
		D.cfg.noCollide = opts.noCollide ~= false
		D.cfg.massless = opts.massless ~= false
		const function match(bp)
			if not bp then return false end
			if D.cfg.limb == "All" then return true end
			return Lower(bp.Name) == D.cfg.limbL
		end
		for key, set in D.ps or {} do
			for bp,_ in set do
				if bp and bp.Parent and match(bp) then
					D.og[key] = D.og[key] or {}
					if not D.og[key][bp] then
						D.og[key][bp] = {
							Size=bp.Size, Transparency=bp.Transparency, BrickColor=bp.BrickColor,
							Material=bp.Material, CanCollide=bp.CanCollide, Massless=bp.Massless
						}
					end
					if bp.Size ~= D.cfg.sz then bp.Size = D.cfg.sz end
					if bp.Transparency ~= D.cfg.tr then bp.Transparency = D.cfg.tr end
					if bp.BrickColor ~= D.cfg.bc then bp.BrickColor = D.cfg.bc end
					if bp.Material ~= D.cfg.mat then bp.Material = D.cfg.mat end
					if D.cfg.noCollide then
						if bp.CanCollide then bp.CanCollide = false end
					else
						const og = D.og[key][bp]
						if og and bp.CanCollide ~= og.CanCollide then
							bp.CanCollide = og.CanCollide
						end
					end
					if D.cfg.massless then
						if not bp.Massless then bp.Massless = true end
					else
						const og = D.og[key][bp]
						if og and bp.Massless ~= og.Massless then
							bp.Massless = og.Massless
						end
					end
				end
			end
		end
	end
	updateCfg(NAStuff.HB and NAStuff.HB.P)
	updateCfg(NAStuff.HB and NAStuff.HB.N)
end

cmd.register({
	name = "hitbox",
	aliases = { "hbox" },
	description = "Resize a selected body part or All",
	usage = "hitbox <player|npc:filter> [size] [limb]",
	requiresArguments = true,
	callback = function(pArg, sArg, ...)
		NAStuff.HB = NAStuff.HB or {};
		NAStuff.HB.P = NAStuff.HB.P or {
			ps = {},
			og = {},
			ca = {},
			da = {},
			ac = {},
			tc = {},
			addConn = nil,
			remConn = nil,
			run = nil,
			cfg = nil
		};
		NAStuff.HB.N = NAStuff.HB.N or {
			ps = {},
			og = {},
			md = {},
			ac = {},
			wc = nil,
			run = nil,
			cfg = nil
		};
		const targets = getPlr(pArg);
		const hbOpts = NAmanage.GetHitboxOpts();
		const n = tonumber(sArg) or hbOpts.size or 10;
		const argL = Lower(pArg or "");
		const npc = argL == "npc";
		const selectorMode = ({
			all = true,
			others = true,
			nonteam = true,
			noteam = true,
			noteams = true,
			nonteams = true,
			notteam = true,
			enemies = true,
			enemy = true,
			team = true,
			allies = true,
			ally = true,
		})[argL] and argL or nil;
		const glb = selectorMode == "all" or selectorMode == "others";
		const allowEmpty = npc or selectorMode ~= nil;
		if #targets == 0 and (not allowEmpty) then
			DoNotif("No targets found", 2);
			return;
		end;
		const defaultTransparency = math.clamp(tonumber(hbOpts.transparency) or 0.9, 0, 1);
		const defaultColor = NAmanage.HB_ColorFromOpt(hbOpts.color);
		const defaultMaterial = Enum.Material[NAmanage.HB_ResolveMaterial(hbOpts.material or "Neon")] or Enum.Material.Neon;
		const defaultNoCollide = hbOpts.noCollide ~= false;
		const defaultMassless = hbOpts.massless ~= false;
		const function GetChar(t)
			if typeof(t) == "Instance" and t:IsA("Player") then
				return getPlrChar(t);
			elseif typeof(t) == "Instance" and t:IsA("Model") then
				return t;
			end;
		end;
		const limbArg = Concat({...}, " ");
		const partSet = {
			All = true
		};
		if limbArg ~= "" then partSet[limbArg] = true end;
		if #targets == 0 then
			const defaults = {
				"Head",
				"UpperTorso",
				"LowerTorso",
				"Torso",
				"LeftUpperArm",
				"LeftLowerArm",
				"LeftHand",
				"RightUpperArm",
				"RightLowerArm",
				"RightHand",
				"LeftUpperLeg",
				"LeftLowerLeg",
				"LeftFoot",
				"RightUpperLeg",
				"RightLowerLeg",
				"RightFoot"
			};
			for _, limb in defaults do
				partSet[limb] = true;
			end;
		end;
		for _, t in targets do
			const c = GetChar(t);
			if c then
				for _, p in c:GetChildren() do
					if p:IsA("BasePart") then
						partSet[p.Name] = true;
					end;
				end;
			end;
		end;
		const btns = {};
		for limb, _ in partSet do
			Insert(btns, {
				Text = limb,
				Callback = function()
					const sz = Vector3.new(n, n, n);
					const bc = BrickColor.new(defaultColor);
					const mat = defaultMaterial;
					const limbL = Lower(limb);
					const isAll = limb == "All";
					const function MatchBp(bp)
						if isAll then
							return true;
						end;
						return Lower(bp.Name) == limbL;
					end;
					const function Cache(D, key, bp)
						D.og[key] = D.og[key] or {};
						if not D.og[key][bp] then
							D.og[key][bp] = {
								Size = bp.Size,
								Transparency = bp.Transparency,
								BrickColor = bp.BrickColor,
								Material = bp.Material,
								CanCollide = bp.CanCollide,
								Massless = bp.Massless
							};
						end;
						if not NAmanage.GetAttr(bp, "NAHB_HasOrig") then
							const c = bp.BrickColor.Color;
							NAmanage.SetAttr(bp, "NAHB_HasOrig", true);
							NAmanage.SetAttr(bp, "NAHB_OSizeX", bp.Size.X);
							NAmanage.SetAttr(bp, "NAHB_OSizeY", bp.Size.Y);
							NAmanage.SetAttr(bp, "NAHB_OSizeZ", bp.Size.Z);
							NAmanage.SetAttr(bp, "NAHB_OTransparency", bp.Transparency);
							NAmanage.SetAttr(bp, "NAHB_OColorR", c.R);
							NAmanage.SetAttr(bp, "NAHB_OColorG", c.G);
							NAmanage.SetAttr(bp, "NAHB_OColorB", c.B);
							NAmanage.SetAttr(bp, "NAHB_OMaterial", bp.Material.Name);
							NAmanage.SetAttr(bp, "NAHB_OCanCollide", bp.CanCollide);
							NAmanage.SetAttr(bp, "NAHB_OMassless", bp.Massless);
						end;
					end;
					const function ApplyBp(D, key, bp)
						Cache(D, key, bp);
						const og = D.og[key] and D.og[key][bp] or nil;
						if bp.Size ~= D.cfg.sz then
							bp.Size = D.cfg.sz;
						end;
						if bp.Transparency ~= D.cfg.tr then
							bp.Transparency = D.cfg.tr;
						end;
						if bp.BrickColor ~= D.cfg.bc then
							bp.BrickColor = D.cfg.bc;
						end;
						if bp.Material ~= D.cfg.mat then
							bp.Material = D.cfg.mat;
						end;
						if D.cfg.noCollide then
							if bp.CanCollide then
								bp.CanCollide = false;
							end;
						elseif og and bp.CanCollide ~= og.CanCollide then
							bp.CanCollide = og.CanCollide;
						end;
						if D.cfg.massless then
							if not bp.Massless then
								bp.Massless = true;
							end;
						elseif og and bp.Massless ~= og.Massless then
							bp.Massless = og.Massless;
						end;
					end;
					if npc then
						const D = NAStuff.HB.N;
						if D.run then
							D.run:Disconnect();
							D.run = nil;
						end;
						NAlib.disconnect("hitbox_npc_loop");
						if D.wc then
							D.wc:Disconnect();
							D.wc = nil;
						end;
						for m, c in D.md do
							if c then
								c:Disconnect();
							end;
							D.md[m] = nil;
						end;
						for m, c in D.ac do
							if c then
								c:Disconnect();
							end;
							D.ac[m] = nil;
						end;
						for m, _ in D.ps do
							D.ps[m] = nil;
						end;
						D.cfg = {
							limb = limb,
							limbL = limbL,
							sz = sz,
							bc = bc,
							mat = mat,
							tr = defaultTransparency,
							noCollide = defaultNoCollide,
							massless = defaultMassless
						};
						const function Track(m, bp)
							if not (bp and bp.Parent) then
								return;
							end;
							if not bp:IsA("BasePart") then
								return;
							end;
							if not MatchBp(bp) then
								return;
							end;
							D.ps[m] = D.ps[m] or {};
							D.ps[m][bp] = true;
							ApplyBp(D, m, bp);
						end;
						const function Scan(m)
							if not (m and m.Parent) then
								return;
							end;
							for _, c in m:GetChildren() do
								if c:IsA("BasePart") then
									Track(m, c);
								end;
							end;
						end;
						const function Setup(m)
							if not (m and m.Parent) then
								return;
							end;
							if D.md[m] then
								D.md[m]:Disconnect();
							end;
							D.md[m] = NAmanage.descAdd(m, function(inst)
								if inst and inst:IsA("BasePart") then
									Track(m, inst);
								end;
							end, function(inst)
								return inst and inst:IsA("BasePart")
							end);
							if D.ac[m] then
								D.ac[m]:Disconnect();
							end;
							D.ac[m] = m.AncestryChanged:Connect(function(_, parent)
								if not D.cfg then
									return;
								end;
								if parent and Services.Workspace and m:IsDescendantOf(Services.Workspace) then
									Defer(function()
										Scan(m);
									end);
								end;
							end);
							Scan(m);
						end;
						const function IsNPC(inst)
							if inst and inst:IsA("Model") and CheckIfNPC(inst) then
								return inst;
							end;
							const m = inst and inst:FindFirstAncestorWhichIsA("Model") or nil;
							if m and CheckIfNPC(m) then
								return m;
							end;
							return nil;
						end;
						for _, t in targets do
							const m = GetChar(t);
							if m then
								Setup(m);
							end;
						end;
						D.wc = NAmanage.wsAdd(function(inst)
							const m = IsNPC(inst);
							if m then
								Defer(function()
									if not D.md[m] then
										Setup(m);
									end;
								end);
							end;
						end);
						local acc = 0;
						local acc2 = 0;
						D.run = NAlib.reconnect("hitbox_npc_loop", Services.RunService.Heartbeat:Connect(function(dt)
							acc += dt;
							acc2 += dt;
							if acc >= 0.12 then
								acc = 0;
								for m, c in D.md do
									if not (m and m.Parent) then
										if c then
											c:Disconnect();
										end;
										D.md[m] = nil;
										if D.ac[m] then
											D.ac[m]:Disconnect();
											D.ac[m] = nil;
										end;
										D.ps[m] = nil;
										D.og[m] = nil;
									end;
								end;
								for m, set in D.ps do
									if not (m and m.Parent) then
										D.ps[m] = nil;
										D.og[m] = nil;
										if D.md[m] then
											D.md[m]:Disconnect();
											D.md[m] = nil;
										end;
										if D.ac[m] then
											D.ac[m]:Disconnect();
											D.ac[m] = nil;
										end;
									else
										for bp, _ in set do
											if not (bp and bp.Parent) then
												set[bp] = nil;
											elseif MatchBp(bp) then
												ApplyBp(D, m, bp);
											end;
										end;
									end;
								end;
							end;
							if acc2 >= 0.35 then
								acc2 = 0;
								for _, ch in Services.Workspace:GetChildren() do
									if ch:IsA("Model") and CheckIfNPC(ch) and (not D.md[ch]) then
										Setup(ch);
									end;
								end;
							end;
						end));
					else
						const D = NAStuff.HB.P;
						if D.run then
							D.run:Disconnect();
							D.run = nil;
						end;
						NAlib.disconnect("hitbox_player_loop");
						if D.addConn then
							D.addConn:Disconnect();
							D.addConn = nil;
						end;
						if D.remConn then
							D.remConn:Disconnect();
							D.remConn = nil;
						end;
						for k, c in D.ca do
							if c then
								c:Disconnect();
							end;
							D.ca[k] = nil;
						end;
						for k, c in D.da do
							if c then
								c:Disconnect();
							end;
							D.da[k] = nil;
						end;
						for k, c in D.ac do
							if c then
								c:Disconnect();
							end;
							D.ac[k] = nil;
						end;
						D.tc = D.tc or {};
						for k, c in D.tc do
							if c then
								c:Disconnect();
							end;
							D.tc[k] = nil;
						end;
						for k, _ in D.ps do
							D.ps[k] = nil;
						end;
						D.cfg = {
							limb = limb,
							limbL = limbL,
							sz = sz,
							bc = bc,
							mat = mat,
							tr = defaultTransparency,
							noCollide = defaultNoCollide,
							massless = defaultMassless
						};
						D.tc = D.tc or {};
						D.selectorMode = selectorMode;
						D.targetSet = {};
						const function ModeAllows(plr)
							if not (typeof(plr) == "Instance" and plr:IsA("Player")) then
								return false;
							end;
							if selectorMode == "all" then
								return true;
							elseif selectorMode == "others" then
								return plr ~= Services.Players.LocalPlayer;
							elseif selectorMode == "nonteam" or selectorMode == "noteam" or selectorMode == "noteams" or selectorMode == "nonteams" or selectorMode == "notteam" or selectorMode == "enemies" or selectorMode == "enemy" then
								return NAmanage.PlayerArgNonTeam(plr);
							elseif selectorMode == "team" or selectorMode == "allies" or selectorMode == "ally" then
								return NAmanage.PlayerArgSameTeam(plr);
							end;
							return D.targetSet[plr] == true;
						end;
						const function Track(k, bp)
							if not (bp and bp.Parent) then
								return;
							end;
							if not bp:IsA("BasePart") then
								return;
							end;
							if not MatchBp(bp) then
								return;
							end;
							D.ps[k] = D.ps[k] or {};
							D.ps[k][bp] = true;
							ApplyBp(D, k, bp);
						end;
						const function Scan(k, ch)
							if not (ch and ch.Parent) then
								return;
							end;
							for _, c in ch:GetChildren() do
								if c:IsA("BasePart") then
									Track(k, c);
								end;
							end;
						end;
						const function SetupChar(k, ch)
							if D.da[k] then
								D.da[k]:Disconnect();
							end;
							D.da[k] = NAmanage.descAdd(ch, function(inst)
								if inst and inst:IsA("BasePart") then
									Track(k, inst);
								end;
							end, function(inst)
								return inst and inst:IsA("BasePart")
							end);
							if D.ac[k] then
								D.ac[k]:Disconnect();
							end;
							D.ac[k] = ch.AncestryChanged:Connect(function(_, parent)
								if not D.cfg then
									return;
								end;
								if parent and Services.Workspace and ch:IsDescendantOf(Services.Workspace) then
									Defer(function()
										const cc = GetChar(k);
										if cc then
											Scan(k, cc);
										end;
									end);
								end;
							end);
							Scan(k, ch);
						end;
						const function SetupKey(k)
							if not (k and typeof(k) == "Instance") then
								return;
							end;
							D.targetSet[k] = true;
							const ch = GetChar(k);
							if ch then
								SetupChar(k, ch);
							end;
							if typeof(k) == "Instance" and k:IsA("Player") and k.CharacterAdded then
								if D.ca[k] then
									D.ca[k]:Disconnect();
								end;
								D.ca[k] = k.CharacterAdded:Connect(function(c)
									Defer(function()
										if c and ModeAllows(k) then
											SetupChar(k, c);
										end;
									end);
								end);
								if D.tc[k] then
									D.tc[k]:Disconnect();
								end;
								D.tc[k] = k:GetPropertyChangedSignal("Team"):Connect(function()
									if ModeAllows(k) then
										const cc = GetChar(k);
										if cc then
											SetupChar(k, cc);
										end;
									end;
								end);
							end;
							Defer(function()
								const cc = GetChar(k);
								if cc and ModeAllows(k) then
									Scan(k, cc);
								end;
							end);
						end;
						for _, t in targets do
							if selectorMode == nil or ModeAllows(t) then
								SetupKey(t);
							end;
						end;
						if selectorMode then
							for _, plr in __lt.cm("Players", "GetPlayers") do
								if ModeAllows(plr) and not D.ca[plr] then
									SetupKey(plr);
								end;
							end;
						end;
						if selectorMode then
							D.addConn = Services.Players.PlayerAdded:Connect(function(plr)
								if ModeAllows(plr) then
									SetupKey(plr);
								end;
							end);
							D.remConn = Services.Players.PlayerRemoving:Connect(function(plr)
								if D.ca[plr] then
									D.ca[plr]:Disconnect();
									D.ca[plr] = nil;
								end;
								if D.da[plr] then
									D.da[plr]:Disconnect();
									D.da[plr] = nil;
								end;
								if D.ac[plr] then
									D.ac[plr]:Disconnect();
									D.ac[plr] = nil;
								end;
								if D.tc and D.tc[plr] then
									D.tc[plr]:Disconnect();
									D.tc[plr] = nil;
								end;
								D.ps[plr] = nil;
								D.og[plr] = nil;
							end);
						end;
						local acc = 0;
						D.run = NAlib.reconnect("hitbox_player_loop", Services.RunService.Heartbeat:Connect(function(dt)
							acc += dt;
							if acc < 0.12 then
								return;
							end;
							acc = 0;
							for k, set in D.ps do
								const ch = GetChar(k);
								if not (ch and ch.Parent) then
									D.ps[k] = nil;
								else
									for bp, _ in set do
										if not (bp and bp.Parent) then
											set[bp] = nil;
										elseif MatchBp(bp) then
											ApplyBp(D, k, bp);
										end;
									end;
								end;
							end;
							if selectorMode then
								for _, plr in __lt.cm("Players", "GetPlayers") do
									if ModeAllows(plr) and not D.ca[plr] then
										SetupKey(plr);
									end;
								end;
							end;
						end));
					end;
				end
			});
		end;
		NAmanage.RunPicker({
			Title = "Hitbox Menu",
			Description = "Choose limb to resize",
			Buttons = btns
		}, limbArg);
	end,
});

cmd.register({
	name = "unhitbox",
	aliases = { "unhbox" },
	description = "",
	usage = "unhitbox <player|npc:filter>",
	requiresArguments = true,
	callback = function(pArg)
		NAStuff.HB = NAStuff.HB or {}
		NAStuff.HB.P = NAStuff.HB.P or {
			ps = {},
			og = {},
			ca = {},
			da = {},
			ac = {},
			tc = {},
			addConn = nil,
			remConn = nil,
			run = nil,
			cfg = nil
		}
		NAStuff.HB.N = NAStuff.HB.N or {
			ps = {},
			og = {},
			md = {},
			ac = {},
			wc = nil,
			run = nil,
			cfg = nil
		}

		const argL = pArg and Lower(pArg) or ""
		const targets = getPlr(pArg)
		const npc = argL == "npc"
		const glb = argL == "" or argL == "all" or argL == "others"
		const allowEmpty = npc or glb

		if #targets == 0 and not allowEmpty then
			DoNotif("No targets found", 2)
			return
		end

		const function RestorePart(bp, pr)
			if not (bp and bp.Parent) then
				return
			end

			const sx = NAmanage.GetAttr(bp, "NAHB_OSizeX")
			const sy = NAmanage.GetAttr(bp, "NAHB_OSizeY")
			const sz = NAmanage.GetAttr(bp, "NAHB_OSizeZ")
			if sx and sy and sz then
				bp.Size = Vector3.new(sx, sy, sz)
			elseif pr and pr.Size then
				bp.Size = pr.Size
			end

			const tr = NAmanage.GetAttr(bp, "NAHB_OTransparency")
			if tr ~= nil then
				bp.Transparency = tr
			elseif pr and pr.Transparency ~= nil then
				bp.Transparency = pr.Transparency
			end

			const cr = NAmanage.GetAttr(bp, "NAHB_OColorR")
			const cg = NAmanage.GetAttr(bp, "NAHB_OColorG")
			const cb = NAmanage.GetAttr(bp, "NAHB_OColorB")
			if cr and cg and cb then
				bp.BrickColor = BrickColor.new(Color3.new(cr, cg, cb))
			elseif pr and pr.BrickColor then
				bp.BrickColor = pr.BrickColor
			end

			const matName = NAmanage.GetAttr(bp, "NAHB_OMaterial")
			if matName then
				const em = Enum.Material[matName]
				if em then
					bp.Material = em
				end
			elseif pr and pr.Material then
				bp.Material = pr.Material
			end

			const cc = NAmanage.GetAttr(bp, "NAHB_OCanCollide")
			if cc ~= nil then
				bp.CanCollide = cc
			elseif pr and pr.CanCollide ~= nil then
				bp.CanCollide = pr.CanCollide
			end

			const ml = NAmanage.GetAttr(bp, "NAHB_OMassless")
			if ml ~= nil then
				bp.Massless = ml
			elseif pr and pr.Massless ~= nil then
				bp.Massless = pr.Massless
			end

			NAmanage.SetAttr(bp, "NAHB_HasOrig", nil)
			NAmanage.SetAttr(bp, "NAHB_OSizeX", nil)
			NAmanage.SetAttr(bp, "NAHB_OSizeY", nil)
			NAmanage.SetAttr(bp, "NAHB_OSizeZ", nil)
			NAmanage.SetAttr(bp, "NAHB_OTransparency", nil)
			NAmanage.SetAttr(bp, "NAHB_OColorR", nil)
			NAmanage.SetAttr(bp, "NAHB_OColorG", nil)
			NAmanage.SetAttr(bp, "NAHB_OColorB", nil)
			NAmanage.SetAttr(bp, "NAHB_OMaterial", nil)
			NAmanage.SetAttr(bp, "NAHB_OCanCollide", nil)
			NAmanage.SetAttr(bp, "NAHB_OMassless", nil)
		end

		const function RestoreMap(mp)
			for bp, pr in mp do
				RestorePart(bp, pr)
			end
		end

		const function GetChar(t)
			if typeof(t) == "Instance" and t:IsA("Player") then
				return getPlrChar(t)
			elseif typeof(t) == "Instance" and t:IsA("Model") then
				return t
			end
		end

		const function restoreEntryPlayer(D, k)
			const ch = GetChar(k)
			if ch and ch.Parent then
				const mp = D.og[k]
				for _, bp in NAmanage.QueryDescendants(ch, "BasePart") do
					const pr = mp and mp[bp] or nil
					RestorePart(bp, pr)
				end
			elseif D.og[k] then
				RestoreMap(D.og[k])
			end
			D.og[k] = nil
			D.ps[k] = nil
			if D.ca[k] then
				D.ca[k]:Disconnect()
				D.ca[k] = nil
			end
			if D.da[k] then
				D.da[k]:Disconnect()
				D.da[k] = nil
			end
			if D.ac[k] then
				D.ac[k]:Disconnect()
				D.ac[k] = nil
			end
			if type(D.tc) == "table" and D.tc[k] then
				D.tc[k]:Disconnect()
				D.tc[k] = nil
			end
		end

		const function restoreEntryNPC(D, k)
			const ch = GetChar(k)
			if ch and ch.Parent then
				const mp = D.og[k]
				for _, bp in NAmanage.QueryDescendants(ch, "BasePart") do
					const pr = mp and mp[bp] or nil
					RestorePart(bp, pr)
				end
			elseif D.og[k] then
				RestoreMap(D.og[k])
			end
			D.og[k] = nil
			D.ps[k] = nil
		end

		const function cleanupPlayers(D)
			local any = false
			for _ in D.ps do
				any = true
				break
			end
			if any then
				return
			end
			for _, c in D.ca do
				if c then
					c:Disconnect()
				end
			end
			for _, c in D.da do
				if c then
					c:Disconnect()
				end
			end
			for _, c in D.ac do
				if c then
					c:Disconnect()
				end
			end
			if type(D.tc) == "table" then
				for _, c in D.tc do
					if c then
						c:Disconnect()
					end
				end
			end
			D.ca = {}
			D.da = {}
			D.ac = {}
			D.tc = {}
			if D.addConn then
				D.addConn:Disconnect()
				D.addConn = nil
			end
			if D.remConn then
				D.remConn:Disconnect()
				D.remConn = nil
			end
			if D.run then
				D.run:Disconnect()
				D.run = nil
			end
			NAlib.disconnect("hitbox_player_loop")
			D.cfg = nil
		end

		const function cleanupNPC(D)
			local any = false
			for _ in D.ps do
				any = true
				break
			end
			if any then
				return
			end
			for _, c in D.md do
				if c then
					c:Disconnect()
				end
			end
			for _, c in D.ac do
				if c then
					c:Disconnect()
				end
			end
			D.md = {}
			D.ac = {}
			if D.wc then
				D.wc:Disconnect()
				D.wc = nil
			end
			if D.run then
				D.run:Disconnect()
				D.run = nil
			end
			NAlib.disconnect("hitbox_npc_loop")
			D.cfg = nil
		end

		if npc then
			const D = NAStuff.HB.N
			for k in D.og do
				restoreEntryNPC(D, k)
			end
			for _, t in targets do
				restoreEntryNPC(D, t)
			end
			cleanupNPC(D)
			return
		end

		const D = NAStuff.HB.P
		const lp = Services.Players.LocalPlayer

		if glb then
			if argL == "others" then
				for _, plr in __lt.cm("Players", "GetPlayers") do
					if plr ~= lp then
						restoreEntryPlayer(D, plr)
					end
				end
			else
				for _, plr in __lt.cm("Players", "GetPlayers") do
					restoreEntryPlayer(D, plr)
				end
			end
			cleanupPlayers(D)
			return
		end

		for _, t in targets do
			restoreEntryPlayer(D, t)
		end
		cleanupPlayers(D)
	end,
})

if type(NAStuff.PST) == "table" and type(NAStuff.PST.conn) == "table" then
	for _, cs in NAStuff.PST.conn do
		if type(cs) == "table" then
			for _, c in cs do
				if c then pcall(function() c:Disconnect() end) end
			end
		elseif cs then
			pcall(function() cs:Disconnect() end)
		end
	end
end

NAlib.disconnect("partsizeExact")
NAlib.disconnect("partsizeFind")
NAlib.disconnect("partsizeWatch")
NAlib.disconnect("partsizeFlush")
NAlib.disconnect("partsizeClean")

NAStuff.PST = {
	orig = {},
	sizeE = {},
	sizeP = {},
	queue = {},
	qSet = {},
	qHead = 1,
	qTail = 0,
}

NAmanage.PST_Defaults = function()
	return {
		transparency = 0.5,
		color = { R = 0, G = 0, B = 0 },
		material = "Neon",
		noCollide = true,
		massless = false,
		changeColor = false,
		changeMaterial = false,
	}
end

NAmanage.PST_ColorFromOpt = function(opt)
	if typeof(opt) == "Color3" then
		return opt
	end
	if type(opt) == "table" then
		const r = tonumber(opt.R or opt.r or opt[1])
		const g = tonumber(opt.G or opt.g or opt[2])
		const b = tonumber(opt.B or opt.b or opt[3])
		if r and g and b then
			return Color3.new(math.clamp(r, 0, 1), math.clamp(g, 0, 1), math.clamp(b, 0, 1))
		end
	end
	return BrickColor.new("Really black").Color
end

NAmanage.PST_ResolveMaterial = function(matName)
	if NAmanage.HB_ResolveMaterial then
		return NAmanage.HB_ResolveMaterial(matName)
	end
	const defaultMat = "Neon"
	if matName == nil then return defaultMat end
	const input = tostring(matName)
	if input == "" then return defaultMat end
	const lowerInput = input:lower()
	local bestName = nil
	local bestScore = math.huge
	const function score(name)
		const lname = name:lower()
		if lname == lowerInput then return 0 end
		if lname:sub(1, #lowerInput) == lowerInput then return 1 end
		if lname:find(lowerInput, 1, true) then return 2 end
		return 3
	end
	for _, item in Enum.Material:GetEnumItems() do
		const s = score(item.Name)
		if s < bestScore or (s == bestScore and #item.Name < #(bestName or item.Name)) then
			bestScore = s
			bestName = item.Name
			if s == 0 then
				break
			end
		end
	end
	return bestName or defaultMat
end

NAmanage.PST_Coerce = function(opts)
	const base = NAmanage.PST_Defaults()
	if type(opts) ~= "table" then
		return base
	end
	base.transparency = math.clamp(tonumber(opts.transparency) or base.transparency, 0, 1)
	if typeof(opts.color) == "Color3" then
		base.color = { R = opts.color.R, G = opts.color.G, B = opts.color.B }
	elseif type(opts.color) == "table" then
		base.color = {
			R = math.clamp(tonumber(opts.color.R or opts.color.r or opts.color[1]) or base.color.R, 0, 1),
			G = math.clamp(tonumber(opts.color.G or opts.color.g or opts.color[2]) or base.color.G, 0, 1),
			B = math.clamp(tonumber(opts.color.B or opts.color.b or opts.color[3]) or base.color.B, 0, 1),
		}
	end
	if opts.material ~= nil then
		base.material = NAmanage.PST_ResolveMaterial(opts.material)
	end
	base.noCollide = opts.noCollide ~= false
	base.massless = opts.massless == true
	base.changeColor = opts.changeColor == true
	base.changeMaterial = opts.changeMaterial == true
	return base
end

NAStuff.PartSizeOptions = NAmanage.PST_Coerce(NAStuff.PartSizeOptions or (NAmanage.NASettingsGet and NAmanage.NASettingsGet("partSizeOptions")))

NAmanage.GetPartSizeOpts = function()
	NAStuff.PartSizeOptions = NAmanage.PST_Coerce(NAStuff.PartSizeOptions)
	return NAStuff.PartSizeOptions
end

NAmanage.SetPartSizeOpt = function(key, value)
	local opts = NAmanage.PST_Coerce(NAStuff.PartSizeOptions)
	opts[key] = value
	opts = NAmanage.PST_Coerce(opts)
	NAStuff.PartSizeOptions = opts
	if NAmanage.NASettingsSet then
		pcall(NAmanage.NASettingsSet, "partSizeOptions", opts)
	end
	if NAmanage.PST_UpdateActive then
		NAmanage.PST_UpdateActive(opts)
	end
	return opts
end

do
	const pst = NAStuff.PST
	const world = Services.Workspace
	const maxWork = IsOnMobile and 24 or 48
	const maxScan = IsOnMobile and 90 or 180
	const timeWork = IsOnMobile and 0.001 or 0.002
	local scan, scanPos, scanAt = nil, 1, 0
	local opts = NAStuff.PartSizeOptions
	local color, mat

	const function setStyle(newOpts)
		opts = newOpts
		color = opts.changeColor and BrickColor.new(NAmanage.PST_ColorFromOpt(opts.color)).Color or nil
		mat = opts.changeMaterial and (Enum.Material[opts.material] or Enum.Material.Neon) or nil
	end
	setStyle(opts)

	const function active()
		return next(pst.sizeE) ~= nil or next(pst.sizeP) ~= nil
	end

	const function target(part)
		if next(pst.sizeE) then
			local obj = part
			while obj do
				const term = Lower(obj.Name)
				const size = pst.sizeE[term]
				if size then
					return size, "exact", term
				end
				obj = obj.Parent
			end
		end

		if next(pst.sizeP) then
			local obj = part
			while obj do
				const name = Lower(obj.Name)
				for term, size in pst.sizeP do
					if Find(name, term, 1, true) then
						return size, "partial", term
					end
				end
				obj = obj.Parent
			end
		end
	end

	const function queue(part)
		if pst.qSet[part] then return end
		pst.qSet[part] = true
		pst.qTail += 1
		pst.queue[pst.qTail] = part
	end

	const function restore(part, rec)
		pst.orig[part] = nil
		for _, conn in rec.conns do conn:Disconnect() end
		NACaller(function()
			if part.Size ~= rec.size then part.Size = rec.size end
			if part.Transparency ~= rec.alpha then part.Transparency = rec.alpha end
			if part.CanCollide ~= rec.collide then part.CanCollide = rec.collide end
			if part.Color ~= rec.color then part.Color = rec.color end
			if part.Material ~= rec.mat then part.Material = rec.mat end
			if part.Massless ~= rec.massless then part.Massless = rec.massless end
		end)
	end

	const function refresh(part, isScan)
		local rec = pst.orig[part]
		local size, kind, term
		if part.Parent and part:IsDescendantOf(world) then
			size, kind, term = target(part)
		end
		if not size then
			if rec then
				restore(part, rec)
				return true
			end
			return false
		end
		if isScan and rec and rec.request == size and rec.kind == kind and rec.term == term
			and rec.opts == opts and part.Size == rec.applied then
			return
		end
		if not rec then
			rec = {
				size = part.Size,
				alpha = part.Transparency,
				collide = part.CanCollide,
				color = part.Color,
				mat = part.Material,
				massless = part.Massless,
			}
			pst.orig[part] = rec
			rec.conns = {
				part:GetPropertyChangedSignal("Size"):Connect(function()
					if not rec.busy and part.Size ~= rec.applied then queue(part) end
				end),
				part:GetPropertyChangedSignal("Name"):Connect(function()
					queue(part)
				end),
				part.AncestryChanged:Connect(function()
					queue(part)
				end),
			}
		end

		const collide = rec.collide and not opts.noCollide
		const massless = rec.massless or opts.massless
		const wantCol = color or rec.color
		const wantMat = mat or rec.mat
		rec.kind, rec.term, rec.opts = kind, term, opts
		rec.busy = true
		NACaller(function()
			if part.CanCollide ~= collide then part.CanCollide = collide end
			if part.Massless ~= massless then part.Massless = massless end
			if part.Size ~= size and (rec.request ~= size or part.Size ~= rec.applied) then
				part.Size = size
			end
			if part.Transparency ~= opts.transparency then part.Transparency = opts.transparency end
			if part.Color ~= wantCol then part.Color = wantCol end
			if part.Material ~= wantMat then part.Material = wantMat end
		end)
		rec.request, rec.applied = size, part.Size
		rec.busy = false
		return true
	end

	const function clearQueue()
		table.clear(pst.queue)
		table.clear(pst.qSet)
		pst.qHead, pst.qTail = 1, 0
	end

	const function flush()
		const deadline = os.clock() + timeWork
		local work = 0
		while pst.qHead <= pst.qTail and work < maxWork and os.clock() < deadline do
			const part = pst.queue[pst.qHead]
			pst.queue[pst.qHead] = nil
			pst.qSet[part] = nil
			pst.qHead += 1
			work += 1
			refresh(part)
		end
		if pst.qHead > pst.qTail and pst.qTail > 0 then
			clearQueue()
		end
		if not active() then
			scan = nil
			if pst.qTail == 0 then NAlib.disconnect("partsizeFlush") end
			return
		end
		if work >= maxWork or os.clock() >= deadline then return end
		if not scan and os.clock() >= scanAt then
			scan = NAmanage.QueryDescendants(world, "BasePart")
			scanPos = 1
		end
		if not scan then return end
		local checked = 0
		while scanPos <= #scan and checked < maxScan and work < maxWork and os.clock() < deadline do
			const part = scan[scanPos]
			scanPos += 1
			checked += 1
			if not pst.qSet[part] and refresh(part, true) then
				work += 1
			end
		end
		if scanPos > #scan then
			scan = nil
			scanAt = os.clock() + 4
		end
	end

	const function updateWatch()
		if active() then
			if not NAlib.isConnected("partsizeWatch") then
				NAlib.connect("partsizeWatch", NAmanage.wsSub({
					classAdded = "BasePart",
					added = function(part)
						if active() then queue(part) end
					end,
				}))
			end
		else
			NAlib.disconnect("partsizeWatch")
		end
		if (active() or pst.qTail > 0) and not NAlib.isConnected("partsizeFlush") then
			NAlib.connect("partsizeFlush", Services.RunService.Heartbeat:Connect(flush))
		end
	end

	NAmanage.PST_UpdateActive = function(newOpts)
		setStyle(newOpts)
		for part in pst.orig do queue(part) end
		updateWatch()
	end

	const function addRule(rules, nameArg, sizeArg, invalidName)
		const term = Lower(tostring(nameArg or "")):match("^%s*(.-)%s*$") or ""
		if term == "" then DoNotif(invalidName, 2) return end
		local n = tonumber(sizeArg)
		if not n or n ~= n then DoNotif("Invalid size", 2) return end
		n = math.clamp(n, 0.1, 2048)
		rules[term] = Vector3.new(n, n, n)
		scanPos, scanAt = 1, 0
		updateWatch()
	end

	const function undo(rules, kind, title, desc, command)
		const buttons = {}
		const function remove(term)
			if term then rules[term] = nil else table.clear(rules) end
			for part, rec in pst.orig do
				if rec.kind == kind and (not term or rec.term == term) then
					queue(part)
				end
			end
			updateWatch()
			if term then
				DoNotif("Reverted "..command.." for '"..term.."'.", 2)
			else
				DoNotif("Cleared all "..kind.."-name partsize changes.", 2)
			end
		end
		for term in rules do
			Insert(buttons, { Text = term, Callback = function() remove(term) end })
		end
		if #buttons == 0 then
			DoNotif("No "..kind.."-name partsize changes are active.", 2)
			return
		end
		table.sort(buttons, function(a, b) return a.Text < b.Text end)
		Insert(buttons, 1, { Text = "All", Callback = function() remove() end })
		Window({ Title = title, Description = desc, Buttons = buttons })
	end

	cmd.register({
		name = "partsize",
		aliases = { "psize", "sizepart" },
		description = "Grow a part or model named exactly <name> to the cube size you choose.",
		usage = "partsize {name} {size}",
		requiresArguments = true,
		callback = function(nameArg, sizeArg)
			addRule(pst.sizeE, nameArg, sizeArg, "Invalid name")
		end,
	})

	cmd.register({
		name = "partsizefind",
		aliases = { "psizefind", "sizefind", "partsizef" },
		description = "Grow every part or model whose name contains <term> to the cube size you choose.",
		usage = "partsizefind {term} {size}",
		requiresArguments = true,
		callback = function(termArg, sizeArg)
			addRule(pst.sizeP, termArg, sizeArg, "Invalid term")
		end,
	})

	cmd.register({
		name = "unpartsize",
		aliases = { "unsizepart", "unpsize" },
		description = "Undo partsize—return those parts back to their original size and collision.",
		requiresArguments = true,
		callback = function()
			undo(pst.sizeE, "exact", "Undo Exact Partsize", "Select a name to restore original size (future spawns included).", "partsize")
		end,
	})

	cmd.register({
		name = "unpartsizefind",
		aliases = { "unsizefind", "unpsizefind" },
		description = "Undo partsizefind—return those resized parts back to their original size and collision.",
		requiresArguments = true,
		callback = function()
			undo(pst.sizeP, "partial", "Undo Partial Partsize", "Select a term to restore original size (future spawns included).", "partsizefind")
		end,
	})

	NAmanage.RegisterUnloadCleanup("partsize", function()
		NAlib.disconnect("partsizeWatch")
		NAlib.disconnect("partsizeFlush")
		table.clear(pst.sizeE)
		table.clear(pst.sizeP)
		clearQueue()
		scan = nil
		for part, rec in pst.orig do restore(part, rec) end
	end)
end

cmd.register({
	name = "breakcars",
	aliases = { "bcars" },
	description = "Breaks any car",
	usage = "breakcars (bcars)",
	callback = function()
		NAStuff = NAStuff or {}
		const CONN_KEY = "breakcars"
		if NAStuff._breakcarsEnabled then
			NAStuff._breakcarsEnabled = false
			NAlib.disconnect(CONN_KEY)
			if NAStuff._breakcarsFolder then
				pcall(function() NAStuff._breakcarsFolder:Destroy() end)
			end
			NAStuff._breakcarsFolder = nil
			DoNotif("Breakcars disabled", 2, "BreakCars")
			return
		end
		NAStuff._breakcarsEnabled = true
		NAlib.disconnect(CONN_KEY)
		if NAStuff._breakcarsFolder then
			pcall(function() NAStuff._breakcarsFolder:Destroy() end)
			NAStuff._breakcarsFolder = nil
		end

		DebugNotif("Car breaker loaded, sit on a vehicle and be the driver")

		const Player = Services.Players.LocalPlayer
		const Mouse = NAmanage.GetMouse(Player)

		const Folder = InstanceNew("Folder")
		Folder.Parent = Services.Workspace
		NAStuff._breakcarsFolder = Folder
		NAlib.connect(CONN_KEY, Folder.AncestryChanged:Connect(function(_, parent)
			if not parent then
				NAStuff._breakcarsEnabled = false
				NAStuff._breakcarsFolder = nil
				Defer(function()
					NAlib.disconnect(CONN_KEY)
				end)
			end
		end))

		const Part = InstanceNew("Part")
		Part.Anchored = true
		Part.CanCollide = false
		Part.Transparency = 1
		Part.Size = Vector3.new(1, 1, 1)
		Part.Parent = Folder

		const Attachment1 = InstanceNew("Attachment")
		Attachment1.Parent = Part

		const function getBreakcarsTarget()
			const cf = NAmanage.GetMouseWorldCFrame(Mouse, { Player and Player.Character, Folder }, 2048)
			if cf then
				return cf + Vector3.new(0, 5, 0)
			end
			return CFrame.new(Part.Position)
		end

		local UpdatedPosition = getBreakcarsTarget()

		SpawnCall(function()
			while NAStuff._breakcarsEnabled and Wait() do
				for _, player in __lt.cm("Players", "GetPlayers") do
					if player ~= Player then
						pcall(function() player.MaximumSimulationRadius = 0 end)
						pcall(function() if opt and opt.hiddenprop then opt.hiddenprop(player, "SimulationRadius", 0) end end)
					end
				end
				pcall(function() Player.MaximumSimulationRadius = math.pow(math.huge, math.huge) end)
				pcall(function() if setsimulationradius then setsimulationradius(math.huge) end end)
			end
		end)

		const function applyForceToPart(part)
			if not part:IsA("BasePart") or part.Anchored then return end
			if part.Name == "Handle" then return end
			const parent = part.Parent
			if getPlrHum(parent) or getHead(parent) then return end

			Mouse.TargetFilter = part

			for _, v in part:GetChildren() do
				if v:IsA("BodyAngularVelocity") or v:IsA("BodyForce") or v:IsA("BodyGyro")
					or v:IsA("BodyPosition") or v:IsA("BodyThrust") or v:IsA("BodyVelocity")
					or v:IsA("RocketPropulsion") or v:IsA("Torque") or v:IsA("AlignPosition")
					or v:IsA("Attachment") then
					v:Destroy()
				end
			end

			part.CanCollide = false

			const torque = InstanceNew("Torque")
			torque.Torque = Vector3.new(100000, 100000, 100000)
			torque.Parent = part

			const alignPosition = InstanceNew("AlignPosition")
			alignPosition.MaxForce = math.huge
			alignPosition.MaxVelocity = math.huge
			alignPosition.Responsiveness = 200
			alignPosition.Parent = part

			const attachment2 = InstanceNew("Attachment")
			attachment2.Parent = part

			torque.Attachment0 = attachment2
			alignPosition.Attachment0 = attachment2
			alignPosition.Attachment1 = Attachment1
		end

		for _, descendant in NAmanage.QueryDescendants(Services.Workspace, "BasePart") do
			applyForceToPart(descendant)
		end

		NAlib.connect(CONN_KEY, NAmanage.wsAdd(applyForceToPart))

		NAlib.connect(CONN_KEY, Services.UserInputService.InputBegan:Connect(function(input, isChatting)
			if input.KeyCode == Enum.KeyCode.E and not isChatting then
				UpdatedPosition = getBreakcarsTarget()
			end
		end))

		SpawnCall(function()
			while NAStuff._breakcarsEnabled and Wait() do
				pcall(function()
					Attachment1.WorldCFrame = UpdatedPosition
				end)
			end
			pcall(function()
				if Folder and Folder.Parent then
					Folder:Destroy()
				end
			end)
		end)
	end,
})

NAmanage.NetworkClaimGetState = function()
	local state = NAStuff._networkClaimState
	if type(state) ~= "table" then
		state = {
			enabled = false;
			radius = 200;
			all = false;
			lastScan = 0;
			changedRules = NAmanage.ensureWeakKeyTable(nil);
			previousPhysics = nil;
			radiusCaptured = false;
			previousSimulationRadius = nil;
			previousMaximumSimulationRadius = nil;
		}
		NAStuff._networkClaimState = state
	end
	state.changedRules = NAmanage.ensureWeakKeyTable(state.changedRules)
	return state
end

NAmanage.NetworkClaimGetHidden = function(inst, property)
	if type(gethiddenproperty) == "function" then
		local ok, value = pcall(gethiddenproperty, inst, property)
		if ok then
			return true, value
		end
	end
	local ok, value = pcall(function()
		return inst[property]
	end)
	return ok, value
end

NAmanage.NetworkClaimApplyRadius = function(state)
	if not state.radiusCaptured then
		state.radiusCaptured = true
		local okSim, simRadius = NAmanage.NetworkClaimGetHidden(LocalPlayer, "SimulationRadius")
		if okSim then
			state.previousSimulationRadius = simRadius
		end
		pcall(function()
			state.previousMaximumSimulationRadius = LocalPlayer.MaximumSimulationRadius
		end)
	end

	local radius = state.all and math.huge or math.max(25, tonumber(state.radius) or 200)
	pcall(function()
		opt.hiddenprop(LocalPlayer, "SimulationRadius", radius)
	end)
	pcall(function()
		LocalPlayer.MaximumSimulationRadius = radius
	end)
	if type(setsimulationradius) == "function" then
		pcall(setsimulationradius, radius)
	end
end

NAmanage.NetworkClaimRestoreRadius = function(state)
	if not state.radiusCaptured then
		return
	end
	state.radiusCaptured = false
	if state.previousSimulationRadius ~= nil then
		pcall(function()
			opt.hiddenprop(LocalPlayer, "SimulationRadius", state.previousSimulationRadius)
		end)
	end
	if state.previousMaximumSimulationRadius ~= nil then
		pcall(function()
			LocalPlayer.MaximumSimulationRadius = state.previousMaximumSimulationRadius
		end)
	end
	state.previousSimulationRadius = nil
	state.previousMaximumSimulationRadius = nil
end

NAmanage.NetworkClaimSetPhysics = function(state)
	if state.previousPhysics ~= nil then
		return
	end
	local backup = {}
	local okSettings, physics = pcall(function()
		return settings().Physics
	end)
	if not okSettings or not physics then
		state.previousPhysics = backup
		return
	end
	local okSleep, oldSleep = pcall(function()
		return physics.AllowSleep
	end)
	if okSleep then
		backup.allowSleep = oldSleep
		pcall(function()
			physics.AllowSleep = false
		end)
	end
	local okThrottle, oldThrottle = pcall(function()
		return physics.PhysicsEnvironmentalThrottle
	end)
	if okThrottle then
		backup.throttle = oldThrottle
		pcall(function()
			physics.PhysicsEnvironmentalThrottle = Enum.EnviromentalPhysicsThrottle.Disabled
		end)
	end
	state.previousPhysics = backup
end

NAmanage.NetworkClaimRestorePhysics = function(state)
	local backup = state.previousPhysics
	state.previousPhysics = nil
	if type(backup) ~= "table" then
		return
	end
	local okSettings, physics = pcall(function()
		return settings().Physics
	end)
	if not okSettings or not physics then
		return
	end
	if backup.allowSleep ~= nil then
		pcall(function()
			physics.AllowSleep = backup.allowSleep
		end)
	end
	if backup.throttle ~= nil then
		pcall(function()
			physics.PhysicsEnvironmentalThrottle = backup.throttle
		end)
	end
end

NAmanage.NetworkClaimScan = function(notify)
	local state = NAmanage.NetworkClaimGetState()
	NAmanage.NetworkClaimApplyRadius(state)

	local currentCharacter = getChar()
	local candidates = {}
	if state.all == true then
		candidates = NAmanage.QueryDescendants(Services.Workspace, "BasePart")
	else
		local characterRoot = currentCharacter and getRoot(currentCharacter)
		if not characterRoot then
			if notify then
				DoNotif("Network claim: character root unavailable", 2)
			end
			return 0, 0, 0
		end
		local overlap = OverlapParams.new()
		overlap.FilterType = Enum.RaycastFilterType.Exclude
		overlap.FilterDescendantsInstances = currentCharacter and { currentCharacter } or {}
		overlap.MaxParts = 1000
		local ok, parts = pcall(function()
			return Services.Workspace:GetPartBoundsInRadius(characterRoot.Position, tonumber(state.radius) or 200, overlap)
		end)
		if ok and type(parts) == "table" then
			candidates = parts
		end
	end

	local seen = NAmanage.ensureWeakKeyTable(nil)
	local processed = 0
	local changed = 0
	local owned = 0
	for _, part in candidates do
		if typeof(part) == "Instance" and part:IsA("BasePart") and not part.Anchored then
			local assembly = part.AssemblyRootPart or part
			if assembly and not assembly.Anchored and not seen[assembly] and (not currentCharacter or not assembly:IsDescendantOf(currentCharacter)) then
				seen[assembly] = true
				processed += 1

				local readable, rule = NAmanage.NetworkClaimGetHidden(assembly, "NetworkOwnershipRule")
				if readable and rule ~= Enum.NetworkOwnership.Automatic then
					if state.changedRules[assembly] == nil then
						state.changedRules[assembly] = rule
					end
					pcall(opt.hiddenprop, assembly, "NetworkOwnershipRule", Enum.NetworkOwnership.Automatic)
					local okAfter, afterRule = NAmanage.NetworkClaimGetHidden(assembly, "NetworkOwnershipRule")
					if okAfter and afterRule == Enum.NetworkOwnership.Automatic then
						changed += 1
					end
				elseif not readable then
					pcall(opt.hiddenprop, assembly, "NetworkOwnershipRule", Enum.NetworkOwnership.Automatic)
				end

				pcall(opt.hiddenprop, assembly, "NetworkIsSleeping", false)

				if type(isnetworkowner) == "function" then
					local okOwner, result = pcall(isnetworkowner, assembly)
					if okOwner and result == true then
						owned += 1
					end
				end
			end
		end
	end

	if notify then
		local scope = state.all and "all Workspace parts" or (tostring(state.radius).." studs")
		local ownerText = type(isnetworkowner) == "function" and (", owned "..tostring(owned)) or ""
		DoNotif("Network claim active ("..scope.."): scanned "..tostring(processed)..", changed "..tostring(changed)..ownerText, 4)
	end
	return processed, changed, owned
end

NAmanage.NetworkClaimStart = function(value)
	local state = NAmanage.NetworkClaimGetState()
	local text = tostring(value or ""):lower()
	if text == "all" then
		state.all = true
	else
		state.all = false
		state.radius = math.clamp(tonumber(value) or tonumber(state.radius) or 200, 25, 2048)
	end
	state.enabled = true
	state.lastScan = 0
	NAmanage.NetworkClaimSetPhysics(state)
	NAmanage.NetworkClaimScan(true)
	NAlib.reconnect("network_claim_loop", Services.RunService.Heartbeat:Connect(function()
		if not state.enabled then
			return
		end
		local now = os.clock()
		if now - (tonumber(state.lastScan) or 0) < 0.35 then
			return
		end
		state.lastScan = now
		NAmanage.NetworkClaimScan(false)
	end))
end

NAmanage.NetworkClaimStop = function(notify)
	local state = NAmanage.NetworkClaimGetState()
	local wasEnabled = state.enabled == true
	state.enabled = false
	NAlib.disconnect("network_claim_loop")
	for part, rule in state.changedRules do
		if typeof(part) == "Instance" and part.Parent then
			pcall(opt.hiddenprop, part, "NetworkOwnershipRule", rule)
		end
	end
	state.changedRules = NAmanage.ensureWeakKeyTable(nil)
	NAmanage.NetworkClaimRestoreRadius(state)
	NAmanage.NetworkClaimRestorePhysics(state)
	if notify ~= false then
		DoNotif(wasEnabled and "Network claim disabled and reversible changes restored" or "Network claim is already disabled", 3)
	end
end

NAmanage.RegisterUnloadCleanup("network_claim_restore", function()
	NAmanage.NetworkClaimStop(false)
end, 115)

cmd.register({
	name = "netclaim",
	aliases = { "claimnetwork", "networkclaim" },
	description = "Try to acquire network ownership using SimulationRadius, automatic ownership, and awake physics without moving your character",
	usage = "netclaim [radius|all] (claimnetwork, networkclaim)",
	requiresArguments = true,
	callback = function(...)
		NAmanage.NetworkClaimStart(...)
	end,
})

cmd.register({
	name = "unnetclaim",
	aliases = { "unclaimnetwork", "unnetworkclaim" },
	description = "Stop network ownership attempts and restore changed ownership rules, radius, and physics settings",
	usage = "unnetclaim (unclaimnetwork, unnetworkclaim)",
	callback = function()
		NAmanage.NetworkClaimStop(true)
	end,
})

cmd.register({
	name = "setsimradius",
	aliases = { "ssr", "simrad" },
	description = "Set sim radius using available methods. Usage: setsimradius <radius>",
	usage = "setsimradius <number>",
	requiresArguments = true,
	callback = function(...)
		const r = tonumber(...)
		if not r then
			return DoNotif("Invalid input. Usage: setsimradius <number>")
		end

		local ok = false

		if setsimulationradius then
			NACaller(function()
				setsimulationradius(r)
				ok = true
				DebugNotif("SimRadius set with setsimulationradius: "..r)
			end)
		end

		if not ok and opt.hiddenprop then
			if NACaller(function()
					opt.hiddenprop(LocalPlayer, "SimulationRadius", r)
				end) then
				ok = true
				DebugNotif("SimRadius set with sethiddenproperty: "..r)
			end
		end

		if not ok then
			if NACaller(function()
					LocalPlayer.SimulationRadius = r
				end) then
				ok = true
				DebugNotif("SimRadius set directly: "..r)
			end
		end

		if not ok then
			DebugNotif("No supported method to set sim radius.")
		end
	end,
})

NAmanage.SetJumpInput = function(mode, enabled)
	const modes = NAStuff.JumpInputModes or {}
	NAStuff.JumpInputModes = modes
	modes[mode] = enabled == true
	for _, key in { "flyjump", "infjump_jump", "infjump_char", "NAJumpInput", "NAJumpButtons", "NAJumpHold", "NAJumpGui" } do
		NAlib.disconnect(key)
	end
	if not modes.fly and not modes.inf then return end

	const uis = Services.UserInputService
	const run = Services.RunService
	const token = NAmanage._runToken
	local last = -math.huge
	local native = -math.huge
	local fallback = -math.huge
	local held, button, pending
	const binds = {}

	const function active()
		return NAmanage.IsActiveRun(token) and not NAStuff._unloading
	end

	const function launch(now, isFallback)
		if not active() then return end
		if now - last < (modes.fly and 0.03 or 0.25) then return end
		const hum = getHum()
		if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then return end
		last = now
		if isFallback then fallback = now end
		NAmanage.LaunchHumanoid(hum)
	end

	NAlib.connect("NAJumpInput", uis.JumpRequest:Connect(function()
		const now = os.clock()
		native = now
		pending = nil
		if now - fallback >= 0.08 then launch(now, false) end
	end))

	if not uis.TouchEnabled then return end

	const function visible(btn)
		local obj = btn
		while obj and obj ~= plr do
			if obj:IsA("GuiObject") and not obj.Visible then return false end
			if obj:IsA("LayerCollector") and not obj.Enabled then return false end
			obj = obj.Parent
		end
		return obj == plr
	end

	const function stopHold()
		held, button, pending = nil, nil, nil
		NAlib.disconnect("NAJumpHold")
	end

	const function startHold()
		if NAlib.isConnected("NAJumpHold") then return end
		NAlib.connect("NAJumpHold", run.Heartbeat:Connect(function()
			if not active() or not button or not visible(button) then
				stopHold()
				return
			end
			const now = os.clock()
			if pending and now >= pending then
				pending = nil
				if now - native >= 0.08 then launch(now, true) end
			end
			if held and held.UserInputState == Enum.UserInputState.End then held = nil end
			if held and held.UserInputState == Enum.UserInputState.Cancel then held = nil end
			if held and not pending and now - native >= 0.08 then
				launch(now, true)
			elseif not held and not pending then
				stopHold()
			end
		end))
	end

	const function bind(btn)
		if btn.Name ~= "JumpButton" or not btn:IsA("GuiButton") or binds[btn] then return end
		binds[btn] = NAlib.connect("NAJumpButtons", btn.InputBegan:Connect(function(input)
			if not active() or input.UserInputType ~= Enum.UserInputType.Touch or not visible(btn) then return end
			if held or pending then return end
			held, button = input, btn
			const now = os.clock()
			pending = now - native >= 0.08 and now + 0.08 or nil
			startHold()
		end))
	end

	NAlib.connect("NAJumpInput", uis.InputEnded:Connect(function(input)
		if input == held then
			held = nil
			if not pending then stopHold() end
		end
	end))

	const function clearButtons()
		stopHold()
		NAlib.disconnect("NAJumpButtons")
		NAlib.disconnect("NAJumpGui")
		table.clear(binds)
	end

	const function watchGui(gui)
		clearButtons()
		if not gui then return end
		NAlib.connect("NAJumpGui", gui.DescendantAdded:Connect(bind))
		NAlib.connect("NAJumpGui", gui.DescendantRemoving:Connect(function(obj)
			const conn = binds[obj]
			if conn then
				conn:Disconnect()
				binds[obj] = nil
				if obj == button then stopHold() end
			end
		end))
		const first = gui:FindFirstChild("JumpButton", true)
		if first then bind(first) end
		for _, obj in gui:GetDescendants() do
			bind(obj)
		end
	end

	NAlib.connect("NAJumpInput", plr.ChildAdded:Connect(function(obj)
		if obj:IsA("PlayerGui") then watchGui(obj) end
	end))
	NAlib.connect("NAJumpInput", plr.ChildRemoved:Connect(function(obj)
		if obj:IsA("PlayerGui") then watchGui(plr:FindFirstChildOfClass("PlayerGui")) end
	end))
	watchGui(plr:FindFirstChildOfClass("PlayerGui"))
end

cmd.register({
	name = "infjump",
	aliases = { "infinitejump" },
	description = "Enables infinite jumping",
	usage = "infjump (infinitejump)",
	callback = function()
		Wait()
		DebugNotif("Infinite Jump Enabled", 2)
		NAmanage.SetJumpInput("inf", true)
	end,
})

cmd.register({
	name = "uninfjump",
	aliases = { "uninfinitejump" },
	description = "Disables infinite jumping",
	usage = "uninfjump (uninfinitejump)",
	callback = function()
		Wait()
		DebugNotif("Infinite Jump Disabled", 2)
		NAmanage.SetJumpInput("inf", false)
	end,
})

cmd.register({
	name = "flyjump",
	description = "Allows you to hold jump to fly up",
	callback = function()
		Wait()
		DebugNotif("FlyJump Enabled", 3)
		NAmanage.SetJumpInput("fly", true)
	end,
})

cmd.register({
	name = "unflyjump",
	aliases = { "noflyjump" },
	description = "Disables flyjump",
	usage = "unflyjump (noflyjump)",
	callback = function()
		Wait()
		DebugNotif("FlyJump Disabled", 3)
		NAmanage.SetJumpInput("fly", false)
	end,
})

cmd.register({
	name = "xray",
	aliases = { "xrayon" },
	description = "Enables X-ray vision to see through walls",
	usage = "xray (xrayon)",
	callback = function()
		Wait()
		DebugNotif("X-ray enabled")
		originalIO.togXray(true)
	end,
})

cmd.register({
	name = "unxray",
	aliases = { "xrayoff" },
	description = "Disables X-ray vision",
	usage = "unxray (xrayoff)",
	callback = function()
		Wait()
		DebugNotif("X-ray disabled")
		originalIO.togXray(false)
	end,
})

NAmanage.Echolocation = NAmanage.Echolocation or {}

do
	const echo = NAmanage.Echolocation
	const ws = Services.Workspace
	const lighting = Services.Lighting
	const run = Services.RunService
	const gold = math.pi * (3 - math.sqrt(5))
	const blue = Color3.fromRGB(105, 204, 255)
	const white = Color3.fromRGB(205, 239, 255)
	const teal = Color3.fromRGB(94, 255, 215)
	const state = {
		enabled = false,
		token = 0,
		config = {range = 82, waveSpeed = 88, revealTime = 2.6, maxPulses = 4, maxPoints = 480, rayBudget = 56, audioBudget = 18, stepInterval = 0.48},
	}
	NAStuff.EcholocationState = state
	echo.GetState = function() return state end

	const function safeGet(obj, key)
		local ok, value = pcall(function() return obj[key] end)
		if ok then return value end
	end

	const function setProp(obj, key, value)
		pcall(function()
			if obj[key] ~= value then obj[key] = value end
		end)
	end

	const function darkness()
		for key, value in state.dark do setProp(lighting, key, value) end
	end

	const function captureLighting()
		if type(NAmanage._ensureL) == "function" then
			const st = NAmanage._ensureL()
			for _, name in {"disableTimeLoops", "disableFB", "disableNB", "disableShader", "disableNM", "disableNF"} do
				if type(st[name]) == "function" then pcall(st[name], true) end
			end
		end
		state.dark = {
			Brightness = 0, Ambient = Color3.new(), OutdoorAmbient = Color3.new(),
			ColorShift_Top = Color3.new(), ColorShift_Bottom = Color3.new(),
			EnvironmentDiffuseScale = 0, EnvironmentSpecularScale = 0,
			ExposureCompensation = -2, ClockTime = 0, GlobalShadows = false,
			FogColor = Color3.new(), FogStart = 28, FogEnd = 165,
		}
		state.backup = {}
		for key in state.dark do state.backup[key] = safeGet(lighting, key) end
		darkness()
	end

	const function makeAnchor()
		const part = Instance.new("Part")
		part.Name = "EchoOrigin"
		part.Size = Vector3.new(0.1, 0.1, 0.1)
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Transparency = 1
		part.Parent = state.visualRoot
		return part
	end

	const function releasePoint(slot)
		slot.obj.Visible = false
		slot.obj.Adornee = nil
		slot.active = false
		slot.part = nil
	end

	const function traceOutline(part, pulse, now)
		if part == ws.Terrain then return end
		const size = part.Size
		if math.max(size.X, size.Y, size.Z) > 24 or size.Magnitude < 0.7 then return end
		local slot = state.outlineMap[part]
		if not slot then
			if now < state.outlineAt then return end
			state.outlineAt = now + 0.04
			const index = state.outlineHead
			state.outlineHead = index % state.outlineCap + 1
			slot = state.outlines[index]
			if not slot then
				const obj = Instance.new("Highlight")
				obj.Name = "EchoContour"
				obj.DepthMode = Enum.HighlightDepthMode.Occluded
				obj.Enabled = false
				obj.Parent = state.visualRoot
				slot = {obj = obj}
				state.outlines[index] = slot
			end
			if slot.part then state.outlineMap[slot.part] = nil end
			slot.part = part
			state.outlineMap[part] = slot
			slot.obj.Adornee = part
		end
		slot.start = now
		slot.fade = -1
		slot.obj.FillColor = pulse.color
		slot.obj.OutlineColor = white:Lerp(pulse.color, 0.4)
		slot.obj.FillTransparency = 0.88
		slot.obj.OutlineTransparency = 0.12
		slot.obj.Enabled = true
	end

	const function point(hit, pulse, now)
		const part = hit.part
		if not part.Parent then return true end
		const pool = state.points
		local slot = pool[state.pointHead]
		if not slot then
			if state.allocLeft <= 0 then return false end
			state.allocLeft -= 1
			const obj = Instance.new("BoxHandleAdornment")
			obj.Name = "EchoReturn"
			obj.AlwaysOnTop = false
			obj.Visible = false
			obj.Parent = state.visualRoot
			slot = {obj = obj}
			pool[state.pointHead] = slot
		end
		state.pointHead = state.pointHead % state.pointCap + 1
		const obj = slot.obj
		const size = math.clamp(0.48 + hit.dist * 0.022, 0.5, 2.2) * (pulse.kind == "sound" and (0.65 + pulse.power * 0.65) or 1)
		obj.Adornee = hit.anchor
		obj.CFrame = hit.cf
		obj.Size = Vector3.new(size * 1.35, size, 0.075)
		obj.Color3 = pulse.color:Lerp(white, math.clamp(1 - hit.dist / pulse.range, 0, 0.65))
		obj.Transparency = pulse.kind == "sound" and (0.27 * (1 - pulse.power)) or 0.015
		slot.baseAlpha = obj.Transparency
		obj.Visible = true
		slot.part, slot.active, slot.start = part, true, now
		slot.life = state.config.revealTime * (pulse.kind == "sound" and (0.45 + pulse.power * 0.85) or 1)
		slot.fade = -1
		traceOutline(part, pulse, now)
		state.stats.hits += 1
		return true
	end

	const function getRing(index)
		local slot = state.rings[index]
		if slot then return slot end
		const anchor = makeAnchor()
		const ring = Instance.new("CylinderHandleAdornment")
		ring.Name = "EchoWave"
		ring.Adornee = anchor
		ring.AlwaysOnTop = false
		ring.Visible = false
		ring.Height = 0.12
		ring.Angle = 360
		ring.CFrame = CFrame.Angles(math.pi * 0.5, 0, 0)
		ring.Parent = state.visualRoot
		const tail = ring:Clone()
		tail.Name = "EchoWaveTail"
		tail.Height = 0.065
		tail.Parent = state.visualRoot
		slot = {anchor = anchor, obj = ring, tail = tail}
		state.rings[index] = slot
		return slot
	end

	const function endPulse(index)
		const pulse = state.pulses[index]
		if not pulse then return end
		if pulse.tween then
			pulse.tween:Cancel()
			pulse.tween:Destroy()
		end
		if pulse.tailTween then
			pulse.tailTween:Cancel()
			pulse.tailTween:Destroy()
		end
		pulse.ring.obj.Visible = false
		pulse.ring.tail.Visible = false
		state.pulses[index] = nil
		state.count -= 1
	end

	const function character()
		const player = Services.Players.LocalPlayer
		const char = player and player.Character
		if char ~= state.character then
			state.character, state.hum, state.root, state.ground = char, nil, nil, nil
			state.self.Adornee = char
			state.self.Enabled = char ~= nil
			state.stepAt = 0
			state.params.FilterDescendantsInstances = char and {state.visualRoot, char} or {state.visualRoot}
		end
		if not char or not char.Parent then return end
		if not state.hum or not state.hum.Parent then state.hum = char:FindFirstChildOfClass("Humanoid") end
		if not state.root or not state.root.Parent then
			state.root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart or getRoot(char)
		end
		if state.root and state.root:IsA("BasePart") then return state.root, state.hum end
	end

	echo.Emit = function(origin, radius, strength, source, kind)
		if not state.enabled or typeof(origin) ~= "Vector3" then return false end
		kind = kind or (strength and strength >= 1.4 and "manual" or "step")
		const power = math.clamp(tonumber(strength) or 1, 0.05, 1)
		const rank = kind == "manual" and 4 or kind == "sound" and (1.5 + power) or kind == "idle" and 0 or 2
		const now = os.clock()
		if kind ~= "idle" then state.lastActive = now end
		const cooldowns = kind == "sound" and state.soundCooldowns or state.cooldowns
		if source and now - (cooldowns[source] or -math.huge) < (kind == "sound" and 0.12 or 0.2) then return false end
		local index, oldest
		for i = 1, state.config.maxPulses do
			const p = state.pulses[i]
			if not p then index = i; break end
			if p.rank < rank or (p.rank == rank and (kind ~= "sound" or now - p.start > 0.25)) then
				if not oldest or p.rank < oldest.rank or (p.rank == oldest.rank and p.start < oldest.start) then index, oldest = i, p end
			end
		end
		if not index then return false end
		if state.pulses[index] then endPulse(index) end
		if source then cooldowns[source] = now end
		radius = math.clamp(tonumber(radius) or state.config.range, 8, 140)
		const ring = getRing(index)
		const color = kind == "manual" and white or kind == "sound" and teal:Lerp(white, power * 0.65) or blue
		const groundHit = ws:Raycast(origin + Vector3.new(0, 0.3, 0), Vector3.new(0, -16, 0), state.params)
		const ringPos = groundHit and groundHit.Position + groundHit.Normal * 0.23 or origin
		local ringCF = CFrame.new(ringPos)
		if groundHit then
			const n = groundHit.Normal
			const ref = math.abs(n.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
			const right = ref:Cross(n).Unit
			ringCF = CFrame.fromMatrix(ringPos, right, n, right:Cross(n))
		end
		ring.anchor.CFrame = ringCF
		ring.obj.Color3 = color
		ring.obj.InnerRadius = 0
		ring.obj.Radius = 0.5
		ring.obj.Transparency = kind == "sound" and (0.32 * (1 - power)) or 0.025
		ring.obj.Visible = true
		ring.tail.Color3 = color
		ring.tail.InnerRadius = 0
		ring.tail.Radius = 0.4
		ring.tail.Transparency = kind == "sound" and (0.72 - power * 0.35) or 0.55
		ring.tail.Visible = true
		const samples = kind == "manual" and 360 or kind == "idle" and 80 or kind == "sound" and math.floor(100 + 180 * power) or 180
		const dur = radius / state.config.waveSpeed
		const tween = Services.TweenService:Create(ring.obj, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
			Radius = radius, InnerRadius = math.max(0, radius - math.clamp(radius * 0.026, 0.65, 2.2)), Transparency = 0.72,
		})
		const tailRadius = radius * 0.87
		const tailTween = Services.TweenService:Create(ring.tail, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
			Radius = tailRadius, InnerRadius = math.max(0, tailRadius - 2.5), Transparency = 0.94,
		})
		tween:Play()
		tailTween:Play()
		state.pulses[index] = {
			origin = origin, range = radius, start = now, duration = dur, tween = tween, tailTween = tailTween,
			ground = groundHit and groundHit.Position.Y or nil,
			samples = math.floor(samples * state.quality), cursor = 0, hits = {}, ring = ring,
			kind = kind, rank = rank, color = color, phase = now * 2.4, power = power, source = source,
		}
		state.count += 1
		state.stats.pulses += 1
		return true
	end


	const function cast(pulse)
		const i = pulse.cursor
		pulse.cursor = i + 1
		const k = i * 73 % pulse.samples
		const v = 2 * (k + 0.5) / pulse.samples - 1
		const y = math.sign(v) * v * v
		const az = k * gold + pulse.phase
		const flat = math.sqrt(math.max(0, 1 - y * y))
		local dir = Vector3.new(math.cos(az) * flat, y, math.sin(az) * flat)
		if pulse.ground and i % 3 == 0 then
			const r = pulse.range * (0.12 + 0.83 * math.sqrt((k + 0.5) / pulse.samples))
			const down = pulse.origin.Y - pulse.ground + 0.18
			if down > 0 then dir = Vector3.new(math.cos(az) * r, -down, math.sin(az) * r).Unit end
		end
		const hit = ws:Raycast(pulse.origin, dir * pulse.range, state.params)
		state.stats.rays += 1
		if hit and hit.Instance:IsA("BasePart") then
			const part = hit.Instance
			const n = hit.Normal
			const up = math.abs(n.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
			const right = up:Cross(n).Unit
			const anchor = part == ws.Terrain and state.anchor or part
			const cf = CFrame.fromMatrix(hit.Position + n * 0.095, right, n:Cross(right), n)
			pulse.hits[#pulse.hits + 1] = {
				part = part, anchor = anchor, cf = anchor.CFrame:ToObjectSpace(cf),
				dist = hit.Distance, at = pulse.start + hit.Distance / state.config.waveSpeed,
			}
		end
	end

	const function updatePulses(now)
		local budget = state.rayBudget
		const deadline = os.clock() + 0.0015
		local used = 0
		while budget > 0 and state.count > 0 do
			local worked = false
			for _ = 1, state.config.maxPulses do
				const i = state.castHead
				state.castHead = i % state.config.maxPulses + 1
				const p = state.pulses[i]
				if p and p.cursor < p.samples then
					cast(p)
					budget -= 1
					used += 1
					worked = true
					break
				end
			end
			if not worked or (used % 8 == 0 and os.clock() >= deadline) then break end
		end
		state.allocLeft = state.mobile and 6 or 12
		local revealBudget = state.mobile and 24 or 40
		for i = 1, state.config.maxPulses do
			const p = state.pulses[i]
			if not p then continue end
			const t = math.clamp((now - p.start) / p.duration, 0, 1)
			local j = 1
			while j <= #p.hits and revealBudget > 0 do
				const hit = p.hits[j]
				if hit.at <= now then
					if not point(hit, p, now) then break end
					p.hits[j] = p.hits[#p.hits]
					p.hits[#p.hits] = nil
					revealBudget -= 1
				else
					j += 1
				end
			end
			if (t >= 1 and p.cursor >= p.samples and #p.hits == 0) or now - p.start > p.duration + 1.5 then
				endPulse(i)
			end
		end
	end

	const function fade(now)
		for _, slot in state.points do
			if not slot.active then continue end
			const age = (now - slot.start) / slot.life
			if age >= 1 or not slot.part.Parent then
				releasePoint(slot)
			else
				const level = math.floor(math.max(0, (age - 0.32) / 0.68) * 16)
				if level ~= slot.fade then
					slot.fade = level
					slot.obj.Transparency = slot.baseAlpha + (1 - slot.baseAlpha) * level / 17
				end
			end
		end
		for _, slot in state.outlines do
			if not slot.part then continue end
			const age = (now - slot.start) / 1.65
			if age >= 1 or not slot.part.Parent then
				state.outlineMap[slot.part] = nil
				slot.part = nil
				slot.obj.Enabled = false
				slot.obj.Adornee = nil
			else
				const level = math.floor(math.max(0, (age - 0.22) / 0.78) * 12)
				if level ~= slot.fade then
					slot.fade = level
					slot.obj.OutlineTransparency = 0.12 + level * (0.88 / 12)
					slot.obj.FillTransparency = 0.88 + level * 0.01
				end
			end
		end
	end

	const function originOf(inst)
		if inst.ClassName == "AudioEmitter" then
			const posInst = safeGet(inst, "PositionInstance")
			if typeof(posInst) == "Instance" then
				if posInst:IsA("Attachment") then return posInst.WorldPosition, posInst.Parent end
				if posInst:IsA("BasePart") then return posInst.Position, posInst end
			end
		end
		local obj = inst.Parent
		while obj and obj ~= ws do
			if obj:IsA("Attachment") then return obj.WorldPosition, obj.Parent end
			if obj:IsA("BasePart") then return obj.Position, obj end
			if obj:IsA("Model") then
				const root = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart")
				if root and root:IsA("BasePart") then return root.Position, root end
			end
			obj = obj.Parent
		end
	end

	const function audioPlayers(emitter)
		const out, seen, queue = {}, {}, {emitter}
		local head = 1
		while head <= #queue and head <= 24 do
			const node = queue[head]
			head += 1
			if seen[node] then continue end
			seen[node] = true
			if node.ClassName == "AudioPlayer" then
				out[#out + 1] = node
			else
				local ok, wires = pcall(function() return node:GetConnectedWires("Input") end)
				if ok and type(wires) == "table" then
					for _, wire in wires do
						const src = safeGet(wire, "SourceInstance")
						if src and not seen[src] and #queue < 24 then queue[#queue + 1] = src end
					end
				end
			end
		end
		return out
	end

	const function queueSound(rec)
		const now = os.clock()
		if not state.enabled or now - (rec.eventAt or -math.huge) < 0.045 then return end
		rec.eventAt = now
		rec.nextAt = 0
		if not state.pending[rec] and state.pendingCount < 64 then
			state.pending[rec] = now
			state.pendingCount += 1
		end
	end

	const function emitSound(rec, now, force)
		if not state.enabled or not rec.inst.Parent or (not force and now < rec.nextAt) then return false end
		const inst = rec.inst
		if rec.classic and not force and not inst.IsPlaying then return false end
		const origin, source = originOf(inst)
		if not origin then return false end
		const cam = ws.CurrentCamera
		const listener = cam and cam.CFrame.Position or state.root and state.root.Position
		if not listener then return false end
		const dist = (origin - listener).Magnitude
		if dist > 140 then return false end
		local loud, volume, cap, atten = 0, 0, 140, 1
		if rec.classic then
			volume = inst.Volume
			local group = inst.SoundGroup
			for _ = 1, 8 do
				if not group or not group:IsA("SoundGroup") then break end
				volume *= group.Volume
				group = group.Parent
			end
			if volume <= 0.001 then return false end
			loud = inst.PlaybackLoudness
			cap = inst.RollOffMaxDistance
			const minDist = math.max(1, inst.RollOffMinDistance)
			if dist >= cap then return false end
			if dist > minDist then
				const mode = inst.RollOffMode.Name
				const t = math.clamp((dist - minDist) / math.max(1, cap - minDist), 0, 1)
				if mode == "Linear" then atten = 1 - t
				elseif mode == "LinearSquare" then atten = (1 - t)^2
				else
					atten = minDist / dist
					if mode == "InverseTapered" then atten *= 1 - t*t end
				end
			end
		else
			if not rec.players or now >= rec.graphAt then
				rec.players = audioPlayers(inst)
				rec.graphAt = now + 1
				local ok, curve = pcall(function() return inst:GetDistanceAttenuation() end)
				rec.curve = ok and curve or nil
			end
			for _, player in rec.players do
				if player.Parent and safeGet(player, "IsPlaying") then
					volume = math.max(volume, tonumber(safeGet(player, "Volume")) or 0)
				end
			end
			if volume <= 0.001 then return false end
			if rec.curve and next(rec.curve) and tostring(safeGet(inst, "DistanceAttenuationMode")) == "Enum.DistanceAttenuationMode.Custom" then
				local lo, hi, lv, hv = -math.huge, math.huge, 1, 1
				for d, v in rec.curve do
					if d <= dist and d > lo then lo, lv = d, v end
					if d >= dist and d < hi then hi, hv = d, v end
				end
				atten = lo == -math.huge and hv or hi == math.huge and lv or lo == hi and lv or lv + (hv - lv) * (dist - lo) / (hi - lo)
			else
				atten = math.min(1, 12 / math.max(12, dist))
			end
		end
		const amp = loud > 0 and math.clamp(loud / 500, 0.04, 1) or 0.32
		const energy = math.clamp(volume * (0.35 + amp * 0.65), 0, 2)
		const power = math.clamp(math.sqrt(energy) * math.sqrt(math.max(0, atten)), 0, 1)
		if power < 0.045 then return false end
		const radius = math.min(cap, 10 + power * 110)
		if radius < 8 then return false end
		const previous = rec.power or 0
		if not force and rec.emittedAt and now - rec.emittedAt < 1.15 and power < previous + 0.16 then return false end
		if echo.Emit(origin, radius, power, source or inst, "sound") then
			rec.nextAt = now + math.clamp(0.68 - power * 0.35, 0.28, 0.68)
			rec.emittedAt, rec.power = now, power
			state.stats.sounds += 1
			return true
		end
		return false
	end

	const function removeAudio(inst)
		const rec = state.audioMap[inst]
		if not rec then return end
		for _, con in rec.conns or {} do con:Disconnect() end
		if state.pending[rec] then state.pending[rec] = nil; state.pendingCount -= 1 end
		const list = state.audio
		const last = list[#list]
		if last ~= rec then
			list[rec.index] = last
			last.index = rec.index
		end
		list[#list] = nil
		state.audioMap[inst] = nil
	end

	const function trackAudio(inst)
		if state.audioMap[inst] or #state.audio >= 2048 then return end
		const classic = inst.ClassName == "Sound"
		if not classic and inst.ClassName ~= "AudioEmitter" then return end
		const rec = {inst = inst, classic = classic, index = #state.audio + 1, nextAt = 0, graphAt = 0}
		state.audio[rec.index] = rec
		state.audioMap[inst] = rec
		if classic then
			const function started()
				if state.enabled and state.audioMap[inst] == rec then queueSound(rec) end
			end
			rec.conns = {
				inst.Played:Connect(started),
				inst.Resumed:Connect(started),
				inst.DidLoop:Connect(started),
				inst:GetPropertyChangedSignal("Playing"):Connect(function()
					if inst.Playing then started() end
				end),
			}
			if inst.IsPlaying then started() end
		end
	end

	const function updateAudio(now)
		local budget = state.mobile and 3 or 6
		for rec, at in state.pending do
			if budget <= 0 then break end
			if now - at < 0.035 then continue end
			if now - at > 0.8 or not rec.inst.Parent or rec.inst.Volume <= 0 then
				state.pending[rec] = nil
				state.pendingCount -= 1
			elseif emitSound(rec, now, true) then
				state.pending[rec] = nil
				state.pendingCount -= 1
			end
			budget -= 1
		end
		const list = state.audio
		for _ = 1, math.min(#list, state.config.audioBudget) do
			if state.audioHead > #list then state.audioHead = 1 end
			const rec = list[state.audioHead]
			if not rec then break end
			if not rec.inst.Parent then
				removeAudio(rec.inst)
			else
				if not state.pending[rec] then emitSound(rec, now, false) end
				state.audioHead += 1
			end
		end
	end


	const function footOrigin(root, hum)
		const depth = math.max(4, (hum and hum.HipHeight or 2) + root.Size.Y * 0.5 + 2)
		const hit = ws:Raycast(root.Position, Vector3.new(0, -depth, 0), state.params)
		return hit and (hit.Position + hit.Normal * 0.4) or root.Position - Vector3.new(0, depth - 2, 0)
	end

	const function updateCharacter(now)
		const root, hum = character()
		if not root or (hum and hum.Health <= 0) then return end
		local ground
		if hum then
			ground = hum.FloorMaterial ~= Enum.Material.Air
		else
			ground = ws:Raycast(root.Position, Vector3.new(0, -math.max(4, root.Size.Y), 0), state.params) ~= nil
		end
		if ground and state.ground == false then
			if now - state.airAt > 0.15 then
				echo.Emit(footOrigin(root, hum), state.config.range * 1.15, 1.25, root, "landing")
				state.stepAt = now
			end
		elseif not ground and state.ground ~= false then
			state.airAt = now
		end
		state.ground = ground
		if not ground then return end
		const vel = root.AssemblyLinearVelocity
		const speed = math.sqrt(vel.X * vel.X + vel.Z * vel.Z)
		if speed < 2 or (hum and hum.MoveDirection.Magnitude < 0.05) then return end
		const interval = math.clamp(state.config.stepInterval * 16 / math.max(speed, 6), 0.28, 0.65)
		if now - state.stepAt >= interval then
			state.stepAt = now
			echo.Emit(footOrigin(root, hum), math.clamp(state.config.range + (speed - 16) * 0.6, 42, 100), 1, root, "step")
		end
	end

	echo.Stop = function(notify)
		if not state.enabled then return false end
		state.enabled = false
		state.token += 1
		for _, con in state.conns do con:Disconnect() end
		for _, rec in state.audio do for _, con in rec.conns or {} do con:Disconnect() end end
		for i = 1, state.config.maxPulses do endPulse(i) end
		for key, value in state.backup do setProp(lighting, key, value) end
		if state.visualRoot then state.visualRoot:Destroy() end
		for _, key in {"conns", "audio", "audioMap", "points", "rings", "pulses", "cooldowns", "soundCooldowns", "pending", "backup", "dark", "outlines", "outlineMap"} do
			table.clear(state[key])
		end
		state.visualRoot, state.params, state.character, state.root, state.hum = nil, nil, nil, nil, nil
		state.anchor, state.self = nil, nil
		state.count = 0
		if notify ~= false then DoNotif("Echolocation disabled and Lighting restored.", 3, "Echolocation") end
		return true
	end

	const function start(notify)
		if state.enabled then return true end
		state.enabled = true
		state.token += 1
		const token = state.token
		state.mobile = IsOnMobile == true
		state.quality = state.mobile and 0.62 or 1
		state.pointCap = state.mobile and 240 or state.config.maxPoints
		state.rayBudget = state.mobile and 28 or state.config.rayBudget
		state.count, state.pointHead, state.castHead, state.audioHead = 0, 1, 1, 1
		state.stepAt, state.airAt, state.soundAt = 0, 0, 0
		state.lastActive, state.idleAt = os.clock(), os.clock()
		state.ground = nil
		state.points, state.rings, state.pulses = {}, {}, {}
		state.outlines, state.outlineMap = {}, {}
		state.outlineHead, state.outlineAt = 1, 0
		state.outlineCap = state.mobile and 6 or 12
		state.audio, state.audioMap, state.conns = {}, {}, {}
		state.backup, state.dark = {}, {}
		state.cooldowns = setmetatable({}, {__mode = "k"})
		state.soundCooldowns = setmetatable({}, {__mode = "k"})
		state.pending, state.pendingCount = {}, 0
		state.stats = {rays = 0, hits = 0, pulses = 0, sounds = 0, maxTick = 0}
		state.visualRoot = Instance.new("Folder")
		state.visualRoot.Name = "NA_Echolocation"
		state.visualRoot.Parent = ws
		state.anchor = makeAnchor()
		state.self = Instance.new("Highlight")
		state.self.Name = "EchoSelf"
		state.self.DepthMode = Enum.HighlightDepthMode.Occluded
		state.self.FillColor = blue
		state.self.OutlineColor = white
		state.self.FillTransparency = 0.96
		state.self.OutlineTransparency = 0.22
		state.self.Enabled = false
		state.self.Parent = state.visualRoot
		state.params = RaycastParams.new()
		state.params.FilterType = Enum.RaycastFilterType.Exclude
		state.params.FilterDescendantsInstances = {state.visualRoot}
		state.params.IgnoreWater = false
		captureLighting()
		const root = character()
		state.conns[1] = ws.DescendantAdded:Connect(function(inst)
			if state.enabled then trackAudio(inst) end
		end)
		state.conns[2] = ws.DescendantRemoving:Connect(function(inst)
			if state.enabled then removeAudio(inst) end
		end)
		Spawn(function()
			local ok, list = pcall(function() return ws:QueryDescendants("Sound, AudioEmitter") end)
			if ok and type(list) == "table" then
				for i, inst in list do
					if not state.enabled or state.token ~= token then return end
					if inst:IsDescendantOf(ws) then trackAudio(inst) end
					if i % 64 == 0 then Wait() end
				end
			else
				const stack = {{items = ws:GetChildren(), index = 1}}
				local count = 0
				while #stack > 0 do
					if not state.enabled or state.token ~= token then return end
					const frame = stack[#stack]
					const inst = frame.items[frame.index]
					if not inst then
						stack[#stack] = nil
					else
						frame.index += 1
						if inst.Parent then
							trackAudio(inst)
							const children = inst:GetChildren()
							if #children > 0 then stack[#stack + 1] = {items = children, index = 1} end
						end
						count += 1
						if count % 128 == 0 then Wait() end
					end
				end
			end
		end)
		local nextTick, nextFade, nextAudio, nextDark = 0, 0, 0, 0
		state.conns[3] = run.Heartbeat:Connect(function()
			const now = os.clock()
			if not state.enabled or now < nextTick then return end
			if not state.visualRoot or not state.visualRoot.Parent then echo.Stop(false); return end
			nextTick = now + 1 / 30
			const t = os.clock()
			updateCharacter(now)
			if state.root and state.root.Parent and state.count == 0 and now - state.lastActive > 2.8 and now - state.idleAt > 3.2 then
				state.idleAt = now
				echo.Emit(state.root.Position, 30, 0.65, nil, "idle")
			end
			updatePulses(now)
			if now >= nextFade then nextFade = now + 1 / 15; fade(now) end
			if now >= nextAudio then nextAudio = now + 0.07; updateAudio(now) end
			if now >= nextDark then nextDark = now + 0.6; darkness() end
			state.stats.maxTick = math.max(state.stats.maxTick, os.clock() - t)
		end)
		if root then echo.Emit(root.Position, state.config.range, 1.5, nil, "manual") end
		if notify ~= false then DoNotif("Echolocation enabled. Movement, landings and spatial sounds emit pulses.", 3, "Echolocation") end
		return true
	end

	echo.Start = function(notify)
		local ok, result = pcall(start, notify)
		if not ok then
			pcall(echo.Stop, false)
			error(result, 0)
		end
		return result
	end
end


NAmanage.RegisterUnloadCleanup("echolocation_restore", function()
	NAmanage.Echolocation.Stop(false)
end, 120)

cmd.register({
	name = "echolocation",
	aliases = { "echo", "echolocate" },
	description = "Reveals surfaces with expanding echolocation pulses from movement, landings and spatial sounds",
	usage = "echolocation (echo, echolocate)",
	callback = function()
		NAmanage.Echolocation.Start(true)
	end,
})

cmd.register({
	name = "unecholocation",
	aliases = { "unecho", "noecho" },
	description = "Disable echolocation and restore Lighting",
	usage = "unecholocation (unecho, noecho)",
	callback = function()
		NAmanage.Echolocation.Stop(true)
	end,
})

cmd.register({
	name = "echoping",
	aliases = { "eping", "sonarping" },
	description = "Emit a strong manual echolocation ping",
	usage = "echoping (eping, sonarping)",
	callback = function()
		local state = NAmanage.Echolocation.GetState()
		if not state.enabled then
			DoNotif("Enable echolocation first", 2, "Echolocation")
			return
		end
		local character = Services.Players and Services.Players.LocalPlayer and Services.Players.LocalPlayer.Character or nil
		local root = character and getRoot(character) or nil
		if not root then
			DoNotif("Character root unavailable", 2, "Echolocation")
			return
		end
		NAmanage.Echolocation.Emit(root.Position, math.min(140, (tonumber(state.config.range) or 74) * 1.45), 1.5)
	end,
})

NAmanage._ensureL=function()
	const st = _na_env._LState or {}
	_na_env._LState = st
	st.safeGet = st.safeGet or function(inst, prop) local ok,v=pcall(function() return inst[prop] end) if ok then return v end end
	st.safeSet = st.safeSet or function(inst, prop, v) return NAlib.setProperty(inst, prop, v) end
	if not st._utils then
		st._utils = true
		st.hook = function(name, fn) if not NAlib.isConnected(name) then NAlib.connect(name, fn()) end end
		st.disableTimeLoops = function()
			NAlib.disconnect("time_day")
			NAlib.disconnect("time_night")
		end
		st.disableShader = function()
			const sh = st.shader
			if not sh or not sh.enabled then return end
			sh.enabled = false
			if sh.restore then pcall(sh.restore) end
		end
		st.disableNF = function(force)
			const nf = st.nf
			if not nf or (not force and nf.sticky) then return end
			if type(nf.stop) == "function" then nf.stop() end
		end
		st.disableFB = function()
			if st.fb and st.fb.enabled then
				if st.restoreFB then st.restoreFB() end
				st.fb.enabled = false
				_na_env.FullBrightEnabled = false
			end
		end
		st.disableNB = function()
			if st.nb and st.nb.enabled then
				if st.restoreNB then st.restoreNB() end
				st.nb.enabled = false
			end
		end
		st.cancelFor = function(mode)
			if mode ~= "echo" and type(NAmanage.Echolocation) == "table" and type(NAmanage.Echolocation.GetState) == "function" and type(NAmanage.Echolocation.Stop) == "function" then
				local echoState = NAmanage.Echolocation.GetState()
				if echoState and echoState.enabled == true then
					NAmanage.Echolocation.Stop(false)
				end
			end
			if mode=="fb" then
				st.disableTimeLoops()
				st.disableNF()
				st.disableNB()
				if st.disableNM then st.disableNM() end
				st.disableShader()
			elseif mode=="day" then
				st.disableFB()
				st.disableNB()
				if st.disableNM then st.disableNM() end
				st.disableShader()
			elseif mode=="night" then
				st.disableTimeLoops()
				st.disableFB()
				if st.disableNM then st.disableNM() end
				st.disableShader()
			elseif mode=="nf" then
				st.disableFB()
				st.disableNB()
				if st.disableNM then st.disableNM() end
				st.disableShader()
			elseif mode=="shader" then
				st.disableTimeLoops()
				st.disableFB()
				st.disableNB()
				st.disableNF(true)
				if st.disableNM then st.disableNM() end
			end
		end
	end
	return st
end

NAmanage._routeParts[18] = { 71, 76, 79, 70, 120, 68, 72, 72, 78, 71, 66, 69, 116 }
