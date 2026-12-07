#!/usr/bin/env bash
# Turns REQUIREMENTS.md into ARCHITECTURE.md, decision records, ASSUMPTIONS.md and an ordered queue of SPEC files.
# Usage: ./plan-project.sh [REQUIREMENTS.md] [--agent claude|codex|antigravity]
# Writes no source code. Result is committed on a new branch aidlc/plan-<time>. Then run: ./queue.sh --stack
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; cd "$root"
AIDLC_DIR="$root/.aidlc"; . "$AIDLC_DIR/lib.sh"
REQ="REQUIREMENTS.md"; AGENT=claude
while [ $# -gt 0 ]; do case "$1" in --agent) AGENT="$2"; shift 2;; -*) echo "unknown option $1"; exit 2;; *) REQ="$1"; shift;; esac; done
[ -f "$REQ" ] || { echo "FAIL plan: $REQ not found. Copy REQUIREMENTS.template.md and fill it in."; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "FAIL plan: not a git repo"; exit 2; }
adapter="$root/adapters/$AGENT.sh"; [ -f "$adapter" ] || { echo "FAIL plan: no adapter for '$AGENT'"; exit 2; }
git diff --quiet HEAD -- . ":!$REQ" ':!.aidlc/metrics.csv' || { echo "FAIL plan: uncommitted changes; commit or stash first"; exit 2; }
mkdir -p .aidlc/logs .aidlc/queue; [ -f .aidlc/metrics.csv ] || : > .aidlc/metrics.csv

SPEC_FILE="$REQ"; label=planner; tier=project; RETRIES_USED=0; export SPEC_FILE
. "$AIDLC_DIR/stage-lib.sh"
max_specs="$(budget plan_max_specs 25)"; model="$(budget project_plan_model sonnet)"; turns="$(budget project_plan_max_turns 40)"

cur="$(git rev-parse --abbrev-ref HEAD)"
case "$cur" in aidlc/*) ;; *) git checkout -q -b "aidlc/plan-$(date +%Y%m%d-%H%M%S)" ;; esac
[ -f ASSUMPTIONS.md ] || printf '# Assumptions made by the agent\nReview these. Each line: [spec] what was assumed, why, how to change it.\n\n' > ASSUMPTIONS.md
rm -f .aidlc/queue/*.md .aidlc/queue/order.txt

prompt="Follow AGENTS.md and .agents/skills/task-planner/SKILL.md. AUTONOMY=autonomous. Requirements file: $REQ. Write ARCHITECTURE.md, docs/adr/, ASSUMPTIONS.md and the SPEC queue in .aidlc/queue/ (max $max_specs specs). Do not write source code. Never ask questions: log assumptions. Reply in under 8 lines."
echo "planning from $REQ with $AGENT ..."
run_stage plan-project "$model" "$turns" "$prompt" || { echo "FAIL plan: agent error"; exit 1; }

# Only planning files may change
allowed='^(ARCHITECTURE\.md|ASSUMPTIONS\.md|docs/.*|REQUIREMENTS\.md|aidlc-state\.md)$'
stray="$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } | sort -u | grep -vE "$allowed" || true )"
[ -z "$stray" ] || { echo "FAIL plan: the planner changed files it must not: $(echo $stray | cut -c1-200). Inspect with git status."; exit 1; }

check() {
  mapfile -t specs < <(find .aidlc/queue -maxdepth 1 -name '*.md' | LC_ALL=C sort)
  [ "${#specs[@]}" -ge 1 ] || { echo "no spec files were written to .aidlc/queue/"; return 1; }
  [ "${#specs[@]}" -le "$max_specs" ] || { echo "too many specs (${#specs[@]}); the limit is $max_specs. Merge small ones."; return 1; }
  [ -s ARCHITECTURE.md ] || { echo "ARCHITECTURE.md is missing or empty"; return 1; }
  [ "$(spec_field "${specs[-1]}" Type || true)" = integration ] || { echo "the last spec must have Type: integration"; return 1; }
  bash "$AIDLC_DIR/validate-spec.sh" "${specs[@]}"
}
if ! problems="$(check)"; then
  echo "plan check found problems; giving the planner one repair pass:"; echo "$problems" | head -n 20
  run_stage plan-project "$model" "$turns" "You wrote a plan with these problems. Fix only these, keep everything else: $(echo "$problems" | head -n 20 | tr '\n' ';' | cut -c1-1500). Follow .agents/skills/task-planner/SKILL.md." || { echo "FAIL plan: repair run failed"; exit 1; }
  problems="$(check)" || { echo "FAIL plan: still invalid after repair:"; echo "$problems" | head -n 20; exit 1; }
fi

git add -A
git commit -q -m "aidlc(plan): architecture, decisions and spec queue from $REQ" || true
n="$(find .aidlc/queue -maxdepth 1 -name '*.md' | wc -l)"
echo "plan ready: $n specs in .aidlc/queue/ (not committed: that folder is git-ignored), docs on $(git rev-parse --abbrev-ref HEAD)"
for f in $(find .aidlc/queue -maxdepth 1 -name '*.md' | LC_ALL=C sort); do printf '  %s  [%s] %s\n' "$(basename "$f")" "$(spec_field "$f" Type)" "$(awk '/^## Goal/{f=1;next} /^## /{f=0} f&&NF{print; exit}' "$f" | cut -c1-70)"; done
echo "Next: read ASSUMPTIONS.md if you like, then ./queue.sh --stack --agent $AGENT"
