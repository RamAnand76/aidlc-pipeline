#!/usr/bin/env bash
# Fails if the diff touches files outside SPEC "In scope", or is larger than max_diff_lines.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$(cd "$here/.." && pwd)"
. "$AIDLC_DIR/lib.sh"

spec="${SPEC_FILE:-SPEC.md}"
# The scope is read from the spec, so a spec changed during the run could widen it.
if [ -n "${SPEC_HASH:-}" ] && [ "$(git hash-object "$spec" 2>/dev/null)" != "$SPEC_HASH" ]; then echo "FAIL diff-scope: $spec was changed during the run"; exit 1; fi
[ -f "$spec" ] || { echo "SKIP diff-scope (no SPEC.md)"; exit 0; }
mapfile -t scope < <(spec_scope "$spec")
[ "${#scope[@]}" -eq 0 ] && { echo "FAIL diff-scope: SPEC has no In scope paths"; exit 1; }

always='^(aidlc-state\.md|ASSUMPTIONS\.md|QUESTIONS\.md|PAUSE\.md|\.aidlc/(metrics\.csv|last-failure\.txt|logs/.*))$'
bad=()
while IFS= read -r f; do
  [ -z "$f" ] && continue
  [[ "$f" =~ $always ]] && continue
  [[ -n "${SPEC_HASH:-}" && "$f" -ef "$spec" ]] && continue   # your own uncommitted spec (unchanged, checked above)
  ok=0
  for p in "${scope[@]}"; do
    p="${p%/}"
    # shellcheck disable=SC2053
    if [[ "$f" == $p || "$f" == $p/* ]]; then ok=1; break; fi
  done
  [ $ok -eq 0 ] && bad+=("$f")
done < <(changed_files)

if [ "${#bad[@]}" -gt 0 ]; then
  echo "FAIL diff-scope: outside scope: ${bad[*]:0:5}"
  exit 1
fi

max="$(budget max_diff_lines 600)"
lines="$(git diff HEAD --numstat 2>/dev/null | awk '{a+=$1;d+=$2} END{print a+d+0}')"
if [ "${lines:-0}" -gt "$max" ]; then
  echo "FAIL diff-scope: diff is $lines lines, cap is $max"
  exit 1
fi
echo "PASS diff-scope ($lines lines)"
