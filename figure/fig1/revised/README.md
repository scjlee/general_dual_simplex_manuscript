# Revised Figure 1

The [alternate row layout](row-layout/README.md) puts A–C and D–E together
and gives F and G a row each.

Open `figure1.svg` in Inkscape. It is the editable 180 × 200 mm master.
`figure1.pdf` and `figure1.png` (600 dpi) are previews. The panel order follows
page 2 of the supplied `overall_figures_outline_long.pdf`. The new R Markdown
and its HTML gallery contain all eleven plotted components, the workflow
schematic and the noise table. The previous Figure 1 is backed up locally on
`backup/figure1-2026-11-29` at `14e9f50`.

## Re-render from the repository root

```sh
python figure/fig1/revised/assemble_figure1.py --prepare
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/revised/render.R
python figure/fig1/revised/assemble_figure1.py
inkscape figure/fig1/revised/figure1.svg --export-type=pdf
inkscape figure/fig1/revised/figure1.svg --export-type=png --export-dpi=600
python figure/fig1/revised/verify.py
```

The assembler refreshes the named plot groups. Keep a numbered copy of the
master before updating a hand-edited SVG. Each plot's export size and initial
position are in `plot-slots.csv`. The R Markdown saves compact plotted inputs
and provenance alongside the generated SVGs.

## Caption notes

All simulation plots use the uniform-marginal runs from
`/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds`.
The input SHA-256 is
`0c840c222231000de9f2b5c3ae6c54376472178320fc71df6fdb274c7de909fb`.
The archive's generating commit is unknown. The render used the installed
GeneralDualSimplex 0.38.0 reader. The package checkout was
`4a580a0874a99dafd44ce7df832478d8120ddf65` with clean `R/` and `src/`
when the scripts ran.

- **A.** The DualSimplex workflow reuses the existing artwork. The estimates
  block uses the illustrative W and H tiles from the earlier panel B schematic.
  Matrices, clouds and trajectories are illustrative.
- **B.** Nominal variance functions for the noise models. ‡ Normal noise is
  clipped to keep the observations nonnegative.
- **C–D.** Deconvolution and oracle projection RMSE for W and H from the
  saved `rmse` and `oracle_rmse` evaluations. The two plots for each
  factor share a y scale. The ∅ facet contains the noiseless runs.
- **E.** The left plot shows the source Rmd's normalized spectrum for the
  noiseless runs and noise level 1/4. The point and line show the mean and the
  ribbon shows the range. Normalization divides the saved singular values by
  the squared Frobenius norm of the biwhitened matrix minus one. The right plot
  compares σ₄ / σ₃ from an SVD of the observed active matrix before scaling
  with the saved biwhitened projection ratio after scaling.
- **F.** The expression histogram pools noiseless feature means across 20 seeds
  and plots `log10(1 + mean)`. Its green bands meet at the pooled one-third and
  two-thirds quantiles. These pooled thresholds give continuous bands. The variance-share
  plots use the original within-run rank thirds and noise level 1/4 with the noiseless baseline. The rank
  points show means and the ribbons show ranges. The plot clips at the
  noiseless 99.9th percentile as in the source Rmd. The greens in the
  histogram match the “Before” bars from low (light) to high (dark).
- **G.** Signal and noise variance shares by expression bin and in total at
  noise level 1/4. The stacks omit the covariance term. Signal plus noise ranges from
  99.51% to 113.35% across individual runs, and the Normal After stack averages
  101.15%. Calculated from `panelG/input_data.rds`, entries `by-bin` and `total`,
  for this archive and render.

The F and G before/after summaries use paired complete runs. At level 1/4 the
archive has nonfinite post-scaling variance shares for Normal seeds 2, 16,
19 and 20, Poisson seed 16 and NB seed 2. Both stages use 16 Normal, 19 Poisson,
19 NB and 20 Mul runs. F also uses 20 noiseless runs. The cause of the missing
shares remains open. The report's final output lists the omitted runs. See the `rank` table in
`panelF/input_data.rds` and the `by-bin` table in `panelG/input_data.rds`.
