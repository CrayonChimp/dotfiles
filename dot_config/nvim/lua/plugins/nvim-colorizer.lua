return {
	"catgoose/nvim-colorizer.lua",
	event = "BufReadPre",

	config = function()
		require("colorizer").setup({
			options = {
				parsers = {
					css = true,
					names = { enable = false },
				},
				display = {
					mode = "virtualtext",
					virtualtext = {
						char = "●",
						position = "after",
						hl_mode = "foreground",
					},
				},
			},
		})
	end,
}
