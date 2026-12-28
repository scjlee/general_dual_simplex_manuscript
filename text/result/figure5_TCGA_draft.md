<!-- Lead's draft for reference, rewritten on 2026-12-28 for the current figure/fig5/figure5.svg (tumors and normal tissues, 99% distance filter, k = 12). Not the author's text. The former version (tumors only, 99.9% filter) is in Git at 4b0fb55. -->

## GDS resolves stromal, immune and malignant programs in bulk head and neck tumors

We next asked what GDS can learn from real tumors, where the true components are unknown.
We applied it to 502 primary head and neck squamous cell carcinomas and 44 normal tissue samples from TCGA, a cohort previously analyzed with DualSimplex<sup>ref:Kleverov</sup>.
We used Expression marginals, which keep the relative gene and sample totals of the expression matrix (TPM), and present them as one informative choice, not as the best one.
We compared fits with $k=9$ to $18$ and chose $k=12$ after inspecting them.
At this $k$, an HPV-associated and an NRF2 corner were separate, and 7 of 8 random starts gave closely matching corner proportions (Methods).
This agreement does not tell how stable the corners are in other patients, which we did not test for this fit.

We named corners by their marker genes and by measurements that were not used in the fit (Fig. 5A,B), and left six corners without a clear identity unnamed (C1–C6).
Three corners pointed to non-malignant cells: an immune, a fibroblast and a muscle corner.
In an independent single-cell dataset of the same cancer<sup>ref:Choi-2023</sup>, the markers of the fibroblast and muscle corners scored highest in fibroblasts and myocytes (Fig. 5C).
The immune markers, which include cytotoxic and interferon-γ response genes (*PRF1*, *IFNG*, *CXCL9*), scored highest in T cells, followed by macrophages and dendritic cells, consistent with an inflamed state shared by several cell types.
The proportion of this corner followed the number of T-cell receptor reads in the same RNA data (Spearman $\rho=0.77$) and the leukocyte fraction estimated from DNA methylation ($\rho=0.47$; Fig. 5B).

Two further corners were linked to known drivers of this cancer.
The proportion of the HPV-associated corner was higher in HPV-positive than in HPV-negative tumors (AUC 0.89), and the mean marker score of malignant cells was also higher in HPV-positive single-cell samples (AUC 0.86; Fig. 5D,E).
Some HPV-negative tumors also had a large proportion, so this corner is associated with HPV but not specific to it.
The NRF2 corner carried NRF2 target genes (*AKR1C1*, *TXNRD1*, *NQO1*), and its proportion was higher in tumors with mutations in *NFE2L2*, *KEAP1* or *CUL3* ($\rho=0.33$).
It was also higher, though less clearly, in tumors with *SOX2* amplification ($\rho=0.28$).

The markers of five unnamed corners (C1–C4 and C6) scored highest in malignant cells, in different parts of the malignant cell map (Fig. 5D).
Most are linked to squamous biology, such as basal adhesion genes in C1 (*LAMA3*, *ITGA6*) and stress keratins in C2 (*KRT6B*, *KRT16*).
Tumors with larger C2 or C4 proportions had a lower grade ($\rho=-0.43$ and $-0.29$).
C5 carried genes of ciliated and secretory airway cells (*DNAH3*, *SCGB1A1*), and C6 genes of differentiated mucosa (*KRT13*, *CRNN*).
C5, C6 and the muscle corner were much larger in normal tissue than in tumors (mean proportions 0.15, 0.32 and 0.12 against 0.03, 0.04 and 0.02).
In tumors, they may therefore reflect normal differentiation that is retained, or normal tissue left in the sample.
The last corner was technical: its proportion was larger in samples with lower RNA quality ($\rho=-0.44$ with the RNA integrity number) and lower read depth ($\rho=-0.31$), and differed between sequencing plates (adjusted $R^2=0.28$, at most 0.06 for any other corner).

The corner profiles can also serve as a reference for new samples.
We kept the TCGA profiles fixed and estimated the corner proportions of 109 tumors from a second cohort, CPTAC<sup>ref:Huang-2021</sup>, by weighted least squares (reference-based deconvolution; Fig. 5F; Methods).
Because expression levels differ between the cohorts, we used these proportions only to compare CPTAC tumors with each other, not as absolute values.
We had examined CPTAC and the single-cell dataset with earlier fits, so these comparisons are exploratory.
Across all 11 measurements available in both cohorts, the correlations with the 12 corners agreed between TCGA and CPTAC (Pearson $r=0.76$ over 132 pairs; Supplementary Fig. X).
Figure 5F shows the four measurements for which the same corner reached $|\rho|\geq0.3$ with the same sign in both cohorts, and *SOX2* amplification, which narrowly missed this limit in TCGA; the other six agreed less closely ($r=0.69$).
The immune corner followed T-cell abundance, here measured by CD3 staining of tissue sections ($\rho=0.47$), C2 and C4 again decreased with grade ($\rho=-0.40$ and $-0.31$), as did C3 ($\rho=-0.35$; $-0.19$ in TCGA), and the NRF2 corner again increased with NRF2 pathway mutations ($\rho=0.34$) and *SOX2* amplification ($\rho=0.32$).
Protein levels measured by mass spectrometry in the same tumors were consistent with the proportions.
For 11 of the 12 corners, the corner's marker proteins correlated with its own proportion ($\rho=0.48$ to $0.90$) more strongly than with that of any other corner, although only marginally for C6 (0.57 against 0.56).
The exception was the technical corner ($\rho=0.03$).

Finally, we fitted CPTAC on its own to ask which corners GDS finds again without the TCGA reference (Supplementary Fig. X, panel C).
Five corners had a match with a similar gene profile ($r\geq0.5$): immune, fibroblast, muscle, NRF2 and HPV-associated.
We had not expected the last one, because none of the 108 CPTAC tumors with an HPV call was positive.
The two corners shared only 3 of their 100 most specific genes.
In an exploratory analysis, both correlated with a score of 20 proliferation genes from the same RNA data ($\rho=0.52$ in TCGA and $0.50$ in CPTAC), also in HPV-negative TCGA tumors ($\rho=0.39$).
We chose these genes after seeing the match, and the correlations do not show why the two profiles are similar.
None of the corners C1–C6 had a match with a similar gene profile in this smaller cohort.
For all of them except C4, however, the proportions estimated in the same CPTAC tumors with and without the TCGA reference were correlated ($\rho=0.62$ to $0.78$).
Thus, GDS finds interpretable programs in bulk tumors without a reference, and the resulting profiles can be used to compare tumors in a new cohort.

To see what depends on the choice of marginals, we also compared Expression and Uniform marginals in separate fits of the 502 tumors alone, on the same genes and at $k=12$ (Supplementary Table 1).
Of 15 tumor measurements, six were more strongly associated with the corners of Uniform marginals, most clearly leukocyte content, *NSD1* mutations and the hypomethylated subtype, and one with those of Expression marginals, mutations of the NRF2 pathway (95% bootstrap intervals of the difference exclude zero).
Each choice also found a reproducible corner without a close match in the other: with Expression marginals a mucosal corner, which corresponds to C6, and with Uniform marginals a corner linked to *NSD1* mutations and hypomethylation.
Thus, the failure of Uniform scaling in the simulations (Figs. 1 and 3) was not apparent in these tumors; here, the choice of marginals mainly changed which programs were resolved.
These comparisons are exploratory; the intervals hold the fits fixed and are not corrected for multiple comparisons.

Caption: `figure/fig5/caption.md`.

<!--
Sources. GeneralDualSimplex 0.49.0, 69f2b577787720e0595f7cd17d2318c22e84a67e. "Tables" are in out/20261228_fig5_tumor-normal/, made by figure/fig5/source/tables_tumor_normal.R; "log" is text_numbers.log there, made by figure/fig5/source/text_numbers.R. Both use stored fits only.

- Fit: out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps/fits/ (artifact/20261224_fig5_tcga_hnsc/67_fit_small_steps_ks.R, k = 9 to 14, 16, 18). Agreement of starts: out/20261228_tcga-hnsc_tumor-normal_q99_small-steps/04_starts.csv. Seven starts match every corner of the start with the lowest loss (Spearman correlation above 0.95); start 7 was still falling late in the run.
- Panels B and F, SOX2, all measurements: readouts.csv, readouts_all.csv, plate.csv; r = 0.76 (all 132 pairs), 0.82 (five shown), 0.69 (six others): log.
- Panel C: cell_types.csv. Panel E: hpv_tumors.csv, hpv_cells.csv. AUC 0.86 per sample (9 HPV+ from 6 patients, 14 HPV- from 13 patients; two-sided Wilcoxon p = 0.003), 0.88 per patient (p = 0.007): log. 16 of 413 HPV-negative tumors lie above the median of the HPV-positive tumors.
- Normal tissue: log. In 43 patients with both samples: C6 0.33 in normal and 0.03 in tumor, C5 0.13 and 0.03, muscle 0.12 and 0.03. CPTAC, 53 pairs, TCGA profiles held fixed: C6 0.42 and 0.02, C5 0.16 and 0.04, muscle 0.10 and 0.03 (cptac_normals.csv).
- Proteins: proteins.csv. CPTAC fitted alone: cptac_own_match.csv (r 0.53 to 0.67 for the five matches; 13,617 shared genes), stored fit out/261226_CPTAC-HNSC_k12/. Proliferation: log.
- Comparison of marginals: text/result/supplementary_table1_draft.md. Its Expression fit against the fit of Figure 5 (Spearman correlation of proportions, 502 tumors): 0.79 to 0.99 for 11 corners (NRF2 0.79, muscle 0.84); its gland/airway corner has no counterpart (C5: 0.33): log.

For Methods (not written yet)

- Genes: TPM >= 1 in at least 10% of the 546 samples, gene families removed by name, 13,964 genes; one pass of the distance filter at k = 12, 99% quantile, removes 262 and leaves 13,702.
- Solver: coordinate descent, initial steps of 0.001 for both corner matrices, at most 650 iterations in the first stage and 45,000 in the second, 8 random starts; the start with the lowest loss (0.01357) was used.
- Correlations, Panels B, E and F use tumors only. Sample sizes, TCGA: TCR reads, oral cavity, leukocytes, RIN and read depth 502; NRF2 pathway mutations 495; SOX2 491; purity 490; HPV 483; grade 477. CPTAC: CD3 staining 83; grade, SOX2 and oral cavity 108; NRF2 pathway mutations and proteins 109. Amplification: TCGA high-level GISTIC call, CPTAC at least twice the normal copy number.
- False discovery rate: Benjamini-Hochberg over all corner-measurement pairs of a cohort (TCGA 204, CPTAC 132).
- Plate: adjusted R2 of ranked proportions on plate, 498 tumors on 17 plates with at least 8 tumors.
- Marker score: mean of the markers minus the mean over markers of 100 control genes from the same of 24 expression bins; unlike in Seurat, a control gene drawn for several markers is counted each time. Score maps are clipped at the 1st and 99.8th percentiles; coordinates are from Kleverov et al.
- Reference-based deconvolution: weighted least squares on 13,697 shared genes, weights 1/sqrt(mean expression in CPTAC), CPTAC RNA divided by gene length estimated from TCGA counts and TPM.
- Protein score: marker proteins measured in at least 60 tumors, standardized per protein, then averaged.
- Corner match between cohorts: greedy one-to-one Pearson correlation of log2 profiles centered per gene.
- Proliferation: 20 genes, none on 17q12-q21, listed in text_numbers.R.

Limits to keep in mind

- No split-half test was run for this fit, so the text makes no claim on the stability of its corners in subsets of the cohort. The former text reported splits of the former fit (11 of 12 corners); they don't carry over.
- k = 12 was chosen by the author after seeing the fits; no rule was set beforehand. Normal tissues were added for the same reason.
- The HPV-associated corner is not absent from normal tissue (43 pairs: mean 0.09 in normal and 0.11 in tumor, p = 0.16; all samples: 0.09 and 0.14).
- In HPV-negative TCGA tumors, C1 correlates with proliferation as much as the HPV-associated corner (0.40 and 0.39). C2 has an equally strong negative correlation in all tumors (-0.52). The matching CPTAC corner is the one with the ERBB2 amplicon genes noted for the former version (46_hpv_proliferation.R, hpv_proliferation.log); that observation still holds, because the CPTAC fit is the same.
- The single-cell support for C5 comes almost only from one normal hypopharynx sample (N38: 208 of 217 epithelial cells with a score above 0.1). C6 and C4 are high in few malignant samples.
- C5 and C6 against normal tissue: normal samples come from several sites, and the fit saw them; the CPTAC comparison is the independent one.
- Proportions in CPTAC support a ranking of tumors, not absolute values. T cells are measured differently in the two cohorts.
- The columns of B and F were chosen because they agree in both cohorts, except SOX2; the caption says so.
- HPV markers are weakly detected in single cells; the HPV claim rests on Panel E, not on the heatmap in C.
- Supplementary Table 1 uses tumors only, a 99.9% filter and 13,934 common genes. On single measurements Uniform is ahead: do not claim that Expression marginals improve results on real tumors. "Not apparent" means that Uniform marginals kept clear associations, not that they lost no signal.
- Don't credit GDS for the larger number of components: the original method can also run at k = 12.
- Checks of the former version that were not repeated for this fit: proliferation adjusted for grade and purity, and the permutation test of the agreement between cohorts (46_hpv_proliferation.R, 44_shared_readouts.R in artifact/20261224_fig5_tcga_hnsc/).
-->
