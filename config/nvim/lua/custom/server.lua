local M = {}

function M.setup()
	if vim.v.servername == "" then
		return
	end
	local directory = require("configs.settings").socket_dir
	vim.fn.mkdir(directory, "p")
	local alias = directory .. "/nvim_" .. vim.uv.os_getpid() .. ".pipe"
	local ok, err = vim.uv.fs_symlink(vim.v.servername, alias)
	if not ok then
		vim.notify("Could not create Neovim socket alias: " .. err, vim.log.levels.WARN)
		return
	end

	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = vim.api.nvim_create_augroup("user-server", { clear = true }),
		desc = "Remove this instance's socket alias",
		once = true,
		callback = function()
			vim.uv.fs_unlink(alias)
		end,
	})
end

return M
