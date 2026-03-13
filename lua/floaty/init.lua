local M = {}

local config = require("floaty.config")
local terminal = require("floaty.terminal")

function M.setup(opts)
    config.setup(opts)
end

function M.toggle(id)
    terminal.toggle(id)
end

function M.toggle_menu()
    local terminals = terminal.get_terminals()
    local ids = {}
    for id, _ in pairs(terminals) do
        table.insert(ids, tostring(id))
    end
    table.sort(ids)
    table.insert(ids, "New Terminal")

    vim.ui.select(ids, {
        prompt = "Select Floaty Terminal:",
        format_item = function(item)
            if item == "New Terminal" then return item end
            return "Terminal " .. item
        end,
    }, function(choice)
        if choice == "New Terminal" then
            local current_ids = {}
            for id, _ in pairs(terminals) do table.insert(current_ids, id) end
            table.sort(current_ids)
            local next_id = (current_ids[#current_ids] or 0) + 1
            M.toggle(next_id)
        elseif choice then
            M.toggle(tonumber(choice))
        end
    end)
end

function M.setup_mappings(opts)
    local prefix = opts.prefix or "<leader>t"
    local count = opts.count or 5

    for i = 1, count do
        vim.keymap.set("n", prefix .. i, function()
            M.toggle(i)
        end, { desc = string.format("Toggle Floaty Terminal %d", i) })
    end
end

return M
