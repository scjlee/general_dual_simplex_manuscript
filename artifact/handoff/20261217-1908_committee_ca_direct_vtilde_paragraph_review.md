# Committee Review: Direct $\widetilde{V} \to \widehat{\widetilde{V}} \to Z$ Correspondence Analysis Paragraph (Main Text)

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_693d7232ef14b49a`
- **Canonical Notation:** `README.md` lines 90–115 ($\widetilde{V} = D_a V D_b$ with $\sum_{ij}\widetilde{V}_{ij}=1$, positive marginals $\mathbf{r} = \widetilde{V}\mathbf{1}$, $\mathbf{c} = \widetilde{V}^T\mathbf{1}$, $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T\Sigma R$, $\sigma_1 = 1$, $S_{1,\ast} = (\sqrt{\mathbf{r}})^T$, $R_{1,\ast} = (\sqrt{\mathbf{c}})^T$, $\Phi = S_{1..k,\ast}D_r^{-1/2}$, $\Psi = R_{1..k,\ast}D_c^{-1/2}$, $V_{\text{ss}} = D_r^{-1}\widetilde{V}$, $V_{\text{fs}} = \widetilde{V}D_c^{-1}$).
- **Prior committee record (context only):** `artifact/handoff/20261217-1714_committee_ca_svd_narrative_review_response.md`.
- **Role:** Read-only committee review. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. Context & How This Draft Evolved

This paragraph is intended for the **main text**, immediately **after** $\widetilde{V}$ (unit total) and its positive row and column marginals $\mathbf{r}$ and $\mathbf{c}$ have already been introduced.

After the earlier committee review, the user simplified the narrative further to eliminate unnecessary geometric jargon (*affine subspace*, *Pythagorean theorem*, *$\chi^2$-orthogonal projection*) and asked a sharper structural question:

> *"Why we even need row profile here? Can we just directly go from $\sum\sum (\widetilde{V}_{ij} - r_i c_j)^2 / (r_i c_j)$ to $\sum\sum (\widetilde{V}_{ij} - \widehat{\widetilde{V}}_{ij})^2 / (r_i c_j)$?"*

The Lead confirmed that going directly from $\widetilde{V}$ to a rank-at-most-$k$ approximation $\widehat{\widetilde{V}}$ under inverse-marginal weights $1/(r_i c_j)$ is mathematically identical to the weighted row-profile problem—while keeping row–column symmetry explicit from the start, matching `README.md`'s rank $k$ directly (without $q = k - 1$ translation), and deferring row/column profiles ($V_{\text{ss}}, V_{\text{fs}}$) to the subsequent step where simplex geometry is introduced.

---

## 2. Candidate Main-Text Paragraph Under Review

> Correspondence analysis (CA) reduces the dimension of $\widetilde{V}$ by finding a low-rank approximation $\widehat{\widetilde{V}}$ that keeps as much of its departure from independence ($\mathbf{r}\mathbf{c}^T$) as possible. CA measures this departure by total inertia (which equals Pearson's $\chi^2$ per count on a normalized contingency table):
> $$\sum_{i=1}^m \sum_{j=1}^n \frac{(\widetilde{V}_{ij} - r_i c_j)^2}{r_i c_j}.$$
> Using the same inverse-marginal weights $1/(r_i c_j)$, CA approximates $\widetilde{V}$ by a matrix $\widehat{\widetilde{V}}$ of rank at most $k$ minimizing the weighted squared error:
> $$\sum_{i=1}^m \sum_{j=1}^n \frac{(\widetilde{V}_{ij} - \widehat{\widetilde{V}}_{ij})^2}{r_i c_j} = \|Z - \widehat{Z}\|_F^2, \qquad Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2},$$
> where $\widehat{Z} = D_r^{-1/2}\widehat{\widetilde{V}}D_c^{-1/2}$ also has rank at most $k$. Because the weights absorb into $Z$, the problem becomes ordinary least squares, solved by truncating the singular value decomposition (SVD) $Z = S^T \Sigma R$ to its first $k$ components. Choosing the first singular pair as $S_{1,\ast} = (\sqrt{\mathbf{r}})^T$ and $R_{1,\ast} = (\sqrt{\mathbf{c}})^T$ (with $\sigma_1 = 1$) captures the independence baseline $\mathbf{r}\mathbf{c}^T$ and automatically preserves both marginals in $\widehat{\widetilde{V}}$, while the next $k - 1$ components capture the largest possible share of total inertia ($\sum_{\ell=2}^k \sigma_\ell^2$).

---

## 3. Questions for the Committee

1. **Mathematical & statistical audit:**
   - Verify every claim, equation, rank statement, marginal-preservation statement, and inertia statement in the candidate paragraph (including edge cases: disconnected support where $\sigma = 1$ has multiplicity $> 1$, ties $\sigma_k = \sigma_{k+1}$, $k = 1$, $k \ge \operatorname{rank}(\widetilde{V})$, and whether $\widehat{\widetilde{V}}$ can contain negative entries).
   - Check subtle wording:
     - Is *"equals Pearson's $\chi^2$ per count on a normalized contingency table"* accurate and clear?
     - Is *"keeps as much of its departure from independence ($\mathbf{r}\mathbf{c}^T$) as possible"* logically bridged to minimizing $\sum_{i,j}(\widetilde{V}_{ij} - \widehat{\widetilde{V}}_{ij})^2 / (r_i c_j)$, or is there a hidden leap (e.g., why minimizing error around $\widetilde{V}$ maximizes captured inertia around $\mathbf{r}\mathbf{c}^T$)?
     - Check whether *"truncating the singular value decomposition (SVD) $Z = S^T \Sigma R$ to its first $k$ components"* followed by *"Choosing the first singular pair..."* handles disconnected support cleanly (or whether the order of those two sentences should be swapped / combined).
2. **Narrative & pedagogical critique (Direct $\widetilde{V} \to Z$ vs. Profile $V_{\text{ss}} \to Z$):**
   - Is skipping $V_{\text{ss}}$ here and introducing $V_{\text{ss}}, V_{\text{fs}}$ in the next step (for simplex geometry) genuinely better for the main text of this manuscript, or does omitting $V_{\text{ss}}$ leave *"inverse-marginal weights $1/(r_i c_j)$"* under-motivated?
   - Does this direct framing transition cleanly into Generalized DualSimplex (prescribed Sinkhorn marginals $(\mathbf{r}, \mathbf{c})$ and non-Poisson noise regimes) without creating any tension with later sections?
3. **Concrete revision:**
   - Return a verdict (approve / approve with revisions / reject) and a crisp, publication-ready polished version of the paragraph (keeping plain English, short sentences, minimal jargon, and canonical `README.md` notation).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
