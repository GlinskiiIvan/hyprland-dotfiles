-- ═══════════════════════════════════════════════════════════════
--  Rosé Pine (main) — https://rosepinetheme.com/
--
--  Full Neovim color layer: raw Rosé Pine ramp, the semantic
--  tokens shared with the other configs, and the syntax accents
--  the highlight layer consumes.  Values mirror
--  hypr/themes/palettes/rose-pine.lua,
--  rofi/themes/palettes/rose-pine.rasi,
--  waybar/palettes/rose-pine.css and
--  kitty/themes/palettes/rose-pine.conf, so all apps share one
--  scheme.
--
--  Colors only: every highlight group lives in themes/base.lua.
--  Consumed through themes/palette.lua; never require this file
--  directly.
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
palette.fg_muted      = palette.muted   -- comments / hint text

palette.accent        = palette.rose    -- primary accent
palette.accent_alt    = palette.love    -- accent variant
palette.accent_strong = palette.muted   -- deep accent

palette.info          = palette.iris
palette.stroke        = palette.highlight_med  -- borders, dividers
palette.urgent        = palette.love
palette.warning       = palette.gold
palette.success       = palette.foam

-- Syntax accents — the highlight layer reads these names ---------
-- Rosé Pine has no green/orange of its own; mirror Kitty's ANSI
-- mapping, where green is foam (the success color), blue is iris
-- and magenta is love.
palette.red    = palette.love
palette.orange = palette.gold
palette.yellow = palette.gold
palette.green  = palette.foam
palette.cyan   = palette.foam
palette.blue   = palette.iris
palette.purple = palette.love

return palette
