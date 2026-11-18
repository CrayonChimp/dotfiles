local M = {}

local api = vim.api

local function find_window(filetype)
	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		if api.nvim_win_is_valid(win) then
			local buf = api.nvim_win_get_buf(win)

			if vim.bo[buf].filetype == filetype then
				return win
			end
		end
	end
end

local function is_source_window(win, tree_win)
	if not win or not api.nvim_win_is_valid(win) or win == tree_win then
		return false
	end

	local config = api.nvim_win_get_config(win)
	if config.relative ~= "" then
		return false
	end

	local buf = api.nvim_win_get_buf(win)

	return vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "neo-tree" and vim.bo[buf].filetype ~= "aerial"
end

local function find_source_window(tree_win)
	local current = api.nvim_get_current_win()

	if is_source_window(current, tree_win) then
		return current
	end

	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		if is_source_window(win, tree_win) then
			return win
		end
	end
end

function M.ensure(tree_win, source_win)
	tree_win = tree_win or find_window("neo-tree")
	source_win = source_win or find_source_window(tree_win)

	if not tree_win or not source_win then
		return false
	end

	local aerial_win = find_window("aerial")

	if aerial_win then
		local tree_pos = api.nvim_win_get_position(tree_win)
		local aerial_pos = api.nvim_win_get_position(aerial_win)

		local correctly_placed = aerial_pos[2] == tree_pos[2] and aerial_pos[1] > tree_pos[1]

		if correctly_placed then
			require("aerial").open_in_win(aerial_win, source_win)
			vim.wo[aerial_win].winfixheight = true
			return true
		end

		api.nvim_win_close(aerial_win, true)
	end

	local target_win

	api.nvim_win_call(tree_win, function()
		vim.cmd("belowright 16split")
		target_win = api.nvim_get_current_win()
	end)

	require("aerial").open_in_win(target_win, source_win)
	vim.wo[target_win].winfixheight = true

	return true
end

function M.open()
	local tree_win = find_window("neo-tree")

	if tree_win then
		M.ensure(tree_win)
		api.nvim_set_current_win(tree_win)
		return
	end

	-- 在打开 Neo-tree 前记录当前编辑窗口
	local source_win = find_source_window(nil)

	-- 清理上次关闭 Tree 后遗留的 Aerial
	local aerial_win = find_window("aerial")

	if aerial_win then
		api.nvim_win_close(aerial_win, true)
	end

	vim.cmd("Neotree filesystem reveal left")

	vim.schedule(function()
		tree_win = find_window("neo-tree")

		if tree_win and source_win and api.nvim_win_is_valid(source_win) then
            print("before ensure:", api.nvim_win_get_width(tree_win))
			M.ensure(tree_win, source_win)
            print("after ensure:", api.nvim_win_get_width(tree_win))
			api.nvim_set_current_win(tree_win)
		end
	end)
end

return M
