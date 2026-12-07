#!/usr/bin/env bash
# Fails if any vendored skill file changed since you vetted it (hash pin check).
set -uo pipefail
d=".agents/skills/_later/vendor"
[ -f "$d/SHA256SUMS" ] || { echo "SKIP vendor-verify (no SHA256SUMS)"; exit 0; }
if (cd "$d" && sha256sum -c --quiet SHA256SUMS 2>/dev/null); then echo "PASS vendor-verify"; else echo "FAIL vendor-verify: a vendored skill changed or is missing. Re-vet, then run: (cd $d && find . -type f ! -name SHA256SUMS | LC_ALL=C sort | xargs sha256sum > SHA256SUMS)"; exit 1; fi
