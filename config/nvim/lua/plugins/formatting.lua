-- ~/.config/nvim/lua/plugins/formatting.lua

return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>fm",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = { "n", "x" },
			desc = "Format buffer or selection",
		},
		{
			"<leader>vf",
			function()
				vim.g.disable_autoformat = not vim.g.disable_autoformat
				vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
			end,
			desc = "Toggle format on save",
		},
	},
	opts = {
		notify_on_error = true,
		format_on_save = function(bufnr)
			if
				not require("configs.settings").format_on_save
				or vim.g.disable_autoformat
				or vim.b[bufnr].disable_autoformat
			then
				return
			end
			local disable_filetypes = { c = true, cpp = true }
			return {
				timeout_ms = 1000,
				lsp_format = disable_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback",
				quiet = true,
			}
		end,
		formatters_by_ft = require("configs.settings").formatters,
	},
}
