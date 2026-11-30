# Figure 2

Concept figure (no data), drawn from the user's draft of 2026-11-30
(`figure2_outline_long.pdf`, page 2). The previous working draft (separate
panels a and b, 2026-11-19) is kept on branch `backup/figure2-2026-11-30`.

| File | Role |
|---|---|
| `figure2.svg` | Master, 180 mm wide, panels A–E in Inkscape layers |
| `figure2.pdf`, `figure2.png` | Previews (PNG at 600 dpi) |
| `make_fig2.py` | Generator; imports `schematic.py` |
| `input_data.json`, `package_commit.txt` | Illustrative values and package state |
| `caption_notes.md` | Draft caption and the origin of every illustrative value |

Run once from the repository root, before any hand edit:

```sh
python3 -B figure/fig2/make_fig2.py
```

The generator opens the SVG with mode `x` and stops if it exists: after the
first hand edit the SVG is the master.

`panelA/` and `panelB/` hold the 2026-11-19 drafts. The new figure supersedes
them; they stay until the user decides to remove them.

## Style

C draws Z = SᵀΣR as blocks. Pink marks the leading triplet (√a, σ₁ = 1,
(√b)ᵀ) and the first rows 1ᵀ of Φ and Ψ, each drawn as one strip with a
labelled line. Grey marks components 2..k and light grey components k+1..n
(σ = 0 without noise). The S, Σ and R shades are schematic; Ṽ and Z use the
`schematic.py` matrices.

Follows Figure 1: Liberation Sans 5–7 pt (subscripts at least 5 pt), bold
7 pt panel letters, grey step boxes (`#f2f2f2`, `#595959` outline), 0.4–0.45
pt lines, orange feature simplex and blue sample simplex with the Figure 1a
geometry, and matrix colours from `schematic.py`.
