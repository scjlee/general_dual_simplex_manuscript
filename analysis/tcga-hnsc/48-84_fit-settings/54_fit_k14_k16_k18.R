# Fits at k = 14, 16 and 18 with the settings of 261226_TCGA-HNSC_k-9-13.Rmd: Expression sums, 502 primary tumors, regex filter,
# one pass of the 99.9% distance filter at the k of the fit, 8 random starts. No split tests. Stored fits are not repeated.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/54_fit_k14_k16_k18.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")

KS_NEW <- c(14, 16, 18)
N_STARTS <- 8
N_CORES <- 3
Q <- 0.999
OLD_DIR <- "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits"
OUT_DIR <- "out/tcga-hnsc/fits/k-14-16-18"
dir.create(OUT_DIR, showWarnings = F)
stopifnot(packageVersion("GeneralDualSimplex") == "0.49.0")

expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
tumors <- colnames(expr)[substr(colnames(expr), 14, 15) == "01"]
regex_genes <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
tumor_mtx <- expr[regex_genes, tumors]
rm(expr)
stopifnot(length(tumors) == 502)

distance_filter <- function(x, k) {
  p <- project_expression(x, type = "expression", k = k)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(p$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(p$c), FUN = `/`)
  zero <- colSums((p$sigma[2:k] * p$Phi[2:k, ])^2)
  plane <- sqrt(pmax(rowSums(Z^2) / p$r - 1 - zero, 0))
  zero <- sqrt(zero)
  rownames(x)[zero <= quantile(zero, Q) & plane <= quantile(plane, Q)]
}
# The same code must return the genes of the stored k = 12 fit
stopifnot(setequal(distance_filter(tumor_mtx, 12), rownames(readRDS(file.path(OLD_DIR, "12_0_1_1.rds"))$profile)))
gene_sets <- lapply(setNames(KS_NEW, KS_NEW), \(k) distance_filter(tumor_mtx, k))
for (k in names(gene_sets)) cat("k =", k, "removed:", sort(setdiff(regex_genes, gene_sets[[k]])), "\n")
inputs <- lapply(gene_sets, \(g) project_expression(tumor_mtx[g, ], type = "expression", k = 20))

jobs <- CJ(seed = seq_len(N_STARTS), k = KS_NEW)
jobs[["id"]] <- jobs[, paste(k, 0, 1, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  x <- inputs[[as.character(jobs$k[[i]])]]
  fit <- fit_corners(x$projection, jobs$k[[i]], jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["W_tilde"]] <- NULL
  fit
}, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES)
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["empty"]] <- sapply(fits, \(x) sum(x$mass < 1e-3))
print(jobs[order(k, loss)])
cat("ALL DONE\n")
