-- Leaders and editor defaults must be set before plugins are loaded.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("configs.options")
require("configs.mappings")
require("configs.autocmds")
require("configs.lazy")
require("custom.server").setup()
