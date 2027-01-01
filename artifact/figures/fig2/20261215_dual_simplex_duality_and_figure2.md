# Dual-Simplex Duality Under General Marginals & Figure 2 Status (2026-12-15)

Lead: Antigravity (Gemini 4 Neon). Restart point capturing (1) the committee-verified mathematical and geometric explanation connecting Kleverov et al. (2026) to generalized DualSimplex, (2) talking points for the supervisor's geometric objections (including the "what is a simplex?" disagreement), and (3) the current Figure 2 promotion and committee comparison draft.

- **Committee audit (converged across 2 rounds, read-only, both archived):**
  - Claude Opus 5.5 (`high`, profile `Advisor - Claude`)
  - Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`)
- **Figure 2 implementation:** Antigravity Gemini 4 Hydrogen (`high`, `Implementer` profile with user thinking override; handoff `artifact/handoff/20261215-0208_hydrogen_figure2_promote_and_draft.md`). Independent pre-commit review by `Advisor - Codex` (`codex/gpt-6.2-sol`, `high`; `artifact/handoff/20261215-0240_codex_figure2_promotion_and_draft_review_response.md`).
- **Canonical notation:** `README.md` (post-2026-12-10 standardization: $(\mathbf{a}, \mathbf{b})$ scaling factors, $(\mathbf{r}, \mathbf{c})$ row/column marginals).

---

## 1. Core question and what Kleverov et al. (2026) actually say

**Question:** In Kleverov et al. (2026), uniform Sinkhorn scaling makes the row-normalized matrix ($V_{\text{ss}}$) and column-normalized matrix ($V_{\text{fs}}$) differ only by a scalar constant ($V_{\text{ss}} = \frac{m}{n} V_{\text{fs}}$). Under general feasible marginals $(\mathbf{r}, \mathbf{c})$, the two normalized matrices convert via two diagonal matrices ($V_{\text{ss}} = D_r^{-1} V_{\text{fs}} D_c$). Does the "dual simplex" structure genuinely survive, and how do we connect both frameworks for a geometrically intuitive audience?

**Primary-text check of Kleverov et al. (2026) (PMC12888666 / *Genome Biology* 27:25, verified independently by both committee members):**

- In *The Dual Simplex approach advantages*, Kleverov et al. write:
  > "...the input data inherently encodes two simplex structures: (1) a simplex of features revealed by row normalization (i.e., in the sample space) and (2) a simplex of samples revealed by column normalization (i.e., in the feature space). Conceptually, this duality reflects the equivalence of features and samples in the linear unmixing problem."
- Their **Dual Simplex Theorem** (p. 9) separately invokes proportional Sinkhorn-transformed matrices ($V_{\text{ss}}^\infty = m\widetilde{V}$, $V_{\text{fs}}^\infty = n\widetilde{V}$, $V_{\text{ss}}^\infty = \frac{m}{n} V_{\text{fs}}^\infty$; Eq. 8 link $\Omega D X$ with $M = D/m$) specifically so **one ordinary SVD** yields both projection subspaces.
- **Conclusion on naming and framing:** Keep the name **generalized DualSimplex** and define "dual" explicitly as two complementary simplex representations of the same mixture with coupled vertices. Cite Kleverov et al. for the dual-simplex concept and uniform special case, and present $Z$ and $\Omega M X = \Sigma_k$ for general feasible $(\mathbf{r}, \mathbf{c})$ as our extension of their theorem. (Note: Abdolali et al. 2024 use "dual simplex" for the polar polytope of a single translated simplex, so define the term at first use.)

---

## 2. Committee-verified mathematics and geometric explanation

Under the noiseless full-rank-$k$ model ($V = WH$, $\operatorname{rank}(V) = k$, positive scaling $\widetilde{V} = D_a V D_b = \widetilde{W} M \widetilde{H}$ with $\sum_{ij} \widetilde{V}_{ij} = 1$, positive marginals $\mathbf{r} = \widetilde{V}\mathbf{1}$ and $\mathbf{c} = \widetilde{V}^T\mathbf{1}$, $\boldsymbol{\mu} = \operatorname{diag}(M)$):

### Pillar A — Why two coupled simplices survive any positive scaling

- Row normalization gives $V_{\text{ss}} = D_r^{-1}\widetilde{V} = B_{\text{ss}}\widetilde{H}$ with $(B_{\text{ss}})_{it} = M_{tt}\widetilde{W}_{it}/r_i$; column normalization gives $V_{\text{fs}} = \widetilde{V}D_c^{-1} = \widetilde{W}B_{\text{fs}}$ with $(B_{\text{fs}})_{tj} = M_{tt}\widetilde{H}_{tj}/c_j$.
- Positive scaling moves and reshapes both $(k-1)$-simplices (so do not say points remain "inside the same simplex"), but preserves faces and zero shares: sample $j$'s scaled mixture weights are $w_t H_{tj} / \sum_s w_s H_{sj}$ (distinct from raw cell proportions $H_{tj}$), and feature $i$'s weights are $W_{it} h_t / \sum_s W_{is} h_s$. Note that $b_j$ cancels in $(V_{\text{fs}})_{\ast,j} = D_a V_{\ast,j} / (\mathbf{1}^T D_a V_{\ast,j})$ only when $\mathbf{a}$ is held fixed (changing target $\mathbf{c}$ in Sinkhorn generally changes $\mathbf{a}$ as well).
- **Shared relative centroid:** Because $\mathbf{r} = \widetilde{W}\boldsymbol{\mu}$ and $\mathbf{c}^T = \boldsymbol{\mu}^T\widetilde{H}$, the weighted cloud averages $V_{\text{fs}}\mathbf{c} = \mathbf{r}$ and $\mathbf{r}^T V_{\text{ss}} = \mathbf{c}^T$ occupy the **same relative mixture position $\boldsymbol{\mu}$** inside their respective $k$-corner triangles (hitting each triangle's geometric center only when all $M_{tt}$ are equal; uniform marginals center the clouds at the center of the *ambient* $(m-1)$- or $(n-1)$-simplex, not the $k$-corner triangle).
- **Strict corner-to-opposite-edge duality (generalizing Kleverov's "mutual inverses"):** From $\Omega M X = \Sigma_{1..k,1..k}$ (invertible $k \times k$), $X \Sigma_k^{-1} \Omega = M^{-1}$. Since $\sigma_1 = 1$, $x_{t,1} = 1$, and $\omega_{1,s} = 1$, every distinct pair $s \neq t$ satisfies

  $$\sum_{a=2}^k \frac{x_{t,a}\,\omega_{a,s}}{\sigma_a} = -1.$$

  Thus, given the singular values and fixed coordinates, **corner $t$ of the feature triangle fixes the supporting line/hyperplane of the face opposite corner $t$ in the sample triangle (and vice versa)** for every feasible $(\mathbf{r}, \mathbf{c})$. Related polar-cone duality appears in Rajkó (2006) (`artifact/20261208_dual_simplex_trifactorization_literature.md:30`); cite Rajkó if putting this formula in Methods.

### Pillar B — How the two normalized views convert (Bayes' rule)

- $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$, i.e., entrywise $(V_{\text{ss}})_{ij} = (c_j / r_i)(V_{\text{fs}})_{ij}$ (prefer this product form over a ratio, which is undefined at zero entries).
- Treating $\widetilde{V}_{ij} = P(i, j)$ as a joint table of *scaled* expression, this identity is Bayes' rule $P(i) P(j \mid i) = P(i, j) = P(j) P(i \mid j)$.
- **Scope:** Bayes' rule holds for *any* nonnegative unit-sum table with positive marginals (any rank, noisy or noiseless). It explains how to convert between the two views — not why $k$-corner simplices exist (that comes from $\widetilde{V} = \widetilde{W} M \widetilde{H}$). Under uniform marginals ($r_i = 1/m, c_j = 1/n$), $c_j / r_i$ collapses to the scalar $m/n$.

### Pillar C — How one SVD finds both simplex planes via $Z$

- **Entrywise geometric mean:**

  $$Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}\,(V_{\text{fs}})_{ij}} = \frac{\widetilde{V}_{ij}}{\sqrt{r_i c_j}}, \qquad Z = D_r^{+1/2} V_{\text{ss}} D_c^{-1/2} = D_r^{-1/2} \widetilde{V} D_c^{-1/2} = D_r^{-1/2} V_{\text{fs}} D_c^{+1/2}.$$

  Valid even with zero entries and noise (whenever marginals are positive). Under uniform marginals, $V_{\text{ss}}$ and $V_{\text{fs}}$ are proportional, so their geometric mean $Z = \sqrt{mn}\,\widetilde{V} = \sqrt{n/m}\,V_{\text{ss}} = \sqrt{m/n}\,V_{\text{fs}}$ is proportional to both.
- **Why the $-1/2$ axis stretch is geometrically forced (90° right-angle proof):** Dividing sample axis $j$ by $d_j > 0$ moves the cloud's weighted center $\mathbf{c}$ to $c_j / d_j$ and tilts the normal $\mathbf{1}$ of the **full $(n-1)$-dimensional normalization hyperplane** to $d_j$. The line from the origin to the weighted center meets that hyperplane at a right angle if and only if $c_j / d_j \propto d_j$, i.e., $d_j \propto \sqrt{c_j}$ (unique up to overall scale). The smaller $(k-1)$-dimensional mixture plane sits inside this hyperplane due to $\operatorname{rank}(V) = k$.
- **Why the $+1/2$ point weight appears:** Multiplying feature row $i$ by $\sqrt{r_i}$ (or sample column $j$ by $\sqrt{c_j}$) gives each point weight $r_i$ (or $c_j$) in squared error; for any shared fitted $\widehat{Z}$ with fixed marginals $(\mathbf{r}, \mathbf{c})$,

  $$\|Z - \widehat{Z}\|_F^2 = \sum_{i,j} \frac{r_i}{c_j}\bigl((V_{\text{ss}})_{ij} - (\widehat{V}_{\text{ss}})_{ij}\bigr)^2 = \sum_{i,j} \frac{c_j}{r_i}\bigl((V_{\text{fs}})_{ij} - (\widehat{V}_{\text{fs}})_{ij}\bigr)^2.$$

  The $+1/2$ weights slide points radially off the simplex plane during SVD fitting and are omitted when projecting ($V_{\text{ss}}\Psi^T = (V_{\text{ss}} D_c^{-1/2}) R_{1..k,\ast}^T$, $\Phi V_{\text{fs}} = S_{1..k,\ast}(D_r^{-1/2} V_{\text{fs}})$), so every projected point has first coordinate $1$.
- **Important precision caveats:** Without noise, ordinary SVD of $V_{\text{ss}}$ or $V_{\text{fs}}$ alone still finds its own linear span; what breaks without proportionality is **one shared SVD** with prescribed first directions. Furthermore, SVD of $Z$ recovers the **planes** (subspaces), not the unknown corners $\Omega, X$.

### Exact assumptions summary

| Property | Required assumptions |
|---|---|
| Bayes identity, centroids, $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$, $\sigma_1 = 1$, Frobenius identity (fixed $\mathbf{r}, \mathbf{c}$) | Nonnegative table, positive marginals, unit total (holds even under noise and full rank) |
| Nondegenerate $(k-1)$-simplices, exact planes, $\Omega M X = \Sigma_k$, corner-to-opposite-edge polarity | Noiseless nonnegative factorization $V = WH$ with ordinary rank exactly $k$, positive diagonal scaling |
| Unique leading singular pair $(\sqrt{\mathbf{r}}, 1, \sqrt{\mathbf{c}})$ up to sign; unique $(D_a, D_b)$ up to reciprocal scalar | Connected bipartite support of $V$ |
| Observed points sitting directly on the corners | Observed pure features/samples (not required by the model) |

---

## 3. Talking points for the supervisor

### A. Ready-to-use 3-step verbal explanation (zero heavy jargon)

1. **Shared components & corner-to-edge link:** Three cell types give two triangles — one for how samples mix cell-type expression profiles, and one for how genes combine cell-type patterns across samples. Changing row and column weights can move and reshape both triangles, yet they stay rigidly coupled: knowing one corner of one triangle fixes the line of the opposite edge of the other triangle (once the axis scales are known). Kleverov et al. themselves state that this duality comes from the data, not from equal totals.
2. **Unequal totals link the two views:** Equal totals give Kleverov an extra convenience — the row- and column-normalized tables become scalar multiples of each other ($V_{\text{ss}} = \frac{m}{n} V_{\text{fs}}$). With unequal totals, known row and column totals convert one view directly into the other: $(V_{\text{ss}})_{ij} = (c_j / r_i)(V_{\text{fs}})_{ij}$ (Bayes' rule on the scaled table).
3. **One SVD via the geometric mean and right-angle stretch:** Taking the entrywise geometric mean $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$ combines both views into one shared table for a single SVD. Geometrically, dividing each axis by the square root of its total is the unique stretch that makes the line from the origin to the cloud's weighted center meet the sum-to-1 plane at a right angle again (just as equal totals do automatically), while weighting each point by its total lets one SVD fit both planes simultaneously.

### B. Resolving the "what is a simplex?" disagreement (data points vs. vertices)

- **Separate two objects explicitly:**
  - **Latent simplex:** the filled triangle spanned by all nonnegative unit-sum mixtures of the $k$ pure component corners.
  - **Observed data cloud:** the normalized dots sitting inside that triangle. (Counterexample: if 50 tissue samples all have 10–80% mixtures with no pure samples, the convex hull of the data dots need not coincide with the latent triangle — it may be a smaller polygon or smaller interior triangle — yet the 3 pure profiles still define the true latent simplex that deconvolution seeks around the cloud.)
- **Validate the supervisor's real geometric point (one-matrix simultaneity):**
  - Under **uniform scaling** (Kleverov), **one single matrix** ($V_{\text{ss}}^\infty = m\widetilde{V}$) simultaneously has every row summing to $1$ and every column summing to $m/n$, so *both* data clouds sit flat on triangles inside that one matrix at once.
  - Under **general $(\mathbf{r}, \mathbf{c})$**, the prescribed scaled table **generally lacks simultaneous constant row and column sums** (in $\widetilde{V}$ rows have sums $r_i$ and columns have sums $c_j$; in $Z$, $\sqrt{r_i}$ and $\sqrt{c_j}$ are projections onto the leading singular directions $\sqrt{\mathbf{c}}$ and $\sqrt{\mathbf{r}}$, not ordinary row/column sums).
- **Bridge ("cone in one matrix vs. two flat slices"):** In our single scaled matrix $\widetilde{V}$, both clouds sit simultaneously inside two **$k$-ray cones (3D pyramids for $k = 3$)** spanned by the pure component rays (rows of $\widetilde{H}$ and columns of $\widetilde{W}$). Normalizing rows ($V_{\text{ss}} = D_r^{-1}\widetilde{V}$) or columns ($V_{\text{fs}} = \widetilde{V} D_c^{-1}$) slides each point outward along its fixed ray onto its flat $(k-1)$-dimensional simplex plane without leaving the cone. In $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$, the diagonal axis stretches yield diagonally transformed cones (distinct from the cones of $\widetilde{V}$), and **one SVD of $Z$** supplies paired $(k-1)$-dimensional coordinates for the two already-flat simplex planes at once (each plane has its own basis coupled through $\Sigma_k$); expressing the normalized clouds in those coordinates ($V_{\text{ss}}\Psi^T$, $\Phi V_{\text{fs}}$) places both clouds on two rigidly linked triangles ($\Omega M X = \Sigma_k$), within which corner estimation remains a separate inference problem.

---

## 4. Figure 2 status and open items

- **Pre-promotion backup (untracked):** `out/figure2-pre-promotion-20261215/` (`figure2.{svg,png,pdf}`, `make_fig2.py`, `caption_notes.md`, `panelC/`).
- **Promoted main Figure 2:** `figure/fig2/figure2.{svg,png,pdf}`, `figure/fig2/panelC/`, `figure/fig2/make_fig2.py`, `figure/fig2/caption_notes.md` — preserves the user's Inkscape hand edit from commit `7fb56d6` (split Panel 2A box title) and reviewed seed-1000 Panel C.
- **Earlier committee comparison draft (SUPERSEDED — DO NOT PROMOTE):** `figure/fig2/figure2-proposed.{svg,png,pdf}`, `figure/fig2/caption_notes_proposed.md`, `figure/fig2/update_proposed_draft.py`:
  - **Mathematical defect caught by follow-up committee (2026-12-15, `artifact/handoff/20261215-0343_committee_figure2_cone_draft_response.md`):** Although its hand-picked Panel 2B pair (`M = diag(0.40, 0.35, 0.25)`, `Σ_3 = diag(1, 0.76, 0.40)`, `X = [[1, 1.15, 0.25], [1, -0.50, -0.70], [1, -1.14, 0.58]]`, `Ω = Σ_3 X⁻¹ M⁻¹`) satisfies `Ω M X = Σ_3` algebraically, under the canonical nonnegative model $Z = D_r^{-1/2}\widetilde{W}M\widetilde{H}D_c^{-1/2}$ setting $A = \widetilde{H}D_c^{-1/2}$ gives $\operatorname{row}(A) = \operatorname{row}(Z)$ and hence $X X^T = \widetilde{H} D_c^{-1} \widetilde{H}^T \ge 0$ entrywise (and $\Omega^T\Omega = \widetilde{W}^T D_r^{-1} \widetilde{W} \ge 0$). In `figure2-proposed.png`, $x_1 x_3^T = 1 - 1.311 + 0.145 = -0.166 < 0$, so that pair **cannot arise from any nonnegative factorization $V = WH$**. For a $k = 3$ vertex pair $(X, \Omega)$ satisfying $\Omega M X = \Sigma_3$ with positive $M, \Sigma_3$ and leading 1s, entrywise $X X^T \ge 0$ and $\Omega^T\Omega \ge 0$ are also sufficient (every $3 \times 3$ doubly nonnegative matrix is completely positive; Maxfield & Minc 1962, *Proc. Edinb. Math. Soc.* 13:125–129); for specified plotted clouds, the points must additionally lie inside their respective triangles with weighted mean $0$ and covariance $\operatorname{diag}(\sigma_2^2, \sigma_3^2)$. Do not promote `figure2-proposed.png` as-is.
- **New 5-panel cone-to-simplex comparison draft (reviewed `2026-12-15`, `artifact/handoff/20261215-0410_codex_figure2_cone_draft_review_response.md`; art refinements applied `2026-12-15`):** `figure/fig2/figure2-cone-draft.{svg,png,pdf}` (`180 × 206 mm`), `figure/fig2/make_fig2_cone_draft.py`, `figure/fig2/cone_draft_data.json`, `figure/fig2/caption_notes_cone_draft.md` — implements the 5-panel A–E layout (flat-filled translucent orange/blue pyramids in A inside nonnegative orthant coordinate arrows with black component arrows, black dashed unit-sum triangles, and dots strictly below `sum = 1` → floating tilted simplex planes above origin `0` with matching orthant arrows and `D_r V_ss = Ṽ = V_fs D_c` in B → one SVD of `Z` and coupled 2D sheets in C with gray coordinate axes beneath the triangles and no highlight → verified seed-1000 Sinkhorn examples in D → workflow in E). Panels A–C are driven by one explicit synthetic nonnegative rank-3 factorization (`seed = 20261215`, `m = 360`, `n = 240`, `M = diag(0.472462, 0.165839, 0.361699)`, `Σ_3 = diag(1, 0.387635, 0.289914)`, `max |Z − S_3ᵀ Σ_3 R_3| ≤ 1.39e-17`, `max |Ω M X − Σ_3| ≤ 8.89e-16`, `min(X Xᵀ) = 0.580841 ≥ 0`, `min(Ωᵀ Ω) = 0.611439 ≥ 0`, shared isotropic scale `11.770 mm/unit`). Leaves promoted `figure/fig2/figure2.{svg,png,pdf}` untouched.

### Open decisions for next session

1. Compare promoted `figure/fig2/figure2.png` against the new 5-panel comparison draft `figure/fig2/figure2-cone-draft.png` and decide whether to promote the 5-panel draft to main Figure 2 (and remove or archive the superseded `figure2-proposed.*` files).
2. Decide whether to add the corner-to-opposite-edge formula ($\sum_{a=2}^k x_{t,a}\omega_{a,s}/\sigma_a = -1$, citing Rajkó 2006) and a dedicated polarity illustration to Methods or a supplementary figure.
3. Append a concise entry to `artifact/decisions.md` once the final Figure 2 version is settled.
