# Committee response: Figure 5 v11, caption and text (summary by the Lead)

Reviewers: gpt-6.3-astra (agent f7a0d7b5) and gemini-4-neon (agent 374e9575). Both: major changes, no new fits needed. One round; the full reviews are in the archived agents.

- Both, fixed in v12: tumor site of 5 TCGA tumors without a code in patient.tsv was counted as "not oral cavity". Codes now come from TCGA-HNSC.clinical.tsv.gz (the other 497 are identical). Largest change in rho 0.015; same columns chosen.
- Both, fixed in the text: choice of k and starts, direct half-to-half matches (8 to 11 of 12), CPTAC shares as rankings, selection of measurements, S100A7 wording, HPV match in CPTAC (2 of 100 markers), mucosal alternative explanation, protein wording. Caption shortened to under 300 words, figure height 185 mm.
- Neon only, not a bug: `unique()` over control genes in the marker score. Seurat's AddModuleScore does the same (satijalab/seurat, R/utilities.R, line 390 on master, read 2026-12-27). Without it: technical malignant score 0.30 to 0.04, HPV row about 0.01 higher, AUC of panel D unchanged (0.93), same top cell type in all 12 rows.
- Open, author's decision: "Malignant" label for the mucosal corner (Astra), color scale per row in C (Neon), control genes of the marker score.
- Open: Methods section; last sentence of figure4_draft.md promises a comparison of sums on biological data that Figure 5 does not show (Neon).
