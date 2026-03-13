local M = {}

local defaults = {
    window = {
        width = 0.8,
        height = 0.8,
        border = "rounded",
    },
    terminal = {
        shell = vim.o.shell,
    },
}

M.options = vim.deepcopy(defaults)

function M.setup(opts)
    M.options = vim.tbl_deep_extend("force", M.options, opts or {})
end

return M
