#!/usr/bin/env bash
# Sourced by run-aidlc.sh. Second-pass review by a separate, read-only agent run.
# Sets REVIEW_VERDICT (PASS|CHANGES|UNAVAILABLE|SKIPPED) and REVIEW_HIGH (count of [high] findings).
# Zero cost when review_mode is off, or large with a small task.
REVIEW_VERDICT=SKIPPED; REVIEW_HIGH=0; REVIEW_AGENT_USED=""

_snapshot() { git add -A -- . ':!aidlc-state.md' >/dev/null 2>&1; git write-tree; }

review_stage() {
  local mode agent radapter before after
  mode="${REVIEW_FORCE:-$(budget review_mode large)}"
  [ -n "${SENSITIVE:-}" ] && [ "$mode" = large ] && mode=all   # sensitive areas always get a review (unless review_mode is off)
  case "$mode" in
    off) return 0 ;;
    large) [ "$tier" = large ] || return 0 ;;
    all) ;;
    *) echo "WARN review: unknown review_mode '$mode', skipped"; return 0 ;;
  esac
  agent="${REVIEW_AGENT_OVERRIDE:-$(budget review_agent same)}"; [ "$agent" = same ] && agent="$AGENT"
  radapter="$root/adapters/$agent.sh"
  [ -f "$radapter" ] || { echo "WARN review: no adapter '$agent', skipped"; return 0; }

  before="$(_snapshot)"
  git diff --cached HEAD > .aidlc/logs/review.diff
  [ -s .aidlc/logs/review.diff ] || return 0

  REVIEW_AGENT_USED="$agent"
  rm -f .aidlc/logs/review.md
  local rprompt="Follow .agents/skills/task-ai-review/SKILL.md. Task file: $SPEC_FILE. Diff to review: .aidlc/logs/review.diff. You are read-only: edit nothing, run nothing that writes. Reply in the exact format the skill gives."
  if ! STAGE_ADAPTER="$radapter" STAGE_LABEL=review AIDLC_READONLY=1 \
       run_stage review "$(budget review_model sonnet)" "$(budget review_max_turns 10)" "$rprompt"; then
    REVIEW_VERDICT=UNAVAILABLE; echo "WARN review: reviewer run failed; continuing without it"
    printf 'VERDICT: UNAVAILABLE\nThe reviewer run failed. Review the diff yourself.\n' > .aidlc/logs/review.md; return 0
  fi

  after="$(_snapshot)"
  if [ "$before" != "$after" ]; then
    state_set STATUS FAILED
    echo "FAIL review: the reviewer changed files, which it must not do. Inspect with git status and git diff. Nothing was committed."
    exit 1
  fi

  jq -r '.result // ""' .aidlc/logs/review.json 2>/dev/null | head -n 60 > .aidlc/logs/review.md
  REVIEW_VERDICT="$(sed -n 's/^VERDICT: *\([A-Z]*\).*/\1/p' .aidlc/logs/review.md | head -1)"
  [ -z "$REVIEW_VERDICT" ] && REVIEW_VERDICT=UNAVAILABLE
  REVIEW_HIGH="$(grep -c '^\[high\]' .aidlc/logs/review.md || true)"
  echo "review ($agent): $REVIEW_VERDICT, $REVIEW_HIGH high finding(s). See .aidlc/logs/review.md"
}

# One fix round for [high] findings. Only well-formed finding lines are passed on, trimmed, so text from the diff cannot steer the builder.
review_fix_round() {
  [ "$REVIEW_VERDICT" = CHANGES ] && [ "$REVIEW_HIGH" -gt 0 ] || return 0
  [ "$(budget review_fix_rounds 1)" -ge 1 ] || return 0
  local findings
  findings="$(grep -E '^\[high\] [^ ]+:[0-9]+ - ' .aidlc/logs/review.md | head -n 10 | cut -c1-300)"
  [ -n "$findings" ] || return 0
  echo "review: running one fix round for high findings"
  run_stage fix "$model" "$turns" "Follow AGENTS.md. Task file: $SPEC_FILE. A reviewer found these problems. Fix only these, change nothing else, then stop:
$findings" || { state_set STATUS FAILED; echo "FAIL fix round (agent error)"; exit 1; }
  bash .aidlc/gates/run-all.sh "$label" > .aidlc/logs/gates.txt 2>&1 && gates_rc=0 || gates_rc=$?
  cat .aidlc/logs/gates.txt
  [ "$gates_rc" -eq 0 ] || { state_set STATUS FAILED; echo "FAIL: gates failed after the review fix round. See .aidlc/last-failure.txt"; exit 1; }
  REVIEW_FIXED=1
}
