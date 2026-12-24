# Project Manager (`project-manager.nvim`) — AI & Developer Instructions

## 1. Project Overview
`project-manager.nvim` is a lightweight Neovim plugin written in Lua for saving, managing, and quickly switching between project directories. It persists project metadata in a JSON file and integrates with [Telescope](https://github.com/nvim-telescope/telescope.nvim) for fuzzy searching and selection.

- **Target Audience:** AI coding assistants and human contributors.
- **Primary OS / Environment:** Manjaro Linux (must remain POSIX/Linux-friendly and rely on standard Neovim path helpers).
- **Dependencies:**
  - Neovim (use modern, non-deprecated APIs)
  - `nvim-telescope/telescope.nvim` (required for picker UI)

---

## 2. Architecture & Directory Structure
Keep the plugin **modular but minimal**. Do not over-engineer or split single-function logic into separate files.

```text
project-manager.nvim/
├── lua/
│   └── project-manager/
│       ├── init.lua        # Public API, setup(opts), user commands, default keymaps
│       ├── config.lua      # Default configuration & option merging
│       ├── storage.lua     # JSON file read/write and path management
│       └── telescope.lua   # Telescope pickers (open, recent, delete, rename)
├── plugin/
│   └── project-manager.lua # Optional guard/loader for user commands
├── INSTRUCTIONS.md         # This file
└── README.md
