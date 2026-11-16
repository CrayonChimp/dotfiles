return {
	"folke/noice.nvim",

	event = "VeryLazy",

	dependencies = {
		"MunifTanjim/nui.nvim",
		"rcarriga/nvim-notify",
	},

	opts = {
		cmdline = {
			enabled = true,
			view = "cmdline_popup",
		},

		messages = {
			enabled = true,
			view = "notify",
			view_error = "notify",
			view_warn = "notify",
			view_history = "messages",
			view_search = "virtualtext",
		},

		popupmenu = {
			enabled = false,
		},

		notify = {
			enabled = true,
			view = "notify",
		},

		lsp = {
			progress = {
				enabled = true,
				view = "mini",
			},

			hover = {
				enabled = false,
			},

			signature = {
				enabled = false,
			},
		},
	},
}
