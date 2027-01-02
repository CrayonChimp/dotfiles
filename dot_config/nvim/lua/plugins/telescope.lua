return {
	"nvim-telescope/telescope.nvim",
	tag = "v0.2.1",

	dependencies = {
		"nvim-lua/plenary.nvim",
	},

	cmd = "Telescope",

	keys = {
		{
			"<leader>ff",
			"<cmd>Telescope find_files<cr>",
			desc = "Find files",
		},
		{
			"<leader>fg",
			"<cmd>Telescope live_grep<cr>",
			desc = "Search in files",
		},
		{
			"<leader>fb",
			"<cmd>Telescope buffers<cr>",
			desc = "Find buffers",
		},
		{
			"<leader>fh",
			"<cmd>Telescope help_tags<cr>",
			desc = "Search help",
		},
		{
			"<leader>fr",
			"<cmd>Telescope resume<cr>",
			desc = "Resume last search",
		},
		{
			"<leader>fa",
			"<cmd>Telescope aerial<cr>",
			desc = "Aerial Symbols",
		},
		{
			"<leader>fs",
			"<cmd>Telescope current_buffer_fuzzy_find<cr>",
			desc = "Search Current Buffer",
		},
	},

	opts = {
		defaults = {
			sorting_strategy = "ascending",
			layout_strategy = "horizontal",

			layout_config = {
				horizontal = {
					prompt_position = "top",
					preview_width = 0.55,
				},
				width = 0.87,
				height = 0.80,
			},
			mappings = {
				i = {
					["<F1>"] = function(prompt_bufnr)
						require("telescope.actions").close(prompt_bufnr)
						require("telescope.builtin").keymaps()
					end,

					["<F2>"] = function(prompt_bufnr)
						require("telescope.actions").close(prompt_bufnr)
						require("config.vim_cheatsheet")()
					end,

					["<F3>"] = function(prompt_bufnr)
						require("telescope.actions").close(prompt_bufnr)
						require("config.neo_tree_cheatsheet")()
					end,
				},
			},
		},
	},
}
