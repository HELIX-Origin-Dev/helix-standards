---
title: "HELIX Platform & Pages (`helix-platform`)"
description: "The helix-platform skill codifies deployment, domain routing, portal docs sites, and hub synchronization rules across all HELIX-Origin-Dev repositories."
slug: "skills/helix-platform"
category: "Skills Reference"
weight: 5
---

The `helix-platform` skill codifies deployment, domain routing, portal docs sites, and hub synchronization rules across all `HELIX-Origin-Dev` repositories. (the shared Obsidian portal layout below is the standard.)

## GitHub Pages & Subdomain Architecture

- **Actions-Only Deployment:** Every Pages site deploys via `actions/configure-pages` + `upload-pages-artifact` + `deploy-pages` (`build_type: "workflow"`), with HTTPS enforcement (`https_enforced: true`).
- **Wildcard Routing:** `*.helix-origin.club` automatically routes `<repo>.helix-origin.club` (and `www.helix-origin.club` for `HELIX-Origin-Dev.github.io`), requiring no per-repo DNS records beyond aligning `portal/CNAME`, `portal.domain` in `portal/_config.yml`, and the repository homepage URL.
- **Static Health Endpoint:** Generating `_site/health` in the Pages workflow allows Cloudflare edge health checks (`health.helix-origin.club`) to verify every project documentation domain uniformly.
- **Health Worker API, Schema, MCP & LLMs Discovery:** AI tools and operators consult `https://health.helix-origin.club/openapi.json` (authoritative OpenAPI spec for all Cloudflare health worker endpoints and configurations), `https://health.helix-origin.club/hub.schema.json` (JSON Schema for `.github/hub.json`), `https://health.helix-origin.club/hub.json` (live `.github/hub.json` project registry), `https://health.helix-origin.club/mcp` (MCP server), and `https://health.helix-origin.club/llms.txt` (Markdown render of the health worker LLM endpoints).
- **Cloudflare DNS Reconciliation:** The DNS reconcile Worker creates explicit DNS-only (`proxied: false`, `ttl: 1`) `CNAME` records (`<repo>.helix-origin.club → helix-origin-dev.github.io`) for non-wildcard portal visibility using a token scoped strictly to `Zone:DNS:Edit` on `helix-origin.club` and strict hostname validation (`/^[a-z0-9-]+\.helix-origin\.club$/`).
- **Cloudflare Zone Security Baseline:** Enforce `ssl = strict` (Full Strict), `min_tls_version = 1.2` (`tls_1_3 = on`), `always_use_https = on`, HSTS enabled (`max_age >= 15552000`, `nosniff = true`), `waf = on` (Managed Rules), and `0rtt = off`.

## Canonical Obsidian Portal Layout

Every documentation site under `HELIX-Origin-Dev` includes:

- A `portal/` Obsidian site (installed via `scripts/install-theme.mjs` from the hub repo): engine in `portal/scripts/`, `portal/_layouts/`, `portal/_includes/`, `portal/_sass/`, `portal/assets/`; **site content only** in `portal/_config.yml` (single configuration source: title/domain, `portal.hub_url`, `header.*` shared-top-bar overrides, feature toggles such as `mermaid`), `portal/_pages/index.md` (docs landing), and the `docs` collection in `portal/_docs/**` (front-matter items with title/description/slug/category/weight — e.g. User and Developer groups).
- `portal/CNAME` with the project domain; the Pages workflow generates the `_site/health` endpoint and `_site/.nojekyll`.
- `portal/assets/img/logo.svg` (brand) and `portal/assets/img/favicon.ico`.
- `.github/workflows/pages.yml` building with Node 26 via the zero-build assembler (vendored `js-yaml`/`marked`, no `npm install`, no downloaded site-generator binaries), uploading `portal/_site`, and deploying via GitHub Actions Pages. The hub mirrors these docs back as themed pages (`mirror: true` in the hub `_config.yml`), with the project originals staying canonical on their own domains.

## Complete Branding Kit (`.github/branding/`)

Every repository ships a complete `.github/branding/` kit plus a root `.github/social-preview.png` (`1280x640`):

- **Logos & Icons (`.github/branding/logo/`):** Scalable SVG, multi-resolution `.ico` and `favicon.ico`, and PNG exports under `logo/png/` at `16`, `24`, `32`, `48`, `64`, `128`, `192`, `256`, `512`, and `1024` px.
- **Banners (`.github/branding/banners/`):** `1280x320` README header, `1500x500` X/Twitter, `1600x400`, `1920x480`, and `2560x640`.
- **Social Cards & Avatars (`.github/branding/social/`):** `1280x640` GitHub social preview, `1200x630` OpenGraph card, `1200x675` X/Twitter card, and `400x400` / `512x512` avatars (incorporating real app screenshots for desktop/GUI projects when available).
- **Wiring:** Embed the README banner in `README.md` and copy generated icons into `build/icons/`, `assets/logo.png`, and `portal/assets/img/logo.svg` as applicable.
- **Raster-master standard (mandatory):** the mark is generated as polished raster concept artwork and used directly as the master (tile cropped to a transparent surround at the org inset geometry); every derived size, favicon, banner/social composite, and platform bundle comes from that master — never approximate a concept with geometric vector redraws. Generator banner/social scenes keep their text/backgrounds with the master composited at the mark placements. Short display names render one-line two-tone (`titleOneLine` in the brand spec: ink first segment, accent remainder, no line break); long names keep stacked lines. `build/icons/` (Electron apps) is an exact mirror of `.github/branding/icons/` — no additional files.

## Repo Automation, Root Files & Agent Support

- **Automation suite (mandatory, every repo):** canonical copies in this repo's `templates/automation/` — path PR labeling, label-taxonomy sync (`labels.yml` upsert), stale hygiene (60d/14d, `pinned`/`security` exempt), triage auto-assign to `@og-nimbi`, Dependabot (weekly grouped; npm where `package.json` exists) with patch-only auto-merge after checks (only safe updates; anything above a patch is never auto-merged (PR open for manual review, linked tracking issue)), issue forms + PR template + `CODEOWNERS`, CodeQL for JS/TS repos. Privileged workflows use `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` and the plain `pull_request` trigger (never `pull_request_target` — blocked by default in public repos). Pin `setup-node` to the latest LTS and keep `actions/*` at latest majors.
- **Modular tests (PowerShell repos):** thin runner + `_harness.ps1` + per-area `*.Tests.ps1` suites with `-Filter` targeted runs (starters in `templates/tests/`); no monolithic test scripts; green on PS 5.1 + 7.
- **Root files:** `README.md`, MIT `LICENSE`, `CHANGELOG.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, and `VERSION` everywhere; portal/branding sets on project sites. Hub and org-profile repos are explicitly excluded from the portal/docs set. `.gitignore` must always cover local agent artifacts (`/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/`) — never tracked, untrack on sight.
- **Agent integrations & TUI:** distribution templates for all major agents (Antigravity installers, universal `AGENTS.md`, Claude Code, Copilot, Cursor) in `templates/agents/`, plus a cross-platform three-pane TUI (`tools/app.ps1`, `app.cmd`/`app.sh` launchers) browsing rules/skills/agents/templates/docs on Windows, Linux, and macOS. The three-pane design is the org TUI standard for ALL terminal UIs (not just PowerShell), with per-stack adaptations — Node/TypeScript TUIs need the most (see rules).
- **Modern-XP palette (Electron):** locked sunken-bevel/flat-plastic system on a solid darker content ground — bevels, gloss blends, radii (4px keys / 12px panels), red close keys, Tahoma + Trebuchet type. Canonical values in `portal/_docs/electron/shell-and-styling.md` §§6–7; apply at 100% element coverage in apps and installers.

## Org Hub & Profile Synchronization

Whenever flagship projects or site metadata change:

- Keep each repo's `.github/hub.json` current (`$schema`, `exclude`, `display_name`, `abbreviation`, `category` from `Apps | Windows Tools | Developer Tools | Organization`, `fallback_description`, `featured`, `docs_title`/`docs_url`, optional `host`/`path`, `platforms`, `topics`, card image sources) per `https://health.helix-origin.club/hub.schema.json`. Both the org hub catalog and the Cloudflare health worker (`/hub.json`, `/tags`) treat `.github/hub.json` as the sole source of truth (`category` is required even when `exclude` hides portal display; **`helix-cat-*` GitHub topics are retired**). Hub-side config is only a fallback, and card WebPs are generated hub-side from the `hub.json` sources (leaving automated `data/status.json` intact).
- Keep `profile/README.md` in `HELIX-Origin-Dev/.github` aligned with active repositories and domains. Announcements live as comments in the Releases/Docs/General purpose threads (Announcements category, discussions host `.github`), posted by the hub announcer with a weekly Monday 06:17 UTC rewrite; each community category carries one seeded introduction post (`seed-discussion-intros` workflow, idempotent + gated), and the gated `prune-discussions` workflow keep-lists purpose and intro threads exactly while pruning everything else — never delete/recreate a purpose thread. The hub home carries no giscus widget/section.
