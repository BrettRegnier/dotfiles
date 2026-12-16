-- Editor-only mappings. Plugin shortcuts live in their plugin specifications.
local map = vim.keymap.set

map("n", "<Space>", "<Nop>", { silent = true })
map("n", ";", ":", { desc = "Enter command mode" })
map("i", "jk", "<Esc>", { desc = "Leave insert mode" })

-- Move without leaving insert mode.
map("i", "<C-h>", "<Left>", { desc = "Move left" })
map("i", "<C-j>", "<Down>", { desc = "Move down" })
map("i", "<C-k>", "<Up>", { desc = "Move up" })
map("i", "<C-l>", "<Right>", { desc = "Move right" })

-- Keep the selection after indenting.
map("x", "<S-Tab>", "<gv", { desc = "Unindent selection" })
map("i", "<S-Tab>", "<C-d>", { desc = "Unindent line" })
map("x", ",", "<gv", { desc = "Unindent selection" })
map("x", ".", ">gv", { desc = "Indent selection" })

map("n", "<A-j>", ":m .+1<CR>==", { silent = true, desc = "Move line down" })
map("n", "<A-k>", ":m .-2<CR>==", { silent = true, desc = "Move line up" })
map("x", "<A-j>", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
map("x", "<A-k>", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })

-- Terminal mode: use :q only after leaving terminal input mode.
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Leave terminal input mode" })
map("t", "jk", "<C-\\><C-n>", { desc = "Leave terminal input mode" })

map("n", "x", function()
	local command = vim.api.nvim_get_current_line():match("^%s*$") and "dd" or "x"
	vim.cmd.normal({ command, bang = true })
end, { desc = "Delete character or empty line" })

map("n", "i", function()
	return vim.api.nvim_get_current_line():match("^%s*$") and "cc" or "i"
end, { expr = true, desc = "Insert with indentation on empty lines" })

map("n", "<leader>vd", vim.diagnostic.open_float, { desc = "Show line diagnostics" })
map("n", "<leader>vl", vim.diagnostic.setloclist, { desc = "List diagnostics" })
map("n", "<leader>vc", function()
	vim.cmd.edit(vim.fn.stdpath("config") .. "/init.lua")
end, { desc = "Edit Neovim configuration" })
