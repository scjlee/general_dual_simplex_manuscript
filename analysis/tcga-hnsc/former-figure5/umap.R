# UMAPs for Figure 5A (genes and tumors, stored k = 12 fit) and 5C (GSE181919 cells), and marker scores per cell. Nothing is fitted.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix); library(GeneralDualSimplex)})
f <- glue::glue
REPORT <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; DATA <- path.expand("data"); K <- 12; N_THREADS <- 4
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS))
fc <- get_fold_change(fit$profile)
markers <- lapply(setNames(nm = colnames(fc)), \(j) names(sort(fc[, j], decreasing = T))[1:100])

# A: same settings as 261226_TCGA-HNSC_k-9-13.Rmd (dimensions 2 to k, 10 neighbors, seed 4)
expr <- readRDS(file.path(DATA, "kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
tumors <- colnames(expr)[substr(colnames(expr), 14, 15) == "01"]
P <- project_expression(expr[rownames(fit$profile), tumors], "expression", K)$projection
run_umap <- function(x) { set.seed(4); uwot::umap(x, nn_method = "annoy", n_neighbors = 10, n_threads = 1) }
gene_xy <- run_umap(t(P$sigma[2:K] * P$Phi[2:K, ])); tumor_xy <- run_umap(t(P$sigma[2:K] * P$Psi[2:K, ]))
corner <- setNames(rep(1:K, each = 100), unlist(markers)); stopifnot(!anyDuplicated(names(corner)))
fwrite(data.table(gene = rownames(fit$profile), x = gene_xy[, 1], y = gene_xy[, 2], corner = corner[rownames(fit$profile)]), file.path(OUT, "umap_genes.csv"))
status <- fread(file.path(DATA, "tcga_hnsc/patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient), SUBTYPE]
fwrite(data.table(tumor = tumors, x = tumor_xy[, 1], y = tumor_xy[, 2], hpv = fcoalesce(sub("HNSC_", "", status), "unknown")), file.path(OUT, "umap_tumors.csv"))

# C: log-normalized counts, 2,000 variable genes, 30 principal components, no batch correction
cell <- fread(cmd = f("zcat {DATA}/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2"), header = F)
setnames(cell, c("cell", "patient", "sample", "sex", "age", "tissue", "subsite", "hpv", "type"))
cell[["cell"]] <- gsub("-", ".", cell[["cell"]], fixed = T); cell[["type"]] <- gsub(".", " ", cell[["type"]], fixed = T)
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
mu <- Matrix::rowMeans(sc); v <- Matrix::rowMeans(sc^2) - mu^2
ok <- Matrix::rowSums(sc > 0) >= 50; bin <- cut(rank(mu[ok], ties.method = "first"), 20, labels = F)
z <- ave(log(v[ok] / mu[ok]), bin, FUN = \(x) (x - mean(x)) / sd(x)); hvg <- names(mu)[ok][order(-z)[1:2000]]
X <- Matrix::t(sc[hvg, ]); set.seed(1)
pc <- irlba::prcomp_irlba(X, n = 30, center = T, scale. = sqrt(v[hvg]))$x
set.seed(4); xy <- uwot::umap(pc, n_neighbors = 30, min_dist = 0.3, n_threads = N_THREADS, n_sgd_threads = 1)
# marker score as in extract.R: mean of the markers minus mean of 100 control genes per marker from the same expression bin
gbin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu)); by_bin <- split(names(gbin), gbin)
score <- sapply(markers, function(g) { set.seed(1); g <- intersect(g, rownames(sc))
  ctl <- unique(unlist(lapply(g, \(i) sample(by_bin[[gbin[[i]]]], 100)))); Matrix::colMeans(sc[g, ]) - Matrix::colMeans(sc[ctl, ]) })
colnames(score) <- paste0("s", 1:K)
fwrite(data.table(cell[, .(cell, sample, patient, tissue, hpv, type)], x = xy[, 1], y = xy[, 2], score), file.path(OUT, "umap_cells.csv"))
old <- fread(file.path(OUT, "celltype.csv"), header = T); new <- data.table(type = cell$type, score)[, lapply(.SD, mean), by = type][match(old$type, type)]
cat("largest difference to celltype.csv:", max(abs(as.matrix(old[, -1]) - as.matrix(new[, -1]))), "\n")
cat("markers found per corner:", sapply(markers, \(g) sum(g %in% rownames(sc))), "\n")
