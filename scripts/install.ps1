[CmdletBinding()]
param(
  [string]$ConfigDir = $(if ($env:ANTIGRAVITY_CONFIG_DIR) { $env:ANTIGRAVITY_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.gemini\config' }),
  [string]$PluginsDir = $(if ($env:ANTIGRAVITY_PLUGINS_DIR) { $env:ANTIGRAVITY_PLUGINS_DIR } else { Join-Path $ConfigDir 'plugins' }),
  [string]$PluginName = $(if ($env:HELIX_STANDARDS_PLUGIN_NAME) { $env:HELIX_STANDARDS_PLUGIN_NAME } else { 'helix-standards' }),
  [string]$TargetDir = $(if ($env:HELIX_STANDARDS_TARGET_DIR) { $env:HELIX_STANDARDS_TARGET_DIR } else { Join-Path $PluginsDir $PluginName }),
  [switch]$Link,
  [switch]$CleanLegacy,
  [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$ParentDir = Split-Path -Parent $TargetDir

if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot 'plugin.json'))) {
  throw "plugin.json not found in repository root: $RepoRoot"
}

if (-not (Test-Path -LiteralPath $ParentDir)) {
  if ($DryRun) {
    Write-Host "[dry-run] create directory $ParentDir"
  } else {
    New-Item -ItemType Directory -Path $ParentDir -Force | Out-Null
  }
}

$ResolvedRepo = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
$ResolvedTarget = [System.IO.Path]::GetFullPath($TargetDir).TrimEnd('\', '/')
if ($ResolvedRepo -ieq $ResolvedTarget) {
  Write-Host "Plugin is already checked out directly at $TargetDir."
  exit 0
}

function Remove-ExistingTarget {
  param([string]$PathToRemove)
  if (-not (Test-Path -LiteralPath $PathToRemove)) { return }
  if ($DryRun) {
    Write-Host "[dry-run] remove existing target $PathToRemove"
    return
  }
  $item = Get-Item -LiteralPath $PathToRemove -Force
  if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    if ($item.PSIsContainer) {
      [System.IO.Directory]::Delete($PathToRemove, $false)
    } else {
      [System.IO.File]::Delete($PathToRemove)
    }
  } else {
    Remove-Item -LiteralPath $PathToRemove -Recurse -Force
  }
}

Remove-ExistingTarget -PathToRemove $TargetDir

if ($Link) {
  if ($DryRun) {
    Write-Host "[dry-run] link $TargetDir -> $RepoRoot (junction)"
  } else {
    New-Item -ItemType Junction -Path $TargetDir -Target $RepoRoot | Out-Null
    Write-Host "[OK] Linked $TargetDir -> $RepoRoot (junction)"
  }
} else {
  if ($DryRun) {
    Write-Host "[dry-run] copy plugin files and assets/rules/skills into $TargetDir"
  } else {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    foreach ($file in @('plugin.json', 'README.md', 'LICENSE')) {
      $src = Join-Path $RepoRoot $file
      if (Test-Path -LiteralPath $src) {
        Copy-Item -LiteralPath $src -Destination (Join-Path $TargetDir $file) -Force
      }
    }
    foreach ($dir in @('assets', 'rules', 'skills')) {
      $src = Join-Path $RepoRoot $dir
      if (Test-Path -LiteralPath $src) {
        Copy-Item -LiteralPath $src -Destination (Join-Path $TargetDir $dir) -Recurse -Force
      }
    }
    Write-Host "[OK] Installed HELIX Standards into $TargetDir"
  }
}

if ($CleanLegacy) {
  $legacyDir = Join-Path $PluginsDir 'migrated-settings'
  if (Test-Path -LiteralPath $legacyDir) {
    Remove-ExistingTarget -PathToRemove $legacyDir
    if (-not $DryRun) {
      Write-Host "[OK] Removed legacy plugin directory: $legacyDir"
    }
  }
}
