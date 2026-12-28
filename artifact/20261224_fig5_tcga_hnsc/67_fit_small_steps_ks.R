# Tumors + normals (502 + 44; default) or tumors only (502; argument "tumor"), Expression sums, k = 9 to 14, 16 and 18, with small equal steps. No housekeeping-neighbor filter, no split tests.
#   1. coding genes with TPM >= 1 in at least 10% of the samples, then the regex filter; 2. one pass of the distance filter, 99% quantile of each distance, at the k of the fit;
#   3. 8 random starts: stage 1 650 iterations (penalty 1), stage 2 at most 45,000 (penalty 0.01), starting steps 0.001 for Omega and X in both stages ("small" of 65_step_size_test.R).
# Stored fits are not repeated.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/67_fit_small_steps_ks.R [tumor]
# Every gene filter is computed on the samples of the fit.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")

SET <- if ("tumor" %in% commandArgs(trailingOnly = T)) "tumor" else "tumor-normal"
KS <- c(9:14, 16, 18)
N_STARTS <- 8
N_CORES <- 6
Q <- 0.99
MAX_ITER <- 45000L
STEP <- list(Omega = 0.001, X = 0.001)
OUT_DIR <- f("out/20261228_TCGA-HNSC_{SET}_q99_small-steps")
LIST_DIR <- path.expand("~/data/kleverov2026/paper_repo/data/gene_annotation_lists")
dir.create(OUT_DIR, showWarnings = F)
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
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15)
all_expr <- expr  # all 548 samples, only for the check below
expr <- expr[, c(which(type == "01"), if (SET == "tumor-normal") which(type == "11"))]
stopifnot(ncol(expr) == c("tumor" = 502, "tumor-normal" = 546)[[SET]])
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
distances <- lapply(KS, \(k) get_distances(expr, k)) %>% rbindlist()
distances[["kept"]] <- distances[, zero <= quantile(zero, Q) & plane <= quantile(plane, Q), by = k]$V1
fwrite(distances, file.path(OUT_DIR, "distances.csv"))
# k = 12 must return the genes of earlier fits: tumors + normals at 99%; tumors only at 99.9% (the fit behind Figure 5).
# That fit counted expression (TPM >= 1 in 10%) over all 548 samples and not over the 502 tumors, so the check does the same; the sweep itself uses the tumors only.
if (SET == "tumor-normal") {
  stopifnot(setequal(distances[k == 12 & kept == T, gene], rownames(readRDS("out/20261228_TCGA-HNSC_housekeeping-neighbors_none_q99/fits/tumor-normal_12_1.rds")$profile)))
} else {
  check <- get_distances(all_expr[gene_regex_filter(coding_genes[rowMeans(all_expr[coding_genes, ] >= 1) >= 0.1]), colnames(expr)], 12)
  stopifnot(setequal(check[zero <= quantile(zero, 0.999) & plane <= quantile(plane, 0.999), gene], rownames(readRDS("out/261226_TCGA-HNSC_k-9-13/fits/12_0_1_1.rds")$profile)))
}
rm(all_expr)
print(distances[, .(start = .N, removed = sum(!kept), still_in = paste(intersect(c("FDCSP", "FABP4", "ODAM", "LTF", "BPIFA1"), gene[kept]), collapse = " ")), by = k])


# ---- Fits ----
inputs <- lapply(setNames(KS, KS), \(j) project_expression(expr[distances[k == j & kept == T, gene], ], type = "expression", k = 20))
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
jobs <- CJ(k = rev(KS), seed = seq_len(N_STARTS), sorted = F)
jobs[["id"]] <- jobs[, paste(k, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  x <- inputs[[as.character(jobs$k[[i]])]]
  fit <- fit_small_steps(x$projection, jobs$k[[i]], jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- samples
  fit
}, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES)
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["empty"]] <- sapply(fits, \(x) sum(!is_kept(x)))
jobs[["iterations"]] <- sapply(fits, `[[`, "iterations")
jobs[["late_change"]] <- sapply(fits, \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]]))
jobs[["lowest_r"]] <- NA_real_
for (j in KS) {
  rows <- which(jobs$k == j)
  best <- get_share(best_fit(fits[rows]))
  jobs[["lowest_r"]][rows] <- sapply(fits[rows], \(x) if (all(is_kept(x))) min(match_corners(best, get_share(x))$r) else NA)
}
fwrite(jobs, file.path(OUT_DIR, "starts.csv"))
print(jobs[order(k, loss)], digits = 4, nrows = 100)
cat("ALL DONE\n")
