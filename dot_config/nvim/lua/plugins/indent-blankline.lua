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
		vim.api.nvim_set_hl(0, "IblIndent", {
			fg = "#D8D1BF",
		})

		vim.api.nvim_set_hl(0, "IblScope", {
			fg = "#647D5B",
		})

		require("ibl").setup(opts)
	end,
}
