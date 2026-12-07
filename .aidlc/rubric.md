# Human-quality rubric (score each 0 or 1, review before merge)
1. Diff touches only what the spec needs; no unrelated reformatting.
2. Names, structure and error handling match the surrounding code.
3. Every acceptance criterion has a test that fails without the change.
4. No leftover debug code, TODOs, dead code or commented-out blocks.
5. UI uses design tokens and real copy; no placeholder text; keyboard and screen-reader basics hold.
Target: 5 of 5. Record the score in .aidlc/metrics.csv column "rubric".
