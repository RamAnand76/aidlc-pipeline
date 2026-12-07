#!/usr/bin/env bash
# Self-contained regression suite. Uses the mock agent, so it needs no API key and costs nothing.
# Usage: bash tests/run.sh
set -uo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
W="$TMP/repo"; pass=0; fail=0
G=$'def add(a,b):\n    return (a or 0)+(b or 0)\n'

fresh() {
  rm -rf "$W"; mkdir -p "$W"; cd "$W"
  git init -q -b main; git config user.email ci@example.com; git config user.name ci
  (cd "$SRC" && tar --exclude=.git --exclude=node_modules --exclude=.aidlc/logs --exclude=.aidlc/runs -cf - .) | tar -xf -
  sed -i 's|^lint_cmd:.*|lint_cmd: python3 -m py_compile app.py|; s|^types_cmd:.*|types_cmd:|; s|^test_cmd:.*|test_cmd: python3 test_app.py|; s|^smoke_cmd:.*|smoke_cmd: python3 test_app.py|' .aidlc/project-profile.yaml
  printf 'def add(a,b):\n    return a+b\n' > app.py
  printf 'from app import add\nassert add(1,2)==3\nprint("ok")\n' > test_app.py
  git add -A; git commit -qm init
}
reset() { git checkout -q -f main; git clean -fdq -e .aidlc/logs; for b in $(git branch --list 'aidlc/*' | tr -d ' *'); do git branch -D "$b" -q; done; git stash clear; rm -rf .aidlc/queue; }
spec() { reset; printf 'Type: %s\nSize: %s\n\n## Goal\nx\n\n## Acceptance criteria\n- [ ] works\n\n## In scope\n- %s\n\n## Pause\n%s\n' "$1" "$2" "$3" "${4:-- none}" > SPEC.md; git add -A; git commit -qm spec; }
expect() { # name expected_code cmd...
  local name="$1" want="$2"; shift 2
  "$@" > "$TMP/out.txt" 2>&1; local got=$?
  if [ "$got" = "$want" ]; then pass=$((pass+1)); echo "ok    $name"; else fail=$((fail+1)); echo "FAIL  $name (want exit $want, got $got)"; tail -n 5 "$TMP/out.txt" | sed 's/^/        /'; fi
}
run() { bash run-aidlc.sh --spec SPEC.md --agent mock "$@"; }

fresh
spec bugfix small app.py;                 MOCK_WRITE=app.py MOCK_CONTENT="$G" expect "small task passes all gates" 0 run
spec bugfix small app.py;                 MOCK_WRITE=other.py MOCK_CONTENT=x expect "out-of-scope edit is blocked" 1 run
spec bugfix small app.py;                 MOCK_WRITE=app.py MOCK_CONTENT='KEY="AKIAIOSFODNN7EXAMPLE"' expect "secret in diff is blocked" 1 run
spec bugfix small requirements.txt;       MOCK_WRITE=requirements.txt MOCK_CONTENT=requests expect "new dependency is blocked" 1 run
spec bugfix small app.py;                 expect "run that changes nothing fails" 1 run
reset; sed -i "s/^pause_mode:.*/pause_mode: stop/" .aidlc/budgets.yaml; git add -A; git commit -qm stop
spec bugfix small app.py "auth change";   expect "sensitive task pauses (pause_mode stop)" 3 run
spec bugfix small app.py "auth change";   MOCK_WRITE=app.py MOCK_CONTENT="$G" expect "sensitive task runs with --approved" 0 run --approved
spec api large app.py;                    MOCK_QUESTIONS=1 MOCK_RESOLVE=0 expect "unresolved questions stop the run" 4 run
spec api large app.py;                    MOCK_WRITE=app.py MOCK_CONTENT="$G" expect "large task plans then builds" 0 run

reset; printf 'Type: bugfix\nSize: small\n\n## Goal\nx\n\n## Acceptance criteria\n- [ ] works\n\n## In scope\n- app.py\n' > SPEC.md
MOCK_WRITE=app.py MOCK_CONTENT="$G" expect "uncommitted new SPEC.md is accepted" 0 run
spec bugfix small app.py;                 MOCK_WRITE=SPEC.md MOCK_CONTENT=$'## In scope\n- **' expect "agent widening its own scope is blocked" 1 run

# planner, queue, checkpoints, dependencies
fresh; printf '# Requirements\nx\n' > REQUIREMENTS.md; git add -A; git commit -qm req
export MOCK_WRITE=app.py MOCK_CONTENT="$G" MOCK_UNIQUE=1
expect "planner writes a valid spec queue" 0 bash plan-project.sh --agent mock
expect "queue stops at module checkpoint" 0 bash queue.sh --agent mock --stack --checkpoint module
grep -q "checkpoint: module 'core'" .aidlc/queue-report.md && { pass=$((pass+1)); echo "ok    checkpoint reported"; } || { fail=$((fail+1)); echo "FAIL  checkpoint reported"; }
expect "queue resumes and skips finished specs" 0 bash queue.sh --agent mock --stack --checkpoint module
grep -c "ALREADY DONE" .aidlc/queue-report.md | grep -q 2 && { pass=$((pass+1)); echo "ok    resume skipped 2 done specs"; } || { fail=$((fail+1)); echo "FAIL  resume skipped 2 done specs"; }
fresh; printf '# Requirements\nx\n' > REQUIREMENTS.md; git add -A; git commit -qm req
MOCK_PLAN=stray expect "planner touching source code is rejected" 1 bash plan-project.sh --agent mock
reset; MOCK_PLAN=invalid MOCK_PLAN_REPAIR=0 expect "invalid plan is rejected after one repair" 1 bash plan-project.sh --agent mock
reset; bash plan-project.sh --agent mock >/dev/null 2>&1; sed -i 's#^- app.py#- other.py#' .aidlc/queue/01-scaffold.md
bash queue.sh --agent mock --stack >/dev/null 2>&1
grep -q "SKIPPED" .aidlc/queue-report.md && { pass=$((pass+1)); echo "ok    dependants of a failed spec are skipped"; } || { fail=$((fail+1)); echo "FAIL  dependants of a failed spec are skipped"; }

# auto-detected checks: fake tools record what would run
export FAKE="$TMP/fake"; mkdir -p "$FAKE"
for t in flutter npm ruff pytest; do printf '#!/bin/sh\necho "%s $*" >> "$FAKE/ran"\n' "$t" > "$FAKE/$t"; chmod +x "$FAKE/$t"; done
auto() { # name wanted-line kind files...
  local name="$1" want="$2" kind="$3"; shift 3
  rm -rf "$TMP/p"; mkdir -p "$TMP/p"; cp -r "$SRC/.aidlc" "$TMP/p/"
  (cd "$TMP/p" && for f in "$@"; do mkdir -p "$(dirname "$f")"; echo '{"scripts":{"lint":"x","test":"x"}}' > "$f"; done && PATH="$FAKE:$PATH" bash ".aidlc/gates/$kind.sh") > "$TMP/out.txt" 2>&1
  if grep -qxF "$want" "$TMP/out.txt"; then pass=$((pass+1)); echo "ok    $name"; else fail=$((fail+1)); echo "FAIL  $name"; tail -n 5 "$TMP/out.txt"; fi
}
auto "python lint detected" "PASS lint (ruff check .)" lint requirements.txt
auto "python tests detected" "PASS test (pytest -q)" test pyproject.toml test_a.py
auto "flutter in mobile/ detected" "PASS lint (flutter analyze)" lint mobile/pubspec.yaml
auto "js tests detected" "PASS test (npm run test)" test package.json
auto "empty project skips" "SKIP test (nothing detected)" test notes.txt
printf '#!/bin/sh\nexit 1\n' > "$FAKE/npm"
auto "failing detected check fails" "FAIL lint: npm run lint (in .)" lint package.json

echo; echo "passed: $pass, failed: $fail"; [ "$fail" -eq 0 ]
