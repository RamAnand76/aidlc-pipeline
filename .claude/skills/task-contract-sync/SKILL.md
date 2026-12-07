---
name: task-contract-sync
description: Use when a backend API change must reach the web and mobile clients. Updates the API schema first, then each client, then checks they all agree.
---

# API contract sync task

The schema is the source of truth (OpenAPI file, or serializers if the repo has no schema). Backend first, clients second.

## Steps
1. Find the contract file and the endpoints named in SPEC.md. List them in DECISIONS with old and new shape.
2. Classify each change: additive (new optional field), or breaking (removed, renamed, type change, new required field).
3. Breaking change: write QUESTIONS.md unless SPEC says how to roll out (versioned path, or field kept for one release).
4. Update the schema. Update backend serializers and tests so the generated schema matches the file.
5. Update each client named in SPEC (web dir, mobile dir) one at a time:
   - API client or model code, then the places that use it, then their tests.
   - Mobile: update JSON models with the repo's existing generator; do not hand-edit generated files.
6. Search every client for the old field or path names. None may remain unless kept on purpose.

## Rules
- Do not touch client UI beyond what the type change forces.
- Keep field names and casing exactly as the schema says.
- Each client's tests must pass before moving to the next.

## Done
- Schema, backend and every client in SPEC agree. State in aidlc-state.md which clients were updated.
- If a client is not in SPEC.md In scope, list it under NEXT instead of editing it.
