local M = {
	"goolord/alpha-nvim",
	event = "VimEnter",
	cmd = "Alpha",
	keys = { { "<leader>dd", "<cmd>Alpha<CR>", desc = "Open dashboard" } },
	dependencies = { "nvim-telescope/telescope.nvim" },
	config = function()
		local alpha = require("alpha")
		local dashboard = require("alpha.themes.dashboard")
		local function action_button(key, label, action)
			local button = dashboard.button(key, label)
			button.on_press = action
			button.opts.keymap =
				{ "n", key, action, { noremap = true, silent = true, nowait = true } }
			return button
		end
		dashboard.section.header.val = {
			"       ██╗       ",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"████████████████╗",
			"╚══════██╔══════╝",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"       ██║       ",
			"       ╚═╝       ",
			" Christ is Lord  ",
		}

		-- Increase width by adjusting padding
		dashboard.opts.layout = {
			{ type = "padding", val = 2 },
			dashboard.section.header,
			{ type = "padding", val = 2 },
			dashboard.section.buttons,
			dashboard.section.footer,
		}

		-- Set a custom width for buttons
		dashboard.section.buttons.opts = {
			spacing = 1,
		}

		dashboard.section.buttons.val = {
			dashboard.button(
				"p",
				"    Open folder",
				"<cmd>lua require('telescope').extensions.file_browser.file_browser({ cwd = vim.fn.expand('~') })<CR>"
			),
			action_button("c", "    Config", function()
				local directory = vim.fn.stdpath("config")
				vim.api.nvim_set_current_dir(directory)
				vim.cmd.edit(directory .. "/init.lua")
			end),
		}

		local projects = require("custom.projects")
		for idx, path in ipairs(projects.recent()) do
			table.insert(
				dashboard.section.buttons.val,
				action_button(
					tostring(idx),
					"    [" .. idx .. "] " .. vim.fn.fnamemodify(path, ":~"),
					function()
						projects.change_directory(path)
					end
				)
			)
		end

		for _, button in ipairs(dashboard.section.buttons.val) do
			button.opts.width = 130
		end

		local function center_text(text, width)
			local totalPadding = math.max(0, width - vim.fn.strdisplaywidth(text))
			local leftPadding = math.floor(totalPadding / 2)
			local rightPadding = totalPadding - leftPadding
			return string.rep(" ", leftPadding) .. text .. string.rep(" ", rightPadding)
		end

		local time = os.date("%H:%M")
		local date = os.date("%a %d %b")
		local v = vim.version()
		local version = " v" .. v.major .. "." .. v.minor .. "." .. v.patch
		dashboard.section.footer.val = {
			"",
			"Do nothing from selfish ambition or conceit, but in humility count others more significant than yourselves",
			center_text("-Philippians 2:3", 100),
			" ",
			center_text(date, 100),
			center_text(time, 100),
			center_text(version, 100),
		}

		alpha.setup(dashboard.opts)
	end,
}

return M
