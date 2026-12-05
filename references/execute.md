# Execute a plan

Trigger: an approved plan exists.

- Run it inline in this session. No per-task subagents (token cost).
- Exception: a bulk mechanical task (same change across many files, renames, boilerplate) goes to `ron-worker` with exact files and a check.
- Work task by task without pausing for chat. One short line per finished task.
- Long plans (6+ tasks or likely compaction): keep a ledger `progress.md` next to the plan with lines `Task N: complete`, so progress survives `/compact`.
- Stop and ask only for: destructive or security-sensitive actions, outward effects (push, merge, publish, deploy), or a plan that turns out wrong.
- Plan deviates from reality: make the smallest sensible call, log it in one line as `Ruling: ...`, continue.
- Use `tdd.md` for code tasks where tests exist or are cheap.
- At the end: run the full relevant test/build command fresh, then follow `review-finish.md`.
