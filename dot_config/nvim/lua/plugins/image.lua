return {
	"3rd/image.nvim",
	build = false,
	lazy = false,
	main = "image",

	opts = {
		backend = "kitty",
		processor = "magick_cli",
		-- 打开图片文件时按普通文本 buffer 处理；外部打开由 Neo-tree 的 O 映射负责。
		hijack_file_patterns = {},
	},

	config = function(_, opts)
		require("image").setup(opts)

		-- Kitty graphics protocol:
		--   z = -1 draws BELOW text but ABOVE cell backgrounds.
		--   z < INT32_MIN / 2 (-1073741824) draws BELOW non-default cell backgrounds,
		--   so opaque floating windows cover the image without clearing it.
		local helpers = require("image/backends/kitty/helpers")
		if not helpers._below_bg_patched then
			local orig_write_graphics_at = helpers.write_graphics_at
			helpers.write_graphics_at = function(config, x, y)
				if config and config.display_zindex == -1 then
					config = vim.tbl_extend("force", config, { display_zindex = -1073741825 })
				end
				return orig_write_graphics_at(config, x, y)
			end
			helpers._below_bg_patched = true
		end
	end,
}
