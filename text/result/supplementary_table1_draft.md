# Supplementary Table 1

<!-- Draft of 2026-12-27. Values from sums_*.csv of analysis/tcga-hnsc/27-47_tumor-only-fit/47_sums_comparison.R. -->

**Supplementary Table 1 | Empirical and Uniform marginals on the same tumors and genes.**
Both choices of marginals were fitted to 502 TCGA tumors and the same 13,934 genes at $k=12$; for each, we used the best of 8 random starts.
$k=12$ had been chosen on fits with Empirical marginals. Figure 5 uses a different fit, with 44 normal tissues and a stricter gene filter. Eleven of the 12 Empirical corners here have a counterpart there (each other's closest match; Spearman correlation of proportions in the 502 tumors 0.79 to 0.99); the gland/airway corner has none. Counterparts of the corners named here but not in Figure 5: basal edge, C1; keratinizing, C2; S100A7, C3; late epidermal, C4; mucosal, C6.

**a, Measurements of the same tumors.** For each measurement we took the corner with the largest absolute Spearman correlation. Difference, absolute correlation with Uniform minus Empirical marginals, with a 95% bootstrap interval (2,000 resamples of tumors; the corner is picked again in each; fits held fixed; not corrected for 15 measurements). Bold, interval excludes zero. T cells, T-cell receptor reads from the same RNA data.

| Measurement | Tumors | Empirical: corner | ρ | Uniform: corner | ρ | Difference (95% interval) |
|---|---|---|---|---|---|---|
| T cells | 502 | Immune (IFN-γ) | 0.74 | Immune (IFN-γ) | 0.79 | **0.05 (0.01 to 0.09)** |
| Grade | 477 | Keratinizing | −0.42 | Keratinizing | −0.48 | **0.05 (0.004 to 0.11)** |
| NRF2 path. mut. | 495 | NRF2 | 0.38 | NRF2 | 0.27 | **−0.11 (−0.16 to −0.06)** |
| TP53 mut. | 495 | Basal edge | 0.24 | Fibroblast | 0.26 | 0.02 (−0.06 to 0.08) |
| NSD1 mut. | 495 | Gland/airway | 0.24 | NR5A1 corner | 0.45 | **0.20 (0.10 to 0.25)** |
| CASP8 mut. | 495 | HPV-associated | −0.30 | Immune (IFN-γ) | 0.24 | −0.06 (−0.11 to 0.01) |
| SOX2 amp. | 491 | NRF2 | 0.30 | NRF2 | 0.36 | **0.05 (0.004 to 0.10)** |
| CCND1 amp. | 491 | NRF2 | 0.15 | NRF2 | 0.14 | −0.01 (−0.07 to 0.04) |
| EGFR amp. | 491 | Immune (IFN-γ) | −0.20 | Immune (IFN-γ) | −0.15 | −0.05 (−0.09 to 0.03) |
| Larynx | 502 | NRF2 | 0.27 | NRF2 | 0.25 | −0.02 (−0.08 to 0.03) |
| Oral cavity | 502 | HPV-associated | −0.36 | Muscle | 0.28 | −0.09 (−0.13 to 0.03) |
| HPV+ | 483 | HPV-associated | 0.49 | HPV-associated | 0.54 | 0.04 (−0.002 to 0.08) |
| Leukocytes | 502 | Immune (IFN-γ) | 0.45 | Immune (IFN-γ) | 0.64 | **0.19 (0.14 to 0.24)** |
| Purity | 490 | HPV-associated | 0.36 | Immune (IFN-γ) | −0.42 | 0.06 (−0.04 to 0.14) |
| Hypomethylated | 278 | Immune (IFN-γ) | −0.32 | NR5A1 corner | 0.55 | **0.23 (0.13 to 0.28)** |

**b, Stability and tests in other data.** For each measurement, the corner was picked in TCGA (by HPV status, mutations of the NRF2 pathway or *NSD1*, or T-cell receptor reads) and then tested in the other data. The TCGA row uses the same tumors that picked the corner and is no independent test. Single-cell samples: 9 HPV+ (6 patients) and 14 HPV− (13 patients). CPTAC: 109 tumors, 12 with an NRF2 pathway mutation and 10 with an *NSD1* mutation; CD3 staining in 83; shares estimated with weights 1/√(mean expression) for both choices. These data had been examined with earlier fits.

| Test | Empirical | Uniform |
|---|---|---|
| Random starts (of 8) that agree with the best fit | 4 | 5 |
| Corners (of 12) found in both halves of the cohort in at least 4 of 5 splits | 11 | 9 |
| Corners shared by the two halves directly, mean of 5 splits | 9.4 | 8.8 |
| HPV status in TCGA, AUC | 0.90 | 0.94 |
| HPV status in single-cell samples, AUC | 0.96 | 0.78 |
| NRF2 pathway mutation in CPTAC, AUC | 0.78 | 0.79 |
| *NSD1* mutation in CPTAC, AUC | 0.64 | 0.72 |
| CD3 staining in CPTAC, Spearman ρ | 0.44 | 0.52 |

**c, Corners.** Shares include negative estimates here; in a and b these are set to zero. Closest, corner of the other choice of marginals with the highest Spearman correlation of shares over the 502 tumors. Splits, half splits (of 5) in which the corner was found in both halves. Uniform corners carry the name of an Empirical corner if the two are each other's closest and correlate at 0.5 or more; otherwise they are named by their first marker gene.

| Marginals | Corner | Marker genes | Splits | Closest | ρ |
|---|---|---|---|---|---|
| Empirical | Basal edge | *LAMA3, TTPAL, MYO1B, PRNP* | 5 | Basal edge | 0.83 |
| Empirical | HPV-associated | *MAP7D2, TCP11, ANKRD34B, TAF7L* | 5 | HPV-associated | 0.66 |
| Empirical | Technical | *NAA10, UCHL3, CCDC85B, ROMO1* | 4 | Technical | 0.84 |
| Empirical | Keratinizing | *KRT16, KRT6B, POU3F1, IGFL1* | 5 | Keratinizing | 0.76 |
| Empirical | Immune (IFN-γ) | *IFNG, CXCL9, CXCL10, GBP5* | 5 | Immune (IFN-γ) | 0.78 |
| Empirical | S100A7 | *CCDC33, S100A7, PDZK1IP1, TNIP3* | 5 | Keratinizing | 0.41 |
| Empirical | Fibroblast | *COL1A2, COL1A1, POSTN, SPARC* | 5 | Fibroblast | 0.89 |
| Empirical | NRF2 | *CYP4F11, AKR1C3, AKR1C1, CES1* | 4 | NRF2 | 0.75 |
| Empirical | Late epidermal | *KLK14, IL36B, IL1F10, ALOXE3* | 4 | Keratinizing | 0.57 |
| Empirical | Gland/airway | *B3GNT6, SCGB3A1, DMBT1, PROM1* | 0 | CYP2F1 corner | 0.42 |
| Empirical | Mucosal | *MUC21, KRT13, DYNAP, MAL* | 5 | CYP2F1 corner | 0.44 |
| Empirical | Muscle | *CSRP3, APOBEC2, KLHL41, HHATL* | 5 | Muscle | 0.79 |
| Uniform | Basal edge | *TNS4, LPAR3, BNC1, F3* | 5 | Basal edge | 0.83 |
| Uniform | Technical | *HRAS, IFI27L2, S100A2, PYCARD* | 5 | Technical | 0.84 |
| Uniform | Fibroblast | *COL5A2, COL1A1, COL5A1, COL1A2* | 5 | Fibroblast | 0.89 |
| Uniform | NRF2 | *SCN9A, CLDN20, CYP4F11, SOST* | 5 | NRF2 | 0.75 |
| Uniform | Immune (IFN-γ) | *KLRD1, SCIMP, ZBP1, SIGLEC8* | 5 | Immune (IFN-γ) | 0.78 |
| Uniform | Keratinizing | *CLDN17, KRT6C, RNF222, SPRR2G* | 5 | Keratinizing | 0.76 |
| Uniform | NR5A1 corner | *NR5A1, BTBD16, NOBOX, LGALS4* | 5 | Late epidermal | 0.36 |
| Uniform | HPV-associated | *BTNL9, KEL, C8G, CEND1* | 5 | HPV-associated | 0.66 |
| Uniform | CYP2F1 corner | *CYP2F1, KLHDC7A, SLC13A2, CEACAM5* | 3 | Mucosal | 0.44 |
| Uniform | SYP corner | *SYP, SFRP5, HBQ1, GUCY2C* | 1 | HPV-associated | 0.54 |
| Uniform | Muscle | *SMYD1, CSRP3, APOBEC2, LMOD2* | 5 | Muscle | 0.79 |
| Uniform | SUSD2 corner | *SUSD2, MUCL1, WNT6, CD24* | 0 | Fibroblast | 0.24 |
