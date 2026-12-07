# SPEC

Type: api            <!-- api | db | ui-web | ui-mobile | tests | bugfix | refactor | review-feedback | contract-sync | deps-upgrade | release-ci | scaffold | devops | docs | ml | security | e2e | a11y | perf | i18n | observability | data-migration | figma-to-code -->
Size: small          <!-- small = one run, few files. large = plan then build -->
Figma:               <!-- only for Type figma-to-code: paste the frame link (right-click frame, Copy link). Needs FIGMA_TOKEN in your shell. -->

## Goal
One sentence.

## Acceptance criteria
- [ ] Checkable statement 1
- [ ] Checkable statement 2

## In scope
- path/or/glob/**

## Out of scope
- things the agent must not touch

## Conventions and stack notes
- anything not already in .aidlc/project-profile.yaml

## Pause
- none   <!-- Name any sensitive area this touches (auth, payments, migrations, infra). The runner also detects them from .aidlc/policy/human-pause.txt. -->

## Allowed new dependencies
- none

Module: <!-- optional group name, e.g. auth, billing. Used for review checkpoints -->
Depends:             <!-- optional, for queued projects: earlier spec file names without .md, comma separated -->
