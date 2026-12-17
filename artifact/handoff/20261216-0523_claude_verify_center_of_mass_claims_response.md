# Review Response: Verification of Center-of-Mass / Weighted-Center Claims & Updated Figures

- **Reviewer:** Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `44293434-7f18-4983-aaff-f132fe5c8099`, archived)
- **Brief:** `artifact/handoff/20261216-0523_claude_verify_center_of_mass_claims.md`
- **Verdict:** **APPROVE WITH CAVEATS**

---

Every number in Claims 1–4 reproduces, and the figures and backup are correct. Three wordings need tightening before reuse: "onto the simplex" (Claim 2), "SVD needs both" (Claim 4.1), and the reason for rejecting equal weights (Claim 4.2). No files were edited; all arithmetic was done in memory.

## Claim 1: weighted center = center of mass. Correct.

- `Σ rᵢpᵢ = c` and `Σ rᵢuᵢ = √c` hold to machine precision in row view. The column-view equivalent, `√r`, holds too.
- **Signs:** the two terms match for nonnegative weights with a positive sum. With signed weights, the sum can be 0 and the center can leave the convex hull, so "center of mass" no longer fits. CA masses are nonnegative. A row with `rᵢ = 0` has no profile and must be dropped.
- **Which points:** `√c` is the center of the rows of `U`, not of `Z` or `Ṽ`. For `Z`, the identity is `Σ √rᵢ zᵢ = √c`. In `Ṽ`, `c` is a plain sum, as `ca_geometry/slide_text.md:28` already says.
- **What the viewer sees:** `fig2` and `fig3` draw equal-size dots, so "center of mass" may be read as the center of the visible dots. Say once that "mass = row total `rᵢ`" (`cⱼ` in column view).
- **"Centroid":** `(1/3, 1/3, 1/3)` is the triangle's centroid, so don't call `c` "the centroid" on these slides.
- **Shorthand:** "plane normal = center of mass" equates a direction with a point. Spoken version: "the foot of the normal is the center of mass."

## Claim 2: `U` versus `Z`. Correct, with one overstatement.

- `uᵢ·√c = 1` for all 13 tasks, and `zᵢ·√c = √rᵢ`. `Repairs` is 0.3297 and `Official` is 0.1832, matching the quoted 0.33 and 0.18.
- `√rᵢ < 1` assumes at least two rows with positive mass.
- The residual identity holds. At rank 2, both sides equal 0.47377 = σ₃².
- `D_r^{-1/2} Z Rᵀ = ΦᵀΣ_k` holds to 9e-16 with `Φ = S D_r^{-1/2}` (`README.md:111`). The first coordinate is constant (±1), so the informative CA principal coordinates are 2 to k.
- **Overstatement:** dividing out `√rᵢ` returns points to the stretched **plane**, not necessarily inside the **simplex**. At rank 2 on this table, `ûᵢ·√c = 1` still holds, but the smallest entry of `Û` is −0.329, which is outside the triangle.
- **Suggested wording:** "returns each point to the stretched simplex plane."

## Claim 3: no unweighted-center ray on `fig2`. Correct; agreed with leaving it out.

| Pair | Angle | Distance |
|---|---|---|
| `c` and `(1/3, 1/3, 1/3)` | 10.252° | 0.1044 |
| `p̄` and `(1/3, 1/3, 1/3)` | 9.962° | 0.1014 |
| `p̄` and `c` | 0.351° | 0.00363 |
| `ū` and `√c` | 0.349° | 0.00609 |

- `c = (0.4027, 0.2557, 0.3416)` and `p̄ = (0.3997, 0.2573, 0.3430)` are confirmed, with N = 1,490.
- **Strongest argument:** `p̄` is still 9.96° from the point where uniform Sinkhorn puts the center, so a `p̄` ray would misrepresent that method.
- Uniform Sinkhorn converges on this table despite its two zeros, and the mean profile becomes `(1/3, 1/3, 1/3)`. In general, convergence depends on the zero pattern.
- The dots do move. For example, `Official` goes from (0.240, 0.460, 0.300) to (0.132, 0.636, 0.232).
- **The 0.35° gap is specific to this table.** In general, `c − p̄ = Σ(rᵢ − 1/m)pᵢ`, which is small only when mass and profile are nearly uncorrelated. In the synthetic RNA-seq data the gap is 1.44° (distance 0.0149). Don't present "nearly the same" as a general property.

## Claim 4

**4.1, balance and 90°: expansion is correct, "needs both" must be scoped.**

- Together, the two conditions give `(Σ wᵢuᵢuᵢᵀ)m = |m|²m`. Here `|√c|² = 1`, so σ₁ = 1.
- For an arbitrary `m`, the conditions are sufficient but not necessary. Any SVD axis scaled to hit the plane is an exact singular direction, even if neither condition holds.
- The precise statement, for positive weights and points on a plane off the origin:
  - The **center of mass** is a singular direction if and only if all `δᵢ` are perpendicular to it.
  - The **foot of the normal** is a singular direction if and only if it is the center of mass.
- **Suggested wording:** "Axis 1 can be the normal or the center only when the two coincide."
- The expansion alone does not show that this axis comes *first*. That follows because `Z` is nonnegative and `√c` is positive (Perron–Frobenius). Uniqueness also needs connected support.
- Breaking one condition on this table:
  - **90° only** (`U`, equal weights): Axis 1 is 0.72° from `√c`. Too small to illustrate the point, so keep the 100-versus-10 toy example.
  - **Balance only** (`V_ss`, weights `rᵢ`): Axis 1 is 11.5° from `c` and 21.6° from `(1, 1, 1)`.

**4.2, aligning to `p̄`: algebra is correct, reason is too strong.**

- `Z̃` is exactly CA of `V_ss/m`: σ₁ = 1, right vector `√p̄`, left vector `1/√m`. Requires every `p̄ⱼ > 0`.
- "Two-sided" is right. The `V_ss` dots stay put, but the axis stretch and the column view both change.
- Equal row weight is a modeling choice, not an error. Uniform Sinkhorn also gives each gene mass `1/m`, and `artifact/20261206_method.md:61` says Figure 1 uses Uniform.
- **Suggested wording:** "These slides show count-weighted CA. Equal weights are valid but answer a different question, and they give noisy low-count rows the same influence as high-count rows."
- The noise argument assumes count-like noise. Also, `housetasks` rows are tasks, not genes.

## Figures and backup: pass

- **Backup:** all seven original SVGs still say "weighted center". Every backed-up file that was committed matches `HEAD`, except `ca_geometry/slide_text.md`, which already had uncommitted edits. The `fig4_weighted_col` set was never committed, so this backup is its only earlier copy.
- **SVG changes:** diffs show only label text changed, plus the `fig3` title. No geometry or input data changed.
- **PNGs:** all seven opened and confirmed byte-identical to fresh 600 dpi renders (2362 × 1890).
- **Layout:** all text is inside the canvas, and no text boxes overlap.
- **Leftovers:** no SVG outside the backup shows "weighted center". Both `slide_text.md` files match the figures.

Optional cleanup (invisible in the figures):

- Old wording in comments/docstrings/print statements: `make_fig4_col.py:16,17,80,157,204`, `make_figs_2_3_4.py:55,232`, `make_fig1_cone.py:40`, `make_rnaseq_gene_view.py:23`, and `ca_geometry/slide_text.md:9` ("weighted-center arrow").
- Leave SVG object IDs (`marker_`, `leader_`, `label_weighted_center`) unchanged for stability.
- Preexisting near-touch: in `rnaseq_gene_view/fig2_simplex.svg`, the center-of-mass leader clips the corner of the `CT3` label box by ~0.2 mm (unrelated to this rename).

## Open question for the user

Should the slides say outright that count weighting is a modeling choice (rather than the only valid choice), given that Figure 1 / multiplicative-noise cases use Uniform?
