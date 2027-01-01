# Loads the stored fits used to discuss the choice of k for Figure 5. Nothing is fitted.
# 502 tumors + 44 normal tissues, 99% distance filter, best of 8 random starts. MARGINALS: "Empirical" (default) or "Uniform".
# 00_run.R runs all scripts for both marginals.
library(data.table)
library(magrittr)
library(ggplot2)
library(patchwork)
library(GeneralDualSimplex)
f <- glue::glue

if (!exists("MARGINALS")) MARGINALS <- "Empirical"
stopifnot(MARGINALS %in% c("Empirical", "Uniform"))
IS_UNIFORM <- MARGINALS == "Uniform"
SCALING <- if (IS_UNIFORM) "uniform" else "expression"  # name of the package option
KS <- if (IS_UNIFORM) c(5, 7, 9, 11, 12, 13) else c(5, 7, 9:14, 16, 18)
SMALL_KS <- c(5, 7)
FIT_BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
TABLE_DIR <- "out/tcga-hnsc/plots/tumor-normal_q99_empirical"
OUT_DIR <- "out/tcga-hnsc/slides/choice-of-k"
source("analysis/tcga-hnsc/shared/hnsc_functions.R", local = TRUE)

fit_dir <- \(k) if (IS_UNIFORM) f("{FIT_BASE}_uniform/fits") else if (k %in% SMALL_KS) f("{FIT_BASE}_empirical_k-5-7/fits") else f("{FIT_BASE}_empirical/fits")
fits <- lapply(setNames(KS, KS), \(k) lapply(f("{fit_dir(k)}/{k}_{1:8}.rds"), readRDS))
best <- lapply(fits, best_fit)
stopifnot(all(sapply(best, \(x) all(is_kept(x)))))

samples <- colnames(best[["12"]]$H_tilde)
is_tumor <- substr(samples, 14, 15) == "01"
stopifnot(sum(is_tumor) == 502, sum(!is_tumor) == 44, all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))))

# Proportions: negative values set to zero, rescaled to sum to one
nonneg <- \(s) sweep(pmax(s, 0), 2, colSums(pmax(s, 0)), "/")
share <- lapply(best, \(x) nonneg(get_share(x)))

# Markers: at least 2-fold over the next highest corner, at most 100 per corner (rule of Figure 5)
markers <- lapply(best, function(x) {
  fold <- get_fold_change(x$profile)
  lapply(seq_len(ncol(fold)), \(j) {
    y <- sort(fold[, j], decreasing = T)
    head(names(y)[y >= 1], 100)
  })
})

# Readouts per corner, from the stored tables (only for 02_plots.R)
if (!IS_UNIFORM) {
readouts <- rbind(
  fread(file.path(TABLE_DIR, "03_corner_readouts.csv"))[, .(k, corner = rowid(k), HPV, NRF2, TCR, RIN, plate)],
  fread(f("{TABLE_DIR}_k-5-7/corners.csv"))[k %in% SMALL_KS, .(k, corner, HPV, NRF2, TCR, RIN, plate)]
)[order(k, corner)]
stopifnot(identical(readouts[, .N, by = k]$N, as.integer(KS)))
starts <- rbind(
  fread(file.path(TABLE_DIR, "04_starts.csv"))[, .(k, start, loss, empty, lowest_r, late_change)],
  fread(f("{TABLE_DIR}_k-5-7/starts.csv"))[, .(k, start, loss, empty, lowest_r, late_change)]
)[order(k, start)]
}

# Spearman correlation of the proportions over the 502 tumors
tumor_cor <- \(a, b) cor(t(share[[as.character(a)]][, is_tumor]), t(share[[as.character(b)]][, is_tumor]), method = "spearman")
cat("loaded\n")
