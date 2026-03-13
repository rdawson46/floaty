local M = {}
local config = require("floaty.config")
local window = require("floaty.window")

local state = {
    terminals = {}, -- Stores { buf = buf_id, win = win_id, name = name } indexed by ID
    last_id = nil,   -- Tracks the last toggled terminal ID
}

function M.toggle(id)
    id = id or 1
    state.last_id = id
    local term = state.terminals[id]
    local name = term and term.name or string.format("Terminal %d", id)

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
        win = window.open_window(buf, name)
    else
        buf = vim.api.nvim_create_buf(false, true)
        win = window.open_window(buf, name)
        vim.fn.termopen(config.options.terminal.shell, {
            on_exit = function()
                -- Clean up state
                state.terminals[id] = nil
                -- Delete the buffer if it still exists
                if vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
            end,
        })

        -- Set up minimize mapping within the terminal buffer
        vim.keymap.set("t", "<Esc><Esc>", function()
            M.toggle(id)
        end, { buffer = buf, desc = "Minimize Floaty Terminal" })
    end

    vim.cmd("startinsert")
    state.terminals[id] = { buf = buf, win = win, name = name }
end

function M.rename(id, new_name)
    local term = state.terminals[id]
    if not term then return end

    term.name = new_name

    -- If terminal is currently open, update the window config
    if term.win and vim.api.nvim_win_is_valid(term.win) then
        local opts = window.get_float_opts(new_name)
        vim.api.nvim_win_set_config(term.win, opts)
    end
end

function M.get_terminals()
    return state.terminals
end

function M.get_last_id()
    return state.last_id
end

return M
