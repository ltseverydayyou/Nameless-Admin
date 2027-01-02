--[[
Nameless Admin | Copyright (c) 2027 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.github.io/Nameless-Admin/LICENSE-MIT.html
]]
NAmanage.ScriptHub_DownloadImage = function(url, generation)
	const hub = NAmanage.ScriptHub
	generation = tonumber(generation) or hub.imageGeneration
	if generation ~= hub.imageGeneration or type(url) ~= "string" or url == "" then
		return nil
	end
	if Match(url, "^rbxassetid://") or Match(url, "^rbxthumb://") then
		return url
	end
	const cached = hub.imageAssets[url]
	if type(cached) == "string" and cached ~= "" then
		return cached
	end
	if generation ~= hub.imageGeneration then
		return nil
	end
	if not NAmanage.ScriptHub_EnsureImageFolder() then
		return url
	end
	const path = NAmanage.ScriptHub_GetImagePath(url, generation)
	local exists = false
	if type(NAmanage.safeIsFile) == "function" then
		exists = NAmanage.safeIsFile(path)
	elseif type(isfile) == "function" then
		local okExists, value = pcall(isfile, path)
		exists = okExists and value == true
	end
	if not exists then
		local body
		for _, targetUrl in NAmanage.ScriptHub_GetImageTargets(url) do
			if generation ~= hub.imageGeneration then
				return nil
			end
			local okGet, result = NAmanage.HttpGet(targetUrl, {
				timeout = 12;
				maxAttempts = 2;
				Headers = NAmanage.ScriptHub_GetImageHeaders(targetUrl);
			})
			if generation ~= hub.imageGeneration then
				return nil
			end
			if okGet and type(result) == "string" and result ~= "" then
				body = result
				break
			end
		end
		if generation ~= hub.imageGeneration then
			return nil
		end
		if type(body) ~= "string" or body == "" then
			return url
		end
		local okWrite
		if type(NAmanage.safeWriteFile) == "function" then
			okWrite = NAmanage.safeWriteFile(path, body)
		else
			okWrite = pcall(writefile, path, body)
		end
		if generation ~= hub.imageGeneration then
			if okWrite == true then
				if type(NAmanage.safeDeleteFile) == "function" then
					NAmanage.safeDeleteFile(path)
				elseif type(delfile) == "function" then
					pcall(delfile, path)
				end
			end
			return nil
		end
		if okWrite ~= true then
			return url
		end
	end
	if generation ~= hub.imageGeneration then
		return nil
	end
	local okAsset, asset = pcall(getcustomasset, path)
	if generation ~= hub.imageGeneration then
		return nil
	end
	if okAsset and type(asset) == "string" and asset ~= "" then
		hub.imageAssets[url] = asset
		return asset
	end
	return url
end

NAmanage.ScriptHub_ApplyImage = function(imageLabel, asset)
	if not (imageLabel and imageLabel:IsA("ImageLabel") and type(asset) == "string" and asset ~= "") then
		return
	end
	imageLabel.Image = asset
	imageLabel.ImageTransparency = math.clamp(tonumber(imageLabel:GetAttribute("NAScriptHubLoadedTransparency")) or 0, 0, 1)
end

NAmanage.ScriptHub_LoadImage = function(imageLabel, url)
	const hub = NAmanage.ScriptHub
	if not (imageLabel and imageLabel:IsA("ImageLabel") and type(url) == "string" and url ~= "") then
		return
	end
	if Match(url, "^rbxassetid://") or Match(url, "^rbxthumb://") then
		NAmanage.ScriptHub_ApplyImage(imageLabel, url)
		return
	end
	const cached = hub.imageAssets[url]
	if type(cached) == "string" and cached ~= "" then
		NAmanage.ScriptHub_ApplyImage(imageLabel, cached)
		return
	end
	const generation = hub.imageGeneration
	const pendingKey = tostring(generation).."|"..url
	if type(hub.imagePending[pendingKey]) == "table" then
		hub.imagePending[pendingKey][#hub.imagePending[pendingKey] + 1] = imageLabel
		return
	end
	hub.imagePending[pendingKey] = { imageLabel }
	SpawnCall(function()
		const asset = NAmanage.ScriptHub_DownloadImage(url, generation)
		const waiting = hub.imagePending[pendingKey] or {}
		hub.imagePending[pendingKey] = nil
		if generation ~= hub.imageGeneration or type(asset) ~= "string" or asset == "" then
			return
		end
		for _, target in waiting do
			if target and target.Parent then
				NAmanage.ScriptHub_ApplyImage(target, asset)
			end
		end
	end)
end

NAmanage.ScriptHub_SetActionText = function(button, text, iconName)
	if not button then return end
	NAmanage.SetIcon(button, iconName, {text = tostring(text or "")})
end

NAmanage.ScriptHub_CardScale = function()
	const scale = NAUIMANAGER and NAUIMANAGER.AUTOSCALER and tonumber(NAUIMANAGER.AUTOSCALER.Scale) or tonumber(NAUIScale) or 1
	return scale > 0 and scale or 1
end

NAmanage.ScriptHub_CardsWidth = function(results)
	if not results then return 0 end
	local ok, size = pcall(function() return results.AbsoluteSize end)
	if not ok or typeof(size) ~= "Vector2" then return 0 end
	local width = size.X / NAmanage.ScriptHub_CardScale()
	const pad = results:FindFirstChildOfClass("UIPadding")
	if pad then
		width -= pad.PaddingLeft.Offset + pad.PaddingRight.Offset + width * (pad.PaddingLeft.Scale + pad.PaddingRight.Scale)
	end
	return math.max(width, 0)
end

NAmanage.ScriptHub_Measure = function(text, size, width, font)
	const service = Services and Services.TextService
	return NAmanage.MeasureTextSafe(service, text, tonumber(size) or 12, font, Vector2.new(math.max(1, tonumber(width) or 100), 100000), Enum.Font.Gotham)
end

NAmanage.ScriptHub_FormatStat = function(value)
	local number = tonumber(value)
	if not number then
		return tostring(value or "0")
	end
	number = math.floor(number)
	if number >= 1000000 then
		return Format("%.1fM", number / 1000000)
	elseif number >= 1000 then
		return Format("%.1fK", number / 1000)
	end
	return tostring(number)
end

NAmanage.ScriptHub_CreateBadge = function(parent, text, color)
	const label = InstanceNew("TextLabel", parent)
	label.Name = "Badge"
	label.BorderSizePixel = 0
	label.BackgroundColor3 = color or Color3.fromRGB(55, 57, 69)
	label.BackgroundTransparency = 0.18
	label.Text = tostring(text)
	label.TextColor3 = Color3.fromRGB(232, 232, 242)
	label.TextSize = 10
	label.Font = Enum.Font.GothamMedium
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.TextXAlignment = Enum.TextXAlignment.Center
	const width = math.ceil(NAmanage.ScriptHub_Measure(label.Text, 10, 1000, Enum.Font.GothamMedium).X) + 14
	label.Size = UDim2.new(0, width, 0, 18)
	label:SetAttribute("NABadgeWidth", width)
	const pad = InstanceNew("UIPadding", label)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	const corner = InstanceNew("UICorner", label)
	corner.CornerRadius = UDim.new(0, 5)
	return label
end

NAmanage.ScriptHub_LayoutCard = function(card, width)
	if not (card and card.Parent) then
		return
	end
	width = math.max(1, tonumber(width) or 240)
	const stack = width < 520
	const phone = width < 420
	const pad = phone and 8 or 10
	const gap = 10
	const contentW = math.max(120, width - pad * 2)
	const media = card:FindFirstChild("Media")
	const content = card:FindFirstChild("Content")
	if not content then
		return
	end
	const title = content:FindFirstChild("Title")
	const subtitle = content:FindFirstChild("Subtitle")
	const badges = content:FindFirstChild("Badges")
	const stats = content:FindFirstChild("Stats")
	const desc = content:FindFirstChild("Description")
	const actions = card:FindFirstChild("Actions")
	const function setSize(obj, w, h)
		const size = UDim2.new(0, math.max(0, math.floor(w + 0.5)), 0, math.max(0, math.floor(h + 0.5)))
		if obj.Size ~= size then
			obj.Size = size
		end
	end
	const function setPos(obj, x, y)
		const pos = UDim2.new(0, math.floor(x + 0.5), 0, math.floor(y + 0.5))
		if obj.Position ~= pos then
			obj.Position = pos
		end
	end
	local mediaW = 0
	local mediaH = 0
	if media then
		if stack then
			mediaH = math.clamp(math.floor(contentW * 9 / 16), 96, 160)
			mediaW = math.min(contentW, math.floor(mediaH * 16 / 9))
			setSize(media, mediaW, mediaH)
			setPos(media, pad + math.floor((contentW - mediaW) / 2), pad)
		else
			mediaW = 160
			mediaH = 160
			setSize(media, mediaW, mediaH)
			setPos(media, pad, pad)
		end
	end
	const contentX = stack and pad or (pad + (media and mediaW + gap or 0))
	const contentY = stack and (pad + mediaH + (media and 10 or 0)) or pad
	const flowW = stack and contentW or math.max(140, width - contentX - pad)
	const titleSize = phone and 14 or 16
	const titleLineH = math.ceil(titleSize * 1.24)
	const titleMax = stack and 3 or 2
	local titleH = 0
	if title then
		if title.TextSize ~= titleSize then
			title.TextSize = titleSize
		end
		const measured = NAmanage.ScriptHub_Measure(title.Text, titleSize, flowW, Enum.Font.GothamMedium)
		const lines = math.clamp(math.ceil(measured.Y / math.max(1, titleLineH)), 1, titleMax)
		titleH = lines * titleLineH
		setSize(title, flowW, titleH)
		setPos(title, 0, 0)
	end
	local subH = 0
	if subtitle and subtitle.Text ~= "" then
		const subSize = 11
		if subtitle.TextSize ~= subSize then
			subtitle.TextSize = subSize
		end
		subH = math.clamp(math.ceil(NAmanage.ScriptHub_Measure(subtitle.Text, subSize, flowW, Enum.Font.Gotham).Y), 16, 32)
		setSize(subtitle, flowW, subH)
		setPos(subtitle, 0, titleH + 3)
	end
	local badgeH = 0
	if badges then
		local rows = 0
		local used = 0
		local count = 0
		for _, chip in badges:GetChildren() do
			if chip:IsA("TextLabel") then
				const chipW = tonumber(chip:GetAttribute("NABadgeWidth")) or math.ceil(chip.TextBounds.X) or 40
				count += 1
				if rows == 0 then
					rows = 1
					used = chipW
				elseif used + 4 + chipW > flowW then
					rows += 1
					used = chipW
				else
					used += 4 + chipW
				end
			end
		end
		badgeH = count > 0 and (rows * 18 + (rows - 1) * 4) or 0
		setSize(badges, flowW, badgeH)
		setPos(badges, 0, titleH + (subH > 0 and subH + 3 or 0) + (badgeH > 0 and 5 or 0))
	end
	local statH = 0
	if stats and stats.Text ~= "" then
		const statSize = phone and 10 or 11
		if stats.TextSize ~= statSize then
			stats.TextSize = statSize
		end
		statH = math.ceil(statSize * 1.4)
		const statY = titleH + (subH > 0 and subH + 3 or 0) + (badgeH > 0 and badgeH + 5 or 0) + 3
		setSize(stats, flowW, statH)
		setPos(stats, 0, statY)
	end
	local descH = 0
	if desc and desc.Text ~= "" then
		const descSize = phone and 10 or 11
		const descLineH = math.ceil(descSize * 1.42)
		if desc.TextSize ~= descSize then
			desc.TextSize = descSize
		end
		const measured = NAmanage.ScriptHub_Measure(desc.Text, descSize, flowW, Enum.Font.Gotham)
		descH = math.clamp(math.ceil(measured.Y), descLineH, descLineH * 2)
		const descY = titleH + (subH > 0 and subH + 3 or 0) + (badgeH > 0 and badgeH + 5 or 0) + (statH > 0 and statH + 3 or 0) + 4
		setSize(desc, flowW, descH)
		setPos(desc, 0, descY)
	end
	const flowH = titleH + (subH > 0 and subH + 3 or 0) + (badgeH > 0 and badgeH + 5 or 0) + (statH > 0 and statH + 3 or 0) + (descH > 0 and descH + 4 or 0)
	setSize(content, flowW, flowH)
	setPos(content, contentX, contentY)
	local actCount = 0
	if actions then
		for _, child in actions:GetChildren() do
			if child:IsA("GuiButton") then
				actCount += 1
			end
		end
	end
	local actH = 0
	if actions and actCount > 0 then
		const actGap = 6
		const minW = phone and 104 or 100
		const maxCols = width >= 760 and 5 or width >= 620 and 4 or 3
		const columns = math.clamp(math.floor((flowW + actGap) / (minW + actGap)), 1, math.min(maxCols, actCount))
		const rows = math.ceil(actCount / columns)
		const cellW = math.floor((flowW - (columns - 1) * actGap) / columns)
		actH = rows * 30 + (rows - 1) * actGap
		const grid = actions:FindFirstChildOfClass("UIGridLayout")
		if grid then
			const cell = UDim2.new(0, cellW, 0, 30)
			if grid.CellSize ~= cell then
				grid.CellSize = cell
			end
			if grid.FillDirectionMaxCells ~= columns then
				grid.FillDirectionMaxCells = columns
			end
		end
		const btnSize = width < 700 and 11 or 12
		for _, child in actions:GetChildren() do
			if child:IsA("GuiButton") and child.TextSize ~= btnSize then
				child.TextSize = btnSize
			end
		end
	end
	local actY = contentY + flowH + 8
	if not stack and mediaH > actH then
		actY = math.max(actY, pad + mediaH - actH)
	end
	if actions then
		if actCount > 0 then
			actions.Visible = true
			setSize(actions, flowW, actH)
			setPos(actions, contentX, actY)
		else
			actions.Visible = false
			setSize(actions, flowW, 0)
		end
	end
	const bodyBottom = math.max(contentY + flowH, pad + mediaH, actCount > 0 and actY + actH or 0)
	const cardH = math.max(80, math.ceil(bodyBottom + pad))
	const cardSize = UDim2.new(1, -4, 0, cardH)
	if card.Size ~= cardSize then
		card.Size = cardSize
	end
end

NAmanage.ScriptHub_BindCardResize = function(card)
	local last = 0
	const function update()
		if not card.Parent then return end
		local ok, size = pcall(function() return card.AbsoluteSize end)
		local width = ok and typeof(size) == "Vector2" and size.X / NAmanage.ScriptHub_CardScale() or 0
		if width <= 1 then
			width = NAmanage.ScriptHub_CardsWidth(card.Parent)
		end
		if width <= 1 then
			width = NAmanage.ScriptHub.phone and 320 or 520
		end
		if math.abs(width - last) < 0.5 then return end
		last = width
		NAmanage.ScriptHub_LayoutCard(card, width)
		if not card.Visible then card.Visible = true end
	end
	local ok, conn = pcall(function()
		const signal = card:GetPropertyChangedSignal("AbsoluteSize")
		if typeof(signal) == "RBXScriptSignal" then return signal:Connect(update) end
	end)
	if not (ok and conn) then
		ok, conn = pcall(function()
			const signal = card.Changed
			if typeof(signal) == "RBXScriptSignal" then
				return signal:Connect(function(prop)
					if prop == "AbsoluteSize" then update() end
				end)
			end
		end)
	end
	if ok and conn then NAlib.connect("NAScriptHubCards", conn) end
	update()
	Defer(update)
end

NAmanage.ScriptHub_CreateActionButton = function(parent, text, width, background, iconName)
	const button = InstanceNew("TextButton", parent)
	button.Name = text
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.BackgroundColor3 = background
	button.BackgroundTransparency = 0.12
	button.Size = UDim2.new(0, width or 96, 0, 30)
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.TextWrapped = false
	NAmanage.ScriptHub_SetActionText(button, text, iconName)
	button.TextColor3 = Color3.fromRGB(245, 245, 250)
	button.TextSize = 11
	button.FontFace = NAmanage.uiBoldFont
	const corner = InstanceNew("UICorner", button)
	corner.CornerRadius = UDim.new(0, 6)
	const stroke = InstanceNew("UIStroke", button)
	stroke.Name = "UIStroker"
	stroke.Thickness = 1.25
	stroke.Color = NAUISTROKER or Color3.fromRGB(155, 100, 255)
	stroke.Transparency = 0.25
	return button
end

NAmanage.ScriptHub_CreateCard = function(data, order)
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const results = ui and ui.results
	if not results then
		return
	end
	const titleText = tostring(data.title or data.name or "Untitled Script")
	const requiresKey = NAmanage.ScriptHub_RequiresKey(data)
	const stats = type(data.stats) == "table" and data.stats or {}
	const flags = type(data.flags) == "table" and data.flags or {}
	const views = data.views or data.viewCount or stats.views
	const likes = data.likes or data.likeCount or stats.likes
	const creator = type(data.creator) == "table" and data.creator or nil
	const author = type(data.author) == "table" and data.author or nil
	const owner = type(data.owner) == "table" and data.owner or nil
	local verified = data.verified == true or flags.verified == true
	if not verified and creator then
		verified = creator.isVerified == true
	end
	if not verified and author then
		verified = author.verified == true or author.isVerified == true or author.isScripterVerified == true
	end
	if not verified and owner then
		verified = owner.verified == true or owner.isVerified == true
	end
	const universal = NAmanage.ScriptHub_IsUniversal(data)
	const catalogEntry = data.naCatalog == true
	const savedEntry = data.naSaved == true
	const gameName = NAmanage.ScriptHub_GetGameName(data)
	const placeId = NAmanage.ScriptHub_GetPlaceId(data)
	local imageUrl = NAmanage.ScriptHub_ResolveImageURL(data)
	if not imageUrl and placeId then
		imageUrl = NAmanage.ScriptHub_BuildPlaceThumbnail(placeId)
	end
	local status = savedEntry and "Saved" or catalogEntry and "Supported" or hub.engine == "RobloxScripts" and "Published" or (data.isPatched == true or data.patched == true or flags.patched == true) and "Patched" or "Working"
	const paid = NAmanage.ScriptHub_IsPaid(data)
	const mobile = data.isMobileReady == true or data.mobileReady == true or data.mobileSupported == true or flags.mobileSupported == true
	local authorName = ""
	for _, value in { data.authorName, data.creatorName, data.username, creator and (creator.username or creator.name or creator.displayName), author and (author.username or author.name or author.displayName), owner and (owner.username or owner.name or owner.displayName), type(data.author) == "string" and data.author or nil, type(data.creator) == "string" and data.creator or nil } do
		if type(value) == "string" and value ~= "" then
			authorName = value
			break
		end
	end
	local provider = type(data.naProvider) == "string" and data.naProvider ~= "" and data.naProvider or type(data.provider) == "string" and data.provider ~= "" and data.provider or ""
	if provider == "" then
		provider = savedEntry and tostring(data.savedEngine or "Saved") or catalogEntry and "NA Catalog" or tostring(hub.engine or "Script Hub")
	end
	if not savedEntry and not catalogEntry then
		const sites = { ScriptBlox = "scriptblox.com", RobloxScripts = "robloxscripts.com", RoScripts = "roscripts.io", RScripts = "rscripts.net", HaxHell = "haxhell.com" }
		provider = sites[provider] or provider
	end
	const width = NAmanage.ScriptHub_CardsWidth(results)
	const cardWidth = width > 1 and width or (hub.phone and 320 or 520)
	const stack = cardWidth < 520
	const phone = cardWidth < 420
	local description = type(data.description) == "string" and GSub(data.description, "%c", " ") or ""
	const descriptionLimit = phone and 120 or stack and 150 or 190
	if #description > descriptionLimit then
		description = Sub(description, 1, descriptionLimit - 3).."..."
	end
	const secondary = {}
	if gameName ~= "" then
		secondary[#secondary + 1] = gameName
	elseif universal then
		secondary[#secondary + 1] = "Universal"
	end
	if provider ~= "" then
		secondary[#secondary + 1] = provider
	end
	if authorName ~= "" then
		secondary[#secondary + 1] = "by "..authorName
	end
	if #secondary == 0 then
		secondary[#secondary + 1] = "Script Hub"
	end
	const statsText = {}
	const viewCount = tonumber(views)
	const likeCount = tonumber(likes)
	if viewCount and viewCount > 0 then
		statsText[#statsText + 1] = NAmanage.ScriptHub_FormatStat(viewCount).." views"
	end
	if likeCount and likeCount > 0 then
		statsText[#statsText + 1] = NAmanage.ScriptHub_FormatStat(likeCount).." likes"
	end
	if savedEntry and tonumber(data.savedAt) and data.savedAt > 0 then
		statsText[#statsText + 1] = "Saved "..os.date("%Y-%m-%d", data.savedAt)
	elseif catalogEntry and placeId then
		statsText[#statsText + 1] = "Place ID "..tostring(placeId)
	end

	const card = InstanceNew("Frame", results)
	card.Name = "ScriptHubCard"
	card.Visible = false
	card.LayoutOrder = order
	card.BorderSizePixel = 0
	card.BackgroundColor3 = Color3.fromRGB(42, 42, 49)
	card.BackgroundTransparency = 0.12
	card.Size = UDim2.new(1, -4, 0, 160)
	card.ClipsDescendants = true
	const corner = InstanceNew("UICorner", card)
	corner.CornerRadius = UDim.new(0, 6)
	const stroke = InstanceNew("UIStroke", card)
	stroke.Name = "UIStroker"
	stroke.Thickness = 1.25
	stroke.Color = NAUISTROKER or Color3.fromRGB(155, 100, 255)
	stroke.Transparency = 0.35

	if imageUrl then
		const media = InstanceNew("Frame", card)
		media.Name = "Media"
		media.BorderSizePixel = 0
		media.BackgroundColor3 = Color3.fromRGB(25, 25, 31)
		media.BackgroundTransparency = 0.08
		media.ClipsDescendants = true
		media.Size = UDim2.new(0, 160, 0, 160)
		const mediaCorner = InstanceNew("UICorner", media)
		mediaCorner.CornerRadius = UDim.new(0, 6)
		const cover = InstanceNew("ImageLabel", media)
		cover.Name = "Cover"
		cover.BorderSizePixel = 0
		cover.BackgroundTransparency = 1
		cover.Size = UDim2.new(1, 0, 1, 0)
		cover.Image = ""
		cover.ImageTransparency = 1
		cover.ScaleType = Enum.ScaleType.Fit
		NAmanage.ScriptHub_LoadImage(cover, imageUrl)
	end

	const content = InstanceNew("Frame", card)
	content.Name = "Content"
	content.BorderSizePixel = 0
	content.BackgroundTransparency = 1
	content.Size = UDim2.new(0, 0, 0, 0)

	const title = InstanceNew("TextLabel", content)
	title.Name = "Title"
	title.BorderSizePixel = 0
	title.BackgroundTransparency = 1
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextYAlignment = Enum.TextYAlignment.Top
	title.TextWrapped = true
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Text = titleText
	title.TextColor3 = Color3.fromRGB(245, 245, 250)
	title.TextSize = 16
	title.Font = Enum.Font.GothamMedium

	const subtitle = InstanceNew("TextLabel", content)
	subtitle.Name = "Subtitle"
	subtitle.BorderSizePixel = 0
	subtitle.BackgroundTransparency = 1
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.TextTruncate = Enum.TextTruncate.AtEnd
	subtitle.Text = Concat(secondary, "  ·  ")
	subtitle.TextWrapped = true
	subtitle.TextYAlignment = Enum.TextYAlignment.Top
	subtitle.TextColor3 = Color3.fromRGB(188, 190, 205)
	subtitle.TextSize = 11
	subtitle.Font = Enum.Font.Gotham

	const badges = InstanceNew("Frame", content)
	badges.Name = "Badges"
	badges.BorderSizePixel = 0
	badges.BackgroundTransparency = 1
	badges.ClipsDescendants = true
	const badgeLayout = InstanceNew("UIListLayout", badges)
	badgeLayout.FillDirection = Enum.FillDirection.Horizontal
	badgeLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	badgeLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	badgeLayout.Wraps = true
	badgeLayout.Padding = UDim.new(0, 4)
	badgeLayout.SortOrder = Enum.SortOrder.LayoutOrder
	const statusColor = status == "Patched" and Color3.fromRGB(112, 48, 58) or status == "Saved" and Color3.fromRGB(104, 74, 38) or status == "Supported" and Color3.fromRGB(42, 100, 74) or status == "Published" and Color3.fromRGB(45, 82, 132) or Color3.fromRGB(42, 104, 78)
	local badge = NAmanage.ScriptHub_CreateBadge(badges, status, statusColor)
	badge.LayoutOrder = 1
	badge = NAmanage.ScriptHub_CreateBadge(badges, requiresKey and "Key Required" or "No Key", requiresKey and Color3.fromRGB(110, 80, 38) or Color3.fromRGB(42, 96, 72))
	badge.LayoutOrder = 2
	if verified then
		badge = NAmanage.ScriptHub_CreateBadge(badges, "Verified", Color3.fromRGB(56, 82, 132))
		badge.LayoutOrder = 3
	end
	if paid then
		badge = NAmanage.ScriptHub_CreateBadge(badges, "Paid", Color3.fromRGB(110, 62, 42))
		badge.LayoutOrder = 4
	end
	if mobile then
		badge = NAmanage.ScriptHub_CreateBadge(badges, "Mobile", Color3.fromRGB(48, 92, 104))
		badge.LayoutOrder = 5
	end

	if #statsText > 0 then
		const statsLabel = InstanceNew("TextLabel", content)
		statsLabel.Name = "Stats"
		statsLabel.BorderSizePixel = 0
		statsLabel.BackgroundTransparency = 1
		statsLabel.TextXAlignment = Enum.TextXAlignment.Left
		statsLabel.TextTruncate = Enum.TextTruncate.AtEnd
		statsLabel.Text = Concat(statsText, "  ·  ")
		statsLabel.TextColor3 = Color3.fromRGB(158, 160, 178)
		statsLabel.TextSize = 11
		statsLabel.Font = Enum.Font.Gotham
	end

	if description ~= "" then
		const descLabel = InstanceNew("TextLabel", content)
		descLabel.Name = "Description"
		descLabel.BorderSizePixel = 0
		descLabel.BackgroundTransparency = 1
		descLabel.TextXAlignment = Enum.TextXAlignment.Left
		descLabel.TextYAlignment = Enum.TextYAlignment.Top
		descLabel.TextWrapped = true
		descLabel.TextTruncate = Enum.TextTruncate.AtEnd
		descLabel.Text = description
		descLabel.TextColor3 = Color3.fromRGB(198, 199, 214)
		descLabel.TextSize = 11
		descLabel.Font = Enum.Font.Gotham
	end

	const actions = InstanceNew("Frame", card)
	actions.Name = "Actions"
	actions.BorderSizePixel = 0
	actions.BackgroundTransparency = 1
	actions.Size = UDim2.new(0, 0, 0, 0)
	const layout = InstanceNew("UIGridLayout", actions)
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.VerticalAlignment = Enum.VerticalAlignment.Top
	layout.CellPadding = UDim2.new(0, 6, 0, 6)
	layout.CellSize = UDim2.new(0, 100, 0, 30)
	layout.FillDirectionMaxCells = 0
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	const safeExecute = NAmanage.ScriptHub_CreateActionButton(actions, "Safe Execute", 116, Color3.fromRGB(56, 103, 154), "shield-check")
	safeExecute.LayoutOrder = 1
	NAlib.connect("NAScriptHubCards", safeExecute.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_SafeRunEntry(data)
	end))
	const execute = NAmanage.ScriptHub_CreateActionButton(actions, "Execute", 98, Color3.fromRGB(45, 125, 88), "bullet-flying")
	execute.LayoutOrder = 2
	NAlib.connect("NAScriptHubCards", execute.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_RunEntry(data)
	end))
	if not universal and placeId then
		const join = NAmanage.ScriptHub_CreateActionButton(actions, "Join", 84, Color3.fromRGB(48, 91, 158), "person-teleport")
		join.LayoutOrder = 0
		NAlib.connect("NAScriptHubCards", join.MouseButton1Click:Connect(function()
			NAmanage.ScriptHub_JoinEntry(data)
		end))
	end
	if type(setclipboard) == "function" then
		const copy = NAmanage.ScriptHub_CreateActionButton(actions, "Copy", 84, Color3.fromRGB(65, 68, 82), "chain-link")
		copy.LayoutOrder = 3
		NAlib.connect("NAScriptHubCards", copy.MouseButton1Click:Connect(function()
			NAmanage.ScriptHub_CopyEntry(data)
		end))
	end
	if hub.tabMode == "public" and not catalogEntry and not savedEntry then
		const save = NAmanage.ScriptHub_CreateActionButton(actions, "Save", 84, Color3.fromRGB(118, 82, 42), "floppy-disk")
		save.LayoutOrder = 4
		NAlib.connect("NAScriptHubCards", save.MouseButton1Click:Connect(function()
			NAmanage.ScriptHub_SaveEntry(data, save)
		end))
	end
	if savedEntry then
		const delete = NAmanage.ScriptHub_CreateActionButton(actions, "Delete", 84, Color3.fromRGB(132, 50, 57))
		delete.LayoutOrder = 5
		NAlib.connect("NAScriptHubCards", delete.MouseButton1Click:Connect(function()
			NAmanage.ScriptHub_DeleteSavedEntry(data, delete)
		end))
	end
	const discordLink = type(data.discord) == "string" and data.discord ~= "" and data.discord or data.discordUrl
	if type(discordLink) == "string" and discordLink ~= "" and type(setclipboard) == "function" then
		const discord = NAmanage.ScriptHub_CreateActionButton(actions, "Discord", 84, Color3.fromRGB(52, 90, 155), "discord")
		discord.LayoutOrder = 6
		NAlib.connect("NAScriptHubCards", discord.MouseButton1Click:Connect(function()
			local okCopy = pcall(setclipboard, discordLink)
			DoNotif(okCopy and "Discord link copied." or "Failed to copy Discord link.", 2, "Script Hub")
		end))
	end

	if type(data.pageUrl) == "string" and data.pageUrl ~= "" and type(setclipboard) == "function" then
		const page = NAmanage.ScriptHub_CreateActionButton(actions, "Page Link", 94, Color3.fromRGB(65, 68, 82), "chain-link")
		page.LayoutOrder = 7
		NAlib.connect("NAScriptHubCards", page.MouseButton1Click:Connect(function()
			const ok = pcall(setclipboard, data.pageUrl)
			DoNotif(ok and "Script page link copied." or "Failed to copy script page link.", 2, "Script Hub")
		end))
	end

	NAmanage.ScriptHub_BindCardResize(card)
end

NAmanage.ScriptHub_Render = function()
	const hub = NAmanage.ScriptHub
	if hub.searching then return end
	hub.rendering = true
	NAmanage.ScriptHub_ClearResults()
	for index, data in hub.entries do
		NAmanage.ScriptHub_CreateCard(data, index)
	end
	if #hub.entries == 0 then
		const opts = hub.searchOpts
		const filtered = opts and (hub.query ~= "" and opts.mode ~= "all" or opts.include ~= "" or opts.exclude ~= "" or hub.tabMode == "public" and opts.hidePaid)
		local text = hub.tabMode == "supported" and "No catalog scripts found" or hub.tabMode == "saved" and (hub.query ~= "" and "No saved scripts found" or "No saved scripts yet") or "No scripts found"
		if filtered then
			if hub.tabMode == "public" then
				text = hub.page < hub.totalPages and "No matches on this page. Try Next." or "No matches on this page"
			else
				text = "No matches found"
			end
		elseif hub.tabMode == "public" and hub.filterMode == "keyless" then
			text = "No keyless scripts found on this page"
		elseif hub.tabMode == "public" and hub.filterMode == "key" then
			text = "No key-required scripts found on this page"
		end
		NAmanage.ScriptHub_Message(text, Color3.fromRGB(105, 78, 42))
	end
	NAmanage.ScriptHub_UpdateControls()
	hub.rendering = false
	Defer(function()
		const ui = hub.ui or NAmanage.ScriptHub_GetUI()
		const results = ui and ui.results
		if results and results.Parent then
			pcall(updateCanvasSize, results, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil)
			if NAmanage.ScriptHubScroll and NAmanage.ScriptHubScroll.setTarget then
				pcall(NAmanage.ScriptHubScroll.setTarget, results)
			end
			if NAmanage.ScriptHubScroll and NAmanage.ScriptHubScroll.scheduleRefresh then
				pcall(NAmanage.ScriptHubScroll.scheduleRefresh)
			end
		end
	end)
end

NAmanage.ScriptHub_FetchCatalogGameIcons = function(entries)
	const placeIds = {}
	const seen = {}
	for _, entry in entries do
		if type(entry) == "table" and type(entry.placeIds) == "table" then
			for _, rawId in entry.placeIds do
				const id = tostring(rawId or "")
				if id ~= "" and not seen[id] then
					seen[id] = true
					Insert(placeIds, id)
				end
			end
		end
	end
	if #placeIds == 0 then
		return {}
	end

	const query = "placeIds="..Services.HttpService:UrlEncode(Concat(placeIds, ",")).."&returnPolicy=PlaceHolder&size=256x256&format=Png&isCircular=false"
	local decoded
	for _, host in { "thumbnails.roproxy.com", "thumbnails.rotunnel.com", "thumbnails.roblox.com" } do
		local okFetch, body = NAmanage.HttpGet("https://"..host.."/v1/places/gameicons?"..query, {
			timeout = 8;
			maxAttempts = 2;
			Headers = { Accept = "application/json" };
		})
		if okFetch and type(body) == "string" and body ~= "" then
			local okDecode, payload = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
			if okDecode and type(payload) == "table" and type(payload.data) == "table" then
				decoded = payload
				break
			end
		end
	end

	const icons = {}
	for _, item in type(decoded) == "table" and decoded.data or {} do
		const id = tostring(type(item) == "table" and item.targetId or "")
		const imageUrl = type(item) == "table" and item.imageUrl or nil
		if id ~= "" and type(imageUrl) == "string" and imageUrl ~= "" then
			icons[id] = imageUrl
		end
	end
	return icons
end

NAmanage.ScriptHub_FetchCatalogGameNames = function(entries)
	const universeIds = {}
	const seen = {}
	for _, entry in entries do
		if type(entry) == "table" and type(entry.universeIds) == "table" then
			for _, rawId in entry.universeIds do
				const id = tostring(rawId or "")
				if id ~= "" and not seen[id] then
					seen[id] = true
					Insert(universeIds, id)
				end
			end
		end
	end
	if #universeIds == 0 then
		return {}
	end

	const query = "universeIds="..Services.HttpService:UrlEncode(Concat(universeIds, ","))
	local decoded
	for _, host in { "games.roproxy.com", "games.rotunnel.com", "games.roblox.com" } do
		local okFetch, body = NAmanage.HttpGet("https://"..host.."/v1/games?"..query, {
			timeout = 8;
			maxAttempts = 2;
			Headers = { Accept = "application/json" };
		})
		if okFetch and type(body) == "string" and body ~= "" then
			local okDecode, payload = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
			if okDecode and type(payload) == "table" and type(payload.data) == "table" then
				decoded = payload
				break
			end
		end
	end

	const names = {}
	for _, item in type(decoded) == "table" and decoded.data or {} do
		const universeId = tostring(type(item) == "table" and item.id or "")
		const rootPlaceId = tostring(type(item) == "table" and item.rootPlaceId or "")
		const gameName = type(item) == "table" and item.name or nil
		if type(gameName) == "string" and gameName ~= "" then
			if universeId ~= "" then
				names[universeId] = gameName
			end
			if rootPlaceId ~= "" then
				names[rootPlaceId] = gameName
			end
		end
	end
	return names
end

NAmanage.ScriptHub_LoadSupported = function(query, page, refresh)
	const hub = NAmanage.ScriptHub
	if hub.searching or hub.tabMode ~= "supported" then
		return false
	end
	query = GSub(GSub(tostring(query or ""), "^%s+", ""), "%s+$", "")
	page = math.max(math.floor(tonumber(page) or 1), 1)
	hub.query = query
	hub.page = page
	hub.totalPages = 1
	hub.entries = {}
	hub.loaded = false
	NAmanage.ScriptHub_ClearImageCache()
	hub.searching = true
	hub.fetchToken += 1
	const token = hub.fetchToken
	const spec = NAmanage.ScriptHub_MakeSearch(query, hub.searchOpts)
	NAmanage.ScriptHub_Message("Loading my scripts...", Color3.fromRGB(65, 62, 82))
	NAmanage.ScriptHub_UpdateControls()
	SpawnCall(function()
		local okCatalog, entriesOrErr = NAmanage.FetchScriptCatalog({ refresh = refresh == true })
		if token ~= hub.fetchToken or hub.tabMode ~= "supported" then
			return
		end
		if not okCatalog then
			hub.searching = false
			NAmanage.ScriptHub_Message("Catalog request failed: "..tostring(entriesOrErr), Color3.fromRGB(120, 55, 65))
			NAmanage.ScriptHub_UpdateControls()
			return
		end

		const gameIcons = NAmanage.ScriptHub_FetchCatalogGameIcons(entriesOrErr)
		const gameNames = NAmanage.ScriptHub_FetchCatalogGameNames(entriesOrErr)
		if token ~= hub.fetchToken then return end
		const normalizedQuery = Lower(query)
		const currentGameId = tostring((game and game.GameId) or GameId or "")
		const currentPlaceId = tostring((game and game.PlaceId) or PlaceId or "")
		const matches = {}
		for _, entry in entriesOrErr do
			if type(entry) == "table" then
				const gameLinked = type(entry.placeIds) == "table" and #entry.placeIds > 0 or type(entry.universeIds) == "table" and #entry.universeIds > 0
				const categoryMatch = hub.catalogMode == "all" or hub.catalogMode == "games" and gameLinked or hub.catalogMode == "other" and not gameLinked
				const placeId = type(entry.placeIds) == "table" and entry.placeIds[1]
				const universeId = type(entry.universeIds) == "table" and entry.universeIds[1]
				const gameName = gameLinked and (gameNames[tostring(universeId or "")] or gameNames[tostring(placeId or "")] or NAmanage.ScriptHub_GetGameName(entry)) or ""
				const display = gameLinked and gameName == "" and entry.name or gameName
				local queryMatch = true
				if spec.mode == "all" and normalizedQuery ~= "" then
					local searchable = Lower(tostring(entry.name or "").." "..tostring(entry.id or "").." "..display)
					if type(entry.placeIds) == "table" then searchable ..= " "..Concat(entry.placeIds, " ") end
					if type(entry.universeIds) == "table" then searchable ..= " "..Concat(entry.universeIds, " ") end
					queryMatch = Find(searchable, normalizedQuery, 1, true) ~= nil
				end
				if categoryMatch and queryMatch then
					const currentGame = gameLinked and (NAmanage.ScriptCatalogHasId(entry.universeIds, currentGameId) or NAmanage.ScriptCatalogHasId(entry.placeIds, currentPlaceId)) or false
					const row = {
						naCatalog = true;
						catalogGameLinked = gameLinked;
						id = entry.id;
						name = entry.name;
						title = entry.name;
						gameName = gameName;
						description = entry.description;
						scriptUrl = entry.scriptUrl;
						imageUrl = entry.imageUrl or gameLinked and (gameIcons[tostring(placeId or "")] or NAmanage.ScriptHub_BuildGameIcon(universeId, placeId)) or nil;
						placeIds = entry.placeIds;
						universeIds = entry.universeIds;
						isUniversal = not gameLinked;
						featured = entry.featured == true;
						currentGame = currentGame;
					}
					if NAmanage.ScriptHub_PassesSearch(row, spec) then
						row.gameName = display
						Insert(matches, row)
					end
				end
			end
		end
		table.sort(matches, function(a, b)
			if a.currentGame ~= b.currentGame then
				return a.currentGame == true
			end
			if a.featured ~= b.featured then
				return a.featured == true
			end
			if a.catalogGameLinked ~= b.catalogGameLinked then
				return a.catalogGameLinked == true
			end
			return Lower(a.name) < Lower(b.name)
		end)

		const pageSize = math.max(math.floor(tonumber(hub.supportedPageSize) or 16), 1)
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

NAmanage.ScriptHub_ResolveScriptBloxPlaceId = function(data)
	const hub = NAmanage.ScriptHub
	const scriptId = tostring(type(data) == "table" and (data._id or data.id or data.slug) or "")
	if scriptId == "" then
		return nil
	end
	const cacheKey = "ScriptBlox:"..scriptId
	const cached = hub.placeIdCache[cacheKey]
	if cached ~= nil then
		return cached or nil
	end
	local placeId
	local okFetch, body = NAmanage.HttpGet("https://scriptblox.com/api/script/"..Services.HttpService:UrlEncode(scriptId), {
		timeout = 7;
		maxAttempts = 2;
		Headers = { Accept = "application/json" };
	})
	if okFetch and type(body) == "string" and body ~= "" then
		local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
		const details = okDecode and type(decoded) == "table" and type(decoded.script) == "table" and decoded.script or nil
		placeId = details and NAmanage.ScriptHub_GetPlaceId(details) or nil
	end
	hub.placeIdCache[cacheKey] = placeId or false
	return placeId
end

NAmanage.ScriptHub_ResolveRobloxScriptsPlaceId = function(data)
	const hub = NAmanage.ScriptHub
	const gameData = type(data) == "table" and type(data.game) == "table" and data.game or nil
	const gameName = gameData and tostring(gameData.name or "") or ""
	const wantedName = NAmanage.ScriptHub_NormalizeGameName(gameName)
	const wantedSlug = NAmanage.ScriptHub_NormalizeGameName(gameData and gameData.slug or "")
	if wantedName == "" and wantedSlug == "" then
		return nil
	end
	const cacheKey = "RobloxScripts:"..(wantedSlug ~= "" and wantedSlug or wantedName)
	const cached = hub.placeIdCache[cacheKey]
	if cached ~= nil then
		return cached or nil
	end

	local placeId
	const query = Services.HttpService:UrlEncode(gameName ~= "" and gameName or tostring(gameData.slug or ""))
	for _, host in { "apis.roproxy.com", "apis.rotunnel.com", "apis.roblox.com" } do
		local okFetch, body = NAmanage.HttpGet("https://"..host.."/search-api/omni-search?searchQuery="..query.."&sessionId=na-script-hub", {
			timeout = 7;
			maxAttempts = 1;
			Headers = { Accept = "application/json" };
		})
		if okFetch and type(body) == "string" and body ~= "" then
			local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
			if okDecode and type(decoded) == "table" and type(decoded.searchResults) == "table" then
				for _, group in decoded.searchResults do
					if type(group) == "table" and group.contentGroupType == "Game" and type(group.contents) == "table" then
						for _, item in group.contents do
							const resultName = NAmanage.ScriptHub_NormalizeGameName(type(item) == "table" and item.name or "")
							if resultName ~= "" and (resultName == wantedName or resultName == wantedSlug) then
								const candidate = tonumber(item.rootPlaceId or item.placeId)
								if candidate and candidate > 0 then
									placeId = candidate
									break
								end
							end
						end
					end
					if placeId then
						break
					end
				end
			end
		end
		if placeId then
			break
		end
	end
	hub.placeIdCache[cacheKey] = placeId or false
	return placeId
end

NAmanage.ScriptHub_HydratePlaceIds = function(entries, engine, token)
	const hub = NAmanage.ScriptHub
	const queue = {}
	for _, data in entries do
		if type(data) == "table" and not NAmanage.ScriptHub_IsUniversal(data) and not NAmanage.ScriptHub_GetPlaceId(data) then
			if engine == "ScriptBlox" or engine == "RobloxScripts" then
				Insert(queue, data)
			end
		end
	end
	if #queue == 0 then
		return true
	end

	local nextIndex = 1
	local running = math.min(#queue, 4)
	for _ = 1, running do
		Spawn(function()
			while token == hub.fetchToken do
				const index = nextIndex
				nextIndex += 1
				const data = queue[index]
				if not data then
					break
				end
				local placeId
				if engine == "ScriptBlox" then
					placeId = NAmanage.ScriptHub_ResolveScriptBloxPlaceId(data)
				else
					placeId = NAmanage.ScriptHub_ResolveRobloxScriptsPlaceId(data)
				end
				if placeId then
					data.naResolvedPlaceId = placeId
				end
			end
			running -= 1
		end)
	end
	const deadline = os.clock() + 12
	while running > 0 and token == hub.fetchToken and os.clock() < deadline do
		task.wait(0.05)
	end
	return token == hub.fetchToken
end

NAmanage.ScriptHub_CleanText = function(value)
	if type(value) ~= "string" then return "" end
	local text = value:gsub("<[^>]->", " "):gsub("&nbsp;", " "):gsub("&quot;", '"'):gsub("&#39;", "'"):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&amp;", "&")
	return text:gsub("%c", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
end

NAmanage.ScriptHub_NormalizeEntry = function(value, engine)
	if type(value) ~= "table" then return nil end
	const data = table.clone(value)
	data.naProvider = engine
	data.title = NAmanage.ScriptHub_CleanText(data.title or data.name)
	if data.title == "" then data.title = "Untitled Script" end
	data.description = NAmanage.ScriptHub_CleanText(data.description)
	const game = type(data.game) == "table" and table.clone(data.game) or {}
	game.name = NAmanage.ScriptHub_CleanText(NAmanage.ScriptHub_GetGameName(data))
	data.game = game
	local author = data.author or data.creator or data.owner or data.user
	if type(author) == "table" then
		author = table.clone(author)
		if author.verified == nil then author.verified = author.isVerified == true or author.isScripterVerified == true end
		data.author = author
	end
	const stats = type(data.stats) == "table" and data.stats or {}
	const flags = type(data.flags) == "table" and data.flags or {}
	data.views = tonumber(data.views or data.viewCount or stats.views or data.viewsTotal) or 0
	data.likes = tonumber(data.likes or data.likeCount or stats.likes) or 0
	if data.mobileReady == nil then data.mobileReady = data.isMobileReady end
	if data.mobileReady == nil then data.mobileReady = flags.mobileSupported end
	if data.keySystem == nil then data.keySystem = data.isKeySystem end
	if data.isPatched == nil then data.isPatched = data.patched == true or flags.patched == true end
	if data.paid == nil then data.paid = NAmanage.ScriptHub_IsPaid(data) end
	data.updatedAt = data.updatedAt or data.lastUpdatedAt or data.lastUpdated or data.lastUpdate or data.lastBump
	const links = type(data.links) == "table" and data.links or {}
	data.pageUrl = data.scriptPageUrl or data.pageUrl or links.webpage
	if type(data.pageUrl) ~= "string" or data.pageUrl == "" then
		const slug = Services.HttpService:UrlEncode(tostring(data.slug or data._id or data.id or ""))
		if slug ~= "" then
			const roots = {
				ScriptBlox = "https://scriptblox.com/script/";
				RobloxScripts = "https://robloxscripts.com/script/";
				RoScripts = "https://roscripts.io/s/";
				RScripts = "https://rscripts.net/script/";
				HaxHell = "https://haxhell.com/scripts/";
			}
			data.pageUrl = roots[engine] and roots[engine]..slug or nil
		end
	end
	return data
end

NAmanage.ScriptHub_RequestHeaders = function(engine)
	const headers = { Accept = "application/json" }
	const key = NAmanage.ScriptHub.rsKey
	if engine == "RScripts" and type(key) == "string" and key ~= "" then
		headers.Authorization = "Bearer "..key
	end
	return headers
end

NAmanage.ScriptHub_BuildURL = function(query, page, engine)
	const hub = NAmanage.ScriptHub
	engine = engine or hub.engine
	query = tostring(query or "")
	page = math.max(math.floor(tonumber(page) or 1), 1)
	if engine == "RobloxScripts" or engine == "RScripts" then query = Sub(query, 1, 100) end
	const encoded = Services.HttpService:UrlEncode(query)
	const mode = hub.filterMode
	local url
	if engine == "RScripts" then
		if type(hub.rsKey) == "string" and hub.rsKey ~= "" then
			page = math.min(page, 200)
			url = Format("https://api.rscripts.net/v1/scripts?page=%d&limit=20&sort=newest", page)
			if mode == "keyless" then url ..= "&noKeySystem=true" end
		else
			url = Format("https://rscripts.net/api/v2/scripts?page=%d&orderBy=date&sort=desc", page)
		end
		if query ~= "" then url ..= "&q="..encoded end
	elseif engine == "RoScripts" then
		if query == "" then
			url = Format("https://api.roscripts.io/v1/scripts?page=%d&max=20&sortBy=updatedAt&order=desc", page)
		else
			url = Format("https://api.roscripts.io/v1/scripts/search?q=%s&page=%d&max=20&sortBy=accuracy&order=desc", encoded, page)
		end
		if mode == "keyless" then url ..= "&key=0" elseif mode == "key" then url ..= "&key=1" end
	elseif engine == "RobloxScripts" then
		page = math.min(page, 200)
		url = Format("https://robloxscripts.com/api/v1/scripts?page=%d&limit=24&sort=newest", page)
		if query ~= "" then url ..= "&q="..encoded end
		if mode == "key" then url ..= "&access=key" end
	elseif engine == "HaxHell" then
		url = query == "" and Format("https://haxhell.com/api/v1/scripts?page=%d&limit=24&sort=latest", page) or Format("https://haxhell.com/api/v1/search/scripts?q=%s&page=%d&limit=24&sort=latest", encoded, page)
		if mode == "keyless" then url ..= "&keySystem=false" elseif mode == "key" then url ..= "&keySystem=true" end
	else
		url = query == "" and Format("https://scriptblox.com/api/script/fetch?page=%d&max=20&sortBy=updatedAt&order=desc", page) or Format("https://scriptblox.com/api/script/search?q=%s&page=%d&max=20&sortBy=accuracy&order=desc", encoded, page)
		if mode == "keyless" then url ..= "&key=0" elseif mode == "key" then url ..= "&key=1" end
	end
	return url
end

NAmanage.ScriptHub_ParseResponse = function(decoded, requestedPage, engine)
	const hub = NAmanage.ScriptHub
	engine = engine or hub.engine
	requestedPage = math.max(math.floor(tonumber(requestedPage) or 1), 1)
	if type(decoded) ~= "table" then return {}, 1, requestedPage, true end
	const data = type(decoded.data) == "table" and decoded.data or {}
	const result = type(decoded.result) == "table" and decoded.result or {}
	const meta = type(decoded.meta) == "table" and decoded.meta or {}
	local entries = {}
	local pageInfo = {}
	if engine == "RScripts" then
		entries = type(decoded.scripts) == "table" and decoded.scripts or type(data.scripts) == "table" and data.scripts or data
		const pag = type(meta.pagination) == "table" and meta.pagination or {}
		pageInfo = type(pag.scripts) == "table" and pag.scripts or type(decoded.info) == "table" and decoded.info or meta
	elseif engine == "RoScripts" then
		entries = type(result.scripts) == "table" and result.scripts or type(data.scripts) == "table" and data.scripts or {}
		pageInfo = next(meta) and meta or result
	elseif engine == "RobloxScripts" or engine == "HaxHell" then
		entries = type(decoded.data) == "table" and decoded.data or type(decoded.scripts) == "table" and decoded.scripts or {}
		pageInfo = type(decoded.pagination) == "table" and decoded.pagination or meta
	else
		entries = type(result.scripts) == "table" and result.scripts or type(decoded.scripts) == "table" and decoded.scripts or {}
		pageInfo = result
	end
	local current = tonumber(pageInfo.page or pageInfo.currentPage) or requestedPage
	current = math.max(math.floor(current), 1)
	local total = tonumber(pageInfo.totalPages or pageInfo.pages or pageInfo.lastPage or pageInfo.maxPages or decoded.totalPages)
	const count = tonumber(pageInfo.total or pageInfo.totalItems)
	const limit = tonumber(pageInfo.limit or pageInfo.perPage or pageInfo.max)
	if not total and count and limit and limit > 0 then total = math.ceil(count / limit) end
	const known = total ~= nil
	const more = pageInfo.hasMore == true or pageInfo.hasNextPage == true or tonumber(pageInfo.nextPage) ~= nil and tonumber(pageInfo.nextPage) > current
	total = math.max(math.floor(total or current + (more and 1 or 0)), current, 1)
	if engine == "RobloxScripts" or engine == "RScripts" and type(hub.rsKey) == "string" and hub.rsKey ~= "" then
		total = math.min(total, 200)
		current = math.min(current, total)
	end
	const rows = {}
	for index, value in entries do
		const row = type(index) == "number" and NAmanage.ScriptHub_NormalizeEntry(value, engine)
		if row then
			local variants = 0
			if engine == "RobloxScripts" and row.hasMultipleScripts == true and type(row.variants) == "table" then
				for index, variant in row.variants do
					if type(variant) == "table" and ((type(variant.script) == "string" and variant.script ~= "") or (type(variant.rawScriptUrl) == "string" and variant.rawScriptUrl ~= "")) then
						const copy = table.clone(row)
						copy.id = tostring(row.id or row.slug or row.title)..":variant:"..tostring(index)
						copy._id = nil
						copy.naVariant = index
						copy.naListingTitle = row.title
						copy.title = row.title.." · "..NAmanage.ScriptHub_CleanText(variant.name or tostring(index))
						copy.script = variant.script
						copy.rawScriptUrl = variant.rawScriptUrl
						if type(variant.description) == "string" and variant.description ~= "" then copy.description = NAmanage.ScriptHub_CleanText(variant.description) end
						copy.variants = nil
						rows[#rows + 1] = copy
						variants += 1
					end
				end
			end
			if variants == 0 then rows[#rows + 1] = row end
		end
	end
	return rows, total, current, known
end

NAmanage.ScriptHub_Fetch = function(query, page)
	const hub = NAmanage.ScriptHub
	if hub.tabMode == "supported" then
		return NAmanage.ScriptHub_LoadSupported(query, page)
	end
	if hub.searching then
		return false
	end
	query = tostring(query or "")
	query = GSub(GSub(query, "^%s+", ""), "%s+$", "")
	page = math.max(math.floor(tonumber(page) or 1), 1)
	if hub.query ~= query or page == 1 then
		hub.totalPages = 1
		hub.pagesKnown = true
	end
	hub.query = query
	hub.page = page
	hub.entries = {}
	hub.loaded = false
	if hub.engine == "HaxHell" and query ~= "" and #query < 2 then
		NAmanage.ScriptHub_Message("HaxHell search requires at least 2 characters.", Color3.fromRGB(120, 85, 45))
		NAmanage.ScriptHub_UpdateControls()
		return false
	end
	NAmanage.ScriptHub_ClearImageCache()
	hub.searching = true
	hub.fetchToken += 1
	const token = hub.fetchToken
	const requestEngine = hub.engine
	const filterMode = hub.filterMode
	const spec = NAmanage.ScriptHub_MakeSearch(query, hub.searchOpts)
	NAmanage.ScriptHub_Message("Searching "..hub.engine.."...", Color3.fromRGB(65, 62, 82))
	NAmanage.ScriptHub_UpdateControls()
	SpawnCall(function()
		const url = NAmanage.ScriptHub_BuildURL(query, page, requestEngine)
		local okFetch, body, fetchErr = NAmanage.HttpGet(url, {
			timeout = 12;
			maxAttempts = 2;
			Headers = NAmanage.ScriptHub_RequestHeaders(requestEngine);
		})
		if token ~= hub.fetchToken then
			return
		end
		if not okFetch or type(body) ~= "string" or body == "" then
			hub.searching = false
			NAmanage.ScriptHub_Message("Request failed: "..tostring(fetchErr or "empty response"), Color3.fromRGB(120, 55, 65))
			NAmanage.ScriptHub_UpdateControls()
			return
		end
		local okDecode, decoded = pcall(Services.HttpService.JSONDecode, Services.HttpService, body)
		if not okDecode or type(decoded) ~= "table" then
			hub.searching = false
			NAmanage.ScriptHub_Message("Invalid API response", Color3.fromRGB(120, 55, 65))
			NAmanage.ScriptHub_UpdateControls()
			return
		end
		if decoded.error ~= nil or decoded.success == false or type(decoded.message) == "string" and decoded.result == nil and decoded.data == nil and decoded.scripts == nil then
			hub.searching = false
			local message = type(decoded.error) == "table" and decoded.error.message or decoded.error or decoded.message or "unknown error"
			NAmanage.ScriptHub_Message("API error: "..tostring(message), Color3.fromRGB(120, 55, 65))
			NAmanage.ScriptHub_UpdateControls()
			return
		end
		const rows, totalPages, currentPage, pagesKnown = NAmanage.ScriptHub_ParseResponse(decoded, page, requestEngine)
		const entries = {}
		for _, row in rows do
			if NAmanage.ScriptHub_PassesFilter(row, filterMode, spec.hidePaid) and NAmanage.ScriptHub_PassesSearch(row, spec) then
				Insert(entries, row)
			end
		end
		if not NAmanage.ScriptHub_HydratePlaceIds(entries, requestEngine, token) or token ~= hub.fetchToken then
			return
		end
		hub.entries = entries
		hub.totalPages = totalPages
		hub.pagesKnown = pagesKnown
		hub.page = math.clamp(currentPage, 1, totalPages)
		hub.loaded = true
		hub.searching = false
		NAmanage.ScriptHub_Render()
	end)
	return true
end

NAmanage.ScriptHub_SearchInput = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	const query = ui and ui.searchBox and ui.searchBox.Text or ""
	NAmanage.ScriptHub_CloseSearchOptions()
	NAmanage.ScriptHub_CloseEngineDropdown()
	if hub.tabMode == "saved" then
		return NAmanage.ScriptHub_LoadSaved(query, 1)
	end
	return NAmanage.ScriptHub_Fetch(query, 1)
end

NAmanage.ScriptHub_AddSearchOptions = function(ui)
	if ui.options or not ui.searchRow or ui.search.Parent ~= ui.searchRow or ui.searchBox.Parent ~= ui.searchRow then
		return
	end
	const width = 62
	const gap = 5
	const pos = ui.search.Position
	const button = NAmanage.ScriptHub_CreateActionButton(ui.searchRow, "Options", width, Color3.fromRGB(31, 32, 42))
	button.Name = "SearchOptions"
	button.Size = UDim2.new(0, width, ui.search.Size.Y.Scale, ui.search.Size.Y.Offset)
	button.AnchorPoint = Vector2.new(1, ui.search.AnchorPoint.Y)
	button.Position = UDim2.new(pos.X.Scale, pos.X.Offset - gap - ui.search.Size.X.Offset * ui.search.AnchorPoint.X, pos.Y.Scale, pos.Y.Offset)
	const size = ui.searchBox.Size
	ui.searchBox.Size = UDim2.new(size.X.Scale, size.X.Offset - width - gap, size.Y.Scale, size.Y.Offset)
	ui.searchBox.TextTruncate = Enum.TextTruncate.AtEnd
	ui.options = button
end

NAmanage.ScriptHub_ToggleSearchOptions = function()
	const hub = NAmanage.ScriptHub
	const ui = hub.ui or NAmanage.ScriptHub_GetUI()
	if hub.searchMenu then
		NAmanage.ScriptHub_CloseSearchOptions()
		return
	end
	if hub.searching or not (ui and ui.options and ui.frame) then return end
	NAmanage.ScriptHub_CloseEngineDropdown()
	const draft = table.clone(hub.searchOpts)
	const layer = InstanceNew("TextButton", ui.frame)
	layer.Name = "SearchOptionsDismiss"
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.Text = ""
	layer.AutoButtonColor = false
	layer.Selectable = false
	layer.ZIndex = 209
	layer.MouseButton1Click:Connect(NAmanage.ScriptHub_CloseSearchOptions)
	hub.searchMenu = layer
	const menu = InstanceNew("Frame", layer)
	menu.Name = "SearchOptionsMenu"
	menu.Active = true
	menu.AnchorPoint = Vector2.new(1, 0)
	menu.Position = UDim2.new(1, -14, 0, 120)
	menu.Size = UDim2.new(1, -28, 0, hub.tabMode == "public" and 170 or 138)
	menu.BorderSizePixel = 0
	menu.BackgroundColor3 = Color3.fromRGB(20, 21, 28)
	menu.ZIndex = 210
	InstanceNew("UICorner", menu).CornerRadius = UDim.new(0, 6)
	const stroke = InstanceNew("UIStroke", menu)
	stroke.Name = "UIStroker"
	stroke.Color = NAUISTROKER or Color3.fromRGB(155, 100, 255)
	stroke.Transparency = 0.22
	InstanceNew("UISizeConstraint", menu).MaxSize = Vector2.new(350, 170)
	const modes = { "all", "game", "script" }
	const picks = {}
	const function updateMode()
		for index, button in picks do
			NAmanage.ScriptHub_UpdateTabButton(button, draft.mode == modes[index])
		end
	end
	for index, label in { "Any Match", "Exact Game", "Exact Script" } do
		const button = NAmanage.ScriptHub_CreateActionButton(menu, label, nil, Color3.fromRGB(31, 32, 42))
		button.Name = "Mode_"..modes[index]
		button.Size = UDim2.new(1 / 3, -10, 0, 26)
		button.Position = UDim2.new((index - 1) / 3, 8, 0, 8)
		button.ZIndex = 211
		picks[index] = button
		button.MouseButton1Click:Connect(function()
			draft.mode = modes[index]
			updateMode()
		end)
	end
	updateMode()
	const function input(name, labelText, value, y)
		const label = InstanceNew("TextLabel", menu)
		label.Name = name.."Label"
		label.Position = UDim2.fromOffset(8, y)
		label.Size = UDim2.fromOffset(70, 26)
		label.BackgroundTransparency = 1
		label.FontFace = ui.searchBox.FontFace
		label.TextSize = 12
		label.TextColor3 = Color3.fromRGB(206, 209, 220)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = labelText
		label.ZIndex = 211
		const box = InstanceNew("TextBox", menu)
		box.Name = name
		box.Position = UDim2.fromOffset(78, y)
		box.Size = UDim2.new(1, -86, 0, 26)
		box.BorderSizePixel = 0
		box.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
		box.ClearTextOnFocus = false
		box.FontFace = ui.searchBox.FontFace
		box.TextSize = 12
		box.TextColor3 = Color3.fromRGB(232, 234, 242)
		box.PlaceholderColor3 = Color3.fromRGB(161, 165, 181)
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextTruncate = Enum.TextTruncate.AtEnd
		box.PlaceholderText = "Comma-separated terms"
		box.Text = value
		box.ZIndex = 211
		const pad = InstanceNew("UIPadding", box)
		pad.PaddingLeft = UDim.new(0, 7)
		pad.PaddingRight = UDim.new(0, 7)
		InstanceNew("UICorner", box).CornerRadius = UDim.new(0, 5)
		return box
	end
	const include = input("IncludeKeywords", "Include any", draft.include, 40)
	const exclude = input("ExcludeKeywords", "Exclude any", draft.exclude, 72)
	if hub.tabMode == "public" then
		const paid = NAmanage.ScriptHub_CreateActionButton(menu, "Hide Paid", nil, Color3.fromRGB(31, 32, 42))
		paid.Name = "HidePaid"
		paid.Size = UDim2.new(1, -16, 0, 26)
		paid.Position = UDim2.fromOffset(8, 104)
		paid.ZIndex = 211
		const function updatePaid()
			paid.Text = draft.hidePaid and "Hide paid: On" or "Hide paid: Off"
			NAmanage.ScriptHub_UpdateTabButton(paid, draft.hidePaid)
		end
		paid.MouseButton1Click:Connect(function()
			draft.hidePaid = not draft.hidePaid
			updatePaid()
		end)
		updatePaid()
	end
	const reset = NAmanage.ScriptHub_CreateActionButton(menu, "Reset", 76, Color3.fromRGB(31, 32, 42))
	reset.Position = UDim2.new(0, 8, 1, -34)
	reset.Size = UDim2.fromOffset(76, 26)
	reset.ZIndex = 211
	const apply = NAmanage.ScriptHub_CreateActionButton(menu, "Apply", 76, Color3.fromRGB(72, 54, 104))
	apply.Position = UDim2.new(1, -84, 1, -34)
	apply.Size = UDim2.fromOffset(76, 26)
	apply.ZIndex = 211
	const function save(opts)
		NAmanage.ScriptHub_CloseSearchOptions()
		hub.searchOpts = NAmanage.NASettingsSet("scriptHubSearch", opts) or opts
		NAmanage.ScriptHub_UpdateHeader()
		NAmanage.ScriptHub_SearchInput()
	end
	reset.MouseButton1Click:Connect(function()
		save({ mode = "all", include = "", exclude = "", hidePaid = hub.tabMode ~= "public" and draft.hidePaid })
	end)
	apply.MouseButton1Click:Connect(function()
		draft.include = include.Text
		draft.exclude = exclude.Text
		save(draft)
	end)
end

NAmanage.ScriptHub_RequestPage = function(page)
	const hub = NAmanage.ScriptHub
	if hub.searching then
		return
	end
	page = math.clamp(math.floor(tonumber(page) or hub.page), 1, math.max(hub.totalPages, 1))
	if page ~= hub.page then
		if hub.tabMode == "supported" then
			NAmanage.ScriptHub_LoadSupported(hub.query, page)
		elseif hub.tabMode == "saved" then
			NAmanage.ScriptHub_LoadSaved(hub.query, page)
		else
			NAmanage.ScriptHub_Fetch(hub.query, page)
		end
	end
end

NAmanage.ScriptHub_Init = function()
	const hub = NAmanage.ScriptHub
	const ui = NAmanage.ScriptHub_GetUI()
	if not (ui and ui.frame and ui.container and ui.results and ui.searchBox and ui.search and ui.engine and ui.publicTab and ui.supportedTab and ui.savedTab) then
		return false
	end
	if hub.ready and hub.boundFrame == ui.frame then
		return true
	end
	hub.boundFrame = ui.frame
	hub.ready = true
	hub.searchOpts = hub.searchOpts or NAmanage.NASettingsGet("scriptHubSearch")
	NAmanage.ScriptHub_CloseSearchOptions()
	NAmanage.ScriptHub_AddSearchOptions(ui)
	NAlib.disconnect("NAScriptHub")
	if ui.options then
		NAlib.connect("NAScriptHub", ui.options.MouseButton1Click:Connect(NAmanage.ScriptHub_ToggleSearchOptions))
		NAlib.connect("NAScriptHub", ui.frame:GetPropertyChangedSignal("Visible"):Connect(function()
			if not ui.frame.Visible then NAmanage.ScriptHub_CloseSearchOptions() end
		end))
	end
	NAlib.connect("NAScriptHub", ui.publicTab.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_SetTab("public")
	end))
	NAlib.connect("NAScriptHub", ui.supportedTab.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_SetTab("supported")
	end))
	NAlib.connect("NAScriptHub", ui.savedTab.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_SetTab("saved")
	end))
	NAlib.connect("NAScriptHub", ui.engine.MouseButton1Click:Connect(function()
		NAmanage.ScriptHub_ToggleEngineDropdown()
	end))
	NAlib.connect("NAScriptHub", ui.search.MouseButton1Click:Connect(NAmanage.ScriptHub_SearchInput))
	NAlib.connect("NAScriptHub", ui.searchBox.FocusLost:Connect(function(enterPressed)
		if enterPressed then
			NAmanage.ScriptHub_SearchInput()
		end
	end))
	if ui.first then
		NAlib.connect("NAScriptHub", ui.first.MouseButton1Click:Connect(function() NAmanage.ScriptHub_RequestPage(1) end))
	end
	if ui.prev then
		NAlib.connect("NAScriptHub", ui.prev.MouseButton1Click:Connect(function() NAmanage.ScriptHub_RequestPage(hub.page - 1) end))
	end
	if ui.next then
		NAlib.connect("NAScriptHub", ui.next.MouseButton1Click:Connect(function() NAmanage.ScriptHub_RequestPage(hub.page + 1) end))
	end
	if ui.last then
		NAlib.connect("NAScriptHub", ui.last.MouseButton1Click:Connect(function() NAmanage.ScriptHub_RequestPage(hub.totalPages) end))
	end
	if ui.filter then
		NAlib.connect("NAScriptHub", ui.filter.MouseButton1Click:Connect(function()
			if hub.searching then
				return
			end
			if hub.tabMode == "supported" then
				const index = table.find(hub.catalogModes, hub.catalogMode) or 1
				hub.catalogMode = hub.catalogModes[index % #hub.catalogModes + 1]
				NAmanage.ScriptHub_UpdateHeader()
				NAmanage.ScriptHub_LoadSupported(hub.query, 1)
				return
			end
			if hub.tabMode == "saved" then
				return
			end
			const index = table.find(hub.filterModes, hub.filterMode) or 1
			hub.filterMode = hub.filterModes[index % #hub.filterModes + 1]
			NAmanage.ScriptHub_CloseEngineDropdown()
			NAmanage.ScriptHub_Fetch(hub.query, 1)
		end))
	end
	NAmanage.ScriptHub_EnsureImageFolder()
	NAmanage.ScriptHub_UpdateHeader()
	NAmanage.ScriptHub_ApplyResponsive(false)
	NAmanage.ScriptHub_SaveFrameSize = function()
		NAmanage.ExecutorWindowSizing.Save(ui.frame, "NAScriptHubSavedSizeX", "NAScriptHubSavedSizeY")
	end
	NAlib.disconnect("NAScriptHubResponsive")
	NAlib.connect("NAScriptHubResponsive", ui.frame:GetPropertyChangedSignal("Size"):Connect(NAmanage.ScriptHub_SaveFrameSize))
	NAlib.connect("NAScriptHubResponsive", ui.frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		const changed = NAmanage.ScriptHub_UpdateResponsiveLayout()
		if changed and #hub.entries > 0 and hub.rendering ~= true then
			Defer(NAmanage.ScriptHub_Render)
		end
	end))
	if Services.Workspace and Services.Workspace.CurrentCamera then
		NAlib.connect("NAScriptHubResponsive", Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			Defer(function()
				if ui.frame and ui.frame.Parent then
					NAmanage.ScriptHub_ApplyResponsive(true)
				end
			end)
		end))
	end
	if NAStuff and NAStuff.NASCREENGUI then
		NAlib.connect("NAScriptHubResponsive", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			Defer(function()
				if ui.frame and ui.frame.Parent then
					NAmanage.ScriptHub_ApplyResponsive(true)
				end
			end)
		end))
	end
	if NAUIMANAGER and NAUIMANAGER.AUTOSCALER then
		NAlib.connect("NAScriptHubResponsive", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(function()
			Defer(function()
				if ui.frame and ui.frame.Parent then
					NAmanage.ScriptHub_ApplyResponsive(true)
				end
			end)
		end))
	end
	if hub.loaded then
		NAmanage.ScriptHub_Render()
	else
		NAmanage.ScriptHub_Message(hub.tabMode == "supported" and "Open this tab to load the NA script catalog." or hub.tabMode == "saved" and "Save a public-hub result to keep it here." or "Search or open the hub to load the latest scripts.", Color3.fromRGB(65, 62, 82))
	end
	return true
end

NAmanage.ScriptHub_Toggle = function()
	const frame = NAUIMANAGER and NAUIMANAGER.ScriptHubFrame
	if not frame then
		DoNotif("Script Hub UI unavailable.", 3, "Script Hub")
		return false
	end
	if not NAmanage.ScriptHub_Init() then
		DoNotif("Script Hub failed to initialize.", 3, "Script Hub")
		return false
	end
	if NAgui.isWindowOpen(frame) then
		NAmanage.ScriptHub_CloseSearchOptions()
		NAgui.closeWindow(frame)
		return true
	end
	NAgui.setWindowVisible(frame, true)
	if NAmanage.OnUIWindowShown then
		pcall(NAmanage.OnUIWindowShown, frame)
	end
	if not NAmanage.ScriptHub.loaded and not NAmanage.ScriptHub.searching then
		if NAmanage.ScriptHub.tabMode == "supported" then
			NAmanage.ScriptHub_LoadSupported(NAmanage.ScriptHub.query, 1)
		elseif NAmanage.ScriptHub.tabMode == "saved" then
			NAmanage.ScriptHub_LoadSaved(NAmanage.ScriptHub.query, 1)
		else
			NAmanage.ScriptHub_Fetch(NAmanage.ScriptHub.query, 1)
		end
	end
	return true
end

do
	const perf = NAStuff and NAStuff.StartupPerformance
	if type(perf) == "table" then
		perf.uiManagerElapsed = os.clock() - uiManagerBuildStart
	end
	pcall(function()
		const probe = NAmanage.GetExternalLagProbe and NAmanage.GetExternalLagProbe()
		if type(probe) == "table" and type(probe.mark) == "function" then
			probe.mark("ui_manager_done")
		end
	end)
end

NAmanage.EnsurePluginsWindow = NAmanage.EnsurePluginsWindow or function()
	const frame = NAUIMANAGER and NAUIMANAGER.PluginsFrame
	if not frame then
		return nil
	end
	if NAUIMANAGER then
		NAUIMANAGER.PluginsContainer = frame:FindFirstChild("Container")
		NAUIMANAGER.PluginsList = NAUIMANAGER.PluginsContainer and NAUIMANAGER.PluginsContainer:FindFirstChild("List")
		NAUIMANAGER.PluginsFilter = NAUIMANAGER.PluginsContainer and NAUIMANAGER.PluginsContainer:FindFirstChild("Filter")
		const container = NAUIMANAGER.PluginsContainer
		const list = NAUIMANAGER.PluginsList
		if list then
			const modern = container and container:GetAttribute("NAPluginsDesk") == true
			list.ScrollingDirection = modern and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.XY
			if NAmanage.CreateCustomScrollbar then
				NAmanage.CreateCustomScrollbar(list)
				if not modern then NAmanage.CreateCustomScrollbar(list, { axis = "X" }) end
			end
		end
	end
	return frame
end

NAmanage.EnsurePluginsWindow()

do
	const cursors = {}
	originalIO.resizeCursors = function(key)
		const asset = cursors[key] or NAmanage.getNAImageAsset(key)
		if asset then cursors[key] = asset end
		return asset or ""
	end
end

resizeXY = {
	Top = {
		Vector2.new(0, -1),
		Vector2.new(0, -1),
		"ResizeVertical"
	},
	Bottom = {
		Vector2.new(0, 1),
		Vector2.new(0, 0),
		"ResizeVertical"
	},
	Left = {
		Vector2.new(-1, 0),
		Vector2.new(1, 0),
		"ResizeHorizontal"
	},
	Right = {
		Vector2.new(1, 0),
		Vector2.new(0, 0),
		"ResizeHorizontal"
	},
	TopLeft = {
		Vector2.new(-1, -1),
		Vector2.new(1, -1),
		"ResizeDiagonal2"
	},
	TopRight = {
		Vector2.new(1, -1),
		Vector2.new(0, -1),
		"ResizeDiagonal1"
	},
	BottomLeft = {
		Vector2.new(-1, 1),
		Vector2.new(1, 0),
		"ResizeDiagonal1"
	},
	BottomRight = {
		Vector2.new(1, 1),
		Vector2.new(0, 0),
		"ResizeDiagonal2"
	}
};

NAmanage.IsLegacyCommandUI = function()
	return type(NAStuff) == "table" and NAStuff.LegacyCommandUI == true
end

NAmanage.ApplyCmdAutofillFrameMode = function(frame, legacy)
	if not (frame and frame:IsA("GuiObject")) then
		return
	end
	legacy = legacy == true
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.BackgroundTransparency = 1
	frame.Size = legacy and UDim2.new(0.5, 0, 0, 28) or UDim2.new(1, -16, 0, 32)
	frame.Position = legacy and UDim2.new(0.5, 0, 0.82, 0) or UDim2.new(0.5, 0, 0, 0)
	frame.ZIndex = legacy and 1 or 19

	const inputObj = frame:FindFirstChild("Input")
	if inputObj and inputObj:IsA("TextButton") then
		inputObj.TextWrapped = legacy
		inputObj.TextSize = legacy and 18 or 13
		inputObj.TextScaled = legacy
		inputObj.TextColor3 = legacy and Color3.fromRGB(235, 235, 245) or Color3.fromRGB(232, 232, 236)
		inputObj.TextXAlignment = legacy and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
		inputObj.FontFace = legacy
			and Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
			or Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
		inputObj.ZIndex = legacy and 2 or 22
		inputObj.AnchorPoint = legacy and Vector2.new(0, 0.5) or Vector2.new(0.5, 0.5)
		inputObj.BackgroundTransparency = 1
		inputObj.Size = legacy and UDim2.new(1, 0, 1, -5) or UDim2.new(1, 0, 1, 0)
		inputObj.Position = legacy and UDim2.new(0, 0, 0.5, 0) or UDim2.new(0.5, 0, 0.5, 0)
		inputObj.AutoButtonColor = legacy == true
		const inputPadding = inputObj:FindFirstChildOfClass("UIPadding")
		if inputPadding then
			inputPadding.PaddingLeft = legacy and UDim.new(0, 0) or UDim.new(0, 16)
			inputPadding.PaddingRight = legacy and UDim.new(0, 0) or UDim.new(0, 14)
		end
	end

	const background = frame:FindFirstChild("Background")
	if background and background:IsA("GuiObject") then
		background.ZIndex = legacy and 1 or 20
	end
	const visual = background and background:FindFirstChild("Horizontal")
	if visual and visual:IsA("GuiObject") then
		visual.BackgroundColor3 = legacy and Color3.fromRGB(45, 45, 50) or Color3.fromRGB(24, 24, 27)
		visual.BackgroundTransparency = legacy and 0.3 or 0.2
		visual.ZIndex = legacy and 1 or 20
		const corner = visual:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0, 6)
		end
		const gradient = visual:FindFirstChildOfClass("UIGradient")
		if gradient then
			gradient.Color = legacy and ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 50, 55)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 45))
			}) or ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 30, 34)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(19, 19, 22))
			})
		end
		const outline = visual:FindFirstChild("ItemOutline")
		if outline and outline:IsA("UIStroke") then
			outline.Enabled = not legacy
			outline.Transparency = 0.76
		end
		const line = visual:FindFirstChild("SelectionLine")
		if line and line:IsA("GuiObject") then
			line.Visible = not legacy
			line.BackgroundTransparency = 0.42
		end
	end
end

NAmanage.ApplyCommandPredictionMode = function(legacy)
	if not predictionInput then
		return
	end
	legacy = legacy == true
	const inputObj = NAUIMANAGER and NAUIMANAGER.cmdInput
	if inputObj then
		predictionInput.AnchorPoint = inputObj.AnchorPoint
		predictionInput.Position = inputObj.Position
		predictionInput.Size = inputObj.Size
		predictionInput.TextWrapped = inputObj.TextWrapped
		predictionInput.TextScaled = inputObj.TextScaled
		predictionInput.TextSize = inputObj.TextSize
		predictionInput.TextXAlignment = inputObj.TextXAlignment
		predictionInput.FontFace = inputObj.FontFace
	end
	predictionInput.TextEditable = false
	predictionInput.Active = false
	predictionInput.Selectable = false
	predictionInput.BackgroundTransparency = 1
	predictionInput.PlaceholderText = ""
	if legacy then
		predictionInput.TextTransparency = 1
		predictionInput.TextColor3 = Color3.fromRGB(180, 180, 180)
		predictionInput.ZIndex = (inputObj and inputObj.ZIndex or 2) + 1
		predictionInput.Visible = true
	else
		predictionInput.TextTransparency = 0.55
		predictionInput.TextColor3 = Color3.fromRGB(155, 155, 164)
		predictionInput.ZIndex = math.max(1, (inputObj and inputObj.ZIndex or 23) - 1)
		if type(NAmanage.SyncCmdPredictionVisual) == "function" then
			NAmanage.SyncCmdPredictionVisual()
		else
			predictionInput.Visible = false
		end
	end
end

NAmanage.ApplyCommandUIMode = function(opts)
	opts = type(opts) == "table" and opts or {}
	const legacy = NAmanage.IsLegacyCommandUI()
	const bar = NAUIMANAGER and NAUIMANAGER.cmdBar
	const centerBar = NAUIMANAGER and NAUIMANAGER.centerBar
	const inputObj = NAUIMANAGER and NAUIMANAGER.cmdInput
	const leftFill = NAUIMANAGER and NAUIMANAGER.leftFill
	const rightFill = NAUIMANAGER and NAUIMANAGER.rightFill
	const autofill = NAUIMANAGER and NAUIMANAGER.cmdAutofill
	if not (bar and centerBar and inputObj and leftFill and rightFill and autofill) then
		return false
	end

	pcall(function()
		bar:SetAttribute("NACommandUIMode", legacy and "Legacy" or "Modern")
	end)
	bar.Size = legacy and UDim2.new(1, 0, 0, 30) or UDim2.new(1, 0, 0, 40)
	bar.Position = legacy and UDim2.new(0.5, 0, 0.5, -20) or UDim2.new(0.5, 0, 0.5, 0)

	centerBar.ZIndex = legacy and 2 or 20
	centerBar.AnchorPoint = Vector2.new(0.5, 0.5)
	centerBar.Position = UDim2.new(0.5, 0, 0.5, 0)
	centerBar.Size = legacy and UDim2.new(0, 280, 1, 10) or UDim2.new(0, 480, 1, 0)
	centerBar.BackgroundTransparency = 1
	centerBar.ClipsDescendants = not legacy

	const shell = centerBar:FindFirstChild("Horizontal")
	if shell and shell:IsA("GuiObject") then
		shell.ZIndex = legacy and 2 or 20
		shell.BackgroundColor3 = legacy and Color3.fromRGB(40, 40, 45) or Color3.fromRGB(13, 13, 15)
		shell.BackgroundTransparency = legacy and 0.2 or 0.04
		const corner = shell:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0, legacy and 8 or 6)
		end
		const gradient = shell:FindFirstChildOfClass("UIGradient")
		if gradient then
			gradient.Color = legacy and ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 45, 50)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 40))
			}) or ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 23)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 12))
			})
		end
		const outline = shell:FindFirstChild("CmdOutline")
		if outline and outline:IsA("UIStroke") then
			outline.Enabled = not legacy
			outline.Transparency = NAStuff.cmdBarSelected == true and 0.18 or 0.58
		end
	end

	inputObj.Active = not legacy
	inputObj.ZIndex = legacy and 2 or 23
	inputObj.TextWrapped = legacy
	inputObj.TextSize = legacy and 20 or 13
	inputObj.TextScaled = legacy
	inputObj.TextXAlignment = legacy and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	inputObj.TextColor3 = legacy and Color3.fromRGB(245, 245, 255) or Color3.fromRGB(246, 246, 248)
	inputObj.FontFace = legacy
		and Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)
		or Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal)
	inputObj.AnchorPoint = legacy and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
	inputObj.Size = legacy and UDim2.new(1, -10, 0.7, 0) or UDim2.new(1, -207, 1, 0)
	inputObj.Position = legacy and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 43, 0.5, 0)
	inputObj.ClearTextOnFocus = legacy
	NAStuff.defaultCmdClear = legacy
	inputObj.PlaceholderColor3 = legacy and Color3.fromRGB(178, 178, 178) or Color3.fromRGB(130, 130, 138)
	const inputPadding = inputObj:FindFirstChildOfClass("UIPadding")
	if inputPadding then
		inputPadding.PaddingLeft = UDim.new(0, 0)
		inputPadding.PaddingRight = UDim.new(0, 0)
	end

	for _, name in { "Prompt", "EnterHint", "TabHint" } do
		const obj = centerBar:FindFirstChild(name)
		if obj and obj:IsA("GuiObject") then
			obj.Visible = not legacy
		end
	end

	leftFill.AnchorPoint = Vector2.new(0, 0.5)
	leftFill.Size = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0)
	leftFill.Position = legacy and UDim2.new(0, 0, 0.5, 0) or UDim2.new(0.5, -240, 0.5, 0)
	leftFill.Visible = legacy
	const leftVisual = leftFill:FindFirstChild("Horizontal")
	if leftVisual and leftVisual:IsA("GuiObject") then
		leftVisual.BackgroundColor3 = legacy and Color3.fromRGB(40, 40, 45) or Color3.fromRGB(255, 255, 255)
		leftVisual.BackgroundTransparency = legacy and 0.2 or 1
		leftVisual.Size = legacy and UDim2.new(1.005, 0, 1, 0) or UDim2.new(1, 0, 1, 0)
	end

	rightFill.AnchorPoint = Vector2.new(1, 0.5)
	rightFill.Size = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0)
	rightFill.Position = legacy and UDim2.new(1, 0, 0.5, 0) or UDim2.new(0.5, 240, 0.5, 0)
	rightFill.Visible = legacy
	const rightVisual = rightFill:FindFirstChild("Horizontal")
	if rightVisual and rightVisual:IsA("GuiObject") then
		rightVisual.BackgroundColor3 = legacy and Color3.fromRGB(40, 40, 45) or Color3.fromRGB(255, 255, 255)
		rightVisual.BackgroundTransparency = legacy and 0.2 or 1
		rightVisual.Size = legacy and UDim2.new(1.005, 0, 1, 0) or UDim2.new(1, 0, 1, 0)
		rightVisual.Position = legacy and UDim2.new(-0.005, 0, 0, 0) or UDim2.new(0, 0, 0, 0)
	end

	autofill.CanvasSize = legacy and UDim2.new(0, 0, 5, 0) or UDim2.new(0, 0, 0, 0)
	autofill.ScrollingEnabled = false
	autofill.BackgroundColor3 = legacy and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(12, 12, 14)
	autofill.Selectable = false
	autofill.AnchorPoint = legacy and Vector2.new(0.5, 0) or Vector2.new(0.5, 1)
	autofill.Size = legacy and UDim2.new(1, 0, 0, 150) or UDim2.new(0, 480, 0, 56)
	autofill.Position = legacy and UDim2.new(0.5, 0, -6.5, 15) or UDim2.new(0.5, 0, 0, -10)
	autofill.BackgroundTransparency = 1
	autofill.BorderSizePixel = 0
	autofill.ScrollBarThickness = legacy and 12 or 0
	autofill.ClipsDescendants = not legacy
	autofill.ZIndex = legacy and 1 or 18
	const autofillCorner = autofill:FindFirstChildOfClass("UICorner")
	if autofillCorner then
		autofillCorner.CornerRadius = UDim.new(0, legacy and 0 or 6)
	end
	const autofillOutline = autofill:FindFirstChild("AutofillOutline")
	if autofillOutline and autofillOutline:IsA("UIStroke") then
		autofillOutline.Enabled = not legacy
		autofillOutline.Transparency = 1
	end
	const autofillPadding = autofill:FindFirstChildOfClass("UIPadding")
	if autofillPadding then
		const amount = legacy and 0 or 8
		autofillPadding.PaddingTop = UDim.new(0, amount)
		autofillPadding.PaddingBottom = UDim.new(0, amount)
		autofillPadding.PaddingLeft = UDim.new(0, amount)
		autofillPadding.PaddingRight = UDim.new(0, amount)
	end
	const layout = autofill:FindFirstChildOfClass("UIListLayout")
	if layout then
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.Padding = UDim.new(0, legacy and 5 or 6)
		layout.VerticalAlignment = legacy and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		layout.SortOrder = Enum.SortOrder.LayoutOrder
	end

	if NAUIMANAGER.cmdExample then
		NAmanage.ApplyCmdAutofillFrameMode(NAUIMANAGER.cmdExample, legacy)
	end
	const pool = NAStuff and NAStuff.CmdAutofillPool
	if type(pool) == "table" then
		for i = 1, #pool do
			NAmanage.ApplyCmdAutofillFrameMode(pool[i], legacy)
		end
	end

	fillSizes = {
		right = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0),
		left = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0)
	}
	cmdBarExpandedSize = legacy and UDim2.new(0, 280, 1, 10) or UDim2.new(0, 480, 1, 0)
	NAStuff.cmdAutofillLimit = legacy and 5 or (NAStuff.cmdAutofillLimit or 5)
	NAStuff.cmdAutofillRowHeight = legacy and 28 or (NAStuff.cmdAutofillRowHeight or 32)
	NAmanage.ApplyCommandPredictionMode(legacy)

	if not legacy and type(NAmanage.PositionCmdBarAtViewportCenter) == "function" and opts.skipPosition ~= true then
		NAmanage.PositionCmdBarAtViewportCenter()
	end
	if type(NAmanage.ApplyCmdAutofillVisibility) == "function" then
		NAmanage.ApplyCmdAutofillVisibility({ refresh = false })
	else
		autofill.Visible = legacy and NAStuff.HideCmdAutofill ~= true or false
	end
	return true
end

NAmanage.SetLegacyCommandUI = function(enabled, opts)
	opts = type(opts) == "table" and opts or {}
	const active = NAmanage.isCmdBarActive and NAmanage.isCmdBarActive() == true
	NAStuff.LegacyCommandUI = enabled == true
	if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
		pcall(NAmanage.NASettingsSet, "legacyCommandUI", NAStuff.LegacyCommandUI)
	end
	NAmanage.ApplyCommandUIMode()
	if active and type(NAgui.barSelect) == "function" then
		NAgui.barSelect(0)
		if type(NAgui.autoFILLLL) == "function" then
			Delay(0, NAgui.autoFILLLL)
		end
	elseif type(NAgui.barDeselect) == "function" then
		NAgui.barDeselect(0)
	end
	if opts.notify == true then
		DoNotif("Legacy command input + autofill "..(NAStuff.LegacyCommandUI and "enabled" or "disabled"), 2)
	end
	return NAStuff.LegacyCommandUI
end

NAmanage.ApplyCommandUIMode({ skipPosition = true })

do
	const legacy = NAmanage.IsLegacyCommandUI()
	const fallbackFillSize = legacy and UDim2.new(0.5, -140, 1, 0) or UDim2.new(0, 0, 1, 0)
	const rightFill = NAUIMANAGER and NAUIMANAGER.rightFill
	const leftFill = NAUIMANAGER and NAUIMANAGER.leftFill
	fillSizes = {
		right = rightFill and rightFill.Size or fallbackFillSize,
		left = leftFill and leftFill.Size or fallbackFillSize
	}
	const centerBar = NAUIMANAGER and NAUIMANAGER.centerBar
	cmdBarExpandedSize = legacy and UDim2.new(0, 280, 1, 10) or (centerBar and centerBar.Size or UDim2.new(0, 480, 1, 0))
end
NAmanage.PositionCmdBarAtViewportCenter = function()
	const bar = NAUIMANAGER and NAUIMANAGER.cmdBar
	if not (bar and bar:IsA("GuiObject")) then return end
	if NAmanage.IsLegacyCommandUI and NAmanage.IsLegacyCommandUI() then
		bar.Size = UDim2.new(1, 0, 0, 30)
		bar.Position = UDim2.new(0.5, 0, 0.5, -20)
		cmdBarExpandedSize = UDim2.new(0, 280, 1, 10)
		NAStuff.cmdAutofillLimit = 5
		NAStuff.cmdAutofillRowHeight = 28
		const centerBar = NAUIMANAGER and NAUIMANAGER.centerBar
		if centerBar and NAStuff.cmdBarSelected == true then
			centerBar.Size = cmdBarExpandedSize
		end
		return
	end
	const camera = Services.Workspace and Services.Workspace.CurrentCamera
	const viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
	local uiScale = 1
	if NAUIMANAGER.AUTOSCALER and tonumber(NAUIMANAGER.AUTOSCALER.Scale) then
		uiScale = math.max(tonumber(NAUIMANAGER.AUTOSCALER.Scale), 0.01)
	end
	const availableWidth = math.max(280, math.floor(((viewport.X - 24) / uiScale) + 0.5))
	const barWidth = math.min(480, availableWidth)
	cmdBarExpandedSize = UDim2.new(0, barWidth, 1, 0)
	const centerBar = NAUIMANAGER.centerBar
	if centerBar and (NAStuff.cmdBarSelected == true or centerBar.Size.X.Offset > 1) then
		centerBar.Size = cmdBarExpandedSize
	end

	const touchOnly = Services.UserInputService and Services.UserInputService.TouchEnabled
		and not Services.UserInputService.KeyboardEnabled and not Services.UserInputService.MouseEnabled
	const mobileLayout = IsOnMobile == true or touchOnly
	const compactMobile = mobileLayout and viewport.Y < 620
	const suggestionLimit = compactMobile and 3 or 5
	const suggestionRowHeight = compactMobile and 40 or 32
	NAStuff.cmdAutofillLimit = suggestionLimit
	NAStuff.cmdAutofillRowHeight = suggestionRowHeight
	const autofill = NAUIMANAGER.cmdAutofill
	if autofill and autofill:IsA("GuiObject") then
		const visibleCount = math.clamp(tonumber(NAStuff.cmdAutofillVisibleCount) or 1, 1, suggestionLimit)
		const autofillHeight = 16 + (visibleCount * suggestionRowHeight) + ((visibleCount - 1) * 6)
		autofill.Size = UDim2.new(0, barWidth, 0, autofillHeight)
	end
	if centerBar then
		const tabHint = centerBar:FindFirstChild("TabHint")
		const input = centerBar:FindFirstChild("Input")
		if tabHint and tabHint:IsA("TextLabel") then
			tabHint.Text = "TAB  AUTOFILL"
			tabHint.Visible = not mobileLayout
		end
		const function layoutCmdTextBox(textBox)
			if not (textBox and textBox:IsA("TextBox")) then return end
			const rightClearance = mobileLayout and 76 or 164
			textBox.AnchorPoint = Vector2.new(0, 0.5)
			textBox.Position = UDim2.new(0, 43, 0.5, 0)
			textBox.Size = UDim2.new(1, -(43 + rightClearance), 1, 0)
			const padding = textBox:FindFirstChildOfClass("UIPadding")
			if padding then
				padding.PaddingLeft = UDim.new(0, 0)
				padding.PaddingRight = UDim.new(0, 0)
			end
		end
		layoutCmdTextBox(input)
		layoutCmdTextBox(predictionInput)
	end
	local offsetX, offsetY = 0, 0
	const screenGui = NAStuff and NAStuff.NASCREENGUI
	const ignoresInset = screenGui and screenGui:IsA("ScreenGui") and screenGui.IgnoreGuiInset == true
	if not ignoresInset and Services.GuiService and Services.GuiService.GetGuiInset then
		local ok, topLeft, bottomRight = pcall(Services.GuiService.GetGuiInset, Services.GuiService)
		if ok and typeof(topLeft) == "Vector2" and typeof(bottomRight) == "Vector2" then
			offsetX = math.floor(((topLeft.X - bottomRight.X) * 0.5) + 0.5)
			offsetY = math.floor(((topLeft.Y - bottomRight.Y) * 0.5) + 0.5)
		end
	end
	bar.Position = UDim2.new(0.5, offsetX, 0.5, offsetY)
end
NAmanage.PositionCmdBarAtViewportCenter()
if Services.Workspace and Services.Workspace.CurrentCamera then
	NAlib.connect("CmdBarViewportCenter", Services.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
end
if NAUIMANAGER.AUTOSCALER then
	NAlib.connect("CmdBarUIScale", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
end
if Services.GuiService then
	pcall(function()
		NAlib.connect("CmdBarInsetCenter", Services.GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(NAmanage.PositionCmdBarAtViewportCenter))
	end)
end
if NAUIMANAGER.cmdExample then
	NAUIMANAGER.cmdExample.Parent = nil;
end;
if NAUIMANAGER.chatExample then
	NAUIMANAGER.chatExample.Parent = nil;
end;
if NAUIMANAGER.NAconsoleExample then
	NAUIMANAGER.NAconsoleExample.Parent = nil;
end;
if NAUIMANAGER.commandExample then
	NAUIMANAGER.commandExample.Parent = nil;
end;
if NAUIMANAGER.resizeFrame then
	NAUIMANAGER.resizeFrame.Parent = nil;
end;
if NAUIMANAGER.SettingsButton then
	NAUIMANAGER.SettingsButton.Parent = nil;
end;
if NAUIMANAGER.SettingsColorPicker then
	NAUIMANAGER.SettingsColorPicker.Parent = nil;
end;
if NAUIMANAGER.SettingsSectionTitle then
	NAUIMANAGER.SettingsSectionTitle.Parent = nil;
end;
if NAUIMANAGER.SettingsToggle then
	NAUIMANAGER.SettingsToggle.Parent = nil;
end;
if NAUIMANAGER.SettingsInput then
	NAUIMANAGER.SettingsInput.Parent = nil;
end;
if NAUIMANAGER.SettingsKeybind then
	NAUIMANAGER.SettingsKeybind.Parent = nil;
end;
if NAUIMANAGER.SettingsSlider then
	NAUIMANAGER.SettingsSlider.Parent = nil;
end;
if NAUIMANAGER.SettingsDropdown then
	NAUIMANAGER.SettingsDropdown.Parent = nil;
end;
if NAUIMANAGER.SettingsTabButton then
	NAUIMANAGER.SettingsTabButton.Parent = nil;
end;
if NAUIMANAGER.WPFrame then
	NAUIMANAGER.WPFrame.Parent = nil;
end;
templates = {
	Button = NAUIMANAGER.SettingsButton,
	ColorPicker = NAUIMANAGER.SettingsColorPicker,
	SectionTitle = NAUIMANAGER.SettingsSectionTitle,
	Toggle = NAUIMANAGER.SettingsToggle,
	Input = NAUIMANAGER.SettingsInput,
	Keybind = NAUIMANAGER.SettingsKeybind,
	Slider = NAUIMANAGER.SettingsSlider,
	Dropdown = NAUIMANAGER.SettingsDropdown,
	WaypointerFrame = NAUIMANAGER.WPFrame
};
TabManager = {
	holder = NAUIMANAGER.SettingsTabs,
	container = NAUIMANAGER.SettingsPages,
	template = NAUIMANAGER.SettingsTabButton,
	defaultPage = NAUIMANAGER.SettingsList,
	tabs = {},
	order = {},
	current = nil,
	fallback = nil,
	fallbackIndex = 0,
	lastNonAll = nil
};

NAmanage.SettingsTabLayout = NAmanage.SettingsTabLayout or {}
do
	const layoutState = NAmanage.SettingsTabLayout

	layoutState.IsHorizontal = function()
		return NAStuff.LegacyHorizontalSettingsTabs == true
	end

	layoutState.IsCompact = function()
		return layoutState.IsHorizontal() ~= true and NAStuff.SettingsSidebarCompactMode == true
	end

	layoutState.GetScale = function()
		local scale = NAUIMANAGER and NAUIMANAGER.AUTOSCALER and tonumber(NAUIMANAGER.AUTOSCALER.Scale) or tonumber(NAUIScale) or 1
		if not scale or scale <= 0 then
			scale = 1
		end
		return scale
	end

	layoutState.CapturePreferredSize = function(force)
		const frame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
		if not frame then
			return layoutState.preferredSize
		end
		if not force and layoutState.preferredSize then
			return layoutState.preferredSize
		end
		const size = frame.Size
		local width = tonumber(size.X.Offset) or 0
		local height = tonumber(size.Y.Offset) or 0
		if width <= 0 or height <= 0 then
			const logical = NAmanage.GetLogicalAbsoluteSize and NAmanage.GetLogicalAbsoluteSize(frame) or Vector2.new(720, 480)
			width = math.max(1, tonumber(logical.X) or 720)
			height = math.max(1, tonumber(logical.Y) or 480)
		end
		layoutState.preferredSize = Vector2.new(width, height)
		return layoutState.preferredSize
	end

	layoutState.FitFrameToViewport = function()
		const frame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
		if not frame or layoutState.internalSizeChange == true then
			return false
		end
		if NAmanage.GetAttr and (NAmanage.GetAttr(frame, "NAMenuMaximized") == true or NAmanage.GetAttr(frame, "NAMenuMinimized") == true) then
			return false
		end
		const preferred = layoutState.CapturePreferredSize(false)
		if not preferred then
			return false
		end
		local viewport = NAStuff and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI.AbsoluteSize or nil
		if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
			viewport = Services.Workspace and Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		end
		const scale = layoutState.GetScale()
		const maxWidth = math.max(220, math.floor(((viewport.X - 24) / scale) + 0.5))
		const maxHeight = math.max(160, math.floor(((viewport.Y - 24) / scale) + 0.5))
		const targetWidth = math.min(preferred.X, maxWidth)
		const targetHeight = math.min(preferred.Y, maxHeight)
		const current = frame.Size
		if math.abs((tonumber(current.X.Offset) or 0) - targetWidth) < 1 and math.abs((tonumber(current.Y.Offset) or 0) - targetHeight) < 1 then
			return false
		end
		layoutState.internalSizeChange = true
		frame.Size = UDim2.fromOffset(targetWidth, targetHeight)
		layoutState.internalSizeChange = false
		return true
	end

	layoutState.GetLogicalSize = function(inst, fallback)
		if inst and type(NAmanage.GetLogicalAbsoluteSize) == "function" then
			local ok, size = pcall(NAmanage.GetLogicalAbsoluteSize, inst)
			if ok and typeof(size) == "Vector2" and size.X > 0 and size.Y > 0 then
				return size
			end
		end
		return fallback or Vector2.new(700, 414)
	end

	layoutState.StyleButton = function(button, horizontal)
		if not (button and button:IsA("GuiObject")) then
			return
		end
		const compact = not horizontal and NAStuff.SettingsSidebarCompactMode == true
		const title = button:FindFirstChild("Title")
		const interact = button:FindFirstChild("Interact")
		button.ZIndex = 6
		if title and title:IsA("GuiObject") then
			title.ZIndex = 7
		end
		if title and title:IsA("TextLabel") then
			const textSize = compact and 24 or 15
			if title.TextSize ~= textSize then title.TextSize = textSize end
			if title.TextWrapped then title.TextWrapped = false end
			if title.TextTruncate ~= Enum.TextTruncate.AtEnd then title.TextTruncate = Enum.TextTruncate.AtEnd end
		end
		if interact and interact:IsA("GuiObject") then
			interact.ZIndex = 8
		end
		if horizontal then
			button.Size = UDim2.new(0, 124, 0, 32)
			if title and title:IsA("TextLabel") then
				title.TextXAlignment = Enum.TextXAlignment.Center
				title.Position = UDim2.new(0, 5, 0, 0)
				title.Size = UDim2.new(1, -10, 1, 0)
			end
		elseif compact then
			button.Size = UDim2.new(0, 40, 0, 36)
			if title and title:IsA("TextLabel") then
				title.TextXAlignment = Enum.TextXAlignment.Center
				title.Position = UDim2.new(0, 0, 0, 0)
				title.Size = UDim2.new(1, 0, 1, 0)
			end
		else
			button.Size = UDim2.new(1, -12, 0, 34)
			if title and title:IsA("TextLabel") then
				title.TextXAlignment = Enum.TextXAlignment.Left
				title.Position = UDim2.new(0, 12, 0, 0)
				title.Size = UDim2.new(1, -20, 1, 0)
			end
		end
	end

	layoutState.UpdateTabCanvas = function(resetPosition)
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		if not (tabList and tabList:IsA("ScrollingFrame")) then
			return false
		end
		const listLayout = tabList:FindFirstChildWhichIsA("UIListLayout")
		if not listLayout then
			return false
		end
		local scale
		if type(NAmanage.GetUIScaleFactor) == "function" then
			local ok, value = pcall(NAmanage.GetUIScaleFactor, tabList)
			if ok then scale = tonumber(value) end
		end
		if not scale or not (scale > 0 and scale < math.huge) then
			scale = layoutState.GetScale()
		end
		if not scale or not (scale > 0 and scale < math.huge) then scale = 1 end
		const content = listLayout.AbsoluteContentSize
		const padding = tabList:FindFirstChildWhichIsA("UIPadding")
		local padX = 0
		local padY = 0
		if padding then
			padX = (padding.PaddingLeft.Offset or 0) + (padding.PaddingRight.Offset or 0)
			padY = (padding.PaddingTop.Offset or 0) + (padding.PaddingBottom.Offset or 0)
		end
		const horizontal = layoutState.IsHorizontal()
		const canvas = horizontal and UDim2.new(0, math.max(0, math.ceil(content.X / scale + padX + 2)), 0, 0)
			or UDim2.new(0, 0, 0, math.max(0, math.ceil(content.Y / scale + padY + 2)))
		if tabList.AutomaticCanvasSize ~= Enum.AutomaticSize.None then
			tabList.AutomaticCanvasSize = Enum.AutomaticSize.None
		end
		if tabList.CanvasSize ~= canvas then tabList.CanvasSize = canvas end
		layoutState.canvasReset = layoutState.canvasReset or resetPosition == true
		if not layoutState.canvasQueued then
			layoutState.canvasQueued = true
			const function sync()
				layoutState.canvasQueued = false
				const reset = layoutState.canvasReset
				layoutState.canvasReset = false
				if not tabList.Parent or not NAUIMANAGER or NAUIMANAGER.SettingsTabs ~= tabList then return end
				pcall(function() tabList:ResetScrollVelocity() end)
				const pos = tabList.CanvasPosition
				const maxX = math.max(0, tabList.AbsoluteCanvasSize.X - tabList.AbsoluteWindowSize.X)
				const maxY = math.max(0, tabList.AbsoluteCanvasSize.Y - tabList.AbsoluteWindowSize.Y)
				const target = reset and Vector2.new(0, 0) or Vector2.new(math.clamp(pos.X, 0, maxX), math.clamp(pos.Y, 0, maxY))
				if pos ~= target then tabList.CanvasPosition = target end
			end
			local ok = type(Defer) == "function" and pcall(Defer, sync)
			if not ok and type(Delay) == "function" then
				ok = pcall(Delay, 0, sync)
			end
			if not ok then sync() end
		end
		return true
	end

	layoutState.SyncTabButtons = function(horizontal)
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		if not tabList then
			return
		end
		if TabManager and type(TabManager.tabs) == "table" then
			for _, info in TabManager.tabs do
				if info and info.button then
					if info.button.Parent ~= tabList then
						info.button.Parent = tabList
					end
					info.button.Visible = true
					layoutState.StyleButton(info.button, horizontal)
					if originalIO and type(originalIO.applyTabDisplayText) == "function" then
						originalIO.applyTabDisplayText(info, {
							isActive = info._isActive,
							defaultColor = NAUISTROKER or DEFAULT_UI_STROKE_COLOR
						})
					end
				end
			end
		end
	end

	layoutState.EnsureCompactToggleButton = function(sidebar)
		if not (sidebar and sidebar:IsA("GuiObject")) then
			return nil
		end
		local button = sidebar:FindFirstChild("CompactModeToggle")
		if button and not button:IsA("TextButton") then
			pcall(function() button:Destroy() end)
			button = nil
		end
		if not button then
			button = Instance.new("TextButton")
			button.Name = "CompactModeToggle"
			button.AnchorPoint = Vector2.new(0.5, 1)
			button.Position = UDim2.new(0.5, 0, 1, -7)
			button.Size = UDim2.new(1, -14, 0, 32)
			button.BorderSizePixel = 0
			button.BackgroundColor3 = Color3.fromRGB(31, 32, 42)
			button.BackgroundTransparency = 0.12
			button.AutoButtonColor = false
			button.TextColor3 = Color3.fromRGB(235, 235, 245)
			button.TextSize = 13
			button.FontFace = NAmanage.uiMedFont
			button.ZIndex = 8
			button.Parent = sidebar

			const corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 8)
			corner.Parent = button

			const stroke = Instance.new("UIStroke")
			stroke.Name = "UIStroker"
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Thickness = 1
			stroke.Transparency = 0.34
			stroke.Color = NAUISTROKER or DEFAULT_UI_STROKE_COLOR or Color3.fromRGB(155, 100, 255)
			stroke.Parent = button
			if NAgui and type(NAgui.RegisterColoredStroke) == "function" then
				NAgui.RegisterColoredStroke(stroke)
			end

			MouseButtonFix(button, function()
				if layoutState.IsHorizontal() then
					return
				end
				if type(NAmanage.SetSettingsSidebarCompact) == "function" then
					NAmanage.SetSettingsSidebarCompact(not NAStuff.SettingsSidebarCompactMode, { save = true })
				else
					NAStuff.SettingsSidebarCompactMode = not NAStuff.SettingsSidebarCompactMode
					layoutState.Apply()
				end
			end)
		end
		return button
	end

	layoutState.Apply = function(opts)
		opts = type(opts) == "table" and opts or {}
		const tabContainer = NAUIMANAGER and NAUIMANAGER.SettingsTabContainer
		const tabList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
		const searchBox = NAUIMANAGER and NAUIMANAGER.SettingsSearchBox
		const pages = NAUIMANAGER and NAUIMANAGER.SettingsPages
		if not (tabContainer and tabList and searchBox and pages) then
			return false
		end

		const horizontal = layoutState.IsHorizontal()
		const compact = layoutState.IsCompact()
		const listLayout = tabList:FindFirstChildWhichIsA("UIListLayout")
		const sidebar = tabContainer:FindFirstChild("SidebarSurface")
		const compactToggle = layoutState.EnsureCompactToggleButton(sidebar)

		const modeChanged = layoutState.lastHorizontal ~= nil and layoutState.lastHorizontal ~= horizontal
		layoutState.lastHorizontal = horizontal
		tabList.AutomaticCanvasSize = Enum.AutomaticSize.None
		tabList.CanvasSize = UDim2.fromOffset(0, 0)
		tabList.ElasticBehavior = Enum.ElasticBehavior.Never
		tabList.ScrollingEnabled = true
		tabList.ZIndex = 5

		if horizontal then
			if sidebar and sidebar:IsA("GuiObject") then
				sidebar.Visible = false
			end
			if compactToggle then
				compactToggle.Visible = false
			end
			tabList.Visible = true
			tabList.ScrollingDirection = Enum.ScrollingDirection.X
			tabList.Size = UDim2.new(1, -16, 0, 40)
			tabList.Position = UDim2.new(0, 8, 0, 8)
			tabList.ScrollBarThickness = 2
			if listLayout then
				listLayout.FillDirection = Enum.FillDirection.Horizontal
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
				listLayout.Padding = UDim.new(0, 6)
			end
			searchBox.Position = UDim2.new(0, 8, 0, 56)
			searchBox.Size = UDim2.new(1, -16, 0, 36)
			pages.Position = UDim2.new(0, 8, 0, 100)
			pages.Size = UDim2.new(1, -16, 1, -108)
		else
			const logical = layoutState.GetLogicalSize(tabContainer, Vector2.new(700, 414))
			const minSidebar = IsOnMobile and 132 or 148
			const maxSidebar = IsOnMobile and 160 or 190
			const expandedWidth = math.clamp(math.floor((logical.X * 0.25) + 0.5), minSidebar, maxSidebar)
			const sidebarWidth = compact and (IsOnMobile and 54 or 58) or expandedWidth
			const contentX = sidebarWidth + 14
			if sidebar and sidebar:IsA("GuiObject") then
				sidebar.Visible = true
				sidebar.Position = UDim2.new(0, 4, 0, 4)
				sidebar.Size = UDim2.new(0, sidebarWidth, 1, -8)
			end
			if compactToggle then
				compactToggle.Visible = true
				compactToggle.Size = compact and UDim2.new(0, 40, 0, 32) or UDim2.new(1, -14, 0, 32)
				compactToggle.Text = compact and ">>" or "<<  Compact"
				compactToggle.TextSize = compact and 15 or 13
			end
			tabList.Visible = true
			tabList.ScrollingDirection = Enum.ScrollingDirection.Y
			tabList.Size = UDim2.new(0, compact and 46 or math.max(104, sidebarWidth - 8), 1, -56)
			tabList.Position = UDim2.new(0, compact and 6 or 8, 0, 8)
			tabList.ScrollBarThickness = compact and 0 or 2
			if listLayout then
				listLayout.FillDirection = Enum.FillDirection.Vertical
				listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
				listLayout.VerticalAlignment = Enum.VerticalAlignment.Top
				listLayout.Padding = UDim.new(0, 5)
			end
			searchBox.Position = UDim2.new(0, contentX, 0, 8)
			searchBox.Size = UDim2.new(1, -(contentX + 8), 0, 36)
			pages.Position = UDim2.new(0, contentX, 0, 52)
			pages.Size = UDim2.new(1, -(contentX + 8), 1, -60)
		end

		layoutState.StyleButton(TabManager and TabManager.template, horizontal)
		layoutState.SyncTabButtons(horizontal)
		const resetCanvas = opts.resetCanvas == true or modeChanged
		if resetCanvas then
			tabList.CanvasPosition = Vector2.new(0, 0)
		end
		Defer(function()
			if layoutState and type(layoutState.SyncTabButtons) == "function" then
				layoutState.SyncTabButtons(horizontal)
			end
			if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
				layoutState.UpdateTabCanvas(resetCanvas)
			end
		end)

		if NAUIMANAGER.SettingsList and type(updateCanvasSize) == "function" then
			Defer(function()
				if NAUIMANAGER and NAUIMANAGER.SettingsList then
					updateCanvasSize(NAUIMANAGER.SettingsList, layoutState.GetScale())
				end
			end)
		end
		return true
	end

	NAmanage.GetSettingsResizeMin = function()
		const horizontal = layoutState.IsHorizontal()
		const compact = layoutState.IsCompact()
		const base = horizontal
			and (IsOnMobile and Vector2.new(340, 270) or Vector2.new(440, 320))
			or (compact
				and (IsOnMobile and Vector2.new(330, 280) or Vector2.new(430, 340))
				or (IsOnMobile and Vector2.new(390, 300) or Vector2.new(520, 360)))
		local viewport = NAStuff and NAStuff.NASCREENGUI and NAStuff.NASCREENGUI.AbsoluteSize or nil
		if not viewport or viewport.X <= 0 or viewport.Y <= 0 then
			viewport = Services.Workspace and Services.Workspace.CurrentCamera and Services.Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		end
		const scale = layoutState.GetScale()
		const maxX = math.max(220, math.floor(((viewport.X - 24) / scale) + 0.5))
		const maxY = math.max(160, math.floor(((viewport.Y - 24) / scale) + 0.5))
		return Vector2.new(math.min(base.X, maxX), math.min(base.Y, maxY))
	end

	NAmanage.RefreshSettingsResizeHandle = function()
		if NAgui and type(NAgui.resizeable) == "function" and NAUIMANAGER and NAUIMANAGER.SettingsFrame then
			return NAgui.resizeable(NAUIMANAGER.SettingsFrame, NAmanage.GetSettingsResizeMin(), Vector2.new(5000, 5000))
		end
	end

	NAmanage.SetSettingsSidebarCompact = function(enabled, opts)
		opts = type(opts) == "table" and opts or {}
		NAStuff.SettingsSidebarCompactMode = enabled == true
		if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
			pcall(NAmanage.NASettingsSet, "compactVerticalSettingsTabs", NAStuff.SettingsSidebarCompactMode)
		end
		layoutState.Apply({ resetCanvas = opts.resetCanvas == true })
		if opts.refreshResize ~= false then
			Defer(NAmanage.RefreshSettingsResizeHandle)
		end
		return NAStuff.SettingsSidebarCompactMode
	end

	NAmanage.SetHorizontalSettingsTabs = function(enabled, opts)
		opts = type(opts) == "table" and opts or {}
		NAStuff.LegacyHorizontalSettingsTabs = enabled == true
		if opts.save ~= false and type(NAmanage.NASettingsSet) == "function" then
			pcall(NAmanage.NASettingsSet, "legacyHorizontalSettingsTabs", NAStuff.LegacyHorizontalSettingsTabs)
		end
		layoutState.Apply({ resetCanvas = true })
		if opts.refreshResize ~= false then
			Defer(NAmanage.RefreshSettingsResizeHandle)
		end
		return NAStuff.LegacyHorizontalSettingsTabs
	end

	layoutState.CapturePreferredSize(true)
	layoutState.FitFrameToViewport()

	NAlib.disconnect("NA_SettingsTabLayout")
	if NAUIMANAGER and NAUIMANAGER.SettingsFrame then
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.SettingsFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			layoutState.Apply()
		end))
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.SettingsFrame:GetPropertyChangedSignal("Size"):Connect(function()
			if layoutState.internalSizeChange ~= true and NAmanage.GetAttr and NAmanage.GetAttr(NAUIMANAGER.SettingsFrame, "NAResizeActive") == true then
				layoutState.CapturePreferredSize(true)
			end
		end))
	end
	if NAUIMANAGER and NAUIMANAGER.AUTOSCALER then
		NAlib.connect("NA_SettingsTabLayout", NAUIMANAGER.AUTOSCALER:GetPropertyChangedSignal("Scale"):Connect(function()
			Defer(function()
				layoutState.FitFrameToViewport()
				layoutState.Apply()
				NAmanage.RefreshSettingsResizeHandle()
				const settingsFrame = NAUIMANAGER and NAUIMANAGER.SettingsFrame
				if settingsFrame and settingsFrame.Parent and settingsFrame.Visible and type(NAmanage.centerFrame) == "function" then
					NAmanage.centerFrame(settingsFrame)
				end
			end)
		end))
	end
	if NAStuff and NAStuff.NASCREENGUI then
		NAlib.connect("NA_SettingsTabLayout", NAStuff.NASCREENGUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			Defer(function()
				layoutState.FitFrameToViewport()
				layoutState.Apply()
				NAmanage.RefreshSettingsResizeHandle()
			end)
		end))
	end
	const tabCanvasList = NAUIMANAGER and NAUIMANAGER.SettingsTabs
	const tabCanvasLayout = tabCanvasList and tabCanvasList:FindFirstChildWhichIsA("UIListLayout")
	NAlib.disconnect("NA_SettingsTabCanvasContent")
	NAlib.disconnect("NA_SettingsTabCanvasSize")
	if tabCanvasLayout then
		NAlib.connect("NA_SettingsTabCanvasContent", tabCanvasLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			Defer(function()
				if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
					layoutState.UpdateTabCanvas(false)
				end
			end)
		end))
	end
	if tabCanvasList then
		NAlib.connect("NA_SettingsTabCanvasSize", tabCanvasList:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			Defer(function()
				if layoutState and type(layoutState.UpdateTabCanvas) == "function" then
					layoutState.UpdateTabCanvas(false)
				end
			end)
		end))
	end
	layoutState.Apply({ resetCanvas = false })
end

originalIO.escapeRichTextText = function(text)
	text = tostring(text or "");
	if text == "" then
		return "";
	end;
	return ((text:gsub("&", "&amp;")):gsub("<", "&lt;")):gsub(">", "&gt;");
end;
originalIO.composeTabTitleText = function(info)
	if not info then
		return "";
	end;
	local rawTitle = nil;
	const translator = NAStuff and NAStuff.ChatTranslator;
	const settingsLang = translator and translator.settingsTarget;
	if type(settingsLang) == "string" and settingsLang ~= ""
		and type(info.localizedDisplay) == "table"
		and type(info.localizedDisplay[settingsLang]) == "string"
		and info.localizedDisplay[settingsLang] ~= "" then
		rawTitle = info.localizedDisplay[settingsLang];
	end;
	if type(rawTitle) ~= "string" or rawTitle == "" then
		rawTitle = info.displayName;
	end;
	if type(rawTitle) ~= "string" or rawTitle == "" then
		rawTitle = info.name or "";
	end;
	local safeDisplay = originalIO.escapeRichTextText(rawTitle);
	if safeDisplay == "" and info.name and info.name ~= rawTitle then
		safeDisplay = originalIO.escapeRichTextText(info.name);
	end;
	return safeDisplay;
end;
originalIO.applyTabDisplayText = function(info, opts)
	if not info or not info.button then return end
	opts = opts or {}
	const title = info.button:FindFirstChild("Title")
	if not title then return end
	title.RichText = true
	local active = opts.isActive
	if active == nil then active = info._isActive end
	local name, tint = info.textIcon, nil
	if type(name) == "table" then
		tint = name.color or name.tint
		name = name.icon or name.name or name[1]
	end
	tint = tint or opts.defaultColor or NAUISTROKER or DEFAULT_UI_STROKE_COLOR
	if type(tint) == "string" then
		const ok, color = pcall(Color3.fromHex, tint)
		tint = ok and color or nil
	end
	const compact = opts.iconOnly == true or (NAmanage.SettingsTabLayout and NAmanage.SettingsTabLayout.IsCompact())
	const display = originalIO.composeTabTitleText(info)
	NAmanage.SetIcon(title, name or "layers", {
		size = compact and 24 or 20,
		text = not compact and display or nil,
		label = display:match("^%s*(.)") or "?",
		color = tint,
		bold = active == true,
		alpha = active and 0 or 0.08,
	})
end;
NAStuff.tabsLayout = TabManager.holder and (TabManager.holder:FindFirstChildWhichIsA("UIListLayout") or TabManager.holder:FindFirstChildWhichIsA("UIGridLayout"));
if NAStuff.tabsLayout and NAStuff.tabsLayout.SortOrder ~= Enum.SortOrder.LayoutOrder then
	pcall(function()
		NAStuff.tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder;
	end);
end;

if TabManager.template then
	TabManager.template.Visible = false;
end;
if TabManager.defaultPage then
	local maxOrder = 0;
	for _, child in TabManager.defaultPage:GetChildren() do
		if child:IsA("GuiObject") and child.Name ~= "UIListLayout" then
			maxOrder = math.max(maxOrder, child.LayoutOrder or 0);
		end;
	end;
	TabManager.pageTemplate = TabManager.defaultPage:Clone();
	TabManager.pageTemplate.Name = "TabPageTemplate";
	TabManager.pageTemplate.CanvasPosition = Vector2.new(0, 0);
	TabManager.pageTemplate.Parent = nil;
	TabManager.fallback = {
		page = TabManager.defaultPage,
		layoutIndex = maxOrder
	};
	TabManager.fallbackIndex = maxOrder;
	TabManager.defaultPage.Visible = true;
end;
NAmanage.CustomScroll = NAmanage.CustomScroll or {};
do
	const registry = NAmanage.CustomScroll;
	registry.controllers = registry.controllers or {};
	registry._byTarget = registry._byTarget or setmetatable({}, {
		__mode = "k"
	});
	registry._targetFitBase = registry._targetFitBase or setmetatable({}, {
		__mode = "k"
	});
	registry.step = registry.step or 54;
	registry.repeatDelay = registry.repeatDelay or 0.28;
	registry.repeatRate = registry.repeatRate or 0.05;

	const function disconnectConn(conn)
		if conn and conn.Disconnect then
			pcall(function()
				conn:Disconnect();
			end);
		end;
	end;

	const function disconnectAll(conns)
		if not conns then
			return;
		end;
		for key, conn in conns do
			disconnectConn(conn);
			conns[key] = nil;
		end;
	end;

	const function isPressInput(inputType)
		return inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch;
	end;

	const function isScrollingFrame(frame)
		return frame and typeof(frame) == "Instance" and frame:IsA("ScrollingFrame");
	end;

	const function normalizeWidgets(widgets)
		if type(widgets) ~= "table" then
			return nil;
		end;
		const bar = widgets.bar or widgets[1];
		const upButton = widgets.upButton or widgets.up or widgets[2];
		const downButton = widgets.downButton or widgets.down or widgets[3];
		const track = widgets.track or widgets[4];
		const thumb = widgets.thumb or widgets[5];
		if not (bar and upButton and downButton and track and thumb) then
			return nil;
		end;
		return {
			bar = bar,
			upButton = upButton,
			downButton = downButton,
			track = track,
			thumb = thumb
		};
	end;

	function registry.getScale()
		const scaler = NAUIMANAGER and NAUIMANAGER.AUTOSCALER;
		local scale = tonumber(scaler and scaler.Scale) or 1;
		if not scale or scale <= 0 then
			scale = 1;
		end;
		return scale;
	end;

	function registry.getTrackSize(axis, track)
		const scale = math.max(0.01, NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(track) or registry.getScale());
		return math.max(0, (axis == "X" and track.AbsoluteSize.X or track.AbsoluteSize.Y) / scale);
	end;

	function registry.refreshByTarget(frame)
		if not frame then
			return;
		end;
		const ctrls = registry._byTarget[frame];
		if not ctrls then
			return;
		end;
		for ctrl in ctrls do
			if ctrl and ctrl.scheduleRefresh then
				ctrl.scheduleRefresh();
			end;
		end;
	end;

	const function untrackTarget(ctrl)
		const target = ctrl and ctrl.target;
		if not target then
			return;
		end;
		const bucket = registry._byTarget[target];
		if bucket then
			bucket[ctrl] = nil;
			if next(bucket) == nil then
				registry._byTarget[target] = nil;
			end;
		end;
	end;

	const function trackTarget(ctrl, target)
		if not target then
			return;
		end;
		local bucket = registry._byTarget[target];
		if not bucket then
			bucket = {};
			registry._byTarget[target] = bucket;
		end;
		bucket[ctrl] = true;
	end;

	function registry.create(name, config)
		const ctrl = registry.controllers[name] or {};
		registry.controllers[name] = ctrl;

		ctrl.name = name;
		ctrl.config = config or ctrl.config or {};
		ctrl.axis = (ctrl.config.axis == "X" or ctrl.config.axis == "Horizontal") and "X" or "Y";
		ctrl.step = ctrl.config.step or ctrl.step or registry.step;
		ctrl.repeatDelay = ctrl.config.repeatDelay or ctrl.repeatDelay or registry.repeatDelay;
		ctrl.repeatRate = ctrl.config.repeatRate or ctrl.repeatRate or registry.repeatRate;
		ctrl._widgetConns = ctrl._widgetConns or {};
		ctrl._targetConns = ctrl._targetConns or {};
		ctrl._widgetRoot = ctrl._widgetRoot or nil;

		function ctrl.getWidgets()
			const getter = ctrl.config and ctrl.config.getWidgets;
			if not getter then
				return nil;
			end;
			local ok, widgets = pcall(getter, ctrl);
			if not ok then
				return nil;
			end;
			return normalizeWidgets(widgets);
		end;

		function ctrl.getTarget()
			if isScrollingFrame(ctrl.target) then
				return ctrl.target;
			end;
			const getter = ctrl.config and ctrl.config.getTarget;
			if getter then
				local ok, target = pcall(getter, ctrl);
				if ok and isScrollingFrame(target) then
					return target;
				end;
			end;
			return nil;
		end;

		function ctrl.isActive()
			const checker = ctrl.config and ctrl.config.isActive
			if type(checker) == "function" then
				local ok, active = pcall(checker, ctrl)
				if ok and active == false then return false end
			end
			const target = ctrl.getTarget()
			if not target then return false end
			return not NAmanage.IsGuiActuallyVisible or NAmanage.IsGuiActuallyVisible(target)
		end;

		function ctrl.getVisibleSpace(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getVisibleSpace) == "function" then
				local ok, result = pcall(ctrl.config.getVisibleSpace, ctrl, target);
				if ok and type(result) == "number" then
					return math.max(0, result);
				end;
			end;
			local logicalSize = nil;
			if target:IsA("ScrollingFrame") and NAmanage.GetLogicalWindowSize then
				logicalSize = NAmanage.GetLogicalWindowSize(target);
			elseif NAmanage.GetLogicalAbsoluteSize then
				logicalSize = NAmanage.GetLogicalAbsoluteSize(target);
			end;
			if logicalSize then
				return math.max(0, (ctrl.axis == "X" and logicalSize.X or logicalSize.Y) or 0);
			end;
			const absSize = ctrl.axis == "X" and target.AbsoluteSize.X or target.AbsoluteSize.Y;
			return math.max(0, (absSize or 0) / registry.getScale());
		end;

		function ctrl.getTotalSpace(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getTotalSpace) == "function" then
				local ok, result = pcall(ctrl.config.getTotalSpace, ctrl, target);
				if ok and type(result) == "number" then
					return math.max(0, result);
				end;
			end;
			const scale = math.max(0.01, NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(target) or registry.getScale());
			const canvas = target.AbsoluteCanvasSize;
			return math.max(ctrl.getVisibleSpace(target), (ctrl.axis == "X" and canvas.X or canvas.Y) / scale);
		end;

		function ctrl.getPosition(target)
			if not target then
				return 0;
			end;
			if ctrl.config and type(ctrl.config.getPosition) == "function" then
				local ok, result = pcall(ctrl.config.getPosition, ctrl, target);
				if ok and type(result) == "number" then
					return result;
				end;
			end;
			if NAmanage.GetLogicalCanvasPosition then
				const logicalPos = NAmanage.GetLogicalCanvasPosition(target);
				return tonumber(ctrl.axis == "X" and logicalPos.X or logicalPos.Y) or 0;
			end
			return tonumber(ctrl.axis == "X" and target.CanvasPosition.X or target.CanvasPosition.Y) or 0;
		end;

		function ctrl.getMaxPosition(target)
			if not target then
				return 0;
			end;
			const total = ctrl.getTotalSpace(target);
			const visible = ctrl.getVisibleSpace(target);
			return math.max(0, total - visible);
		end;

		function ctrl.applyTargetDefaults(target)
			if not isScrollingFrame(target) then
				return;
			end;
			pcall(function()
				target.Active = true;
				target.ScrollBarThickness = 0;
				target.ScrollBarImageTransparency = 1;
				target.VerticalScrollBarInset = Enum.ScrollBarInset.None;
				target.HorizontalScrollBarInset = Enum.ScrollBarInset.None;
			end);
			if ctrl.config and ctrl.config.applyTargetDefaults then
				pcall(ctrl.config.applyTargetDefaults, ctrl, target);
			end;
		end;

		ctrl.applyPageDefaults = ctrl.applyTargetDefaults;

		function ctrl.fitTargetToBar(target, widgets, reserveSpace)
			if ctrl.axis == "X" or not (ctrl.config and ctrl.config.fitTargetToBar == true) then
				return false;
			end;
			const bar = widgets and widgets.bar;
			if not (target and target.Parent and bar and bar.Parent) then
				return false;
			end;
			if target.AnchorPoint and math.abs((target.AnchorPoint.X or 0)) > 0.001 then
				return false;
			end;
			local base = registry._targetFitBase[target];
			local scale = NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(target.Parent) or 1;
			if not scale or scale <= 0 then
				scale = 1;
			end;
			if not base then
				const parentWidth = ((target.Parent.AbsoluteSize and target.Parent.AbsoluteSize.X) or 0) / scale;
				const targetX = (((target.AbsolutePosition and target.AbsolutePosition.X) or 0) - (((target.Parent.AbsolutePosition and target.Parent.AbsolutePosition.X) or 0))) / scale;
				const targetWidth = ((target.AbsoluteSize and target.AbsoluteSize.X) or 0) / scale;
				base = {
					size = target.Size,
					position = target.Position,
					rightReserve = math.max(0, parentWidth - targetX - targetWidth),
				};
				registry._targetFitBase[target] = base;
			end;
			const barWidth = math.max(0, (((bar.AbsoluteSize and bar.AbsoluteSize.X) or 0) / scale));
			const remove = math.floor(math.min(tonumber(base.rightReserve) or 0, barWidth + 2) + 0.5);
			local nextSize = base.size;
			if not reserveSpace and remove > 0 then
				nextSize = UDim2.new(base.size.X.Scale, base.size.X.Offset + remove, base.size.Y.Scale, base.size.Y.Offset);
			end;
			if target.Position ~= base.position then
				target.Position = base.position;
			end;
			if target.Size ~= nextSize then
				target.Size = nextSize;
				return true;
			end;
			return false;
		end;

		function ctrl.hide()
			ctrl.stopArrowHold();
			ctrl.stopThumbDrag();
			ctrl._lastScrollMetrics = nil;
			const widgets = ctrl.getWidgets();
			if widgets and widgets.bar then
				widgets.bar.Visible = false;
			end;
		end;

		function ctrl.scheduleRefresh()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl._needsRefresh = true
				ctrl.hide()
				return
			end
			if ctrl._refreshQueued then
				return;
			end;
			ctrl._refreshQueued = true;
			Defer(function()
				ctrl._refreshQueued = false;
				if registry.controllers[name] == ctrl then
					ctrl.refresh();
				end;
			end);
		end;

		function ctrl.stopArrowHold()
			if ctrl._arrowHold and ctrl._arrowHold.stop then
				ctrl._arrowHold.stop();
			end;
			ctrl._arrowHold = nil;
		end;

		function ctrl.stopThumbDrag()
			if ctrl._thumbDrag and ctrl._thumbDrag.stop then
				ctrl._thumbDrag.stop();
			end;
			ctrl._thumbDrag = nil;
		end;

		function ctrl.disconnectTarget()
			ctrl.stopArrowHold();
			ctrl.stopThumbDrag();
			untrackTarget(ctrl);
			disconnectAll(ctrl._targetConns);
			ctrl._layout = nil;
			ctrl._lastScrollMetrics = nil;
			ctrl.target = nil;
		end;

		function ctrl.refresh()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl._needsRefresh = true
				ctrl.hide()
				return
			end
			ctrl._needsRefresh = false
			const widgets = ctrl.getWidgets();
			if not widgets then
				return;
			end;
			const bar = widgets.bar;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			const target = ctrl.getTarget();

			if ctrl.config and ctrl.config.layoutForTarget then
				pcall(ctrl.config.layoutForTarget, ctrl, target, widgets);
			end;

			if not (target and target.Parent and (target.Visible ~= false or (ctrl.config and ctrl.config.allowHiddenTarget == true)) and bar and bar.Parent and track and thumb) then
				ctrl.hide();
				return;
			end;

			ctrl.applyTargetDefaults(target);

			const layout = target:FindFirstChildOfClass("UIListLayout");
			if layout ~= ctrl._layout then
				disconnectConn(ctrl._targetConns.layout);
				ctrl._targetConns.layout = nil;
				ctrl._layout = layout;
				if layout then
					ctrl._targetConns.layout = layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
						updateCanvasSize(target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
						ctrl.scheduleRefresh();
					end);
				end;
			end;

			local visible = ctrl.getVisibleSpace(target);
			local total = math.max(visible, ctrl.getTotalSpace(target));
			local maxPos = math.max(0, total - visible);
			local trackSize = registry.getTrackSize(ctrl.axis, track);
			local canScroll = maxPos > 0.5 and visible > 0 and trackSize > 0;
			if canScroll and ctrl.fitTargetToBar(target, widgets, true) then
				if updateCanvasSize then
					pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
				end;
				if ctrl.config and ctrl.config.layoutForTarget then
					pcall(ctrl.config.layoutForTarget, ctrl, target, widgets);
				end;
				visible = ctrl.getVisibleSpace(target);
				total = math.max(visible, ctrl.getTotalSpace(target));
				maxPos = math.max(0, total - visible);
				trackSize = registry.getTrackSize(ctrl.axis, track);
				canScroll = maxPos > 0.5 and visible > 0 and trackSize > 0;
			end;
			if not canScroll and ctrl.fitTargetToBar(target, widgets, false) then
				if updateCanvasSize then
					pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
				end;
				visible = ctrl.getVisibleSpace(target);
				total = math.max(visible, ctrl.getTotalSpace(target));
				maxPos = math.max(0, total - visible);
				trackSize = registry.getTrackSize(ctrl.axis, track);
				canScroll = maxPos > 0.5 and visible > 0 and trackSize > 0;
				if canScroll and ctrl.fitTargetToBar(target, widgets, true) then
					if updateCanvasSize then
						pcall(updateCanvasSize, target, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
					end;
					visible = ctrl.getVisibleSpace(target);
					total = math.max(visible, ctrl.getTotalSpace(target));
					maxPos = math.max(0, total - visible);
					trackSize = registry.getTrackSize(ctrl.axis, track);
					canScroll = maxPos > 0.5 and visible > 0 and trackSize > 0;
				end;
			end;
			bar.Visible = canScroll;
			if not canScroll then
				return;
			end;

			ctrl._lastScrollMetrics = {
				visible = visible,
				total = total,
				maxPos = maxPos,
				trackSize = trackSize
			};
			ctrl.updateThumb(widgets, target, visible, total, maxPos, trackSize);
		end;

		function ctrl.updateThumb(widgets, target, visible, total, maxPos, trackSize)
			widgets = widgets or ctrl.getWidgets();
			target = target or ctrl.getTarget();
			if not widgets or not target then
				return false;
			end;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			if not (upButton and downButton and track and thumb) then
				return false;
			end;
			visible = tonumber(visible) or ctrl.getVisibleSpace(target);
			total = tonumber(total) or math.max(visible, ctrl.getTotalSpace(target));
			maxPos = tonumber(maxPos) or math.max(0, total - visible);
			trackSize = tonumber(trackSize) or registry.getTrackSize(ctrl.axis, track);
			if maxPos <= 0.5 or visible <= 0 or trackSize <= 0 then
				return false;
			end;
			const currentPos = math.clamp(tonumber(ctrl.getPosition(target)) or 0, 0, maxPos);
			const upEnabled = currentPos > 0.5;
			const downEnabled = currentPos < (maxPos - 0.5);
			upButton.BackgroundTransparency = upEnabled and 0.15 or 0.55;
			downButton.BackgroundTransparency = downEnabled and 0.15 or 0.55;
			upButton.TextTransparency = upEnabled and 0 or 0.5;
			downButton.TextTransparency = downEnabled and 0 or 0.5;

			const minThumb = tonumber(ctrl.config.minThumb) or (IsOnMobile and 28 or 18);
				local thumbMainSize = trackSize;
				if total > 0 then
					const maxThumb = math.max(1, trackSize - 1);
					const minSafe = math.min(math.max(1, minThumb), maxThumb);
					const rawThumb = trackSize * (visible / total);
					thumbMainSize = math.floor(math.clamp(rawThumb, minSafe, maxThumb) + 0.5);
				end;
			const travel = math.max(0, trackSize - thumbMainSize);
			const percent = maxPos > 0 and (currentPos / maxPos) or 0;
			if ctrl.axis == "X" then
				thumb.Size = UDim2.new(0, thumbMainSize, 1, 0);
				thumb.Position = UDim2.new(0, math.floor(travel * percent + 0.5), 0, 0);
			else
				thumb.Size = UDim2.new(1, 0, 0, thumbMainSize);
				thumb.Position = UDim2.new(0, 0, 0, math.floor(travel * percent + 0.5));
			end;
			return true;
		end;

		function ctrl.refreshPosition()
			if ctrl.isActive and not ctrl.isActive() then
				ctrl.hide();
				return;
			end;
			const widgets = ctrl.getWidgets();
			const target = ctrl.getTarget();
			if not (widgets and target and widgets.bar and widgets.bar.Visible == true) then
				return;
			end;
			const metrics = ctrl._lastScrollMetrics;
			if metrics and ctrl.updateThumb(widgets, target, metrics.visible, metrics.total, metrics.maxPos, metrics.trackSize) then
				return;
			end;
			ctrl.updateThumb(widgets, target);
		end;

		function ctrl.scrollTo(pos)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const maxPos = ctrl.getMaxPosition(target);
			const nextPos = math.clamp(tonumber(pos) or 0, 0, maxPos);
			if ctrl.config and type(ctrl.config.setPosition) == "function" then
				pcall(ctrl.config.setPosition, ctrl, target, nextPos);
				ctrl.refreshPosition();
				return;
			end;
			if NAmanage.GetLogicalCanvasPosition and NAmanage.SetLogicalCanvasPosition then
				const logicalPos = NAmanage.GetLogicalCanvasPosition(target);
				const currentX = tonumber(logicalPos.X) or 0;
				const currentY = tonumber(logicalPos.Y) or 0;
				if ctrl.axis == "X" then
					NAmanage.SetLogicalCanvasPosition(target, nextPos, currentY);
				else
					NAmanage.SetLogicalCanvasPosition(target, currentX, nextPos);
				end
			else
				const currentX = tonumber(target.CanvasPosition.X) or 0;
				const currentY = tonumber(target.CanvasPosition.Y) or 0;
				target.CanvasPosition = ctrl.axis == "X" and Vector2.new(nextPos, currentY) or Vector2.new(currentX, nextPos);
			end
			ctrl.refreshPosition();
		end;

		function ctrl.scrollBy(delta)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const current = ctrl.getPosition(target);
			ctrl.scrollTo((tonumber(current) or 0) + (tonumber(delta) or 0));
		end;

		function ctrl.pageStep(direction)
			const target = ctrl.getTarget();
			if not target then
				ctrl.hide();
				return;
			end;
			const amount = math.max(24, ctrl.getVisibleSpace(target) - 24);
			ctrl.scrollBy((direction or 1) < 0 and -amount or amount);
		end;

		function ctrl.setTarget(target)
			if not isScrollingFrame(target) then
				target = nil;
			end;
			if ctrl.target == target then
				ctrl.scheduleRefresh();
				return target;
			end;

			ctrl.disconnectTarget();
			ctrl.target = target;
			if not target then
				ctrl.hide();
				return nil;
			end;

			trackTarget(ctrl, target);
			ctrl.applyTargetDefaults(target);
			ctrl._targetConns.canvasPos = target:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				ctrl.refreshPosition();
			end);
			ctrl._targetConns.canvasSize = target:GetPropertyChangedSignal("CanvasSize"):Connect(function()
				ctrl.scheduleRefresh();
			end);
			ctrl._targetConns.absSize = target:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				ctrl.scheduleRefresh();
			end);
			ctrl._targetConns.ancestry = target.AncestryChanged:Connect(function(_, parent)
				if not parent then
					ctrl.setTarget(nil);
				else
					ctrl.scheduleRefresh();
				end;
			end);
			if target.Destroying then
				ctrl._targetConns.destroying = target.Destroying:Connect(function()
					ctrl.setTarget(nil);
				end);
			end;

			ctrl.scheduleRefresh();
			return target;
		end;

		function ctrl.install()
			const widgets = ctrl.getWidgets();
			if not widgets then
				return nil;
			end;
			const bar = widgets.bar;
			const upButton = widgets.upButton;
			const downButton = widgets.downButton;
			const track = widgets.track;
			const thumb = widgets.thumb;
			if ctrl._widgetRoot ~= bar then
				ctrl.stopArrowHold();
				ctrl.stopThumbDrag();
				disconnectAll(ctrl._widgetConns);
				ctrl._widgetRoot = bar;

				const function startArrowHold(delta, input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					ctrl.stopThumbDrag();
					ctrl.stopArrowHold();

					local active = true;
					const pointer = input.UserInputType == Enum.UserInputType.Touch and input or nil;
					local touchLocked = false;
					local endConn;
					const touchMode = ctrl.name .. "-scroll-arrow";

					if pointer and NAgui.tryLockTouchGesture and not NAgui.tryLockTouchGesture(bar, touchMode, pointer) then
						return;
					end;
					touchLocked = pointer ~= nil;

					const function stop()
						if not active then
							return;
						end;
						active = false;
						if touchLocked and NAgui.releaseTouchGesture then
							NAgui.releaseTouchGesture(bar, touchMode, pointer);
						end;
						disconnectConn(endConn);
						if ctrl._arrowHold and ctrl._arrowHold.stop == stop then
							ctrl._arrowHold = nil;
						end;
						ctrl.scheduleRefresh();
					end;

					ctrl._arrowHold = {
						stop = stop
					};
					ctrl.scrollBy(delta);
					endConn = Services.UserInputService.InputEnded:Connect(function(endedInput)
						if endedInput.UserInputType == Enum.UserInputType.MouseButton1
							or (endedInput.UserInputType == Enum.UserInputType.Touch and endedInput == pointer) then
							stop();
						end;
					end);

					Spawn(function()
						const startedAt = tick();
						while active do
							if tick() - startedAt >= ctrl.repeatDelay then
								ctrl.scrollBy(delta);
								Wait(ctrl.repeatRate);
							else
								Wait(0.03);
							end;
						end
					end);
				end;

				ctrl._widgetConns.up = upButton.InputBegan:Connect(function(input)
					startArrowHold(-(ctrl.step or registry.step), input);
				end);
				ctrl._widgetConns.down = downButton.InputBegan:Connect(function(input)
					startArrowHold(ctrl.step or registry.step, input);
				end);
				ctrl._widgetConns.track = track.InputBegan:Connect(function(input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					const pointerPos = input.Position and (ctrl.axis == "X" and input.Position.X or input.Position.Y);
					if not pointerPos then
						return;
					end;
					const thumbStart = ctrl.axis == "X" and thumb.AbsolutePosition.X or thumb.AbsolutePosition.Y;
					const thumbEnd = thumbStart + (ctrl.axis == "X" and thumb.AbsoluteSize.X or thumb.AbsoluteSize.Y);
					if pointerPos >= thumbStart and pointerPos <= thumbEnd then
						return;
					end;
					ctrl.stopArrowHold();
					ctrl.stopThumbDrag();
					if pointerPos < thumbStart then
						ctrl.pageStep(-1);
					else
						ctrl.pageStep(1);
					end;
				end);
				ctrl._widgetConns.thumb = thumb.InputBegan:Connect(function(input)
					if not input or not isPressInput(input.UserInputType) then
						return;
					end;
					ctrl.stopArrowHold();
					ctrl.stopThumbDrag();

					local active = true;
					const pointer = input.UserInputType == Enum.UserInputType.Touch and input or nil;
					local touchLocked = false;
					local moveConn;
					local endConn;
					const offset = input.Position and ((ctrl.axis == "X" and input.Position.X or input.Position.Y) - (ctrl.axis == "X" and thumb.AbsolutePosition.X or thumb.AbsolutePosition.Y)) or 0;
					const touchMode = ctrl.name .. "-scroll-thumb";

					if pointer and NAgui.tryLockTouchGesture and not NAgui.tryLockTouchGesture(bar, touchMode, pointer) then
						return;
					end;
					touchLocked = pointer ~= nil;

					const function stop()
						if not active then
							return;
						end;
						active = false;
						if touchLocked and NAgui.releaseTouchGesture then
							NAgui.releaseTouchGesture(bar, touchMode, pointer);
						end;
						disconnectConn(moveConn);
						disconnectConn(endConn);
						if ctrl._thumbDrag and ctrl._thumbDrag.stop == stop then
							ctrl._thumbDrag = nil;
						end;
						ctrl.scheduleRefresh();
					end;

					ctrl._thumbDrag = {
						stop = stop
					};
					moveConn = Services.UserInputService.InputChanged:Connect(function(changedInput)
						if not active then
							return;
						end;
						const inputType = changedInput.UserInputType;
						if inputType ~= Enum.UserInputType.MouseMovement
							and not (inputType == Enum.UserInputType.Touch and changedInput == pointer) then
							return;
						end;
						const target = ctrl.getTarget();
						if not target then
							stop();
							return;
						end;
						const trackMain = ctrl.axis == "X" and track.AbsoluteSize.X or track.AbsoluteSize.Y;
						const thumbMain = ctrl.axis == "X" and thumb.AbsoluteSize.X or thumb.AbsoluteSize.Y;
						const trackTravel = math.max(0, trackMain - thumbMain);
						const inputPos = ctrl.axis == "X" and changedInput.Position.X or changedInput.Position.Y;
						const trackPos = ctrl.axis == "X" and track.AbsolutePosition.X or track.AbsolutePosition.Y;
						const rawPos = inputPos - trackPos - offset;
						const thumbPos = math.clamp(rawPos, 0, trackTravel);
						const percent = trackTravel > 0 and (thumbPos / trackTravel) or 0;
						ctrl.scrollTo(percent * ctrl.getMaxPosition(target));
					end);
					endConn = Services.UserInputService.InputEnded:Connect(function(endedInput)
						if endedInput.UserInputType == Enum.UserInputType.MouseButton1
							or (endedInput.UserInputType == Enum.UserInputType.Touch and endedInput == pointer) then
							stop();
						end;
					end);
				end);
				ctrl._widgetConns.ancestry = bar.AncestryChanged:Connect(function(_, parent)
					if not parent then
						ctrl.stopArrowHold();
						ctrl.stopThumbDrag();
						disconnectAll(ctrl._widgetConns);
						ctrl._widgetRoot = nil;
					else
						ctrl.scheduleRefresh();
					end;
				end);
			end;

			ctrl._installed = true;
			ctrl.setTarget(ctrl.getTarget());
			return ctrl;
		end;

		return ctrl;
	end;

	function registry.refreshAll()
		for _, ctrl in registry.controllers do
			if ctrl and ctrl.install and ctrl._installed ~= true then
				pcall(ctrl.install)
			elseif ctrl and ctrl.scheduleRefresh then
				pcall(ctrl.scheduleRefresh)
			end
		end
	end


	registry.frames = registry.frames or {}
	registry.nextId = registry.nextId or 0

	const function scaleOf(obj)
		return math.max(0.01, NAmanage.GetUIScaleFactor and NAmanage.GetUIScaleFactor(obj) or registry.getScale())
	end
	const function set(obj, key, value)
		if obj[key] ~= value then obj[key] = value end
	end
	const function overlayParent(target)
		local parent = target.Parent
		while parent and parent:IsA("GuiObject") and (parent:FindFirstChildOfClass("UIListLayout") or parent:FindFirstChildOfClass("UIGridLayout") or parent:FindFirstChildOfClass("UIPageLayout")) do
			parent = parent.Parent
		end
		return parent
	end
	const function makeWidgets(parent, axis)
		const horizontal = axis == "X"
		const accent = NAUISTROKER or Color3.fromRGB(155, 100, 255)
		const function make(class, owner, name, color)
			const obj = InstanceNew(class)
			obj.Name = name
			obj.BorderSizePixel = 0
			obj.BackgroundColor3 = color
			obj.BackgroundTransparency = 0.12
			if obj:IsA("TextButton") then
				obj.AutoButtonColor = false
				obj.Text = ""
				obj.TextColor3 = Color3.fromRGB(232, 234, 242)
				obj.TextSize = 13
				obj.FontFace = NAmanage.uiBoldFont
			end
			const corner = InstanceNew("UICorner", obj)
			corner.CornerRadius = UDim.new(0, 4)
			obj.Parent = owner
			return obj
		end
		const bar = make("Frame", parent, horizontal and "CustomHorizontalScrollBar" or "CustomScrollBar", Color3.fromRGB(21, 22, 29))
		bar.Visible = false
		bar.ClipsDescendants = true
		const stroke = InstanceNew("UIStroke", bar)
		stroke.Name = "UIStroker"
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = accent
		stroke.Thickness = 1
		stroke.Transparency = 0.35
		const up = make("TextButton", bar, horizontal and "Left" or "Up", Color3.fromRGB(31, 32, 42))
		const down = make("TextButton", bar, horizontal and "Right" or "Down", Color3.fromRGB(31, 32, 42))
		up.Text = horizontal and "<" or "^"
		down.Text = horizontal and ">" or "v"
		const track = make("TextButton", bar, "Track", Color3.fromRGB(23, 24, 31))
		const thumb = make("TextButton", track, "Thumb", accent)
		thumb.BackgroundTransparency = 0.05
		return { bar = bar, upButton = up, downButton = down, track = track, thumb = thumb }
	end

	function registry.layout(rec)
		if rec.dead or rec.layoutBusy or not rec.target.Parent or not rec.holder or not rec.widgets.Y or not rec.widgets.X then return end
		rec.layoutBusy = true
		const target = rec.target
		const parent = overlayParent(target)
		if not parent then rec.layoutBusy = false return end
		if rec.holder.Parent ~= parent then rec.holder.Parent = parent end
		const scale = scaleOf(target)
		if not target.Parent:IsA("GuiBase2d") then rec.layoutBusy = false return end
		const slim = rec.Y.config.style == "slim" or rec.X.config.style == "slim"
		local parentSize = target.Parent:IsA("ScrollingFrame") and target.Parent.AbsoluteCanvasSize or target.Parent.AbsoluteSize
		if slim then
			const pad = target.Parent:FindFirstChildOfClass("UIPadding")
			if pad then
				parentSize = Vector2.new(
					math.max(0, parentSize.X * (1 - pad.PaddingLeft.Scale - pad.PaddingRight.Scale) - (pad.PaddingLeft.Offset + pad.PaddingRight.Offset) * scale),
					math.max(0, parentSize.Y * (1 - pad.PaddingTop.Scale - pad.PaddingBottom.Scale) - (pad.PaddingTop.Offset + pad.PaddingBottom.Offset) * scale)
				)
			end
		end
		const width = math.max(0, parentSize.X / scale * rec.size.X.Scale + rec.size.X.Offset)
		const height = math.max(0, parentSize.Y / scale * rec.size.Y.Scale + rec.size.Y.Offset)
		const vp = NAmanage.ExecutorWindowSizing and NAmanage.ExecutorWindowSizing.GetLogicalViewport()
		const compact = IsOnMobile or (vp and NAmanage.ExecutorWindowSizing.IsTouchCompact(vp)) or Services.UserInputService.TouchEnabled and not Services.UserInputService.MouseEnabled
		const thick = slim and (compact and 10 or 6) or (compact and (vp and vp.Y < 400 and 16 or 24) or 12)
		const vSize = math.min(thick, math.max(4, width * 0.22))
		const hSize = math.min(thick, math.max(4, height * 0.22))
		const direction = target.ScrollingDirection
		const allowY = direction ~= Enum.ScrollingDirection.X
		const allowX = direction ~= Enum.ScrollingDirection.Y
		local needY, needX = false, false
		for _ = 1, 2 do
			const yView = rec.Y.config.getVisibleSpace and rec.Y.getVisibleSpace(target) or math.max(0, height - (needX and hSize + 2 or 0))
			const xView = rec.X.config.getVisibleSpace and rec.X.getVisibleSpace(target) or math.max(0, width - (needY and vSize + 2 or 0))
			needY = allowY and rec.Y.getTotalSpace(target) - yView > 0.5
			needX = allowX and rec.X.getTotalSpace(target) - xView > 0.5
		end
		const reserveX = needY and vSize + 2 or 0
		const reserveY = needX and hSize + 2 or 0
		rec.appliedSize = UDim2.new(rec.size.X.Scale, rec.size.X.Offset - reserveX, rec.size.Y.Scale, rec.size.Y.Offset - reserveY)
		rec.appliedPosition = UDim2.new(rec.position.X.Scale, rec.position.X.Offset - reserveX * target.AnchorPoint.X, rec.position.Y.Scale, rec.position.Y.Offset - reserveY * target.AnchorPoint.Y)
		set(target, "Size", rec.appliedSize)
		set(target, "Position", rec.appliedPosition)
		const holderScale = scaleOf(rec.holder)
		const ratio = scale / holderScale
		const parentPos = parent:IsA("GuiBase2d") and parent.AbsolutePosition or Vector2.zero
		local pos = (target.AbsolutePosition - parentPos) / holderScale
		if slim then
			const pad = parent:FindFirstChildOfClass("UIPadding")
			if pad then
				const logicalSize = parent.AbsoluteSize / holderScale
				pos -= Vector2.new(logicalSize.X * pad.PaddingLeft.Scale + pad.PaddingLeft.Offset, logicalSize.Y * pad.PaddingTop.Scale + pad.PaddingTop.Offset)
			end
		end
		set(rec.holder, "Position", UDim2.fromOffset(pos.X, pos.Y))
		set(rec.holder, "Size", UDim2.fromOffset(width * ratio, height * ratio))
		const z = math.max(target.ZIndex, target.Parent:IsA("GuiObject") and target.Parent.ZIndex or 1) + 3
		set(rec.holder, "ZIndex", z)
		for _, axis in { "Y", "X" } do
			const widgets = rec.widgets[axis]
			const horizontal = axis == "X"
			const cross = (horizontal and hSize or vSize) * ratio
			const length = math.max(0, horizontal and width - reserveX or height - reserveY) * ratio
			const arrow = slim and 0 or math.min(cross, length / 3)
			set(widgets.bar, "Position", horizontal and UDim2.fromOffset(0, height * ratio - cross) or UDim2.fromOffset(width * ratio - cross, 0))
			set(widgets.bar, "Size", horizontal and UDim2.fromOffset(length, cross) or UDim2.fromOffset(cross, length))
			set(widgets.upButton, "Size", horizontal and UDim2.new(0, arrow, 1, 0) or UDim2.new(1, 0, 0, arrow))
			set(widgets.downButton, "Position", horizontal and UDim2.new(1, -arrow, 0, 0) or UDim2.new(0, 0, 1, -arrow))
			set(widgets.downButton, "Size", widgets.upButton.Size)
			set(widgets.track, "Position", horizontal and UDim2.fromOffset(arrow, 0) or UDim2.fromOffset(0, arrow))
			set(widgets.track, "Size", horizontal and UDim2.new(1, -arrow * 2, 1, 0) or UDim2.new(1, 0, 1, -arrow * 2))
			set(widgets.bar, "ZIndex", z)
			set(widgets.upButton, "ZIndex", z + 1)
			set(widgets.downButton, "ZIndex", z + 1)
			set(widgets.track, "ZIndex", z + 1)
			set(widgets.thumb, "ZIndex", z + 2)
			rec[axis].config.minThumb = (compact and 28 or 18) * ratio
		end
		rec.layoutBusy = false
	end

	function registry.detach(target, restore)
		const rec = registry.frames[target]
		if not rec then return end
		rec.dead = true
		registry.frames[target] = nil
		disconnectAll(rec.conns)
		disconnectAll(rec.ancestors)
		for _, axis in { "Y", "X" } do
			const ctrl = rec[axis]
			registry.controllers[ctrl.name] = nil
			ctrl.disconnectTarget()
			disconnectAll(ctrl._widgetConns)
			ctrl.config = {}
		end
		if rec.holder then rec.holder:Destroy() end
		if restore then
			pcall(function()
			target.Size, target.Position = rec.size, rec.position
			target.ScrollBarThickness = rec.nativeThickness
			target.ScrollBarImageTransparency = rec.nativeTransparency
			target.Active = rec.nativeActive
			target.VerticalScrollBarInset = rec.nativeVerticalInset
			target.HorizontalScrollBarInset = rec.nativeHorizontalInset
			end)
		end
	end

	function registry.attach(target, config)
		if registry.dead or not isScrollingFrame(target) or target:GetAttribute("NACustomScrollSkip") == true then return nil end
		config = type(config) == "table" and config or {}
		const axis = config.axis == "X" and "X" or "Y"
		local rec = registry.frames[target]
		if not rec then
			rec = { target = target, size = target.Size, position = target.Position, nativeThickness = target.ScrollBarThickness, nativeTransparency = target.ScrollBarImageTransparency, nativeActive = target.Active, nativeVerticalInset = target.VerticalScrollBarInset, nativeHorizontalInset = target.HorizontalScrollBarInset, conns = {}, ancestors = {}, widgets = {} }
			registry.nextId += 1
			const id = registry.nextId
			for _, key in { "Y", "X" } do
				rec[key] = registry.create("auto_scroll_"..id.."_"..key, {
					axis = key,
					getWidgets = function() return rec.widgets[key] end,
					getTarget = function() return target end,
					layoutForTarget = function() registry.layout(rec) end,
					isActive = function()
						return not rec.dead and target.ScrollingEnabled and target:GetAttribute("NACustomScrollSkip") ~= true
							and (key == "X" and target.ScrollingDirection ~= Enum.ScrollingDirection.Y or key == "Y" and target.ScrollingDirection ~= Enum.ScrollingDirection.X)
					end,
				})
			end
			registry.frames[target] = rec
			const holder = InstanceNew("Frame")
			rec.holder = holder
			holder.Name = "NA_Scrollbars"
			holder.BackgroundTransparency = 1
			holder.BorderSizePixel = 0
			holder:SetAttribute("NACustomScrollOverlay", true)
			for _, key in { "Y", "X" } do rec.widgets[key] = makeWidgets(holder, key) end
			const function refresh()
				if not rec.dead then
					rec.Y.scheduleRefresh()
					rec.X.scheduleRefresh()
				end
			end
			rec.refresh = refresh
			const function ancestors()
				disconnectAll(rec.ancestors)
				local parent = target.Parent
				while parent do
					if parent:IsA("GuiObject") then
						table.insert(rec.ancestors, parent:GetPropertyChangedSignal("Visible"):Connect(refresh))
					elseif parent:IsA("ScreenGui") then
						table.insert(rec.ancestors, parent:GetPropertyChangedSignal("Enabled"):Connect(refresh))
					end
					parent = parent.Parent
				end
			end
			table.insert(rec.conns, target:GetPropertyChangedSignal("Size"):Connect(function()
				if target.Size ~= rec.appliedSize then rec.size = target.Size refresh() end
			end))
			table.insert(rec.conns, target:GetPropertyChangedSignal("Position"):Connect(function()
				if target.Position ~= rec.appliedPosition then rec.position = target.Position refresh() end
			end))
			for _, prop in { "AbsoluteSize", "AbsolutePosition", "AbsoluteCanvasSize", "Visible", "ScrollingDirection", "ScrollingEnabled", "ZIndex" } do
				table.insert(rec.conns, target:GetPropertyChangedSignal(prop):Connect(refresh))
			end
			for _, prop in { "ScrollBarThickness", "ScrollBarImageTransparency" } do
				table.insert(rec.conns, target:GetPropertyChangedSignal(prop):Connect(function()
					if not rec.dead then rec.Y.applyTargetDefaults(target) end
				end))
			end
			table.insert(rec.conns, target:GetAttributeChangedSignal("NACustomScrollSkip"):Connect(refresh))
			table.insert(rec.conns, target.AncestryChanged:Connect(function()
				if rec.dead then return end
				if not target.Parent then registry.detach(target, true) return end
				if registry.root and not target:IsDescendantOf(registry.root) then registry.detach(target, true) return end
				ancestors()
				refresh()
			end))
			table.insert(rec.conns, target.Destroying:Connect(function() registry.detach(target, false) end))
			ancestors()
			holder.Parent = overlayParent(target)
			rec.Y.install()
			rec.X.install()
		end
		const ctrl = rec[axis]
		for key, value in config do
			if key ~= "axis" and key ~= "getWidgets" and key ~= "getTarget" and key ~= "layoutForTarget" then ctrl.config[key] = value end
		end
		ctrl.step = config.step or ctrl.step
		if config.style == "slim" then
			for _, widgets in rec.widgets do
				widgets.bar.BackgroundTransparency = 1
				widgets.track.BackgroundTransparency = 1
				widgets.upButton.Visible = false
				widgets.downButton.Visible = false
				widgets.thumb.BackgroundColor3 = Color3.fromRGB(151, 133, 174)
				widgets.thumb.BackgroundTransparency = 0.35
				const stroke = widgets.bar:FindFirstChildOfClass("UIStroke")
				if stroke then stroke.Transparency = 1 end
			end
		end
		ctrl.scheduleRefresh()
		return ctrl
	end

	function registry.install(root)
		if registry.root == root then return registry end
		registry.dead = false
		if registry.rootConn then registry.rootConn:Disconnect() end
		registry.root = root
		if not root then return registry end
		const function attach(obj)
			if obj:IsA("ScrollingFrame") then registry.attach(obj) end
		end
		registry.rootConn = root.DescendantAdded:Connect(function(obj)
			if obj:IsA("ScrollingFrame") then
				Defer(function()
					if registry.root == root and obj:IsDescendantOf(root) then attach(obj) end
				end)
			end
		end)
		for _, obj in root:GetDescendants() do attach(obj) end
		return registry
	end

	function registry.destroy()
		registry.dead = true
		if registry.rootConn then registry.rootConn:Disconnect() registry.rootConn = nil end
		registry.root = nil
		const targets = {}
		for target in registry.frames do table.insert(targets, target) end
		for _, target in targets do registry.detach(target, true) end
		for name, ctrl in registry.controllers do
			ctrl.disconnectTarget()
			disconnectAll(ctrl._widgetConns)
			ctrl.config = {}
			registry.controllers[name] = nil
		end
		table.clear(registry._byTarget)
	end

	const function route(target)
		local current = target
		const proxy = {}
		proxy.setTarget = function(nextTarget)
			current = nextTarget
			return registry.attach(current)
		end
		proxy.applyPageDefaults = function(page)
			const ctrl = registry.attach(page)
			if ctrl then ctrl.applyTargetDefaults(page) end
		end
		for _, method in { "install", "refresh", "scheduleRefresh", "hide", "stopArrowHold", "stopThumbDrag" } do
			proxy[method] = function(...)
				const ctrl = registry.attach(current)
				if ctrl then return ctrl[method](...) end
			end
		end
		return proxy
	end

	NAmanage.CreateCustomScrollbar = registry.attach
	NAmanage.InstallCustomScrollbars = registry.install
	if isScrollingFrame(NAUIMANAGER.SettingsTabs) then
		NAUIMANAGER.SettingsTabs:SetAttribute("NACustomScrollSkip", true)
	end
	registry.install(NAStuff.NASCREENGUI)
	NAmanage.SettingsScroll = route(NAUIMANAGER.SettingsList)
	for name, target in {
		ChatScroll = NAUIMANAGER.chatLogs,
		NAChatMessagesScroll = NAUIMANAGER.NAchatChatScroll,
		NAChatUsersScroll = NAUIMANAGER.NAchatUsersScroll,
		CommandsScroll = NAUIMANAGER.commandsList,
		CommandKeybindsScroll = NAUIMANAGER.CommandKeybindsList,
		WaypointScroll = NAUIMANAGER.WaypointList,
		BindersScroll = NAUIMANAGER.BindersList,
		ConsoleScroll = NAUIMANAGER.NAconsoleLogs,
		ScriptHubScroll = NAUIMANAGER.ScriptHubContainer and NAUIMANAGER.ScriptHubContainer:FindFirstChild("Results"),
		SubplaceViewerScroll = NAUIMANAGER.SubplaceViewerContainer and NAUIMANAGER.SubplaceViewerContainer:FindFirstChild("List"),
		ServerListScroll = NAUIMANAGER.ServerListContainer and NAUIMANAGER.ServerListContainer:FindFirstChild("List"),
		PluginsScroll = NAUIMANAGER.PluginsList,
	} do NAmanage[name] = registry.attach(target) end
	NAmanage.PluginsHorizontalScroll = registry.attach(NAUIMANAGER.PluginsList, { axis = "X", step = 96 })
	NAmanage.RegisterUnloadCleanup("CustomScrollbars", registry.destroy, 100)
end;
NAStuff.settingsAllDirty = true;
NAmanage.markAllTabDirty = function(tabName)
	if not tabName or not NA_TABS or tabName == NA_TABS.TAB_ALL then
		return;
	end;
	NAStuff.settingsAllDirty = true;
	const info = TabManager.tabs and TabManager.tabs[tabName];
	if info then
		info.elementsDirty = true;
	end;
end;
NAmanage.getAllTabWrapper = function(page, createIfMissing)
	if not page then
		return nil;
	end;
	local found = nil;
	for _, child in page:GetChildren() do
		if child:IsA("GuiObject") and NAmanage.GetAttr(child, "NAAllWrapper") then
			if not found then
				found = child;
			else
				child:Destroy();
			end;
		end;
	end;
	if found or not createIfMissing then
		return found;
	end;
	const merged = InstanceNew("Frame");
	merged.Name = "NAAllMerged";
	merged.BackgroundTransparency = 1;
	merged.Size = UDim2.new(1, 0, 0, 0);
	merged.AutomaticSize = Enum.AutomaticSize.Y;
	merged.LayoutOrder = -1;
	NAmanage.SetAttr(merged, "NAAllWrapper", true);
	merged.Parent = page;

	const ml = InstanceNew("UIListLayout");
	ml.FillDirection = Enum.FillDirection.Vertical;
	ml.SortOrder = Enum.SortOrder.LayoutOrder;
	ml.Padding = UDim.new(0, 3);
	ml.Parent = merged;
	return merged;
end;
NAmanage.registerElementForCurrentTab = function(instance, targetTabName)
	if not instance then
		return;
	end;
	const currentName = targetTabName or (NAgui.getSettingsTabContext and NAgui.getSettingsTabContext()) or TabManager.current;
	if not currentName or NA_TABS.TAB_ALL and currentName == NA_TABS.TAB_ALL then
		return;
	end;
	if not NAStuff.elementOriginalParent[instance] then
		NAStuff.elementOriginalParent[instance] = instance.Parent;
	end;
	pcall(function()
		NAmanage.SetAttr(instance, "NAOriginalTab", currentName);
	end);
	const info = TabManager.tabs and TabManager.tabs[currentName];
	if info then
		info.elements = info.elements or {};
		Insert(info.elements, instance);
		info.elementsDirty = true;
	end;
	NAmanage.markAllTabDirty(currentName);
end;
NAmanage.clearAllTabWrappers = function(page)
	if not page then
		return;
	end;
	for _, child in page:GetChildren() do
		if child:IsA("GuiObject") and NAmanage.GetAttr(child, "NAAllWrapper") then
			for _, element in child:GetChildren() do
				if element:IsA("GuiObject") then
					local originalParent = NAStuff.elementOriginalParent[element];
					if not originalParent then
						const originalTab = NAmanage.GetAttr(element, "NAOriginalTab");
						if originalTab and TabManager.tabs then
							const info = TabManager.tabs[originalTab];
							originalParent = info and info.page;
						end;
					end;
					originalParent = originalParent or page;
					const origOrder = NAmanage.GetAttr(element, "NAOrigOrder");
					if typeof(origOrder) == "number" then
						element.LayoutOrder = origOrder;
					end;
					if element.Parent ~= originalParent then
						element.Parent = originalParent;
					end;
				end;
			end;
			child:Destroy();
		end;
	end;
end;
NAmanage.restoreAllTabElements = function()
	const allInfo = TabManager.tabs and NA_TABS.TAB_ALL and TabManager.tabs[NA_TABS.TAB_ALL] or nil;
	if allInfo and allInfo.page then
		NAmanage.clearAllTabWrappers(allInfo.page);
	end;
end;
NAmanage.collectTabElements = function(tabInfo, tabName)
	const cached = tabInfo and tabInfo.elements;
	if type(cached) == "table" and #cached > 0 and not tabInfo.elementsDirty then
		const valid = {};
		for _, element in cached do
			if typeof(element) == "Instance" and element.Parent and element:IsA("GuiObject") then
				Insert(valid, element);
			end;
		end;
		table.sort(valid, function(a, b)
			return (a.LayoutOrder or 0) < (b.LayoutOrder or 0);
		end);
		tabInfo.elements = valid;
		return valid;
	end;
	const elements = {};
	if not tabInfo or (not tabInfo.page) then
		return elements;
	end;
	for _, child in tabInfo.page:GetChildren() do
		if child:IsA("GuiObject") and (not NAmanage.GetAttr(child, "NAAllWrapper")) and (not child:IsA("UIListLayout")) and (not child:IsA("UIPadding")) and (not child:IsA("UIPageLayout")) then
			Insert(elements, child);
		end;
	end;
	table.sort(elements, function(a, b)
		return (a.LayoutOrder or 0) < (b.LayoutOrder or 0);
	end);
	tabInfo.elements = elements;
	for _, element in elements do
		if not NAStuff.elementOriginalParent[element] then
			NAStuff.elementOriginalParent[element] = tabInfo.page;
		end;
		pcall(function()
			NAmanage.SetAttr(element, "NAOriginalTab", tabName);
		end);
	end;
	tabInfo.elementsDirty = false;
	return elements;
end;
NAmanage.mountTabElements = function(tabInfo, tabName)
	if not tabInfo or (not tabInfo.page) then
		return 0;
	end;
	local moved = 0;
	const elements = NAmanage.collectTabElements(tabInfo, tabName);
	for index, element in elements do
		if element and element.Parent and element.Parent ~= tabInfo.page then
			const origOrder = NAmanage.GetAttr(element, "NAOrigOrder");
			if typeof(origOrder) == "number" then
				element.LayoutOrder = origOrder;
			end;
			element.Parent = tabInfo.page;
			moved += 1;
		end;
		if NAgui.SettingsBuildStep and index % 4 == 0 then
			NAgui.SettingsBuildStep("mount");
		end;
	end;
	return moved;
end;
NAmanage.prepareAllTabDisplay = function(allInfo)
	if not allInfo or (not allInfo.page) then
		return;
	end;
	const page = allInfo.page;
	local layout = page:FindFirstChildWhichIsA("UIListLayout");
	if not layout then
		layout = InstanceNew("UIListLayout");
		layout.FillDirection = Enum.FillDirection.Vertical;
		layout.SortOrder = Enum.SortOrder.LayoutOrder;
		layout.Padding = UDim.new(0, 10);
		layout.Parent = page;
	else
		layout.SortOrder = Enum.SortOrder.LayoutOrder;
	end;
	if page:IsA("ScrollingFrame") then
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y;
		page.CanvasPosition = Vector2.new(0, 0);
	end;
	const merged = NAmanage.getAllTabWrapper(page, true);
	if merged and not NAStuff.settingsAllDirty then
		return;
	end;
	local cursor = 0;
	for _, tabName in TabManager.order do
		if tabName ~= NA_TABS.TAB_ALL then
			const tabInfo = TabManager.tabs[tabName];
			if tabInfo then
				const elements = NAmanage.collectTabElements(tabInfo, tabName);
				for index, element in elements do
					if NAmanage.GetAttr(element, "NAHideInAll") == true then
						continue;
					end;
					if NAmanage.GetAttr(element, "NAOrigOrder") == nil then
						NAmanage.SetAttr(element, "NAOrigOrder", element.LayoutOrder or 0);
					end;
					element.LayoutOrder = cursor;
					cursor += 1;
					if element.Parent ~= merged then
						element.Parent = merged;
					end;
					if NAgui.SettingsBuildStep and index % 4 == 0 then
						NAgui.SettingsBuildStep("mount");
					end;
				end;
			end;
		end;
	end;
	NAStuff.settingsAllDirty = false;
	if page:IsA("ScrollingFrame") then
		updateCanvasSize(page, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
	end;
end;
NAmanage.updateTabVisual = function(tabInfo, isActive)
	if not tabInfo then
		return;
	end;
	tabInfo._isActive = isActive and true or false;
	if not tabInfo.button then
		return;
	end;
	const btn = tabInfo.button;
	btn.BackgroundTransparency = isActive and (tonumber(btn:GetAttribute("NAActiveAlpha")) or .1) or (tonumber(btn:GetAttribute("NAInactiveAlpha")) or .25);
	const stroke = btn:FindFirstChildWhichIsA("UIStroke", true);
	if stroke then
		NAgui.RegisterColoredStroke(stroke);
		if btn:GetAttribute("NAInactiveAlpha") ~= nil then stroke.Transparency = isActive and .7 or 1 end;
		const computeColor = NAmanage.getTabStrokeColor;
		if typeof(computeColor) == "function" then
			stroke.Color = computeColor(isActive);
		else
			stroke.Color = NAUISTROKER or DEFAULT_UI_STROKE_COLOR;
		end;
	end;
	const title = btn:FindFirstChild("Title");
	if title then
		if originalIO.applyTabDisplayText then
			originalIO.applyTabDisplayText(tabInfo, {
				isActive = isActive,
				defaultColor = NAUISTROKER or DEFAULT_UI_STROKE_COLOR
			});
		end;
		title.TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(234, 234, 244);
	end;
end;
NAgui.getActiveTab = function()
	return TabManager.current;
end;

NAgui._settingsTabContexts = NAgui._settingsTabContexts or setmetatable({}, { __mode = "k" })
NAgui._settingsMainContextKey = NAgui._settingsMainContextKey or {}
NAgui.getSettingsThreadKey = function()
	return coroutine.running() or NAgui._settingsMainContextKey
end
NAgui.getSettingsTabContext = function()
	const contexts = NAgui._settingsTabContexts
	if type(contexts) ~= "table" then
		return nil
	end
	return contexts[NAgui.getSettingsThreadKey()]
end
NAgui.setSettingsTabContext = function(tabName)
	const contexts = NAgui._settingsTabContexts
	if type(contexts) ~= "table" then
		return
	end
	const key = NAgui.getSettingsThreadKey()
	if tabName == nil then
		contexts[key] = nil
	else
		contexts[key] = tabName
	end
end
NAgui.withSettingsTabContext = function(tabName, callback)
	if type(callback) ~= "function" then
		return nil
	end
	const key = NAgui.getSettingsThreadKey()
	const contexts = NAgui._settingsTabContexts
	const previous = contexts[key]
	contexts[key] = tabName
	const results = table.pack(pcall(callback))
	if previous == nil then
		contexts[key] = nil
	else
		contexts[key] = previous
	end
	if not results[1] then
		error(results[2], 0)
	end
	return Unpack(results, 2, results.n)
end

NAmanage.ClearSettingsTabPage = NAmanage.ClearSettingsTabPage or function(tabName)
	const info = tabName and TabManager and TabManager.tabs and TabManager.tabs[tabName]
	const page = info and info.page
	if typeof(page) ~= "Instance" then
		return false
	end
	for _, child in page:GetChildren() do
		const keep = child:IsA("UIListLayout") or child:IsA("UIPadding") or child:IsA("UIGridLayout") or child:IsA("UIPageLayout")
		if not keep then
			child:Destroy()
		end
	end
	info.elements = {}
	info.layoutIndex = 0
	return true
end

NAmanage.RegisterLazySettingsTab = NAmanage.RegisterLazySettingsTab or function(tabName, builder)
	if type(tabName) ~= "string" or type(builder) ~= "function" then
		return false
	end
	NAmanage.LazySettingsTabs = type(NAmanage.LazySettingsTabs) == "table" and NAmanage.LazySettingsTabs or {}
	NAmanage.LazySettingsTabs[tabName] = {
		builder = builder;
		built = false;
		building = false;
	}
	return true
end

NAmanage.BuildLazySettingsTab = NAmanage.BuildLazySettingsTab or function(tabName)
	const store = type(NAmanage.LazySettingsTabs) == "table" and NAmanage.LazySettingsTabs or nil
	const entry = store and store[tabName]
	if not entry or entry.built == true or entry.building == true then
		return entry and entry.built == true
	end
	entry.building = true
	NAmanage.MarkExternalLagProbe("settings_lazy_build_start:"..tostring(tabName))
	NAmanage.ClearSettingsTabPage(tabName)
	local ok, err = NAgui.withSettingsTabContext(tabName, entry.builder)
	entry.building = false
	entry.built = ok == true
	NAmanage.MarkExternalLagProbe((ok and "settings_lazy_build_done:" or "settings_lazy_build_error:")..tostring(tabName))
	if not ok then
		warn(err)
		return false
	end
	const info = TabManager and TabManager.tabs and TabManager.tabs[tabName]
	if info and info.page and TabManager.current == tabName then
		if updateCanvasSize then
			pcall(updateCanvasSize, info.page, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil)
		end
		if NAmanage.SettingsScroll and NAmanage.SettingsScroll.setTarget then
			pcall(NAmanage.SettingsScroll.setTarget, info.page)
		end
	end
	return true
end
NAgui.getSettingsTarget = function()
	const tabName = NAgui.getSettingsTabContext() or TabManager.current
	const info = tabName and TabManager.tabs and TabManager.tabs[tabName]
	const page = info and info.page or (NAUIMANAGER and NAUIMANAGER.SettingsList)
	return page, tabName
end

NAgui._nextLayoutOrder = function(targetTabName)
	const resolvedTabName = targetTabName or NAgui.getSettingsTabContext() or TabManager.current
	const active = resolvedTabName and TabManager.tabs[resolvedTabName];
	if active then
		active.layoutIndex = (active.layoutIndex or 0) + 1;
		return active.layoutIndex;
	elseif TabManager.fallback then
		TabManager.fallback.layoutIndex = (TabManager.fallback.layoutIndex or 0) + 1;
		TabManager.fallbackIndex = TabManager.fallback.layoutIndex;
		return TabManager.fallback.layoutIndex;
	else
		TabManager.fallbackIndex = (TabManager.fallbackIndex or 0) + 1;
		return TabManager.fallbackIndex;
	end;
end;
NAgui.setTab = function(name, opts)
	opts = opts or {};
	const info = name and TabManager.tabs[name];
	if not info then
		return nil;
	end;
	const previousTab = TabManager.current;
	const isAllTab = NA_TABS and name == NA_TABS.TAB_ALL;
	const buildState = NAgui.SettingsBuildState;
	const settingsBuildActive = NAStuff.SettingsBuildRunning == true and type(buildState) == "table" and buildState.background == true;
	const backgroundBuild = settingsBuildActive and opts.user ~= true and opts.forceMount ~= true;
	if settingsBuildActive and opts.user == true then
		buildState.userInteracted = true;
		buildState.userSelectedTab = name;
	end;
	if backgroundBuild then
		if NAgui.setSettingsTabContext then
			NAgui.setSettingsTabContext(name);
		end;
		if buildState.userInteracted == true then
			return info.page;
		end;
		TabManager.current = name;
		if not isAllTab then
			TabManager.lastNonAll = name;
		end;
		const keepMounted = name == ((NA_TABS and NA_TABS.TAB_GENERAL) or nil);
		if info.page then
			if info.page.Visible then info.page.Visible = false end;
			if keepMounted and TabManager.container then
				if info.page.Parent ~= TabManager.container then
					info.page.Parent = TabManager.container;
				end;
			elseif info.page.Parent then
				info.page.Parent = nil;
			end;
			NAUIMANAGER.SettingsList = info.page;
		end;
		for tabName, tabInfo in TabManager.tabs do
			if tabInfo.page then
				if tabInfo.page.Visible then tabInfo.page.Visible = false end;
				const keepTabMounted = tabName == ((NA_TABS and NA_TABS.TAB_GENERAL) or nil);
				if keepTabMounted and TabManager.container then
					if tabInfo.page.Parent ~= TabManager.container then
						tabInfo.page.Parent = TabManager.container;
					end;
				elseif tabInfo.page.Parent then
					tabInfo.page.Parent = nil;
				end;
			end;
			if tabInfo._isActive ~= (tabName == name) then
				NAmanage.updateTabVisual(tabInfo, tabName == name);
			end;
		end;
		return info.page;
	end;
	if previousTab == name then
		if name == NA_TABS.TAB_BASIC_INFO and NAgui.RefreshBasicInfo then
			pcall(NAgui.RefreshBasicInfo);
		end;
		if info.page then
			if TabManager.container and info.page.Parent ~= TabManager.container then info.page.Parent = TabManager.container end;
			info.page.Visible = true;
			NAUIMANAGER.SettingsList = info.page;
			if NAmanage.SettingsScroll and NAmanage.SettingsScroll.setTarget then
				NAmanage.SettingsScroll.setTarget(info.page);
			end;
		end;
		if isAllTab and NAStuff.settingsAllDirty then
			NAmanage.prepareAllTabDisplay(info);
		end;
		return info.page;
	end;
	if not isAllTab then
		const moved = NAmanage.mountTabElements(info, name);
		if moved > 0 then
			NAStuff.settingsAllDirty = true;
		end;
	end;
	TabManager.current = name;
	if not isAllTab then
		TabManager.lastNonAll = name;
	end;
	if name == NA_TABS.TAB_BASIC_INFO and NAgui.RefreshBasicInfo then
		pcall(NAgui.RefreshBasicInfo);
	end;
	if info.page then
		NAUIMANAGER.SettingsList = info.page;
	end;
	const targetContainer = TabManager.container or (TabManager.defaultPage and TabManager.defaultPage.Parent);
	for tabName, tabInfo in TabManager.tabs do
		const isActive = tabName == name;
		if tabInfo.page then
			if isActive then
				if targetContainer and tabInfo.page.Parent ~= targetContainer then
					tabInfo.page.Parent = targetContainer;
				end;
				tabInfo.page.Visible = true;
				pcall(function() tabInfo.page.AutomaticCanvasSize = Enum.AutomaticSize.Y end);
			else
				tabInfo.page.Visible = false;
				if targetContainer and tabInfo.page.Parent == targetContainer then
					tabInfo.page.Parent = nil;
				end;
			end;
		end;
		NAmanage.updateTabVisual(tabInfo, isActive);
	end;
	if isAllTab then
		NAmanage.prepareAllTabDisplay(info);
	elseif info.page and info.page:IsA("ScrollingFrame") then
		updateCanvasSize(info.page, NAUIMANAGER and NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
	end;
	if NAmanage.SettingsScroll and NAmanage.SettingsScroll.setTarget then
		NAmanage.SettingsScroll.setTarget(info.page);
	end;
	return info.page;
end;
NAmanage.SetSearch = NAmanage.SetSearch or {};
NAmanage.SetSearch.state = NAmanage.SetSearch.state or {
	active = false,
	last = "",
	vis = {}
};
function NAmanage.SetSearch.ignore(element)
	if not element or typeof(element) ~= "Instance" then
		return true;
	end;
	if not element:IsA("GuiObject") then
		return true;
	end;
	return element:IsA("UIListLayout") or element:IsA("UIPadding") or element:IsA("UIPageLayout");
end;
function NAmanage.SetSearch.tag(element, labelText)
	if not element or typeof(element) ~= "Instance" then
		return;
	end;
	if typeof(labelText) ~= "string" or labelText == "" then
		return;
	end;
	const cleaned = NAmanage.SetSearch.clean(labelText);
	pcall(function()
		NAmanage.SetAttr(element, "NASearchLabel", labelText);
		NAmanage.SetAttr(element, "NASearchText", cleaned);
	end);
end;
function NAmanage.SetSearch.label(element)
	if not element then
		return "";
	end;
	const stored = NAmanage.GetAttr(element, "NASearchLabel");
	if type(stored) == "string" and stored ~= "" then
		return stored;
	end;
	const title = element:FindFirstChild("Title", true);
	if title and (title:IsA("TextLabel") or title:IsA("TextBox") or title:IsA("TextButton")) then
		return title.Text or "";
	end;
	const fallbackNames = {
		"Description",
		"Desc",
		"Information"
	};
	for _, name in fallbackNames do
		const descendant = element:FindFirstChild(name, true);
		if descendant and descendant:IsA("TextLabel") then
			return descendant.Text or "";
		end;
	end;
	const fallback = element:FindFirstChildWhichIsA("TextLabel", true);
	if fallback then
		return fallback.Text or "";
	end;
	return element.Name or "";
end;
function NAmanage.SetSearch.info(element)
	if not element then
		return "";
	end;
	const storedText = NAmanage.GetAttr(element, "NASearchText");
	if type(storedText) == "string" and storedText ~= "" then
		return storedText;
	end;
	local rawText = NAmanage.SetSearch.collectText and NAmanage.SetSearch.collectText(element) or "";
	if rawText == "" then
		rawText = NAmanage.SetSearch.label(element);
	end;
	const cleaned = NAmanage.SetSearch.clean(rawText);
	pcall(function()
		NAmanage.SetAttr(element, "NASearchText", cleaned);
	end);
	return cleaned;
end;
function NAmanage.SetSearch.norm(text)
	text = text or "";
	if NAgui.normalizeCommandFilter then
		text = NAgui.normalizeCommandFilter(text);
	else
		text = Lower(text);
	end;
	text = GSub(text, "^%s*(.-)%s*$", "%1");
	return text;
end;
function NAmanage.SetSearch.clean(text)
	text = text or "";
	local lowered = Lower(text);
	lowered = GSub(lowered, "<[^>]+>", "");
	lowered = GSub(lowered, "%s+", " ");
	lowered = GSub(lowered, "^%s*(.-)%s*$", "%1");
	return lowered;
end;
function NAmanage.SetSearch.collectText(element)
	if not element or typeof(element) ~= "Instance" then
		return "";
	end;
	const parts = {};
	const function walk(obj)
		if not obj or typeof(obj) ~= "Instance" then
			return;
		end;
		if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
			const t = obj.Text;
			if type(t) == "string" and t ~= "" then
				Insert(parts, t);
			end;
		end;
		for _, child in obj:GetChildren() do
			walk(child);
		end;
	end;
	walk(element);
	return Concat(parts, " ");
end;
function NAmanage.SetSearch.reset()
	for element, original in NAmanage.SetSearch.state.vis do
		if typeof(element) == "Instance" and element:IsA("GuiObject") then
			element.Visible = original;
		end;
	end;
	table.clear(NAmanage.SetSearch.state.vis);
	NAmanage.SetSearch.state.active = false;
	NAmanage.SetSearch.state.last = "";
	if NAUIMANAGER and NAUIMANAGER.SettingsList then
		updateCanvasSize(NAUIMANAGER.SettingsList, NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil);
	end;
end;
function NAmanage.SetSearch.match(element, query)
	if query == "" then
		return true;
	end;
	const info = NAmanage.SetSearch.info(element);
	if info == "" then
		return false;
	end;
	return Find(info, query, 1, true) ~= nil;
end;
function NAmanage.SetSearch.isSect(element)
	if not element or typeof(element) ~= "Instance" then
		return false;
	end;
	if NAmanage.GetAttr(element, "NASettingsSection") == true then
		return true;
	end;
	return element.Name == "SectionTitle" and element:IsA("GuiObject");
end;
function NAmanage.SetSearch.apply(rawText)
	const list = NAUIMANAGER.SettingsList
	if not list then return end
	const search = NAmanage.SetSearch
	const state = search.state
	state.revision = (state.revision or 0) + 1
	const revision, tick = state.revision, state.tick
	const query = search.norm(rawText)
	state.last = rawText or ""
	if query == "" then
		if state.active then search.reset() end
		return
	end

	state.active = true
	local children = list:GetChildren()
	for _, child in children do
		if child:IsA("GuiObject") and NAmanage.GetAttr(child, "NAAllWrapper") then
			children = child:GetChildren()
			break
		end
	end
	const low = IsOnMobile == true or (NAmanage.IsLowEndUI and NAmanage.IsLowEndUI())
	const budget = low and 0.0015 or 0.0025
	local deadline = os.clock() + budget
	-- Walking backwards lets each heading inherit its rows' matches in one pass.
	local sectionMatch = false
	for i = #children, 1, -1 do
		if i % 16 == 0 and os.clock() >= deadline then
			Wait()
			deadline = os.clock() + budget
		end
		if state.revision ~= revision or state.tick ~= tick or NAUIMANAGER.SettingsList ~= list then return end
		const element = children[i]
		if not search.ignore(element) then
			const visible = element.Visible
			if state.vis[element] == nil then state.vis[element] = visible end
			local show = search.match(element, query)
			if search.isSect(element) then
				show = show or sectionMatch
				sectionMatch = false
			elseif show then
				sectionMatch = true
			end
			if visible ~= show then element.Visible = show end
		end
	end
	updateCanvasSize(list, NAUIMANAGER.AUTOSCALER and NAUIMANAGER.AUTOSCALER.Scale or nil)
end
function NAmanage.SetSearch.schedule(rawText, delayTime)
	const state = NAmanage.SetSearch.state;
	state.tick = (tonumber(state.tick) or 0) + 1;
	const thisTick = state.tick;
	state.pending = rawText or "";
	const lowImpact = (NAmanage.IsLowEndUI and NAmanage.IsLowEndUI()) or IsOnMobile == true;
	local waitTime = delayTime;
	if waitTime == nil then
		waitTime = lowImpact and 0.16 or 0.06;
	end;
	Delay(waitTime, function()
		if not NAmanage.SetSearch or NAmanage.SetSearch.state.tick ~= thisTick then
			return;
		end;
		NAmanage.SetSearch.apply(NAmanage.SetSearch.state.pending or "");
	end);
end;
function NAmanage.SetSearch.init()
	const input = NAUIMANAGER.SettingsSearchBox;
	if not input then
		return;
	end;
	NAlib.disconnect("settings_search_text");
	NAlib.connect("settings_search_text", (input:GetPropertyChangedSignal("Text")):Connect(function()
		NAmanage.SetSearch.schedule(input.Text or "");
	end));
	NAmanage.SetSearch.apply(input.Text or "");
end;
NAmanage.SetSearch.init();

originalIO.applyTabIDK=function()
	const baseSetTab = NAgui.setTab
	NAgui.setTab = function(name, opts)
		const page = baseSetTab(name, opts)
		if page then
			NAUIMANAGER.SettingsList = page
		end
		if opts and opts.user == true and NAmanage.BuildLazySettingsTab then
			pcall(NAmanage.BuildLazySettingsTab, name)
		end
		if NAmanage.SetSearch.state.active and NAmanage.SetSearch.state.last ~= "" then
			NAmanage.SetSearch.schedule(NAmanage.SetSearch.state.last, 0)
		end
		return page
	end
end
originalIO.applyTabIDK()

NAgui.addTab=function(name, options)
	if type(name) ~= "string" or name == "" then
		return nil
	end
	if type(NAgui.SettingsBuildState) == "table" and NAgui.SettingsBuildState.background == true then
		NAmanage.MarkExternalLagProbe("settings_tab:"..name)
	end
	const textIconOption = options and options.textIcon
	if TabManager.tabs[name] then
		const existingInfo = TabManager.tabs[name]
		if textIconOption ~= nil and existingInfo then
			existingInfo.textIcon = textIconOption
			if originalIO.applyTabDisplayText then
				originalIO.applyTabDisplayText(existingInfo, { isActive = existingInfo._isActive })
			end
		end
		if options and options.default then
			NAgui.setTab(name)
		end
		return existingInfo
	end

	const displayName = tostring((options and options.displayText) or name)
	local button
	const layoutOrder = options and options.order or (#TabManager.order + 1)
	if TabManager.holder then
		const holderLayout = TabManager.holder:FindFirstChildWhichIsA("UIListLayout") or TabManager.holder:FindFirstChildWhichIsA("UIGridLayout")
		if holderLayout then
			pcall(function() holderLayout.SortOrder = Enum.SortOrder.LayoutOrder end)
		end
	end
	if TabManager.template and TabManager.holder then
		button = TabManager.template:Clone()
		button.Visible = true
		button.Name = name.."Tab"
		const title = button:FindFirstChild("Title")
		if title then
			title.Text = displayName
		end
		button.LayoutOrder = layoutOrder
		button.Parent = TabManager.holder
		if NAmanage.SettingsTabLayout and type(NAmanage.SettingsTabLayout.StyleButton) == "function" then
			NAmanage.SettingsTabLayout.StyleButton(button, NAmanage.SettingsTabLayout.IsHorizontal())
		end
		NAgui.RegisterStrokesFromAsync(button)
		const interact = button:FindFirstChild("Interact") or button
		MouseButtonFix(interact, function()
			NAgui.setTab(name, { user = true })
		end)
	end

	local info
	if TabManager.fallback and TabManager.fallback.page then
		info = {
			name = name;
			displayName = displayName;
			page = TabManager.fallback.page;
			button = button;
			layoutIndex = TabManager.fallback.layoutIndex or 0;
			textIcon = textIconOption;
			_isActive = false;
		}
		TabManager.fallback = nil
	else
		const pageTemplate = TabManager.pageTemplate
		const page = pageTemplate and pageTemplate:Clone() or (TabManager.defaultPage and TabManager.defaultPage:Clone()) or InstanceNew("ScrollingFrame")
		page.Name = name.." Page"
		page.Visible = false
		page.CanvasPosition = Vector2.new(0, 0)
		if not page:FindFirstChildWhichIsA("UIListLayout") and TabManager.defaultPage then
			const layout = TabManager.defaultPage:FindFirstChildWhichIsA("UIListLayout")
			if layout then
				layout:Clone().Parent = page
			end
		end
		const keepMountedDuringBuild = NAStuff.SettingsBuildRunning == true and name == ((NA_TABS and NA_TABS.TAB_GENERAL) or nil)
		if keepMountedDuringBuild and TabManager.container then
			page.Parent = TabManager.container
		elseif NAStuff.SettingsBuildRunning == true then
			page.Parent = nil
		else
			page.Parent = TabManager.container or (TabManager.defaultPage and TabManager.defaultPage.Parent)
		end
		info = {
			name = name;
			displayName = displayName;
			page = page;
			button = button;
			layoutIndex = 0;
			textIcon = textIconOption;
			_isActive = false;
		}
	end

	if info.page then
		if NAmanage.SettingsScroll and NAmanage.SettingsScroll.applyPageDefaults then
			NAmanage.SettingsScroll.applyPageDefaults(info.page);
		end
		NAgui.RegisterStrokesFromAsync(info.page)
	end
	if info.button and originalIO.applyTabDisplayText then
		originalIO.applyTabDisplayText(info, { isActive = info._isActive })
	end

	info.order = layoutOrder
	info.elements = info.elements or {}
	TabManager.tabs[name] = info
	Insert(TabManager.order, name)
	table.sort(TabManager.order, function(a, b)
		const infoA = TabManager.tabs[a]
		const infoB = TabManager.tabs[b]
		const orderA = infoA and infoA.order or math.huge
		const orderB = infoB and infoB.order or math.huge
		if orderA == orderB then
			return tostring(a) < tostring(b)
		end
		return orderA < orderB
	end)
	for _, orderedName in TabManager.order do
		const tab = TabManager.tabs[orderedName]
		if tab and tab.button then
			tab.button.LayoutOrder = tab.order or layoutOrder
		end
	end

	const shouldSet = (options and options.default) or not TabManager.current
	if NAmanage.SettingsTabLayout and type(NAmanage.SettingsTabLayout.UpdateTabCanvas) == "function" then
		Defer(function()
			NAmanage.SettingsTabLayout.UpdateTabCanvas(false)
		end)
	end

	if shouldSet then
		NAgui.setTab(name)
	else
		if info.page then
			info.page.Visible = false
			if NAStuff.SettingsBuildRunning == true then
				if info.page.Parent then
					info.page.Parent = nil
				end
			elseif TabManager.container and info.page.Parent ~= TabManager.container then
				info.page.Parent = TabManager.container
			end
		end
		NAmanage.updateTabVisual(info, false)
	end

	return info
end

SpawnCall(function()
	for _,v in NAmanage.QueryDescendants(NAStuff.NASCREENGUI, "UIStroke") do
		NAgui.RegisterColoredStroke(v)
	end
end)

NAmanage.stripChar = function(text, trimWhitespace)
	if not text then
		return ""
	end
	local cleaned = text:gsub("\t", "")
	if trimWhitespace ~= false then
		cleaned = cleaned:gsub("^%s*(.-)%s*$", "%1")
	end
	return cleaned
end

if not NAmanage.hasUIRefs(NAStuff.NASCREENGUI) then
	error("Nameless Admin command input is unavailable for autocomplete", 0)
end

do
	const prev = predictionInput
	predictionInput = NAUIMANAGER.cmdInput:Clone()
	if not predictionInput then
		error("Nameless Admin command input could not be cloned for autocomplete", 0)
	end
	if typeof(prev) == "Instance" and not NAmanage.sameInst(prev, NAUIMANAGER.cmdInput) then
		prev:Destroy()
	end
end
predictionInput.Name = "predictionInput"
predictionInput.TextEditable = false
predictionInput.Active = false
predictionInput.Selectable = false
predictionInput.TextTransparency = 0.55
predictionInput.TextColor3 = Color3.fromRGB(155, 155, 164)
predictionInput.BackgroundTransparency = 1
predictionInput.ZIndex = math.max(1, NAUIMANAGER.cmdInput.ZIndex - 1)
predictionInput.Parent = NAUIMANAGER.cmdInput.Parent
predictionInput.PlaceholderText = ""
predictionInput.Visible = false

NAmanage.SyncCmdPredictionVisual = function()
	if not predictionInput then return end
	const typedText = NAUIMANAGER and NAUIMANAGER.cmdInput and NAUIMANAGER.cmdInput.Text or ""
	const predicted = predictionInput.Text or ""
	const hasPrediction = NAStuff.cmdBarSelected == true and typedText ~= "" and #predicted > #typedText
		and predicted:sub(1, #typedText):lower() == typedText:lower()
	predictionInput.Visible = hasPrediction
	const centerBar = NAUIMANAGER and NAUIMANAGER.centerBar
	const hint = centerBar and centerBar:FindFirstChild("TabHint")
	if not hint then return end
	const outline = hint:FindFirstChild("TabHintOutline")
	hint.TextColor3 = hasPrediction and Color3.fromRGB(245, 245, 248) or Color3.fromRGB(150, 150, 158)
	hint.BackgroundColor3 = hasPrediction and Color3.fromRGB(42, 42, 47) or Color3.fromRGB(27, 27, 31)
	hint.BackgroundTransparency = hasPrediction and 0.04 or 0.18
	if outline then
		outline.Transparency = hasPrediction and 0.52 or 0.86
	end
end
NAlib.connect("CmdPredictionVisual", predictionInput:GetPropertyChangedSignal("Text"):Connect(NAmanage.SyncCmdPredictionVisual))
NAlib.connect("CmdPredictionTypedVisual", NAUIMANAGER.cmdInput:GetPropertyChangedSignal("Text"):Connect(NAmanage.SyncCmdPredictionVisual))
NAmanage.SyncCmdPredictionVisual()
NAmanage.ApplyCommandPredictionMode(NAmanage.IsLegacyCommandUI())

opt.NAAUTOSCALER = NAUIMANAGER.AUTOSCALER

	--[[NACaller(function()
		for i,v in NAmanage.QueryDescendants(NAStuff.NASCREENGUI, "Instance") do
			coreGuiProtection[v]=rPlayer.Name
		end
		NAlib.connect("CoreGuiProtection_Main", NAmanage.descAdd(NAStuff.NASCREENGUI, function(v)
			coreGuiProtection[v]=rPlayer.Name
		end))
		coreGuiProtection[NAStuff.NASCREENGUI]=rPlayer.Name

		meta=getrawmetatable(game)
		tostr=meta.__tostring
		setreadonly(meta,false)
		meta.__tostring=newcclosure(function(t)
			if coreGuiProtection[t] and not checkcaller() then
				return coreGuiProtection[t]
			end
			return tostr(t)
		end)
	end)
	if not __lt.cm("RunService", "IsStudio") then
		newGui=__lt.cm("CoreGui", "FindFirstChildWhichIsA", "NAStuff.NASCREENGUI")
		NAlib.connect("CoreGuiProtection_New", NAmanage.descAdd(newGui, function(v)
			coreGuiProtection[v]=rPlayer.Name
		end))
		for i,v in NAStuff.NASCREENGUI:GetChildren() do
			v.Parent=newGui
		end
		NAStuff.NASCREENGUI=newGui
	end]]

cmd.register({
	name = "rename",
	description = "Renames the admin UI placeholder to the given name",
	usage = "rename <text>",
	requiresArguments = true,
	callback = function(...)
		const newName = Concat({...}, " ")
		adminName = newName
		if NAUIMANAGER.cmdInput and NAUIMANAGER.cmdInput.PlaceholderText then
			NAUIMANAGER.cmdInput.PlaceholderText = newName
		end
	end,
})

cmd.register({
	name = "unname",
	description = "Resets the admin UI placeholder name to default",
	callback = function()
		adminName = _na_env.NATestingVer and "NA Testing" or "Nameless Admin"
		if NAUIMANAGER.cmdInput and NAUIMANAGER.cmdInput.PlaceholderText then
			NAUIMANAGER.cmdInput.PlaceholderText = isAprilFools() and '🤡 '..adminName..curVer..' 🤡' or NAmanage.getSeasonEmoji()..' '..adminName..curVer..' '..NAmanage.getSeasonEmoji()
		end
	end,
})

NAStuff._selectedCommandAddons = NAStuff._selectedCommandAddons or {}
NAStuff._selectedCommandAddons.specificTools = NAStuff._selectedCommandAddons.specificTools or {}
NAStuff._selectedCommandAddons.frozenParts = NAStuff._selectedCommandAddons.frozenParts or {}
NAStuff._selectedCommandAddons.propChanged = NAStuff._selectedCommandAddons.propChanged or {}

NAmanage.ResolveInstPath = NAmanage.ResolveInstPath or function(path)
	if typeof(path) == "Instance" then
		return path
	end
	local text = tostring(path or "")
	text = text:gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then
		return nil
	end
	const tokens = {}
	for part in text:gmatch("[^%.]+") do
		part = part:gsub("^%s+", ""):gsub("%s+$", "")
		if part ~= "" then
			tokens[#tokens + 1] = part
		end
	end
	if #tokens == 0 then
		return nil
	end
	const first = tokens[1]
	local current
	local startIndex = 2
	const lowFirst = Lower(first)
	if lowFirst == "game" then
		current = game
	elseif lowFirst == "workspace" then
		current = Services.Workspace
	elseif lowFirst == "player" or lowFirst == "localplayer" or lowFirst == "me" then
		current = Services.Players and Services.Players.LocalPlayer or nil
	elseif lowFirst == "character" or lowFirst == "char" then
		const lp = Services.Players and Services.Players.LocalPlayer
		current = lp and lp.Character or nil
	elseif lowFirst == "playergui" then
		const lp = Services.Players and Services.Players.LocalPlayer
		current = lp and lp:FindFirstChildOfClass("PlayerGui") or nil
	elseif lowFirst == "backpack" then
		const lp = Services.Players and Services.Players.LocalPlayer
		current = lp and lp:FindFirstChildOfClass("Backpack") or nil
	else
		current = game:FindFirstChild(first) or Services.Workspace:FindFirstChild(first)
		startIndex = 2
	end
	if not current then
		return nil
	end
	for i = startIndex, #tokens do
		const name = tokens[i]
		local nextObj
		pcall(function()
			nextObj = current:FindFirstChild(name)
		end)
		if not nextObj then
			local ok, val = pcall(function()
				return current[name]
			end)
			if ok then
				nextObj = val
			end
		end
		current = nextObj
		if not current then
			return nil
		end
	end
	return current
end


NAmanage.DeleteGuiAtPosition = NAmanage.DeleteGuiAtPosition or function(x, y)
	const RawCoreGui = __lt.gs("CoreGui")
	x = tonumber(x)
	y = tonumber(y)
	if not x or not y then
		return 0
	end
	const lp = Services.Players and Services.Players.LocalPlayer
	const roots = {}
	const pg = lp and lp:FindFirstChildOfClass("PlayerGui")
	if pg then roots[#roots + 1] = pg end
	if Services.CoreGui then roots[#roots + 1] = Services.CoreGui end
	local hui
	pcall(function()
		hui = NAlib.huiGrabber and NAlib.huiGrabber()
	end)
	if hui and hui ~= pg and hui ~= Services.CoreGui and hui ~= RawCoreGui then
		roots[#roots + 1] = hui
	end
	const seen = {}
	const list = {}
	for _, root in roots do
		local ok, guis = pcall(function()
			return root:GetGuiObjectsAtPosition(x, y)
		end)
		if ok and type(guis) == "table" then
			for _, gui in guis do
				if typeof(gui) == "Instance" and not seen[gui] then
					seen[gui] = true
					list[#list + 1] = gui
				end
			end
		end
	end
	table.sort(list, function(a, b)
		local za, zb = 0, 0
		pcall(function() za = a.AbsoluteSize.X * a.AbsoluteSize.Y end)
		pcall(function() zb = b.AbsoluteSize.X * b.AbsoluteSize.Y end)
		return za < zb
	end)
	for _, gui in list do
		if gui and gui.Parent and gui:IsA("GuiObject") then
			local target = gui
			while target.Parent and target.Parent:IsA("GuiObject") and target.Parent:IsA("GuiButton") == false do
				target = target.Parent
			end
			pcall(function()
				target:Destroy()
			end)
			return 1
		end
	end
	return 0
end

NAmanage.RemoveToolInst = NAmanage.RemoveToolInst or function(tool)
	if typeof(tool) ~= "Instance" then
		return false
	end
	if tool:IsA("Tool") or tool:IsA("HopperBin") then
		pcall(function()
			tool:Destroy()
		end)
		return true
	end
	return false
end

NAmanage.RemoveHeldTools = NAmanage.RemoveHeldTools or function()
	const char = getChar()
	local count = 0
	if not char then
		return 0
	end
	for _, item in char:GetChildren() do
		if NAmanage.RemoveToolInst(item) then
			count += 1
		end
	end
	return count
end

NAmanage.RemoveSpecificToolNow = NAmanage.RemoveSpecificToolNow or function(toolName)
	const wanted = Lower(tostring(toolName or ""))
	if wanted == "" then
		return 0
	end
	const char = getChar()
	const bp = getBp()
	const roots = { bp, char }
	local count = 0
	for _, root in roots do
		if root then
			for _, item in root:GetChildren() do
				if (item:IsA("Tool") or item:IsA("HopperBin")) and Lower(item.Name) == wanted then
					if NAmanage.RemoveToolInst(item) then
						count += 1
					end
				end
			end
		end
	end
	return count
end

NAmanage.SpecificToolMatches = NAmanage.SpecificToolMatches or function(item, wanted)
	return (typeof(item) == "Instance")
		and (item:IsA("Tool") or item:IsA("HopperBin"))
		and Lower(item.Name) == wanted
end

NAmanage.DisconnectSpecificToolRemovalRecord = NAmanage.DisconnectSpecificToolRemovalRecord or function(rec)
	if type(rec) ~= "table" then
		return
	end
	if type(rec.conns) == "table" then
		for i = 1, #rec.conns do
			rec.conns[i] = NAmanage.tryDisconnect(rec.conns[i])
		end
	end
	rec.conn = NAmanage.tryDisconnect(rec.conn)
end

NAmanage.StartSpecificToolRemoval = NAmanage.StartSpecificToolRemoval or function(toolName)
	const wanted = Lower(tostring(toolName or ""))
	if wanted == "" then
		return false, "Tool name is required."
	end
	const st = NAStuff._selectedCommandAddons
	const old = st.specificTools[wanted]
	NAmanage.DisconnectSpecificToolRemovalRecord(old)

	const rec = {
		name = wanted,
		conns = {},
		watched = NAmanage.ensureWeakKeyTable(),
	}
	st.specificTools[wanted] = rec

	const function removeIfMatch(item)
		if NAmanage.SpecificToolMatches(item, wanted) then
			NAmanage.RemoveToolInst(item)
		end
	end

	const function watchContainer(container)
		if typeof(container) ~= "Instance" then
			return
		end
		if rec.watched[container] then
			return
		end
		rec.watched[container] = true
		for _, item in container:GetChildren() do
			removeIfMatch(item)
		end
		local childConn
		local ancestryConn
		childConn = container.ChildAdded:Connect(removeIfMatch)
		ancestryConn = container.AncestryChanged:Connect(function(_, parent)
			if parent then
				return
			end
			rec.watched[container] = nil
			childConn = NAmanage.tryDisconnect(childConn)
			ancestryConn = NAmanage.tryDisconnect(ancestryConn)
		end)
		rec.conns[#rec.conns + 1] = childConn
		rec.conns[#rec.conns + 1] = ancestryConn
	end

	const function bindCurrentContainers()
		if st.specificTools[wanted] ~= rec then
			return
		end
		watchContainer(getBp())
		watchContainer(getChar())
	end

	NAmanage.RemoveSpecificToolNow(wanted)
	bindCurrentContainers()
	const lp = Services.Players and Services.Players.LocalPlayer
	if lp then
		rec.conns[#rec.conns + 1] = lp.CharacterAdded:Connect(function(char)
			if st.specificTools[wanted] ~= rec then
				return
			end
			if typeof(char) == "Instance" then
				watchContainer(char)
			end
			NAmanage.RemoveSpecificToolNow(wanted)
		end)
		rec.conns[#rec.conns + 1] = lp.ChildAdded:Connect(function(child)
			if st.specificTools[wanted] ~= rec then
				return
			end
			if child and child:IsA("Backpack") then
				watchContainer(child)
				NAmanage.RemoveSpecificToolNow(wanted)
			end
		end)
	end
	return true, wanted
end

NAmanage.StopSpecificToolRemoval = NAmanage.StopSpecificToolRemoval or function(toolName)
	const wanted = Lower(tostring(toolName or ""))
	const st = NAStuff._selectedCommandAddons
	if wanted == "" then
		return false, "Tool name is required."
	end
	const rec = st.specificTools[wanted]
	if not rec then
		return false, "No removal loop for "..wanted
	end
	NAmanage.DisconnectSpecificToolRemovalRecord(rec)
	st.specificTools[wanted] = nil
	return true, wanted
end

NAmanage.ClearSpecificToolRemoval = NAmanage.ClearSpecificToolRemoval or function()
	const st = NAStuff._selectedCommandAddons
	local count = 0
	for key, rec in st.specificTools do
		NAmanage.DisconnectSpecificToolRemovalRecord(rec)
		st.specificTools[key] = nil
		count += 1
	end
	return count
end

NAmanage.ShouldFreezePart = NAmanage.ShouldFreezePart or function(part)
	if typeof(part) ~= "Instance" or not part:IsA("BasePart") or part.Anchored then
		return false
	end
	const char = getChar()
	if char and part:IsDescendantOf(char) then
		return false
	end
	const n = part.Name
	if n == "HumanoidRootPart" or n == "Head" or n == "Torso" or n == "UpperTorso" or n == "LowerTorso" or n == "Right Arm" or n == "Left Arm" or n == "Right Leg" or n == "Left Leg" or n:find("Upper") or n:find("Lower") or n:find("Hand") or n:find("Foot") then
		const model = part:FindFirstAncestorOfClass("Model")
		if model and model:FindFirstChildOfClass("Humanoid") then
			return false
		end
	end
	return true
end

NAmanage.FreezeUnanchoredPart = NAmanage.FreezeUnanchoredPart or function(part)
	if not NAmanage.ShouldFreezePart(part) then
		return false
	end
	const st = NAStuff._selectedCommandAddons
	if st.frozenParts[part] then
		return false
	end
	const rec = {}
	rec.bp = InstanceNew("BodyPosition")
	rec.bg = InstanceNew("BodyGyro")
	rec.bp.Position = part.Position
	rec.bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	rec.bp.P = 50000
	rec.bg.CFrame = part.CFrame
	rec.bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	rec.bg.P = 50000
	rec.bp.Parent = part
	rec.bg.Parent = part
	st.frozenParts[part] = rec
	return true
end

NAmanage.ThawUnanchored = NAmanage.ThawUnanchored or function()
	const st = NAStuff._selectedCommandAddons
	NAlib.disconnect("freeze_unanchored_added")
	local count = 0
	for part, rec in st.frozenParts do
		if rec then
			NAmanage.tryDisconnect(rec.conn)
			if rec.bp then pcall(function() rec.bp:Destroy() end) end
			if rec.bg then pcall(function() rec.bg:Destroy() end) end
		end
		st.frozenParts[part] = nil
		count += 1
	end
	return count
end

NAmanage.FreezeUnanchored = NAmanage.FreezeUnanchored or function()
	local count = 0
	for _, inst in Services.Workspace:QueryDescendants("BasePart") do
		if NAmanage.FreezeUnanchoredPart(inst) then
			count += 1
		end
	end
	NAlib.disconnect("freeze_unanchored_added")
	NAlib.connect("freeze_unanchored_added", Services.Workspace.DescendantAdded:Connect(function(inst)
		if NAmanage.FreezeUnanchoredPart(inst) then
			DebugNotif("Froze new unanchored part: "..inst.Name, 1)
		end
	end))
	return count
end

cmd.register({
	name = "autorespawn",
	aliases = { "autore", "arespawn" },
	description = "Teleports you back to your death position after respawn",
	usage = "autorespawn (autore,arespawn)",
	callback = function()
		NAlib.disconnect("auto_respawn")
		const st = NAStuff._selectedCommandAddons
		st.autoRespawn = true
		const function bind(char)
			if not st.autoRespawn or not char then return end
			const hum = getHum(char, 5)
			const root = getRoot(char) or char:WaitForChild("HumanoidRootPart", 5)
			if not hum or not root then return end
			NAlib.connect("auto_respawn", hum.Died:Connect(function()
				const ch = getChar()
				const r = ch and getRoot(ch)
				st.autoRespawnCFrame = r and r.CFrame or root.CFrame
			end))
		end
		const lp = Services.Players and Services.Players.LocalPlayer
		if lp then
			bind(lp.Character)
			NAlib.connect("auto_respawn", lp.CharacterAdded:Connect(function(char)
				const cf = st.autoRespawnCFrame
				bind(char)
				if cf then
					const root = getRoot(char) or char:WaitForChild("HumanoidRootPart", 8)
					if root then
						for _ = 1, 8 do
							root.CFrame = cf
							Wait(0.08)
						end
					end
				end
			end))
		end
		DebugNotif("AutoRespawn enabled", 2)
	end,
})

cmd.register({
	name = "unautorespawn",
	aliases = { "unautore", "unarespawn" },
	description = "Stops AutoRespawn",
	usage = "unautorespawn (unautore,unarespawn)",
	callback = function()
		NAStuff._selectedCommandAddons.autoRespawn = false
		NAStuff._selectedCommandAddons.autoRespawnCFrame = nil
		NAlib.disconnect("auto_respawn")
		DebugNotif("AutoRespawn disabled", 2)
	end,
})

cmd.register({
	name = "guidelete",
	aliases = { "gdel", "guidel" },
	description = "Deletes GUI under mouse with Backspace/Delete, or under tap on mobile",
	usage = "guidelete (gdel,guidel)",
	callback = function()
		NAlib.disconnect("gui_delete")
		NAlib.connect("gui_delete", Services.UserInputService.InputBegan:Connect(function(input, gp)
			if gp or not input then return end
			if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
				local pos
				pcall(function()
					pos = Services.UserInputService:GetMouseLocation()
				end)
				if not pos then
					const mouse = Services.Players.LocalPlayer and Services.Players.LocalPlayer:GetMouse()
					pos = mouse and Vector2.new(mouse.X, mouse.Y) or nil
				end
				if pos then
					const count = NAmanage.DeleteGuiAtPosition(pos.X, pos.Y)
					DebugNotif(count > 0 and "Deleted GUI under cursor" or "No GUI under cursor", 2)
				end
			end
		end))
		NAlib.connect("gui_delete", Services.UserInputService.TouchTap:Connect(function(positions, gp)
			if gp then return end
			const pos = type(positions) == "table" and positions[1] or positions
			if typeof(pos) == "Vector2" then
				const count = NAmanage.DeleteGuiAtPosition(pos.X, pos.Y)
				DebugNotif(count > 0 and "Deleted GUI under tap" or "No GUI under tap", 2)
			end
		end))
		DebugNotif("GUI delete enabled. PC: Backspace/Delete. Mobile: tap GUI.", 3)
	end,
})

cmd.register({
	name = "unguidelete",
	aliases = { "noguidelete", "ungdel", "unguidel" },
	description = "Disables GUI delete",
	usage = "unguidelete (noguidelete,ungdel,unguidel)",
	callback = function()
		NAlib.disconnect("gui_delete")
		DebugNotif("GUI delete disabled", 2)
	end,
})

cmd.register({
	name = "deleteselectedtool",
	aliases = { "dst", "dstool", "delstool" },
	description = "Deletes currently equipped tools",
	usage = "deleteselectedtool (dst,dstool,delstool)",
	callback = function()
		const count = NAmanage.RemoveHeldTools()
		DebugNotif(count > 0 and ("Deleted "..count.." selected tool(s)") or "No selected tool found", 2)
	end,
})

cmd.register({
	name = "removespecifictool",
	aliases = { "rstool", "rsptool", "rmsptool" },
	description = "Automatically removes a specific tool from backpack/character",
	usage = "removespecifictool <name> (rstool,rsptool,rmsptool)",
	requiresArguments = true,
	callback = function(...)
		const name = Concat({...}, " ")
		local ok, msg = NAmanage.StartSpecificToolRemoval(name)
		DebugNotif(ok and ("Removing tool: "..msg) or msg, ok and 2 or 3)
	end,
})

cmd.register({
	name = "unremovespecifictool",
	aliases = { "unrstool", "unrsptool", "unrmsptool" },
	description = "Stops removing a specific tool",
	usage = "unremovespecifictool <name> (unrstool,unrsptool,unrmsptool)",
	requiresArguments = true,
	callback = function(...)
		const name = Concat({...}, " ")
		local ok, msg = NAmanage.StopSpecificToolRemoval(name)
		DebugNotif(ok and ("Stopped removing tool: "..msg) or msg, ok and 2 or 3)
	end,
})

cmd.register({
	name = "clearremovespecifictool",
	aliases = { "clrrstool", "clearrstool", "crstool" },
	description = "Stops all specific tool removal loops",
	usage = "clearremovespecifictool (clrrstool,clearrstool,crstool)",
	callback = function()
		const count = NAmanage.ClearSpecificToolRemoval()
		DebugNotif("Cleared "..count.." specific tool removal loop(s)", 2)
	end,
})

cmd.register({
	name = "propertychanged",
	aliases = { "changed", "pchanged", "propchanged" },
	description = "Runs a command when an instance property changes",
	usage = "propertychanged <path> <property> <command> [args]",
	requiresArguments = true,
	callback = function(path, prop, name, ...)
		if not path or not prop or not name then
			DebugNotif("Usage: propertychanged <path> <property> <command> [args]", 3)
			return
		end
		const obj = NAmanage.ResolveInstPath(path)
		if typeof(obj) ~= "Instance" then
			DebugNotif("Object not found: "..tostring(path), 3)
			return
		end
		const args = {...}
		local okProp, signal = pcall(function()
			return obj:GetPropertyChangedSignal(tostring(prop))
		end)
		if not okProp or not signal then
			DebugNotif("Invalid property: "..tostring(prop), 3)
			return
		end
		const st = NAStuff._selectedCommandAddons
		const key = tostring(obj:GetFullName()).."."..tostring(prop).." -> "..tostring(name).." "..Concat(args, " ")
		if st.propChanged[key] and st.propChanged[key].conn then
			NAmanage.tryDisconnect(st.propChanged[key].conn)
		end
		const conn = signal:Connect(function()
			const runArgs = { name }
			for i = 1, #args do
				runArgs[#runArgs + 1] = args[i]
			end
			cmd.run(runArgs)
		end)
		st.propChanged[key] = { conn = conn, obj = obj, prop = tostring(prop), name = tostring(name), args = args }
		DebugNotif("Listening for "..obj:GetFullName().."."..tostring(prop), 3)
	end,
})

cmd.register({
	name = "unpropertychanged",
	aliases = { "unchanged", "unpchanged", "unpropchanged" },
	description = "Stops propertychanged listeners",
	usage = "unpropertychanged [path] [property]",
	requiresArguments = true,
	callback = function(path, prop)
		const st = NAStuff._selectedCommandAddons
		local count = 0
		const obj = path and NAmanage.ResolveInstPath(path) or nil
		for key, rec in st.propChanged do
			local remove = false
			if not path then
				remove = true
			elseif obj and rec and rec.obj == obj and (not prop or tostring(rec.prop) == tostring(prop)) then
				remove = true
			end
			if remove then
				NAmanage.tryDisconnect(rec.conn)
				st.propChanged[key] = nil
				count += 1
			end
		end
		DebugNotif("Stopped "..count.." propertychanged listener(s)", 2)
	end,
})

cmd.register({
	name = "loop",
	description = "Directly starts a command loop without opening the loop popup",
	usage = "loop [delay] <command> [args]",
	requiresArguments = true,
	callback = function(...)
		const args = {...}
		local idx = 1
		local delay = tonumber(args[idx])
		if delay then
			idx += 1
		else
			delay = 0.05
		end
		const name = args[idx]
		if not name then
			DebugNotif("Usage: loop [delay] <command> [args]", 3)
			return
		end
		const cmdArgs = {}
		for i = idx + 1, #args do
			cmdArgs[#cmdArgs + 1] = args[i]
		end
		delay = math.clamp(tonumber(delay) or 0.05, 0, 60)
		local ok, result, loopData = NAmanage.StartLoop(tostring(name), cmdArgs, delay, NAStuff.LoopMethod)
		DebugNotif(ok and ("Loop started: "..loopData.commandName.." every "..loopData.interval.."s") or result, ok and 3 or 3)
	end,
})

cmd.register({
	name = "unloop",
	description = "Stops all active command loops",
	callback = function()
		local count = 0
		for _, entry in NAmanage.GetLoops() do
			if entry and entry.key then
				const ok = NAmanage.StopLoop(entry.key)
				if ok then
					count += 1
				end
			end
		end
		DebugNotif("Stopped "..count.." loop(s)", 2)
	end,
})

cmd.register({
	name = "repeat",
	description = "Runs a command a repeated amount of times",
	usage = "repeat [amount] [delay] <command> [args]",
	requiresArguments = true,
	callback = function(...)
		const args = {...}
		local amount = tonumber(args[1])
		local idx = 1
		if amount then
			idx = 2
		else
			amount = 1
		end
		local delay = tonumber(args[idx])
		if delay then
			idx += 1
		else
			delay = 0
		end
		const name = args[idx]
		if not name then
			DebugNotif("Usage: repeat [amount] [delay] <command> [args]", 3)
			return
		end
		const cmdArgs = {}
		for i = idx + 1, #args do
			cmdArgs[#cmdArgs + 1] = args[i]
		end
		amount = math.clamp(math.floor(amount), 1, 1000)
		delay = math.clamp(delay, 0, 60)
		SpawnCall(function()
			for _ = 1, amount do
				const runArgs = { tostring(name) }
				for i = 1, #cmdArgs do
					runArgs[#runArgs + 1] = cmdArgs[i]
				end
				cmd.run(runArgs)
				if delay > 0 then
					Wait(delay)
				else
					Wait()
				end
			end
			DebugNotif("Repeated "..tostring(name).." "..amount.." time(s)", 2)
		end)
	end,
})

cmd.register({
	name = "freezeunanchored",
	aliases = { "freezeua", "fua" },
	description = "Freezes unanchored non-character parts",
	usage = "freezeunanchored (freezeua,fua)",
	callback = function()
		const count = NAmanage.FreezeUnanchored()
		DebugNotif("Froze "..count.." unanchored part(s)", 2)
	end,
})

cmd.register({
	name = "thawunanchored",
	aliases = { "thawua", "unfreezeunanchored", "unfreezeua", "tua" },
	description = "Thaws parts frozen by freezeunanchored",
	usage = "thawunanchored (thawua,unfreezeua,tua)",
	callback = function()
		const count = NAmanage.ThawUnanchored()
		DebugNotif("Thawed "..count.." frozen part(s)", 2)
	end,
})

NAStuff.LastInputConns = NAStuff.LastInputConns or {}
NAStuff.PreferredInputConns = NAStuff.PreferredInputConns or {}
NAStuff.LastInputPatched = NAStuff.LastInputPatched or false

originalIO.ApplyLastInputPatch = function()
	if not IsOnMobile then
		return
	end

	if getconnections and not NAStuff.LastInputPatched then
		table.clear(NAStuff.LastInputConns)
		table.clear(NAStuff.PreferredInputConns)

		for _, c in getconnections(Services.UserInputService.LastInputTypeChanged) do
			Insert(NAStuff.LastInputConns, c)
			pcall(function()
				if c.Disable then
					c:Disable()
				end
			end)
		end

		local prefSignal
		pcall(function()
			prefSignal = __lt.cm("UserInputService", "GetPropertyChangedSignal", "PreferredInput")
		end)

		if prefSignal then
			for _, c in getconnections(prefSignal) do
				Insert(NAStuff.PreferredInputConns, c)
				pcall(function()
					if c.Disable then
						c:Disable()
					end
				end)
			end
		end
	end

	pcall(function()
		GS.TouchControlsEnabled = true
	end)

	if NAlib and NAlib.connect and NAlib.disconnect then
		NAlib.disconnect("NA_LastInputTouch")
		NAlib.connect("NA_LastInputTouch", __lt.cm("GuiService", "GetPropertyChangedSignal", "TouchControlsEnabled"):Connect(function()
			if IsOnMobile then
				pcall(function()
					Services.GuiService.TouchControlsEnabled = true
				end)
			end
		end))
	else
		__lt.cm("GuiService", "GetPropertyChangedSignal", "TouchControlsEnabled"):Connect(function()
			if IsOnMobile then
				pcall(function()
					Services.GuiService.TouchControlsEnabled = true
				end)
			end
		end)
	end

	NAStuff.LastInputPatched = true
end

originalIO.RevertLastInputPatch = function()
	if NAlib and NAlib.disconnect then
		NAlib.disconnect("NA_LastInputTouch")
	end

	if getconnections then
		if NAStuff.LastInputConns and #NAStuff.LastInputConns > 0 then
			for _, c in NAStuff.LastInputConns do
				pcall(function()
					if c.Enable then
						c:Enable()
					end
				end)
			end
		end

		if NAStuff.PreferredInputConns and #NAStuff.PreferredInputConns > 0 then
			for _, c in NAStuff.PreferredInputConns do
				pcall(function()
					if c.Enable then
						c:Enable()
					end
				end)
			end
		end
	end

	NAStuff.LastInputPatched = false
end

--[[ GUI FUNCTIONS ]]--
patchedCommandColor = Color3.fromRGB(255, 115, 115)
pluginCommandColor = Color3.fromRGB(255, 196, 125)
cmdIntegrationColor = Color3.fromRGB(120, 180, 255)
iyIntegrationColor = Color3.fromRGB(255, 205, 110)

NAgui.addPatchedLabel=function(text)
	if not text then return text end
	if Lower(text):find("patched", 1, true) then
		return text
	end
	return "[PATCHED] "..text
end

NAgui.txtSize=function(ui,x,y)
	const textService = Services.TextService
	if not (textService and ui) then
		return Vector2.new(0, 0)
	end

	local font = ui.Font
	if font == nil or font == Enum.Font.Unknown then
		font = Enum.Font.SourceSans
	end

	const text = ui.Text or ""
	const size = tonumber(ui.TextSize) or 14
	const bounds = Vector2.new(tonumber(x) or 100, tonumber(y) or 100)

	return NAmanage.MeasureTextSafe(textService, text, size, font, bounds)
end
NAmanage._commandWorkStates = NAmanage.ensureWeakKeyTable and NAmanage.ensureWeakKeyTable(NAmanage._commandWorkStates) or setmetatable({}, { __mode = "k" })
NAmanage.resetCommandWorkBudget = function()
	const thread = coroutine.running()
	if type(thread) ~= "thread" then return end
	const low = IsOnMobile == true or (type(NAmanage.IsLowEndUI) == "function" and NAmanage.IsLowEndUI() == true)
	const budget = low and 0.0015 or 0.0025
	NAmanage._commandWorkStates[thread] = { budget = budget; deadline = os.clock() + budget }
end

NAmanage.cmdYield=function(step, every)
	-- Sample the clock in batches. A batch boundary alone never costs a frame.
	if type(step) == "number" and step % math.min(every or 16, 16) ~= 0 then return end
	const thread = coroutine.running()
	if type(thread) ~= "thread" then return end
	const state = NAmanage._commandWorkStates[thread]
	if not state then
		NAmanage.resetCommandWorkBudget()
		return
	end
	if os.clock() < state.deadline then return end
	if coroutine.isyieldable and not coroutine.isyieldable() then return end
	Wait()
	state.deadline = os.clock() + state.budget
end

NAmanage.sortCommandEntries = function(entries)
	if type(entries) ~= "table" or #entries < 2 then return entries end
	const count = #entries
	local src, dst = entries, table.create(count)
	const keys = {}
	for i = 1, count do
		const entry = entries[i]
		keys[entry] = tostring(entry.sortKey or entry.display or entry.name or "")
		if i % 128 == 0 then NAmanage.cmdYield() end
	end
	local width = 1
	while width < count do
		for left = 1, count, 2 * width do
			const middle = math.min(left + width - 1, count)
			const right = math.min(left + 2 * width - 1, count)
			local a, b = left, middle + 1
			for i = left, right do
				if b > right or (a <= middle and keys[src[a]] <= keys[src[b]]) then
					dst[i] = src[a]
					a += 1
				else
					dst[i] = src[b]
					b += 1
				end
				if i % 128 == 0 then NAmanage.cmdYield() end
			end
		end
		src, dst = dst, src
		width *= 2
	end
	if src ~= entries then table.move(src, 1, count, 1, entries) end
	return entries
end

NAStuff.CommandBuildRevision = tonumber(NAStuff.CommandBuildRevision) or 0
NAStuff.CommandBuildSignatureApplied = NAStuff.CommandBuildSignatureApplied or nil

NAmanage.invalidateCommandBuild = NAmanage.invalidateCommandBuild or function()
	NAStuff.CommandBuildRevision = (tonumber(NAStuff.CommandBuildRevision) or 0) + 1
	NAStuff.CommandBuildSignatureCache = nil
	NAStuff.CommandBuildSignatureCacheRevision = nil
	return NAStuff.CommandBuildRevision
end

NAmanage.getCommandBuildSignature = NAmanage.getCommandBuildSignature or function()
	const revision = tonumber(NAStuff.CommandBuildRevision) or 0
	if NAStuff.CommandBuildSignatureCacheRevision == revision and type(NAStuff.CommandBuildSignatureCache) == "string" then
		return NAStuff.CommandBuildSignatureCache
	end
	const signature = Concat({
		tostring(revision),
		tostring(countDictNA(cmds.Commands)),
		tostring(countDictNA(cmds.Aliases)),
		tostring(countDictNA(cmds.NASAVEDALIASES)),
		tostring(type(NAStuff.CmdIntegrationCommands) == "table" and #NAStuff.CmdIntegrationCommands or 0),
		tostring(type(NAStuff.IYIntegrationCommands) == "table" and #NAStuff.IYIntegrationCommands or 0),
	}, ":")
	NAStuff.CommandBuildSignatureCache = signature
	NAStuff.CommandBuildSignatureCacheRevision = revision
	return signature
end

NAmanage.isCommandDataStale = NAmanage.isCommandDataStale or function()
	const currentSignature = NAmanage.getCommandBuildSignature and NAmanage.getCommandBuildSignature() or nil
	return currentSignature ~= (NAStuff.CommandBuildSignatureApplied or nil)
end

NAmanage.CommandCategories = {"All", "Movement", "Teleport", "Character", "Combat", "Visuals", "Camera", "World", "Tools", "Audio", "Chat", "Players", "Scripting", "Utility", "Plugins"}

do
	const groups = {
		{"Movement", "fly vfly cframefly tfly tpfly ws jp jump flyjump infjump jumpboost trussjump edgejump wallhop wallwalk airwalk airmomentum tpwalk tpjump offsetwalk loopwalkspeed loopjumppower bypassspeed loopbypassspeed noclip clip vehiclenoclip vehicleclip vehiclespeed maxslopeangle loopmaxslopeangle climb carpet swim sit antisit lay trip permtrip antitrip antivoid antivoid2 nofall antianchor antivelocity antivelocityinstances antiknockback freeze controllock uncontrollock lockws unlockws lockmouse unlockmouse lockmouse2 unlockmouse2 shiftlock alignmentkeys disablealignmentkeys follow autofollow pathfind orbit uporbit somersault freezeunanchored thawunanchored walltp"};
		{"Teleport", "goto torandom tweento tpup tpdown thru tptool clickteleport clicktptool gotocampos tweengotocampos teleportgui teleporttoplace tpua setspawn disablespawn tospawn flashback flashbackalt autoflashback autoflashbackalt rewind rewindspeed rewindtime rjre rejoin cancelteleport cancelteleportloop joinjobid jobid serverhop smallserverhop pingserverhop oldserverhop newserverhop versionhop oldversionhop regionhop autorejoin serverlist waypoints setwaypoint setwaypointpos gotowaypoint removewaypoint showwaypoints hidewaypoints showpathwaypoint hidepathwaypoint pathfindwaypoint looppath looptweenpath loopteleportpath loopwalkpath looppathtweenspeed looppathteleportdelay settweenspeed proximitypromptgoto clickdetectorgoto touchinterestgoto gotopartnext gotomodelnext gotofoldernext gotobreak gotopart tweengotopart gotopartfind tweengotopartfind gotopartclass gotomodel gotomodelfind gotofolder gotonpcs creep copyteleport copytween copymoveto copylerp copytptogame copytptoserver copyposition"};
		{"Character", "reset respawn instantrespawn autorespawn resetlock resetbtn noreset commitoof loopoof gethealth antibreakjoints breakjoints disablehumanoidstate enablehumanoidstate r6 r15 char reselectchar nilchar antinil height strengthen weaken unweaken setmass getmass deletevelocity breakvelocity showcom hidecom predict hide hideacc hidehats nohats invisible visible invisbind bodytransparency material partsize partsizefind offset upsidedown desync raknetdesync netless netbypass fakelag fakeout split naked \x62\x6f\x6f\x62\x73 \x61\x73\x73 \x70\x65\x6e\x69\x73 tail tailsway hatresize grippos seizure hamster cig cigar pipe smoke spook dance runanim animbuilder animationplayer animationassetdata animdata setkiller setpsycho resetanims animcopycore syncanim syncstop animresetcore syncreset mimic mstop animspoofer animationspeed stopanimations refreshanimations disableanimations loopwaveat waveat headbang headstand oganims spooftransform spoofwalk spoofvelocity spoofpart posesplit humspoof spoofstatus unloadspoofs chardebug chardelete chardeletefind chardeleteclass spin ownerid userid username"};
		{"Combat", "fling verticalfling horizontalfling loopfling loopverticalfling loophorizontalfling flyfling walkfling touchfling clickfling invisfling cartornado anticframeteleport antiteleport antifling antiflingparts antibang reach boxreach resetreach aura npcaura aimbot triggerbot handlekill hitbox hitboxes godmode killnpcs clickkillnpc voidnpcs clickvoidnpc flingnpcs punch swordfighter annoy bang inversebang suslay jerk jerkuser suck hug glue glueback headsit piggyback cbring clickscare"};
		{"Visuals", "esp espall espenemies espallies espteam chams chamsenemies chamsallies chamsteam locate npcesp npcchams npca npcr touchesp proximityesp clickesp itemesp sitesp vehiclesitesp pesp pespfind unanchored collisionesp nocollisionesp propertyesp shapeesp esplocator folderesp modelesp modelespfind minimap xray echolocation echoping shaders day night time fullbright loopday loopnight loopfullbright loopnoeffect noeffect loopnofog nofog nightmare brightness loopbrightness globalshadows gamma loopgamma flashlight light lighting deletelighting lightingdisable improvetextures oldroblox 2012 2013 2014 2015 2016 invisibleparts deleteinvisparts hovername hoverinventory perfstats stats fps ping fpsping speedometer closespeedometer hideguis hidecurrentguis showguis hidetargetgui showtargetgui toolinvisible renderstreamedregions joinbreakdown streamquota animationassetdata randomizejoinorder physallowsleep physanchors physassemblies physbodytypes collisioncosts jointcoords physowners physregions awakeparts contactpoints mechanismsshown unalignedparts receiveage interpolationthrottle phystree decompositiongeometry drawcontactsforce drawconstraintsforce drawtotalforce forceinstancenames renderboundingboxes rendercsgtriangles renderfrm eagerbulkexecution exportmergebymaterial soundwarnings videocapture forcedrawscale torquedrawscale fluidforcedrawscale forcesmoothingsteps throttleadjusttime renderautofrm meshcachesize undotextures removeads firework"};
		{"Camera", "cam forcecam freecam freecamgoto freecamgotopart fixcam watch watch2 lookat starenear viewpart viewpartfind firstp thirdp backview frontview worldmodelfp maxzoom minzoom loopmaxzoom loopminzoom cameranoclip fov loopfov sensitivity freemouse cursorvisible cursorfree cursorreset cursorrestore screenorientation sensorrotationscreen landscaperotationscreen portraitrotationscreen defaultrotationscreen"};
		{"World", "gravity removeterrain delete deletefind deleteclass autodelete autodeletefind autodeleteclass bringpart bringpartfind bringmodel bringmodelfind bringfolder blackhole blackholefollow noblackholefollow breakcars netclaim setsimradius timestop seat vehicleseat clickdelete guidelete npcwalkspeed npcjumppower npcfollow loopnpcfollow sitnpcs unsitnpcs bringnpcs loopbringnpcs actnpc clicknpcws clicknpcjp noprompt prompt antitouch loopantitouch clicktouch fireclickdetectors fireclickdetectorsfind fireproximityprompts fireproximitypromptsfind firetouchinterests firetouchinterestsfind autofireproxi autofireproxifind autofireclick autofireclickfind autotouch autotouchfind noclickdetectorlimits noproximitypromptlimits instantproximityprompts fastprompts promptwalls multiprompts holdinteract unholdinteract promptdistance enableproximitypromptservice disableproximitypromptservice enableproximityprompts disableproximityprompts loopenableproximityprompts"};
		{"Tools", "tools toolview toolview2 equiptools unequiptools equiptool loopequiptool multitool usetools droptool droptools loopdroptools notools copytools grabtools grabtoolsfind loopgrabtools savetools loadtools preventtools gear backpack unloadbackpack deleteselectedtool removespecifictool clearremovespecifictool nocooldown waitcap notween autopatchtool patchtool ibtools f3x telekinesis gravitygun toolinvisible"};
		{"Audio", "music audiologger volume reverb forcereverb stealaudio listen vcworld joinvoice mute loopmute oofspam"};
		{"Chat", "chat privatemessage fakechat chatlogs bubblechat chattranslate uwuify autouwuify uwustutter uwuaffix mimicchat stopmimicchat errorchat clearerror antierror nachat nadisguise rename unname resetfilter"};
		{"Utility", "unload admin unadmin fpscap unfpscap"};
		{"Players", "inspectoutfit avatarpreview clearavatarpreview userpreview inspect accountage getidfromusername getuserfromid copyname copydisplay copyid rolewatch rolewatchstop rolewatchleave joingroup trackstaff stoptrackstaff antistaff friend unfriend block unblock invitefriends friendweb massfollowedinto team"};
		{"Scripting", "url loadstring gcsearch scriptlogger scriptload scripthub gamescripts serverremotespy olddex dex synapsedex decompiler saveinstance partname functionspy rc7 scriptviewer moduleeditor upvalueeditor hydroxide remotespy cobaltspy turtlespy autofireremote autofireremotefind fireremote fireremotes blockremote unblockremote httpspy console oldconsole exportconsole unctest vulnerabilitytest propertychanged"};
		{"Plugins", "pluginmaker addallplugins addplugin reloadplugin removeplugin removeallplugins"};
	}
	const lookup = {}
	const valid = {}
	for _, cat in NAmanage.CommandCategories do
		valid[Lower(cat)] = cat
	end
	for _, row in groups do
		for name in row[2]:gmatch("%S+") do
			lookup[name] = row[1]
		end
	end
	const function resolve(name)
		name = Lower(tostring(name or "")):match("[^:]+$") or ""
		for _ = 1, 4 do
			if lookup[name] then
				return lookup[name]
			end
			if Sub(name, 1, 2) == "un" then
				name = Sub(name, 3)
			elseif Sub(name, 1, 4) == "loop" or Sub(name, 1, 4) == "stop" then
				name = Sub(name, 5)
			else
				break
			end
		end
		return nil
	end
	NAmanage.Commands_GetCategory = function(name, meta)
		meta = type(meta) == "table" and meta or {}
		if meta.pluginType then
			return "Plugins"
		end
		const chosen = valid[Lower(tostring(meta.category or ""))]
		if chosen and chosen ~= "All" then
			return chosen
		end
		local cat = resolve(meta.sourceName or name)
		if not cat then
			for _, alias in meta.aliases or {} do
				cat = resolve(alias)
				if cat then break end
			end
		end
		return cat or "Utility"
	end
end

NAmanage.buildCommandDataPackage = function()
	if type(NAmanage.resetCommandWorkBudget) == "function" then
		NAmanage.resetCommandWorkBudget()
	end
	const signature = NAmanage.getCommandBuildSignature and NAmanage.getCommandBuildSignature() or nil
	const entries = {}
	const metaByName = {}
	const used = {}
	const aliasByFunc = {}
	const dataToName = {}
	const aliasOwnerMap = {}
	const savedOwnerMap = {}
	local aliasStep = 0
	local cmdMapStep = 0
	for name, data in cmds.Commands or {} do
		cmdMapStep += 1
		if name then
			dataToName[data] = tostring(name)
		end
		NAmanage.cmdYield(cmdMapStep, 220)
	end
	for alias, data in cmds.Aliases or {} do
		aliasStep += 1
		NAmanage.cmdYield(aliasStep, 180)
		const lowerAlias = Lower(tostring(alias or ""))
		if lowerAlias ~= "" then
			const owner = dataToName[data]
			if owner then
				aliasOwnerMap[lowerAlias] = owner
			end
		end
		const func = type(data) == "table" and data[1]
		if func then
			local bucket = aliasByFunc[func]
			if not bucket then
				bucket = {}
				aliasByFunc[func] = bucket
			end
			bucket[Lower(tostring(alias))] = true
		end
	end
	for alias, original in cmds.NASAVEDALIASES or {} do
		const lowerAlias = Lower(tostring(alias or ""))
		const lowerOriginal = Lower(tostring(original or ""))
		if lowerAlias ~= "" and lowerOriginal ~= "" then
			savedOwnerMap[lowerAlias] = lowerOriginal
		end
	end
	const function resolveCommandDisplay(name, data)
		const dInfo = data and data[2] and data[2][1] or ""
		const func = data and data[1]
		const aliasSet = {}
		const fromFunc = func and aliasByFunc[func]
		if fromFunc then
			for alias in fromFunc do
				aliasSet[alias] = true
			end
		end
		const main = name and Lower(name)
		local prefix, aliasBlock = dInfo:match("^(.-)%s*%((.-)%)$")
		if aliasBlock then
			for a in aliasBlock:gmatch("[^,%s]+") do
				aliasSet[Lower(a)] = true
			end
		end
		const final = {}
		for alias in aliasSet do
			if alias ~= main then
				Insert(final, alias)
			end
		end
		table.sort(final)
		local updatedText
		if prefix then
			updatedText = prefix.." ("..Concat(final, ", ")..")"
		else
			updatedText = dInfo
			if #final > 0 then
				updatedText = updatedText.." ("..Concat(final, ", ")..")"
			end
		end
		return updatedText, final
	end

	const function addNACommand(name, data)
		if not name or name == "" then return end
		local displayText, extraAliases = resolveCommandDisplay(name, data)
		if displayText and displayText ~= "" then
			if type(data[2]) == "table" then
				data[2][1] = displayText
			end
		else
			displayText = (type(data[2]) == "table" and data[2][1]) or name
		end
		const aliasList = extraAliases or {}
		const commandMeta = (type(data[4]) == "table") and data[4] or {}
		const isPatched = commandMeta.patched == true
		local isPluginCmd, pluginType = NAmanage.IsPluginCommand and NAmanage.IsPluginCommand(name)
		local pluginTag = nil
		if isPluginCmd then
			pluginTag = pluginType or true -- keep a marker even if type is unknown so coloring works
		end
		local finalText = displayText
		if isPluginCmd then
			finalText = finalText.." ["..(pluginType and (pluginType.." plugin") or "plugin").."]"
		end
		if isPatched then
			finalText = NAgui.addPatchedLabel(finalText)
		end
		if isAprilFools() then
			finalText = maybeMock(finalText)
		end
		local desc = ""
		if type(data[2]) == "table" then
			desc = data[2][2] or ""
		end
		if isPatched then
			if desc == "" then
				desc = "Patched / may not work; might work again later or be removed if it stays patched"
			elseif not Lower(desc):find("patched", 1, true) then
				desc = desc.." (patched; might work again later or be removed if it stays patched)"
			end
		end
		used[Lower(name)] = true
		local searchable = NAmanage.stripMarkup(Lower(finalText or displayText or name))
		if #aliasList > 0 then
			searchable = searchable.." "..Concat(aliasList, " ")
		end
		if desc ~= "" then
			searchable = searchable.." "..NAmanage.stripMarkup(Lower(desc))
		end
		if isPatched then
			searchable = searchable.." patched"
		end
		metaByName[name] = {
			origin = "na";
			displayText = finalText;
			usage = displayText;
			argumentHint = type(commandMeta.argumentHint) == "string" and commandMeta.argumentHint or nil;
			searchable = searchable;
			aliases = aliasList;
			pluginType = pluginTag;
			category = commandMeta.category;
			desc = desc;
			requiresArguments = type(data) == "table" and data[3] == true or false;
			patched = isPatched;
		}
		entries[#entries + 1] = {
			name = name;
			display = finalText;
			meta = metaByName[name];
			sortKey = Lower(tostring(finalText or name));
		}
	end

	local cmdStep = 0
	for name, data in cmds.Commands do
		cmdStep += 1
		addNACommand(name, data)
		NAmanage.cmdYield(cmdStep, 120)
	end

	const cmdList = NAStuff.CmdIntegrationCommands
	if type(cmdList) == "table" then
		for cmdInfoIndex, info in cmdList do
			NAmanage.cmdYield(cmdInfoIndex, 120)
			local baseName = info and info.name
			if baseName then
				baseName = tostring(baseName)
			end
			if baseName and baseName ~= "" then
				const canonicalName = "cmd:"..baseName
				const aliases = { Lower(baseName), Lower(canonicalName) }
				const displayAliases = {}
				const seenAliases = {
					[Lower(baseName)] = true;
					[Lower(canonicalName)] = true;
				}
				if type(info.aliases) == "table" then
					for _, alias in info.aliases do
						const rawAlias = tostring(alias or "")
						const lowerAlias = Lower(rawAlias)
						if rawAlias ~= "" and lowerAlias ~= Lower(baseName) then
							if not seenAliases[lowerAlias] then
								seenAliases[lowerAlias] = true
								Insert(aliases, lowerAlias)
							end
							const explicitAlias = "cmd:"..rawAlias
							const lowerExplicitAlias = Lower(explicitAlias)
							if not seenAliases[lowerExplicitAlias] then
								seenAliases[lowerExplicitAlias] = true
								Insert(aliases, lowerExplicitAlias)
								Insert(displayAliases, explicitAlias)
							end
						end
					end
				end
				local usage = canonicalName
				const argumentHints = {}
				if type(info.arguments) == "table" then
					for index, argument in info.arguments do
						local argumentName = type(argument) == "table" and tostring(argument.name or argument.type or "arg"..tostring(index)) or "arg"..tostring(index)
						if argumentName == "" then
							argumentName = "arg"..tostring(index)
						end
						Insert(argumentHints, "<"..argumentName..">")
					end
				end
				if #argumentHints > 0 then
					usage = usage.." "..Concat(argumentHints, " ")
				end
				const sourceDesc = type(info.desc) == "string" and info.desc or ""
				const descParts = { "Run: "..usage }
				if #displayAliases > 0 then
					Insert(descParts, "Aliases: "..Concat(displayAliases, ", "))
				end
				if sourceDesc ~= "" then
					Insert(descParts, sourceDesc)
				end
				const desc = Concat(descParts, "\n")
				local finalText = "[Cmd] "..canonicalName
				if #displayAliases > 0 then
					finalText = finalText.." ("..Concat(displayAliases, ", ")..")"
				end
				local searchable = NAmanage.stripMarkup(Lower(finalText.." "..baseName))
				if #aliases > 0 then
					searchable = searchable.." "..Concat(aliases, " ")
				end
				if sourceDesc ~= "" then
					searchable = searchable.." "..NAmanage.stripMarkup(Lower(sourceDesc))
				end
				used[Lower(canonicalName)] = true
				metaByName[canonicalName] = {
					origin = "cmd";
					displayText = finalText;
					searchable = searchable;
					aliases = aliases;
					sourceName = baseName;
					duplicate = used[Lower(baseName)] == true;
					usage = usage;
					requiresArguments = #argumentHints > 0 or info.requiresArguments == true or info.RequiresArguments == true;
					desc = desc;
				}
				entries[#entries + 1] = {
					name = canonicalName;
					display = finalText;
					meta = metaByName[canonicalName];
					sortKey = Lower(tostring(finalText));
				}
			end
		end
	end

	const iyList = NAStuff.IYIntegrationCommands
	if type(iyList) == "table" then
		for iyInfoIndex, info in iyList do
			NAmanage.cmdYield(iyInfoIndex, 120)
			local baseName = info and info.name
			if baseName then baseName = tostring(baseName) end
			if baseName and baseName ~= "" then
				const canonicalName = "iy:"..baseName
				const aliases = { Lower(baseName), Lower(canonicalName) }
				const displayAliases = {}
				const seenAliases = { [Lower(baseName)] = true; [Lower(canonicalName)] = true; }
				if type(info.aliases) == "table" then
					for _, alias in info.aliases do
						const rawAlias = tostring(alias or "")
						const lowerAlias = Lower(rawAlias)
						if rawAlias ~= "" and lowerAlias ~= Lower(baseName) then
							if not seenAliases[lowerAlias] then seenAliases[lowerAlias] = true; Insert(aliases, lowerAlias) end
							const explicitAlias = "iy:"..rawAlias
							const lowerExplicitAlias = Lower(explicitAlias)
							if not seenAliases[lowerExplicitAlias] then
								seenAliases[lowerExplicitAlias] = true
								Insert(aliases, lowerExplicitAlias)
								Insert(displayAliases, explicitAlias)
							end
						end
					end
				end
				local usage = canonicalName
				const argumentHints = {}
				if type(info.arguments) == "table" then
					for index, argument in info.arguments do
						local argumentName = type(argument) == "table" and tostring(argument.name or argument.type or "arg"..tostring(index)) or "arg"..tostring(index)
						if argumentName == "" then argumentName = "arg"..tostring(index) end
						Insert(argumentHints, "<"..argumentName..">")
					end
				end
				if #argumentHints > 0 then usage = usage.." "..Concat(argumentHints, " ") end
				const sourceDesc = type(info.desc) == "string" and info.desc or ""
				const descParts = { "Run: "..usage }
				if #displayAliases > 0 then Insert(descParts, "Aliases: "..Concat(displayAliases, ", ")) end
				if sourceDesc ~= "" then Insert(descParts, sourceDesc) end
				const desc = Concat(descParts, "\n")
				local finalText = "[IY] "..canonicalName
				if #displayAliases > 0 then finalText = finalText.." ("..Concat(displayAliases, ", ")..")" end
				local searchable = NAmanage.stripMarkup(Lower(finalText.." "..baseName))
				if #aliases > 0 then searchable = searchable.." "..Concat(aliases, " ") end
				if sourceDesc ~= "" then searchable = searchable.." "..NAmanage.stripMarkup(Lower(sourceDesc)) end
				used[Lower(canonicalName)] = true
				metaByName[canonicalName] = {
					origin = "iy";
					displayText = finalText;
					searchable = searchable;
					aliases = aliases;
					sourceName = baseName;
					duplicate = used[Lower(baseName)] == true;
					usage = usage;
					requiresArguments = #argumentHints > 0 or info.requiresArguments == true or info.RequiresArguments == true;
					desc = desc;
				}
				entries[#entries + 1] = { name = canonicalName; display = finalText; meta = metaByName[canonicalName]; sortKey = Lower(tostring(finalText)); }
			end
		end
	end

	if type(NAmanage.sortCommandEntries) == "function" then
		NAmanage.sortCommandEntries(entries)
	else
		table.sort(entries, function(a, b)
			return tostring(a.sortKey or a.display or a.name) < tostring(b.sortKey or b.display or b.name)
		end)
	end

	const searchEntries = {}
	const defaultEntryMap = {}
	const defaultTargets = {}
	for _, cmdName in defaultBarCommands or {} do
		const lowerCmd = Lower(tostring(cmdName or ""))
		if lowerCmd ~= "" then
			defaultTargets[lowerCmd] = true
		end
	end
	for i = 1, #entries do
		NAmanage.cmdYield(i, 180)
		const entry = entries[i]
		const cmdName = entry and entry.name
		if cmdName then
			const meta = entry.meta or metaByName[cmdName] or {}
			meta.category = NAmanage.Commands_GetCategory(cmdName, meta)
			const lowerName = Lower(tostring(cmdName))
			entry.lowerName = lowerName
			entry.aliasesIndexed = true
			const extraAliases = meta.aliases or {}
			if type(meta.aliases) == "table" then
				for j = 1, #meta.aliases do
					const aliasText = meta.aliases[j]
					if aliasText ~= "" then
						if defaultTargets[aliasText] and not defaultEntryMap[aliasText] then
							defaultEntryMap[aliasText] = entry
						end
					end
				end
			end
			if defaultTargets[lowerName] and not defaultEntryMap[lowerName] then
				defaultEntryMap[lowerName] = entry
			end
			searchEntries[#searchEntries + 1] = {
				name = cmdName,
				lowerName = lowerName,
				searchable = meta.searchable or NAmanage.stripMarkup(Lower(tostring(entry.display or cmdName))),
				extraAliases = extraAliases,
				display = entry.display,
				meta = meta,
			}
		end
	end

	return {
		signature = signature;
		totalCount = NAmanage.totalCommandCount and NAmanage.totalCommandCount() or #entries;
		entries = entries;
		metaByName = metaByName;
		searchEntries = searchEntries;
		aliasOwnerMap = aliasOwnerMap;
		savedOwnerMap = savedOwnerMap;
		defaultEntryMap = defaultEntryMap;
	}
end

NAmanage.buildCommandEntries=function()
	const package = NAmanage.buildCommandDataPackage()
	NAStuff.AutofillMetaByName = package and package.metaByName or {}
	return package and package.entries or {}, package and package.metaByName or {}
end

NAmanage.totalCommandCount=function()
	local count = countDictNA(cmds.Commands)
	if type(NAStuff.CmdIntegrationCommands) == "table" then
		count = count + #NAStuff.CmdIntegrationCommands
	end
	if type(NAStuff.IYIntegrationCommands) == "table" then
		count = count + #NAStuff.IYIntegrationCommands
	end
	return count
end
COMMAND_LIST_TOP_PADDING = 5
COMMAND_OVERSCAN_ROWS = 8
COMMAND_MIN_VISIBLE_ROWS = 18

NAmanage.cmdStatic = function()
	return false
end

NAmanage.vpSize = function()
	const sg = NAStuff and NAStuff.NASCREENGUI
	local vp = nil
	if sg and sg.AbsoluteSize then
		vp = sg.AbsoluteSize
	end
	if (not vp or vp.X <= 0 or vp.Y <= 0) and Services.Workspace.CurrentCamera then
		vp = Services.Workspace.CurrentCamera.ViewportSize
	end
	vp = vp or Vector2.new(1280, 720)

	local scale = 1
	const scaler = NAUIMANAGER and NAUIMANAGER.AUTOSCALER
	if scaler then
		scale = tonumber(scaler.Scale) or 1
	end
	if not scale or scale <= 0 then
		scale = 1
	end

	return Vector2.new(math.max(1, vp.X / scale), math.max(1, vp.Y / scale))
end

NAmanage.virtView = function(sf, viewH, totalH, minH)
	const floorH = math.max(1, tonumber(minH) or 1)
	local winH = 0
	if sf and NAmanage.GetLogicalWindowSize then
		local ok, logicalWindow = pcall(NAmanage.GetLogicalWindowSize, sf)
		if ok and logicalWindow then
			winH = tonumber(logicalWindow.Y) or 0
		end
	end

	if winH > 0 then
		viewH = winH
	elseif (tonumber(viewH) or 0) <= 0 then
		const vp = NAmanage.vpSize and NAmanage.vpSize() or Vector2.new(1280, 720)
		viewH = math.max(floorH, vp.Y * 0.25)
	else
		viewH = tonumber(viewH)
	end

	totalH = math.max(0, tonumber(totalH) or 0)
	local y = 0
	local x = 0
	if sf then
		const pos = NAmanage.GetLogicalCanvasPosition and NAmanage.GetLogicalCanvasPosition(sf) or sf.CanvasPosition
		x = tonumber(pos.X) or 0
		y = tonumber(pos.Y) or 0
	end

	const maxY = math.max(0, totalH - viewH)
	y = math.clamp(y, 0, maxY)

	return viewH, y
end

NAmanage.virtRange = function(tops, heights, firstY, lastY)
	const count = #tops
	local lo, hi, first = 1, count, count + 1
	while lo <= hi do
		const mid = math.floor((lo + hi) / 2)
		if tops[mid] + heights[mid] >= firstY then first = mid; hi = mid - 1 else lo = mid + 1 end
	end
	local last = first - 1
	lo, hi = first, count
	while lo <= hi do
		const mid = math.floor((lo + hi) / 2)
		if tops[mid] <= lastY then last = mid; lo = mid + 1 else hi = mid - 1 end
	end
	return first, last
end

NAmanage.cmdResp = function(center)
	const frame = NAUIMANAGER and NAUIMANAGER.commandsFrame
	if not (frame and frame:IsA("GuiObject")) then
		return
	end

	if frame.GetAttribute and NAmanage.GetAttr(frame, "NAMenuMinimized") == true then
		const container = frame:FindFirstChild("Container")
		if container and container:IsA("GuiObject") then
			container.Visible = false
		end
		return
	end

	const vp = NAmanage.vpSize()
	const margin = (vp.X < 420 or vp.Y < 260) and 8 or 16
	const maxW = math.max(180, vp.X - margin)
	const maxH = math.max(118, vp.Y - margin)
	const minW = math.min(260, math.max(180, maxW))
	const minH = math.min(180, math.max(118, maxH))
	const curW = tonumber(frame.Size.X.Offset) or 300
	const curH = tonumber(frame.Size.Y.Offset) or 320
	const nextW = math.clamp(curW, minW, maxW)
	const nextH = math.clamp(curH, minH, maxH)

	if nextW ~= curW or nextH ~= curH then
		frame.Size = UDim2.new(0, math.floor(nextW + 0.5), 0, math.floor(nextH + 0.5))
	end

	const compact = nextH <= 190 or nextW <= 235
	const container = frame:FindFirstChild("Container")
	if container and container:IsA("GuiObject") then
		container.Visible = true
		const dock = frame:FindFirstChild("Topbar") and frame.Topbar.Position.Y.Offset == 6
		container.Size = dock and UDim2.new(1,-16,1,-66) or (compact and UDim2.new(1, -10, 1, -42) or UDim2.new(1, -15, 1, -50))
		container.Position = dock and UDim2.new(.5,0,1,-8) or (compact and UDim2.new(0.5, 0, 1, -6) or UDim2.new(0.5, 0, 1, -10))

		const filter = container:FindFirstChild("Filter")
		const button = container:FindFirstChild("CategoryFilter")
		const menu = container:FindFirstChild("CategoryMenu")
		const empty = container:FindFirstChild("NoCommands")
		const hasCats = button and menu and empty
		const wide = hasCats and nextW >= 330 and nextH >= 150
		const inset = compact and 4 or 5
		const categoryWidth = math.clamp(math.floor(nextW * .36), 112, 165)
		const rail = hasCats and container:GetAttribute("NAWorkshopCommands") == true and nextW >= 455 and nextH >= 215
		const railWidth = math.clamp(math.floor(nextW * .27), 122, 168)
		const railX = railWidth + inset * 3
		if filter and filter:IsA("GuiObject") then
			if rail then
				filter.AnchorPoint = Vector2.zero
				filter.Position = UDim2.fromOffset(railX,5)
				filter.Size = UDim2.new(1,-(railX+inset),0,dock and 34 or 29)
				filter.TextSize = 14
			elseif wide then
				filter.AnchorPoint = Vector2.zero
				filter.Position = UDim2.fromOffset(inset, 5)
				filter.Size = UDim2.new(1, -(categoryWidth + inset * 3), 0, 29)
				filter.TextSize = 14
			else
				filter.AnchorPoint = Vector2.new(.5, 0)
				filter.Size = compact and UDim2.new(1, -8, 0, 20) or UDim2.new(1, -10, 0, 24)
				filter.Position = UDim2.new(0.5, 0, 0, inset)
				filter.TextSize = compact and 12 or 14
			end
		end

		const listTop = wide and (dock and 44 or 39) or hasCats and (compact and 55 or 62) or (compact and 27 or 30)
		const list = NAUIMANAGER.commandsList or container:FindFirstChild("List")
		if list and list:IsA("GuiObject") then
			list.Position = UDim2.fromOffset(rail and railX or inset, listTop)
			list.Size = UDim2.new(1, -(rail and railX+inset or inset*2), 1, -(listTop + inset))
		end
		if hasCats then
			if rail then
				button.AnchorPoint = Vector2.zero
				button.Position = UDim2.fromOffset(inset,5)
				button.Size = UDim2.fromOffset(railWidth,dock and 34 or 29)
				button.TextSize = 12
			elseif wide then
				button.AnchorPoint = Vector2.new(1, 0)
				button.Position = UDim2.new(1, -inset, 0, 5)
				button.Size = UDim2.fromOffset(categoryWidth, 29)
				button.TextSize = 12
			else
				button.AnchorPoint = Vector2.zero
				button.Position = UDim2.fromOffset(inset, compact and 28 or 33)
				button.Size = UDim2.new(1, -inset * 2, 0, compact and 22 or 24)
				button.TextSize = compact and 12 or 14
			end
			menu.Position = UDim2.fromOffset(inset, listTop)
			const avail = nextH + container.Size.Y.Offset - listTop - inset
			menu.Size = rail and UDim2.new(0,railWidth,1,-(listTop+inset)) or UDim2.new(1, -inset * 2, 0, math.max(0, math.min(#NAmanage.CommandCategories * 28, avail)))
			if container:GetAttribute("NAWorkshopCommands") == true then
				const wasRail = menu:GetAttribute("NACommandRail") == true
				const arrow = button:FindFirstChild("Arrow")
				if arrow then arrow.Visible = not rail end
				if rail then
					menu:SetAttribute("NACommandRail",true)
					menu.Visible = true
					if list then list.Visible = true end
				elseif wasRail then
					menu.Visible = false
					menu:SetAttribute("NACommandRail",false)
					if list then list.Visible = true end
				end
				const ui = NAStuff.CommandCategoriesUI
				if ui and ui.menu == menu then
					if rail and dock then button.Text = "Categories" elseif wasRail and not rail then
						const cat = NAStuff.CommandCategory or "All"
						button.Text = (cat == "All" and "All categories" or cat).." ("..tostring(ui.counts[cat] or 0)..")"
					end
					empty.Visible = ui.noMatch == true and (rail or not menu.Visible)
				end
			end
			if list then
				empty.Position = list.Position
				empty.Size = list.Size
			end
		end

	end

	if center and NAmanage.centerFrame then
		NAmanage.centerFrame(frame)
	end
end

NAmanage.Commands_ParseInlineArguments = function(raw)
	const out = {}
	raw = tostring(raw or "")
	if raw == "" then
		return out
	end
	if type(ParseArguments) == "function" then
		local okParse, parsed = pcall(ParseArguments, raw)
		if okParse and type(parsed) == "table" then
			for _, value in parsed do
				out[#out + 1] = value
			end
			return out
		end
	end
	for value in raw:gmatch("%S+") do
		out[#out + 1] = value
	end
	return out
end

NAmanage.Commands_RunInline = function(name, rawArguments)
	name = tostring(name or "")
	if name == "" or type(cmd) ~= "table" or type(cmd.run) ~= "function" then
		return
	end
	const runArgs = { name }
	for _, value in NAmanage.Commands_ParseInlineArguments(rawArguments) do
		runArgs[#runArgs + 1] = value
	end
	SpawnCall(function()
		cmd.run(runArgs)
	end)
end

NAmanage._routeParts[20] = { 122, 65, 128 }
