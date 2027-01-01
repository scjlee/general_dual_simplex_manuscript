# Which quantile of the distance filter removes the genes that dominate a dimension, after the housekeeping-neighbor filter (cutoffs 0.0075 and 0.01)? k = 12, one pass, nothing is fitted.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/63_quantile_test.R [0]
# With the argument 0: tumors + normals without the housekeeping-neighbor filter, written to a folder of its own.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
K <- 12
QUANTILES <- c(0.999, 0.998, 0.9975, 0.997, 0.996, 0.995, 0.994, 0.992, 0.99, 0.988, 0.985)
WATCH <- c("FDCSP", "FABP4", "ODAM", "LTF", "BPIFA1")
NO_NEIGHBORS <- identical(commandArgs(trailingOnly = T), "0")
OUT_DIR <- paste0("out/tcga-hnsc/plots/quantile-test", if (NO_NEIGHBORS) "_no-neighbor-filter")
dir.create(OUT_DIR, showWarnings = F)

expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15)
SETS <- list("tumor" = colnames(expr)[type == "01"], "tumor-normal" = c(colnames(expr)[type == "01"], colnames(expr)[type == "11"]))

if (NO_NEIGHBORS) SETS <- SETS["tumor-normal"]

get_distances <- function(x) {
  p <- project_expression(x, type = "expression", k = K)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(p$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(p$c), FUN = `/`)
  zero <- colSums((p$sigma[2:K] * p$Phi[2:K, ])^2)
  data.table(gene = rownames(x), zero = sqrt(zero), plane = sqrt(pmax(rowSums(Z^2) / p$r - 1 - zero, 0)))
}
result <- list()
genes <- list()
for (cutoff in if (NO_NEIGHBORS) "0" else c("0.0075", "0.01")) {
  steps <- readRDS(paste0("out/tcga-hnsc/fits/housekeeping-neighbors", if (cutoff == "0.01") "_0.01", "/gene_filters.rds"))
  for (n in names(SETS)) {
    x <- expr[steps[[n]][[if (NO_NEIGHBORS) "start" else "far"]], SETS[[n]]]
    d <- get_distances(x)
    d[["zero_percentile"]] <- 100 * frank(d$zero) / nrow(d)
    cat("\n", n, cutoff, "| zero-distance percentile:", d[match(WATCH, gene), paste(gene, round(zero_percentile, 2), collapse = ", ")], "\n")
    for (q in QUANTILES) {
      kept <- d[zero <= quantile(zero, q) & plane <= quantile(plane, q), gene]
      p <- project_expression(x[kept, ], "expression", K)$projection
      part <- sweep(p$Phi[2:K, ]^2, 2, p$r, "*")
      sample_part <- sweep(p$Psi[2:K, ]^2, 2, p$c, "*")
      top <- order(-apply(part, 2, max))[1:3]
      result[[length(result) + 1]] <- data.table(set = n, cutoff, quantile = q, kept = length(kept), removed = nrow(d) - length(kept), still_in = paste(intersect(WATCH, kept), collapse = " "),
        largest_gene_part = max(part), top_genes = paste0(kept[top], " ", round(apply(part, 2, max)[top], 2), collapse = ", "), largest_sample_part = max(sample_part), sample = substr(SETS[[n]][which.max(apply(sample_part, 2, max))], 6, 15))
      genes[[length(genes) + 1]] <- data.table(set = n, cutoff, quantile = q, gene = setdiff(d$gene, kept))
    }
  }
}
result <- rbindlist(result)
genes <- rbindlist(genes)
fwrite(result, file.path(OUT_DIR, "quantiles.csv"))
fwrite(genes, file.path(OUT_DIR, "removed_genes.csv"))
options(width = 250)
print(result[, .(set, cutoff, percent = 100 * quantile, kept, removed, still_in, top_genes, sample_part = round(largest_sample_part, 2), sample)])

# Markers of the k = 12 fits without the housekeeping-neighbor filter (at least 2-fold, at most 100 per corner) that the quantile removes
CORNERS <- list("tumor" = c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle"),
  "tumor-normal" = c("NRF2 + HPV", "C1", "C3 + C9", "Technical", "Immune", "Fibroblast", "C11", "C6", "Muscle", "C14", "C13", "C10"))
FITS <- c("tumor" = "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits", "tumor-normal" = "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits")
lost <- lapply(names(SETS), function(n) {
  fc <- get_fold_change(best_fit(lapply(f("{FITS[[n]]}/12_0_1_{1:8}.rds"), readRDS))$profile)
  lapply(1:12, function(j) {
    x <- sort(fc[, j], decreasing = T)
    top <- head(names(x)[x >= 1], 100)
    genes[set == n, .(corner = CORNERS[[n]][[j]], markers = length(top), removed = sum(gene %in% top)), by = .(set, cutoff, quantile)]
  }) %>% rbindlist()
}) %>% rbindlist()
fwrite(lost, file.path(OUT_DIR, "markers_removed.csv"))
for (n in names(SETS)) print(dcast(lost[set == n], cutoff + corner + markers ~ quantile, value.var = "removed"))
print(genes[quantile == 0.9975, .(genes = paste(sort(gene), collapse = " ")), by = .(set, cutoff)])
