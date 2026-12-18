from kitty.tab_bar import as_rgb, color_as_int


PALETTES = [
    "#74432F",  # Terracotta
    "#4D633F",  # Olive
    "#49627F",  # Slate Blue
    "#604B6C",  # Lavender
    "#80652F",  # Antique Gold
    "#37665F",  # Teal
]

TEXT_COLOR = "#FFF8EF"
TAB_WIDTH = 18


def rgb(value):
    return as_rgb(color_as_int(int(value.lstrip("#"), 16)))


def draw_tab(
    draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
):
    default_bg = as_rgb(color_as_int(draw_data.default_bg))
    bg = rgb(PALETTES[(tab.tab_id - 1) % len(PALETTES)])
    fg = rgb(TEXT_COLOR if tab.is_active else "#C8C0B2")

    marker = "" if tab.is_active else ""
    title = tab.title

    content_width = TAB_WIDTH - 4
    title_width = content_width - 2

    if len(title) > title_width:
        parts = title.rstrip("/").split("/")
        suffix = ""

        for part in reversed(parts):
            candidate = part if not suffix else part + "/" + suffix
            if len("../" + candidate) > title_width:
                break
            suffix = candidate

        title = "../" + suffix
    label = f"{marker} {title}".ljust(content_width)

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
