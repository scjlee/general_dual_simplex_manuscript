# Coordinate-descent fits of all input sets with the setting chosen in the pilot. usage: Rscript 24_cd_fit.R <setting>
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)}); out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"; source("analysis/tcga-hnsc/shared/cd_fit_fun.R"); set <- commandArgs(TRUE)[1]
Q <- readRDS(file.path(out, "filter_sets.rds")); P <- Q$P; tp <- as.matrix(readRDS("data/kleverov2026/large/x/HNSC.Rda")); tp <- tp[!duplicated(rownames(tp)), ]
for (s in c("548", "502")) for (ty in c("uniform", "expression")) { Y <- tp[Q$G$coding, Q$S[[s]]]; Y <- Y[rowSums(Y > 0) >= 5, ]; sc <- ScaleDSO(Y, type = ty, max_iterations = 5000L, tolerance = 1e-8); P[[paste("coding", s, ty)]] <- list(a = setNames(sc$a, rownames(Y)), mean = rowMeans(Y), p = FindProjection(sc$scale(Y), k = 18, method = "irlba")) }
rm(tp); J <- rbind(CJ(set = names(P), k = c(9, 12), seed = 1:8, sorted = FALSE), CJ(set = grep("coding (548|502)", names(P), value = TRUE), k = 18, seed = 1:6, sorted = FALSE))
r <- mclapply(seq_len(nrow(J)), function(i) { z <- cd(P[[J$set[i]]]$p, J$k[i], J$seed[i], set); z$W <- z$W / P[[J$set[i]]]$a; z }, mc.cores = 15, mc.preschedule = FALSE)
J <- cbind(J, rbindlist(lapply(r, `[[`, "stat"))); J[, i := .I]
J[, worst_r := { b <- i[which.min(loss01)]; sapply(i, function(q) { l <- r[[b]]$m > 1e-3; min(match_r(r[[b]]$H[l, , drop = FALSE], r[[q]]$H)) }) }, by = .(set, k)]
J[, mean_r := { b <- i[which.min(loss01)]; sapply(i, function(q) { l <- r[[b]]$m > 1e-3; mean(match_r(r[[b]]$H[l, , drop = FALSE], r[[q]]$H)) }) }, by = .(set, k)]; fwrite(J[, -"i"], file.path(res, "cd_runs.csv"))
b <- J[, .(i = i[which.min(loss01)]), by = .(set, k)]; B <- r[b$i]; names(B) <- b[, paste(set, k)]; saveRDS(list(B = B, mean = lapply(P, `[[`, "mean")), file.path(out, "cd_best.rds"))
print(J[, .(valid = sum(valid), dead_best = dead[which.min(loss01)], dead = paste(sort(dead), collapse = ""), link = round(median(link), 3), negW = round(median(negW), 3), negH = round(median(negH), 3), mean_r = round(median(mean_r), 2), same = sum(worst_r > .95), stop = paste(unique(stop), collapse = "/")), by = .(set, k)], nrows = 100)
