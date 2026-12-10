import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const REPO_ROOT = path.resolve(__dirname, '..');

const errors = [];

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

// 1. Validate plugin.json
const manifestPath = path.join(REPO_ROOT, 'plugin.json');
if (!fs.existsSync(manifestPath)) {
  errors.push('Missing plugin.json at repository root.');
} else {
  let manifest;
  try {
    manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  } catch (err) {
    errors.push(`Invalid JSON in plugin.json: ${err.message}`);
  }

  if (manifest) {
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
      const logoAbs = path.join(REPO_ROOT, manifest.logo);
      if (path.isAbsolute(manifest.logo) || !fs.existsSync(logoAbs)) {
        errors.push(`plugin.json "logo" path missing or invalid: ${manifest.logo}`);
      }
    }
  }
}

// 2. Validate always-on rules
const rulesFile = path.join(REPO_ROOT, 'rules', 'helix-standards.md');
if (!fs.existsSync(rulesFile)) {
  errors.push('Missing required rules/helix-standards.md.');
}

// 3. Validate all skills/*/SKILL.md frontmatter
const skillsDir = path.join(REPO_ROOT, 'skills');
if (!fs.existsSync(skillsDir)) {
  errors.push('Missing skills/ directory.');
} else {
  const skillEntries = fs.readdirSync(skillsDir, { withFileTypes: true }).filter((d) => d.isDirectory());
  if (skillEntries.length === 0) {
    errors.push('skills/ contains no skill folders.');
  }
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
    if (!nameMatch || nameMatch[1].trim().replace(/^['"]|['"]$/g, '') !== entry.name) {
      errors.push(`Skill frontmatter "name" does not match folder "${entry.name}" in skills/${entry.name}/SKILL.md`);
    }
    if (!descMatch || !descMatch[1].trim()) {
      errors.push(`Missing or empty "description" in skills/${entry.name}/SKILL.md`);
    }
  }
}

// 4. Validate mdBook documentation layout, links, CNAME, and /health endpoint
const bookTomlPath = path.join(REPO_ROOT, 'book.toml');
if (!fs.existsSync(bookTomlPath)) {
  errors.push('Missing book.toml at repository root.');
}
const cnamePath = path.join(REPO_ROOT, 'docs', 'CNAME');
if (!fs.existsSync(cnamePath) || !fs.readFileSync(cnamePath, 'utf8').trim()) {
  errors.push('Missing or empty docs/CNAME.');
}
const healthPath = path.join(REPO_ROOT, 'docs', 'health');
if (!fs.existsSync(healthPath)) {
  errors.push('Missing docs/health endpoint.');
} else {
  try {
    const h = JSON.parse(fs.readFileSync(healthPath, 'utf8'));
    if (h?.status !== 'ok') errors.push('docs/health JSON must contain "status": "ok".');
  } catch (err) {
    errors.push(`Invalid JSON in docs/health: ${err.message}`);
  }
}
const summaryPath = path.join(REPO_ROOT, 'docs', 'SUMMARY.md');
if (!fs.existsSync(summaryPath)) {
  errors.push('Missing docs/SUMMARY.md.');
} else {
  const summaryText = fs.readFileSync(summaryPath, 'utf8');
  for (const m of summaryText.matchAll(/\[[^\]]+\]\(([^)]+\.md)\)/g)) {
    const targetMd = path.join(REPO_ROOT, 'docs', m[1]);
    if (!fs.existsSync(targetMd)) {
      errors.push(`docs/SUMMARY.md links to missing chapter: docs/${m[1]}`);
    }
  }
}

// 5. Scan text files for hardcoded machine/personal paths
const HARDCODED_PATH_PATTERNS = [
  { label: 'Windows drive path', regex: /(?:^|[\s"'`(])[A-Za-z]:\\/m },
  { label: 'macOS personal home path', regex: /\/Users\/[A-Za-z0-9._-]+/ },
  { label: 'Linux personal home path', regex: /\/home\/[A-Za-z0-9._-]+/ },
];
const TEXT_EXTS = new Set(['.md', '.json', '.ps1', '.bat', '.sh', '.yml', '.yaml', '.mjs']);

function walkTextFiles(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === '.git' || entry.name === 'node_modules') continue;
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walkTextFiles(full);
    } else if (entry.isFile() && TEXT_EXTS.has(path.extname(entry.name).toLowerCase())) {
      const rel = path.relative(REPO_ROOT, full).replace(/\\/g, '/');
      if (rel === 'scripts/validate.mjs') continue;
      const lines = fs.readFileSync(full, 'utf8').split(/\r?\n/);
      lines.forEach((line, idx) => {
        for (const check of HARDCODED_PATH_PATTERNS) {
          if (check.regex.test(line)) {
            errors.push(`${check.label} found in ${rel}:${idx + 1} -> ${line.trim()}`);
          }
        }
      });
    }
  }
}

walkTextFiles(REPO_ROOT);

if (errors.length > 0) {
  console.error('Validation failed:');
  for (const err of errors) console.error(` - ${err}`);
  process.exit(1);
}

console.log('OK: HELIX Standards plugin manifest, skills, rules, and path hygiene passed validation.');
