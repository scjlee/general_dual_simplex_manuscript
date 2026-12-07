# Revised Figure 1

| Layout | Editable master | Vector PDF | 600 dpi PNG |
| --- | --- | --- | --- |
| PDF outline, with D and E on separate rows | [SVG](figure1-long.svg) | [PDF](figure1-long.pdf) | [PNG](figure1-long.png) |
| D and E on one row | [SVG](figure1-row.svg) | [PDF](figure1-row.pdf) | [PNG](figure1-row.png) |

Both figures are 180 mm wide. The [caption draft](caption.md) applies to both.
The [revised sketch](reference/261207_figure1_outline_long.pdf) specifies the
panel order. Panel A uses illustrative matrix tiles. The PDF sketch's title
and caption sit outside the artboard.

## Data and rendering

The plots use uniform marginals from
`/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds`
(SHA-256 `0c840c222231000de9f2b5c3ae6c54376472178320fc71df6fdb274c7de909fb`).
The supplied archive's generating commit is unknown. Each panel directory
holds the exact data supplied to the plot and records the local package
checkout and installed version at render time. The checkout was
`43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89` (0.47.0). Rendering used the
installed version 0.38.0, whose source commit is unavailable in its metadata.
The two layouts use the same plot inputs. Separate device widths preserve
type size in the one-row version.

The rank plot's display cutoff and the means above it were checked against
`long/panelE/input_data.rds` (entry `rank`). The plot inputs match the
earlier figure's `panelF/input_data.rds` (entry `rank`) at backup commit
`aa77b18bf00aeadec9a1335700362f6c72491e8b`.

Run from the repository root:

```sh
OPENBLAS_NUM_THREADS=1 Rscript figure/fig1/render_plots.R --revised
python figure/fig1/revision/assemble.py
for layout in long row; do
  inkscape "figure/fig1/revision/figure1-$layout.svg" --export-type=pdf
  inkscape "figure/fig1/revision/figure1-$layout.svg" --export-type=png --export-dpi=600
done
```

The assembler initializes the layout if the master is absent. Otherwise
it replaces only the named plot groups. Save a numbered backup before
refreshing a hand-edited SVG.

The previous figure and its comparison are checkpointed on
`backup/figure1-pre-revision-2026-12-07` at
`aa77b18bf00aeadec9a1335700362f6c72491e8b`.
