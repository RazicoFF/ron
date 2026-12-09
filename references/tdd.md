# Test-driven development

Trigger: writing or fixing code in a project that has tests, or where a test is cheap to add.
Skip for: config, docs, throwaway scripts, or when the user says no tests.

1. RED: write one minimal test for the next behavior. Run it. Confirm it fails for the expected reason (not a typo or import error).
2. GREEN: write the minimal code to pass. Run the test, then the project's relevant suite.
3. REFACTOR: only while green. Re-run after.
4. Repeat per behavior.

Rules:
- Bug fix starts with a test that reproduces the bug.
- Don't weaken or delete a test to make it pass. If the test is wrong, say so and fix the test explicitly.
- "Tests pass" means the output shows 0 failures and exit code 0 in this turn. A linter does not prove a build.
