vim.opt_local.foldmethod = "expr"
vim.opt_local.foldlevel = 99

local group = vim.api.nvim_create_augroup("GDScriptView", {
    clear = false,
})

vim.api.nvim_clear_autocmds({
    group = group,
    buffer = 0,
})

-- 离开窗口时保存折叠状态
vim.api.nvim_create_autocmd("BufWinLeave", {
    group = group,
    buffer = 0,
    callback = function()
        vim.cmd.mkview()
    end,
})

-- 进入窗口时恢复折叠状态
vim.api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    buffer = 0,
    callback = function()
        vim.cmd("silent! loadview")
    end,
})
