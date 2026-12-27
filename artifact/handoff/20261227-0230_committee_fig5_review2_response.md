# Response to the second committee review of Figure 5 (v13)

Reviewers: gpt-6.3-astra (agent cba5a70c) and gemini-4-neon (agent eb8d8fe7). Both: minor changes, no wrong numbers, both code changes correct, no new fits. Figure v13 unchanged. Text before these edits: `out/20261226_fig5_draft/figure5_TCGA_draft_v13_reviewed.md`.

## Changed in `text/result/figure5_TCGA_draft.md`

- Selection of the five measurements: the rule is stated; r = 0.67 for the other six is given (both reviewers).
- S100A7: markers score highest in malignant cells, no clear program (both).
- Squamous corners in CPTAC: shares of three still correlate, 0.63 to 0.77 (both).
- Starts "agreed with the best fit"; half splits used genes filtered on the full cohort; T cells are measured differently; earlier use of CPTAC and GSE181919 disclosed (Astra).
- HPV-associated corner: "does not require HPV" removed (Astra). The Lead found that the leading proliferation genes of the CPTAC corner lie next to ERBB2, which is amplified in the tumor with the largest share, and replaced that argument by a correlation with 20 proliferation genes (`46_hpv_proliferation.R`). **New evidence, not reviewed.**
- 43 matched pairs (Neon). Caption: rescaling, whiskers, same corner, HPV status map (Neon); tissue sources, coordinates, correction for multiple tests (Astra).

## Not changed

- "Stayed empty" for k = 13 (Astra): the stored mass of that corner is 0; Neon confirmed it.
- "Consistent with the shares" for proteins (Neon suggested "supported"): the proteins are products of the genes that define the corners, so agreement is partly expected.
- Smaller or hollow diamonds and other T-cell color in A and C (Astra, optional): user's choice.
