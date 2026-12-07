#!/usr/bin/env bash
# Token guard for our own skills: SKILL.md at most 50 lines, description one line under 200 chars.
# Vendored skills under _later/ are not checked.
set -uo pipefail
root="${1:-.agents/skills}"
fail=0
for f in "$root"/*/SKILL.md; do
  [ -f "$f" ] || continue
  case "$f" in */_later/*) continue ;; esac
  n=$(wc -l < "$f")
  d=$(grep -m1 -E '^description:' "$f" | sed -E 's/^description:[[:space:]]*//')
  if [ "$n" -gt 50 ]; then echo "FAIL skill-size-lint: $f has $n lines (max 50)"; fail=1; fi
  if [ -z "$d" ]; then echo "FAIL skill-size-lint: $f has no one-line description"; fail=1; fi
  if [ "${#d}" -gt 200 ]; then echo "FAIL skill-size-lint: $f description is ${#d} chars (max 200)"; fail=1; fi
done
[ $fail -eq 0 ] && echo "PASS skill-size-lint"
exit $fail
