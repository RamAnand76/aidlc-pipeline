#!/usr/bin/env bash
# Cheap UI checks on changed files. For a real web check, install Hallmark and run its sloplint.
set -uo pipefail
files="$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null | sort -u | grep -E '\.(html|css|scss|tsx|jsx|vue|svelte|dart)$' )"
[ -z "$files" ] && { echo "PASS slop-check (no UI files changed)"; exit 0; }
bad=""
for f in $files; do
  [ -f "$f" ] || continue
  if grep -qiE 'lorem ipsum|your (name|text|title) here|click here|placeholder text|TODO|FIXME|console\.log|debugPrint\(|print\(' "$f"; then bad="$bad $f"; fi
done
if [ -n "$bad" ]; then echo "FAIL slop-check: placeholder or debug text in:$bad"; exit 1; fi
hex="$(grep -lE '#[0-9a-fA-F]{6}\b|Color\(0x[0-9A-Fa-f]{8}\)' $files 2>/dev/null | grep -viE 'token|theme' | head -3 | tr '\n' ' ')"
[ -n "$hex" ] && echo "WARN slop-check: hardcoded colors in $hex(use tokens)" || echo "PASS slop-check"
exit 0
