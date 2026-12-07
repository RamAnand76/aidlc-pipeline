#!/usr/bin/env bash
# Runs the pipeline inside a container: only this project is mounted, no host credentials.
# Usage: sandbox/run-sandboxed.sh [run-aidlc.sh args]   e.g. sandbox/run-sandboxed.sh --agent codex
# Set the key for the agent you use: ANTHROPIC_API_KEY (claude), OPENAI_API_KEY (codex), GOOGLE_API_KEY (antigravity).
set -euo pipefail
[ -n "${ANTHROPIC_API_KEY:-}${OPENAI_API_KEY:-}${GOOGLE_API_KEY:-}" ] || { echo "set the API key for your agent first (see header)"; exit 2; }
img=aidlc-sandbox
docker build -q -t "$img" sandbox >/dev/null
envs=(-e AIDLC_IN_SANDBOX=1 -e FIGMA_TOKEN -e AIDLC_READONLY -e AIDLC_TIMEOUT -e AIDLC_CODEX_MODEL -e AIDLC_AGY_MODEL)
for k in ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY; do [ -n "${!k:-}" ] && envs+=(-e "$k"); done
docker run --rm -it \
  --cap-drop ALL --security-opt no-new-privileges \
  --read-only --tmpfs /tmp --tmpfs /home/agent \
  -v "$PWD":/work "${envs[@]}" \
  "$img" bash -lc "./run-aidlc.sh $*"
