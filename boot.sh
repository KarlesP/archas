#!/usr/bin/env bash
# One-line entry point: fetches this repo and runs install.sh from it.
#   curl -fsSL https://raw.githubusercontent.com/KarlesP/archas/main/boot.sh | bash
set -euo pipefail

readonly REPO_URL='https://github.com/KarlesP/archas.git'
readonly REPO_BRANCH='main'
readonly INSTALL_DIR="${HOME}/.local/share/archas"

fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

fetch_repo() {
  if [[ -d "${INSTALL_DIR}/.git" ]]; then
    git -C "${INSTALL_DIR}" pull --ff-only
    return
  fi
  [[ ! -e "${INSTALL_DIR}" ]] || fail "${INSTALL_DIR} exists but is not a clone of this repo: move it away and rerun"
  git clone --depth 1 --branch "${REPO_BRANCH}" "${REPO_URL}" "${INSTALL_DIR}"
}

main() {
  [[ ${EUID} -ne 0 ]] || fail 'run as your normal user, not root (the script calls sudo itself)'
  command -v sudo >/dev/null || fail 'sudo is not installed: pacman -S sudo, then add your user to wheel'
  sudo pacman -S --needed --noconfirm git
  fetch_repo
  # stdin is the curl pipe when started as "curl | bash"; the installer's prompts need the terminal
  exec bash "${INSTALL_DIR}/install.sh" </dev/tty
}

main "$@"
