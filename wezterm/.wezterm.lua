local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- =========================================
-- Font
-- =========================================

config.font = wezterm.font_with_fallback({
	"JetBrainsMono Nerd Font",
	"Noto Sans Mono CJK SC",
})
config.font_size = 12.0
config.line_height = 1.0
config.cell_width = 1.0

-- =========================================
-- Window
-- =========================================
config.window_decorations = "NONE"
--config.window_background_opacity = 0.8
--config.wayland_window_background_blur = true

config.window_padding = {
	left = 20,
	right = 20,
	top = 10,
	bottom = 0,
}

config.initial_cols = 160
config.initial_rows = 40
config.window_close_confirmation = "NeverPrompt"

config.default_cursor_style = "BlinkingBlock"
config.cursor_blink_rate = 600
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"

-- =========================================
-- Colors
-- =========================================

config.colors = {
	foreground = "#40372D",
	background = "#EBE5D2",

	cursor_bg = "#A58C70",
	cursor_fg = "#EBE5D2",
	cursor_border = "#A58C70",

	ansi = {
		"#786044",
		"#D9574F",
		"#829C3A",
		"#C18A27",
		"#438BAE",
		"#A05BA8",
		"#319B91",
		"#E8DCC5",
	},

	brights = {
		"#96764F",
		"#F06B60",
		"#9DBD48",
		"#DDA33A",
		"#55A9D0",
		"#B875C0",
		"#43B9A9",
		"#FFF5E2",
	},

	selection_bg = "#B7C99B",
	selection_fg = "#40372D",

	tab_bar = {
		background = "none",

		active_tab = {
			bg_color = "#769FF0",
			fg_color = "#FFFFFF",
		},

		inactive_tab = {
			bg_color = "#D8CFB8",
			fg_color = "#40372D",
		},

		inactive_tab_hover = {
			bg_color = "#C8BEA8",
			fg_color = "#40372D",
		},

		new_tab = {
			bg_color = "none",
			fg_color = "#40372D",
		},
	},
}

-- =========================================
-- Tab Bar
-- =========================================

config.enable_tab_bar = true
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false

-- =========================================
-- Key Bindings
-- =========================================

config.keys = {
	-- 新建标签页
	{
		key = "t",
		mods = "CTRL",
		action = wezterm.action.SpawnTab("CurrentPaneDomain"),
	},

	-- 切换分屏
	{
		key = "RightArrow",
		mods = "CTRL",
		action = wezterm.action.ActivatePaneDirection("Right"),
	},
	{
		key = "LeftArrow",
		mods = "CTRL",
		action = wezterm.action.ActivatePaneDirection("Left"),
	},
	{
		key = "UpArrow",
		mods = "CTRL",
		action = wezterm.action.ActivatePaneDirection("Up"),
	},
	{
		key = "DownArrow",
		mods = "CTRL",
		action = wezterm.action.ActivatePaneDirection("Down"),
	},

	-- 新建分屏
	{
		key = "RightArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitPane({
			direction = "Right",
			size = { Percent = 50 },
		}),
	},
	{
		key = "LeftArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitPane({
			direction = "Left",
			size = { Percent = 50 },
		}),
	},
	{
		key = "UpArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitPane({
			direction = "Up",
			size = { Percent = 50 },
		}),
	},
	{
		key = "DownArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.SplitPane({
			direction = "Down",
			size = { Percent = 50 },
		}),
	},

	-- 重载配置
	{
		key = "r",
		mods = "CTRL|SHIFT",
		action = wezterm.action.ReloadConfiguration,
	},

	{ key = "c", mods = "CTRL", action = wezterm.action.CopyTo("Clipboard") },
	{ key = "v", mods = "CTRL", action = wezterm.action.PasteFrom("Clipboard") },
	{ key = "c", mods = "CTRL|SHIFT", action = wezterm.action.SendString("\x03") },

	{
		key = "f",
		mods = "CTRL|SHIFT",
		action = wezterm.action_callback(function(window, pane)
			local tabs = window:mux_window():tabs()
			local choices = {}

			for i = 1, #tabs do
				table.insert(choices, {
					label = tostring(i),
					id = tostring(i - 1),
				})
			end

			window:perform_action(
				wezterm.action.InputSelector({
					title = "Select Tab",
					choices = choices,
					fuzzy = true,
					action = wezterm.action_callback(function(win, current_pane, id, label)
						if id then
							win:perform_action(wezterm.action.ActivateTab(tonumber(id)), current_pane)
						end
					end),
				}),
				pane
			)
		end),
	},
}

-- =========================================
-- Status Bar
-- =========================================

config.status_update_interval = 3000

-- =========================================
-- CPU & Memory Usage
-- =========================================

local previous_cpu = nil

-- Read CPU counters from /proc/stat
local function get_cpu_usage()
	local file = io.open("/proc/stat", "r")
	if not file then
		return nil
	end

	local line = file:read("*l")
	file:close()

	if not line then
		return nil
	end

	local values = {}
	for value in line:gmatch("%d+") do
		table.insert(values, tonumber(value))
	end

	if #values < 4 then
		return nil
	end

	local total = 0
	for _, value in ipairs(values) do
		total = total + value
	end

	local idle = values[4] + (values[5] or 0)

	if previous_cpu then
		local total_delta = total - previous_cpu.total
		local idle_delta = idle - previous_cpu.idle

		previous_cpu = {
			total = total,
			idle = idle,
		}

		if total_delta > 0 then
			return math.floor((1 - idle_delta / total_delta) * 100 + 0.5)
		end
	else
		previous_cpu = {
			total = total,
			idle = idle,
		}
	end

	return nil
end

-- Read memory usage from /proc/meminfo
local function get_memory_usage()
	local file = io.open("/proc/meminfo", "r")
	if not file then
		return nil, nil
	end

	local content = file:read("*a")
	file:close()

	local total = tonumber(content:match("MemTotal:%s+(%d+)"))

	local available = tonumber(content:match("MemAvailable:%s+(%d+)"))

	if not total or not available then
		return nil, nil
	end

	local used = total - available

	-- Convert kB to GiB
	return used / 1024 / 1024, total / 1024 / 1024
end

-- =========================================
-- Git Status (Refresh on Directory Change)
-- =========================================

local git_cache = {}

local function get_git_status(cwd_path, pane_id)
	if not cwd_path then
		return nil
	end

	local now = os.time()
	local cached = git_cache[pane_id]

	-- 目录没变且缓存未过期，直接使用缓存
	if cached and cached.cwd == cwd_path and now - cached.time < 10 then
		return cached.status
	end

	-- 目录变化或缓存过期，立即检测 Git
	local call_ok, success, stdout = pcall(function()
		return wezterm.run_child_process({
			"/usr/bin/git",
			"-C",
			tostring(cwd_path),
			"status",
			"--porcelain=v1",
			"-b",
			"--untracked-files=no",
		})
	end)

	if not call_ok or not success or type(stdout) ~= "string" then
		git_cache[pane_id] = {
			cwd = cwd_path,
			time = now,
			status = nil,
		}
		return nil
	end

	local header = stdout:match("^## ([^\r\n]+)")

	if not header then
		git_cache[pane_id] = {
			cwd = cwd_path,
			time = now,
			status = nil,
		}
		return nil
	end

	local branch = header:match("^(.-)%.%.%.") or header
	local ahead = tonumber(header:match("ahead (%d+)")) or 0
	local behind = tonumber(header:match("behind (%d+)")) or 0

	local staged = 0
	local modified = 0
	local untracked = 0

	for line in stdout:gmatch("[^\r\n]+") do
		if line:sub(1, 2) ~= "##" then
			local x = line:sub(1, 1)
			local y = line:sub(2, 2)

			if x == "?" and y == "?" then
				untracked = untracked + 1
			else
				if x ~= " " then
					staged = staged + 1
				end
				if y ~= " " then
					modified = modified + 1
				end
			end
		end
	end

	local status = {
		branch = branch,
		ahead = ahead,
		behind = behind,
		staged = staged,
		modified = modified,
		untracked = untracked,
	}

	git_cache[pane_id] = {
		cwd = cwd_path,
		time = now,
		status = status,
	}

	return status
end

-- =========================================
-- Powerline Status Bar
-- =========================================

wezterm.on("update-status", function(window, pane)
	local cwd_uri = pane:get_current_working_dir()
	local git_cwd = nil

	if cwd_uri then
		if type(cwd_uri) == "userdata" then
			git_cwd = cwd_uri.file_path
		elseif type(cwd_uri) == "string" then
			git_cwd = cwd_uri:gsub("^file://", "")
		end
	end

	local cwd = git_cwd or "~"
	local home = os.getenv("HOME") or ""

	if home ~= "" and cwd:sub(1, #home) == home then
		cwd = "~" .. cwd:sub(#home + 1)
	end

	if #cwd > 38 then
		cwd = "..." .. cwd:sub(-35)
	end

	local left = {
		-- Pop!_OS
		{ Background = { Color = "#a3aed2" } },
		{ Foreground = { Color = "#090c0c" } },
		{ Text = "  Pop!_OS " },

		-- Pop!_OS → 目录过渡
		{ Background = { Color = "#C1CB91" } },
		{ Foreground = { Color = "#A3AED2" } },
		{ Text = "" },

		-- 目录
		{ Background = { Color = "#C1CB91" } },
		{ Foreground = { Color = "#40372D" } },
		{ Text = "  " .. cwd .. " " },
	}

	-- 每次状态栏刷新直接检测 Git，不使用缓存
	local git = get_git_status(git_cwd, pane:pane_id())

	if git then
		-- 目录 → Git 圆角
		table.insert(left, { Background = { Color = "#394260" } })
		table.insert(left, { Foreground = { Color = "#C1CB91" } })
		table.insert(left, { Text = "" })

		local git_text = "  " .. git.branch

		if git.ahead > 0 then
			git_text = git_text .. " ↑ " .. git.ahead
		end

		if git.behind > 0 then
			git_text = git_text .. " ↓ " .. git.behind
		end

		git_text = git_text .. " 󰄬 " .. git.staged .. " 󰏫 " .. git.modified .. " 󰐕 " .. git.untracked .. " "

		table.insert(left, { Background = { Color = "#394260" } })
		table.insert(left, { Foreground = { Color = "#e3e5e5" } })
		table.insert(left, { Text = git_text })

		-- Git 右侧圆角收尾
		table.insert(left, { Background = { Color = "none" } })
		table.insert(left, { Foreground = { Color = "#394260" } })
		table.insert(left, { Text = "" })
	else
		-- 目录 → 外部背景圆角
		table.insert(left, { Background = { Color = "none" } })
		table.insert(left, { Foreground = { Color = "#C1CB91" } })
		table.insert(left, { Text = "" })
	end

	window:set_left_status(wezterm.format(left))

	-- =========================================
	-- Right Status: CPU / RAM / Clock
	-- =========================================
	local cpu = get_cpu_usage()
	local mem_used, mem_total = get_memory_usage()

	local cpu_text = cpu and ("CPU " .. cpu .. "%") or "CPU --"

	local ram_text = "RAM --"

	if mem_used and mem_total then
		ram_text = string.format("RAM %.1f/%.1fGB", mem_used, mem_total)
	end

	window:set_right_status(wezterm.format({
		-- Left rounded corner
		{ Foreground = { Color = "#1d2230" } },
		{ Text = "" },
		-- CPU
		{ Background = { Color = "#1d2230" } },
		{ Foreground = { Color = "#a0a9cb" } },
		{ Text = " 󰻠 " .. cpu_text .. " " },

		-- RAM
		{ Background = { Color = "#1d2230" } },
		{ Foreground = { Color = "#C1CB91" } },
		{ Text = "  " .. ram_text .. " " },

		-- Clock
		{ Background = { Color = "#1d2230" } },
		{ Foreground = { Color = "#a0a9cb" } },
		{ Text = "  " .. wezterm.strftime("%H:%M") .. " " },
	}))
end)

-- =========================================
-- Tab Title Colors
-- =========================================

local tab_colors = {
	{ active = "#769FF0", inactive = "#C5D5F0" },
	{ active = "#91B88A", inactive = "#D0DFCB" },
	{ active = "#D9A45F", inactive = "#EAD5B4" },
	{ active = "#B69ACB", inactive = "#DCCFE7" },
	{ active = "#D58F91", inactive = "#EBCFD0" },
	{ active = "#65AAA5", inactive = "#C3DFDC" },
	{ active = "#C18B62", inactive = "#E4CDB9" },
	{ active = "#8298B8", inactive = "#CBD4E2" },
	{ active = "#A5A85F", inactive = "#D9DAB9" },
	{ active = "#B77D9D", inactive = "#E1C6D4" },
}

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	if tab.tab_index > 10 then
		return {}
	end

	local color = tab_colors[(tab.tab_index % #tab_colors) + 1]

	local bg = tab.is_active and color.active or color.inactive
	local fg = tab.is_active and "#FFFFFF" or "#40372D"

	local title = tab.tab_index == 10 and "…" or tostring(tab.tab_index + 1)

	return {
		{ Background = { Color = "none" } },
		{ Foreground = { Color = bg } },
		{ Text = "" },

		{ Background = { Color = bg } },
		{ Foreground = { Color = fg } },
		{ Text = title },

		{ Background = { Color = "none" } },
		{ Foreground = { Color = bg } },
		{ Text = "" },
	}
end)

-- =========================================
-- Startup
-- =========================================

wezterm.on("gui-startup", function()
	wezterm.mux.spawn_window({
		args = {
			"/usr/bin/zsh",
			"-c",
			"fastfetch; exec /usr/bin/zsh",
		},
	})
end)

wezterm.on("user-var-changed", function(window, pane, name, value)
	if name == "WEZTERM_CWD" then
		window:perform_action(wezterm.action.EmitEvent("update-status"), pane)
	end
end)

-- =========================================
-- Fcitx5: English input in WezTerm
-- =========================================

local saved_fcitx_states = {}

wezterm.on("window-focus-changed", function(window, pane)
	local id = tostring(window:window_id())

	if window:is_focused() then
		local success, stdout = wezterm.run_child_process({
			"fcitx5-remote",
		})

		if success then
			local state = stdout:gsub("%s+", "")
			saved_fcitx_states[id] = state

			if state == "2" then
				wezterm.run_child_process({
					"fcitx5-remote",
					"-c",
				})
			end
		end
	else
		if saved_fcitx_states[id] == "2" then
			wezterm.run_child_process({
				"fcitx5-remote",
				"-o",
			})
		end

		saved_fcitx_states[id] = nil
	end
end)

return config
