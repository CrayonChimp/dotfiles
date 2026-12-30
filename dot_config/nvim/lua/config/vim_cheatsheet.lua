local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local entry_display = require("telescope.pickers.entry_display")
local telescope_state = require("telescope.state")

-- Mode colors
local mode_colors = {
	Normal = { fg = "#40372D", bg = "#C9B99F" },
	Visual = { fg = "#34432C", bg = "#A9BD91" },
	Insert = { fg = "#62401F", bg = "#E7B879" },
	Command = { fg = "#493958", bg = "#B6A3C9" },
	Replace = { fg = "#63352D", bg = "#D98F7C" },
	Neovim = { fg = "#34432C", bg = "#B7C99B" },
}

for mode, colors in pairs(mode_colors) do
	vim.api.nvim_set_hl(0, "VimCheatsheet" .. mode, {
		fg = colors.fg,
		bg = colors.bg,
		bold = true,
	})
end

-- { shortcut, description, mode, search keywords }
local entries = {
	-- Normal
	{ "h / j / k / l", "Move left / down / up / right", "Normal", "cursor movement" },
	{ "w / W", "Move to next word / WORD", "Normal", "word forward" },
	{ "b / B", "Move to previous word / WORD", "Normal", "word backward" },
	{ "e / E", "Move to end of word / WORD", "Normal", "word end" },
	{ "0", "Move to start of line", "Normal", "line beginning" },
	{ "^", "Move to first non-blank character", "Normal", "line beginning whitespace" },
	{ "$", "Move to end of line", "Normal", "line end" },
	{ "gg", "Go to first line", "Normal", "file top" },
	{ "G", "Go to last line", "Normal", "file bottom" },
	{ "{n}G", "Go to line n", "Normal", "line number" },
	{ "%", "Jump to matching bracket", "Normal", "matching bracket" },
	{ "f{char}", "Find character forward", "Normal", "find character" },
	{ "F{char}", "Find character backward", "Normal", "find character" },
	{ "t{char}", "Move before character forward", "Normal", "till character" },
	{ "T{char}", "Move after character backward", "Normal", "till character" },
	{ "; / ,", "Repeat character search / reverse", "Normal", "find repeat reverse" },
	{ "{ / }", "Previous / next paragraph", "Normal", "paragraph" },
	{ "( / )", "Previous / next sentence", "Normal", "sentence" },

	{ "<C-f> / <C-b>", "Page down / up", "Normal", "page scroll" },
	{ "<C-d> / <C-u>", "Half page down / up", "Normal", "half page scroll" },
	{ "<C-e> / <C-y>", "Scroll screen down / up one line", "Normal", "screen scroll" },
	{ "zz", "Center cursor line on screen", "Normal", "screen center" },
	{ "zt / zb", "Move cursor line to top / bottom", "Normal", "screen top bottom" },
	{ "H / M / L", "Move to top / middle / bottom of screen", "Normal", "screen position" },

	{ "i / a", "Insert before / after cursor", "Normal", "insert append" },
	{ "I / A", "Insert at line start / end", "Normal", "insert line" },
	{ "o / O", "Open line below / above", "Normal", "open line" },
	{ "v", "Start character-wise selection", "Normal", "visual character select" },
	{ "V", "Start line-wise selection", "Normal", "visual line select" },
	{ "<C-v>", "Start block-wise selection", "Normal", "visual block select column" },

	{ "x / X", "Delete character under / before cursor", "Normal", "delete character" },
	{ "dd", "Delete current line", "Normal", "delete line" },
	{ "ndd", "Delete n lines", "Normal", "delete count lines" },
	{ "D / d$", "Delete to end of line", "Normal", "delete line end" },
	{ "dw", "Delete to next word start", "Normal", "delete word" },
	{ "de", "Delete to end of word", "Normal", "delete word end" },
	{ "db", "Delete backward by word", "Normal", "delete word backward" },
	{ "diw", "Delete inner word", "Normal", "delete inner word text object" },
	{ "daw", "Delete a word including surrounding space", "Normal", "delete a word text object" },
	{ "di( / di)", "Delete inside parentheses", "Normal", "delete parentheses" },
	{ 'di"', "Delete inside double quotes", "Normal", "delete quotes" },
	{ "d{n}j", "Delete current line and next n lines", "Normal", "delete count lines down" },

	{ "yy", "Copy current line", "Normal", "yank copy line" },
	{ "nyy", "Copy n lines", "Normal", "yank copy count lines" },
	{ "yw / ye", "Copy to next word start / word end", "Normal", "yank copy word" },
	{ "y$", "Copy to end of line", "Normal", "yank copy line end" },
	{ "yiw", "Copy inner word", "Normal", "yank copy inner word" },
	{ "yaw", "Copy a word including surrounding space", "Normal", "yank copy a word" },
	{ "yi( / yi)", "Copy inside parentheses", "Normal", "yank copy parentheses" },
	{ 'yi"', "Copy inside double quotes", "Normal", "yank copy quotes" },
	{ "y{n}j", "Copy current line and next n lines", "Normal", "yank copy count lines down" },

	{ "p", "Paste after cursor / below line", "Normal", "paste put" },
	{ "P", "Paste before cursor / above line", "Normal", "paste put before" },
	{ "np", "Paste n times", "Normal", "paste count" },

	{ "r{char}", "Replace character", "Normal", "replace character" },
	{ "cc", "Change entire line", "Normal", "change line" },
	{ "C / c$", "Change to end of line", "Normal", "change line end" },
	{ "cw", "Change word to its end", "Normal", "change word" },
	{ "ciw / caw", "Change inner word / a word", "Normal", "change word text object" },
	{ "s", "Flash jump to a search target", "Normal", "Flash jump" },
	{ "S", "Flash Treesitter selection", "Normal", "Flash Treesitter" },
	{ "~", "Toggle character case", "Normal", "case toggle" },
	{ "gU{motion}", "Convert text to uppercase", "Normal", "uppercase case" },
	{ "gu{motion}", "Convert text to lowercase", "Normal", "lowercase case" },

	{ "u", "Undo", "Normal", "undo" },
	{ "<C-r>", "Redo", "Normal", "redo" },
	{ ".", "Repeat last change", "Normal", "repeat change" },
	{ "J", "Join current line with next", "Normal", "join lines" },

	{ ">> / <<", "Indent / unindent current line", "Normal", "indent unindent outdent" },
	{ "==", "Auto-indent current line", "Normal", "auto indent format" },
	{ "=G", "Auto-indent to end of file", "Normal", "auto indent file" },
	{ "n>> / n<<", "Indent / unindent n lines", "Normal", "indent count lines" },

	{ "ma", "Set mark a", "Normal", "mark set" },
	{ "'a", "Jump to line of mark a", "Normal", "mark jump line" },
	{ "`a", "Jump to exact position of mark a", "Normal", "mark jump position" },
	{ "''", "Jump to previous position", "Normal", "mark jump previous" },

	{ "qa", "Record macro in register a", "Normal", "macro record" },
	{ "q", "Stop macro recording", "Normal", "macro stop" },
	{ "@a", "Play macro a", "Normal", "macro replay" },
	{ "n@a", "Play macro a n times", "Normal", "macro repeat count" },
	{ "@@", "Repeat last macro", "Normal", "macro repeat" },

	{ "<C-w>w", "Switch to next window", "Normal", "window switch" },
	{ "<C-w>h/j/k/l", "Move between windows", "Normal", "window navigate" },
	{ "<C-w>c", "Close current window", "Normal", "window close" },
	{ "<C-w>o", "Close other windows", "Normal", "window only" },
	{ "<C-w>=", "Equalize window sizes", "Normal", "window resize equal" },
	{ "<C-w>+ / -", "Increase / decrease window height", "Normal", "window resize height" },
	{ "<C-w>> / <", "Increase / decrease window width", "Normal", "window resize width" },

	{ "gt", "Next tab", "Normal", "tab next" },
	{ "gT", "Previous tab", "Normal", "tab previous" },

	{ "ZZ", "Save and quit", "Normal", "write quit" },
	{ "ZQ", "Quit without saving", "Normal", "quit discard" },
	{ '"+y', "Copy to system clipboard", "Normal", "clipboard copy system" },
	{ '"+p', "Paste from system clipboard", "Normal", "clipboard paste system" },

	-- Visual
	{ "gv", "Reselect previous selection", "Visual", "visual reselect" },
	{ "o", "Move to other end of selection", "Visual", "visual selection endpoint" },
	{ "d / x", "Delete selected text", "Visual", "visual delete" },
	{ "y", "Copy selected text", "Visual", "visual yank copy" },
	{ "c", "Change selected text", "Visual", "visual change" },
	{ ">", "Indent selected lines", "Visual", "visual indent" },
	{ "<", "Unindent selected lines", "Visual", "visual unindent outdent" },
	{ "Vjj>", "Select 3 lines, then indent", "Visual", "select three lines indent" },
	{ "Vjj<", "Select 3 lines, then unindent", "Visual", "select three lines outdent" },
	{ "V{n-1}j>", "Select n lines, then indent", "Visual", "select multiple lines indent" },
	{ "V{n-1}j<", "Select n lines, then unindent", "Visual", "select multiple lines outdent" },
	{ "<C-v> ... I", "Insert text at start of selected block lines", "Visual", "block insert multiple lines" },
	{ "<C-v> ... A", "Append text at end of selected block lines", "Visual", "block append multiple lines" },

	-- Insert
	{ "<C-w>", "Delete previous word", "Insert", "delete word backward" },
	{ "<C-u>", "Delete to start of line", "Insert", "delete line backward" },
	{ "Esc", "Return to Normal mode", "Insert", "exit insert" },

	-- Command
	{ ":{n}", "Go to line n", "Command", "line number" },
	{ ":%s/old/new/g", "Replace throughout file", "Command", "search substitute replace global" },
	{ ":%s/old/new/gc", "Replace throughout file with confirmation", "Command", "search substitute confirm" },
	{ ":split", "Create horizontal split", "Command", "window split horizontal" },
	{ ":vsplit", "Create vertical split", "Command", "window split vertical" },
	{ ":e file", "Open file", "Command", "buffer edit open file" },
	{ ":bn / :bp", "Next / previous buffer", "Command", "buffer next previous" },
	{ ":bd", "Delete current buffer", "Command", "buffer delete" },
	{ ":ls", "List buffers", "Command", "buffer list" },
	{ ":tabnew", "Create new tab", "Command", "tab new create" },
	{ ":tabnext", "Next tab", "Command", "tab next" },
	{ ":tabprev", "Previous tab", "Command", "tab previous" },
	{ ":tabclose", "Close current tab", "Command", "tab close" },
	{ ":w", "Save file", "Command", "write save" },
	{ ":wa", "Save all files", "Command", "write save all" },
	{ ":q", "Quit window", "Command", "quit window" },
	{ ":q!", "Quit without saving", "Command", "quit force discard" },

	-- Replace
	{ "R", "Enter Replace mode", "Replace", "replace mode" },

	-- Neovim
	{ "za", "Toggle fold under cursor", "Neovim", "fold toggle open close" },
	{ "zA", "Recursively toggle fold under cursor", "Neovim", "fold recursive toggle" },
	{ "zo", "Open fold under cursor", "Neovim", "fold open" },
	{ "zO", "Recursively open folds", "Neovim", "fold open recursive all" },
	{ "zc", "Close fold under cursor", "Neovim", "fold close" },
	{ "zC", "Recursively close folds", "Neovim", "fold close recursive all" },
	{ "zR", "Open all folds", "Neovim", "fold open all restore" },
	{ "zM", "Close all folds", "Neovim", "fold close all minimize" },
	{ "zr", "Reduce fold level", "Neovim", "fold reduce level" },
	{ "zm", "Increase fold level", "Neovim", "fold increase level" },
	{ "zi", "Toggle folding", "Neovim", "fold enable disable toggle" },
	{ "zv", "Open folds to reveal cursor line", "Neovim", "fold reveal cursor" },
	{ "zf{motion}", "Create fold over motion", "Neovim", "fold create motion" },
	{ "zd", "Delete fold under cursor", "Neovim", "fold delete" },
	{ "zD", "Delete folds recursively", "Neovim", "fold delete recursive" },
	{ "zE", "Delete all folds in window", "Neovim", "fold delete all" },
	{ "[z", "Move to start of current open fold", "Neovim", "fold start jump" },
	{ "]z", "Move to end of current open fold", "Neovim", "fold end jump" },
}

local mode_order = {
	Normal = 1,
	Visual = 2,
	Insert = 3,
	Command = 4,
	Replace = 5,
	Neovim = 6,
}

-- Stable sort: preserve original order within each mode.
for index, item in ipairs(entries) do
	item.order = index
end

table.sort(entries, function(a, b)
	if mode_order[a[3]] ~= mode_order[b[3]] then
		return mode_order[a[3]] < mode_order[b[3]]
	end
	return a.order < b.order
end)

local items = {}

for _, item in ipairs(entries) do
	table.insert(items, {
		keys = item[1],
		description = item[2],
		mode = item[3],
		search = item[4],
	})
end

local function get_mode_highlight(mode)
	return "VimCheatsheet" .. mode
end

local displayer = entry_display.create({
	separator = "  ",
	items = {
		{ width = 22 },
		{ width = 43 },
		{
			width = function(_, max_columns)
				return math.max(1, max_columns - 22 - 43 - 4)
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
			prompt_title = "Vim Cheatsheet",
			finder = finders.new_table({
				results = items,
				entry_maker = function(item)
					return {
						value = item,
						ordinal = table.concat({
							item.keys,
							item.description,
							item.mode,
							item.search,
						}, " "),
						display = function(entry, picker)
							local mode = entry.value.mode
							local status = telescope_state.get_status(picker.prompt_bufnr)

							local result_width = vim.api.nvim_win_get_width(status.layout.results.winid)
								- #status.picker.selection_caret

							local mode_width = math.max(1, result_width - 22 - 43 - 4)
							local mode_start = mode_width - vim.fn.strdisplaywidth(mode)
							local mode_end = mode_start + #mode

							return displayer({
								entry.value.keys,
								entry.value.description,
								{
									mode,
									function()
										return {
											{
												{ mode_start, mode_end },
												get_mode_highlight(mode),
											},
										}
									end,
								},
							})
						end,
					}
				end,
			}),
			sorter = make_priority_sorter(items, function(item)
				return { item.keys, item.description, item.search }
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
