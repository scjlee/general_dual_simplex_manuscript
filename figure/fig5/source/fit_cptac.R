# CPTAC's own fit, used for Supplementary Figure X: 109 CPTAC-HNSC tumors, Empirical marginals (type "expression"), k = 12, 99.9% distance filter, 8 random starts.
# Coding genes with TPM >= 1 in at least 10% of the samples, then the regex filter. The solver settings are the defaults of fit_corners() in hnsc_functions.R and differ from fit_tcga.R:
# stage 1 650 iterations (penalty 1; starting steps 0.1 for Omega, 0.001 for X), stage 2 at most 20,000 (penalty 0.01; 0.001 for both).
# TCGA is used only for the list of coding genes and for gene lengths, because CPTAC RNA is not divided by gene length.
# Code of analysis/tcga-hnsc/reports/261226_CPTAC-HNSC_k12.Rmd. Stored fits are not repeated; delete out/figures/fig5/fits/cptac/ to refit.
#   OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript figure/fig5/source/fit_cptac.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("figure/fig5/source/hnsc_functions.R")

DATA_DIR <- "data"
OUT_DIR <- "out/figures/fig5/fits/cptac"
N_CORES <- 1
K <- 12
DISTANCE_QUANTILE <- 0.999
N_STARTS <- 8
stopifnot(packageVersion("GeneralDualSimplex") == "0.49.0")


# ---- Data and filters ----
gene_regex_filter <- function(gnames) {
  regexs <- c(
    "^LOC\\d+", "^C\\w+orf\\d+", "orf", "^SNOR.+", "^LINC\\d+", "^AC\\d+\\.\\d+", "^AF\\d+\\.\\d+", "^AL\\d+\\.\\d+",
    "^AP\\d+\\.\\d+", "^FP\\d+\\.\\d+", "-AS\\d$",  # non-coding
    "^MT-.+", "^(MRPL|MRPS).+",  # mito
    ".+rRNA$", "^(RPL|RPS).+",  # rRNA
    "^IG[H|K|L]", "^TRA[V|J|C]", "^TRB[V|D|J|C]"  # immune receptors
  )
  keep <- "^RPS6K|^MORF4|^IGHMBP2$|^IGLON5$"  # matched by accident
  regexs %>%
    lapply(\(pat) grep(pat, gnames, ignore.case = T, value = T)) %>%
    unlist() %>%
    unique() %>%
    grep(keep, ., invert = T, value = T) %>%
    setdiff(gnames, .)
}

tcga_mtx <- file.path(DATA_DIR, "kleverov2026", "large", "x", "HNSC.Rda") %>%  # TPM matrix of Kleverov et al.
  readRDS() %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
coding_genes <- file.path(DATA_DIR, "kleverov2026", "paper_repo", "data", "gene_annotation_lists", "CODING_ENSEMBL.txt") %>%
  scan(what = "", quiet = T) %>%
  unique() %>%
  intersect(rownames(tcga_mtx))
tumours <- colnames(tcga_mtx)[substr(colnames(tcga_mtx), 14, 15) == "01"]

count_mtx <- read_matrix(file.path(DATA_DIR, "tcga_hnsc", "TCGA-HNSC.star_counts.tsv.gz"))
probe_dt <- fread(file.path(DATA_DIR, "tcga_hnsc", "gencode.v36.annotation.gtf.gene.probemap"))
symbols <- probe_dt[match(rownames(count_mtx), id), gene]
shared_tumours <- tumours[substr(tumours, 1, 16) %in% colnames(count_mtx)]
ratio <- (2^count_mtx[match(coding_genes, symbols), substr(shared_tumours, 1, 16)] - 1) / tcga_mtx[coding_genes, shared_tumours]
ratio[!is.finite(ratio) | ratio == 0] <- NA
gene_length <- ratio %>%
  sweep(MARGIN = 2, STATS = matrixStats::colMedians(., na.rm = T), FUN = `/`) %>%
  matrixStats::rowMedians(na.rm = T) %>%
  setNames(nm = coding_genes)
rm(count_mtx, ratio, tcga_mtx)

cptac_rna <- read_matrix(file.path(DATA_DIR, "cptac_hnscc", "HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct"))
genes <- intersect(names(which(!is.na(gene_length))), rownames(cptac_rna))
cptac_mtx <- cptac_rna[genes, ] %>%
  `[<-`(is.na(.), value = 0) %>%
  `^`(2, .) %>%
  `-`(1) %>%
  pmax(0) %>%
  `/`(gene_length[genes])
cptac_mtx <- 1e6 * sweep(cptac_mtx, MARGIN = 2, STATS = colSums(cptac_mtx), FUN = `/`)

expressed_genes <- genes[rowMeans(cptac_mtx >= 1) >= 0.1]
regex_genes <- gene_regex_filter(expressed_genes)
cptac_mtx <- cptac_mtx[regex_genes, ]

# Distances of the DualSimplex package within dimensions 2 to k (zero) and to the plane of the first k dimensions
get_distances <- function(x, k) {
  projection <- project_expression(x, type = "expression", k = k)$projection
  scaling <- ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)
  Z <- as.matrix(scaling$scale(x)) %>%
    `/`(sqrt(projection$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(projection$c), FUN = `/`)
  zero <- colSums((projection$sigma[2:k] * projection$Phi[2:k, ])^2)
  data.table(
    name = rownames(x),
    zero_distance = sqrt(zero),
    plane_distance = sqrt(pmax(rowSums(Z^2) / projection$r - 1 - zero, 0)),
    largest_part = apply(sweep(projection$Phi[2:k, ]^2, MARGIN = 2, STATS = projection$r, FUN = `*`), 2, max)
  )
}

before_dt <- get_distances(cptac_mtx, K)
before_dt[["removed"]] <- before_dt[, zero_distance > quantile(zero_distance, DISTANCE_QUANTILE) | plane_distance > quantile(plane_distance, DISTANCE_QUANTILE)]
kept_genes <- before_dt[removed == F, name]
cat("tumors", ncol(cptac_mtx), " expressed", length(expressed_genes), " after regex", length(regex_genes), " kept", length(kept_genes), "\n")
x <- project_expression(cptac_mtx[kept_genes, ], type = "expression", k = 20)


# ---- Fits ----
job_dt <- data.table(id = f("cptac_{K}_{1:N_STARTS}"), seed = 1:N_STARTS)
fits <- run_jobs(job_dt, function(i) {
  fit <- fit_corners(x$projection, K, job_dt$seed[[i]])
  fit[["profile"]] <- get_profile(fit, x$a)
  fit[["W_tilde"]] <- NULL
  fit
}, OUT_DIR, file.path(OUT_DIR, "progress.log"), N_CORES)
stopifnot(all(sapply(fits, \(y) identical(rownames(y$profile), names(x$a)) && ncol(y$H_tilde) == ncol(cptac_mtx))))  # stored fits belong to these genes and tumors
print(data.table(seed = 1:N_STARTS, loss = sapply(fits, `[[`, "loss"), lost_corners = sapply(fits, \(y) sum(!is_kept(y))))[order(loss)], digits = 4)
