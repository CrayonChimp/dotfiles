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

    local pid_file = io.open(runtime_dir .. "/kitty-statusbar.pid", "r")
    if not pid_file then
        return
    end

    local pid = tonumber(pid_file:read("*a"))
    pid_file:close()

    if not pid or pid < 2 or pid % 1 ~= 0 then
        return
    end

    -- Verify that the PID still belongs to our Kitty status bar.
    local proc_file = io.open("/proc/" .. math.floor(pid) .. "/cmdline", "rb")
    if not proc_file then
        return
    end

    local cmdline = proc_file:read("*a")
    proc_file:close()

    if not cmdline or not cmdline:find(
        home .. "/.config/kitty/statusbar.py", 1, true
    ) then
        return
    end

    ya.async(function()
        local _, err = Command("kill"):arg({
            "-USR1",
            tostring(math.floor(pid)),
        }):spawn()

        if err then
            ya.err("Kitty status bar refresh failed: " .. tostring(err))
        end
    end)
end

ps.sub("cd", function()
    notify_kitty_statusbar()
end)
