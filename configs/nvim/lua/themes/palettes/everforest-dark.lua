-- ═══════════════════════════════════════════════════════════════
--  Everforest Dark (medium) — https://github.com/sainnhe/everforest
--
--  Full Neovim color layer: raw Everforest ramp, the semantic
--  tokens shared with the other configs, and the syntax accents
--  the highlight layer consumes.  Values mirror
--  hypr/themes/palettes/everforest-dark.lua,
--  rofi/themes/palettes/everforest-dark.rasi,
--  waybar/palettes/everforest-dark.css and
--  kitty/themes/palettes/everforest-dark.conf, so all apps share
--  one scheme.
--
--  Colors only: every highlight group lives in themes/base.lua.
--  Consumed through themes/palette.lua; never require this file
--  directly.
-- ═══════════════════════════════════════════════════════════════

local palette = {
    -- Raw palette ------------------------------------------------
    bg_dim = "#232a2e",
    bg0    = "#2d353b",
    bg1    = "#343f44",
    bg2    = "#3d484d",
    bg3    = "#475258",
    bg4    = "#4f585e",
    bg5    = "#56635f",

    fg     = "#d3c6aa",
    fg_dim = "#c9bda3",
    fg_hi  = "#e6e2cc",

    grey0 = "#7a8478",
    grey1 = "#859289",
    grey2 = "#9da9a0",

    red    = "#e67e80",
    orange = "#e69875",
    yellow = "#dbbc7f",
    green  = "#a7c080",
    aqua   = "#83c092",
    blue   = "#7fbbb3",
    purple = "#d699b6",
}

-- Semantic tokens — use these in themes/base.lua ----------------
palette.bg            = palette.bg0   -- window background
palette.bg_alt        = palette.bg1   -- secondary surface
palette.bg_elevated   = palette.bg2   -- raised surface
palette.bg_muted      = palette.bg3   -- muted surface

palette.fg            = palette.fg      -- body text
palette.fg_alt        = palette.fg_dim  -- soft text
palette.fg_bright     = palette.fg_hi   -- emphasized text
palette.fg_muted      = palette.grey1   -- comments / hint text

palette.accent        = palette.aqua   -- primary accent
palette.accent_alt    = palette.green  -- accent variant
palette.accent_strong = palette.bg5    -- deep accent

palette.info          = palette.blue
palette.stroke        = palette.bg3    -- borders, dividers
palette.urgent        = palette.red
palette.warning       = palette.yellow
palette.success       = palette.green

-- Syntax accents — the highlight layer reads these names ---------
palette.red    = palette.red
palette.orange = palette.orange
palette.yellow = palette.yellow
palette.green  = palette.green
palette.cyan   = palette.aqua
palette.blue   = palette.blue
palette.purple = palette.purple

return palette
