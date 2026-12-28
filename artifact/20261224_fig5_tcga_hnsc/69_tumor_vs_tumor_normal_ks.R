# Compare the two sweeps of 67_fit_small_steps_ks.R (tumors only; tumors + normals): best corner per outside readout and number of agreeing starts, by k. Stored tables of 68_small_steps_ks_figures.R.
# Rscript artifact/20261224_fig5_tcga_hnsc/69_tumor_vs_tumor_normal_ks.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
})
f <- glue::glue
SETS <- c("tumor" = "Tumors only", "tumor-normal" = "Tumors + normals")
OUT_DIR <- "out/20261228_tcga-hnsc_tumor_q99_small-steps"
INK <- "#202b3a"
PANELS <- c("agree" = "Starts agreeing, of 8", "HPV" = "HPV status (AUC)", "NRF2" = "NRF2 pathway mutation (AUC)", "TCR" = "T-cell receptor reads (\u03c1)", "RIN" = "Low RNA quality, RIN (\u2212\u03c1)", "plate" = "Plate (R\u00b2)")

dt <- lapply(names(SETS), function(set) {
  dir <- f("out/20261228_tcga-hnsc_{set}_q99_small-steps")
  best <- fread(file.path(dir, "03_corner_readouts.csv"))[, RIN := -RIN] %>%
    melt(id.vars = c("k", "label"), variable.name = "readout") %>%
    `[`(, .SD[which.max(value)], by = .(k, readout))
  agree <- fread(file.path(dir, "04_starts.csv"))[, .(readout = "agree", label = NA_character_, value = sum(lowest_r > 0.95 & empty == 0)), by = k]
  data.table(set = SETS[[set]], rbind(best, agree, use.names = T))
}) %>%
  rbindlist()
fwrite(dt, file.path(OUT_DIR, "09_tumor_vs_tumor_normal.csv"))
print(dcast(dt, readout + set ~ k, value.var = "value"), digits = 2)
dt[["panel"]] <- factor(PANELS[as.character(dt$readout)], PANELS)
dt[["set"]] <- factor(dt$set, SETS)
p <- ggplot(dt, aes(factor(k), value, colour = set, shape = set, group = set)) +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2.6) +
  geom_blank(data = data.table(k = 9, value = c(0, 8), set = SETS[[1]], panel = factor(PANELS[["agree"]], PANELS))) +
  facet_wrap(vars(panel), ncol = 3, scales = "free_y", axes = "all") +
  scale_colour_manual(values = setNames(c("#f47230", "#257de0"), SETS), name = NULL) +
  scale_shape_manual(values = setNames(c(16, 17), SETS), name = NULL) +
  labs(x = "k", y = NULL, title = "The two sweeps side by side", subtitle = "Best corner for each outside readout, 502 primary tumors. Same settings; every gene filter on the samples of the fit.") +
  theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), strip.background = element_blank(), strip.text = element_text(size = 11, face = "bold", hjust = 0),
    plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 10, colour = "#666666"), plot.title.position = "plot", legend.position = "top", legend.justification = "left")
ggsave(file.path(OUT_DIR, "09_tumor_vs_tumor_normal.png"), p, width = 12, height = 6.8, dpi = 200, bg = "white")
ggsave(file.path(OUT_DIR, "09_tumor_vs_tumor_normal.pdf"), p, width = 12, height = 6.8, device = cairo_pdf, bg = "white")
