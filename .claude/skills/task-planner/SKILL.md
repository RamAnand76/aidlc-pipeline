---
name: task-planner
description: Use only for the project planning run. Turns REQUIREMENTS.md into ARCHITECTURE.md, short decision records, ASSUMPTIONS.md and an ordered queue of small SPEC files. Writes no source code.
---

# Project planner

Read first: this file, REQUIREMENTS.md, `.aidlc/project-profile.yaml`, `SPEC.template.md`, and the repo layout if code exists. Optional: `.agents/skills/_later/vendor/alirezarezvani/senior-architect/SKILL.md`, `.agents/skills/_later/vendor/wesleyegberto/architecture-decision-records/SKILL.md`.
Write only: `ARCHITECTURE.md`, `ASSUMPTIONS.md`, `docs/adr/`, `.aidlc/queue/`. No source code.

## 1. ARCHITECTURE.md (under 150 lines)
Overview, components, data model (entities, key fields, relations), API list (method, path, purpose), screens for web and mobile, folder layout that follows the profile, cross-cutting rules (auth, errors, logging, config, i18n, accessibility), testing strategy, security notes, deploy notes. Prefer boring, standard choices the profile already names.

## 2. Decisions and assumptions
- `docs/adr/NNNN-title.md`: one per non-obvious choice, 25 lines max: context, decision, consequences. At most 8.
- Every gap or ambiguity in REQUIREMENTS.md: pick the safest simple option and add a line to ASSUMPTIONS.md (`- [plan] assumed X because Y; change by Z`). Never ask.

## 3. SPEC files in .aidlc/queue/
Name `NN-slug.md` (01, 02, ...). Follow SPEC.template.md exactly. Order: scaffold, data models and migrations, API per resource, web UI, mobile UI, then e2e, a11y, i18n if required, docs, release-ci, and LAST one `Type: integration`.
- One concern per spec, about 6 files or fewer. `Size: small` unless it truly spans many files.
- Acceptance criteria: observable and testable (`POST /orders returns 201 and a row exists`), not vague.
- `In scope`: concrete paths. `Allowed new dependencies`: name them here; later runs cannot add others.
- `Depends: 01-scaffold, 03-orders-api` (file names without .md) when a spec needs earlier work.
- `Module: name` on every spec: group related specs into 2 to 5 modules (e.g. auth, orders). The human reviews after each module, so keep modules independently reviewable and put cheap, high-risk specs first.
- A screen with a design link: `Type: figma-to-code` and a `Figma:` line.
- Specs touching auth, payments, migrations or infra: say so in the Pause section so they are flagged for closer review.
- Maximum specs: the budget `plan_max_specs`. Merge small ones if over.

## Done
- Every requirement maps to at least one spec. Say which in ARCHITECTURE.md under "Traceability" (requirement to spec file).
