# Test 3 on the 490-tumour set (06_tumour_set.R): do the k-1 sample coordinates predict measurements made outside the gene-expression matrix?
# 10-fold cross-validation, 5 repeats, primary tumours; the projection itself never sees the validators.
suppressMessages({library(data.table); library(parallel); library(GeneralDualSimplex)})
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds")); fits <- lapply(T$gsvd, identity); meta <- readRDS(file.path(out, "input.rds"))$meta; meta <- meta[match(T$samples, meta$barcode)]
tum <- meta$type == "tumour"
y <- with(meta, list(purity = purity, leukocyte = leukocyte, tcr = log1p(tcr_reads),
  HPV = SUBTYPE == "HNSC_HPV+", cn11q13 = cn_CCND1 == 2, cn3q = cn_SOX2 == 2, EGFR_amp = cn_EGFR == 2, CDKN2A_del = cn_CDKN2A == -2,
  NRF2 = mut_NRF2, CASP8 = mut_CASP8, HRAS = mut_HRAS, NSD1 = mut_NSD1, TP53 = mut_TP53, NOTCH1 = mut_NOTCH1, FAT1 = mut_FAT1,
  high_grade = ifelse(GRADE %in% c("G1", "G2", "G3", "G4"), GRADE %in% c("G3", "G4"), NA), larynx = site == "larynx", node_pos = ifelse(PATH_N_STAGE %in% c(NA, "NX"), NA, PATH_N_STAGE != "N0")))
auc <- function(p, z) { r <- rank(p); n1 <- sum(z); (sum(r[z]) - n1 * (n1 + 1) / 2) / (n1 * sum(!z)) }
cv <- function(X, v) {
  ok <- tum & !is.na(v); X <- X[ok, , drop = FALSE]; v <- v[ok]; bin <- is.logical(v)
  mean(sapply(1:5, function(s) { set.seed(s); f <- if (bin) ave(seq_along(v), v, FUN = function(i) sample(rep_len(1:10, length(i)))) else sample(rep_len(1:10, length(v))); p <- numeric(length(v))
    for (i in 1:10) { te <- f == i; b <- if (bin) suppressWarnings(glm.fit(cbind(1, X[!te, ]), v[!te], family = binomial())$coefficients) else lm.fit(cbind(1, X[!te, ]), v[!te])$coefficients
      b[is.na(b)] <- 0; p[te] <- cbind(1, X[te, , drop = FALSE]) %*% b }
    if (bin) auc(p, v) else 1 - sum((v - p)^2) / sum((v - mean(v))^2) }))
}
jobs <- CJ(fit = names(fits), k = c(3, 5, 7, 9, 12, 15, 20, 30), v = names(y), sorted = FALSE)
jobs$score <- unlist(mclapply(seq_len(nrow(jobs)), function(j) { X <- t(fits[[jobs$fit[j]]]$p$Psi[2:jobs$k[j], , drop = FALSE]); cv(X, y[[jobs$v[j]]]) }, mc.cores = 14))
jobs[, c("set", "scaling") := tstrsplit(fit, " ")]; jobs[, metric := ifelse(v %in% c("purity", "leukocyte", "tcr"), "R2", "AUC")]
fwrite(jobs, file.path(res, "validator_cv_tumour.csv"))
for (K in c(5, 9, 15, 20)) { cat("\nk =", K, "\n"); print(dcast(jobs[k == K], v + metric ~ set + scaling, value.var = "score"), digits = 2) }
