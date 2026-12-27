return {
	"catppuccin/nvim",
	enabled = true,
	name = "catppuccin",
	priority = 1000,
	lazy = false,
	opts = {
		flavour = "mocha",
		background = {
			light = "latte",
			dark = "mocha",
		},
		transparent_background = true,
		float = {
			transparent = true,
			solid = false,
		},
		show_end_of_buffer = false,
		term_colors = false,
		dim_inactive = {
			enabled = false,
			shade = "dark",
			percentage = 0.15,
		},
		no_italic = false,
		no_bold = false,
		no_underline = false,
		styles = {
			comments = {
				"italic",
			},
			conditionals = {
				"italic",
			},
			loops = {},
			functions = {},
			keywords = {},
			strings = {},
			variables = {},
			numbers = {},
			booleans = {},
			properties = {},
			types = {},
			operators = {},
			-- miscs = {},
		},
		lsp_styles = {
			virtual_text = {
				errors = {
					"italic",
				},
				hints = {
					"italic",
				},
				warnings = {
					"italic",
				},
				information = {
					"italic",
				},
				ok = {
					"italic",
				},
			},
			underlines = {
				errors = {
					"underline",
				},
				hints = {
					"underline",
				},
				warnings = {
					"underline",
				},
				information = {
					"underline",
				},
				ok = {
					"underline",
				},
			},
			inlay_hints = {
				background = true,
			},
		},
		color_overrides = {},
		custom_highlights = function()
			return {
				LineNr = {
					fg = "#D1D1D1",
					bold = true,
				},
			}
		end,
		auto_integrations = false,
		integrations = {
			alpha = true,
			blink_cmp = {
				style = "bordered",
			},
			dadbod_ui = true,
			dap = true,
			dap_ui = true,
			fidget = true,
			fzf = true,
			gitsigns = true,
			indent_blankline = {
				enabled = true,
				scope_color = "",
				colored_indent_levels = true,
			},
			lsp_trouble = true,
			markview = true,
			mason = true,
			mini = {
				enabled = true,
				indentscope_color = "",
			},
			neotest = true,
			noice = true,
			notify = true,
			octo = true,
			rainbow_delimiters = true,
			render_markdown = true,
			telescope = {
				enabled = true,
			},
			which_key = true,
		},
	},
}
