# Is the CPTAC RNA matrix already divided by gene length? Compare it with TCGA TPM and TCGA counts, gene by gene.
suppressMessages(library(data.table)); out <- "out/tcga-hnsc/fits/first-analysis"; T <- readRDS(file.path(out, "tumour.rds")); d <- readRDS(file.path(out, "input.rds")); g <- T$genes$expressed; s <- T$samples
cnt <- d$counts[g, ]; rat <- cnt / d$tpm[g, ]; rat[!is.finite(rat) | cnt < 10] <- NA; rat <- sweep(rat, 2, matrixStats::colMedians(rat, na.rm = TRUE), "/"); len <- log2(setNames(matrixStats::rowMedians(rat, na.rm = TRUE), g))
x <- fread("data/cptac_hnscc/HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct"); R <- as.matrix(x[, -1]); rownames(R) <- x[[1]]; R[is.na(R)] <- 0; q <- intersect(g[is.finite(len)], rownames(R)); m <- log2(rowMeans(2^R[q, ] - 1) + 1e-3); t <- log2(rowMeans(d$tpm[q, s])); k <- m > 0
print(summary(lm(m[k] - t[k] ~ len[q][k]))$coefficients); cat("slope 0 = already per length (like TPM/FPKM), slope 1 = count-like; genes", sum(k), "\n")
