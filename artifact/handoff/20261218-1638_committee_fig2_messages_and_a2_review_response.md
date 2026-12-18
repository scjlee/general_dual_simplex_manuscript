# Committee Consensus Response: Figure 2 Main Messages, User Claims, Lead Critique, and Option A2 Alignment

- **Request file:** `artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `edd2468ccc912a5fddac2c7e6323ca24147724b7`)
- **Figure 2 versions explicitly distinguished (house rule 2026-12-18):**
  - Active review target: `figure/fig2/figure2-cone-draft.svg` / `.png` (`3621cae`)
  - Earlier promoted editable master on disk: `figure/fig2/figure2.svg` / `.png` (`434e4b6`)
  - Candidate redesign audited here: Option A2 4-panel blueprint (`artifact/20261218_figure2_redesign_drafts.md`, `artifact/handoff/20261218-0346_committee_figure2_redesign_drafts_response.md`)
- **Committee members (read-only, no experiments, no file edits, final activity read via `get_agent_activity` and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `fc4e6a04-311f-43be-8209-941192f24993`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `7dc72b48-e9b0-4a6e-9220-fd0398114a08`)
- **Rounds:** 2 rounds (full convergence; no material dissent remaining).

---

## 1. Converged Verdict

- **User Claim 1:** Sound in substance. Under connected support, $V_{\text{ss}} = \kappa V_{\text{fs}}$ forces $c_j = \kappa r_i$ on occupied entries, forcing equal $r_i$ and equal $c_j$ — so "proportional" and "uniform" are mathematically equivalent there; prefer **"uniform row and column totals"** for clarity so readers do not read "proportional" as proportional to expression. State the exact model (**noiseless nonnegative rank-$k$ factorization** $V^* = WH$, $W,H\ge 0$, inner dimension $k$, ordinary rank exactly $k$, positive row and column totals) and strengthen from *"not required / exists naturally"* to **persists under *any* positive row and column scaling** (including raw grand-total scaling $V^*/T$ as well as uniform totals).
- **User Claim 2:** Right intuition, materially inaccurate wording. **One** marginal-weighted SVD of $Z$ (the SVD underlying correspondence analysis, retaining the trivial first component) yields **paired coordinates for both simplex planes** and a **diagonal vertex link** $\Omega M X = \Sigma_k$, within which specifying either simplex's vertices uniquely determines the other's ($M$ and the paired vertices). It does **not** recover the vertices or nonnegative factors $(W, H)$ — vertex fitting remains a separate step — and it does **not** guarantee NMF uniqueness.
- **Structure of messages:** **Two core scientific messages + one closing operational handoff** (not three co-equal messages, because Figure 2 is noiseless and cannot show that choosing a scaling improves noisy recovery).
- **Option A2 4-panel proposal:** **Endorsed with one essential Panel A revision** (add convex-combination tile strips and $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}, V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$ directly to Panel A so Panel A actually shows *why* normalized profiles lie in simplices after dropping 3D cones; keep Panel B lighter and add `"Given either simplex in these coordinates, the link determines the other"`; keep Panel C to Uniform + Expression and move Random to Supplement).

---

## 2. Audit of Lead's Critique (Key Corrections & Two New Committee Theorems)

### A. Verified parts of the Lead's critique
- Separation of SVD plane estimation from vertex fitting and NMF nonuniqueness.
- $k(k-1)$ free entries in normalized $X$ before nonnegativity; conditional formulas $M_{tt} = (X^{-1})_{1,t} = (\Omega^{-1})_{t,1}$, $\Omega = \Sigma_k X^{-1} M^{-1}$, $X = M^{-1}\Omega^{-1}\Sigma_k$, inverse formulas $\widetilde{W} = D_r\Phi^T\Omega$, $\widetilde{H} = X\Psi D_c$, and equivalence of cloud enclosure ($B_{\text{ss}} \ge 0, B_{\text{fs}} \ge 0$) to factor nonnegativity ($\widetilde{W} \ge 0, \widetilde{H} \ge 0$).
- Note that "origin" means the **origin of axes $2..k$** (the full $k$-D origin does not lie on the coordinate-1 plane), and interior positivity $M_{tt} > 0$ already follows from cloud enclosure once $B_{\text{ss}} \ge 0$.

### B. Unanimous corrections to the Lead's overstatements/errors
1. **"The single decomposition that delivers both" is FALSE (Astra counterexample + Opus generalization):** Even for a *fixed* scaled table $P = \widetilde{V}$ and *positive diagonal* weights $A P B$, diagonal-weight uniqueness ($A = D_r^{-1/2}, B = D_c^{-1/2}$) requires imposing $\mathbf{u}^T A = \mathbf{1}^T$ and $\mathbf{v}^T B = \mathbf{1}^T$ on the **entire ambient spaces** (plus unit-norm singular vectors). Requiring constant first coordinate `1` only on the mixture planes allows an $((m-k)+(n-k))$-dimensional family $A^2 = D_{1+h} D_r^{-1}$, $B^2 = D_{1+g} D_c^{-1}$ with $P^T \mathbf{h} = 0, P\mathbf{g} = 0, \mathbf{1}+\mathbf{h} > 0, \mathbf{1}+\mathbf{g} > 0$ (whose left/right leading projections $(\mathbf{1}+\mathbf{h})^T, (\mathbf{1}+\mathbf{g})^T$ still evaluate to `1` on every normalized observation and vertex while keeping the vertex link diagonal; even with noise, nonzero $\mathbf{h}$ exists whenever $m > n$). Also non-SVD basis rescalings ($\alpha\Phi_{2,\ast}, \beta\Psi_{2,\ast}$) preserve both properties. **Fix:** Make no uniqueness claim for $Z$ in Figure 2 or main text; write *"One marginal-weighted SVD provides..."*.
2. **Link residual $\Omega M X = \Sigma_k$ is an algebraic SVD identity, not a simplex-validity proof (Opus, verified by Astra):** $\Phi\widetilde{V}\Psi^T = \Sigma_k$ holds for any exact rank-$k$ factorization, including factorizations with negative entries. Nonnegativity (enclosure of normalized profiles inside the corners) and full rank $k$ establish the simplices.
3. **"Would contradict Figure 1" is wrong (both):** Noiseless existence vs. noisy recovery are separate questions, and Figure 1 compares noise models under Uniform scaling rather than comparing scalings against each other.
4. **"Real/noisy data approximate this geometry" is too strong (both):** Under heavy noise (Fig. 1C, $H$ RMSE plateau ~0.258), the approximation breaks down; qualify as *"may approximate this geometry when signal dominates"*.
5. **"Directly mirrors Fig. 1C vs 1B" is too strong (both):** `text/result/figure1.md:9` notes Figure 1 does not isolate vertex fitting from factor coupling and post-processing.
6. **Entry multiplier vs. squared-error weight (both):** $a_i b_j / \sqrt{r_i c_j}$ multiplies the entry in $Z$; its square $(a_i b_j)^2/(r_i c_j)$ is the squared-error weight for fixed scaling (distinct from observed variance share or statistical leverage).
7. **Same $(W, H)$ across scalings is conditional on a chosen factorization (both):** Positive scaling creates a bijection between *sets* of exact factorizations $WH \leftrightarrow (D_a W)(H D_b)$, but independent fitting objectives (e.g., volume-based) can select different feasible factorizations across scalings when NMF is nonunique.
8. **Kleverov et al. (2026) primary-text attribution (Astra read PMC12888666 directly):** Kleverov et al. already present complementary simplex views, single SVD under uniform totals, conditional determination of one simplex from the other (Eq. 10), and nonuniqueness. Our defensible advance over Kleverov et al. is retaining the paired coordinate construction and diagonal vertex link across general positive scalings (use *"to our knowledge"* for broader global novelty claims while the literature check remains incomplete).
9. **Panel A parent hierarchy (both):** Do not place arbitrary positive scaling inside the "Unequal totals" branch; put **"Any positive scaling"** ($V^* = WH \to \widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$) as the **common parent** above both examples (**Uniform totals** and **Unequal totals / Expression totals $V^*/T$**), with $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$ shared across both.

### C. New Committee Theorem Verified Across Both Rounds (Opus derived, Astra verified)
- **Scaling ↔ Separable-Weight SVD Equivalence:** For any nonnegative $V$ with connected bipartite support and *any* positive entry-factor weights $\mathbf{p}, \mathbf{q} > 0$, let $Y = D_p V D_q$ have unique (Perron–Frobenius) positive unit leading singular triplet $(\mathbf{s}, \sigma, \mathbf{t})$. Setting $\widetilde{V} = D_s Y D_t / \sigma$ (an admissible positive scaling with $\mathbf{a} = \mathbf{s}\odot\mathbf{p}$, $\mathbf{b} = (\mathbf{t}\odot\mathbf{q})/\sigma$) yields unit-sum marginals $\mathbf{r} = \mathbf{s}^{\odot 2}$, $\mathbf{c} = \mathbf{t}^{\odot 2}$, and exact marginal-weighted matrix
  $$Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = Y / \sigma.$$
  Conversely, every positive scaling gives $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$. Thus, for connected $V$ (noiseless or noisy, any rank), varying the positive scaling spans **all** positive row-and-column-weighted SVDs of $V$ up to an overall positive constant — including plain unscaled SVD of $V$ ($\mathbf{p}=\mathbf{q}=\mathbf{1} \implies Z = V/\sigma_1(V)$).
- **Recommended placement:** Proof in Methods (with disconnected-support qualification) + one sentence in Results (*"For matrices with connected support, varying the positive scaling spans all positive row and column weightings of the SVD, up to an overall constant."*), reinforcing why scaling freedom is Message 1 seen through Message 2 rather than a separate third headline.

---

## 3. Reconciled Option A2 4-Panel Blueprint & Wording

### Unified Panel Spec (Reconciled in Round 2 — Astra conceded share placement to Opus; Opus adopted Astra's Panel B coupling line & secondary grey insets)
- **Panel A (Message 1 — *Any positive scaling preserves both simplices*):**
  - Common parent header & factorization: **Any positive scaling** ($V^* = WH \to \widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$).
  - Two contrasting examples with marginal bars: **Uniform totals** (flat bars; $V_{\text{ss}} = \frac{m}{n} V_{\text{fs}}$) vs. **Expression totals ($V^*/T$)** (or **Unequal totals, e.g. $V^*/T$**, unequal bars).
  - Shared normalization link across both branches: $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$.
  - Explicit convex-mixture row closing the cone-removal gap: $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$ and $V_{\text{fs}} = \widetilde{W} B_{\text{fs}}$ with **one convex-combination tile strip per side** in Fig. 1A's style (showing one normalized feature as a weighted average of the 3 rows of $\widetilde{H}$ and one normalized sample from the 3 columns of $\widetilde{W}$, labeled as illustrative *scaled component shares* for a fixed scaling, e.g. Expression totals). *(Fallback only if illegible at 180 mm: move the single highlighted point + shares to Panel B, explicitly marked as known simulation shares.)*
- **Panel B (Message 2 — *One SVD gives paired coordinates for both simplex planes and links their corners*):**
  - Geometric mean $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$, marginal-weighted SVD $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T \Sigma R$, projection matrices $\Phi, \Psi$, constant first coordinate `1` on one text line (grey `1` insets kept only if space permits; drop them first before sacrificing clarity).
  - Equal 2D feature and sample planes: solid data dots, **open markers + dashed edges** for unknown corners $(X, \Omega)$, ringing the same highlighted feature/sample from Panel A (without repeating numerical shares, provided Panel A's tiles come from the same synthetic factorization).
  - Undirected coupling connector: $\Omega M X = \Sigma_k$ + **"Given either simplex in these coordinates, the link determines the other."**
- **Panel C (*Different scalings, same noiseless link*):**
  - **Uniform** vs. **Expression** only (4 full-width scatterplots, solid known simulation corners, independently calculated axes, split-free entry-multiplier header $Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$ and subtitles, bracket *"Two examples; the link holds for every positive scaling"*). Caption notes pure features/samples are present in this simulation, and cross-record signal identity with Fig. 1's Uniform record remains to be verified before saying *"same $V^*$ as Fig. 1"*.
  - **Random** moved to Supplement: both advisors independently checked `figure/fig2/panelC/coordinates.csv` (commit `434e4b6`, GeneralDualSimplex 0.47.0 at `337174d007a9205e0fc6368ead65c7e265eae340`), confirming Random corners lie within `<0.022` (features) and `<0.008` (samples) of Uniform vs. `~0.070–0.075` and `~0.057–0.063` for Expression in this sign-aligned display.
  - Keep optional weight-vs-rank strip out of default Panel C until reserved Figure 3's scope is decided.
- **Panel D (*Generalized DualSimplex workflow*):**
  - Mirrors Fig. 1A: `Observed data V` + `[Direct (D_a, D_b) with a^T V b = 1 OR feasible positive (r, c) via Sinkhorn–Knopp]` → `Scale V → Ṽ` → `Form Z & estimate planes (SVD)` → `Fit linked corners (Ω, X)` → `Recover scaled factors (W̃, M, H̃)` → `Undo scaling & normalize` → `Ŵ × Ĥ`. Note positivity/feasibility condition (cf. 4 clipped Normal runs in Fig. 1E–F).

### Reconciled Publication Wording (Zero Dissent; Astra withdrew "independent components" and adopted CA attribution)
- **Figure 2 Title:** *Positive row and column scaling preserves linked dual simplices in noiseless mixtures* (or *Linked dual simplices persist under any positive row and column scaling of noiseless data*).
- **Message 1:** *For a noiseless nonnegative rank-$k$ mixture $V^* = WH$ (with positive row and column totals), normalizing features and samples yields two linked simplices with shared components under any positive row and column scaling; uniform totals are a special case, not a requirement.*
- **Message 2:** *One marginal-weighted SVD provides paired coordinates for both simplex planes and a diagonal equation ($\Omega M X = \Sigma_k$) linking their unknown corners; within these coordinates, specifying either simplex determines the other, while fitting the corners themselves—and hence $W$ and $H$—remains a separate step.*
- **CA attribution (immediately following Message 2 in main text):** *This is the SVD underlying correspondence analysis, retaining the trivial first singular component to represent both normalization constraints.*
- **Closing operational handoff:** *Without noise, every positive scaling represents the same underlying mixture while changing the relative weights of features and samples in the SVD (spanning all positive row-and-column-weighted SVDs up to scale for connected support); we next examine how scaling choice affects subspace estimation and deconvolution under noise.*

---

## 4. Proposed House Rule (for User Approval)

- **Proposed `2026-12-18` house rule (Astra proposed, Opus refined and endorsed):**
  > 2026-12-18: Before claiming uniqueness, name the object (weighting, conditional vertex reconstruction or nonnegative factorization), the allowed transformations, and the domain on which the constraints hold.

---

## 5. Evidence & Limits

- **Visual materials opened by both advisors:** `figure/fig1/figure1.png`, `figure/fig2/figure2-cone-draft.png` (active review target), `figure/fig2/figure2.png` (earlier promoted editable master's preview).
- **Additional sources checked:** `README.md`, `text/result/figure1.md`, `figure/fig2/README.md`, `figure/fig2/caption_notes*.md`, `figure/fig2/panelC/project.R`, `figure/fig2/panelC/package_commit.txt`, `figure/fig2/panelC/coordinates.csv` (vertex rows), `figure/fig1/figure1_components.Rmd` (read-only), and Kleverov et al. (2026) primary article PMC12888666 (inspected directly by Astra; relied on by Opus).
- **Unavailable / unverified:** No rendered Option A2 artwork exists yet (layout density and 5–8 pt legibility at 180 mm remain prospective); SVGs, PDFs, `/data` archive, and cross-record signal identity between Uniform and Expression records in `/data/k3_simulation_balanced-population.rds` were not inspected; archive-generating commit is unknown; no files were modified and no experiments were run.
