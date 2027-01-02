
local M = {}

local function read_json(path)
    local ok, lines = pcall(vim.fn.readfile, path)
    if not ok then
        return nil
    end

    local decoded, result = pcall(vim.json.decode, table.concat(lines, "\n"))
    if decoded then
        return result
    end

    return nil
end

local function blend(a, b, ratio)
    local function channels(hex)
        return {
            tonumber(hex:sub(2, 3), 16),
            tonumber(hex:sub(4, 5), 16),
            tonumber(hex:sub(6, 7), 16),
        }
    end

    local ca, cb = channels(a), channels(b)
    local result = {}

    for i = 1, 3 do
        result[i] = math.floor(ca[i] * ratio + cb[i] * (1 - ratio) + 0.5)
    end

    return string.format("#%02X%02X%02X", result[1], result[2], result[3])
end

-- Warm-Light：完整保留原始配色。
local warm_palette = {
    bg = "#F2EEDE",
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

    border_muted = "#8C8175",
    info = "#52758A",

    diff_add_bg = "#E1E8D5",
    diff_change_bg = "#E9DFCA",
    diff_delete_bg = "#EEDBD3",

    structure = "#39718A",

    git_modified = "#B86A25",
    git_added = "#438A35",
    git_untracked = "#397F9C",
    git_staged = "#668D35",
    git_deleted = "#C83D32",

    flash_match_bg = "#D3B47F",
    flash_reverse_fg = "#FFFFFF",
    flash_current_bg = "#80664D",
    flash_label_bg = "#647D8A",

    indent_line = "#D8D1BF",
    indent_scope = "#647D5B",

    mode_normal = "#A65E3F",
    mode_insert = "#315C36",
    mode_visual = "#8C6847",
    mode_replace = "#A33D32",
    mode_command = "#75685A",
    status_bg = "#D9D1BE",
    status_fg = "#65594C",
    inactive_bg = "#E4DDC9",
}

local function make_palette(theme)
    if theme == "Warm-Light" then
        return vim.deepcopy(warm_palette)
    end

    local config = read_json(vim.fn.expand("~/.config/kitty/themes/themes.json"))
    local theme_data = config and config.themes and config.themes[theme]
    local c = theme_data and theme_data.kitty

    if type(c) ~= "table" then
        return nil, "无法读取 Kitty 主题数据：" .. tostring(theme)
    end

    for _, key in ipairs({ "background", "foreground", "selection_background" }) do
        if type(c[key]) ~= "string" then
            return nil, "Kitty 主题缺少颜色字段：" .. tostring(theme) .. "." .. key
        end
    end

    for i = 0, 8 do
        local key = "color" .. i
        if type(c[key]) ~= "string" then
            return nil, "Kitty 主题缺少颜色字段：" .. tostring(theme) .. "." .. key
        end
    end

    local bg = c.background
    local fg = c.foreground
    local selection = c.selection_background

    return {
        bg = bg,
        bg_float = blend(selection, bg, 0.55),
        bg_visual = selection,
        bg_search = c.color3,

        fg = fg,
        comment = "#7F8FA8",
        fg_muted = c.color8,
        fg_line = c.color8,
        fg_identifier = c.color6,
        fg_operator = c.color7,

        accent = c.color5,
        brown = c.color3,
        green = c.color2,
        red = c.color1,

        bg_cursorline = selection,

        border_muted = c.color8,
        info = c.color4,

        diff_add_bg = blend(c.color2, bg, 0.20),
        diff_change_bg = blend(c.color3, bg, 0.20),
        diff_delete_bg = blend(c.color1, bg, 0.20),

        structure = c.color6,

        git_modified = c.color3,
        git_added = c.color2,
        git_untracked = c.color4,
        git_staged = c.color2,
        git_deleted = c.color1,

        flash_match_bg = c.color3,
        flash_reverse_fg = bg,
        flash_current_bg = c.color4,
        flash_label_bg = c.color6,

        indent_line = blend(c.color8, bg, 0.45),
        indent_scope = c.color2,

        mode_normal = c.color6,
        mode_insert = c.color2,
        mode_visual = c.color5,
        mode_replace = c.color1,
        mode_command = c.color3,
        status_bg = c.color0,
        status_fg = fg,
        inactive_bg = bg,
    }
end

local active_palette = nil

local function current_theme()
    local state = read_json(vim.fn.expand("~/.local/state/kitty/theme-state.json"))
        or {}

    local theme = state.resolved_theme or state.theme or "Warm-Light"

    if theme ~= "Warm-Light" and theme ~= "Nord" then
        theme = "Warm-Light"
    end

    return theme
end

local function apply_highlights(palette)
    local float_bg = palette.bg

    local highlights = {
    	-- Editor
    	Normal = { fg = palette.fg, bg = "NONE" },
    	NormalFloat = { fg = palette.fg, bg = float_bg },
    	SignColumn = { fg = palette.border_muted, bg = "NONE" },
    	LineNr = { fg = palette.fg_line, bg = "NONE" },
    	CursorLine = { bg = palette.bg_cursorline },
    	CursorLineNr = {
    		fg = palette.accent,
    		bg = palette.bg_cursorline,
    		bold = true,
    	},
    	Visual = { bg = palette.bg_visual },
    	Search = { fg = palette.fg, bg = palette.bg_search },
    	Pmenu = { fg = palette.fg, bg = float_bg },
    	PmenuSel = {
    		fg = palette.fg,
    		bg = palette.bg_visual,
    		bold = true,
    	},

    	-- Window
    	WinSeparator = { fg = palette.bg_visual },
    	StatusLine = { fg = palette.fg, bg = palette.bg_float },
    	StatusLineNC = { fg = palette.fg_muted, bg = palette.bg },
    	Folded = { fg = palette.fg_muted, bg = palette.bg_float },
    	FoldColumn = { fg = palette.fg_muted, bg = "NONE" },

    	-- Cursor
    	MatchParen = {
    		fg = palette.accent,
    		bg = palette.bg_visual,
    		bold = true,
    	},

    	-- Diagnostics
    	DiagnosticError = { fg = palette.red },
    	DiagnosticWarn = { fg = palette.accent },
    	DiagnosticInfo = { fg = palette.info },
    	DiagnosticHint = { fg = palette.green },

    	DiagnosticUnderlineError = { undercurl = true, sp = palette.red },
    	DiagnosticUnderlineWarn = { undercurl = true, sp = palette.accent },
    	DiagnosticUnderlineInfo = { undercurl = true, sp = palette.brown },
    	DiagnosticUnderlineHint = { undercurl = true, sp = palette.green },

    	-- Diff
    	DiffAdd = { fg = palette.green, bg = palette.diff_add_bg },
    	DiffChange = { fg = palette.brown, bg = palette.diff_change_bg },
    	DiffDelete = { fg = palette.red, bg = palette.diff_delete_bg },

    	-- Syntax
    	Comment = { fg = palette.comment or palette.fg_muted, italic = true },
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
    	Structure = { fg = palette.structure },
    	Typedef = { fg = palette.structure },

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
    		bg = float_bg,
    	},
    	TelescopeBorder = {
    		fg = palette.fg_line,
    		bg = float_bg,
    	},
    	TelescopePromptNormal = {
    		fg = palette.fg,
    		bg = float_bg,
    	},
    	TelescopePromptBorder = {
    		fg = palette.fg_line,
    		bg = float_bg,
    	},
    	TelescopeResultsNormal = {
    		fg = palette.fg,
    		bg = float_bg,
    	},
    	TelescopeResultsBorder = {
    		fg = palette.fg_line,
    		bg = float_bg,
    	},
    	TelescopePreviewNormal = {
    		fg = palette.fg,
    		bg = float_bg,
    	},
    	TelescopePreviewBorder = {
    		fg = palette.fg_line,
    		bg = float_bg,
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
    	NeoTreeGitModified = { fg = palette.git_modified },
    	NeoTreeGitRenamed = { fg = palette.git_modified },

    	NeoTreeGitAdded = { fg = palette.git_added },
    	NeoTreeGitUntracked = { fg = palette.git_untracked },
    	NeoTreeGitStaged = { fg = palette.git_staged },

    	NeoTreeGitDeleted = { fg = palette.git_deleted },
    	NeoTreeGitConflict = { fg = palette.git_deleted, bold = true },
    	NeoTreeGitUnstaged = { fg = palette.git_modified },

    	-- Flash
    	FlashMatch = {
    		fg = palette.fg,
    		bg = palette.flash_match_bg,
    		bold = true,
    	},
    	FlashCurrent = {
    		fg = palette.flash_reverse_fg,
    		bg = palette.flash_current_bg,
    		bold = true,
    	},
    	FlashLabel = {
    		fg = palette.flash_reverse_fg,
    		bg = palette.flash_label_bg,
    		bold = true,
    	},
    	FlashPrompt = {
    		fg = palette.flash_label_bg,
    		bold = true,
    	},
    }

    for group, opts in pairs(highlights) do
    	vim.api.nvim_set_hl(0, group, opts)
    end

    -- Popup menu borders
    vim.api.nvim_set_hl(0, "PmenuBorder", {
    	fg = palette.fg_line,
    	bg = float_bg,
    })

    -- Blink completion documentation
    vim.api.nvim_set_hl(0, "BlinkCmpDoc", {
    	fg = palette.fg,
    	bg = float_bg,
    })

    vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", {
    	fg = palette.fg,
    	bg = palette.bg_cursorline,
    	bold = true,
    })

    vim.api.nvim_set_hl(0, "NeoTreeTitleBar", {
    	fg = palette.fg,
    	bold = true,
    })

    vim.api.nvim_set_hl(0, "FloatBorder", {
    	fg = palette.border_muted,
    	bg = float_bg,
    })

    -- Noice
    vim.api.nvim_set_hl(0, "NoiceCmdlinePopup", {
    	fg = palette.fg,
    	bg = float_bg,
    })

    vim.api.nvim_set_hl(0, "NoiceCmdlinePopupBorder", {
    	fg = palette.bg_visual,
    	bg = float_bg,
    })

    vim.api.nvim_set_hl(0, "NoiceCmdlinePopupTitle", {
    	fg = palette.fg_muted,
    	bg = float_bg,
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
    	bg = float_bg,
    })

    local notify_levels = {
    	ERROR = palette.red,
    	WARN = palette.brown,
    	INFO = palette.info,
    	DEBUG = palette.fg_muted,
    	TRACE = palette.fg_muted,
    }

    for level, color in pairs(notify_levels) do
    	vim.api.nvim_set_hl(0, "Notify" .. level .. "Border", {
    		fg = palette.fg_line,
    		bg = float_bg,
    	})

    	vim.api.nvim_set_hl(0, "Notify" .. level .. "Icon", {
    		fg = color,
    		bg = float_bg,
    	})

    	vim.api.nvim_set_hl(0, "Notify" .. level .. "Title", {
    		fg = color,
    		bg = float_bg,
    		bold = true,
    	})

    	vim.api.nvim_set_hl(0, "Notify" .. level .. "Body", {
    		fg = palette.fg,
    		bg = float_bg,
    	})
    end
end


function M.get_palette()
    if not active_palette then
        M.reload()
    end

    return active_palette
end

function M.reload()
    local theme = current_theme()
    local palette, err = make_palette(theme)

    if not palette then
        vim.notify(
            (err or ("无法读取 Kitty 主题数据：" .. tostring(theme))) .. "，已回退到 Warm-Light",
            vim.log.levels.WARN
        )
        theme = "Warm-Light"
        palette = make_palette(theme)
    end

    active_palette = palette

    vim.opt.background = theme == "Nord" and "dark" or "light"

    -- 只在首次加载时初始化 default colorscheme。
    -- 后续切换主题不会重新清除插件的高亮定义。
    if not vim.g.kitty_theme_default_initialized then
        vim.cmd.colorscheme("default")
        vim.g.kitty_theme_default_initialized = true
    end

    apply_highlights(palette)

    -- 恢复 Dashboard 的 ANSI RGB 高亮
    if package.loaded["config.welcome"] then
        require("config.welcome").refresh()
    end


    -- 同步更新运行中的 Lualine 主题。
    if package.loaded["lualine"] then
        local lualine = require("lualine")
        local config = vim.deepcopy(lualine.get_config())
        package.loaded["config.lualine_theme"] = nil
        config.options.theme = require("config.lualine_theme")
        lualine.setup(config)
        lualine.refresh()
    end

    vim.api.nvim_exec_autocmds("User", {
        pattern = "KittyThemeReload",
        modeline = false,
    })
end

M.reload()

return M
