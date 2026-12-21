cmd.register = function(def)
	assert(type(def) == "table", "Expected a command definition")
	const name, aliases = def.name, def.aliases
	assert(type(name) == "string" and name ~= "", "Command name is required")
	assert(aliases == nil or type(aliases) == "table", "Command aliases must be a table")
	assert(type(def.callback) == "function", "Command callback is required")

	local info = { def.usage or name, def.description }
	local callback = def.callback
	if def.patched then
		info = NAmanage.ensurePatchedInfo(info)
		callback = NAmanage.wrapPatchedFunc(callback)
	end
	local needsArgs = def.requiresArguments
	if needsArgs == nil then
		needsArgs = NAmanage.inferRequiresArguments(info, aliases)
	end

	const keys = {}
	const seen = {}
	const autoSuffix = def.skipAutoSuffix ~= true
	local primary
	local renamed = false
	for i = 0, aliases and #aliases or 0 do
		const alias = i == 0 and name or aliases[i]
		if type(alias) == "string" and alias ~= "" then
			local final = alias
			if autoSuffix then
				local changed
				final, changed = NAmanage.makeUniqueAlias(alias, seen)
				renamed = renamed or changed
			end
			const key = Lower(final)
			if not seen[key] then
				seen[key] = true
				keys[#keys + 1] = key
				primary = primary or final
			end
		end
	end

	if renamed then
		info[1] = Format("%s [renamed to %s]", tostring(info[1] or primary), primary)
		info[2] = tostring(info[2] or "")
	end

	const meta = {
		patched = def.patched,
		sfwRestricted = def.sfwRestricted,
		argumentHint = def.argumentHint,
		category = def.category,
	}
	const data = { callback, info, needsArgs, meta }
	const target = def.sfwRestricted == true and NAStuff.SFWMode == true and NAStuff.SFWHiddenCommands or cmds
	if not target.Commands[keys[1]] then
		commandcount += 1
	end
	target.Commands[keys[1]] = data
	for i = 2, #keys do
		target.Aliases[keys[i]] = data
	end
	if type(NAmanage.invalidateCommandBuild) == "function" then
		NAmanage.invalidateCommandBuild()
	end
	if type(NAmanage.StartupCommandBudgetStep) == "function" then
		NAmanage.StartupCommandBudgetStep()
	end
	return data
end
