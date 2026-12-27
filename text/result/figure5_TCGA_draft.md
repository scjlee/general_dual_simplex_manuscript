<!-- Lead's draft for reference, 2026-12-27, for figure/fig5/figure5.svg (draft v13, layout approved by the author). Not the author's text. Revised after two committee reviews (v11 and v13; gpt-6.3-astra and gemini-4-neon) and a story review of Figures 1-5 (2026-12-27), and a review of the resulting changes (same day, same two models). The proliferation sentences on the HPV-associated corner were reviewed separately (gpt-6.3-astra) and reworded. -->

## GDS resolves stromal, immune and malignant programs in bulk head and neck tumors

We next asked what GDS can learn from real tumors, where the true components are unknown.
We applied it to 502 primary head and neck squamous cell carcinomas from TCGA, a cohort previously analyzed with DualSimplex<sup>ref:Kleverov</sup>.
We used Expression sums, which keep the relative gene and sample totals of the expression matrix (TPM), and present them as one informative choice, not as the best one.
We compared fits with $k=9$ to $13$ and chose $k=12$ after inspecting them.
At this $k$, an HPV-associated and an NRF2 corner were separate, and every corner explained part of the data, whereas one corner of the $k=13$ fit stayed empty.
No $k$ met all criteria that we had set beforehand, and 3 of 8 random starts agreed with the best fit at $k=12$ (Methods).
To test stability, we fitted balanced halves of the cohort in five random splits, using genes filtered on the full cohort.
Of the 12 corners of the full fit, 11 were found in both halves in every split, and the gland/airway corner in none.
Compared directly with each other, the two halves shared 8 to 11 corners.

To see what depends on the choice of sums, we also fitted Uniform sums and compared both on the same genes at $k=12$, which we had chosen on fits with Expression sums (Supplementary Table 1).
Of 15 tumor measurements, Uniform sums followed six more closely, most clearly leukocyte content, *NSD1* mutations and the hypomethylated subtype.
Expression sums followed one more closely, mutations of the NRF2 pathway.
Each choice also found a reproducible corner without a close match in the other: a mucosal corner with Expression sums, and with Uniform sums a corner linked to *NSD1* mutations and hypomethylation.
Thus, the failure of Uniform scaling in the simulations (Figs. 1 and 3) was not apparent in these tumors; here, the choice of sums mainly changed which programs were resolved.
These comparisons are exploratory and do not include the uncertainty of the fits.

We named the corners by their marker genes and by measurements that were not used in the fit (Fig. 5A,B).
Four corners pointed to non-malignant tissue: an immune, a fibroblast, a muscle and a gland/airway corner.
In an independent single-cell dataset of the same cancer<sup>ref:Choi-2023</sup>, the markers of the fibroblast and muscle corners scored highest in fibroblasts and myocytes (Fig. 5C).
The immune markers, which include interferon-γ response genes, scored highest in macrophages, dendritic cells and T cells, consistent with an inflamed state shared by several cell types rather than a single cell type.
The share of this corner followed the number of T-cell receptor reads in the same RNA data (Spearman $\rho=0.72$) and the leukocyte fraction estimated from DNA methylation ($\rho=0.45$; Fig. 5B).

Four corners divided squamous biology into a basal edge program (*LAMA3*, *CAV1*), a keratinizing program (*KRT16*, *KRT6B*), a late epidermal program (*KLK14*, *IL36B*) and a mucosal program (*MUC21*, *KRT13*), and the markers of all four scored highest in malignant cells.
Tumors with larger keratinizing or late epidermal shares had a lower grade ($\rho=-0.42$ and $-0.30$).
The mucosal program was not specific to tumors.
When we estimated shares in 43 matched pairs of normal and tumor samples with the corner profiles held fixed, its mean share was 0.40 in the normal samples and 0.02 in the tumors.
It may therefore reflect normal differentiation that some tumors retain, or normal mucosa left in the sample.

Two further corners were linked to known drivers of this cancer.
The share of the HPV-associated corner was higher in HPV-positive than in HPV-negative tumors (AUC 0.90), and its markers were also higher in malignant cells of HPV-positive samples in the single-cell data (AUC 0.93; Fig. 5D).
Some HPV-negative tumors also had a large share, so this corner is associated with HPV but not specific to it.
The NRF2 corner carried NRF2 target genes (*AKR1C1*, *TXNRD1*), and its share was higher in tumors with mutations in *NFE2L2*, *KEAP1* or *CUL3* ($\rho=0.38$) and in tumors with *SOX2* amplification ($\rho=0.30$).
We did not assign a biological program to the last two corners: the S100A7 markers scored highest in malignant cells but did not point to a clear program, and the technical corner was associated with sequencing plate and RNA quality.

The corner profiles can also serve as a reference for new samples.
We kept the TCGA profiles fixed and estimated the shares of 109 tumors from a second cohort, CPTAC<sup>ref:Huang-2021</sup>, by weighted least squares (reference-based deconvolution; Fig. 5E; Methods).
Because expression levels differ between the cohorts, we used these shares only to compare CPTAC tumors with each other, not as absolute proportions.
We had examined CPTAC and the single-cell dataset with earlier fits, so these comparisons are exploratory.
Across all 11 measurements available in both cohorts, the correlations with the 12 corners agreed between TCGA and CPTAC (Pearson $r=0.76$ over 132 pairs; Supplementary Fig. X).
Figure 5E shows the five measurements for which the same corner reached $|\rho|\geq0.3$ with the same sign in both cohorts; the other six agreed less closely ($r=0.67$).
The immune corner followed T-cell abundance, here measured by CD3 staining of tissue sections ($\rho=0.45$), the keratinizing and late epidermal corners again decreased with grade ($\rho=-0.40$ and $-0.31$), and the NRF2 corner again increased with NRF2 pathway mutations ($\rho=0.31$) and *SOX2* amplification ($\rho=0.33$).
Protein levels measured by mass spectrometry in the same tumors were consistent with the shares.
For 11 of the 12 corners, the corner's marker proteins correlated with its own share ($\rho=0.50$ to $0.88$) more strongly than with the share of any other corner; the exception was the technical corner ($\rho=0.07$).

Finally, we fitted CPTAC on its own to ask which corners GDS finds again without the TCGA reference (Supplementary Fig. Y).
Five corners had a match with a similar gene profile ($r\geq0.5$): immune, fibroblast, muscle, NRF2 and HPV-associated.
We had not expected the last one, because none of the 108 CPTAC tumors with an HPV call was positive.
The two corners shared only 2 of their 100 most specific genes.
In an exploratory analysis, however, their shares had the strongest correlation of all 12 corners in each cohort with a score of 20 proliferation genes ($\rho=0.52$ in TCGA and $0.50$ in CPTAC).
The correlation remained in HPV-negative TCGA tumors ($\rho=0.40$), which suggests that both corners also track proliferation in the absence of HPV.
None of the four squamous corners had a match with a similar gene profile in this smaller cohort, although the shares of the basal edge, keratinizing and mucosal corners still correlated with those of their closest matches ($\rho=0.63$ to $0.77$).
Thus, GDS finds interpretable programs in bulk tumors without a reference, and the resulting profiles can be used to compare tumors in a new cohort.

## Caption

**Figure 5 | GDS resolves stromal, immune and malignant programs in head and neck cancer.**
**A** UMAPs of genes (left) and tumors (right) from GDS coordinates 2–12, computed with fitted corners (diamonds).
Markers, at least twofold higher in one corner than in any other (at most 100 per corner).
**B** Top marker genes, and Spearman correlation of corner shares with measurements (readouts) of the same tumors.
The last three columns could not be tested in CPTAC.
**C** Markers in single cells of GSE181919 (37 normal, premalignant, tumor and lymph-node samples).
Left, published cell types; coordinates from ref. Kleverov.
Middle, mean marker score relative to control genes of similar expression, colored per row. The HPV-associated row is near zero when samples are pooled; D compares malignant cells by HPV status.
Right, HPV status and marker scores, each map scaled separately.
**D** Share of the HPV-associated corner in TCGA tumors (left) and mean marker score per single-cell sample (right; at least 20 malignant cells; 9 HPV+ and 14 HPV− samples from 6 and 13 patients).
Boxes, median and interquartile range (IQR); whiskers, furthest point within 1.5 IQR.
**E** Shares of 109 CPTAC tumors, estimated with fixed TCGA profiles.
Left, correlation with clinical and genetic measurements (colors as in B).
Right, correlation of a corner's mean standardized marker protein level with the share of the same corner (filled) and the best other corner (open).

Shares are contributions to expression, with negative estimates set to zero, rescaled to sum to one.
In B and E, numbers mark $|\rho|\geq0.3$ with false discovery rate below 0.05 (Benjamini–Hochberg, per cohort).
Measurements shown for both cohorts were selected for agreement ($|\rho|\geq0.3$, same corner and sign); Supplementary Fig. X shows all.
NRF2 path. mut., mutation in *NFE2L2*, *KEAP1* or *CUL3*; amp., amplification; AUC, area under the ROC curve.

<!--
Sources. Files are in artifact/20261224_fig5_tcga_hnsc/ (uncommitted) unless a path is given; GeneralDualSimplex 0.49.0, 69f2b577787720e0595f7cd17d2318c22e84a67e.

- Fit, choice of k, splits: 261226_TCGA-HNSC_k-9-13.Rmd/.html; splits_found in biology_k12_k13_overview.csv.
- Panel B and E left, all measurements: 45_all_readouts.R, all_readouts.csv. Agreement r = 0.76 and its permutation test (p = 0.0002, 5,000 permutations of CPTAC tumors): 44_shared_readouts.R. For the five chosen measurements r = 0.82, for the six others 0.67.
- Panel C scores: out/20261226_fig5_draft/tables_v5.R, celltype_v5.csv. Panel D: tcga_v4.csv, hpv_sc_v5.csv (9 HPV+ samples of 6 patients, 14 HPV- samples of 13 patients; two-sided Wilcoxon p = 0.0002 per sample, 0.0009 per patient).
- Panel E right, matched normals in CPTAC (mucosal 0.50 in normal, 0.03 in tumor, 53 pairs): 42_cptac_validation.R, cptac_validation_protein.csv, cptac_validation_normal.csv. Matched normals in TCGA: 41_squamous_corners_normal.R, squamous_corners_normal.csv.
- CPTAC fitted alone: 261226_CPTAC-HNSC_k12.Rmd/.html; 43_corner_correlation.R, corner_correlation.csv. HPV calls: HPV_inference in the CPTAC clinical table.
- Figure: figure/fig5/ (README.md); supplement: plot_supp_readouts.R (Fig. X), corner_correlation_tcga_cptac.png (Fig. Y).

For Methods (not written yet)

- Sample sizes, TCGA: TCR reads, oral cavity and leukocytes 502; NRF2 pathway mutations 495; SOX2 491; purity 490; HPV 483; grade 477. CPTAC: CD3 staining 83; grade, SOX2 and oral cavity 108; NRF2 pathway mutations and proteins 109. Amplification: TCGA high-level GISTIC call, CPTAC at least twice the normal copy number.
- False discovery rate: Benjamini-Hochberg over all corner-measurement pairs of a cohort (TCGA 180, CPTAC 132).
- Marker score: mean of the markers minus the mean over markers of 100 control genes from the same of 24 expression bins; unlike in Seurat, a control gene drawn for several markers is counted each time.
- Half splits: stratified and balanced; the distance filter was computed on all 502 tumors, not within each half. Corners count as found at r >= 0.5. Direct comparison of halves: 8, 9, 9, 11, 8 of 12 (own_k_half_pairs.csv).
- Proliferation and the HPV-associated corner: 46_hpv_proliferation.R, hpv_proliferation.log (20 genes, none on 17q12-q21; share of the corner in each cohort's own fit). The leading genes of the matching CPTAC corner alone are not proof of proliferation: ERBB2, PGAP3, PSMD3, CASC3, CDC6, TOP2A and SMARCE1 are neighbors on chromosome 17, and the tumor with the largest share has a high-level ERBB2 amplification. Without this tumor rho = 0.48, without the five largest shares 0.45 (same fit, not refitted). Adjusted for grade and purity: TCGA 0.50 to 0.39 (n = 466), HPV-negative 0.39 to 0.31 (n = 399); CPTAC adjusted for grade 0.49 to 0.50 (n = 108). Among HPV-negative TCGA tumors the basal edge corner correlates more (0.45). Limits: the genes were chosen after the match was seen, are part of both fits and come from the same RNA; the correlation does not explain why the two profiles match.
- Agreement with the best fit: every matched corner has a Spearman correlation of shares above 0.95.
- Corner match between cohorts: greedy one-to-one Pearson correlation of log2 profiles centered per gene, 13,843 shared genes.
- TCR reads come from the same RNA sequencing. Score maps in C are clipped at the 1st and 99.8th percentiles; coordinates are from Kleverov et al.
- Technical corner: plate R2 0.27, RIN correlation -0.41 (261226_TCGA-HNSC_k-9-13.Rmd).
- Input: linear TPM from the published matrix, not renormalized after gene filtering. Filters: genes with TPM >= 1 in too few tumors, gene families by name, then one pass of the 99.9% distance filter at the k of the fit.
- Reference-based deconvolution: weighted least squares on 13,938 shared genes, weights 1/sqrt(mean expression in CPTAC), CPTAC RNA divided by gene length estimated from TCGA counts and TPM.
- Protein score: marker proteins measured in at least 60 tumors, standardized per protein, then averaged.
- k = 12: 3 of 8 starts agree with the best; the best loss was used. k = 13 left its 13th corner empty. HPV and NRF2 form separate corners from k = 11. k was chosen after these had been seen, and it did not pass every rule set beforehand.

Limits to keep in mind

- Shares in CPTAC support a ranking of tumors, not absolute proportions: gene levels differ about twofold between the cohorts, and the TCGA profiles fit CPTAC worse than the gene means do unless these offsets are removed.
- The columns of B and E were chosen because they agree in both cohorts; the caption says so.
- T cells are measured differently in the two cohorts. GSE181919 and CPTAC had been used with earlier fits, so these tests are outside TCGA but not blind.
- HPV and late epidermal markers are weakly detected in single cells; the HPV claim rests on panel D, not on the heatmap in C, where the row is near zero for every cell type.
- The mucosal and late epidermal scores in C are driven partly by single samples (mucosal: C57 in malignant, N38 in epithelial cells).
- The Uniform fit on the published gene list separates HPV better (AUC 0.95 against 0.90). No advantage of Expression sums is claimed for HPV.
- Expression against Uniform sums: 47_sums_comparison.R, sums_measurements.csv, sums_tests.csv, sums_corners.csv; stored fits on 13,934 common genes, k = 12 (chosen on Expression fits). Bootstrap intervals hold the fits fixed and are not corrected for 15 measurements. On single measurements Uniform is ahead: do not claim that Expression sums improve results on real tumors. The two unmatched corners hold for k = 12: with Uniform sums a related squamous corner (KRT24, DYNAP) appears at k = 13 and 14 (261226_TCGA-HNSC_common-genes.Rmd).
- The true components of the tumors are unknown. "Not apparent" means that Uniform sums kept clear, stable associations, not that they lost no signal. Why they did well was not tested.
- Don't credit GDS for the larger number of components: the original method can also run at k = 12.
- Removed from the older draft, because no panel shows it now: the match of the keratinizing and late epidermal corners to the single published cornified component (r = 0.79 and 0.64, claim_checks/match.log).
-->
