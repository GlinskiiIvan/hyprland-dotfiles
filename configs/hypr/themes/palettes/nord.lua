-- ═══════════════════════════════════════════════════════════════
--  Nord — https://www.nordtheme.com/
--
--  Full Hyprland color layer: raw Nord ramp plus the semantic
--  tokens Hyprland consumes.  Values mirror
--  rofi/themes/palettes/nord.rasi, waybar/palettes/nord.css and
--  kitty/themes/palettes/nord.conf, so all apps share one scheme.
--
--  Colors only: geometry and Hyprland settings belong to
--  themes/base.lua and hyprland.lua.  Consumed through
--  themes/palette.lua; never require this file directly.
-- ═══════════════════════════════════════════════════════════════

local palette = {
    -- Raw palette ------------------------------------------------
    nord0  = "#2e3440",
    nord1  = "#3b4252",
    nord2  = "#434c5e",
    nord3  = "#4c566a",

    nord4  = "#d8dee9",
    nord5  = "#e5e9f0",
    nord6  = "#eceff4",

    nord7  = "#8fbcbb",
    nord8  = "#88c0d0",
    nord9  = "#81a1c1",
    nord10 = "#5e81ac",

    nord11 = "#bf616a",
    nord12 = "#d08770",
    nord13 = "#ebcb8b",
    nord14 = "#a3be8c",
    nord15 = "#b48ead",
}

-- Semantic tokens — use these in themes/base.lua ----------------
palette.bg            = palette.nord0   -- window background
palette.bg_alt        = palette.nord1   -- secondary surface
palette.bg_elevated   = palette.nord2   -- raised surface
palette.bg_muted      = palette.nord3   -- muted surface

palette.fg            = palette.nord4   -- body text
palette.fg_alt        = palette.nord5   -- soft text
palette.fg_bright     = palette.nord6   -- emphasized text
palette.fg_muted      = palette.nord3   -- inactive / hint text

palette.accent        = palette.nord8   -- primary accent
palette.accent_alt    = palette.nord7   -- accent variant
palette.accent_strong = palette.nord10  -- deep accent

palette.info          = palette.nord9
palette.stroke        = palette.nord2   -- borders, dividers
palette.urgent        = palette.nord11
palette.warning       = palette.nord13
palette.success       = palette.nord14

return palette
