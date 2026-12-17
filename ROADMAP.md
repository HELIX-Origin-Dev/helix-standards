# HELIX Standards Roadmap

Tracking planned improvements for the **HELIX Standards** Antigravity plugin and distribution tooling.

## Implemented Baseline

- Standalone Antigravity plugin bundle (`plugin.json`, `rules/helix-standards.md`, and 6 skills: `git-gh-ops`, `helix-platform`, `release`, `release-notes`, `research`, `verify`).
- Configurable cross-OS installers (`scripts/install.ps1`, `install.bat`, `install.sh`) supporting copy mode and safe junction/symlink mode (`-Link` / `--link`) with zero hardcoded paths.
- Local and CI validation (`scripts/validate.mjs`, `.github/workflows/ci.yml`), automated portal documentation (`helix-standards.helix-origin.club`; mdBook retired org-wide), and full `.github/branding/` kit.

## Planned Milestones

- **v0.1.0 / Initial Tagged Plugin Release:** Publish tagged archive assets alongside 1-line `git clone` and installer flows.
- **Additional Domain & Ops Skills:** Add dedicated quick-reference workflows for Cloudflare Worker subdomain/health endpoint management once standardized across the organization.
- **Extended Validator Checks:** Add YAML lint checks for workflow permissions/concurrency and automated link verification across `docs/` chapters.
