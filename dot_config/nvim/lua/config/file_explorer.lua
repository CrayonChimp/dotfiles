local M = {}

local api = vim.api

local SIDEBAR_WIDTH = require("config.layout").sidebar_width

local function find_window(filetype)
	for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
		if api.nvim_win_is_valid(win) then
			local config = api.nvim_win_get_config(win)
			local buf = api.nvim_win_get_buf(win)

			if config.relative == "" and vim.bo[buf].filetype == filetype then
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

	return (vim.bo[buf].buftype == "" or vim.b[buf].welcome_page == true)
		and vim.bo[buf].filetype ~= "neo-tree"
		and vim.bo[buf].filetype ~= "aerial"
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

function M.resize_aerial()
	local aerial_win = find_window("aerial")

	if not aerial_win then
		return
	end

	vim.wo[aerial_win].winfixwidth = true
	pcall(api.nvim_win_set_width, aerial_win, SIDEBAR_WIDTH)
end

function M.ensure(tree_win, source_win)
	tree_win = tree_win or find_window("neo-tree")
	source_win = source_win or find_source_window(tree_win)

	if not source_win then
		return false
	end

	if tree_win then
		vim.wo[tree_win].winfixwidth = true
	end

	local aerial_win = find_window("aerial")

	if aerial_win then
		local source_pos = api.nvim_win_get_position(source_win)
		local aerial_pos = api.nvim_win_get_position(aerial_win)

		if aerial_pos[2] > source_pos[2] then
			require("aerial").open_in_win(aerial_win, source_win)
			vim.wo[aerial_win].winfixwidth = true
			api.nvim_win_set_width(aerial_win, SIDEBAR_WIDTH)
			return true
		end

		api.nvim_win_close(aerial_win, true)
	end

	local target_win

	api.nvim_win_call(source_win, function()
		vim.cmd(("rightbelow %dvsplit"):format(SIDEBAR_WIDTH))
		target_win = api.nvim_get_current_win()
	end)

	require("aerial").open_in_win(target_win, source_win)
	vim.wo[target_win].winfixwidth = true
	api.nvim_win_set_width(target_win, SIDEBAR_WIDTH)

	return true
end

local function create_placeholder_buffer()
	local buf = api.nvim_create_buf(false, false)

	vim.bo[buf].buflisted = false
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false

	return buf
end

-- 确保 Neo-tree 和 Aerial 之间始终有一个编辑窗口。
-- 没有普通编辑窗口时，创建空占位 buffer 并用浮动 Dashboard 覆盖。
function M.ensure_editor_placeholder()
	local tree_win = find_window("neo-tree")
	local aerial_win = find_window("aerial")

	if not tree_win then
		return false
	end

	if find_source_window(tree_win) then
		return false
	end

	local editor_win

	api.nvim_win_call(tree_win, function()
		vim.cmd("rightbelow vsplit")
		editor_win = api.nvim_get_current_win()
	end)

	api.nvim_win_set_buf(editor_win, create_placeholder_buffer())

	vim.wo[tree_win].winfixwidth = true
	vim.wo[editor_win].winfixwidth = false

	pcall(api.nvim_win_set_width, tree_win, SIDEBAR_WIDTH)

	if aerial_win then
		require("aerial").open_in_win(aerial_win, editor_win)
		vim.wo[aerial_win].winfixwidth = true
		pcall(api.nvim_win_set_width, aerial_win, SIDEBAR_WIDTH)
	end

	api.nvim_set_current_win(editor_win)
	require("config.welcome").show_in_window(editor_win)

	return true
end

-- Neo-tree 打开文件时，明确使用中间编辑窗口。
function M.open_file_in_editor(path)
	local tree_win = find_window("neo-tree")

	if not tree_win then
		return false
	end

	local editor_win = find_source_window(tree_win)

	if not editor_win then
		M.ensure_editor_placeholder()
		editor_win = find_source_window(tree_win)
	end

	if not editor_win then
		return false
	end

	local bufnr = vim.fn.bufadd(path)
	vim.fn.bufload(bufnr)
	vim.bo[bufnr].buflisted = true

	api.nvim_win_set_buf(editor_win, bufnr)
	api.nvim_set_current_win(editor_win)

	return true
end

-- 编辑窗口关闭后，如果两侧栏仍然存在，就自动恢复 Dashboard 占位。
function M.setup_editor_placeholder_guard()
	local group = api.nvim_create_augroup("EditorPlaceholderGuard", {
		clear = true,
	})

	api.nvim_create_autocmd({ "WinResized", "VimResized" }, {
		group = group,
		callback = function()
			vim.schedule(function()
				for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
					require("config.welcome").refresh_window(win)
				end
			end)
		end,
	})

	api.nvim_create_autocmd("WinClosed", {
		group = group,
		callback = function()
			local tabpage = api.nvim_get_current_tabpage()

			vim.schedule(function()
				if api.nvim_tabpage_is_valid(tabpage) then
					local win = api.nvim_tabpage_get_win(tabpage)
					if api.nvim_win_is_valid(win) then
						api.nvim_win_call(win, M.ensure_editor_placeholder)
					end
				end
			end)
		end,
	})
end

function M.toggle_aerial()
	local aerial_win = find_window("aerial")

	if aerial_win then
		api.nvim_win_close(aerial_win, true)
		return true
	end

	return M.ensure()
end

-- 供启动阶段（VimEnter）同步打开目录参数，避免先闪出 Neovim 的目录 buffer。
function M.open_directory(arg)
	local dir = vim.fn.fnamemodify(arg, ":p")

	if dir ~= "/" then
		dir = dir:gsub("/$", "")
	end

	local existing_tree = find_window("neo-tree")
	local edit_win = (existing_tree and find_source_window(existing_tree)) or api.nvim_get_current_win()
	local directory_buf = nil

	if edit_win and api.nvim_win_is_valid(edit_win) then
		local buf = api.nvim_win_get_buf(edit_win)

		if vim.bo[buf].filetype == "directory" then
			directory_buf = buf
		end
	end

	require("neo-tree.command").execute({
		action = "show",
		source = "filesystem",
		position = "left",
		dir = dir,
		reveal = true,
	})

	local tree_win = find_window("neo-tree")

	if not tree_win then
		return nil
	end

	-- 用空 buffer 替换初始的目录 buffer，避免它被绘制一帧
	if directory_buf and api.nvim_win_is_valid(edit_win) then
		local replacement = create_placeholder_buffer()

		api.nvim_win_set_buf(edit_win, replacement)
		pcall(api.nvim_buf_delete, directory_buf, { force = true })
	end

	vim.wo[tree_win].winfixwidth = true
	api.nvim_set_current_win(tree_win)

	return edit_win
end

function M.open()
	local tree_win = find_window("neo-tree")

	if not tree_win then
		vim.cmd("Neotree filesystem reveal left")
		tree_win = find_window("neo-tree")
	end

	if tree_win then
		vim.wo[tree_win].winfixwidth = true
		api.nvim_set_current_win(tree_win)
	end
end


function M.set_tree_width(width)
	width = tonumber(width)

	if not width or width % 1 ~= 0 or width < 15 then
		vim.notify("Neo-tree width must be an integer >= 15", vim.log.levels.WARN)
		return false
	end

	local tree_win = find_window("neo-tree")
	if not tree_win then
		vim.notify("Neo-tree is not open", vim.log.levels.WARN)
		return false
	end

	api.nvim_win_set_width(tree_win, math.floor(width))
	vim.wo[tree_win].winfixwidth = true
	return true
end

return M
