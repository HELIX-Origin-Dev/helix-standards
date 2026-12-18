<#
.SYNOPSIS
    HELIX Standards TUI — browse rules, skills, agent integrations, templates, and docs.

.DESCRIPTION
    Cross-platform (Windows, Linux, macOS) PowerShell TUI in the shared HELIX
    three-pane design: framed title bar, actions list beside a DETAILS &
    STATUS pane (file preview), CONSOLE tail below, framed hint bar.
    Runs on PowerShell 7+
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

# ── Shared three-pane frame primitives (tools\frame.ps1) ──
. (Join-Path $PSScriptRoot 'frame.ps1')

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

# App Manager three-pane pattern: draw frames once per view+size and
# diff-update contents on navigation; hide the cursor while active.
# No auto-maximize here (unlike App Manager): this tool runs in terminals
# the user has already sized, and forcing maximize locks their display
# config for no benefit — size-change handling below covers resizes.
try { [Console]::CursorVisible = $false } catch { }

$view = 'dashboard'
$activeCategory = $null
$searchOverride = $null
$dashboardCursor = 0
$listCursor = 0
$listFilter = ''
$frameDrawn = $false
$drawnView = ''
$drawnW = 0
$drawnH = 0
$prevLeft = @()
$prevRight = @()
$prevConsole = @()
$prevBottom = ''
$lastOutputLines = @()

try {
while ($true) {
    $size = Get-TuiSize
    if ($frameDrawn -and ($size.Width -ne $drawnW -or $size.Height -ne $drawnH)) {
        $size = Wait-TuiSizeStable
        $frameDrawn = $false
    }
    if ($size.Width -lt 60 -or $size.Height -lt 18) {
        Clear-Host
        Write-Host 'Terminal too small (minimum 60x18). Resize and press any key.'
        $null = [Console]::ReadKey($true)
        $frameDrawn = $false
        continue
    }

    $marginX = 1
    $contentX = $marginX
    $contentW = [Math]::Max(10, $size.Width - (2 * $marginX))
    $listWidth = [Math]::Max(28, [int]($contentW * 0.38))
    $detailWidth = $contentW - $listWidth - 1
    $layout = Get-PaneLayout $size.Height
    $paneHeight = $layout.UpperH
    $pageSize = [Math]::Max(1, $paneHeight - 2)
    $envText = "PS $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor) | READY"

    if ($view -eq 'dashboard') {
        $menuItems = @()
        foreach ($cat in $catalogAll.Categories) {
            $count = @($catalogAll.Items | Where-Object { $_.Category -eq $cat.Id }).Count
            $menuItems += [pscustomobject]@{ Id = $cat.Id; Label = "$($cat.Label) ($count)"; Category = $cat }
        }
        if ($dashboardCursor -ge $menuItems.Count) { $dashboardCursor = $menuItems.Count - 1 }
        if ($dashboardCursor -lt 0) { $dashboardCursor = 0 }
        $visible = @()
        $startIdx = [Math]::Min($dashboardCursor, [Math]::Max(0, $menuItems.Count - $pageSize))
        for ($i = $startIdx; $i -lt [Math]::Min($menuItems.Count, $startIdx + $pageSize); $i++) {
            $mark = if ($i -eq $dashboardCursor) { '> ' } else { '  ' }
            $visible += "$mark$($menuItems[$i].Label)"
        }
        $selected = $menuItems[$dashboardCursor]
        $detail = @(
            'HELIX Origin standards catalog',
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
        $viewKey = 'dashboard'
        $leftTitleV = 'ACTIONS'
        $bottomLeftV = '[Up/Dn] Navigate  [Enter] Open  [/] Search all  [Q] Quit'
        $bottomRightV = 'Dashboard'
    } else {
        $sourceItems = if ($searchOverride) { @($searchOverride) } else { @($catalogAll.Items | Where-Object { $_.Category -eq $activeCategory.Id }) }
        if ($listFilter) {
            $sourceItems = @($sourceItems | Where-Object { "$($_.Title) $($_.RelPath)" -like "*$listFilter*" })
        }
        if ($listCursor -ge $sourceItems.Count) { $listCursor = [Math]::Max(0, $sourceItems.Count - 1) }
        if ($listCursor -lt 0) { $listCursor = 0 }
        $startIdx = [Math]::Min($listCursor, [Math]::Max(0, $sourceItems.Count - $pageSize))
        $visible = @()
        for ($i = $startIdx; $i -lt [Math]::Min($sourceItems.Count, $startIdx + $pageSize); $i++) {
            $mark = if ($i -eq $listCursor) { '> ' } else { '  ' }
            $visible += "$mark$($sourceItems[$i].Title)"
        }
        if ($sourceItems.Count -eq 0) { $visible += '  (no items)' }
        $filterText = if ($listFilter) { "Filter: $listFilter" } else { "Items: $($sourceItems.Count)" }
        $detail = @($filterText, '')
        if ($sourceItems.Count -gt 0) {
            $current = $sourceItems[$listCursor]
            $detail += @($current.RelPath, '')
            $detail += @(Get-PreviewLines -RelPath $current.RelPath -Count ([Math]::Max(5, $paneHeight - 6)))
        } else {
            $detail += @('No items match.')
        }
        $viewKey = "list|$($activeCategory.Id)|$listFilter"
        $leftTitleV = $activeCategory.Label
        $bottomLeftV = '[Up/Dn] Navigate  [Enter] Open file  [/] Filter  [Esc] Back'
        $bottomRightV = $activeCategory.Label
    }

    $detailWrp = @(Wrap-TextLines -Lines $detail -Width ([Math]::Max(10, $detailWidth - 4)))
    $needsFull = (-not $frameDrawn) -or ($drawnView -ne $viewKey) -or ($size.Width -ne $drawnW) -or ($size.Height -ne $drawnH)
    if ($needsFull) {
        Clear-Host
        Write-TitleBar -Text "$appTitle - $view" -RightText $envText -Width $contentW -Glyphs $glyphs -Left $contentX
        Write-FrameBox -Title $leftTitleV -Lines $visible -Width $listWidth -Height $paneHeight -Left $contentX -Glyphs $glyphs -BorderColor ([ConsoleColor]::Cyan) -Inset 1 -Colorize
        Write-FrameBox -Title 'DETAILS & STATUS' -Lines $detailWrp -Width $detailWidth -Height $paneHeight -Left ($contentX + $listWidth + 1) -Glyphs $glyphs -BorderColor ([ConsoleColor]::Gray) -Inset 1 -Colorize
        Write-ConsolePane -Lines $lastOutputLines -Width $contentW -Top $layout.ConsoleTop -Height $layout.ConsoleH -Title 'CONSOLE' -Glyphs $glyphs -Inset 1 -Left $contentX -Colorize
        Write-BottomBar -LeftText $bottomLeftV -RightText $bottomRightV -Width $contentW -Height $size.Height -Glyphs $glyphs -Left $contentX
        $prevLeft = @(Get-DisplayedRows -Lines $visible -InnerH ([Math]::Max(0, $paneHeight - 2)) -Mode 'Start')
        $prevRight = @(Get-DisplayedRows -Lines $detailWrp -InnerH ([Math]::Max(0, $paneHeight - 2)) -Mode 'Start')
        $prevConsole = @(Get-DisplayedRows -Lines $lastOutputLines -InnerH ([Math]::Max(0, $layout.ConsoleH - 2)) -Mode 'End' -Placeholder '(no output yet — run an action)')
        $prevBottom = "$bottomLeftV|$bottomRightV"
        $frameDrawn = $true; $drawnView = $viewKey; $drawnW = $size.Width; $drawnH = $size.Height
    } else {
        $prevLeft = @(Update-BoxContent -Lines $visible -Width $listWidth -TopRow 3 -Height $paneHeight -Left $contentX -Mode 'Start' -PrevLines $prevLeft -Inset 1 -Colorize)
        $prevRight = @(Update-BoxContent -Lines $detailWrp -Width $detailWidth -TopRow 3 -Height $paneHeight -Left ($contentX + $listWidth + 1) -Mode 'Start' -PrevLines $prevRight -Inset 1 -Colorize)
        $prevConsole = @(Update-BoxContent -Lines $lastOutputLines -Width $contentW -TopRow $layout.ConsoleTop -Height $layout.ConsoleH -Left $contentX -Mode 'End' -Placeholder '(no output yet — run an action)' -PrevLines $prevConsole -Inset 1 -Colorize)
        if ("$bottomLeftV|$bottomRightV" -ne $prevBottom) {
            Update-BottomBarText -LeftText $bottomLeftV -RightText $bottomRightV -Width $contentW -Height $size.Height -Left $contentX
            $prevBottom = "$bottomLeftV|$bottomRightV"
        }
    }

    $key = [Console]::ReadKey($true)
    if ($view -eq 'dashboard') {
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
                    $frameDrawn = $false
                    $query = Read-TuiLine -Label 'Search all items:'
                    if ($query) {
                        $found = @($catalogAll.Items | Where-Object { "$($_.Title) $($_.RelPath) $($_.Category)" -like "*$query*" })
                        $lastOutputLines += "Search: $query - $($found.Count) item(s)"
                        if ($lastOutputLines.Count -gt 60) { $lastOutputLines = @($lastOutputLines[($lastOutputLines.Count - 60)..($lastOutputLines.Count - 1)]) }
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
            if ($sourceItems.Count -gt 0) {
                $openRel = $sourceItems[$listCursor].RelPath
                Open-StandardsItem -RelPath $openRel
                $lastOutputLines += "Opened: $openRel"
                if ($lastOutputLines.Count -gt 60) { $lastOutputLines = @($lastOutputLines[($lastOutputLines.Count - 60)..($lastOutputLines.Count - 1)]) }
            }
        }
        ([ConsoleKey]::Escape)     { $view = 'dashboard' }
        default {
            if ($key.KeyChar -eq '/') {
                $frameDrawn = $false
                $query = Read-TuiLine -Label 'Filter:'
                if ($null -ne $query) { $listFilter = $query; $listCursor = 0; $lastOutputLines += "Filter: $query" }
            }
        }
    }
}
} catch {
    $errText = ($_ | Out-String)
    $logPath = Join-Path $PSScriptRoot 'logs\helix-standards-tui.log'
    try { $null = New-Item -ItemType Directory -Path (Split-Path -Parent $logPath) -Force; $nl = [Environment]::NewLine; ('[' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ']' + $nl + $errText + $nl + '---' + $nl) | Out-File -LiteralPath $logPath -Append -Encoding utf8 } catch { }
    try { [Console]::CursorVisible = $true } catch { }
    Clear-Host
    Write-Host 'HELIX STANDARDS TUI — crashed. Error:' -ForegroundColor Red
    Write-Host $errText -ForegroundColor Yellow
    Write-Host "Full error logged to: $logPath" -ForegroundColor Gray
    Write-Host 'Press any key to exit...'
    try { $null = [Console]::ReadKey($true) } catch { }
    exit 1
} finally {
    try { [Console]::CursorVisible = $true } catch { }
}
