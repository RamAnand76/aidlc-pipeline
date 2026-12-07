---
name: task-i18n
description: Use to add or fix localisation: externalise strings, plurals, dates, numbers, RTL. Django uses gettext; Flutter uses gen-l10n ARB files.
---

# Localisation task

Read first: this file and `project-profile.yaml`. Then one of: `.agents/skills/_later/vendor/alirezarezvani/i18n-localization/SKILL.md`, `.agents/skills/_later/vendor/flutter/flutter-setup-localization/SKILL.md` (Flutter).

## Steps
1. List the files and screens in scope. Move every user-visible string to the catalogue (Django: `gettext` and `makemessages`; Flutter: `app_en.arb` then generate).
2. Use placeholders and plural rules from the framework. Never build sentences by joining pieces.
3. Format dates, numbers and currency with the locale APIs, not manual strings.
4. Layout must survive long text and RTL: no fixed widths on text, use start and end, not left and right.
5. Keep the source language file complete. Do not machine-translate other languages unless SPEC asks; leave them untranslated and list them under NEXT.

## Rules
- Do not change logic, only strings and formatting.
- Keys are stable and descriptive (`login.error.invalid_password`), not the English text.
- Do not translate log messages, API keys, enum values or code identifiers.

## Done
- No hard-coded user-visible strings left in scope. Gates pass. aidlc-state.md lists the languages still missing.
