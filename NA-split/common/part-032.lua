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
NAmanage.InitAnimationPicker = function()
	if NAStuff.AnimationPicker and not NAStuff.AnimationPicker.dead then return NAStuff.AnimationPicker end
	const A = NAmanage.NewAvatarPicker()
	const Players = SafeGetService("Players")
	const AES = SafeGetService("AvatarEditorService")
	const Assets = SafeGetService("AssetService")
	const Http = SafeGetService("HttpService")
	const player = Players.LocalPlayer
	const keys = { "all", "idle", "walk", "run", "jump", "fall", "climb", "swim", "swimidle", "mood", "sit" }
	const names = { idle = "Idle", walk = "Walk", run = "Run", jump = "Jump", fall = "Fall", climb = "Climb", swim = "Swim", swimidle = "Swim idle", mood = "Mood", sit = "Sit" }
	const types = { idle = "IdleAnimation", walk = "WalkAnimation", run = "RunAnimation", jump = "JumpAnimation", fall = "FallAnimation", climb = "ClimbAnimation", swim = "SwimAnimation", swimidle = "SwimAnimation", mood = "MoodAnimation" }
	A.over, A.owned, A.resolved, A.order = {}, {}, {}, {}
	A.target, A.mode = "all", "Packs"
	A.path = (NAfiles.NAFILEPATH or "Nameless-Admin").."/AnimationPicker.json"
	NAStuff.AnimationPicker = A
	A.id = function(value)
		if type(value) == "string" then value = value:match("%d+") end
		return A.valid(value)
	end
	A.record = function(v)
		if type(v) ~= "table" or type(v.variants) ~= "table" then return nil end
		const out = { name = A.text(v.name or "Custom animation", 100), source = A.valid(v.source), variants = {} }
		for i, row in v.variants do
			if type(i) == "number" and i >= 1 and i <= 8 and type(row) == "table" then
				const id = A.id(row.id)
				if id then
					local weight = tonumber(row.weight) or 1
					if weight ~= weight or weight == math.huge or weight == -math.huge then weight = 1 end
					table.insert(out.variants, { id = id, name = A.text(row.name or ("Animation"..i), 60), weight = math.clamp(weight, 0.001, 100) })
				end
			end
		end
		return #out.variants > 0 and out or nil
	end
	A.load = function()
		if type(readfile) ~= "function" then return end
		for _, path in NAmanage.BackupCandidates(A.path) do
			const ok, raw = pcall(readfile, path)
			if ok and type(raw) == "string" and #raw < 524288 then
				const good, data = pcall(Http.JSONDecode, Http, raw)
				if good and type(data) == "table" and data.version == 1 and type(data.types) == "table" then
					for key in names do A.over[key] = A.record(data.types[key]) end
					A.loadExtra(data)
					return
				end
			end
		end
	end
	A.save = function()
		if type(writefile) ~= "function" then return false end
		const ok, raw = pcall(Http.JSONEncode, Http, A.saveExtra({ version = 1, types = A.over }))
		if not ok or #raw >= 524288 then return false end
		if type(makefolder) == "function" then pcall(makefolder, NAfiles.NAFILEPATH or "Nameless-Admin") end
		if type(readfile) == "function" then
			const good, old = pcall(readfile, A.path)
			if good and type(old) == "string" and #old < 524288 then
				const valid, prior = pcall(Http.JSONDecode, Http, old)
				if valid and type(prior) == "table" and prior.version == 1 then pcall(writefile, NAmanage.BackupPath(A.path), old) end
			end
		end
		return pcall(writefile, A.path, raw)
	end
	A.stop = function()
		if A.peek then A.peek.stop() end
		A.actionTok = (A.actionTok or 0) + 1
		if A.track then pcall(function() A.track:Stop(0.15) A.track:Destroy() end) A.track = nil end
		if A.preview then pcall(function() A.preview:Destroy() end) A.preview = nil end
	end
	A.resume = function()
		const animate = A.paused
		A.paused = nil
		if animate and animate.Parent and animate.Disabled then pcall(function() animate.Disabled = false end) end
	end
	A.restart = function(immediate)
		if A.paused then
			if immediate then A.cancel("Restart") A.resume() end
			return
		end
		const animate = A.animate
		if not animate or not animate.Parent or not animate:IsA("LocalScript") or animate.Disabled then return end
		A.paused = animate
		animate.Disabled = true
		if immediate then
			A.resume()
		else
			A.jobs.Restart = task.delay(0.04, function() A.jobs.Restart = nil A.resume() end)
		end
	end
	A.release = function(key)
		const entry = A.owned[key]
		if not entry then return end
		A.owned[key] = nil
		pcall(function() entry.node:Destroy() end)
		if entry.old and A.animate and A.animate.Parent and not A.animate:FindFirstChild(key) then pcall(function() entry.old.Parent = A.animate end) end
	end
	A.releaseAll = function()
		local changed = false
		for key in A.owned do A.release(key) changed = true end
		return changed
	end
	A.rig = function()
		if A.dead or not A.hum or not A.hum.Parent or not A.animate or not A.animate.Parent then return false, "Your character's Animate script is still loading." end
		if A.hum.RigType ~= Enum.HumanoidRigType.R15 then return false, "Catalog animation packs need an R15 character." end
		if A.hum.Health <= 0 then return false, "Wait for your character to respawn." end
		return true
	end
	A.apply = function()
		const ready, why = A.rig()
		if not ready then return false, why end
		local changed = false
		for key in names do
			const record = A.over[key]
			const prior = A.owned[key]
			const sig = record and Http:JSONEncode(record.variants)
			if prior and (not record or prior.sig ~= sig or prior.node.Parent ~= A.animate) then A.release(key) changed = true end
			if record and not A.owned[key] then
				const old = A.animate:FindFirstChild(key)
				const node = Instance.new("StringValue")
				node.Name = key
				for i, row in record.variants do
					const anim = Instance.new("Animation")
					anim.Name = row.name ~= "" and row.name or ("Animation"..i)
					anim.AnimationId = "rbxassetid://"..row.id
					const weight = Instance.new("NumberValue")
					weight.Name, weight.Value, weight.Parent = "Weight", row.weight, anim
					anim.Parent = node
				end
				A.owned[key] = { old = old or false, node = node, sig = sig }
				if old then old.Parent = nil end
				node.Parent = A.animate
				changed = true
			end
		end
		if changed then A.restart() end
		return true
	end
	A.bindChar = function(char)
		if A.char == char and A.hum and A.hum.Parent and A.animate and A.animate.Parent then return end
		A.run("Char", function()
			NAmanage.WaitAvatarAppearance(player, char)
			const hum = char and (char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 8))
			const animate = char and (char:FindFirstChild("Animate") or char:WaitForChild("Animate", 8))
			if animate and not animate:FindFirstChild("idle") then animate:WaitForChild("idle", 4) end
			if A.dead or player.Character ~= char or not hum or not animate then return end
			if A.animate ~= animate then
				A.stop() A.cancel("Restart") A.resume() A.releaseAll()
				A.hum, A.animate, A.char = hum, animate, char
			end
			if A.auto and next(A.over) then
				const ok, why = A.apply()
				if not ok then A.msg(why) end
			end
			A.refresh()
		end)
	end
	A.kind = function(value)
		for key, name in types do
			if key ~= "swimidle" then
				if tostring(value) == name then return key end
				if type(value) == "number" then
					local enum
					pcall(function() enum = Enum.AvatarAssetType[name] end)
					if enum and enum.Value == value then return key end
				end
			end
		end
	end
	A.resolve = function(item, target, token, check)
		const out, pending, seen = {}, {}, {}
		const function active()
			return not A.dead and (token == nil or A.actionTok == token) and (check == nil or check())
		end
		const function wanted(key)
			return target == nil or target == "all" or key == target
		end
		const function take(data)
			for key, variants in data do
				if wanted(key) then out[key] = A.record({ name = item.name, source = item.id, variants = variants }) end
			end
		end
		if not active() then return out end
		local items = item.items
		if item.bundle and type(items) ~= "table" then items = Assets:GetBundleDetailsAsync(item.id).Items end
		if not item.bundle then items = { { Id = item.id, Type = "Asset", AssetType = item.assetType } } end
		local count = 0
		for _, row in items or {} do
			if not active() then return {} end
			if row.Type == "Asset" and A.valid(row.Id) then
				count += 1
				if count > 16 then break end
				local kind = row.AssetType
				if kind == nil then
					const ok, info = pcall(AES.GetItemDetailsAsync, AES, row.Id, Enum.AvatarItemType.Asset)
					if ok and type(info) == "table" then kind = info.AssetType end
				end
				const key = A.kind(kind)
				if key and not seen[key] and (wanted(key) or (key == "swim" and wanted("swimidle"))) then
					seen[key] = true
					const cacheKey = tostring(row.Id)..":"..key
					if A.resolved[cacheKey] then take(A.resolved[cacheKey])
					else table.insert(pending, { id = row.Id, key = key, cacheKey = cacheKey }) end
				end
			end
		end
		if #pending > 0 and active() then
			const desc = Instance.new("HumanoidDescription")
			local model
			const ok, err = pcall(function()
				for _, row in pending do desc[types[row.key]] = row.id end
				model = Players:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
				if not active() then return end
				task.wait()
				if not active() then return end
				const animate = model:FindFirstChild("Animate")
				if not animate then error("Roblox didn't return the selected animations.") end
				const function read(key)
					const node = animate:FindFirstChild(key)
					const variants, ids = {}, {}
					for _, obj in node and node:GetChildren() or {} do
						if obj:IsA("Animation") and #variants < 8 then
							const id = A.id(obj.AnimationId)
							if id and not ids[id] then
								ids[id] = true
								const weight = obj:FindFirstChild("Weight")
								table.insert(variants, { id = id, name = obj.Name, weight = weight and weight:IsA("NumberValue") and weight.Value or 1 })
							end
						end
					end
					return #variants > 0 and variants or nil
				end
				for _, row in pending do
					const data = {}
					data[row.key] = read(row.key)
					if row.key == "swim" then data.swimidle = read("swimidle") end
					if not next(data) then error("Roblox couldn't load the selected "..(names[row.key] or row.key).." animation.") end
					A.resolved[row.cacheKey] = data
					table.insert(A.order, row.cacheKey)
					if #A.order > 64 then A.resolved[table.remove(A.order, 1)] = nil end
					take(data)
				end
			end)
			if model then pcall(function() model:Destroy() end) end
			desc:Destroy()
			if not ok then error(err, 0) end
		end
		if not active() then return {} end
		if not next(out) then
			if target and target ~= "all" then error("This selection has no "..(names[target] or target).." animation.", 0) end
			error("Roblox couldn't load the animations in this selection.", 0)
		end
		return out
	end
	A.readAsset = function(id, key)
		const out = {}
		const configs = A.resolve({ id = id, name = "Animation "..id, assetType = types[key] })
		for state, row in configs do out[state] = row.variants end
		return out
	end
	A.work = function(fn, all)
		if A.resolving then A.msg("Wait for the current animation to load.") return false end
		const ready, why = A.rig()
		if not ready then A.msg(why) return false end
		if not A.selected then A.msg("Select an animation pack or animation first.") return false end
		const item = A.selected
		const target = A.target
		A.actionTok = (A.actionTok or 0) + 1
		const token = A.actionTok
		A.resolving = true
		A.msg("Loading "..item.name.."...")
		A.run("Resolve", function()
			const ok, err = pcall(function()
				const configs = A.resolve(item, all == true and "all" or target, token)
				if not A.dead and A.actionTok == token then fn(configs, target, item) end
			end)
			A.resolving = false
			if not ok and not A.dead then A.msg(tostring(err)) end
		end)
		return true
	end
	A.use = function(all)
		return A.work(function(configs, target, item)
			local count = 0
			const old = table.clone(A.over)
			for key, record in configs do
				if all or target == "all" or target == key then A.over[key] = record count += 1 end
			end
			if count == 0 then A.msg("This selection has no "..(names[target] or target).." animation.") return end
			const ok, why = A.apply()
			if not ok then A.over = old A.msg(why) return end
			const saved = A.remember(item)
			A.refresh()
			A.msg("Applied "..count.." animation type"..(count == 1 and "" or "s")..(saved and ". Saved for startup and respawn." or ". File saving is unavailable."))
		end, all)
	end
	A.play = function()
		return A.peekPlay()
	end
	A.reset = function(all)
		A.stop()
		if all or A.target == "all" then A.over = {} else A.over[A.target] = nil end
		if A.animate and A.animate.Parent then A.apply() end
		const saved = A.save()
		A.refresh()
		A.msg(saved and "Original animations restored and saved." or "Original animations restored. File saving is unavailable.")
	end
	A.refresh = function()
		if not A.frame or not A.frame.Parent then return end
		A.pick.Text = A.selected and A.selected.name or "Select an animation pack or animation"
		local count = 0
		for _ in A.over do count += 1 end
		const current = A.over[A.target]
		A.slotInfo.Text = A.target == "all" and (count.." customized types · choose a type to mix packs") or ((names[A.target] or A.target)..": "..(current and current.name or "Original"))
		for i, btn in A.slotBtns do
			const key = keys[i]
			const color = key == A.target and A.accent or A.panel
			if btn.BackgroundColor3 ~= color then btn.BackgroundColor3 = color end
			btn.Text = (names[key] or "All")..(A.over[key] and " •" or "")
		end
		const packs = A.mode == "Packs"
		NAmanage.SetIcon(A.body.Mode, packs and "package" or "clapperboard", {text = A.mode, fallback = packs and "cube-vertexes" or "person-walking"})
		NAmanage.SetIconText(A.actions[2], A.target == "all" and "Apply all" or "Apply type")
		A.paint()
	end
	A.copySet = function(raw)
		if type(raw) ~= "table" then return nil end
		const out = {}
		for key in names do out[key] = A.record(raw[key]) end
		return out
	end
	A.useSet = function(raw)
		const set = A.copySet(raw)
		if not set then A.msg("This setup has no valid animations.") return false end
		const old = A.over
		A.over = set
		const ok, why = A.apply()
		if not ok then A.over = old A.msg(why) return false end
		A.save() A.refresh()
		return true
	end
	A.packCache = {}
	A.findPack = function(name)
		if A.packCache[name] then return A.packCache[name] end
		const params = CatalogSearchParams.new()
		params.BundleTypes = { Enum.BundleType.Animations }
		params.SearchKeyword, params.Limit, params.CreatorName = name, 10, "Roblox"
		const pages = AES:SearchCatalogAsync(params)
		local found
		for _, row in pages:GetCurrentPage() do
			if tostring(row.Name):lower():find(name:lower(), 1, true) then
				found = A.item(row)
				if found then found.bundle = true found.items = row.BundledItems break end
			end
		end
		pages:Destroy()
		if not found then error("Couldn't find the "..name.." animation pack. Try again later.", 0) end
		A.packCache[name] = found
		return found
	end
	A.combo = function(row)
		if A.resolving then A.msg("Wait for the current animation to load.") return end
		const ready, why = A.rig()
		if not ready then A.msg(why) return end
		A.actionTok = (A.actionTok or 0) + 1
		const token = A.actionTok
		A.resolving = true
		A.msg("Building "..row.name.."...")
		A.run("Resolve", function()
			const ok, err = pcall(function()
				const packs, set = {}, {}
				for key, pack in row.types do
					if A.dead or A.actionTok ~= token then return end
					if not packs[pack] then packs[pack] = A.resolve(A.findPack(pack), "all", token) end
					if A.dead or A.actionTok ~= token then return end
					const record = packs[pack][key]
					if not record then error(pack.." has no "..(names[key] or key).." animation.", 0) end
					set[key] = record
					task.wait()
				end
				if not A.dead and A.actionTok == token and A.useSet(set) then A.msg(row.name.." applied. Save it with your own name to keep a copy.") end
			end)
			A.resolving = false
			if not ok and not A.dead then A.msg(tostring(err)) end
		end)
	end
	NAmanage.BindAvatarPickerUI(A, {
		key = "AnimationPicker", title = "Animation Picker", choices = #keys,
		target = function() return A.target end,
		preview = function(item, active) return A.resolve(item, "all", nil, active) end,
		clipName = function(key) return names[key] or key end,
		cleanSet = A.copySet, capture = function() return A.copySet(A.over) end, restoreSet = A.useSet,
		bind = function() if player.Character then A.bindChar(player.Character) end end,
		accept = function(item) return A.mode == "Packs" and item.bundle or A.mode ~= "Packs" and not item.bundle and (A.target == "all" or item.assetType == types[A.target]) end,
		recommend = function(item)
			if A.mode == "Packs" and item and item.bundle then return AES:GetRecommendedBundlesAsync(item.id) end
			if A.mode ~= "Packs" then return AES:GetRecommendedAssetsAsync(Enum.AvatarAssetType[types[A.target] or "IdleAnimation"], item and not item.bundle and item.id or 0) end
			const params = CatalogSearchParams.new()
			params.BundleTypes, params.SortType, params.Limit = { Enum.BundleType.Animations }, Enum.CatalogSortType.MostFavorited, 30
			const pages = AES:SearchCatalogAsync(params)
			const rows = pages:GetCurrentPage()
			pages:Destroy()
			return rows
		end,
		combos = {
			{ name = "Agile", icon = "zap", fallback = "person-walking", types = { idle = "Stylish", walk = "Ninja", run = "Ninja", jump = "Ninja", fall = "Ninja", climb = "Ninja", swim = "Ninja", swimidle = "Ninja" } },
			{ name = "Relaxed", icon = "leaf", fallback = "cloud", types = { idle = "Stylish", walk = "Stylish", run = "Bubbly", jump = "Bubbly", fall = "Stylish", climb = "Stylish", swim = "Stylish", swimidle = "Stylish" } },
			{ name = "Mechanical", icon = "bot", fallback = "circle-person", types = { idle = "Robot", walk = "Robot", run = "Robot", climb = "Robot", jump = "Levitation", fall = "Levitation", swim = "Levitation", swimidle = "Levitation" } },
		},
		combo = A.combo,
		filter = function() return A.mode..":"..(A.mode == "Packs" and "all" or A.target) end,
		params = function(params)
			if A.mode == "Packs" then params.BundleTypes = { Enum.BundleType.Animations }
			else
				const list, seen = {}, {}
				for key, name in types do
					if (A.target == "all" or A.target == key) and not seen[name] then
						local value
						pcall(function() value = Enum.AvatarAssetType[name] end)
						if value then table.insert(list, value) seen[name] = true end
					end
				end
				if #list == 0 then error("There is no separate catalog category for "..(names[A.target] or A.target)..". Choose Packs.") end
				params.AssetTypes = list
			end
		end,
		item = function(row)
			const item = A.item(row)
			if item then item.bundle = A.mode == "Packs" item.items = row.BundledItems item.assetType = row.AssetType or item.assetType or (A.mode ~= "Packs" and types[A.target] or nil) end
			return item
		end,
		choose = function(i)
			A.target = keys[i] A.refresh()
			if A.mode ~= "Packs" then A.fetch(false, true) end
		end,
		mode = function()
			A.mode = A.mode == "Packs" and "Animations" or "Packs"
			A.search.PlaceholderText = A.mode == "Packs" and "Search animation packs" or "Search individual animations"
			A.refresh() A.fetch(false, true)
		end,
		actions = {
			{ A.play, "eye" },
			{ function() A.use(false) end, "check" },
			{ function() A.use(true) end, "package-check", "cube-vertexes" },
			{ function() A.stop() A.msg("Preview stopped.") end, "square", "square-corner-line" },
			{ function() A.reset(false) end, "rotate-ccw", "tilt" },
			{ function() A.reset(true) end, "list-restart", "tilt" },
		},
	})
	A.destroy = function()
		if A.dead then return end
		A.dead = true
		A.cancel("Restart")
		const changed = A.releaseAll()
		if changed then A.restart(true) else A.resume() end
		A.jobs.Resolve, A.jobs.Query, A.jobs.Char = nil, nil, nil
		for key in A.jobs do A.cancel(key) end
		A.stop()
		A.unbindUI()
		local groups = {}
		for key in A.bags do table.insert(groups, key) end
		for _, key in groups do A.clean(key) end
		A.cache, A.resolved, A.order = {}, {}, {}
		A.hum, A.animate, A.char = nil, nil, nil
		if A.life then A.life.Connected = false end
	end
	A.load()
	A.on("Life", player.CharacterAdded, function(char) if A.activated or A.auto and next(A.over) then A.bindChar(char) end end)
	A.on("Life", player.CharacterAppearanceLoaded, function(char) if A.activated or A.auto and next(A.over) then A.bindChar(char) end end)
	A.on("Life", player.CharacterRemoving, function(char)
		if A.char == char then
			A.stop() A.cancel("Char") A.cancel("Restart") A.resume() A.releaseAll()
			A.hum, A.animate, A.char = nil, nil, nil
		end
	end)
	A.on("Life", NAStuff.NASCREENGUI.Destroying, A.destroy)
	A.life = { Connected = true, Disconnect = function(self) self.Connected = false A.destroy() end }
	NAlib.connect("NAAnimationPicker", A.life)
	if player.Character and A.auto and next(A.over) then A.bindChar(player.Character) end
	return A
end

NAmanage.HasAnimationPickerSettings = function()
	const picker = NAStuff.AnimationPicker
	return picker and not picker.dead and ((picker.auto and next(picker.over) ~= nil) or next(picker.owned) ~= nil) or false
end

NAmanage.OpenAnimationPicker = function(force)
	const ok, result = pcall(function() return NAmanage.InitAnimationPicker().open(force) end)
	if not ok then DoNotif("Couldn't open the animation picker: "..tostring(result), 5) end
	return ok and result or false
end

cmd.register({
	name = "animationpicker",
	aliases = { "animpicker", "animpackpicker" },
	description = "Browse animation packs and save a full pack or mix individual movement types",
	requiresArguments = false,
	category = "Avatar",
	callback = function() NAmanage.OpenAnimationPicker() end,
})

NAmanage.spawnStartupLoader("AvatarPickerSettings", function()
	NAmanage.InitEmotePicker()
	NAmanage.InitAnimationPicker()
end)