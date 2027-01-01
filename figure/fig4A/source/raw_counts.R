# Added after review: raw counts (no scaling to a common library size), gene sets defined on the counts themselves, 8 starts as for TPM. In vitro only.
# Landa sums are meant for raw counts; analysis script 07_fit_counts.R used counts per million, gene sets defined on TPM and 4 starts.
source("figure/fig4A/source/fun.R"); I <- readRDS(file.path(out, "input_s.rds")); g0 <- I$anno$coding & !I$anno$MT
ST <- c("all", "low1", "coding1", "top400", "low1top400", "paper")
J <- CJ(set = ST, dataset = paste0("DS", 1:4), type = TY, sorted = FALSE)
get <- function(z) { n <- J$dataset[z]; V <- I$counts[, colnames(I$V[[n]])]; m <- rowMeans(sweep(V, 2, colSums(V), "/")) * 1e6; a <- m > 0; low <- m >= 1; top <- rank(-m) > 400
  k <- switch(J$set[z], all = a, low1 = low, coding1 = low & I$anno$coding, top400 = a & top, low1top400 = low & top, paper = a & I$sets[[n]]$paper); list(q = suppressWarnings(project(V[k, ], J$type[z], nrow(I$H[[n]]))), s = colSums(V[g0, ]) / mean(colSums(V[g0, ])), H = I$H[[n]], n = sum(k), depth = max(colSums(V)) / min(colSums(V))) }
G <- CJ(z = seq_len(nrow(J)), start = 1:8, sorted = FALSE)
fits <- file.path(out, "raw_count_fits.rds"); nc <- as.integer(commandArgs(TRUE)[1])
if (!file.exists(fits)) { r <- mclapply(seq_len(nrow(G)), function(i) { d <- get(G$z[i]); f <- fit(d$q, G$start[i]); list(loss = f$loss, H = f$H) }, mc.cores = nc, mc.preschedule = FALSE)
G[, loss := sapply(r, `[[`, "loss")]; saveRDS(list(G = G, J = J, H = lapply(r, `[[`, "H")), fits) }
K <- readRDS(fits); G <- K$G; r <- lapply(K$H, function(h) list(H = h))
# Scores: H is divided by the sample size factor before matching, so that library size cannot affect the matching (loss; loss_nodepth is without this step). Chance: same score against shuffled samples.
S <- rbindlist(mclapply(seq_len(nrow(J)), function(z) { b <- G[, which(z == ..z)]; b <- b[which.min(G$loss[b])]; d <- get(z); E <- r[[b]]$H; a <- calibrate(E, d$q, "rna"); l <- calibrate(E, d$q, "ls", d$s); D <- sweep(a$H, 2, d$s, "/"); x <- merge(score_paper(D, d$H), score_paper(a$H, d$H)[, .(cell, loss_nodepth = loss)], by = "cell"); set.seed(1); ch <- median(replicate(100, median(score_paper(D, d$H[, sample(ncol(d$H))])$loss))); x2 <- merge(x, score_full(a$H, d$H), by = "cell", all = TRUE)
  x2 <- merge(merge(x2, score_paper(sweep(l$H, 2, d$s, "/"), d$H)[, .(cell, loss_ls = loss)], by = "cell", all = TRUE), score_free(E, d$H, d$s), by = "cell", all = TRUE); sub <- mean(subspace_r2(h_space(d$q, d$s), d$H)[, "adj"]); data.table(J[z], genes = d$n, depth_ratio = d$depth, conv = d$q$conv, neg = sum(a$g <= 0) + sum(l$g <= 0), x2, subspace = sub, chance = ch) }, mc.cores = nc))
fwrite(S, file.path(res, "raw_counts.csv")); x <- S[cell != "cancer"]; options(width = 160)
print(unique(S[, .(set, dataset, genes, depth_ratio)])[, .(genes = paste(range(genes), collapse = "-"), depth = paste(round(range(depth_ratio), 2), collapse = "-")), by = set]); cat("weights <= 0:", S[, sum(neg)], " not converged:", S[, sum(!conv)], "\n")
for (m in c("loss", "loss_nodepth", "loss_ls", "r_free")) { cat("\n", m, "\n"); print(dcast(x, set ~ type, value.var = m, fun.aggregate = function(v) round(median(v), 2))) }
cat("\nby dataset, 1 - r^2\n"); print(dcast(x, set + type ~ dataset, value.var = "loss", fun.aggregate = function(v) round(median(v), 2)))
cat("\nRMSE incl. cancer\n"); print(dcast(S[, .(v = sqrt(mean(rmse^2))), by = .(set, type, dataset)], set ~ type, value.var = "v", fun.aggregate = function(v) round(mean(v), 3)))
cat("\nsubspace\n"); print(dcast(unique(S[, .(set, type, dataset, subspace)]), set ~ type, value.var = "subspace", fun.aggregate = function(v) round(mean(v), 2)))
cat("\nchance level\n"); print(dcast(unique(S[, .(set, type, dataset, chance)]), set ~ type, value.var = "chance", fun.aggregate = function(v) paste(round(range(v), 2), collapse = "-")))
