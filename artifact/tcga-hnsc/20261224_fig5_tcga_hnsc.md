# Figure 5 exploration: what GDS finds in TCGA-HNSC (2026-12-24)

Exploratory. No figure, manuscript text or decision was changed; nothing is committed. Scripts, tables and the plan (`00_plan.md`, later additions marked) are in `artifact/20261224_fig5_tcga_hnsc/`; large files are in `out/20261224_fig5_hnsc/` (ignored) and `~/data/`. Paths below are relative to the first folder.

## Answer

- Without hand-curating genes, GDS with Expression sums gives 12 corners that every random start reproduces. **Seven have a clear reading, return in both halves of the cohort, and follow their own marker proteins in an independent cohort:** invasive edge, interferon, fibroblast, three squamous states, and an immune-poor SOX2/AKR1C state. Muscle and salivary/airway corners also pass, but probably reflect neighbouring tissue.
- **No finding is firmly Expression-only.** The best candidate is the interferon corner, which is sharper than any Uniform corner in TCGA but not significantly so in CPTAC.
- **Bonus from Uniform sums:** HPV-positive tumours, NSD1-mutant/hypomethylated tumours, and overall immune infiltration.

## Setup

- Expression data: the TPM matrix of Kleverov et al. 2026 (548 samples), from the archive linked in `artyomovlab/dualsimplex_paper` (commit `7113f89b454887cd29793c859ad67358c1da92d7`).
- Main fit: 490 primary tumours, 14,245 protein-coding genes with TPM >= 1 in at least 10% of tumours. 12 of 502 tumours were dropped because one tumour held more than 25% of an axis under at least one scaling (`dropped_tumours.csv`).
- `GeneralDualSimplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`), positivity solver, k = 12. All 12 random starts gave the same corners (`fit_runs.csv`).
- Outside checks: DNA purity, methylation leukocyte fraction, mutations, copy number, RPPA proteins. Independent cohort: CPTAC HNSCC, RNA and proteome of 109 tumours. GTEx v10 and 44 TCGA normal samples (not in the fit).

## Corners under Expression sums

"Halves" = splits (of 10) in which both halves of the cohort, refitted alone, return the corner (`half_stability.csv`). "CPTAC protein" = Spearman correlation of the transferred corner with its own marker proteins (`cptac_validation.csv`). Other numbers are Spearman correlations across TCGA tumours (`component_protein.csv`, `corner_associations.csv`).

| Corner | Reading | Halves | CPTAC protein | Other support |
|---|---|---|---|---|
| E2 | invasive-edge basal (LAMC2, COL17A1, CAV1) | 10 | 0.78 | caveolin-1 protein 0.58, PAI-1 protein 0.51, hypoxia score 0.36 |
| E5 | interferon (CXCL10, IDO1, TAP1, GBP5) | 10 | 0.75 | TCR reads 0.70, HPV 0.32 |
| E8 | collagen-producing fibroblasts | 10 | 0.83 | fibronectin protein 0.54, purity -0.28 |
| E4 | epidermal squamous (KRT1, KRT10, LCE) | 9 | 0.90 | grade -0.43 |
| E7 | cornified squamous (PI3, SPRR2, KLK) | 10 | 0.84 | grade -0.34 |
| E9 | mucosal squamous (KRT4, KRT13, CRNN, MAL) | 10 | 0.64 | annexin-1 protein 0.56; normal mucosa |
| E1 | SOX2/GPX2/AKR1C, immune-poor | 10 | 0.72 | leukocyte -0.45, purity 0.42, larynx 0.30, 3q gain 0.28 |
| E11 | muscle | 10 | 0.76 | probably neighbouring tissue |
| E10 | salivary/airway secretory | 9 | 0.63 | larynx 0.32; probably neighbouring tissue |
| E3 | ribosomal and other short transcripts | 10 | 0.07 | **not supported**, possibly RNA quality |
| E12 | FDCSP/ODAM/ERBB2 | 8 | 0.12 | **not supported** |
| E6 | FABP4/KRT15 | 3 | 0.51 | **unstable** |

Gene lists: `corners_k12.txt`. All nine published components can be located among the corners; the HPV one is weak under Expression.

**Loss of mucosal identity.** The mean E9 share is 0.44 in 44 normal samples and 0.03 in 43 matched tumours (paired Wilcoxon p = 1.4e-6, `14_discriminate.R`). Loss of KRT4/KRT13 in this cancer is known; the corner measures it per tumour. Uniform also sees it (U7, 0.40 against 0.05 with the same weights; `normal_projection.csv`).

## Expression against Uniform, same tests for both

Best corner per scaling at k = 12, with a bootstrap 95% interval for Expression minus Uniform. The intervals hold the fits fixed, so treat them as exploratory.

| Readout | Expression | Uniform | Interval |
|---|---|---|---|
| Interferon score (same RNA data) | 0.77 | 0.61 | 0.12 to 0.21 |
| Purity (DNA) | 0.42 | 0.31 | 0.05 to 0.18 |
| Interferon proteins given leukocyte proteins, CPTAC | 0.46 | 0.37 | -0.03 to 0.16 |
| Epidermal and mucosal genes from GTEx, weaker of the two | 0.62 | 0.60 | -0.07 to 0.10 |
| HPV status | 0.42 | 0.56 | -0.19 to -0.07 |
| Hypomethylated subtype | 0.31 | 0.56 | -0.32 to -0.17 |
| NSD1 mutation (PASS calls) | 0.26 | 0.45 | -0.26 to -0.12 |
| Leukocyte fraction (methylation) | 0.36 | 0.63 | -0.33 to -0.20 |

Sources: `best_corner_contrasts.csv`, `cptac_transfer_contrasts.csv`, `mutation_contrasts_pass.csv`, `20_review_fixes.R`.

- Uniform's HPV and NSD1 corners (U10, U9) rest on weakly expressed genes: the median TPM of their 100 marker genes is 3.1 and 2.6 (`corners_k12.txt`).
- Across 191 RPPA proteins the two scalings are equal (median best correlation 0.21 and 0.20). Seven proteins favour Expression and one favours Uniform by their own intervals; none passes FDR 0.05 (`protein_scan.csv`).
- Landa gives nearly the same corners as Expression (r >= 0.88).

## Failed predictions and limits

- **Expression is not better overall.** Uniform predicts most outside readouts as well or better, with and without gene curation (`validator_cv_tumour.csv`).
- **"Uniform merges the squamous programmes" is withdrawn.** With genes defined in healthy GTEx tissue, Uniform separates epidermal from mucosal as well as Expression does.
- **Read-sampling noise does not explain the differences.** Its share of the variance of Z is below 0.5% under any scaling for the genes used, and about 3.0% at most (Uniform, all detected genes; `thinning_variance.csv`). The counting-noise argument of Figure 1 does not transfer directly to these deep data.
- **Refitting CPTAC from scratch.** Only E1, E5, E8 and E11 passed the preset r >= 0.5. E2 reached 0.47; E4, E7 and E9 failed (0.37, 0.06, 0.36). Their CPTAC support comes only from transferred TCGA profiles.
- **Interferon in CPTAC failed the preset criterion:** E5 follows interferon (0.38) less than leukocyte proteins (0.52). It also weakens when normal samples join the fit (r = 0.49, `robustness.csv`).
- **Single cells:** the three squamous scores overlap within tumours (r 0.33 to 0.66), so they are signatures, not separate cell types.
- **Survival is only suggestive.** E2 goes with shorter survival after adjustment for age, HPV and stage (log hazard ratio per SD 0.21 to 0.24, p = 0.009 to 0.002), but FDR over the 24 corners is 0.11 to 0.05. U1 is similar (`survival_fixed.csv`).
- **"Shares" are fitted coordinates.** About 14% of entries are negative under either scaling, and Uniform's reach 1.24. Shares transferred to CPTAC or normal samples are non-negative.
- **Chosen after seeing data:** the outlier rule, k = 12 and the focus on these corners. The outlier rule matters more for Uniform (U7 0.48 and U9 0.54 when the 12 tumours return).

## Does the published result depend on ad hoc filtering? (`coordinate_descent` only)

**Samples.** The 548 samples are 502 primary tumours, 2 metastases and 44 normal samples. The published fit used 535 samples and 4,326 genes after filtering from 56,655 genes (Kleverov et al. 2026, Additional file 3, Table S2). Neither their analysis nor ours holds out TCGA samples; CPTAC (109 tumours) is our outside cohort.

**Runs.** Solver: `coordinate_descent` only, with the published start (`select_x`, ported) and penalty schedule, chosen on fit quality (`cd_pilot.csv`). "Coding" = coding genes with TPM >= 1 in at least 10% of the 548 samples, including ribosomal and mitochondrial genes (14,305). The 13 removed samples are not named in the paper; our 535 set is rebuilt from their steps. All fits ended at the update limit (`cd_runs.csv`).

Best corner per readout, Uniform sums, k = 12 unless stated (`cd_compare.csv`):

| Genes | Samples | One-sample corners | Leukocyte | Hypomethylated | NSD1 | HPV | Published signatures |
|---|---|---|---|---|---|---|---|
| paper | 535 (published) | 0 | 0.64 | 0.57 | 0.46 | 0.57 | 8 of 9 |
| paper | 548 | 0 | 0.65 | 0.57 | 0.46 | 0.56 | 9 |
| coding | 535 | 2 | 0.63 | 0.38 | 0.34 | 0.55 | 8 |
| coding | 548 | 3 | 0.33 | 0.39 | 0.33 | 0.52 | 8 |
| coding | 502 tumours | 1 | 0.49 | 0.48 | 0.38 | 0.54 | 9 |
| coding | 502 tumours, k = 18 | 1 | 0.64 | 0.57 | 0.42 | 0.56 | 9 |
| coding | 490 tumours | 0 | 0.63 | 0.56 | 0.44 | 0.56 | 8 |

- **Gene curation is not needed; control of outlier samples is.** With only non-expressed coding genes removed and all 548 samples kept, single samples take corners, and the leukocyte, hypomethylation and NSD1 signals weaken (bootstrap intervals against paper/535 exclude zero, `cd_compare_bootstrap.csv`). Dropping normal samples and 12 outlier tumours restores them without gene curation. Our own 12-tumour rule is also a filter.
- **More corners can replace the outlier filter in tumours:** 502 tumours at k = 18 recover these signals. With all 548 samples, k = 18 recovers leukocytes (0.64) but not hypomethylation (0.38), and the best run lost a corner.
- **The paper's gene filter protects against outliers at k = 12, not at k = 9.** At k = 9, keeping all 548 samples lowers leukocyte from 0.64 to 0.43 and hypomethylation from 0.47 to 0.32.
- **The preset criterion is only half met.** Readouts favour the published filtering over coding/548; the nine signatures do not (8 of 9 for both at k = 12; 9 and 8 at k = 9). The signature test is lenient (half the genes within a corner's top 2%).
- **Expression sums:** HPV, hypomethylation and NSD1 barely change with filtering, but immune signals do: T-cell receptor reads are 0.77 (paper/535), 0.65 (coding/490) and 0.41 (coding/548).
- **Solver check:** on coding/490 at k = 12, `coordinate_descent` returns the positivity corners (r >= 0.98 for all Uniform corners; 0.78 to 0.99 for Expression, where E6 and E12 merge). CPTAC protein support, recomputed with closed-form least squares instead of the earlier non-negative fit, is 0.68 to 0.91 for the seven main programmes (`cd_proteins.csv`). These numbers replace the "CPTAC protein" column above for any later use.
- **Not tested:** other expression cut-offs. Not independently reviewed.

## k = 18 on the 502 tumours

Self-contained report with code: `261224_TCGA-HNSC_k18.Rmd` and `.html` (12 starts, so numbers can differ slightly from the table above, which also uses 489 shared tumours). With Uniform sums, 9 of 18 corners return in both halves of the cohort in all 5 random splits (invasive edge, GSTP1/S100A2, fibroblast, NRF2/xenobiotic, T/NK, cornified, hypomethylated/NSD1, HPV, muscle), 3 in 3 of 5 (mucosal, cancer-testis antigens, salivary/airway) and 6 in at most 1. **So k = 18 is not 18 reliable programmes.** Not independently reviewed.

## Review

Codex GPT-6.3-Astra reviewed an earlier version (`../handoff/20261224-0725_astra_fig5_tcga_review_response.md`). Its verdict, withdraw "three squamous programmes instead of one", is adopted. Rerun in `20_review_fixes.R`:

- PASS-only mutations: one NSD1 call removed, conclusion unchanged.
- Missing stage was coded as early stage: corrected; survival weakened as stated above. `corner_associations.csv` still holds the old survival and mutation rows.
- Matched CPTAC weights for both scalings: the interferon and squamous contrasts include zero under every choice. Protein support for E1, E2, E5 and E11 is at least 0.65 in all four variants; E7, E8 and E9 depend more on the choice (0.39 to 0.85).
- CPTAC RNA units: the matrix behaves like counts (slope 1.29 on log2 gene length), so the length correction is appropriate (`21_cptac_units.R`).
- Not done: repeating the whole fit and selection across patient resamples. The reruns and this rewrite have not been reviewed again.

## Possible message for Figure 5

"Without gene curation, GDS separates a head and neck cohort into tumour states and surroundings supported by proteins in a second cohort; the choice of sums sets the emphasis: abundant cell-state programmes under Expression, groups marked by weakly expressed genes under Uniform."

Panels: (A) cohort and stability; (B) corners with marker genes and TCGA proteins; (C) CPTAC protein support; (D) normal against tumour, mucosal corner; (E) readouts for both scalings, including HPV and NSD1.

## Stability sweep and single-cell validation (2026-12-25)

Two reports in `artifact/20261224_fig5_tcga_hnsc/`: `261225_TCGA-HNSC_stability.html` (k = 12, 14, 16, 18; Uniform and Expression; published and expressed genes; stratified half splits) and `261225_TCGA-HNSC_biology.html` (k = 12, validated in GSE181919). The rule and criteria, and the fallback to k = 12 after the rule failed its check for Expression, are in `00_plan.md`. GeneralDualSimplex 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`). Not independently reviewed.

A third report, `261225_TCGA-HNSC_informative-genes.html`, repeats k = 12 and 18 without ribosomal, mitochondrial and unnamed genes, and holds the UMAPs of genes and tumours. It also finds that the ribosomal-type corner (Expression 3, Uniform 3) looks technical: short marker genes and a sequencing-plate effect.

A fourth report, `261225_TCGA-HNSC_expression-filter.html`, looks for a gene filter for Expression sums. Suggested: the regex filter plus removal of genes that hold more than 20% of an axis (FDCSP, FABP4), with k = 10. The technical-looking corner stays with every gene filter that keeps the corners reproducible.

A fifth report, `261225_TCGA-HNSC_rank-and-plate.html`, holds the scree plot for this filter, the plate effect and the plot of distance to zero against distance to the plane. The scree plot does not single out k = 10. Corner 4 follows RNA integrity (Spearman -0.46) and is highest on plate A31N. It also tests a 99.5% and 99.9% quantile filter on the two distances (no refit), and shows that the separate gene group far from zero is skeletal muscle.

A sixth report, `261225_TCGA-HNSC_distance-filter.html`, uses the 99.9% distance filter (26 genes removed) at k = 8, 12 and 16 with Expression sums. Only k = 8 passes the rule set before fitting, but k = 12 separates an NRF2 corner from an HPV corner (AUC 0.82 and 0.91), which k = 8 does not. Superseded: the filter was run at k = 10 for every k.

A seventh report, `261226_TCGA-HNSC_k-9-13.html`, runs the filter at the k of each fit, for k = 9 to 13. No k passes every condition: k = 9 and 10 are the most stable but keep NRF2 and HPV in one corner; k = 11 to 13 separate them but have corners with short rays and fewer agreeing starts. k = 12 is suggested (11 of 12 corners found in all five splits).

An eighth report, `261226_TCGA-HNSC_isolated-genes.html`, adds an isolation check to the 99.9% filter at k = 12: a gene far from zero stays if at least 10 genes point in its direction. FDCSP, FABP4 and ODAM are still removed; the gland and muscle genes stay. The gland corner returns in 4 of 5 splits (0 before), the HPV corner in 3 (5 before).

A ninth report, `261226_TCGA-HNSC_biology_k12-k13.html`, describes the biology at k = 12 and 13 with the plain 99.9% filter. The HPV corner is higher in HPV+ samples of GSE181919 (AUC 0.93 at k = 12) and the NRF2 corner in CPTAC tumours with NRF2 pathway mutations (0.79); both tests were written down first. The two k give the same corners except for the gland corner.

A tenth and an eleventh report compare Uniform at the same two k: `261226_TCGA-HNSC_uniform_k12-k13.html` (stability) and `261226_TCGA-HNSC_biology_uniform.html` (biology). Most programmes, including NRF2 and HPV, are found by both. Specific to Expression by the rule written first: the mucosal and S100A7 corners. Specific to Uniform: a corner that follows the hypomethylated subtype and NSD1 mutations, and the gland corner. Expression splits keratinocyte differentiation into two corners (3 and 9) that share one closest Uniform corner (6). The NRF2 test is passed by both; the HPV test is clearer with Expression.

Two more reports add Landa sums at the same two k: `261226_TCGA-HNSC_landa_k12-k13.html` and `261226_TCGA-HNSC_biology_landa.html`. Landa gives nearly the corners of Expression and passes both outside tests, but the best solution at k = 12 comes from only 2 of 8 starts, and the NRF2 corner returns in 2 of 5 splits there. The input is TPM, so this does not test Landa's noise model for counts.

A committee (GPT-6.3 Astra, Gemini 4 Neon) reviewed the comparison of the three sums: `artifact/handoff/20261226_committee_fig5_sums_response.md`. It supports "the choice of sums shifts which programmes are resolved", with Expression and Uniform side by side. It does not support Expression as the better choice, nor the gland corner as specific to Uniform. New fits on one gene set with more starts are needed before the figure.

`261226_TCGA-HNSC_common-genes.html` fits Expression and Uniform to one gene set per k (40 fits, all tumours, no half-splits). The main differences remain: Expression resolves the mucosal programme, Uniform the NR5A1 programme (hypomethylated subtype, NSD1) and stronger immune correlations, Expression the stronger NRF2 correlation. Uniform does not gain the mucosal corner at k = 14.

`261226_TCGA-HNSC_common-genes-splits.html` repeats the common-gene fits at k = 12 in five half splits (80 fits). The mucosal corner of Expression and the NR5A1 corner of Uniform each return in 5 of 5 splits, and the contrast between the sums returns in all 10 halves (`common_splits_parts.png`). The gland corner is stable with neither.

`261226_CPTAC-HNSC_k12.html` fits CPTAC (109 tumours) from scratch with Expression sums at k = 12 (8 fits). Immune, fibroblast, muscle and NRF2 corners return, and the NRF2 corner is again the highest in tumours with NRF2 pathway mutations (AUC 0.82). The keratinizing and late epidermal corners do not return, so the squamous split rests on TCGA. The HPV corner matches a proliferative, high-grade corner although 108 of 109 CPTAC tumours are HPV-negative, so it is not purely an HPV programme. Draft text: `text/result/figure5_TCGA_draft.md`.

`261226_TCGA-HNSC_normal-and-QC.html` adds the 44 normal samples and tests sample QC (Expression sums, 88 fits, no half-splits, no external cohort). Normals add corners for neighbouring tissue (ciliated airway, secretory gland), turn the mucosal corner into a normal-mucosa corner, and at k = 12 cost the NRF2 corner. No sample filter (outlying tumours, plate A31N, RIN >= 8, reads >= 35 million) removes the technical corner. RIN >= 8 keeps all 12 corners. Not independently reviewed.

**Counts instead of TPM (2026-12-26, k = 12 and 13, with and without normals; not independently reviewed).** Scripts `29_counts.R`, `30_counts_same_genes.R`; plan and result in `00_plan.md`. Counts equal TPM x gene length x a sample factor, so only the Expression weights change. The externally supported corners stay; S100A7 and late epidermal are lost, also on identical genes.

**Counts divided by gene length, not by library size (2026-12-26; not independently reviewed).** Scripts `31_length_only.R`, `32_length_only_maps.R`. The TPM corners return (11 of 12 with r >= 0.94 at k = 12), so gene length and not depth caused most of the change seen with counts. With normals the NRF2 corner is lost at k = 12 and 13.

**Without the housekeeping list (2026-12-26, k = 12 and 13, tumors only; not independently reviewed).** Scripts `33_no_housekeeping.R`, `34_no_housekeeping_maps.R`; plan and result in `00_plan.md`. Removing the 4,520 listed genes of Kleverov et al. does not remove the technical corner (plate R2 0.20 and 0.23, main fit 0.27). At k = 12 all corners return, with a weaker NRF2 association; k = 13 adds a corner carried by one tumor.
