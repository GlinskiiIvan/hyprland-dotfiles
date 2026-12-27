-- ═══════════════════════════════════════════════════════════════
--  Gruvbox Dark — https://github.com/morhetz/gruvbox
--
--  Full Neovim color layer: raw Gruvbox ramp, the semantic tokens
--  shared with the other configs, and the syntax accents the
--  highlight layer consumes.  Values mirror
--  hypr/themes/palettes/gruvbox-dark.lua,
--  rofi/themes/palettes/gruvbox-dark.rasi,
--  waybar/palettes/gruvbox-dark.css and
--  kitty/themes/palettes/gruvbox-dark.conf, so all apps share one
--  scheme.
--
--  Colors only: every highlight group lives in themes/base.lua.
--  Consumed through themes/palette.lua; never require this file
--  directly.
-- ═══════════════════════════════════════════════════════════════

local palette = {
    -- Raw palette ------------------------------------------------
    dark0  = "#282828",
    dark1  = "#3c3836",
    dark2  = "#504945",
    dark3  = "#665c54",
    dark4  = "#7c6f64",

    gray = "#928374",

    light0 = "#fbf1c7",
    light1 = "#ebdbb2",
    light2 = "#d5c4a1",
    light3 = "#bdae93",
    light4 = "#a89984",

    red           = "#cc241d",
    red_bright    = "#fb4934",
    green         = "#98971a",
    green_bright  = "#b8bb26",
    yellow        = "#d79921",
    yellow_bright = "#fabd2f",
    blue          = "#458588",
    blue_bright   = "#83a598",
    purple        = "#b16286",
    purple_bright = "#d3869b",
    aqua          = "#689d6a",
    aqua_bright   = "#8ec07c",
    orange        = "#d65d0e",
    orange_bright = "#fe8019",
}

-- Semantic tokens — use these in themes/base.lua ----------------
palette.bg            = palette.dark0   -- window background
palette.bg_alt        = palette.dark1   -- secondary surface
palette.bg_elevated   = palette.dark2   -- raised surface
palette.bg_muted      = palette.dark3   -- muted surface

palette.fg            = palette.light1  -- body text
palette.fg_alt        = palette.light2  -- soft text
palette.fg_bright     = palette.light0  -- emphasized text
palette.fg_muted      = palette.light4  -- comments / hint text

palette.accent        = palette.yellow_bright -- primary accent
palette.accent_alt    = palette.aqua_bright   -- accent variant
palette.accent_strong = palette.orange        -- deep accent

palette.info          = palette.blue_bright
palette.stroke        = palette.dark2   -- borders, dividers
palette.urgent        = palette.red_bright
palette.warning       = palette.yellow_bright
palette.success       = palette.green_bright

-- Syntax accents — the highlight layer reads these names ---------
palette.red    = palette.red_bright
palette.orange = palette.orange_bright
palette.yellow = palette.yellow_bright
palette.green  = palette.green_bright
palette.cyan   = palette.aqua_bright
palette.blue   = palette.blue_bright
palette.purple = palette.purple_bright

return palette
