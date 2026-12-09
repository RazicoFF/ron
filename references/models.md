# Models and cost

Goal: the expensive main model thinks and decides; cheaper models do the reading and the mechanical work.

## Delegate to subagents (Claude Code)
| Agent | Model | Give it |
|---|---|---|
| `ron-scout` | Haiku, low effort, read-only | Broad search, sweeping 10+ files, long logs/docs, "where is X / how does Y work" |
| `ron-worker` | Sonnet, medium effort | Well-specified mechanical work with exact files and a check: bulk edits, renames, boilerplate, tests from a clear spec |

- Prefer `ron-scout` over the built-in Explore agent: its reply is capped at ~200 words and it uses the Graphify map first.
- A subagent starts cold and re-reads what it needs. Use one only when the work would pull far more text into the main context than the summary it returns. Small or single-file tasks: do inline.
- Brief the subagent fully: goal, exact paths, what to return, the check to run. It cannot see this conversation.
- Independent subtasks: launch several in one turn (parallel).
- Keep decisions, design and final review in the main model. Check a worker's claim against the diff or test output before reporting done.
- If the user said "no subagents", don't use them.

## Main model choice (suggest once, one line)
- Big build with real design work: `/model opusplan` (Opus in plan mode, Sonnet for execution).
- Simple or routine task on Opus: `/model sonnet`.
- Don't suggest switching models for one small task: a mid-session switch drops the prompt cache.

## Thinking effort (suggest once, one line)
Thinking tokens are billed as output. Simple task at high effort: suggest `/effort low` (`/effort medium` to go back). Hard debugging or design: `/effort high`.

## Context hygiene
- Finished subtask in a long session: `/clear` (new topic) or `/compact` (continue).
- Cost question: `codeburn today` (or `npx codeburn today`; list-price estimates, not the real bill).
