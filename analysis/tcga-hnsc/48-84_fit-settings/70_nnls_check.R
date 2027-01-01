# Robustness check of Figure 5F: weighted NNLS instead of weighted least squares with negative values cut to 0. No corner is refitted.
# Run from the repository root. Data preparation and statistics are the original lines of figure/fig5/source/tables_tumor_normal.R at the commit below;
# lines that write figure tables are left out. Writes only to out/tcga-hnsc/plots/fig5F_nnls/.
COMMIT <- "38546ea0f22f07c3f7c3240b9f335192b97f05d1"
src <- system(paste0("git show ", COMMIT, ":figure/fig5/source/tables_tumor_normal.R"), intern = T)
# The script of that commit has the folder names used before 2027-01-01.
for (x in list(c("out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps", "out/tcga-hnsc/fits/tumor-normal_q99_empirical"), c("out/261226_TCGA-HNSC_normal-and-QC", "out/tcga-hnsc/fits/normal-and-QC"),
  c("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R", "analysis/tcga-hnsc/shared/hnsc_functions.R"), c("out/20261228_fig5_tumor-normal", "out/figures/fig5/tables"), c("~/data", "data"))) src <- gsub(x[[1]], x[[2]], src, fixed = T)
run <- \(i) eval(parse(text = src[i]), globalenv())
run(5:19); run(21:50); run(107:131)
TO <- "out/tcga-hnsc/plots/fig5F_nnls"; dir.create(TO, showWarnings = F)

g <- rownames(rna); w <- 1 / sqrt(rowMeans(rna) + 1e-12)
A <- unit(profile[g, ]) * w; Y <- rna * w
raw <- unit(qr.coef(qr(A), Y)); rownames(raw) <- 1:K
sc <- sqrt(colSums(A^2)); As <- sweep(A, 2, sc, "/"); D <- crossprod(As)  # columns scaled for numerical stability
fit_nn <- apply(Y, 2, \(y) { s <- sqrt(sum(y^2)); quadprog::solve.QP(D, crossprod(As, y / s), diag(K), rep(0, K))$solution * s })
# optimality (KKT): x >= 0, gradient >= 0, and x * gradient = 0
grad <- sapply(colnames(Y), \(i) as.numeric(D %*% fit_nn[, i] - crossprod(As, Y[, i])) / sqrt(sum(Y[, i]^2)))
rel <- sweep(fit_nn, 2, sqrt(colSums(Y^2)), "/")
cat("KKT: min x", min(rel), " min gradient", min(grad), " max |x*gradient|", max(abs(rel * grad)), "\n")
stopifnot(min(rel) > -1e-8, min(grad) > -1e-8, max(abs(rel * grad)) < 1e-8)
nn <- unit(pmax(fit_nn / sc, 0)); dimnames(nn) <- dimnames(placed)
stopifnot(all.equal(placed, nonneg(raw)))

neg <- raw < 0
cat("genes", length(g), " tumors", ncol(raw), " with a negative estimate:", sum(colSums(neg) > 0), "\n")
cat("negative mass per tumor (sum to 1 scale): median", median(colSums(pmax(-raw, 0))), " max", max(colSums(pmax(-raw, 0))), "\n")
d <- data.table(corner = 1:K, negative = rowSums(neg), lowest = apply(raw, 1, min), zero_nnls = rowSums(nn < 1e-8), mean_cut = rowMeans(placed), mean_nnls = rowMeans(nn),
  max_diff = apply(abs(nn - placed), 1, max), rho = sapply(1:K, \(j) cor(nn[j, ], placed[j, ], method = "spearman")))
print(d, digits = 3); fwrite(d, file.path(TO, "proportions.csv"))

# Panel F, right
run(138:142)
proteins <- function(s) { cc <- cor(t(s[, shared]), level, method = "spearman", use = "pairwise.complete.obs"); data.table(corner = 1:K, rho = diag(cc), next_best = sapply(1:K, \(j) max(cc[-j, j]))) }
p <- merge(proteins(placed), proteins(nn), by = "corner", suffixes = c("_cut", "_nnls")); print(p, digits = 3); fwrite(p, file.path(TO, "proteins.csv"))
stopifnot(all.equal(p$rho_cut, fread("figure/fig5/data/F_proteins.csv")$rho))
# Panel F, left
run(149); run(172:192)
r <- merge(correlate(placed, cptac_readouts, "x")[, .(corner, readout, rho, fdr)], correlate(nn, cptac_readouts, "x")[, .(corner, readout, rho, fdr)], by = c("corner", "readout"), suffixes = c("_cut", "_nnls"))
old <- merge(r, fread("figure/fig5/data/BF_readouts.csv")[set != "TCGA"], by = c("corner", "readout")); stopifnot(nrow(old) == 60, all.equal(old$rho_cut, old$rho))
r[["in_F"]] <- r$readout %in% old$readout
r[, `:=`(print_cut = abs(rho_cut) >= 0.3 & fdr_cut < 0.05, print_nnls = abs(rho_nnls) >= 0.3 & fdr_nnls < 0.05)]
fwrite(r, file.path(TO, "readouts.csv"))
cat("max |change in rho|, shown:", r[in_F == T, max(abs(rho_cut - rho_nnls))], " all:", r[, max(abs(rho_cut - rho_nnls))], "\n")
print(r[in_F == T & (print_cut | print_nnls)], digits = 3); cat("printed status changed:\n"); print(r[print_cut != print_nnls], digits = 3)
# column selection with NNLS (TCGA side unchanged)
t <- fread(file.path(OUT, "readouts.csv"))[set == "TCGA", .(corner, readout, tcga = rho)]
m <- merge(r, t, by = c("corner", "readout")); cat("columns selected, cut:", m[abs(tcga) >= .3 & abs(rho_cut) >= .3 & sign(tcga) == sign(rho_cut), unique(readout)], "| NNLS:", m[abs(tcga) >= .3 & abs(rho_nnls) >= .3 & sign(tcga) == sign(rho_nnls), unique(readout)], "\n")
