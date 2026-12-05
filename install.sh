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
if [ -z "$SRC" ] || [ ! -f "$SRC/SKILL.md" ]; then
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
sed -i.bak -e '/^Always work in razicoff mode/d' -e '\|^@~/.claude/skills/razicoff/SKILL.md|d' "$CLAUDE_DIR/CLAUDE.md" && rm -f "$CLAUDE_DIR/CLAUDE.md.bak"
if ! grep -qF "$IMPORT" "$CLAUDE_DIR/CLAUDE.md"; then
  printf '\n# Default work mode\nAlways work in rOn mode (rules below), from the first message of every session.\n%s\n' "$IMPORT" >> "$CLAUDE_DIR/CLAUDE.md"
fi

# 3. Graphify
step 'Graphify'
export PATH="$HOME/.local/bin:$PATH"
if has graphify; then
  echo '  already installed'
else
  has uv || curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
  # Graphify supports Python 3.11-3.14; pin 3.13 so prebuilt wheels are used.
  if has uv && uv tool install --python 3.13 graphifyy; then echo '  installed'
  else warn 'Graphify not installed. Manual: uv tool install graphifyy'; fi
fi

# 4. Context7 MCP
step 'Context7 docs (MCP)'
if ! has claude; then warn 'Claude Code CLI not found. Install it, then re-run.'
elif ! has npx; then warn 'Node.js not found (needed for Context7). Install it, then re-run.'
elif claude mcp list 2>/dev/null | grep -q context7; then echo '  already connected'
else claude mcp add --scope user context7 -- npx -y @upstash/context7-mcp; fi

printf '\n\033[32mrOn is ready. Open a NEW Claude Code session.\033[0m\n'
