# ── 3. Catalog Headless Modes ─────────────────────────────────────────
Write-Host '[3] Catalog Headless Modes' -ForegroundColor Yellow

$entryPath = Join-Path $repoRoot 'tools\Start-HelixStandardsTui.ps1'
$jsonOut = & $shellExe -NoProfile -File $entryPath -List -Json
Assert-Test -Name 'Catalog -Json exits clean' -Condition ($LASTEXITCODE -eq 0)
$catalog = $jsonOut | ConvertFrom-Json
Assert-Test -Name 'Catalog version present' -Condition (-not [string]::IsNullOrWhiteSpace([string]$catalog.Version))
Assert-Test -Name "Catalog items discovered ($($catalog.Items.Count))" -Condition ($catalog.Items.Count -ge 30)
Assert-Test -Name 'Catalog has no filter errors' -Condition (@($catalog.Errors).Count -eq 0)
Assert-Test -Name 'Catalog includes rules entry' -Condition (@($catalog.Items | Where-Object { $_.Category -eq 'rules' }).Count -ge 1)

$versionOut = & $shellExe -NoProfile -File $entryPath -Version
Assert-Test -Name '-Version prints version line' -Condition (($versionOut -join ' ') -match [regex]::Escape([string]$catalog.Version))
