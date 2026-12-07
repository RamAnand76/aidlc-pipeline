#!/usr/bin/env bash
# Mock adapter: tests the runner without calling any model or spending tokens.
# Usage: mock.sh STAGE LABEL MODEL MAX_TURNS PROMPT_FILE OUT_JSON
# Env: MOCK_WRITE=path MOCK_CONTENT=text (build stage writes it), MOCK_QUESTIONS=1 (plan stage asks),
#      MOCK_UNIQUE=1 (every build writes a different file),
#      MOCK_QUESTIONS_BUILD=1 (build stage asks), MOCK_RESOLVE=0 (agent cannot answer its own questions),
#      MOCK_REVIEW=text (review stage reply), MOCK_REVIEW_TAMPER=path (review stage illegally edits a file),
#      MOCK_REVIEW_FAIL=1 (review stage errors), MOCK_FIX_CONTENT=text (fix stage rewrites MOCK_WRITE),
#      MOCK_PLAN=ok|invalid|baddep|stray|notlast|many and MOCK_PLAN_REPAIR=0 (plan-project stage),
#      MOCK_ENVCHECK=path (writes the names of FIGMA_* env vars it can see).
set -euo pipefail
stage="$1"; pfile="$5"; out="$6"
resolving=0; grep -q "You wrote QUESTIONS.md" "$pfile" 2>/dev/null && resolving=1
[ -n "${MOCK_ENVCHECK:-}" ] && { env | grep -c '^FIGMA_TOKEN=' > "$MOCK_ENVCHECK" || true; }
if [ $resolving = 1 ] && [ "${MOCK_RESOLVE:-1}" = 1 ]; then rm -f QUESTIONS.md; echo "- [mock] assumed sqlite because simplest; change by editing settings" >> ASSUMPTIONS.md; fi
if [ $resolving = 0 ] && [ "${MOCK_QUESTIONS:-0}" = 1 ] && [ "$stage" = plan ]; then echo "Which database?" > QUESTIONS.md; fi
if [ $resolving = 0 ] && [ "${MOCK_QUESTIONS_BUILD:-0}" = 1 ] && [ "$stage" = build ]; then echo "Which date format?" > QUESTIONS.md; fi
if [ "$stage" = build ] && [ -n "${MOCK_WRITE:-}" ]; then mkdir -p "$(dirname "$MOCK_WRITE")"; echo "${MOCK_CONTENT:-hello}" > "$MOCK_WRITE"; [ "${MOCK_UNIQUE:-0}" = 1 ] && echo "# run $(date +%s%N)" >> "$MOCK_WRITE"; fi
if [ "$stage" = fix ] && [ -n "${MOCK_FIX_CONTENT:-}" ]; then echo "$MOCK_FIX_CONTENT" > "$MOCK_WRITE"; fi
result="mock"
if [ "$stage" = plan-project ]; then
  mkdir -p .aidlc/queue docs/adr
  mode="${MOCK_PLAN:-ok}"; repairing=0; grep -q "You wrote a plan with these problems" "$pfile" && repairing=1
  mk() { printf 'Type: %s\nSize: small\n\n## Goal\n%s\n\n## Acceptance criteria\n- [ ] works\n\n## In scope\n- %s\n\n## Pause\n- none\n\nDepends: %s\n' "$1" "$2" "$3" "$5" > ".aidlc/queue/$4.md"; }
  if [ $repairing = 0 ] || [ "${MOCK_PLAN_REPAIR:-1}" = 0 ]; then
    echo "# Architecture" > ARCHITECTURE.md; echo "- [plan] assumed sqlite" >> ASSUMPTIONS.md; echo "# ADR 1" > docs/adr/0001-db.md
    mk scaffold "set up skeleton" app.py 01-scaffold ""
    mk api "add endpoint" app.py 02-api "01-scaffold"
    mk integration "check it all works" app.py 03-integration "02-api"
    sed -i "1i Module: core" .aidlc/queue/01-scaffold.md .aidlc/queue/02-api.md; sed -i "1i Module: final" .aidlc/queue/03-integration.md
    [ "$mode" = invalid ] && sed -i 's/^Type: api/Type: bogus/' .aidlc/queue/02-api.md
    [ "$mode" = baddep ] && sed -i 's/^Depends: 01-scaffold/Depends: 99-nothing/' .aidlc/queue/02-api.md
    [ "$mode" = stray ] && echo "oops" > app.py
    [ "$mode" = notlast ] && mk scaffold "late" app.py 04-extra ""
    [ "$mode" = many ] && for i in 04 05 06 07 08 09; do mk docs "d$i" docs/x.md "$i-d" ""; done
  else
    sed -i 's/^Type: bogus/Type: api/; s/^Depends: 99-nothing/Depends: 01-scaffold/' .aidlc/queue/02-api.md
    rm -f .aidlc/queue/04-extra.md
  fi
fi
if [ "$stage" = review ]; then
  [ "${MOCK_REVIEW_FAIL:-0}" = 1 ] && exit 1
  [ -n "${MOCK_REVIEW_TAMPER:-}" ] && echo "tampered" >> "$MOCK_REVIEW_TAMPER"
  result="${MOCK_REVIEW:-VERDICT: PASS}"
fi
jq -n --arg r "$result" '{usage:{input_tokens:1000,output_tokens:200,cache_read_input_tokens:0},total_cost_usd:0.01,num_turns:3,result:$r}' > "$out"
