# Render the shared R Markdown with the selected archive and example level.
figure_dir <- "figure/fig1"
args <- commandArgs(trailingOnly = TRUE)
mode <- if (length(args)) args[[1L]] else "--main"
revision <- mode == "--revised"
comparison <- mode %in% c("--gm3", "--matched-current")
plot_dir <- switch(mode, "--main" = figure_dir, "--revised" = figure_dir,
  "--gm3" = "figure/fig1/comparison/gm3",
  "--matched-current" = "figure/fig1/comparison/current-matched")
script <- tempfile(fileext = ".R")
invisible(knitr::purl(file.path(figure_dir, "figure1_components.Rmd"),
  output = script, documentation = 0, quiet = TRUE))
code <- readLines(script)
code[code == 'figure_dir <- "figure/fig1"'] <-
  sprintf("figure_dir <- %s", shQuote(plot_dir))
code <- sub('slots <- fread(file.path(figure_dir, "plot-slots.csv"))',
  sprintf("slots <- fread(%s)", shQuote(file.path(figure_dir, "plot-slots.csv"))), code, fixed = TRUE)
if (mode == "--gm3") {
  code <- sub('/data/k{K}_simulation', '/data/BK_k{K}_simulation', code, fixed = TRUE)
}
# Shorter W tick labels leave room for the five facet labels at this width.
code <- sub('scale_y_continuous(limits = rmse_limits[[which.side]])',
  paste0('scale_y_continuous(limits = rmse_limits[[which.side]], ',
    'labels = if (which.side == "W") scales::label_number(scale = 1e4) else waiver())'),
  code, fixed = TRUE)
code <- sub('y = if (deconvolution) "RMSE" else NULL',
  'y = if (deconvolution && which.side == "W") "RMSE (×10⁻⁴)" else if (deconvolution) "RMSE" else NULL',
  code, fixed = TRUE)
# The error plots use steeper ticks to fit their narrow facets.
code <- sub('theme(axis.text.x = element_text(angle = 60, hjust = 1))',
  paste0('theme(axis.text.x = element_text(angle = 77, hjust = 1), ',
    'panel.spacing.x = grid::unit(0.3, "mm"))'),
  code, fixed = TRUE)
# Change the selected example level, keeping the noise-level sweeps intact.
if (!comparison) code <- gsub("1/4", "1/16", code, fixed = TRUE)
code <- sub('signal\\n(noise level', 'signal (noise level', code, fixed = TRUE)
code <- gsub('guide_legend(nrow = 2)', 'guide_legend(nrow = 1)', code, fixed = TRUE)

# Keep rank-plot points as editable vectors for the submission PDF.
point_start <- match("  rasterize(", code)
point_end <- point_start + match("  ) +", code[(point_start + 1L):length(code)])
code <- c(code[seq_len(point_start - 1L)],
  '  stat_summary(geom = "point", fun = mean, size = 0.05 / 3) +',
  code[(point_end + 1L):length(code)])
generator <- if (comparison) "../../render_plots.R" else "render_plots.R"
code <- sub('write_provenance(simulation_archive, figure_dir)',
  sprintf('write_provenance(simulation_archive, figure_dir, generator = "%s")', generator),
  code, fixed = TRUE)
plot_environment <- new.env()
if (revision) {
  source(file.path(figure_dir, "revision", "export_revision.R"), local = plot_environment)
}
eval(parse(text = code), envir = plot_environment)
