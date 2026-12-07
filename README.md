<div align="center">

# aidlc-pipeline

**Requirements in. Reviewable branch out.**

You describe what you want built. An AI coding agent builds it in small, checked steps. You review the result.

[![CI](https://github.com/RamAnand76/aidlc-pipeline/actions/workflows/ci.yml/badge.svg)](https://github.com/RamAnand76/aidlc-pipeline/actions/workflows/ci.yml)
[![OpenSSF Scorecard](https://api.scorecard.dev/projects/github.com/RamAnand76/aidlc-pipeline/badge)](https://scorecard.dev/viewer/?uri=github.com/RamAnand76/aidlc-pipeline)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Works with **Claude Code** · **Codex** · **Antigravity**

</div>

---

## Contents

1. [The idea in plain words](#1-the-idea-in-plain-words)
2. [How it works](#2-how-it-works)
3. [What keeps it safe and affordable](#3-what-keeps-it-safe-and-affordable)
4. [Key terms](#4-key-terms)
5. [Getting started](#5-getting-started)
6. [Command reference](#6-command-reference)
7. [Project status](#7-project-status)
8. [Learn more](#8-learn-more)

---

## 1. The idea in plain words

### The problem

AI coding agents are fast but careless. They can:

- change files you never mentioned
- add software packages you did not ask for
- use up your AI budget by retrying again and again
- hand you thousands of lines of changes to check at once

### The solution

This project puts **fixed, automatic checks** around the agent. The checks are ordinary program code, so the AI cannot talk its way past them. The goal is work that looks like a careful engineer's: small, focused, tested and explained.

### Your part

| You do | The pipeline does |
|---|---|
| 1. **Write the requirements** (what you want, in everyday language) | Plans the work, builds it, checks it and saves it |
| 2. **Review and test the result** | Tells you what it finished, what failed and what it assumed |

You need a technical person for the setup and for the final review.

---

## 2. How it works

```mermaid
flowchart TD
  R([You write the requirements]) --> P[Plan<br/>split into small tasks]
  P --> B[Build one task]
  B --> G{Automatic checks}
  G -- fail --> B
  G -- pass --> V[AI review<br/>large tasks by default]
  V --> C[Save to a separate branch]
  C --> H([You review and test])
```

| Stage | What happens | What you get |
|---|---|---|
| **Plan** | Your requirements become a design and an ordered list of small tasks | `ARCHITECTURE.md` and a **spec queue** |
| **Build** | The agent works on one task at a time | Code and tests |
| **Check** | The **gates** run. A failed check gets a limited number of retries | Pass or fail for each task |
| **Review** | A second AI, which cannot edit files, looks for mistakes | A list of findings |
| **Save** | The work is committed to a new **branch**, away from your main code | A description ready for a **pull request** |
| **Your turn** | You read the report, try the software and decide whether to **merge** | The final say |

---

## 3. What keeps it safe and affordable

### Quality checks

- **Gates, not suggestions.** If a gate fails, the run fails. The gates cover:

  | Gate | Question it answers |
  |---|---|
  | Scope | Did it change only the files it was allowed to? |
  | Secrets | Did a password or API key slip into the code? |
  | Dependencies | Did it add a new package without permission? |
  | Lint and types | Is the code tidy and consistent? |
  | Tests | Does it still work? |
  | Smoke | Does the app still start? |

- **Minimal diffs.** Changes are limited to the files listed in the task, following Karpathy-style coding rules (keep it simple, change only what is needed).
- **Second-pass review.** A separate read-only agent reviews the changes. If it edits anything, the run fails.

### Staying in control

- **Never pushes.** It saves work to an `aidlc/*` branch on your computer. You publish and merge.
- **Decide and log.** When something is unclear, it picks the safe option and writes it in `ASSUMPTIONS.md`.
- **Flags sensitive areas.** Logins, payments and data changes are marked **"needs closer review"**.

### Controlling cost

AI usage is measured in **tokens**, and tokens cost money.

- A **token budget** can cap each run.
- Failed tasks are retried at most twice, sending back only the error.
- Only the instructions (**skills**) needed for the task are loaded.
- **Module checkpoints** pause the work after each part, so you can check before spending more.
- It **resumes** where it stopped.

---

## 4. Key terms

| Term | Plain meaning |
|---|---|
| **AI coding agent** | An AI tool that writes and edits code (Claude Code, Codex, Antigravity) |
| **Pipeline** | A fixed series of steps that runs automatically |
| **Requirements** | Your description of what to build |
| **Spec** | The instructions for one small task |
| **Spec queue** | The ordered to-do list of specs |
| **Module** | A group of related tasks, such as one feature area |
| **Gate** | An automatic pass or fail check |
| **Branch** | A separate copy of the code where changes can be made safely |
| **Commit** | A saved set of changes |
| **Diff** | The lines that were added, changed or removed |
| **Pull request (PR)** | A request to review changes and add them to the main code |
| **Merge** | Adding the reviewed changes to the main code |
| **Token** | The unit AI services count and charge by |
| **Skill** | A short instruction file that teaches the agent one kind of task |
| **Adapter** | The connector between the pipeline and a particular AI agent |

---

## 5. Getting started

*This part is for the person doing the technical setup.*

### You need

- git, bash, `jq` and Node 18 or newer
- one agent CLI: Claude Code, Codex or Antigravity
- on Windows, Git Bash or WSL

### Steps

Run these inside your project, which must already be a git repository.

**Step 1. Install the pipeline**

```bash
npx github:RamAnand76/aidlc-pipeline init
```

**Step 2. Tell it how to check your project**

Usually there is nothing to do. The checks detect your project from its files:

| Project | Detected by | Checks that run |
|---|---|---|
| **Python** (including Django) | `pyproject.toml`, `requirements*.txt`, `setup.py`, `manage.py` | ruff, mypy (if configured), pytest or Django tests, start-up check |
| **Flutter** | `pubspec.yaml` | `flutter analyze`, `flutter test` |
| **Node.js, React, Next.js** | `package.json` | your `lint`, `typecheck`, `test` and `build` scripts (npm, pnpm or yarn), TypeScript check |

A check with nothing to run shows `SKIP`. Install your project's own tools and packages first. To use different commands or folders, edit `.aidlc/project-profile.yaml`.

**Step 3. Describe what you want**

```bash
cp REQUIREMENTS.template.md REQUIREMENTS.md
```

Then fill in `REQUIREMENTS.md`.

**Step 4. Build**

```bash
./build-project.sh REQUIREMENTS.md --agent claude --checkpoint module --max-tokens 300000
```

It **stops after every module** so you can review. To continue without planning again, add `--resume`.

**Step 5. Review**

Read `.aidlc/queue-report.md`, then `ASSUMPTIONS.md`, then test the software.

> **Only want the skills?** Run `npx skills add RamAnand76/aidlc-pipeline`

---

## 6. Command reference

| I want to... | Command |
|---|---|
| Plan and build a whole project | `./build-project.sh REQUIREMENTS.md` |
| Do a single task | `./run-aidlc.sh --spec SPEC.md` |
| See progress and average token use | `./queue.sh --status` |
| Continue, pausing after each module | `./queue.sh --stack --checkpoint module` |
| Check my computer has the tools | `npx github:RamAnand76/aidlc-pipeline doctor` |

Full reference: [docs/guide.md](docs/guide.md)

---

## 7. Project status

**Version 0.1, early stage.**

- **Tested:** the whole flow runs against a mock (pretend) agent with `bash tests/run.sh`. This needs `jq` and `python3`, and no API key.
- **Not yet tested:** it has not been run against a real AI model.
- **Not yet measured:** treat token savings as goals, not claims. Benchmark results will go in `bench/RESULTS.md`.

---

## 8. Learn more

| Topic | Document |
|---|---|
| How it is built | [Architecture](docs/architecture.md) |
| What it protects against, and what it does not | [Threat model](docs/threat-model.md) |
| How it relates to AI-DLC, Spec Kit and BMAD | [Comparison](docs/comparison.md) |
| Third-party skills included | [Vendored skills](docs/vendored-skills.md) |
| Releasing new versions | [Publishing guide](docs/publishing.md) |
| Helping out | [Contributing](CONTRIBUTING.md) |
| Reporting a security problem | [Security](SECURITY.md) |

## Licence

MIT. Third-party skills keep their own licences, see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
