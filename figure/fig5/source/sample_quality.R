# RNA quality of the 546 TCGA samples of Figure 5: plate, RNA integrity number (RIN) and read depth. Nothing is fitted.
# Code of analysis/tcga-hnsc/27-47_tumor-only-fit/27_sample_qc.R, reduced to the three measurements that the figure uses. Writes out/figures/fig5/sample_quality.csv.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
})
f <- glue::glue
source("figure/fig5/source/hnsc_functions.R")
samples <- colnames(readRDS("data/kleverov2026/large/x/HNSC.Rda"))
type <- substr(samples, 14, 15)
samples <- c(samples[type == "01"], samples[type == "11"])
stopifnot(length(samples) == 546)

analyte <- fread("data/kleverov2026/paper_repo/data/HNSC/biomedical/nationwidechildrens.org_biospecimen_analyte_hnsc.txt", na.strings = c("", "[Not Available]", "[Not Applicable]", "[Unknown]", "[Not Evaluated]"))[-1]
counts <- read_matrix("data/tcga_hnsc/TCGA-HNSC.star_counts.tsv.gz")
counts <- 2^counts[, match(substr(samples, 1, 16), colnames(counts))] - 1
quality <- data.table(
  sample = samples,
  type = ifelse(substr(samples, 14, 15) == "11", "normal", "tumour"),
  plate = substr(samples, 22, 25),
  RIN = as.numeric(analyte[match(substr(samples, 1, 20), bcr_analyte_barcode), rinvalue]),
  reads = colSums(counts)
)
dir.create("out/figures/fig5", showWarnings = F, recursive = T)
fwrite(quality[order(sample)], "out/figures/fig5/sample_quality.csv")
