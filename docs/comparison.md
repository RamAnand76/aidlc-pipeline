# How this relates to other projects

These projects solve overlapping but different problems. Figures are from each project's own pages at the time of writing and change.

| | This repo | AWS AI-DLC | GitHub Spec Kit | BMAD Method |
|---|---|---|---|---|
| Main form | Executable runner + gates | Rules and workflows for an interactive agent | Spec-driven toolkit and CLI | Multi-agent agile framework |
| Enforcement | Shell gates fail the run | Prompted checks | Prompted | Prompted |
| Unattended multi-spec run | Yes (queue, checkpoints, resume) | Interactive by design | Interactive | Interactive |
| Token and cost caps | Built in | No | No | No |
| Agents supported | Claude Code, Codex, Antigravity | Many | Many | Many |
| Maturity and community | New, one author | Large, AWS-backed | Very large | Large |

**Use them together.** Their specs and rules are good inputs; this repo is a way to run the result with hard limits.
