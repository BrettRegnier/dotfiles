-- Keys are nvim-lspconfig server names. Each entry is installed and enabled.
-- Add a server here; add its parser/formatters in configs/settings.lua.
return {
	lua_ls = {
		settings = { Lua = { completion = { callSnippet = "Replace" } } },
	},
	rust_analyzer = {},
	clangd = {
		cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--completion-style=detailed",
			"--header-insertion=iwyu",
			"--function-arg-placeholders=true",
			-- Embedded compilers allowed to report target-specific system headers.
			"--query-driver=/usr/bin/arm-none-eabi-*,/opt/*/bin/*-gcc,/opt/*/bin/*-g++,"
				.. vim.fn.expand("~")
				.. "/.espressif/tools/xtensa-esp-elf/*/xtensa-esp-elf/bin/xtensa-esp32s3-elf-*,"
				.. vim.fn.expand("~")
				.. "/.espressif/tools/xtensa-esp-elf/*/bin/xtensa-esp32-elf-*",
		},
	},
}
