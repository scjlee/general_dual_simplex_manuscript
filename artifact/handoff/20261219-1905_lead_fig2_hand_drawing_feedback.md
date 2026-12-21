# Lead feedback (Claude Opus 5.5): user's hand-drawn Panels 2A–2B

Drawing: `out/20261219_fig2_hand_drawing/drawing.png`. Compared with `figure/fig2/figure2_AB_proposed.png`.

**Verdict: adopt the drawing's structure in place of the proposed layout.** It reads left to right as one sentence (one matrix, two choices of sums, one SVD, two projections). It drops most of the formulas in the proposed version. Both boxes feeding one SVD is the best idea in it: uniform sums become a special case, not a rival method.

## Needed for the message

1. **2A shows the two inputs but not their consequence.** Steps 1–2 say that the row- and column-normalized views are proportional under uniform sums and generally not otherwise. As drawn, a reader sees only equal and unequal bars, so 2B has no motivation. Use the empty right half of each box for two small tiles, `V_ss ∝ V_fs` (top) and `V_ss not ∝ V_fs` (bottom). Add no other formulas.
2. **`Ṽ`, `D_r` and `D_c` appear in 2B without introduction.** Label the matrix in both 2A boxes `Ṽ`, and its bars `r` and `c`. No definition line is then needed in the artwork.
3. **2B ends on formulas, not on the result.** The message of Step 3 is that one SVD gives both simplex planes. Replace the `Projections` box with two small flat triangles (reuse the hand-edited ones), labelled `Ψ = R D_c^{-1/2}` (feature simplex, projects `V_ss`) and `Φ = S D_r^{-1/2}` (sample simplex, projects `V_fs`).

## Small corrections

4. Write `V* = WH`, not `V = WH`: Fig. 1A uses `V` for noisy observed data.
5. Use capital `Ψ`, and plural "Uniform sums" / "Expression sums".
6. Draw one merged arrow from both 2A boxes into the SVD box, so that it does not seem to leave only one of them.
7. Keep the Expression tiles identical to `V*` and change only the Uniform tiles: expression scaling keeps the original relative sums.

## Leave out of the artwork

- Geometric-mean derivation, `V_ss = (m/n) V_fs`, `D_r V_ss = Ṽ = V_fs D_c`: text.
- `Z`: not needed if the SVD equation is written in full.
- `Ω M X = Σ` and `Ṽ = D_a V* D_b = W̃ M H̃`: Step 4, because `M` is undefined before it. Cost: 2B then shows paired planes but not the diagonal link between their corners.
- Rank-k meaning of `S, R, Σ`, and the constant first coordinate: caption.

## CA

The user will connect CA in a dedicated figure and text, so nothing in 2A–2B names it. This overrides the committee's "credit CA immediately". One consequence: until that section, Step 3 text should describe the SVD without calling it new ("we use", not "we introduce").

## Size

One row at 180 mm wide, perhaps 55–65 mm high (estimate, not drawn) versus 110 mm now. The exponents `-1/2` at the 5 pt minimum are the main legibility risk.
