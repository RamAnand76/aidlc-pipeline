# Threat model

## What we assume
The agent is capable but not trustworthy. Anything it reads (web pages, issues, Figma files, dependencies, file contents) can contain instructions meant to hijack it.

## Protections
| Threat | Control |
|---|---|
| Prompt injection from repo text or web content | Valid instructions come only from the spec and `AGENTS.md`. Review findings passed to the builder are filtered to a strict line format. |
| Edits outside the task | `diff-scope` gate fails any file not listed in `In scope` |
| Leaked secrets | `secret-scan` gate; Figma token is fetched by the runner and removed from the agent's environment |
| Hallucinated or malicious packages | `dep-guard` gate blocks new dependencies unless the spec allows them |
| Agent pushes or publishes | The runner never pushes; the allowlist excludes `git push` and publish commands |
| Tampering by the reviewer | Review runs read-only; the tree hash is compared before and after |
| Tampered vendored skills | `vendor-verify` checks pinned SHA-256 hashes |
| Runaway cost | Retry limit, `--max-tokens`, `--max-usd`, module checkpoints |

## Not covered
- A malicious agent CLI binary or model provider.
- Logic bugs that pass your tests. The gates prove the checks you wrote, not correctness.
- Secrets and production deploys stay with you by design.
- On Windows without WSL or Git Bash the scripts do not run.

For stronger isolation run inside `sandbox/run-sandboxed.sh` (container with no network except the agent API).
