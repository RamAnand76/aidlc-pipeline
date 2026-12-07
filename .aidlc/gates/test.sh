#!/usr/bin/env bash
# Runs the test command from project-profile.yaml. Flutter label uses flutter_test_cmd.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"
key=test_cmd; [ "${1:-}" = "ui-mobile" ] && key=flutter_test_cmd
cmd="$(profile $key)"
[ -z "$cmd" ] && { echo "SKIP test (no $key)"; exit 0; }
dir=""; [ "$key" = flutter_test_cmd ] && dir="$(profile mobile_dir)"
if (cd "${dir:-.}" 2>/dev/null && eval "$cmd") >/tmp/aidlc_test.out 2>&1; then echo "PASS test"; else tail -n 20 /tmp/aidlc_test.out; echo "FAIL test: $cmd"; exit 1; fi
