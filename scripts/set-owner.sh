#!/usr/bin/env bash
# One-time: replace the YOUR_GITHUB_USER placeholder everywhere. Usage: scripts/set-owner.sh github-username
set -euo pipefail
[ $# -eq 1 ] || { echo "usage: $0 github-username"; exit 2; }
cd "$(dirname "$0")/.."
grep -rl "YOUR_GITHUB_USER" --exclude-dir=.git --exclude-dir=node_modules . | xargs sed -i "s/YOUR_GITHUB_USER/$1/g"
echo "done: placeholders replaced with $1"
