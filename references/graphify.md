# Graphify (project knowledge graph)

Graphify turns a project's code into a knowledge graph, so Claude reads one map instead of grepping and opening many files. Code is parsed locally (tree-sitter): no API key, no LLM cost. Docs/PDF/image extraction uses the model and costs tokens: only on request.
Official package only: PyPI `graphifyy` (double y), CLI `graphify`. Ignore forks.

## Use an existing graph
- `graphify-out/GRAPH_REPORT.md` exists: read it before broad searches or structure / "where is X" questions.
- Narrow question: `graphify query "<question>" --budget 1500` (also `graphify path "A" "B"`, `graphify explain "X"`). Then open only the files it points to, only the needed lines.
- Stale graph (named files missing, big changes or a `git pull` since it was built): run `graphify update .` (local, free), then continue.

## No graph yet
- Small project or single-file task: skip Graphify.
- Large project (~100+ source files) or the user keeps asking where things are: suggest once, in one line, building it. With approval run `graphify update .` in the project root (builds from scratch, code only, free). Suggest adding `graphify-out/` to `.gitignore`.
- Keep it fresh automatically, if the user wants: `graphify hook install` (rebuilds on git commit/checkout) or `graphify watch .` while coding.
- Don't run `graphify install` or `graphify claude install`: they add a separate graphify skill / hook, and this file already covers their job.
- Docs/PDF/image graph (`graphify extract .`) uses an LLM and costs tokens: only on explicit request.

## Installed by rOn
The rOn installer installs the `graphify` CLI. `graphify-out/` is per project and appears only after a build (above).
`graphify` command missing: say so in one line and, with approval, run `uv tool install --python 3.13 graphifyy` (Python 3.11-3.14 only; 3.15 fails to build tree-sitter on Windows), or re-run the rOn installer.
