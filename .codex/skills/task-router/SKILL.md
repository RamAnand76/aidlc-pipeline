---
name: task-router
description: Use when starting any task. Picks the one task skill to read from SPEC Type. Keeps token use low by loading only what the task needs.
---

# Task router

The runner already routed the task with `.aidlc/router.sh` and printed "Read first:" paths. Use them.

If you run without the runner:
1. Read `Type:` in SPEC.md.
2. Look it up in `.aidlc/skill-map.tsv`.
3. Read only the SKILL.md files listed for that type. Nothing else.

Rules:
- One task skill plus base-standards and karpathy-guidelines. Never more than two task skills.
- Open `references/` inside a skill only when the task needs that exact topic.
- Never list or browse `.agents/skills/_later/`.
- Type missing or unclear: use base-standards only, and note the guess in aidlc-state.md DECISIONS.
- The spec asks for something outside its Type (for example a UI task that needs a migration): write QUESTIONS.md and stop.
