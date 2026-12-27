#!/usr/bin/env bash
#
# Rofi script-mode provider for the Bluetooth menu.
#
# Rows carry an `info` action:
#   power / scan / pairable   toggle adapter state
#   refresh                   re-read the device list
#   toggle:<mac>              connect (pair first if needed) / disconnect
#   quit                      close the menu
#
# Actions that talk to BlueZ run in the background when they can block;
# the script polls the resulting state and only then re-prints, so the
# reloaded menu never shows stale values.

set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

command -v bluetoothctl >/dev/null 2>&1 || { printf '\0message\x1fbluetoothctl not found\n'; exit 1; }

# ---- reads ----------------------------------------------------------
adapter_alias() { timeout 3 bluetoothctl show 2>/dev/null | awk -F': ' '/^[[:space:]]*Alias:/{print $2; exit}' || true; }

# NOTE: grep -q closes the pipe as soon as it matches; with `pipefail`
# the upstream bluetoothctl then dies on SIGPIPE and the whole pipeline
# reports failure. Always buffer the command output first.
show_has() {
  local out
  out="$(timeout 3 bluetoothctl show 2>/dev/null || true)"
  grep -q "$1" <<< "$out"
}
is_powered()  { show_has '^[[:space:]]*Powered: yes'; }
is_scanning() { show_has '^[[:space:]]*Discovering: yes'; }
is_pairable() { show_has '^[[:space:]]*Pairable: yes'; }

info_has() {
  local out
  out="$(timeout 4 bluetoothctl info "$1" 2>/dev/null || true)"
  grep -q "$2" <<< "$out"
}
bt_connected() { info_has "$1" '^[[:space:]]*Connected: yes'; }
bt_paired()    { info_has "$1" '^[[:space:]]*Paired: yes'; }

wait_for() {  # wait_for <fn> <mac> <seconds>
  local fn="$1" mac="$2" limit="$3" i
  for (( i = 0; i < limit * 2; i++ )); do
    "$fn" "$mac" && return 0
    sleep 0.5
  done
  return 1
}

notify() {
  command -v notify-send >/dev/null 2>&1 || return 0
  notify-send -a rofi "Bluetooth" "$*" >/dev/null 2>&1 || true
}

device_label() {
  local info n
  info="$(timeout 4 bluetoothctl info "$1" 2>/dev/null || true)"
  n="$(sed -n 's/^[[:space:]]*Alias: //p' <<< "$info" | head -n1)"
  [[ -z "$n" ]] && n="$(sed -n 's/^[[:space:]]*Name: //p' <<< "$info" | head -n1)"
  [[ -z "$n" ]] && n="$1"
  printf '%s' "$n"
}

# Emits "MAC<TAB>name" lines.
list_devices() {
  timeout 5 bluetoothctl devices 2>/dev/null | awk '{
    mac = $2; $1 = ""; $2 = ""; sub(/^[ \t]+/, "");
    if (mac ~ /^[0-9A-Fa-f:]{17}$/) print mac "\t" $0;
  }'
}

# Emits "display<TAB>connected<TAB>paired<TAB>trusted<TAB>icon".
device_info() {
  timeout 5 bluetoothctl info "$1" 2>/dev/null | awk -F': ' '
    /^[[:space:]]*Name:/      { name=$2 }
    /^[[:space:]]*Alias:/     { alias=$2 }
    /^[[:space:]]*Connected:/ { conn=$2 }
    /^[[:space:]]*Paired:/    { paired=$2 }
    /^[[:space:]]*Trusted:/   { trusted=$2 }
    /^[[:space:]]*Icon:/      { icon=$2 }
    END {
      d = (alias != "" ? alias : name)
      printf "%s\t%s\t%s\t%s\t%s\n", d, (conn==""?"-":conn), (paired==""?"-":paired), (trusted==""?"-":trusted), (icon==""?"-":icon)
    }'
}

icon_for() {
  case "$1" in
    audio-headset|audio-headphones|audio-card) printf '󰋋' ;;
    input-keyboard) printf '󰌌' ;;
    input-mouse)    printf '󰍽' ;;
    input-gaming)   printf '󰊖' ;;
    phone)          printf '󰏲' ;;
    video-display)  printf '󰍹' ;;
    *)              printf '󰂯' ;;
  esac
}

# ---- menu -----------------------------------------------------------
print_menu() {
  local alias power scan pairable
  alias="$(adapter_alias)"; [[ -z "$alias" ]] && alias="Bluetooth"
  power="off";    is_powered  && power="on"
  scan="off";     is_scanning && scan="on"
  pairable="off"; is_pairable && pairable="on"

  printf '\0keep-selection\x1ftrue\n'
  printf '\0message\x1fBluetooth · %s · Power %s · Scan %s\n' "$alias" "$power" "$scan"

  if [[ "$power" == "on" ]]; then
    printf '󰂯  Power: on\0info\x1fpower\n'
  else
    printf '󰂲  Power: off\0info\x1fpower\n'
  fi

  if [[ "$scan" == "on" ]]; then
    printf '󰂰  Scan: on\0info\x1fscan\n'
  else
    printf '󰂱  Scan: off\0info\x1fscan\n'
  fi

  if [[ "$pairable" == "on" ]]; then
    printf '󰁹  Pairable: on\0info\x1fpairable\n'
  else
    printf '󰁹  Pairable: off\0info\x1fpairable\n'
  fi

  printf '󰑐  Refresh list\0info\x1frefresh\n'
  printf '──────────────────\0nonselectable\x1ftrue\n'

  if [[ "$power" == "off" ]]; then
    printf '    Bluetooth выключен — включи Power\0nonselectable\x1ftrue\n'
  else
    local mac name disp conn paired trusted icon glyph any=0
    while IFS=$'\t' read -r mac name; do
      [[ -n "$mac" ]] || continue
      any=1
      IFS=$'\t' read -r disp conn paired trusted icon <<< "$(device_info "$mac")"
      [[ -z "$disp" || "$disp" == "-" ]] && disp="$name"
      glyph="$(icon_for "$icon")"
      if [[ "$conn" == "yes" ]]; then
        printf '✓  %s %s\0info\x1ftoggle:%s\n' "$glyph" "$disp" "$mac"
      elif [[ "$paired" == "yes" ]]; then
        printf '    %s %s\0info\x1ftoggle:%s\n' "$glyph" "$disp" "$mac"
      else
        printf '󰂰  %s %s\0info\x1ftoggle:%s\n' "$glyph" "$disp" "$mac"
      fi
    done < <(list_devices)

    if (( any == 0 )); then
      printf '    Устройств нет — включи Scan\0nonselectable\x1ftrue\n'
    fi
  fi

  printf '──────────────────\0nonselectable\x1ftrue\n'
  printf '󰗼  Quit\0info\x1fquit\n'
}

# ---- dispatch -------------------------------------------------------
action="${ROFI_INFO:-}"
if [[ -z "$action" ]]; then
  print_menu
  exit 0
fi

case "$action" in
  quit)
    exit 0
    ;;

  power)
    if is_powered; then
      timeout 10 bluetoothctl power off >/dev/null 2>&1 || true
    else
      timeout 10 bluetoothctl power on >/dev/null 2>&1 || true
    fi
    sleep 0.4
    ;;

  pairable)
    if is_pairable; then
      timeout 10 bluetoothctl pairable off >/dev/null 2>&1 || true
    else
      timeout 10 bluetoothctl pairable on >/dev/null 2>&1 || true
    fi
    sleep 0.2
    ;;

  scan)
    if is_scanning; then
      timeout 8 bluetoothctl scan off >/dev/null 2>&1 || true
    else
      # Long-lived discovery; two seconds is enough for nearby devices
      # to show up in the reloaded list (Refresh re-reads the rest).
      setsid -f bluetoothctl --timeout 45 scan on >/dev/null 2>&1
      sleep 2
    fi
    ;;

  refresh)
    : ;;

  toggle:*)
    mac="${action#toggle:}"
    label="$(device_label "$mac")"

    if bt_connected "$mac"; then
      timeout 10 bluetoothctl disconnect "$mac" >/dev/null 2>&1 || true
      notify "Отключено: $label"
    else
      if ! bt_paired "$mac"; then
        # Interactive DisplayYesNo agent: a one-shot `bluetoothctl pair`
        # negotiates Just Works and phones reject it with "incorrect PIN".
        timeout 55 python3 "${dir}/pair.py" "$mac" "$label" >/dev/null 2>&1 || true
      fi

      if ! bt_connected "$mac" && bt_paired "$mac"; then
        timeout 3 bluetoothctl trust "$mac" >/dev/null 2>&1 || true
        setsid -f bluetoothctl --timeout 25 connect "$mac" >/dev/null 2>&1
        wait_for bt_connected "$mac" 15 || true
      fi

      if bt_connected "$mac"; then
        notify "Подключено: $label"
      else
        notify "Не удалось подключить: $label"
      fi
    fi
    ;;

  *)
    exit 0
    ;;
esac

print_menu
exit 0
