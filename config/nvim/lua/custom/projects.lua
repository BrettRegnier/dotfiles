-- Shared recent-folder storage for Telescope and the dashboard.
-- Keep the existing filename so previously saved folders remain available.
local M = {}
local settings = require("configs.settings")
local history_file = vim.fn.stdpath("data") .. "/folders.txt"

function M.recent()
	if vim.fn.filereadable(history_file) == 0 then
		return {}
	end
	local folders, seen = {}, {}
	for _, path in ipairs(vim.fn.readfile(history_file)) do
		if vim.fn.isdirectory(path) == 1 and not seen[path] then
			folders[#folders + 1] = path
			seen[path] = true
			if #folders >= settings.recent_folders_limit then
				break
			end
		end
	end
	return folders
end

function M.change_directory(path)
	path = vim.fn.fnamemodify(vim.fn.expand(path), ":p"):gsub("/+$", "")
	if path == "" then
		path = "/"
	end
	if vim.fn.isdirectory(path) == 0 then
		vim.notify("Folder does not exist: " .. path, vim.log.levels.WARN)
		return
	end

	-- Structured commands handle spaces and special characters in paths.
	vim.api.nvim_set_current_dir(path)
	local folders = { path }
	for _, previous in ipairs(M.recent()) do
		if previous ~= path and #folders < settings.recent_folders_limit then
			folders[#folders + 1] = previous
		end
	end
	vim.fn.mkdir(vim.fn.fnamemodify(history_file, ":h"), "p")
	vim.fn.writefile(folders, history_file)
end

function M.select_directory(prompt_bufnr)
	local entry = require("telescope.actions.state").get_selected_entry()
	if not entry then
		return
	end
	local path = entry.path or entry.value
	if vim.fn.isdirectory(path) == 0 then
		path = vim.fn.fnamemodify(path, ":h")
	end
	require("telescope.actions").close(prompt_bufnr)
	M.change_directory(path)
end

function M.find_files()
	local roots = { vim.fn.getcwd() }
	for _, path in ipairs(settings.search_dirs) do
		roots[#roots + 1] = vim.fn.expand(path)
	end
	-- Compatibility with existing project-local configs using this global.
	local extra = vim.g.extra_search_dir
	if type(extra) == "string" and extra ~= "" then
		for _, path in ipairs(vim.split(extra, "%s+", { trimempty = true })) do
			roots[#roots + 1] = vim.fn.expand(path)
		end
	end
	require("telescope.builtin").find_files({ search_dirs = roots })
end

return M
