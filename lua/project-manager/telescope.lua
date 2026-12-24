local M = {}

---Safely load required Telescope modules.
---@return boolean ok
local function ensure_telescope()
	local ok = pcall(require, "telescope")
	if not ok then
		vim.notify("Project Manager: telescope.nvim is required for this command.", vim.log.levels.ERROR)
		return false
	end
	return true
end

---Open a generic Telescope picker for a list of projects.
---@param title string Prompt title shown in Telescope
---@param projects ProjectEntry[] List of projects to display
---@param on_select fun(project: ProjectEntry) Callback executed when a project is chosen
function M.pick_project(title, projects, on_select)
	if not ensure_telescope() then
		return
	end

	if #projects == 0 then
		vim.notify("Project Manager: No projects saved yet.", vim.log.levels.INFO)
		return
	end

	local pickers = require("telescope.pickers")
	local finders = require("telescope.finders")
	local conf = require("telescope.config").values
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")
	local entry_display = require("telescope.pickers.entry_display")

	local displayer = entry_display.create({
		separator = "  ",
		items = {
			{ width = 25 },
			{ remaining = true },
		},
	})

	---@param entry { value: ProjectEntry }
	local function make_display(entry)
		return displayer({
			entry.value.name,
			{ entry.value.path, "TelescopeResultsComment" },
		})
	end

	pickers
		.new({}, {
			prompt_title = title,
			finder = finders.new_table({
				results = projects,
				---@param project ProjectEntry
				entry_maker = function(project)
					return {
						value = project,
						display = make_display,
						ordinal = project.name .. " " .. project.path,
					}
				end,
			}),
			sorter = conf.generic_sorter({}),
			attach_mappings = function(prompt_bufnr, _)
				actions.select_default:replace(function()
					actions.close(prompt_bufnr)
					local selection = action_state.get_selected_entry()
					if selection and selection.value then
						on_select(selection.value)
					end
				end)
				return true
			end,
		})
		:find()
end

return M
