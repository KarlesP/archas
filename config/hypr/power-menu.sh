#!/usr/bin/env bash
set -euo pipefail

update_and_restart() {
  ghostty -e bash -c '
    if paru -Syu; then
      systemctl reboot
    else
      echo
      read -rp "Update failed, not restarting. Press Enter to close. "
    fi'
}

choice="$(printf 'Lock\nSleep\nLog out\nRestart\nUpdate and restart\nShut down' | fuzzel --dmenu --lines 6 --width 22)" || exit 0

case "${choice}" in
  'Lock') hyprlock ;;
  'Sleep') systemctl suspend ;;
  'Log out') hyprctl dispatch 'hl.dsp.exit()' ;;
  'Restart') systemctl reboot ;;
  'Update and restart') update_and_restart ;;
  'Shut down') systemctl poweroff ;;
esac
