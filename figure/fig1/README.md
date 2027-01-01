# Figure 1

Active review target: `figure1.png` (600 dpi). Editable master: `figure1.svg` (180 × 151 mm).

Panel A shows DualSimplex as two pictures (uniformly scaled matrix, subspace); the user promoted this version on 2026-12-24.
The grey bars are the row and column sums of the drawn matrix, which is `V_obs` of Panel A scaled to uniform marginals.

Alternative: `figure1_alt1A.svg` (with PDF and PNG) is the previous main figure, with DualSimplex as a text box. It differs only
in Panel A. The two files swapped names on 2026-12-24. Edits to Panels B–F go into `figure1.svg`; the alternative is not kept up to date.

The main figure is 180 × 151 mm. Panels D and E share one row. The
SNR values appear as powers of ten from 10⁴ to 10², with 10 and 1 at the lower
levels and ∞ for the noiseless control. Panel A's matrix tiles are illustrative.

- [Editable SVG](figure1.svg)
- [Vector PDF](figure1.pdf)
- [600 dpi PNG](figure1.png)
- [Caption](caption.md)
- [Design sketch](../../data/reference/261207_figure1_outline_long.pdf) and
  [artwork guide](../../data/reference/NRJs-guide-to-preparing-final-artwork.pdf)

## Data

The plots use uniform marginals from
`/data/k3_simulation_balanced-population.rds`
(SHA-256 `1f68d68d4bbd4b267852ba4e992aa66ea9119a2d70eb79d3a8590a5570fe74ed`).
The archive records GeneralDualSimplex 0.49.0. Its generating commit is
unknown. Each panel directory holds the plotted data and records the
package checkout, installed reader and version in the archive. The checkout
was `69f2b577787720e0595f7cd17d2318c22e84a67e` (0.49.0), matching the installed
version 0.49.0 in `renv.lock`.

B, C and D-right show all five perturbed levels and the noiseless control.
D-left, E and F use SNR 10 for the perturbed examples. SNR 10 is the reciprocal of the archived noise level
10⁻¹, which is closest to the former 1/16 on a log scale. D-left overlays the
raw and scaled spectra.
Target SNR divides signal variance by target noise variance. The archive
records the reciprocal, as defined under `FindGridPoint` in package
`R/simulation.R` (0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`).

The rank-plot cutoff and means above it were checked against
`panelE/input_data.rds` (entry `rank`). E and F use all
20 seeds per condition. In Normal seeds 2, 16, 19 and 20, clipping set one
feature to zero in every sample. Scaling drops that feature, and E and F omit it.
Figure 3 treats these features the same way.

## Render from the repository root

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R
python figure/fig1/assemble_layout.py E F
inkscape figure/fig1/figure1.svg --export-type=pdf
inkscape figure/fig1/figure1.svg --export-type=png --export-dpi=600
```

[The R Markdown source](figure1_components.Rmd) defines the plots and renders
D-left from [the saved raw and scaled spectra](panelD/standalone/spectra.rds).
The assembler refreshes only the named plot groups in the editable master, limited
to the panels given as arguments. Panel D holds hand-placed legends ("Unscaled",
"Uniformly scaled") that refreshing D would overwrite.
Save a numbered backup before refreshing a hand-edited SVG.

## Previous versions

Commit `8361332` contains both versions from before the scree overlay became
the main figure.

The long layout, earlier Figure 1 and its archive comparison are available
on `backup/figure1-pre-promotion-2026-12-09` at
`2430ea30948b98da90d8d2197e72ba126c3def9e`.
