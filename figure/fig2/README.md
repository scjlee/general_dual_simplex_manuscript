# Figure 2

Active review target: `figure2-cone-draft.svg` (180 × 206 mm; `3621cae`, identified by user on 2026-12-18 while the Option A1/A2 redesign is pending). Earlier promoted editable master on disk: `figure2.svg` (180 × 182 mm; `434e4b6`). Superseded comparison draft: `figure2-proposed.svg` (non-realizable Panel B; see `caption_notes_proposed.md`).

## Active cone-to-simplex draft (`figure2-cone-draft.*`)

- `figure2-cone-draft.svg` is the 180 × 206 mm 5-panel realizable cone-to-simplex draft (`c7101d0`, center boxes aligned in `3621cae`), with exports `figure2-cone-draft.pdf` and `figure2-cone-draft.png` (600 dpi).
- `make_fig2_cone_draft.py` generates the draft and `cone_draft_data.json`; `caption_notes_cone_draft.md` holds the draft caption and provenance (note: text references to `"Fig. 3"` predate the Figure 3 → Figure 4 renumbering in `8086faa`).
- Caution: `make_fig2_cone_draft.py` writes `figure2-cone-draft.svg` by default and writes `cone_draft_data.json` even when passed an alternate SVG path. Keep a numbered backup before regenerating if hand edits are applied.

## Earlier promoted master (`figure2.*`)

Promoted in `434e4b6` from the hand-edited `figure2-proposed` layout (seed-1000 Panel C inputs, split Panel 2A title from `7fb56d6`), replacing the 2026-12-10 redraw of `261209_figure2_draft.pdf`. The preceding A–E figure is preserved on `backup/figure2-pre-redesign-2026-12-10` at `da16c76fbb667d6393fb069df6d2061dd5eaa376`.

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
