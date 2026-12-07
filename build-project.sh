#!/usr/bin/env bash
# The whole flow in one command: REQUIREMENTS.md in, a reviewable branch out.
#   1. plan-project.sh   -> ARCHITECTURE.md, decision records, ASSUMPTIONS.md, ordered spec queue
#   2. queue.sh --stack  -> every spec built, tested, reviewed and committed on one branch
# Usage: ./build-project.sh [REQUIREMENTS.md] [--agent claude] [--max-usd 20] [--stop-at 06:00] [--max-specs 25] [--checkpoint module|N] [--max-tokens N] [--resume] [--spec-timeout 5400]
# Your two touchpoints: write REQUIREMENTS.md, then review and test the result (read .aidlc/queue-report.md first).
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; cd "$root"
REQ="REQUIREMENTS.md"; AGENT=claude; QARGS=(); RESUME=0
while [ $# -gt 0 ]; do
  case "$1" in
    --agent) AGENT="$2"; shift 2 ;;
    --max-usd|--stop-at|--max-specs|--spec-timeout|--checkpoint|--max-tokens) QARGS+=("$1" "$2"); shift 2 ;;
    --resume) RESUME=1; shift ;;
    -*) echo "unknown option $1"; exit 2 ;;
    *) REQ="$1"; shift ;;
  esac
done
[ $RESUME -eq 1 ] || bash ./plan-project.sh "$REQ" --agent "$AGENT" || { echo "build-project: planning failed. Fix the problem above and re-run."; exit 1; }
bash ./queue.sh --agent "$AGENT" --stack "${QARGS[@]}"
rc=$?
echo
echo "Done. Read in this order:"
echo "  1. .aidlc/queue-report.md   (what finished, failed, was skipped or flagged)"
echo "  2. ASSUMPTIONS.md           (every guess the agents made)"
echo "  3. ARCHITECTURE.md and docs/adr/"
echo "  4. git log / git diff on branch $(git rev-parse --abbrev-ref HEAD), then run and test the app yourself"
echo "Failed specs: partial work is in 'git stash list'."
exit $rc
