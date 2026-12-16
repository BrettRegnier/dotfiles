local group = vim.api.nvim_create_augroup("user-autocmds", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
	group = group,
	desc = "Continue block comments, but not single-line comments",
	callback = function(event)
		-- Filetype plugins set 'comments'; apply our preference after they finish.
		vim.schedule(function()
			if not vim.api.nvim_buf_is_valid(event.buf) then
				return
			end
			local comments = vim.api.nvim_get_option_value("comments", { buf = event.buf })
			local leaders = vim.split(comments, ",", { plain = true })
			for index, entry in ipairs(leaders) do
				local flags, leader = entry:match("^([^:]*):(.*)$")
				-- s/m/e mark the start, middle, and end of a block comment.
				-- f recognizes a single-line leader without repeating it on new lines.
				if flags and not flags:find("[smef]") then
					leaders[index] = flags .. "f:" .. leader
				end
			end
			vim.api.nvim_set_option_value(
				"comments",
				table.concat(leaders, ","),
				{ buf = event.buf }
			)
		end)
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	desc = "Briefly highlight copied text",
	callback = function()
		vim.hl.on_yank({ timeout = 150 })
	end,
})
