# AGENTS.md

Rules for all agents in `general_dual_simplex_manuscript`. The user often reads from a phone: be complete and compact. Read `README.md` first.

## Scope and workflow

- Treat `artifact/decisions.md` (via `script/decision-log.py`), `git log`, and `todo.md` as the sources of truth for project history and state: search them first whenever prior decisions, recent changes, or open tasks bear on the request; skip startup recaps when starting a focused question.
- During discussion, review or planning turns, default to analysis only: do not run experiments or modify tracked files unless explicitly asked. Ask before changing scientific claims, mathematical assumptions, manuscript format or scope. Edit only assigned files and preserve others' edits.
- Other repositories (`../general_dual_simplex`, `../general_dual_simplex_experiment`) are **read only**: never edit, stage, commit or symlink them; propose needed changes to the user. Query `../general_dual_simplex/.ai/decisions.md` via its `decision-log.py` (`-g` / `-t`) instead of reading the whole file.

## Evidence and writing

- Cite every numerical finding with its source path, section or table caption, and full commit (plus package version and full commit for implementation-dependent claims, and `renv.lock` commit for `DualSimplex`). Copy formulas and parameters from code or reports, never memory. Round from unrounded values; round upper bounds up. Mark unbacked computed figure data as illustrative in caption drafts.
- Write "confirms", "proves", "exact" or a causal claim only if the evidence could have shown the opposite; otherwise "consistent with". Report failed predictions as failed. Claim a figure inspected only after opening the image itself.
- Target computational biology methods journals (*Nature Methods*, *Nature Communications*, *Genome Biology*): plain, active English favoring geometric and statistical intuition over avoidable jargon. Language checks change wording only (report location, original, suggestion, reason) and flag, never fix, unsupported claims.

## Figures

- After the first hand edit, the SVG is the master: generators replace only named data groups and preserve all other edits. Keep numbered edit backups in `out/`, edit, and ask the user to use File → Revert (diff by queried boxes/text, not XML lines).
- Follow the final artwork constraints in `README.md` (`figure/fig1/reference/artwork-guide.pdf`: 88/180 mm, 5–7 pt sans-serif, RGB, editable vectors).
- SVG conventions: mm `viewBox`, Inkscape layers, readable ids, real text, house line weights 0.4–0.6 pt; a `<text>` with `sodipodi:role="line"` tspans needs its own `x`/`y`.
- Verify every figure edit by exporting 600 dpi PNG (`inkscape <svg> --export-type=png --export-dpi=600`), opening the PNG, and checking text bounds with `inkscape --query-all`. Return editable SVG, PDF and 600 dpi PNG paths together.
- Active figure promotion: when the user selects a new main figure, record it in `artifact/decisions.md` and state both the active review target and the editable master immediately below the title of `figure/<figN>/README.md`.

## Record and agents

- Only the Lead edits `artifact/decisions.md` (`## YYYY-MM-DD — Title`: context, options, decision, evidence, revisit-if). Put long notes in `artifact/YYYYMMDD_<topic>.md` and delegated tasks in `artifact/handoff/YYYYMMDD-HHMM_<recipient>_<topic>.md` (never rename old files).
- Launch agents only via Paseo profiles (`paseo` skill: `list_profiles` → `create_agent`, mapping `options` → `settings.features`), passing `labels: {"profile": "<name>"}`, omitting `workspaceId` on the same host, and putting repo + `$PASEO_WORKSPACE_ID` in the prompt. Do not use built-in Agent tools. Read each agent's final output with `get_agent_activity`, then archive it.
- A fresh reviewer from another provider checks every change to mathematics, evidence or figure data (including generator data/parameters). Skip only when a change cannot alter a formula, claim or cited number, and end the commit message with `"No review: <reason>"`. Name the actual reviewing model in consequential records and commit messages.
- End read-only review/committee prompts with: "Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence." (This overrides the bundled `paseo-committee` suffix.) Committees reconcile material disagreements at most once (max 2 rounds), then report remaining dissent to the user. For shared PDFs/decks, the Lead pre-extracts pages and text to `out/<name>/` via `pdftoppm -r 150 -png` and `pdftotext -layout`.

## Git and safety

- Stage files by name (never `git add -A` or `git add .`). Ask before deleting a tracked file, adding a dependency, pushing, or running `git push --force`, `git reset --hard` or `git clean -fdx`. Never rewrite history, bypass push protections, or delete/move untracked files you did not create.
- Local Paseo workspaces share one checkout and Git index: avoid concurrent commits on the same checkout (use worktrees for parallel figure edits).
- Never create, change or print keys, tokens or SSH configuration.

## Communication

Result first, then evidence and limits. Put a blank line before every Markdown list. Disagree when evidence warrants it. Propose a dated house rule when an agent gets something systematically wrong.

## House rules

One line per lesson, dated.

- 2026-10-09: Never print process command lines; they can hold tokens.
- 2026-10-26: "Small" does not exempt a change from review. A change is exempt only if it cannot alter a formula, a claim or a cited number.
- 2026-10-29: Do not name a cause for a failure without a test that could show otherwise; a broken file link was blamed on the link format, then on message age, and the evidence ruled out both.
- 2026-10-29: Use LaTeX formulas freely, but a `\( \)` formula breaks every file link in the same message. In a message with a formula, give file paths in inline code instead of links; elsewhere, follow each link with its path.
- 2026-12-08: Never label a paper's notation or matrix form as "explicit" unless inspected in the primary text; distinguish a paper's stated equation (e.g., scalar or rank-1 sum) from an algebraically equivalent rewrite.
- 2026-12-18: When several versions of a figure coexist, name the user-selected review target and the editable master separately before reviewing or regenerating.
