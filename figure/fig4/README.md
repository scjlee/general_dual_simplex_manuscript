# Figure 4

Active review target and editable master: `figure4.svg` (180 × 180 mm; renumbered from Figure 3 in `8086faa`).

The 180 mm-wide row layout is the current figure. Its [Inkscape master](figure4.svg)
has editable text, vector plot marks and one layer per panel. The current
exports are the [vector PDF](figure4.pdf) and [600 dpi PNG](figure4.png).
The [original PDF outline](reference/261207_figure4_outline_long.pdf)
preserves the draft caption. The outline and uploaded Rmd retain the original
Figure 3 numbering in their contents. Superseded artwork is in Git history.

## Data and plot code

[extract_data.R](extract_data.R) and [render_plots.R](render_plots.R) adapt the
[uploaded Rmd](reference/261208_figure4_components.Rmd) to the figure's panel
sizes and styling. All plotted values come from
`/data/k3_simulation_balanced-population.rds`. Each panel's
`package_commit.txt` records the archive checksum, recorded package version
and reader build. Panels D and E share the inputs and provenance in
`panelD/`. The simulation archive's generating commit is unknown.

- **A** shows feature variance shares for the scaled and standardized matrices
  at SNR 10¹ and in the noiseless control (∅). Before refers to the raw matrix.
  Shades distinguish bins defined by pooled raw-expression ranks.
- **B** shows signal and noise variance shares at SNR 10¹, by raw expression bin
  and across bins. Points represent individual seeds. The total variance
  includes the signal–noise covariance, so the stacks can differ from 100%.
  The upper strips abbreviate Poisson as Pois. and multiplicative noise as Mul.
- **C** shows separate scree plots for NB and multiplicative noise at SNR 10¹
  for Raw, Uniform, Expression and Landa. Lines and ribbons show the seed mean
  and min–max, respectively. The vertical guide marks rank 3. The Raw curve first divides
  the singular values by the largest one, then divides components 2–10 by
  the sum of squares of all first-normalized values except the first.
  Standardized curves divide each singular value by ‖Z‖²_F − 1. The dashed
  Landa curve nearly overlaps Expression in both scree plots. The ratio plot shows σ₄ / σ₃ for the same four series across the noise sweep.
- **D** shows projection RMSE for Uniform, Expression and Landa.
- **E** shows deconvolution RMSE for the same marginals as D.

The sweep in C–E shows nominal SNR ∞ for the noiseless control and 10⁴, 10³,
10², 10¹ and 10⁰ for the perturbed conditions. Nominal SNR divides signal
variance by target noise variance. The archive records the reciprocal, as
defined under `FindGridPoint` in package `R/simulation.R` (0.47.0,
`337174d007a9205e0fc6368ead65c7e265eae340`). Each condition has 20 seeds.
Points in the boxplots represent individual seeds. Panels D and E share linear
limits within each factor.
The W axes display RMSE in units of 10⁻⁴. NB denotes negative binomial noise.
Uniform, Expression and Landa retain the Figure 2E palette.

## Regenerate

Run from the repository root with the manuscript renv. To reproduce the
reader, export the package commit below from the adjacent package
repository to a temporary source directory and use `R CMD INSTALL -l`
to install it into a temporary R library. Set `GDS_LIB` to that library.
Rendering from the saved panel inputs requires only the plotting packages.

```sh
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 GDS_LIB=/tmp/gds-mul-review-library \
  GDS_BUILD_COMMIT=337174d007a9205e0fc6368ead65c7e265eae340 \
  Rscript figure/fig4/extract_data.R
Rscript figure/fig4/render_plots.R
python3 -B figure/fig4/assemble.py
inkscape figure/fig4/figure4.svg --export-type=pdf
inkscape figure/fig4/figure4.svg --export-type=png --export-dpi=600
```

The assembler replaces the contents of the row master's named plot groups
and preserves their transforms, panel labels and legends. Save a numbered
backup before refreshing a hand-edited master.
