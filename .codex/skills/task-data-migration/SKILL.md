---
name: task-data-migration
description: Use for one-off data scripts: backfills, data fixes, bulk transforms. Dry-run first, batched, idempotent, reversible. Always pauses for human approval.
---

# Data migration task (data, not schema)

Schema changes are the `db` label. This is for scripts that change rows. Read first: this file, then `.agents/skills/_later/vendor/alirezarezvani/migration-architect/SKILL.md` if the plan has several phases.

## Steps
1. Write in DECISIONS: what rows change, how many (a count query), and how to undo.
2. Build the script as a Django management command (or a migration with RunPython only if SPEC says so). Put it in the repo, never run ad hoc code.
3. Default to dry run: print counts and 5 sample before and after rows, change nothing. A `--apply` flag does the write.
4. Process in batches inside transactions. Make it safe to run twice (idempotent: select only rows still needing the change).
5. Log progress per batch and a final summary (examined, changed, skipped, failed).
6. Test with a small fixture: dry run changes nothing, apply changes the right rows, second apply changes nothing.

## Rules
- Never run it against real data here. Tests use fixtures only.
- No raw SQL deletes. Prefer soft changes that can be reversed. Keep the old value in a column or log if you overwrite.
- No hard-coded ids, emails or secrets.
- Put the rollback steps in the command's docstring.

## Done
- Dry run and apply tested on fixtures. aidlc-state.md RESULT has the command, the expected row count, and the rollback.
