# Figure 5, version 4 tables, from stored fits only (nothing is fitted). Run from the repository root.
# Markers: genes at least 2-fold higher in a corner than in the next highest corner, at most the top 100 per corner.
# Shares (panels D-F): negative values set to 0, then rescaled so that the 12 shares of a tumor sum to 1.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix); library(GeneralDualSimplex)})
f <- glue::glue; REPORT <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; DATA <- path.expand("data"); K <- 12
MIN_LOG2 <- 1; MAX_MARKERS <- 100
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); profile <- fit$profile
fc <- get_fold_change(profile)
markers <- lapply(setNames(nm = colnames(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= MIN_LOG2], MAX_MARKERS) }); stopifnot(!anyDuplicated(unlist(markers)))
nonneg <- function(s) { s <- pmax(s, 0); sweep(s, 2, colSums(s), "/") }

# A: marker labels on the version 3 UMAP
g <- fread(file.path(OUT, "umap_genes_v3.csv")); lab <- setNames(rep(1:K, lengths(markers)), unlist(markers)); g[["corner"]] <- lab[g$gene]
fwrite(g, file.path(OUT, "umap_genes_v4.csv"))

# C: marker score = mean of the markers minus mean of 100 control genes per marker from the same expression bin
cell <- fread(file.path(OUT, "umap_cells.csv")); old <- as.matrix(cell[, paste0("s", 1:K), with = F]); cell <- cell[, .(cell, sample, patient, tissue, hpv, type)]
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]; mu <- Matrix::rowMeans(sc)
bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu)); by_bin <- split(names(bin), bin)
found <- lapply(markers, intersect, rownames(sc))
score <- sapply(found, function(g) { set.seed(1); ctl <- unique(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100)))); Matrix::colMeans(sc[g, , drop = F]) - Matrix::colMeans(sc[ctl, ]) })
colnames(score) <- paste0("s", 1:K); cell <- data.table(cell, score); fwrite(cell, file.path(OUT, "cells_v4.csv"))
fwrite(cell[, lapply(.SD, mean), by = type, .SDcols = paste0("s", 1:K)] %>% setnames(c("type", 1:K)), file.path(OUT, "celltype_v4.csv"))
fwrite(cell[type == "Malignant cells", .(score = mean(s2), n = .N), by = .(patient, sample, hpv)][n >= 20], file.path(OUT, "hpv_sc_v4.csv"))
print(data.table(corner = 1:K, markers = lengths(markers), in_cells = lengths(found), r_old_score = round(diag(cor(old, score)), 3)))
fwrite(data.table(corner = rep(1:K, lengths(markers)), gene = unlist(markers), log2_fold = unlist(lapply(names(markers), \(j) fc[markers[[j]], j]))), file.path(OUT, "markers_v4.csv"))

# D-F: non-negative shares
t1 <- fread(file.path(OUT, "tcga.csv")); raw <- get_share(fit); stopifnot(max(abs(raw["2", ] - t1$c2)) < 1e-8)
new <- nonneg(raw); for (j in 1:K) t1[[paste0("c", j)]] <- new[j, ]; fwrite(t1, file.path(OUT, "tcga_v4.csv"))
negative <- list(TCGA = raw)

# CPTAC: `placed` as in extract.R
cnt <- read_matrix(file.path(DATA, "tcga_hnsc/TCGA-HNSC.star_counts.tsv.gz")); probe <- fread(file.path(DATA, "tcga_hnsc/gencode.v36.annotation.gtf.gene.probemap")); sym <- probe[match(rownames(cnt), id), gene]
expr <- readRDS(file.path(DATA, "kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
fit13 <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/13_0_1_{1:8}.rds"), readRDS)); all_genes <- union(rownames(profile), rownames(fit13$profile))
st <- colnames(raw)[substr(colnames(raw), 1, 16) %in% colnames(cnt)]
r <- (2^cnt[match(all_genes, sym), substr(st, 1, 16)] - 1) / expr[all_genes, st]; r[!is.finite(r) | r == 0] <- NA
source_len <- setNames(matrixStats::rowMedians(sweep(r, 2, matrixStats::colMedians(r, na.rm = T), "/"), na.rm = T), all_genes); rm(cnt, r)
rna <- read_matrix(file.path(DATA, "cptac_hnscc/HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct"))
u <- intersect(names(which(!is.na(source_len))), rownames(rna)); m <- rna[u, ]; m[is.na(m)] <- 0
m <- pmax(2^m - 1, 0) / source_len[u]; m <- sweep(m, 2, colSums(m), "/")
gg <- intersect(rownames(m), rownames(profile)); w <- 1 / sqrt(rowMeans(m[gg, ]) + 1e-12)
B <- sweep(profile[gg, ], 2, colSums(profile[gg, ]), "/"); placed <- qr.coef(qr(B * w), m[gg, ] * w); placed <- sweep(placed, 2, colSums(placed), "/")
refit <- get_share(best_fit(lapply(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{1:8}.rds"), readRDS)))
t2 <- fread(file.path(OUT, "cptac.csv")); stopifnot(max(abs(placed["8", ] - t2$placed8)) < 1e-6, max(abs(refit["7", ] - t2$refit7)) < 1e-6, max(abs(refit["6", ] - t2$refit6)) < 1e-6)
old2 <- copy(t2); np <- nonneg(placed); nr <- nonneg(refit)
t2[["placed8"]] <- np["8", ]; t2[["placed5"]] <- np["5", ]; t2[["refit7"]] <- nr["7", ]; t2[["refit6"]] <- nr["6", ]; fwrite(t2, file.path(OUT, "cptac_v4.csv"))
negative$placed <- placed; negative$refit <- refit
cat("negative part removed per tumor (median, max):\n"); print(sapply(negative, \(s) { x <- -colSums(pmin(s, 0)); round(c(median = median(x), max = max(x)), 3) }))

# effect on the numbers in the figure
auc <- function(s, p) { i <- !is.na(p); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
rho <- \(a, b) cor(a, b, method = "spearman", use = "complete.obs"); t3 <- fread(file.path(OUT, "hpv_sc.csv")); t4 <- fread(file.path(OUT, "hpv_sc_v4.csv")); o1 <- fread(file.path(OUT, "tcga.csv"))
print(rbind(before = c(auc(o1$c2, o1$hpv), auc(t3$score, t3$hpv == "HPV+"), auc(o1$c8, o1$nrf2), auc(old2$placed8, old2$nrf2), auc(old2$refit7, old2$nrf2), rho(old2$refit6, old2$cd3)),
  after = c(auc(t1$c2, t1$hpv), auc(t4$score, t4$hpv == "HPV+"), auc(t1$c8, t1$nrf2), auc(t2$placed8, t2$nrf2), auc(t2$refit7, t2$nrf2), rho(t2$refit6, t2$cd3))) %>% round(4) %>%
  `colnames<-`(c("hpv_tcga", "hpv_cells", "nrf2_tcga", "nrf2_placed", "nrf2_refit", "cd3_refit")))
cat("panel B check, Spearman with TCR reads / HPV / NRF2 mutation, raw vs floored shares:\n")
b <- sapply(1:K, \(j) { x <- raw[j, ]; y <- new[j, ]; c(corner = j, tcr_raw = rho(x, t1$tcr), tcr_new = rho(y, t1$tcr), hpv_raw = rho(x, +t1$hpv), hpv_new = rho(y, +t1$hpv), nrf2_raw = rho(x, +t1$nrf2), nrf2_new = rho(y, +t1$nrf2), share_rho = rho(x, y), zeros = sum(y == 0)) })
print(round(t(b), 3))
