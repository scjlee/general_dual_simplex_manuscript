# Figure 5, version 5 tables: marker scores of single cells with stricter control genes (changed after committee review). Nothing is fitted. Run from the repository root.
# Score = mean of the markers minus the mean over markers of 100 control genes from the marker's own expression bin (24 bins). In version 4 a control gene drawn for several
# markers was counted once (as in Seurat), so markers crowded in one bin got controls from the wrong expression level (mostly the technical corner).
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix)}); OUT <- "out/tcga-hnsc/former-figure5"; K <- 12
markers <- fread(file.path(OUT, "markers_v4.csv")); cell <- fread(file.path(OUT, "cells_v4.csv")); old <- as.matrix(cell[, paste0("s", 1:K), with = F]); cell <- cell[, .(cell, sample, patient, tissue, hpv, type)]
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]; mu <- Matrix::rowMeans(sc); bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu)); by_bin <- split(names(bin), bin)
score <- sapply(1:K, function(j) {
  g <- intersect(markers[corner == j, gene], rownames(sc)); set.seed(1); draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}); colnames(score) <- paste0("s", 1:K)
cell <- data.table(cell, score); fwrite(cell, file.path(OUT, "cells_v5.csv"))
ct <- cell[, lapply(.SD, mean), by = type, .SDcols = paste0("s", 1:K)] %>% setnames(c("type", 1:K)); fwrite(ct, file.path(OUT, "celltype_v5.csv"))
hpv <- cell[type == "Malignant cells", .(score = mean(s2), n = .N), by = .(patient, sample, hpv)][n >= 20]; fwrite(hpv, file.path(OUT, "hpv_sc_v5.csv"))
auc <- function(s, p) (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p)
print(data.table(corner = 1:K, r_v4 = round(diag(cor(old, score)), 3), top = ct$type[apply(ct[, -1], 2, which.max)], max = round(apply(ct[, -1], 2, max), 3))); cat("AUC HPV", auc(hpv$score, hpv$hpv == "HPV+"), "\n"); print(wilcox.test(score ~ hpv, hpv, exact = T)$p.value); print(wilcox.test(score ~ hpv, hpv[, .(score = mean(score)), by = .(patient, hpv)])$p.value)
