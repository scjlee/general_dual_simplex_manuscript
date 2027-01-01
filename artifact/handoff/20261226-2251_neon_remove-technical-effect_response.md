# Outcome: how to handle the technical effect (Gemini 4 Neon and Claude Opus 5.6, 2 of 3 rounds, 2026-12-26)

Question: `20261226-2251_neon_remove-technical-effect.md`. Discussion only: nothing fitted, no decision by the user yet. Neon changed no files.

## Agreed

1. **Default: keep the technical corner (HNSC corner 4), name it, do not interpret it.** With it in the fit, all other corners have plate R2 <= 0.055.
2. **Reject:** dropping dimension 5 (also holds fibroblast); plate correction such as ComBat (plate is confounded with hospital, site, HPV, stage); protecting HPV in such a correction (no longer unsupervised); penalties in the solver; plain renormalization of the other shares (technical share up to 0.89, 82 tumors below zero); RUV with the 44 normals (too few and too different); a fixed technical profile shared with BRCA (reshapes the other corners, no longer reference-free).
3. **Only correction worth testing:** remove a smooth per-tumor trend with gene length before GDS. A trend fitted on housekeeping genes is circular (72 of 100 markers of corner 4 are on that list). A trend fitted on all genes threatens short-gene biology (relative marker length: immune 0.52, late epidermal 0.54, muscle 0.58; technical 0.37).
4. **Test before any fit.** Per tumor, length slope from medians within length bins, using genes that are neither housekeeping nor mitochondrial, respiration, ribosome, translation or cell-cycle genes, without the most variable 10%. Go on only if all hold:
   - the slope explains at least 50% of the ranked technical share;
   - what is left of the share has plate R2 < 0.10 and |rho with RIN| < 0.20;
   - within plates, |rho| < 0.15 between the slope and non-RNA measurements (methylation leukocyte fraction, grade, tongue site, purity).
   Limits: misses GC content (no table on disk) and nonlinear trends; passing is necessary, not sufficient.
5. **In any case:** repeat the main associations (HPV, NRF2, immune) with RIN as covariate and within plates.

## Is it technical? Evidence and its weight

- For: plate R2 0.27; RIN rho -0.41, about -0.39 within plates (k = 10 fit); plate adds 12 points after patient variables, RNA quality and hospital; weak CPTAC protein support (rho 0.17; other corners 0.52 to 0.91, `biology_k12_k13_overview.csv`); similar corner in BRCA (r = 0.62).
- Against or open: markers enriched for aerobic respiration; malignant-cell AUC 0.84 in GSE181919. A real metabolic program is not excluded.
- Little weight (Claude): absence from the CPTAC refit (r = 0.17), because the late epidermal corner is absent there too (r = 0.06).
- Little weight (both): lower share in normals (HNSC 0.030 against 0.092 in 43 pairs). HPV, immune and fibroblast shares fall as well, because normal-tissue corners take up most of the normals.

Checked by Claude against the tables: CPTAC, protein, normal-pair and marker-length numbers. Not checked: Neon's literature, which it cited from memory.
