return {
	"zaldih/themery.nvim",
	lazy = false,
	dependencies = { "RRethy/base16-nvim" },
	keys = {
		{ "<leader>tt", "<cmd>Themery<CR>", desc = "Choose theme" },
		{
			"<leader>td",
			function()
				require("custom.theme").apply("dark")
			end,
			desc = "Use dark theme",
		},
		{
			"<leader>tl",
			function()
				require("custom.theme").apply("light")
			end,
			desc = "Use light theme",
		},
	},
	config = function()
		local theme = require("configs.settings").theme
		require("themery").setup({
			themes = { theme.dark, theme.light },
		})
		require("custom.theme").setup()
	end,
}
