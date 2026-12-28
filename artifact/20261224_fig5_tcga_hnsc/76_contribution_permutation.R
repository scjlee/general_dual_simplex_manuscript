# Permutation tests for the Spearman correlation of 75_contribution_vs_expression.R (mean TPM against largest contribution over axes 2 to 12; k = 12). No corner fits.
#   labels: gene labels of the contributions are shuffled (null: no relation between the two numbers; treats genes as independent).
#   samples: values of every gene are shuffled over the samples, then scaling and SVD are repeated (null: no shared programs; mean and spread of each gene are kept).
# Also: bootstrap over samples (scaling and SVD repeated) for an interval of the observed correlation. Gene sets held fixed.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/76_contribution_permutation.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
K <- 12
N <- 100
N_LABELS <- 10000
BASE <- "out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps"
OUT <- "out/20261228_tcga-hnsc_tumor-normal_q99_small-steps_uniform/contribution_permutation_k12.csv"
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
statistic <- function(x, type) {
  p <- project_expression(x, type, K)$projection
  part <- sweep(p$Phi[2:K, ]^2, 2, p$r, "*")
  stopifnot(ncol(part) == nrow(x))
  m <- apply(part, 2, max)
  list(rho = cor(rowMeans(x), m, method = "spearman"), largest = max(m), contribution = m)
}
result <- lapply(c("uniform", "expression"), function(type) {
  fit <- readRDS(file.path(if (type == "uniform") paste0(BASE, "_uniform") else BASE, "fits/12_1.rds"))
  x <- expr[rownames(fit$profile), colnames(fit$H_tilde)]
  obs <- statistic(x, type)
  set.seed(1)
  a <- rank(rowMeans(x))
  b <- rank(obs$contribution)
  labels <- replicate(N_LABELS, cor(a, sample(b)))
  run <- function(i, what) {
    set.seed(i)
    y <- if (what == "samples") t(apply(x, 1, sample)) else x[, sample(ncol(x), replace = T)]
    dimnames(y) <- NULL
    rownames(y) <- rownames(x)
    colnames(y) <- paste0("s", seq_len(ncol(y)))
    if (what == "bootstrap") y <- y[rowSums(y > 0) >= 5, ]
    unlist(statistic(y, type)[c("rho", "largest")])
  }
  get <- function(what) {
    r <- mclapply(seq_len(N), run, what = what, mc.cores = 3)
    failed <- !sapply(r, is.numeric)
    if (any(failed)) cat(type, what, "failed:", sum(failed), as.character(r[failed][[1]]), "\n")
    do.call(rbind, r[!failed])
  }
  s <- get("samples")
  bt <- get("bootstrap")
  data.table(type, genes = nrow(x), rho = obs$rho, labels_max_abs = max(abs(labels)), p_labels = (1 + sum(abs(labels) >= abs(obs$rho))) / (1 + N_LABELS),
    n_samples = nrow(s), null_mean = mean(s[, "rho"]), null_min = min(s[, "rho"]), null_max = max(s[, "rho"]),
    p_lower = (1 + sum(s[, "rho"] <= obs$rho)) / (1 + nrow(s)), p_upper = (1 + sum(s[, "rho"] >= obs$rho)) / (1 + nrow(s)),
    largest = obs$largest, null_largest_mean = mean(s[, "largest"]), n_boot = nrow(bt), boot_low = quantile(bt[, "rho"], 0.025), boot_high = quantile(bt[, "rho"], 0.975))
}) %>%
  rbindlist()
fwrite(result, OUT)
print(t(result))
