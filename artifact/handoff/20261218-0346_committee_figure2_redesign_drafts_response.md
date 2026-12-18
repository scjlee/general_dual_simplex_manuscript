# Committee Consensus Response: Figure 2 Redesign Drafts (`artifact/20261218_figure2_redesign_drafts.md`)

- **Request file:** `artifact/handoff/20261218-0346_committee_figure2_redesign_drafts.md`
- **Proposal audited:** `artifact/20261218_figure2_redesign_drafts.md` (3 redesign drafts + shared §0 Fig. 1 → Fig. 2 bridge text)
- **Committee members (both read-only, no experiments, no saved numerical objects inspected, final activity read and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `9380af7f-01c2-4ff1-97c3-dfb10f011835`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` with user override `codex/gpt-6.3-astra`, agent `b7525ff9-dd47-45ed-b621-ce0d82fcb2bc`)
- **Rounds:** 2 rounds. Complete convergence on all mathematics, bridge text, Panels B–D, and rejection of Draft 2; Panel A cleanly narrowed to one modular visual choice for the user (where the two reviewers actually swapped first-place picks in Round 2, showing both options are strong and well-characterized).

---

## 1. Major Mathematical Corrections Caught Unanimously in Round 1

None of the three drafts as initially written was ready to draw because both committee members independently caught **seven mathematical/precision errors** across `artifact/20261218_figure2_redesign_drafts.md`:

1. **Ordinary SVD premise was false (M1 — affects §0 and Panel A of all 3 drafts):**
   - Since $D_r^{-1}$ and $D_c^{-1}$ are invertible and act on opposite sides, $\operatorname{row}(V_{\text{ss}}) = \operatorname{row}(\widetilde{V})$ and $\operatorname{col}(V_{\text{fs}}) = \operatorname{col}(\widetilde{V})$. Moreover, for compact ordinary SVD $\widetilde{V} = U_k \Sigma'_k Q_k^T$, setting $\Omega' = U_k^T \widetilde{W}$ and $X' = \widetilde{H} Q_k$ still yields a diagonal link $\Omega' M X' = \Sigma'_k$.
   - **Correction:** Remove every *"1 SVD breaks"* / *"restores both planes"* claim. What uniform totals specifically buy is **$Z = \sqrt{mn}\,\widetilde{V}$** (constant leading singular pair $\mathbf{1}$), so one SVD gives **both** (a) a $(k-1)$-D chart of each simplex plane on axes $2..k$ at constant first coordinate `1` AND (b) a diagonal vertex link simultaneously. Under unequal totals, rotating an ordinary SVD basis to align with constant first coordinate *generally* breaks diagonality; marginal-weighted SVD of $Z$ ($Z\sqrt{\mathbf{c}} = \sqrt{\mathbf{r}}$, $Z^T\sqrt{\mathbf{r}} = \sqrt{\mathbf{c}}$) provides **both** simultaneously (with Uniform as the exact special case $Z = \sqrt{mn}\,\widetilde{V}$). Make **no** claim that $Z$ is the *only* weighting with both properties.
2. **Expression row-multiplier convention bug (M2–M3):**
   - Under $D_a = I, D_b = I/T$, $a_i/\sqrt{r_i} = 1/\sqrt{r_i}$, **not** $1/\sqrt{T r_i}$ (which corresponds to $D_a = D_b = I/\sqrt{T}$). Because $(\mathbf{a},\mathbf{b}) \mapsto (t\mathbf{a}, \mathbf{b}/t)$ leaves $\widetilde{V}$ and $Z$ invariant, absolute row multipliers are non-identifiable.
   - **Correction:** Use split-free notation—general $Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$; **Expression** $Z_{ij} = V_{ij}/\sqrt{u_i v_j}$ with raw totals $\mathbf{u} = V\mathbf{1}$, $\mathbf{v} = V^T\mathbf{1}$ (avoiding $R$, which `README.md` uses for right singular vectors); **Uniform** $Z = \sqrt{mn}\,\widetilde{V}$ with relative row weight $a_i \propto 1/(V\mathbf{b})_i$. Drop unconditional *"steep vs. milder"* from the figure (Uniform uses column-weighted totals $(V\mathbf{b})_i$, Expression uses raw totals $u_i$; qualify in text as *"approximately, when column factors vary little"*).
3. **Draft 2 Panel A single-cone fatal flaw (M7 — Draft 2 unanimously rejected):**
   - Plain row normalization ($D_b = I, a_i = 1/(m u_i)$) also puts every row on $\mathbf{1}^T\mathbf{y} = 1/m$ without making $V_{\text{ss}} \propto V_{\text{fs}}$; a single feature cone cannot distinguish Sinkhorn-uniform from row normalization, while drawing 4 cones is too crowded. Furthermore, changing $D_b$ alters the row-cone generator rays themselves, and $1/m$ is a parallel-plane constant-total slice (not Euclidean radius; literal $1/m \approx 1/2153$ collapses to the origin).
4. **Disconnected-support proportionality caveat:** Under disconnected block support, unequal totals can preserve proportionality—always write *"generally no longer proportional"* and contrast **"Uniform totals"** against **"Unequal totals"** (since General includes Uniform).
5. **Leading singular pair & grey `1`s logic direction (M5):** $\sigma_1 = 1$ alone does not force $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$ (especially if $\sigma = 1$ is repeated). State: $Z\sqrt{\mathbf{c}} = \sqrt{\mathbf{r}}, Z^T\sqrt{\mathbf{r}} = \sqrt{\mathbf{c}}$ (leading pair by weighted Cauchy–Schwarz, explicitly chosen as first pair) $\implies \sigma_1 = 1$ and $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$. Grey `1`s in $X, \Omega$ additionally require $\widetilde{H}\mathbf{1}=\mathbf{1}$ and $\widetilde{W}^T\mathbf{1}=\mathbf{1}$.
6. **Direct scaling `/ T` clash (M4) & workflow normalization:** Remove extra `/ T` from Draft 1 Panel C; direct factors satisfy $\mathbf{a}^T V \mathbf{b} = 1$ directly (`README.md`). In Panel D, add **"Undo scaling and normalize"** (undoing $D_a, D_b$ leaves component scaling free until columns of $\widehat{H}$ or $\widehat{W}$ are normalized).
7. **Evidence & annotation fixes (M6, M8, M10):** Move `(reduces to √(mn) Ṽ)` beside $Z$ (not $\Omega M X = \Sigma_k$); keep $\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma_k$; do not attribute Fig. 1B excess error solely to corner fitting (*"one candidate source of"*); state $\sigma_4 = 0$ as a theoretical rank-3 property (or cite numerical zero from generator); verify replicate provenance before writing *"same $V^*$ as Fig. 1"* (use *"one noiseless mixture from the Figure 1 simulation study"* until checked).
8. **Bonus Fig. 1D ↔ 1E mathematical bridge (Astra, Round 2 — conditional on verifying Fig. 1E generator later):** Under uniform totals, letting $P_n = I_n - \frac{1}{n}\mathbf{1}_n\mathbf{1}_n^T$, we have $Z P_n = Z - \sqrt{\mathbf{r}}\,\sqrt{\mathbf{c}}^T$ and $\|Z P_n\|_F^2 = \sum_{\ell \ge 2} \sigma_\ell^2$. Thus Fig. 1E's post-scaling feature variance shares directly measure how nontrivial squared singular-value energy ($\sum_{\ell \ge 2}\sigma_\ell^2$) is distributed across features (matching matrices/centering/denominators to be verified when checking code later).

---

## 2. Converged 4-Panel Blueprint & How Round 2 Resolved Divergences

Both reviewers converged completely on **Panels B, C, and D** and **§0 bridge text**, and cleanly isolated **one modular visual toggle for Panel A** (interesting Round 2 double-crossover: Astra was persuaded by Opus's decluttered merged dual cones in A, while Opus was persuaded by Astra's flat-matrix Panel A + Panel B barycentric mixture highlight!):

### Panel A — Two Clean Modular Options for the User (Both Mathematically Sound)

- **Option A1 — Decluttered Merged Dual Cones** (*Astra R2 #1, Opus R1 #1*):
  - Feature cone (left) and Sample cone (right) merged with their unit-sum slices: 3–4 tracked dots per cone with unobstructed radial projection arrows onto the slice, faintly extended generator rays (no closed pyramid), faint remaining cloud on the slice, exaggerated radial depths noted, matching orientation into Panel B.
  - Center box holds **only** the noiseless factorization $V^* = WH \to \widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$ ($\sum_{ij}\widetilde{V}_{ij}=1$, totals $\mathbf{r}, \mathbf{c}$, diagonal $M$); the **Uniform ($Z = \sqrt{mn}\,\widetilde{V}$) vs. General ($Z$)** contrast moves cleanly into Panel B's center so Panel A stays uncluttered.
  - *Trade-off:* Visually shows why normalization turns nonnegative rays into simplices and preserves left–right symmetry; tighter 180 mm typography budget (fallback to A2 if crowded at 5–8 pt).
- **Option A2 — Flat Matrices + Marginal Bars (No Cones in Main Fig. 2)** (*Opus R2 #1, Astra R1 #1*):
  - Illustrative matrix tiles mirroring Fig. 1A ($V^* = WH \to \widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$) split into two branches, **both** feeding into $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$:
    - Left (**Uniform totals, Fig. 1**): flat marginal bars, $V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$, $Z = \sqrt{mn}\,\widetilde{V}$.
    - Right (**Unequal totals**): unequal marginal bars, $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$ (*generally no longer proportional*).
  - Paired with adding $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$, $V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$ and **one highlighted interior point per triangle** in Panel B showing its 3 **scaled component shares** (Opus's critical label condition: sample weights are columns of $B_{\text{fs}} = D_w H D_b D_c^{-1}$—component shares of the *scaled* sample total, **not** raw mixing proportions $H_{\cdot j}$ unless $\mathbf{w} \propto \mathbf{1}$!). 3D cones move to Supplement/Methods.
  - *Trade-off:* Strongest visual continuity with Fig. 1A, cleanest 180 mm readability (~150–165 mm tall), explains simplex membership algebraically via exact barycentric coordinates ($V_{\text{ss}}\Psi^T = B_{\text{ss}}X$, $\Phi V_{\text{fs}} = \Omega B_{\text{fs}}$).

### Panel B — One Marginal-Weighted SVD Gives Paired Simplex Coordinates (Converged)

- Central hierarchy:
  1. $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$
  2. $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T \Sigma R$ (with **Uniform (Fig. 1): $Z = \sqrt{mn}\,\widetilde{V}$** shown here if using Option A1, or in Panel A's left branch if using Option A2)
  3. Chosen leading singular pair $Z\sqrt{\mathbf{c}} = \sqrt{\mathbf{r}}$, $Z^T\sqrt{\mathbf{r}} = \sqrt{\mathbf{c}} \implies \sigma_1 = 1$, $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$
  4. $\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma_k$ connected by an undirected coupling connector (`couples unknown corners`) to $X$ and $\Omega$.
- Two equal 2D simplex-plane plots (`V_ss Ψᵀ` and `Φ V_fs`, axes 2 and 3), filled dots for data, **open markers + dashed edges** for unknown corners (`X` rows $\to \widehat{H}$, `Ω` columns $\to \widehat{W}$), grey `1`s in $X$ and $\Omega$ insets (`first coordinate = 1`), explicit `V_ss` / `V_fs` key. (If using Option A2, include the highlighted interior point + 3 scaled component shares, dropping the mini-bar before the insets if tight.)

### Panel C — Scaling Changes SVD Weights While Preserving the Noiseless Link (Converged)

- **Primary layout (unanimous default):** 4 full-width noiseless scatterplots (**Uniform | Expression**, feature & sample planes; **Random** moved to Supplement), with **solid markers + solid outline** for known simulated pure corners (visually distinct from Panel B's open/dashed unknown corners).
- **Split-free header & subtitles:**
  - Header: $Z_{ij} = a_i b_j V_{ij} / \sqrt{r_i c_j}$ (relative weights only).
  - Uniform: $Z = \sqrt{mn}\,\widetilde{V}$, relative row weight $a_i \propto 1/(V\mathbf{b})_i$.
  - Expression: $Z_{ij} = V_{ij}/\sqrt{u_i v_j}$ ($\mathbf{u} = V\mathbf{1}$, $\mathbf{v} = V^T\mathbf{1}$).
- **Conditional optional strip (both reviewers endorse IF reserved Fig. 3 does not cover effective SVD weights and readability holds):** A narrow full-width strip above the 4 plots showing **relative row multiplier $q_i^{\text{rel}}$** (log scale, geometric-mean normalized $q_i^{\text{rel}} = q_i / \exp(m^{-1}\sum_\ell \log q_\ell)$ with reference line at 1) vs. **raw expression rank (high to low, matching Fig. 1E)** for Uniform vs. Expression on the same noiseless $V^*$, with three safeguards (do not force Uniform monotonicity in raw rank; do not equate multiplier with observed variance/leverage; do not infer noisy recovery). Requires new generator + cross-provider review if adopted.

### Panel D — Generalized DualSimplex Workflow (Converged)

- Clean visual mirror of Fig. 1A (without cluttered repeated `Fig. 1B/C` box tags; explain plane/corner correspondence once in caption):
  - `Observed data V` + `[Direct (D_a, D_b) (sum 1) OR feasible (r, c) via Sinkhorn–Knopp]` → `Scale V → Ṽ` → `Form Z & SVD (estimate planes)` → `Fit linked corners (Ω, X)` → `Recover scaled factors (W̃, M, H̃)` → `Undo scaling & normalize` → `Estimates Ŵ (from Ω) × Ĥ (from X)`.

---

## 3. Converged §0 Bridge Text (Corrected for M1–M10)

- **`text/result/figure1.md` line 5 (opening):**
  > DualSimplex (Kleverov et al., 2026) scales an observed expression matrix $V$ to uniform row and column sums via Sinkhorn scaling. Under uniform totals, the row- and column-normalized matrices are proportional and marginal weighting multiplies the scaled matrix by a common constant, so a single singular value decomposition (SVD) provides coordinates for both simplex planes. DualSimplex then fits linked simplex vertices within those planes to recover component expression profiles $\widehat{W}$ and sample mixing proportions $\widehat{H}$ (Fig. 1A).
- **`text/result/figure1.md` line 11:** Replace *"separation between signal and remaining components"* with *"relative separation between the third and fourth singular values"*.
- **`text/result/figure1.md` line 17 (closing):**
  > In these rank-3 simulations, uniform scaling sharpened relative separation between the third and fourth singular values compared with unscaled data under multiplicative noise, and recovery remained accurate. Under clipped normal, Poisson, and NB noise, poorer recovery coincided with reduced relative separation, and at the SNR examined in Fig. 1E–F, noise in low-expression features accounted for most post-scaling variance. These observations point to uniform totals as a candidate lever; however, because uniform totals are what make the row- and column-normalized matrices proportional in DualSimplex's derivation, we first asked whether paired simplex coordinates and the algebraic link between their vertices persist under arbitrary positive row and column scalings (Fig. 2).
- **`text/result/figure2.md` heading & opening:**
  > **Positive row and column scaling preserves linked dual simplices in noiseless data**
  >
  > We first considered a noiseless rank-$k$ signal $V^* = WH$ with nonnegative factors and positive row and column totals. Under uniform totals ($r_i = 1/m$, $c_j = 1/n$), $V_{\text{ss}} = m\widetilde{V}$ and $V_{\text{fs}} = n\widetilde{V}$ are proportional, and the all-ones vectors form the leading singular pair of $\widetilde{V}$, placing both simplex planes directly on the remaining singular axes. With unequal totals, proportionality is generally lost; although an ordinary SVD of $\widetilde{V}$ still spans both rank-$k$ linear subspaces, its axes no longer place normalized profiles at a constant first coordinate while preserving a diagonal vertex link. We therefore asked whether a single marginal-weighted decomposition recovers both simplex planes at constant first coordinate $1$ while preserving a diagonal coupling between their unknown corners for any positive diagonal scaling (Fig. 2).
- **`text/result/figure2.md` mid-section & closing:**
  - Define simplex plane as points of the rank-$k$ subspace whose entries sum to $1$ (first coordinate $1$ in $\Psi/\Phi$ coordinates); explain $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$ and $V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$; link Fig. 1C (oracle subspace projection) vs. Fig. 1B (end-to-end recovery, with corner fitting one candidate source of extra error) and Fig. 1D ($\sigma_{k+1}=0$ noiseless vs. noise raising $\sigma_4/\sigma_3$).
  - Closing: Every positive scaling (given directly as $(D_a, D_b)$ or via feasible $(\mathbf{r}, \mathbf{c})$) satisfies $\Omega M X = \Sigma_k$ exactly without noise (with scaling-specific $\Omega, M, X, \Sigma_k$), while setting relative entry weights $Z_{ij} = a_i b_j V_{ij}/\sqrt{r_i c_j}$ in the SVD—specifically $Z_{ij} = V_{ij}/\sqrt{u_i v_j}$ under Expression totals and $Z = \sqrt{mn}\,\widetilde{V}$ with $a_i \propto 1/(V\mathbf{b})_i$ under Uniform totals—motivating evaluation of how scaling choice affects subspace estimation and deconvolution under noise.

---

## 4. Two Decisions Needed From the User

1. **Panel A style:** **Option A1** (decluttered merged dual cones in A, with Uniform-vs-General moved to B's center) or **Option A2** (flat matrices + marginal bars in A + highlighted barycentric scaled-share point in B, moving cones to Supplement/Methods)?
2. **Panel C weight-vs-rank strip:** Include the narrow geometric-mean-normalized relative row multiplier strip above the 4 scatterplots (matching Fig. 1E's x-axis), or keep Panel C header-only (especially if reserved Fig. 3 covers effective SVD weights)?
