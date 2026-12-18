# Committee Consensus Response: Direct $\widetilde{V} \to \widehat{\widetilde{V}} \to Z$ Correspondence Analysis Paragraph

- **Request file:** `artifact/handoff/20261217-1908_committee_ca_direct_vtilde_paragraph_review.md`
- **Committee members (both read-only, both archived after reading final activity):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `353aae2c-cd21-4f3f-b057-01e558d065d6`)
  - **Codex GPT-6.3-Astra** (`high`, `Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `89825d87-46cf-4636-b280-7ae2777cfd94`)
- **Rounds:** 1 round (complete independent convergence; no disagreements requiring Round 2).
- **Verdict:** **Approve with revisions.** Both reviewers unanimously endorse keeping the direct $\widetilde{V} \to \widehat{\widetilde{V}} \to Z$ route in the main text and deferring profiles ($V_{\text{ss}}, V_{\text{fs}}$) to the subsequent simplex-geometry step.

---

## 1. Unanimous Required Revisions (4 Fixes Identified Independently by Both)

1. **Choose the first singular pair BEFORE truncating:** State $S_{1,\ast} = (\sqrt{\mathbf{r}})^T$, $R_{1,\ast} = (\sqrt{\mathbf{c}})^T$ (with $\sigma_1 = 1$) *before* keeping the first $k$ components. If bipartite support is disconnected ($p$ blocks), $\sigma = 1$ repeats $p$ times; when $k < p$, an arbitrary rank-$k$ truncation can drop part of the baseline and lose marginal preservation (Opus's counterexample: $\widetilde{V} = \frac{1}{2}I_2$ at $k = 1$, where $\operatorname{diag}(\frac{1}{2}, 0)$ has equal error to $\mathbf{r}\mathbf{c}^T$ but breaks marginals).
2. **Close the leap from minimum error to maximum retained inertia (and fix "share" $\to$ "amount"):** Explicitly write the orthogonal split for the truncated SVD solution:
   $$\underbrace{\sum_{\ell \ge 2} \sigma_\ell^2}_{\text{total inertia}} = \underbrace{\sum_{\ell = 2}^{k} \sigma_\ell^2}_{\text{retained inertia}} + \underbrace{\sum_{\ell > k} \sigma_\ell^2}_{\text{minimum error}}.$$
   Because total inertia is fixed, minimizing approximation error maximizes retained inertia. Note that $\sum_{\ell=2}^k \sigma_\ell^2$ is the **amount** of retained inertia (the *share* requires dividing by total inertia $> 0$), and this orthogonal split applies to the SVD solution, not arbitrary rank-$k$ matrices.
3. **Replace "ordinary least squares":** Write **"unweighted low-rank approximation"** (citing Eckart–Young–Mirsky), noting both that the weights $1/(r_i c_j)$ factor into row and column terms (explaining *why* diagonal scaling absorbs them, unlike general entrywise weights $w_{ij}$) and that positive diagonal scaling preserves rank ($\operatorname{rank}(\widehat{Z}) = \operatorname{rank}(\widehat{\widetilde{V}})$).
4. **Fix the Pearson sentence:** *"Pearson's $\chi^2$ per count on a normalized contingency table"* muddles which table carries the $\chi^2$ statistic. Write *"For a contingency table divided by its grand total, total inertia equals Pearson's $\chi^2$ divided by that grand total"* (or $\chi^2 / N$ if $N$ is defined; or omit if avoiding count-table language altogether). Note that after Sinkhorn scaling to prescribed marginals, inertia is no longer the $\chi^2 / N$ of the original counts.

---

## 2. Edge Cases & Precision Notes Checked by Both Reviewers

- **Ties ($\sigma_k = \sigma_{k+1} > 0$):** Minimizer $\widehat{\widetilde{V}}$ is nonunique (say *"a solution"*), though minimum error and retained inertia are unchanged.
- **$k = 1$:** Prescribed solution is $\widehat{\widetilde{V}} = \mathbf{r}\mathbf{c}^T$ with zero retained inertia.
- **$k \ge \operatorname{rank}(\widetilde{V})$:** Reconstruction is exact (includes the noiseless rank-$k$ model in `README.md:94`), so truncation is nontrivial only under noise.
- **Zero inertia ($\widetilde{V} = \mathbf{r}\mathbf{c}^T$):** Retained inertia is $0$ and retained fraction is undefined.
- **Negative fitted entries:** Truncated SVD preserves marginals but imposes no nonnegativity constraint; $\widehat{\widetilde{V}}$ can have negative entries even for a strictly positive connected table with a unique rank-$k$ fit (Opus's counterexample: symmetric count table with rows $(55, 1, 4)$, $(1, 55, 4)$, $(4, 4, 52)$, $N = 180$, singular values $1, 0.9, 0.8$; unique $k = 2$ fit has first row $(47, -7, 20)$ with row sum $60$). Mention this when introducing simplex geometry so readers do not assume $\widehat{\widetilde{V}}$ itself yields nonnegative mixture proportions.
- **Same optimum vs. identical problem (Opus):** The rank-$k$ unconstrained problem searches a slightly larger set than the $(k - 1)$-dimensional affine profile problem, yet achieves the **same optimum** (with equal weighted error).
- **Generalized DualSimplex bridge (both):** Algebra holds for any feasible positive prescribed marginals $(\mathbf{r}, \mathbf{c})$ via $\widetilde{V} = D_a V D_b$. On the input scale $V$, the effective error weight on nonzero entry $(i, j)$ is $a_i^2 b_j^2 / (r_i c_j) = (Z_{ij} / V_{ij})^2$, so choosing marginals chooses error weights on $V$. Optimal fit to observed $\widetilde{V}$ at fixed marginals does not guarantee best recovery of ground truth $V^*$, and minimum errors under different marginals are not directly comparable.

---

## 3. Consensus Polished Main-Text Paragraph

> Correspondence analysis (CA) describes how $\widetilde{V}$ departs from independence ($\mathbf{r}\mathbf{c}^T$), measuring this departure by total inertia:
> $$\sum_{i=1}^m \sum_{j=1}^n \frac{(\widetilde{V}_{ij} - r_i c_j)^2}{r_i c_j},$$
> which divides each squared deviation by its expected value under independence (and equals Pearson's $\chi^2$ divided by the grand total when $\widetilde{V}$ is a contingency table normalized by its total count). To reduce dimension, CA approximates $\widetilde{V}$ by a matrix $\widehat{\widetilde{V}}$ of rank at most $k$ minimizing the squared error under the same weights:
> $$\sum_{i=1}^m \sum_{j=1}^n \frac{(\widetilde{V}_{ij} - \widehat{\widetilde{V}}_{ij})^2}{r_i c_j} = \|Z - \widehat{Z}\|_F^2, \qquad Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2},$$
> where $\widehat{Z} = D_r^{-1/2}\widehat{\widetilde{V}}D_c^{-1/2}$ also has rank at most $k$ because positive diagonal scaling preserves rank. Since each weight $1/(r_i c_j)$ factors into a row term and a column term, this scaling converts the weighted objective into an unweighted low-rank approximation of $Z$, solved by its singular value decomposition (SVD) $Z = S^T \Sigma R$ (Eckart–Young–Mirsky). Its largest singular value is $\sigma_1 = 1$, and we choose $S_{1,\ast} = (\sqrt{\mathbf{r}})^T$ and $R_{1,\ast} = (\sqrt{\mathbf{c}})^T$ as the first singular pair, representing the independence baseline $\mathbf{r}\mathbf{c}^T$, while the remaining components carry total inertia ($\sum_{\ell \ge 2} \sigma_\ell^2$). Keeping the first $k$ components preserves both marginals in $\widehat{\widetilde{V}}$ and splits total inertia into retained inertia ($\sum_{\ell=2}^k \sigma_\ell^2$) plus minimum reconstruction error ($\sum_{\ell > k} \sigma_\ell^2$); because the total is fixed, minimizing this error maximizes the retained inertia.
