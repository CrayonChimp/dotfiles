local palette = {
	bg = "#EBE5D2",
	bg_float = "#E4DDC9",
	bg_visual = "#C9C1AD",
	bg_search = "#D9B878",

	fg = "#40372D",
	fg_muted = "#9A8E7D",
	fg_line = "#A69A88",
	fg_identifier = "#59483A",
	fg_operator = "#75685A",

	accent = "#C05232",
	brown = "#A45B24",
	green = "#3F783D",
	red = "#B83D32",

	bg_cursorline = "#D8CFBA",
}

vim.opt.background = "light"
vim.cmd.colorscheme("default")

local highlights = {
	-- Editor
	Normal = { fg = palette.fg, bg = palette.bg },
	NormalFloat = { fg = palette.fg, bg = palette.bg },
	SignColumn = { fg = "#8C8175", bg = palette.bg },
	LineNr = { fg = palette.fg_line, bg = palette.bg },
	CursorLine = { bg = palette.bg_cursorline },
	CursorLineNr = {
		fg = palette.accent,
		bg = palette.bg_cursorline,
		bold = true,
	},
	Visual = { bg = palette.bg_visual },
	Search = { fg = palette.fg, bg = palette.bg_search },
	Pmenu = { fg = palette.fg, bg = palette.bg },
	PmenuSel = {
		fg = palette.fg,
		bg = palette.bg_visual,
		bold = true,
	},

	-- Window
	WinSeparator = { fg = palette.bg_visual },
	FloatBorder = { fg = palette.fg_line, bg = palette.bg },
	StatusLine = { fg = palette.fg, bg = palette.bg_float },
	StatusLineNC = { fg = palette.fg_muted, bg = palette.bg },
	Folded = { fg = palette.fg_muted, bg = palette.bg_float },
	FoldColumn = { fg = palette.fg_muted, bg = palette.bg },

	-- Cursor
	MatchParen = {
		fg = palette.accent,
		bg = palette.bg_visual,
		bold = true,
	},

	-- Diagnostics
	DiagnosticError = { fg = palette.red },
	DiagnosticWarn = { fg = palette.accent },
	DiagnosticInfo = { fg = "#52758A" },
	DiagnosticHint = { fg = palette.green },

	DiagnosticUnderlineError = { undercurl = true, sp = palette.red },
	DiagnosticUnderlineWarn = { undercurl = true, sp = palette.accent },
	DiagnosticUnderlineInfo = { undercurl = true, sp = palette.brown },
	DiagnosticUnderlineHint = { undercurl = true, sp = palette.green },

	-- Diff
	DiffAdd = { fg = palette.green, bg = "#E1E8D5" },
	DiffChange = { fg = palette.brown, bg = "#E9DFCA" },
	DiffDelete = { fg = palette.red, bg = "#EEDBD3" },

	-- Syntax
	Comment = { fg = palette.fg_muted, italic = true },
	Constant = { fg = palette.accent },
	String = { fg = palette.green },
	Character = { fg = palette.green },
	Number = { fg = palette.accent },
	Boolean = { fg = palette.accent, bold = true },
	Float = { fg = palette.accent },

	Identifier = { fg = palette.fg_identifier },
	Function = { fg = palette.brown, bold = true },

	Statement = { fg = palette.accent },
	Conditional = { fg = palette.accent },
	Repeat = { fg = palette.accent },
	Label = { fg = palette.accent },
	Operator = { fg = palette.fg_operator },
	Keyword = { fg = palette.accent, bold = true },
	Exception = { fg = palette.accent },

	PreProc = { fg = palette.brown },
	Include = { fg = palette.brown },
	Define = { fg = palette.brown },
	Macro = { fg = palette.brown },

	Type = { fg = palette.green },
	StorageClass = { fg = palette.accent },
	Structure = { fg = "#39718A" },
	Typedef = { fg = "#39718A" },

	Special = { fg = palette.accent },
	Underlined = { underline = true },
	Error = { fg = palette.red, bold = true },
	Todo = {
		fg = palette.accent,
		bold = true,
		italic = true,
	},

	-- Telescope
	TelescopeNormal = {
		fg = palette.fg,
		bg = palette.bg,
	},
	TelescopeBorder = {
		fg = palette.fg_line,
		bg = palette.bg,
	},
	TelescopePromptNormal = {
		fg = palette.fg,
		bg = palette.bg,
	},
	TelescopePromptBorder = {
		fg = palette.fg_line,
		bg = palette.bg,
	},
	TelescopeResultsNormal = {
		fg = palette.fg,
		bg = palette.bg,
	},
	TelescopeResultsBorder = {
		fg = palette.fg_line,
		bg = palette.bg,
	},
	TelescopePreviewNormal = {
		fg = palette.fg,
		bg = palette.bg,
	},
	TelescopePreviewBorder = {
		fg = palette.fg_line,
		bg = palette.bg,
	},
	TelescopePromptTitle = {
		fg = palette.bg,
		bg = palette.accent,
		bold = true,
	},
	TelescopePreviewTitle = {
		fg = palette.bg,
		bg = palette.green,
		bold = true,
	},
	TelescopeResultsTitle = {
		fg = palette.fg,
		bg = palette.bg_visual,
		bold = true,
	},
	TelescopeSelection = {
		fg = palette.fg,
		bg = palette.bg_visual,
		bold = true,
	},
	TelescopeSelectionCaret = {
		fg = palette.accent,
		bg = palette.bg_visual,
	},
	TelescopeMatching = {
		fg = palette.accent,
		bold = true,
	},

	-- Neo-tree Git
	NeoTreeGitModified = { fg = "#B86A25" },
	NeoTreeGitRenamed = { fg = "#B86A25" },

	NeoTreeGitAdded = { fg = "#438A35" },
	NeoTreeGitUntracked = { fg = "#397F9C" },
	NeoTreeGitStaged = { fg = "#668D35" },

	NeoTreeGitDeleted = { fg = "#C83D32" },
	NeoTreeGitConflict = { fg = "#C83D32", bold = true },
	NeoTreeGitUnstaged = { fg = "#B86A25" },

	-- Flash
	FlashMatch = {
		fg = palette.fg,
		bg = "#D3B47F",
		bold = true,
	},
	FlashCurrent = {
		fg = "#FFFFFF",
		bg = "#80664D",
		bold = true,
	},
	FlashLabel = {
		fg = "#FFFFFF",
		bg = "#647D8A",
		bold = true,
	},
	FlashPrompt = {
		fg = "#647D8A",
		bold = true,
	},
}

for group, opts in pairs(highlights) do
	vim.api.nvim_set_hl(0, group, opts)
end

-- Popup menu borders
vim.api.nvim_set_hl(0, "PmenuBorder", {
	fg = palette.fg_line,
	bg = palette.bg,
})

-- Blink completion documentation
vim.api.nvim_set_hl(0, "BlinkCmpDoc", {
	fg = palette.fg,
	bg = palette.bg,
})

vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", {
	fg = "#40372D",
	bg = "#D8CFBA",
	bold = true,
})

vim.api.nvim_set_hl(0, "NeoTreeTitleBar", {
	fg = "#40372D",
	bold = true,
})

vim.api.nvim_set_hl(0, "FloatBorder", {
	fg = "#8C8175",
	bg = "#EBE5D2",
})

-- Noice
vim.api.nvim_set_hl(0, "NoiceCmdlinePopup", {
	fg = palette.fg,
	bg = palette.bg,
})

vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", {
	fg = palette.bg_visual,
	bg = palette.bg,
})

vim.api.nvim_set_hl(0, "NoiceCmdlinePopupTitle", {
	fg = palette.fg_muted,
	bg = palette.bg,
	bold = true,
})

vim.api.nvim_set_hl(0, "NoicePopup", {
	fg = palette.fg,
	bg = palette.bg_float,
})

vim.api.nvim_set_hl(0, "NoicePopupBorder", {
	fg = palette.fg_line,
	bg = palette.bg_float,
})

vim.api.nvim_set_hl(0, "NoiceMini", {
	fg = palette.fg,
	bg = palette.bg_float,
})

vim.api.nvim_set_hl(0, "NoiceFormatTitle", {
	fg = palette.accent,
	bold = true,
})

vim.api.nvim_set_hl(0, "NoiceVirtualText", {
	fg = palette.fg_muted,
})

-- nvim-notify
vim.api.nvim_set_hl(0, "NotifyBackground", {
	bg = palette.bg,
})

local notify_levels = {
	ERROR = palette.red,
	WARN = palette.brown,
	INFO = "#52758A",
	DEBUG = palette.fg_muted,
	TRACE = palette.fg_muted,
}

for level, color in pairs(notify_levels) do
	vim.api.nvim_set_hl(0, "Notify" .. level .. "Border", {
		fg = palette.fg_line,
		bg = palette.bg,
	})

	vim.api.nvim_set_hl(0, "Notify" .. level .. "Icon", {
		fg = color,
		bg = palette.bg,
	})

	vim.api.nvim_set_hl(0, "Notify" .. level .. "Title", {
		fg = color,
		bg = palette.bg,
		bold = true,
	})

	vim.api.nvim_set_hl(0, "Notify" .. level .. "Body", {
		fg = palette.fg,
		bg = palette.bg,
	})
end
