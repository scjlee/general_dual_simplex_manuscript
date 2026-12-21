# Lead feedback (Claude Opus 5.5): notation change and second-round edits to Panel 2A

Proposal text: `artifact/handoff/20261219-1945_astra_fig2A_notation_review.md`.

**Verdict: adopt, with changes to wording and space. The Y with `Ṽ = D_a V D_b` is the strongest edit. Change 4 also supplies the missing step from 2A to 2B.**

## Notation: `V = WH`

1. **Good for Figure 2.** The star marks an ideal object, and nothing in 2A–2B needs it.
2. **The symbol alone does not reach the goal.** Defining `V` as exactly `WH` could suggest the ideal case more strongly. One sentence has to do the work: "Real data follow `V ≈ WH`; the same computation applies to any nonnegative matrix with positive row and column sums."
3. **Perturbed data still need a symbol.** Methods writes, for example, `V_ij ~ Poisson(d V*_ij)`, and Fig. 1A shows `V* + ε = V`. Proposal: `V_ε`, with "perturbed data" in words elsewhere.
4. **Change everything in one pass.** `V` now means observed data. After the change it means the factorizable matrix, so a partial edit gives formulas that look right but are wrong. Places: `README.md` table, `text/method/method.md` (noise models, SNR, pipeline input), `text/result/figure1.md:5–10`, Fig. 1A and its generator, Figure 2 files.
5. **"Factorizable" needs `k`.** Every nonnegative matrix factorizes with enough components. Say "nonnegative data with a `k`-component nonnegative factorization `V = WH`".

## Panel 2A

1. **Notation line: yes.** Use `=` in the two formulas: `V_ss = D_r^{-1} Ṽ`, `V_fs = Ṽ D_c^{-1}`. It applies to both boxes, so run it under the whole panel, not only inside the lower box. It replaces the grey "row- and column-normalized views…" lines.
2. **Y branch: yes.** It shows both cases as choices of `D_a, D_b`, not as two methods. The stem needs room: shorten the label to "Positive scaling" over `Ṽ = D_a V D_b`, which already shows `D_a` and `D_b`, and narrow the boxes to stay near 92 mm. Consequence: part of Step 4 moves up to Step 1, so Step 4 becomes one sentence (nothing in 2B depended on the choice of `D_a, D_b`).
3. **`V_ss = ρ V_fs`: correct, but write `V_ss = (m/n) V_fs`.** It defines itself, and `ρ` often reads as a correlation.
4. **`D_r V_ss = V_fs D_c`: correct, but it holds in both boxes**, because both sides equal `Ṽ`. Under uniform sums `D_r` and `D_c` are multiples of the identity, and it reduces to change 3. So it is the general rule, not a property of expression sums. Entry by entry, `(V_ss)_ij = (c_j / r_i) (V_fs)_ij`: one constant under uniform sums, and a factor that varies by row and column otherwise.
   - "No scalar relation" is true of the drawn matrix (all entries positive, unequal sums) but not of every matrix: block-structured zeros allow exceptions. Use "generally no scalar relation".
   - Multiplying the identity by `D_r^{-1/2}` on the left and `D_c^{-1/2}` on the right gives `D_r^{1/2} V_ss D_c^{-1/2} = D_r^{-1/2} V_fs D_c^{1/2} = D_r^{-1/2} Ṽ D_c^{-1/2}`, the matrix in 2B. This is a more direct bridge than the geometric mean. Put it in the text, not the figure.
