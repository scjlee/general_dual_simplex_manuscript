# Reuse the revised R Markdown's plotting code at the alternate slot sizes.
figure_dir <- "figure/fig1/revised"
variant_dir <- file.path(figure_dir, "row-layout")
script <- tempfile(fileext = ".R")
invisible(knitr::purl(file.path(figure_dir, "figure1_components.Rmd"),
  output = script, documentation = 0, quiet = TRUE))
code <- readLines(script)
code[code == 'figure_dir <- "figure/fig1/revised"'] <-
  sprintf("figure_dir <- %s", shQuote(variant_dir))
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
code <- gsub("1/4", "1/16", code, fixed = TRUE)
code <- sub('signal\\n(noise level', 'signal (noise level', code, fixed = TRUE)
code <- sub('feature\\nexpression', 'feature expression', code, fixed = TRUE)
code <- gsub('guide_legend(nrow = 2)', 'guide_legend(nrow = 1)', code, fixed = TRUE)

# Keep rank-plot points as editable vectors for the submission PDF.
point_start <- match("  rasterize(", code)
point_end <- point_start + match("  ) +", code[(point_start + 1L):length(code)])
code <- c(code[seq_len(point_start - 1L)],
  '  stat_summary(geom = "point", fun = mean, size = 0.05 / 3) +',
  code[(point_end + 1L):length(code)])
code <- sub('write_provenance(simulation_archive, figure_dir)',
  'write_provenance(simulation_archive, figure_dir, generator = "render_plots.R")',
  code, fixed = TRUE)
eval(parse(text = code), envir = new.env())
