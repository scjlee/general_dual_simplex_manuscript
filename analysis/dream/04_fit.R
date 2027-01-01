# Positivity fits on every gene set and scaling, 8 random starts; best start by loss.
source("analysis/dream/fun.R"); I <- readRDS(file.path(out, "input.rds")); R <- readRDS(file.path(out, "proj.rds"))
J <- CJ(set = c("paper", "all", "all-RNA", "all_mad", "coding0", "coding1", "coding0.1", "coding10", "markers", "mad"), dataset = names(I$V), type = TY, start = 1:8, sorted = FALSE)
r <- mclapply(seq_len(nrow(J)), function(i) { f <- fit(R[[J[i, paste(dataset, set, type)]]], J$start[i]); f$W <- NULL; f }, mc.cores = as.integer(commandArgs(TRUE)[1]), mc.preschedule = FALSE)
J[, `:=`(loss = sapply(r, `[[`, "loss"), stop = sapply(r, `[[`, "stop"))]; J[, i := .I]
J[, best := i == i[which.min(loss)], by = .(set, dataset, type)]
J[, min_r := { b <- r[[i[best]]]$H; sapply(i, function(q) { S <- cor(t(b), t(r[[q]]$H)); S[is.na(S)] <- 0; min(S[cbind(best_perm(S), seq_len(ncol(S)))]) }) }, by = .(set, dataset, type)]
fwrite(J[, -"i"], file.path(res, "fit_runs.csv")); B <- r[J[best == TRUE, i]]; names(B) <- J[best == TRUE, paste(dataset, set, type)]; saveRDS(B, file.path(out, "best_fits.rds"))
# scores: 16_rescore.R
