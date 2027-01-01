# Committee: does the TCGA-HNSC comparison of Expression, Landa and Uniform sums support its conclusions?

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (`REPO`). All paths below are relative to `REPO/artifact/20261224_fig5_tcga_hnsc/` unless they start with `REPO`.

## Background

- The manuscript generalizes DualSimplex (Kleverov et al. 2026) from uniform row and column sums to any chosen sums. Figure 5 will be the real-data figure: 502 TCGA head and neck tumours (TPM). Its message is not chosen yet. The author would like to show what Expression sums find; Uniform is the original method.
- A "corner" is a programme (vertex of the simplex); a "share" is the part of a tumour given to it.
- Fixed by the author, please do not reopen: coordinate descent as the only solver; removal of uninformative genes by name; one pass of a 99.9% distance filter computed at the k of the fit; no fit on all genes.
- k = 12 and 13 were chosen on Expression fits. Each condition has 8 starts on all tumours and 2 starts per half of 5 stratified half splits.

## Sources

- Plans, rules and results in time order: `00_plan.md` (last four sections matter most).
- Code: `hnsc_functions.R`; stability `261226_TCGA-HNSC_k-9-13.Rmd` (Expression), `261226_TCGA-HNSC_uniform_k12-k13.Rmd`, `261226_TCGA-HNSC_landa_k12-k13.Rmd`; biology `261226_TCGA-HNSC_biology_uniform.Rmd`, `261226_TCGA-HNSC_biology_landa.Rmd`. Each Rmd has a Summary at the top; the HTML files hold the output.
- Results: `own_k_*.csv` (Expression), `uniform_*.csv`, `landa_*.csv`, `biology_landa_*.csv` (all three sums: overview, closest, corners, readouts, hpv, nrf2, nsd1).
- Figures: `own_k_k12_dimensions.png`, `uniform_k12_dimensions.png`, `landa_k12_dimensions.png`, `uniform_umaps.png`, `landa_umaps.png`, `biology_uniform_readouts.png`, `biology_landa_readouts.png`.
- Fit logs and single fits: `REPO/out/261226_TCGA-HNSC_{k-9-13,uniform,landa}/`.
- Scaling definitions: `REPO/../general_dual_simplex/R/dso-scaling.R` (read only).

## Claims to test

1. Most programmes, including NRF2 and HPV, are found by both Expression and Uniform.
2. The mucosal (MUC21, KRT13) and S100A7 corners are specific to Expression against Uniform.
3. The NR5A1 corner (hypomethylated subtype, NSD1) and the gland corner are specific to Uniform.
4. The HPV corner is clearer in single cells with Expression than with Uniform; the NRF2 test is equal.
5. Immune readouts favour Uniform.
6. Landa gives nearly the corners of Expression; its lower stability may come from the solver.
7. The solver is steadier with Uniform.
8. Recommendation: Expression as the main choice in Figure 5, Uniform as the contrast, Landa in one supplementary sentence or panel.

## Questions

1. For each claim: supported, weaker than stated, or not supported. Give the number and its source file. Check the numbers in the Rmd summaries against the CSV files, and report every mismatch.
2. Read the code. Is any comparison unfair or wrong? Look at the filter, the rule for "specific", the matching of corners, the splits, the module score, the placement of CPTAC samples, the one-sided tests, and the use of `own_k_corners.csv`. Do the rules that were written first differ from what was run?
3. Which conclusions could change if k were chosen for each method, if the three fits used one gene set, or if there were more starts? Rank these by how much they threaten the claims.
4. Is the recommendation in claim 8 justified by the evidence, or does it follow the author's wish? State the strongest case for a different message for Figure 5.
5. What may Figure 5 claim now, in at most three sentences that you would accept as a reviewer? Which wording must be avoided?
6. The smallest set of further analyses needed before the figure is drawn, ranked, each marked "must" or "optional", with its rough number of fits. Mark what each result would change.

Rank your findings as blocker, major or minor. Be critical, do not invent problems, and say where you are unsure. Under 1,200 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
