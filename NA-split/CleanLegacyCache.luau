--[[
Nameless Admin | Copyright (c) 2026 @ltseverydayyou.
Current distribution as a whole is proprietary; new original material is reserved.
Do not redistribute proprietary additions without permission or another legal basis.
Earlier MIT grants and third-party rights remain intact, including for AI-assisted use.
Current license: https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE.html
Earlier MIT terms: https://ltseverydayyou.gitlab.io/Nameless-Admin/LICENSE-MIT.html
]]
local function __NA_SPLIT_CLEAR_LEGACY()
	if type(isfolder) ~= "function" or type(delfolder) ~= "function" then return 0 end
	local function clean(root, path, depth)
		if depth > 16 then return end
		local ok, exists = pcall(isfolder, path)
		if not ok or not exists then return end
		if type(listfiles) == "function" then
			local listed, items = pcall(listfiles, path)
			if listed and type(items) == "table" then
				for _, entry in items do
					local name = tostring(entry):gsub("\\", "/"):gsub("^%./", ""):gsub("/+$", "")
					if name:sub(1, #root + 1) == root.."/"
						and not name:find("/../", 1, true) and name:sub(-3) ~= "/.." then
						local valid, isDir = pcall(isfolder, name)
						if valid and isDir then
							clean(root, name, depth + 1)
						elseif type(delfile) == "function" then
							pcall(delfile, name)
						end
					end
				end
			end
		end
		pcall(delfolder, path)
	end
	local removed = 0
	for _, root in { "NA-split", "Nameless-Admin/NA-split", "Nameless Admin/NA-split" } do
		local ok, exists = pcall(isfolder, root)
		if ok and exists then
			clean(root, root, 0)
			local checked, remains = pcall(isfolder, root)
			if checked and not remains then removed += 1 end
		end
	end
	return removed
end
return __NA_SPLIT_CLEAR_LEGACY()
