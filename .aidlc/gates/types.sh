#!/usr/bin/env bash
# Runs the type-check command from project-profile.yaml. Skipped for Flutter (analyze covers it).
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"
[ "${1:-}" = "ui-mobile" ] && { echo "SKIP types (flutter analyze covers it)"; exit 0; }
cmd="$(profile types_cmd)"
[ -z "$cmd" ] && { echo "SKIP types (no types_cmd)"; exit 0; }
if eval "$cmd" >/tmp/aidlc_types.out 2>&1; then echo "PASS types"; else tail -n 20 /tmp/aidlc_types.out; echo "FAIL types: $cmd"; exit 1; fi
