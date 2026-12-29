#!/usr/bin/env bash
#
# Rofi screenshot menu for Hyprland.
#   full screen  -> full.sh
#   region       -> hyprshot -m region
#   window       -> window.sh

set -euo pipefail

dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
shotdir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"

full="󰹑"
region="󰒉"
window="󰖱"

chosen="$(
  printf '%s\n%s\n%s\n' "$full" "$region" "$window" |
    rofi -dmenu -i -no-custom -p "Скриншот" \
      -mesg "Сохранение: $shotdir" \
      -theme "${dir}/style.rasi"
)" || exit 0
[[ -n "$chosen" ]] || exit 0

mkdir -p "$shotdir"

case "$chosen" in
  "$full")
    "${dir}/full.sh"
    ;;
  "$region")
    hyprshot -m region -o "$shotdir"
    ;;
  "$window")
    "${dir}/window.sh"
    ;;
esac
