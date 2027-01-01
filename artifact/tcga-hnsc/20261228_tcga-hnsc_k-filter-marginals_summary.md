# TCGA-HNSC: k, filter, samples and marginals tested (summary, 2026-12-28)

**Read this first in later chats, so that nothing has to be recalculated.** It lists every fit made so far and the results of the 2026-12-28 discussion. Exploratory; **not independently reviewed**. Figure 5 is unchanged.

## Main points

- **Figure 5 uses** 502 tumors + 44 normal tissues, regex + 99% distance filter (13,702 genes), Expression marginals, k = 12 (row 16).
- **Uniform marginals with the same recipe work at least as well** (row 20): 8 of 8 starts agree. The corners follow HPV, NSD1 mutation, the hypomethylated subtype and leukocytes more closely. No tested variable clearly favors Expression at k = 12.
- **Uniform is stable from k = 5 to 13** (row 20): 7 or 8 of 8 starts agree at every k tested. From k = 11 on, the HPV, immune, NRF2 and NSD1/hypomethylated corners are separate. At k = 13 all 12 corners of k = 12 are still there (ρ >= 0.82). NRF2 mutation is the one biological variable that favors Expression at k = 13.
- **Ten of the 12 corners match** between the marginals. Only Uniform has the NR5A1 corner (NSD1, hypomethylated); only Expression has C3 and C4.
- **k = 5 and 7 are stable but too coarse.** E (row 19) has no separate immune, NRF2 or technical corner. U (row 20) already has the technical corner at k = 5 and an immune corner at k = 7, but HPV shares that immune corner.
- **The technical corner** is present at every k in rows 16, 17 and 20. Removing the housekeeping list (row 12) or filtering samples (variants) did not remove it either. Not checked here for the published genes (rows 2a, 2b, 3, 18) or the housekeeping-neighbor filter (row 14).
- **Without the 99% distance filter** (row 21) the fits are worse for both marginals: a few normal samples and gland genes take over whole axes and corners, and most corners follow the biology less closely.
- **Missing:** stability in half splits of patients for the current recipe, with either choice of marginals.

## Terms

- **T, N:** 502 primary tumors, 44 normal tissues. **U, E, L:** Uniform, Expression, Landa marginals. Input is TPM (matrix of Kleverov et al.) unless stated.
- **Expressed:** coding genes with TPM >= 1 in at least 10% of the samples. **Published:** the 4,326 genes of Kleverov et al.
- **Regex:** removes 336 of 14,300 expressed genes (T + N; 17.9% of their mean TPM): 13 mitochondrially encoded, 87 `RPL/RPS`, 76 `MRPL/MRPS`, 159 `CxorfN`, 1 `LINC`. The immune-receptor patterns match nothing, because those genes are not in the coding list. 196 of the 336 are on the housekeeping list of Kleverov et al.
- **Distance filter (99%, 99.9%, ...):** one pass; removes genes above this quantile of the distance to zero or to the plane, computed at the k of the fit and with the marginals of the fit.
- **Small steps:** starting steps 0.001 in both stages, at most 45,000 iterations. Earlier `coordinate_descent` fits: 0.1 (Omega) and 0.001 (X) in stage 1, 20,000 iterations.
- **Starts agreeing:** every corner matches the start with the lowest loss (Spearman of proportions > 0.95) and none is empty. It does not show stability across patients.

## All fits

Starts agreeing follow the order of k. `*`: the best start itself had an empty corner.

| # | Samples | Gene filter (genes left) | k | Marginals | Starts agreeing |
|---|---|---|---|---|---|
| 1 | 490 T | Published subset (3,871) or expressed (14,245); positivity solver | 5–18 | U, E, L | k = 12: 12 of 12 in all six (rule: Pearson > 0.99); other k in `fit_runs.csv` |
| 2a | 535 (T + N) | Published (4,326) | 9, 12 | U, E | U 8, 4; E 8, 7 of 8 |
| 2b | 548 (all) | Published (4,326) | 9, 12 | U, E | U 7, 7; E 8, 8 of 8 |
| 2c | 535 (T + N) | Expressed (14,305) | 9, 12 | U, E | U 3, 3; E 5, 4 of 8 |
| 2d | 548 (all) | Expressed (14,305) | 9, 12, 18 | U, E | U 4, 4 of 8, 0\* of 6; E 6, 1 of 8, 1 of 6 |
| 2e | 502 T | Expressed (14,305) | 9, 12, 18 | U, E | U 5, 8 of 8, 4 of 6; E 8, 6 of 8, 0\* of 6 |
| 2f | 490 T | Expressed (14,305) | 9, 12 | U, E | U 3, 7; E 8, 5 of 8 |
| 3 | 502 T | Published (4,326) | 12, 14, 16, 18 | U, E | U 3, 4, 0\*, 1; E 4, 1, 1, 1 of 4 |
| 4 | 502 T | Expressed (14,305) | 12, 14, 16, 18 | U, E | U 8 of 8, then 4, 2, 3 of 4; E 6 of 8, then 1, 1, 0\* of 4 |
| 5 | 502 T | Regex (13,969) | 12, 18 | U, E | U 4, 2; E 4, 0\* of 4 |
| 6 | 502 T | Regex + dominant genes removed (13,967) | 10, 11, 12 | E | 2, 3, 2 of 4 |
| 7 | 502 T | Row 6 + housekeeping list removed (10,067) | 9, 10, 11, 12 | E | 4, 4, 4, 4 of 4 |
| 8 | 502 T | Row 6 + most variable genes only (4,997) | 12 | E | 1 of 4 |
| 9a | 502 T | Regex + 99.9% (13,942–13,945) | 9–14, 16, 18 | E | 8, 8, 3, 3, 0\*, 1, 0\*, 1 of 8 |
| 9b | 502 T | Regex + 99.9%, filter at k = 10 for every k (13,943; superseded) | 8, 12, 16 | E | 8, 3, 2 of 8 |
| 9c | 502 T | Regex + 99.9% (13,941) | 12, 13 | U | 6, 6 of 8 |
| 9d | 502 T | Regex + 99.9% (13,943) | 12, 13 | L | 2, 4 of 8 |
| 10 | 502 T | Regex + 99.9%, genes common to U and E (13,934–13,937) | E 12, 13; U 12, 13, 14 | U, E | E 4, 2; U 5, 5, 5 of 8 |
| 11 | 502 T | Regex + 99.9% + isolation check (13,952) | 12 | E | 5 of 8 |
| 12 | 502 T | Regex + housekeeping list removed + 99.9% (10,048; 10,050) | 12, 13 | E | 3, 5 of 8 |
| 13a | 502 T + 44 N | Regex + 99.9%, on the tumor gene list (13,929–13,930) | 12, 13, 14 | E | 3, 3, 3 of 8 |
| 13b | 502 T + 44 N | Regex + 99.9%, own filter (13,942–13,943) | 9, 10, 11, 12, 14 | E | 2, 8, 8, 8, 7 of 8 |
| 14a | 502 T | Regex + housekeeping neighbors + distance filter: 0.0075 + 99.9% (6,419); 0.0075 + 98.8% (6,293); 0.01 + 99.9% (5,095); 0.01 + 98.8% (4,994) | 12 | E | 7, 2, 5, 3 of 8 |
| 14b | 502 T + 44 N | The same four filters (5,476; 5,363; 4,148; 4,073) | 12 | E | 2, 0\*, 2, 4 of 8 |
| 15 | 502 T + 44 N | Regex + 99.75% (13,897), 99% (13,702), 98.8% (13,653) | 12 | E | 3, 3, 1 of 8 |
| **16** | **502 T + 44 N** | **Regex + 99%, small steps (13,702–13,713)** | **9–14, 16, 18** | **E** | **7, 8, 8, 7, 5, 2, 6, 2 of 8 (Figure 5: k = 12)** |
| 17 | 502 T | Regex + 99%, small steps (13,678–13,696) | 9–14, 16, 18 | E | 7, 5, 8, 2, 7, 4, 1, 4 of 8 |
| 18 | 502 T | Published (4,326) | 9 | U, E | U 8; E 3 of 8 |
| **19** | 502 T + 44 N | Regex + 99%, small steps (13,698; 13,709) | **5, 7** | E | 8, 8 of 8 (at k = 5, starts 5 and 6 are identical runs) |
| **20** | 502 T + 44 N | Regex + 99%, small steps (13,707–13,715) | **5, 7, 9, 11, 12, 13** | **U** | **8, 7, 8, 8, 8, 8 of 8** (k = 5, start 4 and k = 7, start 6 had not finished: loss far above the others and still falling) |
| **21** | 502 T + 44 N | Regex only, no distance filter, small steps (13,964) | 7, 9, 11, 12 | U, E | U 3, 0\*, 1, 0\*; E 1, 0\*, 0\*, 1 of 8 (see "Without the distance filter": part of this is the cutoff for empty corners) |

Variants, Expression only, regex + 99.9%, earlier steps:

| Variant | Samples | k | Starts agreeing (of 8) |
|---|---|---|---|
| Raw counts, own filter | 502 T | 12, 13 | 5, 5 |
| Raw counts, genes of the TPM fit | 502 T | 12, 13 | 4, 5 |
| Raw counts | 502 T + 44 N | 12, 13 | 3, 2 |
| Counts / gene length | 502 T | 12, 13 | 3, 3 |
| Counts / gene length | 502 T + 44 N | 12, 13 | 8, 7 |
| Without outlying tumors | 490 T | 12 | 3 |
| Without plate A31N | 471 T | 12 | 6 |
| RIN >= 8 | 372 T | 12 | 7 |
| At least 35 million reads | 473 T | 12 | 5 |
| Controls: 31 or 130 random tumors removed | 471, 372 T | 12 | 2, 2 |
| With normals, without outlying samples | 534 | 12, 13 | 1, 5 |

Solver tests on the genes of row 15 (99%, k = 12): steps of 0.001 5 of 8 with 20,000 iterations and 7 of 8 with 60,000; positivity solver 8 of 8; steps of 0.05 0\* of 8.

Fits on half splits of the tumors exist for rows 3–8, 9a (k = 9–13), 9b–9d, 10 (k = 12) and 11, not for rows 12–21. CPTAC (109 tumors) was fitted alone with E at k = 12 (`261226_CPTAC-HNSC_k12.Rmd`).

**Not tried:** the current recipe with L; with U at k = 10, 14, 16, 18; with U on tumors only; without the regex.

## Uniform against Expression, current recipe (rows 16 and 20)

Strongest association of any corner, in either direction, 502 primary tumors. The interval is a paired bootstrap of U minus E (1,000 draws, strongest corner chosen again, fits held fixed, not corrected for multiple tests). **Bold:** interval excludes zero. Source: `readouts_absolute.csv`.

| Variable | U, k = 9 | E, k = 9 | U, k = 12 | E, k = 12 | U − E at k = 12, 95% interval |
|---|---|---|---|---|---|
| HPV status (AUC) | **0.94** | 0.87 | **0.95** | 0.89 | 0.03 to 0.09 |
| NRF2 pathway mutation (AUC) | 0.69 | 0.72 | 0.75 | 0.79 | −0.10 to 0.01 |
| NSD1 mutation (AUC) | 0.76 | 0.76 | **0.92** | 0.70 | 0.15 to 0.24 |
| Hypomethylated subtype (AUC) | 0.82 | 0.78 | **0.99** | 0.77 (lower) | 0.15 to 0.26 |
| T-cell receptor reads (ρ) | 0.54 | **0.70** | **0.81** | 0.77 | 0.00 to 0.08 (borderline) |
| Leukocytes, methylation (ρ) | −0.54 | −0.51 | **0.66** | 0.47 | 0.14 to 0.23 |
| Purity (ρ) | −0.52 | 0.45 | −0.44 | 0.35 | −0.02 to 0.18 |
| Low grade (ρ) | 0.44 | **0.47** (borderline) | 0.48 | 0.43 | 0.00 to 0.09 (includes zero) |
| Low RIN (ρ), technical | **0.48** | 0.41 | 0.46 | 0.44 | −0.01 to 0.06 |
| Plate (adjusted R²), technical | 0.37 | 0.27 | 0.34 | 0.28 | not computed |

"Lower": the proportion is lower in the positive group.

- **This replaces the table shown earlier in the discussion** (`best_corner_per_readout.csv`, `uniform_minus_expression.csv`), which used positive associations only. What changed: the differences for purity (E, k = 9), leukocytes (U, k = 9) and grade (U, k = 12) no longer exclude zero, and E is now slightly ahead for grade at k = 9.
- **Permutation test** (`readout_permutation.csv`; positive associations, variable shuffled over tumors, best corner chosen again, 10,000 shuffles): p <= 0.0001 for all 40 combinations. This does not show which marginals are better, and it does not adjust for confounders such as tumor site.

### Corners at k = 12

| Figure 5 name (E) | U corner | ρ of proportions | Note |
|---|---|---|---|
| Fibroblast | U4 | 0.93 | same cells |
| Technical | U2 | 0.89 | RIN −0.44 (E), −0.46 (U) |
| C1 | U1 | 0.83 | U1 has only 4 markers |
| Immune | U5 | 0.82 | single cells: E highest in T cells, U in macrophages |
| C2 | U6 | 0.82 | lower grade |
| NRF2 | U3 | 0.73 | mutation ρ 0.33 only in E; SOX2 0.37 in U, 0.28 in E |
| Muscle | U10 | 0.72 | same cells |
| C6 | U9 | 0.72 | normal mucosa |
| HPV-associated | U8 | 0.71 | HPV+ single-cell samples: AUC 0.95 (U), 0.86 (E); 9 HPV+, 14 HPV− |
| C5 | U12 | 0.61 | airway |
| – | U7 (NOBOX, NR5A1) | 0.37 to the closest | hypomethylated ρ 0.57, NSD1 ρ 0.47; not visible in single cells |
| – | U11 (CCL28, MUCL1) | 0.44 to C5 | probably glandular |
| C3 | – | 0.45 to U6 | 8 markers |
| C4 | – | 0.62 to U6 | U6 is matched to C2 |

At k = 9, U has no separate corner for NRF2 and for NSD1/hypomethylated tumors (both in U corner 2).

### Uniform against Expression at k = 5, 7, 11, 13

U / E, same method as above. **Bold:** the marginals that are ahead, where the interval of U minus E excludes zero. Minus sign or "lower": negative association. Source: `readouts_absolute_k-5-7-11-13.csv`.

| Variable | k = 5 | k = 7 | k = 11 | k = 13 |
|---|---|---|---|---|
| HPV status (AUC) | **0.87** / 0.84 | **0.90** / 0.78 (lower) | **0.95** / 0.86 | **0.96** / 0.90 |
| NRF2 pathway mutation (AUC) | 0.63 / 0.65 | 0.67 / 0.67 | 0.77 / 0.70 | 0.78 / **0.84** |
| NSD1 mutation (AUC) | 0.72 / 0.74 | **0.79** / 0.75 (borderline) | **0.91** / 0.74 | **0.91** / 0.71 (lower) |
| Hypomethylated subtype (AUC) | 0.76 (lower) / 0.71 | **0.82** / 0.75 | **0.98** / 0.75 | **0.99** / 0.79 (lower) |
| T-cell receptor reads (ρ) | **−0.47** / −0.23 | **0.76** / 0.31 | **0.80** / 0.75 | **0.81** / 0.74 |
| Leukocytes, methylation (ρ) | 0.30 / −0.24 | **−0.59** / −0.41 | **0.66** / −0.43 | **0.65** / 0.47 |
| Purity (ρ) | **−0.42** / 0.33 (borderline) | **0.49** / 0.44 | −0.45 / 0.41 | −0.41 / 0.33 |
| Low grade (ρ) | 0.42 / **0.47** (borderline) | 0.39 / **0.48** | 0.47 / 0.43 | **0.48** / 0.41 |
| Low RIN (ρ), technical | **0.39** / 0.12 | **0.40** / 0.23 | 0.46 / 0.44 | 0.44 / 0.40 |
| Plate (adjusted R²), technical | 0.35 / 0.13 | 0.34 / 0.14 | 0.35 / 0.28 | 0.27 / 0.26 |

### Uniform corners across k

Corner number at each k that is closest to each corner at k = 12 (ρ of proportions, 502 tumors). Source: `corners_across_k.csv` (script 80).

| Corner at k = 12 | k = 5 | k = 7 | k = 9 | k = 11 | k = 13 |
|---|---|---|---|---|---|
| U1 C1 | 1 (0.47) | 1 (0.58) | 1 (0.99) | 1 (1.00) | 1 (0.99) |
| U2 Technical | 2 (0.88) | 4 (0.92) | 3 (0.95) | 2 (0.99) | 2 (0.96) |
| U3 NRF2 | 4 (0.59) | 2 (0.72) | 2 (0.67) | 3 (0.92) | 5 (0.93) |
| U4 Fibroblast | 1 (0.71) | 1 (0.70) | 4 (0.75) | 4 (0.99) | 3 (0.99) |
| U5 Immune | 1 (0.35) | 5 (0.76) | 4 (0.57) | 5 (0.99) | 4 (0.99) |
| U6 C2 | 3 (0.75) | 3 (0.73) | 7 (0.94) | 6 (0.97) | 6 (1.00) |
| U7 NR5A1 | 4 (0.34) | 2 (0.50) | 2 (0.47) | 9 (0.79) | 8 (0.93) |
| U8 HPV | 4 (0.58) | 5 (0.49) | 5 (0.67) | 7 (0.93) | 10 (0.82) |
| U9 C6 | 3 (0.48) | 3 (0.49) | 6 (0.68) | 8 (0.96) | 9 (0.97) |
| U10 Muscle | 5 (0.59) | 7 (0.82) | 9 (0.90) | 11 (0.94) | 11 (1.00) |
| U11 CCL28 | 4 (0.37) | 6 (0.59) | 8 (0.68) | 10 (0.78) | 12 (0.92) |
| U12 C5 | 4 (0.41) | 6 (0.39) | 8 (0.54) | 9 (0.53) | 13 (0.98) |

- **k = 11** lacks only the airway corner (C5).
- **k = 13** adds corner 7 (CT45A10, SULT4A1, DLL3, MAGEA10): closest to HPV at k = 12 (ρ = 0.69), HPV AUC 0.72, no match in single cells. Few tumors lie near it, so its meaning is open.
- U1 has few markers at k = 11, 12 and 13 (9, 4, 5).

## Without the distance filter (row 21)

Same recipe, 99% filter left out. Sources in `out/20261228_tcga-hnsc_tumor-normal_no-distance-filter_small-steps/`: `starts.csv`, `empty_corner_check.txt`, `contributions.csv`, `corners.csv`, `filtered_corners_found.csv`, `readouts_absolute.csv`.

| | U none | U 99% | E none | E 99% |
|---|---|---|---|---|
| Starts agreeing, k = 7, 9, 11, 12 (of 8) | 3, 0\*, 1, 0\* | 7, 8, 8, 8 | 1, 0\*, 0\*, 1 | 8, 7, 8, 7 |
| Same, dropping only corners of zero mass | 3, 8, 1, 8 | 7, 8, 8, 8 | 1, 2, 2, 8 | 8, 8, 8, 7 |
| Largest contribution of one gene, k = 12 | LCN1 62% | NR5A1 2% | LCN1 68% | SLPI 22% |
| Largest contribution of one sample, k = 12 | 80% | 18% | 87% | 17% |
| Corners with one sample above 20% of the summed proportions, k = 12 | 2 | 0 | 2 | 0 |

- **U at k = 9 and 12:** all starts reach the same solution, but one corner is empty, so there are really 8 and 11 corners.
- **E at k = 12:** all starts agree (ρ >= 0.97). The rule fails because the smallest corner has a mass near the cutoff of 1e-3. E at k = 9 (one empty corner) and k = 11 stay unstable.
- No start stopped before the limit of 45,000 iterations, and several losses were still falling (E, k = 12, best start: 10% over the last tenth). Longer runs could change the unstable fits.
- **The small corners are glands of single normal samples:** CST2/CST4/STATH (salivary) and LCN1/BPIFA1. Every corner with one sample above 20% is led by a normal sample.

Strongest association at k = 12, none / 99%. **Bold:** interval of the difference excludes zero.

| Variable | U none / 99% | E none / 99% |
|---|---|---|
| HPV status (AUC) | 0.91 / **0.95** | 0.89 / 0.89 |
| NRF2 pathway mutation (AUC) | 0.69 / 0.75 | 0.68 / **0.79** |
| NSD1 mutation (AUC) | 0.79 / **0.92** | 0.75 / 0.70 |
| Hypomethylated subtype (AUC) | 0.83 / **0.99** | 0.74 / 0.77 (lower) |
| T-cell receptor reads (ρ) | 0.70 / **0.81** | 0.56 / **0.77** |
| Leukocytes, methylation (ρ) | −0.56 / **0.66** | −0.44 / 0.47 |
| Purity (ρ) | −0.42 / −0.44 | **0.41** / 0.35 |
| Low grade (ρ) | 0.38 / **0.48** | 0.47 / 0.43 |
| Low RIN (ρ), technical | 0.29 / **0.46** | 0.39 / 0.44 |
| Plate (adjusted R²), technical | 0.22 / 0.34 | 0.29 / 0.28 |

- **U, k = 12:** the NR5A1 and HPV corners have no close match without the filter (ρ = 0.50 and 0.51).
- **E, k = 12:** fibroblast (0.95), muscle (0.87) and C6 (0.86) remain; immune (0.63) and C3 (0.52) change most.

## Corner names in the style of Figure 5 (2026-12-29)

Names for the fits of rows 19, 20 and 21 (`84_named_corners.R`; values behind each name in `out/20261229_tcga-hnsc_named-corners/corner_names.csv`). As in Figure 5, only six kinds of corner are named and every uncertain corner is C1, C2, ... within its fit.

- **Rule** (positive associations, 502 tumors): Immune, TCR reads ρ >= 0.6; NRF2, mutation AUC >= 0.70; HPV-associated, AUC >= 0.85; Technical, low RIN ρ >= 0.35 and plate R² >= 0.2; Fibroblast or Muscle, highest marker score in that cell type, at least 0.1 and twice the next type. A corner that meets two rules gets both names ("Immune + HPV").
- **C numbers:** a corner that matches a C corner of Figure 5 (ρ >= 0.6) takes its number if this leaves no gap; the others fill the remaining numbers. The same number in two fits need not be the same corner. For U, k = 12: C1, C2, C5 and C6 match Figure 5; **C3 (NR5A1; NSD1, hypomethylated) and C4 (CCL28) do not**.
- **Check on the named Expression fits:** all names agree at k = 12 and 13. Differences: k = 11, NRF2 + HPV becomes NRF2; k = 10, NRF2 + HPV becomes C3; k = 9, NRF2 + HPV becomes NRF2 and Immune becomes Immune + HPV. The names in use were kept.
- The thresholds were chosen after seeing the values, so a name is a label, not a test.

Number before each name: corner in the fit, as used in the tables above.

| Fit | k | Named corners | Uncertain corners |
|---|---|---|---|
| U, 99% | 5 | 2 Technical, 4 HPV-associated, 5 Muscle | 1 C1, 3 C2 |
| U, 99% | 7 | 4 Technical, 5 Immune + HPV, 7 Muscle | 1 C1, 2 C2, 3 C3, 6 C4 |
| U, 99% | 9 | 3 Technical, 5 HPV-associated, 9 Muscle | 1 C1, 7 C2, 2 C3, 4 C4, 6 C5, 8 C6 |
| U, 99% | 11 | 2 Technical, 3 NRF2, 4 Fibroblast, 5 Immune, 7 HPV-associated, 11 Muscle | 1 C1, 6 C2, 9 C3, 8 C4, 10 C5 |
| U, 99% | 12 | 2 Technical, 3 NRF2, 4 Fibroblast, 5 Immune, 8 HPV-associated, 10 Muscle | 1 C1, 6 C2, 7 C3, 11 C4, 12 C5, 9 C6 |
| U, 99% | 13 | 2 Technical, 3 Fibroblast, 4 Immune, 5 NRF2, 10 HPV-associated, 11 Muscle | 1 C1, 6 C2, 7 C3, 8 C4, 13 C5, 9 C6, 12 C7 |
| E, 99% | 5 | 4 Fibroblast | 1 C1, 3 C2, 2 C3, 5 C4 |
| E, 99% | 7 | 4 Fibroblast, 7 Muscle | 1 C1, 3 C2, 2 C3, 5 C4, 6 C5 |
| U, no filter | 7 | 3 HPV-associated, 4 Technical, 5 Muscle | 1 C1, 2 C2, 6 C3, 7 C4 |
| U, no filter | 9 | 2 HPV-associated, 4 Technical, 5 Muscle | 1 C1, 3 C2, 7 C3, 8 C4, 6 C5 |
| U, no filter | 11 | 5 Immune + HPV, 7 Muscle | 1 C1, 2 C2, 3 C3, 4 C4, 8 C5, 6 C6, 9 C7, 11 C8, 10 C9 |
| U, no filter | 12 | 5 Immune + HPV, 7 Muscle | 1 C1, 2 C2, 3 C3, 4 C4, 8 C5, 6 C6, 9 C7, 10 C8, 11 C9 |
| E, no filter | 7 | 5 Muscle | 1 C1, 2 C2, 4 C3, 6 C4, 7 C5, 3 C6 |
| E, no filter | 9 | 5 HPV-associated, 6 Muscle | 1 C1, 2 C2, 7 C3, 8 C4, 4 C5, 3 C6 |
| E, no filter | 11 | 4 Fibroblast, 6 HPV-associated, 7 Muscle | 1 C1, 3 C2, 2 C3, 9 C4, 8 C5, 5 C6, 10 C7 |
| E, no filter | 12 | 4 Fibroblast, 5 Technical, 7 HPV-associated, 8 Muscle | 2 C1, 3 C2, 1 C3, 10 C4, 9 C5, 6 C6, 11 C7, 12 C8 |

## Expression by k, current recipe (rows 16 and 19)

Best positive association of any corner. Sources: `09_tumor_vs_tumor_normal.csv` (k = 9–18), `corners.csv` of the k = 5, 7 fits.

| k | HPV (AUC) | NRF2 mutation (AUC) | TCR reads (ρ) | Low RIN (ρ) | Plate (R²) |
|---|---|---|---|---|---|
| 5 | 0.84 | 0.65 | 0.22 | 0.12 | 0.13 |
| 7 | 0.78 | 0.67 | 0.31 | 0.23 | 0.14 |
| 9 | 0.87 | 0.72 | 0.70 | 0.41 | 0.27 |
| 10 | 0.84 | 0.70 | 0.71 | 0.47 | 0.32 |
| 11 | 0.86 | 0.70 | 0.75 | 0.44 | 0.28 |
| **12** | **0.89** | **0.79** | **0.77** | 0.44 | 0.28 |
| 13 | 0.90 | 0.84 | 0.74 | 0.40 | 0.26 |
| 14 | 0.87 | 0.84 | 0.75 | 0.38 | 0.25 |
| 16 | 0.87 | 0.84 | 0.71 | 0.43 | 0.30 |
| 18 | 0.93 | 0.85 | 0.70 | 0.44 | 0.29 |

- **k = 5:** CXCL10/interferon (closest to Technical, ρ = 0.62), HPV + NRF2, keratinizing (C2 + C4), fibroblast, normal mucosa (C6).
- **k = 7:** adds muscle and ciliated airway, both larger in normal tissue. HPV and NRF2 still share one corner.

## Genes that dominate an axis

**Contribution** of gene g to axis i: `r_g * Phi[i, g]^2`, which equals the squared singular vector entry `S[i, g]^2`. The contributions to one axis sum to 1. Plots show `sigma_i * Phi[i, g]`, not `Phi`. The warning level of 20% is our own choice. Example, SLPI on axis 9 (E, k = 12): 0.004018 × 7.4426² = 0.223.

Largest contributions at k = 12:

| Marginals, samples | Regex | No distance filter | After 99% |
|---|---|---|---|
| E, T + N (Figure 5) | yes | LCN1 68%, FDCSP 50%, FABP4 44%, STATH 43% | SLPI 22%, KRT13 17% |
| E, T + N | no | LCN1 70%, FDCSP 47%, STATH 43%, FABP4 42% | SLPI 29%, S100A9 15% |
| E, T | yes | FABP4 47%, FDCSP 34% | PI3 25%, FTL 14% |
| E, T | no | FDCSP 39%, FABP4 35% | PI3 28%, FTL 16% |
| U, T + N | yes | LCN1 62%, SCGB2A1 20% | NR5A1 2%, CCL28 2% |

- E, T + N, regex: one gene stays above 20% at every k from 9 to 18 (SLPI, 22–25%). Stricter filters do not help (SLPI 22% at 98.5%); 99.6% gives at most 15%; at 99.8% FDCSP is back at 65%. Largest part of one sample: 87% before, 17% after the 99% filter.
- **No gene on the housekeeping list is removed by the 99% filter** (E, k = 9–18).
- **Mean TPM against the largest contribution of each gene, k = 12:** Spearman −0.32 (U) and 0.61 (E). Shuffling the values within each gene gives −0.44 and 0.67, so the marginals and the spread of each gene are enough to produce these trends; they are not evidence of biology.

## Files

Scripts in `artifact/20261224_fig5_tcga_hnsc/` (71–79 were committed in `0a33a739e0cbaa399cd8c43b2359c5cfdc5f9ee7`; 74 and 79 were later extended to other k, and 80–84 were added; 78 now uses the names of 84):

| Script | Purpose |
|---|---|
| `67_fit_small_steps_ks.R` | fits of rows 16 and 17 |
| `71_fit_k5_k7.R`, `72_k5_k7_figures.R` | row 19: fits; tables, simplices, UMAPs |
| `73_fit_uniform_small_steps.R [k ...]` | row 20: fits; accepts other k |
| `74_uniform_figures.R [k ...]` | U against E: corners, simplices, UMAPs |
| `75_contribution_vs_expression.R`, `76_contribution_permutation.R` | contribution against mean TPM; shuffles and bootstrap |
| `77_readout_permutation.R` | permutation p-values |
| `78_uniform_expression_heatmaps_maps.R` | heatmaps, t-SNE and UMAP of marker scores |
| `79_readouts_absolute.R [k ...]` | table by absolute association (use this one) |
| `80_uniform_corners_across_k.R` | U: corners at each k matched to k = 12 |
| `81_fit_no_distance_filter.R [k ...]`, `82_no_distance_filter_figures.R`, `83_empty_corner_check.R` | row 21: fits; tables, simplices, UMAPs; empty corners and single samples |

Results (in `out/`, not in Git):

- Fits: `20261228_TCGA-HNSC_tumor-normal_q99_small-steps/`, `..._k-5-7/`, `..._uniform/`, each with `fits/{k}_{start}.rds`; row 21: `20261228_TCGA-HNSC_tumor-normal_no-distance-filter_small-steps/fits/{uniform,expression}_{k}_{start}.rds`. Best starts at k = 12: E 6, U 2.
- Figures and tables: `20261228_tcga-hnsc_tumor-normal_q99_small-steps/`, `..._k-5-7/`, `..._uniform/` (lower-case `tcga-hnsc`). For U against E: `k12_1_variables`, `k12_2_cell_types`, `k12_3_tsne_all_cells`, `k12_4_umap_malignant_cells` (PNG and PDF).
- Table of contributions by filter: printed only, from a temporary script. The cutoffs for E, T + N with regex are in `20261228_tcga-hnsc_quantile-test_no-neighbor-filter/quantiles.csv`.

Earlier work: `20261224_fig5_tcga_hnsc.md`, `20261224_fig5_tcga_hnsc/00_plan.md`, `decisions.md` (2026-12-27 and 2026-12-28).

- Figures with corner names: `20261229_tcga-hnsc_named-corners/` (`{q99,no-filter}_{uniform,expression}_k{k}_{simplex,umap}.png`, `k12_1` to `k12_4`). The versions with numbers stay in the folders above.

## Limits

- One cohort. The single cells (GSE181919) were used with earlier fits, so they are not a blind test. CPTAC was not tested for row 20.
- k, the filter and the variables were chosen after seeing results.
- Each choice of marginals has its own 99% filter, so the gene sets differ slightly. The earlier comparison on common genes (row 10, tumors only) points the same way.

## Open

- [ ] Half splits of patients for U and E, k = 12, current recipe (most useful next step).
- [ ] U at k = 10, 14, 16, 18, where E is already fitted.
- [ ] Decide whether Supplementary Table 1 should use rows 16 and 20 instead of the tumors-only fits, and how the text explains the choice of Expression for Figure 5.
- [ ] E at k = 12 without the regex but with the 99% filter, if a reviewer asks.
- [ ] Independent review of rows 19 to 21 before any number enters the manuscript.

GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`. Repository at `eeb1c83fd8428643f05ee0c06941261eadd377ef`; commits after `4024f23fada41e594f8f802034da610b2dc8ed6c` changed captions and `book.yaml` only.
