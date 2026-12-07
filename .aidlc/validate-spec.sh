#!/usr/bin/env bash
# Checks queue SPEC files are well formed. Prints one problem per line; exit 1 if any.
# Usage: validate-spec.sh FILE...   (Depends: entries are checked against the other files given)
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; . "$here/lib.sh"
types="api db ui-web ui-mobile tests bugfix refactor review-feedback contract-sync deps-upgrade release-ci scaffold devops docs ml security e2e a11y perf i18n observability data-migration figma-to-code integration"
bad=0; p() { echo "$1: $2"; bad=1; }
stems=" $(for f in "$@"; do basename "$f" .md; done | tr '\n' ' ') "
for f in "$@"; do
  n="$(basename "$f")"
  t="$(spec_field "$f" Type || true)"; sz="$(spec_field "$f" Size || true)"
  [[ " $types " == *" $t "* ]] || p "$n" "Type '$t' is not a known label"
  [[ "$sz" == small || "$sz" == large ]] || p "$n" "Size must be small or large"
  grep -qE '^## Goal' "$f" && [ -n "$(awk '/^## Goal/{f=1;next} /^## /{f=0} f&&NF' "$f" | head -1)" ] || p "$n" "missing Goal text"
  [ "$(awk '/^## Acceptance criteria/{f=1;next} /^## /{f=0} f&&/^- \[/' "$f" | wc -l)" -ge 1 ] || p "$n" "needs at least one '- [ ]' acceptance criterion"
  mapfile -t sc < <(spec_scope "$f")
  [ "${#sc[@]}" -ge 1 ] || p "$n" "In scope has no paths"
  for x in "${sc[@]}"; do case "$x" in /*|*..*|"~"*) p "$n" "unsafe In scope path: $x" ;; esac; done
  [ "$t" = figma-to-code ] && [ -z "$(spec_field_raw "$f" Figma || true)" ] && p "$n" "figma-to-code needs a Figma: link"
  for x in $(spec_depends "$f"); do [[ "$stems" == *" $x "* ]] || p "$n" "Depends on unknown spec '$x'"; done
done
exit $bad
