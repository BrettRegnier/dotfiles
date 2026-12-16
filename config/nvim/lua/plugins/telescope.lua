local function builtin(name)
	return function()
		require("telescope.builtin")[name]()
	end
end

local function find_files()
	require("custom.projects").find_files()
end

return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"nvim-telescope/telescope-ui-select.nvim",
		"nvim-telescope/telescope-file-browser.nvim",
		{
			"nvim-telescope/telescope-fzf-native.nvim",
			build = "make",
			cond = function()
				return vim.fn.executable("make") == 1
			end,
		},
	},
	keys = {
		{ "<C-p>", find_files, desc = "Find files" },
		{ "fp", find_files, desc = "Find files" },
		{ "fu", builtin("lsp_document_symbols"), desc = "Find document symbols" },
		{ "<leader>ff", find_files, desc = "Find files" },
		{ "<leader>fw", builtin("live_grep"), desc = "Search text" },
		{ "<leader>fc", builtin("grep_string"), desc = "Search word under cursor" },
		{ "<leader>fh", builtin("help_tags"), desc = "Find help" },
		{ "<leader>fo", builtin("oldfiles"), desc = "Find recent files" },
		{ "<leader>bb", builtin("buffers"), desc = "Find open buffers" },
		{ "<leader>fk", builtin("keymaps"), desc = "Find keymaps" },
		{
			"<leader>fb",
			"<cmd>Telescope file_browser<CR>",
			desc = "Browse folders (Ctrl-c to enter)",
		},
	},
	config = function()
		local telescope = require("telescope")
		local select_directory = require("custom.projects").select_directory
		telescope.setup({
			defaults = {
				prompt_prefix = "   ",
				selection_caret = " ",
				entry_prefix = " ",
				sorting_strategy = "ascending",
				layout_config = {
					horizontal = { prompt_position = "top", preview_width = 0.55 },
					width = 0.87,
					height = 0.80,
				},
				mappings = {
					i = { ["<C-j>"] = "move_selection_next", ["<C-k>"] = "move_selection_previous" },
				},
				file_ignore_patterns = {
					"%.git/",
					"%.cache/",
					"%.o$",
					"%.a$",
					"%.out$",
					"%.class$",
					"%.pdf$",
					"%.mkv$",
					"%.mp4$",
					"%.zip$",
				},
			},
			pickers = { find_files = { hidden = true } },
			extensions = {
				["ui-select"] = require("telescope.themes").get_dropdown(),
				file_browser = {
					-- NvimTree owns directory buffers; this browser is opened explicitly.
					hijack_netrw = false,
					hidden = true,
					mappings = {
						i = { ["<C-c>"] = select_directory },
						n = { ["<C-c>"] = select_directory },
					},
				},
			},
		})
		telescope.load_extension("file_browser")
		telescope.load_extension("ui-select")
		pcall(telescope.load_extension, "fzf") -- Optional native accelerator.
	end,
}
