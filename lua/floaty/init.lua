local M = {}

local config = require("floaty.config")
local terminal = require("floaty.terminal")

function M.setup(opts)
    opts = opts or {}
    config.setup(opts)
end

function M.toggle(id)
    -- If id is nil, try to get the last used ID, otherwise default to 1
    if not id or type(id) ~= "number" then
        id = terminal.get_last_id() or 1
    end
    terminal.toggle(id)
end

function M.toggle_menu()
    local terminals = terminal.get_terminals()
    local ids = {}
    for id, _ in pairs(terminals) do
        table.insert(ids, id)
    end
    table.sort(ids)

    local options = {}
    for _, id in ipairs(ids) do
        table.insert(options, { id = id, name = terminals[id].name })
    end
    table.insert(options, { id = -1, name = "New Terminal" })

    vim.ui.select(options, {
        prompt = "Select Floaty Terminal:",
        format_item = function(item)
            return item.name
        end,
    }, function(choice)
        if not choice then return end
        if choice.id == -1 then
            local next_id = (ids[#ids] or 0) + 1
            M.toggle(next_id)
        else
            -- Prompt for action: Toggle or Rename
            vim.ui.select({ "Open/Toggle", "Rename" }, {
                prompt = string.format("Action for '%s':", choice.name),
            }, function(action)
                if action == "Open/Toggle" then
                    M.toggle(choice.id)
                elseif action == "Rename" then
                    M.rename(choice.id)
                end
            end)
        end
    end)
end

function M.rename(id)
    local terminals = terminal.get_terminals()
    -- Use provided ID, or fall back to last_id, or default to 1
    id = id or terminal.get_last_id() or 1

    local term = terminals[id]
    if not term then
        print("No terminal active to rename")
        return
    end

    vim.ui.input({ prompt = "Rename terminal to: ", default = term.name }, function(input)
        if input and input ~= "" then
            terminal.rename(id, input)
        end
    end)
end

function M.setup_mappings(opts)
    opts = opts or {}
    local prefix = opts.prefix or "<leader>t"
    local count = opts.count or 5

    for i = 1, count do
        local lhs = prefix .. i
        vim.keymap.set("n", lhs, function()
            M.toggle(i)
        end, { desc = string.format("Toggle Floaty Terminal %d", i) })
    end
end

return M
