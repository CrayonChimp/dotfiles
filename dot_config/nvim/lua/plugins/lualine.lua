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
						local path = vim.fn.expand("~/.local/state/kitty/theme-state.json")
						local ok, lines = pcall(vim.fn.readfile, path)
						local theme = "Warm-Light"

						if ok then
							local decoded, state = pcall(
								vim.json.decode,
							table.concat(lines, "\n")
							)
							if decoded then
								theme = state.resolved_theme or state.theme or theme
							end
						end

						local mode = vim.fn.mode()

						if theme == "Nord" then
							local colors = {
								n = "#88C0D0",
								i = "#A3BE8C",
								v = "#B48EAD",
								V = "#B48EAD",
								["\22"] = "#B48EAD",
								r = "#BF616A",
								c = "#EBCB8B",
								s = "#B48EAD",
								S = "#B48EAD",
								t = "#81A1C1",
							}
							return { fg = "#2E3440", bg = colors[mode] or colors.n, gui = "bold" }
						end

						local colors = {
							n = "#A65E3F",
							i = "#315C36",
							v = "#8C6847",
							V = "#8C6847",
							["\22"] = "#8C6847",
							r = "#A33D32",
							c = "#75685A",
							s = "#8C6847",
							S = "#8C6847",
							t = "#52758A",
						}
						return { fg = "#F2EEDE", bg = colors[mode] or colors.n, gui = "bold" }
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
