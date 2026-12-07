# Figure 3

Both Inkscape masters are 180 mm wide. Each panel has its own layer, with editable text and vector plot marks. The figure title and draft caption remain in the [PDF outline](reference/261207_figure3_outline_long.pdf).

| Layout | Editable master | Vector PDF | 600 dpi PNG |
| --- | --- | --- | --- |
| A and B on successive rows, as in the PDF outline | [SVG](figure3-long.svg) | [PDF](figure3-long.pdf) | [PNG](figure3-long.png) |
| A and B on the same row, with each panel's plots stacked within its column | [SVG](figure3-row.svg) | [PDF](figure3-row.pdf) | [PNG](figure3-row.png) |

Uniform, Expression and Landa use the same orange, green and blue hues as Figure 2E. A uses shade to distinguish expression bins within each scaling. In B, Unif. and Expr. abbreviate Uniform and Expression. The ∅ label denotes the noiseless control. Mul and NB denote multiplicative and negative binomial noise.

## Data and plot code

[extract_data.R](extract_data.R) and [render_plots.R](render_plots.R) extract the relevant plots from sections A–D of the [uploaded Rmd](reference/261130_figure3_revisit.Rmd). Each panel directory records the plot data and the package and archive provenance. Both SVGs use those same data.

The PDF uses noise level 1/4 for A's scaled-matrix plot and 1/16 for A's
standardized-matrix plot, B, and the two spectra in C. The corresponding
Rmd chunks (lines 171, 336, 512 and 678) filter 1/4. The extractor prints
comparisons for the two variance-share slices. A and the spectra in C
also include the noiseless control. The ratio in C and the errors in D
span all levels present in the archives. Each condition has 20 seeds.

- **A** shows feature variance shares by raw expression bin for the scaled and standardized matrices. Before refers to the raw matrix. Bins use the pooled raw-expression ranks of the included runs, following the Rmd.
- **B** shows signal and noise variance shares by bin and across bins. Before refers to the raw matrix. The points are individual seeds. The total variance includes the signal–noise covariance, so the stacks can differ from 100%.
- **C** shows mean normalized singular values for Expression and Landa, with min–max ribbons and a line at the true rank. The normalization divides each singular value by ‖Z‖²_F − 1. The ratio plot spans the full set of simulation noise levels and uses the raw and standardized spectra.
- **D** shows linear-scale RMSE for deconvolution and projection, with the same limits for both metrics within each factor. The W axes display RMSE in units of 10⁻⁴. Points in both C and D boxplots represent individual seeds.

The supplied archives include runs with Uniform, Expression, Landa and homoskedastic marginals. The draft compares the first three. Each panel's `package_commit.txt` records the archive versions and checksums. The commits that generated the simulation archives are unknown.

## Regenerate

Run from the repository root with the manuscript renv. Data extraction uses the same GeneralDualSimplex 0.44.0 build used for Figure 2E, available in `/tmp/gdslib` at render time. To reproduce the build, export
the package commit listed below from the adjacent package repository into
a temporary source directory and install it into a temporary R library
with `R CMD INSTALL -l`. Use that library as `GDS_LIB`. Rendering from the
saved panel inputs needs only the plotting packages.

```sh
OPENBLAS_NUM_THREADS=1 GDS_LIB=/tmp/gdslib \
  GDS_BUILD_COMMIT=18a2f2151b6d3601e033c3d10f96765259b34394 \
  Rscript figure/fig3/extract_data.R
Rscript figure/fig3/render_plots.R
python3 -B figure/fig3/assemble.py
for layout in long row; do
  inkscape "figure/fig3/figure3-$layout.svg" --export-type=pdf
  inkscape "figure/fig3/figure3-$layout.svg" --export-type=png --export-dpi=600
done
```

The assembler initializes each missing master. For an existing master it replaces the contents of the named plot groups and preserves their transforms, panel labels and legends. Save a numbered backup before refreshing a hand-edited master.
