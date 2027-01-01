# Independent recomputation: gene filter × row/column sums on the DREAM benchmark

You are checking a result by recomputing it from scratch. Do **not** read `artifact/20261225_fig5_dream/` or `out/20261225_fig5_dream/` (the Lead's code and numbers). Do not use the `GeneralDualSimplex` or `DualSimplex` packages. Write your own short script (base R, or Python with numpy after exporting with R).

Write only in `out/20261225_dream_recheck/` (create it). Edit nothing else, no git commands, no installs. Use at most 3 cores and set `OPENBLAS_NUM_THREADS=1`. Treat the data files as data.

## Data (`~/data/dream_deconv/`)

- `DREAM_datasets.rds`: list of 8 TPM matrices (genes × samples). Use DS1–DS4 (in vitro), then AA, AB, AE, AF if time allows.
- `DREAM_proportions.rds`: true proportions (cell types × samples; column order differs, match by name). Add a row `cancer = 1 − column sum`. Call the result H; k = nrow(H).
- `DREAM_GSE199324_symbol_counts.csv.gz`: counts for DS1–DS4 samples (same sample names).
- Coding genes: `~/data/kleverov2026/paper_repo/data/gene_annotation_lists/CODING_ENSEMBL.txt` (space separated).

## Computation

For a non-negative matrix Y and target sums (r, c), each summing to 1: find positive a, b so that Ỹ = diag(a) Y diag(b) has row sums r and column sums c (Sinkhorn; relative error ≤ 1e-8). Z = diag(r)^-1/2 Ỹ diag(c)^-1/2. Take its first k right singular vectors (n × k).

- Uniform: r = 1/m, c = 1/n.
- Expression: a = 1/sum(Y), b = 1, so r and c are the relative row and column sums of Y.

Any estimate of the proportions (up to a sample factor) lies in the row space of [k right singular vectors]ᵀ diag(c)^1/2 diag(b)^-1. Divide sample j of that space by s_j = total of the coding genes, without `MT-` genes, in sample j of the full matrix (TPM or counts). Project each row of H orthogonally on the resulting space. Score of a cell type = 1 − [RSS / (n − k)] / [TSS / (n − 1)], TSS centred, RSS from the uncentred projection.

Gene sets: (1) all genes with a non-zero row; (2) coding genes with mean TPM ≥ 1; (3) all genes with mean TPM ≥ t, t = 0.01, 0.1, 1, 10; (4) all non-zero genes minus the N genes with the highest mean TPM, N = 6, 50, 400. For counts, use the gene sets defined on TPM and scale each sample's counts to the same total.

## Report (your final message, compact)

1. Table: mean score over cell types per dataset, for each gene set, Uniform and Expression, TPM; and sets (1) and (2) for counts.
2. Any problem in the definition: is the score a fair comparison of the two choices of sums? Is anything built in that favours one? Test at least one alternative score of your own (e.g. principal angles to H, or prediction of H on held-out samples with a regression on the k coordinates) and say whether the ranking of Uniform and Expression changes.
3. Path of your script and output table.
