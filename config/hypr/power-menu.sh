#!/usr/bin/env bash
# System menu: pick an action in fuzzel. Bound to SUPER+Escape and the bar's power icon.
set -euo pipefail

update_and_restart() {
  # Runs in a terminal because the upgrade asks for the sudo password and a yes/no.
  # Restarts only if the upgrade succeeded; on failure the window stays open with the error.
  ghostty -e bash -c '
    if paru -Syu; then
      systemctl reboot
    else
      echo
      read -rp "Update failed, not restarting. Press Enter to close. "
    fi'
}

# fuzzel exits non-zero when the menu is dismissed, which is a normal "no choice"
choice="$(printf 'Lock\nLog out\nRestart\nUpdate and restart\nShut down' | fuzzel --dmenu --lines 5 --width 22)" || exit 0

case "${choice}" in
  'Lock') hyprlock ;;
  'Log out') hyprctl dispatch 'hl.dsp.exit()' ;;
  'Restart') systemctl reboot ;;
  'Update and restart') update_and_restart ;;
  'Shut down') systemctl poweroff ;;
esac
