-- Load the shared desktop palette as Neovim's colorscheme.
--
-- LazyVim takes a function here; themes/init.lua translates the
-- active palette in lua/themes/palette.lua into highlight groups.
-- The same file is switched by the rofi theme switcher and watched
-- at runtime, so Neovim follows the desktop theme.
return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("themes").load()
      end,
    },
  },
}
