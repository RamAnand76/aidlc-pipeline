---
name: aidlc-auto
description: Use for large-tier runs. Plan stage lists target files and decisions; build stage edits only those. Never waits for a human except via QUESTIONS.md.
---

# AI-DLC auto (large tier)

Inspired by the AI-DLC method: inception, then construction, with decisions recorded. Here the human gate is the SPEC and the PR, not live questions.

## Plan stage (no code edits)
1. Read SPEC.md and the "Read first" skills.
2. Find the exact files and symbols with search or GitNexus. Read line ranges only.
3. Write to aidlc-state.md:
   - TARGET_FILES: comma-separated paths
   - DECISIONS: one line per choice, with the option you picked and why in under 12 words
4. Pick the recommended option for each design choice. A choice that is a product decision, not a technical one, goes to QUESTIONS.md and you stop.

## Build stage
1. Edit only TARGET_FILES and the tests for them. A needed extra file: add it to TARGET_FILES and DECISIONS first, but only if it is inside SPEC In scope.
2. Smallest diff. Follow karpathy-guidelines.
3. Run `.aidlc/gates/run-all.sh <type>`. Fix failures. Stop after the retry limit.
4. Set STATUS: READY, RESULT: one line, and NEXT: anything left for the human.

## State file rule
Keep aidlc-state.md under 60 lines. It is the only thing the next stage reads from this one.
