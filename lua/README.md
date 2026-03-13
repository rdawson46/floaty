# floaty.nvim

A simple, stateful floating terminal manager for Neovim.

`floaty` allows you to manage multiple persistent floating terminals, switch between them easily via a menu, or map specific keys to individual terminal instances.

## Features

- **Persistent Terminals:** Each terminal buffer is kept alive in the background when the window is closed.
- **Multi-Terminal Support:** Create and manage as many floating terminals as you need.
- **Terminal Menu:** A built-in menu to quickly select, open, or create new terminals.
- **Direct Access:** Functions to jump straight to a specific terminal by its index.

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

Use the menu to see active terminals or create a new one:

```lua
vim.keymap.set("n", "<leader>tm", function()
    require("floaty").toggle_menu()
end, { desc = "Toggle Floaty Menu" })
```
### Toggle a Specific Terminal

You can map keys to specific terminal slots (e.g., 1 through 5):

```lua
-- Toggle terminal #1
vim.keymap.set("n", "<leader>t1", function()
    require("floaty").toggle(1)
end, { desc = "Toggle Floaty Terminal 1" })
```

### Minimizing Terminals

Inside any `floaty` terminal window, you can use `<Esc><Esc>` in terminal mode to quickly minimize (hide) the window without closing the terminal process. 

Alternatively, using the same toggle keymap from outside the terminal will also minimize it.

### Convenience Mapping Function

`floaty` provides a helper to quickly set up numbered mappings:

```lua
require("floaty").setup_mappings({
    prefix = "<leader>t",
    count = 5,
})
-- This creates <leader>t1, <leader>t2, ..., <leader>t5
```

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
- `toggle(id)`: Toggles the visibility of a terminal with the given ID. If it doesn't exist, it's created.
- `toggle_menu()`: Opens a `vim.ui.select` menu to choose a terminal.
- `setup_mappings(opts)`: Helper to generate multiple keybindings.
