return {
	"christoomey/vim-tmux-navigator",
	init = function()
		vim.g.tmux_navigator_no_mappings = 1
	end,
	keys = {
		{ "<C-h>", "<cmd>TmuxNavigateLeft<CR>", desc = "Focus left pane" },
		{ "<C-j>", "<cmd>TmuxNavigateDown<CR>", desc = "Focus lower pane" },
		{ "<C-k>", "<cmd>TmuxNavigateUp<CR>", desc = "Focus upper pane" },
		{ "<C-l>", "<cmd>TmuxNavigateRight<CR>", desc = "Focus right pane" },
		{ "fh", "<cmd>TmuxNavigateLeft<CR>", desc = "Focus left pane" },
		{ "fj", "<cmd>TmuxNavigateDown<CR>", desc = "Focus lower pane" },
		{ "fk", "<cmd>TmuxNavigateUp<CR>", desc = "Focus upper pane" },
		{ "fl", "<cmd>TmuxNavigateRight<CR>", desc = "Focus right pane" },
	},
}
