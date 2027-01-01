# Gene filters used in the DREAM and TCGA analyses (2026-12-26)

Written by Claude Opus 5.6 (TCGA chat) for other agents. It summarizes two exploratory analyses for Figure 5; it is not a decision, and nothing here was newly run. This summary was not reviewed.

- **DREAM** (another chat): `artifact/20261225_fig5_dream.md`; code and tables in `artifact/20261225_fig5_dream/`, mainly `261225_DREAM-benchmark_filters-and-metrics.Rmd` (called "DREAM Rmd" below).
- **TCGA-HNSC** (this chat): `artifact/20261224_fig5_tcga_hnsc.md`; code in `artifact/20261224_fig5_tcga_hnsc/`.
- **Versions:** both analyses are uncommitted (manuscript HEAD `652e424e9c6acebfe66903237a25860f07e512ee`). TCGA used GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`. For the version behind the DREAM scores, see the DREAM files.

## In short

- **DREAM compares filters** by mean expression and gene name. The genes are the same for Uniform, Expression and Landa, and do not depend on k.
- **TCGA uses one filter:** expressed coding genes, the user's name filter, then a distance filter that depends on k and on the sums.
- **DREAM result:** Uniform is most sensitive to rare genes, Expression and Landa to abundant genes. Removing genes by name alone changes little.

## DREAM: definitions

Mean expression is calculated per dataset (DS1-DS4), before scaling: counts per million for raw counts, TPM for TPM. Code: `make_gene_sets()` and `published_filter()` in the DREAM Rmd.

| Filter | Genes kept | Number (raw counts) | Number (TPM) |
|---|---|---|---|
| `all` | mean > 0 | 26,531-26,718 | same |
| `no_rare` | mean >= 1 | 14,879-15,760 | 13,288-14,222 |
| `no_abundant` | all but the 400 highest means | 26,131-26,318 | same |
| `neither` | `no_rare` and `no_abundant` | 14,479-15,360 | 12,888-13,822 |
| `coding` | `no_rare` and protein coding | 13,611-14,188 | 11,911-12,465 |
| `published` | see below, always chosen on TPM | 9,252-9,269 | same |
| `markers` | 20 markers per cell type | 240 | 240 |
| `regex` | `all` without the user's name filter | 24,363-24,546 | same |
| `regex_no_rare` | `regex` and `no_rare` | 14,389-15,160 | 12,691-13,485 |
| `regex_adapted` | `all` without the adapted name filter | 23,680-23,836 | same |
| `regex_adapted_no_rare` | `regex_adapted` and `no_rare` | 14,367-15,120 | 12,537-13,293 |

Source: DREAM Rmd, section "Gene filters", table "Number of genes".

- **Published** (the agent's reconstruction of Kleverov et al. 2026): genes with mean TPM > 0; drop RPL/RPS, LOC, C-orf and SNOR names; keep the 15,000 with the highest median absolute deviation; then drop cell-cycle, housekeeping, mitochondrial, ribosomal and RNA genes.
- **User's name filter** (`REGEX_ORIGINAL`): non-coding names (LOC, orf, SNOR, LINC, clone names, -AS), MT-, MRPL/MRPS, rRNA, RPL/RPS, and immune receptors (IGH/K/L, TRA, TRB).
- **Adapted name filter** (`REGEX_ADDED`, `REGEX_PROTECTED`): also removes RNA5S-like genes, other small RNAs, nuclear copies of mitochondrial genes, and TRG/TRD. It protects RPS6K, MORF4L, IGHMBP2 and IGLON5, which match by accident.
- **Markers** come from the pure samples, so they are not available for real tumours.

## DREAM: results

Error = 1 - r^2 between estimated and true proportions, median over 44 cell type-dataset pairs (lower is better).

**Raw counts**, best of 8 starts (`raw_counts.csv`; name filters: DREAM Rmd, table "Median over 44 pairs (DS1-DS4)"):

| Filter | Uniform | Expression | Landa |
|---|---|---|---|
| `all` | 0.72 | 0.37 | 0.39 |
| `no_rare` | 0.32 | 0.41 | 0.38 |
| `no_abundant` | 0.72 | 0.31 | 0.32 |
| `neither` | 0.31 | 0.33 | 0.31 |
| `coding` | 0.29 | 0.41 | 0.41 |
| `published` | 0.33 | 0.33 | 0.37 |
| `regex` | 0.72 | 0.35 | 0.42 |
| `regex_no_rare` | 0.31 | 0.40 | 0.40 |
| `regex_adapted` | 0.68 | 0.39 | 0.37 |
| `regex_adapted_no_rare` | 0.30 | 0.40 | 0.41 |

**TPM**, best of 8 starts, but 4 for `no_rare`, `no_abundant` and `neither` (`deconvolution_rescored.csv`):

| Filter | Uniform | Expression | Landa |
|---|---|---|---|
| `all` | 0.73 | 0.65 | 0.61 |
| `all` without RNA genes (`all-RNA`) | 0.73 | 0.53 | 0.47 |
| `no_rare` (`low1`) | 0.38 | 0.66 | 0.63 |
| `no_abundant` | 0.72 | 0.43 | 0.35 |
| `neither` | 0.36 | 0.37 | 0.33 |
| `coding` | 0.32 | 0.45 | 0.46 |
| `published` | 0.31 | 0.46 | 0.47 |
| `markers` | 0.18 | 0.19 | 0.18 |

- **Gain from `no_abundant` on raw counts is modest:** mean 0.04 for Expression (95% interval 0.00 to 0.08, just includes zero), 0.06 for Landa (0.02 to 0.11), 0.00 for Uniform (`contrasts.csv`).
- **The gain is larger on TPM**, where one 5.8S rRNA gene holds 46-49% of the total, against 3% of counts (`top_gene_share.csv`). The DREAM note calls this a likely reason, not a proven one.

## TCGA-HNSC: procedure

Input: TPM of Kleverov et al., 502 primary tumours.

1. **Expressed coding genes:** protein coding, TPM >= 1 in at least 10% of the 548 samples (14,305 genes).
2. **Name filter:** the user's regex, protecting RPS6K, MORF4, IGHMBP2 and IGLON5 (13,969 genes left).
3. **Distance filter:** remove a gene above the 99.9% quantile of either distance:
   - `zero_distance`: distance to the origin within dimensions 2 to k;
   - `plane_distance`: distance to the plane of the first k dimensions.

Rules set by the user: calculate the distances at the k of the fit, and use one pass unless obvious outliers remain. Each choice of sums uses its own scaling, so the removed genes differ.

- **Own filter** (one per k and sums): Expression removes 26 genes at k = 12 and 25 at k = 13, for example FDCSP, FABP4 and ODAM (`261226_TCGA-HNSC_k-9-13.Rmd`).
- **Common gene set** (one per k): remove genes flagged by Expression *or* Uniform, then fit both to the same genes: 13,934 / 13,935 / 13,937 genes at k = 12 / 13 / 14 (`261226_TCGA-HNSC_common-genes.Rmd`, `flag_genes()`). Use this to compare sums, so that the filter cannot explain a difference.

## Differences

| | DREAM | TCGA |
|---|---|---|
| Data | Mixtures with known proportions, raw counts and TPM | Tumours without known proportions, TPM |
| Rare genes | Mean >= 1 (tested) | TPM >= 1 in at least 10% of samples (always) |
| Abundant genes | Top 400 removed (tested) | Not tested |
| Distance filter | Not tested | 99.9% quantile |
| Depends on k and sums | No | Yes; the common gene set depends only on k |
| Solver | `positivity` | `coordinate_descent` |
| k | From the truth | 12 and 13 for biology |

## Limits

- The DREAM agent chose the cut-offs (1 per million, top 400). Its sweep shows a gradual effect, not a special value (`sweep.csv`).
- DREAM name filters were fitted on raw counts only, and that part was not independently reviewed.
- DREAM has four in-vitro datasets made from the same purified cells, so they are not four independent confirmations.
- The two analyses differ in data, solver and k, so DREAM scores do not predict TCGA results.

## Open question

Would removing the most abundant genes change the Expression corners in TCGA? Not run, and not yet approved by the user. DREAM gives only an indirect hint: part of its TPM gain may come from RNA genes such as rRNA (removing those alone lowers the Expression error from 0.65 to 0.53), which the TCGA filter already excludes by keeping only coding genes, and DREAM did not test `coding` together with `no_abundant`.
