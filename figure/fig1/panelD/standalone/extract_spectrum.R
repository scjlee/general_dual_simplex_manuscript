# Run from the repository root. GDS_LIB can select the archive reader library.
if (nzchar(Sys.getenv("GDS_LIB"))) .libPaths(c(Sys.getenv("GDS_LIB"), .libPaths()))
suppressPackageStartupMessages({
  library(data.table)
  library(GeneralDualSimplex)
})
source("figure/shared/simulation_helpers.R")

folder <- "figure/fig1/panelD/standalone"
archive <- "/data/k3_simulation_balanced-population.rds"
scaled <- readRDS("figure/fig1/panelD/input_data.rds")$spectrum
components <- 2:10
example_level <- unique(as.character(scaled$NOISE_LEVEL[scaled$NOISE != "none"]))

message("Reading ", archive)
runs <- readRDS(archive)[MARGINAL == "uniform" & NOISE_LEVEL %in% c("0", example_level)]
versions <- unique(vapply(runs$result, `[[`, "", "package_version"))

# Use the raw normalization from Figure 4C on the matching Figure 1D runs.
raw <- rbindlist(lapply(seq_len(nrow(runs)), function(i) {
  dso <- unpack_simulation_dso(runs$result[[i]])
  d <- svd(as.matrix(GetData(dso, "active")), nu = 0, nv = 0)$d
  d <- d / d[1L]
  cbind(runs[i, .(NOISE, NOISE_LEVEL, SEED)],
    data.table(component = components, value = d[components] / sum(d[-1L]^2)))
}))
scaled <- scaled[, .(NOISE, NOISE_LEVEL, SEED,
  component = as.integer(as.character(component)), value = normalized_spectral)]
key <- c("NOISE", "NOISE_LEVEL", "SEED", "component")
for (column in key[1:2]) {
  set(raw, j = column, value = as.character(raw[[column]]))
  set(scaled, j = column, value = as.character(scaled[[column]]))
}
stopifnot(identical(setorderv(raw, key)[, ..key], setorderv(scaled, key)[, ..key]),
          !anyDuplicated(raw[, ..key]), all(is.finite(raw$value)), all(is.finite(scaled$value)))
spectra <- rbindlist(list(Raw = raw, Scaled = scaled), idcol = "data")
print(spectra[, .(seeds = uniqueN(SEED), rows = .N), by = .(data, NOISE, NOISE_LEVEL)])
saveRDS(spectra, file.path(folder, "spectra.rds"))

checkout <- system2("git", c("-C", "../general_dual_simplex", "rev-parse", "HEAD"), stdout = TRUE)
dirty <- system2("git", c("-C", "../general_dual_simplex", "status", "--porcelain", "R", "src"), stdout = TRUE)
checksum <- strsplit(system2("sha256sum", archive, stdout = TRUE), " ")[[1L]][1L]
writeLines(c(
  paste("Package checkout:", checkout),
  "git status --porcelain R src:", dirty,
  paste("Loaded reader version:", packageVersion("GeneralDualSimplex")),
  paste("Loaded reader location:", find.package("GeneralDualSimplex")),
  paste("Simulation archive:", archive, "(generating commit unknown)"),
  paste("Archive SHA-256:", checksum),
  paste("Archive package version:", paste(versions, collapse = ", ")),
  paste("Selected perturbed level:", example_level),
  "Marginal: uniform",
  "Scaled input: figure/fig1/panelD/input_data.rds, spectrum",
  "See figure/fig1/panelD/package_commit.txt for the scaled input's provenance.",
  "Raw normalization: figure/fig3/extract_data.R, Figure 3C spectrum."
), file.path(folder, "package_commit.txt"))
