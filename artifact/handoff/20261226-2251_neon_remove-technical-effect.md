# Brainstorm: how to remove or handle the technical effect in GDS fits of TCGA tumors

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (Paseo workspace `wks_78c4ffde252bf51a`). Read `AGENTS.md` first. This is a discussion of at most three rounds with Claude (Opus 5.6), requested by the user. Round 1 is yours.

## Setting

GDS scales a nonnegative genes x samples matrix to chosen row and column sums (Sinkhorn), takes a weighted SVD, and fits two linked simplices whose k corners give programs (W) and their shares per tumor (H). See `text/method/method.md`. Figure 5 applies it to 502 primary TCGA-HNSC tumors: linear TPM, Expression sums, k = 12, 13,943 genes.

## The problem

One of the 12 corners ("technical", corner 4) looks technical:

- Its share follows sequencing plate (adjusted R2 0.27; all other corners <= 0.05), RNA integrity (RIN, rho -0.41) and read depth (rho -0.31). Mass 0.10; median share 0.078; 198 of 502 tumors above 0.10, so it is not a few outliers.
- Markers: NAA10, UCHL3, CCDC85B, COPS9, EXOSC4, AURKAIP1, NME1 (many short, housekeeping-type genes; 72 of its top 100 are on a housekeeping list). In the gene simplex they form a tight group at the edge of the main cloud, short of the fitted corner.
- Dimensions 2 to 8 explain 94% of its share, with the largest step at dimension 5 (R2 0.10 to 0.56). The fibroblast corner lies at the opposite end of dimension 5, so dropping that dimension would also remove biology.
- **It seems to recur in another cancer.** In a separate, unreviewed GDS fit of 1,095 TCGA-BRCA tumors (counts, k = 12), corner C3 has plate R2 0.39, the highest there, and its gene profile correlates with the HNSC technical corner at r = 0.62 (0.71 if HNSC is also fitted on counts), above the immune (0.53, 0.53) and fibroblast (0.50, 0.58) corners.

## What has been tried (HNSC)

- Name filter for ribosomal, mitochondrial and unnamed genes: stays.
- Removing the 4,520-gene housekeeping list: stays (share rho 0.93 with the original, plate R2 0.20).
- Removing outlying tumors, the worst plate (A31N), RIN < 8, or reads < 35 million: stays.
- Counts, or counts divided by gene length: stays.
- Other k: present at every k from 8 to 13. The published 4,326-gene list at k = 9 has no separate technical corner, but it returns there at k = 12 with Uniform sums (plate R2 0.34).

## Constraints

- Plate is confounded: hospital, tumor site, HPV, stage and RIN differ between plates (`plate_associations.csv`). HPV and NRF2 signals must survive.
- The input must stay nonnegative, and ideally the method should remain simple enough to explain in one Methods paragraph.
- Current default: keep the technical corner, name it openly and do not interpret it. Any correction must beat that.
- No split tests or external cohorts in new fits for now; at most 4 processes; about 30 to 60 s per start.

## Sources

- `artifact/20261224_fig5_tcga_hnsc.md`; `artifact/20261224_fig5_tcga_hnsc/00_plan.md` (last sections); `261225_TCGA-HNSC_rank-and-plate.Rmd`; `plate_*.csv`; `normal_qc_corners.csv`; `no_housekeeping_corners.csv`; `main_corner_dimensions.csv`; `main_dimensions_technical.csv` (all in `artifact/20261224_fig5_tcga_hnsc/`)
- Plots: `out/261226_TCGA-HNSC_main-simplices/technical.png`, `genes.png`, `tumors.png`
- BRCA: `out/20261226_tcga_brca/k12_biology_summary.csv`

## Round 1: please answer

1. Is "technical" the right reading? Give the strongest alternative (for example real biology such as proliferation, purity or hypoxia; RNA degradation; GC content or library chemistry) and what existing data could separate them.
2. Propose the approaches you would consider, before, during and after the GDS fit. For each: how it works in terms of the scaled matrix or the simplex, what it assumes, how it could remove biology by mistake, and its cost.
3. Which would you try first, and which would you reject? Say what result would show that it failed.
4. Is removal worth it at all, compared with keeping the corner and reporting the other shares without it (renormalized)?

Be concrete and critical, and at most about 900 words. Cite literature only if you are sure of it, and mark anything from memory as such.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
