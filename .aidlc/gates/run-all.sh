#!/usr/bin/env bash
# Runs all gates. Prints one line per gate. Exit 1 if any gate fails.
# Usage: run-all.sh [label]
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
label="${1:-base}"
fail=0
mkdir -p .aidlc
: > .aidlc/last-failure.txt

gates="diff-scope secret-scan dep-guard lint types test"
case "$label" in ui-web|ui-mobile|figma-to-code) gates="$gates slop-check" ;; integration) gates="$gates smoke" ;; esac

for g in $gates; do
  out="$(bash "$here/$g.sh" "$label" 2>&1)"; rc=$?
  line="$(printf '%s\n' "$out" | grep -E '^(PASS|FAIL|SKIP|WARN)' | head -1)"
  [ -z "$line" ] && line="$( [ $rc -eq 0 ] && echo "PASS $g" || echo "FAIL $g" )"
  echo "$line"
  if [ $rc -ne 0 ]; then
    fail=1
    { echo "== $g"; printf '%s\n' "$out" | tail -n 20; } >> .aidlc/last-failure.txt
  fi
done
exit $fail
