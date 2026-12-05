# Systematic debugging

Trigger: a bug, error, failing test or unexpected behavior.
Rule: no fix before the root cause is found. No guess-patching.

1. Investigate
   - Read the full error and stack trace. Quote only the decisive line to the user.
   - Reproduce it reliably. Can't reproduce: gather more data before changing anything.
   - Check recent changes (diff, recent edits, new dependencies, config).
   - Multi-component flow: check the data at each boundary to find where it goes wrong. Trace bad values backward to their source.
2. Compare
   - Find similar working code (in this project or a reference). List every difference.
3. Hypothesis
   - One hypothesis at a time: "X causes Y because Z". Test it with the smallest change or a log line.
4. Fix
   - Write a failing test that reproduces it (if tests exist), make one fix at the cause, verify fresh.
   - Remove temporary debug logging.

- 3 failed fixes in a row: stop. Question the design and discuss with the user before trying more.
- Report: cause (1 line), fix (1 line), evidence (command + result).
