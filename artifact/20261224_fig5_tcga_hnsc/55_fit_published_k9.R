# Fits at k = 9 with the published gene list of Kleverov et al. (no distance filter), Uniform and Expression sums, 502 primary tumors, 8 random starts.
# Same solver settings as 261226_TCGA-HNSC_k-9-13.Rmd. No split tests. Stored fits are not repeated.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/55_fit_published_k9.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
K <- 9
N_CORES <- 3
OUT_DIR <- "out/20261228_TCGA-HNSC_published_k-9"
dir.create(OUT_DIR, showWarnings = F)
stopifnot(packageVersion("GeneralDualSimplex") == "0.49.0")

expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
tumors <- colnames(expr)[substr(colnames(expr), 14, 15) == "01"]
genes <- rownames(readRDS("out/261225_TCGA-HNSC_stability/fits/published_Expression_0_1_12_1.rds")$profile)
stopifnot(length(tumors) == 502, length(genes) == 4326)
inputs <- lapply(c("Uniform" = "uniform", "Expression" = "expression"), \(type) project_expression(expr[genes, tumors], type, k = 20))
rm(expr)

jobs <- CJ(seed = 1:8, sums = names(inputs), sorted = F)
jobs[["id"]] <- jobs[, paste("published", sums, 0, 1, K, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  x <- inputs[[jobs$sums[[i]]]]
  fit <- fit_corners(x$projection, K, jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["profile_mass"]] <- colSums(pmax(fit$W_tilde / x$a, 0))  # to express shares in units of expression
  fit[["W_tilde"]] <- NULL
  fit
}, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES)
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["empty"]] <- sapply(fits, \(x) sum(x$mass < 1e-3))
print(jobs[order(sums, loss)])
