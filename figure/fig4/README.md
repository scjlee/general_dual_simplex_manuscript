# Figure 4

Active review target: `figure4.png` (600 dpi). Editable master: `figure4.svg` (180 × 153 mm). Vector export: `figure4.pdf`. Draft of 2026-12-24, revised 2026-12-25 (new Panel C; the maps are now D and E). Data and mathematics of the four-panel version checked by Codex GPT-6.3-Astra and Gemini 4 Neon without errors; the fit was not rerun and the counts were not checked against the original publication (`artifact/handoff/20261224-0600_committee_fig1-4_flow3_response.md`).

Caption draft (2026-12-27): `caption.md`.

Message: CA draws the map; GDS finds its corners (`artifact/decisions.md`, 2026-12-23 and 2026-12-24). The figure does not argue that Expression sums are the best choice for counts.

- **A:** `housetasks` counts (13 tasks × 4 performers, n = 1,744; column `arrangement` in `data/`) with row masses `r` and column masses `c` (sums divided by n).
- **B:** counts expected under independence (`n r_i c_j`) and Pearson residuals. The subtitle gives the residuals of CA for the proportions `P = V/n`, which are the Pearson residuals divided by `√n`. Both count matrices share one grey scale (0–160); residual colours are symmetric (±21).
- **C:** `Z` (Figure 2B) as the independent part plus the components `i = 2…k`. The sum equals the Pearson residuals / `√n` when `k` is the rank of `Z` (4 for this table); with the fitted `k = 3` it holds the two leading components. `r_i` is a right singular vector, not a row mass (new SVD notation is planned, `todo.md`). `n` is the total count here but the number of samples in Figure 2. This form has not had an independent review.
- **D:** principal coordinates. Classical CA and GDS with Expression sums agree to 2e-15 (`data/coordinates.csv`), as the algebra requires, so one set of points is drawn.
- **E:** the same points with the corners fitted by GDS (`k = 3`, positivity solver, seed 1). Points are drawn above the open corner circles.

## For the caption

- Panel C: at `k = 3` the equation is an approximation for this table.
- Panel E: corners with the same number belong to the same component (`Ω M X = Σ`); the figure no longer says so.
- The third CA axis (11.4% of inertia) is not shown. It holds 89% of the squared distance of Alternating from the average and 88% of that of Official.
- The fit is approximate: Repairs lies outside the triangle (share −0.11 for corner 1). Laundry and Holidays are slightly outside (−0.03).
- 50 random starts gave the same corners with this solver; coordinate descent did not always agree (`artifact/decisions.md`, 2026-12-23).
- The counts follow `factoextra::housetasks`, with "Breakfeast" and "Main_meal" corrected. The `ade4` documentation gives Kroonenberg & Lombardo (1999), *Multivariate Behavioral Research* 34, 367–396, as the source. Their abstract describes the example as the division of household tasks between recently married couples (seen only in a search summary). The survey is probably that of Thiessen, Rohlinger & Blasius (1994), in Greenacre & Blasius (eds.), *Correspondence Analysis in the Social Sciences*, 267–280. Neither text has been opened: check the counts and what one count means before submission.

## Rebuild

```sh
Rscript figure/fig4/extract_data.R          # writes data/*.csv
python3 -B figure/fig4/make_figure4.py out/figure4_new.svg
```

`make_figure4.py` never overwrites an existing file. After hand edits, copy only the changed groups into `figure4.svg`. Subscripts are about 4 pt; all other text is 5–7 pt.
