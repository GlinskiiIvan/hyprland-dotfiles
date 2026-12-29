#!/usr/bin/env bash
#
# Install or update the Hyprland desktop from this repository.
#
# The script is safe to re-run: existing configuration is moved to
# ~/.dotfiles-backup-YYYYMMDD-HHMMSS before it is replaced by a symlink.
#
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
xdg_config="${XDG_CONFIG_HOME:-$HOME/.config}"
xdg_data="${XDG_DATA_HOME:-$HOME/.local/share}"
xdg_cache="${XDG_CACHE_HOME:-$HOME/.cache}"
backup_dir="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
sddm_theme_dir="${SDDM_THEME_DIR:-/usr/share/sddm/themes/brodyga-nord}"
sddm_config_dir="${SDDM_CONFIG_DIR:-/etc/sddm.conf.d}"
sddm_theme_name="brodyga-nord"
zen_install_dir="${ZEN_INSTALL_DIR:-$HOME/.tarball-installations/zen}"
zen_version="${ZEN_VERSION:-}"

dry_run=0
upgrade_packages=1
change_shell=1
add_docker_group=1
theme=""
only_spec=""
skip_spec=""
backup_used=0

all_steps=(multilib packages aur postgres-init link shell zen sddm services theme)
steps=()

log()  { printf '[dotfiles] %s\n' "$*"; }
warn() { printf '[dotfiles] WARN: %s\n' "$*" >&2; }
die()  { printf '[dotfiles] ERROR: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage: ./bootstrap.sh [options]

Installs the packages and links the configuration from this repository.
The default order is:
  multilib  enable [multilib] when needed; sync package databases
  packages  install package lists with pacman
  aur       build AUR-only packages from packages/aur.txt with makepkg
  postgres-init  initialize the PostgreSQL cluster; the service stays disabled
  link      create ~/.config symlinks, shell files and Zen wrapper
  shell     install Oh My Zsh, plugins and powerlevel10k; offer chsh
  zen       install Zen Browser tarball and attach its theme
  sddm      install the SDDM theme and select it
  services  enable NetworkManager, Bluetooth, SDDM and Docker; add user to docker group
  theme     apply the active palette to all applications

Options:
  --dry-run          show what would be done, change nothing
  --only STEPS       run only comma-separated steps
  --skip STEPS       skip comma-separated steps
  --theme NAME       apply this palette instead of the active one
  --no-upgrade       install packages without a full system upgrade
  --no-chsh          do not change the login shell
  --no-docker-group  do not add the current user to the docker group
  -h, --help         show this help

Environment:
  SDDM_THEME_DIR     install the theme to another directory (no sudo)
  SDDM_CONFIG_DIR    write the SDDM config to another directory (no sudo)
  ZEN_VERSION        GitHub release tag to install, e.g. 1.28b
  ZEN_PROFILE_DIR    Zen profile to attach the theme to
  ZEN_INSTALL_DIR    unpacked Zen Browser directory
EOF
}

# ── arguments ─────────────────────────────────────────────────────────────
while (($#)); do
  case "$1" in
    --dry-run)  dry_run=1 ;;
    --only)     [[ $# -ge 2 ]] || die "--only needs a value"; only_spec="$2"; shift ;;
    --skip)     [[ $# -ge 2 ]] || die "--skip needs a value"; skip_spec="$2"; shift ;;
    --theme)    [[ $# -ge 2 ]] || die "--theme needs a value"; theme="$2"; shift ;;
    --no-upgrade) upgrade_packages=0 ;;
    --no-chsh)  change_shell=0 ;;
    --no-docker-group) add_docker_group=0 ;;
    -h|--help)  usage; exit 0 ;;
    *)          die "unknown option: $1 (try --help)" ;;
  esac
  shift
done

if [[ -n "$only_spec" ]]; then
  IFS=',' read -r -a requested <<< "$only_spec"
else
  requested=("${all_steps[@]}")
fi
IFS=',' read -r -a skipped <<< "$skip_spec"

is_known_step() {
  local candidate="$1" step
  for step in "${all_steps[@]}"; do
    [[ "$step" == "$candidate" ]] && return 0
  done
  return 1
}

for candidate in "${requested[@]}"; do
  is_known_step "$candidate" || die "unknown step: $candidate"
done
for candidate in "${skipped[@]}"; do
  [[ -n "$candidate" ]] || continue
  is_known_step "$candidate" || die "unknown step: $candidate"
done

is_skipped() {
  local candidate="$1" step
  for step in "${skipped[@]}"; do
    [[ "$step" == "$candidate" ]] && return 0
  done
  return 1
}

for step in "${all_steps[@]}"; do
  for candidate in "${requested[@]}"; do
    if [[ "$candidate" == "$step" ]] && ! is_skipped "$step"; then
      steps+=("$step")
      break
    fi
  done
done
((${#steps[@]})) || die "no steps selected"

step_enabled() {
  local candidate="$1" step
  for step in "${steps[@]}"; do
    [[ "$step" == "$candidate" ]] && return 0
  done
  return 1
}

[[ $EUID -ne 0 ]] || die "run bootstrap.sh as a regular user, not as root"
[[ -d "$repo_dir/configs" ]] || die "configs/ not found next to bootstrap.sh"

# ── helpers ───────────────────────────────────────────────────────────────
run() {
  if ((dry_run)); then
    printf '  [dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

backup_target() {
  local target="$1" rel dest
  [[ -e "$target" || -L "$target" ]] || return 0
  rel="${target#"${HOME}"/}"
  dest="$backup_dir/$rel"
  if ((dry_run)); then
    log "[dry-run] backup $target -> $dest"
    return 0
  fi
  mkdir -p "$(dirname "$dest")"
  mv -T "$target" "$dest"
  backup_used=1
  log "backup: $target -> $dest"
}

link_one() {
  local source="$1" target="$2" current=""
  [[ -e "$source" || -L "$source" ]] || die "missing repository file: $source"
  if [[ -L "$target" ]]; then
    current="$(readlink -f "$target" 2>/dev/null || true)"
    if [[ "$current" == "$(readlink -f "$source")" ]]; then
      log "already linked: $target"
      return 0
    fi
  fi
  backup_target "$target"
  run mkdir -p "$(dirname "$target")"
  run ln -s "$source" "$target"
  log "linked: $target -> $source"
}

render_zen_desktop() {
  local source="$repo_dir/home/.local/share/applications/zen.desktop.in"
  local target="$xdg_data/applications/zen.desktop"
  local tmp
  [[ -f "$source" ]] || die "missing $source"
  if ((dry_run)); then
    log "[dry-run] render $target from $source"
    return 0
  fi
  tmp="$(mktemp)"
  sed "s|@HOME@|${HOME}|g" "$source" > "$tmp"
  if [[ -f "$target" && ! -L "$target" ]] && cmp -s "$tmp" "$target"; then
    rm -f "$tmp"
    log "desktop entry up to date: $target"
    return 0
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    backup_target "$target"
  fi
  mkdir -p "$(dirname "$target")"
  install -m 0644 "$tmp" "$target"
  rm -f "$tmp"
  log "desktop entry installed: $target"
}

# ── packages ──────────────────────────────────────────────────────────────
configure_multilib() {
  local pacman_conf=/etc/pacman.conf

  if grep -q '^[[:space:]]*\[multilib\][[:space:]]*$' "$pacman_conf"; then
    log "multilib repository already enabled"
    return 0
  fi

  log "enabling multilib repository (needed for Portproton and 32-bit packages)"
  if grep -q '^#\[multilib\]' "$pacman_conf"; then
    run sudo sed -i \
      '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ { s/^#\[multilib\]/[multilib]/; s/^#Include = \/etc\/pacman.d\/mirrorlist/Include = \/etc\/pacman.d\/mirrorlist/; }' \
      "$pacman_conf"
  else
    if ((dry_run)); then
      log "[dry-run] append [multilib] section to $pacman_conf"
    else
      printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a "$pacman_conf" >/dev/null
    fi
  fi

  run sudo pacman -Sy
}

install_packages() {
  local package_files=() entries=()
  local file line
  package_files=("$repo_dir"/packages/*.txt)
  ((${#package_files[@]})) || die "no package lists found"
  for file in "${package_files[@]}"; do
    [[ "$(basename "$file")" == "aur.txt" ]] && continue
    while IFS= read -r line || [[ -n "$line" ]]; do
      line="${line%%#*}"
      line="${line#"${line%%[![:space:]]*}"}"
      line="${line%"${line##*[![:space:]]}"}"
      [[ -n "$line" ]] && entries+=("$line")
    done < "$file"
  done
  ((${#entries[@]})) || die "package lists are empty"

  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    if [[ "${ID:-}" != "arch" && "${ID_LIKE:-}" != *arch* ]]; then
      die "this package list is for Arch-based systems (found ID=${ID:-unknown})"
    fi
  fi
  command -v pacman >/dev/null 2>&1 || die "pacman not found"
  command -v sudo >/dev/null 2>&1 || die "sudo not found"

  mapfile -t packages < <(printf '%s\n' "${entries[@]}" | awk 'NF && !seen[$0]++')
  log "installing ${#packages[@]} packages from packages/*.txt"
  if ((upgrade_packages)); then
    run sudo pacman -Syu --needed "${packages[@]}"
  else
    run sudo pacman -S --needed "${packages[@]}"
  fi

  if ((dry_run)) || command -v corepack >/dev/null 2>&1; then
    log "enabling pnpm via Corepack"
    run sudo corepack enable pnpm
  else
    warn "corepack is not installed; skipping pnpm activation"
  fi
}

# ── AUR ───────────────────────────────────────────────────────────────────
install_aur() {
  local aur_file="$repo_dir/packages/aur.txt" line package tmp
  local -a entries=()

  configure_multilib

  [[ -f "$aur_file" ]] || return 0
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"
    line="${line#"${line%%[![:space:]]*}"}"
    line="${line%"${line##*[![:space:]]}"}"
    [[ -n "$line" ]] && entries+=("$line")
  done < "$aur_file"
  ((${#entries[@]})) || return 0

  command -v git >/dev/null 2>&1 || die "git is required to fetch AUR packages"
  command -v makepkg >/dev/null 2>&1 \
    || die "makepkg is required for AUR packages; install base-devel first"

  for package in "${entries[@]}"; do
    if pacman -Q "$package" >/dev/null 2>&1; then
      log "AUR package already installed: $package"
      continue
    fi
    log "building AUR package: $package"
    if ((dry_run)); then
      log "[dry-run] git clone https://aur.archlinux.org/${package}.git; makepkg -si --noconfirm"
      continue
    fi
    tmp="$(mktemp -d)"
    if ! git clone --depth=1 "https://aur.archlinux.org/${package}.git" "$tmp/$package"; then
      rm -rf "$tmp"
      die "could not fetch AUR package: $package"
    fi
    if ! (cd "$tmp/$package" && makepkg -si --noconfirm); then
      rm -rf "$tmp"
      die "could not build AUR package: $package"
    fi
    rm -rf "$tmp"
  done
}

# ── PostgreSQL initialization ─────────────────────────────────────────────
init_postgres_cluster() {
  local pgdata=/var/lib/postgres/data

  if ! command -v initdb >/dev/null 2>&1; then
    warn "postgresql is not installed; skipping PostgreSQL cluster initialization"
    return 0
  fi
  if [[ -s "$pgdata/PG_VERSION" ]]; then
    log "PostgreSQL cluster already initialized"
    return 0
  fi
  if [[ -d "$pgdata" && -n "$(ls -A "$pgdata" 2>/dev/null)" ]]; then
    warn "PostgreSQL data directory is not empty; leaving it untouched"
    return 0
  fi

  log "initializing PostgreSQL cluster (service remains disabled)"
  run sudo -iu postgres initdb -D "$pgdata" \
    --locale=C.UTF-8 --encoding=UTF8 \
    --auth-local=trust --auth-host=trust
  if ((!dry_run)); then
    log "PostgreSQL initialized; enable later with: sudo systemctl enable --now postgresql.service"
  fi
}

# ── configuration links ───────────────────────────────────────────────────
install_links() {
  local path name
  for path in "$repo_dir"/configs/*; do
    [[ -d "$path" ]] || continue
    name="$(basename "$path")"
    case "$name" in
      root|zen) continue ;;
    esac
    link_one "$path" "$xdg_config/$name"
  done

  for path in "$repo_dir"/configs/root/*; do
    [[ -f "$path" ]] || continue
    link_one "$path" "$xdg_config/$(basename "$path")"
  done

  link_one "$repo_dir/home/.zshrc" "$HOME/.zshrc"
  link_one "$repo_dir/home/.p10k.zsh" "$HOME/.p10k.zsh"
  link_one "$repo_dir/home/.local/bin/zen" "$HOME/.local/bin/zen"
  render_zen_desktop

  # Git preserves the executable bit, but the theme switcher also
  # delegates to these files, so make sure a copied tree is runnable.
  if ((!dry_run)); then
    find "$repo_dir/configs" -type f \( -name '*.sh' -o -name '*.py' \) \
      -exec chmod +x {} +
    chmod +x "$repo_dir/home/.local/bin/zen"
  fi
}

# ── shell ─────────────────────────────────────────────────────────────────
clone_if_missing() {
  local url="$1" target="$2"
  if [[ -d "$target" ]]; then
    log "already present: $target"
    return 0
  fi
  run mkdir -p "$(dirname "$target")"
  run git clone --depth=1 "$url" "$target"
}

install_shell() {
  local zsh_path current_shell user_name
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git \
    "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git \
    "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
  clone_if_missing https://github.com/romkatv/powerlevel10k.git \
    "$HOME/.oh-my-zsh/custom/themes/powerlevel10k"

  command -v zsh >/dev/null 2>&1 || die "zsh is not installed"
  if ((!change_shell)); then
    log "login shell left unchanged (--no-chsh)"
    return 0
  fi

  user_name="$(id -un)"
  current_shell="$(getent passwd "$user_name" 2>/dev/null | cut -d: -f7 || true)"
  [[ -n "$current_shell" ]] || current_shell="${SHELL:-}"
  if [[ "$(basename "${current_shell:-}")" == "zsh" ]]; then
    log "login shell is already zsh"
    return 0
  fi
  if [[ ! -t 0 ]]; then
    warn "not a terminal; run: chsh -s $(command -v zsh) $user_name"
    return 0
  fi
  zsh_path="$(command -v zsh)"
  if ((dry_run)); then
    log "[dry-run] chsh -s $zsh_path $user_name"
  elif chsh -s "$zsh_path" "$user_name"; then
    log "login shell changed to $zsh_path"
  else
    warn "could not change the login shell; run: chsh -s $zsh_path $user_name"
  fi
}

# ── Zen Browser ───────────────────────────────────────────────────────────
find_zen_profile_with_theme() {
  local base="$xdg_config/zen" candidate
  for candidate in "$base"/*/; do
    [[ -f "${candidate}chrome/userChrome.css" ]] && {
      printf '%s\n' "${candidate%/}"
      return 0
    }
  done
  return 1
}

find_zen_profile_from_installs() {
  local base="$xdg_config/zen" relative
  [[ -f "$base/installs.ini" ]] || return 1
  relative="$(awk -F= '/^Default=/{print $2; exit}' "$base/installs.ini")"
  [[ -n "$relative" && -d "$base/$relative" ]] || return 1
  printf '%s\n' "$base/$relative"
}

find_any_zen_profile() {
  local base="$xdg_config/zen" candidate
  for candidate in "$base"/*/; do
    [[ -d "${candidate}Profile Groups" ]] && continue
    [[ -f "${candidate}prefs.js" ]] && {
      printf '%s\n' "${candidate%/}"
      return 0
    }
  done
  return 1
}

install_zen() {
  local arch url archive extract source tmp profile=""
  local zen_bin="$zen_install_dir/zen"

  if [[ ! -x "$zen_bin" ]]; then
    arch="$(uname -m)"
    case "$arch" in
      x86_64|aarch64) ;;
      *) die "unsupported architecture for Zen Browser: $arch" ;;
    esac
    if [[ -n "$zen_version" ]]; then
      url="https://github.com/zen-browser/desktop/releases/download/${zen_version}/zen.linux-${arch}.tar.xz"
    else
      url="https://github.com/zen-browser/desktop/releases/latest/download/zen.linux-${arch}.tar.xz"
    fi
    log "installing Zen Browser from $url"
    if ((dry_run)); then
      log "[dry-run] download and extract into $zen_install_dir"
    else
      command -v curl >/dev/null 2>&1 || die "curl is required"
      command -v tar >/dev/null 2>&1 || die "tar is required"
      tmp="$(mktemp -d)"
      archive="$tmp/zen.tar.xz"
      extract="$tmp/extract"
      curl -fL --retry 3 --retry-delay 2 -o "$archive" "$url" \
        || { rm -rf "$tmp"; die "could not download Zen Browser"; }
      mkdir -p "$extract"
      tar -xJf "$archive" -C "$extract" \
        || { rm -rf "$tmp"; die "could not extract Zen Browser"; }
      source="$(find "$extract" -maxdepth 2 -type f -name zen -perm -u+x -printf '%h\n' | head -n1)"
      [[ -n "$source" ]] || { rm -rf "$tmp"; die "zen executable not found in the archive"; }
      if [[ -e "$zen_install_dir" ]]; then
        rm -rf "$tmp"
        die "$zen_install_dir exists without a usable zen executable; remove it and rerun"
      fi
      mkdir -p "$zen_install_dir"
      cp -a "$source/." "$zen_install_dir/"
      rm -rf "$tmp"
      [[ -x "$zen_bin" ]] || die "Zen installation failed: $zen_bin is missing"
    fi
  else
    log "Zen Browser already installed: $zen_bin"
  fi

  # These are also part of `link`; repeat them here so --only zen is useful.
  link_one "$repo_dir/home/.local/bin/zen" "$HOME/.local/bin/zen"
  render_zen_desktop

  if [[ -n "${ZEN_PROFILE_DIR:-}" ]]; then
    profile="$ZEN_PROFILE_DIR"
  else
    profile="$(find_zen_profile_with_theme || true)"
    if [[ -z "$profile" ]]; then
      profile="$(find_zen_profile_from_installs || true)"
    fi
    if [[ -z "$profile" ]]; then
      profile="$(find_any_zen_profile || true)"
    fi
  fi

  if [[ -z "$profile" ]]; then
    if ((dry_run)); then
      log "[dry-run] Zen has no profile yet; would start it headlessly and attach the theme"
      return 0
    fi
    log "creating the first Zen profile in headless mode"
    tmp="$(mktemp -d)"
    HOME="$HOME" XDG_CONFIG_HOME="$xdg_config" XDG_CACHE_HOME="$xdg_cache" \
      timeout 90s "$zen_bin" --headless --no-remote \
      --screenshot "$tmp/blank.png" about:blank >/dev/null 2>&1 || true
    rm -rf "$tmp"
    profile="$(find_zen_profile_from_installs || true)"
    [[ -n "$profile" ]] || profile="$(find_any_zen_profile || true)"
    if [[ -z "$profile" ]]; then
      die "Zen did not create a profile; start it once and rerun: ./bootstrap.sh --only zen"
    fi
  fi

  [[ -d "$profile" ]] || die "Zen profile not found: $profile"
  log "Zen profile: $profile"
  link_one "$repo_dir/configs/zen/chrome" "$profile/chrome"
  link_one "$repo_dir/configs/zen/user.js" "$profile/user.js"
}

# ── SDDM ──────────────────────────────────────────────────────────────────
install_sddm() {
  local source="$repo_dir/configs/sddm/themes/$sddm_theme_name"
  local config_source="$repo_dir/system/sddm.conf.d/20-theme.conf"
  local -a theme_as_root=() config_as_root=()
  local file dm

  [[ -d "$source" ]] || die "SDDM theme source not found: $source"
  [[ -f "$config_source" ]] || die "SDDM config source not found: $config_source"
  [[ -z "${SDDM_THEME_DIR:-}" ]] && theme_as_root=(sudo)
  [[ -z "${SDDM_CONFIG_DIR:-}" ]] && config_as_root=(sudo)

  log "installing SDDM theme to $sddm_theme_dir"
  run "${theme_as_root[@]}" install -d "$sddm_theme_dir"
  run "${theme_as_root[@]}" cp -a "$source/." "$sddm_theme_dir/"
  if ((${#theme_as_root[@]})); then
    run "${theme_as_root[@]}" chown -R "$(id -un):$(id -gn)" "$sddm_theme_dir"
  fi
  run "${theme_as_root[@]}" chmod -R u+rwX,go+rX "$sddm_theme_dir"

  log "selecting SDDM theme $sddm_theme_name"
  run "${config_as_root[@]}" install -d "$sddm_config_dir"
  run "${config_as_root[@]}" install -m 0644 "$config_source" \
    "$sddm_config_dir/20-theme.conf"

  if compgen -G "$sddm_config_dir/*.conf" >/dev/null 2>&1; then
    if grep -lqs '^\[Autologin\]' "$sddm_config_dir"/*.conf 2>/dev/null; then
      warn "Autologin is configured in $sddm_config_dir; the SDDM theme will not be shown until it is removed"
    fi
  fi
  for dm in gdm lightdm ly greetd; do
    if command -v systemctl >/dev/null 2>&1 \
      && systemctl is-enabled --quiet "${dm}.service" 2>/dev/null; then
      warn "${dm}.service is also enabled; disable it before using sddm"
    fi
  done
}

# ── services ──────────────────────────────────────────────────────────────
enable_services() {
  local dm
  command -v systemctl >/dev/null 2>&1 || {
    warn "systemctl not found; enable NetworkManager, bluetooth, sddm and docker manually"
    return 0
  }
  [[ -d /run/systemd/system ]] || {
    warn "systemd is not running; only configuration was installed"
    return 0
  }
  for dm in gdm lightdm ly greetd; do
    if systemctl is-enabled --quiet "${dm}.service" 2>/dev/null; then
      warn "${dm}.service is enabled and may conflict with sddm"
    fi
  done
  run sudo systemctl enable NetworkManager.service bluetooth.service sddm.service \
    docker.service docker.socket
  run sudo systemctl set-default graphical.target

  if (( add_docker_group )); then
    if getent group docker >/dev/null 2>&1; then
      if id -nG "$(id -un)" 2>/dev/null | tr ' ' '\n' | grep -qx docker; then
        log "user $(id -un) is already in the docker group"
      else
        run sudo usermod -aG docker "$(id -un)"
        log "added $(id -un) to the docker group; re-login to apply"
      fi
    else
      warn "docker group not found; install Docker before adding the user"
    fi
  fi
}

# ── theme ─────────────────────────────────────────────────────────────────
apply_theme() {
  local active palette_dir="$repo_dir/configs/rofi/themes/palettes"
  if [[ -z "$theme" ]]; then
    theme="$(sed -nE 's|^@import "palettes/([a-z0-9-]+)\.rasi".*|\1|p' \
      "$repo_dir/configs/rofi/themes/palette.rasi" | head -n1)"
  fi
  theme="${theme:-everforest-dark}"
  [[ -f "$palette_dir/$theme.rasi" ]] || die "unknown palette: $theme"
  command -v python3 >/dev/null 2>&1 || die "python3 is required for theme generation"

  log "applying palette: $theme"
  if ((dry_run)); then
    log "[dry-run] apply $theme to rofi, waybar, kitty, hyprland, nvim, dunst, zen, dolphin, sddm, hyprlock"
    return 0
  fi
  # mode.sh normally restarts running applications. During installation
  # they are not running yet, so only write the files.
  ROFI_RETV=1 ROFI_INFO="$theme" \
    THEME_SWITCHER_SKIP_RESTART=1 \
    SDDM_THEME_DIR="$sddm_theme_dir" \
    "$xdg_config/rofi/scripts/theme-switcher/mode.sh" >/dev/null

  active="$(sed -nE 's|^@import "palettes/([a-z0-9-]+)\.rasi".*|\1|p' \
    "$xdg_config/rofi/themes/palette.rasi" | head -n1)"
  [[ "$active" == "$theme" ]] || die "theme was not applied to rofi"
  [[ -f "$sddm_theme_dir/theme.conf.user" ]] \
    || warn "SDDM palette was not written; is $sddm_theme_dir installed?"
  [[ -f "$xdg_config/hyprlock/palette.conf" ]] \
    || warn "hyprlock palette was not generated"
  log "theme applied: $theme"
}

# ── main ──────────────────────────────────────────────────────────────────
log "repository: $repo_dir"
log "steps: ${steps[*]}"

for step in "${steps[@]}"; do
  case "$step" in
    multilib) configure_multilib ;;
    packages) install_packages ;;
    aur)      install_aur ;;
    postgres-init) init_postgres_cluster ;;
    link)     install_links ;;
    shell)    install_shell ;;
    zen)      install_zen ;;
    sddm)     install_sddm ;;
    services) enable_services ;;
    theme)    apply_theme ;;
  esac
done

if ((backup_used)); then
  log "previous configuration saved in: $backup_dir"
fi
log "done"
if step_enabled theme; then
  log "reboot, then choose 'Hyprland (uwsm-managed)' in SDDM"
fi
