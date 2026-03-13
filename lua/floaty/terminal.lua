local M = {}
local config = require("floaty.config")
local window = require("floaty.window")

local state = {
    terminals = {}, -- Stores { buf = buf_id, win = win_id } indexed by ID
}

function M.toggle(id)
    id = id or 1
    local term = state.terminals[id]

    -- If window exists and is valid, close it
    if term and term.win and vim.api.nvim_win_is_valid(term.win) then
        vim.api.nvim_win_close(term.win, true)
        term.win = nil
        return
    end

    -- If buffer exists, reuse it; otherwise create a new one
    local buf, win
    if term and term.buf and vim.api.nvim_buf_is_valid(term.buf) then
        buf = term.buf
        win = window.open_window(buf)
    else
        buf = vim.api.nvim_create_buf(false, true)
        win = window.open_window(buf)
        vim.fn.termopen(config.options.terminal.shell)
        
        -- Set up minimize mapping within the terminal buffer
        vim.keymap.set("t", "<Esc><Esc>", function()
            M.toggle(id)
        end, { buffer = buf, desc = "Minimize Floaty Terminal" })
    end

    vim.cmd("startinsert")
    state.terminals[id] = { buf = buf, win = win }
end

function M.get_terminals()
    return state.terminals
end

return M
