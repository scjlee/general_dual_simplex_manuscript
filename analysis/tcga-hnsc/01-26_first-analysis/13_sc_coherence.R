# Single cells (GSE181919): are the marker sets of a corner co-expressed in the same cells, and in which cells?
suppressMessages({library(data.table); library(Matrix)}); out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds")); B <- readRDS(file.path(out, "best_fits.rds")); sc <- readRDS(file.path(out, "sc.rds")); S <- sc$S; md <- sc$md; K <- 12
L <- S; L@x <- log1p(L@x / rep(colSums(S), diff(S@p)) * 1e4); det <- rowMeans(S > 0)
mk <- function(f, j, n = 100) { b <- B[[paste(f, K)]]; W <- pmax(b$W_tilde / T$gsvd[[f]]$s$a, 0); W <- sweep(W, 2, colSums(W), "/"); names(sort(-log2((W[, j] + 1e-7) / (apply(W[, -j], 1, max) + 1e-7))))[1:n] }
bin <- cut(rank(rowMeans(L), ties.method = "first"), 25, labels = FALSE); names(bin) <- rownames(L); set.seed(1)
score <- function(g) { g <- intersect(g, rownames(L)[det > 0.001]); ctl <- unique(unlist(lapply(bin[g], function(b) sample(names(bin)[bin == b], 20)))); list(s = colMeans(L[g, ]) - colMeans(L[ctl, ]), n = length(g), g = g) }
Z <- lapply(c("expressed expression", "expressed uniform"), function(f) lapply(1:K, function(j) score(mk(f, j)))); names(Z) <- c("E", "U")
ty <- md$cell.type; for (q in names(Z)) { M <- sapply(Z[[q]], function(z) tapply(z$s, ty, mean)); colnames(M) <- paste0(q, 1:K); cat("\nmean marker score by cell type,", q, "(genes used:", sapply(Z[[q]], `[[`, "n"), ")\n"); print(round(M, 2)); fwrite(data.table(cell = rownames(M), M), file.path(res, paste0("sc_celltype_", q, ".csv"))) }
mal <- ty == "Malignant.cells"; pid <- md$sample.id[mal]; Lm <- L[, mal]
cat("\nmalignant cells:", sum(mal), "tumours:", length(unique(pid)), "\n")
coh <- rbindlist(lapply(names(Z), function(q) rbindlist(lapply(1:K, function(j) { g <- Z[[q]][[j]]$g; g <- g[rowMeans(Lm[g, , drop = FALSE] > 0) > 0.02]; if (length(g) < 8) return(data.table(set = paste0(q, j), genes = length(g)))
  a <- g[seq(1, length(g), 2)]; b <- g[seq(2, length(g), 2)]; x <- colMeans(Lm[a, ]); y <- colMeans(Lm[b, ]); dp <- log(colSums(S)[mal])                          # split-marker agreement, depth- and tumour-adjusted
  rx <- resid(lm(x ~ dp + factor(pid))); ry <- resid(lm(y ~ dp + factor(pid))); s <- Z[[q]][[j]]$s[mal]; data.table(set = paste0(q, j), genes = length(g), split_half_r_within_tumour = round(cor(rx, ry), 2), between_tumour_var = round(summary(lm(s ~ factor(pid)))$r.squared, 2)) }))), fill = TRUE); print(coh); fwrite(coh, file.path(res, "sc_malignant_coherence.csv"))
sq <- sapply(c(E2 = 2, E4 = 4, E5 = 5, E7 = 7, E9 = 9), function(j) Z$E[[j]]$s[mal]); rr <- apply(sq, 2, function(v) resid(lm(v ~ log(colSums(S)[mal]) + factor(pid)))); cat("\nwithin-tumour correlation of corner scores in malignant cells\n"); print(round(cor(rr, method = "s"), 2))
cat("\ncorrelation of tumour means (malignant pseudobulk; tumours with >= 30 cells)\n"); k <- names(which(table(pid) >= 30)); mm <- sapply(colnames(sq), function(v) tapply(sq[, v], pid, mean)[k]); print(length(k)); print(round(cor(mm, method = "s"), 2)); print(round(mm, 2))
ct <- ty %in% c("Malignant.cells", "Epithelial.cells"); cat("\nkey genes, % of cells detected, malignant vs normal epithelium vs T cells\n"); kg <- c("KRT1","KRT10","LCE3D","KRT16","PI3","SPRR2E","SPRR2G","KLK6","KRT4","KRT13","CRNN","MAL","LAMC2","COL17A1","CAV1","SERPINE1","CXCL10","IDO1","ISG15","IFI6","TAP1","GBP5","HLA-DRA"); print(round(100 * sapply(c("Malignant.cells", "Epithelial.cells", "T.cells", "Macrophages", "Fibroblasts"), function(q) rowMeans(S[kg, ty == q] > 0))))
saveRDS(Z, file.path(out, "sc_scores.rds"))
