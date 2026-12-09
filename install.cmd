@echo off
setlocal EnableExtensions
rem rOn installer for Windows CMD. Uses curl.exe (built into Windows 10/11) and tar.exe;
rem if tar.exe is missing, PowerShell is used only to unzip.
rem One-line install:
rem   curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.cmd -o "%TEMP%\ron-install.cmd" && "%TEMP%\ron-install.cmd"
rem Or from a local copy of the repo: install.cmd (uses the files next to it).
rem Safe to run again.

set "REPO=RazicoFF/ron"
if defined RON_REPO set "REPO=%RON_REPO%"
set "CLAUDE_DIR=%USERPROFILE%\.claude"
set "TARGET=%CLAUDE_DIR%\skills\ron"
set "WORK=%TEMP%\ron-%RANDOM%%RANDOM%"

where curl >nul 2>&1 || (echo curl.exe not found. Windows 10 version 1803 or newer is required. & exit /b 1)

rem --- 1. Get the skill files (local copy of the repo, or download from GitHub) ---
mkdir "%WORK%" || exit /b 1
set "SRC="
if exist "%~dp0SKILL.md" if exist "%~dp0agents\ron-scout.md" set "SRC=%~dp0."
if defined SRC goto :have_src
echo ==^> Downloading %REPO%
curl -fsSL "https://github.com/%REPO%/archive/refs/heads/main.zip" -o "%WORK%\repo.zip" || (echo Download failed. & goto :fail)
call :unzip "%WORK%\repo.zip" "%WORK%" || (echo Unpack failed. & goto :fail)
for /d %%D in ("%WORK%\*") do set "SRC=%%D"
:have_src
if not exist "%SRC%\SKILL.md" (echo SKILL.md not found. & goto :fail)

rem --- 2. Install skill and subagents ---
if exist "%CLAUDE_DIR%\skills\razicoff\SKILL.md" rmdir /s /q "%CLAUDE_DIR%\skills\razicoff"
echo ==^> Installing skill to %TARGET%
if exist "%TARGET%" (
  if exist "%CLAUDE_DIR%\ron-backup" rmdir /s /q "%CLAUDE_DIR%\ron-backup"
  move "%TARGET%" "%CLAUDE_DIR%\ron-backup" >nul
  echo ==^> Previous version saved to %CLAUDE_DIR%\ron-backup
)
mkdir "%TARGET%\references"
copy /y "%SRC%\SKILL.md" "%TARGET%\" >nul
copy /y "%SRC%\references\*.md" "%TARGET%\references\" >nul
if not exist "%CLAUDE_DIR%\agents" mkdir "%CLAUDE_DIR%\agents"
copy /y "%SRC%\agents\ron-*.md" "%CLAUDE_DIR%\agents\" >nul
echo ==^> Installed subagents to %CLAUDE_DIR%\agents (ron-scout, ron-worker)

rem --- 3. Auto-load in every session ---
echo ==^> Enabling auto-load in %CLAUDE_DIR%\CLAUDE.md
set "MD=%CLAUDE_DIR%\CLAUDE.md"
rem drop the old razicoff lines, if any
findstr /c:"skills/razicoff/SKILL.md" "%MD%" >nul 2>&1 && powershell -NoProfile -ExecutionPolicy Bypass -Command "$f=$env:MD; $t=[IO.File]::ReadAllText($f); $t=[regex]::Replace($t, '(\r?\n)*# Default work mode\r?\nAlways work in razicoff mode[^\n]*\n@~/\.claude/skills/razicoff/SKILL\.md\r?\n?', ''); [IO.File]::WriteAllText($f, $t, (New-Object Text.UTF8Encoding($false)))"
findstr /c:"@~/.claude/skills/ron/SKILL.md" "%MD%" >nul 2>&1
if errorlevel 1 (
  >>"%MD%" echo.
  >>"%MD%" echo # Default work mode
  >>"%MD%" echo Always work in rOn mode ^(rules below^), from the first message of every session.
  >>"%MD%" echo @~/.claude/skills/ron/SKILL.md
)

rem --- 4. Graphify (via uv, which brings its own Python) ---
echo ==^> Graphify
set "PATH=%PATH%;%USERPROFILE%\.local\bin"
where graphify >nul 2>&1 && (echo   already installed) && goto :context7
where uv >nul 2>&1 || call :install_uv
where uv >nul 2>&1 || (echo   ! uv not available, Graphify skipped. Manual: uv tool install --python 3.13 graphifyy & goto :context7)
uv tool install --python 3.13 graphifyy || (echo   ! Graphify install failed. & goto :context7)
uv tool update-shell >nul 2>&1
echo   installed

:context7
rem --- 5. Context7 MCP: remote HTTP (no Node.js), OAuth sign-in; CONTEXT7_API_KEY set -> key instead ---
echo ==^> Context7 docs (MCP)
set "SIGNIN=0"
where claude >nul 2>&1 || (echo   ! Claude Code CLI not found. Install it, then run this again. & goto :codeburn)
call claude mcp get context7 >"%WORK%\c7.txt" 2>&1
findstr /r /c:"Type: *http" "%WORK%\c7.txt" >nul
if not errorlevel 1 (
  echo   already connected ^(remote^)
  findstr /c:"/mcp/oauth" "%WORK%\c7.txt" >nul && set "SIGNIN=1"
  findstr /c:"Connected" "%WORK%\c7.txt" >nul && set "SIGNIN=0"
  goto :codeburn
)
rem Replace an old local (npx/stdio) setup from earlier rOn versions
findstr /c:"Command:" "%WORK%\c7.txt" >nul && call claude mcp remove context7 -s user >nul 2>&1
if defined CONTEXT7_API_KEY (
  call claude mcp add --scope user --transport http --header "Authorization: Bearer %CONTEXT7_API_KEY%" context7 https://mcp.context7.com/mcp >nul
  echo   connected with CONTEXT7_API_KEY
) else (
  call claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth >nul
  echo   connected ^(OAuth^)
  set "SIGNIN=1"
)

:codeburn
rem --- 6. CodeBurn (token cost report) ---
echo ==^> CodeBurn
where codeburn >nul 2>&1 && (echo   already installed) && goto :check
where npm >nul 2>&1 || (echo   ! npm not found; skipped ^(optional^). & goto :check)
call npm install -g codeburn --silent >nul 2>&1 && (echo   installed) || (echo   ! install failed; npx codeburn today still works)

:check
rem --- 7. Check ---
echo ==^> Check
call :ok skill     "%TARGET%\references\plan.md"
call :ok subagents "%CLAUDE_DIR%\agents\ron-worker.md"
findstr /c:"@~/.claude/skills/ron/SKILL.md" "%MD%" >nul 2>&1 && (echo   [ok] auto-load) || (echo   [--] auto-load)
where graphify >nul 2>&1 && (echo   [ok] graphify) || (echo   [--] graphify)
set "C7=--"
where claude >nul 2>&1 && call claude mcp get context7 2>nul | findstr /r /c:"Type: *http" >nul && set "C7=ok"
echo   [%C7%] context7
where codeburn >nul 2>&1 && (echo   [ok] codeburn) || (echo   [--] codeburn)

:done
rmdir /s /q "%WORK%" >nul 2>&1
echo.
echo rOn is ready. Open a NEW Claude Code session.
if "%SIGNIN%"=="1" echo Then sign in to Context7 once (free): type /mcp, pick context7, choose Authenticate.
endlocal
exit /b 0

:fail
rmdir /s /q "%WORK%" >nul 2>&1
endlocal
exit /b 1

:ok
if exist "%~2" (echo   [ok] %~1) else (echo   [--] %~1)
exit /b 0

:install_uv
echo   installing uv (Python tool manager)
set "UVZIP=uv-x86_64-pc-windows-msvc.zip"
if /i "%PROCESSOR_ARCHITECTURE%"=="ARM64" set "UVZIP=uv-aarch64-pc-windows-msvc.zip"
if not exist "%USERPROFILE%\.local\bin" mkdir "%USERPROFILE%\.local\bin"
curl -fsSL "https://github.com/astral-sh/uv/releases/latest/download/%UVZIP%" -o "%WORK%\uv.zip" || exit /b 1
call :unzip "%WORK%\uv.zip" "%USERPROFILE%\.local\bin" || exit /b 1
exit /b 0

:unzip
rem Unzip %1 into %2: built-in tar.exe if present, else PowerShell's Expand-Archive as a fallback.
where tar >nul 2>&1 && (tar -xf "%~1" -C "%~2" & exit /b)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%~1' -DestinationPath '%~2' -Force"
exit /b
