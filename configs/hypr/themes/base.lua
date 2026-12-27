-- ═══════════════════════════════════════════════════════════════
--  Hyprland color layer.
--
--  Translates the active palette's semantic tokens into the color
--  values Hyprland expects.  Imports themes/palette.lua (the
--  palette switch), so never import a palette directly.
--
--  Colors only: geometry, animations and every other Hyprland
--  setting live in hyprland.lua.
-- ═══════════════════════════════════════════════════════════════

local p = require("themes.palette")

return {
    -- general.col.active_border / inactive_border
    active_border = {
        colors = { p.accent .. "ee", p.accent_alt .. "ee" },
        angle = 45,
    },
    inactive_border = p.bg_muted .. "aa",

    -- decoration.shadow.color
    shadow = p.bg .. "ee",
}
