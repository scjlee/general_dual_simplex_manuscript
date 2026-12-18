# Fresh Committee Review Request: Reducing Figure 2 Scope to One Core Message & a Kleverov-Style 1–2 Equation Centerpiece

- **Date:** 2026-12-18 23:06 (local)
- **Recipients:** Fresh Committee — `Advisor - Opus 5.5` (Claude Opus 5.5, high) and `Advisor - Astra 6.3` (Codex GPT-6.3-Astra, high)
- **Role:** Reviewer (read-only committee; at most 2 rounds per `AGENTS.md`: Round 1 independent review, Round 2 single reconciliation if material disagreements arise, preserving minority dissent if unresolved)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `a6dcc13`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Visual materials supplied (please open and inspect directly):**
  - `out/kleverov_2026_panel_d.png` — User-uploaded screenshot of Kleverov et al. (2026) Panel d (*"The Dual Simplex Theorem"*: $\overset{\infty}{V}_{ss}^{T} \overset{\text{SVD}}{=} R^{T}\Sigma_{ss} S \;\Leftarrow\; \Sigma_{ss} = \frac{M}{N}\Sigma_{fs} \;\Rightarrow\; \overset{\infty}{V}_{fs} \overset{\text{SVD}}{=} S^{T}\Sigma_{fs} R$; *"R, S are projection vectors which describe simplex hyperplanes"*).
  - `figure/fig2/figure2_AB_draft.png` — Current visual review prototype for Panels 2A and 2B (`figure/fig2/figure2_AB_draft.svg`, 180 × 128 mm, built after dropping `∑ Ṽ = 1`).
  - Backed-up prior versions (for reference only, in `figure/fig2/backup_20261218/`): earlier active cone draft `figure/fig2/backup_20261218/figure2-cone-draft.png` and earlier promoted 4-panel master `figure/fig2/backup_20261218/figure2.png`.
  - Also see `artifact/20261218_figure2_option_a2_layout.md`, `text/result/figure1.md`, `figure/fig1/figure1.png`, and `README.md` (lines 90–115).

---

## 1. User's Verbatim Pivot & Claim

Context from the immediately preceding turn: the user dropped the `∑ Ṽ = 1` requirement in Figure 2, asked whether the bottom half of Panel 2A (the orange/blue row/column convex-combination strips) could be removed while moving `D_r V_ss = Ṽ = V_fs D_c` into the upper center box, and then wrote:

> I want to reduce the scope of figure 2. If we can only tell one message in figure 2, I will pick "Marginal-weighted SVD identify simplex planes" (notice the plural planes). Visual demonstration (proposed 2C) and pipeline (proposed 2D) is downstream of this message, and is less important. We could even show 1 or 2 equations to tell the message as in Kleverov 2026 (see the screenshot. Please review my claim, and send my claim with your feedback to committee for another independent reviews.

---

## 2. Lead's Critical Feedback (to Be Audited Alongside the User's Claim)

Lead: Antigravity (Gemini 4 Neon). Please scrutinize **both** the user's claim **and** every point of the Lead's critique below (push back hard if the Lead over-complicates, errs mathematically, or misjudges publication design for *Nature Methods* / *Genome Biology*).

### A. Where the User Is Strongly Right (Simplification & Focus)
1. **Cutting visual & equation bloat is a major win:** Comparing `figure/fig2/figure2_AB_draft.png` against `out/kleverov_2026_panel_d.png`, our current Panel B has 10 lines of dense algebra across two grey boxes, and Panel A's bottom convex-combination row eats ~26 mm of height. Distilling the mathematical core down to **1–2 crisp equations** in a Kleverov-style theorem box makes Figure 2 vastly cleaner and faster to read.
2. **Focusing on plural *simplex planes* (not factorization recovery) is mathematically accurate:** Unlike earlier wording (*"finds the single pair of factorization"*), focusing on **both simplex planes** accurately states what the SVD produces without conflating plane identification with downstream vertex fitting.

### B. Three Critical Gaps If *"Marginal-weighted SVD identifies simplex planes"* Is the SOLE Message

1. **Gap 1 — Novelty & CA Collapse Risk (CRITICAL):**
   - Taken literally on its own, *"Marginal-weighted SVD identifies both simplex planes"* is **classical Correspondence Analysis (CA)** (Benzécri 1973; Greenacre 1984), which has projected normalized row and column profiles simultaneously onto paired low-dimensional planes via $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ for over 50 years.
   - To distinguish Figure 2 from both classical CA **and** Kleverov et al. (2026), the **single** message still needs two concise anchors built into the same sentence/figure:
     - **(a) Arbitrary positive scaling (no uniform totals required):** directly bridges Figure 1 (where uniform totals caused low-expression noise amplification) and generalizes Kleverov's $\overset{\infty}{V}$ uniform-Sinkhorn assumption.
     - **(b) Diagonal vertex coupling ($\Omega M X = \Sigma_k$) in those exact paired coordinates:** this is what makes them *linked dual-simplex* planes for deconvolution (not just a CA biplot) AND explains why marginal-weighted SVD of $Z$ is used rather than ordinary SVD of $\widetilde{V}$ (ordinary SVD of $\widetilde{V}$ already spans both noiseless linear subspaces and yields a diagonal link, whereas marginal-weighted SVD of $Z$ simultaneously delivers constant first coordinate $1/\sqrt{T}$ on both affine planes AND a diagonal vertex link!).
   - **Lead's proposed 1-sentence core message (preserving the user's single-message simplicity while closing both gaps):**
     > **Under any positive row and column scaling, one marginal-weighted SVD identifies both simplex planes and diagonally links their unknown corners** *(noiseless rank-$k$ mixture $V^* = WH$; reducing to Kleverov et al. when totals are uniform).*

2. **Gap 2 — Exact 1-to-2 Equation Parallel to Kleverov's Panel d (Watch Three Mathematical Traps!):**
   - In `out/kleverov_2026_panel_d.png`, Kleverov writes:
     $$\overset{\infty}{V}_{ss}^{T} \overset{\text{SVD}}{=} R^{T}\Sigma_{ss} S \quad \Leftarrow \quad \Sigma_{ss} = \frac{M}{N}\Sigma_{fs} \quad \Rightarrow \quad \overset{\infty}{V}_{fs} \overset{\text{SVD}}{=} S^{T}\Sigma_{fs} R$$
     *(Note: Kleverov's $M, N$ are matrix dimensions $m, n$, NOT our component-mass matrix $M = D_w D_h$.)*
   - For arbitrary positive scaling $\widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$ with arbitrary positive grand total $T = \sum_{ij} \widetilde{V}_{ij}$ (no $\sum \widetilde{V}_{ij} = 1$), the exact Kleverov-Panel-d counterpart is:
     - **Equation 1 (generalized Kleverov Panel d — both normalized views from ONE SVD of $Z$):**
       $$V_{\text{ss}}^T = (D_c^{1/2} R^T)\,\Sigma\,(S D_r^{-1/2}) \quad \Leftarrow \quad Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} \overset{\text{SVD}}{=} S^T \Sigma R \quad \Rightarrow \quad V_{\text{fs}} = (D_r^{1/2} S^T)\,\Sigma\,(R D_c^{-1/2})$$
       *(Check: reduces term-by-term to Kleverov's Panel d when $r_i = T/m, c_j = T/n$, giving $V_{\text{ss}}^T = \sqrt{m/n}\,R^T \Sigma S$ and $V_{\text{fs}} = \sqrt{n/m}\,S^T \Sigma R$, i.e. $\Sigma_{\text{ss}} = \frac{m}{n}\Sigma_{\text{fs}}$!)*
     - **Or projection form (Eq. 1 + Eq. 2 — arguably more readable for computational biologists):**
       - **Eq. 1:** $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} \overset{\text{SVD}}{=} S^T \Sigma R \;\implies\; V_{\text{ss}}\Psi^T = \Phi^T\Sigma_k,\;\; \Phi V_{\text{fs}} = \Sigma_k \Psi$ (where $\Phi = S_{1..k,\ast} D_r^{-1/2}$, $\Psi = R_{1..k,\ast} D_c^{-1/2}$, constant first coordinate $1/\sqrt{T}$).
       - **Eq. 2:** $\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma_k$ ($\Omega = \Phi\widetilde{W}$, $X = \widetilde{H}\Psi^T$).
   - **Mathematical traps NOT to copy from Kleverov's screenshot:**
     1. Never put $\overset{\text{SVD}}{=}$ on $V_{\text{ss}}^T$ or $V_{\text{fs}}$ under unequal totals — their factors $(D_c^{1/2} R^T, S D_r^{-1/2})$ and $(D_r^{1/2} S^T, R D_c^{-1/2})$ are biorthogonal/weighted, NOT orthogonal; $\overset{\text{SVD}}{=}$ belongs **only** on $Z = S^T \Sigma R$.
     2. Under unequal totals, $R$ and $S$ alone are not the projection matrices — $\Psi = R_{1..k,\ast} D_c^{-1/2}$ and $\Phi = S_{1..k,\ast} D_r^{-1/2}$ are (and only axes $2..k$ give the $(k-1)$-D affine planes after fixing the chosen leading singular pair $S_{1,\ast} = (\sqrt{\mathbf{r}})^T/\sqrt{T}$, $R_{1,\ast} = (\sqrt{\mathbf{c}})^T/\sqrt{T}$).
     3. **Audit check on dropping $\sum \widetilde{V}_{ij} = 1$:** Please also verify whether dropping $\sum \widetilde{V}_{ij} = 1$ in `figure/fig2/figure2_AB_draft.png` (leading to constant first coordinate $1/\sqrt{T}$ instead of `1`, $M_{tt} = \sqrt{T}(X^{-1})_{1,t}$, and $Z = (\sqrt{mn}/T)\widetilde{V}$ under Uniform) is mathematically exact AND whether `1/√T` adds more notation friction than keeping `∑ Ṽ = 1` (or whether normalizing $\Phi, \Psi$ vs. keeping `1/√T` is cleaner!).

3. **Gap 3 — Scope Decision on Proposed 2C and 2D (Are They Truly Dispensable?):**
   - Notice Kleverov's Panel d is *one panel* inside a larger figure (Panel `e` starts directly below it in the screenshot).
   - **Evaluating dropping 2C (Uniform vs. Expression noiseless scatterplots + entry multiplier $Z_{ij} = a_i b_j V^*_{ij}/\sqrt{r_i c_j}$) and 2D (GDS workflow):**
     - **Risk of dropping 2C completely:** Figure 2 loses its only concrete empirical link to Figure 1's simulated mixture AND loses the visual bridge showing that different scalings produce different valid coordinate planes while changing entry weights $Z_{ij} = a_i b_j V^*_{ij}/\sqrt{r_i c_j}$ (leaving the transition to Figure 3 entirely in text).
     - **Risk of dropping 2D completely:** Figure 1A introduced DualSimplex as a pipeline box (`V → DualSimplex (uniform sums) → Ŵ × Ĥ`); dropping 2D leaves readers without a clean visual showing how generalized scaling + marginal-weighted SVD + separate corner fitting + reverse scaling replaces Figure 1A's box (and risks readers thinking SVD alone produces $\widehat{W}, \widehat{H}$).
   - **Three concrete reduced-scope architectures for the committee to rank:**
     - **Scope S1 — Ultra-lean 2-panel theory figure (~95 mm tall):** Panel A = compact 1-row scaling (`Any positive scaling` flanked by Uniform vs. Observed/Expression + `D_r V_ss = Ṽ = V_fs D_c`); Panel B = Kleverov-style 1–2 equation theorem box + paired 2D simplex planes. Move 2C (Uniform vs. Expression simulation examples) to Supplement and 2D (workflow) to Methods or Figure 3A.
     - **Scope S2 — Compact 3-panel figure (~115–130 mm tall):** Panel A = compact 1-row scaling; Panel B = Kleverov-style 1–2 equation theorem box + paired 2D simplex planes (using the *actual* noiseless Fig. 1 simulation under Expression vs. Uniform, OR synthetic + 1-line entry multiplier); Panel C = thin 1-line GDS workflow bar (~18 mm) mirroring Fig. 1A (demoting separate 4-plot 2C to Supplement, OR keeping compact 2C and moving workflow to Methods/Fig. 3).
     - **Scope S3 — Keep 4 panels but slimmed down (~155–165 mm tall):** Drop Panel A's bottom row + replace Panel B's 10-line boxes with the Kleverov-style 1–2 equation box, keeping compact 2C and thin 2D.

---

## 3. Audit Questions for the Fresh Committee

Please open and inspect `out/kleverov_2026_panel_d.png` and `figure/fig2/figure2_AB_draft.png` (plus `artifact/20261218_figure2_option_a2_layout.md`, `text/result/figure1.md`, `figure/fig1/figure1.png`, and `README.md:90–115`), then provide critical feedback on:

1. **Audit of the User's Single-Message Pivot (*"Marginal-weighted SVD identify simplex planes"*):** Is reducing Figure 2 to one message the right strategic move for *Nature Methods* / *Genome Biology*? Is the Lead right about the CA-novelty risk and the need to keep *any positive scaling* + *diagonal vertex coupling* ($\Omega M X = \Sigma_k$) inside that one message, or is the Lead over-packing it?
2. **Audit of the Kleverov-Style 1–2 Equation Theorem Box & Dropping `∑ Ṽ = 1`:**
   - Which 1–2 equation display is mathematically cleanest and most readable for computational biologists: the factorized Kleverov-mirror $V_{\text{ss}}^T = (D_c^{1/2} R^T)\Sigma(S D_r^{-1/2}) \Leftarrow Z \overset{\text{SVD}}{=} S^T\Sigma R \Rightarrow V_{\text{fs}} = (D_r^{1/2} S^T)\Sigma(R D_c^{-1/2})$, the projection form ($V_{\text{ss}}\Psi^T = \Phi^T\Sigma_k$, $\Phi V_{\text{fs}} = \Sigma_k\Psi$ + $\Omega M X = \Sigma_k$), or another compact form? Verify every formula rigorously!
   - Verify the Lead's non-unit-$T$ math in `figure/fig2/figure2_AB_draft.png` and `artifact/20261218_figure2_option_a2_layout.md` (constant first coordinate $1/\sqrt{T}$, $M_{tt} = \sqrt{T}(X^{-1})_{1,t}$, $Z = (\sqrt{mn}/T)\widetilde{V}$). Does dropping `∑ Ṽ = 1` help or hurt visual clarity (`1/√T` everywhere vs. `1`)?
3. **Audit of Cutting Panel 2A's Bottom Row and Demoting 2C / 2D:** Do you support removing the bottom convex-combination row of `figure/fig2/figure2_AB_draft.png`? And among **Scope S1 (2-panel)**, **Scope S2 (3-panel)**, and **Scope S3 (slim 4-panel)**, which best serves the manuscript given the undecided Figure 3 (CA/categorical vs. TCGA HNSC vs. current Fig. 4 simulations)?
4. **Concrete visual/mathematical feedback on `figure/fig2/figure2_AB_draft.png`** (anything wrong, misleading, or ripe for simplification).

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
