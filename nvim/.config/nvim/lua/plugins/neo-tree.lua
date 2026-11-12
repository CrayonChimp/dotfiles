local image_extensions = {
	png = true,
	jpg = true,
	jpeg = true,
	gif = true,
	webp = true,
	avif = true,
	svg = true,
}

local function open_or_preview(state)
	local node = state.tree:get_node()

	if not node or node.type == "message" then
		return
	end

	local commands = require("neo-tree.sources.filesystem.commands")
	local preview = require("neo-tree.sources.common.preview")

	if node.type == "directory" then
		preview.hide()
		commands.open(state)
		return
	end

	local path = node.path or node:get_id()
	local extension = vim.fn.fnamemodify(path, ":e"):lower()

	if node.type == "file" and image_extensions[extension] then
		preview.show(state)

		local preview_win

		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			local ok, value = pcall(vim.api.nvim_win_get_var, win, "neo_tree_preview")

			if ok and value == 1 then
				preview_win = win
				break
			end
		end

		if not preview_win then
			vim.notify("Neo-tree preview window not found", vim.log.levels.WARN)
			return
		end

		local preview_buf = vim.api.nvim_win_get_buf(preview_win)

		require("image").hijack_buffer(path, preview_win, preview_buf)
		return
	end

	commands.open(state)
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

		enable_git_status = true,
		enable_diagnostics = true,

		enable_modified_markers = true,
		enable_opened_markers = true,

		window = {
			position = "left",
			width = 30,

			mappings = {
				["P"] = {
					"toggle_preview",
					config = {
						use_float = false,
						use_image_nvim = false,
						use_snacks_image = false,
					},
				},
			},
		},

		filesystem = {
			hijack_netrw_behavior = "open_default",

			window = {
				mappings = {
					["<cr>"] = open_or_preview,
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
			"document_symbols",
		},

		document_symbols = {
			window = {
				position = "right",
				width = 34,
				mappings = {
					["<space>"] = {
						"toggle_node",
						nowait = true,
					},
				},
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
				with_expanders = nil,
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

		local manager = require("neo-tree.sources.manager")
		local events = require("neo-tree.events")
		local renderer = require("neo-tree.ui.renderer")

		manager.subscribe("document_symbols", {
			event = events.AFTER_RENDER,
			handler = function(state)
				if not state or not state.tree then
					return
				end

				local function expand_all(node)
					if not node or not node:has_children() then
						return
					end

					node:expand()

					for _, id in ipairs(node:get_child_ids()) do
						local ok, child = pcall(state.tree.get_node, state.tree, id)

						if ok then
							expand_all(child)
						end
					end
				end

				local ok, root = pcall(state.tree.get_node, state.tree, "0")

				if ok and root then
					expand_all(root)
					renderer.redraw(state)
				end
			end,
		})
	end,
}
