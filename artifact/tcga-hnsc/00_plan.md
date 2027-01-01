# Figure 5 exploration: plan written before any scaling comparison (2026-12-24)

Question: on TCGA-HNSC, what does GDS recover, and what does Expression recover that Uniform (original DualSimplex sums) does not, and the reverse?

## Inputs
- Expression: the matrix used by Kleverov et al. 2026 (`HNSC.Rda`, linear TPM, 548 samples: 502 primary, 2 metastases, 44 normal).
- Gene sets: **curated** = genes kept in their Additional file 3, Table S1; **expressed** = protein-coding, not mitochondrial, TPM >= 1 in >= 10% of samples; **detected** = protein-coding, not mitochondrial, TPM > 0 in >= 20% of samples.
- Scalings: Uniform, Expression, Landa (as Fig. 3). Same genes, samples, k, solver, starts for all.

## Tests (both directions, all reported)
1. Share of Z variance by expression bin, and its technical part, from binomial thinning of raw counts into two halves (real-data version of Fig. 1E-F / 3A-B).
2. Subspace reproducibility for k = 2..20: between thinned halves (same tumours), and between disjoint patient halves (gene side).
3. Outside validators, tumours only, cross-validated prediction from the k-1 subspace coordinates (needs no vertex fit):
   DNA purity (ABSOLUTE), DNA-methylation leukocyte fraction, HPV status, TCR read count, 11q13 (CCND1) and 3q (SOX2/TP63) copy number, NFE2L2/KEAP1/CUL3 mutation, CASP8, HRAS, NSD1 mutation, TCGA mRNA subtype (expression-derived, so weaker evidence), grade, subsite.
4. Fit at k = 9 (their k) with the positivity solver, many random starts; name components from single-cell markers and gene sets by the same rule for each scaling.
5. "Found by one scaling only": R2 of each component's H from the other scaling's subspace at the same k and at k = 20.

## What would count against Expression
Uniform predicts the validators as well or better; Expression components unstable across starts or patient halves; components of Expression that only reflect a few very abundant genes; components recovered by Uniform at the same k.
Thu Dec 24 06:01:42 AM UTC 2026

## Added after the TCGA fits, before opening CPTAC (2026-12-24, written shortly before 12_cptac.R, file time 07:08 UTC)
Fixed: 490 tumours, 14,245 expressed genes, k = 12, Expression and Uniform fits. Independent cohort: CPTAC HNSCC (LinkedOmics), RNA and proteome.
- A. Refit each scaling from scratch on CPTAC RNA at k = 12. A corner "replicates" if its best one-to-one match has gene-specificity correlation >= 0.5 over the shared genes.
- B. Transfer the TCGA profiles without refitting (non-negative least squares). A corner has protein support if its share correlates with the mean abundance of its 100 marker proteins (rho > 0, BH FDR < 0.05).
- C. The claims "interferon corner", "three squamous corners" and "invasive-edge corner" need A or B in CPTAC, plus coherent markers in single cells. Otherwise they are reported as not replicated.

## Added after seeing the CPTAC support, before the discriminant tests (2026-12-24, between 07:09 and 07:11 UTC by file times)
- D1. Interferon versus infiltration: in CPTAC, regress each immune-type corner (Expression 5, Uniform 4) on an interferon protein score (Hallmark IFN-alpha) and a leukocyte protein score together. Claim "Expression's corner is interferon, Uniform's is infiltration" needs opposite dominance; in TCGA the same with DNA-methylation leukocyte fraction.
- D2. Three squamous programmes: each corner must track its own marker proteins better than the other two corners' proteins (partial correlation), otherwise merge them in the text.
- D3. Normal mucosa (44 TCGA normals, not used in the fit) projected on the TCGA profiles: which squamous corner do they use?
- D4. All corners of both scalings against mutations, copy number, HPV, subsite and survival, BH-corrected over the whole table.

## Added after the review request was sent, before running (17_gtex_squamous.R)
- D5. D2 uses Expression's own marker genes, which favours Expression. Outside definition: healthy GTEx skin versus oesophagus mucosa (100 genes each, highest fold change, expressed in both the cohort and the tissue). For each scaling at every k = 5..18, take the corner that best follows each set after adjusting for the other. If Uniform separates the two sets as well as Expression, the "Uniform merges them" claim is dropped.
- Result of D5: Uniform separates the two sets as well as Expression at k = 12, so "Uniform merges them" is dropped.
- D6 (before running 18_symmetric.R): repeat the normal-tissue test (D3) with the Uniform profiles, and test interferon in CPTAC proteins as best corner per scaling after adjusting for leukocyte proteins. "Expression only" is dropped for either one if Uniform does as well.
- Result of D6: "Expression only" is dropped for both. Uniform also separates normal tissue (U7), and the interferon-protein difference in CPTAC includes zero.

## Added after the review by Codex GPT-6.3-Astra
- 20_review_fixes.R and 21_cptac_units.R rerun the points it raised: PASS-only mutations, missing stage, matched transfer weights, two different corners in D5, negative shares, CPTAC RNA units. Results are in ../20261224_fig5_tcga_hnsc.md, section "Review".

## Added on user request, before the runs (22_filter_sets.R, 23_cd_pilot.R, 24_cd_fit.R, 25_cd_compare.R)
Question: is the published result owed to the ad hoc filtering? What remains if only non-expressed coding genes are removed?
- Only solver: the package's `coordinate_descent` (port of the original DualSimplex solver), linked start `random_invertible`. No other optimiser: no positivity fits and no non-negative transfer in this part.
- Gene sets: **paper** (4,326 published genes) and **coding** (all coding genes, mitochondrial and ribosomal included, TPM >= 1 in >= 10% of the 548 samples).
- Sample sets: **535** (rebuilt from the counts in Table S2: 2 samples by distance to the centre, then 5 and 6 by distance to the plane; the names are not published), **548** (all), **502** primary tumours, **490** (our earlier set).
- Runs (planned): paper/535, paper/548, coding/535, coding/548, coding/502, coding/490; Uniform and Expression; k = 9 and 12; 12 starts.
- Solver settings are chosen on fit criteria only (link error, components with zero mass, negative entries, agreement of starts), not on biology.
- Reported for each run: axes dominated by one sample or gene, zero-mass components, agreement of starts, the nine published signatures, and best corner per outside readout on the shared tumours.
- "Filtering explains the result" is supported if paper/535 recovers clearly more signatures and readouts than coding/548; the 2 x 2 (genes by samples) shows which filter matters.
- Setting chosen from the pilot (cd_pilot.csv, cd_pilot_random_invertible.csv) before any biology was looked at: the published start (`select_x`, ported) and schedule (650 updates with penalty weight 1, then 20,000 with 0.01). The planned `random_invertible` start is dropped: it left almost half of the weight of W negative.
- Reduced from 12 to 8 starts (6 at k = 18) for time. k = 18 added for coding/548 and coding/502, to see whether more corners make up for axes lost to single samples.
- Result: see "Does the published result depend on ad hoc filtering?" in ../20261224_fig5_tcga_hnsc.md. 26_cd_proteins.R was added after the comparison, to replace the non-negative transfer.

## Stability sweep, written before any sweep fit (2026-12-25 18:35 UTC)
User request (2026-12-25): stratified splits, redrawn if a class (sex included) is heavily imbalanced; k = 12 to 18; singular values normalised as in Figures 1 and 3; Uniform and Expression; gene filters published / all / by expression; stability first, biology in a separate report validated in the cohort Kleverov et al. used (GSE181919); at most 8 processes.
- Tumours: the 502 primary tumours in every condition, so only the genes differ between filters. Published = genes kept in their Table S1; all = every gene of their matrix seen in >= 5 of the fitted tumours, non-coding included; expressed = protein-coding with TPM >= 1 in >= 10% of the 548 samples.
- Splits: 5 half splits, stratified by HPV status and site. A draw is rejected if sex, age, stage IV, node-positive or grade 3-4 differs between halves by a standardised difference above 0.1.
- Fits: coordinate_descent, start and schedule as before. 8 starts on all tumours, 3 per half. Published and expressed at every k from 12 to 18; all genes at k = 12, 15, 18 (about five times slower).
- Main measure: number of corners reproduced between the two halves (one-to-one match of centred log profiles, r >= 0.5), always computed on the genes shared by the three filters. Lost corners (mass < 1e-3) count as not reproduced. The correlations of non-matching pairs show the chance level.
- Without the solver: number of shared dimensions between halves, sum of squared canonical correlations of axes 2..k, for k = 2 to 30.
- Rule for k, applied to the expressed genes and to each choice of sums separately: the smallest k whose mean number of reproduced corners is within one standard error (over splits, at the best k) of the maximum. Then check that the best full fit has no lost corner and that at least 4 of 8 starts agree with it; if not, report that the rule's k fails the check. If the rule returns 12, the answer is "12 or fewer", because the sweep starts there.
- The biology report uses the k chosen for Expression, for both choices of sums. No biological readout enters the choice.
- Known bias: 12 and 18 were already looked at for biology (k = 12 and 18, Uniform; k = 12, Expression), so the choice is not blind.

## Biology report, criteria written while the sweep was running and before any corner of it was opened (2026-12-25 18:50 UTC)
- Fit: 502 tumours, expressed genes, k from the stability report, Expression (main) and Uniform (comparison), 12 starts each. Markers: 100 genes with the highest fold change over the next corner (the rule of Kleverov et al.).
- Validation cohort: GSE181919 (Choi et al. 2023, 54,239 cells, 37 samples), as in Kleverov et al. Marker sets are scored per cell against expression-matched control genes (the Seurat module score they used).
- Cell-type corner: supported if the best cell type separates from the other cells with AUC >= 0.7, and its mean score is the highest of all cell types in at least 80% of the samples holding >= 20 cells of it and of at least two other types.
- Tumour programme (best type malignant or epithelial): also needs coherent markers inside malignant cells: mean pairwise correlation of the markers within a tumour sample above 95% of 200 expression-matched random sets, in at least half of the samples with >= 100 malignant cells.
- Failing a criterion is reported as "not supported", not removed. Kleverov's own readout (mean of the 1,000 highest cells per type) is shown next to it.
- CPTAC proteins are a second, bulk check, as in the earlier report.
- These single cells were used on 2026-12-24 to name corners of earlier fits, so the check is outside the TCGA fit but not blind.

- Changed on user request while the sweep was running (2026-12-25 18:55 UTC): the filter 'all genes' is dropped. No fit of it had been run in the sweep.
- Shortened on user request (2026-12-25 19:01 UTC), before any sweep result was looked at: k = 12, 14, 16, 18; 4 starts on all tumours, 2 per half; published and expressed genes only. The start check becomes 2 of 4. Everything else, the rule for k included, is unchanged.

## Result of the rule, and a fallback chosen after seeing the sweep (2026-12-25 20:07 UTC)
- The rule gives k = 18 for Expression on the expressed genes, and k = 18 FAILS the check: the best of 4 starts has three lost corners. For Uniform it gives k = 14, which passes.
- No fallback had been fixed. Chosen now, before any biology of this sweep was opened: the k of the sweep that passes the check for Expression. That is only k = 12 (no lost corner, 3 of 4 starts agree; 14 and 16: 1 of 4). The biology report uses k = 12 for both choices of sums.

## Informative-gene filter and UMAPs, written before the fits (2026-12-25 20:32 UTC)
User request: remove non-informative genes (ribosomal, mitochondrial and others) with the user's regex, first at k = 12 and 18; UMAPs of genes and tumours as in Kleverov et al.
- Filter "informative": the expressed coding genes minus the regex matches. 14 accidental matches are kept (ten RPS6K kinases, MORF4L1, MORF4L2, IGHMBP2, IGLON5). Nuclear-encoded respiratory-chain genes (NDUF*, COX*, UQCR*, ATP5*; 78 genes) are not in the regex and stay in.
- Same 502 tumours, splits, starts (4 and 2), solver, thresholds as the stability sweep. Published and expressed fits are re-scored on the genes shared by all three filters, so the counts are comparable.
- Questions: do the ribosomal and mitochondrial corners disappear; do more corners return in the other half; do the six supported Expression corners stay; do starts agree better at k = 18.
- UMAP: as in the DualSimplex package (uwot, dimensions 2 to k, 10 neighbours, seed 4; corners placed with umap_transform).

## Filtering strategy for Expression sums, written before testing any candidate (2026-12-25 21:59 UTC)
Seen beforehand (new filter, k = 12): FDCSP holds 22 to 34% of axes 3, 4 and 5, FABP4 27 to 47% of axes 7 and 9; corner 5 has 65 of 100 markers on the housekeeping list of Kleverov et al. and follows the plate.
Two problems, two filters, tested alone and together on top of the user's regex filter:
- Dominant genes: remove a gene if it holds more than 20% of any axis 2 to 12; rescale; repeat until none is left. Also 10% as a sensitivity check.
- Housekeeping genes: (a) the list of Kleverov et al.; (b) low variability: keep the 5,000 genes with the highest variance over the mean-variance trend. (a) and (b) are alternatives.
Without the solver, k = 12: effective number of genes per axis, largest part of one gene, plate R2 per axis, dimensions shared by the halves (same five splits).
With the solver (k = 12, Expression, 4 starts and 2 per half, at most 6 processes): the regex filter alone (done), plus dominant genes, plus dominant genes and the better housekeeping filter.
A strategy is preferred if (1) no corner is carried by one or two genes: at least 10 genes on the ray (cosine > 0.8 with the corner, more than half way out); (2) no corner has a plate R2 above 0.15; (3) reproduced corners do not fall by more than one standard error; (4) the supported corners stay: basal edge, T cell, epidermal, fibroblast, mucosal, muscle, NRF2. If several pass, the one that removes fewest genes.

- Result at k = 12: no candidate passes all criteria; "dominant + housekeeping" comes closest (one corner with a short ray, one with plate R2 0.19). Added after seeing this: the same filter at k = 9, 10 and 11, same criteria.
- Result at k = 9 to 11: the technical corner returns without the housekeeping genes (k = 10, plate R2 0.29). Added after seeing this: the "dominant" filter at k = 10 and 11, same criteria.

## 99.9% distance filter at k = 8, 12 and 16, written before fitting (2026-12-25 23:57 UTC)
- Genes: regex filter, then one pass of the user's filter (distance to zero or to the plane above the 99.9% quantile, k = 10, all tumours): 26 genes removed, 13,943 left. The same genes for all three k. Checked before fitting: after this pass no gene holds more than 20% of a dimension at k = 8, 12 or 16, so no second pass. At k = 16 one tumour holds 48% of one dimension; it stays in.
- Expression sums, same 502 tumours, splits, solver and thresholds. 8 starts on all tumours (4 before; only 2 of 4 agreed at k = 10), 2 per half. 84 fits, at most 6 processes.
- Rule: the largest k with (1) no lost corner, (2) at least 10 genes on every ray, (3) all seven supported corners found in at least 4 of 5 splits, (4) at least 4 of 8 starts agreeing with the best. If none passes, report which condition fails and do not choose by the rule.
- Reported, not part of the rule: reproduced corners, plate R2, RIN correlation, cell types in GSE181919. The technical corner is expected at every k. Not a like-for-like comparison with the earlier fits in starts agreeing (8 instead of 4).
- Result: only k = 8 passes. k = 12 fails on two short rays (9 and 3 genes), 3 of 8 starts, and the NRF2 corner (a labelling error: the label lands on the HPV corner). k = 16 fails on the same three conditions. Added after seeing this: AUC of each corner for NRF2 pathway mutations and HPV; k = 12 separates the two, k = 8 does not.

## 99.9% distance filter computed at each k's own value, k = 9 to 13, written before fitting (2026-12-26 00:33 UTC, corrected)
- User rule: the filter always runs at the k of the fit. This replaces the previous sweep, which used the k = 10 genes for k = 8, 12 and 16.
- Per k: project all tumours, one pass of the filter, project again, fit. Both halves use the genes of the full data. Checked before fitting: after one pass the largest part of one gene on a dimension is 16%, no isolated gene; no second pass. k = 9 and 10 remove the same 26 genes.
- Expression sums, same splits, solver and thresholds; 8 starts on all tumours, 2 per half; 140 fits, 7 processes.
- Rule, k passes with: (1) no lost corner; (2) at least 10 genes on every ray; (3) all seven supported corners found in at least 4 of 5 splits, where the NRF2 corner is the one with most of NQO1, AKR1C1, GCLM and TXNRD1; (4) at least 4 of 8 starts agreeing with the best; (5) an NRF2 corner separate from HPV: AUC for NRF2 pathway mutations at least 0.75 and for HPV below 0.6. Choice: the smallest k that passes. Condition 5 and its limits were set after seeing the previous sweep (k = 12: 0.82 and 0.50).
- If none passes: report which condition fails at each k; the user decides.
- Result: no k passes. k = 9 and 10 fail only condition 5 (NRF2 and HPV in one corner). k = 11 and 12 fail on rays (1 and 2 short) and starts (3 of 8); k = 13 on a lost corner and rays (2 short). Suggested to the user after seeing this: k = 12.

## Isolation check on the 99.9% distance filter, k = 12, written before fitting (2026-12-26 01:15 UTC, corrected)
- Reason: at k >= 11 the filter removes the 7 farthest gland genes, and the gland corner is then found in 0 of 5 splits (2 to 4 of 5 with other filters that keep these genes).
- Rule: a gene flagged only by its distance to zero stays if at least 10 other genes point in its direction (cosine > 0.8 in dimensions 2 to k, more than half as far out). Genes flagged by the distance to the plane, or by both, are removed as before.
- Seen before fitting: neighbours are 0 or 1 for FABP4, FDCSP and ODAM and 13 to 116 for the 9 genes that stay (PRB3, MUC5B, BPIFB2, BPIFB1, MSMB, TFF3, PRH2, PYGM, MYH8). 17 genes removed. The limit of 10 was proposed before counting.
- Fits: k = 12, same splits, 8 starts on all tumours, 2 per half, 28 fits, 7 processes.
- Success: the gland corner (highest BPIFB1) is found in at least 4 of 5 splits, and NRF2, HPV and the supported corners are still found in at least 4. The five conditions of the k = 9 to 13 sweep are reported again; the short rays (technical corner, S100A7 corner) are expected to stay.
- Result: gland corner found in 4 of 5 splits (0 before), but the HPV corner in 3 of 5 (5 before), so the success criteria were not all met. One of the two failed splits is a solver failure (both starts lost corners). 5 of 8 starts agree; the short rays stay, as expected.

## Biology with the plain 99.9% filter, k = 12 and 13, written before running (2026-12-26 01:31 UTC, corrected)
- User choice: plain quantile filter at the k of the fit, k = 12 and 13, biology before more starts. Expression sums. The stored best of 8 starts is used; nothing is refitted. The best k = 13 fit has one lost corner, so 12 corners are described.
- Same criteria as the first biology report: cell type (AUC >= 0.7, highest in at least 80% of samples), coherence within malignant cells for tumour programmes, CPTAC protein, TCGA readouts. A corner counts when it is found in at least 4 of 5 splits and supported in GSE181919.
- Two tests of the new corners outside TCGA, not looked at before for these fits: (1) HPV corner: its marker score in malignant cells is higher in HPV+ than in HPV- samples of GSE181919 (one mean per sample, Wilcoxon, one-sided p < 0.05); (2) NRF2 corner: its share is higher in CPTAC tumours with a mutation in NFE2L2, KEAP1 or CUL3 (AUC >= 0.7 and one-sided p < 0.05). For both, the predicted corner should also rank first among the corners.
- Known beforehand: GSE181919 and CPTAC were used to describe corners of earlier fits, so these tests are outside TCGA but not blind.
- Result: both tests passed at both k. HPV corner AUC 0.93 (k = 12) and 0.88 (k = 13) in GSE181919; NRF2 corner AUC 0.79 and 0.79 in CPTAC; each ranks first. Both corners fail the cell-type criterion. Seven (k = 12) and six (k = 13) corners are stable and supported.

## Uniform sums at k = 12 and 13, written before fitting (2026-12-26 01:46 UTC, corrected)
- Same as Expression at k = 12 and 13: regex filter, one pass of the 99.9% filter with the distances of Uniform itself at the k of the fit (28 genes removed), same tumours, splits, solver, 8 starts on all tumours and 2 per half. 56 fits, 7 processes.
- Seen before fitting: FABP4 and ODAM are removed, FDCSP is not (not far from zero with Uniform). After the pass no gene holds more than 8% of a dimension; a small group (ORM2, PLA2G2A, LBP, SUSD2) lies farthest from zero. No second pass.
- Comparison at equal k: (1) reproduced corners, corners in at least 4 of 5 splits, starts agreeing; (2) corners that are stable and supported in GSE181919; (3) the HPV test (GSE181919) and the NRF2 test (CPTAC), same criteria; (4) best corner for each TCGA readout.
- A corner is called specific to one choice of sums only if, at both k, it is found in at least 4 of 5 splits there, and the closest corner of the other choice (Spearman correlation of the shares) has r < 0.5 or is found in fewer than 4 splits. This is tested in both directions.
- Not a test of each method at its own best k: k = 12 was chosen on Expression fits. An earlier sweep gave k = 14 for Uniform.
- Result: most programmes are found by both. Specific to Expression: mucosal and S100A7 corners. Specific to Uniform: NR5A1 corner (hypomethylated subtype, NSD1) and gland corner. NRF2 test passed by both. HPV test: passed with Expression; with Uniform p < 0.05 but not ranked first, so not met. The NSD1 check in CPTAC was added after seeing the results. Reports: `261226_TCGA-HNSC_uniform_k12-k13.Rmd`, `261226_TCGA-HNSC_biology_uniform.Rmd`.

## Landa sums at k = 12 and 13, written before fitting (2026-12-26 02:14 UTC, corrected)
- User request. Same as Uniform and Expression: regex filter, one pass of the 99.9% filter with Landa's own distances at the k of the fit (26 genes at both k, 23 and 22 shared with Expression), same tumours, splits, solver, 8 starts on all tumours and 2 per half. 56 fits, 7 processes. `ScaleDSO(type = "Landa")`, GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`.
- Seen before fitting: Sinkhorn converged. Tumour subspace of the first 12 dimensions: mean squared cosine 0.99 with Expression, 0.25 with Uniform (k = 13: 0.93 and 0.24). Gene sums are almost those of Expression (r = 0.999 on the log scale); tumour sums differ more (r = 0.66, range 0.31 to 3.42 of the mean against 0.50 to 1.22). The gland genes BPIFB1, MSMB, MUC5B, PRB3, PRH2 and TFF3 are removed, as with Expression.
- Prediction: Landa gives the corners of Expression (closest corner r >= 0.8 for every corner found in at least 4 of 5 splits, except perhaps the S100A7 corner), including the mucosal corner; no corner for the hypomethylated subtype and NSD1; no stable gland corner.
- Same comparison, same rule for "specific" (each pair of sums), same HPV and NRF2 tests; NSD1 in CPTAC is now a planned readout, with the prediction that no Landa corner ranks as high as the Uniform one.
- Limit known beforehand: Landa's variance argument is for Poisson counts. The input here is TPM, so Landa is only a choice of row and column sums, not a noise model.
- Result: prediction partly failed. Held: mucosal corner present, no corner for the hypomethylated subtype, gland corner not stable, all but one stable corner with r >= 0.8 to Expression. Failed: corner 6 at k = 12 (CYP1A1/SPRR2) has r = 0.72; and in CPTAC the unstable Landa gland corner (k = 13) follows NSD1 about as well (AUC 0.73) as the Uniform corner (0.74). HPV and NRF2 tests passed at both k. Solver less steady: 2 of 8 starts at k = 12. Reports: `261226_TCGA-HNSC_landa_k12-k13.Rmd`, `261226_TCGA-HNSC_biology_landa.Rmd`.

## Correction of times and results of the committee review (2026-12-26)
- The five times marked "corrected" had been typed by hand and were 2 to 14 minutes late, so the first fits looked older than their plans. They now follow the session log, which shows each plan written in the same command that started its fits, before them.
- Committee (GPT-6.3 Astra, Gemini 4 Neon): the gland corner is not specific to Uniform, and the data do not support Expression as the better choice. See `artifact/handoff/20261226_committee_fig5_sums_response.md`.

## Common gene set for Expression and Uniform, biology only, written before fitting (2026-12-26 03:12 UTC)
- User decision: test the biology first; half-splits are decided afterwards. So nothing here can be called stable or specific.
- Gene set per k: regex filter, then a gene is removed if the 99.9% filter of Expression or of Uniform flags it at that k (one pass, each with its own distances). The same genes go into both fits.
- Fits: all 502 tumours, 8 starts; Expression at k = 12 and 13, Uniform at k = 12, 13 and 14; 40 fits, 7 processes. Best start by loss. Uniform at k = 14 asks whether a further corner gives Uniform the mucosal programme.
- Closest corner of the other sums, by Spearman correlation of the shares: r >= 0.8 shared, 0.5 to 0.8 partly shared, below 0.5 not found.
- Readouts: for each TCGA readout the highest correlation over all corners, Uniform minus Expression, with a paired bootstrap over tumours in which the best corner is chosen again in every draw (1,000 draws). The HPV and NRF2 tests are unchanged; NSD1 in CPTAC is reported with both weights (1/sqrt(mean) and 1/mean).
- Expected if the sums cause the differences: Uniform has no corner with r >= 0.8 to the mucosal corner of Expression; Expression has none with r >= 0.5 to the NR5A1 corner of Uniform; leukocytes, T-cell receptor reads and the hypomethylated subtype favour Uniform and NRF2 mutations favour Expression, with intervals that exclude zero at k = 12 and 13. The gland corner is expected to be weak or absent in both.
- If these differences shrink to nothing, the earlier ones came from the gene filter and the message has to change.
- Result: the differences remain on the common gene set. Mucosal corner of Expression: closest Uniform r = 0.44, 0.50, 0.51 (k = 12, 13, 14). NR5A1 corner of Uniform: closest Expression r = 0.36, 0.30, 0.40. The planned intervals (leukocytes, T-cell receptor reads, hypomethylated subtype, NRF2) exclude zero at k = 12 and 13. Failed expectation: the gland corner is present in all five fits. Report: `261226_TCGA-HNSC_common-genes.Rmd`. Half-splits: open, user decides.

## Half-splits on the common gene set, k = 12, written before fitting (2026-12-26 04:02 UTC)
- User request. Expression and Uniform, the 13,934 common genes at k = 12, the same five stratified half splits, 4 starts per half, best by loss; 80 fits, 7 processes. The gene set still comes from all tumours.
- Same rule as before: a corner of the fit on all tumours is found in a split if its matched centred-log profile has r >= 0.5 in both halves; stable means at least 4 of 5 splits. Also reported: corners that return directly between the two halves, and all counts with the first 2 starts only (asked by the committee), to separate starts from the gene set.
- Direct test of the message, in each of the 10 halves: the part of KRT13 and MUC21 held by their highest corner is larger with Expression, and that of NR5A1 and NOBOX larger with Uniform. The genes were picked on all tumours, so this shows that the pattern returns, not an independent discovery.
- Expected: the mucosal corner of Expression and the NR5A1 corner of Uniform are stable, and both directions hold in at least 9 of 10 halves. If one of the two corners is found in fewer than 4 splits, Figure 5 cannot call it reproducible.
- Result: both expectations held. Mucosal corner (Expression) and NR5A1 corner (Uniform) each in 5 of 5 splits; both directions of the direct test in 10 of 10 halves. Stable corners 11 (Expression) and 9 (Uniform); the gland corner is stable with neither (0 and 3 of 5). Four starts instead of two leave these counts unchanged. Report: `261226_TCGA-HNSC_common-genes-splits.Rmd`.

## CPTAC fitted from scratch, Expression sums, k = 12, written before fitting (2026-12-26 07:01 UTC)
- User request. 109 CPTAC tumours, RNA only. TCGA is used only for the list of coding genes and to estimate gene lengths (CPTAC RNA is not divided by length).
- Same steps as TCGA, computed in CPTAC: coding genes with TPM >= 1 in at least 10% of the tumours, regex filter, one pass of the 99.9% distance filter at k = 12, `coordinate_descent` with the `select_x` start, 8 starts, best by loss. 8 fits, one process (user limit: another chat uses six).
- A TCGA corner (k = 12, all tumours, Expression, own filter) counts as found if its one-to-one matched CPTAC corner has r >= 0.5 between centred-log profiles, the rule of the half-splits.
- Expected to be found: immune (5), fibroblast (7), muscle (12), NRF2 (8). Expected to be missing: HPV (2), because the clinical table infers every tumour as HPV-negative (108 of 108 listed); gland (10), not reproduced in TCGA.
- Squamous split: supported only if keratinizing (3) and late epidermal (9) are found in two different CPTAC corners.
- Outside readouts of the CPTAC corners: NRF2 pathway mutation (AUC >= 0.7, one-sided p < 0.05 for the corner matched to 8), CD3 cell count by immunohistochemistry for the corner matched to 5 (Spearman rho > 0, p < 0.05), lower grade for the corner matched to 3 (rho < 0, p < 0.05).
- Limits known beforehand: 109 tumours are about a fifth of TCGA, so a missing corner can be a matter of sample size. An older CPTAC refit (positivity solver) had been seen: immune, fibroblast, muscle and AKR1C corners passed, squamous corners failed.
- Result: immune, fibroblast, muscle and NRF2 found as expected (r 0.53 to 0.63); gland missing as expected. Failed: the HPV corner has a match (r = 0.63), a proliferative high-grade corner without the HPV-type genes. The squamous split is not supported (r 0.37 and 0.06). Readouts all met: NRF2 mutation AUC 0.82 (p = 0.0002), CD3 rho 0.44, grade rho -0.38 for the corner matched to keratinizing, though that match itself is below 0.5. Found afterwards: the one tumour without clinical data looks HPV-positive, but holds 1.7% of the corner matched to HPV. Report: `261226_CPTAC-HNSC_k12.Rmd`.

## Normal samples and sample QC, Expression sums, written before fitting (2026-12-26 17:14 UTC)
- User request: does adding normal tissue give different biology; explore sample QC. No half-splits and no external cohort for now. 4 processes.
- Baseline: the stored k = 12 fit (502 tumours, 13,943 genes). Same solver, starts (8), best by loss. The QC and random conditions use the baseline genes, so only the samples differ.
- With normals (502 + 44): baseline genes, minus genes flagged by the 99.9% distance filter when the normals are included (k of the fit). Reason, seen before fitting: salivary-gland genes of the normals take up the filter, and FABP4 and FDCSP would come back. k = 12, 13, 14 (a new kind of tissue may need its own corner), and k = 12, 13 without the samples beyond the 99% quantile of either sample distance.
- Sample QC, k = 12: (1) without tumours beyond the 99% quantile of either sample distance; (2) without plate A31N; (3) RIN >= 8 (every sample already has RIN >= 7); (4) at least 35 million reads. Controls: 31 and 130 random tumours removed (sizes of 2 and 3).
- 88 fits. Match to the baseline one to one by the centred-log profile on the shared genes: r >= 0.8 unchanged, 0.5 to 0.8 changed, < 0.5 lost or new. Also the correlation of the shares over the shared tumours.
- Normals give different biology if a corner with r < 0.5 to every baseline corner appears, is not carried by one or two samples (largest sample < 20% of its total), and is present in the majority of starts. A baseline corner that is lost counts as a cost.
- Sample QC is useful if the technical corner is lost (r < 0.5) or its RIN correlation and plate R2 fall by half, while the other corners stay at r >= 0.8 at least as often as in the random control of similar size.
- Expected: normals load on the mucosal, muscle and gland corners and the gland corner becomes clearer; no new tumour programme. The technical corner stays without A31N (its plate R2 was still 0.27 when A31N was left out of the calculation).
- Limits known beforehand: the cut-offs 99%, RIN 8 and 35 million reads were chosen after seeing the distributions. 43 of 44 normals have a matched tumour in the fit, so samples are not independent.
- Result, normals: two new corners meet the criterion, ciliated airway and secretory gland; both are neighbouring tissue (8 and 2 of 502 tumours above 10%). As expected, normals load on the mucosal, muscle and gland corners. Not expected: the NRF2 corner is lost at k = 12 (back at k = 14, or k = 13 without outlying samples), and a further squamous corner appears there, which cannot be separated from the effect of a larger k.
- Result, sample QC: the technical corner stays in every condition (r >= 0.91); no filter halves its plate R2 or RIN correlation, so no QC condition meets the criterion. RIN >= 8 keeps all corners (r >= 0.85). Report: `261226_TCGA-HNSC_normal-and-QC.Rmd`; follow-up on stored fits: `28_normal_corners.R`.

## Counts instead of TPM, Expression sums, written before fitting (2026-12-26 19:39 UTC)
- User request: quick test of counts at k = 12 and 13, with and without normals. No half-splits, no external cohort. 4 processes.
- Input: STAR counts of the same 548 samples, not normalized for depth or gene length. Checked before: counts = TPM x gene length x one factor per sample for all 13,969 genes. So only the weights change: long genes and deeply sequenced samples weigh more with Expression sums.
- Genes: the same regex list (TPM >= 1 rule unchanged), then one pass of the 99.9% distance filter computed on the counts, following the TPM recipe: at the k of the fit for tumours alone; with normals, the tumour filter at k = 12 plus the filter with normals at the k of the fit. Thus gene lists can differ by a few genes from TPM.
- 32 fits: 4 conditions, 8 starts, best by loss. Compared with the stored TPM fit of the same condition. Corner profiles from counts are divided by gene length before comparing.
- Same corner: r >= 0.8 of the centred-log profiles, one to one; 0.5 to 0.8 changed; below 0.5 lost or new.
- Counts are preferable only if no supported corner (HPV, NRF2, immune, fibroblast, muscle, mucosal) is lost, the HPV and NRF2 AUC do not fall by more than 0.02, and at least as many starts agree.
- Expected: main corners unchanged; the technical corner (short genes such as NAA10, ROMO1, COPS9) has less mass; shares do not simply follow the read depth.
- Added after seeing the 32 fits: the count filter keeps FDCSP and ODAM at k = 12 and they lead a corner. Control: counts on the exact TPM gene lists, tumours alone, k = 12 and 13, 16 fits (`30_counts_same_genes.R`).
- Result, tumours alone: HPV, NRF2, immune, fibroblast, muscle, mucosal and technical corners stay (r 0.75 to 0.94). S100A7 and late epidermal are lost (r <= 0.47), gland is lost at k = 12 and changed at k = 13 (0.60). Three count corners per fit have no TPM partner. k = 12 fails the criterion (NRF2 AUC 0.844 to 0.815); k = 13 meets it (0.842 to 0.830, HPV 0.905 to 0.932, 5 against 4 starts, no lost corner), but its immune corner follows T-cell receptor reads less (rho 0.71 to 0.56), which the criterion did not cover.
- Result, normals: not preferable. k = 12 mixes NRF2 and HPV; k = 13 has 2 starts agreeing against 3.
- Same TPM gene lists give the same picture (S100A7 0.31 and 0.17, late epidermal 0.46 and 0.43), so the change comes from the weights, not from the filter.
- Expectations: "main corners unchanged" failed for the squamous corners; technical mass fell only slightly (0.102 to 0.101; 0.107 to 0.091); shares do not follow read depth more than with TPM (technical rho -0.34 and -0.32 against -0.31 and -0.30). Tables: `counts_corners.csv`, `counts_summary.csv`, `counts_same_genes.csv`.

## Counts divided by gene length, not by library size, written before fitting (2026-12-26 19:54 UTC)
- User request. Input = STAR counts / relative gene length = TPM x one factor per sample. Against TPM only the sample weights change, against counts only the gene weights, so this separates depth from gene length. k = 12 and 13, with and without normals, same gene recipe (filter computed on this input), 8 starts, 32 fits, 4 processes. No half-splits, no external cohort.
- Same criterion as for counts, plus: S100A7 and late epidermal kept (r >= 0.5) and the immune correlation with T-cell receptor reads not lower by more than 0.05.
- Expected: close to TPM, squamous corners kept. If they are lost here too, depth and not gene length is the cause.
- Simplex plots and UMAPs of the best fits are part of the report (user request).
- Result, tumours alone: as expected close to TPM. k = 12: 11 corners r >= 0.94, gland 0.77; NRF2 AUC 0.844 to 0.822 (0.021, just misses the criterion). k = 13: all 13 corners usable (TPM 12), NRF2 0.845, HPV 0.908, T-cell receptor rho 0.71, S100A7 0.96; late epidermal 0.51, because an SPRR cornified corner splits off (r 0.72 to that corner of the TPM fit with normals at k = 14); starts agreeing 3 against 4, so the criterion is missed too. Gene length, not depth, caused most of the change seen with counts.
- Result, normals: more starts agree (8 and 7 of 8, TPM 3 and 3), but NRF2 is lost at k = 12 and 13 and HPV weakens (AUC 0.74 and 0.79, TPM 0.85 and 0.86).
- The SPRR corner appears here without normals, so it does not need them. Tables: `length_only_corners.csv`, `length_only_summary.csv`; plots: `32_length_only_maps.R`, `out/261226_TCGA-HNSC_length-only/`.

## Without the housekeeping list, k = 12 and 13, written before fitting (2026-12-26 21:58 UTC)
- User request. All 4,520 genes of the list of Kleverov et al. (`HK.txt`, repository commit 7113f89) are removed by name, before the distance filter; 3,900 of our 13,969 genes are on it. Their own rule (distance to the 10th nearest housekeeping gene) is not used.
- TPM, 502 tumors, Expression sums, 99.9% distance filter at the k of the fit, 8 starts, 16 fits, 4 processes. No half-splits, no external cohort, no normals.
- Technical corner counted as gone only if no corner has a share with rho >= 0.5 to the technical share of the main fit and no corner has plate R2 >= 0.1 (main fit: technical 0.27, all others <= 0.05).
- Preferred to the main fit only if, besides that, HPV and NRF2 AUC and the T-cell receptor rho fall by no more than 0.02, 0.02 and 0.05, no other named corner is lost (profile r < 0.5), and at least as many starts agree.
- Expected from the earlier tests without this list (technical corner back at k = 10): the technical corner stays, with other markers.
- Simplex plots and UMAPs of the best fits are part of the report.
- Result: the technical corner stays, as expected (share rho to the main fit 0.93 and 0.95, plate R2 0.20 and 0.23 at k = 12 and 13), so neither k is preferred. The list held 3,900 of 13,969 genes and a median 38% of TPM (14 to 60% per tumor).
- k = 12: 10,048 genes, all 12 corners matched (profile r 0.85 to 0.97, gland 0.58); HPV AUC 0.903 (main 0.903), NRF2 0.811 (0.844, fails the criterion), T-cell receptor rho 0.710 (0.722); 3 of 8 starts agree (3).
- k = 13: 10,050 genes, 13 usable corners (main fit at k = 13: 12); HPV 0.892, NRF2 0.832, T-cell receptor rho 0.744; 5 of 8 starts agree (4). The new corner has neuronal and neuroendocrine genes (SYP, VGF, POU4F1, CHGB) and is carried by one HPV-positive tumor (a third of all CHGB); not interpretable as a shared program.
- The distance filter was needed: without it one gene holds 36% (FDCSP, axis 4) and 66% (FABP4, axis 7) of an axis, and one tumor 67% of axis 7; after it at most 15% per gene and 26% (k = 12) or 30% (k = 13) per tumor.
- Tables: `no_housekeeping_corners.csv`, `no_housekeeping_summary.csv`; scripts `33_no_housekeeping.R`, `34_no_housekeeping_maps.R`; plots in `out/261226_TCGA-HNSC_no-housekeeping/`.

## Longer run of the unfinished start of the main fit (k = 12, all genes), written before running (2026-12-26 22:16 UTC)
- User question: where does start 2 (loss 129 times the best, still falling at the limit of 20,000 iterations) go with more iterations? Continued from the stored state with the same weak-stage settings, in blocks of 20,000 iterations up to 200,000 more. Controls that had settled: start 5 (best), 4 (other gland corner), 3 (empty gland corner). 4 processes, no new starts.
- Settled = loss changes by less than 1e-4 over a block. Possible ends: the best solution, the empty-gland solution (1.67 times), or another one.
- After 200,000 more iterations start 2 is still falling steadily (129 to 57 times the best); the three controls did not move. Added (22:23 UTC): start 2 continued with the same settings until settled, at most 800,000 more, and a copy from the stored state with 10 times larger first steps to see whether it is only slow.
- Stopped by the user: more than 10 minutes for one start is not worth it. Last stored states are in `out/261226_TCGA-HNSC_longer/`; `36_longer_start_2.R` did not finish.
