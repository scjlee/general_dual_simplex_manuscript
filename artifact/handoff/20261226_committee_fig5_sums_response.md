# Committee response: Expression, Landa and Uniform on TCGA-HNSC

Date: 2026-12-26. Lead: Claude Opus 5.6. Reviewers: GPT-6.3 Astra (Codex) and Gemini 4 Neon (Antigravity), two rounds, read-only.
Briefs: `20261226-0240_committee_fig5_sums_comparison.md`, `20261226-0305_committee_fig5_sums_round2.md`. Checks by the Lead on stored fits: `out/20261226_committee/check.R`, `check_dropout.R` and their logs.

## Consensus

1. Expression as the main choice is not supported as a ranking. Expression and Uniform get equal weight in Figure 5; Landa stays small.
2. Message that the evidence allows: the choice of sums shifts which programmes are resolved.
3. The gland corner is not specific to Uniform; it depends on the gene filter.
4. HPV in single cells: Expression is higher, but the difference is uncertain (6 HPV+ patients).
5. New fits on one gene set per k, with more starts, are needed before the figure is drawn.

## Remaining dissent

- **Starts.** Astra accepts 8 full and 4 per half for both sums (192 fits). Neon asks for 16 and 6 for Expression (248 fits).
- **Uniform at k = 14.** Astra: optional. Neon: a must if the figure discusses the mucosal corner.
- **CPTAC placement.** Neon asks for non-negative placement; that adds a second optimizer, which the author has excluded. Astra asks to call the values coefficients.

## Lead's notes on points that did not hold

- Dropout does not favour the HPV markers of Expression. In malignant cells their median detection is 0.047 and 0.038, against 0.060 and 0.056 for Uniform (`check_dropout.R`).
- One gene set for scoring the splits changes one value (Uniform gland corner at k = 12, 4 to 3 of 5).
- Seurat's module score also draws controls from the same bin without excluding the markers and keeps each control once, so this is the published procedure.

## Round 1, Astra

**Verdict — Figure 5 can support a biological trade-off between choices of sums. It cannot yet support Expression as the preferred method.** The strongest contrast is mucosal differentiation with Expression versus the NR5A1/NSD1 and immune associations with Uniform.

## 1. Assessment of the eight claims

Numbers below are for \(k=12,13\), respectively. CSV names are relative to `artifact/20261224_fig5_tcga_hnsc/`. `B` abbreviates `biology_landa_`.

| Claim | Verdict | Evidence |
|---|---|---|
| 1. Shared programmes | **Supported, with qualification** | Eight reciprocal Expression–Uniform matches, including NRF2 (ρ 0.76, 0.70) and HPV (0.67, 0.63). One is plate-associated. HPV shares only 8 and 5 of 100 markers. `Bclosest.csv` |
| 2. Expression-specific mucosal and S100A7 | **Weaker than stated** | Both satisfy the written rule. Mucosal returns in 5/5 splits twice and passes single-cell support. Uniform has a supported mucosal-like corner at 13 (ρ 0.54, 3/5). S100A7 has only three genes on its ray and fails single-cell support twice. `Bclosest.csv`, `Boverview.csv`, `own_k_corners.csv` |
| 3. Uniform-specific NR5A1 and gland | **Weaker than stated** | NR5A1 is compelling descriptively, with 5/5 splits, hypomethylation ρ 0.56, 0.55 and NSD1 0.45 twice. CPTAC AUC 0.74 twice is exploratory. Gland returns in 4/5 versus 0/5, yet shares 59 and 66 markers with Expression. Neither passes cell-type support. `Bclosest.csv`, `Breadouts.csv`, `Bnsd1.csv`, `Boverview.csv` |
| 4. Clearer HPV, equal NRF2 | **Weaker than stated** | HPV sample AUC 0.93, 0.88 versus 0.75, 0.73, ranks first versus third and second. Only six HPV-positive patients. NRF2 AUC 0.79, 0.79 versus 0.79, 0.77. Both pass, equivalence untested. `Bhpv.csv`, `Bnrf2.csv` |
| 5. Immune readouts favour Uniform | **Supported descriptively** | Methylation leukocytes 0.63, 0.66 versus 0.45, 0.44. TCR reads 0.80, 0.78 versus 0.72, 0.71. TCR uses the same RNA sequencing. `Breadouts.csv` |
| 6. Landa resembles Expression | **Supported for resemblance, solver explanation uncertain** | 10/12 closest matches ≥0.93 at 12. The CYP1A1 prediction failed (0.72). The unstable gland corner reached NSD1 AUC 0.73 at 13. NRF2 returns in 2/5 and 4/5. `Bclosest.csv`, `Bnsd1.csv`, `landa_supported.csv` |
| 7. Uniform steadier | **Supported for starts** | Agreement out of eight is Uniform 6,6, Expression 3,4, Landa 2,4. Mean directly reproduced corners are 8.8,9.2 versus 9,9 versus 8,8.2. `uniform_choice.csv`, `own_k_choice.csv`, `landa_choice.csv` |
| 8. Expression main | **Not supported as a performance ranking** | Stable and supported counts are Expression 7,6, Uniform 5,6 and Landa 5,5. Uniform includes the plate-associated corner. `Boverview.csv` |

**Summary discrepancies found**

- **Major.** Uniform stability says two corners fail at each k. Three fail at 13, including mucosal corner 3 (3/5). “No corner is lost” applies to the best fits only. One other start loses a corner at each k. `uniform_corners.csv`, Uniform HTML, “Starts on all tumours”.
- **Minor.** Uniform biology's shared ρ range 0.63–0.90 covers reciprocal matches. Including Expression’s second differentiation corner lowers it to 0.57. Its TCGA NRF2 0.39 is 0.38 at 13. The “T cell” annotation has macrophages as best single-cell type for both methods. `Bclosest.csv`, `Breadouts.csv`, `Boverview.csv`.
- **Minor.** Expression NRF2 coherence at 12 changes from 10/10 in `biology_uniform_overview.csv` to 9/10 in `Boverview.csv`. The verdict stays unchanged. Other quoted summary numbers checked agree at displayed precision.

## 2. Code and prior rules

**Blocker for attributing differences to sums alone.** The filters follow the later plan but retain different genes. Expression and Landa remove BPIFB1 and MSMB, Uniform retains them. The existing isolation check changes Expression gland recovery from 0/5 to 4/5 (`isolated_compared.csv`). This directly undermines gland specificity.

**Major findings**

- `hnsc_functions.R` computes shares in scaled coordinates. Across sums these represent differently weighted expression. CPTAC instead uses clipped, unscaled profiles and common inverse-root-mean weighted least squares with estimated lengths. This is a reasonable common transfer test, but coefficients can be negative and are different quantities.
- Matching is greedy one-to-one for splits and across k, many-to-one between sums. The written specificity rule is implemented, but a closest unstable match can conceal another stable match. The reference annotation even calls Uniform’s gland corner mucosal at 12 (ρ 0.44, `uniform_supported.csv`).
- Splits are shared and balanced, with site stratified only among HPV-negative tumours. Filtering uses all tumours. Full-to-half recovery benefits from overlap and differs from direct half-to-half reproduction. Five overlapping splits provide limited uncertainty information.
- Module scoring is a custom Seurat-style approximation. Coherence random draws depend on fit order. HPV sample tests include repeated patients. Uniform’s patient-level p at 13 is 0.052 (`Bhpv.csv`). Directional tests match the later plan, but they do not compare methods. NSD1 was added after inspection.
- No Expression k passed the written rule. The later choice was explicit. Moreover, first completed fits precede the stated plan times for Expression, Uniform and Landa (`out/261226_TCGA-HNSC_*/progress.log`). This warrants clarification before claiming prospective specification.

**Minor coding error.** Expression’s `label_dt` recycles 12 retained labels over 13 shares, duplicating corner 1 with AUC 0.5 (`own_k_labels.csv`, HTML recycling warnings). Biology correctly joins `own_k_corners.csv` by method, k and retained ID.

## 3. Threats, ranked

1. **Different gene sets** threaten gland specificity directly.
2. **Method-specific k** could change mucosal and differentiation resolution and the overall ranking. Earlier Uniform k=14 used another filter (`sweep_choice.csv`).
3. **More starts** could change stability and specificity, especially Landa. Six starts lose a corner at 12 (Landa HTML, “Starts on all tumours”).

## 4. Recommended message

Give Expression and Uniform equal prominence. Uniform has stronger immune and NSD1 associations and better start agreement. Expression has a reproducible mucosal programme and higher external HPV marker AUC. Landa merits a compact sensitivity panel. TPM cannot assess its Poisson rationale.

## 5. Acceptable figure wording

> At fixed rank, Expression and Uniform recovered several shared programmes, including HPV- and NRF2-associated programmes. Expression yielded a more reproducible mucosal programme, whereas Uniform yielded a reproducible NR5A1 programme associated with hypomethylation and NSD1 mutation and stronger immune correlations. Landa largely resembled Expression.

Avoid “uniquely discovers”, “superior”, “equivalent”, “validated cell fractions” and causal solver explanations.

## 6. Minimum further analyses

1. **Must, zero fits.** Correct labels, examine alternative stable matches, report patient-level HPV and paired uncertainty, and audit negative transfer coefficients. Determines defensible comparative wording.
2. **Must for scaling-specific claims, 112 fits.** Expression and Uniform on common retained genes at both ranks. Tests whether the differences survive filtering.
3. **Optional, 216 additional fits.** Increase all three methods at 12 to 20 full and eight starts per half. Tests solver sensitivity.
4. **Optional, 28 fits.** Uniform at 14 with the current filter. Tests whether mucosal specificity survives added resolution.

**Evidence limits.** I opened all seven requested PNGs plus `own_k_corners_across_k.png`. I inspected code, CSVs, HTML tables and logs without loading individual binary fits. The analysis directory is untracked at manuscript HEAD `652e424e9c6acebfe66903237a25860f07e512ee`, so no result commit is available. GeneralDualSimplex 0.49.0 checkout `69f2b577787720e0595f7cd17d2318c22e84a67e`. Paired comparative uncertainty and common-gene fits were unavailable.

## Round 1, Neon

**Verdict:** The current comparison does **not** justify presenting Expression as the main Figure 5 choice with Uniform as a contrast (**Blocker**). Two headline specificity calls are confounded by the per-method 99.9% filter and 2-start half splits, several Rmd summaries misstate CSV values, and the evidence actually shows a symmetric trade-off between Expression and Uniform rather than a winner.

### 1. Claims 1–8 and Summary-vs-CSV Mismatches

- **Claim 1 (Most programmes shared): Supported, with caveats.** In [biology_landa_closest.csv], 8/12 corners match on tumour shares (r = 0.63–0.90), though HPV shares only 8/100 (k=12) and 5/100 (k=13) markers, and Expression splits keratinocyte differentiation into two corners (c3, c9 at k=12) mapping to one Uniform corner (c6).
- **Claim 2 (Mucosal and S100A7 Expression-specific): Weaker than stated [Major].** Both meet the coded rule, but Uniform k=13 c3 (`KRT24/KRT13`, r=0.54, 31/100 markers) recovers mucosal and passes GSE181919 (`supported tumour programme`, AUC 0.95 vs Expression 0.87; [biology_uniform_overview.csv]), missing the rule by 1 split (3/5 with 2 starts/half). S100A7 (c6) has 3 ray genes ([own_k_corners.csv]) and fails GSE181919 (`samples_top=0.70`, `not supported`).
- **Claim 3 (NR5A1 and gland Uniform-specific): Split [Blocker for gland; Major for NR5A1].** NR5A1 (c7/c8, 5/5 splits, r=0.33/0.34 to Expression) is **supported in TCGA** (hypomethylated rho 0.56/0.55 vs 0.29/0.29; NSD1 0.45/0.45 vs 0.26/0.24; [biology_landa_readouts.csv]), but **weaker in CPTAC** (post hoc uncorrected AUC 0.74/0.74, p=0.0058/0.0071, n=10; unstable Landa k=13 gland c10 hits 0.73, p=0.0085; [biology_landa_nsd1.csv]). **Gland is NOT supported:** it is a filter artifact—Expression/Landa drop 7 gland genes (`BPIFB1/2, MSMB, MUC5B, PRB3, PRH2, TFF3`) while Uniform keeps 4; keeping them restores Expression gland c11 to 4/5 splits ([isolated_corners.csv]), and Expression already has gland c10 (59–66/100 markers, 0/5 splits).
- **Claim 4 (HPV clearer in scRNA-seq for Expression; NRF2 equal): HPV weaker than stated [Major]; NRF2 supported.** GSE181919 HPV ([biology_landa_hpv.csv]): Expression AUC 0.93/0.88 (`patient_p=0.0012/0.0029`, rank 1) vs Uniform 0.75/0.73 (`patient_p=0.030/0.052`, rank 3/2 behind SYP 0.78), but n=6 HPV+ patients, no formal AUC contrast, 10x dropout favours Expression's abundant markers, and within TCGA Uniform tracks HPV **better** (AUC 0.94/0.93 vs 0.90/0.91, [uniform_labels.csv]/[own_k_labels.csv]; rho 0.54/0.53 vs 0.49/0.49). CPTAC NRF2 ([biology_landa_nrf2.csv]): 0.79/0.79 vs 0.79/0.77 (p<0.001, n=12); TCGA NRF2 favours Expression (AUC 0.84 vs 0.74; rho 0.39/0.38 vs 0.27/0.27).
- **Claim 5 (Immune favours Uniform): Supported in TCGA.** Leukocyte fraction 0.63/0.66 vs Expression 0.45/0.44 (Landa 0.44/0.44); TCR reads 0.80/0.78 vs 0.72/0.71 (Landa 0.73/0.72; [biology_landa_readouts.csv]), though untested formally on these fits.
- **Claim 6 (Landa ≈ Expression; solver-driven instability): Supported, with caveat.** 10/12 (k=12) and 11/13 (k=13) Landa corners have Expression r>=0.91 (exceptions: k=12 c6 `CYP1A1` r=0.72, c10 `ARG1` r=0.75). 6/8 k=12 starts lose a corner ([landa_choice.csv]), making solver failure at 2 starts/half a plausible—but unproven (**unsure**)—cause of lower stability (reproduced 8.0/8.2 vs 9.0/9.0; NRF2 2/5 splits). TPM input also invalidates Landa's Poisson model ([dso-scaling.R]).
- **Claim 7 (Uniform solver steadier): Supported.** Uniform: 6/8 agreeing, 0 lost, min ray 15 ([uniform_choice.csv]); Expression: 3/8 and 4/8 (all 4 at k=13 lose 1 corner), min ray 3 ([own_k_choice.csv]); Landa: 2/8 and 4/8, min ray 3.
- **Claim 8 (Fig 5 recommendation): Not supported [Blocker]** (see Q4).

**Summary-vs-CSV mismatches:**

- **[Major]** [261226_TCGA-HNSC_uniform_k12-k13.Rmd] says *"Two corners at each k do not hold"*; [uniform_corners.csv] has **three** at k=13 (c3=3/5, c10=2/5, c13=0/5).
- **[Major]** [261226_TCGA-HNSC_biology_landa.Rmd] says TCGA readouts equal Expression *"to within 0.05"*; this holds only for positive `max(rho)`, failing on Grade (-0.431 vs -0.379; -0.421 vs -0.362) and Oral cavity (-0.331 vs -0.391) in [biology_landa_readouts.csv].
- **[Minor]** [261226_TCGA-HNSC_biology_uniform.Rmd] cites shared `r = 0.63 to 0.90` (omitting Expression k=12 c9 at **0.57**), cites TCGA NRF2 *"0.39"* (k=13 is **0.38**), and omits `patient_p = 0.052` (Uniform k=13 HPV); stability summaries quote Expression `starts_agreeing = 4` at k=13 without noting all 4 lose a corner; [261226_TCGA-HNSC_biology_k12-k13.Rmd] calls c5 supported T-cell while [biology_k12_k13_overview.csv] labels it `Macrophages`.
- **[Minor]** Cross-report drift: Expression k=12 c8 `samples_coherent` changes `10/10` ([biology_uniform_overview.csv]) to `9/10` ([biology_landa_overview.csv]) from shared RNG state, and `protein_rho`/`nrf2_auc` shift (~0.001, flipping c2 p=0.049 to 0.050) via report-specific `fitted_genes`; [own_k_labels.csv] row 56 is a vector-recycling duplicate for lost corner 13.

### 2. Code Audit and Pre-Registered vs Run Rules

- **Filter [Blocker]:** Per-method 99.9% filtering drives the gland-corner difference ([261226_TCGA-HNSC_isolated-genes.Rmd]), leaks all-tumour information into half splits, and starts from `regex_genes` chosen via an Expression fit.
- **Splits [Blocker]:** `N_STARTS_HALF = 2` (down from 3 planned) while full-fit failure is 62.5–75% confounds `splits_found` with solver failure; full-fit anchoring inflates `corners_in_4_splits` above direct `reproduced`.
- **"Specific" rule [Major]:** Uses many-to-one `max.col` (hiding Expression's second keratinocyte corner), lets 2-start instability (`closest_splits < 4`) manufacture specificity (Uniform k=13 mucosal, Expression gland), and pairs Expression's degenerate k=13 (repeating k=12 after losing a corner) against Uniform's genuine 13-corner fit.
- **Matching [Major]:** `find_supported` uses unthresholded `which.max` against an Expression reference, mislabelling Uniform k=12 gland (r=0.44) as "mucosal" (inflating `supported_in_4_splits` to 7); [hnsc_functions.R] `match_corners` is greedy and ignores extra `ref` rows; `associate()` indexes `seq_len(nrow(share))` instead of `corner_ids` (latent bug), and `best_readout` takes `max(rho)` not `max(abs(rho))`.
- **Module score [Major]:** `unique(unlist(...))` saturates dense high-expression bins, underweighting them vs sparse bins; control pools do not exclude target markers; dropout in 10x scRNA-seq favours Expression's high-TPM markers; cell-type rules pass Uniform's technical c2 (AUC 0.96–0.97) while failing HPV/NRF2/NR5A1.
- **CPTAC placement [Major]:** `place_samples` hardcodes Expression weights (`1/sqrt(rowMeans)`) for all scalings (unfair to Uniform), permits negative unconstrained WLS shares before `colSums`, and uses report-specific `fitted_genes`.
- **One-sided tests [Major]:** GSE181919 HPV pseudoreplicates 23 samples across 6 HPV+ patients (`exact=F` on tiny n), with no formal cross-scaling AUC comparison; CPTAC NSD1 is post hoc and uncorrected across 12/13 corners (Bonferroni > 0.05); neither cohort is blind.
- **Use of [own_k_corners.csv] [Major]:** Its `splits_found` uses `common_genes` intersected across `k = 9..13` (dropping muscle + gland genes), whereas Uniform/Landa intersect only their own `k = 12..13` fits, so stability is scored on different gene sets across methods and imports Expression's degenerate k=13.
- **Pre-registered vs run [Major]:** [00_plan.md] originally specified identical genes/k/starts; no k passed Expression's five rules (k=12 chosen post hoc; condition 5 added post-sweep); an earlier sweep picked k=14 for Uniform ([sweep_choice.csv]), yet Uniform/Landa were tested only at k=12,13; half starts dropped 3→2; NSD1 was added post hoc.

### 3. Threats to Conclusions (Ranked)

1. **More starts (highest):** Directly threatens Landa's stability gap, Expression's lost k=13 corner, and every specificity call relying on `splits_found` (Uniform k=13 mucosal, Landa NRF2).
2. **One shared gene set (second):** Immediately overturns Uniform gland specificity (already shown in [isolated_corners.csv]) and removes cross-method `common_genes` mismatch.
3. **Method-specific k (third):** Threatens Expression mucosal specificity (Uniform gains GSE181919-supported mucosal at k=13 and favoured k=14 earlier) and avoids comparing Uniform against Expression's degenerate k=13.

### 4. Claim 8 Critique and Alternative Figure 5 Message

Claim 8 follows the author's preference, not the data. Uniform is steadier in the solver (6/8 vs 3/8, min ray 15 vs 3), stronger on immune (+0.18–0.22 leukocyte, +0.07–0.08 TCR), hypomethylated/NSD1 (NR5A1), and TCGA HPV (AUC 0.94 vs 0.90); Expression is stronger on TCGA NRF2 (AUC 0.84 vs 0.74), clearer on small-N GSE181919 HPV (dropout-favoured), and resolves mucosal at k=12.

**Strongest alternative message:** Frame Figure 5 as a **side-by-side demonstration of how row/column sums steer what GDS resolves on the same real tumour cohort**—Expression weighting abundant epithelial/mucosal/NRF2 programmes, Uniform surfacing lower-expression subtype/immune axes (NR5A1, leukocyte/TCR) with cleaner simplex geometry—with Landa as a brief note showing row sums dominate over column sums on TPM (not a count-noise test).

### 5. Allowed Claims Now (≤3 Sentences) and Wording to Avoid

1. On 502 TCGA-HNSC tumours (k = 12–13), Expression and Uniform sums recover the same core tumour and stromal programmes—including basal edge, epidermal differentiation, fibroblasts, muscle, immune/IFN, NRF2, HPV, and a technical plate/RIN axis—and both validate NRF2 mutations equally in CPTAC (AUC 0.77–0.79).
2. The choice of sums shifts emphasis: Uniform yields steadier coordinate-descent convergence, stronger TCGA leukocyte/TCR correlations, and a reproducible NR5A1 corner tracking the hypomethylated/NSD1 subtype (CPTAC NSD1 exploratory AUC 0.74), whereas Expression tracks TCGA NRF2 more closely, shows higher single-cell HPV separation in GSE181919 (6 HPV+ patients), and resolves a mucosal corner at k = 12.
3. On TPM data, Landa sums closely reproduce Expression corners (most r ≥ 0.91) with lower solver steadiness, reflecting shared row-sum structure rather than a test of Landa's count-noise model.

**Avoid:** *"Expression outperforms/is preferred over Uniform"*; *"gland is Uniform-specific"*; *"mucosal is Expression-only"*; *"confirms/proves"* for CPTAC NSD1 or GSE181919 HPV superiority; *"Landa's noise model fails/tested"*; *"supported T-cell corner"* when GSE181919 assigns Macrophages.

### 6. Smallest Further Analyses (Ranked)

1. **[Must, ~240–288 new fits]** Re-run k=12,13 with more starts (e.g., 16 full, 8/half), inside-half filtering, and one shared `common_genes` for split scoring. *Changes:* separates solver failure from sums for Landa/Expression and fixes `splits_found` (mucosal, NRF2).
2. **[Must, 0 fits]** Fix evaluation code: Uniform-matched CPTAC weights, exact patient-level and paired/bootstrap cross-scaling AUC/rho contrasts, one-to-one `match_corners` for specificity/`find_supported`, `max(abs(rho))`, and the `own_k_labels.csv`/RNG bugs. *Changes:* tests whether CPTAC, HPV, and immune contrasts survive fair scoring.
3. **[Must, ~56–88 fits]** Run Uniform at its own k (k=14, and optionally k=15) with ≥8 starts/half. *Changes:* tests whether Uniform stabilizes mucosal cleanly.
4. **[Must if keeping gland comparison, ~56–112 fits]** Fit all three sums on one matched gene set at k=12 (or drop gland specificity completely). *Changes:* decouples filter from sums.
5. **[Optional, 0 fits]** Expression-matched/pseudobulk GSE181919 HPV check. *Changes:* checks 10x dropout bias (**unsure** how much explains Uniform's 0.75 vs 0.93).
6. **[Optional, ~56 fits]** Run Landa on raw TCGA counts at k=12,13 only if claiming to evaluate Landa's noise model.

### Visual Materials Opened and Unavailable Evidence

- **Opened (11 PNGs):** [own_k_k12_dimensions.png], [uniform_k12_dimensions.png], [landa_k12_dimensions.png], [uniform_umaps.png], [landa_umaps.png], [biology_uniform_readouts.png], [biology_landa_readouts.png], [own_k_umaps.png], [biology_k12_malignant_cells.png], [biology_uniform_k12_malignant_cells.png], [biology_landa_k12_malignant_cells.png].
- **Unavailable evidence:** Uniform/Landa fits at method-selected k; shared-gene-set fits across all three sums; per-half-split lost-corner/convergence summaries (`.rds` files uninspected under read-only no-code rules); formal cross-scaling AUC/correlation tests; scRNA-seq marker overlap counts and CPTAC negative-share rates; raw-count TCGA fits for Landa.

## Round 2, Astra

## 1. Revised verdicts

**Claim 3 — Split the verdict.** NR5A1 has stronger support. The gland specificity claim fails even under common-gene rescoring, falling from 4/5 to 3/5 splits at k = 12.

**Claim 5 — Strengthened.** Both immune associations favour Uniform with paired intervals excluding zero. The converse holds for TCGA NRF2 mutations. These intervals are conditional on the selected fits and omit fitting uncertainty.

**Claim 7 — Strengthened.** Uniform loses no corners in the best half fits. However, half-start agreement uses Pearson profile correlations, whereas full-start agreement uses Spearman share correlations. Report these separately.

**Claims 2, 4 and 6 — Qualifications remain.** No hidden stable match undermines the specificity rule. Patient-level HPV differences remain uncertain. Detection was measured across all cells, whereas the HPV test uses malignant cells. CPTAC supports NRF2 robustness, but the NSD1 advantage depends substantially on placement weights. Call the transferred quantities coefficients given the negative values.

I withdraw the plan-timing objection conditional on the Lead’s session-log verification. Claims 1 and 8 remain unchanged.

Evidence: `out/20261226_committee/check.R` and `check.log`, §§1–5. Untracked results at `652e424e9c6acebfe66903237a25860f07e512ee`.

## 2. Required analysis

**Yes.** Accept the proposed 192 fits as the only required new fits. Uniform k = 14 is optional for a fixed-rank comparison.

One essential check requires no additional fits. Report results using both the first two and all four half starts, keeping full fits fixed. This separates the effect of additional starts from the common-gene comparison. Use common scoring genes throughout.

## 3. What would change the message?

If common-gene fits yield stable reciprocal counterparts for mucosal, S100A7 and NR5A1 at both ranks, I would withdraw “shifts which programmes are resolved.” If immune and NRF2 differences persist, the message becomes **“The choice of sums changes how strongly recovered programmes track biological readouts.”**

If only NR5A1 remains distinct, narrow the claim to that programme. Persistent solver failures would require describing the comparison as exploratory.

**Visual evidence.** I opened all seven requested PNGs and `own_k_corners_across_k.png` in round one. No new visual materials were supplied. The session log and proposed common-gene refits were unavailable for independent inspection.

## Round 2, Neon

**Verdict:** [check.log] strengthens Claim 5 and TCGA NR5A1, weakens Claim 3 (CPTAC NSD1, gland) and Claim 4 (HPV), and confirms half-split solver failure. The proposed 192-fit run needs two small additions.

### 1. Verdict Changes and Check Critique

- **Claim 3 (NR5A1, gland):** Uniform gland drops to 3/5 splits on one gene set, confirming it is not Uniform-specific. TCGA NR5A1 strengthens (all CIs > 0), but CPTAC NSD1 weakens: under `1/mean` weights, Expression reaches AUC 0.78 vs Uniform 0.80, showing weight sensitivity.
- **Claim 4 (HPV, NRF2):** Unchanged (HPV weaker; NRF2 equal). Patient-level HPV AUC difference reaches/crosses zero (`0.17 [0.00, 0.40]`, `[-0.08, 0.49]`; Uniform exact p=0.053 at k=13), as does TCGA HPV (`[-0.00, 0.09]`, `[-0.02, 0.07]`). Check 6 weakens my dropout hypothesis, though [check.R] measured detection across all 54k cells, not malignant cells only.
- **Claims 5 & 7:** Strengthened (immune CIs > 0; Expression halves agree in only 1–3/10 with 2/10 losing corners vs 0/10 lost for Uniform).
- **Check limits:** Check 4 bootstraps tumours at fixed fits (ignoring fit variability); Check 7's unconstrained WLS yields 17–29% negative shares (use non-negative projection); Check 8 fixes timestamps, not post hoc k=12/NSD1 selection.

### 2. Proposed Analysis

No—two small changes make it sufficient:

- **More Expression starts [Must]:** Given 1–3/10 half agreement and 2/10 lost corners, run **16 full + 6/half** for Expression (+28 fits/k; 248 total), plus non-negative CPTAC placement (0 fits).
- **Uniform k = 14 [Must if discussing mucosal; Optional at equal k only]:** Only 48 fits; without it, reviewers will ask whether Uniform simply resolves mucosal at k=14.

### 3. What Would Change the Message

Abandon *"sums shift which programmes are resolved"* if:

- Uniform stably recovers mucosal (k=13 or 14) while S100A7 fails, making Uniform strictly broader (+NR5A1, steadier solver, stronger immune) → shift to *"Uniform is preferable on these TPM data."*
- Matched genes shrink NR5A1/immune/NRF2 gaps near zero and leave no specific programme → shift to *"same biology; Uniform only stabilizes convergence."*

### Visuals Opened and Unavailable Evidence

- **Visuals opened:** None new in Round 2 (Round 1 opened the 11 PNGs listed above).
- **Unavailable evidence:** Malignant-cell-only HPV marker detection; non-negative CPTAC shares; matched-gene, higher-start, and Uniform k=14 fits.
