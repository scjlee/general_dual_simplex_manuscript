# Current recipe without the 99% distance filter (user request, 2026-12-28). Copy of 73_fit_uniform_small_steps.R; all other settings are the same.
# Tumors + normals (502 + 44), regex filter only (13,964 genes at every k), Uniform and Expression marginals, starting steps 0.001, 8 random starts. No split tests.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/81_fit_no_distance_filter.R [k ...]
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")

SET <- "tumor-normal"
KS <- as.numeric(commandArgs(trailingOnly = T))
if (length(KS) == 0) KS <- c(7, 9, 11, 12)
N_STARTS <- 8
N_CORES <- 6  # allowed by the user for this run
MARGINALS <- c("uniform", "expression")
MAX_ITER <- 45000L
STEP <- list(Omega = 0.001, X = 0.001)
OUT_DIR <- f("out/tcga-hnsc/fits/{SET}_no-distance-filter")
LIST_DIR <- path.expand("data/kleverov2026/paper_repo/data/gene_annotation_lists")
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
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15)
expr <- expr[, c(which(type == "01"), if (SET == "tumor-normal") which(type == "11"))]
stopifnot(ncol(expr) == c("tumor" = 502, "tumor-normal" = 546)[[SET]])
coding_genes <- file.path(LIST_DIR, "CODING_ENSEMBL.txt") %>%
  scan(what = "", quiet = T) %>%
  intersect(rownames(expr))
start_genes <- gene_regex_filter(coding_genes[rowMeans(expr[coding_genes, ] >= 1) >= 0.1])
expr <- expr[start_genes, ]

stopifnot(nrow(expr) == 13964, setequal(start_genes, unique(fread("out/tcga-hnsc/fits/tumor-normal_q99_uniform/distances_k-9-12.csv")$gene)))  # same genes as before the filter in 73


# ---- Fits ----
inputs <- lapply(setNames(MARGINALS, MARGINALS), \(m) project_expression(expr, type = m, k = 20))
stopifnot(sapply(inputs, \(x) length(x$a)) == 13964)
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
jobs <- CJ(k = sort(KS, decreasing = T), marginals = MARGINALS, seed = seq_len(N_STARTS), sorted = F)
jobs[["id"]] <- jobs[, paste(marginals, k, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  x <- inputs[[jobs$marginals[[i]]]]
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
for (rows in split(seq_len(nrow(jobs)), jobs[, paste(marginals, k)])) {
  best <- get_share(best_fit(fits[rows]))
  jobs[["lowest_r"]][rows] <- sapply(fits[rows], \(x) if (all(is_kept(x))) min(match_corners(best, get_share(x))$r) else NA)
}
fwrite(jobs, file.path(OUT_DIR, paste0("starts_k-", paste(KS, collapse = "-"), ".csv")))
print(jobs[order(marginals, k, loss)], digits = 4, nrows = 100)
cat("ALL DONE\n")
