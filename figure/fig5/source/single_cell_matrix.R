# Log-normalized expression of GSE181919 (natural log of 1 + counts per 10,000), for the marker scores of Panels C, D and E. Writes out/shared/gse181919_lognorm.rds, which analysis/ reads too.
# Code of analysis/tcga-hnsc/reports/261225_TCGA-HNSC_biology.Rmd. An optional argument gives another output file.
suppressPackageStartupMessages({
  library(data.table)
  library(Matrix)
})
f <- glue::glue
args <- commandArgs(trailingOnly = T)
sc_path <- if (length(args) > 0) args[[1]] else "out/shared/gse181919_lognorm.rds"
if (file.exists(sc_path)) stop("File exists: ", sc_path)
dir.create(dirname(sc_path), showWarnings = F, recursive = T)
count_path <- "data/gse181919/GSE181919_UMI_counts.txt.gz"
cells <- scan(pipe(f("zcat {count_path} | head -1")), what = "", quiet = T)
count_dt <- fread(cmd = f("zcat {count_path}"), skip = 1, header = F)
count_mtx <- Matrix(as.matrix(count_dt[, -1]), sparse = T)
dimnames(count_mtx) <- list(count_dt[[1]], gsub("-", ".", tail(cells, ncol(count_mtx)), fixed = T))
count_mtx@x <- log1p(count_mtx@x / rep(colSums(count_mtx), diff(count_mtx@p)) * 1e4)
saveRDS(count_mtx, sc_path)
