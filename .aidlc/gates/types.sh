#!/usr/bin/env bash
# types gate. Command comes from types_cmd in project-profile.yaml; see ../checks.sh.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"; . "$AIDLC_DIR/checks.sh"
[ "${1:-}" = "ui-mobile" ] && [ -n "$(profile flutter_lint_cmd)" ] && { echo "SKIP types (flutter analyze covers it)"; exit 0; }
run_check types "${1:-}"
