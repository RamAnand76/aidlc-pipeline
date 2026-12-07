#!/usr/bin/env bash
# Rule-based router. Uses zero model tokens.
# Usage: router.sh SPEC.md  ->  prints three lines: label, tier, read-first paths
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIDLC_DIR="$here"
. "$here/lib.sh"

spec="${1:-SPEC.md}"
[ -f "$spec" ] || { echo "FAIL router: $spec not found" >&2; exit 2; }

label="$(spec_field "$spec" Type || true)"
tier="$(spec_field "$spec" Size || true)"
case "$label" in integration|data-migration|figma-to-code|perf|i18n|observability|e2e|a11y|api|db|ui-web|ui-mobile|tests|bugfix|refactor|review-feedback|contract-sync|deps-upgrade|release-ci|scaffold|devops|docs|ml|security) ;; *) label="" ;; esac
case "$tier" in small|large) ;; *) tier="large" ;; esac

if [ -z "$label" ]; then
  text="$(sed -E 's/<!--.*-->//' "$spec" | tr 'A-Z' 'a-z')"
  while IFS=$'\t' read -r pattern lab; do
    [ -z "${pattern:-}" ] && continue
    if grep -qE "$pattern" <<<"$text"; then label="$lab"; break; fi
  done < "$here/router-rules.tsv"
fi
[ -z "$label" ] && label="base"

paths="$(awk -F'\t' -v l="$label" '$1==l{print $2}' "$here/skill-map.tsv")"
printf '%s\n%s\n%s\n' "$label" "$tier" "$paths"
