# Validation & GitHub Actions

## Local Validator (`scripts/validate.mjs`)

Run the zero-dependency Node validator locally before committing changes to the plugin:

```bash
node scripts/validate.mjs
```

It checks:

1. **`plugin.json` Schema & Asset Check:** Confirms only supported Antigravity top-level fields (`name`, `displayName`, `version`, `description`, `logo`, `suggestedPrompts`, `author`, `homepage`, `repository`, `disabled`) are used and `assets/logo.png` exists.
2. **Rules & Skills Frontmatter:** Verifies `rules/helix-standards.md`, checks every `skills/<name>/SKILL.md` YAML `name` matches its directory name, and ensures non-empty descriptions.
3. **Documentation Integrity:** Confirms `book.toml`, `docs/CNAME`, valid JSON in `docs/health`, and verifies every `.md` target linked in `docs/SUMMARY.md` exists on disk (`create-missing = false`).
4. **Hardcoded Path Hygiene:** Scans tracked text files to block accidental Windows drive paths or personal home paths (`/Users/<name>`, `/home/<name>`).

## Automated Workflows

| Workflow | Trigger | Purpose |
|---|---|---|
| [ci.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/ci.yml) | Push / PR to `main`, manual | Runs `node scripts/validate.mjs` and tests clean temporary installs of `scripts/install.sh` (Ubuntu) and `scripts/install.ps1` (Windows) |
| [pages.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/pages.yml) | Changes to `docs/**`, `book.toml`, or workflow | Builds the mdBook site with `mdbook-mermaid`, copies `CNAME` & `/health`, and deploys via GitHub Actions Pages |
| [cleanup-runs.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/cleanup-runs.yml) | Weekly Sunday cron & manual | Prunes failed and cancelled Actions runs automatically |
