# Committee Review: Does the `fig0`–`fig4` CA Geometry Sequence Apply to Bulk RNA-seq with Unknown Cell Profiles (Generalized DualSimplex)?

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee review. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. User's Question & Context

The user just finalized the 5-figure CA geometry schematic sequence (`figure/extra/ca_geometry/fig0_cone.png` .. `fig4_weighted.png`) built on the 3-column `housetasks` table, and now asks:

> *"Does this sequence also apply to the RNA-seq with unknown cell profiles, that is, our general dual simplex method? Explain your answer and let committee review it."*

**Optional read-only references (already in repo):**
- Canonical notation: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115).
- Prior lab-talk summary: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_lab_presentation_ca_geometry_summary.md` (Sections 2–3).
- Dual-simplex duality & exact assumptions: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_dual_simplex_duality_and_figure2.md` (Section 2).
- Rendered schematics (if helpful): `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/ca_geometry/fig0_cone.png` .. `fig4_weighted.png`.

---

## 2. Lead's Draft Answer (Under Committee Audit)

### Short Answer
**Yes — the `fig0 → fig4` geometric sequence applies verbatim to the standardization and subspace-extraction stage of Generalized DualSimplex (GDS) on bulk RNA-seq, *without* needing to know the cell-type profiles $W$ or proportions $H$.**

However, three essential distinctions separate the 3-column `housetasks` drawings from complete RNA-seq deconvolution in GDS:

1. **There is a Step −1 before `fig0` (Sinkhorn scaling $V \to \widetilde{V} = D_a V D_b$):**
   - Classical CA (`housetasks`) simply divides raw counts by the grand total ($\widetilde{V} = V / N$), fixing $(\mathbf{r}, \mathbf{c})$ to the observed row and column totals (= the **Expression** marginal scheme in GDS).
   - GDS generalizes this by first letting you choose **any feasible positive target marginals** $(\mathbf{r}, \mathbf{c})$ (each summing to 1, permitted by the zero pattern of $V$) and running Sinkhorn-Knopp scaling to obtain $\widetilde{V} = D_a V D_b$ with $\widetilde{V}\mathbf{1} = \mathbf{r}$ and $\widetilde{V}^T\mathbf{1} = \mathbf{c}$.
   - Once $\widetilde{V}$ is formed, **`fig0 → fig4` runs identically on $\widetilde{V}$:**
     - **Expression marginals** ($\widetilde{V} = V/N$): literally classical CA (`fig0 → fig4` with unequal stretch and unequal dot weights).
     - **Uniform marginals** ($r_i = 1/m, c_j = 1/n$, original DualSimplex / Kleverov et al. 2026): a degenerate special case where $\mathbf{c} = \frac{1}{n}\mathbf{1}$ already matches the `(1, ..., 1)` plane normal at `fig2` (zero tilt; `fig3` stretches all axes equally by $\sqrt{n}$; `fig4` gives every gene equal weight $1/m$).
     - **General feasible $(\mathbf{r}, \mathbf{c})$** (e.g., Expression, Landa, Homoskedastic, QVF): `fig3`'s unequal stretch ($D_c^{-1/2}$) and `fig4`'s unequal dot weights ($r_i$) are both nontrivial and active.

2. **Critical geometric distinction — the purple triangle in `fig0–fig4` is the *ambient observed-sample simplex* (dim `n − 1`), NOT the *unknown latent cell-type triangle* (dim `k − 1`):**
   - In `housetasks` (`fig0–fig4`), the 3 axes (`Wife`, `Husband`, `Jointly`) are the **`n = 3` observed columns** of $\widetilde{V}$.
   - In bulk RNA-seq with $m$ genes, $n$ bulk samples (e.g., $n = 100$), and $k$ unknown cell types (e.g., $k = 3$), the axes of `fig0–fig4` are the **`n` observed bulk samples** in $\mathbb{R}^n$ — **not** the $k$ unknown cell types. That is *why* `fig0 → fig4` works without knowing $W$ or $H$: everything in `fig0 → fig4` uses only $\widetilde{V}$ and its known marginals $(\mathbf{r}, \mathbf{c})$.
   - **Where the unknown cell types sit:** Under the noiseless rank-$k$ model $V^* = WH$ ($\widetilde{V} = \widetilde{W} M \widetilde{H}$):
     - Row-normalized gene profiles satisfy $V_{\text{ss}} = D_r^{-1}\widetilde{V} = B_{\text{ss}}\widetilde{H}$, where $B_{\text{ss}} = D_r^{-1}\widetilde{W}M \ge 0$ has rows summing to 1 and each row of $\widetilde{H}$ lies on the `(n − 1)`-D unit sample simplex ($\widetilde{H}\mathbf{1}_n = \mathbf{1}_k$).
     - After `fig3` stretching ($D_c^{-1/2}$), every gene dot $V_{\text{ss}} D_c^{-1/2} = B_{\text{ss}}(\widetilde{H} D_c^{-1/2})$ is the **same convex combination** of the $k$ unknown **stretched rows of $\widetilde{H} D_c^{-1/2}$** (each representing a hypothetical pure marker gene for one cell type).
     - Therefore, **the unknown `(k − 1)`-D latent cell-type triangle is nested *inside* the `(n − 1)`-D stretched ambient sample simplex**, and passes strictly through the weighted center $\sqrt{\mathbf{c}}$ (since $\boldsymbol{\mu}^T (\widetilde{H} D_c^{-1/2}) = \mathbf{c}^T D_c^{-1/2} = \sqrt{\mathbf{c}}^T$ with $\boldsymbol{\mu} = \operatorname{diag}(M)$, $\mu_t > 0$, $\sum_t \mu_t = 1$).
   - **Why `fig3`'s `90°` alignment and `fig4`'s weights still matter when cell types are unknown:**
     - Because the unknown `(k − 1)`-D latent cell-type sheet lies *inside* the `(n − 1)`-D stretched ambient hyperplane $\sqrt{\mathbf{c}}^T \mathbf{u} = 1$ and passes through $\sqrt{\mathbf{c}}$, making `0 → √c` perpendicular to the entire `(n − 1)`-D ambient hyperplane **automatically** makes `0 → √c` perpendicular to the unknown `(k − 1)`-D latent sheet — without knowing where that sheet or its corners lie!
     - Then `fig4`'s row weights $r_i$ balance the cloud at $\sqrt{\mathbf{c}}$ so that ordinary SVD of $Z = D_r^{+1/2}(V_{\text{ss}} D_c^{-1/2}) = D_r^{-1/2}\widetilde{V} D_c^{-1/2}$ locks Component 1 onto $(\sqrt{\mathbf{r}}, 1, \sqrt{\mathbf{c}})$ (unique up to sign under connected support) and extracts Components `2..k` (`R_{2..k}`), recovering the exact `(k − 1)`-D latent plane without noise and the `r_i`-weighted least-squares best-fit `(k − 1)`-D plane under noise (filtering off-sheet noise in dimensions `k+1..`).

3. **What `fig0 → fig4` alone do NOT show (the dual view + Steps 5–6 of GDS):**
   - **Mirror symmetry (sample view in gene space $\mathbb{R}^m$):** The exact same `fig0 → fig4` sequence runs simultaneously on the columns (bulk samples) inside the `(m − 1)`-D ambient gene simplex (`Ṽ → V_fs = Ṽ D_c^{-1} → D_r^{-1/2} V_fs → Z = (D_r^{-1/2} V_fs) D_c^{+1/2}`), where the $k$ unknown latent corners are the stretched cell-type profiles $D_r^{-1/2}\widetilde{W}$ (hypothetical pure cell-type samples). Both weighted-stretched plates collapse into the **single matrix $Z = D_r^{-1/2}\widetilde{V} D_c^{-1/2}$**, so **one SVD of $Z$** yields paired `(k − 1)`-D principal-coordinate maps for **both** genes ($V_{\text{ss}}\Psi^T = \Phi^T\Sigma_k$) and samples ($\Phi V_{\text{fs}} = \Sigma_k\Psi$).
   - **Step 5 (Dual Simplex Corner Finding):** `fig0 → fig4` + SVD finds the two flat `(k − 1)`-D **planes/sheets**, NOT the unknown cell-type corners (pure samples or pure markers need not be observed directly). GDS jointly estimates the linked `k`-vertex simplices $(\Omega, X)$ and component masses $M$ by balancing enclosure ($W \ge 0, H \ge 0$) and the coupling $\Omega M X = \Sigma_k$ (exact in the noiseless rank-$k$ model; penalized in the solver under noise).
   - **Step 6 (Unscaling):** Undo Sinkhorn scaling $(D_a, D_b)$ and allocate component mass to recover $(\widehat{W}, \widehat{H})$ on the original RNA-seq scale (sample coordinates inside the fitted simplex are *scaled* proportions until unscaled).
   - **Caveats:** Under noise, exact rank-$k$ containment and $\Omega M X = \Sigma_k$ hold only approximately, unique biological recovery still requires identifiability conditions beyond rank-$k$ enclosure + coupling, and the choice of target marginals $(\mathbf{r}, \mathbf{c})$ changes the `fig4` weights and therefore changes subspace and deconvolution accuracy.

---

## 3. Questions for the Committee

1. **Mathematical & conceptual accuracy:** Is every claim, formula, and geometric relationship in Section 2 strictly correct (including the nested `(k − 1)`-D simplex inside the `(n − 1)`-D ambient stretched hyperplane, `√c` lying strictly inside the latent simplex, the automatic orthogonality argument, and the uniform-marginal special case)? Any subtle edge cases, hidden assumptions, or imprecisions?
2. **Clarity for a mixed biologist + bioinformatician audience:** Is there any part of the explanation that could confuse someone who just watched `fig0`–`fig4` on `housetasks` (for instance, mixing up the `3` performers in `housetasks` with `3` cell types in RNA-seq, or the role of `n` samples vs `k` cell types)? How would you sharpen or shorten the explanation — especially a crisp 1-paragraph intuition + clean mapping table from `housetasks` (`fig0`–`fig4`) → RNA-seq GDS?
3. **Verdict:** Approve as-is / Approve with revisions (list concrete changes).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
