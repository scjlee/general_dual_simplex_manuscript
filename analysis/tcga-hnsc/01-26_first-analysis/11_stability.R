# Do the k = 12 corners return when each half of the tumours is fitted alone? 10 splits, both scalings, expressed genes.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)}); out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds")); B <- readRDS(file.path(out, "best_fits.rds")); d <- readRDS(file.path(out, "input.rds")); K <- 12
spec <- function(W) { W <- sweep(pmax(W, 0), 2, colSums(pmax(W, 0)), "/"); l <- log2(W + 1e-6); l - rowMeans(l) }                   # gene specificity of each corner
greedy <- function(R) { v <- rep(NA, nrow(R)); R0 <- R; for (i in seq_len(nrow(R))) { m <- which(R0 == max(R0), arr.ind = TRUE)[1, ]; v[m[1]] <- R[m[1], m[2]]; R0[m[1], ] <- -9; R0[, m[2]] <- -9 }; v }
fitW <- function(s, type) { g <- T$genes$expressed; Y <- d$tpm[g, s]; Y <- Y[rowSums(Y > 0) >= 5, ]; sc <- ScaleDSO(Y, type = type, max_iterations = 5000L, tolerance = 1e-8); p <- FindProjection(sc$scale(Y), k = K, method = "irlba")
  o <- lapply(1:3, function(z) FindSolution(p, solver = "positivity", init = "random_invertible", seed = z, max_iter = 8000L)); o <- o[[which.min(sapply(o, function(x) x@loss))]]; o@solution$W_tilde / sc$a }
j <- CJ(type = c("expression", "uniform"), split = 1:10, half = 1:2, sorted = FALSE)
W <- mclapply(seq_len(nrow(j)), function(i) { set.seed(j$split[i]); a <- sample(T$samples, 245); fitW(if (j$half[i] == 1) a else setdiff(T$samples, a), j$type[i]) }, mc.cores = 14, mc.preschedule = FALSE)
r <- rbindlist(lapply(seq_len(nrow(j)), function(i) { f <- paste("expressed", j$type[i]); full <- B[[paste(f, K)]]$W_tilde / T$gsvd[[f]]$s$a; g <- intersect(rownames(full), rownames(W[[i]])); data.table(j[i], comp = 1:K, r = greedy(cor(spec(full[g, ]), spec(W[[i]][g, ])))) }))
h <- r[, .(both_halves = min(r)), by = .(type, split, comp)]
z <- h[, .(median_r = round(median(both_halves), 2), found_in = sum(both_halves >= 0.5)), by = .(type, comp)]; fwrite(z, file.path(res, "half_stability.csv")); print(dcast(z, comp ~ type, value.var = c("median_r", "found_in")))
