#!/usr/bin/env bash
# AI-DLC runner. You write SPEC.md. The agent codes. Gates check. The runner commits to a branch. Never pushes.
# Usage: ./run-aidlc.sh [--spec SPEC.md] [--agent claude] [--approved] [--dry-run] [--review | --no-review] [--review-agent NAME]
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$root"
export AIDLC_DIR="$root/.aidlc"
. "$AIDLC_DIR/lib.sh"

SPEC_FILE="SPEC.md"; AGENT="claude"; APPROVED=0; DRY=0; REVIEW_FORCE=""; REVIEW_AGENT_OVERRIDE=""; REVIEW_FIXED=""
while [ $# -gt 0 ]; do
  case "$1" in
    --spec) SPEC_FILE="$2"; shift 2 ;;
    --agent) AGENT="$2"; shift 2 ;;
    --approved) APPROVED=1; shift ;;
    --dry-run) DRY=1; shift ;;
    --review) REVIEW_FORCE=all; shift ;;
    --no-review) REVIEW_FORCE=off; shift ;;
    --review-agent) REVIEW_AGENT_OVERRIDE="$2"; shift 2 ;;
    *) echo "unknown option $1"; exit 2 ;;
  esac
done
export SPEC_FILE
. "$AIDLC_DIR/review-stage.sh"
adapter="$root/adapters/$AGENT.sh"
[ -f "$adapter" ] || { echo "FAIL runner: no adapter for $AGENT"; exit 2; }
[ -f "$SPEC_FILE" ] || { echo "FAIL runner: $SPEC_FILE not found (copy SPEC.template.md)"; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "FAIL runner: not a git repo"; exit 2; }
export SPEC_HASH="$(git hash-object "$SPEC_FILE")"   # lets diff-scope tell your spec from one the agent edited

mkdir -p .aidlc/logs
rm -f .aidlc/logs/review.md .aidlc/logs/gates.txt .aidlc/logs/review.json
[ -f .aidlc/metrics.csv ] || echo "timestamp,spec,label,tier,stage,model,input_tokens,output_tokens,cost_usd,turns,retries,result,rubric" > .aidlc/metrics.csv

# 1. Route (zero tokens)
{ read -r label; read -r tier; read -r paths; } < <("$AIDLC_DIR/router.sh" "$SPEC_FILE"; echo)
readfirst=""
if [ -n "$paths" ]; then readfirst="$(echo "$paths" | tr ',' ' ')"; fi
echo "route: type=$label tier=$tier"

# 2. Human pause check
pause_hit=""
pause_text="$(sed -E 's/<!--.*-->//' "$SPEC_FILE"; spec_scope "$SPEC_FILE" || true)"   # HTML comments are template help text, not content
while IFS= read -r pat; do
  [ -z "$pat" ] && continue
  case "$pat" in \#*) continue ;; esac
  if grep -qiE "$pat" <<<"$pause_text"; then pause_hit="$pause_hit $pat"; fi
done < "$AIDLC_DIR/policy/human-pause.txt"
SENSITIVE=""
autonomy="$(budget autonomy autonomous)"
if [ -n "$pause_hit" ] && [ $APPROVED -eq 0 ] && [ "$(budget pause_mode defer)" = defer ]; then
  SENSITIVE="$(echo $pause_hit | tr ' ' ',')"
  echo "NOTE: sensitive area ($SENSITIVE). Running on the branch only; this run is flagged for closer review and gets an AI review pass."
elif [ -n "$pause_hit" ] && [ $APPROVED -eq 0 ]; then
  printf 'PAUSED for human approval. Matched:%s\nReview SPEC.md, then re-run with --approved.\n' "$pause_hit" > PAUSE.md
  state_set STATUS PAUSED
  echo "PAUSED: sensitive area ($pause_hit ). See PAUSE.md. Re-run with --approved."
  exit 3
fi

if [ $DRY -eq 1 ]; then
  echo "dry-run: would read first: ${readfirst:-none}"; echo "dry-run: stages: $([ "$tier" = small ] && echo build || echo 'plan build')"; exit 0
fi

# 2b. Figma frame (fetched here, so the token never reaches the agent)
if [ "$label" = figma-to-code ]; then bash "$AIDLC_DIR/figma-fetch.sh" "$SPEC_FILE" || { echo "FAIL figma fetch. Nothing was sent to the agent."; exit 2; }; fi
unset FIGMA_TOKEN   # the agent processes started below must never inherit it

# 3. Branch (never work on main)
cur="$(git rev-parse --abbrev-ref HEAD)"
case "$cur" in
  aidlc/*) ;;
  *) git diff --quiet HEAD -- . ':!SPEC.md' ':!aidlc-state.md' ':!PAUSE.md' ':!.aidlc/metrics.csv' || { echo "FAIL runner: uncommitted changes; commit or stash first"; exit 2; }
     goal_slug="$(date +%Y%m%d-%H%M%S)-$(basename "$SPEC_FILE" .md | tr -c "A-Za-z0-9\n" - | cut -c1-30)"
     git checkout -q -b "aidlc/$goal_slug"; echo "branch: aidlc/$goal_slug" ;;
esac

goal="$(awk '/^## Goal/{f=1;next} /^## /{f=0} f && NF{print; exit}' "$SPEC_FILE")"
state_set TYPE "$label"
state_set STATUS RUNNING
rm -f QUESTIONS.md
START_LINE="$(wc -l < .aidlc/metrics.csv)"

# helper: run one stage
. "$AIDLC_DIR/stage-lib.sh"

RETRIES_USED=0
# Autonomous mode: an agent that asks a question gets ONE pass to answer it itself with the safest simple option.
ensure_assumptions() { [ -f ASSUMPTIONS.md ] || printf '# Assumptions made by the agent\nReview these. Each line: [spec] what was assumed, why, how to change it.\n\n' > ASSUMPTIONS.md; }
ensure_assumptions
resolve_questions() { # stage model turns
  [ "$autonomy" = autonomous ] && [ -f QUESTIONS.md ] || return 1
  echo "autonomy: agent asked questions; letting it decide and log assumptions (one pass)"
  cp QUESTIONS.md .aidlc/logs/questions.first.md
  run_stage "$1" "$2" "$3" "$common You wrote QUESTIONS.md. Answer each question yourself with the safest, simplest option, append one line per answer to ASSUMPTIONS.md, delete QUESTIONS.md, and continue the task. Stop again with QUESTIONS.md ONLY if you would need a secret or credential, or the action is destructive or irreversible." || return 1
  [ ! -f QUESTIONS.md ]
}
common="Follow AGENTS.md. AUTONOMY=$autonomy. Task file: $SPEC_FILE. Type: $label. Read first: ${readfirst:-none}. Update aidlc-state.md. Reply in under 8 lines."

# 4. Plan stage (large only)
if [ "$tier" = large ]; then
  state_set STAGE plan
  run_stage plan "$(budget plan_model haiku)" "$(budget large_plan_max_turns 12)" \
    "$common STAGE=plan. Do not edit code. Find the exact files to change (use search or GitNexus). Write TARGET_FILES (paths, comma separated) and DECISIONS (one line each, pick the recommended option) in aidlc-state.md. If the spec is unclear, write QUESTIONS.md and stop." || { state_set STATUS FAILED; echo "FAIL plan stage (agent error)"; exit 1; }
  if [ -f QUESTIONS.md ] && ! resolve_questions plan "$(budget plan_model haiku)" "$(budget large_plan_max_turns 12)"; then state_set STATUS QUESTIONS; echo "STOPPED: agent has questions it cannot decide alone. Answer in SPEC.md, delete QUESTIONS.md, re-run."; exit 4; fi
fi

# 5. Build stage with gate retries
state_set STAGE build
if [ "$tier" = small ]; then model="$(budget small_model sonnet)"; turns="$(budget small_max_turns 15)"; else model="$(budget build_model sonnet)"; turns="$(budget large_build_max_turns 25)"; fi
extra=""; [ "$tier" = large ] && extra=" and TARGET_FILES"
prompt="$common STAGE=build. Implement the acceptance criteria. Edit only In scope paths${extra}. Add tests. Run .aidlc/gates/run-all.sh $label and fix failures. Set STATUS: READY in aidlc-state.md when gates pass."
max_retries="$(budget retries 2)"
while :; do
  run_stage build "$model" "$turns" "$prompt" || { state_set STATUS FAILED; echo "FAIL build stage (agent error)"; exit 1; }
  if [ -f QUESTIONS.md ] && ! resolve_questions build "$model" "$turns"; then state_set STATUS QUESTIONS; echo "STOPPED: agent has questions it cannot decide alone. See QUESTIONS.md."; exit 4; fi
  bash .aidlc/gates/run-all.sh "$label" > .aidlc/logs/gates.txt 2>&1 && gates_rc=0 || gates_rc=$?
  cat .aidlc/logs/gates.txt
  if [ "$gates_rc" -eq 0 ]; then break; fi
  if [ "$RETRIES_USED" -ge "$max_retries" ]; then
    state_set STATUS FAILED; echo "FAIL: gates still failing after $RETRIES_USED retries. See .aidlc/last-failure.txt"; exit 1
  fi
  RETRIES_USED=$((RETRIES_USED+1))
  prompt="Follow AGENTS.md. Task file: $SPEC_FILE. Gates failed. Fix only these failures, change nothing else, then stop:
$(head -n 40 .aidlc/last-failure.txt)"
done

# 6. Second-pass review (read-only, separate run), then one fix round for high findings
review_stage
review_fix_round

# 7. Commit to the branch (never push) and write the PR description
state_set STATUS DONE
git add -A   # logs, runs, PAUSE.md, QUESTIONS.md, metrics.csv are in .gitignore
if git diff --cached --quiet -- . ':!aidlc-state.md' ':!ASSUMPTIONS.md'; then
  state_set STATUS FAILED; echo "FAIL: the agent made no changes besides notes. Nothing was committed."; git reset -q; exit 1
fi
if git commit -q -m "aidlc($label): ${goal:-task}"; then
  branch="$(git rev-parse --abbrev-ref HEAD)"
  rundir=".aidlc/runs/$(echo "$branch" | tr '/' '_')-$(date +%H%M%S)"
  mkdir -p "$rundir"
  cp .aidlc/logs/gates.txt "$rundir/gates.txt" 2>/dev/null || true
  cp .aidlc/logs/review.md "$rundir/review.md" 2>/dev/null || true
  { printf 'LABEL=%q\nGOAL=%q\nBRANCH=%q\nSPEC=%q\nCOMMIT=%q\nSTART_LINE=%q\nREVIEW_AGENT=%q\nREVIEW_FIXED=%q\nSENSITIVE=%q\n' \
      "$label" "${goal:-task}" "$branch" "$SPEC_FILE" "$(git rev-parse HEAD)" "$START_LINE" "$REVIEW_AGENT_USED" "$REVIEW_FIXED" "$SENSITIVE"; } > "$rundir/meta.env"
  prfile="$(bash "$AIDLC_DIR/pr.sh" "$rundir" 2>/dev/null || true)"
  echo "committed on $branch. Review the diff, then merge yourself."
  [ -n "$prfile" ] && echo "PR description: $prfile  (to push and open a draft PR yourself: .aidlc/pr.sh $rundir --open)"
else
  echo "nothing to commit (the agent made no changes)"; exit 1
fi
