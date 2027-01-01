# follow-up on stored fits: what is the new corner, is it in the baseline, is it specific to normals, how stable over starts
suppressPackageStartupMessages({library(data.table); library(magrittr)}); f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R"); O <- "out/tcga-hnsc/fits/normal-and-QC/fits/"
q <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")
co <- fread("out/tcga-hnsc/tables/normal_qc_corners.csv")
base <- lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS); b13 <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/13_0_1_{1:8}.rds"), readRDS)); bb <- best_fit(base)
ids <- c("normals-k-12", "normals-k-13", "normals-k-14", "normals-no-outliers-k-12", "normals-no-outliers-k-13")
F <- lapply(setNames(nm = ids), \(i) lapply(f("{O}{i}_{1:8}.rds"), readRDS)); B <- lapply(F, best_fit)
site <- fread("out/tcga-hnsc/tables/sample_meta.csv")[, .(barcode, site)]
for (i in ids) { g <- intersect(rownames(bb$profile), rownames(B[[i]]$profile)); s <- cor(t(centred_log(B[[i]]$profile[g, ])), t(centred_log(bb$profile[g, ]))); new <- which(apply(s, 1, max) < .6 | apply(s, 1, which.max) %in% c(10, 11))
  sh <- get_share(B[[i]]); isN <- colnames(sh) %in% q[type == "normal", sample]
  g13 <- intersect(rownames(b13$profile), rownames(B[[i]]$profile)); s13 <- cor(t(centred_log(B[[i]]$profile[g13, ])), t(centred_log(b13$profile[g13, ])))
  for (j in new) { m <- names(sort(get_fold_change(B[[i]]$profile)[, j], decreasing = T))[1:20]
    st <- sapply(F[[i]], \(y) max(cor(t(centred_log(B[[i]]$profile))[, j], t(centred_log(y$profile))))); x <- sh[j, ]
    top <- order(-x)[1:10]; cat("\n##", i, "corner", j, "best r base", round(max(s[j, ]), 2), "k13 base", round(max(s13[j, ]), 2), "| starts r>=.8:", sum(st >= .8), "| normals mean", round(mean(x[isN]), 2), "tumours", round(mean(x[!isN]), 3), "normals >10%:", sum(x[isN] > .1), "tumours >10%:", sum(x[!isN] > .1), "| normal in top 10:", sum(isN[top]), "\n", m, "\n")
    print(data.table(site = site[match(colnames(sh)[isN], barcode), site], x = x[isN])[, .(n = .N, mean = round(mean(x), 2)), by = site]) } }
# dominant corner of normals in the k = 14 fit, and starts by loss
for (i in ids) { l <- sapply(F[[i]], `[[`, "loss"); cat(i, "loss", signif(sort(l), 5), "\n") }
l <- sapply(base, `[[`, "loss"); cat("base", signif(sort(l), 5), "\n")
# placement only: how well do the baseline corners describe the normals? relative error of fitted against observed, by placing on 12 baseline profiles
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
g <- rownames(bb$profile); s <- q$sample; m <- expr[g, s]; m <- sweep(m, 2, colSums(m), "/"); w <- 1 / sqrt(rowMeans(m[, q$type == "tumour"]) + 1e-9)
P <- sweep(bb$profile, 2, colSums(bb$profile), "/"); h <- qr.coef(qr(P * w), m * w); e <- colSums(((m - P %*% h) * w)^2) / colSums(((m - rowMeans(m[, q$type == "tumour"])) * w)^2)
print(data.table(type = q$type, unexplained = e)[, as.list(round(quantile(unexplained), 2)), by = type])
