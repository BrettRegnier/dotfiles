local M = {
	{
		"famiu/bufdelete.nvim",
		event = "VeryLazy",
	},
	{
		"akinsho/bufferline.nvim",
		event = "VeryLazy",
		dependencies = { "nvim-tree/nvim-web-devicons", "famiu/bufdelete.nvim" },
		keys = {
			{ "<Tab>", "<cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
			{ "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
			{ "<leader>x", "<cmd>Bdelete<CR>", desc = "Close buffer" },
		},
		config = function()
			require("bufferline").setup({
				options = {
					close_command = require("bufdelete").bufdelete,
					mode = "buffers",
					themeable = true,
					numbers = "none",
					separator_style = "none",
					always_show_bufferline = true,
					show_buffer_close_icons = false,
					show_close_icon = false,
					color_icons = true,
					offsets = {
						{
							filetype = "NvimTree",
							text_align = "left",
							separator = true,
						},
					},
					custom_filter = function(buff_number)
						return vim.bo[buff_number].filetype ~= "NvimTree"
					end,
				},
			})
			require("custom.theme").highlights()
		end,
	},
}
return M
