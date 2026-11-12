return {
	"saghen/blink.cmp",

	version = "1.*",

	opts = {
		keymap = {
			preset = "enter",

			["<M-Space>"] = {
				"show",
				"show_documentation",
				"hide_documentation",
			},

			["<Esc>"] = {
				"hide",
				"fallback",
			},
		},

		sources = {
            default = { "lsp", "path", "snippets", "buffer", "godot_path" },
			min_keyword_length = 2,

			providers = {
				path = {
					should_show_items = function(context)
						local before_cursor = context.line:sub(1, context.cursor[2])
						return not before_cursor:match("[\"']res://[^\"']*$")
					end,

					opts = {
						trailing_slash = true,
						label_trailing_slash = true,
						get_cwd = function(_)
							return vim.fn.getcwd()
						end,
					},
				},
				buffer = {
					should_show_items = function(context)
						local before_cursor = context.line:sub(1, context.cursor[2])
						-- Hide buffer suggestions inside quoted res:// paths.
						return not before_cursor:match("[\"']res://[^\"']*$")
					end,
				},
				godot_path = {
					name = "Godot Path",
					module = "completion.godot_path",
					min_keyword_length = 0,
					opts = {
						max_entries = 10000,
					},
				},
			},
		},

		completion = {
			trigger = {
				show_on_keyword = true,
			},

			menu = {
				auto_show = true,
			},

			documentation = {
				auto_show = true,
				auto_show_delay_ms = 500,
			},
		},

		fuzzy = {
			implementation = "prefer_rust_with_warning",
		},
	},
}
