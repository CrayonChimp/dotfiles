import json
from pathlib import Path

HOME = Path.home()
THEMES_FILE = HOME / ".config/kitty/themes/themes.json"
STATE_FILE = HOME / ".local/state/kitty/theme-state.json"

# Single fallback used only if themes.json / theme-state.json cannot be read.
FALLBACKS = {
    "statusbar": {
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
        "ahead": "#8FAF83",
        "behind": "#C77F7D",
    },
    "tab_bar": {
        "palettes": [
            "#74432F",
            "#4D633F",
            "#49627F",
            "#604B6C",
            "#80652F",
            "#37665F",
        ],
        "text": "#FFF8EF",
        "inactive_text": "#C8C0B2",
    },
}

_cache = {"key": None, "theme": None, "loaded": False}


def _mtime(path):
    try:
        return path.stat().st_mtime_ns
    except OSError:
        return None


def _load_theme():
    key = (_mtime(THEMES_FILE), _mtime(STATE_FILE))

    if _cache["loaded"] and _cache["key"] == key:
        return _cache["theme"]

    theme = None

    try:
        data = json.loads(THEMES_FILE.read_text(encoding="utf-8"))
        state = json.loads(STATE_FILE.read_text(encoding="utf-8"))
        name = state.get("resolved_theme", state.get("theme", "Warm-Light"))
        theme = data["themes"][name]
    except (OSError, ValueError, KeyError, TypeError):
        theme = None

    _cache.update(key=key, theme=theme, loaded=True)

    return theme


def load_section(section):
    theme = _load_theme()

    if isinstance(theme, dict) and isinstance(theme.get(section), dict):
        return theme[section]

    return FALLBACKS[section]
