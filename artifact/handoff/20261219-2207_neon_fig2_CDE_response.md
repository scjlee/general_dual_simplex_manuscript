# Committee review — Gemini 4 Neon (Antigravity)

Agent `2ed96f47-f1b5-49c0-aa89-628d9d967309`. First-round response, preserved as submitted.

### Verdict (Result First)

The user's overall 5-panel plan (`A+B` top row, paired-cone `C`, computed 2D comparison `D`, compact workflow `E`) is **viable and fits the Nature 180 × 185 mm budget** (`54 + ~48 + ~52 + ~22 ≈ 176 mm`), provided four mathematical fixes are enforced:

1. **Panel 2C:** Draw strictly in **3D projected GSVD coordinates** (`V_ss Ψᵀ` and `Φ V_fs`), **not** raw `sample₁..n` / `feature₁..m` space (as in the hand sketch) and **not** stretched ambient space (`fig4_weighted.png`'s `V_ss D_c⁻¹/²`). Keep the `fig4_weighted.png` aesthetic and Kleverov 2e's paired 3D layout, **keep a concise central link box `Ω M X = Φ Ṽ Ψᵀ = Σ`** (pushback on the Lead's suggestion to move it only to D), and remove all ambient back-transform equations (`W̃ = D_r Φᵀ Ω`, `H̃ = X Ψ D_c`, vertex formulas) from the artwork.

2. **Panel 2D:** Adapt archived D with **required fixes**: remove `(classical CA)` and the `_k` subscript (`Σ`, not `Σ_k`), stop the Sinkhorn–Knopp arrow from implying Expression requires Sinkhorn, clarify that the *existence/form* of `Ω M X = Σ` persists while `Ω, X, M, Σ` and simplex shapes vary, standardize on `"sums"` (not `"marginals"`/`"totals"`), and state the shared-`T` (`T = 1`) convention in the caption. **3 cases (`Uniform`, `Expression`, `Custom/Random feasible`)** is scientifically stronger if D covers Steps 4 and 5 (pushback on the Lead's lean toward 2 cases), though the existing `Uniform(0.1, 1.1)` random target looks too close to Uniform visually.

3. **Panel 2E:** Reuse the compact 4-box workflow, but restart explicitly at **`V_obs` + `rank k` + `scaling choice`** (not `V (data) + Target totals (r, c)`), match 2B's `"Marginal-weighted SVD"` wording, and change Box 4 to **`Reconstruct & undo scaling`** so the mapping from `(Ω, X)` back to `(Ŵ, Ĥ)` is not skipped.

4. **Independent disagreements with the Lead critique:**

- **Keep `Ω M X = Φ Ṽ Ψᵀ = Σ` in C (not D only):** Archived D never marks `Ω` or `X` on its plots; if C drops the link box, `Ω` and `X` appear visually unanchored in D's punchline and E's `"Fit linked corners (Ω, X)"`, and C loses the visual reason to show *both* cones.
- **Reject stretched ambient space (`fig4_weighted.png`) as a geometry for C:** Use only its *art style*. Stretched ambient space (`V_ss D_c⁻¹/²`) works only for `m = n = 3`, introduces an extra intermediate space absent from 2B, and has non-constant normals `√c/√T = R₁` and `√r/√T = S₁` that clash with Step 3.5's constant-direction message (`Ψ₁, Φ₁ ∝ 1ᵀ`). Projected coordinates (`V_ss Ψᵀ`, `Φ V_fs`) are rigidly isometric to stretched space for `k = 3`, exact for any `m, n ≫ k`, and connect directly from 2B to 2D.
- **2 vs 3 cases in D has a hidden bind:** Dropping `Expression` breaks 2A's `Uniform` vs `Expression` arc, whereas keeping only `Uniform + Expression` leaves Sinkhorn–Knopp with **no nonuniform example** in D. Use **2 cases** only if D is narrowed to Step 4 (removing the Sinkhorn banner from D).

---

### Panel-by-Panel Review (Math Requirements vs. Editorial Preferences)

#### Panel 2C (Step 3.5 + Dual Link)

**[Math requirements]**

- **Why the user's sketch breaks in raw ambient space (`sample₁..n`, `feature₁..m`):** Under nonuniform `c`, the constant vector `Ψ₁ᵀ = 1/√T` is Euclidean-normal to `1ᵀv = 1`, **not** pointing to the weighted centroid `c/T` inside the triangle (for `n > k` the ray along `1` generally misses the `(k−1)`-D simplex plane entirely). Moreover, `Ψ₂, Ψ₃` satisfy `Ψ D_c Ψᵀ = I` (`Ψ_l c = 0`), **not** `Ψ_l 1 = 0`, so they neither lie in the `V_ss` simplex plane nor stand at Euclidean right angles to `Ψ₁` or each other. Conversely, the reconstruction rows `Ψ D_c` have row 1 = `cᵀ/√T` (not perpendicular to the plane) and rows `2..k` non-orthogonal. Kleverov 2e avoided this only because uniform sums make `c/T = (1/n) 1`.
- **Two typos in the user's sketch (`w̃₂`, `w̃₃`):** Both write `D_r Φ ω_j` (missing `ᵀ`; only `w̃₁` and the center box write `D_r Φᵀ`). Move all back-reconstruction formulas (`W̃ = D_r Φᵀ Ω`, `H̃ = X Ψ D_c`) off the artwork into caption/Methods so ambient vectors (`w̃_j, h̃_j`) are never mixed with projected coordinates (`ω_j, x_j`).
- **No `(1, ..., 1)ᵀ` without `1/√T`:** Because 2A–2B do not fix `T = 1`, writing `Ψ₁ = (1, ..., 1)ᵀ` is wrong whenever `T ≠ 1`. Put `"Same first coordinate"` (or `"Axis 1 ⊥ plane → same first coordinate"`) on the artwork and state `Ψ_{1,*} = 1ᵀ/√T`, `Φ_{1,*} = 1ᵀ/√T`, and plane equation `ψ₁ = 1/√T` / `φ₁ = 1/√T` in the caption (plus the disconnected-support caveat that `(√r, √c)/√T` is chosen as the leading pair).
- **Keep schematic C visually distinct from computed D:** Do not draw arrows implying D's computed triangles are face-on projections of C's hand-drawn schematic; state in the caption that C is an illustrative noiseless `k = 3` schematic while D is computed from one noiseless simulated mixture.

**[Editorial preferences]**

- **Keep paired left/right 3D cones:** At 180 mm width, paired cones + central link box take the same ~45–50 mm height as a single cone + face-on view while avoiding duplicating D's face-on plots.
- **Manuscript color palette (not Kleverov's):** Kleverov 2e colors left blue (`H_ss`) and right orange (`W_fs`), which is inverted relative to this manuscript (`r`/features = orange-amber, `c`/samples = blue in [figure2_A_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_A_simple.png) (`figure/fig2/figure2_A_simple.png`) and [figure2-cone-draft.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/backup_20261218/figure2-cone-draft.png) (`figure/fig2/backup_20261218/figure2-cone-draft.png`)). Keep **left = orange/amber (features)**, **right = blue (samples)**, and neutral dark-grey dots (not `fig4_weighted.png`'s green mass-scaled dots, since dot area does not encode `r_i` here).

##### Precise Drawable Blueprint for Panel 2C (`180 × ~48 mm`)

- **Three-column layout:** Left 3D feature cone (`~56 mm`), center dual-link box (`~60 mm`), right 3D sample cone (`~56 mm`).
- **Left 3D view (`Features: rows of V_ss Ψᵀ`):**
  - Frame: 3D Euclidean projected coordinates `(ψ₁, ψ₂, ψ₃)` — no `sample₁..n` axes.
  - Origin `0` at lower-left; 3 faint dashed rays from `0` to corners `x₁, x₂, x₃` (open triangles or circles, matching `fig4_weighted.png` clarity; acute pairwise angles are guaranteed since `X Xᵀ = H̃ D_c⁻¹ H̃ᵀ ≥ 0`).
  - Floating translucent amber triangle with crisp dashed outline (`fig4_weighted.png` style) and neutral grey dots inside.
  - Conspicuous bold axis **`ψ₁`** from `0` perpendicularly into the triangle's interior centroid (`(1/√T, 0, 0)`) with a small **right-angle square mark** at the intersection; bold perpendicular axes **`ψ₂`, `ψ₃`** originating at that centroid and lying strictly in the triangle plane (Kleverov 2e motif, now exact).
  - Compact callout near the plane/axis 1: `"Same first coordinate"` (and `"axes 2–3 span the plane"` or leave to caption).
- **Right 3D view (`Samples: columns of Φ V_fs`):**
  - Exact mirror in `(φ₁, φ₂, φ₃)` with translucent blue triangle, corners **`ω₁, ω₂, ω₃`**, origin `0`, faint dashed cone rays, axis **`φ₁`** perpendicular into the centroid with right-angle mark, and in-plane axes **`φ₂`, `φ₃`**.
- **Center link box (compact, double-headed arrows pointing to the two triangles):**
  - Title: `Linked dual simplices`
  - Equation: **`Ω M X = Φ Ṽ Ψᵀ = Σ`** (no `_k` subscript)
  - Optional 1-line compact key (or move to caption if tight): `X = H̃ Ψᵀ,  Ω = Φ W̃` (define `M` and `Ṽ = W̃ M H̃` in caption).

---

#### Panel 2D (Steps 4–5: Scaling Generality & Target Sums)

**[Math requirements]**

- **Remove `(classical CA)`** from the Expression box (deferred to its own figure/text).
- **Remove `_k` subscript:** Write `Ω M X = Σ` (matching 2B and 2C).
- **Decouple Expression from Sinkhorn–Knopp:** Do not stretch a single `"Sinkhorn–Knopp algorithm"` arrow over Expression. Frame the header as e.g. `"Feasible target sums (r, c) uniquely determine Ṽ = D_a V D_b"` with `"Sinkhorn–Knopp finds D_a, D_b (not needed for Expression: Ṽ = V/T)"` — or place the Sinkhorn arrow only on prescribed-sum targets. Keep `"feasible (r, c)"` and define feasibility in caption/Methods (positive sums with equal total compatible with the zero pattern of `V`).
- **State what is invariant vs. scaling-dependent, and avoid implying proof:** Caption + footer must distinguish (i) the general theorem (existence of paired `(k−1)`-D simplices and link form `Ω M X = Σ` for *any* positive scaling) from (ii) what changes (`Ω, X, M, Σ`, subspaces, simplex shapes/point densities) and from (iii) the plotted examples (illustrations on one noiseless `k = 3` dataset, not a proof).
- **Common axis scales require common `T`:** Keep shared square axis limits within Features and within Samples so shapes are directly comparable across scalings, and state `T = 1` (`∑ Ṽ = 1`) in the caption because coordinate ticks (`±0.5`, `±0.2`) scale as `T⁻¹/²`.
- **Standardize terminology:** Replace `"marginals"` and `"totals"` on the artwork with `"sums"` (`Uniform sums`, `Expression sums`, `Custom/Random feasible sums`), matching 2A and Fig. 1A.

**[Editorial preferences & 2 vs. 3 Cases Decision]**

| Option | Cases shown | Plot size (`180 mm` width) | Scientific pros | Scientific / visual risks |
|---|---|---|---|---|
| **3 cases (recommended if D covers Steps 4 + 5)** | `Uniform`, `Expression`, `Random/Custom feasible` | `19.6 mm` squares (legible in archived D) | Demonstrates Step 5 (arbitrary feasible `(r, c)` via Sinkhorn), not just a binary Uniform/Expression toggle; preserves 2A continuity | Existing `runif(0.1, 1.1)` random target looks visually close to Uniform; tighter spacing |
| **2 cases — Uniform + Expression** | `Uniform`, `Expression` | `~26–30 mm` squares (roomier, cleaner) | Mirrors 2A directly; strongest visual shape contrast; higher legibility | **Loses any nonuniform Sinkhorn example**; keeping a Sinkhorn header in D becomes awkward (works cleanly *only* if D covers Step 4 and Sinkhorn moves to E + text) |
| **2 cases — Uniform + Custom (drop Expression)** | `Uniform`, `Custom feasible` | `~26–30 mm` squares | Shows Sinkhorn for a nonuniform target | **Do not choose:** breaks 2A's `Uniform` vs `Expression` arc and hides the main unscaled benchmark |

- **Practical compromise:** Keep **3 cases** in D if D owns Steps 4–5 (matching the user's stated plan). If keeping the frozen `coordinates.csv` avoids rerunning experiments now, `Random feasible` is acceptable with a brief caption note that its small dynamic range (`Uniform(0.1, 1.1)`) keeps it near Uniform while still shifting shape; if regenerating later is approved, a wider-range feasible target (e.g., heavier-tailed random or power-law sums) will give a clearer visual contrast without losing honesty.

---

#### Panel 2E (Step 6: GDS Workflow)

**[Math requirements]**

- **Explicitly restart at perturbed data + rank:** Replace `V (data)` with **`V_obs`** (or `V_obs (data)`) and add **`rank k`** as an explicit input. Separate noiseless identities (A–D, `V = WH`) from approximate noisy estimation (E, `V_obs ≈ Ŵ Ĥ`, where scaling choice affects accuracy).
- **Do not hard-code `"Target totals (r, c)"` as the sole scaling route:** In [dso-scaling.R](file:///workspace/dual_simplex_functional/general_dual_simplex/R/dso-scaling.R#L185-L290) (`../general_dual_simplex/R/dso-scaling.R:185–290`), `ScaleDSO` supports `expression` and `homoskedastic` (no Sinkhorn), `uniform` and `prescribed` (Sinkhorn to feasible `(r, c)`), and `Landa`/`QVF` (rule-based variance balancing whose sums follow). Label the input **`Scaling choice`** (e.g., `"Scaling choice (e.g. feasible r, c)"`) and Box 1 **`Scale V_obs → Ṽ`**, mentioning prescribed feasible sums as one route in the caption/text.
- **Add factor reconstruction before undoing scaling:** Going from fitted `(Ω, X)` to `(Ŵ, Ĥ)` requires reconstructing scaled factors (`W̃ = D_r Φᵀ Ω`, `H̃ = X Ψ D_c`, [dso-projection.R](file:///workspace/dual_simplex_functional/general_dual_simplex/R/dso-projection.R#L55-L66) (`../general_dual_simplex/R/dso-projection.R:55–66`)) *and* reversing scaling + splitting mass `M` ([dso-optimization-post-processing.R](file:///workspace/dual_simplex_functional/general_dual_simplex/R/dso-optimization-post-processing.R#L1-L105) (`../general_dual_simplex/R/dso-optimization-post-processing.R:1–105`)). Change Box 4 from `"Undo scaling"` to **`Reconstruct & undo scaling`**.
- **Keep `"Fit linked corners (Ω, X)"` non-committal on exact link enforcement:** In [dso-optimization.R](file:///workspace/dual_simplex_functional/general_dual_simplex/R/dso-optimization.R#L49-L115) (`../general_dual_simplex/R/dso-optimization.R:49–115`), `positivity` and `alignment` enforce `Ω M X = Σ` exactly, whereas `qp` and `coordinate_descent` penalize link residual; do not claim in caption/Methods that every solver enforces an exact link under noise.

**[Editorial preferences]**

- Keep the compact 4-box horizontal bar (`~20–22 mm` high):
  `V_obs, rank k + scaling choice` → **`Scale V_obs → Ṽ`** → **`Marginal-weighted SVD (estimate planes)`** → **`Fit linked corners (Ω, X)`** → **`Reconstruct & undo scaling`** → `Estimate: Ŵ × Ĥ`.
- State preprocessing prerequisites (removing all-zero rows/columns; connected support required by `FindProjection` in [dso-projection.R](file:///workspace/dual_simplex_functional/general_dual_simplex/R/dso-projection.R#L128-L132) (`../general_dual_simplex/R/dso-projection.R:128–132`) so `σ₁ = 1` is simple) in the caption/Methods rather than adding a 5th box.

---

### Proposed Simplifications That Would Lose a Central Scientific Message

1. **Removing the link equation `Ω M X = Φ Ṽ Ψᵀ = Σ` (and corner symbols `X, Ω`) from C:** Drops the visual explanation of *why* the two simplices are dual/coupled and leaves `Ω, X` undefined when D and E reference them.
2. **Dropping the 3rd case in D while keeping D as Steps 4–5:** Collapses Step 5's generality (`any feasible positive (r, c)`) into a 2-option choice (`Uniform` vs `Expression`) and leaves Sinkhorn–Knopp with no nonuniform example.
3. **Dropping `Expression` from D (to make a 2-case Uniform + Custom panel):** Breaks direct continuity with Panel 2A (`Uniform sums` vs `Expression sums`).
4. **Omitting `V_obs` and `rank k` (or collapsing Box 4 to `"Undo scaling"`) in E:** Blurs noiseless geometry with noisy estimation and skips how projected corners produce `(Ŵ, Ĥ)`.
5. **Omitting `"feasible"` on `(r, c)` or common-`T` axis scaling in D:** Overstates Sinkhorn existence on sparse matrices and renders cross-scaling coordinate comparisons ambiguous.

---

### Workflow & Provenance Claims Needing Source Verification (Before Drafting Caption/Methods)

- **Simulation solver & post-processing:** Verify which `FindSolution` solver (`qp` vs `positivity` vs `alignment`), `GetFactors` mode (`deconvolution` vs `original`), and any negativity clipping were used in the Figure 1 and Figure 4 evaluations before citing specific solver behavior in Methods/Results (especially given the `renv.lock` `0.38.0` vs `0.49.0` gap in [todo.md](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/todo.md#L68) (`todo.md:68`)).
- **Panel D data archive checksum:** Archived `backup_20261218/panelC/coordinates.csv` was generated under `GeneralDualSimplex 0.47.0` (build `337174d007a9205e0fc6368ead65c7e265eae340`) from `/data/k3_simulation_balanced-population.rds` SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772` ([package_commit.txt](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/backup_20261218/panelC/package_commit.txt) (`figure/fig2/backup_20261218/panelC/package_commit.txt`)), whereas [todo.md](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/todo.md#L56) (`todo.md:56`) notes the file on disk now has SHA-256 `1f68d68d…`. Confirm whether `SEED=1, NOISE=none` is unchanged before claiming Panel D uses the same `V` as Figure 1 or regenerating D.
- **Empty row/column and connected-component filtering:** Verify whether filtering is performed explicitly via `FilterDSO` in benchmark scripts before describing it as an automated step of GDS.

---

### Visual Materials Opened & Unavailable Evidence

**Visual materials directly opened (high resolution):**

- [figure2_A_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_A_simple.png) (`figure/fig2/figure2_A_simple.png`)
- [figure2_B_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_B_simple.png) (`figure/fig2/figure2_B_simple.png`)
- [fig4_weighted.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/rnaseq_gene_view/fig4_weighted.png) (`figure/extra/rnaseq_gene_view/fig4_weighted.png`)
- [figure2-cone-draft.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/backup_20261218/figure2-cone-draft.png) (`figure/fig2/backup_20261218/figure2-cone-draft.png`)
- [39914a3e…fcc98.png](file:///home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png) (`/home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png`, Kleverov et al. Fig. 2e crop)
- [b7d8b0ec…7ebd.png](file:///home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png) (`/home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png`, user's hand-drawn 2C sketch)

**Not opened / unavailable in this read-only review:**

- Live `/data/k3_simulation_balanced-population.rds` (no experiments run; Panel D data assessed via archived PNG, `project.R`, and `package_commit.txt`; on-disk checksum mismatch flagged above).
- Prior superseded drafts (`figure2_AB_proposed.png`, `figure2_AB_draft.png`, `out/20261219_fig2_hand_drawing/drawing.png`) and `figure1.png` (not requested; current 2A/2B review PNGs were opened directly).
