#!/usr/bin/env bash
# Sourced by run-aidlc.sh and plan-project.sh. Needs: SPEC_FILE, label, tier, RETRIES_USED, adapter (path to adapter script).
# Optional env: STAGE_ADAPTER, STAGE_LABEL. Logs tokens to .aidlc/metrics.csv.
run_stage() { # stage model turns prompt
  local stage="$1" model="$2" turns="$3" prompt="$4" pf out rc=0
  pf=".aidlc/logs/$stage.prompt.txt"; out=".aidlc/logs/$stage.json"
  printf '%s\n' "$prompt" > "$pf"
  bash "${STAGE_ADAPTER:-$adapter}" "$stage" "${STAGE_LABEL:-$label}" "$model" "$turns" "$pf" "$out" || rc=$?
  local it ot cost tn
  it=$(jq -r '((.usage.input_tokens // 0) + (.usage.cache_creation_input_tokens // 0) + (.usage.cache_read_input_tokens // 0))' "$out" 2>/dev/null || echo 0)
  ot=$(jq -r '(.usage.output_tokens // 0)' "$out" 2>/dev/null || echo 0)
  cost=$(jq -r '(.total_cost_usd // 0)' "$out" 2>/dev/null || echo 0)
  tn=$(jq -r '(.num_turns // 0)' "$out" 2>/dev/null || echo 0)
  echo "$(date -Is),$SPEC_FILE,$label,$tier,$stage,$model,$it,$ot,$cost,$tn,$RETRIES_USED,$([ $rc -eq 0 ] && echo ok || echo error),"  >> .aidlc/metrics.csv
  return $rc
}
