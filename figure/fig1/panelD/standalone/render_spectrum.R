# Run from the repository root after extracting spectra.rds.
suppressPackageStartupMessages({
  library(data.table)
  library(ggplot2)
})

folder <- "figure/fig1/panelD/standalone"
spectra <- readRDS(file.path(folder, "spectra.rds"))
noise_colors <- c(none = "#000000", Normal = "#CC79A7", Poisson = "#D55E00",
  NB = "#009E73", Gamma = "#0072B2")
noise_labels <- c(none = "No noise", Normal = "Normal", Poisson = "Poisson",
  NB = "NB", Gamma = "Gamma")
summaries <- spectra[, .(mean = mean(value), low = min(value), high = max(value)),
  by = .(NOISE, data, component)]
scaled <- summaries[data == "Scaled"]
extent <- range(summaries$mean, scaled$low, scaled$high)
line_width <- 0.20
width <- 91
height <- 62

render <- function(models, name, colour_legend_position = "bottom", in_figure = FALSE) {
  p <- ggplot(summaries[NOISE %in% models], aes(component, mean, colour = NOISE)) +
    geom_vline(xintercept = 3, linetype = "dotted", colour = "#777777",
      linewidth = line_width) +
    geom_ribbon(data = scaled[NOISE %in% models],
      aes(ymin = low, ymax = high, fill = NOISE), colour = NA, alpha = 0.16,
      show.legend = FALSE) +
    geom_line(aes(linetype = data, group = interaction(NOISE, data)),
      linewidth = line_width) +
    geom_point(data = scaled[NOISE %in% models], size = 0.67, show.legend = FALSE) +
    scale_colour_manual(values = noise_colors, breaks = models, labels = noise_labels[models]) +
    scale_fill_manual(values = noise_colors) +
    scale_linetype_manual(values = c(Raw = "dashed", Scaled = "solid")) +
    scale_x_continuous(breaks = 2:10) +
    scale_y_continuous(limits = extent, expand = expansion(mult = c(0.04, 0.04))) +
    labs(title = "Rank 3 signal (noise level 10⁻¹)", x = "k",
      y = "Normalized singular value σₖ", colour = "Noise model", linetype = NULL) +
    guides(
      colour = guide_legend(order = 1, position = colour_legend_position,
        nrow = if (colour_legend_position == "inside") length(models) else 1,
        override.aes = list(linetype = "solid")),
      linetype = guide_legend(order = 2, nrow = 1, override.aes = list(colour = "black"))
    ) +
    theme_classic(base_size = 7, base_family = "Liberation Sans") +
    theme(
      plot.title = element_text(size = 8, margin = margin(b = 6)),
      axis.text = element_text(size = 6.5, colour = "#222222"),
      axis.line = element_line(linewidth = line_width),
      axis.ticks = element_line(linewidth = line_width),
      axis.ticks.length = grid::unit(0.7, "mm"),
      legend.position = "bottom",
      legend.position.inside = c(0.97, 0.95),
      legend.justification.inside = c(1, 1),
      legend.box = "vertical",
      legend.key.width = grid::unit(5, "mm"),
      legend.key.height = grid::unit(3.4, "mm"),
      legend.spacing.y = grid::unit(0.5, "mm"),
      plot.margin = margin(7, 7, 6, 7)
    )
  dimensions <- c(width, height)
  output_dir <- folder
  if (in_figure) {
    slot <- fread("figure/fig1/plot-slots.csv")[panel == "D" & plot == "spectrum"]
    dimensions <- c(slot$width, slot$height)
    output_dir <- "figure/fig1"
    p <- p +
      labs(title = "Rank 3 signal (noise 10⁻¹)",
        y = "Normalized σ<sub><span style='font-size:5pt'>k</span></sub>", colour = NULL) +
      guides(colour = guide_legend(position = "inside", ncol = 1,
        override.aes = list(linetype = "solid"),
        theme = theme(legend.key.width = grid::unit(2, "mm")))) +
      theme(
        plot.title = element_text(size = 6, margin = margin(b = 2)),
        axis.title = element_text(size = 5.5),
        axis.title.y = ggtext::element_markdown(size = 6.5),
        axis.text = element_text(size = 5),
        axis.ticks.length = grid::unit(0.6, "mm"),
        legend.text = element_text(size = 5),
        legend.position.inside = c(0.98, 0.98),
        legend.key.height = grid::unit(2.2, "mm"),
        legend.key.spacing.y = grid::unit(0, "mm"),
        legend.box.spacing = grid::unit(0.5, "mm"),
        plot.margin = margin(1, 1, 1, 1)
      )
  }
  svg <- tempfile(fileext = ".svg")
  ggsave(svg, p, device = svglite::svglite, width = dimensions[1], height = dimensions[2],
    units = "mm", bg = "white")
  path <- file.path(output_dir, paste0(name, ".svg"))
  stopifnot(system2("python3", c(file.path(folder, "pack_svg.py"),
    svg, path, dimensions, if (in_figure) "--figure1")) == 0)
  unlink(svg)
}

perturbed <- setdiff(names(noise_colors), "none")
variants <- list(
  "fig1d-all-models" = names(noise_colors),
  "fig1d-selected-models" = c("none", "Normal", "Gamma"),
  "fig1d-perturbed-models" = perturbed,
  "figure1-scree-overlay" = perturbed
)
requested <- commandArgs(trailingOnly = TRUE)
if (length(requested) == 0L) requested <- names(variants)
for (name in match.arg(requested, names(variants), several.ok = TRUE)) {
  inside <- identical(variants[[name]], perturbed)
  render(variants[[name]], name, if (inside) "inside" else "bottom",
    in_figure = name == "figure1-scree-overlay")
}
