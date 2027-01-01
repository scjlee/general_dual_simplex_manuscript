# Tumour-only set. Rule (same for all scalings): drop a tumour if it holds > 25% of any of the axes 2..15 under any of
# the three scalings on the expressed genes or the curated genes; repeat until none is left.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)})
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
d <- readRDS(file.path(out, "input.rds")); keep <- d$meta$barcode[d$meta$type == "tumour"]
grid <- CJ(set = c("curated", "expressed"), scaling = c("uniform", "expression", "Landa"), sorted = FALSE)
genes <- function(set, s) { g <- d[[set]]; g[rowMeans(d$tpm[g, s] >= 1) >= 0.10] }
fit <- function(i, s) { Y <- d$tpm[genes(grid$set[i], s), s]; sc <- ScaleDSO(Y, type = grid$scaling[i], max_iterations = 5000L, tolerance = 1e-8); list(s = sc, p = FindProjection(sc$scale(Y), k = 30, method = "irlba")) }
log <- NULL
for (round in 1:20) {
  f <- mclapply(1:6, fit, s = keep, mc.cores = 6)
  fl <- rbindlist(lapply(1:6, function(i) { L <- sweep(f[[i]]$p$Psi[2:15, ]^2, 2, f[[i]]$p$c, "*"); w <- which(L > 0.25, arr.ind = TRUE); if (nrow(w)) data.table(round, grid[i], barcode = colnames(L)[w[, 2]], axis = w[, 1] + 1, share = L[w], top_genes = sapply(w[, 1] + 1, function(a) { z <- f[[i]]$p$Phi[a, ] * sqrt(f[[i]]$p$r) * sign(f[[i]]$p$Psi[a, colnames(L)[w[w[, 1] + 1 == a, 2][1]]]); paste(names(sort(-z))[1:6], collapse = " ") })) }))
  if (!nrow(fl)) break
  log <- rbind(log, fl); keep <- setdiff(keep, fl$barcode); cat("round", round, "removed", uniqueN(fl$barcode), "left", length(keep), "\n")
}
names(f) <- paste(grid$set, grid$scaling); fwrite(log, file.path(res, "dropped_tumours.csv"))
saveRDS(list(samples = keep, genes = list(curated = genes("curated", keep), expressed = genes("expressed", keep)), gsvd = f), file.path(out, "tumour.rds"))
print(log[, .(set, scaling, barcode = substr(barcode, 1, 12), axis, share = round(share, 2), top_genes)])
print(log[, .(removed_by = uniqueN(barcode)), by = .(set, scaling)]); cat("kept", length(keep), "\n"); print(sapply(f, function(z) length(z$s$a)))
