-- Autosave, off at startup. Toggle per session with <leader>uv.
return {
	"okuuva/auto-save.nvim",
	event = { "InsertLeave", "TextChanged" },
	opts = {
		enabled = false,
		debounce_delay = 500,
	},
	keys = {
		{ "<leader>uv", "<cmd>ASToggle<cr>", desc = "Toggle autosave" },
	},
}
