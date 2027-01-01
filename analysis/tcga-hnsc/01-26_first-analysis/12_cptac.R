# Independent cohort (CPTAC HNSCC): refit from scratch (A), transfer of TCGA profiles + protein support (B). Rules in 00_plan.md.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)}); out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"; CP <- "data/cptac_hnscc/HS_CPTAC_HNSCC_"
T <- readRDS(file.path(out, "tumour.rds")); B <- readRDS(file.path(out, "best_fits.rds")); d <- readRDS(file.path(out, "input.rds")); K <- 12
rd <- function(f) { x <- fread(paste0(CP, f)); m <- as.matrix(x[, -1]); rownames(m) <- x[[1]]; m[!duplicated(rownames(m)), ] }
R <- rd("RNAseq_RSEM_UQ_log2_Tumor.cct"); R[is.na(R)] <- 0; P <- rd("Proteomics_TMT_Gene_level_Tumor.cct"); P <- P[rowSums(!is.na(P)) >= 60, ]
cat("RNA range", range(R), " protein genes", nrow(P), " shared tumours", length(intersect(colnames(R), colnames(P))), "\n")
g0 <- T$genes$expressed; cnt <- d$counts[g0, ]; rat <- cnt / d$tpm[g0, ]; rat[!is.finite(rat) | cnt < 10] <- NA; rat <- sweep(rat, 2, matrixStats::colMedians(rat, na.rm = TRUE), "/"); len <- setNames(matrixStats::rowMedians(rat, na.rm = TRUE), g0)
g <- intersect(g0[is.finite(len)], rownames(R)); Y <- (2^R[g, ] - 1) / len[g]; Y[Y < 0] <- 0; Y <- sweep(Y, 2, colSums(Y), "/") * 1e6; Y <- Y[rowSums(Y > 0) >= 5, ]; g <- rownames(Y); cat("genes", length(g), "\n")
spec <- function(W) { W <- sweep(pmax(W, 0), 2, colSums(pmax(W, 0)), "/"); l <- log2(W + 1e-6); l - rowMeans(l) }
greedy <- function(R) { v <- m0 <- rep(NA, nrow(R)); R0 <- R; for (i in seq_len(nrow(R))) { m <- which(R0 == max(R0), arr.ind = TRUE)[1, ]; v[m[1]] <- R[m[1], m[2]]; m0[m[1]] <- m[2]; R0[m[1], ] <- -9; R0[, m[2]] <- -9 }; list(r = v, m = m0) }
nnls_pg <- function(A, y, it = 3000) { AtA <- crossprod(A); Aty <- crossprod(A, y); L <- max(eigen(AtA, only.values = TRUE)$values); H <- matrix(1 / ncol(A), ncol(A), ncol(y)); Z <- H; t <- 1; for (i in 1:it) { Hn <- pmax(Z - (AtA %*% Z - Aty) / L, 0); tn <- (1 + sqrt(1 + 4 * t^2)) / 2; Z <- Hn + (t - 1) / tn * (Hn - H); H <- Hn; t <- tn }; H }
set.seed(1); r <- list(); store <- list()
for (type in c("expression", "uniform")) { f <- paste("expressed", type); W <- pmax(B[[paste(f, K)]]$W_tilde / T$gsvd[[f]]$s$a, 0)
  # A: refit
  sc <- ScaleDSO(Y, type = type, max_iterations = 5000L, tolerance = 1e-8); p <- FindProjection(sc$scale(Y), k = K, method = "irlba"); lev <- sweep(p$Psi[2:K, ]^2, 2, p$c, "*"); cat(type, "largest single-tumour share of an axis:", round(sort(apply(lev, 1, max), decreasing = TRUE)[1:4], 2), "\n")
  o <- mclapply(1:12, function(z) FindSolution(p, solver = "positivity", init = "random_invertible", seed = z, max_iter = 15000L), mc.cores = 12); l <- sapply(o, function(x) x@loss); cat("starts at the best loss:", sum(l < min(l) * 1.001), "of 12\n"); o <- o[[which.min(l)]]
  m <- greedy(cor(spec(W[g, ]), spec(o@solution$W_tilde / sc$a)))
  # B: transfer, in the metric of the scaling used for the fit
  w <- if (type == "expression") 1 / sqrt(rowMeans(Y)) else 1 / rowMeans(Y); A <- sweep(W[g, ], 2, colSums(W[g, ]), "/") * w; H <- nnls_pg(A, Y * w / 1e6); H <- sweep(H, 2, colSums(H), "/"); colnames(H) <- colnames(Y); store[[type]] <- H
  s <- intersect(colnames(H), colnames(P)); Pz <- t(scale(t(P[, s])))
  sup <- t(sapply(1:K, function(j) { mk <- names(sort(-log2((sweep(W, 2, colSums(W), "/")[, j] + 1e-7) / (apply(sweep(W, 2, colSums(W), "/")[, -j], 1, max) + 1e-7))))[1:100]; q <- intersect(mk, rownames(Pz)); y <- colMeans(Pz[q, , drop = FALSE], na.rm = TRUE); t <- cor.test(H[j, s], y, method = "s", exact = FALSE)
    rnd <- replicate(500, cor(H[j, s], colMeans(Pz[sample(nrow(Pz), length(q)), ], na.rm = TRUE), method = "s")); each <- cor(H[j, s], t(Pz[q, , drop = FALSE]), method = "s", use = "p"); c(length(q), t$estimate, t$p.value, mean(rnd >= t$estimate), mean(each > 0)) }))
  tp <- sapply(1:K, function(j) paste(names(sort(-log2((sweep(W, 2, colSums(W), "/")[, j] + 1e-7) / (apply(sweep(W, 2, colSums(W), "/")[, -j], 1, max) + 1e-7))))[1:4], collapse = " "))
  r[[type]] <- data.table(type, comp = 1:K, top = tp, refit_r = round(m$r, 2), refit_match = m$m, n_prot = sup[, 1], prot_rho = round(sup[, 2], 2), prot_fdr = signif(p.adjust(sup[, 3], "BH"), 2), random_p = sup[, 4], markers_pos = round(sup[, 5], 2)) }
r <- rbindlist(r); fwrite(r, file.path(res, "cptac_validation.csv")); saveRDS(store, file.path(out, "cptac_H.rds")); print(r)
