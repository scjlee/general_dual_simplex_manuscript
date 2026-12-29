# Supplementary Figure 2S

Active review target: `figure2S.png` (600 dpi). Editable master: `figure2S.svg` (180 × 180 mm; panels follow Figure 3; data and labels refreshed on 2026-12-23).

[Editable SVG](figure2S.svg) · [Vector PDF](figure2S.pdf) · [600 dpi PNG](figure2S.png)

## Caption draft

Homoskedastic and quadratic variance function (QVF) marginal scaling in the
rank-3 balanced-population simulation, with Empirical scaling as the
reference. The panels follow Figure 3.

- **A** shows feature variance shares before scaling and after scaling or
  standardization. The shades mark bins formed from pooled raw-expression
  ranks across the three scaling series. The pooled rule can split tied
  ranks at a bin boundary. The perturbed conditions use nominal SNR 10.
  The ∅ symbol marks the noiseless control.
- **B** gives the signal and noise shares of observed variance at nominal
  SNR 10, by raw-expression bin and pooled across bins. Points show
  individual seeds. Covariance contributes to observed variance, so the
  signal and noise shares can sum to a value other than 100%. The
  Homoskedastic and Unscaled shares coincide in the marginal-weighted plot in A
  and in both plots in B.
- **C** shows NB and Normal scree plots at nominal SNR 10, and the ratio
  σ₄ / σ₃ over the SNR sweep for Normal, Poisson, NB and Mul, with the
  noiseless control.
  The scree curves show seed means with min–max ribbons and a vertical guide
  at rank 3. The dashed Unscaled curve with open points marks the overlap with
  Homoskedastic. The dotted QVF curve with open points distinguishes it
  from the nearby Empirical curve. The spectra use the normalization
  described for Figure 3C.
  For NB and Normal, QVF selected β = 0 (Landa Poisson bi-whitening) except
  for NB at SNR 1, where 15 of 20 fits chose β = 0.05.
- **D** shows projection RMSE. **E** shows deconvolution RMSE. Within each
  factor, D and E share an axis scale. W RMSE is shown in units of 10⁻⁴.

Nominal SNR is the reciprocal of the archived target noise-to-signal variance
ratio. The sweep uses ∞, 10⁴, 10³, 10², 10 and 1. NB denotes negative
binomial noise and Mul denotes multiplicative noise. Each archived condition
contains 20 seeds. Boxplot points represent individual seeds. The noiseless QVF runs used the package's
fallback to Empirical marginals (package option `"expression"`).

## Data and regeneration

All panels use `/data/k3_simulation_balanced-population_homo_QVF.rds` for
Homoskedastic and QVF and `/data/k3_simulation_balanced-population.rds`
for the matched Empirical runs, both recorded with GeneralDualSimplex 0.49.0. The Unscaled curves and bars use
observations from the Homoskedastic runs. Panels D and E share the archived
evaluation inputs. Each panel's
`package_commit.txt` records the archive checksum, archived package version
and reader build. The archives' generating commits are unknown.

The QVF observations in the caption come from
`result$state$scaling$params$qvf$beta` in the supplied archive. For the
interpretation of β = 0, the noiseless fallback and the Homoskedastic
standardization, see the `ScaleDSO` documentation in package
`R/dso-scaling.R` at version 0.49.0, commit
`69f2b577787720e0595f7cd17d2318c22e84a67e`. The review
record is in `artifact/handoff/20261214-0434_claude_figure2S_review_response.md`.

Run from the repository root with the manuscript renv, as in the
[Figure 3 instructions](../fig3/README.md). Rendering from the saved panel
inputs requires only the plotting packages.

```sh
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 \
  GDS_BUILD_COMMIT=69f2b577787720e0595f7cd17d2318c22e84a67e \
  Rscript figure/fig3/extract_data.R --supplement
Rscript figure/fig3/render_plots.R --supplement
python3 -B figure/fig3/assemble.py --supplement
inkscape figure/fig2S/figure2S.svg --export-type=pdf
inkscape figure/fig2S/figure2S.svg --export-type=png --export-dpi=600
```

The assembler refreshes the named plot groups in the SVG master. The
normalization and nominal SNR calibration follow [Figure 3](../fig3/README.md).
