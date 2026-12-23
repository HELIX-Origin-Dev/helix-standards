# Contributing to HELIX Standards

Thank you for contributing to **HELIX Standards** by **HELIX Origin**.

## Design Principles

- **Zero Hardcoded Paths:** Keep rules, skills, docs, and installer scripts configurable through environment variables and placeholders (no machine-specific drive letters or personal home directories).
- **Cross-OS Compatibility:** Ensure PowerShell scripts run cleanly on both Windows PowerShell 5.1 and PowerShell 7+, and shell scripts pass POSIX/Bash syntax checks.
- **Concise, High-Signal Guidance:** Keep rules and `SKILL.md` prompts crisp so agent context stays focused.

## Local Verification

Run the repository validator before opening a pull request:

```bash
node scripts/validate.mjs
```

Also test installer dry-runs into a temporary directory on your target OS (`scripts/install.bat -TargetDir ...` or `./scripts/install.sh --target ...`).

## Pull Request Checklist

1. Place global always-on rules in `rules/helix-standards.md` and task-scoped workflows in `skills/<id>/SKILL.md` (folder = lowercase kebab-case skill ID; YAML `name` = its Title Case display name, e.g. folder `release-notes` → name `Release Notes`).
2. Update `portal/_docs/` and `CHANGELOG.md` (under `[Unreleased]`) when rules, skills, or installer flags change.
3. Confirm `node scripts/validate.mjs` and CI pass cleanly.
