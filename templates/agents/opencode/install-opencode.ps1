[CmdletBinding()]
param(
  [string]$ConfigDir = $(if ($env:OPENCODE_CONFIG_DIR) { $env:OPENCODE_CONFIG_DIR } elseif ($env:XDG_CONFIG_HOME) { Join-Path $env:XDG_CONFIG_HOME 'opencode' } else { Join-Path $HOME '.config\opencode' }),
  [string]$StandardsPath = '',
  [string]$WorkspaceAgentsPath = '',
  [switch]$DryRun
)

# OpenCode installation support: wire the canonical HELIX rules
# into the global OpenCode config so every session loads them.
#   1. Copy the universal AGENTS.md template to the global config
#      dir (loads first, in every session regardless of cwd).
#   2. Ensure the global config's `instructions` array lists the
#      live rules file in this checkout, so the standards load
#      in every session regardless of where it starts.
#   3. When -WorkspaceAgentsPath is given, wire that AGENTS.md
#      into the workspace-local .opencode/opencode.jsonc (never
#      the global config), so workspace rules also load for
#      sessions rooted in sub-projects below the workspace.
# Existing config is backed up (.bak-<timestamp>) before edits.

$ErrorActionPreference = 'Stop'

$ScriptDir = $PSScriptRoot
$RepoRoot = (Resolve-Path (Join-Path $ScriptDir '..\..\..')).Path
if ($StandardsPath) {
  $RepoRoot = (Resolve-Path $StandardsPath).Path
}
$RulesPath = Join-Path $RepoRoot 'rules\helix-standards.md'
$TemplateAgents = Join-Path $RepoRoot 'templates\agents\AGENTS.md'
if (-not (Test-Path -LiteralPath $RulesPath)) {
  throw "helix-standards rules not found: $RulesPath"
}
if (-not (Test-Path -LiteralPath $TemplateAgents)) {
  throw "AGENTS.md template not found: $TemplateAgents"
}

function JsonString([string]$Value) {
  return ($Value | ConvertTo-Json -Compress)
}

function Backup-Once([string]$Path) {
  if (Test-Path -LiteralPath $Path) {
    $stamp = Get-Date -Format 'yyyyMMddHHmmss'
    $backup = "$Path.bak-$stamp"
    if ($DryRun) {
      Write-Host "[dry-run] backup $Path -> $backup"
    } else {
      Copy-Item -LiteralPath $Path -Destination $backup -Force
      Write-Host "[OK] backup $Path -> $backup"
    }
  }
}

Write-Host "ConfigDir:       $ConfigDir"
Write-Host "Standards rules: $RulesPath"
Write-Host "Workspace AGENTS: $(if ($WorkspaceAgentsPath) { $WorkspaceAgentsPath } else { '(not added)' })"

# 1. Global AGENTS.md (universal template).
$targetAgents = Join-Path $ConfigDir 'AGENTS.md'
$agentsSame = $false
if (Test-Path -LiteralPath $targetAgents) {
  $agentsSame = ((Get-FileHash -LiteralPath $targetAgents).Hash -eq (Get-FileHash -LiteralPath $TemplateAgents).Hash)
}
if ($agentsSame) {
  Write-Host '[OK] global AGENTS.md already matches the template'
} else {
  Backup-Once $targetAgents
  if ($DryRun) {
    Write-Host "[dry-run] copy $TemplateAgents -> $targetAgents"
  } else {
    New-Item -ItemType Directory -Path $ConfigDir -Force | Out-Null
    Copy-Item -LiteralPath $TemplateAgents -Destination $targetAgents -Force
    Write-Host "[OK] installed global AGENTS.md -> $targetAgents"
  }
}

function Ensure-InstructionPaths([string]$File, [string[]]$Paths) {
  if (-not (Test-Path -LiteralPath $File)) {
    $entries = ($Paths | ForEach-Object { '    ' + (JsonString $_) }) -join ",`n"
    $content = "{`n  `"$schema`": `"https://opencode.ai/config.json`",`n  `"instructions`": [`n$entries`n  ]`n}`n"
    if ($DryRun) {
      Write-Host "[dry-run] create $File with instructions"
    } else {
      New-Item -ItemType Directory -Path (Split-Path -Parent $File) -Force | Out-Null
      Set-Content -LiteralPath $File -Value $content -Encoding utf8
      Write-Host "[OK] created $File with instructions"
    }
    return
  }
  $text = Get-Content -LiteralPath $File -Raw
  $missing = @($Paths | Where-Object {
    $candidate = $_
    -not ($text.Contains($candidate) -or $text.Contains($candidate.Replace('\', '\\')))
  })
  if ($missing.Count -eq 0) {
    Write-Host "[OK] instructions already wired in $File"
    return
  }
  Backup-Once $File
  if ($DryRun) {
    Write-Host "[dry-run] add to instructions in ${File}: $($missing -join ', ')"
    return
  }
  $added = ($missing | ForEach-Object { '    ' + (JsonString $_) }) -join ",`n"
  if ($text -match '"instructions"\s*:\s*\[') {
    $text = [regex]::Replace($text, '("instructions"\s*:\s*\[)', "`$1`n$added,", 1)
  } else {
    $text = [regex]::Replace($text, '^\{', "{`n  `"instructions`": [`n$added`n  ],", 1)
  }
  Set-Content -LiteralPath $File -Value $text -Encoding utf8 -NoNewline
  Write-Host "[OK] instructions added to $File"
}

function Find-ConfigFile([string]$Dir) {
  foreach ($candidate in @('opencode.jsonc', 'opencode.json')) {
    $candidatePath = Join-Path $Dir $candidate
    if (Test-Path -LiteralPath $candidatePath) { return $candidatePath }
  }
  return $null
}

# 2. instructions wiring in the global config (rules only; the
#    workspace AGENTS.md belongs in local config, step 3).
$wantPaths = @($RulesPath)
$globalConfig = Find-ConfigFile $ConfigDir
if (-not $globalConfig) { $globalConfig = Join-Path $ConfigDir 'opencode.jsonc' }
Ensure-InstructionPaths $globalConfig $wantPaths

# 3. Workspace-local wiring: <workspace>/.opencode/opencode.jsonc
#    listing the workspace AGENTS.md, so it loads for sessions
#    rooted in sub-projects below the workspace too.
if ($WorkspaceAgentsPath) {
  $resolvedWorkspaceAgents = (Resolve-Path $WorkspaceAgentsPath).Path
  $workspaceRoot = Split-Path -Parent $resolvedWorkspaceAgents
  $localDir = Join-Path $workspaceRoot '.opencode'
  $localConfig = Find-ConfigFile $localDir
  if (-not $localConfig) { $localConfig = Join-Path $localDir 'opencode.jsonc' }
  Ensure-InstructionPaths $localConfig @($resolvedWorkspaceAgents)
}

Write-Host 'OpenCode reloads config live; use /reload only to force a full reload.'
