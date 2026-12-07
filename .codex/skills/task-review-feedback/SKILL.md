---
name: task-review-feedback
description: Use when the human left review comments on a PR or branch. Fixes only what each comment asks, and answers every comment in a short reply file.
---

# Review feedback task

Input: the reviewer comments are in SPEC.md under "Goal" or in `REVIEW.md`. One comment per bullet.

## Steps
1. List the comments. Number them in aidlc-state.md DECISIONS.
2. For each comment, find the exact lines it points to. Change only those lines and what they force.
3. If a comment is a question, answer it in the reply file; do not change code.
4. If a comment conflicts with another comment or with the spec, do not choose. Write QUESTIONS.md and stop.
5. If you disagree with a comment, still do it unless it breaks a test or the spec. Say why in the reply.

## Rules
- No unrelated cleanup, even if you see problems. List them under "Noticed" in the reply file instead.
- Keep the same style as the original change.
- Re-run the tests that cover the touched code, then the gates.

## Output
Write `REVIEW-REPLY.md`:
```
1. <comment> -> done: <one line> (file:line)
2. <comment> -> answer: <one line>
Noticed: <items not changed>
```
Keep each line short. The reviewer should be able to verify every reply by reading the diff.
