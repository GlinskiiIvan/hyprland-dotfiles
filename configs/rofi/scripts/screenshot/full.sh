#!/usr/bin/env bash
#
# Full-screen screenshot for Hyprland.

set -euo pipefail

shotdir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$shotdir"

file="$shotdir/screenshot-$(date +%Y-%m-%d_%H-%M-%S).png"
grim "$file"
wl-copy --type image/png < "$file"

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a Screenshot -i "$file" "Screenshot saved" \
    "Saved in <i>$file</i> and copied to the clipboard."
fi
