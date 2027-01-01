# The fit of Figure 5: 502 primary tumors and 44 normal samples of TCGA-HNSC, Empirical marginals (type "expression"), k = 12.
#   1. coding genes with TPM >= 1 in at least 10% of the samples, then the regex filter; 2. one pass of the distance filter, 99% quantile of each distance, at k = 12;
#   3. 8 random starts: stage 1 650 iterations (penalty 1), stage 2 at most 45,000 (penalty 0.01), starting steps 0.001 for Omega and X in both stages.
# Code of analysis/tcga-hnsc/48-84_fit-settings/67_fit_small_steps_ks.R, reduced to these samples and k = 12. Stored fits are not repeated; delete out/figures/fig5/fits/tcga/ to refit.
#   OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript figure/fig5/source/fit_tcga.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("figure/fig5/source/hnsc_functions.R")

K <- 12
N_STARTS <- 8
N_CORES <- 3
Q <- 0.99
MAX_ITER <- 45000L
STEP <- list(Omega = 0.001, X = 0.001)
OUT_DIR <- "out/figures/fig5/fits/tcga"
LIST_DIR <- "data/kleverov2026/paper_repo/data/gene_annotation_lists"
dir.create(OUT_DIR, showWarnings = F, recursive = T)
stopifnot(packageVersion("GeneralDualSimplex") == "0.49.0")

# Copied from 261225_TCGA-HNSC_informative-genes.Rmd
gene_regex_filter <- function(gnames, invert = T, ignore.case = T) {
  regexs <- list(
    # Non-coding genes
    "^LOC\\d+",
    "^C\\w+orf\\d+",
    "orf",
    "^SNOR.+",
    "^LINC\\d+",
    "^AC\\d+\\.\\d+",
    "^AF\\d+\\.\\d+",
    "^AL\\d+\\.\\d+",
    "^AP\\d+\\.\\d+",
    "^FP\\d+\\.\\d+",
    "-AS\\d$",

    # mito
    "^MT-.+",
    "^(MRPL|MRPS).+",

    # rRNA
    ".+rRNA$",
    "^(RPL|RPS).+",

    # Immune receptors
    "^IG[H|K|L]",
    "^TRA[V|J|C]",
    "^TRB[V|D|J|C]"
  )

  # matched by accident: RPS6 kinases, MORF4-like genes, a DNA helicase and a cell adhesion gene
  keep <- "^RPS6K|^MORF4|^IGHMBP2$|^IGLON5$"

  matched <- unique(unlist(lapply(
    regexs,
    \(pat) grep(pat, gnames, ignore.case = ignore.case, value = T)
  )))
  matched <- grep(keep, matched, invert = T, value = T)


  if (invert) {
    return(setdiff(gnames, matched))
  } else {
    return(matched)
  }
}


# ---- Data and filters ----
expr <- readRDS("data/kleverov2026/large/x/HNSC.Rda") %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15)
expr <- expr[, c(which(type == "01"), which(type == "11"))]
stopifnot(ncol(expr) == 546)
coding_genes <- file.path(LIST_DIR, "CODING_ENSEMBL.txt") %>%
  scan(what = "", quiet = T) %>%
  intersect(rownames(expr))
start_genes <- gene_regex_filter(coding_genes[rowMeans(expr[coding_genes, ] >= 1) >= 0.1])
expr <- expr[start_genes, ]

get_distances <- function(x, k) {
  p <- project_expression(x, type = "expression", k = k)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(p$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(p$c), FUN = `/`)
  zero <- colSums((p$sigma[2:k] * p$Phi[2:k, ])^2)
  data.table(k, gene = rownames(x), zero = sqrt(zero), plane = sqrt(pmax(rowSums(Z^2) / p$r - 1 - zero, 0)))
}
distances <- get_distances(expr, K)
distances[["kept"]] <- distances[, zero <= quantile(zero, Q) & plane <= quantile(plane, Q)]
fwrite(distances, file.path(OUT_DIR, "distances.csv"))
print(distances[, .(start = .N, kept = sum(kept), removed = sum(!kept))])


# ---- Fits ----
x <- project_expression(expr[distances[kept == T, gene], ], type = "expression", k = 20)
samples <- colnames(expr)
rm(expr)
keep_history <- function(x, stage, every) {
  as.data.table(x@history)[metric %in% c("total_loss", "deconv_loss", "neg_loss_W", "neg_loss_H", "mass_min", "step_X") & iteration %% every == 0][, stage := stage][]
}
fit_small_steps <- function(projection, k, seed) {
  strong <- FindSolution(projection, solver = "coordinate_descent", init = select_x_start(projection, k, seed), k = k, max_iter = 650L, hinge_weights = list(W = 1, H = 1), step_init = STEP)
  weak <- FindSolution(projection, solver = "coordinate_descent", init = list("Omega_prime" = strong@raw$Omega[-1, ], "X_prime" = strong@raw$X[, -1], "M" = strong@raw$M), k = k, max_iter = MAX_ITER,
    hinge_weights = list(W = 0.01, H = 0.01), step_init = STEP)
  list("Omega" = weak@solution$Omega, "X" = weak@solution$X, "mass" = diag(weak@solution$M), "W_tilde" = weak@solution$W_tilde, "H_tilde" = weak@solution$H_tilde, "loss" = weak@loss, "link_error" = weak@link_error,
    "stop_reason" = weak@stop_reason, "iterations" = weak@iterations, "history" = rbind(keep_history(strong, 1, 10), keep_history(weak, 2, 50)))
}
jobs <- data.table(seed = seq_len(N_STARTS))
jobs[["id"]] <- jobs[, paste(K, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  fit <- fit_small_steps(x$projection, K, jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- samples
  fit
}, OUT_DIR, file.path(OUT_DIR, "progress.log"), N_CORES)
stopifnot(all(sapply(fits, \(y) identical(rownames(y$profile), names(x$a)) && identical(colnames(y$H_tilde), samples))))  # stored fits belong to these genes and samples
best <- get_share(best_fit(fits))
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["lowest_r"]] <- sapply(fits, \(y) if (all(is_kept(y))) min(match_corners(best, get_share(y))$r) else NA)
print(jobs[order(loss)], digits = 4)
