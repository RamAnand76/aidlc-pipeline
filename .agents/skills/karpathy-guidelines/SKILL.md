---
name: karpathy-guidelines
description: Always-on coding discipline: think first, keep it simple, make surgical changes, work to verifiable goals. Adapted for headless runs.
license: MIT (adapted from forrestchang/andrej-karpathy-skills)
---

# Karpathy guidelines (headless adaptation)

Derived from Andrej Karpathy's notes on LLM coding mistakes. The original says "ask"; a headless run cannot ask. Here: if AUTONOMY=autonomous, choose the simplest safe option and log it in ASSUMPTIONS.md; if supervised, write QUESTIONS.md and stop. Original is in `_later/vendor/forrestchang/`.

## 1. Think before coding
- State assumptions in aidlc-state.md DECISIONS.
- Several valid readings: follow AGENTS.md (autonomous: log the assumption and continue; supervised: QUESTIONS.md and stop). Never pick silently.
- A simpler approach exists: use it, and note why in DECISIONS.

## 2. Simplicity first
- Minimum code that meets the acceptance criteria. Nothing speculative.
- No extra features, single-use abstractions, unrequested configurability, or handling of impossible cases.
- 200 lines that could be 50: rewrite.

## 3. Surgical changes
- Do not improve adjacent code, comments or formatting. Do not refactor what is not broken.
- Match existing style even if you would do it differently.
- Remove only the imports, variables and functions YOUR change made unused.
- Notice unrelated dead code or bugs: list under NEXT in aidlc-state.md, do not touch.
- Test: every changed line traces to the spec.

## 4. Goal-driven execution
- Turn the task into checks: "fix the bug" becomes a failing test, then a pass.
- Refactor: tests pass before and after.
- Multi-step work: write a 3-line plan with a check per step, then loop until each check passes.
