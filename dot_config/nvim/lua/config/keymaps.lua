local map = vim.keymap.set

-- Save and quit
map("n", "<leader>w", "<cmd>write<cr>", {
	desc = "Save file",
})

map("n", "<leader>bd", "<cmd>bdelete<cr>", {
	desc = "Close buffer",
})

map("n", "<leader>q", function()
	require("config.welcome").quit()
end, { desc = "Close window" })

map("n", "<leader>Q", "<cmd>qa<cr>", {
	desc = "Quit Neovim",
})

-- File explorer
map("n", "<leader>e", function()
	require("config.file_explorer").open()
end, {
	desc = "File explorer",
})

map("n", "<leader>a", function()
	require("config.file_explorer").toggle_aerial()
end, {
	desc = "Toggle Aerial",
})

vim.api.nvim_create_user_command("NeoTreeWidth", function(opts)
	require("config.file_explorer").set_tree_width(opts.args)
end, {
	nargs = 1,
	desc = "Set Neo-tree width",
})

map("n", "<leader>nw", function()
	vim.ui.input({ prompt = "Neo-tree width: " }, function(width)
		if width and width ~= "" then
			require("config.file_explorer").set_tree_width(width)
		end
	end)
end, {
	desc = "Set Neo-tree width",
})

map("n", "<leader>b", "<cmd>Neotree buffers reveal float<cr>", {
	desc = "Open buffers",
})

map("n", "<leader>gs", "<cmd>Neotree git_status reveal float<cr>", {
	desc = "Git status",
})

-- Clear search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<cr>", {
	desc = "Clear search highlighting",
})

-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Diagnostics
map("n", "<leader>xx", vim.diagnostic.setqflist, {
	desc = "Diagnostics: Quickfix List",
})

map("n", "<leader>xl", vim.diagnostic.open_float, {
	desc = "Diagnostics: Line Details",
})

-- Show all keymaps
map("n", "<F1>", function()
	require("telescope.builtin").keymaps()
end, {
	desc = "Show all keymaps",
})

-- Show Vim quick reference
map("n", "<F2>", function()
	require("config.vim_cheatsheet")()
end, {
	desc = "Vim operation cheatsheet",
})

-- Show Neo-tree quick reference
map("n", "<F3>", function()
	require("config.neo_tree_cheatsheet")()
end, {
	desc = "Neo-tree cheatsheet",
})
