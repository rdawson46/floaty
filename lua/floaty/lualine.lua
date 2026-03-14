local M = {}

-- Lualine component for active floaty terminals
function M.active_terminals()
    local terminal = require("floaty.terminal")
    local count = terminal.get_active_count()

    if count == 0 then
        return ""
    end

    return " " .. count
end

return M
