return {
	"nvim-lualine/lualine.nvim",

	event = "VeryLazy",

	opts = {
		options = {
			icons_enabled = false,
			theme = {
				normal = {
					a = { fg = "#EBE5D2", bg = "#A65E3F", gui = "bold" },
					b = { fg = "#40372D", bg = "#D9D1BE" },
					c = { fg = "#65594C", bg = "#EBE5D2" },
				},
				insert = {
					a = { fg = "#EBE5D2", bg = "#315C36", gui = "bold" },
				},
				visual = {
					a = { fg = "#EBE5D2", bg = "#8C6847", gui = "bold" },
				},
				replace = {
					a = { fg = "#EBE5D2", bg = "#A33D32", gui = "bold" },
				},
				command = {
					a = { fg = "#EBE5D2", bg = "#75685A", gui = "bold" },
				},
				inactive = {
					a = { fg = "#9A8E7D", bg = "#E4DDC9" },
					b = { fg = "#9A8E7D", bg = "#E4DDC9" },
					c = { fg = "#9A8E7D", bg = "#EBE5D2" },
				},
			},

			component_separators = "",
			section_separators = "",
			globalstatus = true,
			disabled_filetypes = {
				statusline = { "neo-tree" },
			},
		},

		sections = {
			lualine_a = { "mode" },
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
