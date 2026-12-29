require("git"):setup()
require("full-border"):setup()
require("zoxide"):setup({
	update_db = true,
})


-- Refresh Kitty status bar whenever Yazi changes directory.
local function notify_kitty_statusbar()
    local runtime_dir = os.getenv("XDG_RUNTIME_DIR")
    local home = os.getenv("HOME")
    if not runtime_dir or not home then
        return
    end

    ya.async(function()
        local script = [[
for pid_file in "$1"/kitty-statusbar-*.pid; do
    [ -f "$pid_file" ] || continue

    pid=$(cat -- "$pid_file" 2>/dev/null) || continue
    case "$pid" in
        ''|*[!0-9]*) continue ;;
    esac
    [ "$pid" -ge 2 ] 2>/dev/null || continue

    if [ -r "/proc/$pid/cmdline" ] &&
       grep -Fqa -- "$2/.config/kitty/statusbar.py" "/proc/$pid/cmdline"; then
        kill -USR1 "$pid" 2>/dev/null
    else
        rm -f -- "$pid_file"
    fi
done
]]
        local _, err = Command("sh"):arg({
            "-c",
            script,
            "sh",
            runtime_dir,
            home,
        }):spawn()

        if err then
            ya.err("Kitty status bar refresh failed: " .. tostring(err))
        end
    end)
end

ps.sub("cd", function()
    notify_kitty_statusbar()
end)
