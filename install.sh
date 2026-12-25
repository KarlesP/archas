#!/usr/bin/env bash
# Post-install setup for a minimal Arch system: drivers, Hyprland desktop,
# dev toolchain, apps, security baseline. Run as your normal user (uses sudo).
# Safe to rerun: every step skips work that is already done.
set -euo pipefail

readonly LSM_PARAM='lsm=landlock,lockdown,yama,integrity,apparmor,bpf'
readonly CRAFT_APPS=(wordcraft gridcraft deckcraft)
readonly CRAFT_REPO_BASE='https://github.com/storytold'
readonly CRAFT_SRC_DIR="${HOME}/src"
readonly CRAFT_STAMP_DIR="${HOME}/.local/state/archas/built"
readonly HYPR_DIR="${HOME}/.config/hypr"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly DOTFILES_DIR="${SCRIPT_DIR}/config"
readonly SPLASH_DIR="${SCRIPT_DIR}/default/plymouth"
readonly SPLASH_THEME='boot-splash'
readonly OS_NAME='ARCHAS'
readonly SYSTEM_DIR="${SCRIPT_DIR}/default"
# cheap kernel self-protection; lockdown and module signing are left out because NVIDIA DKMS modules are unsigned
readonly KERNEL_HARDENING_PARAMS=(
  slab_nomerge init_on_alloc=1 page_alloc.shuffle=1 randomize_kstack_offset=on vsyscall=none
)

readonly DESKTOP_PACKAGES=(
  hyprland waybar ghostty fuzzel mako hyprlock hypridle hyprpaper mission-center
  greetd greetd-tuigreet
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk hyprpolkitagent
  pipewire pipewire-pulse wireplumber
  qt5-wayland qt6-wayland grim slurp wl-clipboard
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
)

readonly DEV_PACKAGES=(
  base-devel git github-cli rustup docker docker-compose neovim nano opencode
  nodejs npm python uv go zig terraform aws-cli-v2 azure-cli jq ffmpeg
  pkgconf fontconfig libxkbcommon gtk3
)

# Neovim: search tools for Telescope, the project generator, and language servers (rust-analyzer comes from rustup)
readonly NEOVIM_PACKAGES=(
  ripgrep fd python-cookiecutter
  lua-language-server pyright typescript-language-server gopls zls bash-language-server
)

readonly APP_PACKAGES=(
  code obsidian firefox thunderbird steam vlc obs-studio bitwarden
  proton-vpn-gtk-app
)

readonly SECURITY_PACKAGES=(ufw apparmor arch-audit fwupd)

warnings=()

log() { printf '\n==> %s\n' "$1"; }

warn() { warnings+=("$1"); printf 'WARNING: %s\n' "$1" >&2; }

fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

install_packages() { sudo pacman -S --needed --noconfirm "$@"; }

check_preconditions() {
  [[ ${EUID} -ne 0 ]] || fail 'run as your normal user, not root (the script calls sudo itself)'
  [[ -f /etc/arch-release ]] || fail 'this script only supports Arch Linux'
  [[ -d "${DOTFILES_DIR}" ]] || fail "config folder missing next to install.sh: ${DOTFILES_DIR}"
  [[ -f "${SPLASH_DIR}/logo.png" ]] || fail "boot logo missing: ${SPLASH_DIR}/logo.png"
  [[ -d "${SYSTEM_DIR}/etc" ]] || fail "hardening files missing next to install.sh: ${SYSTEM_DIR}/etc"
  command -v sudo >/dev/null || fail 'sudo is not installed: pacman -S sudo, then add your user to wheel'
  curl -fsS --max-time 10 -o /dev/null https://archlinux.org || fail 'no network: cannot reach archlinux.org'
}

enable_multilib() {
  # steam and lib32-nvidia-utils live in multilib
  grep -q '^\[multilib\]' /etc/pacman.conf && return
  sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
}

detect_virtualization() {
  # exits 1 and prints "none" on bare metal, which is a valid answer here
  systemd-detect-virt || true
}

has_nvidia_gpu() { lspci | grep -qi 'nvidia'; }

installed_kernel_headers() {
  local kernel
  for kernel in linux linux-lts linux-zen linux-hardened; do
    if pacman -Q "${kernel}" >/dev/null 2>&1; then printf '%s-headers\n' "${kernel}"; fi
  done
}

install_vm_drivers() {
  install_packages open-vm-tools mesa ollama
  sudo systemctl enable --now vmtoolsd.service
}

install_nvidia_drivers() {
  local headers
  mapfile -t headers < <(installed_kernel_headers)
  install_packages "${headers[@]}" nvidia-open-dkms nvidia-utils lib32-nvidia-utils \
    libva-nvidia-driver ollama-cuda
  printf 'options nvidia_drm modeset=1 fbdev=1\n' | sudo tee /etc/modprobe.d/nvidia.conf >/dev/null
  # early KMS: load the modules from the initramfs so the console hands over cleanly
  printf 'MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)\n' |
    sudo tee /etc/mkinitcpio.conf.d/nvidia.conf >/dev/null
  sudo mkinitcpio -P
}

install_microcode() {
  if grep -q 'AuthenticAMD' /proc/cpuinfo; then install_packages amd-ucode; return; fi
  if grep -q 'GenuineIntel' /proc/cpuinfo; then install_packages intel-ucode; fi
}

install_drivers() {
  local virtualization
  virtualization="$(detect_virtualization)"
  if [[ ${virtualization} != 'none' ]]; then
    log "virtual machine (${virtualization}): installing guest drivers"
    install_vm_drivers
    return
  fi
  install_microcode
  # pciutils provides lspci; without it the NVIDIA check below would quietly answer "no"
  install_packages pciutils
  if has_nvidia_gpu; then install_nvidia_drivers; return; fi
  install_packages mesa ollama
}

install_paru() {
  command -v paru >/dev/null && return
  local build_dir
  build_dir="$(mktemp -d)"
  git clone --depth 1 https://aur.archlinux.org/paru-bin.git "${build_dir}/paru-bin"
  (cd "${build_dir}/paru-bin" && makepkg -si --noconfirm)
  rm -rf "${build_dir}"
}

install_zen_browser() {
  pacman -Q zen-browser-bin >/dev/null 2>&1 && return
  paru -S --needed --noconfirm zen-browser-bin
}

install_rust() {
  rustup default stable
  rustup component add rust-analyzer
}

install_neovim_plugins() {
  # "restore" installs the plugin versions pinned in lazy-lock.json, not whatever is newest
  if ! nvim --headless '+Lazy! restore' +qa; then
    warn 'Neovim plugins were not installed; start nvim with a network connection to retry'
  fi
}

install_claude_code() {
  command -v claude >/dev/null && return
  [[ -x "${HOME}/.local/bin/claude" ]] && return
  local installer
  installer="$(mktemp)"
  # saved to a file first so a truncated download cannot run half a script
  curl -fsSL https://claude.ai/install.sh -o "${installer}"
  bash "${installer}"
  rm -f "${installer}"
}

add_craft_app_to_menu() {
  # Launcher entry and icon, so the app shows up in the app list.
  local app="$1" source_dir="$2"
  local display_name="${app^}"
  display_name="${display_name/craft/Craft}"
  mkdir -p "${HOME}/.local/share/icons" "${HOME}/.local/share/applications"
  cp -r "${source_dir}/assets/app-icon/hicolor" "${HOME}/.local/share/icons/"
  # absolute Exec: ~/.local/bin is on PATH in shells only, not in the session the launcher runs in
  cat >"${HOME}/.local/share/applications/ai.storyteller.${app}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${display_name}
Exec=${HOME}/.local/bin/${app} %F
Icon=ai.storyteller.${app}
Terminal=false
StartupWMClass=ai.storyteller.${app}
Categories=Office;
EOF
}

install_craft_app() {
  # Builds one of the *craft apps from source; all three share the same repo layout.
  # shortcut: build deps beyond pkgconf/fontconfig/libxkbcommon/gtk3 are unverified,
  # add the missing packages to DEV_PACKAGES when a build names them
  local app="$1"
  local source_dir="${CRAFT_SRC_DIR}/${app}"
  if [[ -d "${source_dir}/.git" ]]; then
    git -C "${source_dir}" pull --ff-only
  else
    mkdir -p "${CRAFT_SRC_DIR}"
    git clone "${CRAFT_REPO_BASE}/${app}" "${source_dir}"
  fi
  # cleanup deletes the build folder, so without this check every rerun would recompile for minutes
  if craft_app_is_current "${app}" "${source_dir}"; then return; fi
  (cd "${source_dir}" && cargo build --release -p "${app}" -p "${app}-cli")
  install -Dm755 "${source_dir}/target/release/${app}" "${HOME}/.local/bin/${app}"
  install -Dm755 "${source_dir}/target/release/${app}-cli" "${HOME}/.local/bin/${app}-cli"
  add_craft_app_to_menu "${app}" "${source_dir}"
  mkdir -p "${CRAFT_STAMP_DIR}"
  git -C "${source_dir}" rev-parse HEAD >"${CRAFT_STAMP_DIR}/${app}.commit"
}

craft_app_is_current() {
  # True when the installed binary was built from the commit now checked out.
  local app="$1" source_dir="$2"
  local stamp="${CRAFT_STAMP_DIR}/${app}.commit"
  [[ -x "${HOME}/.local/bin/${app}" && -f "${stamp}" ]] || return 1
  [[ "$(<"${stamp}")" == "$(git -C "${source_dir}" rev-parse HEAD)" ]]
}

remove_orphan_packages() {
  # Packages pulled in as dependencies that nothing needs any more (mostly build-only ones).
  local orphans
  mapfile -t orphans < <(pacman -Qdtq) # pacman exits 1 when there are none; the empty list below covers that
  ((${#orphans[@]} > 0)) || return 0
  sudo pacman -Rns --noconfirm "${orphans[@]}"
}

cleanup_after_install() {
  # Frees what only the installation needed. All of it is downloaded or rebuilt again on demand.
  local app
  for app in "${CRAFT_APPS[@]}"; do rm -rf "${CRAFT_SRC_DIR:?}/${app}/target"; done
  rm -rf "${HOME}/.cargo/registry" "${HOME}/.cargo/git" "${HOME}/.cache/paru"
  # not "pacman -Scc --noconfirm": it answers the cache question with its default, which is no
  sudo find /var/cache/pacman/pkg -mindepth 1 -delete
  remove_orphan_packages
}

install_craft_apps() {
  local app
  for app in "${CRAFT_APPS[@]}"; do install_craft_app "${app}"; done
}

enable_firewall() {
  sudo ufw default deny incoming
  sudo ufw default allow outgoing
  sudo ufw --force enable
  sudo systemctl enable --now ufw.service
}

add_kernel_param() {
  # Appends one kernel command-line parameter if it is not there yet.
  # With /etc/kernel/cmdline (unified kernel image) it only takes effect after the
  # boot image is rebuilt, which install_boot_splash does at the end.
  local param="$1"
  if sudo test -f /etc/kernel/cmdline; then
    sudo grep -qw -- "${param}" /etc/kernel/cmdline || sudo sed -i "1 s|\$| ${param}|" /etc/kernel/cmdline
    return
  fi
  if sudo test -d /boot/loader/entries; then
    # $1/$2 are expanded by the inner sh, not this shell
    # shellcheck disable=SC2016
    sudo find /boot/loader/entries -name '*.conf' -exec sh -c \
      'grep -qw -- "$2" "$1" || sed -i "/^options/ s|\$| $2|" "$1"' _ {} "${param}" \;
    return
  fi
  warn "kernel parameter '${param}' not added: add it to your bootloader by hand"
}

enable_apparmor() {
  sudo systemctl enable apparmor.service
  add_kernel_param "${LSM_PARAM}"
}

install_hardening_files() {
  # every file under default/etc carries an ARCHAS-specific name, so overwriting on rerun is safe
  local source_file
  while IFS= read -r -d '' source_file; do
    sudo install -Dm644 "${source_file}" "/${source_file#"${SYSTEM_DIR}/"}"
  done < <(find "${SYSTEM_DIR}/etc" -type f -print0)
  sudo sysctl --system >/dev/null
  sudo systemctl try-restart systemd-resolved.service
  if systemctl is-active --quiet sshd.service; then sudo systemctl reload sshd.service; fi
}

harden_kernel() {
  local param
  for param in "${KERNEL_HARDENING_PARAMS[@]}"; do add_kernel_param "${param}"; done
}

harden_docker() {
  # Published container ports bypass ufw. Binding them to localhost by default closes
  # that hole; expose one on purpose with: docker run -p 0.0.0.0:8080:80 ...
  sudo test -e /etc/docker/daemon.json && return
  sudo mkdir -p /etc/docker
  sudo tee /etc/docker/daemon.json >/dev/null <<'EOF'
{
  "ip": "127.0.0.1",
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" }
}
EOF
  sudo systemctl try-restart docker.service
}

lock_root_account() {
  # root gets no password login; administration goes through sudo.
  # shortcut: the systemd emergency shell needs a root password, so recovery is by live USB or snapshot
  # This script already runs as a sudo user, so locking here cannot remove the last admin.
  sudo install -Dm755 "${SCRIPT_DIR}/bin/archas-root" /usr/local/bin/archas-root
  sudo archas-root lock
}

set_os_name() {
  # Only the display name changes; ID stays "arch" so tools that check it keep working.
  # shortcut: an update of the `filesystem` package can restore the stock file, rerun this script then
  local wanted
  wanted="$(sed -e "s/^NAME=.*/NAME=\"${OS_NAME}\"/" -e "s/^PRETTY_NAME=.*/PRETTY_NAME=\"${OS_NAME}\"/" \
    -e '/^LOGO=/d' -e 's/^ANSI_COLOR=.*/ANSI_COLOR="38;2;236;227;200"/' /usr/lib/os-release)"
  [[ "$(cat /etc/os-release)" == "${wanted}" ]] && return
  sudo rm -f /etc/os-release # stock file is a symlink into /usr/lib, writing through it would edit the package's copy
  printf '%s\n' "${wanted}" | sudo tee /etc/os-release >/dev/null
}

remove_arch_branding() {
  # stock presets paint the Arch logo before the boot splash starts; takes effect at the image rebuild
  sudo sed -i -E 's# ?--splash [^" ]+##' /etc/mkinitcpio.d/*.preset
  # only the installer's default hostname is replaced, never one the user chose
  if [[ "$(hostnamectl hostname)" == 'archlinux' ]]; then sudo hostnamectl hostname "${OS_NAME,,}"; fi
}

install_boot_splash() {
  local theme_dir="/usr/share/plymouth/themes/${SPLASH_THEME}"
  install_packages plymouth
  sudo install -Dm644 -t "${theme_dir}" "${SPLASH_DIR}"/*
  # the plymouth hook must run after udev/systemd and before any disk-encryption hook
  if ! grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf; then
    sudo sed -i -E '/^HOOKS=/ s/\b(udev|systemd)\b/\1 plymouth/' /etc/mkinitcpio.conf
  fi
  grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf ||
    fail 'could not add the plymouth hook to HOOKS in /etc/mkinitcpio.conf'
  add_kernel_param quiet
  add_kernel_param splash
  sudo plymouth-set-default-theme -R "${SPLASH_THEME}" # -R rebuilds the boot image
}

enable_snapshots() {
  [[ "$(findmnt -no FSTYPE /)" == 'btrfs' ]] || { warn 'root is not btrfs: snapshots skipped'; return; }
  install_packages snapper snap-pac
  sudo snapper list-configs | grep -q '^root' && return
  if [[ -e /.snapshots ]]; then
    warn '/.snapshots already exists: create the snapper root config by hand'
    return
  fi
  sudo snapper -c root create-config /
}

harden_system() {
  install_packages "${SECURITY_PACKAGES[@]}"
  enable_firewall
  enable_apparmor
  install_hardening_files
  harden_kernel
  harden_docker
  lock_root_account
  enable_snapshots
  sudo systemctl enable fstrim.timer
  # docker.socket only: the daemon starts on first use. User is NOT added to the
  # docker group, because that group is root-equivalent; use `sudo docker`.
  sudo systemctl enable docker.socket
}

configure_login() {
  local session_command='Hyprland'
  if command -v start-hyprland >/dev/null; then session_command='start-hyprland'; fi
  sudo tee /etc/greetd/config.toml >/dev/null <<EOF
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --greeting ${OS_NAME} --cmd ${session_command}"
user = "greeter"
EOF
  sudo systemctl enable greetd.service
}

write_hyprland_gpu_config() {
  if [[ "$(detect_virtualization)" != 'none' ]]; then
    # software GL for apps: GPU terminals crash on VMware's SVGA3D driver (wl_surface.attach error)
    printf 'hl.config({ cursor = { no_hardware_cursors = true } })\nhl.env("LIBGL_ALWAYS_SOFTWARE", "1")\n' \
      >"${HYPR_DIR}/gpu.lua"
    return
  fi
  if has_nvidia_gpu; then
    cat >"${HYPR_DIR}/gpu.lua" <<'EOF'
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
EOF
    return
  fi
  : >"${HYPR_DIR}/gpu.lua"
}

install_dotfiles() {
  local generated_config="${HYPR_DIR}/hyprland.lua"
  mkdir -p "${HYPR_DIR}"
  # Hyprland writes an example config on first start; that one is not a user rice
  if [[ -f "${generated_config}" ]] && grep -q 'autogenerated = true' "${generated_config}"; then
    rm "${generated_config}"
  fi
  # --update=none: never overwrite a config that is already there
  cp -r --update=none "${DOTFILES_DIR}/." "${HOME}/.config/"
  chmod +x "${HYPR_DIR}/power-menu.sh"
  write_hyprland_gpu_config
}

add_local_bin_to_path() {
  # claude and wordcraft install to ~/.local/bin, which Arch does not put on PATH
  grep -qF '.local/bin' "${HOME}/.bashrc" && return
  # shellcheck disable=SC2016
  printf '\nexport PATH="$HOME/.local/bin:$PATH"\n' >>"${HOME}/.bashrc"
}

print_summary() {
  log 'done'
  if ((${#warnings[@]} > 0)); then
    printf 'Warnings to act on:\n'
    printf '  - %s\n' "${warnings[@]}"
  fi
  printf 'Reboot to start the graphical login: sudo reboot\n'
}

main() {
  check_preconditions
  log 'updating system';        enable_multilib; sudo pacman -Syu --noconfirm
  log 'drivers';                install_drivers
  log 'desktop';                install_packages "${DESKTOP_PACKAGES[@]}"
  log 'developer tools';        install_packages "${DEV_PACKAGES[@]}" "${NEOVIM_PACKAGES[@]}"
  log 'applications';           install_packages "${APP_PACKAGES[@]}"
  log 'rust toolchain';         install_rust
  log 'AUR helper and Zen';     install_paru; install_zen_browser
  log 'Claude Code';            add_local_bin_to_path; install_claude_code
  log 'security baseline';      harden_system
  log 'OS name and boot splash'; set_os_name; remove_arch_branding; install_boot_splash
  log 'login and Hyprland';     configure_login; install_dotfiles
  log 'Neovim plugins';         install_neovim_plugins
  log 'WordCraft, GridCraft, DeckCraft (from source)'; install_craft_apps
  log 'cleanup';                cleanup_after_install
  print_summary
}

main "$@"
