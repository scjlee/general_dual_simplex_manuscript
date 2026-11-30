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
  generator = "figure1_components.Rmd") {
  commit <- system2("git", c("-C", "../general_dual_simplex", "rev-parse", "HEAD"), stdout = TRUE)
  dirty <- system2("git", c("-C", "../general_dual_simplex", "status", "--porcelain", "R", "src"), stdout = TRUE)
  note <- c(paste("Package commit:", commit),
    paste("Installed version:", as.character(packageVersion("GeneralDualSimplex"))),
    "git status --porcelain R src:", dirty,
    paste0("Input: ", simulation_archive, " (supplied archive; generating commit unknown)"),
    "Marginal: uniform",
    paste("Generator:", file.path(figure_dir, generator)))
  for (panel in names(inputs)) {
    writeLines(note, file.path(figure_dir, panel,
      if (panel == "panelB") "results_package_commit.txt" else "package_commit.txt"))
  }
}

export_simplified <- function(p, stem, width_mm) {
  folder <- "figure/fig1/simplified/generated"
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  ggsave(file.path(folder, paste0(stem, ".svg")), p, device = svglite::svglite,
    width = width_mm, height = 40.4, units = "mm", bg = "white")
  cat("Simplified", stem, ":", width_mm, "x 40.4 mm\n")
}
