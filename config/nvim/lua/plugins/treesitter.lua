return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	build = ":TSUpdate",
	lazy = false,
	dependencies = {
		{
			"nvim-treesitter/nvim-treesitter-textobjects",
			branch = "main",
			opts = { select = { lookahead = true } },
		},
	},
	config = function()
		local treesitter = require("nvim-treesitter")
		treesitter.setup({})
		treesitter.install(require("configs.settings").parsers)

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
			callback = function(event)
				local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
				if not lang or not pcall(vim.treesitter.start, event.buf, lang) then
					return -- A newly requested parser may still be downloading.
				end
				vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end,
		})

		local textobjects = {
			af = "@function.outer",
			["if"] = "@function.inner",
			ac = "@class.outer",
			ic = "@class.inner",
		}
		for keys, capture in pairs(textobjects) do
			vim.keymap.set({ "x", "o" }, keys, function()
				require("nvim-treesitter-textobjects.select").select_textobject(
					capture,
					"textobjects"
				)
			end, { desc = "Select " .. capture })
		end
	end,
}
