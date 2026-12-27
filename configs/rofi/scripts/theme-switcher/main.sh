#!/usr/bin/env bash

## Rofi: theme switcher (rofi + Waybar + Kitty + Hyprland + Hyprlock + Neovim + Dolphin + Zen + SDDM palette picker)

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec rofi \
  -show rofi-themes \
  -modi "rofi-themes:${dir}/mode.sh" \
  -theme "${dir}/style.rasi" \
  -show-icons \
  -no-custom
