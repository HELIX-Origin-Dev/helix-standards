import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const scriptDir = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(scriptDir, '..');

const ALLOWED_MANIFEST_KEYS = new Set([
  'name',
  'displayName',
  'version',
  'description',
  'logo',
  'suggestedPrompts',
  'author',
  'homepage',
  'repository',
  'disabled',
]);

const HARDCODED_PATH_PATTERNS = [
  { label: 'Windows drive path', regex: /(?:^|[\s"'`(])[A-Za-z]:\\/m },
  { label: 'macOS personal home path', regex: /\/Users\/[A-Za-z0-9._-]+/ },
  { label: 'Linux personal home path', regex: /\/home\/[A-Za-z0-9._-]+/ },
];

const TEXT_EXTS = new Set(['.md', '.json', '.ps1', '.bat', '.sh', '.yml', '.yaml', '.mjs']);

const LOCAL_ONLY_DIRS = new Set([
  '.git',
  'node_modules',
  '_site',
  'research',
  'logs',
  'release',
  '.opencode',
  '.cursor',
  '.continue',
  '.cache',
  'tmp',
  '.tmp',
]);

const LOCAL_ONLY_BASENAMES = new Set(['HANDOFF.md', 'AGENTS.md', 'CLAUDE.md']);

const TRACKED_LOCAL_ONLY_PREFIXES = ['research/', '.opencode/', '.cursor/', '.continue/', 'logs/', 'release/'];

const STALE_MODEL_PHRASES = ['electron-package', 'macos-build.yml', 'windows-build.yml', 'linux-build.yml', 'dispatch model', 'ELECTRON-STANDARDS.md'];

function validatePluginManifest() {
  const errors = [];
  const manifestPath = path.join(repoRoot, 'plugin.json');
  if (!fs.existsSync(manifestPath)) {
    errors.push('Missing plugin.json at repository root.');
    return errors;
  }
  let manifest;
  try {
    manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  } catch (err) {
    errors.push(`Invalid JSON in plugin.json: ${err.message}`);
    return errors;
  }
  for (const key of Object.keys(manifest)) {
    if (!ALLOWED_MANIFEST_KEYS.has(key)) {
      errors.push(`Unsupported top-level field in plugin.json: "${key}"`);
    }
  }
  if (typeof manifest.name !== 'string' || !/^[a-z0-9-]+$/.test(manifest.name)) {
    errors.push('plugin.json "name" must be lowercase kebab-case.');
  }
  if (typeof manifest.description !== 'string' || !manifest.description.trim()) {
    errors.push('plugin.json "description" must be a non-empty string.');
  }
  if (manifest.logo) {
    const logoAbs = path.join(repoRoot, manifest.logo);
    if (path.isAbsolute(manifest.logo) || !fs.existsSync(logoAbs)) {
      errors.push(`plugin.json "logo" path missing or invalid: ${manifest.logo}`);
    }
  }
  return errors;
}

function validateRequiredRulesFile() {
  const rulesFile = path.join(repoRoot, 'rules', 'helix-standards.md');
  return fs.existsSync(rulesFile) ? [] : ['Missing required rules/helix-standards.md.'];
}

function validateSkillFolders() {
  const errors = [];
  const skillsDir = path.join(repoRoot, 'skills');
  if (!fs.existsSync(skillsDir)) {
    return ['Missing skills/ directory.'];
  }
  const skillEntries = fs.readdirSync(skillsDir, { withFileTypes: true }).filter((d) => d.isDirectory());
  if (skillEntries.length === 0) {
    errors.push('skills/ contains no skill folders.');
  }
  // OpenCode: folder path is the lowercase kebab-case skill ID; frontmatter
  // "name" is the Title Case display name (docs example: folder
  // "git-release" -> name "Git Release").
  for (const entry of skillEntries) {
    const skillMd = path.join(skillsDir, entry.name, 'SKILL.md');
    if (!fs.existsSync(skillMd)) {
      errors.push(`Missing SKILL.md inside skills/${entry.name}/`);
      continue;
    }
    const content = fs.readFileSync(skillMd, 'utf8');
    const fm = content.match(/^---\r?\n([\s\S]*?)\r?\n---/);
    if (!fm) {
      errors.push(`Missing YAML frontmatter in skills/${entry.name}/SKILL.md`);
      continue;
    }
    const yamlBlock = fm[1];
    const nameMatch = yamlBlock.match(/^name:\s*(.+)$/m);
    const descMatch = yamlBlock.match(/^description:\s*(.+)$/m);
    const displayName = entry.name.split('-').map((w) => w.charAt(0).toUpperCase() + w.slice(1)).join(' ');
    if (!nameMatch || nameMatch[1].trim().replace(/^['"]|['"]$/g, '') !== displayName) {
      errors.push(`Skill frontmatter "name" must be the Title Case display name "${displayName}" for folder ID "${entry.name}" in skills/${entry.name}/SKILL.md`);
    }
    if (!descMatch || !descMatch[1].trim()) {
      errors.push(`Missing or empty "description" in skills/${entry.name}/SKILL.md`);
    }
  }
  return errors;
}

function validatePortalLayout() {
  const errors = [];
  // Converted from mdBook: book.toml + docs/SUMMARY.md are replaced
  // by portal/_config.yml + the portal/_docs collection; the
  // /health endpoint is generated into _site by the Pages workflow.
  const portalConfigPath = path.join(repoRoot, 'portal', '_config.yml');
  if (!fs.existsSync(portalConfigPath)) {
    errors.push('Missing portal/_config.yml (Obsidian docs site config).');
  }
  const cnamePath = path.join(repoRoot, 'portal', 'CNAME');
  if (!fs.existsSync(cnamePath) || !fs.readFileSync(cnamePath, 'utf8').trim()) {
    errors.push('Missing or empty portal/CNAME.');
  }
  const pagesWorkflowPath = path.join(repoRoot, '.github', 'workflows', 'pages.yml');
  const pagesWorkflowText = fs.existsSync(pagesWorkflowPath)
    ? fs.readFileSync(pagesWorkflowPath, 'utf8')
    : '';
  if (!pagesWorkflowText.includes('_site/health')) {
    errors.push('Pages workflow must generate the _site/health endpoint.');
  }
  const docsCollectionPath = path.join(repoRoot, 'portal', '_docs');
  if (!fs.existsSync(docsCollectionPath)) {
    errors.push('Missing portal/_docs collection.');
    return errors;
  }
  const mdFiles = [];
  (function collect(dir) {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) collect(full);
      else if (entry.isFile() && entry.name.toLowerCase().endsWith('.md')) mdFiles.push(full);
    }
  })(docsCollectionPath);
  if (!mdFiles.length) {
    errors.push('portal/_docs collection is empty (no Markdown chapters).');
  }
  for (const full of mdFiles) {
    const rel = path.relative(repoRoot, full).replace(/\\/g, '/');
    const text = fs.readFileSync(full, 'utf8').replace(/\r\n/g, '\n');
    if (!/^---\n/.test(text) || !/\nslug:/.test(text) || !/\ncategory:/.test(text) || !/\nweight:/.test(text)) {
      errors.push(`${rel} is missing collection front matter (title/slug/category/weight).`);
    }
  }
  return errors;
}

function isLocalOnlyFileName(base) {
  if (LOCAL_ONLY_BASENAMES.has(base)) return true;
  if (/^\.env(?:\..+)?$/i.test(base) && base.toLowerCase() !== '.env.example') return true;
  if (/\.local\.[^.]+$/i.test(base) || /\.log$/i.test(base)) return true;
  return false;
}

function collectTextCandidates(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.isDirectory()) {
      if (LOCAL_ONLY_DIRS.has(entry.name)) continue;
      collectTextCandidates(path.join(dir, entry.name), out);
    } else if (entry.isFile() && TEXT_EXTS.has(path.extname(entry.name).toLowerCase())) {
      if (isLocalOnlyFileName(entry.name)) continue;
      const full = path.join(dir, entry.name);
      const rel = path.relative(repoRoot, full).replace(/\\/g, '/');
      if (rel === 'scripts/validate.mjs') continue;
      // Vendored third-party bundles (Obsidian engine) are not authored
      // content — path-hygiene patterns false-positive on minified code.
      if (rel.startsWith('portal/assets/js/vendor/') || rel.startsWith('portal/scripts/vendor/')) continue;
      out.push(rel);
    }
  }
  return out;
}

function readGitIgnoredPaths(candidates) {
  const ignored = new Set();
  if (candidates.length === 0) return ignored;
  try {
    const res = spawnSync('git', ['-C', repoRoot, 'check-ignore', '--stdin'], {
      input: candidates.join('\n'),
      encoding: 'utf8',
      maxBuffer: 16 * 1024 * 1024,
      windowsHide: true,
    });
    if (res.status === 0 || res.status === 1) {
      for (const line of String(res.stdout ?? '').split(/\r?\n/).filter(Boolean)) {
        ignored.add(line.replace(/\\/g, '/'));
      }
    }
  } catch {
    // Not a git working tree or git unavailable — rely on explicit local-only sets above.
  }
  return ignored;
}

function scanTextFilesForHardcodedPaths() {
  const errors = [];
  const candidates = collectTextCandidates(repoRoot);
  const ignored = readGitIgnoredPaths(candidates);
  for (const rel of candidates) {
    if (ignored.has(rel)) continue;
    const full = path.join(repoRoot, rel);
    const lines = fs.readFileSync(full, 'utf8').split(/\r?\n/);
    lines.forEach((line, idx) => {
      for (const check of HARDCODED_PATH_PATTERNS) {
        if (check.regex.test(line)) {
          errors.push(`${check.label} found in ${rel}:${idx + 1} -> ${line.trim()}`);
        }
      }
    });
  }
  return errors;
}

// Local-only files are never content-validated locally — the only validation
// applied to them is ensuring none are tracked in Git (pushed to remote).
function checkTrackedLocalOnlyFiles(errors) {
  try {
    const res = spawnSync('git', ['-C', repoRoot, 'ls-files'], {
      encoding: 'utf8',
      maxBuffer: 16 * 1024 * 1024,
      windowsHide: true,
    });
    if (res.status !== 0) return;
    for (const raw of String(res.stdout ?? '').split(/\r?\n/).filter(Boolean)) {
      const rel = raw.replace(/\\/g, '/');
      if (rel.startsWith('templates/')) continue;
      if (
        isLocalOnlyFileName(path.basename(rel)) ||
        TRACKED_LOCAL_ONLY_PREFIXES.some((prefix) => rel.startsWith(prefix))
      ) {
        errors.push(`Local-only file is tracked in Git and must not be pushed to remote: ${rel} (untrack with git rm --cached)`);
      }
    }
  } catch {
    // Git unavailable — nothing to check for tracked files.
  }
}

// Stale release/packaging model phrases must never survive in authored
// standards surfaces (rules/skills/templates describe shipped reality).
function scanStaleModelPhrases() {
  const errors = [];
  const scan = (dir) => {
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) { scan(full); continue; }
      if (!entry.isFile() || !TEXT_EXTS.has(path.extname(entry.name).toLowerCase())) continue;
      const rel = path.relative(repoRoot, full).replace(/\\/g, '/');
      fs.readFileSync(full, 'utf8').split(/\r?\n/).forEach((line, idx) => {
        for (const phrase of STALE_MODEL_PHRASES) {
          if (line.includes(phrase)) errors.push(`Stale release/packaging model phrase "${phrase}" in ${rel}:${idx + 1} -> ${line.trim()}`);
        }
      });
    }
  };
  for (const d of ['rules', 'skills', 'templates']) scan(path.join(repoRoot, d));
  return errors;
}

function main() {
  const errors = [
    ...validatePluginManifest(),
    ...validateRequiredRulesFile(),
    ...validateSkillFolders(),
    ...validatePortalLayout(),
    ...scanTextFilesForHardcodedPaths(),
  ];
  checkTrackedLocalOnlyFiles(errors);
  errors.push(...scanStaleModelPhrases());

  if (errors.length > 0) {
    console.error('Validation failed:');
    for (const err of errors) console.error(` - ${err}`);
    process.exit(1);
  }
  console.log('OK: HELIX Standards plugin manifest, skills, rules, and path hygiene passed validation.');
}

main();
