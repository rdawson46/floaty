# floaty.nvim

A simple, stateful floating terminal manager for Neovim.

`floaty` allows you to manage multiple persistent floating terminals, switch between them easily via a menu, or map specific keys to individual terminal instances.

## Features

- **Persistent Terminals:** Each terminal buffer is kept alive in the background when the window is closed.
- **Multi-Terminal Support:** Create and manage as many floating terminals as you need.
- **Terminal Menu:** An interactive menu to select, open, or rename terminals.
- **Window Titles:** Terminals display their name directly on the floating window border (requires Neovim 0.9+).
- **Smart Renaming:** Easily rename terminals; defaults to the last used terminal if no ID is provided.
- **Minimize/Hide:** Quickly toggle windows off without killing the underlying process.
- **Lualine Integration:** Built-in component to show the number of active terminals.
- **Fidget Notifications:** Automated notifications via `fidget.nvim` when a hidden terminal task finishes.

## Integrations

### Lualine

To show the number of active terminals in your statusline:

```lua
require('lualine').setup({
  sections = {
    lualine_x = { require('floaty.lualine').active_terminals },
  }
})
```

### Fidget.nvim

If you have [fidget.nvim](https://github.com/j-hui/fidget.nvim) installed, `floaty` will automatically notify you when a terminal command finishes (exit) while the terminal is minimized/hidden. No extra configuration is required.

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    "your-username/floaty.nvim",
    config = function()
        require("floaty").setup({
            -- options
        })
    end
}
```

## Usage

### Open the Terminal Menu

The menu allows you to open a terminal, create a new one, or rename an existing one:

```lua
vim.keymap.set("n", "<leader>tm", function()
    require("floaty").toggle_menu()
end, { desc = "Toggle Floaty Menu" })
```

### Toggle a Specific Terminal

You can map keys to specific terminal slots:

```lua
-- Toggle terminal #1
vim.keymap.set("n", "<leader>t1", function()
    require("floaty").toggle(1)
end, { desc = "Toggle Floaty Terminal 1" })
```

### Rename Terminals

Rename the **last used** terminal (most common) or a specific ID:

```lua
-- Rename the terminal you were just in
vim.keymap.set("n", "<leader>tr", function()
    require("floaty").rename()
end, { desc = "Rename current terminal" })
```

### Minimizing Terminals

Inside any `floaty` terminal window, use `<Esc><Esc>` in terminal mode to quickly minimize (hide) the window. The process continues running in the background.

## Configuration

Default configuration:

```lua
require("floaty").setup({
    window = {
        width = 0.8,    -- 80% of editor width
        height = 0.8,   -- 80% of editor height
        border = "rounded",
    },
    terminal = {
        shell = vim.o.shell,
    }
})
```

## API

- `setup(opts)`: Initialize the plugin with options.
- `toggle(id)`: Toggles visibility of a terminal. Defaults to ID `1`.
- `toggle_menu()`: Opens the interactive selection/management menu.
- `rename(id)`: Prompts to rename a terminal. If `id` is omitted, targets the last used terminal.
- `setup_mappings(opts)`: Helper to generate multiple toggle keybindings (e.g., `<leader>t1` to `t5`).
