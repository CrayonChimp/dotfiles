local function read_theme()
    local path = vim.fn.expand("~/.local/state/kitty/theme-state.json")
    local ok, lines = pcall(vim.fn.readfile, path)

    if ok then
        local decoded, state = pcall(vim.json.decode, table.concat(lines, "\n"))
        if decoded then
            return state.resolved_theme or state.theme or "Warm-Light"
        end
    end

    return "Warm-Light"
end

local warm = {
    normal = {
        a = { fg = "#F2EEDE", bg = "#A65E3F", gui = "bold" },
        b = { fg = "#40372D", bg = "#D9D1BE" },
        c = { fg = "#65594C", bg = "#F2EEDE" },
    },
    insert = {
        a = { fg = "#F2EEDE", bg = "#315C36", gui = "bold" },
    },
    visual = {
        a = { fg = "#F2EEDE", bg = "#8C6847", gui = "bold" },
    },
    replace = {
        a = { fg = "#F2EEDE", bg = "#A33D32", gui = "bold" },
    },
    command = {
        a = { fg = "#F2EEDE", bg = "#75685A", gui = "bold" },
    },
    inactive = {
        a = { fg = "#9A8E7D", bg = "#E4DDC9" },
        b = { fg = "#9A8E7D", bg = "#E4DDC9" },
        c = { fg = "#9A8E7D", bg = "#F2EEDE" },
    },
}

local nord = {
    normal = {
        a = { fg = "#2E3440", bg = "#88C0D0", gui = "bold" },
        b = { fg = "#D8DEE9", bg = "#3B4252" },
        c = { fg = "#D8DEE9", bg = "#2E3440" },
    },
    insert = {
        a = { fg = "#2E3440", bg = "#A3BE8C", gui = "bold" },
        b = { fg = "#D8DEE9", bg = "#3B4252" },
        c = { fg = "#D8DEE9", bg = "#2E3440" },
    },
    visual = {
        a = { fg = "#2E3440", bg = "#B48EAD", gui = "bold" },
        b = { fg = "#D8DEE9", bg = "#3B4252" },
        c = { fg = "#D8DEE9", bg = "#2E3440" },
    },
    replace = {
        a = { fg = "#2E3440", bg = "#BF616A", gui = "bold" },
        b = { fg = "#D8DEE9", bg = "#3B4252" },
        c = { fg = "#D8DEE9", bg = "#2E3440" },
    },
    command = {
        a = { fg = "#2E3440", bg = "#EBCB8B", gui = "bold" },
        b = { fg = "#D8DEE9", bg = "#3B4252" },
        c = { fg = "#D8DEE9", bg = "#2E3440" },
    },
    inactive = {
        a = { fg = "#4C566A", bg = "#2E3440" },
        b = { fg = "#4C566A", bg = "#2E3440" },
        c = { fg = "#4C566A", bg = "#2E3440" },
    },
}

local theme = read_theme()
return theme == "Nord" and nord or warm
