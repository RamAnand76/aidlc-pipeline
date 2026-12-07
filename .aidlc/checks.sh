#!/usr/bin/env bash
# lint, types, test and smoke gates. Source after lib.sh.
# "auto" in project-profile.yaml picks the command from the files in each project folder.

has_script() { node -e 'const s=(require("./package.json").scripts||{})[process.argv[1]];process.exit(s&&!s.includes("no test specified")?0:1)' "$1"; }
any_file() { local f; for f in "$@"; do [ -e "$f" ] && return 0; done; return 1; }

# detect KIND: print the commands for the project in the current folder, one per line.
detect() {
  local pm=npm py=python
  command -v python >/dev/null 2>&1 || py=python3
  if [ -f pubspec.yaml ]; then
    case "$1" in lint) echo "flutter analyze" ;; test) [ -d test ] && echo "flutter test" ;; esac
  fi
  if [ -f package.json ]; then
    [ -f pnpm-lock.yaml ] && pm=pnpm; [ -f yarn.lock ] && pm=yarn
    case "$1" in
      lint)  has_script lint && echo "$pm run lint" ;;
      types) if has_script typecheck; then echo "$pm run typecheck"; elif [ -f tsconfig.json ]; then echo "npx --no-install tsc --noEmit"; fi ;;
      test)  has_script test && echo "$pm run test" ;;
      smoke) has_script build && echo "$pm run build" ;;
    esac
  fi
  if any_file pyproject.toml requirements*.txt setup.py manage.py; then
    case "$1" in
      lint)  { command -v ruff >/dev/null 2>&1 || any_file ruff.toml .ruff.toml || grep -qs '^\[tool\.ruff' pyproject.toml; } && echo "ruff check ." ;;
      types) { any_file mypy.ini .mypy.ini || grep -qs '^\[tool\.mypy' pyproject.toml; } && echo "mypy ." ;;
      test)  if [ -n "$(find . \( -name node_modules -o -name .venv -o -name venv \) -prune -o \( -name 'test_*.py' -o -name '*_test.py' -o -name tests.py \) -print | head -1)" ]; then
               if [ -f manage.py ] && ! any_file pytest.ini conftest.py && ! grep -qs pytest pyproject.toml requirements*.txt; then echo "$py manage.py test"; else echo "pytest -q"; fi
             fi ;;
      smoke) if [ -f manage.py ]; then echo "$py manage.py check"; else echo "$py -m compileall -q -x '(venv|node_modules)' ."; fi ;;
    esac
  fi
  return 0
}

# run_check KIND [LABEL]
run_check() {
  local kind="$1" key="${1}_cmd" dir="" cmd d c ran="" out="/tmp/aidlc_$1.out"
  # Older profiles keep separate flutter_*_cmd keys for ui-mobile tasks.
  if [ "${2:-}" = "ui-mobile" ] && [ -n "$(profile "flutter_$key")" ]; then key="flutter_$key"; dir="$(profile mobile_dir)"; fi
  cmd="$(profile "$key")"
  [ -z "$cmd" ] && { echo "SKIP $kind (no $key)"; return 0; }
  export CI=true # stops JS test runners from waiting in watch mode
  if [ "$cmd" != auto ]; then
    if (cd "${dir:-.}" 2>/dev/null && eval "$cmd") >"$out" 2>&1; then echo "PASS $kind"; return 0; fi
    tail -n 20 "$out"; echo "FAIL $kind: $cmd"; return 1
  fi
  for d in $(printf '%s\n' . "$(profile backend_dir)" "$(profile web_dir)" "$(profile mobile_dir)" | grep -v '^$' | awk '!seen[$0]++'); do
    [ -d "$d" ] || continue
    while IFS= read -r c; do
      [ -z "$c" ] && continue
      if ! (cd "$d" && eval "$c") </dev/null >"$out" 2>&1; then tail -n 20 "$out"; echo "FAIL $kind: $c (in $d)"; return 1; fi
      ran="$ran${ran:+, }$c"
    done <<< "$(cd "$d" && detect "$kind")"
  done
  if [ -n "$ran" ]; then echo "PASS $kind ($ran)"; else echo "SKIP $kind (nothing detected)"; fi
}
