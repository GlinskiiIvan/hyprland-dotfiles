#!/usr/bin/env bash
#
# Rofi powermenu for the Hyprland session started by SDDM (UWSM).
#
#   lock       hyprlock (SDDM has no session lock of its own)
#   suspend    lock first, then systemctl suspend
#   logout     end the compositor -> SDDM greeter again (uwsm stop)
#   hibernate  lock first, then systemctl hibernate (only if supported)
#   reboot     systemctl reboot
#   shutdown   systemctl poweroff
#
# Reboot/poweroff go through systemd; logind stops/starts SDDM on its own.
# Logout is the only action that must speak to the session manager so the
# display manager gets the seat back.

dir="$HOME/.config/rofi/scripts/powermenu"
theme='style'

# CMDs
lastlogin="$(last "$USER" 2>/dev/null | head -n1 | tr -s ' ' | cut -d' ' -f5-7)"
uptime="$(uptime -p 2>/dev/null | sed 's/up //')"
host="$(uname -n 2>/dev/null || hostname 2>/dev/null)"

hibernate="󰒲"
shutdown="󰐥"
reboot="󰜉"
lock="󰌾"
suspend="󰤄"
logout="󰍃"

yes="󰄬"
no="󰜺"

# Rofi CMD (main menu)
rofi_cmd() {
  rofi -dmenu \
    -p "󰀄 $USER@$host" \
    -mesg "󰋚 Last Login: $lastlogin | 󰅐 Uptime: $uptime" \
    -theme "${dir}/${theme}.rasi"
}

# Rofi CMD (confirmation)
confirm_cmd() {
  local message="${1:-Are you sure?}"
  rofi -theme-str 'window {location: center; anchor: center; fullscreen: false; width: 350px;}' \
    -theme-str 'mainbox {children: [ "message", "listview" ];}' \
    -theme-str 'listview {columns: 2; lines: 1;}' \
    -theme-str 'element-text {horizontal-align: 0.5;}' \
    -theme-str 'textbox {horizontal-align: 0.5;}' \
    -dmenu \
    -p 'Confirmation' \
    -mesg "${message}" \
    -theme "${dir}/${theme}.rasi"
}

confirm_exit() {
  printf '%s\n%s\n' "$yes" "$no" | confirm_cmd "${1:-Are you sure?}"
}

hibernate_supported() { grep -qw disk /sys/power/state 2>/dev/null; }
suspend_supported()  { grep -qw mem  /sys/power/state 2>/dev/null; }

lock_screen() {
  if command -v hyprlock >/dev/null 2>&1; then
    hyprlock -q
  elif command -v loginctl >/dev/null 2>&1; then
    loginctl lock-session
  fi
}

# Lock first and give hyprlock a moment to map, then run the sleep action.
lock_then() {
  if command -v hyprlock >/dev/null 2>&1; then
    hyprlock -q >/dev/null 2>&1 &
    sleep 0.7
  elif command -v loginctl >/dev/null 2>&1; then
    loginctl lock-session >/dev/null 2>&1 || true
  fi
  "$@"
}

# End the Wayland session so SDDM takes the seat back and shows its greeter.
session_logout() {
  if command -v uwsm >/dev/null 2>&1 && { [[ -n "${UWSM_FINALIZE_VARNAMES:-}" ]] || [[ "${DESKTOP_SESSION:-}" == *uwsm* ]]; }; then
    if uwsm stop; then
      return 0
    fi
  fi

  if [[ -n "${XDG_SESSION_ID:-}" ]] && command -v loginctl >/dev/null 2>&1; then
    loginctl terminate-session "${XDG_SESSION_ID}"
    return 0
  fi

  if command -v hyprshutdown >/dev/null 2>&1; then
    hyprshutdown
    return 0
  fi

  hyprctl dispatch 'hl.dsp.exit()' >/dev/null 2>&1 || hyprctl dispatch exit
}

# Pass entries to rofi dmenu.
run_rofi() {
  local entries=("$lock")
  suspend_supported && entries+=("$suspend")
  entries+=("$logout")
  hibernate_supported && entries+=("$hibernate")
  entries+=("$reboot" "$shutdown")
  printf '%s\n' "${entries[@]}" | rofi_cmd
}

# Confirm and execute.
run_cmd() {
  local action="$1" prompt="$2" selected
  selected="$(confirm_exit "$prompt")"
  if [[ "$selected" != "$yes" ]]; then
    exit 0
  fi

  case "$action" in
    suspend)   lock_then systemctl suspend ;;
    hibernate) lock_then systemctl hibernate ;;
    reboot)    systemctl reboot ;;
    shutdown)  systemctl poweroff ;;
    logout)    session_logout ;;
  esac
}

chosen="$(run_rofi)"
case "${chosen}" in
  "$lock")      lock_screen ;;
  "$suspend")   run_cmd suspend   "Suspend?" ;;
  "$hibernate") run_cmd hibernate "Hibernate?" ;;
  "$reboot")    run_cmd reboot    "Reboot?" ;;
  "$shutdown")  run_cmd shutdown  "Power off?" ;;
  "$logout")    run_cmd logout    "Log out to SDDM?" ;;
esac
