# Installs the task-handoff skill for Claude Code on Windows.
# Run from the repository folder:  powershell -ExecutionPolicy Bypass -File install\install.ps1 [-Lang en|ru] [-NoHooks]
# Safe to run more than once.
param(
    [ValidateSet('en','ru')]
    [string]$Lang = 'en',
    [switch]$NoHooks
)
$ErrorActionPreference = 'Stop'

$RepoDir      = Split-Path -Parent $PSScriptRoot
$ClaudeDir    = Join-Path $env:USERPROFILE '.claude'
$SkillSrc     = Join-Path $RepoDir 'skills\task-handoff\SKILL.md'
$SkillDst     = Join-Path $ClaudeDir 'skills\task-handoff'
$ClaudeMd     = Join-Path $ClaudeDir 'CLAUDE.md'
$Settings     = Join-Path $ClaudeDir 'settings.json'
$HooksExample = Join-Path $RepoDir 'examples\settings.hooks.json'
$Utf8NoBom    = New-Object System.Text.UTF8Encoding $false

function Say($msg)  { Write-Host "==> $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "!!  $msg" -ForegroundColor Yellow }

if (-not (Test-Path $SkillSrc)) { throw "SKILL.md not found: $SkillSrc" }

# 1. Skill
New-Item -ItemType Directory -Force -Path $SkillDst | Out-Null
Copy-Item $SkillSrc (Join-Path $SkillDst 'SKILL.md') -Force
Say "Skill installed: $SkillDst\SKILL.md"

# 2. CLAUDE.md rule (appended, never overwritten)
$ruleName = if ($Lang -eq 'ru') { 'CLAUDE.ru.md' } else { 'CLAUDE.md' }
$rule = [System.IO.File]::ReadAllText((Join-Path $RepoDir "examples\$ruleName"), $Utf8NoBom)
if ((Test-Path $ClaudeMd) -and (Select-String -Path $ClaudeMd -Pattern '^## Handoff' -Quiet)) {
    Say "CLAUDE.md already has a Handoff section, skipped (to change the language, edit or remove that section and run again)"
} else {
    $prefix = ''
    if ((Test-Path $ClaudeMd) -and ((Get-Item $ClaudeMd).Length -gt 0)) { $prefix = "`r`n" }
    [System.IO.File]::AppendAllText($ClaudeMd, $prefix + $rule, $Utf8NoBom)
    Say "Handoff rule ($Lang) appended to $ClaudeMd"
}

# 3. Hooks in settings.json
if (-not $NoHooks) {
    $hooksJson = [System.IO.File]::ReadAllText($HooksExample, $Utf8NoBom)
    if (-not (Test-Path $Settings)) {
        [System.IO.File]::WriteAllText($Settings, $hooksJson, $Utf8NoBom)
        Say "Created $Settings with handoff hooks"
    } else {
        $raw = [System.IO.File]::ReadAllText($Settings, $Utf8NoBom)
        if ($raw -match 'task-handoff|handoff file') {
            Say "Hooks already present in $Settings, skipped"
        } else {
            $current = $raw | ConvertFrom-Json
            if ($current.PSObject.Properties.Name -contains 'hooks') {
                Warn "$Settings already has a 'hooks' block. Add the handoff hooks by hand, see examples\settings.hooks.json"
            } else {
                $backup = "$Settings.bak.$(Get-Date -Format yyyyMMddHHmmss)"
                Copy-Item $Settings $backup
                $hooks = ($hooksJson | ConvertFrom-Json).hooks
                $current | Add-Member -NotePropertyName 'hooks' -NotePropertyValue $hooks
                $out = $current | ConvertTo-Json -Depth 32
                [System.IO.File]::WriteAllText($Settings, $out, $Utf8NoBom)
                Say "Hooks added to $Settings (backup: $backup)"
            }
        }
    }
}

Say "Done. Restart Claude Code, then check with /skills, /memory and /hooks."
