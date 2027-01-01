# Review of the Figure 5 TCGA-HNSC exploration (Codex GPT-6.3-Astra, 2026-12-24)

Verbatim. It reviewed the note before its rewrite; the replies are in `../20261224_fig5_tcga_hnsc.md`, section "Review".

**Verdict — retain the scaling trade-off, withdraw “three squamous programmes instead of one.”** Expression produces three biologically interpretable, overlapping squamous signatures in TCGA. The evidence for three independently reproducible programmes, or their exclusive recovery by Expression, is insufficient.

Paths below are relative to `artifact/20261224_fig5_tcga_hnsc/`. CSV row numbers include the header.

## Major findings

1. **The squamous comparison favours Expression.** D2 defines all three protein panels from Expression, fits multivariable regressions only for Expression, and compares Uniform using marginal correlations. Standardized regression coefficients also differ from the planned partial correlations (`00_plan.md:30`, `14_discriminate.R:10,17–22`). U7 already contains KRT13, MUC21, MAL and CRNN (`corners_k12.txt:116–119`). The subsequently added GTEx test supports withdrawing exclusivity. The weaker of the two partial correlations is 0.60 for Uniform versus 0.62 for Expression (`gtex_squamous.csv:51,65`). However, D5 permits the same corner to win both tests (`17_gtex_squamous.R:9`).

2. **CPTAC transfer changes the comparison.** The assumed inverse transformation and TCGA-derived gene lengths require documentation of CPTAC’s original RNA units (`12_cptac.R:5–8`). Uniform uses inverse mean expression instead of its fitted Sinkhorn weights (`12_cptac.R:19`, `../general_dual_simplex/R/dso-scaling.R:271–293,532–544`). NNLS has no convergence check. U2 is zero throughout the saved CPTAC transfer, consistent with its missing protein statistics (`out/20261224_fig5_hnsc/cptac_H.rds`, Uniform row 2; `cptac_validation.csv:15`). Weight choice matters substantially. U7’s normal mean changes from 0.204 to 0.397 under common Expression weights, approaching E9’s 0.441 (`normal_projection.csv:10,32,44`).

3. **Fitted “shares” can exceed one.** U6 reaches 1.24 and U10 reaches 1.01 (`corners_k12.txt:110,134`). The normalization preserves negative coefficients (`10_match.R:4`, `14_discriminate.R:4`). Describe these as fitted coordinates, distinguish them from nonnegative transferred proportions, and report negative-value prevalence.

4. **Clinical associations need correction.** Missing pathological stage is coded alongside early stage (`14_discriminate.R:28–29`, `sample_meta.csv:14,184`). Mutation calls ignore the MAF filter (`01_prepare.R:38–42`). One tumor (barcode removed) is NSD1-positive solely through an `oxog` call (`~/data/tcga_hnsc/maf_hnsc.tsv:43408`, `sample_meta.csv:184`). Recheck PASS-only mutations and missing-stage handling. The reported survival coefficients and FDRs agree with `corner_associations.csv:579,590`, but concern standardized **ranks** and in-sample associations.

## Numerical discrepancies and statistical limits

5. **Two numerical discrepancies.**

   - Note line 43 reports U9/U10 marker medians of 1.7/2.2 TPM. The stated marker rule gives **2.6/3.1** (`corners_k12.txt:128,134`, `09_annotate.R:17,22`). `16_summary.R:13` uses a different specificity ranking.
   - Note line 50’s 3% ceiling fails. Detected–Uniform totals approximately **3.043%** (`thinning_variance.csv:20–22`). Thinning uses reconstructed half-depth data across the original cohort (`02_subspace.R:20–35`). It cannot exclude sampling effects on individual corners.

6. **Selection and uncertainty.** The outlier calculation correctly measures squared singular-vector contributions, with common exclusions across scalings (`06_tumour_set.R:6–17`). However, exclusions disproportionately arise under Uniform (`dropped_tumours.csv:18–22`). Restoring tumours reduces U7/U9 agreement to 0.48/0.54 (`robustness.csv:9`). Genes undergo both whole-cohort and tumour filtering (`01_prepare.R:9–10`, `06_tumour_set.R:7`). Solver, starts and rank are otherwise matched. The paired bootstrap correctly reselects maxima, but holds fits and post-hoc choices fixed (`16_summary.R:9–10`). Treat intervals as exploratory. Cross-validation likewise learns projections before splitting (`07_validators_tumour.R:5,12–20`, `08_unbiased_scan.R:12–21`).

7. **Replication and novelty.** Squamous refit correlations are 0.37, 0.06 and 0.36 despite strong transferred protein support (`cptac_validation.csv:5,8,10`). Greedy assignment needlessly risks poor matches (`12_cptac.R:10,17`). Single-cell split-marker coherence supports signatures, not distinct populations (`sc_malignant_coherence.csv:5,8,10`). Prior work already identified squamous, cornified, HPV and interferon signatures (`~/data/kleverov2026/paper_repo/figures/s4_hnsc_further.Rmd:236–244`, commit `7113f89b454887cd29793c859ad67358c1da92d7`).

## Most informative next analyses

- Compare independently defined squamous protein modules using identical transfer weights, distinct-corner assignment and paired uncertainty for both scalings.
- Repeat the full fitting and selection procedure across patient resamples with and without exclusions, including corrected clinical labels.

**Evidence limits.** Remaining tabulated headline correlations and contrasts agree with the supplied tables. D1/D2 coefficients, the paired Wilcoxon result and within-cell cross-programme correlations lack saved numerical summaries. I opened no visual materials. No Figure 5 artwork was supplied. The exploration is untracked at manuscript HEAD `652e424e9c6acebfe66903237a25860f07e512ee`. Package inspection used GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`. No files changed or experiments run.
