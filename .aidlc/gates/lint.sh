#!/usr/bin/env bash
# lint gate. Command comes from lint_cmd in project-profile.yaml; see ../checks.sh.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"; . "$AIDLC_DIR/checks.sh"
run_check lint "${1:-}"
