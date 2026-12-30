**Figure 5 | GDS resolves stromal, immune and malignant programs in head and neck cancer.**
**A** UMAPs of 13,702 genes (left) and 546 samples (right; 502 tumors and 44 normal tissues) from GDS coordinates 2–12 (Empirical marginals), computed with fitted corners (diamonds).
Markers, at least twofold higher in one corner than in any other (at most 100 per corner).
C1–C4 and C6, corners without a clear identity.
**B** Top marker genes, and Spearman correlation of corner proportions with measurements (readouts) of the same tumors (normal tissues excluded).
HPV status, leukocytes and purity have no counterpart in F: all 108 CPTAC tumors with known status are HPV-negative, and comparable leukocyte and purity estimates were not available.
The Technical corner is named for its association with RNA integrity number (RIN), read depth and sequencing plate.
Plates have no order, so the last column gives the adjusted $R^2$ of ranked proportions explained by plate (498 tumors on 17 plates with at least eight tumors; negative values shown as 0).
**C** Mean marker score per cell type in single cells of GSE181919 (54,239 cells from 37 normal, premalignant, tumor and lymph-node samples), relative to control genes of similar expression, colored per row.
The HPV-associated row is near zero when samples are pooled; E compares malignant cells by HPV status.
Supplementary Fig. X5 shows the scores of all cells.
**D** Malignant cells of C: HPV status, and scores of the corners that are highest in malignant cells (Technical, also highest there, is not shown), each map scaled separately.
UMAP coordinates from ref. Kleverov.
**E** Proportion of the HPV-associated corner in TCGA tumors (left) and mean marker score per single-cell sample (right; at least 20 malignant cells; 9 HPV+ and 14 HPV− samples from 6 and 13 patients).
Boxes, median and interquartile range (IQR); whiskers, furthest point within 1.5 IQR.
**F** Corner proportions of 109 CPTAC tumors, estimated with fixed TCGA profiles.
Left, correlation with clinical and genetic measurements (colors as in B).
Right, correlation of a corner's mean standardized marker protein level with the proportion of the same corner (filled) and the best other corner (open).

Proportions are contributions to expression, with negative estimates set to zero, rescaled to sum to one.
In the correlation heatmaps of B and F, numbers mark $|\rho|\geq0.3$ with false discovery rate below 0.05 (Benjamini–Hochberg, per cohort); the plate column shows all values.
Measurements shown for both cohorts were selected for agreement ($|\rho|\geq0.3$, same corner and sign); Supplementary Fig. X shows all. *SOX2* amplification was added although it narrowly misses this rule (NRF2 corner: $\rho=0.28$ in TCGA, printed as an exception, and 0.32 in CPTAC).
NRF2 path. mut., mutation in *NFE2L2*, *KEAP1* or *CUL3*; amp., amplification; AUC, area under the ROC curve.

<!--
Lead's draft, moved from text/result/figure5_TCGA_draft.md on 2026-12-27. Updated on 2026-12-28 for the fit of tumors and normal tissues (99% distance filter). Sources of the numbers: `figure/fig5/README.md`; the comment at the end of the draft describes the former fit.
To do: number of Supplementary Fig. X; citation for "ref. Kleverov".
-->
