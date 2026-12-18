# Figure 1

Active review target and editable master: `figure1.svg` (180 × 151 mm; promoted in `f314175`).

The main figure is 180 × 151 mm. Panels D and E share one row. The
nominal SNR values appear as powers of ten, with ∞ for the noiseless
control. Panel A's matrix tiles are illustrative.

- [Editable SVG](figure1.svg)
- [Vector PDF](figure1.pdf)
- [600 dpi PNG](figure1.png)
- [Caption](caption.md)
- [Design sketch](reference/261207_figure1_outline_long.pdf) and
  [artwork guide](reference/artwork-guide.pdf)

## Data

The plots use uniform marginals from
`/data/k3_simulation_balanced-population.rds`
(SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772`).
The archive records GeneralDualSimplex 0.47.0. Its generating commit is
unknown. Each panel directory holds the plotted data and records the
package checkout, installed reader and version in the archive. The checkout
was `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89` (0.47.0). Rendering used
the installed version 0.38.0, whose source commit is unavailable in its metadata.

B, C and D-right show all five perturbed levels and the noiseless control.
D-left, E and F use SNR 10¹ for the perturbed examples. SNR 10¹ is the reciprocal of the archived noise level
10⁻¹, which is closest to the former 1/16 on a log scale. D-left overlays the
raw and scaled spectra.
Nominal SNR divides signal variance by target noise variance. The archive
records the reciprocal, as defined under `FindGridPoint` in package
`R/simulation.R` (0.47.0, `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`).

The rank-plot cutoff and means above it were checked against
`panelE/input_data.rds` (entry `rank`). At SNR 10¹, the paired
variance-share filter excludes Normal seeds 2, 16, 19 and 20 from E and F
because their post-scaling shares are missing. See the `rank` entry and
`panelF/input_data.rds` (entry `by-bin`) for the plotted replicates.

## Render from the repository root

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R
python figure/fig1/assemble_layout.py
inkscape figure/fig1/figure1.svg --export-type=pdf
inkscape figure/fig1/figure1.svg --export-type=png --export-dpi=600
```

[The R Markdown source](figure1_components.Rmd) defines the plots and renders
D-left from [the saved raw and scaled spectra](panelD/standalone/spectra.rds).
The assembler refreshes only the named plot groups in the editable master.
Save a numbered backup before refreshing a hand-edited SVG.

## Previous versions

Commit `8361332` contains both versions from before the scree overlay became
the main figure.

The long layout, earlier Figure 1 and its archive comparison are available
on `backup/figure1-pre-promotion-2026-12-09` at
`2430ea30948b98da90d8d2197e72ba126c3def9e`.
