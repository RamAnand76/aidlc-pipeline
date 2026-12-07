<!-- Full reference guide. Start with the README at the repo root. -->
# AI-DLC pipeline (v1 pilot)

You set the goal, write the spec, and review the diff. The agent does the coding.
Status: built and tested with a mock agent only. It has NOT been run against a real model yet. Run the benchmark first (bench/README.md).

## The two-touchpoint flow (requirements in, reviewable branch out)

You do two things. Everything between is automated.

1. **You write `REQUIREMENTS.md`** (copy `REQUIREMENTS.template.md`).
2. Run: `./build-project.sh REQUIREMENTS.md --agent claude --max-usd 20 --stop-at 06:00`
   - `plan-project.sh` writes `ARCHITECTURE.md`, `docs/adr/`, `ASSUMPTIONS.md` and an ordered queue of SPECs in `.aidlc/queue/` (last spec is always `Type: integration`). It checks the queue with `validate-spec.sh` and gets one repair pass. It may change only planning files.
   - `queue.sh --stack` builds each spec in order on one branch. Gates, second-pass review and a commit per spec. A spec whose `Depends:` did not finish is SKIPPED.
   - Autonomy: the agent decides and logs every guess in `ASSUMPTIONS.md` instead of asking (`autonomy: autonomous`). Sensitive areas (auth, payments, data migration) are flagged "NEEDS CLOSER REVIEW" and force an AI review instead of stopping (`pause_mode: defer`; set `stop` to halt instead).
   - A run that changes nothing is a failure, not a success.
3. **You review and test.** Read `.aidlc/queue-report.md`, then `ASSUMPTIONS.md`, then `ARCHITECTURE.md`, then the git log, and run the app. Failed specs keep partial work in `git stash list`.

Stays human: secrets and API keys, production deploys, real payment credentials.

### Spending your Claude plan in pieces (checkpoints)
- `--checkpoint module` stops after each module so you can review it. `--checkpoint 2` stops after 2 specs. `--max-tokens 400000` stops at a token budget.
- Re-run the same command (or `./build-project.sh --resume --checkpoint module`) to continue. Finished specs are remembered in `.aidlc/queue/done.txt`.
- `./queue.sh --status` shows done, remaining, and average tokens per spec so you can decide whether to continue today or wait for your limit to reset.
- Cached tokens are not counted by `--max-tokens`, so treat it as a rough guard. Check your plan's usage page too.
- Cut cost further: `review_mode: off`, `plan_max_specs` lower, keep specs small, keep `In scope` tight.

Status: tested with a mock agent only. Run `bench/` on a real repo before trusting it.

## Setup (once, in your project repo root)
1. Copy everything in this folder into the root of your git repo (keep the dot folders).
2. Edit `.aidlc/project-profile.yaml` if the automatic detection of Python, Flutter and JS projects does not fit (folders, lint/test commands).
3. `bash sync-skills.sh` to copy skills into `.claude/skills` and `.codex/skills`.
4. Install `jq` and the Claude Code CLI (`claude`). Optional: `gitleaks`.
5. Read `docs/vendored-skills.md`, then read every skill you keep. Add the optional installs listed there.

## Daily use
1. `cp SPEC.template.md SPEC.md`, fill it in (Type, Size, acceptance criteria, In scope).
2. `./run-aidlc.sh` (or `sandbox/run-sandboxed.sh` for the container).
3. Read the branch diff. Give feedback by writing REVIEW.md and a SPEC with `Type: review-feedback`.
4. Merge yourself. The runner never pushes or merges.

Exit codes: 0 done, 1 gates or agent failed, 3 paused for approval (re-run with `--approved`), 4 agent has questions (answer in SPEC.md, delete QUESTIONS.md, re-run).

## Second-pass review (on by default for large tasks)
After the gates pass, a separate read-only agent run reads the diff and writes `.aidlc/logs/review.md` (`VERDICT: PASS|CHANGES` plus `[high|med|low] file:line - problem - fix`). Only `[high]` findings trigger one automatic fix round; gates run again after it.
- Settings in `.aidlc/budgets.yaml`: `review_mode` (off | large | all), `review_agent` (`same` or `claude|codex|antigravity`; a different agent than the builder catches more), `review_model`, `review_max_turns`, `review_fix_rounds`.
- Per run: `--review` (force), `--no-review`, `--review-agent codex`.
- If the reviewer changes any file, the run fails and nothing is committed. If the reviewer run fails, the run continues and says so.
- Only well-formed `[high]` lines are passed to the builder, so text hidden in a diff cannot steer it.

## PR description
After each commit the runner writes `.aidlc/runs/<branch>-<time>/pr.md`: goal, acceptance criteria, changed files, gate results, AI review, token use, agent notes. It never pushes. When you are happy, run `.aidlc/pr.sh <that run folder> --open` yourself: it pushes the branch and opens a DRAFT pull request with `gh`.

## Overnight queue
Put SPEC files in `.aidlc/queue/` (`01-login.md`, `02-profile.md`, or list names in `order.txt`), commit your work, then:
`./queue.sh --agent claude --max-specs 8 --max-usd 10 --stop-at 06:00`
- Each spec gets its own branch from your current branch. `--stack` builds them on top of each other on one branch.
- Paused, failed and question-stopped specs are skipped and reported. The queue never approves anything. A failed spec's partial work is kept in `git stash`.
- Morning report: `.aidlc/queue-report.md`. USD limit only counts agents that report cost (Claude).
- Run it inside `sandbox/run-sandboxed.sh`-style isolation if the agent is Antigravity (required there). Leave the machine on: nothing here keeps a sleeping laptop awake.

## Figma to code
SPEC: `Type: figma-to-code`, `Figma: <frame link>` (right-click the frame, Copy link). Export `FIGMA_TOKEN` (personal access token with file_content:read) in your shell. The runner fetches that one frame from the Figma API into `.aidlc/figma/` (a compact text summary plus a PNG), then removes the token from the environment before the agent starts. Needs network access to api.figma.com. Text inside a design file is treated as untrusted data. Not tested against the real Figma API yet.

## How it saves tokens
- Router is rules in a file, zero model tokens (`.aidlc/router.sh`).
- Only 4 skills load by default (task-router, base-standards, karpathy-guidelines, aidlc-auto) plus task skills; vendored skills in `_later/` are read by path only when the router names them.
- Small tasks run once; large tasks run plan then build, each in a fresh process.
- Gates print one line each. Retries send only the failing output.
- Per-run tokens are logged in `.aidlc/metrics.csv`. Compare with `bench/compare.sh`.
- `bash .aidlc/gates/skill-size-lint.sh` fails if a skill grows past 50 lines.

## Safety layers
Branch only, no push; deny list and per-task tool allowlist (`.aidlc/policy`); human pause on auth, payments, migrations, infra, workflows; diff-scope and diff-size gates; secret scan; dependency guard; hash-pinned vendored skills; container sandbox; QUESTIONS.md instead of guessing.
The network allowlist is a list for your firewall. This folder cannot enforce it alone.

## Other tools
Skills live in `.agents/skills` (source of truth). `sync-skills.sh` copies them to `.claude/skills` and `.codex/skills`; Antigravity reads `.agents/skills` directly. `AGENTS.md` is the shared rules file; `CLAUDE.md` points to it.
Pick the agent with `./run-aidlc.sh --agent claude|codex|antigravity` (default claude). Adapters:

| Agent | File | What differs |
|---|---|---|
| Claude Code | adapters/claude.sh | Per-task tool allowlist, deny-list, turn and USD caps. |
| Codex | adapters/codex.sh | `codex exec` with workspace-write sandbox, approvals off. No tool allowlist, turn cap or USD cap: wall-clock timeout instead (`AIDLC_TIMEOUT`, default 1200 s). Set `AIDLC_CODEX_MODEL` to choose a model. Token counts are best effort. |
| Antigravity | adapters/antigravity.sh | `agy -p` headless. Auto-approves every tool call, so it refuses to run outside `sandbox/run-sandboxed.sh`. No turn or cost cap. Set `AIDLC_AGY_MODEL`. Install `agy` in the sandbox image yourself (see sandbox/Dockerfile). |
| Mock | adapters/mock.sh | Tests the runner with no model. |

So the safety guarantees are strongest on Claude. On Codex and Antigravity they rest on the sandbox, the gates and the branch-only commit.
The Codex and Antigravity adapters were written from their official docs and tested only against fake CLIs, not the real tools.

## Known limits
- Real-CLI check still needed for all three adapters: `claude --help`, `codex exec --help`, `agy --help`.
- `claude` flag names (for example `--max-budget-usd`, `--max-turns`) can change. Check `claude --help`. Set `AIDLC_USE_BUDGET_FLAG=` (empty) to drop the budget flag.
- The dependency guard and the slop check are heuristics.
- Review, PR, queue and Figma steps were tested with mock agents and a fake Figma API only.
- GitNexus is not bundled (noncommercial license). The pipeline works without it.
- Rubric scoring is manual.
- Task labels (23): ui-web, ui-mobile, figma-to-code, api, db, data-migration, tests, e2e, a11y, perf, i18n, observability, bugfix, refactor, review-feedback, contract-sync, deps-upgrade, release-ci, scaffold, devops, docs, ml, security.
- Hallmark's theme preview images were removed to save space; the skill still works without them.
