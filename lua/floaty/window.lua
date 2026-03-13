local M = {}

function M.get_float_opts()
    local config = require("floaty.config").options
    local stats = vim.api.nvim_list_uis()[1]
    local width = math.floor(stats.width * config.window.width)
    local height = math.floor(stats.height * config.window.height)
    local col = math.floor((stats.width - width) / 2)
    local row = math.floor((stats.height - height) / 2)

    return {
        relative = "editor",
        width = width,
        height = height,
        col = col,
        row = row,
        style = "minimal",
        border = config.window.border,
    }
end

function M.open_window(buf)
    local opts = M.get_float_opts()
    local win = vim.api.nvim_open_win(buf, true, opts)
    return win
end

return M
