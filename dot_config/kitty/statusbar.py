#!/usr/bin/env python3

import json
import os
import re
import shutil
import subprocess
import time
import unicodedata
import atexit
import signal
import threading
from datetime import datetime

KITTY = shutil.which("kitten") or os.path.expanduser("~/.local/kitty.app/bin/kitten")

# Nerd Font icons, encoded as Unicode escapes
POP = "\uf32a"
FOLDER = "\uf07c"
GIT = "\uf418"
ADDED = "\U000f0704"
MODIFIED = "\U000f03eb"
DELETED = "\U000f0a7a"
UNTRACKED = "\U000f0a4c"
CPU_ICON = "\U000f0ee0"
RAM_ICON = "\uefc5"
GPU_ICON = "\uf2db"
BATTERY_ICON = "\uf240"
CHARGING_ICON = "\uf0e7"
MOUSE_ICON = "\U000f098b"
MOUSE_OFF_ICON = "\U000f037e"
CLOCK = "\uf43a"

POWERLINE_RIGHT = "\ue0b4"
POWERLINE_LEFT = "\ue0b6"

COLORS = {
    "pop": "#A3AED2",
    "dir": "#C1CB91",
    "git": "#394260",
    "right": "#1D2230",
    "text": "#40372D",
    "white": "#E3E5E5",
    "pop_fg": "#090C0C",
    "cpu": "#A0A9CB",
    "gpu": "#91AFC4",
    "ram": "#C1CB91",
    "battery": "#A8B99A",
    "mouse": "#C58EAD",
    "clock": "#D49A78",
    "added": "#A8B99A",
    "modified": "#C4A77A",
    "deleted": "#C58E91",
    "untracked": "#91AFC4",
    "git_icon": "#D49A78",
}

previous_cpu = None
wake_event = threading.Event()
git_cache = {}


def rgb(color):
    color = color.lstrip("#")
    return tuple(int(color[i : i + 2], 16) for i in (0, 2, 4))


def paint(text, fg, bg=None):
    r, g, b = rgb(fg)
    result = f"\033[38;2;{r};{g};{b}m"

    if bg:
        r, g, b = rgb(bg)
        result += f"\033[48;2;{r};{g};{b}m"

    return result + text + "\033[0m"


def separator(fg, bg=None, glyph=POWERLINE_RIGHT):
    return paint(glyph, fg, bg)


def display_width(text):
    text = re.sub(r"\033\[[0-9;]*m", "", text)

    width = 0
    for char in text:
        if unicodedata.east_asian_width(char) in ("F", "W"):
            width += 2
        else:
            width += 1

    return width


def get_active_window():
    socket = os.environ.get("KITTY_LISTEN_ON")
    own_window_id = os.environ.get("KITTY_WINDOW_ID")

    if not socket or not own_window_id:
        return None

    try:
        own_window_id = int(own_window_id)

        result = subprocess.run(
            [KITTY, "@", "--to", socket, "ls"],
            capture_output=True,
            text=True,
            timeout=2,
            check=True,
        )

        os_windows = json.loads(result.stdout)

        for os_window in os_windows:
            for tab in os_window.get("tabs", []):
                windows = tab.get("windows", [])

                owns_tab = any(window.get("id") == own_window_id for window in windows)

                if not owns_tab:
                    continue

                window = next(
                    (
                        w
                        for w in windows
                        if w.get("id") != own_window_id and w.get("is_active")
                    ),
                    None,
                )

                if window is None:
                    window = next(
                        (
                            w
                            for w in windows
                            if w.get("id") != own_window_id and w.get("is_focused")
                        ),
                        None,
                    )

                return window

        return None

    except (subprocess.SubprocessError, OSError, ValueError, KeyError):
        return None


def get_window_cwd(window):
    if not window:
        return os.path.expanduser("~")

    fallback = window.get("cwd") or os.path.expanduser("~")

    try:
        pid = window.get("pid")

        with open(f"/proc/{pid}/stat") as f:
            stat = f.read()

        fields = stat[stat.rfind(")") + 2 :].split()

        tty_nr = int(fields[4])
        tpgid = int(fields[5])

        if tty_nr != 0 and tpgid > 0:
            return os.readlink(f"/proc/{tpgid}/cwd")

    except (OSError, ValueError, IndexError, TypeError):
        pass

    return fallback


def get_cpu_usage():
    global previous_cpu

    try:
        with open("/proc/stat") as f:
            values = list(map(int, f.readline().split()[1:9]))

        total = sum(values)
        idle = values[3] + values[4]
        current = (total, idle)

        if previous_cpu is None:
            previous_cpu = current
            return None

        total_delta = total - previous_cpu[0]
        idle_delta = idle - previous_cpu[1]
        previous_cpu = current

        if total_delta <= 0:
            return None

        return round((1 - idle_delta / total_delta) * 100)

    except (OSError, ValueError, IndexError):
        return None


def get_cpu_temperature():
    hwmon = "/sys/class/hwmon"

    try:
        for device in os.listdir(hwmon):
            path = os.path.join(hwmon, device)

            try:
                with open(os.path.join(path, "name")) as f:
                    if f.read().strip() != "coretemp":
                        continue
            except OSError:
                continue

            for entry in os.listdir(path):
                match = re.fullmatch(r"temp(\d+)_label", entry)
                if not match:
                    continue

                try:
                    with open(os.path.join(path, entry)) as f:
                        label = f.read().strip()

                    if label == "Package id 0":
                        with open(
                            os.path.join(path, f"temp{match.group(1)}_input")
                        ) as f:
                            return round(int(f.read().strip()) / 1000)
                except (OSError, ValueError):
                    continue

    except OSError:
        pass

    return None


def get_memory_usage():
    try:
        with open("/proc/meminfo") as f:
            content = f.read()

        total = int(re.search(r"MemTotal:\s+(\d+)", content).group(1))
        available = int(re.search(r"MemAvailable:\s+(\d+)", content).group(1))

        used_gb = (total - available) / 1024 / 1024
        total_gb = total / 1024 / 1024

        return used_gb, total_gb

    except (OSError, AttributeError, ValueError):
        return None, None


def get_gpu_status():
    nvidia_smi = shutil.which("nvidia-smi")

    if not nvidia_smi:
        return None, None

    try:
        result = subprocess.run(
            [
                nvidia_smi,
                "--query-gpu=utilization.gpu,temperature.gpu",
                "--format=csv,noheader,nounits",
            ],
            capture_output=True,
            text=True,
            timeout=2,
            check=True,
        )

        values = result.stdout.strip().splitlines()[0].split(",")

        usage = round(float(values[0]))
        temperature = round(float(values[1]))

        return usage, temperature

    except (OSError, subprocess.SubprocessError, ValueError, IndexError):
        return None, None


def get_battery_status():
    power_supply = "/sys/class/power_supply"

    try:
        for name in sorted(os.listdir(power_supply)):
            path = os.path.join(power_supply, name)

            try:
                with open(os.path.join(path, "type")) as f:
                    if f.read().strip() != "Battery":
                        continue

                with open(os.path.join(path, "capacity")) as f:
                    capacity = int(f.read().strip())

                with open(os.path.join(path, "status")) as f:
                    status = f.read().strip()

                return capacity, status == "Charging"

            except (OSError, ValueError):
                continue

    except OSError:
        pass

    return None, False


mouse_cache = {
    "time": 0,
    "text": "MOU:--",
}


def get_mouse_battery_status():
    global mouse_cache

    now = time.monotonic()

    # 每 15 秒读取一次，避免频繁调用系统服务
    if now - mouse_cache["time"] < 15:
        return mouse_cache["text"]

    label = "MOU:OFF"

    try:
        # 检查蓝牙连接
        connected = subprocess.run(
            ["bluetoothctl", "devices", "Connected"],
            capture_output=True,
            text=True,
            timeout=2,
            check=True,
        )

        if "MX Master 3S" not in connected.stdout:
            mouse_cache = {"time": now, "text": label}
            return label

        # 查找 UPower 中的 HID++ 电池设备
        devices = subprocess.run(
            ["upower", "-e"],
            capture_output=True,
            text=True,
            timeout=2,
            check=True,
        ).stdout.splitlines()

        for device in devices:
            if "battery_hidpp" not in device:
                continue

            info = subprocess.run(
                ["upower", "-i", device],
                capture_output=True,
                text=True,
                timeout=2,
                check=True,
            ).stdout

            model = re.search(
                r"^\s*model:\s*(.+)$",
                info,
                re.MULTILINE,
            )

            if not model or model.group(1).strip() != "MX Master 3S":
                continue

            percentage = re.search(
                r"^\s*percentage:\s*(\d+)%",
                info,
                re.MULTILINE,
            )

            state = re.search(
                r"^\s*state:\s*(\S+)",
                info,
                re.MULTILINE,
            )

            if percentage:
                value = percentage.group(1)
                battery_state = state.group(1) if state else ""

                if battery_state == "charging":
                    label = f"MOU:{value}% CHG"
                else:
                    label = f"MOU:{value}%"

            else:
                label = "MOU:--"

            break

    except (OSError, subprocess.SubprocessError):
        label = "MOU:--"

    mouse_cache = {
        "time": now,
        "text": label,
    }

    return label


def get_git_status(cwd, window_id):
    if not cwd:
        return None

    now = time.monotonic()
    cached = git_cache.get(window_id)

    if cached and cached["cwd"] == cwd and now - cached["time"] < 3:
        return cached["status"]

    try:
        result = subprocess.run(
            [
                "/usr/bin/git",
                "-C",
                cwd,
                "status",
                "--porcelain=v1",
                "-b",
                "--untracked-files=normal",
            ],
            capture_output=True,
            text=True,
            timeout=3,
        )

        if result.returncode != 0:
            raise RuntimeError("git status failed")

        lines = result.stdout.splitlines()

        if not lines or not lines[0].startswith("## "):
            raise RuntimeError("invalid git status")

        header = lines[0][3:]
        branch = header.split("...", 1)[0]

        ahead_match = re.search(r"ahead (\d+)", header)
        behind_match = re.search(r"behind (\d+)", header)

        added = 0
        modified = 0
        deleted = 0
        untracked = 0

        for line in lines[1:]:
            if len(line) < 2:
                continue

            x, y = line[0], line[1]

            if x == "?" and y == "?":
                untracked += 1
            elif "D" in (x, y):
                deleted += 1
            elif "A" in (x, y):
                added += 1
            elif x != " " or y != " ":
                modified += 1

        status = {
            "branch": branch,
            "ahead": int(ahead_match.group(1)) if ahead_match else 0,
            "behind": int(behind_match.group(1)) if behind_match else 0,
            "added": added,
            "modified": modified,
            "deleted": deleted,
            "untracked": untracked,
        }

    except (
        OSError,
        subprocess.SubprocessError,
        RuntimeError,
        ValueError,
    ):
        status = None

    git_cache[window_id] = {
        "cwd": cwd,
        "time": now,
        "status": status,
    }

    return status



def load_theme_colors():
    try:
        with open(os.path.expanduser('~/.config/kitty/themes/themes.json'), encoding='utf-8') as f:
            data = json.load(f)
        with open(os.path.expanduser('~/.local/state/kitty/theme-state.json'), encoding='utf-8') as f:
            state = json.load(f)
        name = state.get('resolved_theme', state.get('theme', 'Warm-Light'))
        return data['themes'][name]['statusbar']
    except (OSError, ValueError, KeyError, TypeError):
        return COLORS

def build_status():
    global COLORS
    COLORS = load_theme_colors()
    window = get_active_window()

    real_cwd = get_window_cwd(window)

    window_id = window.get("id", 0) if window else 0

    cwd = real_cwd
    home = os.path.expanduser("~")

    if cwd.startswith(home):
        cwd = "~" + cwd[len(home) :]

    if len(cwd) > 38:
        cwd = "..." + cwd[-35:]

    git = get_git_status(real_cwd if window else None, window_id)

    left = [separator(COLORS["pop"], glyph=POWERLINE_LEFT)]

    # Pop!_OS
    left.append(
        paint(
            POP + " Pop!_OS ",
            COLORS["pop_fg"],
            COLORS["pop"],
        )
    )

    # Pop!_OS to directory
    left.append(separator(COLORS["pop"], COLORS["dir"]))

    # Directory
    left.append(
        paint(
            " " + FOLDER + " " + cwd + " ",
            COLORS["text"],
            COLORS["dir"],
        )
    )

    if git:
        left.append(separator(COLORS["dir"], COLORS["git"], POWERLINE_RIGHT))

        left.append(paint(" " + GIT, COLORS["git_icon"], COLORS["git"]))
        left.append(paint(" " + git["branch"], COLORS["white"], COLORS["git"]))

        if git["ahead"] > 0:
            left.append(paint(" ▲" + str(git["ahead"]), "#8FAF83", COLORS["git"]))

        if git["behind"] > 0:
            left.append(paint(" ▼" + str(git["behind"]), "#C77F7D", COLORS["git"]))

        for icon, key in (
            (MODIFIED, "modified"),
            (ADDED, "added"),
            (DELETED, "deleted"),
            (UNTRACKED, "untracked"),
        ):
            left.append(paint(" " + icon, COLORS[key], COLORS["git"]))
            left.append(paint(" " + str(git[key]), COLORS["white"], COLORS["git"]))

        left.append(paint(" ", COLORS["white"], COLORS["git"]))
        left.append(separator(COLORS["git"]))
    else:
        left.append(separator(COLORS["dir"]))

    # CPU, GPU, memory and battery
    cpu = get_cpu_usage()
    cpu_temp = get_cpu_temperature()
    gpu_usage, gpu_temp = get_gpu_status()
    mem_used, mem_total = get_memory_usage()
    battery_capacity, battery_charging = get_battery_status()

    cpu_text = (
        "CPU:"
        + (str(cpu) + "%" if cpu is not None else "--")
        + "/"
        + (str(cpu_temp) + "°C" if cpu_temp is not None else "--")
    )
    gpu_text = (
        "GPU:"
        + (str(gpu_usage) + "%" if gpu_usage is not None else "--")
        + "/"
        + (str(gpu_temp) + "°C" if gpu_temp is not None else "--")
    )
    ram_text = f"RAM:{mem_used:.1f}G" if mem_used is not None else "RAM:--"
    battery_icon = CHARGING_ICON if battery_charging else BATTERY_ICON
    battery_text = (
        str(battery_capacity) + "%"
        if battery_capacity is not None
        else "--"
    )

    mouse_text = get_mouse_battery_status()

    mouse_charging = " CHG" in mouse_text
    mouse_text = mouse_text.replace(" CHG", "")

    if mouse_text == "MOU:OFF":
        mouse_icon = MOUSE_OFF_ICON
    else:
        mouse_icon = MOUSE_ICON

    right = [
        separator(COLORS["right"], glyph=POWERLINE_LEFT),
        paint(
            " " + CPU_ICON + " " + cpu_text + " ",
            COLORS["cpu"],
            COLORS["right"],
        ),
        paint(
            " " + GPU_ICON + " " + gpu_text + " ",
            COLORS["gpu"],
            COLORS["right"],
        ),
        paint(
            " " + RAM_ICON + " " + ram_text + " ",
            COLORS["ram"],
            COLORS["right"],
        ),
        paint(
            " " + battery_icon + " " + battery_text + " ",
            COLORS["battery"],
            COLORS["right"],
        ),
        paint(
            " " + mouse_icon
            + (" " + CHARGING_ICON if mouse_charging else "")
            + " " + mouse_text.replace("MOU:", "") + " ",
            COLORS["mouse"],
            COLORS["right"],
        ),
        paint(
            " " + CLOCK + " " + datetime.now().strftime("%H:%M"),
            COLORS["clock"],
            COLORS["right"],
        ),
        separator(COLORS["right"], glyph=POWERLINE_RIGHT),
    ]

    left_text = "".join(left)

    columns = shutil.get_terminal_size((80, 24)).columns

    right_parts = right[1:-1]

    hide_order = [
        1,  # GPU
        0,  # CPU
        2,  # RAM
        4,  # Mouse
        5,  # Clock
        3,  # Battery (keep as long as possible)
    ]

    def make_right(parts):
        visible = [part for part in parts if part is not None]

        if not visible:
            return ""

        return (
            separator(COLORS["right"], glyph=POWERLINE_LEFT)
            + "".join(visible)
            + separator(COLORS["right"], glyph=POWERLINE_RIGHT)
        )

    right_text = make_right(right_parts)

    for index in hide_order:
        if display_width(left_text) + 1 + display_width(right_text) <= columns:
            break

        right_parts[index] = None
        right_text = make_right(right_parts)

    if display_width(left_text) >= columns:
        return left_text

    if not right_text:
        return left_text

    gap = columns - display_width(left_text) - display_width(right_text)

    return left_text + (" " * max(1, gap)) + right_text


def wake_statusbar(signum, frame):
    wake_event.set()


def main():
    runtime_dir = os.environ.get("XDG_RUNTIME_DIR")
    pid_file = (
        os.path.join(runtime_dir, "kitty-statusbar.pid")
        if runtime_dir else None
    )

    if pid_file:
        with open(pid_file, "w", encoding="ascii") as f:
            f.write(str(os.getpid()))

    def cleanup_pid_file():
        if not pid_file:
            return
        try:
            with open(pid_file, encoding="ascii") as f:
                if f.read().strip() == str(os.getpid()):
                    os.remove(pid_file)
        except OSError:
            pass

    def stop_statusbar(signum, frame):
        cleanup_pid_file()
        raise SystemExit(0)

    atexit.register(cleanup_pid_file)
    signal.signal(signal.SIGTERM, stop_statusbar)
    signal.signal(signal.SIGHUP, stop_statusbar)

    signal.signal(signal.SIGUSR1, wake_statusbar)
    signal.signal(signal.SIGWINCH, wake_statusbar)

    while True:
        wake_event.clear()

        try:
            print(
                "\033[2K\r" + build_status(),
                end="",
                flush=True,
            )
        except Exception:
            pass

        wake_event.wait(3)


if __name__ == "__main__":
    main()
