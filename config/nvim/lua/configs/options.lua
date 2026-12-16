local settings = require("configs.settings")
local opt = vim.opt

-- Appearance
opt.number = true
opt.relativenumber = false
opt.termguicolors = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.fillchars = { eob = " " }
opt.numberwidth = 4
opt.ruler = false
opt.wrap = false
opt.breakindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false

-- Indentation (override per language in after/ftplugin/<filetype>.lua)
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

-- Editing and navigation
opt.mouse = "a"
opt.updatetime = 250 -- CursorHold delay, in milliseconds
opt.timeoutlen = 300 -- Time to complete a mapped key sequence
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.clipboard = "unnamedplus"

if settings.osc52_clipboard then
	vim.g.clipboard = "osc52"
end
opt.guifont = settings.gui.font
vim.g.neovide_remember_window_size = true
vim.g.neovide_scale_factor = settings.gui.scale

-- Allow trusted project-local .nvim.lua files (:help trust).
opt.exrc = true
opt.secure = true
