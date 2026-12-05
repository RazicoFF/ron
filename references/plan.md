# Plan

Trigger: multi-step change (several files or several steps).

1. Map the files first: which files are created, which are changed, and each one's job.
2. Write the plan:
   - Header: Goal (1 line), Approach (1-2 lines), Constraints.
   - Tasks: small, single-action steps, each with exact file paths and how it is checked.
   - Where tests apply, each task follows: failing test, run it, implement, run it.
3. Size: 3-7 tasks in chat for normal work. For long work, or when the user wants it kept, save to `docs/ron/plans/YYYY-MM-DD-<feature>.md`.
4. Self-check before showing: every spec point covered, no placeholders ("TBD", "etc."), names consistent across tasks.
5. Show the plan and wait for approval on non-trivial work. Then go to `execute.md`.
