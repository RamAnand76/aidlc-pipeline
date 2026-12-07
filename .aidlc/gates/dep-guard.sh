#!/usr/bin/env bash
# Fails if a new dependency appears that is not in policy/package-allowlist.txt.
# Heuristic: reads added lines in common manifest files.
set -uo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
allow="$here/../policy/package-allowlist.txt"
names=""
changed="$( { git diff --name-only HEAD; git ls-files --others --exclude-standard; } 2>/dev/null | sort -u )"
for f in $changed; do
  case "$(basename "$f")" in
    requirements*.txt|pyproject.toml|package.json|pubspec.yaml) ;;
    *) continue ;;
  esac
  if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
    lines="$(git diff HEAD -U0 -- "$f" | grep -E '^\+' | grep -vE '^\+\+\+')"
  else
    lines="$(sed 's/^/+/' "$f")"
  fi
  case "$(basename "$f")" in
    requirements*.txt) n="$(printf '%s\n' "$lines" | sed -nE 's/^\+([A-Za-z0-9_.-]+).*/\1/p')" ;;
    package.json)      n="$(printf '%s\n' "$lines" | sed -nE 's/^\+[[:space:]]*"(@?[^"]+)":[[:space:]]*"[\^~><=0-9*].*/\1/p')" ;;
    pubspec.yaml)      n="$(printf '%s\n' "$lines" | sed -nE 's/^\+  ([a-z_0-9]+):.*/\1/p' | grep -vE '^(sdk|flutter)$')" ;;
    pyproject.toml)    n="$(printf '%s\n' "$lines" | sed -nE 's/^\+[[:space:]]*"?([A-Za-z0-9_.-]+)[[:space:]]*(>=|==|~=|<|>|\^|=).*/\1/p' | grep -viE '^(python|name|version|requires)$')" ;;
  esac
  names="$names"$'\n'"$n"
done
bad=""
for p in $(printf '%s\n' "$names" | tr 'A-Z' 'a-z' | sort -u); do
  [ -z "$p" ] && continue
  grep -qixF "$p" "$allow" 2>/dev/null || bad="$bad $p"
done
if [ -n "$bad" ]; then
  echo "FAIL dep-guard: new packages need approval:$bad"; exit 1
fi
echo "PASS dep-guard"
