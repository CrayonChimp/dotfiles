return {
	"nvim-lualine/lualine.nvim",

	event = "VeryLazy",

	opts = {
		options = {
			icons_enabled = false,
			theme = require("config.lualine_theme"),

			component_separators = "",
			section_separators = "",
			globalstatus = true,
			disabled_filetypes = {
				statusline = { "neo-tree" },
			},
		},

		sections = {
			lualine_a = {
				{
					"mode",
					color = function()
						local palette = require("config.colors").get_palette()
						local colors = {
							n = palette.mode_normal,
							i = palette.mode_insert,
							v = palette.mode_visual,
							V = palette.mode_visual,
							["\22"] = palette.mode_visual,
							R = palette.mode_replace,
							Rc = palette.mode_replace,
							Rx = palette.mode_replace,
							Rv = palette.mode_replace,
							Rvc = palette.mode_replace,
							Rvx = palette.mode_replace,
							r = palette.mode_command,
							rm = palette.mode_command,
							["r?"] = palette.mode_command,
							c = palette.mode_command,
							s = palette.mode_visual,
							S = palette.mode_visual,
							t = palette.info,
							["!"] = palette.info,
						}
						local mode = vim.fn.mode()

						return {
							fg = palette.bg,
							bg = colors[mode] or colors.n,
							gui = "bold",
						}
					end,
				},
			},
			lualine_b = { "branch" },
			lualine_c = {
				{
					"filename",
					path = 0,
					file_status = true,
				},
			},
			lualine_x = {
				{
					"diagnostics",
					symbols = {
						error = "E ",
						warn = "W ",
						info = "I ",
						hint = "H ",
					},
				},
				"filetype",
			},
			lualine_y = { "progress" },
			lualine_z = { "location" },
		},
	},
}
