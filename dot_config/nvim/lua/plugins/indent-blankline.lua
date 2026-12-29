return {
	"lukas-reineke/indent-blankline.nvim",

	main = "ibl",

	event = { "BufReadPost", "BufNewFile" },

	opts = {
		indent = {
			char = "│",
			highlight = "IblIndent",
		},

		scope = {
			enabled = true,
			char = "│",
			highlight = "IblScope",
		},

		exclude = {
			filetypes = {
				"help",
				"neo-tree",
				"lazy",
				"mason",
				"Trouble",
			},
		},
	},

	config = function(_, opts)
		local function set_ibl_highlights()
			local palette = require("config.colors").get_palette()

			vim.api.nvim_set_hl(0, "IblIndent", {
				fg = palette.indent_line,
			})

			vim.api.nvim_set_hl(0, "IblScope", {
				fg = palette.indent_scope,
			})
		end

		local group = vim.api.nvim_create_augroup("IblCustomHighlights", { clear = true })

		vim.api.nvim_create_autocmd("ColorScheme", {
			group = group,
			callback = set_ibl_highlights,
		})

		vim.api.nvim_create_autocmd("User", {
			group = group,
			pattern = "KittyThemeReload",
			callback = set_ibl_highlights,
		})

		set_ibl_highlights()
		require("ibl").setup(opts)
	end,
}
