-- ═══════════════════════════════════════════════════════════════
--  Dracula — https://draculatheme.com/
--
--  Full Hyprland color layer: raw ramp plus the semantic tokens
--  Hyprland consumes.  Values mirror
--  rofi/themes/palettes/dracula.rasi, waybar/palettes/dracula.css
--  and kitty/themes/palettes/dracula.conf, so all apps share one
--  scheme.
--
--  Colors only: geometry and Hyprland settings belong to
--  themes/base.lua and hyprland.lua.  Consumed through
--  themes/palette.lua; never require this file directly.
-- ═══════════════════════════════════════════════════════════════

local palette = {
    -- Raw palette ------------------------------------------------
    background = "#282a36",
    current    = "#44475a",
    raised     = "#4d5066",
    comment    = "#6272a4",

    foreground = "#f8f8f2",
    fg_dim     = "#e2e2dc",
    white      = "#ffffff",

    cyan   = "#8be9fd",
    green  = "#50fa7b",
    orange = "#ffb86c",
    pink   = "#ff79c6",
    purple = "#bd93f9",
    red    = "#ff5555",
    yellow = "#f1fa8c",
}

-- Semantic tokens — use these in themes/base.lua ----------------
palette.bg            = palette.background  -- window background
palette.bg_alt        = palette.current     -- secondary surface
palette.bg_elevated   = palette.raised      -- raised surface
palette.bg_muted      = palette.comment     -- muted surface

palette.fg            = palette.foreground  -- body text
palette.fg_alt        = palette.fg_dim      -- soft text
palette.fg_bright     = palette.white       -- emphasized text
palette.fg_muted      = palette.comment     -- inactive / hint text

palette.accent        = palette.purple      -- primary accent
palette.accent_alt    = palette.green       -- accent variant
palette.accent_strong = palette.comment     -- deep accent

palette.info          = palette.purple
palette.stroke        = palette.raised      -- borders, dividers
palette.urgent        = palette.red
palette.warning       = palette.yellow
palette.success       = palette.green

return palette
