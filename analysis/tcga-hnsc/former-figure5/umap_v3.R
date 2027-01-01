# Figure 5A, version 3: UMAPs of genes and of tumors, each built together with the 12 fitted corners (stored k = 12 fit; nothing is fitted). Run from the repository root.
# Corners projected afterward onto a finished UMAP landed away from their own genes or tumors (technical, gland, immune, S100A7), so they are part of the input here.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(GeneralDualSimplex)})
f <- glue::glue; OUT <- "out/tcga-hnsc/former-figure5"; K <- 12; ax <- 2:K
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); tumors <- colnames(fit$H_tilde); genes <- rownames(fit$profile)
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
P <- project_expression(expr[genes, tumors], "expression", K)$projection
agree <- diag(cor((fit$H_tilde %*% t(P$Psi[1:K, ]))[, ax], fit$X[, ax])); stopifnot(min(abs(agree)) > 0.9)  # sign of each dimension
build <- function(points, corners) {
  corners <- sweep(corners[, ax], 2, sign(agree), "*"); set.seed(4)
  xy <- uwot::umap(rbind(points, corners), nn_method = "annoy", n_neighbors = 10, n_threads = 1); n <- nrow(points)
  list(points = xy[1:n, ], corners = data.table(corner = 1:K, x = xy[n + 1:K, 1], y = xy[n + 1:K, 2]))
}
gene <- build(t(P$sigma[ax] * P$Phi[ax, ]), fit$X); tumor <- build(t(P$sigma[ax] * P$Psi[ax, ]), t(fit$Omega))
old_g <- fread(file.path(OUT, "umap_genes.csv")); old_t <- fread(file.path(OUT, "umap_tumors.csv")); stopifnot(identical(old_g$gene, genes), identical(old_t$tumor, tumors))
old_g[["x"]] <- gene$points[, 1]; old_g[["y"]] <- gene$points[, 2]; old_t[["x"]] <- tumor$points[, 1]; old_t[["y"]] <- tumor$points[, 2]
fwrite(old_g, file.path(OUT, "umap_genes_v3.csv")); fwrite(old_t, file.path(OUT, "umap_tumors_v3.csv"))
fwrite(rbind(data.table(map = "genes", gene$corners), data.table(map = "tumors", tumor$corners)), file.path(OUT, "umap_corners_v3.csv"))
