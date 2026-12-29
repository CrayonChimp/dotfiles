return {
	"lewis6991/gitsigns.nvim",

	event = { "BufReadPre", "BufNewFile" },

	opts = {
		signs = {
			add = { text = "+" },
			change = { text = "~" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "≋" },
			untracked = { text = "┆" },
		},

		current_line_blame = false,
	},

	config = function(_, opts)
		require("gitsigns").setup(opts)

		local function set_git_highlights()
			local palette = require("config.colors").get_palette()

			vim.api.nvim_set_hl(0, "GitSignsAdd", {
				fg = palette.git_added,
			})
			vim.api.nvim_set_hl(0, "GitSignsChange", {
				fg = palette.git_modified,
			})
			vim.api.nvim_set_hl(0, "GitSignsDelete", {
				fg = palette.git_deleted,
			})
			vim.api.nvim_set_hl(0, "GitSignsTopdelete", {
				fg = palette.git_deleted,
			})
			vim.api.nvim_set_hl(0, "GitSignsChangedelete", {
				fg = palette.accent,
			})
			vim.api.nvim_set_hl(0, "GitSignsUntracked", {
				fg = palette.git_untracked,
			})
		end

		local group = vim.api.nvim_create_augroup("GitsignsCustomHighlights", { clear = true })

		vim.api.nvim_create_autocmd("ColorScheme", {
			group = group,
			callback = set_git_highlights,
		})

		vim.api.nvim_create_autocmd("User", {
			group = group,
			pattern = "KittyThemeReload",
			callback = set_git_highlights,
		})

		set_git_highlights()
	end,

	keys = {
		{
			"]c",
			function()
				require("gitsigns").next_hunk()
			end,
			desc = "Next Git change",
		},
		{
			"[c",
			function()
				require("gitsigns").prev_hunk()
			end,
			desc = "Previous Git change",
		},
		{
			"<leader>hp",
			function()
				require("gitsigns").preview_hunk()
			end,
			desc = "Preview Git change",
		},
		{
			"<leader>hb",
			function()
				require("gitsigns").blame_line()
			end,
			desc = "Git blame",
		},
		{
			"<leader>hd",
			function()
				require("gitsigns").diffthis()
			end,
			desc = "Git diff",
		},
	},
}
