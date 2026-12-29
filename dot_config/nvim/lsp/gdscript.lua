local port = tonumber(vim.env.GODOT_LSP_PORT or "") or 6005

return {
	cmd = vim.lsp.rpc.connect("127.0.0.1", port),
	filetypes = { "gdscript" },
	root_markers = { "project.godot", ".git" },

	on_attach = function(client, bufnr)
		local map = vim.keymap.set

		local function lsp_map(mode, lhs, rhs, desc)
			map(mode, lhs, rhs, {
				buffer = bufnr,
				silent = true,
				desc = desc,
			})
		end

		-- Code navigation
		lsp_map("n", "gd", vim.lsp.buf.definition, "Go to definition")
		lsp_map("n", "gr", vim.lsp.buf.references, "Find references")
		lsp_map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
		lsp_map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")

		-- Documentation
		lsp_map("n", "K", vim.lsp.buf.hover, "Show documentation")
		lsp_map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")

		-- Code actions
		lsp_map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
		lsp_map("n", "<leader>ca", vim.lsp.buf.code_action, "Code actions")

		-- Diagnostics
		lsp_map("n", "<leader>dd", vim.diagnostic.open_float, "Show diagnostic")
		lsp_map("n", "<leader>dn", function()
			vim.diagnostic.jump({ count = 1 })
		end, "Next diagnostic")
		lsp_map("n", "<leader>dp", function()
			vim.diagnostic.jump({ count = -1 })
		end, "Previous diagnostic")
	end,
}
