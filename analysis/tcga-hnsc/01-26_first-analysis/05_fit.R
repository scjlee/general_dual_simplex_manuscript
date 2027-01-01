# Test 4: positivity fits on the 490-tumour set (06_tumour_set.R), 12 random invertible starts, k = 5..18.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)})
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds"))
jobs <- CJ(fit = names(T$gsvd), k = 5:18, start = 1:12, sorted = FALSE)
one <- function(j) { o <- FindSolution(T$gsvd[[jobs$fit[j]]]$p, solver = "positivity", k = jobs$k[j], init = "random_invertible", seed = jobs$start[j], max_iter = 15000L)
  list(job = jobs[j], loss = o@loss, stop = o@stop_reason, s = o@solution) }
r <- mclapply(seq_len(nrow(jobs)), one, mc.cores = 15, mc.preschedule = FALSE)
s <- rbindlist(lapply(r, function(z) data.table(z$job, loss = z$loss, stop = z$stop, minM = min(diag(z$s$M)))))
## agreement of H between each run and the best run (matched one-to-one greedily by correlation)
match_min <- function(A, B) { R <- cor(t(A), t(B)); v <- numeric(0); while (length(R)) { m <- which(R == max(R), arr.ind = TRUE)[1, ]; v <- c(v, R[m[1], m[2]]); R <- R[-m[1], -m[2], drop = FALSE] }; v }
best <- s[, .(i = .I[which.min(loss)]), by = .(fit, k)]
s[, worst_component_r := { b <- best$i[best$fit == fit[1] & best$k == k[1]]; sapply(.I, function(i) min(match_min(r[[i]]$s$H_tilde, r[[b]]$s$H_tilde))) }, by = .(fit, k)]
fwrite(s, file.path(res, "fit_runs.csv")); B <- lapply(best$i, function(i) r[[i]]$s); names(B) <- paste(best$fit, best$k); saveRDS(B, file.path(out, "best_fits.rds"))
print(dcast(s[, .(same = sum(worst_component_r > 0.99)), by = .(fit, k)], fit ~ k, value.var = "same"))
print(dcast(s[, .(m = round(100 * min(minM[loss == min(loss)]), 1)), by = .(fit, k)], fit ~ k, value.var = "m"))
