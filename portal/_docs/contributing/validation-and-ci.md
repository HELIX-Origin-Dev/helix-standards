---
title: "Validation & GitHub Actions"
description: "Run the zero-dependency Node validator locally before committing changes to the plugin:"
slug: "contributing/validation-and-ci"
category: "Automation & Maintenance"
weight: 7
---

## Local Validator (`scripts/validate.mjs`)

Run the zero-dependency Node validator locally before committing changes to the plugin:

```bash
node scripts/validate.mjs
```

It checks:

1. **`plugin.json` Schema & Asset Check:** Confirms only supported Antigravity top-level fields (`name`, `displayName`, `version`, `description`, `logo`, `suggestedPrompts`, `author`, `homepage`, `repository`, `disabled`) are used and `assets/logo.png` exists.
2. **Rules & Skills Frontmatter:** Verifies `rules/helix-standards.md`, checks every `skills/<name>/SKILL.md` YAML `name` matches its directory name, and ensures non-empty descriptions.
3. **Documentation Integrity:** Confirms the portal layout (`portal/_config.yml`, non-empty `portal/CNAME`, a non-empty `portal/_docs` collection whose every page carries title/slug/category/weight front matter) and that `.github/workflows/pages.yml` generates the `_site/health` endpoint. (mdBook is retired; there is no `book.toml`/`docs/` set to validate.)
4. **Hardcoded Path Hygiene:** Scans tracked text files to block accidental Windows drive paths or personal home paths (`/Users/<name>`, `/home/<name>`).

## Automated Workflows

| Workflow | Trigger | Purpose |
|---|---|---|
| [ci.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/ci.yml) | Push / PR to `main`, manual | Runs `node scripts/validate.mjs`, tests clean temporary installs of `scripts/install.sh` (Ubuntu) and `scripts/install.ps1` (Windows), and smoke-tests the standards TUI headless (`-List -Json`) on both OSes |
| [labeler.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/labeler.yml) | PR opened/synchronized/reopened | Applies path-based labels from `.github/labeler.yml` (same-repo PRs; forks skipped) |
| [label-sync.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/label-sync.yml) | Push touching `.github/labels.yml`, manual | Upserts the standard label taxonomy into GitHub labels |
| [stale.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/stale.yml) | Daily schedule, manual | Marks stale issues/PRs (60d) and closes after 14 more days; `pinned`/`security` exempt |
| [triage.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/triage.yml) | Issue/PR opened or reopened | Auto-assigns the maintainer (bots skipped) |
| [dependabot-auto-merge.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/dependabot-auto-merge.yml) | PR from Dependabot | Waits for checks, then squash-merges patch/minor updates and deletes the branch; majors wait for review |
| [codeql.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/codeql.yml) | Push/PR touching JS/TS, weekly schedule, manual | CodeQL static analysis (`build-mode: none`, JavaScript/TypeScript) |
| [pages.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/pages.yml) | Changes to `portal/**` or workflow | Builds the Obsidian portal site with the zero-build Node assembler (no `npm install`), copies `CNAME`, generates `/health`, and deploys via GitHub Actions Pages |
| [cleanup-runs.yml](https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/.github/workflows/cleanup-runs.yml) | Weekly Sunday cron & manual | Prunes failed and cancelled Actions runs automatically |
