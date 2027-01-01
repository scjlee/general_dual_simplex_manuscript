# Is the CPTAC corner matched to the TCGA HPV corner a proliferation program or a 17q12-q21 amplicon? Stored fit only.
suppressMessages({library(data.table); library(magrittr); library(GeneralDualSimplex)})
A <- "out/tcga-hnsc/tables"; O <- "out/tcga-hnsc/former-figure5"; CD <- path.expand("data/cptac_hnscc/HS_CPTAC_HNSCC_"); source("analysis/tcga-hnsc/shared/hnsc_functions.R")
b <- best_fit(lapply(sprintf("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_%d.rds", 1:8), readRDS)); fc <- get_fold_change(b$profile); top <- names(sort(fc[, 3], decreasing = TRUE))[1:100]
s <- pmax(get_share(b), 0); s <- sweep(s, 2, colSums(s), "/"); h <- s[3, ]; cat("share of corner 3, top tumors\n"); print(round(sort(h, decreasing = TRUE)[1:10], 2)); print(round(quantile(h), 3)); cat("part of total share in top 5 tumors", sum(sort(h, decreasing = TRUE)[1:5]) / sum(h), "\n")
cn <- read_matrix(paste0(CD, "SCNA_log2_gene_level.cct")); f <- list.files(dirname(CD), full.names = TRUE); print(basename(f)); id <- intersect(names(h), colnames(cn))
G <- c("ERBB2", "PGAP3", "PSMD3", "CASC3", "CDC6", "TOP2A", "SMARCE1"); print(round(cn[intersect(G, rownames(cn)), names(sort(h[id], decreasing = TRUE))[1:8]], 2)); cat("ERBB2 CN vs share", cor(cn["ERBB2", id], h[id], method = "spearman"), "\n")
print(sort(round(fc[intersect(c(G, "MKI67", "MCM2", "MCM5", "MCM6", "PCNA", "CCNB1", "BUB1", "CDK1", "AURKA", "E2F1", "CDKN2A", "CCNE2", "TYMS", "RRM2"), rownames(fc)), 3], 2), decreasing = TRUE))
P <- c("MKI67", "PCNA", "MCM2", "MCM3", "MCM4", "MCM5", "MCM6", "MCM7", "CDK1", "CCNB1", "CCNB2", "BUB1", "AURKA", "AURKB", "PLK1", "RRM2", "TYMS", "BIRC5", "CDC20", "UBE2C") # proliferation genes, none on 17q12-q21.2
rn <- grep("RNAseq.*_Tumor", f, value = TRUE); stopifnot(length(rn) == 1); print(rn); x <- read_matrix(rn[1]); if (max(x, na.rm = TRUE) > 100) x <- log2(x + 1); id2 <- intersect(names(h), colnames(x)); P <- intersect(P, rownames(x)); z <- colMeans(t(scale(t(x[P, id2]))), na.rm = TRUE)
cat("tumors:", length(id2), "\n"); cat("proliferation vs each CPTAC corner share\n"); print(round(apply(s[, id2], 1, \(v) cor(v, z, method = "spearman")), 2)); r <- cor.test(h[id2], z, method = "spearman", exact = FALSE); print(c(r$estimate, p = r$p.value))
R <- as.matrix(read.csv(file.path(A, "cptac_reference_shares.csv"), row.names = 1, check.names = FALSE)); i3 <- intersect(id2, colnames(R)); cat("proliferation vs TCGA-reference HPV share", cor(R[2, i3], z[i3], method = "spearman"), "\n")
nx <- sort(h[id2], decreasing = TRUE); keep <- names(nx)[-(1:5)]; cat("without the top 5 tumors", cor(h[keep], z[keep], method = "spearman"), "\n")
no <- setdiff(id2, "C3N-01756"); r <- cor.test(h[no], z[no], method = "spearman", exact = FALSE); cat("without the ERBB2-amplified tumor", r$estimate, r$p.value, "\n")
t1 <- fread(file.path(O, "tcga_v4.csv")); e <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")); e <- as.matrix(e); e <- e[!duplicated(rownames(e)), ]; P2 <- intersect(P, rownames(e)); zt <- colMeans(t(scale(t(log2(e[P2, t1$tumour] + 1)))))
cat("TCGA: proliferation vs each corner share\n"); print(round(sapply(1:12, \(j) cor(t1[[paste0("c", j)]], zt, method = "spearman")), 2)); neg <- which(t1$hpv %in% FALSE); cat("HPV-negative TCGA only", cor(t1$c2[neg], zt[neg], method = "spearman"), "n", length(neg), "\n"); print(table(t1$hpv, useNA = "a"))
cat("proliferation genes: CPTAC", length(P), " TCGA", length(P2), " used in the CPTAC fit", length(intersect(P, rownames(b$profile))), "\n")
# Adjustment for grade and purity (review by gpt-6.3-astra): partial Spearman, stored shares only
partial <- function(a, b, Z) { d <- na.omit(data.frame(a, b, Z)); k <- lapply(d, rank); f1 <- residuals(lm(k$a ~ ., data = as.data.frame(k[-(1:2)]))); f2 <- residuals(lm(k$b ~ ., data = as.data.frame(k[-(1:2)]))); sprintf("n %d, unadjusted %.2f, adjusted %.2f", nrow(d), cor(k$a, k$b), cor(f1, f2)) }
TD <- path.expand("data/tcga_hnsc"); pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(t1$tumour, 1, 12), patient)]; gr <- unname(c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE])
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt")); pu <- pur[match(substr(t1$tumour, 1, 15), array), purity]
cat("TCGA all, grade + purity:", partial(t1$c2, zt, data.frame(gr, pu)), "\n"); cat("TCGA HPV-negative, grade + purity:", partial(t1$c2[neg], zt[neg], data.frame(gr, pu)[neg, ]), "\n")
cli <- fread(paste0(CD, "CLI.tsi"), na.strings = c("NA", ""))[-1][match(id2, case_id)]; cat("CPTAC own fit, grade:", partial(h[id2], z, data.frame(gr = as.numeric(substr(cli$histologic_grade, 2, 2)))), "\n")
cat("TCGA HPV-negative, each corner:", round(sapply(1:12, \(j) cor(t1[[paste0("c", j)]][neg], zt[neg], method = "spearman")), 2), "\n")
