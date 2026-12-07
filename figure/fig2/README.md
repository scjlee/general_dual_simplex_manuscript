# Figure 2

Concept figure, drawn from the user's draft of 2026-11-30
(`figure2_outline_long.pdf`, page 2). The previous working draft (separate
panels a and b, 2026-11-19) is kept on branch `backup/figure2-2026-11-30`.

| File | Role |
|---|---|
| `figure2.svg` | Master, 180 mm wide, panels A–E in Inkscape layers |
| `figure2.pdf`, `figure2.png` | Previews (PNG at 600 dpi) |
| `make_fig2.py` | Generator; imports `schematic.py` |
| `input_data.json`, `package_commit.txt` | Illustrative values and package state |
| `caption_notes.md` | Draft caption and the origin of every illustrative value |
| `panelE/` | E empirical trend: `empirical_trend.R` (from the user's 261201_figure2.Rmd), its outputs `binned.csv`, `trend.csv` and `package_commit.txt` |

Run once from the repository root, before any hand edit:

```sh
python3 -B figure/fig2/make_fig2.py
```

The E empirical trend needs the two simulation archives in `/data` and
GeneralDualSimplex 0.44.0 (the archives' format); run it first if they change:

```sh
GDS_LIB=/tmp/gdslib Rscript figure/fig2/panelE/empirical_trend.R
```

The generator opens the SVG with mode `x` and stops if it exists: after the
first hand edit the SVG is the master.

`panelA/` and `panelB/` hold the 2026-11-19 drafts. The new figure supersedes
them; they stay until the user decides to remove them.

## Style

Figure 2 uses r and c for the target row and column totals. The diagonal
matrices D_a and D_b are the row and column scalings found by Sinkhorn–Knopp.
D_r and D_c contain the target totals on their diagonals.

C draws Z = SᵀΣR as blocks. Pink marks the leading triplet (√r, σ₁ = 1,
(√c)ᵀ) and the first rows 1ᵀ of Φ and Ψ, each drawn as one strip with a
labelled line. Grey marks components 2..k and light grey components k+1..n
(σ = 0 without noise). The S, Σ and R shades are schematic; Ṽ and Z use the
`schematic.py` matrices.

Follows Figure 1: Liberation Sans 5–7 pt (subscripts at least 5 pt), bold
7 pt panel letters, grey step boxes (`#f2f2f2`, `#595959` outline), 0.4–0.45
pt lines, orange feature simplex and blue sample simplex with the Figure 1a
geometry, and matrix colours from `schematic.py`.
