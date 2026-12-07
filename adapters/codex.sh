#!/usr/bin/env bash
# Codex CLI adapter (codex exec). One stage = one fresh headless run.
# Usage: codex.sh STAGE LABEL MODEL MAX_TURNS PROMPT_FILE OUT_JSON
# Flags checked against the official Codex docs on 2026-12-06. Re-check with `codex exec --help` after updates.
# Differences from the Claude adapter:
#  - No per-command tool allowlist or deny-list: Codex limits risk with its sandbox (workspace-write: no writes outside the project, no network by default).
#  - No max-turns or budget flag: a wall-clock timeout is used instead (AIDLC_TIMEOUT seconds, default 1200).
#  - Model names in budgets.yaml are Claude names, so they are ignored. Set AIDLC_CODEX_MODEL to pick a model; otherwise your Codex default is used.
set -euo pipefail
stage="$1"; label="$2"; model="$3"; turns="$4"; prompt_file="$5"; out="$6"
last="${out%.json}.last.txt"; events="${out%.json}.events.jsonl"

if [ -n "${OPENAI_API_KEY:-}" ] && ! codex login status >/dev/null 2>&1; then
  codex login --api-key "$OPENAI_API_KEY" >/dev/null 2>&1 || true
fi

sb=workspace-write; [ "${AIDLC_READONLY:-0}" = 1 ] && sb=read-only
args=(exec --sandbox "$sb" --ask-for-approval never --json -o "$last" -)
[ -n "${AIDLC_CODEX_MODEL:-}" ] && args+=(--model "$AIDLC_CODEX_MODEL")

rc=0
timeout "${AIDLC_TIMEOUT:-1200}" codex "${args[@]}" < "$prompt_file" > "$events" || rc=$?

# Normalise to the shape the runner reads. Event field names are not documented, so search for any usage object (last one wins).
jq -s --rawfile res "$last" '
  ([.. | objects | select(has("input_tokens") or has("output_tokens"))] | last // {}) as $u
  | {usage:{input_tokens:($u.input_tokens // 0), output_tokens:($u.output_tokens // 0), cache_read_input_tokens:($u.cached_input_tokens // $u.cache_read_input_tokens // 0)},
     total_cost_usd:0, num_turns:0, result:$res}' "$events" > "$out" 2>/dev/null \
  || printf '{"usage":{},"total_cost_usd":0,"num_turns":0,"result":""}\n' > "$out"
exit $rc
