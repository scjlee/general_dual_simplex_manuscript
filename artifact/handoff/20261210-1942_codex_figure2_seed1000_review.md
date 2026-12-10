# Independent Review: Proposed Figure 2 (Seed-1000 Panel C & Layout Polish)

Recipient: Reviewer (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`)
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_abf130d2b9ce4603`

## Context (read-only)

Five user-requested updates were applied to the separate proposed Figure 2 (leaving active `figure/fig2/figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, and `figure/fig2/panelC/` untouched):
1. Generated `figure/fig2/panelC_proposed/` using `set.seed(1000)` for Random marginals (`runif(min = 0.1, max = 1.1)`, normalized, Sinkhorn–Knopp via GeneralDualSimplex 0.47.0 build `337174d007a9205e0fc6368ead65c7e265eae340`), reporting `max |ΩMX − Σ_k|` = `1.16e-16` (Uniform), `2.37e-16` (Expression), `1.22e-15` (Random, seed 1000), and `σ₄ ≤ 4.25e-16`.
2. Matched box width of Panel A center box (`A_factorization_box`) and Panel B header box (`B_header_box`) at `93.0 mm` (`x = 43.5..136.5`).
3. Enlarged fonts in center boxes of 2A and 2B (`5.8–8.0 pt`, within `AGENTS.md`'s `5–8 pt` range).
4. Extended both coordinate 3 axes (`ψ₃`, `φ₃`) upward in Panel B so labels sit cleanly above the plane borders.
5. Enlarged Panel D colored matrices (`cell = 1.55 mm`), removed `Ŵ`/`Ĥ` text labels inside the dashed Estimate box, and shrunk the dashed Estimate box horizontally (`25.5 mm`).

## Files to inspect (read-only)

1. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.png`
2. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.svg`
3. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/make_fig2_proposed.py`
4. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/caption_notes_proposed.md`
5. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/panelC_proposed/project.R`
6. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/panelC_proposed/coordinates.csv`
7. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/panelC_proposed/marginals.csv`
8. `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/panelC_proposed/package_commit.txt`

## What to verify

1. **Panel C data & math (`set.seed(1000)`):** Independently verify `panelC_proposed/project.R`, `marginals.csv`, `coordinates.csv`, and `package_commit.txt` (including reproducing/checking that seed-1000 random marginals, projections, and SVG points/triangles match the CSV and that Uniform/Expression match `panelC/coordinates.csv`).
2. **All 5 layout edits & bounds:** Visually inspect `figure2-proposed.png` and check `figure2-proposed.svg` bounds (matched 2A/2B box width, font sizes 5–8 pt, `ψ₃`/`φ₃` clear of plane border, Panel D matrices/dashed box, zero text overlaps/overflows).
3. **Protected files:** Confirm active `figure/fig2/figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, and `figure/fig2/panelC/` are unchanged from HEAD.

Return a concise **Verdict** (approve / approve with minor revisions / revise) and **Findings** (file + line/ID).

Read-only review. Do NOT edit, create, or delete any files in the repository.
