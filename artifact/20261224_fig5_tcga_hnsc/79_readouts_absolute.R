# Strongest corner per clinical or technical variable by absolute association (either direction), Uniform and Expression marginals, k = 9 and 12, 502 primary tumors.
# Replaces the best positive association of 74_uniform_figures.R. AUC: max(AUC, 1 - AUC); rho: |rho|. Paired bootstrap of Uniform minus Expression (1,000 draws, strongest corner chosen again, fits held fixed).
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/79_readouts_absolute.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
})
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
N <- 1000
BASE <- "out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps"
OUT_DIR <- "out/20261228_tcga-hnsc_tumor-normal_q99_small-steps_uniform"
TD <- path.expand("~/data/tcga_hnsc")
share_of <- function(dir, k) {
  s <- get_share(best_fit(lapply(file.path(dir, "fits", paste0(k, "_", 1:8, ".rds")), readRDS)))
  s <- pmax(s, 0)
  s <- sweep(s, 2, colSums(s), "/")
  s[, substr(colnames(s), 14, 15) == "01"]
}
shares <- list("U 9" = share_of(paste0(BASE, "_uniform"), 9), "E 9" = share_of(BASE, 9), "U 12" = share_of(paste0(BASE, "_uniform"), 12), "E 12" = share_of(BASE, 12))
tumors <- colnames(shares[[1]])
stopifnot(length(tumors) == 502, all(sapply(shares, \(s) identical(colnames(s), tumors))))

# Variables as in script 74
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
qc <- fread("out/261226_TCGA-HNSC_normal-and-QC/qc.csv")[match(tumors, sample)]
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA)
plate <- ifelse(qc$plate %in% names(which(table(qc$plate) >= 8)), qc$plate, NA)
tests <- list("HPV" = pt$SUBTYPE == "HNSC_HPV+", "NRF2" = mutated(c("NFE2L2", "KEAP1", "CUL3")), "NSD1" = mutated("NSD1"), "hypometh" = sub_dt[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
  "TCR" = tcr[match(s16, SampleBarcode), totTCR_reads], "leukocytes" = leu[match(s16, s), v], "purity" = pur[match(s15, array), purity], "grade_low" = -c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "RIN_low" = -qc$RIN, "plate" = plate)

value <- function(y, s) {
  if (is.logical(y)) { r <- apply(s, 1, rank); a <- (colMeans(r[y, , drop = F]) - (sum(y) + 1) / 2) / sum(!y); return(ifelse(a < 0.5, -(1 - a), a)) }  # negative sign: lower in positive tumors
  if (is.character(y)) return(apply(s, 1, \(v) summary(lm(rank(v) ~ y))$adj.r.squared))
  as.numeric(cor(t(s), y, method = "spearman"))
}
strongest <- \(v) v[which.max(abs(v))]
names12 <- fread("out/20261228_tcga-hnsc_tumor-normal_q99_small-steps/00_corner_names.csv")
set.seed(1)
result <- lapply(names(tests), \(v) lapply(c(9, 12), function(k_now) {
  use <- which(!is.na(tests[[v]]))
  y <- unname(tests[[v]][use])
  u <- shares[[paste("U", k_now)]][, use]
  e <- shares[[paste("E", k_now)]][, use]
  a <- value(y, u)
  b <- value(y, e)
  d <- if (v == "plate") c(NA, NA) else quantile(replicate(N, { i <- sample(length(y), replace = T); max(abs(value(y[i], u[, i]))) - max(abs(value(y[i], e[, i]))) }), c(0.025, 0.975))
  data.table(variable = v, k = k_now, n = length(y), uniform = strongest(a), uniform_corner = which.max(abs(a)), expression = strongest(b), expression_corner = names12[k == k_now][order(corner), label][which.max(abs(b))], low = d[[1]], high = d[[2]])
})) %>%
  unlist(recursive = F) %>%
  rbindlist()
fwrite(result, file.path(OUT_DIR, "readouts_absolute.csv"))
options(width = 200)
print(result, digits = 2, nrows = 50)
