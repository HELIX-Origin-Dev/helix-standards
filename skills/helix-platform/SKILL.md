---
name: helix-platform
description: HELIX-Origin-Dev GitHub Pages, mdBook, org hub, and org-profile standards
---

Use when creating, configuring, or auditing GitHub Pages, mdBook sites, or HELIX-Origin-Dev hub/org-profile/repos.

## GitHub Pages (all repos)
- Deploy via GitHub Actions only (`build_type: "workflow"`): `actions/configure-pages` + `upload-pages-artifact` + `deploy-pages`. Never legacy branch deploy.
- Enforce HTTPS (`https_enforced: true`) once cert is provisioned; re-verify after create/migrate/rename/cname change.
- Workflow hygiene: least-privilege (`contents: read`, `pages: write`, `id-token: write`), concurrency `pages` / `cancel-in-progress: false`, path-filtered push + `workflow_dispatch`, cache build tools.
- Verify with read-only `gh run/workflow/repo` inspection or plain `gh api repos/<owner>/<repo>/pages` GET requests. Ask for explicit user approval before running any mutating `gh` or `gh api` POST/PUT/PATCH/DELETE commands. Confirm workflow success and HTTPS 200.

## HELIX-Origin-Dev domains
- Wildcard DNS/CDN `*.helix-origin.club` already routes project sites. No per-repo DNS CNAME instructions.
- Project sites: Pages `cname` = `<repo>.helix-origin.club`, repo homepage `https://<repo>.helix-origin.club/`, keep `docs/CNAME`/`book.toml` aligned.
- Org portal (`HELIX-Origin-Dev.github.io`): `www.helix-origin.club`.

## mdBook
- `book.toml`: `src="docs"`, `build-dir="book"`, `create-missing=false`, `default-theme="rust"`, `preferred-dark-theme="navy"`, `[preprocessor.mermaid] command="mdbook-mermaid"`, `additional-js=["mermaid.min.js","mermaid-init.js"]`, `additional-css=["docs/css/custom.css"]`, matching `site-url`/`cname`/repo URLs.
- Required tracked files: `book.toml`, `docs/SUMMARY.md`, `docs/index.md`, `docs/CNAME`, `docs/css/custom.css`, `.github/workflows/pages.yml`. Ignore `book/`, `mermaid.min.js`, `mermaid-init.js`.
- `docs/css/custom.css` must include: canonical HELIX Origin palette tokens (`#090B12`, `#131627`, `#38BDF8`, `#818CF8`, `#F43F5E`, `#22C55E`), Source Sans 3 / Source Code Pro fonts, `--content-max-width: 1100px`, 78ch prose cap, word-wrap/overflow protection, fixed table layout with compact padding, centered media/mermaid, inline Shields.io badge overrides (`.content main img[src*="img.shields.io"]` and `.hx-badges` flex row so badges never stack vertically), compact chapter navigation overrides (`.nav-wrapper`, `.mobile-nav-chapters`, `.nav-chapters`), code wrap (`pre-wrap`), and mobile `@media (max-width: 620px)` tightening.
- README Badges: Use standardized HTML `<p><a href="..."><img src="https://img.shields.io/..." alt="..." height="22" /></a></p>` (or `<p class="hx-badges">` in mdBook pages) with `style=plastic&labelColor=090b12` and `#38bdf8` / `#818cf8` / `#f43f5e` palette accents (dynamic workflow colors for `CI` & `Docs`).
- Workflow: cache mdbook+mdbook-mermaid, run `mdbook-mermaid install .` then `mdbook build`, upload `book/`.

## Complete Branding Kit (.github/branding/)
- Standard layout across all HELIX Origin repos: `.github/social-preview.png` (`1280x640`) plus `.github/branding/` (`README.md`, `logo/`, `logo/png/`, `banners/`, `social/`).
- Logos & icons (`logo/`): vector SVG + multi-resolution `.ico` / `favicon.ico` + PNGs in `16`, `24`, `32`, `48`, `64`, `128`, `192`, `256`, `512`, and `1024` px sizes (`logo/png/`).
- Banners & social cards: banners (`1280x320` README header, `1500x500` X/Twitter, `1600x400`, `1920x480`, `2560x640`), social previews (`1280x640` GitHub, `1200x630` OpenGraph, `1200x675` X/Twitter), and avatars (`400x400`, `512x512`). For desktop/GUI apps, embed real captured application screenshots in social previews when available.
- Wiring & sync: embed `banners/readme-banner-1280x320.png` (or equivalent header banner) in `README.md`; wire generated icons into app targets (`build/icons/`), plugins (`assets/logo.png`), and mdBook (`theme/favicon.png` and `theme/favicon.svg`); sync hub card assets (`HELIX-Origin-Dev.github.io/assets/img/repos/<repo>.png` `256x256` and `<repo>.preview.png` `1280x640`) alongside `assets/js/config.js`.

## Repo topics (mandatory for every repo)
- Apply GitHub topics at repo creation and keep them current (verify: `gh api repos/<owner>/<repo>/topics` with the mercy-preview header). Required: `helix-origin` on every repo, plus ≥1 category-defining topic the Cloudflare health endpoint maps to the project's category (`electron` → Apps, `windows`+`powershell`/`tui` → Windows Tools, `plugin` → Plugins, `portal`/`github-pages` → Portal; health discovery is `dns+github` with a 300s cache, each site entry exposes `topics` + derived `category`), plus factual stack/domain topics mirroring hub `repoMeta.topics`. Max 20 topics, lowercase kebab-case. Empty topics break health categorization and hub cards — treat topic application as part of repo creation/rename/stack-change, not an afterthought.

## Repo automation suite (mandatory, every repo)
Canonical files live in `templates/automation/` — copy and adapt per repo type (npm variant of `dependabot.yml` only where `package.json` exists; CodeQL only where JS/TS exists):
- `.github/labeler.yml` + `workflows/labeler.yml` — path-based PR labels on the plain `pull_request` trigger (never `pull_request_target`: blocked by default in public repos since Dec 2026 → `startup_failure`); same-repo job guard so fork PRs skip cleanly.
- `.github/labels.yml` + `workflows/label-sync.yml` — standard label taxonomy upserted via `github-script` on `labels.yml` changes to `main` + manual dispatch (upsert-only, never deletes).
- `workflows/stale.yml` — 60d stale / 14d close, `pinned`+`security` exempt.
- `workflows/triage.yml` — auto-assigns new issues/PRs to `@og-nimbi` (bots skipped).
- `.github/dependabot.yml` + `workflows/dependabot-auto-merge.yml` — weekly grouped updates; patch/minor auto-merge after `gh pr checks --watch` passes (squash + `--delete-branch`), majors left for manual review.
- `.github/ISSUE_TEMPLATE/` (bug/feature forms auto-applying `bug`/`enhancement`, `config.yml` with blank issues off + Discussions/Portal contact links), `.github/pull_request_template.md`, `.github/CODEOWNERS` (`* @og-nimbi`) — preserve richer repo-local templates where they exist (e.g. LZ Launcher).
- `workflows/codeql.yml` — JavaScript/TypeScript repos only, `build-mode: none`, push/PR on JS paths + weekly schedule.
Token pattern: privileged workflows pass `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` (labeler/stale `repo-token`, github-script `github-token`, auto-merge `GH_TOKEN`). Pin `setup-node` to the latest LTS Node (check nodejs.org `dist/index.json` for the newest `lts` entry) and keep `actions/*` at latest majors org-wide; verify deprecation annotations disappear after bumps.
- Modular tests (PowerShell repos): `tests/Run-Tests.ps1` runner + `_harness.ps1` + per-area `*.Tests.ps1` suites (starter copies in `templates/tests/` — adjust the banner title). `-Filter <text>` runs matching suites standalone (harness pre-imports `src/**/*.psm1`); `-ListSuites` lists them. No monolithic test scripts.

## Root files, docs & gitignore (mandatory)
Root set: `README.md`, `LICENSE` (MIT), `CHANGELOG.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`; mdBook site set and branding kit per above. Exemptions: hub and org-profile repo are explicitly excluded from the mdBook/docs set — do not add `docs/` or `book.toml` to them (hub: no mdBook set, `status/` instead of `docs/`; profile: `profile/README.md` as readme, no mdBook/changelog).
`.gitignore` MUST contain `/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/` (plus `.env*`/`*.log` hygiene) — local agent artifacts are never tracked; untrack on sight (`git rm --cached`) and verify with `git status --short` before committing.

## Org hub/profile sync (when repos change)
- Hub (`HELIX-Origin-Dev.github.io`, zero-build): update `assets/js/config.js` `repoMeta` (featured/category/fallbackDescription/docsTitle/icon/topics); keep meta repos excluded; add `assets/img/repos/<repo>.png` (256x256) and `assets/img/repos/<repo>.preview.png` (1280x640), plus `.github/social-preview.png` (1280x640, uploaded manually in GitHub settings). Don't hand-edit `data/status.json`.
- Org profile (`HELIX-Origin-Dev/.github`): keep `profile/README.md`, `discussions/seed.json`, issue templates/community health in sync with current flagship repos/domains. No secrets/local paths in tracked files.
- Release announcements (hub Guestbook standard): the hub announcer (`HELIX-Origin-Dev.github.io/scripts/announce-releases.mjs`, workflow `announce-releases.yml` every 30 min) posts each active project's latest stable release once as a comment in the Guestbook & Comments discussion (`HELIX-Origin-Dev/.github`, giscus `General` thread) — the thread embedded on the portal site. Projects take no per-release action and must not post their own announcement comments. Drafts/prereleases are never announced; the announcer dedupes by release URL + `helix-release-announce:` marker, is idempotent, supports `--dry-run`, and can be disabled via `releaseAnnouncements.enabled=false` in hub `assets/js/config.js`. It writes via GraphQL `addDiscussionComment` using the hub repo's `PAT_TOKEN` secret (Discussions write on `HELIX-Origin-Dev/.github`); the default `GITHUB_TOKEN` cannot comment cross-repo. First run backfills each project's current latest stable release once; rapid successive releases collapse to the newest stable if superseded before a run. Role badges (hybrid, actual roles only): the API does not expose the Discussions Post-as-Admin alias (verified by schema introspection — no alias field, no ADMIN association), so `scripts/sync-guestbook-badges.mjs` (same workflow, after the announcer) resolves each comment author's highest actual role/group via PAT — org membership role (`Admin`/`Member`) → org team memberships (e.g. `HELIX Administrators`) → discussions-repo permission (`Admin`/`Maintainer`/`Write`/`Triage`/`Read`) → authorAssociation fallback (`Owner`/`Collaborator`) — and syncs `> 🛡️ **HELIX Origin {role}**` into the comment body via GraphQL `updateDiscussionComment` (stale badges are corrected/removed when the resolved role changes; no role = no badge; nothing hardcoded). Hub giscus uses custom themes (`assets/css/giscus-light.css`, `giscus-dark_dimmed.css` — giscus base + HELIX overrides) that hide the default association pill entirely and highlight the synced badge blockquote, so the actual-role badge is the only badge shown on site. Opt out per comment with `<!-- helix-role-badge:off -->`.

## Safety
- Never commit secrets/tokens. Keep README/release markdown rendering XSS-safe. Always ask for explicit user approval before running mutating Pages/API changes via `gh`.
