<#
.SYNOPSIS
    HELIX Standards TUI — browse rules, skills, agent integrations, templates, and docs.

.DESCRIPTION
    Cross-platform (Windows, Linux, macOS) PowerShell TUI in the shared HELIX
    two-pane design: cyan title bar, sky list panel beside a DETAILS & STATUS
    panel, blue cursor band, segmented hint footer. Runs on PowerShell 7+
    (all platforms) and Windows PowerShell 5.1. No Windows-only APIs are used;
    opening files delegates to the OS default handler (open / xdg-open).

.PARAMETER List
    Print the standards catalog grouped by category and exit.

.PARAMETER Category
    With -List, only list items in this category id (rules, skills, agents, templates, docs).

.PARAMETER Search
    With -List, only list items whose title, path, or category contains this text.

.PARAMETER Json
    With -List or -Version, emit structured JSON output.

.PARAMETER Version
    Print the helix-standards version (from plugin.json) and exit.

.EXAMPLE
    .\Start-HelixStandardsTui.ps1
    Launches the interactive TUI.

.EXAMPLE
    pwsh -File tools/Start-HelixStandardsTui.ps1 -List -Json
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

function Get-TuiGlyphs {
    $cp = 0
    try { $cp = [Console]::OutputEncoding.CodePage } catch { }
    if ($cp -eq 65001) {
        return @{
            TL = [char]0x256D; TR = [char]0x256E; BL = [char]0x2570; BR = [char]0x256F
            H  = [char]0x2500; V  = [char]0x2502
        }
    }
    if ($cp -in @(437, 850, 852, 855, 866, 1252)) {
        return @{
            TL = [char]0x2554; TR = [char]0x2557; BL = [char]0x255A; BR = [char]0x255D
            H  = [char]0x2550; V  = [char]0x2551
        }
    }
    return @{ TL = '+'; TR = '+'; BL = '+'; BR = '+'; H = '-'; V = '|' }
}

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

# ── Interactive TUI (cross-platform console only) ───────────────────────────

function Test-IsWindowsHost {
    if ($PSVersionTable.PSEdition -eq 'Core') { return [bool]$IsWindows }
    return $true
}

function Test-IsMacHost {
    if ($PSVersionTable.PSEdition -eq 'Core') { return [bool]$IsMacOS }
    return $false
}

function Open-StandardsItem {
    param([string]$RelPath)
    $fullPath = Join-Path $repoRoot ($RelPath -replace '/', '\')
    if (-not (Test-Path -LiteralPath $fullPath)) { return }
    if (Test-IsWindowsHost) {
        Start-Process -FilePath $fullPath
    } elseif (Test-IsMacHost) {
        & open $fullPath
    } elseif (Get-Command 'xdg-open' -ErrorAction SilentlyContinue) {
        & xdg-open $fullPath
    }
}

function Get-TuiSize {
    $w = 100; $h = 30
    try {
        if ([Console]::WindowWidth -gt 0) { $w = [Console]::WindowWidth }
        if ([Console]::WindowHeight -gt 0) { $h = [Console]::WindowHeight }
    } catch { }
    return [pscustomobject]@{ Width = $w; Height = $h }
}

function Truncate-Line {
    param([string]$Text, [int]$Max)
    if ($Max -lt 1) { return '' }
    if ($Text.Length -le $Max) { return $Text }
    if ($Max -le 3) { return $Text.Substring(0, $Max) }
    return $Text.Substring(0, $Max - 3) + '...'
}

function Read-TuiLine {
    param([string]$Label)
    Write-Host "  $Label" -NoNewline -ForegroundColor Cyan
    $buffer = New-Object System.Text.StringBuilder
    while ($true) {
        $key = [Console]::ReadKey($true)
        if ($key.Key -eq [ConsoleKey]::Enter) { Write-Host ''; return $buffer.ToString() }
        if ($key.Key -eq [ConsoleKey]::Escape) { Write-Host ''; return $null }
        if ($key.Key -eq [ConsoleKey]::Backspace) {
            if ($buffer.Length -gt 0) {
                [void]$buffer.Remove($buffer.Length - 1, 1)
                Write-Host "`b `b" -NoNewline
            }
            continue
        }
        if (-not [char]::IsControl($key.KeyChar)) {
            [void]$buffer.Append($key.KeyChar)
            Write-Host $key.KeyChar -NoNewline
        }
    }
}

function Write-FrameBox {
    param(
        [string]$Title,
        [string[]]$Lines,
        [int]$Width,
        [int]$Height,
        [int]$Left,
        [hashtable]$Glyphs,
        [ConsoleColor]$BorderColor
    )
    $innerW = [Math]::Max(1, $Width - 2)
    $top = "$($Glyphs.TL)" + ($Glyphs.H * $innerW) + "$($Glyphs.TR)"
    $bottom = "$($Glyphs.BL)" + ($Glyphs.H * $innerW) + "$($Glyphs.BR)"
    $cursorLine = [Math]::Min($Lines.Count, [Math]::Max(0, $Height - 2))
    [Console]::SetCursorPosition($Left, 2)
    Write-Host $top -ForegroundColor $BorderColor
    for ($r = 0; $r -lt $cursorLine; $r++) {
        [Console]::SetCursorPosition($Left, 3 + $r)
        $content = Truncate-Line -Text $Lines[$r] -Max $innerW
        $pad = ' ' * ($innerW - $content.Length)
        Write-Host "$($Glyphs.V)" -ForegroundColor $BorderColor -NoNewline
        Write-Host $content -NoNewline
        Write-Host $pad -NoNewline
        Write-Host "$($Glyphs.V)" -ForegroundColor $BorderColor
    }
    for ($r = $cursorLine; $r -lt $Height - 2; $r++) {
        [Console]::SetCursorPosition($Left, 3 + $r)
        Write-Host "$($Glyphs.V)" -ForegroundColor $BorderColor -NoNewline
        Write-Host (' ' * $innerW) -NoNewline
        Write-Host "$($Glyphs.V)" -ForegroundColor $BorderColor
    }
    [Console]::SetCursorPosition($Left, 2 + $Height - 1)
    Write-Host $bottom -ForegroundColor $BorderColor
    if ($Title) {
        [Console]::SetCursorPosition($Left + 2, 2)
        Write-Host " $Title " -ForegroundColor $BorderColor -NoNewline
    }
}

function Get-PreviewLines {
    param([string]$RelPath, [int]$Count)
    $fullPath = Join-Path $repoRoot ($RelPath -replace '/', '\')
    if (-not (Test-Path -LiteralPath $fullPath)) { return @('(missing file)') }
    $read = Get-Content -LiteralPath $fullPath -TotalCount $Count
    return @($read)
}

$catalogAll = Get-StandardsCatalog
$glyphs = Get-TuiGlyphs
$appTitle = "HELIX STANDARDS TUI v$appVersion"

if ([Console]::IsInputRedirected) {
    Write-Host 'Interactive TUI requires a real console. Use -List for headless output.'
    exit 2
}

$view = 'dashboard'
$activeCategory = $null
$searchOverride = $null
$dashboardCursor = 0
$listCursor = 0
$listFilter = ''

while ($true) {
    $size = Get-TuiSize
    if ($size.Width -lt 60 -or $size.Height -lt 18) {
        Clear-Host
        Write-Host 'Terminal too small (minimum 60x18). Resize and press any key.'
        $null = [Console]::ReadKey($true)
        continue
    }

    $listWidth = [Math]::Max(28, [int]($size.Width * 0.38))
    $detailWidth = $size.Width - $listWidth - 2
    $paneHeight = $size.Height - 6

    # Title bar
    Clear-Host
    $envText = "PS $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor) | READY"
    $leftTitle = Truncate-Line -Text "$appTitle - $view" -Max ([Math]::Max(10, $size.Width - $envText.Length - 6))
    [Console]::SetCursorPosition(0, 0)
    $barInner = $size.Width - 2
    $barText = $leftTitle + (' ' * [Math]::Max(0, $barInner - $leftTitle.Length - $envText.Length)) + $envText
    Write-Host "$($glyphs.TL)" -ForegroundColor Cyan -NoNewline
    Write-Host $barText -ForegroundColor Cyan -NoNewline
    Write-Host "$($glyphs.TR)" -ForegroundColor Cyan

    if ($view -eq 'dashboard') {
        $menuItems = @()
        foreach ($cat in $catalogAll.Categories) {
            $count = @($catalogAll.Items | Where-Object { $_.Category -eq $cat.Id }).Count
            $menuItems += [pscustomobject]@{ Id = $cat.Id; Label = "$($cat.Label) ($count)"; Category = $cat }
        }
        if ($dashboardCursor -ge $menuItems.Count) { $dashboardCursor = $menuItems.Count - 1 }
        if ($dashboardCursor -lt 0) { $dashboardCursor = 0 }
        $visible = @()
        $pageSize = [Math]::Max(1, $paneHeight - 2)
        $startIdx = [Math]::Min($dashboardCursor, [Math]::Max(0, $menuItems.Count - $pageSize))
        for ($i = $startIdx; $i -lt [Math]::Min($menuItems.Count, $startIdx + $pageSize); $i++) {
            $mark = if ($i -eq $dashboardCursor) { '> ' } else { '  ' }
            $visible += "$mark$($menuItems[$i].Label)"
        }
        $selected = $menuItems[$dashboardCursor]
        $detail = @(
            "HELIX Origin standards catalog",
            '',
            "Items: $($catalogAll.Items.Count) across $($catalogAll.Categories.Count) categories",
            "Version: $appVersion (plugin.json)",
            '',
            "Selected: $($selected.Label)",
            '',
            'Enter opens the category. In a list:',
            '  Enter  open file with the OS default app',
            '  /      filter items by title/path',
            '  Esc    back to Dashboard',
            '',
            'Agent Integrations lists the distribution',
            'templates for major coding agents.'
        )
        Write-FrameBox -Title 'ACTIONS' -Lines $visible -Width $listWidth -Height $paneHeight -Left 0 -Glyphs $glyphs -BorderColor ([ConsoleColor]::Cyan)
        Write-FrameBox -Title 'DETAILS & STATUS' -Lines $detail -Width $detailWidth -Height $paneHeight -Left ($listWidth + 1) -Glyphs $glyphs -BorderColor ([ConsoleColor]::Gray)
        [Console]::SetCursorPosition(0, $size.Height - 2)
        Write-Host "[Up/Dn] Navigate  [Enter] Open  [/] Search all  [Q] Quit" -ForegroundColor Gray

        $key = [Console]::ReadKey($true)
        switch ($key.Key) {
            ([ConsoleKey]::UpArrow)   { $dashboardCursor = [Math]::Max(0, $dashboardCursor - 1) }
            ([ConsoleKey]::DownArrow) { $dashboardCursor = [Math]::Min($menuItems.Count - 1, $dashboardCursor + 1) }
            ([ConsoleKey]::PageUp)     { $dashboardCursor = [Math]::Max(0, $dashboardCursor - $pageSize) }
            ([ConsoleKey]::PageDown)   { $dashboardCursor = [Math]::Min($menuItems.Count - 1, $dashboardCursor + $pageSize) }
            ([ConsoleKey]::LeftArrow)  { $dashboardCursor = [Math]::Max(0, $dashboardCursor - $pageSize) }
            ([ConsoleKey]::RightArrow) { $dashboardCursor = [Math]::Min($menuItems.Count - 1, $dashboardCursor + $pageSize) }
            ([ConsoleKey]::Home)       { $dashboardCursor = 0 }
            ([ConsoleKey]::End)        { $dashboardCursor = $menuItems.Count - 1 }
            ([ConsoleKey]::Enter)      { $activeCategory = $menuItems[$dashboardCursor].Category; $searchOverride = $null; $listFilter = ''; $listCursor = 0; $view = 'list' }
            ([ConsoleKey]::Escape)     { Clear-Host; return }
            default {
                if ($key.KeyChar -eq 'q' -or $key.KeyChar -eq 'Q') { Clear-Host; return }
                if ($key.KeyChar -eq '/') {
                    $query = Read-TuiLine -Label 'Search all items:'
                    if ($query) {
                        $found = @($catalogAll.Items | Where-Object { "$($_.Title) $($_.RelPath) $($_.Category)" -like "*$query*" })
                        if ($found.Count -gt 0) {
                            $activeCategory = [pscustomobject]@{ Id = 'search'; Label = "Search: $query" }
                            $searchOverride = $found
                            $listFilter = ''
                            $listCursor = 0
                            $view = 'list'
                        }
                    }
                }
            }
        }
        continue
    }

    # List view
    $sourceItems = if ($searchOverride) { @($searchOverride) } else { @($catalogAll.Items | Where-Object { $_.Category -eq $activeCategory.Id }) }
    if ($listFilter) {
        $sourceItems = @($sourceItems | Where-Object { "$($_.Title) $($_.RelPath)" -like "*$listFilter*" })
    }
    if ($listCursor -ge $sourceItems.Count) { $listCursor = [Math]::Max(0, $sourceItems.Count - 1) }
    if ($listCursor -lt 0) { $listCursor = 0 }
    $pageSize = [Math]::Max(1, $paneHeight - 2)
    $startIdx = [Math]::Min($listCursor, [Math]::Max(0, $sourceItems.Count - $pageSize))
    $visible = @()
    for ($i = $startIdx; $i -lt [Math]::Min($sourceItems.Count, $startIdx + $pageSize); $i++) {
        $mark = if ($i -eq $listCursor) { '> ' } else { '  ' }
        $visible += "$mark$($sourceItems[$i].Title)"
    }
    if ($sourceItems.Count -eq 0) { $visible += '  (no items)' }

    $detail = @()
    if ($sourceItems.Count -gt 0) {
        $current = $sourceItems[$listCursor]
        $detail += @($current.RelPath, '')
        $detail += @(Get-PreviewLines -RelPath $current.RelPath -Count ([Math]::Max(5, $paneHeight - 6)))
    } else {
        $detail += @('No items match.')
    }
    $filterText = if ($listFilter) { "Filter: $listFilter" } else { "Items: $($sourceItems.Count)" }

    Write-FrameBox -Title $activeCategory.Label -Lines $visible -Width $listWidth -Height $paneHeight -Left 0 -Glyphs $glyphs -BorderColor ([ConsoleColor]::Cyan)
    Write-FrameBox -Title "DETAILS & STATUS - $filterText" -Lines $detail -Width $detailWidth -Height $paneHeight -Left ($listWidth + 1) -Glyphs $glyphs -BorderColor ([ConsoleColor]::Gray)
    [Console]::SetCursorPosition(0, $size.Height - 2)
    Write-Host "[Up/Dn] Navigate  [Enter] Open file  [/] Filter  [Esc] Back" -ForegroundColor Gray

    $key = [Console]::ReadKey($true)
    switch ($key.Key) {
        ([ConsoleKey]::UpArrow)   { $listCursor = [Math]::Max(0, $listCursor - 1) }
        ([ConsoleKey]::DownArrow) { $listCursor = [Math]::Min([Math]::Max(0, $sourceItems.Count - 1), $listCursor + 1) }
        ([ConsoleKey]::PageUp)     { $listCursor = [Math]::Max(0, $listCursor - $pageSize) }
        ([ConsoleKey]::PageDown)   { $listCursor = [Math]::Min([Math]::Max(0, $sourceItems.Count - 1), $listCursor + $pageSize) }
        ([ConsoleKey]::LeftArrow)  { $listCursor = [Math]::Max(0, $listCursor - $pageSize) }
        ([ConsoleKey]::RightArrow) { $listCursor = [Math]::Min([Math]::Max(0, $sourceItems.Count - 1), $listCursor + $pageSize) }
        ([ConsoleKey]::Home)       { $listCursor = 0 }
        ([ConsoleKey]::End)        { $listCursor = [Math]::Max(0, $sourceItems.Count - 1) }
        ([ConsoleKey]::Enter)      {
            if ($sourceItems.Count -gt 0) { Open-StandardsItem -RelPath $sourceItems[$listCursor].RelPath }
        }
        ([ConsoleKey]::Escape)     { $view = 'dashboard' }
        default {
            if ($key.KeyChar -eq '/') {
                $query = Read-TuiLine -Label 'Filter:'
                if ($null -ne $query) { $listFilter = $query; $listCursor = 0 }
            }
        }
    }
}
