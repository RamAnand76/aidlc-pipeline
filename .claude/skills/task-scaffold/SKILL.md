---
name: task-scaffold
description: Use to create a new project or module from the repo's conventions and project profile. Minimal runnable skeleton with tests, lint, CI and README.
---

# Scaffold task

## Steps
1. Read `.aidlc/project-profile.yaml` for stack, folder layout and banned patterns. `stack: auto` means take the stack from the repo, else from SPEC.md. Missing or unclear: write QUESTIONS.md.
2. Use the official generator for the stack (for example `django-admin startproject`, `flutter create`, `npm create vite`, `create-next-app`). Do not hand-write what a generator produces.
3. Then reshape to the profile: folder layout, state management, lint rules, formatter, test setup.
4. Add the smallest working vertical slice: one route or screen, one test, passing.
5. Add `.gitignore`, `.env.example` (names only, no values), README with run and test commands, and a CI file that runs lint, types and tests.

## Rules
- Only packages named in SPEC or the profile. Pin versions through the package manager.
- Config comes from environment variables. Nothing secret in the repo.
- Keep the skeleton boring and small. No example features nobody asked for.
- Do not create more than SPEC's In scope paths.

## Done
- A fresh clone can install, lint, test and run using only the README.
- aidlc-state.md lists generated commands and the first test that passes.
