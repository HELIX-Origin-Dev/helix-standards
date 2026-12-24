<#
    Shared harness for the HELIX Standards TUI test suites.
    Dot-sourced by Run-Tests.ps1: Assert-Test counters + repo root.
    Suites (*.Tests.ps1) must not redeclare these.
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$passed = 0
$failed = 0
$shellExe = if ($PSVersionTable.PSEdition -eq 'Core') { (Get-Process -Id $PID).Path } else { Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe' }

function Assert-Test {
    param(
        [string]$Name,
        [bool]$Condition,
        [string]$Detail = ''
    )
    if ($Condition) {
        $script:passed++
        Write-Host "  [PASS] $Name" -ForegroundColor Green
    } else {
        $script:failed++
        Write-Host "  [FAIL] $Name" -ForegroundColor Red
        if ($Detail) {
            Write-Host "         $Detail" -ForegroundColor DarkRed
        }
    }
}

# Pre-load the vendored HELIX TUI engine (pure helpers) for suites that need them.
try { Import-Module (Join-Path (Join-Path $repoRoot 'tools\HelixTui') 'HelixTui.psd1') -Force -DisableNameChecking } catch { }
