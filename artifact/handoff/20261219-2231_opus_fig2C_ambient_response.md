# Claude Opus 5.5 review of Figure 2C in weighted ambient coordinates

Agent `ffb0e7ee-3d4f-428a-a89c-f025865f1d60`. Single review of Panel C. The separate committee discussion about Panel D stays pending the user’s review of C.

## Request

Fresh single review of revised Figure 2C only, no committee discussion of 2D. Repo /workspace/dual_simplex_functional/general_dual_simplex_manuscript, PASEO_WORKSPACE_ID=wks_abf130d2b9ce4603. User asks for sample/feature ambient axes, tilted perspective like figure/extra/rnaseq_gene_view/fig4_weighted.png, and the whole center equation box from their hand sketch. Check figure/fig2/figure2_C_simple.png and SVG, README.md notation, and optionally /tmp/figure2c_ambient.py by static inspection. The shape is a rigid positive-orthant re-expression of each archived X/Omega three-coordinate simplex, drawn as a three-coordinate weighted ambient schematic; dots illustrate positions and should not imply a three-by-three dataset with this many profiles. Corner names in artwork refer to the corresponding projected corners, because the central link uses those. Verify the formula directions, weighted normals, and whether that distinction can be stated unambiguously in the caption or needs in-artwork labels. Keep feedback brief. No simulations or output generation. Review only C even though earlier references discuss D.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.

## Review

**Verdict: the formulas and geometry are right, but fix one label in the artwork before showing 2C to the user.** The `x`/`ω` corner distinction can go in the caption.

## Must fix
1. **"Same first coordinate" is false as drawn.** The visible first axis is now Sample 1 or Feature 1, and the points clearly differ along it. The shared value is the coordinate along the normal, `1/√T`. Use "Same coordinate along the normal" or "Same first projected coordinate".

## Should fix
2. **The arrow label and arrow length agree only when `T = 1`.** `√c/√T` and `√r/√T` are the correct unit normals. The arrow tip is drawn on the plane, and that point is `√c/T` (or `√r/T`). Either state in the caption that the arrow shows direction only and `T = 1` is drawn, or relabel the tip.
3. **The depth cues conflict.** The face covers the third axis, but the normal arrow and its white halo sit on top of the face. The halo also cuts the triangle edge and clips some dots. In `fig4_weighted.png` the face is translucent and the arrow fades behind it, so copy that.
4. **`x₁` and `ω₁` lie exactly on axis 1, and `x₂` and `ω₂` have zero third coordinate.** This comes from `positive_basis`, but it reads as "component 1 occurs only in Sample 1". The corner angles (about 68–73° on the feature side) leave room for a rotation that puts all corners inside the orthant, as in the reference.

## Verified
- **Profiles and normals:** `V_ss D_c^{-1/2} √c = 1` and `√rᵀ D_r^{-1/2} V_fs = 1ᵀ`. Dividing by `√T` gives `1/√T` on both sides.
- **Box formulas:** all directions and dimensions agree with the `README.md` notation. `W̃ = D_r Φᵀ Ω` and `H̃ = X Ψ D_c` hold for the noiseless rank-k case. `Σ` here is the leading `k × k` block, whereas `README.md` defines it as `n × n`, so say so in the caption.
- **Drawing:** recomputed corners match the SVG to 0.0005 mm. All corners satisfy the plane equation, and all dots lie inside or on their triangles.

## Corner names: caption is enough
With three ambient axes, the projection is a rigid rotation. Each `x_j` or `ω_j` is therefore the same point read in different axes. Suggested caption text:

> "Schematic with three ambient coordinates and `T = 1`; triangle shapes come from a noiseless rank-three model, and dots illustrate positions, not a three-sample or three-feature dataset. Open circles are the weighted corner profiles, the rows of `H̃ D_c^{-1/2}` (left) and columns of `D_r^{-1/2} W̃` (right). Labels `x_j` and `ω_j` name their projections, row `j` of `X = H̃Ψᵀ` and column `j` of `Ω = ΦW̃`; their entries are not read on the sample or feature axes. `M` is the diagonal matrix of component masses, and `Σ` is the leading `k × k` block."

The current figure README says the labels "identify the corresponding projected vertices", but it does not give this mapping.

## Evidence
- **Images opened:** `figure2_C_simple.png` (22:31:40 UTC export), `fig4_weighted.png`, and `out/20261219_fig2_hand_drawing/drawing.png`.
- **Read as text only:** the C SVG, `/tmp/figure2c_ambient.py`, both READMEs and the archived `cone_draft_data.json`. I ran the script's helper functions in memory for the geometry check and wrote no files.
- **Unavailable:** the hand sketch with the center equation box. The drawing I found covers only Panels A and B, so I can't confirm that the box matches the sketch. I did not open the C PDF.

## Lead disposition

The revised draft labels the common coordinate along the normals. The plane fills are translucent, the normal arrows are drawn behind them, and the ambient rotations keep the corners clear of the coordinate axes. The caption note specifies the drawing’s normalization, identifies the projected corner labels and defines the diagonal matrices. The formulas in the box are unchanged from the reviewed render. Earlier previews are in `out/20261219_figure2C_review/`.
