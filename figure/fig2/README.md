# Figure 2

Redrawn from the supplied 2026-12-10 draft (`261209_figure2_draft.pdf`). The
preceding A–E figure is preserved on `backup/figure2-pre-redesign-2026-12-10`
at `da16c76fbb667d6393fb069df6d2061dd5eaa376`.

- `figure2.svg` is the 180 mm-wide Inkscape master. Text, points, axes,
  triangles and workflow boxes are editable.
- `figure2.png` is the 600 dpi export and `figure2.pdf` is the vector export.
- `make_fig2.py` draws panels A–D. A and B reuse the Figure 1A schematic
  geometry. D uses the illustrative matrices from `schematic.py`.
  `input_data.json` records those schematic inputs.
- `panelC/project.R` reads the noiseless seed-1 run and computes CA
  coordinates. `panelC/coordinates.csv` contains the points and vertices
  used in the SVG, and `panelC/marginals.csv` contains the target marginals.
  `panelC/package_commit.txt` records the package and archive provenance.
- `caption_notes.md` contains the draft caption.
- `panelA/`, `panelB/` and `panelE/` retain the earlier standalone drafts
  and empirical trend.

To render a fresh proof using the saved coordinates, run from the root:

```sh
python3 -B figure/fig2/make_fig2.py /tmp/figure2-proof.svg
```

To recompute Panel C, run `Rscript figure/fig2/panelC/project.R` with
GeneralDualSimplex 0.47.0 built from
`337174d007a9205e0fc6368ead65c7e265eae340`. Set `GDS_LIB` if that build
is outside the project library and set `GDS_BUILD_COMMIT` to record its commit.
The source archive is `/data/k3_simulation_balanced-population.rds`.

Keep `figure2.svg` as the master after hand edits. Export that file with
Inkscape at 600 dpi for PNG and as vector artwork for PDF.
