return {
	"mrjones2014/smart-splits.nvim",
	enabled = true,
	event = "VeryLazy",
	opts = {
		ignored_buftypes = {
			"nofile",
			"quickfix",
			"prompt",
		},
		ignored_filetypes = {
			"NvimTree",
		},
		resize = {
			amount = 3,
			ignored_events = {
				"BufEnter",
				"WinEnter",
			},
		},
		move = {
			at_edge = "stop",
			float = "previous",
			same_row = false,
		},
		swap = {
			move_cursor = false,
		},
		log = {
			level = "info",
		},
	},
}
