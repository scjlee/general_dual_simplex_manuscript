# Response: review of the user's hand-drawn Panels 2A–2B

- Request: `artifact/handoff/20261219-1905_astra_fig2_hand_drawing_review.md`
- Lead feedback (Claude Opus 5.5): `artifact/handoff/20261219-1905_lead_fig2_hand_drawing_feedback.md`
- Reviewer: Codex GPT-6.3-Astra (`high`, profile `Advisor - Astra 6.3`, agent `6c63e44b-8f1d-49ea-8427-7472af2d74ab`)
- Opened by the reviewer: `out/20261219_fig2_hand_drawing/drawing.png`, `figure/fig2/figure2_AB_proposed.png`, `figure/fig1/figure1.png`
- Status: proposal. The user has not yet approved it, and nothing has been drawn.

## Verdict (both)

Adopt the drawing's structure with two additions: A must say why the sums matter, and B must show what the projections yield.

## Astra on the Lead's points

| Lead point | Astra | Reason |
|---|---|---|
| 1. `∝` / `not ∝` tiles in 2A | Modify | Use a short statement in place of the extra heatmaps: they cost space, and matching colours can suggest equality. Keep "generally" (disconnected support permits exceptions). Do not imply that either simplex disappears. |
| 2. Label `Ṽ`, `r`, `c` | Agree | Define the diagonal matrices in the caption. |
| 3. Triangles replace the Projections box | Modify | Keep them, because Fig. 1 never shows simplex geometry, but drop axes, corner markers, vertex names and legends. Label them Features (`V_ss Ψ^T`) and Samples (`Φ V_fs`). Projection definitions can move to the caption if necessary. |
| 4. `V* = WH` | Agree | Also mark the change from Fig. 1's noisy data to the noiseless model. |
| 5. `Ψ`, plural sums | Modify | "Original sums (Expression)". |
| 6. Merged arrow | Modify | Label it "either scaling"; a bare merge could suggest combining two matrices. |
| 7. Expression tiles identical to `V*` | Agree | Holds if the tiles show relative values. |

Also: leave `Ω M X = Σ_k` for Step 4; "we use", not a novelty claim; the caption states positive marginals, noiseless rank `k`, compact rank-`k` `S, R, Σ`, and that vertex fitting is separate.

## Lead's reconciliation

Accepts every modification except two, which are left to the user: keep the user's "Expression sums" and define it in the caption; keep `Φ` and `Ψ` on the arrows to the triangles, because the user drew them.

Not verified: legibility at final size.

## User decisions after this review (2026-12-19)

1. **2B ends on the projection formulas.** No triangles in 2B; this overrides point 3 of both reviewers.
2. **2C will explain the geometry**, carrying a new narrative Step 3.5 (below). Not drawn yet.
3. Panels 2A and 2B are drawn as separate files for evaluation: `figure/fig2/figure2_A_simple.{svg,pdf,png}` (92 × 50 mm) and `figure/fig2/figure2_B_simple.{svg,pdf,png}` (88 × 50 mm). Generator: `figure/fig2/make_fig2_simple.py`. The `_draft` and `_proposed` versions are unchanged.

## Narrative Step 3.5: the first projection direction is perpendicular to the simplex plane

**Message.** The first direction is special: it is perpendicular to the simplex plane, so every point has the same first coordinate. The other `k − 1` directions locate the points within the plane.

**Why** (notation and sign convention of `README.md`, any total `T > 0`):

- Each row of `V_ss` sums to 1, so all features lie in the hyperplane `1ᵀx = 1` of `n`-dimensional space, whose normal is `1`. In the noiseless rank-`k` model the simplex spans a smaller, `(k − 1)`-dimensional plane inside that hyperplane, so `1` is perpendicular to it (one of many normals when `n > k`). The same holds for the columns of `V_fs` in `m` dimensions.
- `R_{1,*} = (√c)ᵀ/√T` and `Ψ = R D_c^{-1/2}`, so `Ψ_{1,*} = 1ᵀ/√T`. Likewise `S_{1,*} = (√r)ᵀ/√T` gives `Φ_{1,*} = 1ᵀ/√T`. The first row of each projection is therefore a normal of its simplex plane.
- Every projected feature (row of `V_ss Ψᵀ`) and sample (column of `Φ V_fs`) has first coordinate `1/√T`. In the noiseless rank-`k` model the simplex plane is exactly `x₁ = 1/√T` in projected coordinates, perpendicular to axis 1.

**Why it follows 2B.** The weights `D_r^{-1/2}` and `D_c^{-1/2}` produce this for any positive sums. An ordinary SVD of `Ṽ` admits constant first singular vectors under uniform sums, but generally not otherwise. This is what the proportionality shortcut of Steps 1–2 supplied. The constant first coordinate also holds for noisy nonnegative data with positive sums, and its value depends only on the total `T`. Under noise, the points need not lie inside a `k`-corner simplex, and rank-`k` reconstruction is not exact. If the support is disconnected, the leading singular value repeats, so the pair `(√r, √c)/√T` must be chosen as the first one.

**Wording limits for text and 2C:**

- Say "first projection direction" (first row of `Φ` or `Ψ`), not "first basis vector". The vector that multiplies the first coordinate when `V_ss` is rebuilt is `R_{1,*} D_c^{1/2} = cᵀ/√T`. It points to the weighted average profile and is generally not perpendicular to the plane.
- In the original space, rows `2..k` of `Ψ` are orthogonal to row 1 under the weights `c` (`Ψ D_c Ψᵀ = I`), not generally at right angles. Draw mutually perpendicular axes only in projected coordinates.
- "Special" does not mean informative: this component is the same for every point and says nothing about position within the simplex.

**Implication for 2C.** For `k = 3`, the natural drawing is a triangle in 3D projected coordinates, perpendicular to axis 1 at height `1/√T`, next to the same triangle seen face-on in axes 2 and 3. The flat triangles of Scope S1 cannot show the perpendicular direction by themselves.

## Review of the simplified panels and Step 3.5 (Codex GPT-6.3-Astra)

Request: `artifact/handoff/20261219-1920_astra_fig2_simple_panels_review.md`. Agent `e97ca2e9-e221-4bbf-8a51-3e446b026670` (`high`, profile `Advisor - Astra 6.3`). Opened: the drawing and both `figure2_{A,B}_simple.png`.

Verdict: keep both panels; Step 3.5 is sound with qualifications. The qualifications (normal of the hyperplane versus the simplex plane; limits under noise and disconnected support; "admits") are applied above. The artwork did not change. Two points go to the caption:

- 2A: row and column bars have separate length scales; each scale is shared by the two boxes, which have the same grand total. Tile colours are relative to each matrix's maximum.
- 2B: `S`, `Σ` and `R` are the compact rank-`k` SVD factors.
