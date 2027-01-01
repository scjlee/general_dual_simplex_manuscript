# Plot data for a rough Figure 5, from stored fits only (nothing is fitted).
# Definitions copied from 261226_TCGA-HNSC_biology_k12-k13.Rmd and 261226_CPTAC-HNSC_k12.Rmd.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix); library(GeneralDualSimplex)})
f <- glue::glue
REPORT <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; DATA <- path.expand("data"); K <- 12
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS))
stopifnot(all(is_kept(fit)))
expr <- readRDS(file.path(DATA, "kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
tumours <- colnames(expr)[substr(colnames(expr), 14, 15) == "01"]
profile <- fit$profile; share <- get_share(fit)
x <- project_expression(expr[rownames(profile), tumours], "expression", K)
P <- x$projection
# axes of a new SVD can have the other sign: align them with the stored corners through H_tilde
Ht <- fit$H_tilde; proj_X <- Ht %*% t(P$Psi[1:K, ])
sgn <- sign(diag(cor(proj_X[, -1], fit$X[, -1])))
cat("axis agreement", round(abs(diag(cor(proj_X[, -1], fit$X[, -1]))), 4), "\n")
genes <- t(P$sigma[1:K] * P$Phi[1:K, ]); genes[, -1] <- sweep(genes[, -1], 2, sgn, "*")
fc <- get_fold_change(profile)
markers <- lapply(setNames(nm = colnames(fc)), \(j) names(sort(fc[, j], decreasing = T))[1:100])
top <- rep(NA_character_, nrow(profile)); names(top) <- rownames(profile)
for (j in names(markers)) top[markers[[j]][1:30]] <- j
fwrite(data.table(gene = rownames(profile), genes[, 2:K], corner = top), file.path(OUT, "genes.csv"))
fwrite(data.table(corner = 1:K, fit$X[, -1]), file.path(OUT, "corners.csv"))
cat("sigma", round(P$sigma[1:K], 3), "\n")

# TCGA readouts
pat <- fread(file.path(DATA, "tcga_hnsc/patient.tsv"), na.strings = "NA")[match(substr(tumours, 1, 12), patient)]
tcr <- fread(file.path(DATA, "tcga_hnsc/mitcr.tsv"))
maf <- fread(file.path(DATA, "tcga_hnsc/maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
alt <- c("Missense_Mutation","Nonsense_Mutation","Frame_Shift_Del","Frame_Shift_Ins","Splice_Site","In_Frame_Del","In_Frame_Ins","Nonstop_Mutation","Translation_Start_Site")
s15 <- substr(tumours, 1, 15)
mut <- maf[filter == "PASS" & class %in% alt & gene %in% c("NFE2L2","KEAP1","CUL3"), sample]
fwrite(data.table(tumour = tumours, t(share), hpv = pat$SUBTYPE == "HNSC_HPV+", tcr = tcr[match(substr(tumours, 1, 16), SampleBarcode), totTCR_reads],
  nrf2 = ifelse(s15 %in% maf$sample, s15 %in% mut, NA)) %>% setnames(2:13, paste0("c", 1:12)), file.path(OUT, "tcga.csv"))

# single cells
cell <- fread(cmd = f("zcat {DATA}/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2"), header = F)
setnames(cell, c("cell","patient","sample","sex","age","tissue","subsite","hpv","type"))
cell[["cell"]] <- gsub("-", ".", cell[["cell"]], fixed = T); cell[["type"]] <- gsub(".", " ", cell[["type"]], fixed = T)
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
gm <- Matrix::rowMeans(sc); bin <- setNames(cut(rank(gm, ties.method = "first"), 24, labels = F), names(gm)); by_bin <- split(names(bin), bin)
score <- sapply(markers, function(g) { set.seed(1); g <- intersect(g, rownames(sc))
  ctl <- unique(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100)))); Matrix::colMeans(sc[g, ]) - Matrix::colMeans(sc[ctl, ]) })
fwrite(data.table(type = cell$type, score)[, lapply(.SD, mean), by = type], file.path(OUT, "celltype.csv"))
dt <- data.table(cell[, .(patient, sample, hpv, type)], score = score[, "2"])[type == "Malignant cells"]
fwrite(dt[, .(score = mean(score), n = .N), by = .(patient, sample, hpv)][n >= 20], file.path(OUT, "hpv_sc.csv"))
rm(sc)

# CPTAC: placed on TCGA corners, and fitted from scratch
source_len <- local({
  cnt <- read_matrix(file.path(DATA, "tcga_hnsc/TCGA-HNSC.star_counts.tsv.gz"))
  probe <- fread(file.path(DATA, "tcga_hnsc/gencode.v36.annotation.gtf.gene.probemap"))
  sym <- probe[match(rownames(cnt), id), gene]
  # as in the biology report: the genes of the k = 12 and k = 13 fits, so the placed values are the reported ones
  fit13 <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/13_0_1_{1:8}.rds"), readRDS))
  g <- union(rownames(profile), rownames(fit13$profile))
  st <- tumours[substr(tumours, 1, 16) %in% colnames(cnt)]
  r <- (2^cnt[match(g, sym), substr(st, 1, 16)] - 1) / expr[g, st]; r[!is.finite(r) | r == 0] <- NA
  setNames(matrixStats::rowMedians(sweep(r, 2, matrixStats::colMedians(r, na.rm = T), "/"), na.rm = T), g) })
rna <- read_matrix(file.path(DATA, "cptac_hnscc/HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct"))
g <- intersect(names(which(!is.na(source_len))), rownames(rna)); m <- rna[g, ]; m[is.na(m)] <- 0
m <- pmax(2^m - 1, 0) / source_len[g]; m <- sweep(m, 2, colSums(m), "/")
gg <- intersect(rownames(m), rownames(profile)); w <- 1 / sqrt(rowMeans(m[gg, ]) + 1e-12)
B <- sweep(profile[gg, ], 2, colSums(profile[gg, ]), "/"); placed <- qr.coef(qr(B * w), m[gg, ] * w); placed <- sweep(placed, 2, colSums(placed), "/")
cf <- best_fit(lapply(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{1:8}.rds"), readRDS)); cs <- get_share(cf)[is_kept(cf), ]
mu <- read_matrix(file.path(DATA, "cptac_hnscc/HS_CPTAC_HNSCC_SomaticMutations_gene_level.cbt"))
nr <- colSums(mu[intersect(c("NFE2L2","KEAP1","CUL3"), rownames(mu)), ] > 0) > 0
cli <- fread(file.path(DATA, "cptac_hnscc/HS_CPTAC_HNSCC_CLI.tsi"), na.strings = c("NA", ""))[-1][match(colnames(rna), case_id)]
fwrite(data.table(tumour = colnames(rna), nrf2 = nr[colnames(rna)], cd3 = as.numeric(cli$CD3_IHC_count), placed8 = placed["8", ], placed5 = placed["5", ],
  refit7 = cs["7", ], refit6 = cs["6", ]), file.path(OUT, "cptac.csv"))
auc <- function(s, p) { i <- !is.na(p); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
t1 <- fread(file.path(OUT, "tcga.csv")); t2 <- fread(file.path(OUT, "cptac.csv")); t3 <- fread(file.path(OUT, "hpv_sc.csv"))
rho <- \(a, b) cor(a, b, method = "spearman", use = "complete.obs")
print(c(hpv_tcga = auc(t1$c2, t1$hpv), hpv_sc = auc(t3$score, t3$hpv == "HPV+"), nrf2_tcga = auc(t1$c8, t1$nrf2), nrf2_placed = auc(t2$placed8, t2$nrf2),
  nrf2_refit = auc(t2$refit7, t2$nrf2), tcr = rho(t1$c5, t1$tcr), cd3_refit = rho(t2$refit6, t2$cd3), cd3_placed = rho(t2$placed5, t2$cd3)))
print(t1[, .(hpv_pos = sum(hpv, na.rm = T), hpv_neg = sum(!hpv, na.rm = T), nrf2 = sum(nrf2, na.rm = T), nrf2_known = sum(!is.na(nrf2)), tcr = sum(!is.na(tcr)))])
