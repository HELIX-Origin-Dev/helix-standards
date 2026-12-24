# ── 2. Canonical Glyph Standard (HELIX TUI engine) ────────────────────
Write-Host '[2] Canonical Glyph Standard (HELIX TUI)' -ForegroundColor Yellow

$g = Get-TuiGlyphs
$need = @('TL', 'TR', 'BL', 'BR', 'H', 'V', 'ML', 'MR', 'BTop', 'BBottom', 'BLeft', 'BRight', 'TLq', 'TRq', 'BLq', 'BRq', 'BarFull', 'BarEmpty', 'Ptr', 'Dot', 'Check')
foreach ($k in $need) {
    $prop = $g.PSObject.Properties[$k]
    Assert-Test -Name "Glyph field present: $k" -Condition ($null -ne $prop -and ([string]$prop.Value).Length -gt 0)
}
$allStrings = $true
foreach ($k in $need) {
    $prop = $g.PSObject.Properties[$k]
    if ($null -eq $prop -or $prop.Value -isnot [string]) { $allStrings = $false }
}
Assert-Test -Name 'All glyph values are strings (repeat-safe)' -Condition $allStrings
Assert-Test -Name 'Frame keys TL/H/V set' -Condition (($g.TL.Length -ge 1) -and ($g.H.Length -ge 1) -and ($g.V.Length -ge 1))
