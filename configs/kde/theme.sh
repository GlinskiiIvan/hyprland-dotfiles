#!/usr/bin/env bash
#
# KDE/Qt theme switcher for Dolphin.
#
# Dolphin is a Qt/KDE application: it reads neither rofi's .rasi files
# nor Neovim's Lua palettes.  It gets its colors from
#
#   * the Qt platform theme (qt6ct), which supplies the QPalette for
#     menus, toolbars and dialogs;
#   * ~/.config/kdeglobals [Colors:*], which KColorScheme uses for
#     Dolphin's own item views and panels.
#
# This script derives both from the selected rofi palette
# (themes/palettes/<name>.rasi), so Dolphin follows the same
# theme switcher as the rest of the desktop.  KDE reads the
# .colors format, qt6ct reads Qt's [ColorScheme] format, so both
# are generated from the same tokens.
#
# Usage:
#   ./theme.sh everforest-dark
#
# Requires the qt6ct package and QT_QPA_PLATFORMTHEME=qt6ct in the
# session environment.  qt6ct watches its config directory and
# reloads the palette a few seconds after the write, so running
# Dolphin windows follow the switch without a restart.
#
set -euo pipefail

rofi_dir="${ROFI_CONFIG_DIR:-${HOME}/.config/rofi}"
palette_dir="${rofi_dir}/themes/palettes"
scheme_dir="${XDG_DATA_HOME:-${HOME}/.local/share}/color-schemes"
qt6ct_dir="${QT6CT_CONFIG_DIR:-${HOME}/.config/qt6ct}"
qt6ct_colors_dir="${qt6ct_dir}/colors"
kdeglobals="${KDE_CONFIG_DIR:-${HOME}/.config}/kdeglobals"

name="${1:-}"
if [[ -z "${name}" ]]; then
  printf 'Usage: %s <palette>\n' "${BASH_SOURCE[0]}" >&2
  exit 2
fi
if [[ ! -f "${palette_dir}/${name}.rasi" ]]; then
  printf 'theme.sh: нет палитры %s\n' "${palette_dir}/${name}.rasi" >&2
  exit 1
fi

mkdir -p "${scheme_dir}" "${qt6ct_colors_dir}"

python3 - "${palette_dir}" "${name}" "${scheme_dir}" "${qt6ct_dir}" "${kdeglobals}" <<'PY'
import re
import sys
from pathlib import Path

palette_dir, selected, scheme_dir, qt6ct_dir, kdeglobals = sys.argv[1:6]
palette_dir = Path(palette_dir)
scheme_dir = Path(scheme_dir)
qt6ct_dir = Path(qt6ct_dir)
qt6ct_colors_dir = qt6ct_dir / "colors"
kdeglobals = Path(kdeglobals)


def atomic_write(path, text):
    """Replace atomically: qt6ct watches the directory, not the file."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text, encoding="utf-8")
    tmp.replace(path)

DISPLAY = {
    "nord": "Nord",
    "gruvbox-dark": "Gruvbox Dark",
    "everforest-dark": "Everforest Dark",
    "dracula": "Dracula",
    "rose-pine": "Rosé Pine",
}


def display_name(slug):
    return DISPLAY.get(slug, slug.replace("-", " ").title())


def load_palette(path):
    """Resolve the rasi raw palette + semantic aliases to #rrggbb."""
    text = re.sub(r"/\*.*?\*/", "", path.read_text(encoding="utf-8"), flags=re.S)
    entries = {}
    for match in re.finditer(r"([A-Za-z0-9_-]+)\s*:\s*([^;]+);", text):
        entries[match.group(1)] = match.group(2).strip()

    def resolve(key, seen=None):
        seen = seen or set()
        if key in seen:
            raise ValueError("cyclic palette reference: " + key)
        value = entries[key]
        alias = re.fullmatch(r"@([A-Za-z0-9_-]+)", value)
        if alias:
            return resolve(alias.group(1), seen | {key})
        if re.fullmatch(r"#[0-9A-Fa-f]{6}", value):
            return value.lower()
        raise ValueError("not a color: %s: %s" % (key, value))

    colors = {}
    for key, value in entries.items():
        if re.fullmatch(r"#[0-9A-Fa-f]{6}", value) or re.fullmatch(
            r"@[A-Za-z0-9_-]+", value
        ):
            colors[key] = resolve(key)
    return colors


def rgb(colors, token):
    value = colors.get(token)
    if not value:
        raise KeyError("palette has no %r token" % token)
    value = value.lstrip("#")
    return "%d,%d,%d" % (
        int(value[0:2], 16),
        int(value[2:4], 16),
        int(value[4:6], 16),
    )


def section(colors, bg, alt, fg, **overrides):
    roles = {
        "BackgroundNormal": bg,
        "BackgroundAlternate": alt,
        "ForegroundNormal": fg,
        "ForegroundInactive": "fg-muted",
        "ForegroundActive": "accent",
        "ForegroundLink": "info",
        "ForegroundVisited": "accent-strong",
        "ForegroundNegative": "urgent",
        "ForegroundNeutral": "warning",
        "ForegroundPositive": "success",
        "DecorationNormal": "stroke",
        "DecorationFocus": "accent",
        "DecorationHover": "accent-alt",
    }
    roles.update(overrides)
    return {role: rgb(colors, token) for role, token in roles.items()}


def build_groups(colors):
    window = section(colors, "bg", "bg-alt", "fg")
    view = section(colors, "bg", "bg-alt", "fg")
    button = section(colors, "bg-elevated", "bg-muted", "fg")
    tooltip = section(colors, "bg-elevated", "bg-muted", "fg-bright")
    complementary = section(colors, "bg-alt", "bg-elevated", "fg")
    header = section(colors, "bg-alt", "bg-muted", "fg")
    selection = section(
        colors,
        "accent",
        "accent-strong",
        "bg",
        ForegroundInactive="bg-alt",
        ForegroundActive="bg",
        ForegroundLink="bg",
        ForegroundVisited="bg",
        ForegroundNegative="bg",
        ForegroundNeutral="bg",
        ForegroundPositive="bg",
    )
    return {
        "Colors:Window": window,
        "Colors:View": view,
        "Colors:Button": button,
        "Colors:Selection": selection,
        "Colors:Tooltip": tooltip,
        "Colors:Complementary": complementary,
        "Colors:Header": header,
    }


def parse_ini(text):
    preamble = []
    sections = []
    current = None
    for line in text.splitlines():
        match = re.fullmatch(r"\s*\[(.+?)\]\s*", line)
        if match:
            current = [match.group(1), []]
            sections.append(current)
        elif current is None:
            preamble.append(line)
        else:
            current[1].append(line)
    return preamble, sections


def upsert(preamble, sections, name, values, replace=False):
    for section_name, body in sections:
        if section_name.lower() != name.lower():
            continue
        if replace:
            body[:] = ["%s=%s" % item for item in values.items()]
        else:
            body[:] = [
                line
                for line in body
                if not (re.match(r"\s*([^=]+?)\s*=", line)
                        and re.match(r"\s*([^=]+?)\s*=", line).group(1).strip() in values)
            ]
            body.extend("%s=%s" % item for item in values.items())
        return
    sections.append([name, ["%s=%s" % item for item in values.items()]])


def render_ini(preamble, sections):
    lines = list(preamble)
    if lines and lines[-1].strip():
        lines.append("")
    for section_name, body in sections:
        lines.append("[%s]" % section_name)
        lines.extend(body)
        lines.append("")
    return "\n".join(lines).rstrip("\n") + "\n"


def write_colors_scheme(path, display, groups):
    lines = [
        "[General]",
        "ColorScheme=%s" % display,
        "Name=%s" % display,
        "shadeSortColumn=true",
        "",
    ]
    for group_name, values in groups.items():
        lines.append("[%s]" % group_name)
        lines.extend("%s=%s" % item for item in values.items())
        lines.append("")
    atomic_write(path, "\n".join(lines).rstrip("\n") + "\n")


def qt6ct_color(colors, token):
    return "#ff" + colors[token].lstrip("#").lower()


def qt6ct_row(colors, disabled=False):
    """QPalette roles in QPalette::ColorRole order (Qt 6.6+)."""
    text = "fg-muted" if disabled else "fg"
    accent = "bg-muted" if disabled else "accent"
    selected_text = "fg-muted" if disabled else "bg"
    return [
        text,                       # WindowText
        "bg-alt",                   # Button
        "bg-elevated",              # Light
        "bg-muted",                 # Midlight
        "bg",                       # Dark
        "bg-muted",                 # Mid
        text,                       # Text
        text,                       # BrightText
        text,                       # ButtonText
        "bg",                       # Base
        "bg",                       # Window
        "bg",                       # Shadow
        accent,                     # Highlight
        selected_text,              # HighlightedText
        "fg-muted" if disabled else "info",
        "fg-muted" if disabled else "accent-strong",
        "bg-alt",                   # AlternateBase
        "bg",                       # NoRole
        "bg-elevated",              # ToolTipBase
        text,                       # ToolTipText
        "fg-muted",                 # PlaceholderText
        accent,                     # Accent
    ]


def write_qt6ct_scheme(path, colors):
    rows = []
    for key, disabled in (
        ("active_colors", False),
        ("inactive_colors", False),
        ("disabled_colors", True),
    ):
        tokens = qt6ct_row(colors, disabled)
        rows.append(key + "=" + ", ".join(qt6ct_color(colors, t) for t in tokens))
    atomic_write(path, "[ColorScheme]\n" + "\n".join(rows) + "\n")


# ── Generate a color scheme for every palette ────────────────────
selected_groups = None
selected_path = None
selected_qt6ct_path = None
for rasi in sorted(palette_dir.glob("*.rasi")):
    slug = rasi.stem
    colors = load_palette(rasi)
    groups = build_groups(colors)
    scheme_path = scheme_dir / ("dsh-%s.colors" % slug)
    write_colors_scheme(scheme_path, display_name(slug), groups)
    qt6ct_path = qt6ct_colors_dir / ("dsh-%s.conf" % slug)
    write_qt6ct_scheme(qt6ct_path, colors)
    if slug == selected:
        selected_groups = groups
        selected_path = scheme_path
        selected_qt6ct_path = qt6ct_path

if selected_path is None:
    sys.exit("theme.sh: could not build scheme for %s" % selected)

selected_display = display_name(selected)

# ── kdeglobals: KColorScheme colors inside Dolphin ──────────────
try:
    preamble, sections = parse_ini(kdeglobals.read_text(encoding="utf-8"))
except FileNotFoundError:
    preamble, sections = [], []
sections[:] = [
    section for section in sections
    if not section[0].lower().startswith("colors:")
]
upsert(preamble, sections, "General", {
    "ColorScheme": selected_display,
    # KDE applications (Dolphin, etc.) launch Terminal=true desktop files
    # through TerminalApplication; Kitty is the starter terminal.
    "TerminalApplication": "kitty",
    "TerminalService": "kitty.desktop",
})
# Keep KColorSchemeManager (created by Dolphin at startup) from
# replacing the palette with its own scheme: a non-empty value that
# matches no installed scheme makes it leave the palette alone, so
# qt6ct owns it and can reload it live when qt6ct.conf changes.
# KColorScheme still reads the [Colors:*] sections below.
upsert(preamble, sections, "UiSettings", {"ColorScheme": "*"})
for group_name, values in selected_groups.items():
    upsert(preamble, sections, group_name, values, replace=True)
atomic_write(kdeglobals, render_ini(preamble, sections))

# ── qt6ct: QPalette for Qt widgets ──────────────────────────────
# Written last, after kdeglobals: qt6ct watches its config directory
# and reloads the palette ~3 s later, which also makes Dolphin
# re-read the KColorScheme colors from kdeglobals.
qt6ct_conf = qt6ct_dir / "qt6ct.conf"
try:
    preamble, sections = parse_ini(qt6ct_conf.read_text(encoding="utf-8"))
except FileNotFoundError:
    preamble, sections = [], []
upsert(preamble, sections, "Appearance", {
    "style": "Fusion",
    "color_scheme_path": str(selected_qt6ct_path),
    "custom_palette": "true",
    "icon_theme": "breeze",
    "standard_dialogs": "default",
})
atomic_write(qt6ct_conf, render_ini(preamble, sections))
PY

if ! command -v qt6ct >/dev/null 2>&1; then
  printf '%s\n' \
    'qt6ct не установлен — Dolphin пока не сможет прочитать палитру.' \
    'Установите: sudo pacman -S qt6ct' >&2
fi

printf 'Qt/KDE палитра: %s\n' "${name}"
