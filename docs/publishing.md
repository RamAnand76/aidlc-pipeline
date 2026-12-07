# Publishing guide (maintainer)

## 1. Put it on GitHub
```bash
cd aidlc-pipeline
gh repo create aidlc-pipeline --public --source . --push
```
Then in the repo settings: protect `main` (require PR + the CI check), enable Dependabot alerts, secret scanning with push protection, and private vulnerability reporting.

## 2. Skills install (works as soon as the repo is public)
Anyone can install your skills into their agents with:
```bash
npx skills add RamAnand76/aidlc-pipeline            # all skills
npx skills add RamAnand76/aidlc-pipeline --list     # see what is inside
gh skill install RamAnand76/aidlc-pipeline          # GitHub CLI route
```
No publishing step. The CLI finds every folder with a `SKILL.md` under `.agents/skills/`.

## 3. npx for the whole pipeline (runner, gates, adapters)
Check the name is free: `npm view aidlc-pipeline` (a 404 means free). If taken, rename to `@RamAnand76/aidlc-pipeline` in `package.json`.

First release, once, by hand:
```bash
npm login
npm publish --access public
```
Then on npmjs.com open the package, Settings, Trusted Publisher, add GitHub Actions with your repo and workflow file `release.yml`. From then on a release is just:
```bash
npm version patch      # edits package.json, commits, tags
git push --follow-tags # release.yml tests, publishes with provenance, creates the GitHub release
```
Users then run `npx aidlc-pipeline init` inside their git repo.

## 4. Before announcing
- Run the benchmark on a real model and put the numbers in `bench/RESULTS.md`. Do not claim savings you have not measured.
- Add a 60-second terminal recording of a real run to the README.
- Register for the OpenSSF Best Practices badge and add the Scorecard badge.
