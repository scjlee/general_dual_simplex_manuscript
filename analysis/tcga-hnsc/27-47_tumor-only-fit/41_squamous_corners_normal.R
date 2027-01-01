# Are the four squamous corners of the main fit (1 basal edge, 3 keratinizing, 9 late epidermal, 11 mucosal) tumor or normal tissue? Stored fit only. Run from the repository root.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix)}); f <- glue::glue; RES <- "out/tcga-hnsc/tables"; source("analysis/tcga-hnsc/shared/hnsc_functions.R")
NAMES <- c("Basal edge", "HPV-associated", "Keratinizing", "Technical", "Immune", "S100A7", "Fibroblast", "NRF2", "Late epidermal", "Gland", "Mucosal", "Muscle"); SQ <- c(1, 3, 9, 11)
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); p <- fit$profile
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), ); m <- expr[rownames(p), ]; m <- sweep(m, 2, colSums(m), "/")
type <- substr(colnames(m), 14, 15); tum <- type == "01"; nor <- type == "11"
# placement: weighted least squares on the 12 profiles, as for CPTAC; same treatment of tumors and normals; negative values set to 0, sum 1
w <- 1 / sqrt(rowMeans(m[, tum]) + 1e-12); h <- qr.coef(qr(p * w), m * w); neg <- colSums(pmax(-h, 0)); h <- pmax(h, 0); h <- sweep(h, 2, colSums(h), "/"); rownames(h) <- NAMES
own <- pmax(get_share(fit), 0); own <- sweep(own, 2, colSums(own), "/"); cat("placed vs fitted share, tumors (rho):", round(sapply(1:12, \(j) cor(h[j, tum], own[j, colnames(h)[tum]], method = "s")), 2), "\n")
pid <- substr(colnames(m), 1, 12); pair <- intersect(pid[nor], pid[tum]); a <- match(pair, ifelse(nor, pid, NA)); b <- match(pair, ifelse(tum, pid, NA))
res <- data.table(corner = NAMES, pairs = length(pair), normal = rowMeans(h[, a]), matched_tumor = rowMeans(h[, b]), all_tumors = rowMeans(h[, tum]), normal_median = matrixStats::rowMedians(h[, a]), tumor_median = matrixStats::rowMedians(h[, b]), p = sapply(1:12, \(j) wilcox.test(h[j, a], h[j, b], paired = T, exact = F)$p.value))
print(res[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 2) else v)]); fwrite(res, file.path(RES, "squamous_corners_normal.csv"))
meta <- fread(file.path(RES, "sample_meta.csv")); site <- meta[match(colnames(m), barcode), site]
print(data.table(site = site[nor], t(h[SQ, nor]))[, c(.N, lapply(.SD, \(v) round(mean(v), 2))), by = site][order(-N)])
mt <- meta[match(colnames(own), barcode)]; for (j in SQ) { o <- order(-own[j, ]); top <- o[1:25]; cat(NAMES[j], "| top 25 tumors: share", round(range(own[j, top]), 2), "median purity", round(median(mt$purity[top], na.rm = T), 2), "vs others", round(median(mt$purity[-top], na.rm = T), 2), "p", signif(wilcox.test(mt$purity[top], mt$purity[-top])$p.value, 2), "| tumors > 0.1:", sum(own[j, ] > .1), "\n") }
# single cells: marker expression in malignant cells and in epithelial cells of normal and leukoplakia tissue
cell <- fread("out/tcga-hnsc/former-figure5/cells_v4.csv"); cell <- cell[type %in% c("Malignant cells", "Epithelial cells")]; sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
g <- intersect(c("LAMA3", "LAMC2", "CAV1", "ITGA3", "KRT5", "KRT14", "KRT16", "KRT6B", "KRT1", "KRT10", "KLK10", "KLK5", "SPRR2B", "KRT13", "KRT4", "MAL", "CRNN", "MUC21"), rownames(sc)); grp <- paste(cell$type, cell$tissue)
print(round(sapply(split(seq_along(grp), grp), \(i) Matrix::rowMeans(sc[g, i] > 0) * 100)))
