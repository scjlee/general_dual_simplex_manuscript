# QC measures of the 546 samples (502 primary tumours, 44 normal). Nothing is fitted.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(GeneralDualSimplex); library(parallel)})
f <- glue::glue; K <- 12
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
D <- "data"
expr <- readRDS(path.expand(file.path(D, "kleverov2026/large/x/HNSC.Rda"))) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15); tum <- colnames(expr)[type == "01"]; nor <- colnames(expr)[type == "11"]
g <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
cat(length(tum), length(nor), length(g), "genes; expressed only in normal?", sum(rowMeans(expr[setdiff(rownames(expr), g), nor] >= 1) >= 0.1 & rowMeans(expr[setdiff(rownames(expr), g), tum] >= 1) < 0.1), "\n")
B <- file.path(D, "kleverov2026/paper_repo/data/HNSC/biomedical")
print(list.files(path.expand(B)))
rd <- \(x) fread(file.path(B, f("nationwidechildrens.org_biospecimen_{x}_hnsc.txt")), na.strings = c("", "[Not Available]", "[Not Applicable]", "[Unknown]", "[Not Evaluated]"))[-1]
an <- rd("analyte"); s <- c(tum, nor)
RIN <- as.numeric(an[match(substr(s, 1, 20), bcr_analyte_barcode), rinvalue])
sl <- tryCatch(rd("slide"), error = \(e) NULL); if (!is.null(sl)) print(names(sl))
cnt <- read_matrix(file.path(D, "tcga_hnsc/TCGA-HNSC.star_counts.tsv.gz")); probe <- fread(file.path(D, "tcga_hnsc/gencode.v36.annotation.gtf.gene.probemap")); sym <- probe[match(rownames(cnt), id), gene]
cnt <- cnt[, match(substr(s, 1, 16), colnames(cnt))]; cnt <- 2^cnt - 1
q <- data.table(sample = s, type = ifelse(s %in% nor, "normal", "tumour"), plate = substr(s, 22, 25), RIN,
  reads = colSums(cnt), detected = colSums(cnt >= 5), mito = colSums(cnt[grepl("^MT-", sym), ]) / colSums(cnt),
  coding_part = colSums(expr[g, s]) / colSums(expr[, s]), top50 = apply(expr[g, s], 2, \(x) sum(sort(x, decreasing = T)[1:50]) / sum(x)))
dist_samples <- function(m, k) { # user's two distances, for samples, in the feature-space simplex
  p <- project_expression(m, "expression", k)$projection; sc <- ScaleDSO(m, type = "expression", max_iterations = 5000L, tolerance = 1e-8)
  Z <- sweep(as.matrix(sc$scale(m)) / sqrt(p$r), 2, sqrt(p$c), "/"); zero <- colSums((p$sigma[2:k] * p$Psi[2:k, ])^2)
  data.table(sample = colnames(m), zero = sqrt(zero), plane = sqrt(pmax(colSums(Z^2) / p$c - 1 - zero, 0)), axis_part = apply(sweep(p$Psi[2:k, ]^2, 2, p$c, "*"), 2, max)) }
fg <- rownames(readRDS("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_1.rds")$profile)
a <- dist_samples(expr[fg, tum], K); b <- dist_samples(expr[fg, s], K)
q <- merge(q, a[, .(sample, zero_T = zero, plane_T = plane, axis_T = axis_part)], by = "sample", all.x = T) %>% merge(b[, .(sample, zero_N = zero, plane_N = plane, axis_N = axis_part)], by = "sample")
sh <- fread("out/tcga-hnsc/former-figure5/tcga.csv"); q[["tech"]] <- sh[match(q$sample, tumour), c4]
q[, old12 := sample %in% fread("out/tcga-hnsc/tables/dropped_tumours.csv")$barcode]
fwrite(q, "out/tcga-hnsc/fits/normal-and-QC/qc.csv")
print(q[, lapply(.SD, \(x) round(median(x, na.rm = T), 3)), by = type, .SDcols = c("RIN","reads","detected","mito","coding_part","top50","zero_N","plane_N")])
print(q[, .(missing_RIN = sum(is.na(RIN)), missing_counts = sum(is.na(reads)), below7 = sum(RIN < 7, na.rm = T), below6 = sum(RIN < 6, na.rm = T)), by = type]); print(quantile(q[type == "tumour", RIN], c(0, .05, .1, .25, .5), na.rm = T))
cols <- c("RIN","reads","detected","mito","coding_part","top50","zero_T","plane_T","tech")
print(round(cor(q[type == "tumour", ..cols], method = "spearman", use = "pairwise"), 2))
cat("largest axis part, tumours only", round(sort(q$axis_T, decreasing = T)[1:8], 2), "| with normals", round(sort(q$axis_N, decreasing = T)[1:8], 2), "\n")
print(q[type == "tumour"][order(-zero_T)][1:12, .(sample, plate, RIN, reads, detected, top50, zero_T, plane_T, axis_T, tech, old12)])
print(q[type == "tumour"][order(-plane_T)][1:12, .(sample, plate, RIN, reads, detected, top50, zero_T, plane_T, axis_T, tech, old12)])
print(q[type == "tumour"][order(-tech)][1:12, .(sample, plate, RIN, reads, detected, mito, top50, tech, old12)])
print(q[, .(n = .N, normal = sum(type == "normal"), RIN = median(RIN, na.rm = T), detected = median(detected), mito = round(median(mito), 3), tech = round(median(tech, na.rm = T), 2), old12 = sum(old12)), by = plate][order(-tech)])
