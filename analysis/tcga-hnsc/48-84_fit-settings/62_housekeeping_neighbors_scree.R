# Normalized spectrum (singular value / total variance, as in 01_normalized_spectrum of 58_tumor_normal_figures.R) with and without the housekeeping-neighbor filter.
# Gene sets of the k = 12 fits; Expression sums. Nothing is fitted.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/62_housekeeping_neighbors_scree.R [quantile]
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")

Q <- c(as.numeric(commandArgs(trailingOnly = T)), 0.999)[[1]]  # quantile of the distance filter after the housekeeping-neighbor filter
Q_SUFFIX <- if (Q == 0.999) "" else paste0("_q", 100 * Q)
OUT_DIR <- paste0("out/tcga-hnsc/plots/housekeeping-neighbors_0.01", Q_SUFFIX)  # the plot with 0.0075 alone is in out/tcga-hnsc/plots/housekeeping-neighbors
K_MAX <- 30
INK <- "#202b3a"
SETS <- c("tumor" = "Tumors only", "tumor-normal" = "Tumors + normals")
OLD_FITS <- c("tumor" = "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_1.rds", "tumor-normal" = "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits/12_0_1_1.rds")

steps <- readRDS(f("out/tcga-hnsc/fits/housekeeping-neighbors{Q_SUFFIX}/gene_filters.rds"))
steps_01 <- readRDS(f("out/tcga-hnsc/fits/housekeeping-neighbors_0.01{Q_SUFFIX}/gene_filters.rds"))
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
type <- substr(colnames(expr), 14, 15)
samples <- list("tumor" = colnames(expr)[type == "01"], "tumor-normal" = colnames(expr)[type %in% c("01", "11")])
stopifnot(lengths(samples) == c(502, 546))

spectrum <- function(genes, set, version) {
  x <- project_expression(expr[genes, samples[[set]]], "expression", K_MAX)
  data.table(set, version, genes = length(genes), i = 2:K_MAX, sigma = x$projection$sigma[2:K_MAX], total_variance = x$inertia, normalized = x$projection$sigma[2:K_MAX] / x$inertia)
}
dt <- lapply(names(SETS), \(n) rbind(
  spectrum(rownames(readRDS(OLD_FITS[[n]])$profile), n, "Without the filter"),
  spectrum(steps[[n]]$final, n, "Cutoff 0.0075"),
  spectrum(steps_01[[n]]$final, n, "Cutoff 0.01")
)) %>% rbindlist()
fwrite(dt, file.path(OUT_DIR, "scree.csv"))
print(dcast(dt[i <= 16 | i == 20], i ~ set + version, value.var = "normalized"), digits = 3)
print(unique(dt[, .(set, version, genes, total_variance)]))
print(dt[i %in% 9:16, .(i, drop_to_next = round(1 - shift(normalized, -1) / normalized, 3)), by = .(set, version)] %>% dcast(i ~ set + version, value.var = "drop_to_next"))

dt[["panel"]] <- factor(SETS[dt$set], SETS)
dt[["version"]] <- factor(dt$version, c("Without the filter", "Cutoff 0.0075", "Cutoff 0.01"))
p <- ggplot(dt, aes(i, normalized, colour = version, shape = version)) +
  geom_vline(xintercept = 12, linetype = 2, linewidth = 0.4, colour = "#8A929C") +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  facet_wrap(vars(panel)) +
  scale_colour_manual(values = c("#257de0", "#f47230", "#00a37f"), name = NULL) +
  scale_shape_discrete(name = NULL) +
  scale_x_continuous(breaks = c(2, 5, 9, 12, 15, 20, 25, 30)) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.04))) +
  labs(x = "Component i", y = "Normalized singular value", title = f("Scree plot, Expression sums, with and without the housekeeping-neighbor filter (then {100 * Q}% distance filter; 99.9% without it)"),
    subtitle = "Singular value divided by total variance (squared norm of Z, minus 1). The trivial first component is left out. Dashed: k = 12.") +
  theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), strip.background = element_blank(), strip.text = element_text(size = 11, face = "bold", hjust = 0),
    plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 10, colour = "#666666"), plot.title.position = "plot", legend.position = "top", legend.justification = "left")
ggsave(file.path(OUT_DIR, "08_scree.png"), p, width = 10, height = 5, dpi = 200, bg = "white")
ggsave(file.path(OUT_DIR, "08_scree.pdf"), p, width = 10, height = 5, device = cairo_pdf, bg = "white")
