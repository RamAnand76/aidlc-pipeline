# Architecture

The pipeline is a small set of shell programs around an AI coding agent. The agent writes code. The shell decides whether that code is allowed to stay.

```mermaid
flowchart LR
  R[REQUIREMENTS.md] --> P[plan-project.sh]
  P --> A[ARCHITECTURE.md, ADRs, ASSUMPTIONS.md]
  P --> Q[(spec queue)]
  Q --> QS[queue.sh]
  QS --> RUN[run-aidlc.sh]
  RUN --> RT[router: Type -> one skill]
  RT --> AG[agent adapter: claude / codex / antigravity]
  AG --> G{gates}
  G -- fail, max 2 retries --> AG
  G -- pass --> RV[second-pass review]
  RV --> C[commit on aidlc/* branch]
  C --> H([you review and test])
```

## Components
| Part | Job | Uses model tokens |
|---|---|---|
| `plan-project.sh` | Requirements to architecture, decisions and ordered specs | yes, once |
| `queue.sh` | Runs specs in order. Checkpoints, token cap, resume, dependency skipping | no |
| `run-aidlc.sh` | One spec: route, build, gate, review, commit | yes |
| `.aidlc/router.sh` | Picks the one skill for the task from the spec `Type:` | no |
| `.aidlc/gates/*` | scope, secrets, dependencies, lint, types, tests, smoke | no |
| `adapters/*` | Same interface for every agent CLI | n/a |
| `.agents/skills` | Single source of skills; synced to `.claude` and `.codex` | loaded on demand |

## Design rules
1. **Deterministic where possible.** Routing, scope, secrets, dependency and test checks are shell code, not prompts.
2. **Minimal diff.** The agent may only edit files listed in the spec's `In scope`. Everything else fails the run.
3. **Never push.** The runner commits to a branch. A human merges.
4. **Retries carry only the failure.** Each retry sends the gate output, not the whole history.
5. **Decide and log.** In autonomous mode, guesses go to `ASSUMPTIONS.md`; sensitive areas get a forced review and a "needs closer review" note.
6. **Portable.** Adapters normalise output to `{usage, total_cost_usd, num_turns, result}`.

## Exit codes
`0` done, `1` failed, `2` runner error, `3` paused for approval, `4` agent has unanswered questions.
