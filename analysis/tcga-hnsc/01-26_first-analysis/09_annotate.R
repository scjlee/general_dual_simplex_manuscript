# Names components by one fixed rule for every scaling, and tests them against outside measurements.
# usage: Rscript 09_annotate.R <k> [fit names...]
suppressMessages({library(data.table); library(GeneralDualSimplex)}); a <- commandArgs(TRUE); K <- a[1]
out <- "out/tcga-hnsc/fits/first-analysis"; res <- "out/tcga-hnsc/tables"
T <- readRDS(file.path(out, "tumour.rds")); d <- readRDS(file.path(out, "input.rds")); s <- T$samples; meta <- d$meta[match(s, barcode)]; B <- readRDS(file.path(out, "best_fits.rds"))
sc <- readRDS(file.path(out, "sc.rds")); cpm <- log2(sweep(sc$type, 2, colSums(sc$type), "/") * 1e6 + 10); cz <- t(scale(t(cpm)))
gmt <- function(f) { x <- strsplit(readLines(path.expand(file.path("data/msigdb", f))), "\t"); setNames(lapply(x, function(z) z[-(1:2)]), sapply(x, `[`, 1)) }
GS <- c(gmt("h.all.v2023.2.Hs.symbols.gmt"), gmt("c5.go.bp.v2023.2.Hs.symbols.gmt"), gmt("c5.go.cc.v2023.2.Hs.symbols.gmt"), gmt("c2.cgp.v2023.2.Hs.symbols.gmt")); GS <- GS[lengths(GS) >= 15 & lengths(GS) <= 500]
val <- with(meta, list(purity = purity, leuk = leukocyte, tcr = tcr_reads, HPV = SUBTYPE == "HNSC_HPV+", grade = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[GRADE], larynx = site == "larynx", NRF2 = mut_NRF2, CASP8 = mut_CASP8, HRAS = mut_HRAS, NSD1 = mut_NSD1, TP53 = mut_TP53, NOTCH1 = mut_NOTCH1, cn11q13 = cn_CCND1, cn3q = cn_SOX2, EGFRcn = cn_EGFR))
for (f in if (length(a) > 1) a[-1] else c("expressed expression", "expressed uniform", "curated uniform", "curated expression")) {
  b <- B[[paste(f, K)]]; g <- rownames(b$W_tilde); W <- pmax(sweep(b$W_tilde, 1, T$gsvd[[f]]$s$a, "/"), 0); W <- sweep(W, 2, colSums(W), "/")   # original units
  p <- sweep(b$H_tilde * diag(b$M), 2, colSums(b$H_tilde * diag(b$M)), "/")                                                                      # share of each tumour's scaled profile
  spec <- W / rowSums(W); m <- rowMeans(d$tpm[g, s])
  I <- sapply(GS, function(q) g %in% q); n_in <- colSums(I)                      # gene-by-set membership
  cat("\n\n================ ", f, " k =", K, "\n")
  for (j in seq_len(ncol(W))) {
    score <- log2((W[, j] + 1e-7) / (apply(W[, -j], 1, max) + 1e-7)); mk <- names(sort(-score))[1:100]              # paper's rule: 100 genes with the highest fold change
    hit <- names(sort(-(spec[, j] * log1p(m))))[1:14]
    pv <- phyper(colSums(I[match(mk, g), ]) - 1, n_in, length(g) - n_in, 100, lower.tail = FALSE); o <- order(pv)[1:5]
    ct <- sort(colMeans(cz[intersect(mk, rownames(cz)), ]), decreasing = TRUE)
    r <- sapply(val, function(v) suppressWarnings(cor(p[j, ], as.numeric(v), use = "p", method = "s")))
    cat(sprintf("\n[%d] mass %.1f%%, max tumour share %.2f | median TPM of its 100 markers %.1f | cells: %s\n  specific: %s\n  abundant: %s\n  sets: %s\n  outside: %s\n", j, 100 * b$M[j, j], max(p[j, ]), median(m[mk]), paste(sprintf("%s %.1f", names(ct)[1:3], ct[1:3]), collapse = ", "),
      paste(mk[1:14], collapse = " "), paste(hit, collapse = " "), paste(sprintf("%s(%.0e)", substr(names(pv)[o], 1, 48), pv[o] * length(GS)), collapse = "; "), { q <- order(-abs(r))[1:6]; paste(sprintf("%s %+.2f", names(r)[q], r[q]), collapse = ", ") }))
  }
}
