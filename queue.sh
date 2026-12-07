#!/usr/bin/env bash
# Runs several SPEC files one after another (for example overnight). Each runs through run-aidlc.sh.
# Usage: ./queue.sh [--agent claude] [--stack] [--max-specs N] [--max-usd X] [--stop-at HH:MM] [--spec-timeout SECONDS] [-- extra run-aidlc.sh args]
# Put SPEC files in .aidlc/queue/ (run in name order: 01-login.md, 02-profile.md), or list file names in .aidlc/queue/order.txt.
# Default: every spec gets its own branch from the branch you start on. --stack: specs build on top of each other on one branch.
# Failed, paused (needs approval) and question-stopped specs are skipped and reported; the queue never approves anything for you.
# Checkpoints (you review, then re-run the same command to continue; finished specs are remembered in .aidlc/queue/done.txt):
#   --checkpoint N        stop after N specs were built this session
#   --checkpoint module   stop after the last spec of each Module: group
#   --max-tokens N        stop when input+output tokens this session reach N (cached tokens not counted)
#   --status              show done / remaining / average tokens per spec, then exit
# The queue stops when a limit is hit. USD limit uses cost the agent reports (Claude only; others report 0).
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; cd "$root"
AGENT=claude; STACK=0; CHECK=""; MAX_TOKENS=""; STATUS=0; MAX_SPECS=20; MAX_USD=""; STOP_AT=""; SPEC_TIMEOUT=5400; EXTRA=()
while [ $# -gt 0 ]; do
  case "$1" in
    --agent) AGENT="$2"; shift 2 ;;
    --stack) STACK=1; shift ;;
    --max-specs) MAX_SPECS="$2"; shift 2 ;;
    --max-usd) MAX_USD="$2"; shift 2 ;;
    --checkpoint) CHECK="$2"; shift 2 ;;
    --max-tokens) MAX_TOKENS="$2"; shift 2 ;;
    --status) STATUS=1; shift ;;
    --stop-at) STOP_AT="$2"; shift 2 ;;
    --spec-timeout) SPEC_TIMEOUT="$2"; shift 2 ;;
    --) shift; EXTRA=("$@"); break ;;
    *) echo "unknown option $1"; exit 2 ;;
  esac
done
. "$root/.aidlc/lib.sh"
qdir=".aidlc/queue"; report=".aidlc/queue-report.md"
declare -A result_of
[ -d "$qdir" ] || { echo "FAIL queue: $qdir not found. Create it and put SPEC files in it."; exit 2; }
git rev-parse --git-dir >/dev/null 2>&1 || { echo "FAIL queue: not a git repo"; exit 2; }
if [ -f "$qdir/order.txt" ]; then mapfile -t specs < <(grep -vE '^\s*(#|$)' "$qdir/order.txt" | sed "s#^#$qdir/#")
else mapfile -t specs < <(find "$qdir" -maxdepth 1 -name '*.md' | LC_ALL=C sort); fi
[ "${#specs[@]}" -gt 0 ] || { echo "FAIL queue: no spec files in $qdir"; exit 2; }

donef="$qdir/done.txt"; touch "$donef"
modof() { grep -iE "^Module:" "$1" 2>/dev/null | head -1 | sed -E 's/^[^:]+:[[:space:]]*//; s/[[:space:]]*<!--.*$//; s/[[:space:]]+$//'; }
if [ $STATUS -eq 1 ]; then
  nd=0; nt=${#specs[@]}; for sp in "${specs[@]}"; do grep -qxF "$(basename "$sp" .md)" "$donef" && nd=$((nd+1)); done
  tok="$(awk -F, '$12=="ok"{t+=$7+$8} END{print t+0}' .aidlc/metrics.csv 2>/dev/null)"; runs="$(grep -c . "$donef")"
  echo "specs: $nd done, $((nt-nd)) remaining, of $nt"
  [ "$runs" -gt 0 ] && echo "average so far: $((tok / runs)) tokens per finished spec (input+output, cached not counted); estimate to finish: $(( (tok / runs) * (nt-nd) ))"
  echo "next up:"; for sp in "${specs[@]}"; do grep -qxF "$(basename "$sp" .md)" "$donef" || echo "  $(basename "$sp")  module: $(modof "$sp")"; done | head -8
  exit 0
fi
base="$(git rev-parse --abbrev-ref HEAD)"
case "$base" in aidlc/plan-*) ;; aidlc/*) [ $STACK -eq 1 ] || { echo "FAIL queue: you are on $base. Switch to your main branch first."; exit 2; } ;; esac
git diff --quiet HEAD -- . ':!aidlc-state.md' ':!.aidlc/metrics.csv' || { echo "FAIL queue: uncommitted changes. Commit or stash first."; exit 2; }
mkdir -p .aidlc/logs; [ -f .aidlc/metrics.csv ] || : > .aidlc/metrics.csv
start_line="$(wc -l < .aidlc/metrics.csv)"; started="$(date +%s)"
spent() { tail -n +"$((start_line + 1))" .aidlc/metrics.csv | awk -F, '{c+=$9} END{printf "%.2f", c+0}'; }
tokens() { tail -n +"$((start_line + 1))" .aidlc/metrics.csv | awk -F, '{t+=$7+$8} END{print t+0}'; }
built=0
past_stop() { [ -n "$STOP_AT" ] || return 1; [ "$(date +%s)" -ge "$(date -d "today $STOP_AT" +%s 2>/dev/null || echo 9999999999)" ]; }

{ echo "# Queue report"; echo "started: $(date -Is), agent: $AGENT, mode: $([ $STACK -eq 1 ] && echo stacked || echo 'one branch per spec'), base: $base"; echo
  echo "| # | spec | result | branch | note |"; echo "|---|---|---|---|---|"; } > "$report"

n=0; stopped=""
for spec in "${specs[@]}"; do
  [ -f "$spec" ] || { echo "| - | $spec | MISSING | | file not found |" >> "$report"; continue; }
  n=$((n+1))
  if [ "$n" -gt "$MAX_SPECS" ]; then stopped="max specs ($MAX_SPECS)"; fi
  if [ -z "$stopped" ] && past_stop; then stopped="stop time $STOP_AT"; fi
  if [ -z "$stopped" ] && [ -n "$MAX_USD" ] && awk -v s="$(spent)" -v m="$MAX_USD" 'BEGIN{exit !(s>=m)}'; then stopped="usd limit $MAX_USD (spent $(spent))"; fi
  stem0="$(basename "$spec" .md)"
  if [ -z "$stopped" ] && grep -qxF "$stem0" "$donef"; then result_of[$stem0]=DONE; echo "| $n | $spec | ALREADY DONE | | from an earlier session |" >> "$report"; continue; fi
  if [ -z "$stopped" ] && [ -n "$MAX_TOKENS" ] && [ "$(tokens)" -ge "$MAX_TOKENS" ]; then stopped="token limit $MAX_TOKENS (used $(tokens))"; fi
  if [ -z "$stopped" ] && [ "$CHECK" = module ] && [ -n "${prev_mod+x}" ] && [ "$built" -gt 0 ] && [ "$(modof "$spec")" != "$prev_mod" ]; then stopped="checkpoint: module '$prev_mod' finished, review it"; fi
  if [ -z "$stopped" ] && [[ "$CHECK" =~ ^[0-9]+$ ]] && [ "$built" -ge "$CHECK" ]; then stopped="checkpoint: $built specs built, review them"; fi
  if [ -n "$stopped" ]; then echo "| $n | $spec | NOT RUN | | stopped: $stopped |" >> "$report"; continue; fi

  stem="$(basename "$spec" .md)"; blocked=""
  for dep in $(spec_depends "$spec"); do
    case "${result_of[$dep]:-NONE}" in DONE*) ;; *) blocked="$dep (${result_of[$dep]:-not run})" ;; esac
  done
  if [ -n "$blocked" ]; then result_of[$stem]=SKIPPED; echo "| $n | $spec | SKIPPED | | needs $blocked |" >> "$report"; continue; fi
  [ $STACK -eq 1 ] || git checkout -q "$base"
  echo "== [$n/${#specs[@]}] $spec"
  timeout "$SPEC_TIMEOUT" bash ./run-aidlc.sh --spec "$spec" --agent "$AGENT" "${EXTRA[@]}" > ".aidlc/logs/queue-$n.txt" 2>&1; rc=$?
  tail -n 3 ".aidlc/logs/queue-$n.txt"
  br="$(git rev-parse --abbrev-ref HEAD)"
  case "$rc" in
    0) res=DONE; note="review the branch" ;;
    1) res=FAILED; note="see .aidlc/logs/queue-$n.txt" ;;
    2) res=ERROR; note="runner could not start; see log" ;;
    3) res=PAUSED; note="needs your approval: re-run with --approved" ;;
    4) res=QUESTIONS; note="agent asked questions; see QUESTIONS.md in log" ;;
    124) res=TIMEOUT; note="exceeded $SPEC_TIMEOUT s" ;;
    *) res="EXIT $rc"; note="" ;;
  esac
  if [ "$rc" -ne 0 ]; then
    # keep the failed attempt but get the tree clean so the next spec can start
    if ! git diff --quiet HEAD -- . ':!aidlc-state.md' ':!.aidlc/metrics.csv' || [ -n "$(git ls-files --others --exclude-standard)" ]; then
      git stash push -u -q -m "queue: $spec ($res)" && note="$note; partial work saved in git stash"
    fi
    git checkout -q -- aidlc-state.md 2>/dev/null || true
    rm -f PAUSE.md QUESTIONS.md
  fi
  if [ "$rc" -eq 0 ]; then
    pr="$(ls -dt .aidlc/runs/* 2>/dev/null | head -1)"; note="$note; PR text: $pr/pr.md"
    sens="$(sed -n "s/^SENSITIVE=//p" "$pr/meta.env" 2>/dev/null | tr -d "'\\\\")"
    [ -n "$sens" ] && { res="DONE (SENSITIVE)"; note="read closely: touches $sens; $note"; }
  fi
  result_of[$stem]="$res"
  prev_mod="$(modof "$spec")"; built=$((built+1))
  case "$res" in DONE*) echo "$stem" >> "$donef" ;; esac
  echo "| $n | $spec | $res | $br | $note |" >> "$report"
done

{ echo; echo "finished: $(date -Is), minutes: $(( ($(date +%s) - started) / 60 )), cost reported: \$$(spent)"; [ -n "$stopped" ] && echo "stopped early: $stopped. Review, then re-run the same command to continue."; echo "tokens this session (input+output): $(tokens)"; } >> "$report"
[ $STACK -eq 1 ] || git checkout -q "$base" 2>/dev/null || true
cat "$report"
