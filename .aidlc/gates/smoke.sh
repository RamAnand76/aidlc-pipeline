#!/usr/bin/env bash
# smoke gate. Command comes from smoke_cmd in project-profile.yaml; see ../checks.sh.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"; . "$AIDLC_DIR/checks.sh"
run_check smoke "${1:-}"
