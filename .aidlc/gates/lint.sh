#!/usr/bin/env bash
# Runs the lint command from project-profile.yaml. Flutter label uses flutter_lint_cmd.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"
key=lint_cmd; [ "${1:-}" = "ui-mobile" ] && key=flutter_lint_cmd
cmd="$(profile $key)"
[ -z "$cmd" ] && { echo "SKIP lint (no $key)"; exit 0; }
dir=""; [ "$key" = flutter_lint_cmd ] && dir="$(profile mobile_dir)"
if (cd "${dir:-.}" 2>/dev/null && eval "$cmd") >/tmp/aidlc_lint.out 2>&1; then echo "PASS lint"; else tail -n 20 /tmp/aidlc_lint.out; echo "FAIL lint: $cmd"; exit 1; fi
