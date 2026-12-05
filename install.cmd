@echo off
setlocal EnableExtensions
rem rOn installer for Windows CMD. Uses curl.exe (built into Windows 10/11) and tar.exe;
rem if tar.exe is missing, PowerShell is used only to unzip.
rem One-line install:
rem   curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.cmd -o "%TEMP%\ron-install.cmd" && "%TEMP%\ron-install.cmd"
rem Safe to run again.

set "REPO=RazicoFF/ron"
if defined RON_REPO set "REPO=%RON_REPO%"
set "CLAUDE_DIR=%USERPROFILE%\.claude"
set "TARGET=%CLAUDE_DIR%\skills\ron"
set "WORK=%TEMP%\ron-%RANDOM%%RANDOM%"

where curl >nul 2>&1 || (echo curl.exe not found. Windows 10 version 1803 or newer is required. & exit /b 1)

rem --- 1. Download the skill ---
echo ==^> Downloading %REPO%
mkdir "%WORK%" || exit /b 1
curl -fsSL "https://github.com/%REPO%/archive/refs/heads/main.zip" -o "%WORK%\repo.zip" || (echo Download failed. & exit /b 1)
call :unzip "%WORK%\repo.zip" "%WORK%" || (echo Unpack failed. & exit /b 1)
set "SRC="
for /d %%D in ("%WORK%\*") do set "SRC=%%D"
if not exist "%SRC%\SKILL.md" (echo SKILL.md not found in the download. & exit /b 1)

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
rem --- 5. Context7 MCP ---
echo ==^> Context7 docs (MCP)
where claude >nul 2>&1 || (echo   ! Claude Code CLI not found. Install it, then run this again. & goto :done)
where npx >nul 2>&1 || (echo   ! Node.js not found, needed for Context7. Install Node.js LTS, then run this again. & goto :done)
call claude mcp list 2>nul | findstr /i "context7" >nul && (echo   already connected) && goto :done
call claude mcp add --scope user context7 -- cmd /c npx -y @upstash/context7-mcp

:done
rmdir /s /q "%WORK%" >nul 2>&1
echo.
echo rOn is ready. Open a NEW Claude Code session.
endlocal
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
