# Main Figure 1 layout

The assembled master and its current exports are in [figure/fig1](../../).
The files in this directory record the approved layout before promotion.

The page is 180 × 178.1 mm. A sits beside B and C. B is a two-row table above
C. C and D each span 74 mm. The 54.6 mm B table aligns “model” with “Variance relation.” D and E share the second row, and F and G
each have a 32.8 mm plot row. C and D each contain two 36 × 36 mm plots with a 2 mm gap.
The W axis shows RMSE in units of 10⁻⁴.

A uses four compact processing boxes, an open input group, and a dashed
box around W and H.
Follow the arrows across the top, down, then back across the bottom. The
linked simplex panels sit below it.
The matrix tiles, clouds and trajectories are illustrative.

## Plotting data

The row layout uses noise level 1/16 for the fixed-level comparisons in
E-left, F and G. C, D and E-right show the full noise-level sweeps. The F
histogram reports each bin as a percent of the pooled noiseless features. Its
x coordinate is log₁₀(1 + raw mean expression). F and G omit Normal seeds 2, 16, 19 and
20 from both stages because their saved post-scaling variance shares are
missing. The other noise models use all 20 seeds at 1/16. The saved plot
inputs and per-panel provenance are beside the generated SVGs. See the
[first revised layout](../README.md) for the formulas and archive checksum.
Its omission counts and numerical summaries describe the earlier 1/4 plots.
At 1/16, G's per-run signal-plus-noise sums span 99.70% to 100.63% after
rounding the upper bound up. This is calculated from the `by-bin` entry of
`panelG/input_data.rds`. The stacks leave out covariance.

## Final artwork

Use the vector PDF for submission and the SVG as the editable master. The
PDF is RGB and embeds 5–7 pt sans-serif text. The PNG is a 600 dpi preview.
The supplied NRJ guide allows about 210 mm at 180 mm width for original
research with a caption under 150 words. The [caption draft](caption.md)
fits that category.

## Re-render from the repository root

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/revised/row-layout/render_plots.R
python figure/fig1/revised/row-layout/assemble_layout.py
inkscape figure/fig1/figure1.svg --export-type=pdf
inkscape figure/fig1/figure1.svg --export-type=png --export-dpi=600
```

The assembler creates the alternate master from the first revised SVG and
its panel groups. On later runs it refreshes only the named plot groups.
Save a numbered backup before regenerating a hand-edited master.
