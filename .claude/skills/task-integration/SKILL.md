---
name: task-integration
description: Use as the last task of a project build. Runs the whole app and the full test suite, fixes cross-feature breakage with minimal edits, checks README, config and CI.
---

# Integration task

Earlier tasks were tested one at a time. This task checks that they work together.
Read first: this file, `ARCHITECTURE.md`, `ASSUMPTIONS.md`, `project-profile.yaml`.

## Steps
1. Run the full test commands from the profile (backend, web, mobile where present). List every failure in aidlc-state.md.
2. Run `smoke_cmd`. Then start the app the way a user would (dev server, or build command) and exercise the main flow named in SPEC with its tests or a short script. Do not leave servers running.
3. Fix the smallest cause of each failure. Mismatches between layers (API shape vs client, field names, auth headers, env names) are the usual cause: change the side that disagrees with ARCHITECTURE.md.
4. Check these exist and are correct: README (what it is, setup, run, test, env vars with placeholders, no secrets), `.env.example`, CI config running lint, types and tests, migrations applied from scratch on an empty database.
5. Record anything you could not verify (needs a real key, device, or service) under NEXT in aidlc-state.md and in ASSUMPTIONS.md.

## Rules
- Do not add features. Do not refactor working code. Do not weaken or delete a test to make it pass.
- Never use real credentials. Use placeholders and fixtures.
- If a failure needs a product decision, follow AGENTS.md (log the assumption).

## Done
- Full test suite and smoke check pass, or each remaining failure is listed with its cause.
