# Committee Verification Response: Lab Presentation & CA Geometry Summary

- **Brief:** `artifact/handoff/20261215-2233_committee_summary_verification.md`
- **Target verified:** `artifact/20261215_lab_presentation_ca_geometry_summary.md`
- **Members (read-only, no experiments/code/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `e1e9d64b-989a-49f5-8f5c-3ebf5571b21b`) — *Approved with minor fixes*
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`, agent `3337f199-008c-40ed-a085-131c84584290`) — *Needs revision*

## Unanimous Findings (All Resolved in Revised Summary)

Both reviewers independently converged on the exact same six must-fix corrections, plus complementary polish items — all applied to `artifact/20261215_lab_presentation_ca_geometry_summary.md`:

1. **Pythagoras / stacked-copies argument (`√r_i`) moved to backup & completed:** Added missing `1/√N` normalization (`E^T E = N Z^T Z`, singular values rescaled by `1/√N` so `σ_1 = 1`), clarified that orthogonal block rotation preserves right singular subspaces and nonzero singular values while rotating/regrouping left singular vectors (subject to signs/degeneracies), fixed length wording (`√n_i` is length of the ones vector; block Frobenius norm is `√n_i ‖u_i‖`), and stated `‖Zv‖^2 = ∑ r_i (u_i · v)^2` directly for non-integer positive weights `r_i`.
2. **Mathematical notation fixes:** `c ≠ 1` → `c ∦ 1` (tilted unless `c ∝ 1`); `c D_c^{-1/2} = √c` → `D_c^{-1/2} c = √c`; `0.827 = c` → `c_1 ≈ 0.827`, `c ≈ (0.827, 0.173)^T`; clarified `U` is stretched profiles (not SVD left singular vectors).
3. **Removed premature noise claims / internal contradictions:** Softened Page 11 title (*"Uniform Scaling Shifts Variance Toward Low-Expression Genes — How Much Is Noise?"*, noting multiplicative noise stays signal-dominated in Fig 1F), marked Section 5's Expression-scaled plot of the page 10 (`300 × 100`) simulation as *"to be generated — do not presume outcome"*, noted page 10 (`300 × 100`) vs. Figure 3 (20-seed archive), and explicitly identified **Expression** marginals as classical CA's observed totals.
4. **Dimension, plane vs. triangle, and noise precision:** Corrected `n = k = 3` to *"ambient and latent **planes** coincide, though the two triangles still differ"*; 3 components give *at most* 2 independent directions (exactly 2 under noiseless rank-3); 4-col `housetasks` is an *approximate best-fit 2D sheet*; *"noise adds thickness"* and *"Components 4+ capture variation outside the fitted rank-3 model"*.
5. **Noiseless duality vs. noisy solver & identifiability:** Stated noiseless full-rank assumptions before Slide C; reconciled enclosure text with noisy-solver penalties; specified **supporting line** of opposite edge (given `Σ_k`) and **uniform enlargement** about the balance point; removed unsupported *"uniqueness still needs near-pure genes/samples"* in favor of neutral *"does not guarantee unique recovery without further identifiability assumptions"*.
6. **Restored qualifications & provenance:** Noted Sinkhorn moves dots as well as weights; restored gene-splitting invariance and noiseless linear-span recovery of `U`; specified `rank-k` truncation preserves marginals and `û_i · √c = 1` **when component 1 is retained** (and defined `û_i = ẑ_i / √r_i`); neutralized `"surveyed couples"` → `"recorded responses per task"` (pending primary Thiessen & Rohlinger 1988 check); noted 3-col (`N = 1,490`) and 2-col (`N = 854`) subtable origins, inline R provenance of `11.4%` / `σ_4 = 0.356`, old notation in `artifact/20261206_method.md`, finite 10-digit precision of `data.json`, and that `slide-14.png` is the original symmetric map.

## Open Questions Flagged by Committee (For User)
1. Primary source confirmation for how the `housetasks` counts were collected (Thiessen & Rohlinger 1988) if you want a more specific label than *"recorded responses per task"*.
2. Generating the matched Expression-scaled projection of the page 10 (`300 × 100`) NB dataset before presenting the Section 5 callback slide.
