#!/usr/bin/env bash
# Shared helpers. Source this file; do not run it.

AIDLC_DIR="${AIDLC_DIR:-.aidlc}"

# cfg FILE KEY [DEFAULT]: read "key: value" from a flat yaml file.
cfg() {
  local v
  v=$(grep -E "^$2:" "$1" 2>/dev/null | head -1 | sed -E "s/^$2:[[:space:]]*//; s/[[:space:]]+#.*$//")
  printf '%s' "${v:-${3:-}}"
}

profile() { cfg "$AIDLC_DIR/project-profile.yaml" "$1" "${2:-}"; }
budget()  { cfg "$AIDLC_DIR/budgets.yaml" "$1" "${2:-}"; }

# spec_field FILE FIELD: read "Field: value" from SPEC.md (first word only).
spec_field() {
  grep -iE "^$2:" "$1" 2>/dev/null | head -1 | sed -E "s/^[^:]+:[[:space:]]*//; s/[[:space:]]*<!--.*$//; s/[[:space:]].*$//" | tr 'A-Z' 'a-z'
}

# spec_field_raw FILE FIELD: like spec_field but keeps case (URLs).
spec_field_raw() {
  grep -iE "^$2:" "$1" 2>/dev/null | head -1 | sed -E "s/^[^:]+:[[:space:]]*//; s/[[:space:]]*<!--.*$//; s/[[:space:]].*$//"
}

# spec_depends FILE: spec stems listed on the Depends: line, one per line.
spec_depends() { grep -iE "^Depends:" "$1" 2>/dev/null | head -1 | sed -E "s/^[^:]+:[[:space:]]*//; s/[[:space:]]*<!--.*$//" | tr "," "\n" | sed -E "s/^[[:space:]]+|[[:space:]]+$//g; s/\.md$//" | grep -v "^$" || true; }

# spec_scope FILE: print "In scope" bullet paths, one per line.
spec_scope() {
  awk '/^## In scope/{f=1;next} /^## /{f=0} f && /^- /{sub(/^- +/,""); gsub(/`/,""); sub(/[[:space:]]+<!--.*$/,""); print}' "$1" | grep -v '^$'
}

# state_set KEY VALUE: update a key in aidlc-state.md.
state_set() {
  local f="${STATE_FILE:-aidlc-state.md}"
  [ -f "$f" ] || return 0
  if grep -qE "^$1:" "$f"; then
    sed -i -E "s|^$1:.*|$1: ${2//|/\\|}|" "$f"
  else
    printf '%s: %s\n' "$1" "$2" >> "$f"
  fi
}

# changed_files: tracked changes plus new files, relative to HEAD.
changed_files() {
  { git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard 2>/dev/null; } | sort -u
}
