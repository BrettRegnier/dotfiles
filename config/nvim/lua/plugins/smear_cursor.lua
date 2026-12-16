return {
	"sphamba/smear-cursor.nvim",
	event = "VeryLazy",
	keys = {
		{ "<leader>vs", "<cmd>SmearCursorToggle<CR>", desc = "Toggle cursor smear" },
	},
	opts = {
		-- Animate editing movement, not window changes, mouse events, or prompts.
		smear_between_buffers = false,
		smear_to_cmd = false,
		smear_on_mouse = false,
		scroll_buffer_space = true,
		smear_insert_mode = false,
		filetypes_disabled = { "alpha", "NvimTree", "TelescopePrompt", "fidget" },
		stiffness = 0.8,
		trailing_stiffness = 0.6,
		damping = 0.95,
		distance_stop_animating = 0.5,
	},
}
