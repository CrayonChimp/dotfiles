return {
	"lukas-reineke/virt-column.nvim",

	event = { "BufReadPost", "BufNewFile" },

	opts = {
		virtcolumn = "80,100",
		char = {
			"┊",
			"│",
		},
		highlight = "VirtColumn",
	},

	config = function(_, opts)
		local function set_virt_column_highlight()
			local palette = require("config.colors").get_palette()

			vim.api.nvim_set_hl(0, "VirtColumn", {
				fg = palette.indent_line,
			})
		end

		local group = vim.api.nvim_create_augroup("VirtColumnCustomHighlights", { clear = true })

		vim.api.nvim_create_autocmd("ColorScheme", {
			group = group,
			callback = set_virt_column_highlight,
		})

		vim.api.nvim_create_autocmd("User", {
			group = group,
			pattern = "KittyThemeReload",
			callback = set_virt_column_highlight,
		})

		set_virt_column_highlight()
		require("virt-column").setup(opts)
	end,
}
