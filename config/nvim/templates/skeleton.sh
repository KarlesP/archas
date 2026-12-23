#!/usr/bin/env bash
# {{name}}: TODO one line on what this script does.
set -euo pipefail

fail() { printf 'ERROR: %s\n' "$1" >&2; exit 1; }

main() {
  [[ $# -eq 0 ]] || fail 'usage: {{name}}'
}

main "$@"
