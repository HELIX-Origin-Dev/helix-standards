<#
.SYNOPSIS
    HELIX Standards TUI — browse rules, skills, agent integrations, templates, and docs.

.DESCRIPTION
    Cross-platform (Windows, Linux, macOS) PowerShell TUI built on the
    importable HELIX TUI engine (vendored in tools\HelixTui, from
    HELIX-Origin-Dev/helix-tui 0.1.0, MIT): framed title bar, actions
    list beside a DETAILS & STATUS pane (file preview), CONSOLE tail
    below, framed hint bar. The catalog is supplied as HELIX TUI items
    (Label, Id = RelPath, Detail = preview, Action = open with the OS
    default app) and Invoke-HelixTui owns the loop.
    Runs on PowerShell 7+ (all platforms) and Windows PowerShell 5.1.
    No Windows-only APIs are used; opening files delegates to the OS
    default handler (open / xdg-open).

.PARAMETER List
    Print the standards catalog grouped by category and exit.

.PARAMETER Category
    Only list items in this category id (rules, skills, agents, templates, docs).
    Interactive mode honours it as the initial filter.

.PARAMETER Search
    Only list items whose title, path, or category contains this text.
    Interactive mode honours it as the initial filter.

.PARAMETER Json
    With -List or -Version, emit structured JSON output.

.PARAMETER Version
    Print the helix-standards version (from plugin.json) and exit.

.EXAMPLE
    .\app.ps1
    Launches the interactive TUI.

.EXAMPLE
    pwsh -File tools/app.ps1 -List -Json
    Lists the catalog as JSON for scripting.
#>
[CmdletBinding()]
param(
    [switch]$List,
    [string]$Category = '',
    [string]$Search = '',
    [switch]$Json,
    [switch]$Version
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$repoRoot = Split-Path -Parent $PSScriptRoot

function Get-StandardsVersion {
    $manifestPath = Join-Path $repoRoot 'plugin.json'
    if (Test-Path -LiteralPath $manifestPath) {
        try {
            $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
            if ($manifest.version) { return [string]$manifest.version }
        } catch { }
    }
    return 'dev'
}

$appVersion = Get-StandardsVersion


function Get-FrontmatterField {
    param([string]$Content, [string]$Field)
    $m = [regex]::Match($Content, "(?m)^$Field\s*:\s*(.+)$")
    if ($m.Success) { return $m.Groups[1].Value.Trim().Trim('"').Trim("'") }
    return ''
}

function Get-StandardsCatalog {
    $items = New-Object System.Collections.Generic.List[object]

    $rulesPath = Join-Path $repoRoot 'rules\helix-standards.md'
    if (Test-Path -LiteralPath $rulesPath) {
        $items.Add([pscustomobject]@{ Category = 'rules'; Title = 'HELIX Standards (always-on rules)'; RelPath = 'rules/helix-standards.md' })
    }

    $skillsDir = Join-Path $repoRoot 'skills'
    if (Test-Path -LiteralPath $skillsDir) {
        foreach ($skillDir in @(Get-ChildItem -LiteralPath $skillsDir -Directory)) {
            $skillFile = Join-Path $skillDir.FullName 'SKILL.md'
            if (-not (Test-Path -LiteralPath $skillFile)) { continue }
            $content = Get-Content -LiteralPath $skillFile -Raw
            $title = Get-FrontmatterField -Content $content -Field 'name'
            if (-not $title) { $title = $skillDir.Name }
            $items.Add([pscustomobject]@{
                Category = 'skills'; Title = $title
                RelPath  = "skills/$($skillDir.Name)/SKILL.md"
            })
        }
    }

    $agentsDir = Join-Path (Join-Path $repoRoot 'templates') 'agents'
    if (Test-Path -LiteralPath $agentsDir) {
        foreach ($f in @(Get-ChildItem -LiteralPath $agentsDir -Recurse -File)) {
            $rel = $f.FullName.Substring($repoRoot.Length).TrimStart('\', '/') -replace '\\', '/'
            $items.Add([pscustomobject]@{ Category = 'agents'; Title = $f.Name; RelPath = $rel })
        }
    }

    foreach ($tplRoot in @('templates\automation', 'templates\tests')) {
        $tplDir = Join-Path $repoRoot $tplRoot
        if (-not (Test-Path -LiteralPath $tplDir)) { continue }
        foreach ($f in @(Get-ChildItem -LiteralPath $tplDir -Recurse -File)) {
            $rel = $f.FullName.Substring($repoRoot.Length).TrimStart('\', '/') -replace '\\', '/'
            $items.Add([pscustomobject]@{ Category = 'templates'; Title = $f.Name; RelPath = $rel })
        }
    }

    $docsDir = Join-Path $repoRoot 'docs'
    if (Test-Path -LiteralPath $docsDir) {
        foreach ($f in @(Get-ChildItem -LiteralPath $docsDir -Recurse -File -Filter '*.md')) {
            $rel = $f.FullName.Substring($repoRoot.Length).TrimStart('\', '/') -replace '\\', '/'
            $items.Add([pscustomobject]@{ Category = 'docs'; Title = $f.Name; RelPath = $rel })
        }
    }

    $categories = @(
        [pscustomobject]@{ Id = 'rules'; Label = 'Rules' },
        [pscustomobject]@{ Id = 'skills'; Label = 'Skills' },
        [pscustomobject]@{ Id = 'agents'; Label = 'Agent Integrations' },
        [pscustomobject]@{ Id = 'templates'; Label = 'Templates' },
        [pscustomobject]@{ Id = 'docs'; Label = 'Documentation' }
    )

    return [pscustomobject]@{
        Items      = @($items.ToArray())
        Categories = $categories
    }
}

# ── Headless modes ──────────────────────────────────────────────────────────

if ($Version) {
    if ($Json) {
        [pscustomobject]@{ Version = $appVersion } | ConvertTo-Json
    } else {
        Write-Host "HELIX Standards TUI v$appVersion"
    }
    exit 0
}

if ($List) {
    $catalog = Get-StandardsCatalog
    $listItems = @($catalog.Items)
    $filterError = $null
    if ($Category) {
        $known = @($catalog.Categories | ForEach-Object { $_.Id })
        if ($known -notcontains $Category) {
            $filterError = "Unknown category '$Category'. Valid categories: $($known -join ', ')"
            $listItems = @()
        } else {
            $listItems = @($listItems | Where-Object { $_.Category -eq $Category })
        }
    }
    if ($Search) {
        $listItems = @($listItems | Where-Object { "$($_.Category) $($_.Title) $($_.RelPath)" -like "*$Search*" })
    }
    if ($Json) {
        [pscustomobject]@{
            Version = $appVersion
            Items   = @($listItems)
            Errors  = @($filterError | Where-Object { $_ })
        } | ConvertTo-Json -Depth 5
    } elseif ($filterError) {
        Write-Host $filterError -ForegroundColor Red
    } else {
        Write-Host "HELIX Standards v$appVersion - Catalog" -ForegroundColor Cyan
        Write-Host "Items: $($listItems.Count)"
        Write-Host ''
        foreach ($cat in $catalog.Categories) {
            $catItems = @($listItems | Where-Object { $_.Category -eq $cat.Id })
            if (($Category -or $Search) -and $catItems.Count -eq 0) { continue }
            Write-Host "$($cat.Label) ($($catItems.Count))" -ForegroundColor Cyan
            foreach ($item in $catItems) {
                Write-Host "  $($item.Title) ($($item.RelPath))"
            }
        }
    }
    if ($filterError) { exit 2 }
    exit 0
}


# ── Interactive TUI (HELIX TUI engine, item-driven) ─────────────────────────

function Test-IsWindowsHost {
    if ($PSVersionTable.PSEdition -eq 'Core') { return [bool]$IsWindows }
    return $true
}

function Test-IsMacHost {
    if ($PSVersionTable.PSEdition -eq 'Core') { return [bool]$IsMacOS }
    return $false
}

function Join-RepoPath {
    param([string]$RelPath)
    $fullPath = $repoRoot
    foreach ($segment in ($RelPath -split '/')) {
        if ($segment) { $fullPath = Join-Path $fullPath $segment }
    }
    return $fullPath
}

function Open-StandardsItem {
    param([string]$RelPath)
    $fullPath = Join-RepoPath -RelPath $RelPath
    if (-not (Test-Path -LiteralPath $fullPath)) { return "Missing file: $RelPath" }
    if (Test-IsWindowsHost) {
        Start-Process -FilePath $fullPath | Out-Null
    } elseif (Test-IsMacHost) {
        & open $fullPath | Out-Null
    } elseif (Get-Command 'xdg-open' -ErrorAction SilentlyContinue) {
        & xdg-open $fullPath | Out-Null
    } else {
        return "No opener available for: $RelPath"
    }
    return "Opened $RelPath"
}


function Get-PreviewLines {
    param([string]$RelPath, [int]$Count = 40)
    $fullPath = Join-RepoPath -RelPath $RelPath
    if (-not (Test-Path -LiteralPath $fullPath)) { return @('(missing file)') }
    $read = Get-Content -LiteralPath $fullPath -TotalCount $Count
    return @($read)
}

if ([Console]::IsInputRedirected) {
    Write-Host 'Interactive TUI requires a real console. Use -List for headless output.'
    exit 2
}

$helixTuiManifest = Join-Path (Join-Path $PSScriptRoot 'HelixTui') 'HelixTui.psd1'
if (-not (Test-Path -LiteralPath $helixTuiManifest)) {
    throw "Vendored HELIX TUI module missing at $helixTuiManifest (source: HELIX-Origin-Dev/helix-tui powershell/HelixTui — copy it next to app.ps1)."
}
Import-Module $helixTuiManifest -Force -DisableNameChecking

Set-HelixTuiConfig -AppTitle "HS TUI v$appVersion" `
    -BottomLeft '[Up/Dn] Navigate  [Enter] Open file  [Q] Quit' `
    -BottomRight "PS $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"

$catalogAll = Get-StandardsCatalog
$categoryLabels = @{}
foreach ($cat in $catalogAll.Categories) { $categoryLabels[$cat.Id] = $cat.Label }

$interactiveItems = @($catalogAll.Items)
if ($Category) {
    $known = @($catalogAll.Categories | ForEach-Object { $_.Id })
    if ($known -notcontains $Category) {
        Write-Host "Unknown category '$Category'. Valid categories: $($known -join ', ')" -ForegroundColor Red
        exit 2
    }
    $interactiveItems = @($interactiveItems | Where-Object { $_.Category -eq $Category })
}
if ($Search) {
    $interactiveItems = @($interactiveItems | Where-Object { "$($_.Category) $($_.Title) $($_.RelPath)" -like "*$Search*" })
}
if ($interactiveItems.Count -eq 0) {
    Write-Host 'No catalog items match the requested filter.'
    exit 2
}

$tuiItems = foreach ($item in $interactiveItems) {
    $detail = @(
        [string]$categoryLabels[$item.Category]
        [string]$item.RelPath
        ''
    ) + @(Get-PreviewLines -RelPath $item.RelPath)
    @{
        Id     = [string]$item.RelPath
        Label  = [string]$item.Title
        Detail = $detail
        Action = {
            param($selectedItem)
            Open-StandardsItem -RelPath ([string]$selectedItem.Id)
        }
    }
}

$lastSelected = Invoke-HelixTui -Items $tuiItems
Clear-Host
if ($lastSelected) {
    Write-Host "HELIX Standards TUI exited. Last selected: $($lastSelected.Label) [$($lastSelected.Id)]"
} else {
    Write-Host 'HELIX Standards TUI exited with no selection.'
}
