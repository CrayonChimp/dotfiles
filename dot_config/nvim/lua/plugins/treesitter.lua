local parsers = {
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
}

local supported = {
	sh = true,
}

for _, parser in ipairs(parsers) do
	supported[parser] = true
end

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		local treesitter = require("nvim-treesitter")

		treesitter.setup()

		local installed = {}
		for _, parser in ipairs(treesitter.get_installed("parsers")) do
			installed[parser] = true
		end

		local missing = vim.tbl_filter(function(parser)
			return not installed[parser]
		end, parsers)

		if #missing > 0 then
			vim.schedule(function()
				treesitter.install(missing)
			end)
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
			callback = function(args)
				if supported[args.match] then
					pcall(vim.treesitter.start, args.buf)
				end
			end,
		})
	end,
}
