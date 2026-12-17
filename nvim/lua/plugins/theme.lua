return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		priority = 1000,
		build = ":CatppuccinCompile",
		opts = {
			background = { light = "latte", dark = "macchiato" },
			transparent_background = true,
			float = { transparent = true, solid = true },
			term_colors = true,
			custom_highlights = function(C)
				local O = require("catppuccin").options
				return {
					["@module"] = { fg = C.lavender, style = O.styles.miscs or { "italic" } },
					["@type.builtin"] = { fg = C.yellow, style = O.styles.properties or { "italic" } },
				}
			end,
			lsp_styles = {
				underlines = {
					errors = { "undercurl" },
					hints = { "undercurl" },
					warnings = { "undercurl" },
					information = { "undercurl" },
				},
			},
			integrations = { noice = true },
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin-nvim")
		end,
	},
}
