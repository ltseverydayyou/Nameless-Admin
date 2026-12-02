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
