return {
	"folke/which-key.nvim",

	event = "VeryLazy",

	opts = {
		delay = 250,

		preset = "classic",

		triggers = {
			{ "<leader>", mode = { "n", "v" } },
		},

		spec = {
			{ "<leader>b", group = "Buffers" },
			{ "<leader>e", desc = "File explorer" },
			{ "<leader>f", group = "Find / Format" },
			{ "<leader>g", group = "Git" },
			{ "<leader>h", group = "Git hunks" },
			{ "<leader>o", desc = "Document symbols" },
			{ "<leader>q", desc = "Quit window" },
			{ "<leader>Q", desc = "Quit Neovim" },
			{ "<leader>w", desc = "Save file" },
			{ "<leader>x", group = "Diagnostics" },
		},

		win = {
			border = "rounded",
		},
	},
}
