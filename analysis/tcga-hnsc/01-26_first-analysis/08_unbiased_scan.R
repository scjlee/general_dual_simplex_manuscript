# Unbiased scan on 490 tumours: which readouts does each scaling's subspace predict (10-fold CV R2, 3 repeats)?
# Protein (RPPA) and chromosome arms are outside the RNA data; gene programmes are not (they ask what the map keeps).
suppressMessages({library(data.table); library(parallel); library(GeneralDualSimplex); library(survival)})
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"; TC <- path.expand("data/tcga_hnsc")
T <- readRDS(file.path(out, "tumour.rds")); d <- readRDS(file.path(out, "input.rds")); s <- T$samples; meta <- d$meta[match(s, barcode)]
rp <- fread(file.path(TC, "rppa.txt")); rp <- rp[match(substr(s, 1, 15), substr(SampleID, 1, 15))]; P <- as.matrix(rp[, -(1:2)]); P <- P[, colSums(!is.na(P)) >= 150]
l <- strsplit(gsub("\r", "\n", readChar(file.path(TC, "arms.txt"), 5e6)), "\n")[[1]]; am <- fread(text = l, sep = "\t", fill = TRUE); A <- as.matrix(am[match(substr(s, 1, 15), Sample), -(1:3)]); storage.mode(A) <- "double"
gmt <- function(f) { x <- strsplit(readLines(path.expand(file.path("data/msigdb", f))), "\t"); setNames(lapply(x, function(z) z[-(1:2)]), sapply(x, `[`, 1)) }
sc <- readRDS(file.path(out, "sc.rds")); cpm <- log2(sweep(sc$type, 2, colSums(sc$type), "/") * 1e6 + 10)
sets <- c(gmt("h.all.v2023.2.Hs.symbols.gmt"), setNames(lapply(seq_len(ncol(cpm)), function(j) { lf <- cpm[, j] - apply(cpm[, -j], 1, max); names(sort(-lf))[1:50] }), paste0("SC_", colnames(cpm))))
saveRDS(sets, file.path(out, "programme_sets.rds"))
L <- log2(d$tpm[T$genes$expressed, s] + 1); LZ <- t(scale(t(L)))
G <- sapply(sets, function(g) { g <- intersect(g, rownames(LZ)); colMeans(LZ[g, , drop = FALSE]) })
Y <- cbind(setNames(as.data.frame(P), paste0("protein:", colnames(P))), setNames(as.data.frame(A), paste0("arm:", colnames(A))), setNames(as.data.frame(G), paste0("programme:", colnames(G))))
cvr <- function(X, y) { ok <- !is.na(y); X <- X[ok, , drop = FALSE]; y <- y[ok]; if (length(y) < 100 || sd(y) == 0) return(NA_real_)
  mean(sapply(1:3, function(r) { set.seed(r); f <- sample(rep_len(1:10, length(y))); p <- numeric(length(y)); for (i in 1:10) { te <- f == i; p[te] <- cbind(1, X[te, ]) %*% lm.fit(cbind(1, X[!te, ]), y[!te])$coefficients }; 1 - sum((y - p)^2) / sum((y - mean(y))^2) })) }
coxc <- function(X, t, e) { ok <- !is.na(t) & !is.na(e) & t > 0; X <- X[ok, ]; t <- t[ok]; e <- e[ok]; mean(sapply(1:10, function(r) { set.seed(r); f <- ave(seq_along(t), e, FUN = function(i) sample(rep_len(1:10, length(i)))); lp <- numeric(length(t)); for (i in 1:10) { te <- f == i; m <- coxph(Surv(t[!te], e[!te]) ~ ., data = as.data.frame(X[!te, ])); lp[te] <- predict(m, as.data.frame(X[te, ]), type = "lp") }; concordance(Surv(t, e) ~ lp, reverse = TRUE)$concordance })) }
jobs <- CJ(fit = names(T$gsvd), k = c(9, 15, 20), sorted = FALSE)
r <- rbindlist(mclapply(seq_len(nrow(jobs)), function(j) { X <- t(T$gsvd[[jobs$fit[j]]]$p$Psi[2:jobs$k[j], ]); colnames(X) <- paste0("a", seq_len(ncol(X)))
  rbind(data.table(jobs[j], readout = names(Y), score = sapply(Y, function(y) cvr(X, y))),
        data.table(jobs[j], readout = c("cox:OS", "cox:DSS", "cox:PFS"), score = c(coxc(X, meta$OS_MONTHS, substr(meta$OS_STATUS, 1, 1) == "1"), coxc(X, meta$DSS_MONTHS, substr(meta$DSS_STATUS, 1, 1) == "1"), coxc(X, meta$PFS_MONTHS, substr(meta$PFS_STATUS, 1, 1) == "1")))) }, mc.cores = 9))
r[, kind := sub(":.*", "", readout)]; fwrite(r, file.path(res, "unbiased_scan.csv"))
w <- dcast(r, kind + readout + k ~ fit, value.var = "score")
for (S in c("curated", "expressed")) { w[, d := get(paste(S, "expression")) - get(paste(S, "uniform"))]
  cat("\n#####", S, "genes: Expression minus Uniform\n"); print(w[kind != "cox", .(n = .N, median_E = median(get(paste(S, "expression")), na.rm = TRUE), median_U = median(get(paste(S, "uniform")), na.rm = TRUE), E_better = sum(d > 0.02, na.rm = TRUE), U_better = sum(d < -0.02, na.rm = TRUE)), by = .(kind, k)])
  for (K in c(15)) { x <- w[k == K & kind != "cox"][order(-d)]; print(x[1:28, .(readout, E = round(get(paste(S, "expression")), 2), U = round(get(paste(S, "uniform")), 2), d = round(d, 2))]); print(tail(x[!is.na(d)], 28)[, .(readout, E = round(get(paste(S, "expression")), 2), U = round(get(paste(S, "uniform")), 2), d = round(d, 2))]) } }
print(w[kind == "cox"], digits = 3)
