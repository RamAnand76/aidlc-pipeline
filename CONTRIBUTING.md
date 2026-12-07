# Contributing

1. Fork, branch from `main`.
2. `bash tests/run.sh` must pass. It uses a mock agent, needs no API key and costs nothing.
3. Add a test for any behavior change.
4. Keep skills under 50 lines (`bash .aidlc/gates/skill-size-lint.sh`). Vendored skills are changed only by updating `docs/vendored-skills.md` and regenerating `SHA256SUMS`.
5. Open a PR using the template. Small, focused PRs are reviewed first.

Design rule: the pipeline must stay deterministic where it can be. If a check can be a shell gate, it should not be a prompt.

By contributing you agree your work is licensed under the MIT License.
