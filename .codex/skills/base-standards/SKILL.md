---
name: base-standards
description: Always-on engineering basics for every coding task: naming, errors, tests, security, commits. Read before writing or editing code.
---

# Base standards

## Match the repo
- Copy the nearest existing pattern for structure, naming, errors and tests before creating a new one.
- Use the formatter and linter the repo already has. Do not change their config.

## Code
- Small functions, one job each. Names say what, not how. No abbreviations the repo does not use.
- Handle errors at the right layer. No bare except, no swallowed errors, no silent fallbacks.
- No new global state, no magic numbers, no commented-out code, no TODO left behind.
- Validate input at the boundary. Never trust client data.
- Comments explain why, not what. Public functions get a short docstring.

## Tests
- Every acceptance criterion gets a test that fails without the change.
- Test behaviour, not implementation. Keep tests fast and independent.
- Bug fix: write the failing test first.

## Security
- No secrets in code, logs or tests. Use env vars and the repo's config pattern.
- Parameterised queries only. Escape output. Check permissions on every new endpoint.
- Do not log personal data or tokens.

## Git
- Do not commit; the runner does. Keep the diff small and on-topic.
- If you must describe the change, one line in imperative mood.

## When stuck
- Spec unclear, or a product decision is needed: write QUESTIONS.md and stop.
- Same gate fails twice: stop and report the failure, do not widen the change.
