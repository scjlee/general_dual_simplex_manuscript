# Tests 1-3 of 00_plan.md: technical variance, subspace reproducibility, outside validators. No vertex fitting.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)})
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
d <- readRDS(file.path(out, "input.rds")); meta <- d$meta
sets <- d[c("curated", "expressed", "detected")]; scalings <- c("uniform", "expression", "Landa")
gsvd <- function(Y, type, k = 30) {
  s <- ScaleDSO(Y, type = type, max_iterations = 5000L, tolerance = 1e-8)
  p <- FindProjection(s$scale(Y), k = k, method = "irlba"); list(s = s, p = p)
}
zmat <- function(Y, s) { V <- as.matrix(s$scale(Y)); V / sqrt(outer(rowSums(V), colSums(V))) - sqrt(outer(rowSums(V), colSums(V))) }
overlap <- function(A, B) mean(svd(crossprod(qr.Q(qr(A)), qr.Q(qr(B))))$d^2)   # 1 = same subspace

## fits used everywhere: TPM, all 548 samples
grid <- CJ(set = names(sets), scaling = scalings, sorted = FALSE)
fits <- mclapply(seq_len(nrow(grid)), function(i) gsvd(d$tpm[sets[[grid$set[i]]], ], grid$scaling[i]), mc.cores = 9)
names(fits) <- paste(grid$set, grid$scaling); saveRDS(fits, file.path(out, "gsvd.rds"))
spec <- rbindlist(lapply(names(fits), function(n) data.table(fit = n, i = 1:30, sigma = fits[[n]]$p$sigma)))
fwrite(spec, file.path(res, "singular_values.csv"))

## test 1: binomial thinning of counts into halves; lengths recovered from the count/TPM ratio
len <- { r <- d$counts / d$tpm; r[!is.finite(r) | d$counts < 10] <- NA; r <- sweep(r, 2, matrixStats::colMedians(r, na.rm = TRUE), "/"); matrixStats::rowMedians(r, na.rm = TRUE) }
names(len) <- rownames(d$tpm)
set.seed(1); h1 <- matrix(rbinom(length(d$counts), d$counts, 0.5), nrow(d$counts), dimnames = dimnames(d$counts)); h2 <- d$counts - h1
ok <- !is.na(len) & rowSums(is.na(d$counts)) == 0; cat("genes with counts and length:", sum(ok), "of", length(ok), "\n")
to_tpm <- function(h) sweep(sweep(h, 1, len, "/"), 2, d$depth / 2, "/") * 1e6
t1 <- to_tpm(h1); t2 <- to_tpm(h2)
cat("check: cor(log TPM, rebuilt) =", diag(cor(log1p(d$tpm[ok, 1:20]), log1p((t1 + t2)[ok, 1:20] / 2)))[1:3], "\n")
thin <- mclapply(seq_len(nrow(grid)), function(i) {
  g <- sets[[grid$set[i]]]; g <- g[ok[g] & rowSums(h1[g, ] > 0) >= 5 & rowSums(h2[g, ] > 0) >= 5]
  a <- gsvd(t1[g, ], grid$scaling[i]); b <- gsvd(t2[g, ], grid$scaling[i])
  z1 <- zmat(t1[g, ], a$s); z2 <- zmat(t2[g, ], b$s)
  tot <- (rowSums(z1^2) + rowSums(z2^2)) / 2; sig <- rowSums(z1 * z2)
  bin <- cut(rank(-rowMeans(d$tpm[g, ])) / length(g), c(0, 1/3, 2/3, 1), c("High", "Middle", "Low"))
  v <- data.table(grid[i], bin = bin, tot, sig)[, .(observed = sum(tot), signal = sum(sig)), by = .(set, scaling, bin)]
  v[, `:=`(pct_observed = 100 * observed / sum(observed), pct_signal = 100 * signal / sum(observed), pct_technical = 100 * (observed - signal) / sum(observed))]
  o <- data.table(grid[i], k = 2:20, samples = sapply(2:20, function(k) overlap(t(a$p$Psi[2:k, , drop = FALSE] * rep(sqrt(a$p$c), each = k - 1)), t(b$p$Psi[2:k, , drop = FALSE] * rep(sqrt(b$p$c), each = k - 1)))),
                  genes = sapply(2:20, function(k) overlap(t(a$p$Phi[2:k, , drop = FALSE] * rep(sqrt(a$p$r), each = k - 1)), t(b$p$Phi[2:k, , drop = FALSE] * rep(sqrt(b$p$r), each = k - 1)))))
  list(v = v, o = o)
}, mc.cores = 9)
fwrite(rbindlist(lapply(thin, `[[`, "v")), file.path(res, "thinning_variance.csv")); fwrite(rbindlist(lapply(thin, `[[`, "o")), file.path(res, "thinning_overlap.csv"))

## test 2b: disjoint patient halves, gene-side subspace, 10 splits of primary tumours
tum <- which(meta$type == "tumour"); jobs <- CJ(split = 1:10, g = seq_len(nrow(grid)))
pat <- mclapply(seq_len(nrow(jobs)), function(j) {
  set.seed(jobs$split[j]); a <- sample(tum, length(tum) %/% 2); b <- setdiff(tum, a); i <- jobs$g[j]
  g <- sets[[grid$set[i]]]; g <- g[rowSums(d$tpm[g, a] > 0) >= 5 & rowSums(d$tpm[g, b] > 0) >= 5]
  A <- gsvd(d$tpm[g, a], grid$scaling[i], 20)$p; B <- gsvd(d$tpm[g, b], grid$scaling[i], 20)$p
  # same metric for all scalings: project fitted Z-loadings
  data.table(grid[i], split = jobs$split[j], k = 2:20, genes = sapply(2:20, function(k) overlap(t(A$Phi[2:k, , drop = FALSE] * rep(sqrt(A$r), each = k - 1)), t(B$Phi[2:k, , drop = FALSE] * rep(sqrt(B$r), each = k - 1)))))
}, mc.cores = 14)
fwrite(rbindlist(pat), file.path(res, "patient_split_overlap.csv"))
