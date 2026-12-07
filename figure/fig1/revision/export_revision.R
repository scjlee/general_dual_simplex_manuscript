# The shared Rmd computes the data once. Export each plot at its actual width
# so that the compact layout retains the original font sizes.
revision_dir <- "figure/fig1/revision"
revision_slots <- read.csv(file.path(revision_dir, "plot-slots.csv"))
revision_inputs <- list()

export_revision <- function(p, source_panel, source_plot, data) {
  slots <- revision_slots[revision_slots$source_panel == source_panel &
    revision_slots$source_plot == source_plot, ]
  for (i in seq_len(nrow(slots))) {
    slot <- slots[i, ]
    name <- file.path(paste0("panel", slot$panel), slot$plot)
    if (slot$panel %in% c("B", "C")) {
      # Both factors now appear side by side. Show the scale for each one.
      y_label <- if (slot$plot == "W") "RMSE (×10⁻⁴)" else "RMSE"
      p <- p + ggplot2::labs(title = slot$plot, y = y_label) +
        ggplot2::theme(axis.text.y = ggplot2::element_text(size = 5),
          axis.ticks.y = ggplot2::element_line(linewidth = 0.15))
    }
    if (slot$layout == "row" && slot$panel == "D" && slot$plot == "spectrum") {
      p <- p + ggplot2::labs(title = "Rank 3 signal (noise 1/16)") +
        ggplot2::theme(legend.key.width = grid::unit(0.85, "mm"),
          legend.key.spacing.x = grid::unit(0, "mm"))
    }
    render_dir <- file.path(revision_dir, slot$layout)
    inputs <<- revision_inputs[[slot$layout]]
    export_plot(p, name, slot$width, slot$height, data, render_dir)
    revision_inputs[[slot$layout]] <<- inputs
    panel_dir <- file.path(render_dir, dirname(name))
    saveRDS(inputs[[dirname(name)]], file.path(panel_dir, "input_data.rds"))
    write_provenance(simulation_archive, render_dir, generator = "../../render_plots.R",
      table_panel = NULL)
  }
  # Skip the Rmd's final write to the original panel paths.
  inputs <<- list()
}
