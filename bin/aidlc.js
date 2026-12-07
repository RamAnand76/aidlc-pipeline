#!/usr/bin/env node
// aidlc: installs the pipeline into a project and checks the machine. No dependencies.
'use strict';
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const pkgRoot = path.resolve(__dirname, '..');
const pkg = require(path.join(pkgRoot, 'package.json'));
const ITEMS = [
  'AGENTS.md', 'CLAUDE.md', 'SPEC.template.md', 'REQUIREMENTS.template.md', 'aidlc-state.md',
  'run-aidlc.sh', 'plan-project.sh', 'queue.sh', 'build-project.sh', 'sync-skills.sh',
  'adapters', 'sandbox', 'bench', '.aidlc', '.agents', '.claude', '.codex',
];
const SKIP = new Set(['logs', 'runs', 'figma', 'queue', 'metrics.csv', 'queue-report.md', '__pycache__']);

function copy(src, dst, force, stats) {
  const st = fs.statSync(src);
  if (st.isDirectory()) {
    fs.mkdirSync(dst, { recursive: true });
    for (const name of fs.readdirSync(src)) {
      if (SKIP.has(name)) continue;
      copy(path.join(src, name), path.join(dst, name), force, stats);
    }
    return;
  }
  if (fs.existsSync(dst) && !force) { stats.kept++; return; }
  fs.mkdirSync(path.dirname(dst), { recursive: true });
  fs.copyFileSync(src, dst);
  fs.chmodSync(dst, st.mode);
  stats.written++;
}

function init(args) {
  const force = args.includes('--force');
  const target = path.resolve(args.find((a) => !a.startsWith('--')) || '.');
  if (!fs.existsSync(path.join(target, '.git'))) {
    console.error(`aidlc: ${target} is not a git repository root. Run "git init" first (the pipeline works on branches).`);
    process.exit(2);
  }
  const stats = { written: 0, kept: 0 };
  for (const item of ITEMS) {
    const src = path.join(pkgRoot, item);
    if (fs.existsSync(src)) copy(src, path.join(target, item), force, stats);
  }
  const gi = path.join(target, '.gitignore');
  const lines = ['.aidlc/logs/', '.aidlc/runs/', '.aidlc/figma/', '.aidlc/queue/', '.aidlc/metrics.csv', '.aidlc/queue-report.md'];
  const have = fs.existsSync(gi) ? fs.readFileSync(gi, 'utf8') : '';
  const add = lines.filter((l) => !have.includes(l));
  if (add.length) fs.appendFileSync(gi, (have && !have.endsWith('\n') ? '\n' : '') + '# aidlc\n' + add.join('\n') + '\n');
  console.log(`aidlc ${pkg.version}: installed into ${target} (${stats.written} files written, ${stats.kept} existing files kept${force ? '' : '; use --force to overwrite'}).`);
  console.log('\nNext steps:');
  console.log('  1. Checks auto-detect Python, Flutter and JS projects; override them in .aidlc/project-profile.yaml');
  console.log('  2. cp REQUIREMENTS.template.md REQUIREMENTS.md   and fill it in');
  console.log('  3. ./build-project.sh REQUIREMENTS.md --agent claude --checkpoint module --max-tokens 300000');
  console.log('\nNew to this? Start with one small task: cp SPEC.template.md SPEC.md, fill it, then ./run-aidlc.sh --spec SPEC.md');
}

function has(cmd, args = ['--version']) {
  const r = spawnSync(cmd, args, { encoding: 'utf8', shell: process.platform === 'win32' });
  return r.status === 0 ? (r.stdout || r.stderr).split('\n')[0].trim() : null;
}

function doctor() {
  const checks = [
    ['git', has('git'), true], ['bash', has('bash'), true], ['jq', has('jq'), true],
    ['claude (Claude Code)', has('claude'), false], ['codex (Codex CLI)', has('codex'), false], ['gh (GitHub CLI)', has('gh'), false],
  ];
  let bad = 0;
  for (const [name, v, required] of checks) {
    console.log(`${v ? 'ok     ' : required ? 'MISSING' : 'absent '} ${name}${v ? '  ' + v : required ? '  (required)' : '  (optional)'}`);
    if (!v && required) bad++;
  }
  if (process.platform === 'win32') console.log('\nnote   Windows: run the scripts from Git Bash or WSL; they are bash scripts.');
  process.exit(bad ? 1 : 0);
}

const [cmd, ...rest] = process.argv.slice(2);
switch (cmd) {
  case 'init': init(rest); break;
  case 'doctor': doctor(); break;
  case 'version': case '--version': case '-v': console.log(pkg.version); break;
  default:
    console.log(`aidlc ${pkg.version}\n\nUsage:\n  aidlc init [dir] [--force]   install the pipeline into a git repo\n  aidlc doctor                 check git, bash, jq and agent CLIs\n  aidlc version`);
    process.exit(cmd && cmd !== 'help' && cmd !== '--help' ? 2 : 0);
}
