#!/usr/bin/env bash
# Copies .agents/skills (source of truth) into each tool's skills folder.
# Copies, not symlinks, so it works on Windows too. _later/ is never copied: it stays lazy.
set -euo pipefail
src=".agents/skills"
[ -d "$src" ] || { echo "no $src here"; exit 1; }
targets="${*:-.claude/skills .codex/skills}"
for t in $targets; do
  rm -rf "$t"; mkdir -p "$t"
  for d in "$src"/*/; do
    n="$(basename "$d")"
    [ "$n" = "_later" ] && continue
    cp -r "$d" "$t/$n"
  done
  echo "synced -> $t ($(ls "$t" | wc -l) skills)"
done
bash .aidlc/gates/skill-size-lint.sh "$src"
