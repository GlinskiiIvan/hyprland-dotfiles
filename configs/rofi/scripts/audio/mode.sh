#!/usr/bin/env bash
#
# Rofi script-mode provider for the audio menu.
#
# Direction comes from AUDIO_MODE on the first call (set by main.sh),
# then persists across reloads via the `data` header option (ROFI_DATA).
#
# Rows carry an `info` action:
#   mode:output / mode:input   switch the active tab
#   vol:+5 / vol:-5            adjust the default device volume
#   mute                       toggle the default device mute
#   set:<name>                 make <name> the default device
#   quit                       close the menu (prints nothing)
#
# After any action the menu is re-printed, so rofi reloads in place.

set -euo pipefail

state="${ROFI_DATA:-${AUDIO_MODE:-output}}"
case "${state}" in
  input|source|mic) KIND="source" ;;
  *)                KIND="sink" ;;
esac

# A tab switch changes KIND before the pactl command set is built.
action="${ROFI_INFO:-}"
case "${action}" in
  mode:output) KIND="sink" ;;
  mode:input)  KIND="source" ;;
esac

if [[ "${KIND}" == "sink" ]]; then
  title="Output"
  default_get="pactl get-default-sink"
  default_set="pactl set-default-sink"
  vol_get="pactl get-sink-volume @DEFAULT_SINK@"
  vol_set="pactl set-sink-volume @DEFAULT_SINK@"
  mute_get="pactl get-sink-mute @DEFAULT_SINK@"
  mute_set="pactl set-sink-mute @DEFAULT_SINK@"
  list_cmd="pactl list sinks"
  drop_monitor="0"
else
  title="Input"
  default_get="pactl get-default-source"
  default_set="pactl set-default-source"
  vol_get="pactl get-source-volume @DEFAULT_SOURCE@"
  vol_set="pactl set-source-volume @DEFAULT_SOURCE@"
  mute_get="pactl get-source-mute @DEFAULT_SOURCE@"
  mute_set="pactl set-source-mute @DEFAULT_SOURCE@"
  list_cmd="pactl list sources"
  drop_monitor="1"
fi

command -v pactl >/dev/null 2>&1 || { printf '\0message\x1fpactl not found\n'; exit 1; }

default_name() { ${default_get} 2>/dev/null || true; }

volume_pct() { ${vol_get} 2>/dev/null | grep -oE '[0-9]+%' | head -n1 | tr -d '%' || true; }

is_muted() { [[ "$(${mute_get} 2>/dev/null)" == *"yes"* ]]; }

# Emits "name<TAB>description" lines.
list_devices() {
  ${list_cmd} | awk -v drop="${drop_monitor}" '
    /^(Sink|Source) #/ { if (name) { if (!(drop=="1" && name ~ /\.monitor$/)) print name "\t" desc } name=""; desc="" }
    /^[[:space:]]*Name:/ { name=$2 }
    /^[[:space:]]*Description:/ { sub(/^[[:space:]]*Description:[[:space:]]*/, ""); desc=$0 }
    END { if (name) { if (!(drop=="1" && name ~ /\.monitor$/)) print name "\t" desc } }
  '
}

device_icon() {
  [[ "$1" == "source" ]] && { printf '󰍬'; return; }
  case "$2" in
    *HDMI*|*hdmi*) printf '󰍹' ;;
    *USB*|*usb*)   printf '󰌉' ;;
    *)             printf '󰋋' ;;
  esac
}

print_menu() {
  local def vol muted def_desc name desc
  def="$(default_name)"
  vol="$(volume_pct)"; [[ -z "${vol}" ]] && vol="?"
  muted="no"; is_muted && muted="yes"

  def_desc=""
  while IFS=$'\t' read -r name desc; do
    [[ -n "${name}" ]] || continue
    [[ "${name}" == "${def}" ]] && def_desc="${desc}"
  done < <(list_devices)
  [[ -z "${def_desc}" ]] && def_desc="${def}"

  local muted_txt=""
  [[ "${muted}" == "yes" ]] && muted_txt=" · muted"

  printf '\0keep-selection\x1ftrue\n'
  printf '\0data\x1f%s\n' "${KIND}"
  printf '\0message\x1f%s · %s · %s%%%s\n' "${title}" "${def_desc}" "${vol}" "${muted_txt}"

  # Direction tabs
  if [[ "${KIND}" == "sink" ]]; then
    printf '✓  󰋋 Output\0info\x1fmode:output\n'
    printf '󰍬 Input\0info\x1fmode:input\n'
  else
    printf '󰋋 Output\0info\x1fmode:output\n'
    printf '✓  󰍬 Input\0info\x1fmode:input\n'
  fi
  printf '──────────────────\0nonselectable\x1ftrue\n'

  printf '󰕾  Volume +5%%\0info\x1fvol:+5\n'
  printf '󰖀  Volume -5%%\0info\x1fvol:-5\n'

  if [[ "${muted}" == "yes" ]]; then
    if [[ "${KIND}" == "sink" ]]; then printf '󰕾  Unmute\0info\x1fmute\n'; else printf '󰍬  Unmute\0info\x1fmute\n'; fi
  else
    if [[ "${KIND}" == "sink" ]]; then printf '󰖁  Mute\0info\x1fmute\n'; else printf '󰍭  Mute\0info\x1fmute\n'; fi
  fi

  printf '──────────────────\0nonselectable\x1ftrue\n'

  while IFS=$'\t' read -r name desc; do
    [[ -n "${name}" ]] || continue
    local mark=""
    [[ "${name}" == "${def}" ]] && mark="✓  "
    printf '%s%s %s\0info\x1fset:%s\n' "${mark}" "$(device_icon "${KIND}" "${desc}")" "${desc}" "${name}"
  done < <(list_devices)

  printf '󰗼  Quit\0info\x1fquit\n'
}

# First call: print the menu.
if [[ -z "${action}" ]]; then
  print_menu
  exit 0
fi

# Selection: apply the action, then re-print (rofi reloads).
case "${action}" in
  quit)              exit 0 ;;
  mode:output|mode:input) : ;;   # KIND already switched
  vol:*)             ${vol_set} "${action#vol:}%" >/dev/null 2>&1 || true ;;
  mute)              ${mute_set} toggle >/dev/null 2>&1 || true ;;
  set:*)             ${default_set} "${action#set:}" >/dev/null 2>&1 || true ;;
  *)                 exit 0 ;;
esac

print_menu
exit 0
