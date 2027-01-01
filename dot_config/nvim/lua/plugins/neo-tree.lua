local function open_file_in_editor_layout(args)
	if args.open_cmd ~= "edit" or type(args.path) ~= "string" then
		return
	end

	if require("config.file_explorer").open_file_in_editor(args.path) then
		return { handled = true }
	end
end

local sidebar_width = require("config.layout").sidebar_width

local function open_non_text_with_system_app(state)
	local node = state.tree:get_node()
	if not node or node.type ~= "file" then
		return
	end

	local mime = vim.fn.system({
		"file", "--brief", "--mime-type", "--", node.path,
	}):gsub("%s+$", "")

	if vim.v.shell_error ~= 0 then
		return
	end

	local text_mimes = {
		["application/json"] = true,
		["application/xml"] = true,
		["application/javascript"] = true,
		["application/x-shellscript"] = true,
		["application/x-empty"] = true,
		["inode/x-empty"] = true,
	}

	if not mime:match("^text/") and not text_mimes[mime] then
		vim.fn.jobstart({ "xdg-open", node.path }, {
			detach = true,
		})
	end
end

return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	lazy = false,

	dependencies = {
		"nvim-lua/plenary.nvim",
		"MunifTanjim/nui.nvim",
		"nvim-tree/nvim-web-devicons",
	},

	opts = {
		popup_border_style = "single",

		close_if_last_window = false,

		open_files_do_not_replace_types = {
			"terminal",
			"Trouble",
			"qf",
			"edgy",
			"aerial",
		},

		enable_git_status = true,
		enable_diagnostics = true,

		enable_modified_markers = true,
		enable_opened_markers = true,

		window = {
			position = "left",
			width = sidebar_width,

			mappings = {
				["h"] = "toggle_node",
				["Z"] = "expand_all_nodes",
				["<esc>"] = "cancel",
			},
		},

		filesystem = {
			-- 目录参数由 config.file_explorer.open_directory 在 VimEnter 中同步接管。
			hijack_netrw_behavior = "disabled",

			window = {
				mappings = {
					["l"] = open_non_text_with_system_app,
					["<space>"] = "none",
					["<cr>"] = "open",
				},
			},

			follow_current_file = {
				enabled = true,
			},

			filtered_items = {
				visible = false,
				hide_dotfiles = false,
			},
		},

		sources = {
			"filesystem",
			"buffers",
			"git_status",
		},

		event_handlers = {
			{
				event = "file_open_requested",
				handler = open_file_in_editor_layout,
			},
			{
				event = "neo_tree_window_after_open",
				handler = function(args)
					if args.position ~= "float" then
						return
					end
					vim.schedule(function()
						if args.winid and vim.api.nvim_win_is_valid(args.winid) then
							vim.wo[args.winid].winhighlight =
								"Normal:NeoTreeFloatNormal,NormalNC:NeoTreeFloatNormal,SignColumn:NeoTreeFloatNormal,CursorLine:NeoTreeCursorLine,FloatBorder:NeoTreeFloatBorder,StatusLine:NeoTreeStatusLine,StatusLineNC:NeoTreeStatusLineNC,VertSplit:NeoTreeVertSplit,EndOfBuffer:NeoTreeFloatNormal,WinSeparator:NeoTreeWinSeparator"
						end
					end)
				end,
			},
		},

		default_component_configs = {
			indent = {
				indent_size = 2,
				padding = 1,
				with_markers = true,
				indent_marker = "│",
				last_indent_marker = "└",
				highlight = "NeoTreeIndentMarker",
				expander_collapsed = "",
				expander_expanded = "",
				expander_highlight = "NeoTreeExpander",
			},

			icon = {
				folder_closed = "",
				folder_open = "",
				folder_empty = "󰉖",
				folder_empty_open = "󰷏",
				selected = "󰐾",
			},

			modified = {
				symbol = "󰆓",
				highlight = "NeoTreeModified",
			},

			git_status = {
				align = "right",
				symbols = {
					added = "A",
					deleted = "D",
					modified = "M",
					renamed = "R",
					untracked = "U",
					ignored = "",
					unstaged = "",
					staged = "S",
					conflict = "!",
				},
			},

			diagnostics = {
				symbols = {
					error = "",
					warn = "",
					info = "",
					hint = "󰌵",
				},
				highlights = {
					error = "DiagnosticSignError",
					warn = "DiagnosticSignWarn",
					info = "DiagnosticSignInfo",
					hint = "DiagnosticSignHint",
				},
			},
		},
	},

	config = function(_, opts)
		require("neo-tree").setup(opts)
	end,

	init = function()
		require("config.file_explorer").setup_editor_placeholder_guard()

		vim.api.nvim_create_autocmd("CursorMoved", {
			pattern = "neo-tree*",
			callback = function()
				if vim.fn.col(".") ~= 1 then
					vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), 0 })
				end
			end,
		})
	end,
}
