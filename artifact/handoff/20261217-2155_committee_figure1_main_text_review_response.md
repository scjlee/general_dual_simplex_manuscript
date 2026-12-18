# Committee Review Record: Figure 1 Main Text Draft (`result_figure1.pdf`)

- **Request / Lead feedback file:** `artifact/handoff/20261217-2155_committee_figure1_main_text_review.md`
- **Target PDF:** `/home/paseo/.paseo/uploads/upload_302f0d3e-1d81-4e8c-9a84-451c80823307/result_figure1.pdf`
- **Committee members (both read-only, separate independent reviews, both archived after collecting final activity):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `05ae0fb9-8337-40dd-a7eb-590c881598fd`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` settings with user override `codex/gpt-6.3-astra`, agent `4a766841-5480-43bb-83c3-c7c123399abc`)
- **Constraints honored:** No experiments run; no `.rds` files, data archives, or R plotting scripts inspected; no manuscript or figure files edited. All visual estimates marked `~` were read from `figure/fig1/figure1.png` (and for Opus 5.5, existing renders `figure/fig1/panelD/standalone/fig1d-all-models.png` and `figure/fig2S/figure2S.png`).

---

## 1. Cross-Review Synthesis (Lead + Opus 5.5 + Astra 6.3)

### Unanimous Must-Fixes (All Three Agree)

1. **Two outright errors:**
   - **[P2]** `"negligible SNR 10^4"` inverts the meaning $\to$ high SNR ($10^4$), where *noise* is negligible (0.01% of signal variance).
   - **[P4]** `"singular value deconvolution (SVD)"` $\to$ **singular value decomposition (SVD)**.
2. **Incomplete setup in [P1]:**
   - State the DualSimplex pipeline up front (uniform row/column Sinkhorn scaling $\to$ SVD subspace estimation $\to$ simplex optimization) with citation.
   - Name all four noise models (spelling out **negative binomial, NB**), introduce the noiseless control ($\varnothing$, SNR = $\infty$), and state the SNR sweep ($10^4$ to $10^0$) and replicate count (20).
   - Change `"same signal-to-noise ratio"` to **same nominal (target) SNR at each level**—and highlight the central design idea: global variance is matched while noise distribution across features differs.
3. **[P3] over-reads Fig. 1C:**
   - Drop `"at the same scale of deconvolution error"` and `"but not the optimization algorithm itself"`. For `W` (e.g., `Normal` at SNR $10^3$–$10^2$) and `H` (on the ~0.26 vs. ~0.48 plateau), deconvolution error is substantially larger than projection error.
   - Distinguish the **two** subspaces (feature-profile subspace for $W$ and sample-proportion subspace for $H$).
   - Verify `(supplementary figure 1)`: no `figS1` exists under `figure/` (`figure/fig2S` is alternative scalings, not disrupted simplices).
4. **[P4] conflates Fig. 1D left and right and misstates the ratio:**
   - Cite 1D left (normalized singular values at fixed nominal SNR $10^1$; note the y-axis divides $\sigma_k$ by sum of squares, so do not over-interpret vertical displacement) and 1D right ($\sigma_4 / \sigma_3$ across all SNRs) separately.
   - The plotted ratio is **$\sigma_4 / \sigma_3$**, which **rises toward 1** after scaling under `Normal`, `Poisson`, and `NB` (narrowing the spectral gap), depending on SNR.
5. **Under-used visual payoff in [P5]–[P6]:**
   - Cite **Fig. 1E right** and **Fig. 1F right**, and explicitly state that **1D left, 1E, and 1F show nominal SNR $10^1$**.
   - Highlight the **noiseless control ($\varnothing$)** in 1E: scaling redistributes variance across bins even without noise (roughly evenly across high/mid/low for $\varnothing$ and `Mul`), so redistribution alone is *not* the problem; low-expression *domination* is.
   - Report both `Before` and `After` in 1F (especially 1F right: matched ~9% noise before scaling $\to$ ~98% `Normal`, ~89–90% `Poisson`, ~80–81% `NB` vs. ~5% `Mul` after scaling) and account for the omitted covariance term noted in `caption.md`.
6. **Narrow the heading:** `"Sinkhorn scaling amplifies noise from low-expression features"` is too broad (contradicted by `Mul`) and loose on "amplifies" (1E–1F measure variance *shares*, and row scaling preserves each feature's own SNR).
7. **Style/format pass:** `Result` $\to$ `Results`, `Method` $\to$ `Methods`, consistent figure citations, consistent past/present tense, single spelling of `clipped normal`, `×` instead of `*`, italicize math variables (`k`, `W`, `H`), and remove editorial filler (`As expected`, `Interestingly`, `reasonable`, `speculation`, `verify`).

### Crucial Corrections Where Both Reviewers Pushed Back on the Lead (Confirmed by Re-Inspection)

1. **No scaled-vs-unscaled recovery control in Figs. 1B–1C (both Opus 5.5 and Astra 6.3):**
   - [P6] claims *"As shown in figures 1B to 1D, the negative effect of Sinkhorn scaling only appears with noise perturbation"*, but **1B and 1C only run the scaled pipeline** (only 1D–1F compare before vs. after scaling). Causal claims isolating Sinkhorn scaling's effect on recovery require comparing against alternative/unscaled pipelines (belonging to Figures 4 and 2S).
2. **Total noise variance share does NOT imply leading singular vectors align with noise — NB at SNR $10^1$ counterexample (both Opus 5.5 and Astra 6.3; visually confirmed on cropped 1D right):**
   - At SNR $10^1$, NB already has ~80% post-scaling noise share (1F right) and $\sigma_4 / \sigma_3 \approx 0.71$ after scaling (1D right), yet most NB replicates in 1B and 1C still retain comparatively low median errors. Spreading noise across many directions increases total Frobenius noise variance without automatically rotating the leading rank-3 singular vectors; failure depends on whether leading noise directions rival $\sigma_3$.
3. **Do not call 1C a strict "oracle lower bound" or claim "exact same onset thresholds" without verification (both Opus 5.5 and Astra 6.3):**
   - Orthogonality makes projection a lower bound only in the exact projection metric over estimates strictly inside that subspace—clipping, column renormalization, and component matching in deconvolution RMSE break automatic equivalence unless proved in Methods. Also, for `W` under `Normal` at SNR $10^3$, many runs fail in 1B while 1C stays near zero, so onset thresholds are not identical.
4. **Describe error onset, plateau, and replicate spread in [P2] rather than a universal ranking (both Opus 5.5 and Astra 6.3):**
   - At SNR $10^0$, `Normal`, `Poisson`, and `NB` all saturate at similarly large errors; the noise-model ranking holds at intermediate SNRs and reflects **when substantial errors emerge**, with wide replicate-to-replicate spread at transition SNRs (`Normal` $10^3$, `Poisson` $10^1$, `NB` $10^1$).
5. **Do not over-claim in closing or cite visually estimated numbers as verified facts:**
   - Uniform scaling does *not* fail at all SNRs for sub-quadratic noise (`Poisson` and `NB` recover well at SNR $\ge 10^3$); keep claims scoped to this rank-3 simulation and verify any reported numbers against saved objects later.

### Distinct High-Value Findings Contributed by Each Reviewer

**Unique to Claude Opus 5.5:**
- **Uniform scaling actually *improves* `Mul` in 1D right and 1F right** (confirmed on high-res crop of 1D right!): $\sigma_4 / \sigma_3$ drops from ~0.27 to ~0.07 at SNR $10^0$ (and ~0.09 to ~0.02 at SNR $10^1$), while total noise share drops from ~9% to ~5% (1F right). The draft (and Lead) missed this striking bidirectional contrast.
- **Crisper mechanistic explanation for [P6] (within-feature SNR invariance):** Multiplying a row by a constant preserves that feature's *own* SNR; Sinkhorn scaling changes how heavily each feature is weighted in the total variance. The draft's claim that `Mul` survives because it puts negligible pre-scaling noise into low-expression features fails because `Poisson` and `NB` also look ~0% in the low bin before scaling (1F left); what separates them is **within-feature noise relative to signal**.
- **Global SNR is dominated by high-expression features:** Because the high-expression bin holds >90% of raw variance (1E right), a high global nominal SNR (e.g., $10^4$ or $10^1$) masks poor local SNR in low/mid-expression features—under `Normal` at SNR $10^1$, noise already exceeds signal in the mid and low bins *before* scaling (1F left).
- **Clipped-normal $\mu^{-2}$ caveat:** Near zero, clipping adds a positive mean ($\sim 0.40s$) and leaves variance $\sim 0.34s^2$, capping the squared CV near $\sim 2.1$ rather than diverging as $\mu^{-2}$.
- **Caption/notation issues in Fig. 1:** `caption.md` uses `"bi-whitening"` for marginal weighting $Z$, clashing with `figure/fig2S/README.md` (which uses bi-whitening for Landa's method); also 1D uses `k` for component index while the text uses `k` for rank (`README.md` uses $\sigma_i$).
- **W RMSE weighting note:** Raw-unit feature-share RMSE on $W$ naturally weights high-expression features heavily, even though low-expression features drive the failure mechanism.

**Unique to Codex GPT-6.3-Astra:**
- **Absolute amplification vs. relative variance share:** Distinguishes cleanly between absolute noise amplification (not established by 1E–1F, which plot shares and rescale the whole matrix) and relative concentration of variance share in low-expression features.
- **Three-way mathematical separation in [P4]:** Separates (i) spectral separation ($\sigma_4/\sigma_3$, 1D), (ii) subspace representation accuracy (1C), and (iii) factor recovery (1B), noting also that $V^*$ (not noisy $V$) is rank-3.
- **Methodological transparency checks for Methods/Caption:** Explicitly flags (i) factor identifiability (permutation & scaling matching in RMSE), (ii) expression-bin construction (ranked on $V^*$ vs. noisy $V$, equal bin sizes, fixed membership across stages), (iii) selection bias / representativeness of the 16/20 complete `Normal` runs in 1E–1F, and (iv) caution against attributing clipped-normal bin differences exclusively to clipping from bars alone without verifying bin composition.

---

## 2. Independent Review — Claude Opus 5.5 (Verbatim Summary)

**Verdict:** Major revision of the text. The story is sound and needs no new main panel; the weak part is the inference between panels.

- **Top 5 fixes:**
  1. [P6] does not separate `Mul` from `Poisson`/`NB` (all three look ~0% in low-bin noise before scaling in 1F left; what matters is noise *relative to signal within a feature*).
  2. [P4] is wrong for `Mul`: scaling *lowers* $\sigma_4/\sigma_3$ (~0.27 $\to$ ~0.07 at $10^0$, ~0.09 $\to$ ~0.02 at $10^1$) and lowers total noise share (~9% $\to$ ~5% in 1F right)—uniform scaling *helps* under `Mul`.
  3. [P6] cites 1B–1D for an effect 1B–1C cannot show (only scaled pipeline; only 1D compares before vs. after).
  4. [P3] over-reads 1C (e.g., `W` under `Normal` at $10^3$: median deconvolution error ~0.8×10⁻⁴ vs. projection ~0.03×10⁻⁴; `H` projection saturates tightly at ~0.26, likely collapsing toward its mean so 1C cannot rank severity on the plateau).
  5. Two outright errors: `"negligible SNR 10^4"` and `"singular value deconvolution"`.
- **Suggested heading:** *"Uniform Sinkhorn scaling upweights noise-dominated low-expression features."*
- **Suggested core mechanism ([P6]):** *"Scaling a feature multiplies its signal and noise by the same factor. It does not change that feature's own SNR, but it changes the feature's weight in the total variance. Under multiplicative noise, relative noise is similar at all expression levels, so this reweighting does little harm. Under the other models, relative noise is highest in low-expression features, which uniform scaling upweights."*
- **Open questions for the user:**
  1. Do Methods show that projection is optimal in the exact RMSE metric (needed to say "lower bound")?
  2. Why are post-scaling shares missing for the four Normal seeds (2, 16, 19, 20)?
  3. Is there a saved oracle projection error for the *unscaled* SVD subspace (direct control for 1C)?
  4. Would replacing/supplementing 1F left with within-bin noise fraction before scaling show the mechanism more directly (since low-bin raw bars are too small to read)?

---

## 3. Independent Review — Codex GPT-6.3-Astra (Verbatim Summary)

**Verdict:** Major revision of the interpretation, with the overall narrative retained. Conclusions are stronger than Figure 1's comparisons support, while some of the figure's strongest evidence (1E–1F) is under-discussed.

- **Top 5 priorities:**
  1. Separate demonstrated effects from the proposed mechanism (do not claim Fig. 1 isolates Sinkhorn scaling as the cause of recovery failure or rules out optimization error).
  2. Make the contrasting redistribution of signal and noise in 1E and 1F (especially $\varnothing$ and `Mul` vs. `Normal`/`Poisson`/`NB`, and both halves of 1F) the central finding.
  3. Narrow the spectral interpretation in [P4] (distinguish spectral separation in 1D, subspace accuracy in 1C, and factor recovery in 1B; note the NB SNR $10^1$ counterexample).
  4. Define the comparison up front in [P1] (pipeline steps, all four noise models, noiseless control, nominal SNR matching global target variance while leaving cross-feature distribution free to differ).
  5. Qualify statements to the plotted regimes (error onset vs. low-SNR convergence, replicate variability near transitions, exceptions under `Mul`).
- **Suggested headings:** *"Uniform Sinkhorn scaling can concentrate noise in low-expression features"* or *"DualSimplex recovery depends on how noise varies with expression."*
- **Suggested closing bridge:** *"These findings motivate investigating whether alternative marginal weights can preserve signal structure across different noise models."*
- **Methods/Caption items to resolve:** Define factor normalization, permutation/scaling matching, projection geometry, signal–observation scale alignment, weights used in the variance decomposition, variance denominators, covariance treatment, expression-bin construction, incomplete clipped-normal runs, supplementary figure reference, and exact verified RMSE summaries.
