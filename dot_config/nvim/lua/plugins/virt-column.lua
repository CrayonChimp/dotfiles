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
		vim.api.nvim_set_hl(0, "VirtColumn", {
			fg = "#D8D1BF",
		})

		require("virt-column").setup(opts)
	end,
}
