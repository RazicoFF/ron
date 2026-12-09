# Brainstorm (design before build)

Trigger: new feature or non-trivial build and the goal, scope or approach is unclear.
Hard gate: write no production code until the user approves the design.

1. Read the project first (Graphify map or targeted Grep). Don't ask what the code already answers.
2. Ask one question at a time, only when the answer changes what gets built. Max 3-5 questions total.
3. Offer 2-3 approaches with trade-offs in short bullets. Recommend one and say why.
4. Write the agreed design as a short spec (goal, scope, out of scope, approach, risks).
   - Small design: keep it in chat.
   - Bigger design, or the user wants it kept: save to `docs/ron/specs/YYYY-MM-DD-<topic>.md`.
5. Get explicit approval (a clear "yes" in the user's language). Then go to `plan.md`.
