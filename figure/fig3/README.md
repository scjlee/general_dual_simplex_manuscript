# Figure 3

Active review target: `figure3.png` (600 dpi). Editable master: `figure3.svg` (180 × 180 mm; restored from Figure 4 on 2026-12-21; data, SNR labels, noise-model order and Unscaled label matched to Figure 1 on 2026-12-23).

Caption draft (2026-12-27): `caption.md`.

The 180 mm-wide row layout is the current figure. Its [Inkscape master](figure3.svg)
has editable text, vector plot marks and one layer per panel. The current
exports are the [vector PDF](figure3.pdf) and [600 dpi PNG](figure3.png).
The [original PDF outline](../../data/reference/261207_figure3_outline_long.pdf)
preserves the draft caption. Superseded artwork is in Git history.

## Data and plot code

[extract_data.R](extract_data.R) and [render_plots.R](render_plots.R) adapt the
[uploaded Rmd](reference/261208_figure3_components.Rmd) to the figure's panel
sizes and styling. All plotted values come from
`/data/k3_simulation_balanced-population.rds`
(SHA-256 `1f68d68d4bbd4b267852ba4e992aa66ea9119a2d70eb79d3a8590a5570fe74ed`,
recorded with GeneralDualSimplex 0.49.0), the archive used for Figure 1. Each panel's
`package_commit.txt` records the archive checksum, recorded package version
and reader build. Panels D and E share the inputs and provenance in
`panelD/`. The simulation archive's generating commit is unknown.

- **A** shows feature variance shares for the scaled and marginal-weighted matrices
  at SNR 10 and in the noiseless control (∅). Unscaled refers to the observed matrix
  before scaling.
  Shades distinguish bins defined by pooled raw-expression ranks.
- **B** shows signal and noise variance shares at SNR 10, by raw expression bin
  and across bins, for the unscaled observed matrix and for `Z` under each scaling. Points represent individual seeds. The total variance
  includes the signal–noise covariance, so the stacks can differ from 100%.
  The upper strips abbreviate Poisson as Pois. and multiplicative noise as Mul.
- **C** shows separate scree plots for NB and multiplicative noise at SNR 10
  for Unscaled, Uniform, Empirical and Landa. Lines and ribbons show the seed mean
  and min–max, respectively. The vertical guide marks rank 3. The Unscaled curve first divides
  the singular values by the largest one, then divides components 2–10 by
  the sum of squares of all first-normalized values except the first.
  Marginal-weighted curves divide each singular value by ‖Z‖²_F − 1. The dashed
  Landa curve with open points nearly overlaps Empirical in both scree plots. The ratio plot shows σ₄ / σ₃ for the same four series across the noise sweep.
- **D** shows projection RMSE for Uniform, Empirical and Landa.
- **E** shows deconvolution RMSE for the same marginals as D.

The sweep in C–E shows nominal SNR ∞ for the noiseless control and 10⁴, 10³,
10², 10 and 1 for the perturbed conditions. Nominal SNR divides signal
variance by target noise variance. The archive records the reciprocal, as
defined under `FindGridPoint` in package `R/simulation.R` (0.49.0,
`69f2b577787720e0595f7cd17d2318c22e84a67e`). Each condition has 20 seeds.
Points in the boxplots represent individual seeds. Panels D and E share linear
limits within each factor.
The W axes display RMSE in units of 10⁻⁴. NB denotes negative binomial noise.

## Regenerate

Run from the repository root with the manuscript renv, which holds
GeneralDualSimplex 0.49.0. To use another build, install it into a temporary
R library, set `GDS_LIB` to that library and set `GDS_BUILD_COMMIT` to its commit.
Rendering from the saved panel inputs requires only the plotting packages.

```sh
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 \
  GDS_BUILD_COMMIT=69f2b577787720e0595f7cd17d2318c22e84a67e \
  Rscript figure/fig3/extract_data.R
Rscript figure/fig3/render_plots.R
python3 -B figure/fig3/assemble.py
inkscape figure/fig3/figure3.svg --export-type=pdf
inkscape figure/fig3/figure3.svg --export-type=png --export-dpi=600
```

The assembler replaces the contents of the row master's named plot groups
and preserves their transforms, panel labels and legends. Save a numbered
backup before refreshing a hand-edited master.
