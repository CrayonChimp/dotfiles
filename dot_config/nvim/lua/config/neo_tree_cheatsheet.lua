local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local entry_display = require("telescope.pickers.entry_display")
local telescope_state = require("telescope.state")

local category_colors = {
	Navigation = { fg = "#40372D", bg = "#C9B99F" },
	Open = { fg = "#34432C", bg = "#A9BD91" },
	Files = { fg = "#62401F", bg = "#E7B879" },
	Clipboard = { fg = "#493958", bg = "#B6A3C9" },
	Filter = { fg = "#63352D", bg = "#D98F7C" },
	Order = { fg = "#34432C", bg = "#B7C99B" },
	Preview = { fg = "#493958", bg = "#C5B5D6" },
	Custom = { fg = "#63352D", bg = "#D98F7C" },
	Other = { fg = "#40372D", bg = "#D8CCB7" },
}

for category, color in pairs(category_colors) do
	vim.api.nvim_set_hl(0, "NeoTreeCheatsheet" .. category, {
		fg = color.fg,
		bg = color.bg,
		bold = true,
	})
end

-- { keys, description, category, search keywords }
local entries = {
	-- Navigation
	{ "Space", "Expand / collapse current directory", "Navigation", "toggle node expand collapse" },
	{ "Backspace", "Go to parent directory", "Navigation", "navigate up parent" },
	{ ".", "Set current directory as root", "Navigation", "set root directory" },
	{ "<", "Switch to previous source", "Navigation", "previous source" },
	{ ">", "Switch to next source", "Navigation", "next source" },
	{ "[g", "Jump to previous Git-modified file", "Navigation", "previous git modified" },
	{ "]g", "Jump to next Git-modified file", "Navigation", "next git modified" },
	{ "<C-s>", "Quick jump using node labels", "Navigation", "quick jump label" },
	{ "<Tab>", "Select / deselect current node", "Navigation", "select node selection" },
	{ "<C-S-i>", "Invert node selection", "Navigation", "invert selection" },
	{ "<C-;>", "Clear node selection", "Navigation", "clear selection" },

	-- Open and layout
	{ "Enter", "Open file / expand directory", "Open", "open file directory" },
	{ "<2-LeftMouse>", "Open with double-click", "Open", "mouse double click" },
	{ "s", "Open in vertical split", "Open", "open vsplit vertical" },
	{ "S", "Open in horizontal split", "Open", "open split horizontal" },
	{ "t", "Open in a new tab", "Open", "open tab tabnew" },
	{ "w", "Pick a window and open", "Open", "window picker" },

	-- File operations
	{ "a", "Create file (append / to create a directory)", "Files", "add create file directory" },
	{ "A", "Create directory", "Files", "add directory folder" },
	{ "d", "Delete file / directory", "Files", "delete remove" },
	{ "T", "Move to trash", "Files", "trash recycle" },
	{ "u", "Undo trash operation", "Files", "undo trash" },
	{ "U", "Restore from trash", "Files", "restore trash" },
	{ "r", "Rename", "Files", "rename" },
	{ "b", "Rename basename only", "Files", "rename basename" },
	{ "i", "Show file details", "Files", "show file details info" },
	{ "c", "Copy to specified path", "Files", "copy destination" },
	{ "m", "Move to specified path", "Files", "move destination" },

	-- Clipboard
	{ "y", "Copy to Neo-tree clipboard", "Clipboard", "copy clipboard yank" },
	{ "x", "Cut to Neo-tree clipboard", "Clipboard", "cut clipboard" },
	{ "p", "Paste from clipboard", "Clipboard", "paste clipboard" },
	{ "<C-r>", "Clear Neo-tree clipboard", "Clipboard", "clear clipboard" },

	-- Tree state
	{ "C", "Collapse current node", "Navigation", "close node collapse" },
	{ "z", "Collapse all directories", "Navigation", "close all nodes" },
	{ "Z", "Expand all directories (custom mapping)", "Custom", "expand all nodes" },
	{ "R", "Refresh file tree", "Navigation", "refresh rescan" },
	{ "H", "Toggle hidden files", "Navigation", "toggle hidden dotfiles" },
	{ "e", "Toggle automatic window width", "Other", "toggle auto expand width" },

	-- Search and filter
	{ "/", "Fuzzy-search files and directories recursively", "Filter", "fuzzy finder search" },
	{ "D", "Search directories recursively", "Filter", "fuzzy finder directory" },
	{ "#", "Sort by fuzzy match score", "Filter", "fuzzy sorter" },
	{ "f", "Enter a filter and press Enter to apply", "Filter", "filter on submit" },
	{ "<C-x>", "Clear current filter", "Filter", "clear filter" },

	-- Order by
	{ "o", "Show sorting options (Order by)", "Order", "order sort help prefix" },
	{ "oc", "Sort by creation time", "Order", "order created" },
	{ "od", "Sort by diagnostic severity", "Order", "order diagnostics" },
	{ "og", "Sort by Git status", "Order", "order git status" },
	{ "om", "Sort by modification time", "Order", "order modified" },
	{ "on", "Sort by name (default)", "Order", "order name" },
	{ "os", "Sort by file size", "Order", "order size" },
	{ "ot", "Sort by file type", "Order", "order type" },

	-- Preview
	{ "P", "Toggle inline preview (custom configuration)", "Preview", "toggle preview inline" },
	{ "<C-f>", "Scroll preview forward", "Preview", "scroll preview forward" },
	{ "<C-b>", "Scroll preview backward", "Preview", "scroll preview backward" },
	{ "<Esc>", "Close floating windows / hide preview (custom mapping)", "Custom", "close float hide preview" },
	{ "h", "Disabled by custom configuration", "Custom", "disabled" },
	{ "l", "Disabled by custom configuration", "Custom", "disabled" },

	-- Custom
	{ "<leader>o", "Open images with the system default application; do nothing for other files", "Custom", "external open image xdg-open" },

	-- Other
	{ "q", "Close Neo-tree window", "Other", "close window quit" },
	{ "?", "Show built-in Neo-tree keymap help", "Other", "show help mappings" },

	-- Fuzzy finder popup
	{ "Popup: Down / <C-n>", "Move down through results", "Filter", "popup move down" },
	{ "Popup: Up / <C-p>", "Move up through results", "Filter", "popup move up" },
	{ "Popup: <S-Enter>", "Close search and keep filter", "Filter", "popup close keep filter" },
	{ "Popup: <C-Enter>", "Close search and clear filter", "Filter", "popup close clear filter" },
	{ "Popup: Esc", "Close search window", "Filter", "popup close" },
	{ "Popup: j / k", "Move through results in normal mode", "Filter", "popup normal move" },
}

local displayer = entry_display.create({
	separator = "  ",
	items = {
		{ width = 23 },
		{ width = 43 },
		{
			width = function(_, max_columns)
				return math.max(1, max_columns - 23 - 43 - 4)
			end,
			right_justify = true,
		},
	},
})

local fzy = require("telescope.algos.fzy")

local function fzy_rank(query, value)
    if not value or value == "" or not fzy.has_match(query, value) then
        return nil
    end

    local score = fzy.score(query, value)

    if score == fzy.get_score_min() then
        return nil
    end

    if score == fzy.get_score_max() then
        return value == query and 0 or 0.000001
    end

    -- Convert FZY's higher-is-better score to a lower-is-better distance.
    -- The result stays between 0 and 1 for valid non-exact matches.
    return 1 / (1 + score - fzy.get_score_floor())
end

local function make_priority_sorter(data, get_fields)
    local sorter = conf.generic_sorter({})
    local original_scoring_function = sorter.scoring_function

    local cached_query
    local cached_field

    sorter.scoring_function = function(self, prompt, line, entry)
        local query = vim.trim(prompt)

        if query == "" then
            return original_scoring_function(self, prompt, line, entry)
        end

        if query ~= cached_query then
            cached_query = query
            cached_field = nil

            -- Select the first field that has at least one match globally.
            for field_index = 1, 3 do
                for _, item in ipairs(data) do
                    local fields = get_fields(item)
                    if fzy_rank(query, fields[field_index]) ~= nil then
                        cached_field = field_index
                        break
                    end
                end

                if cached_field then
                    break
                end
            end
        end

        if not cached_field then
            return -1
        end

        local fields = get_fields(entry.value)
        local rank = fzy_rank(query, fields[cached_field])

        if rank == nil then
            return -1
        end

        -- Each field has a separate score range:
        -- shortcut: 0..1, description: 2..3, keywords: 4..5.
        return (cached_field - 1) * 2 + rank
    end

    return sorter
end
return function()
	pickers
		.new({}, {
			prompt_title = "Neo-tree Cheatsheet",
			finder = finders.new_table({
				results = entries,
				entry_maker = function(item)
					return {
						value = item,
						ordinal = table.concat(item, " "),
						display = function(entry, picker)
							local category = entry.value[3]
							local status = telescope_state.get_status(picker.prompt_bufnr)

							local result_width = vim.api.nvim_win_get_width(status.layout.results.winid)
								- #status.picker.selection_caret

							local category_width = math.max(1, result_width - 23 - 43 - 4)
							local category_start = category_width - vim.fn.strdisplaywidth(category)
							local category_end = category_start + #category

							return displayer({
								entry.value[1],
								entry.value[2],
								{
									category,
									function()
										return {
											{
												{ category_start, category_end },
												"NeoTreeCheatsheet" .. category,
											},
										}
									end,
								},
							})
						end,
					}
				end,
			}),
			sorter = make_priority_sorter(entries, function(item)
				return { item[1], item[2], item[4] }
			end),
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					actions.close(prompt_bufnr)
				end)
				return true
			end,
		})
		:find()
end
