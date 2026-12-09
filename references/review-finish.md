# Review and finish

## Self-review (after a feature, before merge/PR, or when the user asks for a review)
1. Look at the actual diff (`git diff <base>...HEAD` or `git diff`), not memory of what was written.
2. Check: correctness and edge cases, error handling, security (injection, secrets, auth), leftover debug code or TODOs, lean code (unused code, duplicated logic, needless abstractions, lines that can go), tests cover the change, matches the spec/plan.
3. Rank findings: Critical (fix now), Important (fix before finishing), Minor (list, fix only if cheap).
4. Fix Critical and Important, re-run tests fresh.
- Deeper review only on request: the built-in `/code-review` command (costs more tokens).
- Receiving review feedback: verify each point against the code. Push back with reasons when it is wrong; don't apply blindly.

## Isolated workspace (git worktree): only when the user asks
- Ask consent first. Already inside a linked worktree: don't create another.
- `git worktree add .worktrees/<branch> -b <branch>` (make sure `.worktrees/` is git-ignored), install dependencies, run baseline tests and report failures.

## Finish a branch
1. Run the full test suite fresh. Failures: stop and report.
2. Confirm the base branch.
3. Offer exactly these options and wait for the choice:
   1. Merge locally into the base branch
   2. Push and open a PR
   3. Keep the branch as is
   4. Discard (only after an explicit discard confirmation, in any language)
4. Never force-delete a worktree or branch with uncommitted or unmerged work.
