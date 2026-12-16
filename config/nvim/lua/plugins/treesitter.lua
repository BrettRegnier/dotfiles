-- ~/.config/nvim/lua/plugins/treesitter.lua

return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	lazy = false,
	dependencies = {
		"nvim-treesitter/nvim-treesitter-textobjects",
	},
	config = function()
		local languages = {
			"lua", "vim", "vimdoc", "python", "javascript", "typescript", "json",
			"html", "css", "bash", "markdown", "markdown_inline", "c", "cpp", "rust",
		}
		-- Current nvim-treesitter installs parsers but Neovim enables highlighting.
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("treesitter-highlighting", { clear = true }),
			callback = function(event)
				local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
				if lang and #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".so", true) > 0 then
					vim.treesitter.start(event.buf, lang)
				end
			end,
		})

		require("nvim-treesitter").setup({
			ensure_installed = languages,
			ignore_install = {},
			sync_install = true,
			modules = {},
			auto_install = true,
			highlight = {
				enable = true,
				additional_vim_regex_highlighting = false,
			},
			indent = { enable = true },
			incremental_selection = {
				enable = true,
				keymaps = {
					init_selection = "<C-space>",
					node_incremental = "<C-space>",
					scope_incremental = false,
					node_decremental = "<bs>",
				},
			},
			textobjects = {
				select = {
					enable = true,
					lookahead = true,
					keymaps = {
						["af"] = "@function.outer",
						["if"] = "@function.inner",
						["ac"] = "@class.outer",
						["ic"] = "@class.inner",
					},
				},
			},
		})
		require("nvim-treesitter").install(languages)
	end,
}
