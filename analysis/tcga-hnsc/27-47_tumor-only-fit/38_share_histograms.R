# Histograms of the technical and muscle shares over the 502 tumors of the main fit, and how concentrated every corner is; nothing is fitted.
# Run from the repository root: Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/38_share_histograms.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/plots/main-simplices"
CORNERS <- c("basal edge", "HPV", "keratinizing", "technical", "immune", "S100A7", "fibroblast", "NRF2", "late epidermal", "gland", "mucosal", "muscle")
BIN <- 0.02
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
theme_set(theme_classic(base_size = 12))

fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS))
share <- get_share(fit)
rownames(share) <- CORNERS

# concentration: part of the summed positive share held by the highest tumors; effective number = 1 / sum(part^2)
part <- pmax(share, 0) / rowSums(pmax(share, 0))
top_part <- \(x, n) sum(sort(x, decreasing = T)[1:n])
summary_dt <- data.table(
  corner = CORNERS, median = apply(share, 1, median), q95 = apply(share, 1, quantile, 0.95), max = apply(share, 1, max),
  below_zero = rowSums(share < 0), over_10pct = rowSums(share > 0.1), over_50pct = rowSums(share > 0.5),
  top_1 = apply(part, 1, top_part, 1), top_5 = apply(part, 1, top_part, 5), top_25 = apply(part, 1, top_part, 25),
  effective_tumors = 1 / rowSums(part^2)
)
fwrite(summary_dt, file.path(REPORT_DIR, "main_share_concentration.csv"))

draw <- function(name, color) {
  x <- share[name, ]
  s <- summary_dt[corner == name]
  ggplot(data.table(x), aes(x)) +
    geom_histogram(binwidth = BIN, boundary = 0, fill = color, color = "white", linewidth = 0.2) +
    geom_rug(data = data.table(x = sort(x, decreasing = T)[1:10]), color = color, linewidth = 0.6, length = unit(0.04, "npc")) +
    geom_vline(xintercept = s$median, linetype = "dashed", color = "gray30") +
    scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
    coord_cartesian(xlim = range(share[c("technical", "muscle"), ]) + c(-BIN, BIN)) +
    labs(
      title = f("{name} share"),
      subtitle = f("median {round(s$median, 3)} (dashed); 5 highest tumors hold {round(100 * s$top_5)}% of the total"),
      x = "share of the tumor", y = "tumors"
    )
}
p <- draw("technical", "#333333") / draw("muscle", "#8B0000") + plot_annotation(caption = "502 tumors, bins of 0.02; ticks: the 10 highest tumors")
ggsave(f("{OUT_DIR}/share_histograms.png"), p, width = 7.5, height = 7, dpi = 200)

options(width = 200)
print(summary_dt[, lapply(.SD, \(x) if (is.double(x)) round(x, 3) else x)])
patients <- fread("data/tcga_hnsc/patient.tsv", na.strings = "NA")
site <- grep("site|subdiv", names(patients), ignore.case = T, value = T)
cat("site columns:", site, "\n")
for (n in c("muscle", "technical")) {
  o <- order(-share[n, ])[1:8]
  print(cbind(data.table(corner = n, tumor = colnames(share)[o], share = round(share[n, o], 2)), patients[match(substr(colnames(share)[o], 1, 12), patient), ..site]))
}
