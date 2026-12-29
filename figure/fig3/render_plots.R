# Plot code extracted from 261208_figure3_components.Rmd, sections A–D.
# The Rmd layers and summaries are retained; devices use the final slot sizes.
suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
  library(ggh4x)
})
supplement <- "--supplement" %in% commandArgs(trailingOnly = TRUE)
out <- if (supplement) "figure/fig2S" else "figure/fig3"
inputs <- setNames(lapply(LETTERS[1:4], function(letter) {
  readRDS(file.path(out, paste0("panel", letter), "input_data.rds"))
}), LETTERS[1:4])
slots <- fread(file.path(out, "plot-slots.csv"))

noise_labels <- c("none" = "∅", "Normal" = "Normal", "Poisson" = "Poisson", "NB" = "NB", "Gamma" = "Mul")
# Match Figure 1: its noise-model order, and one name for the data before scaling.
match_figure1 <- function(dt) {
  dt <- copy(dt)
  dt[, NOISE := factor(NOISE, names(noise_labels))]
  if ("scaling" %in% names(dt)) {
    dt[, scaling := factor(scaling, levels(scaling), sub("^(Before|Raw)$", "Unscaled", levels(scaling)))]
  }
  # Saved inputs name the package option; the figures call this scaling Empirical.
  for (column in intersect(c("scaling", "MARGINAL"), names(dt))) {
    set(dt, j = column, value = factor(dt[[column]], levels(dt[[column]]), sub("^Expression$", "Empirical", levels(dt[[column]]))))
  }
  dt[]
}
inputs <- lapply(inputs, function(x) {
  if (is.data.table(x)) match_figure1(x) else
    lapply(x, function(y) if (is.data.table(y)) match_figure1(y) else y)
})
snr_labels <- c("0" = "∞", "1/10000" = "10⁴", "1/1000" = "10³",
                "1/100" = "10²", "1/10" = "10", "1" = "1")
example_snr <- snr_labels[[inputs$C$representation_level]]
source_colors <- c("Signal" = "#0072B2", "Noise" = "#CC79A7")
scaling_colors <- if (supplement) {
  c(Unscaled = "#595959", Empirical = "#009E73", Homoskedastic = "#AA3377", QVF = "#997700")
} else {
  c(Unscaled = "#595959", Uniform = "#D55E00", Empirical = "#009E73", Landa = "#4B2E83")
}
scree_linetypes <- setNames(rep("solid", length(scaling_colors)), names(scaling_colors))
dashed_scree <- if (supplement) "Unscaled" else "Landa"
scree_linetypes[dashed_scree] <- if (supplement) "dashed" else "55"
if (supplement) scree_linetypes["QVF"] <- "dotted"
line_width <- 0.18
theme_set(theme_classic(base_size = 6, base_family = "Liberation Sans") +
  theme(
    plot.title = element_text(size = 6.5, margin = margin(b = 1.4)),
    plot.title.position = "panel",
    axis.title = element_text(size = 5.8),
    axis.title.x = element_text(margin = margin(t = 3)),
    axis.title.y = element_text(margin = margin(r = 1.2)),
    axis.text = element_text(size = 5, colour = "#161616"),
    axis.line = element_line(linewidth = line_width),
    axis.ticks = element_line(linewidth = line_width),
    axis.ticks.length = unit(0.55, "mm"),
    panel.spacing.x = unit(0.75, "mm"),
    strip.background = element_rect(fill = "white", colour = "#595959", linewidth = 0.15),
    strip.text = element_text(size = 5, margin = margin(0.75, 0.1, 0.75, 0.1)),
    plot.margin = margin(1.6, 1.6, 0.5, 0.5),
    legend.position = "none"
  ))
angled_noise <- theme(axis.text.x = element_text(angle = 63, hjust = 1, vjust = 1))
angled_levels <- theme(axis.text.x = element_text(angle = 77, hjust = 1, vjust = 1))
percent_axis <- scale_y_continuous(breaks = seq(0, 100, 25), expand = expansion(mult = c(0.012, 0.04)))

# A: shade represents raw expression bin (high, middle, low), hue represents scaling.
bin_colors <- unlist(lapply(c("Unscaled" = "#595959", scaling_colors[-1]), function(color) {
  colorRampPalette(c(colorspace::darken(color, 0.2), colorspace::lighten(color, 0.75)))(3)
}), use.names = FALSE)
keys <- as.vector(outer(1:3, c("Unscaled", names(scaling_colors)[-1]), paste, sep = "-"))
share_plot <- function(dt, title) {
  ggplot(dt, aes(NOISE, var_share, group = bin, fill = paste(bin, scaling, sep = "-"))) +
    geom_col(width = 0.87) +
    scale_fill_manual(values = setNames(bin_colors, keys)) +
    scale_x_discrete(labels = noise_labels) +
    percent_axis +
    facet_grid(cols = vars(scaling)) +
    labs(title = title, x = "Noise", y = "% observed variance") +
    angled_noise
}

# B: means and individual seeds by expression bin, and totals across bins.
b_bins <- ggplot(inputs$B$bins, aes(bin, var_share, fill = type)) +
  stat_summary(fun = mean, geom = "col", position = position_dodge(width = 0.8),
               width = 0.7, alpha = 0.8) +
  geom_point(
    position = position_jitterdodge(jitter.width = 0.15, jitter.height = 0, dodge.width = 0.8, seed = 1),
    colour = "black", size = 0.38, stroke = 0, alpha = 0.55
  ) +
  scale_fill_manual(values = source_colors) +
  scale_x_discrete(labels = c("1" = "h", "2" = "m", "3" = "l")) +
  percent_axis +
  facet_nested(cols = vars(scaling, NOISE), labeller = labeller(
    NOISE = c(Normal = "Normal", Poisson = "Pois.", Gamma = "Mul", NB = "NB")
  )) +
  labs(x = "Raw expression bin (high, middle, low)", y = "% observed variance") +
  theme(panel.spacing.x = unit(0.58, "mm"), axis.ticks.x = element_blank())
b_total <- ggplot(inputs$B$total, aes(NOISE, var_share, fill = type, group = type)) +
  geom_col(width = 0.87) +
  scale_fill_manual(values = source_colors) +
  scale_x_discrete(labels = noise_labels) +
  percent_axis +
  facet_grid(cols = vars(scaling)) +
  labs(x = "Noise", y = "% observed variance") +
  angled_noise +
  theme(plot.margin = margin(3, 1.6, 0.5, 0.5))

# C: the Rmd's mean and min–max ribbons for normalized singular values.
spectrum_plot <- function(noise) {
  dt <- copy(inputs$C$spectrum[NOISE == noise])
  # Draw the dashed curve last so it remains visible where curves overlap.
  dt[, draw_order := factor(scaling, levels = c(setdiff(levels(scaling), dashed_scree), dashed_scree))]
  p <- ggplot(dt, aes(component, normalized_spectral, colour = scaling, fill = scaling, group = draw_order)) +
    geom_vline(xintercept = 3, linetype = "dashed", colour = "#777777", linewidth = line_width) +
    stat_summary(geom = "ribbon", fun.min = min, fun.max = max, alpha = 0.25, colour = NA) +
    stat_summary(aes(linetype = scaling), geom = "line", fun = mean, linewidth = line_width) +
    scale_linetype_manual(values = scree_linetypes)
  # Open points keep the filled points of the overlapped curve visible.
  open_points <- if (supplement) c("Unscaled", "QVF") else "Landa"
  p <- p +
    stat_summary(data = dt[!scaling %in% open_points], geom = "point", fun = mean, size = 0.73, stroke = 0) +
    stat_summary(data = dt[scaling %in% open_points], geom = "point", fun = mean,
                 shape = 1, size = 1.02, stroke = 0.22)
  noise_title <- if (noise == "Gamma") "Multiplicative" else noise
  p +
    scale_x_continuous(breaks = 2:10) +
    scale_fill_manual(values = scaling_colors) +
    scale_color_manual(values = scaling_colors) +
    labs(title = paste0(noise_title, " noise (SNR ", example_snr, ")"),
         x = "i", y = "Normalized singular value σᵢ")
}

# C ratio and D/E error panels use the same boxplot and noise-model facets.
boxplots <- function(p) {
  p +
    geom_boxplot(colour = "#222222", outlier.shape = NA, linewidth = line_width,
                 median.linewidth = line_width, position = position_dodge2(preserve = "single")) +
    geom_point(position = position_jitterdodge(dodge.width = 0.75, jitter.width = 0.15,
                                               jitter.height = 0, seed = 1),
               size = 0.37, stroke = 0, alpha = 0.82) +
    scale_colour_manual(values = scaling_colors) +
    scale_fill_manual(values = scales::alpha(scaling_colors, 0.27)) +
    facet_grid(cols = vars(NOISE), space = "free_x", scales = "free_x",
               labeller = labeller(NOISE = noise_labels)) +
    scale_x_discrete(labels = snr_labels) +
    labs(x = "SNR") +
    angled_levels
}
c_ratios <- boxplots(ggplot(inputs$C$ratios, aes(NOISE_LEVEL, sigma_ratio, colour = scaling, fill = scaling))) +
  labs(y = "σ₄ / σ₃") +
  theme(axis.text.x = element_text(angle = 60, hjust = 1, vjust = 1))
if (!supplement) {
  c_ratios <- c_ratios + scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25))
}

# D/E: linear RMSE, with matched limits within each factor as in the PDF draft.
error_plot <- function(factor_side, error_metric) {
  dt <- inputs$D[side == factor_side]
  y_max <- max(dt$value) * 1.025
  w <- factor_side == "W"
  breaks <- if (supplement) scales::breaks_extended(n = 4) else
    if (w) seq(0, 3e-4, 0.5e-4) else seq(0, 0.6, 0.1)
  boxplots(ggplot(dt[metric == error_metric], aes(NOISE_LEVEL, value, colour = MARGINAL, fill = MARGINAL))) +
    scale_y_continuous(
      limits = c(0, y_max),
      labels = if (w) scales::label_number(scale = 1e4, accuracy = 0.1) else
        scales::label_number(accuracy = if (supplement) 0.01 else 0.1),
      breaks = breaks,
      expand = expansion(mult = c(0.03, 0.015))
    ) +
    labs(title = if (w) "W (profiles)" else "H (proportions)", y = if (w) "RMSE (×10⁻⁴)" else "RMSE")
}

plots <- list(
  A = list(scaled = share_plot(inputs$A$scaled, paste("Scaled matrix (Ṽ), SNR", example_snr)),
           standardized = share_plot(inputs$A$standardized, paste("Marginal-weighted matrix (Z), SNR", example_snr))),
  B = list(bins = b_bins, total = b_total),
  C = list(nb = spectrum_plot("NB"), ratios = c_ratios),
  D = list(
    `H-projection` = error_plot("H", "oracle_rmse"),
    `W-projection` = error_plot("W", "oracle_rmse")
  ),
  E = list(
    `W-deconvolution` = error_plot("W", "rmse"),
    `H-deconvolution` = error_plot("H", "rmse")
  )
)
if (supplement) {
  plots$C$normal <- spectrum_plot("Normal")
} else {
  plots$C$gamma <- spectrum_plot("Gamma")
}
for (i in seq_len(nrow(slots))) {
  slot <- slots[i]
  dir <- file.path(out, paste0("panel", slot$panel), "generated")
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  ggsave(file.path(dir, paste0(slot$plot, ".svg")),
    plot = plots[[slot$panel]][[slot$plot]], device = svglite::svglite,
    width = slot$width, height = slot$height, units = "mm", bg = "white")
  cat(slot$panel, slot$plot, slot$width, "×", slot$height, "mm\n")
}
