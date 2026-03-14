local M = {}
local config = require("floaty.config")
local window = require("floaty.window")

local uv = vim.loop or vim.uv

local state = {
    terminals = {}, -- Stores { buf = buf_id, win = win_id, name = name, job_id = job_id } indexed by ID
    last_id = nil,   -- Tracks the last toggled terminal ID
    monitors = {},   -- Tracks active uv timers for background monitoring
}

local function stop_monitor(id)
    if state.monitors[id] then
        state.monitors[id]:stop()
        if not state.monitors[id]:is_closing() then
            state.monitors[id]:close()
        end
        state.monitors[id] = nil
    end
end

local function start_monitor(id)
    local term = state.terminals[id]
    if not term or not term.job_id or state.monitors[id] then return end

    local pid = vim.fn.jobpid(term.job_id)
    if not pid or pid <= 0 then return end

    local timer = uv.new_timer()
    state.monitors[id] = timer
    local was_running = false

    timer:start(1000, 2000, vim.schedule_wrap(function()
        -- Stop if terminal is visible again or deleted
        if not state.terminals[id] or (term.win and vim.api.nvim_win_is_valid(term.win)) then
            stop_monitor(id)
            return
        end

        -- Check for child processes (Linux/macOS specific approach)
        -- We check if our shell PID has any children
        local cmd = string.format("pgrep -P %d", pid)
        local handle = io.popen(cmd)
        local result = handle:read("*a")
        handle:close()

        local is_running = result ~= ""

        if was_running and not is_running then
            local pcall_ok, fidget = pcall(require, "fidget")
            if pcall_ok then
                fidget.notify(string.format("%s: Command finished", term.name))
            end
            stop_monitor(id)
        end

        was_running = is_running
    end))
end

function M.toggle(id)
    id = id or 1
    state.last_id = id
    local term = state.terminals[id]
    local name = term and term.name or string.format("Terminal %d", id)

    -- If window exists and is valid, close it
    if term and term.win and vim.api.nvim_win_is_valid(term.win) then
        vim.api.nvim_win_close(term.win, true)
        term.win = nil
        -- Start monitoring when hidden
        start_monitor(id)
        return
    end

    -- If window is being opened, stop any background monitoring
    stop_monitor(id)

    -- If buffer exists, reuse it; otherwise create a new one
    local buf, win, job_id
    if term and term.buf and vim.api.nvim_buf_is_valid(term.buf) then
        buf = term.buf
        win = window.open_window(buf, name)
        job_id = term.job_id
    else
        buf = vim.api.nvim_create_buf(false, true)
        win = window.open_window(buf, name)
        job_id = vim.fn.termopen(config.options.terminal.shell, {
            on_exit = function(_, exit_code)
                local current_term = state.terminals[id]
                local term_name = current_term and current_term.name or "Terminal"
                local is_hidden = not (current_term and current_term.win and vim.api.nvim_win_is_valid(current_term.win))

                -- Notify if fidget is available and terminal is hidden
                if is_hidden then
                    local pcall_ok, fidget = pcall(require, "fidget")
                    if pcall_ok then
                        fidget.notify(string.format("%s: Task finished (exit %d)", term_name, exit_code))
                    end
                end

                stop_monitor(id)
                state.terminals[id] = nil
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
    state.terminals[id] = { buf = buf, win = win, name = name, job_id = job_id }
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

function M.get_active_count()
    local count = 0
    for _ in pairs(state.terminals) do
        count = count + 1
    end
    return count
end

function M.get_last_id()
    return state.last_id
end

return M
