local config = require("project-manager.config")
local storage = require("project-manager.storage")
local telescope = require("project-manager.telescope")

local M = {}

---Change Neovim's working directory to the project path and update last_opened.
---@param project ProjectEntry
local function switch_to_project(project)
	local ok, err = pcall(vim.cmd.cd, vim.fn.fnameescape(project.path))
	if not ok then
		vim.notify(
			string.format('Project Manager: Failed to switch to "%s": %s', project.path, err),
			vim.log.levels.ERROR
		)
		return
	end

	storage.touch(project.path)
	vim.notify(string.format('Switched to project "%s" (%s).', project.name, project.path), vim.log.levels.INFO)
end

---Save the current working directory as a project (or update/rename if it already exists).
---@param path? string Optional directory path; defaults to cwd.
function M.save_project(path)
	local target_path = storage.normalize_path(path or vim.fn.getcwd())
	local projects = storage.load()
	local _, existing = storage.find_by_path(projects, target_path)

	local default_name = existing and existing.name or vim.fn.fnamemodify(target_path, ":t")
	local prompt = existing and string.format('Path already saved as "%s". Enter new name to update: ', existing.name)
		or "Project name: "

	vim.ui.input({ prompt = prompt, default = default_name }, function(input)
		if not input then
			return
		end

		local name = vim.trim(input)
		if name == "" then
			vim.notify("Project Manager: Project name cannot be empty.", vim.log.levels.WARN)
			return
		end

		local ok, msg = storage.add_or_update(name, target_path)
		vim.notify("Project Manager: " .. msg, ok and vim.log.levels.INFO or vim.log.levels.WARN)
	end)
end

---Open a Telescope picker to switch to any saved project.
function M.open_project()
	telescope.pick_project("Open Project", storage.load(), switch_to_project)
end

---Open a Telescope picker sorted by most recently opened projects.
function M.open_recent()
	telescope.pick_project("Recent Projects", storage.list_recent(), switch_to_project)
end

---Open a Telescope picker to delete a saved project.
function M.delete_project()
	telescope.pick_project("Delete Project", storage.load(), function(project)
		local ok, msg = storage.delete(project.name)
		vim.notify("Project Manager: " .. msg, ok and vim.log.levels.INFO or vim.log.levels.ERROR)
	end)
end

---Open a Telescope picker to rename a saved project.
function M.rename_project()
	telescope.pick_project("Rename Project", storage.load(), function(project)
		vim.ui.input({
			prompt = string.format('New name for "%s": ', project.name),
			default = project.name,
		}, function(input)
			if not input then
				return
			end

			local new_name = vim.trim(input)
			local ok, msg = storage.rename(project.name, new_name)
			vim.notify("Project Manager: " .. msg, ok and vim.log.levels.INFO or vim.log.levels.WARN)
		end)
	end)
end

---Print all saved projects to the Neovim command line.
function M.list_projects()
	local projects = storage.load()
	if #projects == 0 then
		vim.notify("Project Manager: No projects saved yet.", vim.log.levels.INFO)
		return
	end

	local lines = { "Saved Projects:" }
	for _, project in ipairs(projects) do
		table.insert(
			lines,
			string.format(
				"  - %s  |  %s  (last opened: %s)",
				project.name,
				project.path,
				project.last_opened or "never"
			)
		)
	end

	vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO)
end

---Register user commands.
local function create_commands()
	vim.api.nvim_create_user_command("ProjectSave", function()
		M.save_project()
	end, { desc = "Project Manager: Save current directory as a project" })

	vim.api.nvim_create_user_command("ProjectOpen", function()
		M.open_project()
	end, { desc = "Project Manager: Open a saved project via Telescope" })

	vim.api.nvim_create_user_command("ProjectRecent", function()
		M.open_recent()
	end, { desc = "Project Manager: Open a recent project via Telescope" })

	vim.api.nvim_create_user_command("ProjectDelete", function()
		M.delete_project()
	end, { desc = "Project Manager: Delete a saved project via Telescope" })

	vim.api.nvim_create_user_command("ProjectRename", function()
		M.rename_project()
	end, { desc = "Project Manager: Rename a saved project via Telescope" })

	vim.api.nvim_create_user_command("ProjectList", function()
		M.list_projects()
	end, { desc = "Project Manager: List all saved projects" })
end

---Register default/configured keymaps.
---@param keymaps ProjectManagerKeymaps
local function create_keymaps(keymaps)
	local mappings = {
		{ key = keymaps.save, fn = M.save_project, desc = "Project Manager: Save project" },
		{ key = keymaps.open, fn = M.open_project, desc = "Project Manager: Open project" },
		{ key = keymaps.recent, fn = M.open_recent, desc = "Project Manager: Open recent project" },
		{ key = keymaps.delete, fn = M.delete_project, desc = "Project Manager: Delete project" },
		{ key = keymaps.rename, fn = M.rename_project, desc = "Project Manager: Rename project" },
		{ key = keymaps.list, fn = M.list_projects, desc = "Project Manager: List projects" },
	}

	for _, mapping in ipairs(mappings) do
		if mapping.key and mapping.key ~= false then
			vim.keymap.set("n", mapping.key, mapping.fn, { desc = mapping.desc })
		end
	end
end

---Initialize the plugin with user options.
---@param opts? ProjectManagerConfig
function M.setup(opts)
	local merged = config.setup(opts)
	create_commands()
	create_keymaps(merged.keymaps)
end

return M
