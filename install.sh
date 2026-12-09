#!/usr/bin/env bash
# ron installer for macOS / Linux (Claude Code).
# One-line install from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
# Safe to run again.
set -euo pipefail

REPO="${RON_REPO:-RazicoFF/ron}"
CLAUDE_DIR="$HOME/.claude"
TARGET="$CLAUDE_DIR/skills/ron"
step() { printf '\033[36m==> %s\033[0m\n' "$1"; }
warn() { printf '\033[33m  ! %s\033[0m\n' "$1"; }
has()  { command -v "$1" >/dev/null 2>&1; }

# 1. Skill files (local copy or GitHub download)
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
# Piped (curl | bash) SRC is the current dir: only use it if it really is a rOn checkout.
if [ -z "$SRC" ] || [ ! -f "$SRC/SKILL.md" ] || [ ! -f "$SRC/agents/ron-scout.md" ] || [ ! -f "$SRC/references/plan.md" ]; then
  step "Downloading $REPO"
  TMP="$(mktemp -d)"
  curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" | tar -xz -C "$TMP"
  SRC="$(find "$TMP" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
fi
[ -f "$CLAUDE_DIR/skills/razicoff/SKILL.md" ] && { step 'Removing old razicoff skill'; rm -rf "$CLAUDE_DIR/skills/razicoff"; }
step "Installing skill to $TARGET"
if [ -d "$TARGET" ]; then
  # Keep the previous copy outside skills/ (a copy inside would load as a second skill)
  rm -rf "$CLAUDE_DIR/ron-backup"
  mv "$TARGET" "$CLAUDE_DIR/ron-backup"
  step "Previous version saved to $CLAUDE_DIR/ron-backup"
fi
mkdir -p "$TARGET"
cp "$SRC/SKILL.md" "$TARGET/"
cp -R "$SRC/references" "$TARGET/"
# Cheap-model subagents (ron-scout = Haiku, ron-worker = Sonnet)
mkdir -p "$CLAUDE_DIR/agents"
cp "$SRC"/agents/ron-*.md "$CLAUDE_DIR/agents/"
step "Installed subagents to $CLAUDE_DIR/agents (ron-scout, ron-worker)"

# 2. Auto-load in every session
step 'Enabling auto-load in ~/.claude/CLAUDE.md'
IMPORT='@~/.claude/skills/ron/SKILL.md'
touch "$CLAUDE_DIR/CLAUDE.md"
# drop the old razicoff lines, if any
if grep -qF 'skills/razicoff/SKILL.md' "$CLAUDE_DIR/CLAUDE.md"; then
  # drop the razicoff header only where the razicoff line follows it (the rOn block uses the same header)
  awk 'h { h=0; if ($0 ~ /^Always work in razicoff mode/) next; print hl }
       /^# Default work mode$/ { h=1; hl=$0; next }
       /^Always work in razicoff mode/ || /^@~\/\.claude\/skills\/razicoff\/SKILL\.md/ { next }
       { print } END { if (h) print hl }' "$CLAUDE_DIR/CLAUDE.md" > "$CLAUDE_DIR/CLAUDE.md.tmp" && mv "$CLAUDE_DIR/CLAUDE.md.tmp" "$CLAUDE_DIR/CLAUDE.md"
fi
if ! grep -qF "$IMPORT" "$CLAUDE_DIR/CLAUDE.md"; then
  printf '\n# Default work mode\nAlways work in rOn mode (rules below), from the first message of every session.\n%s\n' "$IMPORT" >> "$CLAUDE_DIR/CLAUDE.md"
fi

# 3. Graphify
step 'Graphify'
export PATH="$HOME/.local/bin:$PATH"
if has graphify; then
  echo '  already installed'
else
  has uv || { curl -LsSf https://astral.sh/uv/install.sh | sh || warn 'uv install failed'; }
  export PATH="$HOME/.local/bin:$PATH"
  # Graphify supports Python 3.11-3.14; pin 3.13 so prebuilt wheels are used.
  if has uv && uv tool install --python 3.13 graphifyy; then echo '  installed'
  else warn 'Graphify not installed. Manual: uv tool install graphifyy'; fi
fi

# 4. Context7 MCP: remote HTTP (no Node.js), OAuth sign-in; CONTEXT7_API_KEY set -> key instead
step 'Context7 docs (MCP)'
SIGNIN=0
if ! has claude; then warn 'Claude Code CLI not found. Install it, then re-run.'
else
  INFO="$(claude mcp get context7 2>&1 || true)"
  if printf '%s' "$INFO" | grep -q 'Type: *http'; then
    echo '  already connected (remote)'
    printf '%s' "$INFO" | grep -q '/mcp/oauth' && ! printf '%s' "$INFO" | grep -q 'Connected' && SIGNIN=1
  else
    # Replace an old local (npx/stdio) setup from earlier rOn versions
    printf '%s' "$INFO" | grep -q 'Command:' && claude mcp remove context7 -s user >/dev/null 2>&1 || true
    if [ -n "${CONTEXT7_API_KEY:-}" ]; then
      claude mcp add --scope user --transport http --header "Authorization: Bearer $CONTEXT7_API_KEY" context7 https://mcp.context7.com/mcp >/dev/null
      echo '  connected with CONTEXT7_API_KEY'
    else
      claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth >/dev/null
      echo '  connected (OAuth)'; SIGNIN=1
    fi
  fi
fi

# 5. CodeBurn (token cost report)
step 'CodeBurn'
if has codeburn; then echo '  already installed'
elif has npm; then
  if npm install -g codeburn --silent >/dev/null 2>&1; then echo '  installed'
  else warn 'install failed (try with a user npm prefix); `npx codeburn today` still works'; fi
else warn 'npm not found; skipped (optional).'; fi

# 6. Check
step 'Check'
ok() { if eval "$2" >/dev/null 2>&1; then printf '  \033[32m[ok]\033[0m %s\n' "$1"; else printf '  \033[33m[--]\033[0m %s\n' "$1"; fi; }
ok skill     '[ -f "$TARGET/SKILL.md" ] && [ -f "$TARGET/references/plan.md" ]'
ok subagents '[ -f "$CLAUDE_DIR/agents/ron-scout.md" ] && [ -f "$CLAUDE_DIR/agents/ron-worker.md" ]'
ok auto-load 'grep -qF "$IMPORT" "$CLAUDE_DIR/CLAUDE.md"'
ok graphify  'has graphify'
ok context7  'claude mcp get context7 2>&1 | grep -q "Type: *http"'
ok codeburn  'has codeburn'

printf '\n\033[32mrOn is ready. Open a NEW Claude Code session.\033[0m\n'
[ "$SIGNIN" = 1 ] && printf '\033[32mThen sign in to Context7 once (free): type /mcp, pick context7, choose Authenticate.\033[0m\n'
exit 0
