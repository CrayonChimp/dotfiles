import sys
import unicodedata
from pathlib import Path

from kitty.tab_bar import as_rgb, color_as_int

_CONFIG_DIR = Path(__file__).resolve().parent
if str(_CONFIG_DIR) not in sys.path:
    sys.path.insert(0, str(_CONFIG_DIR))

from theme_common import load_section  # noqa: E402

TAB_WIDTH = 18


def load_theme_palette():
    return load_section("tab_bar")


def rgb(value):
    return as_rgb(color_as_int(int(value.lstrip("#"), 16)))


def char_width(char):
    if unicodedata.combining(char):
        return 0

    return 2 if unicodedata.east_asian_width(char) in ("F", "W") else 1


def display_width(text):
    return sum(char_width(char) for char in text)


def truncate_width(text, max_width):
    result = []
    width = 0

    for char in text:
        cw = char_width(char)
        if width + cw > max_width:
            break
        result.append(char)
        width += cw

    return "".join(result)


def draw_tab(
    draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
):
    default_bg = as_rgb(color_as_int(draw_data.default_bg))
    palette = load_theme_palette()
    palettes = palette["palettes"]
    bg = rgb(palettes[(tab.tab_id - 1) % len(palettes)])
    fg = rgb(palette["text"] if tab.is_active else palette["inactive_text"])

    marker = "" if tab.is_active else ""
    title = tab.title

    content_width = TAB_WIDTH - 4
    prefix = marker + " "
    title_width = max(0, content_width - display_width(prefix))

    if display_width(title) > title_width:
        parts = title.rstrip("/").split("/")
        suffix = ""

        for part in reversed(parts):
            candidate = part if not suffix else part + "/" + suffix
            if display_width("../" + candidate) > title_width:
                break
            suffix = candidate

        title = "../" + suffix

    title = truncate_width(title, title_width)
    label = prefix + title
    label += " " * max(0, content_width - display_width(label))

    # 左侧圆角
    screen.cursor.bg = default_bg
    screen.cursor.fg = bg
    screen.draw("")

    # 固定宽度标签主体
    screen.cursor.bg = bg
    screen.cursor.fg = fg
    screen.draw(" " + label + " ")

    # 右侧圆角
    screen.cursor.bg = default_bg
    screen.cursor.fg = bg
    screen.draw("")

    # 标签间隔
    screen.cursor.bg = default_bg
    screen.cursor.fg = default_bg
    screen.draw(" ")

    return screen.cursor.x
