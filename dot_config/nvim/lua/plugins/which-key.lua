return {
	"folke/which-key.nvim",

	event = "VeryLazy",

	opts = {
		delay = 500,

		preset = "classic",

		triggers = {
			{ "<leader>", mode = { "n", "v" } },
		},

		spec = {
			{ "<leader>b", desc = "Buffers" },
			{ "<leader>c", group = "Code" },
			{ "<leader>d", group = "Diagnostics" },
			{ "<leader>e", desc = "File explorer" },
			{ "<leader>f", group = "Find / Format" },
			{ "<leader>g", group = "Git" },
			{ "<leader>h", group = "Git hunks" },
			{ "<leader>o", desc = "Document symbols" },
			{ "<leader>q", desc = "Quit window" },
			{ "<leader>Q", desc = "Quit Neovim" },
			{ "<leader>r", group = "Rename" },
			{ "<leader>w", desc = "Save file" },
		},

		win = {
			border = "rounded",
		},
	},
}
