# Committee Consensus Response: CA Standardization Geometry ("Stretch → Slide → Un-Slide" & Intuition)

- **Brief:** `artifact/handoff/20261215-2139_committee_ca_geometry_review.md`
- **Members (read-only, no experiments/code/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `bcb262c8-eead-457f-bbb7-3bccd896cb45`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with `codex/gpt-6.3-astra`, agent `a1548a52-f879-4cc4-bcaa-34bdad4b0491`)

## 1. Consensus Verdict

Both members independently reached the exact same conclusion with zero substantive disagreement:

1. **Core math is sound** (the two rewrites of `Z`, orthogonal split `Z = (√r)(√c)^T + Z_flat`, chi-square distance, and `r`-weighted Frobenius error identity).
2. **One substantive error in Exchange 1 §3 must be fixed**, plus five overstatements/qualifications to tighten.
3. **Pedagogically, keep "stretch" and DROP "slide → un-slide" from the main slides.** Replace it with **weighted dots/beads on a flat balanced plate** (dots never leave the plane visually; `√r_i` is only the algebraic mechanism for weighted SVD and can sit on a backup slide).

## 2. Mathematical Corrections & Qualifications (Unanimous)

1. **Standard vs. principal coordinates blurred in Exchange 1 §3 (must fix):**
   - Projecting stretched profiles onto `R_{1..k}` gives **principal** coordinates (`V_ss Ψ^T = U R_{1..k,*}^T = Φ^T Σ_k`, preserving chi-square distances), NOT standard coordinates (`Φ^T = D_r^{-1/2} S_{1..k,*}^T`), which omit `Σ_k`. Symmetrically, `Φ V_fs = Σ_k Ψ`.
   - Dividing projected scores `Z R_{1..k,*}^T` by `√r_i` gives principal coordinates (`Φ^T Σ_k`); dividing raw singular vectors `S_{1..k,*}` by `√r_i` gives standard coordinates (`Φ`). Exchange 2 Move 3 got this right.
2. **Uniqueness/necessity of `√r_i` overstated for the row view alone (must fix):**
   - From the row view alone, orthogonality `∑ g_i² Δ_i = 0` can have other positive solutions besides `g_i = √r_i`.
   - Exact mass weights `r_i` in squared error require `g_i = √r_i` (relative weights fix `g_i` up to one global scalar).
   - **Stronger two-sided answer (Opus):** requiring the `90°` right angle in **both** the row view and the column view forces `g_i ∝ r_i / g_i ⇒ g_i ∝ √r_i` uniquely up to a single overall scale.
3. **Simplicity of `σ_1 = 1` requires connected support (qualify):**
   - Nonnegativity + unit-sum marginals guarantee `(√r, 1, √c)` is a leading singular triple (`σ_1 = 1`).
   - It is unique up to simultaneous sign **iff the bipartite support graph is connected**. Disconnected blocks give repeated `σ = 1` where ordinary SVD can rotate. Replace *"SVD cannot mix them"* with *"We can always choose `(√r, 1, √c)` as the first singular pair; with connected support, it is unique up to simultaneous sign."*
4. **Plain SVD of `U = V_ss D_c^{-1/2}` (qualify):**
   - `√c` stays a right singular direction iff the unweighted mean of stretched profiles equals the mass-weighted mean `√c` (e.g., identical profiles even with unequal `r_i`). Say *"generally tilts"*.
   - Under a noiseless rank-`k` model, plain SVD of `U` still recovers the `k`-D linear span; it loses alignment of Axis 1 with `√c`, not the subspace.
5. **Height vs. Euclidean distance from origin (qualify):**
   - Larger `r_i` guarantees larger normal height `z_i · √c = √r_i`, NOT larger distance from origin `‖z_i‖ = √r_i ‖u_i‖` (a rare extreme profile can lie farther from `0` than a common average profile).
6. **Plane vs. simplex, truncation, and terminology (qualify):**
   - Nontrivial singular vectors `R_{2..k}` are directions *parallel to* the ambient `(n-1)`-D hyperplane `u · √c = 1` (satisfying `v · √c = 0`), not points inside the simplex.
   - Rank-`k` truncation retaining component 1 preserves `û_i · √c = 1` (and both marginals), keeping reconstructions on the affine hyperplane, though entries can go negative (leaving the nonnegative simplex).
   - In a 3-column `k = 3` toy example (`housetasks`), the ambient `(n-1)`-D plane and low-rank `(k-1)`-D plane coincide; note that distinction when moving to bulk RNA-seq (`k ≪ n`).
   - Use **uncentered cross-moment** instead of "covariance" for `∑ r_i Δ_i = 0`, and use `R_{1,*}, S_{1,*}` (`README.md`) instead of `r_1` to avoid clashing with row marginal `r_i`.
   - Note (Opus check): for any reduced-column `housetasks` example, `r` and `c` must be recomputed on the reduced subtable (verified: done in `out/slides_261216/geom_examples/data.json`).

## 3. Recommended Intuitive Explanation (Unanimous Consensus)

Replace **"stretch → slide → un-slide"** with **"weighted dots/beads on two balanced plates"** (dots never leave the plane visually).

### Slide 1 — "Flatten, Square Up, Weigh" (One Plate)
1. **Flatten (normalize):** Divide each row by its total → every gene/task lands as a dot on a flat plate (`p_i · 1 = 1`).
2. **Square up (stretch):** Divide each column axis by `√c_j` → the arrow from the origin to the balance point (`√c`) meets the plate at **`90°`**.
3. **Weigh (assign mass `r_i` — dots do NOT move!):** Draw each dot with area = its row total `r_i`. With these masses, the plate balances like a seesaw right at the arrow tip (`∑ r_i Δ_i = 0`).
   - *Biologist intuition for why weights matter (Astra):* Splitting one gene into two identical copies with half the expression each shouldn't change the geometry — mass weighting guarantees that; equal weights do not.
   - *Seesaw intuition (Opus):* A heavy dot (`0.75`) close to center (`0.25`) balances a light dot (`0.25`) far from center (`0.75`): `0.75 × 0.25 = 0.25 × 0.75`.
   - *SVD readout:* Component 1 is the `90°` balance arrow; remaining components are the directions of greatest weighted spread along the plate.

### Slide 2 — "One Table, Two Balanced Plates"
Show both plates side-by-side connected through `Z = D_r^{-1/2} Ṽ D_c^{-1/2}`:

| Factor in `Z` | Row (gene/task) plate | Column (sample/performer) plate |
|:--|:--|:--|
| `1/√c` | **squares up** the axes (`90°`) | **weighs** the dots (mass `c_j`) |
| `1/√r` | **weighs** the dots (mass `r_i`, since `1/√r = (1/r) · √r`) | **squares up** the axes (`90°`) |

- **Spoken takeaway:** *"Each square root squares up one plate and weighs the dots in the other — CA does not stretch one picture twice; it squares up and weighs both pictures at once."*
- **Two-line proof for bioinformaticians:** `Z √c = √r` and `Z^T √r = √c` — `Z` maps the `90°` arrow of one plate directly onto the `90°` arrow of the other (`σ_1 = 1`), leaving all remaining components to capture spread along both plates.
- **Optional bridge to classical CA residuals:** `Z − (√r)(√c)^T = D_r^{-1/2}(Ṽ − r c^T)D_c^{-1/2}` (weighted deviations from independence; proportional to Pearson residuals when `Ṽ = counts/N`, though not raw-count Pearson residuals under general GDS scaling).
- **Backup slide only:** Keep the radial `√r_i` slide if someone asks how an ordinary unweighted SVD executes mass-weighted fitting (`‖Z − Ẑ‖_F^2 = ∑ r_i ‖u_i − û_i‖^2`).
