# Committee Consensus Response: CA Standardized-SVD Rationale & Dimensionality-Reduction Narrative

- **Request file:** `artifact/handoff/20261217-1714_committee_ca_svd_narrative_review.md`
- **Committee members (both read-only, both archived after reading final activity):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `38f06b5b-962f-4668-af2f-4d97131fb90e`)
  - **Codex GPT-6.3-Astra** (`high`, `Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `c0f83fb2-ee59-4d46-8ea2-74af99e0fec8`)
- **Rounds:** 2 rounds (initial independent review + targeted reconciliation on 4 subtle divergences).
- **Verdict:** **Converged — approve with revisions.** Keep the user's dimensionality-reduction sequence, replace the noise-based justification for row weights with a table-total / distribution justification, keep the Pearson $\chi^2/N$ identity inside the CA paragraph, and move the Poisson/noise-model motivation to the transition into Generalized DualSimplex.

---

## 1. Mathematical & Statistical Audit (Unanimous Corrections to Turns 1–5)

Both reviewers verified that the core algebra is sound (weighted least squares $\to$ ordinary SVD of $Z_0$, marginal preservation, row–column transition identities, Hirschfeld maximal-correlation reduction, and $|\mathbf{u}^T Z \mathbf{v}| \le 1$) and independently flagged the following corrections:

| Item | Lead's earlier phrasing | Committee correction |
|:--|:--|:--|
| **Geometry of $D_c^{-1/2}$ (Turn 1-R5)** | "$D_c^{-1/2}$ rotates the plane normal $\mathbf{1} \mapsto \sqrt{\mathbf{c}}$ and centroid $\mathbf{c} \mapsto \sqrt{\mathbf{c}}$ to meet at $90^\circ$" | $D_c^{-1/2}$ is **anisotropic stretching**, not a rotation. Normals transform by the inverse transpose ($D_c^{1/2}$: $\mathbf{1} \mapsto \sqrt{\mathbf{c}}$), so $\sqrt{\mathbf{c}}$ and the transformed normal become **parallel ($0^\circ$)**, and the centroid ray $\sqrt{\mathbf{c}}$ meets the transformed simplex's **tangent plane at $90^\circ$**. |
| **Uniqueness of $r_i$ (Turn 3-2)** | "**Only** with weights $r_i$ does $V_{\text{ss}}^T\mathbf{r} = \mathbf{c}$ and total error $= \chi^2/N$" | False for a single table (when $n < m$, profiles are linearly dependent; identical profiles give an immediate counterexample). Say "$r_i$ is the choice that works for every table." (Uniqueness from splitting invariance requires weights depending *solely* on row total $f(x+y)=f(x)+f(y), f\ge 0$ plus $\sum f(r_i)=1$; profile-dependent $r_i g(\mathbf{p}_i)$ also satisfies splitting invariance.) |
| **Multinomial / $\chi^2$ variance (Turn 3-3 & Turn 1-R2)** | "$(1-r_i)(n-1)/N$ when $\mathbf{c}$ is estimated"; "multiplying by $r_i$ cancels $1/r_i$"; asymptotic null variance $(1-r_i)(1-c_j)$ | $(1-r_i)(n-1)/N$ holds only if $\mathbf{c}$ is estimated in the centering while keeping the **true** metric (or asymptotically). With estimated $\mathbf{c}$ in the metric too, conditioning on both observed margins gives the exact hypergeometric result $r_i \mathbb{E}[d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c}) \mid \mathbf{r}, \mathbf{c}] = \frac{(1-r_i)(n-1)}{N-1}$. Noise cancellation holds strictly under the **rank-1 independence null** (not general mixtures) with fixed/conditioned $n_i$. Also $(1-r_i)(1-c_j)$ is the asymptotic null variance of $\sqrt{N}(Z_0)_{ij}$ (not $(Z_0)_{ij}$), requiring large expected counts, and residuals remain correlated. |
| **Coordinate notation & optimality (Turn 4)** | "$F_{\text{full}} = \Phi_{2..n,\ast}^T\Sigma_{2..n,2..n}$"; truncated $F_q$ is "the optimal $q$-D Euclidean approximation" | `README.md` defines $\Phi$ with only $k$ rows, so write $F_{\text{full}} = D_r^{-1/2} S_{2..n,\ast}^T \Sigma_{2..n,2..n}$ (up to $\min(m,n)$ generally). Truncated $F_q$ minimizes **mass-weighted squared reconstruction error** (maximizes retained inertia), not pairwise distance discrepancies directly (and best fit to observed data $\ne$ best recovery of noiseless $V^*$). |
| **Housekeeping genes & column deviations (Turns 3 & 5)** | Abundant housekeeping genes have high leverage; "abundant columns carry larger raw deviations" | A flat housekeeping gene near $\mathbf{c}$ contributes near-zero centered inertia ($r_i d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c}) \approx 0$); leverage requires abundant *variable* rows. And even multinomial variance $c_j(1-c_j)$ is nonmonotonic, so "abundant columns carry larger raw deviations" is not generally true. |
| **Rank-1 removal & uniqueness (Turns 1 & 5)** | "removing its leading rank-1 baseline" | Always write $Z_0 = Z - \sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$ explicitly (rather than "drop component 1"), because disconnected support yields repeated $\sigma = 1$. Also truncated SVD is unique only when $\sigma_q(Z_0) > \sigma_{q+1}(Z_0)$, and note `README.md` reserves $\sigma_i$ for $Z$ ($\sigma_\ell(Z_0) = \sigma_{\ell+1}(Z)$). |
| **Terminology & `artifact/20261206_method.md` clash** | Calling $r_i$ "mass" | `README.md:106` reserves **"component mass"** for $M = D_w D_h$. Call $r_i$ **"row total"** (or "row weight"). Also note `artifact/20261206_method.md` (lines 36–61) still uses pre-swap $(\mathbf{a}, \mathbf{b})$ for marginals and $(\mathbf{r}, \mathbf{c})$ for scaling factors. |

---

## 2. How the Committee Reconciled the 4 Minor Divergences (Round 1 $\to$ Round 2)

1. **Pearson / Poisson placement ("Pearson inside, Poisson afterward"):**
   - *Round 1 divergence:* Astra kept both Pearson and Poisson out of the core CA paragraph; Opus included one combined Pearson + Poisson sentence inside it.
   - *Round 2 convergence:* Separate the two claims. Keep **one scoped sentence on Pearson's identity** ($\sum_i r_i d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c}) = \chi^2 / N$ for count tables normalized by $N$) inside the CA paragraph—it needs no noise model and directly bridges the user's $\chi^2$ intuition. Move the **Poisson mean–variance interpretation** (with the careful qualification *"known mean"*, since estimating margins introduces $(1-r_i)(1-c_j)$) to the transition / noise-model section, because in non-Poisson regimes (e.g., multiplicative noise, where `figure/fig2S/figure2S.png` and earlier benchmarks favor Uniform/QVF over Expression) low-total profiles are **not** noisier than high-total profiles. After Sinkhorn scaling, call $\|Z_0\|_F^2$ the inertia or Pearson divergence between $\widetilde{V}$ and $\mathbf{r}\mathbf{c}^T$, not $\chi^2/N$.
2. **Merging structural elements of both paragraphs:**
   - *Round 2 convergence:* Combine Opus's opening (separate each row into **row total $\times$ profile**, so $r_i$ is already on stage before the objective) and explicit **separability** statement (weights $r_i$ and $1/c_j$ factor into row and column parts, which is why diagonal scaling absorbs them into ordinary SVD) with Astra's explicit bridge from $Z_0$ to the manuscript's $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ (separating $\sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$) and simultaneous row–column representations.
3. **Terminology and "passes through $\mathbf{c}$":**
   - *Round 2 convergence:* Both adopted **"row total" / "row weight"** for $r_i$ (reserving "mass" for $M$) and stated that the optimal affine subspace passes through the weighted mean $\mathbf{c}$ as a **consequence** of least squares rather than an extra imposed constraint.
4. **Splitting invariance:**
   - *Round 2 convergence:* Keep splitting invariance out of the short intro paragraph. Both noted the exact qualifications: splitting a row of $\widetilde{V}$ preserves the loss for any marginals, whereas splitting a row of $V$ *before* Uniform scaling changes its weight; and splitting invariance does not uniquely force $r_i$ without restricting weights to depend solely on row total.

---

## 3. Consensus Narrative Flow & Draft Paragraph

**Recommended sequence:**
1. Separate each row into **row total $\times$ profile** ($\widetilde{V}_{i,\ast} = r_i \mathbf{p}_i^T$).
2. Define **$\chi^2$ distance** between profiles ($1/c_j$ column scaling).
3. State the **minimization criterion** ($\sum_i r_i d_{\chi^2}^2(\mathbf{p}_i, \widehat{\mathbf{p}}_i)$), justified without a noise model as giving each profile weight proportional to its share of the table total (and noting that the optimal affine subspace passes through $\mathbf{c}$).
4. Give the **one-sentence Pearson $\chi^2/N$ identity** (scoped to count tables normalized by $N$).
5. Invoke **separability + ordinary SVD**: because weights $r_i$ and $1/c_j$ act separately on rows and columns, diagonal scaling absorbs them into $Z_0 = Z - \sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$ ($Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$), so one truncated SVD solves both row and column reductions simultaneously.
6. **Transition to Generalized DualSimplex:** note that Poisson count variance motivates observed totals for Poisson-like counts, whereas positive diagonal scaling lets Generalized DualSimplex prescribe alternative feasible marginals $(\mathbf{r}, \mathbf{c})$ while preserving the linked dual-simplex structure of the noiseless rank-$k$ model.

### Consensus Unified Paragraph (6 sentences)

> Correspondence analysis (CA) reduces the dimension of a nonnegative table $\widetilde{V}$ of unit total (with positive marginals $\mathbf{r} = \widetilde{V}\mathbf{1}$ and $\mathbf{c} = \widetilde{V}^T\mathbf{1}$) by decomposing each row into its row total $r_i$ and normalized profile $\mathbf{p}_i$, so that $\widetilde{V}_{i,\ast} = r_i \mathbf{p}_i^T$. CA compares profiles with the chi-square distance $d_{\chi^2}(\mathbf{p}_i, \mathbf{p}_{i'}) = \|D_c^{-1/2}(\mathbf{p}_i - \mathbf{p}_{i'})\|_2$, which divides the squared difference in column $j$ by the column total $c_j$. To give each unit of the table's total equal weight, CA fits a $q$-dimensional affine subspace minimizing $\sum_i r_i \, d_{\chi^2}^2(\mathbf{p}_i, \widehat{\mathbf{p}}_i)$, which automatically passes through the weighted average profile $\mathbf{c}$. When $\widetilde{V}$ is a count table divided by its total count $N$, the total weighted variation around $\mathbf{c}$ equals Pearson's statistic per observation, $\sum_i r_i \, d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c}) = \chi^2 / N$. Because the weights $r_i$ and $1/c_j$ separate into row and column factors, diagonal scaling absorbs them into the centered profiles, turning the criterion into $\|Z_0 - \widehat{Z}_0\|_F^2$ with $Z_0 = D_r^{-1/2}(\widetilde{V} - \mathbf{r}\mathbf{c}^T)D_c^{-1/2} = Z - \sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$ and $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$. Truncated singular value decomposition (SVD) of $Z_0$ minimizes this criterion and simultaneously solves the corresponding problem for column profiles, yielding both row and column representations from one SVD.

### Consensus Transition to Generalized DualSimplex

> Pearson's weighting is natural under independent Poisson counts with known mean (where each count's variance equals its mean), whereas other noise regimes can favor different marginals. Because the algebra above requires positive marginals rather than the observed ones, Generalized DualSimplex uses positive diagonal scaling to prescribe feasible marginals $(\mathbf{r}, \mathbf{c})$, altering the profile geometry while preserving the linked dual-simplex structure of the noiseless rank-$k$ model.

### Supporting Identity for Methods (Opus's 1-line $\chi^2 \leftrightarrow r_i$ bridge)

$$\frac{\chi^2}{N} = \sum_{i,j} \frac{(\widetilde{V}_{ij} - r_i c_j)^2}{r_i c_j} = \sum_{i=1}^m r_i \sum_{j=1}^n \frac{(p_{ij} - c_j)^2}{c_j} = \|Z_0\|_F^2.$$

Since $\widetilde{V}_{ij} = r_i p_{ij}$, squaring the residual produces $r_i^2$; dividing by $r_i c_j$ cancels one factor of $r_i$, leaving $r_i$ as the row weight (and the last two equalities hold for any positive marginals, where $\|Z_0\|_F^2$ is the table's inertia / Pearson divergence).
