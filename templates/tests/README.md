# Modular Test Templates (canonical)

Starter copies of the standard PowerShell test layout. Adjust the banner
title in `Run-Tests.ps1` to your project, then split your suite by area:

- `_harness.ps1` — shared `Assert-Test` counters, `$repoRoot`, `$shellExe`,
  and best-effort pre-import of all `src/**/*.psm1` (so suites run standalone).
- `Run-Tests.ps1` — thin runner: discovers `*.Tests.ps1`, supports
  `-Filter <text>` targeted runs and `-ListSuites`. Exit codes: `0` all pass,
  `1` failures, `2` no suites matched the filter.
- `NN-AreaName.Tests.ps1` — one file per area (e.g. `01-AstCompatibility`,
  `03-Catalog`, `04-Config`), dot-sourced by the runner in filename order.
  Suites share the harness scope; keep cross-suite state out — reload what
  you need inside the suite.

Verify after adopting: full run on PowerShell 5.1 **and** 7+, plus one
`-Filter` run per suite.
