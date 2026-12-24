Set-StrictMode -Version Latest

# App.psm1 — item-driven HELIX TUI runner.
#
# The consumer supplies ENTRIES, the TUI owns the loop:
#   $items = @(
#       @{ Id = 'alpha'; Label = 'Alpha action'
#          Detail = @('Alpha detail line 1', 'Alpha detail line 2')
#          Action = { param($item) Add-TuiConsoleLine 'Alpha ran.' } }
#       @{ Label = 'Plain second item'; Detail = 'Single-line detail' }
#   )
#   Invoke-HelixTui -Items $items
# Entries may also be loaded into config (Set-HelixTuiConfig -Items
# $items, or Import-HelixTuiConfig from JSON) and Invoke-HelixTui
# called with no arguments. Selection, pane rendering, key handling,
# and action invocation all live here; your scriptblock only does
# the work and can log via Add-TuiConsoleLine.

function ConvertTo-HelixTuiItem {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        $Item
    )

    $id = $null; $label = $null; $detail = @(); $action = $null

    if ($Item -is [string]) {
        $label = $Item
    } elseif ($Item -is [hashtable]) {
        if ($Item.ContainsKey('Id')) { $id = [string]$Item['Id'] }
        if ($Item.ContainsKey('Label')) { $label = [string]$Item['Label'] }
        if ($Item.ContainsKey('Detail')) { $detail = @($Item['Detail']) }
        if ($Item.ContainsKey('Action')) { $action = $Item['Action'] }
    } else {
        if ($Item.PSObject.Properties['Id']) { $id = [string]$Item.Id }
        if ($Item.PSObject.Properties['Label']) { $label = [string]$Item.Label }
        if ($Item.PSObject.Properties['Detail']) { $detail = @($Item.Detail) }
        if ($Item.PSObject.Properties['Action']) { $action = $Item.Action }
    }

    if ([string]::IsNullOrWhiteSpace($label)) { throw 'HelixTui item requires a non-empty Label.' }
    if ([string]::IsNullOrWhiteSpace($id)) { $id = $label }

    $detailLines = @()
    foreach ($line in $detail) {
        if ($null -eq $line) { continue }
        $detailLines += (@([string]$line -split "`r`n|`n"))
    }

    return [pscustomobject]@{
        Id          = $id
        Label       = $label
        DetailLines = @($detailLines)
        Action      = $action
    }
}

function Invoke-HelixTui {
    [CmdletBinding()]
    param(
        [object[]]$Items,
        [string]$Title,
        [string]$LeftTitle,
        [string]$BottomLeft,
        [string]$BottomRight
    )

    $cfg = Get-HelixTuiConfig

    $rawItems = $null
    if ($PSBoundParameters.ContainsKey('Items') -and $Items -and $Items.Count -gt 0) {
        $rawItems = $Items
    } elseif ($cfg.Items -and @($cfg.Items).Count -gt 0) {
        $rawItems = @($cfg.Items)
    }
    if ($null -eq $rawItems -or @($rawItems).Count -eq 0) {
        throw 'Invoke-HelixTui: no items. Pass -Items or load entries with Set-HelixTuiConfig -Items / Import-HelixTuiConfig.'
    }
    $items = @($rawItems | ForEach-Object { ConvertTo-HelixTuiItem -Item $_ })

    if (-not $PSBoundParameters.ContainsKey('Title')) { $Title = [string]$cfg.AppTitle }
    if (-not $PSBoundParameters.ContainsKey('LeftTitle')) { $LeftTitle = [string]$cfg.LeftTitle }
    if (-not $PSBoundParameters.ContainsKey('BottomLeft')) { $BottomLeft = [string]$cfg.BottomLeft }
    if (-not $PSBoundParameters.ContainsKey('BottomRight')) { $BottomRight = [string]$cfg.BottomRight }

    if (-not [Environment]::UserInteractive -or [Console]::IsOutputRedirected) {
        Write-Warning 'Invoke-HelixTui: interactive console required.'
        return $null
    }

    $selected = 0
    try {
    while ($true) {
        $leftLines = @(for ($i = 0; $i -lt $items.Count; $i++) {
            if ($i -eq $selected) { "> $($items[$i].Label)" } else { "  $($items[$i].Label)" }
        })
        $detailLines = @($items[$selected].DetailLines)
        if ($detailLines.Count -eq 0) { $detailLines = @('(no detail configured for this item)') }

        # Stable draw key while navigating: changing it would force a
        # full Clear-Host redraw. Selection/detail changes are handled
        # by the engine's content-diff path.
        $null = Draw-ThreePane -Key 'helix-tui' -Title $Title `
            -RightText (Get-TuiRightText) -LeftTitle $LeftTitle -LeftLines $leftLines `
            -DetailLines $detailLines -BottomLeft $BottomLeft -BottomRight $BottomRight

        $key = Read-TuiKey
        if ($key.Key -eq [ConsoleKey]::UpArrow -or $key.Key -eq [ConsoleKey]::Home) {
            if ($key.Key -eq [ConsoleKey]::Home) { $selected = 0 }
            elseif ($selected -gt 0) { $selected-- }
        } elseif ($key.Key -eq [ConsoleKey]::DownArrow -or $key.Key -eq [ConsoleKey]::End) {
            if ($key.Key -eq [ConsoleKey]::End) { $selected = $items.Count - 1 }
            elseif ($selected -lt ($items.Count - 1)) { $selected++ }
        } elseif ($key.Key -eq [ConsoleKey]::Enter) {
            $item = $items[$selected]
            if ($item.Action -is [scriptblock]) {
                $result = & $item.Action $item
                foreach ($line in @($result)) {
                    if ($line -is [string] -and -not [string]::IsNullOrWhiteSpace($line)) {
                        Add-TuiConsoleLine $line
                    }
                }
                Reset-TuiFrame
            } else {
                Add-TuiConsoleLine "Selected $($item.Label) (no action configured)"
            }
        } elseif ($key.Key -eq [ConsoleKey]::Q -or $key.Key -eq [ConsoleKey]::Escape) {
            break
        }
    }
    } finally {
        Set-TuiCursorVisible $true
    }
    return $items[$selected]
}

Export-ModuleMember -Function @(
    'ConvertTo-HelixTuiItem', 'Invoke-HelixTui'
)
