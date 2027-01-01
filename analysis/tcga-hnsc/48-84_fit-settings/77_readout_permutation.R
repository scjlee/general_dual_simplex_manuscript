# Permutation p-values for the best corner per clinical or technical variable (table of 74_uniform_figures.R): Uniform and Expression marginals, k = 9 and 12, 502 primary tumors.
# The variable is shuffled over the tumors with a known value; the best corner is chosen again in every shuffle, so the choice among corners is corrected for. Fits held fixed.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/77_readout_permutation.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
})
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
N <- 10000
BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
OUT_DIR <- "out/tcga-hnsc/plots/tumor-normal_q99_uniform"
TD <- path.expand("data/tcga_hnsc")
share_of <- function(dir, k) {
  s <- get_share(best_fit(lapply(file.path(dir, "fits", paste0(k, "_", 1:8, ".rds")), readRDS)))
  s <- pmax(s, 0)
  s <- sweep(s, 2, colSums(s), "/")
  s[, substr(colnames(s), 14, 15) == "01"]
}
shares <- list("U 9" = share_of(paste0(BASE, "_uniform"), 9), "E 9" = share_of(paste0(BASE, "_empirical"), 9), "U 12" = share_of(paste0(BASE, "_uniform"), 12), "E 12" = share_of(paste0(BASE, "_empirical"), 12))
tumors <- colnames(shares[[1]])
stopifnot(length(tumors) == 502, all(sapply(shares, \(s) identical(colnames(s), tumors))))

# Variables as in script 74
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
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

# Function of a (possibly shuffled) variable that returns one value per corner; `ranks`: corners in columns
value <- function(y, ranks) {
  n <- length(y)
  if (is.logical(y)) return((colMeans(ranks[y, , drop = F]) - (sum(y) + 1) / 2) / sum(!y))
  if (is.character(y)) {
    size <- as.numeric(table(y))
    between <- colSums(rowsum(ranks, y)^2 / size) - n * colMeans(ranks)^2
    r2 <- between / colSums(sweep(ranks, 2, colMeans(ranks))^2)
    return(1 - (1 - r2) * (n - 1) / (n - length(size)))
  }
  as.numeric(cor(y, ranks))
}
set.seed(1)
result <- lapply(names(tests), function(v) {
  use <- which(!is.na(tests[[v]]))
  y <- unname(tests[[v]][use])
  if (is.numeric(y)) y <- rank(y)
  ranks <- lapply(shares, \(s) apply(s[, use], 1, rank))
  observed <- sapply(ranks, \(r) max(value(y, r)))
  null <- replicate(N, { z <- sample(y); sapply(ranks, \(r) max(value(z, r))) })  # same shuffle for the four fits
  data.table(variable = v, n = length(y), positive = if (is.logical(y)) sum(y) else NA_integer_, fit = names(shares), observed, null_median = apply(null, 1, median), null_95 = apply(null, 1, quantile, 0.95), null_max = apply(null, 1, max), p = (1 + rowSums(null >= observed)) / (1 + N))
}) %>%
  rbindlist()
result[, fdr := p.adjust(p, "BH")]
fwrite(result, file.path(OUT_DIR, "readout_permutation.csv"))
options(width = 200)
print(result, digits = 3, nrows = 50)
