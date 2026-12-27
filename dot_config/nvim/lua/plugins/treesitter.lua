return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		require("nvim-treesitter").setup()

		require("nvim-treesitter").install({
			"lua",
			"json",
			"bash",
			"gdscript",
			"gdshader",
			"godot_resource",
			"python",
			"markdown",
			"markdown_inline",
			"yaml",
			"javascript",
			"typescript",
			"css",
			"html",
			"c",
			"cpp",
			"rust",
		})

		local supported = {
			lua = true,
			json = true,
			bash = true,
			sh = true,
			gdscript = true,
			gdshader = true,
			godot_resource = true,
			python = true,
			markdown = true,
			yaml = true,
			javascript = true,
			typescript = true,
			css = true,
			html = true,
			c = true,
			cpp = true,
			rust = true,
		}

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				if supported[args.match] then
					vim.treesitter.start(args.buf)
				end
			end,
		})
	end,
}
