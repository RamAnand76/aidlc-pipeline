# Vendored skills

Copied on 2026-12-06. Hash-pinned in .agents/skills/_later/vendor/SHA256SUMS (checked by .aidlc/gates/vendor-verify.sh).
Every file was scanned for risky patterns (pipe-to-shell, base64 decode, ssh keys, 'ignore previous instructions'). Hits were only security-teaching text. A human still has to read what you keep.

| Source | License | Commit | Skills copied |
|---|---|---|---|
| anthropics/skills | Apache-2.0 (LICENSE.txt in skill) | c82f95b | frontend-design  |
| obra/superpowers | MIT | 22f0b46 | receiving-code-review systematic-debugging test-driven-development verification-before-completion  |
| flutter/agent-plugins | BSD-style (Flutter Authors) | ff6d472 | dart-add-unit-test dart-fix-runtime-errors dart-run-static-analysis dart-write-documentation flutter-add-integration-test flutter-add-widget-test flutter-apply-architecture-best-practices flutter-build-responsive-layout flutter-fix-layout-issues flutter-implement-json-serialization flutter-setup-declarative-routing flutter-setup-localization  |
| wesleyegberto/software-engineering-skills | MIT | 94fb08a | api-designer architecture-decision-records clean-architecture code-documenter code-review-expert debugging-strategies django-expert git-commit github-actions-templates python-error-handling python-testing-patterns python-type-safety refactoring-patterns release-it secrets-management tests-expert wcag-audit-patterns  |
| alirezarezvani/claude-skills | MIT | 40b19f3 | adversarial-reviewer ai-security code-reviewer commit-craft human-gate llm-cost-optimizer red-green-proof senior-architect senior-backend senior-data-scientist senior-devops senior-ml-engineer senior-qa senior-security strict-api tdd-guide zero-hallucination-coder |
| forrestchang/andrej-karpathy-skills | MIT per its README (no LICENSE file in repo) | 2c60614 | active adapted copy in .agents/skills (headless: ask becomes QUESTIONS.md); original kept in _later/vendor/forrestchang |

## Not copied (install yourself if you want them)
| Source | Why not copied | Install |
|---|---|---|
| trailofbits/skills (CC-BY-SA-4.0) | share-alike license; check before mixing into client repos | `/plugin marketplace add trailofbits/skills` |
| awslabs/aidlc-workflows (MIT-0) | 15 MB core; we use a small own `aidlc-auto` skill instead | clone it if you want the full method |
| flutter/skills, dart-lang/skills | only the useful Flutter/Dart skills copied | `npx skills add flutter/skills --skill '*' --agent universal` |
| abhigyanpatwari/GitNexus | PolyForm Noncommercial: check before use on client work | `npx gitnexus analyze` then `npx gitnexus setup` |
| Superpowers brainstorming, writing-plans | ask the human questions, so they conflict with headless runs | see its repo |

## Also check
- Flutter packages: `flutter_agent_skills` on pub.dev (`dart pub add dev:flutter_agent_skills`) reads pubspec and blocks made-up package names.
- Anything you add: read its SKILL.md and scripts first, then regenerate SHA256SUMS (command is printed by vendor-verify.sh).

## Added in round 2
| Source | License | Skills copied | Notes |
|---|---|---|---|
| Nutlope/hallmark | MIT | hallmark | Theme preview .jpg files removed (about 5 MB). Only for NEW pages. |
| vercel-labs/agent-skills | MIT per its README (no LICENSE file in repo) | web-design-guidelines, react-best-practices, composition-patterns | Add a LICENSE file yourself if your lawyer wants one. |
| microsoft/playwright-cli | Apache-2.0 | playwright-cli | Used by the new `e2e` label. |
| anthropics/skills | Apache-2.0 | webapp-testing | Used by `e2e`. |
| dart-lang/skills | BSD-style | dart-generate-test-mocks, dart-collect-coverage, dart-use-pattern-matching, dart-resolve-package-conflicts, dart-use-primary-constructors, dart-migrate-to-checks-package | Mapped from task-ui-mobile. |
| flutter/skills | BSD-style | flutter-use-http-package, flutter-add-widget-preview | |
New labels: `e2e` (Playwright) and `a11y` (WCAG audit). Not copied: Trail of Bits (CC-BY-SA-4.0 share-alike), vercel deploy/CLI skills (not needed), React Native skills (you use Flutter).

## Added in round 3
| Source | License | Skills copied | Used by |
|---|---|---|---|
| alirezarezvani/claude-skills | MIT | performance-profiler, observability-designer, i18n-localization, migration-architect, database-schema-designer, pr-review-expert | perf, observability, i18n, data-migration |
| wesleyegberto/software-engineering-skills | MIT | python-performance-optimization, python-observability, multi-reviewer-patterns | perf, observability |
| obra/superpowers | MIT | requesting-code-review | reference for the reviewer |
Not copied: figma/mcp-server-guide skills (no LICENSE file in the repo, and they need the interactive Figma MCP login). `task-figma-to-code` is my own skill and uses the Figma REST API instead.
