-- Start here for personal preferences. Plugin behavior lives in lua/plugins/.
return {
	theme = {
		dark = "base16-ashes",
		light = "base16-catppuccin-latte",
		state_file = vim.fn.expand("~/.local/state/theme"),
	},
	gui = {
		font = "JetBrainsMono Nerd Font:h9",
		scale = 0.7,
	},
	-- Keep OSC 52 clipboard support for remote terminals. Set to false to let
	-- Neovim choose a local clipboard provider (wl-copy, xclip, etc.).
	osc52_clipboard = true,
	format_on_save = true,
	formatters = {
		lua = { "stylua" },
		c = { "clang-format" },
		cpp = { "clang-format" },
		python = { "isort", "black" },
	},
	-- Mason package names for tools other than language servers.
	tools = { "stylua", "clang-format", "black", "isort" },
	parsers = {
		"lua",
		"vim",
		"vimdoc",
		"python",
		"javascript",
		"typescript",
		"json",
		"html",
		"css",
		"bash",
		"markdown",
		"markdown_inline",
		"c",
		"cpp",
		"rust",
	},
	-- Extra roots for the file picker; paths containing spaces are supported.
	search_dirs = {},
	recent_folders_limit = 9,
	-- Socket aliases used by the desktop's remote-control/theme scripts.
	socket_dir = vim.fn.stdpath("cache") .. "/sockets",
}
