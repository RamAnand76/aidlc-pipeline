---
name: task-release-ci
description: Use for versioning, changelog, CI workflow files and release builds. Prepares the release in the repo; never publishes or pushes.
---

# Release and CI task

CI files and release steps are sensitive. The runner pauses on `.github/workflows` unless you approved it.

## Release prep
1. Read the current version source (pyproject, pubspec, package.json). Bump only the version SPEC names.
2. Flutter: version is `x.y.z+build`. The build number only goes up and is never reused.
3. Update CHANGELOG from the commit list since the last tag: group by Added, Changed, Fixed. One line each, user-facing words.
4. Run the full tests and the release build command from project-profile.yaml.

## CI files
- Copy the repo's existing workflow style. Pin action versions to a full version, not `latest`.
- Least privilege: set `permissions:` explicitly; no secrets in logs; no `pull_request_target` with checkout of PR code.
- Cache dependencies. Run lint, types and tests as separate steps so failures are easy to read.
- Never write real secrets. Reference `${{ secrets.NAME }}` and list needed secret names in aidlc-state.md.

## Never do
- Never tag, push, publish, upload to a store, or deploy. Write the exact commands for the human under NEXT instead.
- Never change signing config or keys.

## Done
- Version, changelog, CI file and build all agree. NEXT lists the human steps: tag, push, upload.
