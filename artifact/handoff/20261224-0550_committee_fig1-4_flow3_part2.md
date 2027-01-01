# Committee, Part 2: the link from Figure 3 to Figure 4, and a check of Figure 4

Keep your Part 1 answers as written; do not revise them. You may now open the files named here.

## A. The link

Outline fixed by the author (do not propose another): (1) problem, uniform sums can amplify noise; (2) any feasible sums keep the linked simplices; (3) simulations; (4) correspondence analysis (CA), short, four panels, on a textbook table, to acknowledge CA: "CA draws the map; GDS finds its corners"; (5) real data, starting from Expression sums and comparing with other sums (not made yet). Figure 4 does not claim that Expression sums are best for counts. Points outside the triangle in 4D are accepted as noise, without a note.

The author asked whether the figures alone can join Figures 3 and 4. Before this round, readers called that step a small jump or a break. Three labels were then changed:

| Place | Before | Now |
|---|---|---|
| 4A title | Textbook example: house tasks of couples | Expression sums in a textbook CA example |
| 4A lines | Counts of who does each task, N = 1,744; Kroonenberg & Lombardo (1999) / Expression sums (Fig. 3) use the weighting of correspondence analysis (CA) | Who does which house task? N = 1,744 counts; Kroonenberg & Lombardo (1999) / Correspondence analysis (CA) uses the same row and column masses (r, c) |
| 4B subtitle | Marginal-weighted matrix with Expression sums: Z = … | Marginal-weighted matrix (Z) with Expression sums: Z = … |
| 2D, middle | Reproduce classical correspondence analysis | Classical correspondence analysis (Fig. 4) |

7. Did you notice and use each new label in Part 1? Is any of them worse than before? "Same" in 4A line 2: the same as what, for a reader who sees only the figure?
8. Is the step now smooth, a small jump or a break? What remains: can a figure mark fix it, or only text? Give the smallest fix with exact wording.
9. Story verdict: linear (yes, mostly, no), confidence, weakest step, and the strongest argument against your verdict.

## B. Check of Figure 4's data and mathematics

This is the independent review that the project requires before a commit. Sources: `figure/fig4/extract_data.R`, `figure/fig4/make_figure4.py`, `figure/fig4/data/*.csv`, `figure/fig4/README.md`; `text/result/figure2.md` for the definitions; the package `../general_dual_simplex` (read only). Arithmetic on the CSV files in the shell, writing nothing, counts as read-only inspection.

10. Data: do the numbers drawn in 4A–B match the CSV files, and do the masses, expected counts and Pearson residuals follow from the counts? State which cells you recalculated.
11. Mathematics: derive or refute each statement. (a) Under Expression sums, `Z = √r √cᵀ + P/√N`, with `P` the Pearson residuals. (b) CA uses the same masses `r` and `c`. (c) CA principal coordinates equal the GDS coordinates `ψ`, `φ` after the constant first component, up to sign, as 4C says. Check the axis symbols and the scaling: 4C draws principal coordinates; is `ψ₂` in Figure 2D the same quantity, and is tasks ↔ ψ, arrangements ↔ φ correct in 4C–D? (d) Percentages of inertia on the axes. (e) `Ω M X = Σ` for the corners as drawn, in the coordinates drawn. (f) "If rows and columns were independent, √expected would be the Poisson SD of each count."
12. For each error: severity (must fix, should fix, minor), the evidence, and the fix. If you find none, say what you checked and what you could not check. Do not certify the counts against the original publication; nobody here has opened it.

At most 900 words for Part 2.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
