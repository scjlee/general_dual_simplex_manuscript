# Figure 1 archive comparison

In the [side-by-side preview](figure1-gm3-comparison.png), the left copy uses
the current coordinate-optimization archive. The right copy
uses the supplied BK archive from the earlier GM3 simulation. Both use the main
Figure 1 layout. Spectrum and variance-share examples use the shared perturbed
level 1/4. The main Figure 1 uses 1/16 for its examples.

C, D and E-right show each archive's own sweep. The levels are 0, 1/64,
1/16, 1/4 and 1 in the current archive and 0, 1/4, 1/2, 1 and 2 in GM3
(`ratio` entries of `panelE/input_data.rds`). Check the axis scales and
tick levels when comparing panels. At 1/4, F and G use all 20 paired seeds
per model for GM3. The current comparison uses 16 Normal, 19 Poisson, 19 NB
and 20 Mul seeds. These counts come from the `by-bin` tables in each
`panelG/input_data.rds`. The histogram in F shows the percent of
pooled noiseless features per bin, and its x coordinate is log₁₀(1 + raw mean
expression). Each archive determines its own pooled colour cutoffs.

Both renders use the uniform-marginal runs and the same formulas. This is a
comparison of the supplied archives. The archived sweeps and simulation
inputs differ. Plotted inputs and package provenance are saved beside each
copy's panel SVGs. The archives' generating commits are unknown. The GM3 archive checksum
matches the archive used for the November 24 coordinate-optimization
render in commit `5b0a84e`.

The comparisons read the archives with installed GeneralDualSimplex 0.38.0.
The package commit in each provenance file identifies the local source
checkout at rendering. The installed reader and source checkout have
different versions. In G, stacks omit covariance. In the current comparison
one Normal After run reaches 113.35% when signal and noise shares are summed
(`gm3` and `current-matched` inputs are separate, and this value comes from
`current-matched/panelG/input_data.rds`, entry `by-bin`).

| Archive | SHA-256 |
|---|---|
| `/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds` | `0c840c222231000de9f2b5c3ae6c54376472178320fc71df6fdb274c7de909fb` |
| `/data/BK_k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds` | `125defdbbb53c2118d100679ab79b9b60f9a440da84cfc08822bff54ece4bf05` |

Render from the repository root.

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R --gm3
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R --matched-current
python figure/fig1/assemble_layout.py --comparison gm3
python figure/fig1/assemble_layout.py --comparison current-matched
inkscape figure/fig1/comparison/gm3/figure1-gm3.svg --export-type=pdf
inkscape figure/fig1/comparison/current-matched/figure1-current-matched.svg --export-type=pdf
inkscape figure/fig1/comparison/gm3/figure1-gm3.svg --export-type=png --export-dpi=600
inkscape figure/fig1/comparison/current-matched/figure1-current-matched.svg --export-type=png --export-dpi=600
inkscape figure/fig1/comparison/figure1-gm3-comparison.svg --export-type=png --export-dpi=260
```
