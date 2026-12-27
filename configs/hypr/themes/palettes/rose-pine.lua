-- ═══════════════════════════════════════════════════════════════
--  Rosé Pine (main) — https://rosepinetheme.com/
--
--  Full Hyprland color layer: raw ramp plus the semantic tokens
--  Hyprland consumes.  Values mirror
--  rofi/themes/palettes/rose-pine.rasi,
--  waybar/palettes/rose-pine.css and
--  kitty/themes/palettes/rose-pine.conf, so all apps share one
--  scheme.
--
--  Colors only: geometry and Hyprland settings belong to
--  themes/base.lua and hyprland.lua.  Consumed through
--  themes/palette.lua; never require this file directly.
-- ═══════════════════════════════════════════════════════════════

local palette = {
    -- Raw palette ------------------------------------------------
    base          = "#191724",
    surface       = "#1f1d2e",
    overlay       = "#26233a",
    highlight_med = "#403d52",
    highlight_hi  = "#524f67",

    text   = "#e0def4",
    subtle = "#908caa",
    muted  = "#6e6a86",

    love = "#eb6f92",
    gold = "#f6c177",
    rose = "#ebbcba",
    pine = "#31748f",
    foam = "#9ccfd8",
    iris = "#c4a7e7",
}

-- Semantic tokens — use these in themes/base.lua ----------------
palette.bg            = palette.base          -- window background
palette.bg_alt        = palette.surface       -- secondary surface
palette.bg_elevated   = palette.overlay       -- raised surface
palette.bg_muted      = palette.highlight_med -- muted surface

palette.fg            = palette.text    -- body text
palette.fg_alt        = palette.subtle  -- soft text
palette.fg_bright     = palette.text    -- emphasized text
palette.fg_muted      = palette.muted   -- inactive / hint text

palette.accent        = palette.rose    -- primary accent
palette.accent_alt    = palette.love    -- accent variant
palette.accent_strong = palette.muted   -- deep accent

palette.info          = palette.iris
palette.stroke        = palette.highlight_med  -- borders, dividers
palette.urgent        = palette.love
palette.warning       = palette.gold
palette.success       = palette.foam

return palette
