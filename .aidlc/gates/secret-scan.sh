#!/usr/bin/env bash
# Scans added lines for secrets. Uses gitleaks if installed, else a regex check.
set -uo pipefail
if command -v gitleaks >/dev/null 2>&1; then
  if gitleaks detect --no-banner --redact >/dev/null 2>&1; then echo "PASS secret-scan (gitleaks)"; exit 0; fi
  echo "FAIL secret-scan: gitleaks found a secret"; exit 1
fi
added="$( { git diff HEAD -U0 2>/dev/null; for f in $(git ls-files --others --exclude-standard 2>/dev/null); do [ -f "$f" ] && sed 's/^/+/' "$f"; done; } | grep -E '^\+' | grep -vE '^\+\+\+' )"
pat='(AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----|sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|xox[baprs]-[A-Za-z0-9-]{10,}|(api[_-]?key|secret|token|password)[[:space:]]*[:=][[:space:]]*["'"'"'][A-Za-z0-9/+=_-]{16,}["'"'"'])'
if grep -qiE "$pat" <<<"$added"; then
  echo "FAIL secret-scan: possible secret in added lines"; exit 1
fi
echo "PASS secret-scan (regex; install gitleaks for better)"
