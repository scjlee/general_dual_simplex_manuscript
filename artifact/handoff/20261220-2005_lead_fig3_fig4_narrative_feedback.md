# Lead Critical Feedback: Restoring Figure 4 as Figure 3, CA/Education Figure 4, TCGA Figure 5, and the Bridge from Figure 2

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`, with working-tree `text/result/figure2.md` and `figure/fig2/figure2.png`)
- **Read-only package reference:** `../general_dual_simplex` (version 0.49.0, HEAD `69f2b577787720e0595f7cd17d2318c22e84a67e`)
- **Visual materials opened directly:** `figure/fig4/figure4.png` (active Figure 4 review target; master `figure/fig4/figure4.svg`), `figure/fig2/figure2.png` (active Figure 2 review target; master `figure/fig2/figure2.svg`), `figure/fig1/figure1.png`, `figure/fig2S/figure2S.png`, and pre-extracted PDF pages `out/fig3-4/page-1.png` and `out/fig3-4/page-2.png` from uploaded `fig3-4.pdf`.
- **Saved figure inputs checked:** `figure/fig4/panel{A,B,C,D}/input_data.rds` (extracted under `GeneralDualSimplex` 0.47.0 build `337174d007a9205e0fc6368ead65c7e265eae340` from archive `/data/k3_simulation_balanced-population.rds`, SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772`; generating commit unknown) and `figure/fig2S/panel{C,D}/input_data.rds` (matching archive plus `/data/k3_simulation_balanced-population_homo_QVF.rds`, SHA-256 `8837d476cd8cc084dfb9ef57f18e721e42fbd4b551839c16ce142ebb3a856725`).

---

## Executive Verdict

1. **Restoring `figure/fig4/figure4.png` as Figure 3 is the right structural call.** `text/result/figure2.md` ends directly with *"We can then compare recovery of component expression profiles and sample mixing proportions across scaling choices under noise."* Putting the simulation rescue right at Figure 3 fulfills that promise immediately and resolves Figure 1's problem before introducing broader connections.
2. **However, the stale Figure 3 text contains two direct factual contradictions with the plotted data (on multiplicative noise and clipped-normal spectra), misses the strongest empirical signature in Panel B, and leaves Landa looking visually redundant with Expression.**
3. **The stale CA text has a sign typo (`D_c^{1/2}` instead of `D_c^{-1/2}`), omits the `T = 1` requirement (`\tilde{V} = V/N`), and skips the rank-1 independence step linking centered inertia to rank-`k` approximation of `Z`.**
4. **The full 5-figure arc (`1: Uniform failure → 2: General dual-simplex geometry → 3: Simulation rescue → 4: CA + education contingency data + Poisson link → 5: Real TCGA data`) is workable, but carries three serious narrative risks that need deliberate design choices now:**
   - **Risk A (Figure 3 scientific completeness):** Without integrating the unscaled/Homoskedastic and adaptive QVF baselines (currently in `figure/fig2S/`), Figure 3 shows that Expression/Landa beat Uniform (while losing to Uniform under Mul), not that Expression improves over unscaled SVD on count noise.
   - **Risk B (Figure 4 audience whiplash & CA attribution delay):** Inserting a classical education contingency table between simulated gene expression (Fig. 3) and real TCGA RNA-seq (Fig. 5) risks feeling like a textbook detour unless Figure 4 is explicitly framed as explaining *why* Expression scaling matched Poisson bi-whitening in Fig. 3 and demonstrating GDS's simplex recovery + scaling sensitivity on an interpretable real count table. Also weigh whether **Order B (`Fig 4 = TCGA, Fig 5 = CA + education`)** serves computational biology journals better.
   - **Risk C (Figure 4 → Figure 5 data-model tension):** Figure 4 relies on raw count tables (`T = 1`, Poisson/χ² variance intuition), whereas `text/result/figure2.md:77` assumes depth-corrected data with sum-to-one `H` columns, and real TCGA bulk RNA-seq is overdispersed (NB/biological variation) with library-size/normalization choices.

---

## 1. Critical Audit of Stale Figure 3 Text vs. `figure/fig4/figure4.png`

### 1.1 Direct Factual / Empirical Errors (Must Fix)

1. **Multiplicative noise error claim is backwards (stale PDF p. 2, para 2):**
   - *Stale text:* *"As expected, scaling to both expression and Landa marginals significantly reduces the projection errors even under the multiplicative noise. Deconvolution errors also reduce significantly under both expression- and Landa-marginal scaling (figure 3E)."*
   - *Verified data (`figure/fig4/panelD/input_data.rds`, 20 seeds × 5 perturbed SNRs = 100 runs):* Under multiplicative (`Mul`/`Gamma`) noise, **Uniform beats Expression and Landa in 100/100 runs for `H` projection RMSE and 100/100 runs for `H` deconvolution RMSE.** At SNR 1, median `H` projection RMSE is `6.49e-3` (Uniform) vs `1.27e-2` (Expression and Landa, ~2.0× higher); median `H` deconvolution RMSE is `8.70e-3` (Uniform) vs `1.74e-2` (Expression and Landa, ~2.0× higher). For `W` deconvolution RMSE under Mul, Uniform beats Expression in 74/100 runs (SNR 1 median `1.49e-5` vs `1.79e-5`). Even in Panel C right, Uniform has nearly half the median `\sigma_4/\sigma_3` of Expression/Landa across all Mul SNRs (`0.072` vs `0.131` at SNR 1).
   - *Root cause in the figure:* Linear y-axes in Panels D–E are dominated by Uniform's ~0.48 failure on Normal/Poisson/NB, squashing the 2× Mul reversal near zero. Switching D–E to log y-axes (or adding a zoomed Mul inset) would make this reversal visible instead of hiding it.
   - *Why fixing this strengthens the paper:* The reversal proves **no single fixed scaling is universally optimal**—Uniform matches quadratic variance (`Var ∝ \mu^2`), whereas Expression/Landa match linear count variance (`Var ∝ \mu`) and prevent low-expression blow-up under Normal/Poisson/NB.

2. **Clipped normal spectral gap & Mul ratio claims contradict Panel C (stale PDF p. 1–2):**
   - *Stale text:* *"Consequently, Z under both expression-marginal and Landa-marginal scaling has a clear gap between its \sigma_3 and \sigma_4, except under clipped normal noise (figure 3C). Nonetheless, the smaller \sigma_4/\sigma_3 ratio still indicates improvement from uniform-marginal scaling, which only stands out under strong multiplicative noise."*
   - *Three concrete mismatches:*
     1. Panel C's scree plots show **only NB and Multiplicative noise**—there is no Normal scree plot in `figure4.png` (Normal scree is in `figure2S.png`, where Expression still shows a clear gap at SNR 10: normalized `\sigma_3 = 1.78` vs `\sigma_4 = 0.24`).
     2. In Panel C right, Expression and Landa **do** retain a strong spectral gap under Normal noise across the entire sweep (median `\sigma_4/\sigma_3 = 0.014` at SNR `10^4`, `0.138` at SNR 10, `0.292` at SNR 1, vs Uniform `0.610–0.984`), although worse than Raw (`0.0010–0.106`).
     3. *"which only stands out under strong multiplicative noise"* is inverted: Uniform actually beats Expression/Landa across *all* Mul SNRs (`0.023` vs `0.042` at SNR 10; `0.072` vs `0.131` at SNR 1), while Expression/Landa's gain over Uniform is dramatic across Normal, Poisson, and NB.

3. **Hidden paradox on Normal noise in Panel B vs. D–E:**
   - Stale text notes that Expression/Landa still amplify low-bin noise under Normal noise (Panel B: total observed variance in `Z` at SNR 10 is **61.5% noise vs 38.5% signal**, with 42.4% in the low-expression bin). Yet in Panels D–E, Normal recovery under Expression/Landa is still ~50× better than Uniform (`H` projection RMSE `0.0050` vs `0.258` at SNR 10).
   - *Missing explanation:* Total noise share alone does not determine subspace collapse; under Expression/Landa, noise is spread across hundreds of orthogonal dimensions (giving `\sigma_4/\sigma_3 = 0.138`) rather than concentrated by extreme `1/r_i` multipliers onto a handful of near-zero features as under Uniform (`97.2%` low-bin noise, `\sigma_4/\sigma_3 = 0.892`).

### 1.2 Missed Key Discovery in Panel B

- Look at `figure/fig4/panelB/input_data.rds` (SNR 10, mean noise % by `high / mid / low` expression bin):
  - **Poisson under Expression:** **`7.81% / 7.81% / 7.81%`** (Landa: **`7.80% / 7.80% / 7.80%`**) — noise variance is equalized across all three expression bins!
  - **Multiplicative (Mul) under Uniform:** **`1.81% / 1.82% / 1.83%`** — noise variance is equalized across all three expression bins!
- Highlighting this exact bin-level equalization directly links `figure2.md`'s entry multiplier (`a_i b_j / \sqrt{r_i c_j}`) to the variance-matching mechanism (`\mu^{-1/2}` stabilizes `\mathrm{Var} \propto \mu`; `\mu^{-1}` stabilizes `\mathrm{Var} \propto \mu^2`) AND builds a natural bridge to touching on Poisson noise in Figure 4!

### 1.3 The "Landa ≈ Expression" Problem & Missing Baselines

- **Visual and numerical redundancy:** Across every panel of `figure4.png`, Expression and Landa are nearly indistinguishable (at SNR 1 across all four noise models, median `H` and `W` projection/deconvolution RMSEs differ by **< 1%**; max same-seed relative difference `< 2.8%` in deconvolution and `< 0.5%` in projection). Calling this *"Surprisingly"* (p. 1, para 2) without explaining why invites immediate referee pushback: *why include a complicated iterative Landa scaling that delivers no gain over closed-form Expression scaling?*
- **Mathematical reason (per `../general_dual_simplex/.ai/20261102_expression-uniform-landa-in-Z.md`):** For any positive rank-1 matrix, Expression `Z_E = D_r^{-1/2} V D_c^{-1/2}` and spectrally normalized Poisson bi-whitening `Q / \sigma_1(Q)` are **algebraically identical**. Because these rank-3 simulations contain 2,000 mildly varying background features (<2.5-fold across components) and balanced mixtures, the rank-1 mean structure dominates, so Expression already closely approximates Landa's Poisson bi-whitening.
- **Conceptual / operational inaccuracy in calling Landa a prescribed marginal:** Stale text says *"define the 'Landa marginal'... makes standardized matrix Z being biwhitened under Poisson noise."* Operationally (`R/dso-scaling.R:227–245`), Landa bi-whitening first computes variance-balancing multipliers `(f, g)` to form `Q = D_f V_{obs} D_g`, and GDS then embeds `Q/\sigma_1(Q)` into the dual-simplex framework via the implicit Perron–Frobenius targets `r = l^2, c = h^2` (using the scaling ↔ separable-weight SVD equivalence). State that clearly rather than implying a simple user-supplied marginal vector produces bi-whitening.
- **Missing Homoskedastic (unscaled SVD) & QVF baselines:** Comparing only Uniform, Expression, and Landa leaves open whether Expression beats plain unscaled SVD (Homoskedastic) on count noise, or only avoids Uniform's collapse. In `figure/fig2S/panelD/input_data.rds` (SNR 1 median `H` deconvolution RMSE):
  - **Normal:** Homoskedastic (`0.0174`) beats Expression (`0.0236`) and Uniform (`0.474`).
  - **Poisson:** Expression (`0.0200`) ≈ QVF (`0.0198`) beats Homoskedastic (`0.0292`) and Uniform (`0.479`).
  - **NB:** Expression (`0.0192`) ≈ QVF (`0.0199`) beats Homoskedastic (`0.0371`) and Uniform (`0.484`).
  - **Mul:** QVF (`0.0086`) ≈ Uniform (`0.0087`) beats Expression (`0.0174`) and Homoskedastic (`0.0407`).
  - **Strategic suggestion:** At minimum, explicitly cite the Homoskedastic/QVF supplementary figure in Figure 3 text to establish both (i) Expression genuinely improves over unscaled SVD under Poisson/NB noise (while Homoskedastic wins under Normal), and (ii) adaptive QVF recovers the best scaling across Poisson, NB, and Mul without knowing the noise model. Better yet, evaluate whether replacing visually redundant Landa with Homoskedastic and/or QVF in a refreshed Figure 3 (moving Landa to Supplement, or keeping Landa only as a named Poisson benchmark with the rank-1 equivalence explanation) would be stronger.

### 1.4 Minor Wording, Terminology & Consistency Fixes for Restored Figure 3

- **Overstated opening claim:** *"PCA fail to separate signals from heteroscedastic noise"* is too absolute (Raw SVD retains `\sigma_4/\sigma_3 \le 0.26` even at SNR 1); qualify as degrading spectral separation / violating Marchenko–Pastur bulk assumptions when noise variance varies strongly across entries.
- **Unverified `"significantly"`:** Used twice in p. 2 para 2 without a statistical test; replace with concrete medians / fold-changes as in `text/result/figure1.md`.
- **Uniform vs. Sinkhorn phrasing:** *"uniform-marginal scaling reproduces the redistribution effect of the Sinkhorn scaling"* treats them as distinct when Uniform scaling *is* uniform Sinkhorn scaling.
- **Terminology alignment with `text/result/figure2.md`:** Replace *"standardized matrix Z"* / *"Standardization"* / *"GSVD coordinates"* / *"uniform-marginal"* / *"figure 3A"* / *"Method"* with `figure2.md`'s vocabulary: *"marginal-weighted matrix Z"*, *"marginal-weighted SVD"*, *"Uniform scaling / Expression scaling"*, *"Fig. 3A"*, *"Methods"*. Also *"without changing the optimization algorithm"* → *"with the same linked-vertex fitting algorithm"* (since subspace estimation and reverse scaling do change).
- **Figure 1 vs. Figure 4 graphical/data reconciliation (already partly in `todo.md`):** Before restoring `figure4.png` as Figure 3, reconcile (1) noise-model order (`Normal, Poisson, NB, Mul` in Fig. 1 vs `Normal, Poisson, Mul, NB` in Fig. 4), (2) `W`/`H` order swap between Fig. 4D (`H, W`) and Fig. 4E (`W, H`), (3) pooled vs. within-run expression binning, (4) `SNR 10^1`/`10^0` vs `SNR 10`/`1`, (5) archive checksum mismatch (`eea9198b…` 0.47.0 in Fig. 4 vs `1f68d68d…` 0.49.0 in working-tree Fig. 1), and (6) linear vs. log RMSE axes in D–E.

---

## 2. Evaluation of the Bridge from `text/result/figure2.md` to Restored Figure 3

- **Why the bridge works structurally:** `text/result/figure2.md` closes cleanly with GDS workflow + depth-corrected least-squares normalization of `\widehat{H}` + *"We can then compare recovery of component expression profiles and sample mixing proportions across scaling choices under noise."* Restoring `figure4.png` as Figure 3 immediately answers that sentence and closes the loop opened in Figure 1.
- **What currently breaks the bridge (and how to fix it):**
  1. **Abrupt Landa opening:** `figure2.md` sets up **Uniform** and **Expression** scaling, profile weights `r_i, c_j`, and entry multiplier `a_i b_j / \sqrt{r_i c_j}`—then stale Figure 3 opens with a 5-sentence detour on PCA and Landa bi-whitening before testing Expression! **Fix:** Open Figure 3 directly from `figure2.md`'s closing sentence by testing **Uniform vs. Expression scaling** on Figure 1's four-model simulation sweep, and introduce Landa's Poisson bi-whitening cleanly as an embedded GDS scaling (via the separable-weight SVD equivalence in Methods) to benchmark Expression against explicit Poisson variance balancing.
  2. **Unused Fig. 2 algebraic handles:** Explicitly connect `figure2.md:64–67`'s entry multiplier `a_i b_j / \sqrt{r_i c_j}` to the Panel A/B variance shift (`1/\sqrt{r_i c_j}` under Expression vs `a_i b_j / \sqrt{T/m \cdot T/n}` under Uniform) so Figure 3 feels like a direct deduction from Figure 2 rather than an unrelated empirical section.
  3. **Title upgrade:** *"Expression and Landa marginals prevent noise amplification"* is both imprecise (under Normal noise Expression still amplifies low-bin noise to 42.4%, and under Mul noise Uniform beats Expression) and overly narrow. Better framing: *"Noise-matched scaling improves subspace separation and deconvolution accuracy"* (or *"Expression and bi-whitened scalings prevent low-expression noise collapse under additive and count noise"*).

---

## 3. Critical Audit of Stale CA Text & New Figure 4 Plan (CA + Classical Contingency Education Data + Poisson Noise)

### 3.1 Technical Audit of Stale CA Text (`fig3-4.pdf`, p. 2)

1. **Formula sign typo in Eq. 2:** Writes `\|D_r^{-1/2}(\tilde{V} - \hat{\tilde{V}}) D_c^{1/2}\|_F^2`—missing the minus sign on `D_c^{-1/2}`!
2. **Unstated `T = 1` assumption in Eq. 1:** `\chi^2 / N = \sum_{ij} (\tilde{V}_{ij} - r_i c_j)^2 / (r_i c_j)` holds only when `\tilde{V} = V / N` (`T = \sum_{ij} \tilde{V}_{ij} = 1`). Because `text/result/figure2.md` deliberately allows general `T > 0`, Figure 4 must explicitly state `\tilde{V} = V / N` (`T = 1`).
3. **Missing rank-1 / centered-inertia bridge between Eq. 1 and Eq. 2:** Eq. 1 measures inertia around the independence baseline `r c^T` (centered matrix `Z_0 = Z - \sqrt{r}\sqrt{c}^T`), whereas Eq. 2 approximates `\tilde{V}` itself by a rank-`k` matrix `\hat{\tilde{V}}` via `\|Z - \hat{Z}\|_F^2`. These coincide only because, for connected support (`\sigma_1 = 1 > \sigma_2`), the rank-`k` truncated SVD of `Z` automatically retains the leading rank-1 independence component `\sqrt{r}\sqrt{c}^T` and devotes components `2..k` to the best rank-`(k-1)` approximation of `Z_0`. State this one-sentence link explicitly.
4. **Grammar & terminology:** *"CA approximate"* → *"CA approximates"*; *"criteria"* → *"criterion"*; *"Pearson's \chi^2 statistics"* → *"statistic"*; align *"standardized correspondence matrix"* with `figure2.md`'s *"marginal-weighted matrix Z"*.
5. **Stops before the GDS payoff:** The snippet stops at `Z = D_r^{-1/2}\tilde{V}D_c^{-1/2}`. It must explicitly state what GDS shares with CA (**Expression scaling reproduces classical CA's SVD**) and what GDS adds (**enclosing linked dual simplices `\Omega, X` to recover latent nonnegative factors `\widehat{W}, \widehat{H}`, plus generalization to arbitrary feasible positive scalings—connecting to prescribed-marginal CA [Choulakian 2022] and Latent Budget / two-way Latent Class Analysis [van der Heijden et al. 1999; van der Ark & van der Heijden 1998]**).

### 3.2 Precision Guardrail on the Poisson ↔ CA Link

- When touching on Poisson noise and referencing Figure 3 inside Figure 4, keep the statistical statement exact (per `artifact/handoff/20261217-1714_committee_ca_svd_narrative_review_response.md` and `../general_dual_simplex/.ai/20261102_expression-uniform-landa-in-Z.md`):
  - **Exact statement:** Under independent Poisson counts at the rank-1 independence mean (`\mu_{ij} = N r_i c_j`, known margins), dividing squared residuals by `r_i c_j` normalizes cell variance to a common scale (giving Pearson's `\chi^2 / N`).
  - **Qualification for mixtures:** Under a rank-`k` mixture (`k \ge 2`), `\mu_{ij} \ne N r_i c_j`, so CA/Expression weighting is an **approximation** to exact Poisson variance balancing (Landa)—which explains *both* why Expression equalized bin-level Poisson noise (`7.8% / 7.8% / 7.8%`) and tracked Landa within `< 1%` RMSE in Figure 3, *and* why non-Poisson regimes (Normal in Fig. 2S; Mul in Fig. 3) can favor different scalings!

### 3.3 Concrete Risks of the Classical Contingency Education Dataset in Figure 4

1. **Table size / simplex identifiability risk:** Many textbook education contingency tables (e.g., Greenacre's `smoke`/education or `4 × 5` / `5 × 4` tables) have very few rows or columns. For `k = 3` (2D triangles), if one side has only 4–5 categories, the simplex on that side is barely constrained, real tables lack exact rank `k` and pure corners, and there is no ground truth `(W, H)`. **Design check:** Verify the chosen education table has enough rows and columns (and clear near-extreme categories, or interpretable `k = 2` / `k = 3` latent budgets) that both fitted simplices look well-supported and non-arbitrary.
2. **Must show GDS, not just textbook CA:** To justify a full main figure in a computational biology methods journal, Figure 4 should show:
   - (a) Schematic/conceptual link: classical CA stops at low-dimensional coordinates of `Z_0`, whereas GDS encloses the dual clouds with linked vertices (`\Omega M X = \Sigma`) to recover nonnegative factors (`\widehat{W}, \widehat{H}`);
   - (b) Real education table under **Expression/CA scaling**: interpretable latent factors/budgets (`\widehat{W}, \widehat{H}`) and linked dual simplex plots;
   - (c) **Scaling comparison on the same real count table (e.g., Expression/CA vs. Uniform scaling)**: demonstrating concretely how Uniform scaling distorts rare/low-count categories—visually echoing Figs. 1 and 3 on a human-readable dataset!
3. **CA attribution delay risk in Figure 2:** Because `figure2.md` introduces `Z = D_r^{-1/2}\tilde{V}D_c^{-1/2}` without mentioning CA at all, statistical referees reading Figure 2 may suspect CA is being rediscovered or uncredited until they reach Figure 4. Even while keeping CA out of Figure 2's artwork, consider a single brief forward pointer in `figure2.md` (e.g., *"the decomposition underlying correspondence analysis, which we examine in detail below"*).

---

## 4. Evaluation of the Entire 5-Figure Narrative Arc (Including Figure 5: Real TCGA Data)

### 4.1 Strengths of the 5-Figure Plan

- **Fig. 1 (Problem):** Uniform Sinkhorn scaling (DualSimplex) fails under Normal, Poisson, NB noise because it amplifies noise-dominated low-expression features (while succeeding under Mul).
- **Fig. 2 (Theory/Method):** Positive diagonal scaling preserves linked dual simplices via one marginal-weighted SVD (`Z`); scaling sets profile/entry weights; GDS workflow.
- **Fig. 3 (Simulation Rescue):** Restoring `figure4.png` immediately answers Fig. 2's closing question and resolves Fig. 1's failure modes across noise models (with Mul reversal proving noise-dependent scaling).
- **Fig. 4 (Conceptual Unification — CA + Poisson + Education Data):** Explains *why* Expression scaling behaved like Poisson bi-whitening in Fig. 3 (Expression GDS = classical CA), clarifies what GDS adds beyond CA (linked simplex recovery + arbitrary feasible scalings), and demonstrates cross-domain applicability on an intuitive count table.
- **Fig. 5 (Real Biological Benchmark — TCGA):** Tests whether these principles deliver tangible deconvolution improvements on real human tumor RNA-seq data.

### 4.2 Major Structural Risks Across the Full Arc

1. **Ordering choice — `4 = CA/Edu, 5 = TCGA` (proposed) vs. `4 = TCGA, 5 = CA/Edu` (alternative):**
   - *Case for Proposed Order (`3: Sim → 4: CA/Edu → 5: TCGA`):* Keeps Figure 4 immediately after Figure 3 so it answers *"Why did Expression scaling match Landa's Poisson bi-whitening in Fig. 3?"* while Fig. 3 is fresh, uses an interpretable small table to build intuition before complex genomics, and finishes the manuscript on the climactic real cancer application (TCGA).
   - *Risk of Proposed Order:* Readers in *Nature Methods* / *Genome Biology* experience a domain detour (`RNA-seq sim → Math → RNA-seq sim → Education survey → TCGA RNA-seq`). If Figure 4 feels slow or textbook-like, readers lose biological momentum before reaching TCGA.
   - *Case for Alternative Order (`3: Sim → 4: TCGA → 5: CA/Edu`):* Keeps the entire computational-biology deconvolution arc uninterrupted (Figs. 1–4) and finishes with Figure 5 as a crisp "broader mathematical unification & cross-domain generality" finale. Tradeoff: distances the Poisson/CA explanation from Fig. 3 and ends on a smaller non-biological dataset.
   - *Recommendation:* Proposed Order (`4 = CA/Edu, 5 = TCGA`) can work well **if and only if** Figure 4 is tightly anchored to Figure 3's Poisson/Expression equivalence, stays compact, and explicitly contrasts Uniform vs. Expression/CA scaling on the education table. Otherwise, consider swapping Figures 4 and 5 (or keeping CA+education compact).

2. **Bridge & data-model gap between Figure 4 and Figure 5 (TCGA):**
   - `text/result/figure2.md:77` assumes **depth-corrected data** so columns of `H` sum to 1 (and `artifact/20261209_novelty_and_figure2_3_redesign.md` §6 showed that unequal library sizes distort `\widehat{H}` under sum-to-one post-processing unless depth-normalized).
   - Meanwhile, Figure 4's CA/Poisson `\chi^2` intuition applies most cleanly to **raw count tables**, and real TCGA bulk RNA-seq exhibits **NB/biological overdispersion, library-size variation, and real low-expression marker genes** (not just low-expression noise!).
   - **What Figure 5 (TCGA) must explicitly design for:**
     1. Clarify the exact TCGA input scale (raw counts vs. library-size-normalized counts vs. TPM) and how it interacts with Expression/CA, Uniform, Landa, and QVF scalings plus `\widehat{H}` column-sum normalization.
     2. Directly compare **Uniform DualSimplex vs. Expression/CA GDS (and ideally QVF/Landa)** on TCGA against independent external benchmarks (e.g., tumor purity from ABSOLUTE/ESTIMATE/pathology, matched scRNA-seq/marker enrichment, or clinical/subtype correlates)—and test **sensitivity to low-expression gene filtering**, which directly links Figure 1's failure mechanism to practical real-data advantage!
     3. Avoid claiming TCGA is "Poisson noise": show empirically which scaling (Expression/CA, QVF, Uniform) works best on real bulk RNA-seq and *why* (connecting back to Figure 3's NB/Mul spectrum!).

3. **Methodological hygiene across the full story:**
   - Ensure `text/method/method.md` (currently mostly empty stubs for GDS scaling/subspace/vertex/reverse-scaling and containing the clipped-Normal/NB typos tracked in `todo.md`) is updated to match Figures 2–4, especially the Perron–Frobenius embedding of Landa/Homoskedastic/QVF into GDS.
