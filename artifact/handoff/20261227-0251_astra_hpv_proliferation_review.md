# Review: does the HPV-associated corner partly reflect proliferation?

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Read `AGENTS.md` first. All Figure 5 work is uncommitted. Review only this finding; the rest of Figure 5 has been reviewed twice.

## Background

- TCGA fit (502 tumors, k = 12): corner 2 is "HPV-associated" (share against HPV status: AUC 0.90).
- CPTAC was fitted on its own (109 tumors, k = 12). Its corner 3 matches TCGA corner 2 by gene profile (r = 0.63), although none of 108 tumors with an HPV call is positive.
- The former text called the shared part "proliferative" because of leading genes such as TOP2A. The Lead then saw that TOP2A, CDC6, ERBB2, PGAP3, PSMD3, CASC3 and SMARCE1 are neighbors on chromosome 17, and that the tumor with the largest share (C3N-01756) has a high-level ERBB2 amplification. This argument was replaced by a correlation with the mean standardized expression of 20 proliferation genes chosen by the Lead.

## Statements under review

`text/result/figure5_TCGA_draft.md`, paragraph starting "Finally, we fitted CPTAC on its own" (sentences on the HPV-associated corner), and the entry "Proliferation and the HPV-associated corner" in the comment at the end of that file.

## Sources

- Code and output: `artifact/20261224_fig5_tcga_hnsc/46_hpv_proliferation.R`, `hpv_proliferation.log`; helpers in `hnsc_functions.R`.
- Corner matches: `cptac_k12_matches.csv`, `corner_correlation.csv` (same folder); report `261226_CPTAC-HNSC_k12.Rmd`; `out/261226_CPTAC-HNSC_k12/explore.log`.
- TCGA shares and HPV status: `out/20261226_fig5_draft/tcga_v4.csv`.

## Please check

1. Code: correct tumors, corners, sample matching, scaling and correlations? Do the numbers in the text match the log?
2. The gene list: a fair set of proliferation genes? Is any of them near the chromosome 17 region, or otherwise a problem? Does the choice of genes made after the match was seen matter?
3. Inference: do these correlations support "may therefore partly reflect proliferation, which HPV-negative tumors share"? Consider that shares and proliferation genes come from the same RNA, that the genes are part of the fits, and confounders such as tumor purity, grade or HPV status itself. Does the amplified tumor or a small number of tumors drive the result?
4. Does it explain why the CPTAC corner matches the TCGA corner, or only show that both follow proliferation?
5. If the wording is too strong, too weak or unclear, give replacement sentences. Say whether an additional check on existing data is needed before publication.

## Answer format

At most 500 words. Start with a verdict: keep, reword or remove. Separate "must fix" from "optional". Give the evidence (file and value) for each point.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
