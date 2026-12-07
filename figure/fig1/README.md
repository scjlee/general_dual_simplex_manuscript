# Figure 1

The [December 7 revision](revision/README.md) has two layouts based on the
new outline. The earlier layout and its comparison are documented below.

The main figure uses the current simulation archive and noise level 1/16 for
the fixed-level examples. The artwork is 180 × 178.1 mm.

- [Editable master](figure1.svg) contains the A and B schematics, the plot
  placements, and the generated C–G plots.
- [Submission PDF](figure1.pdf), [PNG preview](figure1.png), and
  [caption draft](caption.md) accompany the master.
- [Archive comparison](comparison/README-gm3.md) covers the current and earlier
  GM3 simulations at the shared example level 1/4. Open the
  [side-by-side preview](comparison/figure1-gm3-comparison.png) or either vector
  copy.
- [R Markdown source](figure1_components.Rmd) defines the plots.
  Each panel directory contains its generated SVGs, plotted inputs, and
  package provenance. The [draft outline](reference/outline.pdf) and
  [artwork guide](reference/artwork-guide.pdf) record the design requirements.

## Plotting data

The main figure reads
`/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds`
with SHA-256
`0c840c222231000de9f2b5c3ae6c54376472178320fc71df6fdb274c7de909fb`.
The archive's generating commit is unknown. Panel provenance records the
installed reader and local package checkout at render time. The archived
generator paths resolve on `backup/figure1-pre-cleanup-2026-12-03`.

E-left, F and G use 1/16 for the fixed perturbed examples. C, D and E-right
show the full sweeps. F and G exclude Normal seeds 2, 16, 19 and 20 from both
stages because their saved post-scaling variance shares are missing. The
other noise models use all 20 seeds at 1/16. The F histogram pools the
noiseless feature means across 20 seeds. G omits covariance. Its per-run
signal-plus-noise sums span 99.70% to 100.63%, with the upper bound rounded
up, from `panelG/input_data.rds` (the `by-bin` entry).

## Re-render from the repository root

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R
python figure/fig1/assemble_layout.py
inkscape figure/fig1/figure1.svg --export-type=pdf
inkscape figure/fig1/figure1.svg --export-type=png --export-dpi=600
```

The assembler refreshes the named plot groups in the checked-in master while
preserving the panel placement and schematics. Save a numbered backup before
refreshing a hand-edited master. Earlier layouts and source files are
available on `backup/figure1-pre-cleanup-2026-12-03`. Its parent,
`b9e5485`, still contains the two simplified layouts.
