# Minimal sandbox image for running the agent with no access to your home folder or cloud credentials.
FROM node:22-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends git jq python3 python3-pip ca-certificates && rm -rf /var/lib/apt/lists/*
RUN npm install -g @anthropic-ai/claude-code @openai/codex
# Antigravity CLI (agy): not installed here. Add its installer from antigravity.google/docs after reading the script, then rebuild.
RUN useradd -m -u 1001 agent
USER agent
WORKDIR /work
# Mount only the project at /work. Pass ANTHROPIC_API_KEY as an env var at run time.
