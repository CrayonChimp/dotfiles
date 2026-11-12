return {
	"stevearc/conform.nvim",

    event = { "BufWritePre" },

	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({
					async = true,
					lsp_format = "never",
				})
			end,
			desc = "Format buffer",
		},
	},

	opts = {
		format_on_save = {
			timeout_ms = 500,
			lsp_format = "never",
		},

		formatters_by_ft = {
			gdscript = { "gdformat" },
			lua = { "dprint" },
			json = { "dprint" },
			jsonc = { "dprint" },
			sh = { "dprint" },

			python = { "dprint" },
			markdown = { "dprint" },
			yaml = { "dprint" },
		},

		formatters = {
			dprint = {
				args = {
					"fmt",
					"--config",
					vim.fn.expand("~/.config/dprint/dprint.jsonc"),
					"--stdin",
					"$FILENAME",
				},
			},
		},

		notify_on_error = true,
		notify_no_formatters = true,
	},
}
