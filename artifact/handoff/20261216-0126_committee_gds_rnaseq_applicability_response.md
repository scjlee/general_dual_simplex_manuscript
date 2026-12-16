# Committee Consensus Response: Applying `fig0`–`fig4` CA Geometry to Bulk RNA-seq with Unknown Cell Profiles (GDS)

- **Brief:** `artifact/handoff/20261216-0126_committee_gds_rnaseq_applicability.md`
- **Members (read-only, no scripts/experiments/edits, converged in 1 round, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`, agent `31f9ffe8-3b8f-4f9a-8ff2-7c9adafad677`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `824589e4-9d8f-493f-9216-0a8574b234cb`)
- **Code/notation checked:** `README.md:90–115`; `GeneralDualSimplex` 0.48.0 (`adc58ef59e44e4179b69f9d824b82913eb16ac2a`, `R/dso-scaling.R`, `R/dso-optimization.R`, `R/dso-optimization-post-processing.R`).

---

## 1. Unanimous Verdict

**Approve with revisions (converged in Round 1, zero disagreements).**

Both reviewers independently verified every formula and geometric claim in the core answer:

- The `fig0`–`fig4` sequence applies directly to the **standardization stage** of Generalized DualSimplex (GDS) on bulk RNA-seq without knowing $W$ or $H$.
- The purple triangle's corners are **observed bulk samples** (ambient `(n − 1)`-simplex), **not** the unknown cell types.
- Under the noiseless rank-$k$ linear mixture model, the unknown `(k − 1)`-D latent simplex sits nested inside the stretched `(n − 1)`-D ambient simplex (touching the ambient boundary only if pure samples/zero patterns occur) and contains `√c` in its **relative interior** (since `μ_t > 0, ∑ μ_t = 1`).
- Because `√c` is orthogonal to the entire `(n − 1)`-D stretched ambient hyperplane `√c^T u = 1`, it is automatically orthogonal to any flat sheet contained inside it.

---

## 2. Revisions Adopted from Both Reviewers

1. **Broaden "before `fig0`" beyond Sinkhorn (`R/dso-scaling.R`, `adc58ef59e44e4179b69f9d824b82913eb16ac2a`):** Sinkhorn-to-prescribed-targets describes Uniform and prescribed schemes; Expression divides by grand total (normalized observed totals), Homoskedastic uses no Sinkhorn (`r = l^2, c = h^2` from leading singular vectors of `V`), and Landa/QVF run Sinkhorn on a variance proxy then read marginals from leading singular vectors. Say *"GDS first rescales rows and columns by positive factors (`Ṽ = D_a V D_b`), setting `(r, c)` either directly or from the data."*
2. **Avoid overstating tilt/weights & drop "degenerate":** Call Uniform an **isotropic / balanced special case** (zero tilt, equal stretch `√n`, equal weights `1/m`). Note that tilt depends only on `c` and dot weights only on `r` — so on CPM/TPM input with equal sample totals (`c_j = 1/n`), Expression has **no tilt** on `fig3` in the gene view while still having unequal gene weights on `fig4`.
3. **Separate `fig0`–`fig4` (standardization) from SVD and corner estimation** (drop "Step −1 / 5 / 6" numbering; use *"before `fig0`"* and *"after `fig4`"*). Note explicitly that `fig4` draws dot area with fixed positions while the rows of `Z` multiply those points by `√r_i` (leaving the plane), and state the three reasons stretch + weights are used: fix Component 1 as `√c` in advance, let one SVD serve both views, and set the squared-error weighting under noise.
4. **Contrast WHICH view holds unknown cell *profiles* (`W̃`) vs. abundance patterns (`H̃`):**
   - In the **`fig0`–`fig4` gene view** (dots = genes, axes = `n` bulk samples), the hidden corners are the rows of `H̃` (each cell type's scaled abundance pattern across samples); a dot near an outer *plate* corner is sample-specific, whereas a cell-type marker sits near a *hidden* corner.
   - In the **mirrored sample view** (dots = bulk samples, axes = `m` genes), the hidden corners are the columns of `W̃` (the unknown cell-type expression profiles!).
5. **Tighten noisy-case, solver, and assumption statements:**
   - Mixture linearity requires **linear-scale** nonnegative expression (counts, CPM, TPM — not log-transformed), all-zero genes removed, and `rank(V) = k` for an exact `(k − 1)`-D sheet.
   - Under noise, `(r, c)` come from the noisy scaled table: the true sheet (under the same scaling) still lies in the ambient hyperplane (orthogonality survives) but generally misses `√c`, whereas the *fitted* SVD plane always passes through `√c` (unique if `σ_k > σ_{k+1}`), minimizing weighted squared error in **stretched coordinates** (in-sheet noise and sheet rotation remain, and discarded directions may carry signal).
   - Principal-coordinate matrices (`V_ss Ψ^T = Φ^T Σ_k`, `Φ V_fs = Σ_k Ψ`) have `k` coordinates; dropping the constant first coordinate `1` gives the `(k − 1)`-D maps.
   - Link enforcement (`Ω M X = Σ_k`) depends on the solver (positivity/alignment enforce it exactly; QP and coordinate descent fit it softly).
   - Changing the scaling scheme moves the dots and changes the stretch as well as the weights; without noise, feasible schemes recover the same factorizations after unscaling; under noise, marginal choice *can* affect accuracy. Interpreting `Ĥ` as cell fractions additionally requires the linear mixture model and component scaling (`R/dso-optimization-post-processing.R`).

---

## 3. Recommended Presentation Framing & Optional Next Schematic

- **Plain-English anchor line (Astra):** *"With 100 samples and three cell types, we start with 100 axes and look for a hidden triangle."*
- **Core boundary:** The observed table determines the CA standardization geometry (`fig0`–`fig4` + SVD), while biological identification of the hidden corners requires additional identifiability assumptions.
- **Note on `slide_text.md` Fig 4 title:** *"one vote per response"* applies specifically to Expression on raw counts (Uniform gives one vote per gene).
- **Optional bridging schematic suggested by Opus:** A synthetic **3-sample, 2-cell-type** drawing reusing the exact same 3D camera, where noiseless gene dots collapse onto a **1D line segment inside the purple triangle passing through `√c`** whose endpoints are the 2 unknown cell types (which dots need not reach).
