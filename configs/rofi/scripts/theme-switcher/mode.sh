#!/usr/bin/env bash
#
# Rofi script-mode provider for the theme switcher.
# Applies the chosen palette to rofi, Waybar, Kitty, Hyprland, Hyprlock, Neovim, Dolphin, Zen and SDDM.
# ROFI_RETV=0 -> print the gallery rows.
# ROFI_RETV=1 -> apply the selected palette to themes/palette.rasi
#                and update Waybar, Kitty, Hyprland, Hyprlock, Neovim, Dolphin, Zen and SDDM.
#                A running Zen is restarted because it reads userChrome.css
#                only at startup.
#
# Env:
#   THEME_SWITCHER_SKIP_RESTART=1  write palette files without starting,
#                                  reloading or restarting applications

set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
skip_restart="${THEME_SWITCHER_SKIP_RESTART:-0}"
rofi_dir="$(cd "${dir}/../.." && pwd)"
palettes_dir="${rofi_dir}/themes/palettes"
active_file="${rofi_dir}/themes/palette.rasi"
waybar_theme_script="${WAYBAR_THEME_SCRIPT:-${HOME}/.config/waybar/scripts/theme.sh}"
dunst_theme_script="${DUNST_THEME_SCRIPT:-${HOME}/.config/dunst/theme.sh}"
kitty_dir="${KITTY_CONFIG_DIR:-${HOME}/.config/kitty}"
kitty_palette_file="${kitty_dir}/themes/palette.conf"
kitty_palettes_dir="${kitty_dir}/themes/palettes"
hypr_dir="${HYPR_CONFIG_DIR:-${HOME}/.config/hypr}"
hypr_palette_file="${hypr_dir}/themes/palette.lua"
hypr_palettes_dir="${hypr_dir}/themes/palettes"
nvim_dir="${NVIM_CONFIG_DIR:-${HOME}/.config/nvim}"
nvim_palette_file="${nvim_dir}/lua/themes/palette.lua"
nvim_palettes_dir="${nvim_dir}/lua/themes/palettes"
kde_theme_script="${KDE_THEME_SCRIPT:-${HOME}/.config/kde/theme.sh}"
zen_dir="${ZEN_CONFIG_DIR:-${HOME}/.config/zen}"
sddm_theme_script="${SDDM_THEME_SCRIPT:-${HOME}/.config/sddm/theme.sh}"
sddm_theme_dir="${SDDM_THEME_DIR:-/usr/share/sddm/themes/brodyga-nord}"
hyprlock_dir="${HYPRLOCK_CONFIG_DIR:-${HOME}/.config/hyprlock}"
hyprlock_palette_file="${hyprlock_dir}/palette.conf"

# Zen has one profile per install; pick the one that already carries
# our userChrome.css palette switch. ZEN_PROFILE_DIR overrides.
zen_profile="${ZEN_PROFILE_DIR:-}"
if [[ -z "${zen_profile}" ]]; then
  for candidate in "${zen_dir}"/*/; do
    if [[ -f "${candidate}chrome/userChrome.css" ]]; then
      zen_profile="${candidate%/}"
      break
    fi
  done
fi

# Bin used to relaunch Zen after its palette switch. ZEN_BIN overrides.
zen_bin="${ZEN_BIN:-}"
if [[ -z "${zen_bin}" ]]; then
  if command -v zen >/dev/null 2>&1; then
    zen_bin="$(command -v zen)"
  elif [[ -x "${HOME}/.tarball-installations/zen/zen" ]]; then
    zen_bin="${HOME}/.tarball-installations/zen/zen"
  fi
fi

display_name() {
  case "$1" in
    nord)            printf 'Nord' ;;
    gruvbox-dark)    printf 'Gruvbox Dark' ;;
    everforest-dark) printf 'Everforest Dark' ;;
    dracula)         printf 'Dracula' ;;
    rose-pine)       printf 'Rosé Pine' ;;
    *)               printf '%s' "${1//-/ }" ;;
  esac
}

active_palette() {
  grep -oP '^@import "palettes/\K[^"]+' "${active_file}" 2>/dev/null | head -n1 || true
}

# Toggle the active palette @import in a Zen stylesheet (userChrome.css
# or userContent.css), keeping the other palette imports commented.
zen_set_import() {
  local file="$1" target="$2" tmp
  tmp="$(mktemp)"
  if awk -v target="$target" '
    BEGIN { found = 0 }
    /^[[:space:]]*\/\*[[:space:]]*@import[[:space:]]+url\("[^"]+\.css"\);[[:space:]]*\*\/[[:space:]]*$/ {
      line = $0
      sub(/^[[:space:]]*\/\*[[:space:]]*/, "", line)
      sub(/[[:space:]]*\*\/[[:space:]]*$/, "", line)
      if (index(line, "\"" target "\"") > 0) { print line; found = 1 }
      else { print "/* " line " */" }
      next
    }
    /^[[:space:]]*@import[[:space:]]+url\("[^"]+\.css"\);[[:space:]]*$/ {
      line = $0
      sub(/^[[:space:]]*/, "", line)
      sub(/[[:space:]]*$/, "", line)
      if (index(line, "\"" target "\"") > 0) { print line; found = 1 }
      else { print "/* " line " */" }
      next
    }
    { print }
    END { if (!found) print "@import url(\"" target "\");" }
  ' "$file" > "${tmp}" \
    && chmod 644 "${tmp}" \
    && mv "${tmp}" "${file}"; then
    return 0
  else
    rm -f "${tmp}"
    return 1
  fi
}

# Read a "#rrggbb" value from an SDDM palette file.
sddm_color() {
  local file="$1" key="$2"
  awk -F'"' -v k="${key}=" '$1 == k { print $2; exit }' "${file}"
}

rgb_from_hex() {
  local hex="${1#\#}"
  printf 'rgb(%d,%d,%d)' \
    "$((16#${hex:0:2}))" "$((16#${hex:2:2}))" "$((16#${hex:4:2}))"
}

rgba_from_hex() {
  local hex="${1#\#}" alpha="$2"
  printf 'rgba(%d,%d,%d,%s)' \
    "$((16#${hex:0:2}))" "$((16#${hex:2:2}))" "$((16#${hex:4:2}))" "${alpha}"
}

# Write hyprlock's palette layer from the SDDM theme palette, so the lock
# screen uses the same colours, wallpaper and avatar as the greeter.
write_hyprlock_palette() {
  local theme_dir="$1" name="$2" out="$3"
  local palette="${theme_dir}/palettes/${name}.conf"
  local bg bg_alt bg_elevated bg_muted fg fg_muted fg_bright
  local accent accent_alt accent_strong stroke urgent bg_image wall avatar hex
  local overlay overlay_dir
  local session_name session_file candidate

  [[ -f "${palette}" ]] || return 1

  bg="$(sddm_color "${palette}" bgColor)"
  bg_alt="$(sddm_color "${palette}" bgAltColor)"
  bg_elevated="$(sddm_color "${palette}" bgElevatedColor)"
  bg_muted="$(sddm_color "${palette}" bgMutedColor)"
  fg="$(sddm_color "${palette}" fgColor)"
  fg_muted="$(sddm_color "${palette}" fgMutedColor)"
  fg_bright="$(sddm_color "${palette}" fgBrightColor)"
  accent="$(sddm_color "${palette}" accentColor)"
  accent_alt="$(sddm_color "${palette}" accentAltColor)"
  accent_strong="$(sddm_color "${palette}" accentStrongColor)"
  stroke="$(sddm_color "${palette}" strokeColor)"
  urgent="$(sddm_color "${palette}" urgentColor)"
  bg_image="$(awk -F'"' '$1 == "background=" { print $2; exit }' "${palette}")"

  for hex in "${bg}" "${bg_alt}" "${bg_elevated}" "${bg_muted}" \
             "${fg}" "${fg_muted}" "${fg_bright}" "${accent}" \
             "${accent_alt}" "${accent_strong}" "${stroke}" "${urgent}"; do
    [[ "${hex}" =~ ^#[0-9A-Fa-f]{6}$ ]] || return 1
  done
  [[ -n "${bg_image}" ]] || return 1

  if [[ "${bg_image}" == /* ]]; then
    wall="${bg_image}"
  else
    wall="${theme_dir}/${bg_image}"
  fi
  avatar="${theme_dir}/assets/avatar.png"
  [[ -f "${avatar}" ]] || return 1
  overlay_dir="${hyprlock_dir}/overlays"
  overlay="${overlay_dir}/overlay-${name}.png"
  [[ -f "${overlay}" ]] || return 1

  # Use the same display name the SDDM session menu shows, e.g.
  # "Hyprland (uwsm-managed)" for DESKTOP_SESSION=hyprland-uwsm.
  session_name="${XDG_SESSION_DESKTOP:-Hyprland}"
  if [[ -n "${DESKTOP_SESSION:-}" ]]; then
    for candidate in \
      "/usr/local/share/wayland-sessions/${DESKTOP_SESSION}.desktop" \
      "/usr/share/wayland-sessions/${DESKTOP_SESSION}.desktop" \
      "/usr/local/share/xsessions/${DESKTOP_SESSION}.desktop" \
      "/usr/share/xsessions/${DESKTOP_SESSION}.desktop"; do
      if [[ -f "${candidate}" ]]; then
        session_file="$(sed -n 's/^Name=//p' "${candidate}" | head -n1)"
        [[ -n "${session_file}" ]] && session_name="${session_file}"
        break
      fi
    done
  fi
  [[ -n "${session_name}" ]] || session_name="Hyprland"

  {
    printf '# Generated by rofi theme-switcher — palette: %s\n' "${name}"
    printf '# Sourced by hypr/hyprlock.conf; active layout: layouts/sddm.conf.\n\n'
    printf '$wallpaper = %s\n' "${wall}"
    printf '$avatar = %s\n' "${avatar}"
    printf '$overlay = %s\n' "${overlay}"
    printf '$username = %s\n' "${USER^}"
    printf '$session = %s\n\n' "${session_name}"
    printf '$bg = %s\n' "$(rgb_from_hex "${bg}")"
    printf '$bg_card = %s\n' "$(rgba_from_hex "${bg}" 0.88)"
    printf '$bg_input = %s\n' "$(rgba_from_hex "${bg}" 0.93)"
    printf '$bg_alt = %s\n' "$(rgb_from_hex "${bg_alt}")"
    printf '$bg_alt_60 = %s\n' "$(rgba_from_hex "${bg_alt}" 0.60)"
    printf '$bg_elevated = %s\n' "$(rgb_from_hex "${bg_elevated}")"
    printf '$bg_muted = %s\n' "$(rgb_from_hex "${bg_muted}")"
    printf '$fg = %s\n' "$(rgb_from_hex "${fg}")"
    printf '$fg_bright = %s\n' "$(rgb_from_hex "${fg_bright}")"
    printf '$fg_muted = %s\n' "$(rgb_from_hex "${fg_muted}")"
    printf '$accent = %s\n' "$(rgb_from_hex "${accent}")"
    printf '$accent_55 = %s\n' "$(rgba_from_hex "${accent}" 0.55)"
    printf '$accent_alt = %s\n' "$(rgb_from_hex "${accent_alt}")"
    printf '$accent_strong = %s\n' "$(rgb_from_hex "${accent_strong}")"
    printf '$stroke = %s\n' "$(rgb_from_hex "${stroke}")"
    printf '$stroke_line = %s\n' "$(rgba_from_hex "${fg_bright}" 0.12)"
    printf '$urgent = %s\n' "$(rgb_from_hex "${urgent}")"
  } > "${out}"
}

# Print PIDs of the Zen instance that owns zen_bin's install directory.
# Matching by exe path avoids killing a separately installed Zen Twilight.
zen_running_pids() {
  local bin_dir="" pid name exe
  if [[ -n "${zen_bin}" ]]; then
    bin_dir="$(cd "$(dirname "${zen_bin}")" 2>/dev/null && pwd)"
  fi
  for name in zen zen-bin; do
    while IFS= read -r pid; do
      [[ -n "${pid}" ]] || continue
      exe="$(readlink -f "/proc/${pid}/exe" 2>/dev/null || true)"
      case "${exe}" in
        "${bin_dir}/zen"|"${bin_dir}/zen-bin")
          printf '%s\n' "${pid}"
          ;;
      esac
    done < <(pgrep -x "${name}" 2>/dev/null || true)
  done
}

if [[ "${ROFI_RETV:-0}" == "0" ]]; then
  printf '\0message\x1fRofi + Waybar + Kitty + Hypr + Hyprlock + Neovim + Dolphin + Zen + SDDM  ·  ↑/↓ выбрать  ·  Enter применить\n'
  active="$(active_palette)"
  active="${active%.rasi}"

  for file in "${palettes_dir}"/*.rasi; do
    [[ -e "${file}" ]] || continue
    base="$(basename "${file}" .rasi)"
    name="$(display_name "${base}")"
    marker=""
    [[ "${base}" == "${active}" ]] && marker="✓  "

    cover="$(grep -oP 'wallpaper-tall:\s*url\("\K[^"]+' "${file}" 2>/dev/null | head -n1 || true)"
    [[ -n "${cover}" ]] && cover="${cover/#\~/${HOME}}"

    printf '%s%s\0icon\x1f%s\x1finfo\x1f%s\n' "${marker}" "${name}" "${cover}" "${base}"
  done
  exit 0
fi

# ROFI_RETV=1: the user picked a palette.
selected="${ROFI_INFO:-}"
[[ -z "${selected}" ]] && exit 0

target="palettes/${selected}.rasi"
tmp="$(mktemp)"
trap 'rm -f "${tmp}"' EXIT

awk -v target="${target}" '
  BEGIN { found = 0 }
  /^[[:space:]]*\/\/[[:space:]]*@import[[:space:]]+"palettes\// {
    line = $0
    sub(/^[[:space:]]*\/\/[[:space:]]*/, "", line)
    if (index(line, "\"" target "\"") > 0) { print line; found = 1 }
    else { print "// " line }
    next
  }
  /^[[:space:]]*@import[[:space:]]+"palettes\// {
    if (index($0, "\"" target "\"") > 0) { print $0; found = 1 }
    else { print "// " $0 }
    next
  }
  { print }
  END { if (!found) print "@import \"" target "\"" }
' "${active_file}" > "${tmp}"

chmod 644 "${tmp}"
mv "${tmp}" "${active_file}"
trap - EXIT

# Dunst: theme the notification colours first, so the "Waybar theme"
# toast that waybar_theme_script sends below already uses the new palette.
dunst_status="missing"
if [[ -x "${dunst_theme_script}" ]]; then
  if "${dunst_theme_script}" "${selected}" >/dev/null 2>&1; then
    dunst_status="ok"
  else
    dunst_status="failed"
  fi
fi

waybar_status="missing"
if [[ -x "${waybar_theme_script}" ]]; then
  waybar_args=("${selected}")
  [[ "${skip_restart}" == "1" ]] && waybar_args+=(--no-restart)
  if "${waybar_theme_script}" "${waybar_args[@]}" >/dev/null 2>&1; then
    waybar_status="ok"
  else
    waybar_status="failed"
  fi
fi

kitty_status="missing"
if [[ -f "${kitty_palette_file}" && -f "${kitty_palettes_dir}/${selected}.conf" ]]; then
  ktmp="$(mktemp)"
  if awk -v target="palettes/${selected}.conf" '
    BEGIN { found = 0 }
    /^[[:space:]]*#?[[:space:]]*include[[:space:]]+palettes\/[a-z0-9-]+\.conf[[:space:]]*$/ {
      line = $0
      stmt = line
      sub(/^[[:space:]]*#[[:space:]]*/, "", stmt)
      sub(/^[[:space:]]*/, "", stmt)
      if (index(stmt, target) > 0) { print stmt; found = 1 }
      else { print "# " stmt }
      next
    }
    { print }
    END { if (!found) print "include " target }
  ' "${kitty_palette_file}" > "${ktmp}" \
    && chmod 644 "${ktmp}" \
    && mv "${ktmp}" "${kitty_palette_file}"; then
    kitty_status="ok"
    # Reload running terminals; auto_reload_config covers the rest.
    if [[ "${skip_restart}" != "1" ]]; then
      pkill -SIGUSR1 -x kitty 2>/dev/null || true
    fi
  else
    kitty_status="failed"
    rm -f "${ktmp}"
  fi
fi

hypr_status="missing"
if [[ -f "${hypr_palette_file}" && -f "${hypr_palettes_dir}/${selected}.lua" ]]; then
  htmp="$(mktemp)"
  if awk -v target="themes.palettes.${selected}" '
    BEGIN { found = 0 }
    /^[[:space:]]*(--[[:space:]]*)?return[[:space:]]+require\("themes\.palettes\.[a-z0-9-]+"\)[[:space:]]*$/ {
      line = $0
      stmt = line
      sub(/^[[:space:]]*--[[:space:]]*/, "", stmt)
      sub(/^[[:space:]]*/, "", stmt)
      if (index(stmt, "\"" target "\"") > 0) { print stmt; found = 1 }
      else { print "-- " stmt }
      next
    }
    { print }
    END { if (!found) print "return require(\"" target "\")" }
  ' "${hypr_palette_file}" > "${htmp}" \
    && chmod 644 "${htmp}" \
    && mv "${htmp}" "${hypr_palette_file}"; then
    hypr_status="ok"
    if [[ "${skip_restart}" != "1" ]] && command -v hyprctl >/dev/null 2>&1; then
      hyprctl reload >/dev/null 2>&1 || true
    fi
  else
    hypr_status="failed"
    rm -f "${htmp}"
  fi
fi

nvim_status="missing"
if [[ -f "${nvim_palette_file}" && -f "${nvim_palettes_dir}/${selected}.lua" ]]; then
  ntmp="$(mktemp)"
  if awk -v target="themes.palettes.${selected}" '
    BEGIN { found = 0 }
    /^[[:space:]]*(--[[:space:]]*)?return[[:space:]]+require\("themes\.palettes\.[a-z0-9-]+"\)[[:space:]]*$/ {
      line = $0
      stmt = line
      sub(/^[[:space:]]*--[[:space:]]*/, "", stmt)
      sub(/^[[:space:]]*/, "", stmt)
      if (index(stmt, "\"" target "\"") > 0) { print stmt; found = 1 }
      else { print "-- " stmt }
      next
    }
    { print }
    END { if (!found) print "return require(\"" target "\")" }
  ' "${nvim_palette_file}" > "${ntmp}" \
    && chmod 644 "${ntmp}" \
    && mv "${ntmp}" "${nvim_palette_file}"; then
    nvim_status="ok"
    # Running instances watch lua/themes/ and re-theme themselves.
  else
    nvim_status="failed"
    rm -f "${ntmp}"
  fi
fi

# Dolphin (Qt/KDE): derive qt6ct + kdeglobals colors from the same rasi
# palette.  Running Dolphin windows reload it live through qt6ct.
dolphin_status="missing"
if [[ -x "${kde_theme_script}" && -f "${palettes_dir}/${selected}.rasi" ]]; then
  if "${kde_theme_script}" "${selected}" >/dev/null 2>&1; then
    dolphin_status="ok"
  else
    dolphin_status="failed"
  fi
fi

# SDDM: write the palette layer to the installed theme's theme.conf.user.
# SDDM merges it over theme.conf when the greeter starts, so the next
# login screen uses the selected colours and blurred wallpaper.
sddm_status="missing"
if [[ -x "${sddm_theme_script}" ]]; then
  if "${sddm_theme_script}" "${selected}" >/dev/null 2>&1; then
    sddm_status="ok"
  else
    sddm_status="failed"
  fi
fi

# Hyprlock: build its palette layer from the same SDDM palette so the lock
# screen matches the greeter (wallpaper, avatar, colours).
hyprlock_status="missing"
if [[ -d "${hyprlock_dir}" && -f "${sddm_theme_dir}/palettes/${selected}.conf" ]]; then
  hltmp="$(mktemp)"
  if write_hyprlock_palette "${sddm_theme_dir}" "${selected}" "${hltmp}" \
    && chmod 644 "${hltmp}" \
    && mv "${hltmp}" "${hyprlock_palette_file}"; then
    hyprlock_status="ok"
  else
    hyprlock_status="failed"
    rm -f "${hltmp}"
  fi
fi

# Zen: only palettes that have a chrome/palettes/<name>.css (browser UI)
# or chrome/content-palettes/<name>.css (about: pages) layer are applied;
# the others leave that side untouched.
zen_status="skipped"
if [[ -n "${zen_profile}" ]]; then
  if [[ -f "${zen_profile}/chrome/userChrome.css" \
        && -f "${zen_profile}/chrome/palettes/${selected}.css" ]]; then
    if zen_set_import "${zen_profile}/chrome/userChrome.css" "palettes/${selected}.css"; then
      zen_status="ok"
    else
      zen_status="failed"
    fi
  fi
  if [[ -f "${zen_profile}/chrome/userContent.css" \
        && -f "${zen_profile}/chrome/content-palettes/${selected}.css" ]]; then
    if zen_set_import "${zen_profile}/chrome/userContent.css" "content-palettes/${selected}.css"; then
      zen_status="ok"
    else
      zen_status="failed"
    fi
  fi
fi

# Zen reads userChrome.css/userContent.css only at startup, so restart it
# when a palette was applied and the browser is currently running.
zen_restart="skipped"
if [[ "${zen_status}" == "ok" && "${skip_restart}" != "1" ]]; then
  zen_pids="$(zen_running_pids)"
  if [[ -n "${zen_pids}" ]]; then
    if [[ -n "${zen_bin}" && -x "${zen_bin}" ]]; then
      for pid in ${zen_pids}; do
        kill "${pid}" 2>/dev/null || true
      done
      for _ in {1..60}; do
        zen_pids="$(zen_running_pids)"
        [[ -z "${zen_pids}" ]] && break
        sleep 0.25
      done
      if [[ -n "${zen_pids}" ]]; then
        for pid in ${zen_pids}; do
          kill -9 "${pid}" 2>/dev/null || true
        done
        sleep 0.2
      fi
      if setsid -f "${zen_bin}" >/dev/null 2>&1; then
        zen_restart="ok"
      else
        zen_restart="failed"
      fi
    else
      zen_restart="failed"
    fi
  fi
fi

problems=()
if [[ "${dunst_status}" != "ok" ]]; then problems+=("Dunst: ${dunst_status}"); fi
if [[ "${waybar_status}" != "ok" ]]; then problems+=("Waybar: ${waybar_status}"); fi
if [[ "${kitty_status}" != "ok" ]]; then problems+=("Kitty: ${kitty_status}"); fi
if [[ "${hypr_status}" != "ok" ]]; then problems+=("Hyprland: ${hypr_status}"); fi
if [[ "${nvim_status}" != "ok" ]]; then problems+=("Neovim: ${nvim_status}"); fi
if [[ "${dolphin_status}" != "ok" ]]; then problems+=("Dolphin: ${dolphin_status}"); fi
if [[ "${sddm_status}" != "ok" ]]; then problems+=("SDDM: ${sddm_status}"); fi
if [[ "${hyprlock_status}" != "ok" ]]; then problems+=("Hyprlock: ${hyprlock_status}"); fi
if [[ "${zen_status}" == "failed" ]]; then problems+=("Zen: failed"); fi
if [[ "${zen_restart}" == "failed" ]]; then problems+=("Zen restart: failed"); fi

if (( ${#problems[@]} )) && command -v notify-send >/dev/null 2>&1; then
  notify-send -a "rofi" "Theme: $(display_name "${selected}")" \
    "Rofi обновлён. ${problems[*]}" >/dev/null 2>&1 || true
fi

exit 0
