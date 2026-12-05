# ron installer for Windows (Claude Code).
# One-line install from GitHub:
#   irm https://raw.githubusercontent.com/RazicoFF/ron/main/install.ps1 | iex
# Or from a local copy of the repo:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
#
# What it does:
#   1. Copies the skill to ~/.claude/skills/ron
#   2. Makes every Claude Code session start with it (import line in ~/.claude/CLAUDE.md)
#   3. Installs Graphify (uv + graphifyy; uv brings its own Python)
#   4. Connects the Context7 docs MCP server (user scope)
# Safe to run again: it updates the skill and skips what is already set up.

$ErrorActionPreference = 'Stop'
$Repo = if ($env:RON_REPO) { $env:RON_REPO } else { 'RazicoFF/ron' }

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "  ! $msg" -ForegroundColor Yellow }
function Update-SessionPath {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User') + ';' +
                (Join-Path $env:USERPROFILE '.local\bin')
}
function Test-Cmd($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

$claudeDir = Join-Path $env:USERPROFILE '.claude'
$target    = Join-Path $claudeDir 'skills\ron'

# --- 1. Get the skill files (local copy, or download from GitHub) ---
$source = $null
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'SKILL.md'))) {
    $source = $PSScriptRoot
} else {
    Write-Step "Downloading $Repo"
    $tmp = Join-Path $env:TEMP ("ron-" + [guid]::NewGuid())
    New-Item -ItemType Directory -Force $tmp | Out-Null
    $zip = Join-Path $tmp 'repo.zip'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest "https://github.com/$Repo/archive/refs/heads/main.zip" -OutFile $zip -UseBasicParsing
    Expand-Archive $zip -DestinationPath $tmp -Force
    $source = (Get-ChildItem $tmp -Directory | Select-Object -First 1).FullName
}

# Remove the old name of this skill (razicoff) if present
$old = Join-Path $claudeDir 'skills\razicoff'
if (Test-Path (Join-Path $old 'SKILL.md')) { Write-Step 'Removing old razicoff skill'; Remove-Item -Recurse -Force $old }

Write-Step "Installing skill to $target"
if (Test-Path $target) {
    # Keep the previous copy outside skills/ (a copy inside would load as a second skill)
    $backup = Join-Path $claudeDir 'ron-backup'
    if (Test-Path $backup) { Remove-Item -Recurse -Force $backup }
    Move-Item $target $backup
    Write-Step "Previous version saved to $backup"
}
New-Item -ItemType Directory -Force $target | Out-Null
Copy-Item (Join-Path $source 'SKILL.md') $target -Force
Copy-Item (Join-Path $source 'references') $target -Recurse -Force

# Cheap-model subagents (ron-scout = Haiku, ron-worker = Sonnet)
$agentsDir = Join-Path $claudeDir 'agents'
New-Item -ItemType Directory -Force $agentsDir | Out-Null
Copy-Item (Join-Path $source 'agents\ron-*.md') $agentsDir -Force
Write-Step "Installed subagents to $agentsDir (ron-scout, ron-worker)"

# --- 2. Auto-load in every session ---
Write-Step 'Enabling auto-load in ~/.claude/CLAUDE.md'
$claudeMd   = Join-Path $claudeDir 'CLAUDE.md'
$importLine = '@~/.claude/skills/ron/SKILL.md'
$block = @"

# Default work mode
Always work in rOn mode (rules below), from the first message of every session.
$importLine
"@
$utf8 = New-Object System.Text.UTF8Encoding($false)
$text = if (Test-Path $claudeMd) { [IO.File]::ReadAllText($claudeMd) } else { '' }
# drop the old razicoff block, if any
$text = [regex]::Replace($text, '(\r?\n)*# Default work mode\r?\nAlways work in razicoff mode[^\n]*\n@~/\.claude/skills/razicoff/SKILL\.md\r?\n?', '')
if (-not $text.Contains($importLine)) {
    $text = ($text.TrimEnd() + $block).TrimStart() + "`r`n"
}
[IO.File]::WriteAllText($claudeMd, $text, $utf8)

# --- 3. Graphify ---
Write-Step 'Graphify'
Update-SessionPath
if (Test-Cmd 'graphify') {
    Write-Host '  already installed'
} else {
    try {
        if (-not (Test-Cmd 'uv')) {
            Write-Host '  installing uv (Python tool manager, official installer)'
            powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://astral.sh/uv/install.ps1 | iex" | Out-Null
            Update-SessionPath
        }
        # Graphify supports Python 3.11-3.14; pin 3.13 so prebuilt wheels are used (no C++ compiler needed).
        if (Test-Cmd 'uv') {
            uv tool install --python 3.13 graphifyy
            if ($LASTEXITCODE -ne 0) { throw "uv tool install failed (exit $LASTEXITCODE)" }
            uv tool update-shell | Out-Null
        } elseif (Test-Cmd 'py') {
            py -3.13 -m pip install --user graphifyy
            if ($LASTEXITCODE -ne 0) { throw "pip install failed (exit $LASTEXITCODE)" }
        } else {
            throw 'uv could not be installed and no Python launcher (py) was found'
        }
        Update-SessionPath
        if (Test-Cmd 'graphify') { Write-Host '  installed' } else { Write-Warn 'installed, but open a new terminal so graphify is on PATH' }
    } catch {
        Write-Warn "Graphify not installed: $($_.Exception.Message)"
        Write-Warn 'Manual: install uv (https://docs.astral.sh/uv/), then run: uv tool install graphifyy'
    }
}

# --- 4. Context7 MCP ---
Write-Step 'Context7 docs (MCP)'
if (-not (Test-Cmd 'claude')) {
    Write-Warn 'Claude Code CLI not found. Install Claude Code, then re-run this script.'
} elseif (-not (Test-Cmd 'npx')) {
    Write-Warn 'Node.js not found (needed for Context7). Install Node.js LTS, then re-run this script.'
} else {
    $list = (& claude mcp list 2>$null | Out-String)
    if ($list -match 'context7') {
        Write-Host '  already connected'
    } else {
        & claude mcp add --scope user context7 '--' cmd /c npx -y '@upstash/context7-mcp'
    }
}

Write-Host ''
Write-Host 'rOn is ready. Open a NEW Claude Code session.' -ForegroundColor Green
