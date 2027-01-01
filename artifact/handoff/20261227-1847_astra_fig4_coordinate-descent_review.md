# Review: Figure 4E refitted with coordinate descent, and a proposed claim about the symmetric CA map

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript. All changes are uncommitted. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e` (`../general_dual_simplex`, read only).

## Part 1. Refit

The user decided: coordinate descent in Figure 4, no positivity solver in any main figure. Do not reopen this. Files: `git diff -- figure/fig4 text/result/figure4_draft.md`, last entry of `artifact/decisions.md`, new `figure/fig4/figure4_components.Rmd` (knitted: `out/20261227_fig4_coordinate-descent/figure4_components.md`), previous version in `out/20261227_fig4_coordinate-descent/before/`.

1. Are the fit, corner order, signs, shares and link check in `extract_data.R` and the Rmd correct?
2. Is raising `max_iter` to 100,000 justified (`../general_dual_simplex/R/dso-optimization-coordinate-descent.R`)?
3. Open `figure/fig4/figure4.png`. Does E match `data/corners.csv`? Is any statement in README, caption, draft text or decision entry wrong or outdated after the refit?

## Part 2. Proposed claim

The user suggests using the symmetric CA map (tasks and performers overlaid in principal coordinates) to show that "overlaying principal coordinates does not correctly match related components": Holidays and Jointly lie apart, although GDS puts both at corner 3. Numbers: `out/20261227_fig4_coordinate-descent/symmetric_map.log` (code: `symmetric_map.R`).

The Lead's answer: too strong as worded. The gap is one of scale, not direction; Holidays is still the nearest task to Jointly; the paired GDS corners are also apart when overlaid (0.39 for corner 3); the asymmetric CA map already puts Holidays next to Jointly (0.12). Defensible: a distance between a task and a performer in the symmetric map has no direct meaning (Husband is nearer to Driving, 54% husband, than to Repairs, 97%), and GDS links both maps through paired corners.

4. Is this answer correct? What would a CA expert object to?

## Answer

Errors first, with file and line. Then short answers to 1-4. At most 500 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
