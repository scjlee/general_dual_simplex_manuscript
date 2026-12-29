# Figure 4

Active review target: `figure4.png` (600 dpi). Editable master: `figure4.svg` (180 × 174 mm; the ~185 mm limit needs a caption under 300 words). Vector export: `figure4.pdf`. Draft of 2026-12-24, revised 2026-12-25 (new Panel C), 2026-12-27 (corners refitted with coordinate descent) and 2026-12-28 (wording: marginals, Pearson residuals; `S_i·`, `R_i·` and a larger equation in C; then four panels: the map without corners is gone, C gives the coordinates, and the map with corners is D). The current version, including the coordinates in C, was checked against the counts by GPT-6.3-Astra on 2026-12-28 without mathematical or plotting errors (`artifact/handoff/20261228-1745_astra_fig4_four-panel_review_response.md`). An earlier four-panel version was checked by GPT-6.3-Astra and Gemini 4 Neon on 2026-12-24; the fit was not rerun and the counts were not checked against the original publication (`artifact/handoff/20261224-0600_committee_fig1-4_flow3_response.md`).

Caption draft (2026-12-28): `caption.md`.

Message: CA draws the map; GDS finds its corners (`artifact/decisions.md`, 2026-12-23 and 2026-12-24). The figure does not argue that Empirical marginals are the best choice for counts.

- **A:** `housetasks` counts (13 tasks × 4 performers, n = 1,744; column `arrangement` in `data/`) with row marginals `r` and column marginals `c` (sums divided by n; the masses of CA).
- **B:** counts expected under independence (`n r_i c_j`) and Pearson residuals. The matrix shows Pearson residuals. The grey note defines the standardized Pearson residual as Pearson residual / `√n`, which is the residual of the proportions `P = V/n` that CA analyzes. Some statistics texts and R (`chisq.test()$stdres`) use "standardized (Pearson) residual" for another quantity, `(O − E) / √(E (1 − r_i)(1 − c_j))`, so keep the definition in the figure and caption. The user takes "standardized" from Greenacre's textbook and will cite it in the main text. According to the user, the book uses neither "Pearson residuals" nor "standardized Pearson residuals": the combined term is ours, so cite the book only for "standardized" (book not opened here). Task names between the matrices belong to both. Both count matrices share one grey scale (0–160); residual colours are symmetric (±21).
- **C:** `Z` (Figure 2B) as the independent part plus the components `i = 2…k`. The sum equals the standardized Pearson residuals when `k` is the rank of `Z` (4 for this table); with the fitted `k = 3` it holds the two leading components. `S_i·` and `R_i·` are rows of `S` and `R` (one entry per task and per performer), so each component is `σ_i S_i·ᵀ R_i·`; this replaces `s_i r_iᵀ`, where `r_i` looked like a row marginal. The equation is set at 10 pt (∑ at 14 pt) at the user's request, above the 7 pt maximum of the artwork guide. `n` is the total count here but the number of samples in Figure 2. Equation, wording and caption checked by GPT-6.3-Astra on 2026-12-28 without mathematical errors, including the standardized Pearson residual; it prefers "scaled" to "standardized".
- **C, coordinates:** (the artwork writes `diag(√r)⁻¹` for `D_r^{-1/2}`, as in Figure 2) coordinate `i` is `σ_i D_r^{-1/2} S_i·ᵀ` for tasks (`V_ss Ψ_i·ᵀ`) and `σ_i D_c^{-1/2} R_i·ᵀ` for performers (`V_fsᵀ Φ_i·ᵀ`). It is 1 for `i = 1`. For `i ≥ 2` it is the principal coordinate of CA on axis `i − 1`, up to sign (the singular values are distinct here); this needs Empirical marginals. It is exact for each axis, also at `k = 3`. Classical CA and GDS agree to 2e-15 (`data/coordinates.csv`), as the algebra requires: an identity, not a test. The CA formula is the usual textbook one, written from memory: compare it with Greenacre's book.
- **D:** the only map, in these coordinates; the axis labels name both (GDS coordinate 2 = CA axis 1). Corners are fitted by GDS (`k = 3`, coordinate descent as in Figures 1, 3 and 5, seed 1, up to 100,000 updates; stops by itself after 35,570). Points are drawn above the open corner circles.

## For the caption

- Panel C: at `k = 3` the equation is an approximation for this table.
- Panel D: corners with the same number belong to the same component (`Ω D X ≈ Σ`; this solver fits the link softly, largest error 0.056 against singular values 1, 0.74 and 0.67); the figure no longer says so.
- The third CA axis (11.4% of inertia) is not shown. It holds 89% of the squared distance of Alternating from the average and 88% of that of Official.
- The fit is approximate: Repairs lies outside the triangle (share −0.11 for corner 1). Laundry and Holidays (−0.03) and Tidying (−0.01) are slightly outside. In the performer map, Wife (−0.06 for corner 2) and Husband (−0.05 for corner 1) lie outside, because the corners are slightly inside the performers.
- 49 of 50 random starts gave the same corners in both maps (within 0.001); the other one did not stop within 100,000 updates and has a far higher loss (1.90 against 0.0056; `figure4_components.Rmd`). With the default of 10,000 updates no start reaches the stopping rule. The positivity solver, used until 2026-12-27, puts the task corners within 0.04 and the performer corners within 0.14 of these.
- The counts follow `factoextra::housetasks`, with "Breakfeast" and "Main_meal" corrected. The `ade4` documentation gives Kroonenberg & Lombardo (1999), *Multivariate Behavioral Research* 34, 367–396, as the source. Their abstract describes the example as the division of household tasks between recently married couples (seen only in a search summary). The survey is probably that of Thiessen, Rohlinger & Blasius (1994), in Greenacre & Blasius (eds.), *Correspondence Analysis in the Social Sciences*, 267–280. Neither text has been opened: check the counts and what one count means before submission.

## Rebuild

```sh
Rscript figure/fig4/extract_data.R          # writes data/*.csv
Rscript -e 'rmarkdown::render("figure/fig4/figure4_components.Rmd")'   # step-by-step recalculation, checked against data/*.csv
python3 -B figure/fig4/make_figure4.py out/figure4_new.svg
```

`make_figure4.py` never overwrites an existing file. After hand edits, copy only the changed groups into `figure4.svg`. Subscripts outside the equation are about 4 pt; all other text except the equation in C is 5–7 pt.
