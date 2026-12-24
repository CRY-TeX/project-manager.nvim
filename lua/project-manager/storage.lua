local config = require("project-manager.config")

local M = {}

---@class ProjectEntry
---@field name string
---@field path string
---@field last_opened string ISO-8601 UTC timestamp

---Return the current UTC time in ISO-8601 format.
---@return string
function M.now_iso()
	return os.date("!%Y-%m-%dT%H:%M:%SZ") --[[@as string]]
end

---Normalize an absolute directory path.
---@param path string
---@return string
function M.normalize_path(path)
	return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

---Load all saved projects from the JSON storage file.
---@return ProjectEntry[]
function M.load()
	local storage_path = config.options.storage_path
	local stat = vim.uv.fs_stat(storage_path)

	if not stat then
		return {}
	end

	local ok_read, lines = pcall(vim.fn.readfile, storage_path)
	if not ok_read or not lines or #lines == 0 then
		return {}
	end

	local content = table.concat(lines, "\n")
	local ok_decode, decoded = pcall(vim.json.decode, content)
	if not ok_decode or type(decoded) ~= "table" then
		vim.notify(
			"Project Manager: Failed to parse " .. storage_path .. ". Starting with an empty list.",
			vim.log.levels.ERROR
		)
		return {}
	end

	return decoded
end

---Save the list of projects to the JSON storage file.
---@param projects ProjectEntry[]
---@return boolean
function M.save(projects)
	local storage_path = config.options.storage_path
	local parent_dir = vim.fs.dirname(storage_path)

	if parent_dir and vim.fn.isdirectory(parent_dir) == 0 then
		vim.fn.mkdir(parent_dir, "p")
	end

	local ok_encode, encoded = pcall(vim.json.encode, projects)
	if not ok_encode then
		vim.notify("Project Manager: Failed to encode projects to JSON.", vim.log.levels.ERROR)
		return false
	end

	local ok_write = pcall(vim.fn.writefile, vim.split(encoded, "\n"), storage_path)
	if not ok_write then
		vim.notify("Project Manager: Failed to write to " .. storage_path, vim.log.levels.ERROR)
		return false
	end

	return true
end

---Find a project index and entry by normalized path.
---@param projects ProjectEntry[]
---@param path string
---@return integer|nil, ProjectEntry|nil
function M.find_by_path(projects, path)
	local normalized = M.normalize_path(path)
	for i, project in ipairs(projects) do
		if M.normalize_path(project.path) == normalized then
			return i, project
		end
	end
	return nil, nil
end

---Find a project index and entry by name.
---@param projects ProjectEntry[]
---@param name string
---@return integer|nil, ProjectEntry|nil
function M.find_by_name(projects, name)
	for i, project in ipairs(projects) do
		if project.name == name then
			return i, project
		end
	end
	return nil, nil
end

---Add a new project or update an existing entry matching the path.
---@param name string
---@param path string
---@return boolean ok, string message
function M.add_or_update(name, path)
	local projects = M.load()
	local normalized = M.normalize_path(path)
	local existing_idx, existing = M.find_by_path(projects, normalized)
	local name_idx = M.find_by_name(projects, name)

	if name_idx and name_idx ~= existing_idx then
		return false, string.format('A project named "%s" already exists.', name)
	end

	if existing then
		local old_name = existing.name
		existing.name = name
		existing.path = normalized
		existing.last_opened = M.now_iso()
		if M.save(projects) then
			return true, string.format('Updated project "%s" -> "%s" (%s).', old_name, name, normalized)
		end
		return false, "Failed to save updated project."
	end

	table.insert(projects, {
		name = name,
		path = normalized,
		last_opened = M.now_iso(),
	})

	if M.save(projects) then
		return true, string.format('Saved project "%s" (%s).', name, normalized)
	end
	return false, "Failed to save new project."
end

---Update the last_opened timestamp for a project by path.
---@param path string
---@return boolean
function M.touch(path)
	local projects = M.load()
	local _, project = M.find_by_path(projects, path)
	if not project then
		return false
	end

	project.last_opened = M.now_iso()
	return M.save(projects)
end

---Delete a project by name.
---@param name string
---@return boolean ok, string message
function M.delete(name)
	local projects = M.load()
	local idx = M.find_by_name(projects, name)
	if not idx then
		return false, string.format('Project "%s" not found.', name)
	end

	table.remove(projects, idx)
	if M.save(projects) then
		return true, string.format('Deleted project "%s".', name)
	end
	return false, "Failed to save changes after deletion."
end

---Rename an existing project.
---@param old_name string
---@param new_name string
---@return boolean ok, string message
function M.rename(old_name, new_name)
	local projects = M.load()
	local idx, project = M.find_by_name(projects, old_name)
	if not idx or not project then
		return false, string.format('Project "%s" not found.', old_name)
	end

	if new_name == "" then
		return false, "Project name cannot be empty."
	end

	local collision_idx = M.find_by_name(projects, new_name)
	if collision_idx and collision_idx ~= idx then
		return false, string.format('A project named "%s" already exists.', new_name)
	end

	project.name = new_name
	if M.save(projects) then
		return true, string.format('Renamed "%s" to "%s".', old_name, new_name)
	end
	return false, "Failed to save renamed project."
end

---Return projects sorted by last_opened descending (most recent first).
---@return ProjectEntry[]
function M.list_recent()
	local projects = M.load()
	table.sort(projects, function(a, b)
		return (a.last_opened or "") > (b.last_opened or "")
	end)
	return projects
end

return M
