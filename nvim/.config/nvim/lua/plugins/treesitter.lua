return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		require("nvim-treesitter").setup()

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
