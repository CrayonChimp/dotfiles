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
			-- Lua / Python
			lua = { "dprint" },
			python = { "dprint" },

			-- JavaScript / TypeScript
			javascript = { "dprint" },
			javascriptreact = { "dprint" },
			typescript = { "dprint" },
			typescriptreact = { "dprint" },

			-- Web
			html = { "dprint" },
			css = { "dprint" },
			scss = { "dprint" },
			less = { "dprint" },
			vue = { "dprint" },
			svelte = { "dprint" },
			graphql = { "dprint" },

			-- Data / Documents
			json = { "dprint" },
			jsonc = { "dprint" },
			markdown = { "dprint" },
			yaml = { "dprint" },

			-- Shell
			sh = { "dprint" },
			bash = { "dprint" },
			zsh = { "dprint" },

			-- Game development
			gdscript = { "gdformat" },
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
