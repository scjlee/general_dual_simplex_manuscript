# Committee Review: CA Standardized-SVD Rationale & Dimensionality-Reduction Narrative

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_693d7232ef14b49a`
- **Canonical Notation:** `README.md` lines 90–115 ($\widetilde{V} = D_a V D_b$ with $\sum_{ij}\widetilde{V}_{ij}=1$, positive marginals $\mathbf{r} = \widetilde{V}\mathbf{1}$, $\mathbf{c} = \widetilde{V}^T\mathbf{1}$, $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T\Sigma R$, $\Phi = S_{1..k,\ast}D_r^{-1/2}$, $\Psi = R_{1..k,\ast}D_c^{-1/2}$, $V_{\text{ss}} = D_r^{-1}\widetilde{V}$, $V_{\text{fs}} = \widetilde{V}D_c^{-1}$).
- **Role:** Read-only committee review and narrative consultation. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. Full Summary of the User–Lead Discussion to Audit

### Turn 1 — Rationale for SVD on standardized correspondence ($Z$) or residual ($Z_0$) matrix
- **User asked:** *"What is the rational of performing SVD on standardized correspondence (or residual) matrix in correspondence analysis?"*
- **Lead's claims to check:**
  - Setup: $\widetilde{V} \in \mathbb{R}_{\ge 0}^{m \times n}$ summing to $1$ (in classical CA on count table $V$ with total $N$, $\widetilde{V} = V/N$), positive marginals $\mathbf{r}, \mathbf{c}$, row profiles $V_{\text{ss}} = D_r^{-1}\widetilde{V}$, column profiles $V_{\text{fs}} = \widetilde{V}D_c^{-1}$, $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$, $Z_0 = D_r^{-1/2}(\widetilde{V} - \mathbf{r}\mathbf{c}^T)D_c^{-1/2} = Z - \sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$.
  - **Rationale 1 (Weighted $\chi^2$ least squares $\to$ ordinary SVD):** Minimizing $\sum_{i=1}^m r_i \, d_{\chi^2}^2(\mathbf{p}_i, \widehat{\mathbf{p}}_i) = \|D_r^{1/2}(V_{\text{ss}} - \widehat{V}_{\text{ss}})D_c^{-1/2}\|_F^2 = \|Z_0 - \widehat{Z}_0\|_F^2$ over $\operatorname{rank}(\widehat{V}_{\text{ss}} - \mathbf{1}\mathbf{c}^T) \le q$ is solved globally by truncated ordinary SVD of $Z_0$ (Eckart–Young–Mirsky). Because $Z_0\sqrt{\mathbf{c}} = \mathbf{0}$ and $Z_0^T\sqrt{\mathbf{r}} = \mathbf{0}$, any truncated SVD $\widehat{Z}_0$ automatically preserves both marginals ($\widehat{V}_{\text{ss}}\mathbf{1} = \mathbf{1}$ and $\widehat{\widetilde{V}}^T\mathbf{1} = \mathbf{c}$).
  - **Rationale 2 (Pearson's $\chi^2$ / inertia):** $(Z_0)_{ij} = \frac{1}{\sqrt{N}} \frac{V_{ij} - E_{ij}}{\sqrt{E_{ij}}}$ with $E_{ij} = N r_i c_j$, so $\|Z_0\|_F^2 = \chi^2 / N = \sum_{\ell \ge 1}\sigma_\ell(Z_0)^2$. Asymptotic null variance of each Pearson residual with estimated marginals is $(1 - r_i)(1 - c_j)$.
  - **Rationale 3 (Row–column symmetry):** $D_r^{1/2}(V_{\text{ss}}D_c^{-1/2}) = Z = (D_r^{-1/2}V_{\text{fs}})D_c^{1/2}$, so one SVD solves both row and column clouds with identical singular values and barycentric transitions $V_{\text{ss}}\Psi^T = \Phi^T\Sigma_{1..k,1..k}$ and $\Phi V_{\text{fs}} = \Sigma_{1..k,1..k}\Psi$.
  - **Rationale 4 (Canonical correlation, Hirschfeld 1935):** Maximizing $\boldsymbol{\phi}^T \widetilde{V} \boldsymbol{\psi}$ subject to $\mathbf{r}^T\boldsymbol{\phi} = \mathbf{c}^T\boldsymbol{\psi} = 0$ and $\boldsymbol{\phi}^T D_r \boldsymbol{\phi} = \boldsymbol{\psi}^T D_c \boldsymbol{\psi} = 1$ reduces via $\mathbf{s} = D_r^{1/2}\boldsymbol{\phi}, \mathbf{t} = D_c^{1/2}\boldsymbol{\psi}$ to maximizing $\mathbf{s}^T Z_0 \mathbf{t}$ over unit vectors orthogonal to $\sqrt{\mathbf{r}}, \sqrt{\mathbf{c}}$.
  - **Rationale 5 ($Z$ vs. $Z_0$ and $90^\circ$ alignment):** $Z\sqrt{\mathbf{c}} = \sqrt{\mathbf{r}}$, $Z^T\sqrt{\mathbf{r}} = \sqrt{\mathbf{c}}$, $|\mathbf{u}^T Z \mathbf{v}| \le 1$ by Cauchy–Schwarz, so $Z = 1\cdot\sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T + Z_0$ is bi-orthogonal; geometrically $D_c^{-1/2}$ rotates the simplex normal $\mathbf{1} \mapsto \sqrt{\mathbf{c}}$ and centroid $\mathbf{c} \mapsto \sqrt{\mathbf{c}}$ to meet at $90^\circ$.
  - **Limits stated:** Disconnected/block-diagonal tables ($\sigma = 1$ multiplicity $> 1$); rare-category and non-Poisson noise amplification; truncated SVD reconstructions can have negative entries outside the simplex.

### Turn 2 — Terminology clarification
- User confirmed "pre- and post-multiplying" means multiplying on the left ($D_r^{-1/2}\widetilde{V}$) and right ($\widetilde{V}D_c^{-1/2}$).

### Turn 3 — Why CA requires mass weighting ($r_i$)
- **User asked:** *"Explain why CA has the requirement of 'Mass weighting' in your rational 1."*
- **Lead's 4 reasons + limit to check:**
  1. **Splitting/merging invariance (distributional equivalence):** Splitting a row of mass $r_i$ into identical sub-rows of mass $\alpha r_i, (1-\alpha)r_i$ preserves centroid and weighted error; equal weights ($1/m$) would double its influence.
  2. **Centroid & Pearson's $\chi^2$:** Only with weights $r_i$ does $\sum_i r_i \mathbf{p}_i = V_{\text{ss}}^T \mathbf{r} = \mathbf{c}$ and $\sum_i r_i \, d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c}) = \chi^2/N$.
  3. **Sampling noise in low-count rows:** Under multinomial independence with fixed row total $n_i = N r_i$ and true $\mathbf{c}$, $\mathbb{E}[d_{\chi^2}^2(\mathbf{p}_i, \mathbf{c})] = \frac{1}{n_i}\sum_j \frac{c_j(1-c_j)}{c_j} = \frac{n-1}{N r_i}$, blowing up as $1/r_i$; multiplying by $r_i$ cancels $1/r_i$ to give $(n-1)/N$ (or $(1-r_i)(n-1)/N$ when $\mathbf{c}$ is estimated from the table).
  4. **Row–column duality and $90^\circ$ alignment:** $D_r^{1/2}V_{\text{ss}} = D_r^{-1/2}\widetilde{V}$ simultaneously provides the column $\chi^2$ metric and pins the weighted centroid at $\sqrt{\mathbf{c}}$.
  - **Limit:** Count-based mass weighting gives high leverage to abundant nuisance rows (e.g., housekeeping genes), motivating Sinkhorn rescaling to alternative target marginals $(\mathbf{r}, \mathbf{c})$.

### Turn 4 — Dimensionality-reduction angle & user's proposed narrative
- **User asked:** *"Is it possible to explain CA from the angle of dimensionality reduction?"*
  - Lead framed CA as weighted PCA on row profiles using $\chi^2$ distance, claiming that full nontrivial row principal coordinates $F_{\text{full}} = \Phi_{2..n,\ast}^T\Sigma_{2..n,2..n}$ have ordinary Euclidean distances equal to exact $\chi^2$ distances (and truncated $F_q$ gives the optimal $q$-D Euclidean approximation), plus simultaneous dual column reduction.
- **User proposed narrative:** *"I would like to introduce CA in a short paragraph from the angle of dimentional reduction. I would like to first introduce chi-square distance, minimization criterion, SVD, and ending in CA perform SVD on standardized matrix. Is thie narrative reasonable?"*
  - Lead endorsed the arc with two additions: introduce profiles first (half a sentence) and include mass weights $r_i$ in the minimization criterion so the algebra actually lands on $Z_0 = D_r^{-1/2}(\widetilde{V} - \mathbf{r}\mathbf{c}^T)D_c^{-1/2}$.

### Turn 5 — User's core prose/justification sticking point
- **User asked:** *"I can understand the mass-weights come from the calculation of chi-square statistics. However, I always feel by directly saying it in the prose don't provide any justification. Is it because I understand it incorrectly? How to bridge these 2 together?"*
- **Lead proposed two bridges:**
  - **Bridge 1 (Dimensionality-reduction first):** Row normalization erases row totals, so CA weights each row's squared error by $r_i$ to prevent sparse, noisy rows from having the same leverage as abundant ones—and together with $1/c_j$, this minimizes the unexplained share of Pearson's $\chi^2/N$.
  - **Bridge 2 ($\chi^2$-statistic first):** Start from $\chi^2/N = \sum_{i,j}(\widetilde{V}_{ij} - r_i c_j)^2/(r_i c_j)$ and factor it into $\sum_i r_i \sum_j (p_{ij} - c_j)^2/c_j$, so mass weights $r_i$ and $\chi^2$ distance $1/c_j$ emerge together as one statistic.
- **Lead's revised draft paragraph (Bridge 1):**
  > Correspondence analysis (CA) performs linear dimensionality reduction on a nonnegative table $\widetilde{V}$ ($\sum_{ij}\widetilde{V}_{ij}=1$, positive marginals $\mathbf{r} = \widetilde{V}\mathbf{1}$ and $\mathbf{c} = \widetilde{V}^T\mathbf{1}$) by representing each row by its normalized profile $\mathbf{p}_i^T = (V_{\text{ss}})_{i,\ast}$, where $V_{\text{ss}} = D_r^{-1}\widetilde{V}$, on a simplex. Because abundant columns carry larger raw deviations than rare ones, CA replaces Euclidean distance with the $\chi^2$ distance $d_{\chi^2}(\mathbf{p}_i, \mathbf{p}_{i'}) = \|D_c^{-1/2}(\mathbf{p}_i - \mathbf{p}_{i'})\|_2$, scaling column $j$ by $1/\sqrt{c_j}$. However, normalizing rows to sum to $1$ erases how much total mass supported each profile; to prevent sparse, noisy rows from having the same leverage as abundant ones, CA fits the $q$-dimensional affine subspace through the average profile $\mathbf{c}$ that minimizes the mass-weighted squared $\chi^2$ error $\sum_{i=1}^m r_i \, d_{\chi^2}^2(\mathbf{p}_i, \widehat{\mathbf{p}}_i)$—which, for a count table, minimizes the unexplained part of Pearson's $\chi^2 / N$. Because ordinary singular value decomposition (SVD) solves the unweighted Frobenius least-squares problem (Eckart–Young–Mirsky), absorbing $D_r^{1/2}$ and $D_c^{-1/2}$ into the centered profiles rewrites this criterion as $\|Z_0 - \widehat{Z}_0\|_F^2$, where $Z_0 = D_r^{1/2}(V_{\text{ss}} - \mathbf{1}\mathbf{c}^T)D_c^{-1/2} = D_r^{-1/2}(\widetilde{V} - \mathbf{r}\mathbf{c}^T)D_c^{-1/2}$. CA therefore reduces to ordinary SVD on the standardized residual matrix $Z_0$ (or equivalently on $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ after removing its leading rank-1 baseline $\sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$), simultaneously yielding the optimal low-dimensional map of column profiles by row–column symmetry.

---

## 2. Questions for the Committee

1. **Mathematical and statistical audit of Turns 1–5:**
   - Are all equations, identities, statistical variance claims (including $(n-1)/(Nr_i)$, $(1-r_i)(n-1)/N$, and asymptotic Pearson residual variance $(1-r_i)(1-c_j)$), rank/subspace statements, and caveats strictly accurate? Flag any subtle error, missing assumption (e.g., $n < m$ vs general $m, n$, fixed vs random row totals, rank-1 removal under disconnected support), or overstatement.
2. **Critique of the narrative & the mass-weight justification:**
   - Why does mentioning mass weights in prose often feel abrupt or unjustified when introducing CA via dimensionality reduction?
   - Does the Lead's Bridge 1 (*"to prevent sparse, noisy rows from having the same leverage as abundant ones"*) work well for **this manuscript** (which analyzes general nonnegative matrices, including non-Poisson noise regimes like NB, Normal, and Multiplicative, and generalizes CA to prescribed Sinkhorn marginals), or does leaning on "sparse, noisy rows" create tension later (e.g., if a reader asks why uniform/homoskedastic/QVF marginals can outperform observed counts)? Would a different justification (e.g., preserving observation/count votes / distributional equivalence / matching the marginal centroid $\mathbf{c}$, or Bridge 2, or a hybrid) be cleaner and more coherent with the rest of the paper?
   - Evaluate the user's proposed sequence (`profiles → chi-square distance → minimization criterion → SVD → SVD on standardized matrix`) and suggest any improvements in order, phrasing, or transition to Generalized DualSimplex.
3. **Concrete recommendation:**
   - Provide your consensus advice on the narrative structure and **one crisp, publication-ready short paragraph** (4–6 sentences, plain English, canonical `README.md` notation, or a prose-light Introduction variant + concise equation version if you think the distinction matters).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
