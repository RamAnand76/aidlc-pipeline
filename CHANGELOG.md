# Changelog
All notable changes to this project are documented here. Format: [Keep a Changelog](https://keepachangelog.com/), versions follow [SemVer](https://semver.org/).

## [Unreleased]
### Changed
- Lint, type, test and smoke checks auto-detect Python, Flutter, Node.js, React and Next.js projects.

### Fixed
- A new or edited, uncommitted `SPEC.md` no longer fails the scope check.
- An agent can no longer widen its own scope by editing the spec during a run.

## [0.1.0] - 2026-12-07
### Added
- Single-task runner with deterministic gates (scope, secrets, dependencies, lint, types, tests, smoke).
- Rule-based router and task skills; adapters for Claude Code, Codex and Antigravity.
- Second-pass AI review, PR description generator, Figma-to-code fetch.
- Project mode: `plan-project.sh`, `queue.sh`, `build-project.sh` with module checkpoints, token budgets and resume.
- Autonomy mode: assumptions logged to `ASSUMPTIONS.md`; sensitive areas flagged for closer review.
- `aidlc` CLI (`init`, `doctor`) and a mock-agent regression suite.
