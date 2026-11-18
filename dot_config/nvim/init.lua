vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.opt.rtp:append(vim.fn.stdpath("data") .. "/site")

require("config.options")
require("config.keymaps")
require("config.lazy")
require("config.colors")
require("config.diagnostics")
require("config.startup")

vim.lsp.enable("gdscript")
