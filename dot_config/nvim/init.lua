vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.options")
require("config.keymaps")
require("config.lazy")
require("config.colors")

-- Kitty theme sync server
local theme_runtime = vim.env.XDG_RUNTIME_DIR
    or ("/run/user/" .. vim.fn.getuid())

vim.fn.mkdir(theme_runtime, "p")

local theme_socket = theme_runtime
    .. "/kitty-nvim-" .. vim.fn.getpid() .. ".sock"

pcall(vim.uv.fs_unlink, theme_socket)

local server_ok, server_err = pcall(vim.fn.serverstart, theme_socket)
if not server_ok then
    vim.notify("Kitty 主题同步 socket 启动失败: " .. tostring(server_err), vim.log.levels.WARN)
end

vim.api.nvim_create_user_command("KittyThemeReload", function()
    require("config.colors").reload()
end, { desc = "Reload Kitty synchronized colors" })

vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
        pcall(vim.fn.serverstop, theme_socket)
        pcall(vim.uv.fs_unlink, theme_socket)
    end,
})
require("config.diagnostics")
require("config.startup")

vim.lsp.enable("gdscript")
