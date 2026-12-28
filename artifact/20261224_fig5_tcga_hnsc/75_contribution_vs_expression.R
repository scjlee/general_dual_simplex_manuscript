# Mean expression of each gene against its largest contribution (r * Phi^2) to any of the axes 2 to 12: Uniform and Expression marginals, k = 12.
# Gene sets of the stored fits (tumors + normals, regex, 99% distance filter of each choice of marginals). Nothing is fitted.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/75_contribution_vs_expression.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(GeneralDualSimplex)
})
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
K <- 12
BASE <- "out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps"
OUT <- "out/20261228_tcga-hnsc_tumor-normal_q99_small-steps_uniform/contribution_vs_expression_k12"
INK <- "#202b3a"
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
one <- function(marginals, path) {
  fit <- readRDS(path)
  x <- expr[rownames(fit$profile), colnames(fit$H_tilde)]
  p <- project_expression(x, tolower(marginals), K)$projection
  part <- sweep(p$Phi[2:K, ]^2, 2, p$r, "*")
  stopifnot(ncol(x) == 546, max(abs(rowSums(part) - 1)) < 1e-6)
  data.table(marginals, gene = rownames(x), mean_tpm = rowMeans(x), contribution = apply(part, 2, max), axis = apply(part, 2, which.max) + 1)
}
dt <- rbind(one("Uniform", file.path(paste0(BASE, "_uniform"), "fits/12_1.rds")), one("Expression", file.path(BASE, "fits/12_1.rds")))
fwrite(dt, paste0(OUT, ".csv"))
info <- dt[, .(n = .N, rho = cor(mean_tpm, contribution, method = "spearman"), max = max(contribution), over_1pct = sum(contribution > 0.01), over_5pct = sum(contribution > 0.05), median_tpm = median(mean_tpm),
  median_tpm_top100 = median(mean_tpm[order(-contribution)[1:100]])), by = marginals]
print(info)
top <- dt[order(-contribution), head(.SD, 12), by = marginals]
print(top)
panel <- setNames(info[, sprintf("%s marginals (%s genes, Spearman \u03c1 = %s)", marginals, format(n, big.mark = ","), sub("-", "\u2212", sprintf("%.2f", rho)))], info$marginals)
dt[["panel"]] <- factor(panel[dt$marginals], panel)
top[["panel"]] <- factor(panel[top$marginals], panel)
p <- ggplot(dt, aes(mean_tpm, contribution)) +
  ggrastr::geom_point_rast(size = 0.5, alpha = 0.35, stroke = 0, shape = 16, colour = "#5B6673", raster.dpi = 300) +
  geom_hline(yintercept = 0.2, linetype = 2, linewidth = 0.4, colour = "#d9480f") +
  geom_point(data = top, size = 1.8, colour = "#257de0") +
  ggrepel::geom_text_repel(data = top, aes(label = gene), size = 3, colour = INK, seed = 1, max.overlaps = Inf, min.segment.length = 0.1, segment.size = 0.25, box.padding = 0.35) +
  geom_text(data = data.table(panel = factor(panel[[1]], panel)), x = -Inf, y = log10(0.2), label = "20% warning level", hjust = -0.05, vjust = -0.6, size = 3, colour = "#d9480f") +
  facet_wrap(vars(panel), ncol = 2, axes = "all") +
  scale_x_log10(breaks = 10^(-1:4), labels = \(x) format(x, big.mark = ",", scientific = F, trim = T, drop0trailing = T)) +
  scale_y_log10(breaks = 10^(-6:0), labels = \(x) paste0(format(100 * x, scientific = F, trim = T, drop0trailing = T), "%"), limits = c(NA, 0.5)) +
  labs(x = "Mean expression over 546 samples (TPM, log scale)", y = "Largest contribution to any axis (log scale)", title = "Mean expression and largest axis contribution, k = 12",
    subtitle = "One point per gene. Contribution: r \u00d7 \u03a6\u00b2, highest value over axes 2 to 12. Blue: the 12 highest genes in each panel.") +
  theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), strip.background = element_blank(), strip.text = element_text(size = 11, face = "bold", hjust = 0), plot.title = element_text(face = "bold", size = 12), plot.title.position = "plot", panel.spacing = unit(1.5, "lines"))
ggsave(paste0(OUT, ".png"), p, width = 12, height = 6, dpi = 200, bg = "white")
ggsave(paste0(OUT, ".pdf"), p, width = 12, height = 6, device = cairo_pdf, bg = "white")
