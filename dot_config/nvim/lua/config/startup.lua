vim.opt.shortmess:append("I")

vim.api.nvim_create_autocmd("VimEnter", {
	once = true,
	callback = function()
		local argc = vim.fn.argc()

		-- 有启动参数时不显示 Dashboard；目录启动时在首次绘制前同步打开 Neo-tree
		if argc > 0 then
			local arg = vim.fn.argv(0)

			if not arg or vim.fn.isdirectory(arg) ~= 1 then
				return
			end

			local edit_win = require("config.file_explorer").open_directory(arg)

			if edit_win then
				require("config.file_explorer").ensure(nil, edit_win)
				require("config.welcome").show_in_window(edit_win)
			end
			return
		end

		-- 纯 nvim：在初始空 buffer 上显示浮动 Dashboard
		local main_win = vim.api.nvim_get_current_win()
		local main_buf = vim.api.nvim_get_current_buf()

		if vim.bo[main_buf].buftype ~= "" or vim.fn.line("$") ~= 1 or vim.fn.getline(1) ~= "" then
			return
		end

		require("config.welcome").show_in_window(main_win)
	end,
})
