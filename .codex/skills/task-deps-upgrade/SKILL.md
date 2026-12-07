---
name: task-deps-upgrade
description: Use to upgrade dependencies or framework versions. Upgrades one thing at a time, reads the changelog, fixes breakage, keeps the lockfile consistent.
---

# Dependency upgrade task

## Steps
1. Read the exact packages and target versions in SPEC.md. If none are named, list outdated packages and write QUESTIONS.md. Do not upgrade everything.
2. Upgrade one package, or one tightly linked group, at a time.
3. Before changing code, read the package's changelog or migration notes for every version crossed. Write breaking changes in DECISIONS.
4. Run the full tests after each upgrade. If red, fix the code, not the tests. Only change a test if the old behaviour was removed on purpose.
5. Search for deprecated APIs the new version warns about and update the ones in scope.
6. Keep the lockfile in sync with the manifest, committed together.

## Rules
- Never add a new package here. Upgrading existing ones only.
- Do not bump a major version unless SPEC names it.
- Pin to the range style the repo already uses.
- Never edit lockfiles by hand; use the package manager.
- If an upgrade needs a runtime change (Python, Dart, Node version), stop and write QUESTIONS.md.

## Done
- Tests and gates pass. aidlc-state.md lists each package: old version, new version, code changes needed.
- Packages that failed or were skipped are listed under NEXT with the reason.
