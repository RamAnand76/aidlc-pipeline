---
name: task-perf
description: Use for performance work (slow endpoint, query, screen or build). Measures first, fixes the biggest cost, proves the gain with a number.
---

# Performance task

Read first: this file. Then one of: `.agents/skills/_later/vendor/alirezarezvani/performance-profiler/SKILL.md`, `.agents/skills/_later/vendor/wesleyegberto/python-performance-optimization/SKILL.md` (Django/Python), or for Flutter the build and layout notes in `task-ui-mobile`.

## Steps
1. Write the baseline number in DECISIONS (time, queries, memory, frame time). Use the same command to measure after. No baseline: write QUESTIONS.md.
2. Profile or count before guessing: query count (Django debug toolbar or assertNumQueries), EXPLAIN for slow SQL, a profiler for CPU, DevTools timeline for Flutter.
3. Fix the single largest cost. Typical: N+1 (select_related, prefetch_related), missing index, work in a loop, rebuilds of large widget subtrees, unbounded lists.
4. Add a test that guards the gain where possible (query-count test, not a timing test).
5. Measure again. Record before and after.

## Rules
- No caching layer, new service or new dependency unless SPEC names it.
- Do not trade correctness for speed. Tests stay green and unchanged.
- No micro-optimisation without a measured cost.
- A new index goes in a migration, which pauses for human approval.

## Done
- aidlc-state.md RESULT has before and after numbers and the one change that caused the gain.
