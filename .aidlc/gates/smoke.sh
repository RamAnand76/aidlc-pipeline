#!/usr/bin/env bash
# Whole-app smoke check (label integration only). Runs smoke_cmd from project-profile.yaml.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"; . "$AIDLC_DIR/lib.sh"
cmd="$(profile smoke_cmd)"
[ -z "$cmd" ] && { echo "SKIP smoke (no smoke_cmd in project-profile.yaml)"; exit 0; }
if eval "$cmd" >/tmp/aidlc_smoke.out 2>&1; then echo "PASS smoke"; else tail -n 20 /tmp/aidlc_smoke.out; echo "FAIL smoke: $cmd"; exit 1; fi
