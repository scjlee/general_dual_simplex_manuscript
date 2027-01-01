# Review request: Figure 5 exploration on TCGA-HNSC

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`. Read `AGENTS.md`, then `artifact/20261224_fig5_tcga_hnsc.md`, and the scripts (`01`-`16`), `00_plan.md` and CSV files in `artifact/20261224_fig5_tcga_hnsc/`.

Please check, most serious first:

1. Does every number in the note agree with the CSV files or script logic? List mismatches.
2. Coding or statistical errors that could create the results: `06_tumour_set.R` (outlier rule), `08`, `10_match.R`, `12_cptac.R` (length normalisation, NNLS transfer weights, protein support), `14_discriminate.R` (D1-D4), `16_summary.R` (bootstrap of a maximum over corners).
3. Is the comparison fair to Uniform (genes, k, solver, transfer weights, the squamous three-corner test)?
4. Which claims are too strong, circular or already known? Is "three squamous programmes" defensible given the CPTAC refit and the single-cell overlap?
5. Which one or two analyses would most strengthen or overturn the proposed message?

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
