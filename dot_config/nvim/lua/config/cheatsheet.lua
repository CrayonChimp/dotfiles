local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local entry_display = require("telescope.pickers.entry_display")
local utils = require("telescope.utils")
local fzy = require("telescope.algos.fzy")

local M = {}

local function display_width(text)
	return vim.fn.strdisplaywidth(text)
end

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

local function make_priority_sorter(get_fields)
	local sorter = conf.generic_sorter({})
	local original_scoring_function = sorter.scoring_function

	sorter.scoring_function = function(self, prompt, line, entry)
		local query = vim.trim(prompt)

		if query == "" then
			return original_scoring_function(self, prompt, line, entry)
		end

		local fields = get_fields(entry.value)
		local best_score = nil

		for field_index, field in ipairs(fields) do
			local rank = fzy_rank(query, field)

			if rank ~= nil then
				-- Each field has a separate score range:
				-- shortcut: 0..1, description: 2..3, category: 4..5, keywords: 6..7.
				local score = (field_index - 1) * 2 + rank

				if best_score == nil or score < best_score then
					best_score = score
				end
			end
		end

		return best_score or -1
	end

	return sorter
end

-- Match the left-hand-side column width used by Telescope's built-in keymaps picker.
local function keymaps_lhs_width()
	local max_len = 0
	local seen = {}

	for _, mode in ipairs({ "n", "i", "c", "x" }) do
		for _, keymaps in ipairs({
			vim.api.nvim_get_keymap(mode),
			vim.api.nvim_buf_get_keymap(0, mode),
		}) do
			for _, keymap in pairs(keymaps) do
				local id = keymap.buffer .. keymap.mode .. keymap.lhs
				if not seen[id] then
					seen[id] = true
					local lhs = utils.display_termcodes(keymap.lhs)
					max_len = math.max(max_len, display_width(lhs))
				end
			end
		end
	end

	return max_len
end

function M.open(opts)
	local items = opts.items
	local max_key_width = 0

	for _, item in ipairs(items) do
		max_key_width = math.max(max_key_width, display_width(opts.key(item)))
	end

	local lhs_width = math.max(max_key_width, keymaps_lhs_width()) + 1

	local displayer = entry_display.create({
		separator = "▏",
		items = {
			{ width = 3 },
			{ width = lhs_width },
			{ width = 2 },
			{ remaining = true },
		},
	})

	local sorter = make_priority_sorter(opts.fields)

	pickers
		.new({}, {
			prompt_title = opts.prompt_title,
			finder = finders.new_table({
				results = items,
				entry_maker = function(item)
					return {
						value = item,
						ordinal = opts.ordinal(item),
						display = function(entry)
							return displayer(opts.display(entry.value))
						end,
					}
				end,
			}),
			sorter = sorter,
			attach_mappings = function(prompt_bufnr)
				actions.select_default:replace(function()
					actions.close(prompt_bufnr)
				end)

				return true
			end,
		})
		:find()
end

return M
