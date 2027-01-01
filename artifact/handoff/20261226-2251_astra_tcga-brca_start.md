# Starting prompt: TCGA-BRCA with GDS, following the TCGA-HNSC analysis

You are working with me in `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`. Read `AGENTS.md` and `README.md` first. The goal is to see which programs General Dual Simplex (GDS) finds in TCGA breast cancer bulk RNA-seq, using the recipe we settled on for head and neck cancer (HNSC, Figure 5). BRCA is exploratory; its place in the manuscript is not decided.

**Start by reading and reporting only. Do not fit anything until I approve your plan.**

## 1. Read

- HNSC recipe and results: `artifact/20261224_fig5_tcga_hnsc.md`, and the last sections of `artifact/20261224_fig5_tcga_hnsc/00_plan.md`.
- Shared functions: `artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R`. Main HNSC fit: `261226_TCGA-HNSC_k-9-13.Rmd` in the same folder.
- A first BRCA pass from another chat, never reviewed and not committed: scripts in `analysis/20261226_tcga_brca/`, results in `out/20261226_tcga_brca/`. Start from `k_sweep_summary.csv`, `k12_biology_summary.csv`, `k14_vs_k12.csv`, and the `02_*.png` and `03_*.png` plots. Open the images before describing them.

## 2. What the first BRCA pass did

- Input: STAR **counts**, 1,095 primary tumors (one per patient), Expression sums, k = 6 to 14 (not 7), 6 starts, 99.9% distance filter at the k of each fit, 14,218 genes at k = 12.
- k = 12: all 12 corners kept, 6 of 6 starts agree (r > 0.9).
- My reading of the k = 12 corners; the names are tentative, so check them:

| Corner | Tentative name | Evidence in `k12_biology_summary.csv` |
|---|---|---|
| C1 | luminal A | LumA AUC 0.74 |
| C2 | HER2 / 17q proliferation | Her2 AUC 0.86, LumB 0.85 |
| **C3** | **probably technical** | **plate R2 0.39, the highest; short genes** |
| C4 | basal | Basal AUC 0.97 |
| C5 | fibroblast | COL1A2, COL3A1, ASPN |
| C6 | immune | leukocyte fraction rho 0.72, T-cell receptor rho 0.74 |
| C7 | luminal, PIP / UCP1 | LumA AUC 0.75 |
| C8 | apocrine-like | Her2 AUC 0.83; ALOX15B, MUCL1 |
| C9 | squamous / keratin | Basal AUC 0.85; KRT6A, SPRR1B |
| C10 to C12 | few genes each | SCGB2A2; CPB1; OLFM4 and FDCSP |

- Weak points: C10 and C11 rest on 7 and 2 genes pointing toward the corner; after filtering, one gene (CPB1) still holds 39% of a dimension.
- **C3 looks like the HNSC technical corner.** Their gene profiles correlate at r = 0.62 (HNSC on TPM) and 0.71 (HNSC on counts), more than the immune (0.53, 0.53) or fibroblast (0.50, 0.58) corners do. Computed on 2026-12-26 from the stored fits on shared genes, not saved or reviewed; please reproduce it.

## 3. HNSC choices to carry over

- Primary tumors only, one per patient. Normals cost us the NRF2 corner.
- Gene order: coding with TPM >= 1 in at least 10% of samples, then the name filter (ribosomal, mitochondrial, unnamed genes), then one pass of the 99.9% distance filter at the k of the fit, then the fit. Removing the housekeeping list did not help.
- `coordinate_descent` with the ported `select_x` start, 8 starts, best by loss.
- Report agreement **per corner**, not only as one number, and check whether starts that disagree had settled.
- HNSC uses **linear TPM**. In HNSC, counts lost two squamous corners because gene length changes the Expression weights.

## 4. First decision: TPM or counts

The first BRCA pass used counts, so it is not directly comparable with HNSC. In BRCA, however, TPM leaves one tumor with 72% of a dimension at k = 10 and 12 after the gene filter (`distance_filter_summary.csv`), against 23% with counts. Tell me which genes and tumors cause this, and recommend one input with reasons.

## 5. What I want afterward (after approval)

1. The chosen input at a few values of k around 12, with the plan written down before fitting.
2. For every fit you report: gene **and** tumor simplices over all dimensions, and gene and tumor UMAPs.
3. For each corner: top genes, share per tumor (histogram, and whether a few tumors dominate), and links to PAM50, ER and HER2 protein, leukocyte fraction, T-cell receptor reads, purity, mutations and copy number.
4. For the technical corner: plate, tissue source site, read depth and RNA quality, and which dimensions carry it.
5. A short comparison with HNSC: which corners are shared and which are specific to breast cancer.

## 6. Data

- `~/data/tcga_brca/`: STAR counts and TPM from UCSC Xena, both as log2(x + 1); ABSOLUTE purity.
- `~/data/tcga_hnsc/` also holds pan-cancer tables that include BRCA: `TCGASubtype.tsv` (PAM50), `leuk.tsv`, `mitcr.tsv`, `rppa.txt`, `arms.txt`, `mc3.maf.gz`.
- Barcodes in the matrices stop at the sample (`TCGA-XX-XXXX-01A`), without the plate. The first pass took plates from the RNA barcodes in `mitcr.tsv`; check how many tumors match.
- I have not found RNA integrity (RIN) for BRCA on disk. Ask me before downloading anything.

## 7. Limits

- At most 4 processes. Check the load and other running jobs first, and give a time estimate. The k = 14 count fits took about 70 to 75 s per start.
- No single fit longer than 10 minutes, and do not chase unfinished starts.
- **No split tests and no external cohorts for now.**
- Put new files in a new dated folder. Do not overwrite the first pass or the HNSC files. The sibling repositories are read-only. Do not commit or push unless I ask.
- R style: `object[["field"]] <- new`, data.table + magrittr, ggplot2 + patchwork; run from the repository root. Ask before adding a package.
- State the GeneralDualSimplex version and commit (HNSC and the first BRCA pass: 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`).
- I often read on a phone: result first, short, plain English.

## Your first reply

1. What the first BRCA pass supports and what it does not, including any errors you find.
2. Your recommendation on TPM or counts.
3. A short plan with fits, time and what would change your mind.
4. Questions only I can answer.
