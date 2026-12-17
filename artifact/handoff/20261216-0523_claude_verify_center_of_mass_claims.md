# Independent Review: Verification of Center-of-Mass / Weighted-Center Claims & Updated Figures

- **Recipient:** Claude Opus 5.5 (`high`, profile `Advisor - Claude`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only reviewer. Do NOT edit, create, or delete any files. Do NOT run any experiments.

---

## 1. Claims to Verify

Please independently check the following mathematical and geometric claims the Lead made to the user, and flag any error, overstatement, missing assumption, or caveat:

### Claim 1 — "Weighted center" vs. "center of mass"
- Lead claimed: Mathematically there is no difference between **weighted center** and **center of mass** for positive weights $w_i$ ($\bar{\mathbf{x}}_w = \frac{\sum_i w_i \mathbf{x}_i}{\sum_i w_i}$). In our CA setup, with $w_i = r_i$ and $\sum_i r_i = 1$, both equal $\sum_i r_i \mathbf{p}_i = \mathbf{c}$ on `fig2` ($V_{\text{ss}}$) and $\sum_i r_i \mathbf{u}_i = \sqrt{\mathbf{c}}$ on `fig3`–`fig4` ($U = V_{\text{ss}} D_c^{-1/2}$). The only difference is connotation (data/weights vs. physics/balance point).
- **Check:** Is there any mathematical distinction or edge case (e.g., nonnegative vs. arbitrary signed weights, discrete vs. continuous mass, or any pitfall of calling $\mathbf{c}$ / $\sqrt{\mathbf{c}}$ "center of mass" in CA/GDS)?

### Claim 2 — `s.30` diagram ($U$ with dot area $r_i$) vs. standardized matrix $Z$
- Lead claimed: Stretched profiles $\mathbf{u}_i$ ($U = V_{\text{ss}} D_c^{-1/2}$) lie on the stretched simplex ($\mathbf{u}_i \cdot \sqrt{\mathbf{c}} = 1$), whereas rows of $Z = D_r^{1/2} U$ satisfy $\mathbf{z}_i \cdot \sqrt{\mathbf{c}} = \sqrt{r_i} < 1$ (e.g., in 3-col `housetasks`, `Repairs` $\sqrt{r_i} \approx 0.33$, `Official` $\approx 0.18$), so rows of $Z$ do NOT lie on the simplex.
- Bridge claimed: $\|Z - \hat{Z}\|_F^2 = \sum_i \|\sqrt{r_i}\mathbf{u}_i - \sqrt{r_i}\hat{\mathbf{u}}_i\|^2 = \sum_i r_i \|\mathbf{u}_i - \hat{\mathbf{u}}_i\|^2$, and dividing out $\sqrt{r_i}$ after SVD ($U R_{1..k,\ast}^T = D_r^{-1/2} Z R_{1..k,\ast}^T = \Phi^T \Sigma_k$) returns principal coordinates to the stretched simplex.

### Claim 3 — Why NOT add an "unweighted center" ray on `fig2` to represent old Uniform Sinkhorn
- Lead claimed:
  1. Uniform Sinkhorn scales both rows and columns until every row sums to $1/m$ and every column sums to $1/3$, moving the dots on the unit simplex so their center lands on the already-drawn purple normal `(1/3, 1/3, 1/3)`. By contrast, the unweighted average $\bar{\mathbf{p}} = \frac{1}{m}\sum_i \mathbf{p}_i$ of $V_{\text{ss}}$ reflects row normalization alone (skewed column sums).
  2. On `figure/extra/ca_geometry/input_data.json` (3-col `housetasks`, $N = 1,490$), $\mathbf{c} = (0.4027, 0.2557, 0.3416)$ ($10.25^\circ$ from `(1/3, 1/3, 1/3)`) while $\bar{\mathbf{p}} = (0.3997, 0.2573, 0.3430)$ is only $0.35^\circ$ (distance `0.0036`) from $\mathbf{c}$; and on `fig3` (`U_str`), $\bar{\mathbf{u}}$ is also $0.35^\circ$ (distance `0.0061`) from $\sqrt{\mathbf{c}}$.

### Claim 4 — Why SVD needs BOTH balance and $90^\circ$ at $\mathbf{m}$, and what happens if you align to unweighted $\bar{\mathbf{p}}$
- Lead claimed:
  1. Expanding $\sum_i w_i \mathbf{u}_i \mathbf{u}_i^T = \mathbf{m}\mathbf{m}^T + \mathbf{m}(\sum_i w_i \boldsymbol{\delta}_i)^T + (\sum_i w_i \boldsymbol{\delta}_i)\mathbf{m}^T + \sum_i w_i \boldsymbol{\delta}_i \boldsymbol{\delta}_i^T$ (with $\mathbf{u}_i = \mathbf{m} + \boldsymbol{\delta}_i$, $\sum_i w_i = 1$): balance ($\sum_i w_i \boldsymbol{\delta}_i = \mathbf{0}$) kills the cross terms and $90^\circ$ ($\boldsymbol{\delta}_i \cdot \mathbf{m} = 0$) kills the last term applied to $\mathbf{m}$, making $\mathbf{m}$ an exact singular vector orthogonal to all remaining SVD axes.
  2. Aligning the normal to the unweighted row center $\bar{\mathbf{p}}$ with equal weights $1/m$ gives $\tilde{Z} = \frac{1}{\sqrt{m}} V_{\text{ss}} D_{\bar{p}}^{-1/2}$, which *is* algebraically valid (CA on $\frac{1}{m} V_{\text{ss}}$), so the reason not to use it here is statistical/biological (gives low-expression genes equal weight $1/m$) and two-sided (requires rescaling rows of $\widetilde{V}$ first).

---

## 2. Updated Figures & Backup to Verify

The user also asked to back up the current `"weighted center"` figures to a folder and replace `"weighted center"` with `"center of mass"` across all figures. Please check:

1. Backup exists and preserves original `"weighted center"` files: `figure/extra/backup_weighted_center/ca_geometry/` and `figure/extra/backup_weighted_center/rnaseq_gene_view/`.
2. All 7 updated SVGs and 600 dpi PNGs cleanly display `"center of mass"` with no clipping, overlaps, or leftover `"weighted center"` labels (and no other SVGs in `figure/` still contain `"weighted center"`):
   - `figure/extra/ca_geometry/fig2_simplex.{svg,png}`
   - `figure/extra/ca_geometry/fig3_stretched.{svg,png}`
   - `figure/extra/ca_geometry/fig4_weighted.{svg,png}`
   - `figure/extra/ca_geometry/fig4_weighted_col.{svg,png}`
   - `figure/extra/rnaseq_gene_view/fig2_simplex.{svg,png}`
   - `figure/extra/rnaseq_gene_view/fig3_stretched.{svg,png}`
   - `figure/extra/rnaseq_gene_view/fig4_weighted.{svg,png}`
3. Generator scripts and `slide_text.md` notes match (`make_figs_2_3_4.py`, `make_fig4_col.py`, `make_rnaseq_gene_view.py`, both `slide_text.md`).

---

## 3. Required Output

Return a concise verdict (`APPROVE` / `APPROVE WITH CAVEATS` / `NEEDS FIX`), findings per claim (1–4) and figure check, with exact numbers/line citations and any caveats or wording refinements.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT run any experiments.
