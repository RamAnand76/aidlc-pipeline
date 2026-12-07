<div align="center">

# aidlc-pipeline

**Requirements in. Reviewable branch out.**
A gated, token-budgeted pipeline that lets an AI coding agent build a project the way a disciplined engineer would, and stops when you tell it to.

[![CI](https://github.com/RamAnand76/aidlc-pipeline/actions/workflows/ci.yml/badge.svg)](https://github.com/RamAnand76/aidlc-pipeline/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/RamAnand76/aidlc-pipeline/badge)](https://scorecard.dev/viewer/?uri=github.com/RamAnand76/aidlc-pipeline)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Works with **Claude Code** · **Codex** · **Antigravity**

</div>

---

## Why

Coding agents are fast and sloppy: they edit files you never mentioned, add packages you did not ask for, burn tokens on retries, and leave you a 5,000-line diff to read. This project puts a thin layer of **hard, deterministic checks** around the agent so the output looks like a careful human's work: small, scoped, tested and explained.

You do two things. Everything between them is automated.

1. **Write the requirements.**
2. **Review and test the result.**

## 60-second start

Needs git, bash, `jq`, Node 18+ and an agent CLI (Claude Code, Codex or Antigravity).

```bash
cd your-project            # an existing git repo
npx github:RamAnand76/aidlc-pipeline init   # installs the runner, gates, adapters and skills
# set your test, lint and smoke commands in .aidlc/project-profile.yaml
cp REQUIREMENTS.template.md REQUIREMENTS.md     # describe what you want
./build-project.sh REQUIREMENTS.md --agent claude --checkpoint module --max-tokens 300000
```

It plans the architecture, writes an ordered queue of small specs, builds each one on a new branch, and **stops after every module** so you review before spending more. Re-run the same command to continue.

Prefer just the skills? `npx skills add RamAnand76/aidlc-pipeline`

## What makes it different

| | |
|---|---|
| **Gates, not suggestions** | Scope, secrets, new dependencies, lint, types, tests and smoke run as shell code. A failing gate fails the run. |
| **Minimal diffs** | The agent may edit only the files listed in the spec. Karpathy-style rules are loaded on every run. |
| **Token budgets** | Per-run token cap, retry limit of 2 that sends only the failure output, one skill loaded per task, module checkpoints, resume, and `queue.sh --status` for estimates. |
| **Second-pass review** | A separate read-only agent reviews the diff before you see it. Tampering is detected. |
| **Never pushes** | It commits to an `aidlc/*` branch and writes a PR description. You merge. |
| **Decide and log** | In autonomous mode every assumption goes to `ASSUMPTIONS.md`. Sensitive areas are flagged "needs closer review". |
| **Portable** | One skills folder, synced for Claude Code and Codex; adapters for three agent CLIs. |

```mermaid
flowchart LR
  R[REQUIREMENTS.md] --> P[plan]
  P --> Q[(spec queue)]
  Q --> B[build one spec]
  B --> G{gates}
  G -- fail --> B
  G -- pass --> V[AI review]
  V --> C[commit to branch]
  C --> H([you review and test])
```

## Commands

| Command | Does |
|---|---|
| `./build-project.sh REQUIREMENTS.md` | Plan, then build the whole queue |
| `./run-aidlc.sh --spec SPEC.md` | One task |
| `./queue.sh --status` | Done, remaining, average tokens per spec |
| `./queue.sh --stack --checkpoint module` | Build, pause after each module |
| `npx github:RamAnand76/aidlc-pipeline doctor` | Check git, bash, jq and agent CLIs |

Full reference: [docs/guide.md](docs/guide.md)

## Documentation
[Architecture](docs/architecture.md) · [Threat model](docs/threat-model.md) · [How it relates to AI-DLC, Spec Kit and BMAD](docs/comparison.md) · [Vendored skills](docs/vendored-skills.md) · [Publishing guide](docs/publishing.md)

## Status
Version 0.1. The regression suite runs the whole flow against a mock agent (`bash tests/run.sh`, needs `jq` and `python3`, no API key). It has not been run against a real model yet. Real-model benchmark results will be published in `bench/RESULTS.md` once measured; until then, treat token-saving figures as goals, not claims.

Windows: run from Git Bash or WSL.

## Contributing and security
See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). Licensed MIT; third-party skills keep their own licences, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
