local M = {}

---@class ProjectManagerKeymaps
---@field save string|false
---@field open string|false
---@field recent string|false
---@field delete string|false
---@field rename string|false
---@field list string|false

---@class ProjectManagerConfig
---@field storage_path string
---@field keymaps ProjectManagerKeymaps
local defaults = {
	storage_path = vim.fn.stdpath("data") .. "/project-manager.json",
	keymaps = {
		save = "<leader>ps",
		open = "<leader>po",
		recent = "<leader>pr",
		delete = "<leader>pd",
		rename = "<leader>pn",
		list = "<leader>pl",
	},
}

---@type ProjectManagerConfig
M.options = vim.deepcopy(defaults)

---Merge user options into the default configuration.
---@param opts? ProjectManagerConfig
---@return ProjectManagerConfig
function M.setup(opts)
	M.options = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
	return M.options
end

return M
