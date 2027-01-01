# Plan: DREAM deconvolution benchmark as an option for Figure 5 (2026-12-25)

Written before any scaling or filter comparison was computed. Only data structure had been inspected (sizes, top genes, singular values of the unscaled data, fit of the true H by expression bin). Later additions are marked.

Question: on data with known proportions, what do the gene filter and the choice of sums (Uniform, Expression, Landa) change?

## Data

`~/data/dream_deconv/` (from the archive linked in `artyomovlab/dualsimplex_paper`, commit `7113f89b454887cd29793c859ad67358c1da92d7`; checksums in `SHA256SUMS.txt`). Eight TPM matrices, 28,511 genes.
In vitro (RNA really mixed and sequenced): DS1, DS2 (30 samples, cancer 57-85% of the mix), DS3, DS4 (18 samples). In silico: AA, AB (30), AE, AF (40).
k = number of cell types in the truth + 1 (cancer), as published: 12 in vitro, 14 in silico.
Seen in advance: one 5.8S rRNA gene (RNA5-8SP6) holds 44-47% of all TPM, and five 5S genes most of the next 15%.

## Input sets

- Published ladder (cumulative): all detected genes; minus RPL/RPS, LOC, ORF, SNOR names; top 15,000 by MAD; minus cell cycle, housekeeping, mitochondrial, ribosomal and "RNA" genes.
- One rule: protein-coding genes with mean TPM >= t, t = 0, 0.1, 1, 10, 100.
- Markers only (the published limma list, 20 per type; made from pure samples, so not reference-free).
- Single steps, to see which one matters.

## Scores

1. Subspace: share of the variance of each true proportion that the k-dimensional sample space can explain, adjusted for the chance level (k of n dimensions). No solver involved.
2. Deconvolution: corners matched one-to-one to the truth. Published scores (1 - r^2 and min-max RMSE, median over cell types and datasets) and RMSE of H with cancer included.
3. Chance level for score 2: same matching against sample-permuted truth, because the matching uses the truth.
4. Signal and noise: regress genes on the true H; residual variance share of Z by expression bin (the real-data version of Figures 1F and 3B). The residual also contains any misfit of the linear model.

Solver: positivity, as in Figures 1 and 3, many random starts, lowest loss. Check: coordinate descent, and the published DualSimplex package.

## Predictions

- P1. Without a filter, Uniform has worse subspace and deconvolution scores than Expression in vitro, because low-expression genes are noisy (Figure 1).
- P2. The published filter helps Uniform more than Expression, so the gap shrinks.
- P3. The gap is smaller in silico.
- P4. Expression and Landa are close (within 0.02 in median r) under every filter.
- P5. With markers only, the three are close.
- P6 (against Expression). With all genes, the rRNA genes dominate Expression, so removing a handful of very abundant genes helps Expression more than Uniform.

If P1 fails, the benchmark does not support "Expression needs less filtering" and will be reported so.

## Added after the first look at the subspace score (marked as post hoc)

- Size factors. rRNA content differs between samples, so the remaining genes carry a sample-wide factor s that the true H does not contain. s is each sample's total over protein-coding, non-mitochondrial genes, read off the data. (A first version fitted s to the true H by alternating least squares; it was dropped because it is not identifiable in DS1-DS3.) s is used in score 1, in the noise analysis and in the 'ls' weights below. The published score renormalises each sample and does not need it.
- Residual CV^2 against expression, to see whether the noise is count-like or proportional.
- Counts instead of TPM for DS1-DS4. Uniform sums do not depend on gene length; Expression and Landa sums do.
- Unannotated filters: drop genes below a mean-expression cut-off, and drop the N most abundant genes.

## Added after external review (GPT-6.3 Astra, Gemini 4 Neon)

- Component weights. A solution fixes each row of H up to one weight. The first scores used the component mass of the scaled space, which depends on the scaling. All solver scores were recomputed with profiles in W summing to 1 over the retained genes (H in RNA shares), and with least-squares weights and a weight-free correlation as checks (`16_rescore.R`).
- One projection for signal and residual, no degrees-of-freedom inflation (`05_noise.R`, `11_noise_directions.R`).
- Chance level for each fitted condition.
- Raw counts with gene sets defined on the counts and 8 starts (`17_raw_counts.R`). The earlier "counts" fits use counts per million, gene sets defined on TPM, and 4 starts.
