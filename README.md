# project-manager.nvim

A lightweight Neovim plugin written in Lua for saving, managing, and quickly switching between project directories. It stores project metadata in a JSON file and integrates with [Telescope](https://github.com/nvim-telescope/telescope.nvim) for fuzzy searching and selection.

![project-manager.nvim Telescope picker](assets/project-manager.png)

## Features

- **Save Projects:** Save the current working directory with a custom name.
- **Quick Switching:** Search and switch to saved projects using Telescope.
- **Recent Projects:** Quickly jump back into projects sorted by `last_opened` timestamp.
- **Manage Projects:** Rename or delete projects directly via Telescope pickers.
- **Command-Line Listing:** View all saved projects, their paths, and last-opened timestamps with `:ProjectList`.
- **Simple Storage:** Persists projects in a human-readable JSON file at Neovim's standard data path (`~/.local/share/nvim/project-manager.json` on Linux).

## Requirements

- Neovim (using modern Lua APIs)
- [nvim-telescope/telescope.nvim](https://github.com/nvim-telescope/telescope.nvim)

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "CRY-TeX/project-manager.nvim",
  dependencies = { "nvim-telescope/telescope.nvim" },
  config = function()
    require("project-manager").setup({
      -- Optional configuration overrides go here
    })
  end,
}
```

## Configuration

Call `setup()` with your preferred options. Below are the default settings, including the storage path and default keybindings. You can override any keymap or set it to `false` to disable it.

```lua
require("project-manager").setup({
  storage_path = vim.fn.stdpath("data") .. "/project-manager.json",
  keymaps = {
    save = "<leader>ps",
    open = "<leader>po",
    recent = "<leader>pr",
    delete = "<leader>pd",
    rename = "<leader>pn",
    list = "<leader>pl",
  },
})

```

## Usage

### User Commands

| Command | Description |
| --- | --- |
| `:ProjectSave` | Save the current working directory as a project. |
| `:ProjectOpen` | Open a Telescope picker to switch to a saved project. |
| `:ProjectRecent` | Open a Telescope picker sorted by most recently opened. |
| `:ProjectDelete` | Open a Telescope picker to delete a saved project. |
| `:ProjectRename` | Open a Telescope picker to rename a saved project. |
| `:ProjectList` | List all saved projects in the Neovim command line. |

### Default Keybindings

| Keymap | Action |
| --- | --- |
| `<leader>ps` | Save current directory as a project |
| `<leader>po` | Open project picker |
| `<leader>pr` | Open recent projects picker |
| `<leader>pd` | Delete a project |
| `<leader>pn` | Rename a project |
| `<leader>pl` | List all saved projects |

*Note: Opening a project currently changes Neovim's working directory to the selected project path.*

## Data Format

Projects are stored as a JSON array at `vim.fn.stdpath("data") .. "/project-manager.json"` (`~/.local/share/nvim/project-manager.json` on Manjaro Linux):

```json
[
  {
    "name": "my-neovim-config",
    "path": "/home/user/.config/nvim",
    "last_opened": "2026-12-24T15:14:00Z"
  }
]

```

## Using with `auto-session`

If you use [auto-session](https://github.com/rmagatti/auto-session), you can enable `cwd_change_handling = true` in your `auto-session` `opts` so that your session is automatically loaded whenever you switch projects with `project-manager.nvim`:

```lua
{
  "rmagatti/auto-session",
  opts = {
    cwd_change_handling = true,
  },
}

```

## License

MIT
