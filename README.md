<div align="center">

# rOn

**One skill. Fewer tokens. Better work.**

An all-in-one, always-on skill for Claude: short answers in any language, a project map instead of mass file reads, and a disciplined plan → build → verify workflow.

[![Release](https://img.shields.io/github/v/release/RazicoFF/ron)](https://github.com/RazicoFF/ron/releases)
![License: MIT](https://img.shields.io/badge/license-MIT-green)
![Claude Code](https://img.shields.io/badge/Claude%20Code-ready-orange)
![Claude apps](https://img.shields.io/badge/claude.ai%20%7C%20Desktop-supported-blue)
![Platforms](https://img.shields.io/badge/Windows%20%7C%20macOS%20%7C%20Linux-supported-lightgrey)

[Install](#install) · [What's inside](#whats-inside) · [Claude apps](#claude-apps-web-desktop-mobile) · [FAQ](#faq) · [O'zbekcha](README.uz.md)

</div>

---

## Why rOn?

| Without rOn | With rOn |
|---|---|
| Long, padded replies | Answer first, every fact kept, no filler |
| Claude opens file after file to find code | Reads one project map (Graphify), then only the lines it needs |
| Guesses library APIs from memory | Pulls current docs (Context7) |
| "Done!" without proof | Runs the check and shows the evidence |
| Several skills and plugins to manage | One skill, one install command |

Works in **every language**: rOn always answers in the language you write in.

---

## Install

> Requires [Claude Code](https://docs.anthropic.com/en/docs/claude-code). Node.js is optional (only for CodeBurn). Python is **not** needed: the installer gets Graphify through `uv`, which brings its own Python.

### Windows — PowerShell
```powershell
irm https://raw.githubusercontent.com/RazicoFF/ron/main/install.ps1 | iex
```

### Windows — Command Prompt (CMD)
```bat
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.cmd -o "%TEMP%\ron-install.cmd" && "%TEMP%\ron-install.cmd"
```

### macOS / Linux / WSL — curl
```bash
curl -fsSL https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
```

### macOS / Linux / WSL — wget
```bash
wget -qO- https://raw.githubusercontent.com/RazicoFF/ron/main/install.sh | bash
```

### From source (any OS, with git)
```bash
git clone https://github.com/RazicoFF/ron.git
cd ron
./install.sh            # macOS / Linux / WSL
.\install.ps1           # Windows PowerShell
install.cmd             # Windows CMD
```
All three installers use the files of your local copy, so local changes are installed.

Then **open a new Claude Code session** and sign in to Context7 once (free, higher limits): type `/mcp`, pick **context7**, choose **Authenticate**. That's it. Run the same command again to update.

Prefer an API key over sign-in? Get a free one at [context7.com/dashboard](https://context7.com/dashboard), set `CONTEXT7_API_KEY` in your shell, then run the installer.

<details>
<summary><b>What the installer does</b></summary>

| Step | Where |
|---|---|
| Copies the skill (`SKILL.md` + `references/`) | `~/.claude/skills/ron` |
| Adds two cheap subagents: `ron-scout` (Haiku, read-only) and `ron-worker` (Sonnet) | `~/.claude/agents` |
| Turns it on for every session | one import line in `~/.claude/CLAUDE.md` |
| Installs Graphify (project map) | `uv tool install --python 3.13 graphifyy` |
| Connects Context7 (live library docs), remote server with OAuth sign-in | `claude mcp add --scope user --transport http context7 https://mcp.context7.com/mcp/oauth` |
| Installs CodeBurn (token cost report), if npm is present | `npm install -g codeburn` |
| Checks every part and prints `[ok]` / `[--]` | |

It is safe to run more than once: it updates the skill and skips what is already set up. An old local (npx) Context7 setup from earlier versions is replaced with the remote one. The previous skill copy is kept in `~/.claude/ron-backup`.
</details>

---

## Claude apps (web, Desktop, mobile)

rOn also works in the Claude apps, not only in the terminal.

1. Download **[ron.zip](https://github.com/RazicoFF/ron/releases/latest/download/ron.zip)**.
2. In Claude, open **Customize → Skills → + → Create skill → Upload a skill** and upload `ron.zip`. (Code execution must be on. Skills you add on the web also appear in Desktop and mobile.)
3. To keep it always on, add this line to **Settings → Profile → personal preferences**:
   ```
   Always use the rOn skill in every conversation.
   ```

In the apps, the writing style and the workflow (plan, debug, verify, review) work fully. Graphify and Context7 are local developer tools, so they are used only in Claude Code.

---

## What's inside

| Part | What it does |
|---|---|
| **Terse output** | Answer first. Short sentences. Code, paths, numbers and errors kept word for word. |
| **Cheapest source first** | Context → Graphify map → targeted search → Context7 → web. Never re-reads unchanged files. |
| **Workflow by task size** | Small task: just do it. Bigger task: brainstorm → plan → execute. |
| **TDD & debugging** | Failing test first; find the root cause before any fix; stop after 3 failed fixes. |
| **Verification** | Never claims "done" without fresh proof from a real command. |
| **Review & finish** | Self-review of the real diff, then merge / PR / keep — your choice. |
| **Reuse first** | Existing code → standard library → platform feature → existing dependency → only then new code. |
| **Cheap-model delegation** | Read-heavy work goes to `ron-scout` (Haiku), mechanical edits to `ron-worker` (Sonnet); the main model keeps decisions. Suggests `/model opusplan`, `/model sonnet` and `/effort low` when they fit. |
| **Graphify** | Builds a local knowledge graph of your code (free, no API key) so Claude reads one map. |
| **Context7** | Fetches current, version-specific library docs instead of guessing. |
| **CodeBurn** | Suggests `codeburn today` when you want to see where tokens went. |

```
ron/
├── SKILL.md              core rules (loaded every session, kept short)
└── references/           detailed workflows, read only when needed
    ├── brainstorm.md
    ├── plan.md
    ├── execute.md
    ├── tdd.md
    ├── debug.md
    ├── review-finish.md
    ├── models.md         which model does what, effort, context hygiene
    └── graphify.md
agents/                   installed to ~/.claude/agents (Claude Code only)
├── ron-scout.md          Haiku, read-only search and summaries
└── ron-worker.md         Sonnet, well-specified mechanical work
```

---

## Usage

Nothing to learn: just talk to Claude as usual. Optional commands, in any language:

| Say | Effect |
|---|---|
| `/ron` | Call the skill by hand (Claude Code) |
| "normal mode" | Turns the short style off for this conversation |
| "rOn mode" | Turns it back on |

---

## FAQ

**Does it only work in Uzbek / English?**
No. rOn answers in whatever language you write in.

**Does it cost extra tokens?**
Yes, a little: `SKILL.md` (about 1,000 tokens) loads at start; the detailed files load only when needed. In two small test runs (4 short questions each, Sonnet) output tokens were 18–28% lower and answers 27–33% shorter, but total cost on those short one-off questions was higher, because the skill itself is loaded each call. The bigger savings come from model choice (`opusplan`, Sonnet/Haiku subagents, lower `/effort`), which those tests did not exercise.

**Graphify failed to install on Windows.**
Graphify supports Python 3.11–3.14. The installer pins 3.13. If it still fails, run `uv tool install --python 3.13 graphifyy`.

**How do I uninstall?**
1. Delete `~/.claude/skills/ron`, `~/.claude/ron-backup`, `~/.claude/agents/ron-scout.md` and `~/.claude/agents/ron-worker.md`.
2. In `~/.claude/CLAUDE.md`, delete these three lines:
   ```
   # Default work mode
   Always work in rOn mode (rules below), from the first message of every session.
   @~/.claude/skills/ron/SKILL.md
   ```
3. Optional, the tools: `uv tool uninstall graphifyy`, `claude mcp remove context7 -s user`, `npm uninstall -g codeburn`.

---

## License & credits

- rOn is released under the [MIT License](LICENSE) © 2026 RazicoFF.
- The workflow files are condensed, rewritten adaptations of ideas from [obra/superpowers](https://github.com/obra/superpowers) (MIT © 2025 Jesse Vincent). The correctness rules in `SKILL.md` adapt ideas from [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) (MIT © 2026 DietrichGebert). See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
- [Graphify](https://github.com/safishamsi/graphify) and [Context7](https://github.com/upstash/context7) are not included in this repository. The installer downloads them from their official sources under their own licenses.
- rOn is an independent project. It is not affiliated with or endorsed by Anthropic or the authors of Superpowers, Ponytail, Graphify, Context7 or CodeBurn.
