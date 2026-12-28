# Fits after the housekeeping-neighbor filter of Kleverov et al., with Expression sums, k = 12: tumors only (502) and tumors + normals (502 + 44).
# Same procedure for both; every gene filter is computed on the set's own samples and no gene list is shared:
#   1. coding genes with TPM >= 1 in at least 10% of the samples, then the regex filter; 2. genes closer than the cutoff (0.0075 or the first argument) to their 10th nearest housekeeping gene are removed (k = 12);
#   3. one pass of the distance filter (99.9% or the second argument) (k = 12, new projection); 4. 8 random starts. No split tests. Stored fits are not repeated.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/60_fit_housekeeping_neighbors.R [cutoff] [quantile]
# Cutoff 0: no housekeeping-neighbor filter, tumors + normals only.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")

K <- 12
N_STARTS <- 8
N_CORES <- 3
N_NEIGHBORS <- 10
ARGS <- as.numeric(commandArgs(trailingOnly = T))
CUTOFF <- c(ARGS, 0.0075)[[1]]  # first argument, default 0.0075; in the units of Kleverov et al.: coordinates divided by sqrt(number of samples)
Q <- if (length(ARGS) > 1) ARGS[[2]] else 0.999  # second argument
OUT_DIR <- paste0("out/20261228_TCGA-HNSC_housekeeping-neighbors", if (CUTOFF == 0) "_none" else if (CUTOFF != 0.0075) f("_{CUTOFF}"), if (Q != 0.999) f("_q{100 * Q}"))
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


# ---- Data ----
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
coding_genes <- file.path(LIST_DIR, "CODING_ENSEMBL.txt") %>%
  scan(what = "", quiet = T) %>%
  intersect(rownames(expr))
housekeeping <- scan(file.path(LIST_DIR, "HK.txt"), what = "", quiet = T)
type <- substr(colnames(expr), 14, 15)
SETS <- list("tumor" = colnames(expr)[type == "01"], "tumor-normal" = c(colnames(expr)[type == "01"], colnames(expr)[type == "11"]))
stopifnot(lengths(SETS) == c(502, 546))
if (CUTOFF == 0) SETS <- SETS["tumor-normal"]


# ---- Filters, each on its own samples ----
expressed <- \(x) gene_regex_filter(coding_genes[rowMeans(x[coding_genes, ] >= 1) >= 0.1])
get_points <- function(x) {
  p <- project_expression(x, type = "expression", k = K)$projection
  t(p$sigma[1:K] * p$Phi[1:K, ]) / sqrt(ncol(x))
}
hk_distance <- function(x) {
  points <- get_points(x)
  stopifnot(nrow(points) == nrow(x))
  setNames(FNN::get.knnx(points[rownames(x) %in% housekeeping, ], points, k = N_NEIGHBORS)$nn.dist[, N_NEIGHBORS], rownames(x))
}
distance_filter <- function(x) {
  p <- project_expression(x, type = "expression", k = K)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(p$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(p$c), FUN = `/`)
  zero <- colSums((p$sigma[2:K] * p$Phi[2:K, ])^2)
  plane <- sqrt(pmax(rowSums(Z^2) / p$r - 1 - zero, 0))
  zero <- sqrt(zero)
  rownames(x)[zero <= quantile(zero, Q) & plane <= quantile(plane, Q)]
}
# The copied code must return the stored list on all 548 samples and the stored distances
stored <- rownames(readRDS("out/261225_TCGA-HNSC_informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
stopifnot(setequal(expressed(expr), stored))
old <- fread("out/20261228_tcga-hnsc_housekeeping-distance/distances.csv")[sums == "Expression"]
stopifnot(all.equal(unname(hk_distance(expr[old$gene, ])), old$distance, tolerance = 1e-5))

steps <- lapply(SETS, function(s) {
  start <- expressed(expr[, s])
  distance <- hk_distance(expr[start, s])
  far <- start[distance >= CUTOFF]
  list("start" = start, "distance" = distance, "far" = far, "final" = distance_filter(expr[far, s]))
})
saveRDS(steps, file.path(OUT_DIR, "gene_filters.rds"))
for (n in names(steps)) {
  x <- steps[[n]]
  cat(n, "| start", length(x$start), "| after housekeeping neighbors", length(x$far), "| after distance filter", length(x$final), "| on the housekeeping list", sum(x$final %in% housekeeping), "\n  distance filter removed:", sort(setdiff(x$far, x$final)), "\n")
}
cat("final genes in both:", length(Reduce(intersect, lapply(steps, `[[`, "final"))), "\n")


# ---- Fits ----
inputs <- lapply(setNames(names(SETS), names(SETS)), \(n) project_expression(expr[steps[[n]]$final, SETS[[n]]], type = "expression", k = 20))
rm(expr)
jobs <- CJ(set = names(SETS), seed = seq_len(N_STARTS))
jobs[["id"]] <- jobs[, paste(set, K, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  x <- inputs[[jobs$set[[i]]]]
  fit <- fit_corners(x$projection, K, jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- SETS[[jobs$set[[i]]]]
  fit
}, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES)
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["empty"]] <- sapply(fits, \(x) sum(!is_kept(x)))
print(jobs[order(set, loss)])
cat("ALL DONE\n")
