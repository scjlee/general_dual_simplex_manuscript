# Normalized spectrum (as in 62_housekeeping_neighbors_scree.R) of tumors + normals without the housekeeping-neighbor filter: distance filter 99.9%, 99.75%, 99% and 98.8%; and the loss of the eight starts over the iterations.
# Gene sets of the k = 12 fits; Expression sums. Nothing is fitted.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/64_no_neighbor_filter_scree.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
K_MAX <- 30
INK <- "#202b3a"
FITS <- c("99.9%" = "out/20261228_TCGA-HNSC_tumor-normal/fits/12_0_1_1.rds", "99.75%" = "out/20261228_TCGA-HNSC_housekeeping-neighbors_none_q99.75/fits/tumor-normal_12_1.rds",
  "99%" = "out/20261228_TCGA-HNSC_housekeeping-neighbors_none_q99/fits/tumor-normal_12_1.rds", "98.8%" = "out/20261228_TCGA-HNSC_housekeeping-neighbors_none_q98.8/fits/tumor-normal_12_1.rds")

expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
dt <- lapply(names(FITS), function(v) {
  fit <- readRDS(FITS[[v]])
  x <- project_expression(expr[rownames(fit$profile), colnames(fit$H_tilde)], "expression", K_MAX)
  data.table(version = f("{v} ({scales::comma(nrow(fit$profile))} genes)"), i = 2:K_MAX, sigma = x$projection$sigma[2:K_MAX], total_variance = x$inertia, normalized = x$projection$sigma[2:K_MAX] / x$inertia)
}) %>% rbindlist()
dt[["version"]] <- factor(dt$version, unique(dt$version))
print(dcast(dt[i <= 16], i ~ version, value.var = "normalized"), digits = 3)
p <- ggplot(dt, aes(i, normalized, colour = version, shape = version)) +
  geom_vline(xintercept = 12, linetype = 2, linewidth = 0.4, colour = "#8A929C") +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  scale_colour_manual(values = c("#257de0", "#f47230", "#7a4fbf", "#00a37f"), name = "Distance filter") +
  scale_shape_discrete(name = "Distance filter") +
  scale_x_continuous(breaks = c(2, 5, 9, 12, 15, 20, 25, 30)) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.04))) +
  labs(x = "Component i", y = "Normalized singular value", title = "Scree plot, tumors + normals, no housekeeping-neighbor filter",
    subtitle = "Expression sums. Singular value divided by total variance (squared norm of Z, minus 1).\nThe trivial first component is left out. Dashed: k = 12.") +
  theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 10, colour = "#666666"),
    plot.title.position = "plot", legend.position = "top", legend.justification = "left")

# Loss over the iterations. Stored: total loss every 200 iterations of the long stage (20,000 iterations, weak penalties); iteration 0 is the end of the short strong stage (650 iterations), which was not stored.
STATUS <- c("Same corners as the best start", "Different corners", "One or more empty corners")
history_dt <- lapply(names(FITS), function(v) {
  fits <- lapply(sub("_1.rds$", "", FITS[[v]]) %>% paste0("_", 1:8, ".rds"), readRDS)
  reference <- get_share(best_fit(fits))
  stopifnot(all(is_kept(best_fit(fits))))
  lapply(1:8, function(i) {
    kept <- is_kept(fits[[i]])
    status <- if (!all(kept)) STATUS[[3]] else if (min(match_corners(reference, get_share(fits[[i]]))$r) > 0.95) STATUS[[1]] else STATUS[[2]]
    data.table(filter = v, start = i, status, fits[[i]]$history[, .(iteration, loss = value)])
  }) %>% rbindlist()
}) %>% rbindlist()
print(dcast(history_dt[iteration %in% c(0, 200, 1000, 5000, 10000, 15000, 20000)], filter + start + status ~ iteration, value.var = "loss"), digits = 4)
agree <- history_dt[iteration == 0, .(n = sum(status == STATUS[[1]])), by = filter]
history_dt[["panel"]] <- factor(history_dt$filter, names(FITS), f("{names(FITS)} distance filter: {agree$n[match(names(FITS), agree$filter)]} of 8 agree"))
history_dt[["status"]] <- factor(history_dt$status, STATUS)
ph <- ggplot(history_dt, aes(iteration, loss, group = start, colour = status)) +
  geom_line(linewidth = 0.6) +
  ggrepel::geom_text_repel(data = history_dt[iteration == 20000], aes(label = start), size = 3, direction = "y", nudge_x = 900, hjust = 0, segment.size = 0.2, min.segment.length = 0, box.padding = 0.08, seed = 1, max.overlaps = Inf, show.legend = F) +
  facet_wrap(vars(panel), ncol = 2, axes = "all") +
  scale_x_continuous(labels = scales::comma, expand = expansion(mult = c(0.02, 0.14))) +
  scale_y_log10(breaks = c(0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2)) +
  scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230"), STATUS), name = NULL) +
  labs(x = "Iteration (long stage)", y = "Total loss (log scale)", title = "Loss of the eight random starts, tumors + normals, k = 12, no housekeeping-neighbor filter",
    subtitle = "Numbers: random start. Iteration 0 is the end of the short first stage (650 iterations). Gene sets differ, so compare starts within a panel only.") +
  theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 10, colour = "#666666"),
    strip.background = element_blank(), strip.text = element_text(size = 11, face = "bold", hjust = 0), plot.title.position = "plot", legend.position = "top", legend.justification = "left")
for (q in c("99.75", "99", "98.8")) {
  out_dir <- f("out/20261228_tcga-hnsc_housekeeping-neighbors_none_q{q}")
  fwrite(dt, file.path(out_dir, "scree.csv"))
  fwrite(history_dt[, .(filter, start, status, iteration, loss)], file.path(out_dir, "history.csv"))
  ggsave(file.path(out_dir, "02_history.png"), ph, width = 10, height = 8, dpi = 200, bg = "white")
  ggsave(file.path(out_dir, "02_history.pdf"), ph, width = 10, height = 8, device = cairo_pdf, bg = "white")
  ggsave(file.path(out_dir, "08_scree.png"), p, width = 9, height = 5, dpi = 200, bg = "white")
  ggsave(file.path(out_dir, "08_scree.pdf"), p, width = 9, height = 5, device = cairo_pdf, bg = "white")
}
