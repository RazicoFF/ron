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
#   4. Connects the Context7 docs MCP server (user scope, remote HTTP, OAuth sign-in)
#      With $env:CONTEXT7_API_KEY set, uses that key instead of OAuth.
#   5. Installs CodeBurn (token cost report) if npm is present
#   6. Checks every part and prints a summary
# Safe to run again: it updates the skill and skips what is already set up.

$ErrorActionPreference = 'Stop'
$Repo = if ($env:RON_REPO) { $env:RON_REPO } else { 'RazicoFF/ron' }

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Warn($msg) { Write-Host "  ! $msg" -ForegroundColor Yellow }
# Add newly installed PATH entries; keep the session's own entries (e.g. a portable claude)
function Update-SessionPath {
    $parts = ($env:Path + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
              [Environment]::GetEnvironmentVariable('Path', 'User') + ';' +
              (Join-Path $env:USERPROFILE '.local\bin')) -split ';' | Where-Object { $_ }
    $env:Path = ($parts | Select-Object -Unique) -join ';'
}
function Test-Cmd($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }
# Run a native command, return its output as text; stderr never stops the script (PowerShell 5.1)
function Invoke-Native {
    $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { $exe, $rest = $args; (& $exe @rest 2>&1 | Out-String) } finally { $ErrorActionPreference = $old }
}

$claudeDir = Join-Path $env:USERPROFILE '.claude'
$target    = Join-Path $claudeDir 'skills\ron'

# --- 1. Get the skill files (local copy, or download from GitHub) ---
$source = $null
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'SKILL.md')) -and (Test-Path (Join-Path $PSScriptRoot 'agents\ron-scout.md'))) {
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
            # pip --user puts graphify.exe in the user Scripts folder, which is often not on PATH
            $scripts = (Invoke-Native py -3.13 -c "import sysconfig; print(sysconfig.get_path('scripts', 'nt_user'))").Trim()
            if ($scripts -and (Test-Path $scripts)) {
                $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
                if (-not $userPath) { $userPath = '' }
                if (($userPath -split ';') -notcontains $scripts) {
                    [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $scripts).TrimStart(';'), 'User')
                    Write-Host "  added $scripts to your user PATH"
                }
            }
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
# Remote HTTP server: no Node.js, always up to date. OAuth keeps the key out of config files.
Write-Step 'Context7 docs (MCP)'
$needSignIn = $false
if (-not (Test-Cmd 'claude')) {
    Write-Warn 'Claude Code CLI not found. Install Claude Code, then re-run this script.'
} else {
    $info = Invoke-Native claude mcp get context7
    if ($info -match 'Type:\s*http') {
        Write-Host '  already connected (remote)'
        $needSignIn = ($info -match '/mcp/oauth') -and -not ($info -cmatch 'Connected')
    } else {
        # Replace an old local (npx/stdio) setup from earlier rOn versions
        if ($info -match 'Command:') { Invoke-Native claude mcp remove context7 -s user | Out-Null }
        if ($env:CONTEXT7_API_KEY) {
            Invoke-Native claude mcp add --scope user --transport http --header "Authorization: Bearer $($env:CONTEXT7_API_KEY)" context7 https://mcp.context7.com/mcp | Out-Null
            Write-Host '  connected with CONTEXT7_API_KEY'
        } else {
            Invoke-Native claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth | Out-Null
            Write-Host '  connected (OAuth)'
            $needSignIn = $true
        }
    }
}

# --- 5. CodeBurn (token cost report) ---
Write-Step 'CodeBurn'
if (Test-Cmd 'codeburn') {
    Write-Host '  already installed'
} elseif (Test-Cmd 'npm') {
    Invoke-Native npm install -g codeburn --silent | Out-Null
    if ($LASTEXITCODE -eq 0) { Write-Host '  installed' } else { Write-Warn 'install failed; `npx codeburn today` still works' }
} else {
    Write-Warn 'npm not found; skipped (optional). Install Node.js LTS to use it.'
}

# --- 6. Check ---
Write-Step 'Check'
Update-SessionPath
$checks = [ordered]@{
    'skill'       = (Test-Path (Join-Path $target 'SKILL.md')) -and (Test-Path (Join-Path $target 'references\plan.md'))
    'subagents'   = (Test-Path (Join-Path $agentsDir 'ron-scout.md')) -and (Test-Path (Join-Path $agentsDir 'ron-worker.md'))
    'auto-load'   = [IO.File]::ReadAllText($claudeMd).Contains($importLine)
    'graphify'    = Test-Cmd 'graphify'
    'context7'    = (Test-Cmd 'claude') -and ((Invoke-Native claude mcp get context7) -match 'Type:\s*http')
    'codeburn'    = Test-Cmd 'codeburn'
}
foreach ($k in $checks.Keys) {
    if ($checks[$k]) { Write-Host "  [ok] $k" -ForegroundColor Green } else { Write-Host "  [--] $k" -ForegroundColor Yellow }
}

Write-Host ''
Write-Host 'rOn is ready. Open a NEW Claude Code session.' -ForegroundColor Green
if ($needSignIn) {
    Write-Host 'Then sign in to Context7 once (free): type /mcp, pick context7, choose Authenticate.' -ForegroundColor Green
}
