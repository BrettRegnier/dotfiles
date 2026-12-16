return {
	"neovim/nvim-lspconfig",
	event = { "BufReadPre", "BufNewFile" },
	dependencies = {
		{ "williamboman/mason.nvim", opts = {} },
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		{ "j-hui/fidget.nvim", opts = {} },
		{ "folke/lazydev.nvim", ft = "lua", opts = {} },
		"hrsh7th/cmp-nvim-lsp",
	},
	config = function()
		vim.diagnostic.config({
			virtual_text = { source = "if_many", prefix = "●", spacing = 2 },
			underline = true,
			update_in_insert = false,
			severity_sort = true,
			float = { border = "rounded" },
			signs = {
				text = {
					[vim.diagnostic.severity.ERROR] = " ",
					[vim.diagnostic.severity.WARN] = " ",
					[vim.diagnostic.severity.HINT] = "󰠠 ",
					[vim.diagnostic.severity.INFO] = " ",
				},
			},
		})

		local attach_group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true })
		local highlight_group = vim.api.nvim_create_augroup("user-lsp-highlight", { clear = true })
		vim.api.nvim_create_autocmd("LspAttach", {
			group = attach_group,
			callback = function(event)
				local function map(keys, action, description)
					vim.keymap.set(
						"n",
						keys,
						action,
						{ buffer = event.buf, desc = "LSP: " .. description }
					)
				end
				local function picker(name)
					return function()
						require("telescope.builtin")[name]()
					end
				end

				map("gd", picker("lsp_definitions"), "Go to definition")
				map("gr", picker("lsp_references"), "Find references")
				map("gI", picker("lsp_implementations"), "Go to implementation")
				map("gD", vim.lsp.buf.declaration, "Go to declaration")
				map("<leader>D", picker("lsp_type_definitions"), "Go to type definition")
				map("<leader>ds", picker("lsp_document_symbols"), "Document symbols")
				map("<leader>ws", picker("lsp_dynamic_workspace_symbols"), "Workspace symbols")
				map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
				map("<leader>ca", vim.lsp.buf.code_action, "Code action")
				map("K", function()
					vim.lsp.buf.hover({ border = "rounded" })
				end, "Hover documentation")

				local client = vim.lsp.get_client_by_id(event.data.client_id)
				if client and client:supports_method("textDocument/documentHighlight") then
					-- A buffer can have several clients; install these callbacks only once.
					vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = event.buf })
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						group = highlight_group,
						buffer = event.buf,
						callback = vim.lsp.buf.document_highlight,
					})
					vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "InsertEnter" }, {
						group = highlight_group,
						buffer = event.buf,
						callback = vim.lsp.buf.clear_references,
					})
				end
			end,
		})
		vim.api.nvim_create_autocmd("LspDetach", {
			group = attach_group,
			callback = function(event)
				vim.lsp.buf.clear_references()
				vim.api.nvim_clear_autocmds({ group = highlight_group, buffer = event.buf })
			end,
		})

		-- Configure every server before Mason enables it (Neovim's native API).
		vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
		local servers = require("configs.servers")
		for name, options in pairs(servers) do
			vim.lsp.config(name, options)
		end
		require("mason-lspconfig").setup({
			ensure_installed = vim.tbl_keys(servers),
			automatic_enable = vim.tbl_keys(servers),
		})
		require("mason-tool-installer").setup({
			ensure_installed = require("configs.settings").tools,
		})
	end,
}
