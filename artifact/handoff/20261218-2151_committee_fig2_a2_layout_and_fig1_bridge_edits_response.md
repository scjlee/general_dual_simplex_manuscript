# Fresh Committee Consensus Response: Figure 1 Bridge Edits, Option A2 Layout Blueprint, and Figure 3 Candidates

- **Request file:** `artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits.md`
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `a6dcc13bebaa6a67914721f44a662cc48323fdeb`)
- **Figure 2 versions explicitly distinguished (house rule 2026-12-18):**
  - Active review target: `figure/fig2/figure2-cone-draft.svg` / `.png` (`3621cae`)
  - Earlier promoted editable master on disk: `figure/fig2/figure2.svg` / `.png` (`434e4b6`)
  - Blueprint audited here: `artifact/20261218_figure2_option_a2_layout.md`
- **Fresh committee members (read-only, no experiments, no file edits, final activity read via `get_agent_activity` and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Opus 5.5`, agent `b9630cc9-e022-42be-9d04-aaa32fff6ffa`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `be4c3b9d-784a-40f3-9aa8-5bdda9dcb304`)
- **Rounds:** 1 round (complete independent convergence on all verdicts, mathematical catches, layout fixes, and Figure 3 ranking; no material disagreement requiring Round 2).

---

## 1. Unanimous Verdict

| Proposal | Verdict |
|---|---|
| **A — `text/result/figure1.md` edits** | **Major revision needed before use.** The Lead's proposed line 71 overclaims causality, lines 5–7 & 71 regress on the ordinary-SVD vs. proportionality distinction, and line 59 cites the wrong supplementary figure (an evidence mismatch, not just renumbering). |
| **B — Option A2 blueprint (`artifact/20261218_figure2_option_a2_layout.md`)** | **Direction endorsed, revise blueprint before drawing.** Panel A is 4 stacked bands (making the 155–170 mm height target unrealistic), has symbol clashes (`b1..b3`), and Panel B dropped essential definitions/arrows/conditions. |
| **C — Figure 3 ranking** | **Agree: Candidate 3 (simulations) → Candidate 1 (CA) → Candidate 2 (TCGA HNSC)**, subject to reconciling Fig. 1 vs. Fig. 4 binning/exclusions and removing Figure-3 lock-in phrasing from Figure 2. |

---

## 2. Proposal A — Critical Catches on `text/result/figure1.md` & `text/method/method.md`

### Must-fix issues caught independently by both advisors

1. **Line 71 causal overclaim (*"a key source of noise sensitivity"* — REJECT):**
   - Figure 1 evaluates only one scaling (Uniform) across four noise models; it never compares recovery under another scaling. Moreover, in `figure/fig4/panelD/input_data.rds` (Opus read-only check) and `artifact/20261209_novelty_and_figure2_3_redesign.md`, Uniform outperforms Expression on $\widehat{H}$ in 80/80 multiplicative-noise runs (median $\widehat{H}$ RMSE at SNR 1: `0.0087` vs. `0.0174`; at SNR 10: `0.0025` vs. `0.0053`).
   - Replace with non-causal motivation asking whether alternative totals could improve recovery when low-expression features are noise-dominated.
2. **Lines 5–7 & 71 regressed on proportionality vs. single SVD:**
   - Proportionality ($V_{\text{ss}} = \frac{m}{n} V_{\text{fs}}$) is *sufficient*, not necessary, for one SVD to span both subspaces: even under unequal totals, $\operatorname{row}(V_{\text{ss}}) = \operatorname{row}(\widetilde{V})$ and $\operatorname{col}(V_{\text{fs}}) = \operatorname{col}(\widetilde{V})$, and an ordinary SVD of $\widetilde{V}$ still gives a diagonal link.
   - What uniform totals specifically supply is **constant leading singular vectors**, placing both $(k-1)$-D affine simplex planes directly on axes $2..k$ with constant first coordinate `1` *and* a diagonal vertex link simultaneously. Also note unequal totals *generally* break proportionality (disconnected support permits exceptions), retain the word `"subspaces"` in lines 5–7 (which lines 26–37 and Fig. 1C depend on), define `"uniform Sinkhorn scaling"`, and mention undoing/reversing the scaling.
3. **Line 59 `Supplementary Fig. 2` is a factual evidence mismatch (not merely renumbering):**
   - Both advisors opened `figure/fig2S/figure2S.png`: it shows Before, Expression, Homoskedastic, and QVF—it has neither a Uniform condition nor a signal–noise covariance plot. The `0.18` percentage-point max mean bound is verified in `artifact/20261217_figure1_verified_numbers.md` §4; either cite a new supplementary table/item or drop the citation, and scope *"every condition"* to *"every noise model at SNR 10, before and after scaling"*.
4. **Line 50 dropped the 4-run Normal exclusion:** Restore that Fig. 1E–F retain 16 Normal runs (paired across Before and After, excluding 4 runs with an all-zero clipped feature), whereas Fig. 1B–D use all 20 replicates.
5. **Line 3 heading & terminology:** Adopt `"Uniform Sinkhorn scaling"` (Astra recommends softening to *"Uniform Sinkhorn scaling can concentrate noise in low-expression features"* so it does not imply all models behave the same). At line 46, either end after the ratio (Opus) or write *"greater relative separation between the third and fourth singular values"* (Astra).
6. **Additional `text/result/figure1.md` precision catches (Astra):**
   - **Lines 5–16:** Distinguish the published DualSimplex solver from the `GeneralDualSimplex` uniform-marginal implementation evaluated in the archive until solver equivalence is verified.
   - **Line 35:** Difference between deconvolution and projection RMSE is *consistent with* extra fitting/post-processing error, not an additive decomposition.
   - **Lines 48, 62, 65–67, 70:** Uniform row multipliers depend on column-weighted totals (not strictly raw rank); remove causal *"Because"* at line 62 (the noise model matters); Fig. 1F shows aggregate bin dominance (not every low feature, and column scaling also acts); restrict line 70's variance statement to the illustrated SNR (`SNR 10`).
7. **Bonus `text/method/method.md` bugs caught by both advisors:**
   - **Lines 29–31 (both):** Describes unshifted Gaussian clipping ($\varepsilon \sim N(0, \sigma^2)$), whereas the package (`ApplyNormalNoise`, `artifact/20261217_figure1_verified_numbers.md` §6) shifts the mean before clipping so $E[V_{ij}] = V^*_{ij}$.
   - **Lines 35–37 (Astra):** NB count variance omits the squared depth factor ($d\mu + \varphi (d\mu)^2$, not $d\mu + \varphi\mu^2$). Lines 44–48 should also distinguish pooled across-replicate calibration from single-run realized variance.

---

## 3. Proposal B — Critical Catches on `artifact/20261218_figure2_option_a2_layout.md`

### Panel A
- **4 visual bands, not 2; 155–170 mm height target is unrealistic as written:** Existing `figure2.svg` is 182 mm and `figure2-cone-draft.svg` is 206 mm; Opus estimates 210–235 mm for the current wireframe. **Unanimous fix:** collapse Panel A to **2 true physical rows** — Row 1 puts the parent factorization beside the two compact Uniform / Expression thumbnails; Row 2 puts the two normalized convex-combination lanes joined by $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$; move $Z$ cleanly to the top of Panel B. Test a 180 mm grey-box mock-up at $\ge 5$ pt before drawing detailed artwork.
- **Mathematical & notation fixes:**
  - Replace `"Any positive scaling preserves both simplices"` with *"Positive scaling preserves the two-simplex structure"* (scaling moves corners and reshapes triangles) and mark Panel A **noiseless**.
  - Avoid ambiguous $D_a, D_b > 0$ (state positive vectors $\mathbf{a}, \mathbf{b} > 0$, positive input margins, $\sum_{ij}\widetilde{V}_{ij} = 1$, diagonal $M$, unit-sum columns of $\widetilde{W}$ and rows of $\widetilde{H}$).
  - Define $T = \sum_{ij} V^*_{ij}$; write *"generally not proportional"* under unequal totals.
  - Fix **`b1..b3` symbol clash** (reused for both mixtures and colliding with column scaling vector $\mathbf{b}$): use $(B_{\text{ss}})_{i\ell}$ / $(B_{\text{fs}})_{\ell j}$ (or $\alpha_{i\ell}, \beta_{\ell j}$, or plain *"share 1–3"*).
  - Mark strongly unequal column bars under Expression as **illustrative** (in the simulation, feature totals span `54,320`-fold while sample totals vary only `1.03`-fold — Opus check).
- **Drop the cross-panel ringed dot in Panel B (Opus practical proof; Astra conditional):** A 5-tile excerpt of a $360 \times 240$ synthetic factorization cannot visibly sum to 1, and the cone draft's synthetic factorization uses general scaling rather than Expression. Keep Panel A's convex-combination strips clearly labeled **illustrative scaled component shares**.
- **Color cross-mapping fix:** Both advisors warn against flipping entire corner/strip colors opposite their planes. Use Fig. 1A's palette cleanly (teal/yellow data strip, orange $\tilde{\mathbf{w}}$ / blue $\tilde{\mathbf{h}}$ strips, pale lane backgrounds, neutral corner outlines with explicit labels in Panel B).

### Panel B
- **CA wording:** Replace `"CA SVD, sigma_1 = 1"` with *"Marginal-weighted SVD (CA SVD of $\widetilde{V}$, trivial first component retained)"* (since classical CA centers $Z_0 = Z - \sqrt{\mathbf{r}}\sqrt{\mathbf{c}}^T$ and applies to raw/observed totals).
- **Restore missing math & arrows:**
  - Explicit leading singular pair $Z\sqrt{\mathbf{c}} = \sqrt{\mathbf{r}}, Z^T\sqrt{\mathbf{r}} = \sqrt{\mathbf{c}}$ (chosen as first pair; unique up to sign for connected support).
  - Full row-indexing `S_{1..k,*}` and `R_{1..k,*}` (`README.md` convention), plus $X = \widetilde{H}\Psi^T$, $\Omega = \Phi\widetilde{W}$, and $\Omega M X = \Phi\widetilde{V}\Psi^T = \Sigma_k$.
  - Restore directed `Ψ` and `Φ` arrows from the central SVD box to both planes, and **remove arrowheads** from the undirected coupling connectors.
  - Qualify the coupling line: *"In these coordinates, either valid set of vertices determines the other"* (requires fixed SVD coordinates, known $\Sigma_k$, and leading 1s; if grey `1` insets are dropped, keep $X_{\ast,1} = \mathbf{1}, \Omega_{1,\ast} = \mathbf{1}^T$ / `first coord = 1` inside the link box).
  - Replace `"from H̃ → Ĥ"` / `"from W̃ → Ŵ"` (mixes ground truth and estimate) with $X = \widetilde{H}\Psi^T$ and $\Omega = \Phi\widetilde{W}$.

### Panel C
- Define $\mathbf{u} = V^*\mathbf{1}$, $\mathbf{v} = (V^*)^T\mathbf{1}$ (or write $V^*_{ij}/\sqrt{(V^*\mathbf{1})_i ((V^*)^T\mathbf{1})_j}$ directly) and use $V^*$ consistently across A–C.
- Fix Uniform subtitle `a_i ~ 1/(Vb)_i`: write $a_i = 1/(m(V^*\mathbf{b})_i)$ (or $a_i \propto 1/(V^*\mathbf{b})_i, b_j \propto 1/((V^*)^T\mathbf{a})_j$, or move to caption).
- Clarify `"Independent axes per scaling"`: compute coordinates independently, **but keep identical square axis limits within each simplex type** and align signs.
- Replace `"Same noiseless link"` / `"verification"` with *"same form of link"* / *"noiseless examples"* (citing numerical link checks in caption), and use distinct solid corner shapes (diamonds/squares) so known pure corners stand out from ordinary data dots.

### Panel D
- Fix line 90's false claim that Panel D already matches `text/method/method.md:54` (which currently takes only $(\mathbf{r}, \mathbf{c})$).
- Add **rank $k$** as an explicit input (missing in both Panel D and `method.md:54`), and clarify **theoretical generality** (arbitrary positive $(D_a, D_b)$) vs. **current package interface** (`ScaleDSO` in `R/dso-scaling.R:173–238` supports named methods like Expression/Homoskedastic/Landa and prescribed marginals rather than arbitrary user-supplied diagonal factors).
- Do not imply $\Omega$ alone outputs $\widehat{W}$ or $X$ alone outputs $\widehat{H}$ (reconstruction also uses scaling, $M$, and normalization), and scope *"one SVD"* to plane estimation after scaling.

---

## 4. Proposal C — Figure 3 Ranking, Hidden Traps & Future-Proofing

- **Ranking endorsed:** **Candidate 3 (simulations) $\to$ Candidate 1 (CA + categorical) $\to$ Candidate 2 (TCGA HNSC)**.
- **Critical Candidate 3 trap caught by Astra (must reconcile before promoting Fig. 4 to Fig. 3):**
  - `figure/fig1/figure1_components.Rmd:244–265` assigns expression bins by **within-run ranks** with paired 16-run exclusion for Normal, whereas `figure/fig4/extract_data.R:87–105,126–146` filters inactive features and assigns bins by **pooled ranks across runs and scaling series**. Figure 4 also swaps NB/Mul order relative to Fig. 1 and reverses $W$/$H$ panel order between D and E.
- **Candidate 1 & 2 caveats:** Candidate 1 needs a clear advance over standard CA / latent-budget/latent-class precedents; Candidate 2 has no committed TCGA/HNSC results in this repo yet.
- **Remove Figure-3 lock-in from Figure 2:**
  - Replace `artifact/20261218_figure2_option_a2_layout.md:8` (*"setting up noise-matched scaling evaluation"*) with neutral *"Positive scaling preserves the noiseless simplex structure while changing how entries contribute to the SVD."*
  - If Candidate 1 (categorical data) remains in play, consider `"Observed totals (Expression)"` instead of `"Expression totals"` so the label fits non-expression tables too.

---

## 5. Evidence & Limits

- **Visual materials opened by both advisors:** `figure/fig1/figure1.png`, `figure/fig2/figure2-cone-draft.png` (active review target), `figure/fig2/figure2.png` (earlier master preview), `figure/fig4/figure4.png`, and `figure/fig2S/figure2S.png`.
- **Additional sources inspected:** `README.md`, `text/result/figure1.md`, `text/method/method.md`, `artifact/20261218_figure2_option_a2_layout.md`, `artifact/20261217_figure1_verified_numbers.md`, `figure/fig1/caption.md`, `figure/fig1/figure1_components.Rmd`, `figure/fig4/extract_data.R`, `figure/fig4/panelD/input_data.rds` (Opus read-only median check), and `GeneralDualSimplex` source (`R/simulation.R`, `R/benchmark.R`, `R/dso-scaling.R`, `R/dso-optimization-post-processing.R`).
- **Unavailable / unverified:** No rendered Option A2 artwork exists yet (height/legibility estimates are prospective); no candidate CA or TCGA HNSC results exist in this repo; SVGs, PDFs, `/data` archive, and the archive's generating commit were not inspected; no files were modified and no experiments were run.
