#!/usr/bin/env bash
# Antigravity CLI adapter (agy headless). One stage = one fresh headless run.
# Usage: antigravity.sh STAGE LABEL MODEL MAX_TURNS PROMPT_FILE OUT_JSON
# Flags checked against Antigravity's headless docs on 2026-12-06: -p, --output-format json, --model, --sandbox,
# --dangerously-skip-permissions, --print-timeout. Re-check with `agy --help` after updates.
# Safety: headless runs need tool permissions auto-approved, which has no per-command limits. So this adapter
# refuses to run outside the container (sandbox/run-sandboxed.sh sets AIDLC_IN_SANDBOX=1).
# No max-turns or cost flag exists: a wall-clock timeout is used (AIDLC_TIMEOUT seconds, default 1200).
# Model names in budgets.yaml are Claude names, so they are ignored. Set AIDLC_AGY_MODEL (see `agy models`).
set -euo pipefail
stage="$1"; label="$2"; model="$3"; turns="$4"; prompt_file="$5"; out="$6"
[ "${AIDLC_IN_SANDBOX:-0}" = 1 ] || { echo "FAIL antigravity adapter: runs only inside sandbox/run-sandboxed.sh (it auto-approves every tool call)." >&2; exit 2; }

t="${AIDLC_TIMEOUT:-1200}"
args=(-p "$(cat "$prompt_file")" --output-format json --sandbox --dangerously-skip-permissions --print-timeout "${t}s")
[ -n "${AIDLC_AGY_MODEL:-}" ] && args+=(--model "$AIDLC_AGY_MODEL")

raw="${out%.json}.agy.json"; rc=0
timeout "$((t + 30))" agy "${args[@]}" > "$raw" || rc=$?

jq '{usage:{input_tokens:(.usage.input_tokens // 0), output_tokens:((.usage.output_tokens // 0) + (.usage.thinking_tokens // 0)), cache_read_input_tokens:(.usage.cache_read_tokens // 0)},
     total_cost_usd:0, num_turns:(.num_turns // 0), result:(.response // .error // ""), status:.status}' "$raw" > "$out" 2>/dev/null \
  || printf '{"usage":{},"total_cost_usd":0,"num_turns":0,"result":""}\n' > "$out"
[ "$rc" -eq 0 ] && [ "$(jq -r '.status // "SUCCESS"' "$out")" = SUCCESS ] || exit 1
