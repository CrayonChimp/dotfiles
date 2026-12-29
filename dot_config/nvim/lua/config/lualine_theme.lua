local p = require("config.colors").get_palette()

local function mode(bg)
    return {
        a = { fg = p.bg, bg = bg, gui = "bold" },
        b = { fg = p.fg, bg = p.status_bg },
        c = { fg = p.status_fg, bg = p.bg },
    }
end

return {
    normal = {
        a = { fg = p.bg, bg = p.mode_normal, gui = "bold" },
        b = { fg = p.fg, bg = p.status_bg },
        c = { fg = p.status_fg, bg = p.bg },
    },
    insert = mode(p.mode_insert),
    visual = mode(p.mode_visual),
    replace = mode(p.mode_replace),
    command = mode(p.mode_command),
    inactive = {
        a = { fg = p.fg_muted, bg = p.inactive_bg },
        b = { fg = p.fg_muted, bg = p.inactive_bg },
        c = { fg = p.fg_muted, bg = p.bg },
    },
}
