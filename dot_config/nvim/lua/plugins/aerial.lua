local sidebar_width = require("config.layout").sidebar_width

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
			width = sidebar_width,
			-- 默认 max_width 是 { 40, 0.2 }，窄终端下会把宽度压到 20%，
			-- 连带把左侧的 neo-tree 一起缩窄；固定上限保证两栏宽度一致。
			max_width = sidebar_width,
			resize_to_content = false,
		},
	},

	config = function(_, opts)
		local util = require("aerial.util")

		vim.api.nvim_create_autocmd("VimResized", {
			group = vim.api.nvim_create_augroup("AerialFixedHeight", { clear = true }),
			callback = function()
				vim.schedule(function()
					require("config.file_explorer").resize_aerial()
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
