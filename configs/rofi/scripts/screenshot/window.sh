#!/usr/bin/env bash
#
# Choose a window and screenshot it.
#
# This mirrors the window mode of hyprshot, but excludes clients without a
# numeric workspace id (special workspaces), which currently breaks the jq
# filter in hyprshot 1.3.0.

set -euo pipefail

shotdir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"

active_ids="$(hyprctl -j monitors | jq -c '[.[] | .activeWorkspace.id]')"
special_names="$(hyprctl -j monitors | jq -c '[.[] | .specialWorkspace.name // empty]')"

boxes="$(
  hyprctl -j clients | jq -r \
    --argjson active "$active_ids" \
    --argjson special "$special_names" '
      .[]
      | select(
          ((.workspace.id != null) and ((.workspace.id as $w | $active | index($w)) != null))
          or
          ((.workspace.name != null) and ((.workspace.name as $n | $special | index($n)) != null))
        )
      | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"
    '
)"

if [[ -z "$boxes" ]]; then
  if command -v notify-send >/dev/null 2>&1; then
    notify-send -a Screenshot "Screenshot" "No visible windows to capture"
  fi
  exit 0
fi

geometry="$(printf '%s\n' "$boxes" | slurp -r)" || exit 0
[[ -n "$geometry" ]] || exit 0

mkdir -p "$shotdir"
file="$shotdir/window-$(date +%Y-%m-%d_%H-%M-%S).png"
grim -g "$geometry" "$file"
wl-copy --type image/png < "$file"

if command -v notify-send >/dev/null 2>&1; then
  notify-send -a Screenshot -i "$file" "Screenshot saved" "Saved in <i>$file</i>"
fi
