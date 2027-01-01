local M = {}

local namespace = vim.api.nvim_create_namespace("Dashboard")

local function parse_line(line)
	local chars = {}
	local runs = {}
	local fg = nil
	local byte_col = 0
	local i = 1

	while i <= #line do
		if line:byte(i) == 27 and line:sub(i + 1, i + 1) == "[" then
			local finish = line:find("m", i + 2, true)

			if finish then
				local sequence = line:sub(i + 2, finish - 1)
				local params = {}

				for value in (sequence .. ";"):gmatch("(.-);") do
					table.insert(params, tonumber(value) or 0)
				end

				local j = 1

				while j <= #params do
					if params[j] == 0 or params[j] == 39 then
						fg = nil
					elseif params[j] == 38 and params[j + 1] == 2 and params[j + 4] ~= nil then
						fg = string.format("#%02X%02X%02X", params[j + 2], params[j + 3], params[j + 4])

						j = j + 4
					end

					j = j + 1
				end

				i = finish + 1
			else
				i = i + 1
			end
		else
			local ch = line:sub(i, i)
			local start_col = byte_col

			table.insert(chars, ch)
			byte_col = byte_col + #ch

			if fg then
				local last = runs[#runs]

				if last and last.color == fg and last.finish == start_col then
					last.finish = byte_col
				else
					table.insert(runs, {
						start = start_col,
						finish = byte_col,
						color = fg,
					})
				end
			end

			i = i + 1
		end
	end

	return table.concat(chars), runs
end

local function build_content()
	local parsed = {}
	local max_width = 0

	local path = vim.fn.stdpath("config") .. "/logo.ans"
	local raw_lines = {}

	if vim.fn.filereadable(path) == 1 then
		raw_lines = vim.fn.readfile(path)
	end

	for _, line in ipairs(raw_lines) do
		local plain, runs = parse_line(line)

		table.insert(parsed, {
			text = plain,
			runs = runs,
		})

		max_width = math.max(max_width, vim.fn.strdisplaywidth(plain))
	end

	local version = vim.version()
	local version_text = string.format("Neovim v%d.%d.%d", version.major, version.minor, version.patch)

	local menu_items = {
		{ key = "[<Space>e]", description = "File explorer" },
		{ key = "[<Space>a]", description = "Toggle Aerial" },
		{ key = "[F1]", description = "Show all keymaps" },
		{ key = "[F2]", description = "Neovim cheat sheet" },
		{ key = "[F3]", description = "Neo-tree cheat sheet" },
	}

	local key_width = 14
	local column_gap = 5
	local description_width = 0

	for _, item in ipairs(menu_items) do
		description_width = math.max(description_width, vim.fn.strdisplaywidth(item.description))
	end

	local menu_width = key_width + column_gap + description_width

	local header = {
		"",
		version_text,
		"Leader: [Space]",
		"",
		"QUICK START",
	}

	for _, line in ipairs(header) do
		max_width = math.max(max_width, vim.fn.strdisplaywidth(line))
	end

	local menu_offset = 2
	max_width = math.max(max_width, menu_width + menu_offset * 2)

	local header_rows = {}

	for _, line in ipairs(header) do
		local width = vim.fn.strdisplaywidth(line)
		local padding = math.max(0, math.floor((max_width - width) / 2))
		local row = #parsed

		table.insert(parsed, {
			text = string.rep(" ", padding) .. line,
			runs = {},
		})

		table.insert(header_rows, {
			row = row,
			padding = padding,
		})
	end

	local menu_padding = math.max(0, math.floor((max_width - menu_width) / 2)) + menu_offset

	local menu_rows = {}

	for _, item in ipairs(menu_items) do
		local key_padding = math.max(0, key_width - vim.fn.strdisplaywidth(item.key))

		local text = string.rep(" ", menu_padding)
			.. item.key
			.. string.rep(" ", key_padding + column_gap)
			.. item.description

		local row = #parsed

		table.insert(parsed, {
			text = text,
			runs = {},
		})

		table.insert(menu_rows, {
			row = row,
			key = item.key,
			description = item.description,
			key_start = menu_padding,
			description_start = menu_padding + key_width + column_gap,
		})
	end

	return parsed, max_width, header_rows, menu_rows, version_text
end

local function render(buf, target_width, target_height)
	local parsed, max_width, header_rows, menu_rows, version_text = build_content()

	local content_height = #parsed

	local left_padding = 0
	local top_padding = 0

	if target_width then
		left_padding = math.max(0, math.floor((target_width - max_width) / 2))
	end

	if target_height then
		top_padding = math.max(0, math.floor((target_height - content_height) / 2))
	end

	-- 水平偏移，同时移动 RGB 高亮位置
	if left_padding > 0 then
		for _, item in ipairs(parsed) do
			item.text = string.rep(" ", left_padding) .. item.text

			for _, run in ipairs(item.runs) do
				run.start = run.start + left_padding
				run.finish = run.finish + left_padding
			end
		end

		for _, item in ipairs(header_rows) do
			item.padding = item.padding + left_padding
		end

		for _, item in ipairs(menu_rows) do
			item.key_start = item.key_start + left_padding
			item.description_start = item.description_start + left_padding
		end
	end

	-- 垂直偏移
	if top_padding > 0 then
		for _ = 1, top_padding do
			table.insert(parsed, 1, {
				text = "",
				runs = {},
			})
		end

		for _, item in ipairs(header_rows) do
			item.row = item.row + top_padding
		end

		for _, item in ipairs(menu_rows) do
			item.row = item.row + top_padding
		end
	end

	local lines = vim.tbl_map(function(item)
		return item.text
	end, parsed)

	vim.bo[buf].modifiable = true
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)

	local highlights = {}

	for row, item in ipairs(parsed) do
		for _, run in ipairs(item.runs) do
			local color = run.color

			if not highlights[color] then
				local name = "DashboardRGB_" .. color:sub(2)

				vim.api.nvim_set_hl(0, name, {
					fg = color,
				})

				highlights[color] = name
			end

			vim.api.nvim_buf_set_extmark(buf, namespace, row - 1, run.start, {
				end_row = row - 1,
				end_col = run.finish,
				hl_group = highlights[color],
				priority = 100,
			})
		end
	end

	local function add_highlight(row, start_col, end_col, group_name)
		if end_col <= start_col then
			return
		end

		vim.api.nvim_buf_set_extmark(buf, namespace, row, start_col, {
			end_row = row,
			end_col = end_col,
			hl_group = group_name,
			priority = 200,
		})
	end

	local version_hl = vim.api.nvim_get_hl(0, {
		name = "DiagnosticInfo",
		link = false,
	})

	version_hl.bold = true
	vim.api.nvim_set_hl(0, "DashboardVersion", version_hl)

	local version_row = header_rows[2]

	add_highlight(version_row.row, version_row.padding, version_row.padding + #version_text, "DashboardVersion")

	local leader_row = header_rows[3]
	local leader_text = "Leader: [Space]"
	local space_start = leader_text:find("[Space]", 1, true)

	add_highlight(leader_row.row, leader_row.padding, leader_row.padding + #leader_text, "Comment")

	add_highlight(leader_row.row, leader_row.padding + space_start - 1, leader_row.padding + #leader_text, "Special")

	local heading_row = header_rows[5]

	add_highlight(heading_row.row, heading_row.padding, heading_row.padding + #"QUICK START", "MoreMsg")

	for _, item in ipairs(menu_rows) do
		add_highlight(item.row, item.key_start, item.key_start + #item.key, "Special")

		add_highlight(item.row, item.description_start, item.description_start + #item.description, "Comment")
	end

	vim.bo[buf].modifiable = false

	return max_width, content_height
end

-- 主题切换后重新应用 Dashboard 的 ANSI RGB 高亮
function M.refresh()
	local refreshed = {}

	for _, win in ipairs(vim.api.nvim_list_wins()) do
		if vim.api.nvim_win_is_valid(win) then
			local buf = vim.api.nvim_win_get_buf(win)

			if vim.b[buf].welcome_page and not refreshed[buf] then
				render(
					buf,
					vim.api.nvim_win_get_width(win),
					vim.api.nvim_win_get_height(win)
				)

				refreshed[buf] = true
			end
		end
	end
end

function M.create_buffer(target_width, target_height)
	local buf = vim.api.nvim_create_buf(false, true)

	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].swapfile = false
	vim.bo[buf].modifiable = false

	vim.b[buf].welcome_page = true

	local max_width, content_height = render(buf, target_width, target_height)

	return buf, max_width, content_height
end

-- 在普通编辑窗口中重新计算 Dashboard 的居中布局。
function M.refresh_window(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end

	local buf = vim.api.nvim_win_get_buf(win)

	if not vim.b[buf].welcome_page then
		return
	end

	render(
		buf,
		vim.api.nvim_win_get_width(win),
		vim.api.nvim_win_get_height(win)
	)
end

-- 在指定窗口显示 Dashboard，并自动响应窗口尺寸变化
function M.show_in_window(win)
	if not vim.api.nvim_win_is_valid(win) then
		return
	end

	local source_buf = vim.api.nvim_win_get_buf(win)
	local tabpage = vim.api.nvim_win_get_tabpage(win)
	local buf, max_width, content_height = M.create_buffer()

	local function get_config()
		local width = vim.api.nvim_win_get_width(win)
		local height = vim.api.nvim_win_get_height(win)

		local float_width = math.max(1, math.min(max_width, width))
		local float_height = math.max(1, math.min(content_height, height))

		return {
			relative = "win",
			win = win,
			width = float_width,
			height = float_height,
			row = math.max(0, math.floor((height - float_height) / 2)),
			col = math.max(0, math.floor((width - float_width) / 2)),
			style = "minimal",
			focusable = false,
			zindex = 30,
			border = "none",
		}
	end

	render(
		buf,
		math.min(max_width, vim.api.nvim_win_get_width(win)),
		math.min(content_height, vim.api.nvim_win_get_height(win))
	)

	local float_win = vim.api.nvim_open_win(buf, false, get_config())

	vim.wo[float_win].number = false
	vim.wo[float_win].relativenumber = false
	vim.wo[float_win].signcolumn = "no"
	vim.wo[float_win].cursorline = false
	vim.wo[float_win].wrap = false
	vim.wo[float_win].foldcolumn = "0"

	local group = vim.api.nvim_create_augroup("DashboardWindow" .. buf, {
		clear = true,
	})

	local closed = false

	local function close_dashboard()
		if closed then
			return
		end

		closed = true

		pcall(vim.api.nvim_del_augroup_by_id, group)
		pcall(vim.keymap.del, "n", "q", {
			buffer = source_buf,
		})

		if vim.api.nvim_win_is_valid(float_win) then
			vim.api.nvim_win_close(float_win, true)
		end
	end

	local function relayout()
		if
			closed
			or not vim.api.nvim_win_is_valid(win)
			or not vim.api.nvim_win_is_valid(float_win)
			or not vim.api.nvim_buf_is_valid(buf)
		then
			return
		end

		if vim.api.nvim_get_current_tabpage() ~= tabpage then
			return
		end

		if vim.api.nvim_win_get_buf(win) ~= source_buf then
			close_dashboard()
			return
		end

		local current_win = vim.api.nvim_get_current_win()

		if current_win ~= win and vim.api.nvim_win_is_valid(current_win) then
			local current_buf = vim.api.nvim_win_get_buf(current_win)
			local filetype = vim.bo[current_buf].filetype
			local floating = vim.api.nvim_win_get_config(current_win).relative ~= ""

			if filetype == "neo-tree" and floating then
				close_dashboard()
				return
			elseif
				current_buf ~= source_buf
				and filetype ~= "neo-tree"
				and filetype ~= "aerial"
			then
				close_dashboard()
				return
			end
		end

		local width = vim.api.nvim_win_get_width(win)
		local height = vim.api.nvim_win_get_height(win)

		render(buf, math.min(max_width, width), math.min(content_height, height))
		vim.api.nvim_win_set_config(float_win, get_config())
	end

	vim.keymap.set("n", "q", close_dashboard, {
		buffer = source_buf,
		silent = true,
		desc = "Close startup screen",
	})

	vim.api.nvim_create_autocmd({
		"WinResized",
		"VimResized",
	}, {
		group = group,
		callback = function()
			vim.schedule(relayout)
		end,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
		group = group,
		callback = function()
			vim.schedule(relayout)
		end,
	})

	vim.api.nvim_create_autocmd({
		"TextChanged",
		"TextChangedI",
	}, {
		group = group,
		buffer = source_buf,
		callback = close_dashboard,
	})

	vim.api.nvim_create_autocmd("BufWipeout", {
		group = group,
		buffer = source_buf,
		once = true,
		callback = close_dashboard,
	})

	vim.api.nvim_create_autocmd("WinClosed", {
		group = group,
		callback = function(ev)
			local closed_win = tonumber(ev.match)

			if closed_win == win or closed_win == float_win then
				close_dashboard()
			end
		end,
	})

	return buf
end

function M.quit()
	local current_win = vim.api.nvim_get_current_win()
	local current_buf = vim.api.nvim_win_get_buf(current_win)

	local tree_exists = false
	local edit_windows = {}

	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		local config = vim.api.nvim_win_get_config(win)

		if config.relative == "" then
			local buf = vim.api.nvim_win_get_buf(win)
			local filetype = vim.bo[buf].filetype
			local buftype = vim.bo[buf].buftype

			if filetype == "neo-tree" then
				tree_exists = true
			elseif buftype == "" then
				table.insert(edit_windows, win)
			end
		end
	end

	if not tree_exists or #edit_windows > 1 then
		vim.cmd("quit")
		return
	end

	if #edit_windows ~= 1 or edit_windows[1] ~= current_win then
		vim.cmd("quit")
		return
	end

	if vim.bo[current_buf].modified then
		vim.cmd("quit")
		return
	end

	local replacement_buf = vim.api.nvim_create_buf(false, false)
	vim.bo[replacement_buf].bufhidden = "wipe"
	vim.bo[replacement_buf].swapfile = false

	vim.api.nvim_win_set_buf(current_win, replacement_buf)

	M.show_in_window(current_win)
	pcall(vim.api.nvim_buf_delete, current_buf, {})
end

return M
