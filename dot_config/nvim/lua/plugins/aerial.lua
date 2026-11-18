return {
	"stevearc/aerial.nvim",
	lazy = false,

	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},

	opts = {
		attach_mode = "global",
		filter_kind = false,

		layout = {
			width = 25,
			resize_to_content = false,
		},
	},

	config = function(_, opts)
		local util = require("aerial.util")

		vim.api.nvim_create_autocmd("VimResized", {
			group = vim.api.nvim_create_augroup("AerialFixedHeight", { clear = true }),
			callback = function()
				vim.schedule(function()
					for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
						local buf = vim.api.nvim_win_get_buf(win)

						if vim.bo[buf].filetype == "aerial" then
							pcall(vim.api.nvim_win_set_height, win, 16)
						end
					end
				end)
			end,
		})

		if not util._custom_empty_state then
			local original = util.render_centered_text

			util.render_centered_text = function(bufnr, lines)
				if type(lines) == "table" and lines[1] == "No symbols" then
					lines = {
						" /\\_/\\",
						"( o.o )",
						" >|_|<",
						"",
						"nothing to outline",
					}
				end

				return original(bufnr, lines)
			end

			util._custom_empty_state = true
		end

		require("aerial").setup(opts)
	end,
}
