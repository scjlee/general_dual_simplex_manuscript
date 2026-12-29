# Figure 4A (candidate for Figure 4, DREAM mixtures): plotted values from raw counts. No solver is run; panel D uses stored fits.
# Run from the repository root: OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript figure/fig4A/extract_data.R [processes]
source("artifact/20261225_fig5_dream/fun.R")
I <- readRDS(file.path(out, "input_s.rds")); OUT <- "figure/fig4A/data"; DS <- paste0("DS", 1:4)
nc <- as.integer(c(commandArgs(TRUE), 4)[1]); coding <- I$anno$coding & !I$anno$MT
counts <- lapply(setNames(DS, DS), \(n) I$counts[, colnames(I$V[[n]])])
cpm <- lapply(counts, \(V) 1e6 * rowMeans(norm_cols(V)))           # mean counts per million of each gene
size <- lapply(counts, \(V) colSums(V[coding, ]) / mean(colSums(V[coding, ])))
group <- lapply(cpm, \(m) factor(fcase(m <= 0, NA_character_, rank(-m) <= 400, "Abundant", m < 1, "Rare", default = "Other"), c("Rare", "Other", "Abundant")))

# A: known proportions; genes by mean expression
fwrite(rbindlist(lapply(DS, \(n) { H <- I$H[[n]]; data.table(dataset = n, cell = rownames(H), sample = rep(seq_len(ncol(H)), each = nrow(H)), proportion = as.vector(H)) })), file.path(OUT, "A_proportions.csv"))
fwrite(rbindlist(lapply(DS, \(n) data.table(dataset = n, group = group[[n]], bin = floor(4 * log10(cpm[[n]])) / 4)[!is.na(group), .(genes = .N), by = .(dataset, group, bin)])), file.path(OUT, "A_genes.csv"))

# B: all detected genes. Variance of Z beyond its first singular component, by gene group; `left` is what remains after regression on the known proportions,
# `left_shuffled` the mean of the same over 1,000 shuffles of the samples of the known proportions (the depth of each sample stays in place, so depth cannot count as explained).
# `depth`: total of coding, non-mitochondrial genes (plotted, as in C and D) or of all genes (check).
B <- CJ(dataset = DS, type = TY, depth = c("coding", "all"), sorted = FALSE)
fwrite(rbindlist(mclapply(seq_len(nrow(B)), \(i) { n <- B$dataset[i]; k <- cpm[[n]] > 0; Y <- counts[[n]][k, ]; H <- I$H[[n]]; q <- project(Y, B$type[i], nrow(H)); stopifnot(q$conv)
  w <- q$b / sqrt(q$p$c); u <- sqrt(q$p$c); Z <- sweep(Y * (q$a / sqrt(q$p$r)), 2, w, "*"); Z <- Z - (Z %*% u) %*% t(u); s <- if (B$depth[i] == "coding") size[[n]] else colSums(Y) / mean(colSums(Y)); g <- group[[n]][k]
  G <- lapply(split(seq_along(g), g), \(j) crossprod(Z[j, ])); total <- sapply(G, \(A) sum(diag(A)))   # residual sums of squares from the sample cross-products of each gene group
  left <- \(P) { X <- cbind(u, t(sweep(P, 2, s * w, "*"))); D <- qr(X); Q <- qr.Q(D)[, seq_len(D$rank)]; sapply(G, \(A) sum(diag(A)) - sum(Q * (A %*% Q))) }
  set.seed(1); null <- rowMeans(replicate(1000, left(H[, sample(ncol(H))]))); data.table(B[i], group = names(G), genes = as.vector(table(g)), share = total / sum(total), left = left(H) / total, left_shuffled = null / total)[, unexplained := left / left_shuffled] }, mc.cores = nc)), file.path(OUT, "B_variance.csv"))

# C: subspace score when rare or abundant genes are removed
G <- unique(rbind(CJ(low = c(0, .01, .03, .1, .3, 1, 3, 10), top = c(0, 400)), CJ(low = c(0, 1), top = c(0, 6, 50, 100, 200, 400, 800))))
J <- CJ(g = seq_len(nrow(G)), dataset = DS, type = TY, sorted = FALSE); J <- cbind(G[J$g], J[, .(dataset, type)])
C <- rbindlist(mclapply(seq_len(nrow(J)), \(i) { n <- J$dataset[i]; m <- cpm[[n]]; k <- m > 0 & m >= J$low[i] & rank(-m) > J$top[i]; H <- I$H[[n]]; q <- suppressWarnings(project(counts[[n]][k, ], J$type[i], nrow(H)))
  data.table(J[i], genes = sum(k), conv = q$conv, cell = rownames(H), score = subspace_r2(h_space(q, size[[n]]), H)[, "adj"]) }, mc.cores = nc))
fwrite(C, file.path(OUT, "C_sweep.csv")); cat("not converged:", C[conv == FALSE, uniqueN(paste(low, top, dataset, type))], "of", nrow(J), "\n")

# D: stored deconvolutions (best of 8 starts)
S <- fread(file.path(res, "raw_counts.csv")); SET <- data.table(set = c("all", "low1", "top400", "low1top400"), low = c(0, 1, 0, 1), top = c(0, 0, 400, 400))
fwrite(S[set %in% SET$set & cell != "cancer", .(set, dataset, type, cell, genes, error = loss, r, chance)], file.path(OUT, "D_deconvolution.csv"))

# check: the four gene sets of D must give the stored subspace scores and gene numbers
x <- merge(merge(C[, .(mine = mean(score), n = genes[1]), by = .(low, top, dataset, type)], SET, by = c("low", "top")), unique(S[, .(set, dataset, type, stored = subspace, genes)]), by = c("set", "dataset", "type"))
stopifnot(nrow(x) == 48, x[, all(n == genes)]); cat("largest difference from stored subspace scores:", x[, max(abs(mine - stored))], "\n")
p <- "../general_dual_simplex"; git <- \(...) system2("git", c("-C", p, ...), stdout = TRUE)
writeLines(c(paste("GeneralDualSimplex", packageVersion("GeneralDualSimplex")), paste("commit", git("rev-parse", "HEAD")), paste0("git status --porcelain R src: ", if (length(d <- git("status", "--porcelain", "R", "src"))) paste(d, collapse = "; ") else "clean"),
  paste("sha256", system2("sha256sum", file.path(out, c("input_s.rds", "raw_count_fits.rds")), stdout = TRUE))), "figure/fig4A/package_commit.txt")
