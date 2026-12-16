-- Synchronize with the desktop theme and reapply UI/C++ highlights consistently.
local M = {}
local settings = require("configs.settings").theme
local color = require("custom.colour-utils")

local function read_mode()
	local file = io.open(settings.state_file, "r")
	if not file then
		return "dark"
	end
	local mode = file:read("*l")
	file:close()
	return mode == "light" and "light" or "dark"
end

function M.highlights()
	local background = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
	if background then
		vim.api.nvim_set_hl(0, "WinSeparator", { fg = color.lighten(background, 0.20) })
		local sidebar = color.darken(background, 0.15)
		vim.api.nvim_set_hl(0, "NvimTreeNormal", { bg = sidebar })
		vim.api.nvim_set_hl(0, "NvimTreeNormalNC", { bg = sidebar })
		vim.api.nvim_set_hl(0, "BufferLineFill", { bg = color.lighten(background, 0.09) })
	end
	local mode = vim.g.colors_name == settings.light and "light" or "dark"
	require("custom.cpp-theme").apply(mode)
end

function M.apply(mode)
	mode = mode or read_mode()
	local scheme = settings[mode]
	if not scheme then
		error("Unknown theme mode: " .. tostring(mode))
	end
	vim.o.background = mode
	if vim.g.colors_name ~= scheme then
		vim.cmd.colorscheme(scheme)
	end
	M.highlights()
end

function M.setup()
	local group = vim.api.nvim_create_augroup("user-theme", { clear = true })
	vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.highlights })
	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "GlobalNotify", -- Used by the desktop's existing toggle script.
		callback = function()
			M.apply()
		end,
	})
	-- Only resync on focus if the external state actually changed, so a manual
	-- theme choice remains selected until the next desktop theme toggle.
	local last_mode = read_mode()
	vim.api.nvim_create_autocmd("FocusGained", {
		group = group,
		callback = function()
			local mode = read_mode()
			if mode ~= last_mode then
				M.apply(mode)
				last_mode = mode
			end
		end,
	})
	M.apply(last_mode)
end

return M
