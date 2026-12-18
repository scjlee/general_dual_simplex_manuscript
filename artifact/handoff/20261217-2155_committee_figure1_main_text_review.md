# Committee Review: Main Text Draft for Figure 1 (`result_figure1.pdf`)

- **Recipients:** Independent separate reviews from:
  - **Claude Opus 5.5** (`high`, profile `Advisor - Claude`)
  - **Codex GPT-6.3-Astra** (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_eae2eb8dafb28fa0`
- **Primary document under review:** `/home/paseo/.paseo/uploads/upload_302f0d3e-1d81-4e8c-9a84-451c80823307/result_figure1.pdf`
- **Visual and textual reference files (read-only):**
  - `figure/fig1/figure1.png` (the current Figure 1 artwork)
  - `figure/fig1/caption.md` (Figure 1 caption draft)
  - `README.md` (lines 90–115 for canonical manuscript mathematical notation)
  - `AGENTS.md` (evidence and writing rules)
- **Hard constraints (MUST OBEY):**
  - **Do NOT run any experiment.**
  - **Do NOT inspect or check any numbers from saved objects** (do NOT read any `.rds` files, data archives, or R plotting scripts to pull numbers). Evaluate the draft solely against the PDF itself, `figure/fig1/figure1.png`, `figure/fig1/caption.md`, and mathematical/statistical/writing principles.
  - **This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.**

---

## 1. Exact Transcription of `result_figure1.pdf` (Pages 1–2)

*(Please read the uploaded PDF directly if accessible; this transcription was verified against the rendered pages to preserve inline math symbols.)*

**Result**

***Sinkhorn scaling amplifies noise from low-expression features.***

**[P1]** To study how different noise models affect DualSimplex method, we simulate rank-3 noiseless data by the formula: $V^* = WH$. Columns of $W$ represent the expression profile of each component and columns of $H$ represent the mixing proportions of each sample (figure 1A, Method). Noise perturbation is then independently applied to each element of $V^*$ (Method). To calibrate perturbation strength between models, we select parameters such that all perturbed data have the same signal-to-noise ratio (SNR) (Method).

**[P2]** As expected, deconvolution errors of both $\hat{W}$ and $\hat{H}$ grow as the SNR decreases for all noise models (figure 1B). Interestingly, the error trend is largely affected by the noise models. Clipped normal noise decreases deconvolution accuracy even under negligible SNR $10^4$. In contrast, the DualSimplex method is most robust under the multiplicative noise. Even when SNR = 1, the deconvolution errors are still reasonable (mean RMSE: W=1.51 * $10^{-5}$, H=8.78 * $10^{-3}$). The damaging effects of Poisson and NB noises are in between clipped normal and multiplicative noise models, with NB noise being more tolerated.

**[P3]** By examining projected data, we observed that both simplex structures are disrupted under clipped-normal perturbation (supplementary figure 1). We therefore hypothesize that the deconvolution error stems from the projection step of the DualSimplex pipeline. We project ground truth $W$ and $H$ onto the subspace estimated from noisy data and calculate the projection error (figure 1C). The projection errors are at the same scale of deconvolution error. The trend of projection errors mirror the deconvolution errors, with clipped normal being the most damaging while multiplicative noise being the most tolerated. The result indicates the failure might come from optimizing in the wrong subspace but not the optimization algorithm itself.

**[P4]** Since DualSimplex uses singular value deconvolution (SVD) for subspace estimation, we examine how well the first k components separate signal from noise (figure 1D). Normalized singular values (Method) of our rank-3 signal reveal that the ratio between $\sigma_3$ and $\sigma_4$ are compressed by Sinkhorn scaling under noise perturbation. This result indicates SVD failed to separate true signals from the noise and thus failed to estimate proper subspaces for downstream optimization after Sinkhorn scaling.

**[P5]** Sinkhorn scaling enforces uniform row and column sums, making an original low-expression row (or column) being up-scaled and an original high-expression row (or column) being down-scaled. The different scaling directions could therefore have the opposite effect on the rows (or columns) having different original expressions, making them take different shares of total variance before and after scaling. To examine our speculation, we examine the variance share of each feature before and after scaling (figure 1E, Method). In all simulations, variance of each feature shows a clear expression dependent trend with high-expression features taking the most before scaling (figure 1E left). Low expression features, on the other hand, hold much more variance share after scaling. Under clipped normal, Poisson, and NB noise, lowest expression features have the most variance after scaling.

**[P6]** As shown in figures 1B to 1D, the negative effect of Sinkhorn scaling only appears with noise perturbation. One possible explanation is that the variance redistribution amplifies noise in low-expression features. To verify our hypothesis, we decompose each element to pure signal ($V^*_{ij}$) and noise ($\varepsilon_{ij} = V_{ij} - V^*_{ij}$) and then examine their variance separately (figure 1F, Method). Before scaling, perturbations generate expected noise distribution according to each model. The clipped normal noise has a near constant variance across expression bins, while the variance of Poisson, NB, and multiplicative noises show an expression dependent trend (figure 1F left). Such distribution difference explains why clipped normal noise causes most damage after Sinkhorn scaling. The up-scaling in low-expression features amplifies the original constant noise and makes it dominate total variance after scaling. In contrast, multiplicative noise introduces negligible noise into low-expression features and therefore does not mask the underlying signal after scaling.

---

## 2. Lead's Critical Feedback (Gemini 4 Neon)

### A. Factual, Mathematical, and Conceptual Errors (Must Fix)

1. **Inverted SNR phrasing [P2]:** `"even under negligible SNR 10^4"` reverses the meaning. SNR = $10^4$ is *very high* SNR (*negligible noise*, not negligible SNR).
2. **Wrong expansion of SVD [P4]:** `"singular value deconvolution (SVD)"` must be **singular value decomposition (SVD)**.
3. **Wrong/ambiguous singular-value ratio direction and conflation of Fig. 1D left vs. right [P4]:**
   - Fig. 1D has two distinct subpanels: **1D left** plots normalized singular values $\sigma_k$ ($k = 2 \dots 10$) at a fixed SNR ($10^1$) comparing raw (dashed) vs. scaled (solid), and **1D right** plots the fourth-to-third ratio $\sigma_4 / \sigma_3$ before vs. after scaling across all SNRs.
   - Saying `"Normalized singular values ... reveal that the ratio between σ3 and σ4 are compressed by Sinkhorn scaling under noise perturbation"` (a) conflates 1D left and 1D right (the ratio $\sigma_4/\sigma_3$ does not depend on the normalization in 1D left), (b) leaves direction ambiguous and mismatched with the plotted axis $\sigma_4 / \sigma_3$ (which *increases* toward 1 after scaling, closing the spectral gap), and (c) omits the crucial contrast across noise models and stages: **before scaling**, $\sigma_4/\sigma_3$ remains small across all models even at SNR = $10^0$, and **after scaling**, the gap collapses for `Normal`, `Poisson`, and `NB`, whereas `Mul` (and noiseless $\varnothing$) preserves the drop from $k = 3$ to $k = 4$.
4. **Overstatement of Fig. 1B vs. 1C magnitude and over-claim on the optimizer [P3]:**
   - `"The projection errors are at the same scale of deconvolution error"` overstates Fig. 1B vs. 1C visually: in intermediate and severe regimes, oracle projection error in 1C is substantially smaller than deconvolution error in 1B (e.g., `W` under `Normal` at SNR $10^2$ is $\sim 0.35 \times 10^{-4}$ in 1C vs. $\sim 2.0 \times 10^{-4}$ in 1B; `H` plateaus around $\sim 0.26$ in 1C vs. $\sim 0.48$ in 1B).
   - Likewise, `"the failure might come from optimizing in the wrong subspace but not the optimization algorithm itself"` over-claims: because 1C is strictly smaller than 1B, 1C does not rule out downstream optimization amplifying subspace distortion. Instead, **framing 1C as an oracle lower bound** makes the logic far stronger: even an oracle projection of ground-truth $W$ and $H$ onto the estimated rank-3 subspace already incurs large errors with the exact same noise-model hierarchy (`Normal > Poisson > NB > Mul`) and onset thresholds as deconvolution error—showing that subspace corruption alone imposes an unavoidable bottleneck before optimization begins.
5. **Inaccurate description of clipped-normal pre-scaling noise and missing scale/covariance caveats [P6]:**
   - Visually in **Fig. 1F left (`Before`)**, clipped normal noise is *not* flat/constant across expression bins (`h` is visibly taller than `l`, roughly ~4–5% in `h` vs. ~1–2% in `l`) because **clipping at zero reduces variance for low-expression features**. The true visual distinction in 1F left (`Before`) is that clipped normal still places a substantial fraction of noise variance in the mid and low bins, whereas Poisson, NB, and especially Mul concentrate nearly all pre-scaling noise in high-expression features.
   - Writing $\varepsilon_{ij} = V_{ij} - V^*_{ij}$ omits two subtleties (even if details live in Methods): (i) for count (`Poisson`, `NB`) and multiplicative (`Mul`) models, signal and observation must be aligned to a common scale before taking residuals; (ii) `caption.md` notes `"F omits covariance"` ($\mathrm{Var}(V) = \mathrm{Var}(V^*) + \mathrm{Var}(\varepsilon) + 2\mathrm{Cov}(V^*, \varepsilon)$), and after scaling, the *observed* matrix's Sinkhorn weights are applied to both $V^*$ and $\varepsilon$.

### B. Core Mechanistic and Logical Gaps

6. **Missing the unifying mean–variance scaling explanation (why the exact order is `Normal > Poisson > NB > Mul`, and why NB beats Poisson!) [P1, P2, P5, P6]:**
   - Currently, [P2] states `"with NB noise being more tolerated"` without explanation—which will strike biology readers as counterintuitive (NB is usually thought of as "noisier" than Poisson). And [P6] lumps Poisson, NB, and Mul together as `"expression dependent"`, leaving the reader wondering why Poisson and NB still collapse catastrophically after Sinkhorn scaling while Mul survives!
   - One crisp mechanistic insight unifies all six panels: across models, raw noise variance scales with expression $\mu$ as $\text{Normal} \propto \mu^0$ (before clipping), $\text{Poisson} \propto \mu^1$, $\text{NB} \propto \mu + \phi\mu^2$ (mixing linear and quadratic terms), and $\text{Mul} \propto \mu^2$. Because uniform Sinkhorn scaling multiplies a row with expression scale $\mu_i$ by roughly $\sim 1/\mu_i$, it multiplies that row's **variance** by $\sim 1/\mu_i^2$. Hence post-scaling noise variance scales roughly as $\mu_i^{-2}$ (Normal), $\mu_i^{-1}$ (Poisson), $c_1\mu_i^{-1} + c_2$ (NB), and $\mu_i^0$ (Mul). At matched global SNR, NB shifts part of the noise budget from the $\mu$ term into the scale-invariant $\mu^2$ overdispersion term—putting less noise into low-expression features than pure Poisson. (This also raises a referee question worth anticipating in one clause: NB's position depends on the balance between counting noise and overdispersion.)
7. **Abrupt transition from projection $\to$ SVD $\to$ Sinkhorn scaling [P1–P5]:**
   - The section heading leads with `"Sinkhorn scaling"`, yet [P1]–[P3] never mention Sinkhorn scaling or briefly describe the DualSimplex pipeline (Sinkhorn scaling to uniform row/column sums $\to$ SVD subspace estimation $\to$ simplex optimization). [P4] then abruptly mentions `"compressed by Sinkhorn scaling"` before [P5] explains what Sinkhorn scaling does. A 1–2 sentence pipeline summary in [P1] (matching Fig. 1A) fixes the narrative arc.
8. **Missing link from post-scaling feature variance (1E–1F) back to SVD failure (1D) [P5–P6]:**
   - [P5]–[P6] show that low-expression noise dominates total post-scaling variance, and stop without closing the loop to SVD: under uniform marginals, SVD operates on a scalar multiple of the Sinkhorn-scaled matrix and selects directions maximizing total variance, so once low-expression noise accounts for $\sim 80\text{--}98\%$ of variance, the top singular vectors align with low-expression noise rather than the rank-3 signal.
9. **Unsupported backward reference to noiseless control ($\varnothing$) [P2–P4, P6]:**
   - [P6] states `"As shown in figures 1B to 1D, the negative effect of Sinkhorn scaling only appears with noise perturbation"`, yet [P1]–[P4] never once mention the noiseless control ($\varnothing$, SNR = $\infty$) shown in Figs. 1B–1E!
10. **Why focus only on features (rows) in 1E–1F after introducing rows *and* columns in [P5]?**
    - [P5] discusses `"row (or column)"` in sentences 1–2, then switches silently to features only. Briefly noting that features span orders of magnitude in total expression (unlike balanced sample totals) motivates why feature up-scaling drives the effect.
11. **Missing takeaway/bridge sentence at the end of [P6]:**
    - The section ends abruptly on multiplicative noise without summarizing the core implication for the rest of the paper (uniform Sinkhorn scaling implicitly matches multiplicative noise and fails whenever noise includes sub-quadratic variance components, motivating noise-aware / general marginal scaling).

### C. Missing Subpanel Coverage, Missing Context, and Figure–Text Mismatches

12. **Unreferenced subpanels carrying the strongest visual evidence:**
    - **Fig. 1E right** (binned variance shares `Before` vs. `After`) is never cited! Moreover, [P5] blurs the crucial distinction shown in 1E right: under $\varnothing$ and `Mul`, Sinkhorn scaling redistributes variance relatively *evenly* across `high`/`mid`/`low` bins, whereas under `Normal`, `Poisson`, and `NB`, the `low` bin swallows almost all variance ($\sim 85\text{--}98\%$).
    - **Fig. 1F right** (total Signal vs. Noise variance share `Before` vs. `After`) is never cited, nor is **Fig. 1F left (`After`)** described systematically! Yet 1F right is the cleanest visual punchline of the entire figure: all four models start matched at $\sim 91\%$ signal / $\sim 9\%$ noise before scaling, and diverge sharply after scaling (noise jumps to $\sim 98\%$ for Normal, $\sim 90\%$ for Poisson, $\sim 80\%$ for NB, while staying $\sim 5\%$ for Mul).
13. **Fixed SNR = $10^1$ never stated for Figs. 1D left, 1E, and 1F:**
    - A reader cannot tell from the text which SNR slice from the 5-level sweep ($10^4 \dots 10^0$) is plotted in 1D left, 1E, and 1F.
14. **Missing essential setup details in [P1]:**
    - The four noise models (`Normal`, `Poisson`, `NB`, `Mul`) and noiseless control ($\varnothing$) are not introduced in [P1], yet are referenced immediately in [P2]. **`NB` is never spelled out** as negative binomial.
    - Basic simulation context (approximate scale of $m$ features, $n$ samples, number of replicates, SNR range $\infty, 10^4\text{--}10^0$, and **nominal** SNR definition) and a citation for DualSimplex (Fig. 1A cites Kleverov and Aladyeva (2026)) are absent.
    - Because $W$ column normalization and feature count $m$ are unstated, the bare number `"mean RMSE: W=1.51 * 10^-5, H=8.78 * 10^-3"` in [P2] lacks interpretable scale—and `"still reasonable"` is vague without comparing against the failure plateau (e.g., $>10\times$ larger for $W$ and $>50\times$ larger for $H$ under Normal/Poisson/NB at SNR = $10^0$). *(Note: exact reported RMSE values are NOT checked against saved objects in this review and should be verified in a later pass.)*
15. **Check `(supplementary figure 1)` cross-reference [P3]:**
    - Confirm whether Supplementary Fig. 1 exists and matches the manuscript's supplementary numbering convention (note `figure/fig2S` exists in the repo). Also confirm whether `Normal` in 1E–F having 16/20 complete runs (noted in `caption.md`) needs any mention or stays in Caption/Methods.

### D. Writing, Notation, and Style Issues

- **Heading & section style:** `Result` $\to$ `Results`; consider tightening the subsection title slightly if desired (e.g., clarifying that noise amplification occurs under non-multiplicative noise, or keeping it punchy if paired with a nuanced opening/closing sentence).
- **Tense inconsistency:** Jumps between present (`we simulate`, `we hypothesize`, `we project`, `we examine`, `we decompose`) and past (`we observed`, `SVD failed`). Use consistent past tense for experiments/observations and present tense for general method properties and what figures show.
- **Formatting & figure references:** Standardize `(figure 1A, Method)` $\to$ `(Fig. 1A; Methods)` (plural `Methods`, consistent capitalization, explicit `Fig. 1D, left/right`, `Fig. 1E, left/right`, `Fig. 1F, left/right`). Standardize `clipped normal` vs. `clipped-normal`; match figure labels (`Normal`, `Poisson`, `NB`, `Mul`, $\varnothing$, `SNR = 10^0` vs. `SNR = 1`). Use `×` not `*` in scientific notation (`1.51 × 10^-5`), italicize math variables (`first k components`, `W`, `H`, $\hat{W}$, $\hat{H}$).
- **Grammar & phrasing fixes:**
  - [P1] `"affect DualSimplex method"` $\to$ `"affect the DualSimplex method"`; drop `"by the formula:"`.
  - [P2] `"under the multiplicative noise"` $\to$ `"under multiplicative noise"`; `"NB noises"` $\to$ `"NB noise"`.
  - [P3] `"at the same scale of"` $\to$ fix both wording and claim; `"trend of projection errors mirror"` $\to$ `"mirrors"`; `"while multiplicative noise being"` $\to$ ungrammatical.
  - [P4] `"ratio between σ3 and σ4 are"` $\to$ subject–verb disagreement (`is`) plus ratio-direction fix.
  - [P5] `"making an original low-expression row (or column) being up-scaled"` $\to$ ungrammatical; `"To examine our speculation, we examine"` $\to$ repetitive/informal; hyphenate `"expression-dependent"`, `"low-expression"`; add article `"the lowest-expression features"`.
  - [P6] `"To verify our hypothesis"` $\to$ `"To test this hypothesis"`; `"decompose each element to"` $\to$ `"decompose each entry into"`; `"causes most damage"` $\to$ `"causes the most damage"`.

---

## 3. Your Task (Independent Separate Critical Review)

Please provide your **own independent, thorough critical review** of the user's Figure 1 main text (`result_figure1.pdf`) against `figure/fig1/figure1.png` and `figure/fig1/caption.md`. Structure your response clearly around:

1. **Overall Verdict & Top Structural Assessment:** How strong is the scientific narrative as currently drafted, and what are the 3–5 highest-leverage issues to fix first?
2. **Independent Critique of `result_figure1.pdf` (paragraph-by-paragraph or thematic):**
   - Scientific accuracy, statistical/mathematical rigor, and causal wording (`AGENTS.md` standards).
   - Alignment between text and `figure/fig1/figure1.png` + `figure/fig1/caption.md` (note any discrepancies, omitted findings, or visual nuances).
   - Narrative flow, framing, and reader comprehension (especially for a computational biology / bioinformatics journal audience).
   - Key writing/clarity/notation issues.
3. **Critical Audit of Lead's Feedback (Section 2 above):**
   - Which points in the Lead's feedback are most important and sound?
   - Where do you **disagree**, think the Lead **over-reached / over-complicated**, or think a different framing is better?
   - What **did the Lead miss**?
4. **Concrete Revision Guidance:** Prioritized revision checklist (and, if helpful, targeted rewrite suggestions for the trickiest sentences or paragraphs).

**Reminder of hard constraints:**
- Do NOT run any experiment.
- Do NOT inspect or check any numbers from saved objects (`.rds` files, data archives, or plotting scripts).
- This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
