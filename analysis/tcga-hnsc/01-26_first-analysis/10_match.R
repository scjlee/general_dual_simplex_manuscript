# Test 5: is each corner found by the other scaling at any k = 5..18? Also: patient-half stability and protein support.
suppressMessages({library(data.table); library(GeneralDualSimplex); library(parallel)}); out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds")); B <- readRDS(file.path(out, "best_fits.rds")); d <- readRDS(file.path(out, "input.rds")); s <- T$samples
Hs <- function(n) { b <- B[[n]]; h <- b$H_tilde * diag(b$M); sweep(h, 2, colSums(h), "/") }          # component share of each tumour
Ws <- function(n) { b <- B[[n]]; f <- sub(" [0-9]+$", "", n); pmax(b$W_tilde / T$gsvd[[f]]$s$a, 0) }
top <- function(W, j, n = 6) names(sort(-log2((W[, j] + 1e-7 * sum(W[, j])) / (apply(sweep(W[, -j], 2, colSums(W[, -j]), "/") * sum(W[, j]), 1, max) + 1e-7 * sum(W[, j])))))[1:n]
K <- 12
cmp <- rbindlist(lapply(list(c("expressed expression", "expressed uniform"), c("expressed uniform", "expressed expression"), c("expressed expression", "curated uniform"), c("expressed expression", "expressed Landa"), c("curated uniform", "expressed expression")), function(p) {
  A <- Hs(paste(p[1], K)); W <- Ws(paste(p[1], K)); X <- t(T$gsvd[[p[2]]]$p$Psi[2:18, ])
  rbindlist(lapply(1:K, function(j) { rs <- sapply(5:18, function(k) max(cor(A[j, ], t(Hs(paste(p[2], k))), method = "s"))); 
    data.table(from = p[1], to = p[2], comp = j, mass = round(100 * diag(B[[paste(p[1], K)]]$M)[j], 1), top = paste(top(W, j), collapse = " "), r_same_k = round(rs[K - 4], 2), r_best = round(max(rs), 2), k_best = (5:18)[which.max(rs)], R2_12 = round(summary(lm(A[j, ] ~ X[, 1:11]))$adj.r.squared, 2)) })) }))
fwrite(cmp, file.path(res, "component_matching.csv")); print(cmp[, -c("mass")], nrows = 100)
rp <- fread("data/tcga_hnsc/rppa.txt"); P <- as.matrix(rp[match(substr(s, 1, 15), substr(SampleID, 1, 15)), -(1:2)]); P <- P[, colSums(!is.na(P)) > 150]
pr <- rbindlist(lapply(c("expressed expression", "expressed uniform"), function(f) { A <- Hs(paste(f, K)); R <- cor(t(A), P, method = "s", use = "p"); n <- colSums(!is.na(P)); data.table(fit = f, comp = rep(1:K, ncol(P)), protein = rep(colnames(P), each = K), rho = c(R), n = rep(n, each = K)) }))
pr[, p := 2 * pt(-abs(rho) * sqrt((n - 2) / (1 - rho^2)), n - 2)]; pr[, fdr := p.adjust(p, "BH"), by = fit]; fwrite(pr, file.path(res, "component_protein.csv"))
for (f in unique(pr$fit)) { cat("\n", f, "\n"); print(pr[fit == f][order(-rho), .(proteins = paste(sprintf("%s %.2f", protein[1:6], rho[1:6]), collapse = ", "), n_fdr05 = sum(fdr < .05)), by = comp][order(comp)]) }
