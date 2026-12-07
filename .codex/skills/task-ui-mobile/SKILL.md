---
name: task-ui-mobile
description: Use for Flutter mobile tasks (screens, widgets, state, navigation). Feature-first Riverpod architecture, themed tokens, tested, flutter analyze clean.
---

# Flutter mobile task

Read first: this file and `.aidlc/project-profile.yaml` (state_management, folder_layout, banned).
Then, only if needed, read one of these official skills:
- Architecture: `.agents/skills/_later/vendor/flutter/flutter-apply-architecture-best-practices/SKILL.md`
- Dart helpers (read one if needed): `.agents/skills/_later/vendor/dart-lang/dart-generate-test-mocks`, `dart-collect-coverage`, `dart-use-pattern-matching`, `dart-resolve-package-conflicts` (each has SKILL.md); `.agents/skills/_later/vendor/flutter/flutter-use-http-package`
- Layout bugs: `.../flutter/flutter-fix-layout-issues/SKILL.md`
- Responsive: `.../flutter/flutter-build-responsive-layout/SKILL.md`
- Routing: `.../flutter/flutter-setup-declarative-routing/SKILL.md`
- JSON models: `.../flutter/flutter-implement-json-serialization/SKILL.md`
- Localization: `.../flutter/flutter-setup-localization/SKILL.md`
- Widget tests: `.../flutter/flutter-add-widget-test/SKILL.md`; integration: `.../flutter-add-integration-test/SKILL.md`

## Rules
- Follow the architecture already in the repo (feature-first folders, one view model per screen).
- UI reads from state, never calls repositories or network directly.
- No business logic in `build()`. Extract small const widgets, not `_buildX()` methods.
- Colors, text styles and spacing come from the theme or tokens. No hardcoded values.
- Do not add packages unless SPEC allows it. Packages must exist on pub.dev; check before adding.
- Every screen handles loading, empty, error and content states in one place.
- Accessibility: Semantics labels on custom controls, text scales to the largest setting, 48dp touch targets.
- All user-visible strings go through localization if the repo uses it.

## Tests and gates
- Widget test for each new screen state. Unit test for each view model or use case.
- Run `flutter analyze` and `flutter test` from the mobile dir. Both must be clean.

## Done
- Note in aidlc-state.md: screens touched, state providers added, tests added.
- Suggest a screenshot check on a small phone, a large phone and a tablet for the reviewer.
