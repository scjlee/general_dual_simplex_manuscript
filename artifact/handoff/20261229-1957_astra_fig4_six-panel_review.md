# Review of the six-panel Figure 4

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (branch `main`, uncommitted changes in `figure/fig4/` and `text/result/figure4_draft.md`).

Figure 4 went from four to six panels. A–B explain correspondence analysis (CA) with its own term "masses"; C (new) shows that Empirical marginals are a one-round case of prescribed marginal Sinkhorn–Knopp scaling; D is the equation; E (new) overlays tasks and performers in principal coordinates; F adds fitted corners, with thin dashed lines between the two corners of a component. Data and fitted corners are unchanged.

Open `figure/fig4/figure4.png`, then read `figure/fig4/{caption.md,README.md,figure4_components.Rmd,data/*.csv}`, `text/result/figure4_draft.md`, `figure/fig2/figure2.png` (for Fig. 2A–B references) and "Terms and notation" in `AGENTS.md`. `text/result/figure4.md` is the author's own text and out of scope.

Questions:

1. Is every formula and number in the figure, caption, README and draft correct? Recompute from `counts.csv` by hand or reading where possible: percentages and count sums in A, `N`, 1 / N in C, "one round", 96%, 49%, 40%, 11%, the exact/approximate statement in D, the hidden-axis statement in F.
2. Is C right that prescribed marginal Sinkhorn–Knopp scaling to `r` and `c` multiplies rows by 1 / N and columns by 1? Is anything misleading in its wording?
3. Do E, its title "Overlaid CA maps leave pairs apart" and its caption say anything wrong or unfair about CA? Does F or its caption suggest that GDS moves the pairs together, or that the dashed lines show a fit?
4. Can a reader who has not seen the README understand each panel from figure and caption? Name anything undefined, or that contradicts Figure 2.
5. Are there visual errors: overlaps, misplaced labels, wrong panel references?

Report each finding with location, severity (error / misleading / optional) and a proposed wording. Say so if there are no errors.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
