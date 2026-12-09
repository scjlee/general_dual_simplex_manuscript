# File export and provenance only. All plot styling and labels live in the Rmd.
export_plot <- function(p, name, width_mm, height_mm, data, figure_dir = "figure/fig1") {
  panel <- dirname(name)
  stem <- basename(name)
  folder <- file.path(figure_dir, panel, "generated")
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  inputs[[panel]][[stem]] <<- data
  ggsave(file.path(folder, paste0(stem, ".svg")), p, device = svglite::svglite,
    width = width_mm, height = height_mm, units = "mm", bg = "white")
  cat(name, ":", width_mm, "x", height_mm, "mm\n")
  invisible(p)
}

write_provenance <- function(simulation_archive, figure_dir = "figure/fig1",
  generator = "figure1_components.Rmd", table_panel = "panelB", archive_versions = NULL) {
  commit <- system2("git", c("-C", "../general_dual_simplex", "rev-parse", "HEAD"), stdout = TRUE)
  dirty <- system2("git", c("-C", "../general_dual_simplex", "status", "--porcelain", "R", "src"), stdout = TRUE)
  note <- c(paste("Package commit:", commit),
    paste("Installed version:", as.character(packageVersion("GeneralDualSimplex"))),
    "git status --porcelain R src:", dirty,
    paste0("Input: ", simulation_archive, " (supplied archive; generating commit unknown)"),
    if (length(archive_versions)) paste("Version recorded in archive:", paste(archive_versions, collapse = ", ")),
    "Marginal: uniform",
    paste("Generator:", file.path(figure_dir, generator)))
  for (panel in names(inputs)) {
    writeLines(note, file.path(figure_dir, panel,
      if (identical(panel, table_panel)) "results_package_commit.txt" else "package_commit.txt"))
  }
}
