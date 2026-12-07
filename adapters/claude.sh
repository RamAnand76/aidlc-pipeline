#!/usr/bin/env bash
# Claude Code adapter. One stage = one fresh headless run.
# Usage: claude.sh STAGE LABEL MODEL MAX_TURNS PROMPT_FILE OUT_JSON
# Verify flags with `claude --help` after CLI updates; flag names can change.
set -euo pipefail
stage="$1"; label="$2"; model="$3"; turns="$4"; prompt_file="$5"; out="$6"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AIDLC_DIR="$here/.aidlc"; . "$AIDLC_DIR/lib.sh"

allow="$(awk -F'\t' -v l="$label" '$1==l{print $2}' "$AIDLC_DIR/policy/tool-allowlist.txt")"
[ -z "$allow" ] && allow="$(awk -F'\t' '$1=="default"{print $2}' "$AIDLC_DIR/policy/tool-allowlist.txt")"
deny="$(grep -vE '^\s*(#|$)' "$AIDLC_DIR/policy/deny-list.txt" | paste -sd, -)"
budget_usd="$(budget max_budget_usd 1.00)"

args=(-p "$(cat "$prompt_file")" --model "$model" --max-turns "$turns"
      --allowedTools "$allow" --disallowedTools "$deny" --output-format json)
[ -f .mcp.json ] && args+=(--mcp-config .mcp.json)
[ -n "${AIDLC_USE_BUDGET_FLAG-1}" ] && args+=(--max-budget-usd "$budget_usd")

claude "${args[@]}" > "$out"
