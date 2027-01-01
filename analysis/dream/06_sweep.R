# Two filters without annotation, crossed: drop genes with mean TPM below `low`; drop the `top` most abundant genes. Subspace score only.
# Second part: counts instead of TPM for the in-vitro data (same samples; Uniform must agree because it does not depend on gene length).
source("analysis/dream/fun.R"); I <- readRDS(file.path(out, "input_s.rds")); nc <- as.integer(commandArgs(TRUE)[1])
one <- function(Y, type, H, s) { q <- project(Y, type, nrow(H)); v <- subspace_r2(h_space(q, s), H); data.table(cell = rownames(H), adj = v[, "adj"], conv = isTRUE(q$conv), genes = nrow(Y)) }
J <- CJ(low = c(0, .01, .03, .1, .3, 1, 3, 10), top = c(0, 6, 50, 400), dataset = names(I$V), type = TY, sorted = FALSE)
A <- rbindlist(mclapply(seq_len(nrow(J)), function(i) { n <- J$dataset[i]; V <- I$V[[n]]; m <- rowMeans(V); k <- m > 0 & m >= J$low[i] & rank(-m) > J$top[i]; data.table(J[i], suppressWarnings(one(V[k, ], J$type[i], I$H[[n]], I$s[[n]]))) }, mc.cores = nc, mc.preschedule = FALSE))
A[, group := ifelse(grepl("^DS", dataset), "in vitro", "in silico")]; fwrite(A, file.path(res, "sweep.csv")); cat("not converged:", A[conv == FALSE, uniqueN(paste(low, top, dataset, type))], "\n")
print(dcast(A, group + type + top ~ low, value.var = "adj", fun.aggregate = function(x) round(median(x), 2)))
g <- I$anno$coding & !I$anno$MT; J <- CJ(unit = c("counts", "TPM"), set = c("all", "all-RNA", "all_mad", "coding0", "coding1", "paper", "markers"), dataset = paste0("DS", 1:4), type = TY, sorted = FALSE)
B <- rbindlist(mclapply(seq_len(nrow(J)), function(i) { n <- J$dataset[i]; V <- I$V[[n]]; if (J$unit[i] == "counts") { V <- I$counts[, colnames(V)]; V <- sweep(V, 2, colSums(V), "/") * 1e6 }; s <- colSums(V[g, ]); k <- I$sets[[n]][[J$set[i]]] & rowSums(V) > 0
  data.table(J[i], suppressWarnings(one(V[k, ], J$type[i], I$H[[n]], s / mean(s)))) }, mc.cores = nc, mc.preschedule = FALSE)); fwrite(B, file.path(res, "counts_vs_tpm.csv"))
print(dcast(B, set ~ unit + type, value.var = "adj", fun.aggregate = function(x) round(median(x), 2)))
for (n in paste0("DS", 1:4)) { C <- I$counts[, colnames(I$V[[n]])]; m <- sort(rowSums(C) / sum(C), decreasing = TRUE); cat(n, "top genes in counts (%):", paste(names(m)[1:6], round(100 * m[1:6], 1)), "\n") }
