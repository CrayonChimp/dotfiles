-- Document Symbols Outline
local outline_enabled = true
local outline_closing = false

local function has_document_symbols(buf)
	if vim.b[buf].welcome_page or vim.bo[buf].buftype ~= "" then
		return false
	end

	if vim.bo[buf].filetype == "neo-tree" then
		return false
	end

	for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
		if client:supports_method("textDocument/documentSymbol") then
			return true
		end
	end

	return false
end

local function set_outline_visible(visible)
	local ok, command = pcall(require, "neo-tree.command")

	if not ok then
		return
	end

	outline_closing = not visible

	command.execute({
		action = visible and "show" or "close",
		source = "document_symbols",
		position = "right",
	})

	outline_closing = false
end

local function update_outline()
	local buf = vim.api.nvim_get_current_buf()

	-- 进入 Neo-tree 窗口时，不改变 Outline 的显示状态
	if vim.bo[buf].filetype == "neo-tree" then
		return
	end

	set_outline_visible(outline_enabled and has_document_symbols(buf))
end

local outline_group = vim.api.nvim_create_augroup("DocumentSymbolsOutline", {
	clear = true,
})

vim.api.nvim_create_autocmd("BufEnter", {
	group = outline_group,
	callback = function()
		vim.schedule(update_outline)
	end,
})

vim.api.nvim_create_autocmd("WinClosed", {
	group = outline_group,
	callback = function(ev)
		local state = require("neo-tree.sources.manager").get_state("document_symbols")

		if not outline_closing and state and tonumber(ev.match) == state.winid then
			outline_enabled = false
		end
	end,
})

vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
	group = outline_group,
	callback = function()
		vim.schedule(update_outline)
	end,
})

vim.keymap.set("n", "<leader>o", function()
	outline_enabled = not outline_enabled
	update_outline()

	if outline_enabled then
		vim.defer_fn(function()
			local edit_windows = {}

			for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
				if vim.api.nvim_win_is_valid(win) then
					local buf = vim.api.nvim_win_get_buf(win)

					if vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "neo-tree" then
						table.insert(edit_windows, win)
					end
				end
			end

			if #edit_windows > 1 then
				vim.cmd("wincmd =")
			end
		end, 100)
	end
end, {
	desc = "Toggle document outline",
})

vim.opt.shortmess:append("I")

vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		local argc = vim.fn.argc()

		-- nvim .：等待 Neo-tree 接管目录后显示右侧 Dashboard
		if argc > 0 then
			local arg = vim.fn.argv(0)

			if not arg or vim.fn.isdirectory(arg) ~= 1 then
				return
			end

			vim.schedule(function()
				local tree_win = nil
				local edit_win = nil

				for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
					local config = vim.api.nvim_win_get_config(win)

					if config.relative == "" then
						local buf = vim.api.nvim_win_get_buf(win)

						if vim.bo[buf].filetype == "neo-tree" then
							tree_win = win
						elseif vim.bo[buf].buftype == "" then
							edit_win = win
						end
					end
				end

				if not tree_win then
					return
				end

				if not edit_win then
					vim.api.nvim_set_current_win(tree_win)
					vim.cmd("rightbelow vsplit")
					edit_win = vim.api.nvim_get_current_win()
				end

				require("config.welcome").show_in_window(edit_win)
			end)

			return
		end

		-- 纯 nvim：在初始空 buffer 上显示浮动 Dashboard
		local main_win = vim.api.nvim_get_current_win()
		local main_buf = vim.api.nvim_get_current_buf()

		if vim.bo[main_buf].buftype ~= "" or vim.fn.line("$") ~= 1 or vim.fn.getline(1) ~= "" then
			return
		end

		local welcome_buf, max_width, line_count = require("config.welcome").create_buffer()

		vim.api.nvim_win_set_cursor(main_win, { 1, 0 })

		local function get_config()
			local width = vim.api.nvim_win_get_width(main_win)
			local height = vim.api.nvim_win_get_height(main_win)

			local float_width = math.min(max_width, width)
			local float_height = math.min(line_count, height)

			return {
				relative = "win",
				win = main_win,
				width = math.max(1, float_width),
				height = math.max(1, float_height),
				row = math.max(0, math.floor((height - float_height) / 2)),
				col = math.max(0, math.floor((width - float_width) / 2)),
				style = "minimal",
				focusable = false,
				zindex = 50,
				border = "none",
			}
		end

		local logo_win = vim.api.nvim_open_win(welcome_buf, false, get_config())

		vim.wo[logo_win].number = false
		vim.wo[logo_win].relativenumber = false
		vim.wo[logo_win].signcolumn = "no"
		vim.wo[logo_win].cursorline = false
		vim.wo[logo_win].wrap = false
		vim.wo[logo_win].foldcolumn = "0"

		local group = vim.api.nvim_create_augroup("DashboardStartup", {
			clear = true,
		})

		local closed = false

		local function close_dashboard()
			if closed then
				return
			end

			closed = true

			pcall(vim.api.nvim_del_augroup_by_id, group)

			if vim.api.nvim_win_is_valid(logo_win) then
				vim.api.nvim_win_close(logo_win, true)
			end

			pcall(vim.keymap.del, "n", "q", {
				buffer = main_buf,
			})
		end

		local function reposition()
			if closed or not vim.api.nvim_win_is_valid(logo_win) or not vim.api.nvim_win_is_valid(main_win) then
				return
			end

			vim.api.nvim_win_set_config(logo_win, get_config())
		end

		vim.api.nvim_create_autocmd({
			"VimResized",
			"WinResized",
		}, {
			group = group,
			callback = function()
				vim.schedule(reposition)
			end,
		})

		vim.keymap.set("n", "q", close_dashboard, {
			buffer = main_buf,
			silent = true,
			desc = "Close startup screen",
		})

		vim.api.nvim_create_autocmd({
			"TextChanged",
			"TextChangedI",
		}, {
			group = group,
			buffer = main_buf,
			callback = close_dashboard,
		})

		vim.api.nvim_create_autocmd("BufEnter", {
			group = group,
			callback = function(ev)
				if ev.buf ~= main_buf then
					vim.schedule(close_dashboard)
				end
			end,
		})

		vim.api.nvim_create_autocmd("WinEnter", {
			group = group,
			callback = function()
				if vim.api.nvim_get_current_win() ~= main_win then
					vim.schedule(close_dashboard)
				end
			end,
		})

		vim.api.nvim_create_autocmd("WinClosed", {
			group = group,
			callback = function(ev)
				if tonumber(ev.match) == main_win then
					close_dashboard()
				end
			end,
		})

		vim.api.nvim_create_autocmd("BufWipeout", {
			group = group,
			buffer = main_buf,
			callback = close_dashboard,
		})
	end,
})
