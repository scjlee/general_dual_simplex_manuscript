# Review of the DREAM pilot by GPT-6.3 Astra (Codex), 2026-12-25

Verbatim final output. It refers to the report and tables before the fixes it led to (copy: `out/20261225_fig5_dream/before_review/`).

**Verdict — Prefer DREAM for Figure 5, with substantial revisions to the interpretation and one important scoring check.** The reversal with filtering is compelling. The proposed mechanism and practical recommendations go beyond the evidence.

### Findings by severity

1. **High — The estimated proportions depend on the scaling convention.** `fun.R:14–21` assigns the entire component mass \(M\) to \(H\). Under the README definitions, this recovers \(D_wH\) even with perfect reconstruction. Column normalization leaves component-specific weights that vary with scaling and gene selection. This can affect both RMSE and correlations after renormalization. The package offers a different convention for deconvolution (`../general_dual_simplex/R/dso-optimization-post-processing.R:16–30,76–101`). **This is my first reviewer objection.** Rescore the saved fits with common, truth-independent component calibration, such as the package’s least-squares convention after depth correction. Report nonpositive weights and whether the reversal survives. No solver refits are needed.

2. **High — “Need no gene filter” has a direct counterexample.** Removing the top 400 TPM-ranked genes improves Expression’s counts median error from 0.43 to 0.33, with improvement in every dataset. The combined filter improves Landa from 0.37 to 0.33 (`deconvolution_counts_and_sweep.csv`, counts/all, top400, low1top400). The published filter costs relatively little to omit. Equivalence remains untested. Counts are CPM, and gene selection uses TPM (`07_fit_counts.R:5–7`). Replace both “only” claims with “most sensitive to” and describe the tested filters.

3. **High — The noise decomposition cannot support the causal explanation.** `05_noise.R:7–10` uses different projections for the residual and total, then inflates residuals by a degrees-of-freedom correction. Expression’s abundant-gene residual alone reaches 113.2% of total variance in DS2 (`noise_by_bin.csv:388`). `11_noise_directions.R:5–9` uses another denominator. I verified the 16/16 ratio and 7/16 noise-share comparisons, but every filtered weakest-signal/strongest-residual ratio is below one. Say “higher ratio,” not “stands above.” Residuals include model misfit. Their expression dependence is consistent with Figure 3’s noise models and cannot identify them or establish why Uniform wins.

4. **Moderate — Chance and subspace calibration.** The subspace mapping is sound. The adjusted score assumes an intercept that the corrected space need not contain (`fun.R:7–9`). The independent centred analysis supports the reversal. `01b_size_factors.R:4–5` uses nonmitochondrial coding totals, unlike the truth-fitted procedure described in `00_plan.md:43`. Matching orientation is correct, but absolute correlation permits anticorrelation. The permutation baseline uses filtered Uniform TPM alone (`04_fit.R:11`). Recompute it per fitted condition before claiming near-chance performance. Leave-one-out measures stability with fixed gene sets, not prediction.

5. **Minor — Numerical corrections.** All 18 headline medians agree with the CSVs. The legacy package’s unfiltered in-vitro medians both round to **0.72**, not 0.73 (`published_package.csv`, all, seeds 1–2). Expression’s interval starts at −0.0031 (`contrasts.csv:9`). P2’s absolute median-error gap actually increases after reversal, from 0.078 to 0.157 (`contrasts.csv:2,5`). TPM fits use eight starts versus four for counts and sweep fits. Call the published filter a reconstruction given annotation-version uncertainty.

### Recommended Figure 5 message

**In DREAM mixtures, removing low-expression genes improved Uniform scaling most, whereas removing highly abundant genes improved Expression and Landa scaling most, reversing the relative accuracy of the methods under commonly used filters.**

DREAM connects Figures 1–4 directly to known proportions. TCGA remains valuable as a complementary biological application.

**Evidence inspected.** Opened the active PNGs for Figures 1–4 and `out/20261225_fig5_dream/pilot.png`. Inspected the report, plan, scripts, CSVs, independent recheck, TCGA report and supplied paper sources. The single-gene TPM percentage lacks a supporting CSV. The original package v1.0 implementation was unavailable for direct comparison.

Pilot files are uncommitted atop `652e424e9c6acebfe66903237a25860f07e512ee`. GeneralDualSimplex 0.49.0 `69f2b577787720e0595f7cd17d2318c22e84a67e`. DualSimplex 1.2 `089c982f8ea41e60365675c8e8013d095c3e5eaf`, lock `adeb3e06716eac5a5a698c84ac681346213cb0fe`.

## Second look by GPT-6.3 Astra (after the first fixes; summary by the Lead, not verbatim)

- Verdict at that point: not yet safe to report.
- Weight calibration and the new noise split: algebra correct. Raw-count H should have library size removed before matching. Fixed in `17_raw_counts.R`.
- `ds[k-1]` was the second-weakest signal value, not the weakest. Fixed in `11_noise_directions.R` (both now reported).
- Chance levels for raw counts were missing. Added.
- Wording ("must", "does nothing", equality, causal rRNA claim, ranges). Changed in the report.
- All 36 medians in the two main tables matched the CSVs. These last fixes were not reviewed again.
