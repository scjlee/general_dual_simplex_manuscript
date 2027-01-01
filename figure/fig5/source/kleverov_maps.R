# Cell coordinates of Kleverov et al. for GSE181919 (Seurat objects of their data archive), read without Seurat.
suppressPackageStartupMessages({library(Matrix); library(data.table)})
get <- function(file) {
  a <- attributes(readRDS(path.expand(file.path("data/kleverov2026/large/x", file))))
  m <- as.data.table(a$meta.data, keep.rownames = "cell"); print(dim(m)); print(names(m)); print(names(a$reductions)); print(names(a$commands))
  for (r in setdiff(names(a$reductions), c("pca", "harmony"))) { e <- attr(a$reductions[[r]], "cell.embeddings"); stopifnot(identical(rownames(e), m$cell)); m[[paste0(r, "_1")]] <- e[, 1]; m[[paste0(r, "_2")]] <- e[, 2] }
  m
}
dir.create("out/figures/fig5/kleverov-maps", showWarnings = F, recursive = T)
fwrite(get("GSE181919_integrated.rds"), "out/figures/fig5/kleverov-maps/kleverov_cells.csv")
fwrite(get("GSE181919_malignant_integrated.rds"), "out/figures/fig5/kleverov-maps/kleverov_malignant.csv")
