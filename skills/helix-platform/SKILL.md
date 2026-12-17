---
name: helix-platform
description: HELIX-Origin-Dev GitHub Pages, portal docs sites, org hub, and org-profile standards
---

Use when creating, configuring, or auditing GitHub Pages, portal docs sites, or HELIX-Origin-Dev hub/org-profile/repos.

## GitHub Pages (all repos)
- Deploy via GitHub Actions only (`build_type: "workflow"`): `actions/configure-pages` + `upload-pages-artifact` + `deploy-pages`. Never legacy branch deploy.
- Enforce HTTPS (`https_enforced: true`) once cert is provisioned; re-verify after create/migrate/rename/cname change.
- Workflow hygiene: least-privilege (`contents: read`, `pages: write`, `id-token: write`), concurrency `pages` / `cancel-in-progress: false`, path-filtered push + `workflow_dispatch`, cache build tools.
- Verify with read-only `gh run/workflow/repo` inspection or plain `gh api repos/<owner>/<repo>/pages` GET requests. Ask for explicit user approval before running any mutating `gh` or `gh api` POST/PUT/PATCH/DELETE commands. Confirm workflow success and HTTPS 200.

## HELIX-Origin-Dev domains
- Wildcard DNS/CDN `*.helix-origin.club` already routes project sites. No per-repo DNS CNAME instructions.
- Project sites: Pages `cname` = `<repo>.helix-origin.club`, repo homepage `https://<repo>.helix-origin.club/`, keep `portal/CNAME`/`portal/_config.yml` aligned.
- Org portal (`HELIX-Origin-Dev.github.io`): `www.helix-origin.club`.

## Portal docs sites (mdBook retired)
- Shared Obsidian-theme portal: `portal/_config.yml` (single per-site config source) + `portal/_docs/` collection (front-matter items: title/description/slug/category/weight) + `portal/_pages/` + `portal/_layouts`/`_includes`/`_sass`/`assets` + `portal/scripts/build-pages.mjs` (zero-install assembler; js-yaml/marked vendored; copies CNAME, config, assets, data into `_site/`). **mdBook is retired org-wide** — no `book.toml`, no `docs/` set; if older guidance mentions them, the portal layout wins.
- Required tracked files on a project site: `portal/_config.yml`, `portal/CNAME`, `portal/_docs/**`, `portal/scripts/build-pages.mjs` (theme copy), `.github/workflows/pages.yml`. `portal/_site/` and `portal/data/*.json` are gitignored build output.
- Pages workflow: push to `main` touching `portal/**` (or manual dispatch) → zero-build assemble → deploy; generates the `_site/health` endpoint. Force-pushes may not trigger path-filtered runs — dispatch manually when in doubt.
- README Badges: Use standardized HTML `<p><a href="..."><img src="https://img.shields.io/..." alt="..." height="22" /></a></p>` with `style=plastic&labelColor=090b12` and `#38bdf8` / `#818cf8` / `#f43f5e` palette accents (dynamic workflow colors for `CI` & `Docs`).
- Electron packaging is separate from Pages: exactly once at release via the dispatch model (`ELECTRON-STANDARDS.md` §17) — branch/PR CI is validation-only, `release.yml` dispatches `ci.yml` with the tag ref into the lab `electron-package` profile (x64 + arm64 legs, version-free asset filenames, automatic published release — no draft step).

## Complete Branding Kit (.github/branding/)
- Standard layout across all HELIX Origin repos: `.github/social-preview.png` (`1280x640`) plus `.github/branding/` (`README.md`, `logo/`, `logo/png/`, `banners/`, `social/`).
- Logos & icons (`logo/`): vector SVG + multi-resolution `.ico` / `favicon.ico` + PNGs in `16`, `24`, `32`, `48`, `64`, `128`, `192`, `256`, `512`, and `1024` px sizes (`logo/png/`).
- Banners & social cards: banners (`1280x320` README header, `1500x500` X/Twitter, `1600x400`, `1920x480`, `2560x640`), social previews (`1280x640` GitHub, `1200x630` OpenGraph, `1200x675` X/Twitter), and avatars (`400x400`, `512x512`). For desktop/GUI apps, embed real captured application screenshots in social previews when available.
- Wiring & sync: embed `banners/readme-banner-1280x320.png` (or equivalent header banner) in `README.md`; wire generated icons into app targets (`build/icons/`), plugins (`assets/logo.png`), and portal (`portal/assets/img/`). Hub card assets are derived hub-side from each repo's `.github/hub.json` image sources — never hand-edit generated hub card files.

## Repo topics (mandatory for every repo)
- Apply GitHub topics at repo creation and keep them current (verify: `gh api repos/<owner>/<repo>/topics` with the mercy-preview header). Required: `helix-origin` on every repo, plus **exactly one primary `helix-cat-*` topic** from the canonical category set at `health.helix-origin.club/tags` (Portal, Windows Tools, Plugins, Node Tools, Apps) — consult `/tags` before assigning, and keep the repo's `.github/hub.json` `category` matching the mapped category; plus factual stack/domain topics. Max 20 topics, lowercase kebab-case. Empty/stale topics break health categorization and hub cards — treat topic application as part of repo creation/rename/stack-change, not an afterthought. **Name references by display name:** prose, link text, and headings use each project's `hub.json` `display_name` (LZ Launcher, NH Reader, R34V Player, Windows Utility Manager, Windows CFA Manager, Windows MKLink TUI, HELIX Standards, HELIX Test Lab, XPlat Lab, HELIX Origin Portal) — repo slugs appear only in URLs, paths, and machine keys.

## Modern-XP palette (Electron apps + installers)
Locked org visual system — canonical values in `ELECTRON-STANDARDS.md` §6–§7; this is the summary every agent must apply:
- **Ground:** solid, darkest content background (`--color-bg`). Everything else sits on it in **sunken bevels** (top groove + bottom catch-light inset shadows) so elements pop from the dark content while sharing its color family. No bubbled/raised keys: no drop shadows on buttons, no press translation, 4px key/input radii, 12px panel radii.
- **Blend:** flat-plastic gloss (white `.12`→`.03`→black `.08` over the top 45%) only as hover lightening and over filled accents (progress, badges, primary keys); primary body = accent-hover → accent → accent-deep gradient. Panels = `bg-raised → surface` gradient + strong border + sunken bevel.
- **Bars** keep the original installer renditions (2-stop gradients + bar-edge inset lines). Caption/dock keys are sunken; **close is red at rest** (accent gradient). Dock glyphs: soft-filled Lucide (fill opacity .18 rest / .38 active).
- **Type:** Tahoma UI/body (Segoe UI/system-ui fallbacks), Trebuchet MS display/headings/brand.
- Coverage is all-or-nothing: any element left flat breaks the design — audit every button, panel, input, progress, chip, badge and caption when changing styles.

## Repo automation suite (mandatory, every repo)
Canonical files live in `templates/automation/` — copy and adapt per repo type (npm variant of `dependabot.yml` only where `package.json` exists; CodeQL only where JS/TS exists):
- `.github/labeler.yml` + `workflows/labeler.yml` — path-based PR labels on the plain `pull_request` trigger (never `pull_request_target`: blocked by default in public repos since Dec 2026 → `startup_failure`); same-repo job guard so fork PRs skip cleanly.
- `.github/labels.yml` + `workflows/label-sync.yml` — standard label taxonomy upserted via `github-script` on `labels.yml` changes to `main` + manual dispatch (upsert-only, never deletes).
- `workflows/stale.yml` — 60d stale / 14d close, `pinned`+`security` exempt.
- `workflows/triage.yml` — auto-assigns new issues/PRs to `@og-nimbi` (bots skipped).
- `.github/dependabot.yml` + `workflows/dependabot-auto-merge.yml` — weekly grouped updates; patch/minor auto-merge after `gh pr checks --watch` passes (squash + `--delete-branch`), majors left for manual review.
- `.github/ISSUE_TEMPLATE/` (bug/feature forms auto-applying `bug`/`enhancement`, `config.yml` with blank issues off + Discussions/Portal contact links), `.github/pull_request_template.md`, `.github/CODEOWNERS` (`* @og-nimbi`) — preserve richer repo-local templates where they exist (e.g. LZ Launcher).
- `workflows/codeql.yml` — JavaScript/TypeScript repos only, `build-mode: none`, push/PR on JS paths + weekly schedule.
- `workflows/announce-to-hub.yml` — every project repo with releases/docs: on release `published` dispatches the hub announcer (`HELIX-Origin-Dev.github.io` `announce-releases.yml`, mode=release with repo+tag) → comment in the Releases purpose thread; on `main` pushes touching `portal/**` dispatches mode=docs (repo/sha/full commit message/url) → comment in the Docs purpose thread; manual dispatch supports release/docs/news (news→General thread, needs title/body/announcement_id). Purpose threads are standing threads in the one Announcements GitHub category of `HELIX-Origin-Dev/.github` that receive comments per eligible update (unified format: proper display names via the `hub.json` overlay, emoji heading, body, single meta line; markers dedupe); the hub's 30-min scheduled run is the release safety net and its weekly Monday 06:17 UTC rewrite normalizes older comments. Sender job warns-and-skips cleanly when `PAT_TOKEN` is unset (org/repo secret able to dispatch hub workflows is required for immediate dispatch).
Token pattern: privileged workflows pass `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` (labeler/stale `repo-token`, github-script `github-token`, auto-merge `GH_TOKEN`). Pin `setup-node` to the latest LTS Node (check nodejs.org `dist/index.json` for the newest `lts` entry) and keep `actions/*` at latest majors org-wide; verify deprecation annotations disappear after bumps.
- Modular tests (PowerShell repos): `tests/Run-Tests.ps1` runner + `_harness.ps1` + per-area `*.Tests.ps1` suites (starter copies in `templates/tests/` — adjust the banner title). `-Filter <text>` runs matching suites standalone (harness pre-imports `src/**/*.psm1`); `-ListSuites` lists them. No monolithic test scripts. Electron repos are the exception: no per-repo test suite — verification is typecheck + lint + build + the local CDP lane, with the lab hosting the only modular suite (see `ELECTRON-STANDARDS.md` §19).

## Root files, docs & gitignore (mandatory)
Root set: `README.md`, `LICENSE` (MIT), `CHANGELOG.md` (Keep-a-Changelog + SemVer), `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, and `VERSION` (app-version source); portal site set and branding kit per above; optional `.github/hub.json` hub overlay. Exemptions: hub and org-profile repo are explicitly excluded from the portal/docs set — do not add `portal/` to them (profile: `profile/README.md` as readme, no changelog).
`.gitignore` MUST contain `/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/` (plus `.env*`/`*.log` hygiene) — local agent artifacts are never tracked; untrack on sight (`git rm --cached`) and verify with `git status --short` before committing.

## Org hub/profile sync (when repos change)
- Hub (`HELIX-Origin-Dev.github.io`): the catalog is **`.github/hub.json`-authoritative** — each repo's hub.json (display_name, category, fallback_description, featured, docs_title/docs_url, platforms, topics, card image source paths) wins per field over hub-side fallback config, and its `exclude` flag wins both ways. Update the repo's own hub.json (and its single `helix-cat-*` topic) when identity/category/assets change; card WebPs (256×256 icons, 1280×640 previews, dark+light) are generated hub-side from those sources. Don't hand-edit generated `data/status.json` or generated card assets.
- Org profile (`HELIX-Origin-Dev/.github`): keep `profile/README.md`, issue templates, and community health files in sync with current flagship repos/domains. No secrets/local paths in tracked files.
- Discussion routing (hub standard): announcements are per-channel COMMENTS in the three standing purpose threads (Releases, Docs, General) in the Announcements category of `HELIX-Origin-Dev/.github`, posted by the hub announcer (`scripts/announce-releases.mjs` in the hub repo; 30-min schedule + weekly Monday 06:17 UTC rewrite; GraphQL `createDiscussionComment` via the hub `PAT_TOKEN` secret; drafts/prereleases never announced; deduped by marker; repos without a `hub.json` are not announced). Standing threads are the purpose threads plus one seeded introduction post per community category (General/Ideas/Polls/Q&A/Show and tell — `seed-discussion-intros` workflow in `.github`, idempotent and gated like prune). The gated `prune-discussions` workflow keep-lists both sets exactly and prunes everything else; GitHub categories cannot be created/deleted via API (no such mutation exists), so a category without a kept thread is reported. Never delete/recreate a purpose thread. The hub home page carries no giscus widget/section; role badges, where rendered, are server-resolved header pills (org membership → org teams → repo permission → association; no role = no pill), never comment-body lines.

## Safety
- Never commit secrets/tokens. Keep README/release markdown rendering XSS-safe. Always ask for explicit user approval before running mutating Pages/API changes via `gh`.
