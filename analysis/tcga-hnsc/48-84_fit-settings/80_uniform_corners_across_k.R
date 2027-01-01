# Uniform marginals, current recipe: which corner at each k matches each corner at k = 12?
# Spearman correlation of the proportions over the 502 primary tumors, best start per k.
library(data.table)
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
FITS <- "out/tcga-hnsc/fits/tumor-normal_q99_uniform/fits/%d_%d.rds"
OUT <- "out/tcga-hnsc/plots/tumor-normal_q99_uniform/corners_across_k.csv"
KS <- c(5, 7, 9, 11, 12, 13)
NAMES_12 <- c("C1", "Technical", "NRF2", "Fibroblast", "Immune", "C2", "NR5A1", "HPV", "C6", "Muscle", "CCL28", "C5")

tumor_share <- function(k) {
  share <- pmax(get_share(best_fit(lapply(sprintf(FITS, k, 1:8), readRDS))), 0)
  share <- sweep(share, 2, colSums(share), "/")
  share <- share[, substr(colnames(share), 14, 15) == "01"]
  stopifnot(ncol(share) == 502, nrow(share) == k)
  share
}
share <- lapply(KS, tumor_share)
names(share) <- KS
result <- rbindlist(lapply(setdiff(KS, 12), function(k) {
  r <- cor(t(share[["12"]]), t(share[[as.character(k)]]), method = "spearman")
  data.table(k = k, corner_k = rep(seq_len(k), each = 12), corner_12 = rep(1:12, k),
             name_12 = rep(NAMES_12, k), spearman = as.vector(r))
}))
fwrite(result, OUT)
print(dcast(result[, .SD[which.max(spearman)], by = .(k, corner_12, name_12)], corner_12 + name_12 ~ k,
            value.var = c("corner_k", "spearman")), digits = 2)
