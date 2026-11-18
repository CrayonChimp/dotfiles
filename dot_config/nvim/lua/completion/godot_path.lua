local source = {}

function source.new(opts)
	return setmetatable({
		opts = opts or {},
	}, { __index = source })
end

function source:enabled()
	return vim.bo.filetype == "gdscript"
end

function source:get_trigger_characters()
	return { "/", ":" }
end

function source:get_completions(context, callback)
	callback = vim.schedule_wrap(callback)

	local line = context.line
	local cursor_col = context.cursor[2]
	local before_cursor = line:sub(1, cursor_col)

	-- Only complete inside a quoted res:// resource path.
	local resource_path = before_cursor:match("[\"']res://([^\"']*)$")
	if resource_path == nil then
		return callback({
			is_incomplete_forward = false,
			is_incomplete_backward = false,
			items = {},
		})
	end

	-- Locate the Godot project root.
	local root = vim.fs.root(context.bufnr, { "project.godot" })
	if not root then
		return callback({
			is_incomplete_forward = false,
			is_incomplete_backward = false,
			items = {},
		})
	end

	root = vim.fs.normalize(root)

	-- Resolve the directory portion of the res:// path.
	local relative_dir = resource_path:match("^(.*)/") or ""
	local dirname = vim.fs.normalize(vim.fs.joinpath(root, relative_dir))

	-- Do not allow res:// paths to scan outside the project.
	if dirname ~= root and not vim.startswith(dirname, root .. "/") then
		return callback({
			is_incomplete_forward = false,
			is_incomplete_backward = false,
			items = {},
		})
	end

	local lib = require("blink.cmp.sources.path.lib")

	local opts = vim.tbl_deep_extend("keep", self.opts, {
		trailing_slash = true,
		label_trailing_slash = true,
		show_hidden_files_by_default = false,
		max_entries = 10000,
	})

	-- Show hidden entries only when the current path segment starts with '.'.
	local fragment = resource_path:match("([^/]*)$") or ""
	local include_hidden = opts.show_hidden_files_by_default or fragment:sub(1, 1) == "."

	lib.candidates(context, dirname, include_hidden, opts):map(function(items)
		callback({
			is_incomplete_forward = false,
			is_incomplete_backward = false,
			items = items,
		})
	end)
end

return source
