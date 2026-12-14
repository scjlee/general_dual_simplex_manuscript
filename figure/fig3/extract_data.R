# Data preparation extracted from 261208_figure3_components.Rmd, sections A–D.
# Unpack only the DSOs needed for the scree plots and singular-value ratios.
if (nzchar(Sys.getenv("GDS_LIB"))) .libPaths(c(Sys.getenv("GDS_LIB"), .libPaths()))
suppressPackageStartupMessages({
  library(data.table)
  library(GeneralDualSimplex)
})
source("figure/fig1/simulation_helpers.R")

supplement <- "--supplement" %in% commandArgs(trailingOnly = TRUE)
out <- if (supplement) "figure/fig2S" else "figure/fig3"
main_archive <- "/data/k3_simulation_balanced-population.rds"
supplement_archive <- "/data/k3_simulation_balanced-population_homo_QVF.rds"
noise <- c("none", "Normal", "Poisson", "Gamma", "NB")
scree_noise <- c("NB", if (supplement) "Normal" else "Gamma")
marginal_labels <- if (supplement) {
  c(expression = "Expression", homoskedastic = "Homoskedastic", QVF = "QVF")
} else {
  c(uniform = "Uniform", expression = "Expression", Landa = "Landa")
}
marginals <- names(marginal_labels)
before_marginal <- if (supplement) "homoskedastic" else "uniform"
raw_marginal <- if (supplement) before_marginal else "expression"
levels_shown <- c("0", "1/10000", "1/1000", "1/100", "1/10", "1")
representation_level <- "1/10"
feature_rows <- evaluations <- spectra <- raw_ratios <- list()

archive_marginals <- if (supplement) {
  setNames(list(c("homoskedastic", "QVF"), "expression"), c(supplement_archive, main_archive))
} else {
  setNames(list(marginals), main_archive)
}
provenance <- character()
for (file in names(archive_marginals)) {
  message("Reading ", file)
  saved <- readRDS(file)[MARGINAL %in% archive_marginals[[file]]]
  versions <- unique(vapply(saved$result, `[[`, "", "package_version"))
  provenance <- c(provenance, paste(file, paste(versions, collapse = ", "),
    sub(" .*", "", system2("sha256sum", file, stdout = TRUE))))
  print(saved[, .N, by = .(MARGINAL, NOISE, NOISE_LEVEL)])
  for (i in seq_len(nrow(saved))) {
    run <- saved[i, .(K, SEED, NOISE, NOISE_LEVEL, MARGINAL)]
    packed <- saved$result[[i]]
    state <- packed$state
    feature_rows[[length(feature_rows) + 1L]] <- cbind(
      run, as.data.table(state$metadata$row)[, .(
        scaling, rank, var, scaled_var, biwhitened_var,
        signal_var, noise_var, biwhitened_signal_var, biwhitened_noise_var, cov, biwhitened_cov
      )]
    )
    evaluations[[length(evaluations) + 1L]] <- cbind(
      run, as.data.table(state$misc$evaluation)[metric %in% c("singular_value_ratio", "rmse", "oracle_rmse")]
    )
    show_spectrum <- run$NOISE %in% scree_noise && run$NOISE_LEVEL == representation_level
    raw <- run$MARGINAL == raw_marginal &&
      (!supplement || run$NOISE %in% c("none", scree_noise))
    if (show_spectrum || raw) {
      dso <- unpack_simulation_dso(packed)
      if (show_spectrum) {
        inertia <- Matrix::norm(GetData(dso, "biwhitened"), type = "F")^2 - 1
        spectral <- state$misc$spectral[paste0("dim", 2:10)]
        spectra[[length(spectra) + 1L]] <- cbind(run, data.table(
          component = 2:10, normalized_spectral = unname(spectral / inertia)
        ))
      }
      if (raw) {
        d <- svd(as.matrix(GetData(dso, "active")), nu = 0, nv = 0)$d
        raw_ratios[[length(raw_ratios) + 1L]] <- cbind(run, sigma_ratio = d[run$K + 1L] / d[run$K])
        if (show_spectrum) {
          d <- d / d[1L]
          spectra[[length(spectra) + 1L]] <- cbind(
            run[, .(K, SEED, NOISE, NOISE_LEVEL, MARGINAL = "Raw")],
            data.table(component = 2:10, normalized_spectral = d[2:10] / sum(d[-1L]^2))
          )
        }
      }
    }
  }
  message("Reduced ", nrow(saved), " runs from ", basename(file))
  rm(saved, dso, state, packed)
  invisible(gc())
}

order_levels <- function(x) {
  x[, `:=`(NOISE = factor(NOISE, noise), NOISE_LEVEL = factor(NOISE_LEVEL, levels_shown))]
  x
}
fdata <- order_levels(rbindlist(feature_rows))[!is.na(scaling)]
n_seed <- uniqueN(fdata$SEED)
if (supplement) {
  # Check that the reference archive uses the same underlying simulated observations.
  raw_fields <- c("SEED", "NOISE", "NOISE_LEVEL", "rank", "var", "signal_var", "noise_var", "cov")
  reference <- fdata[MARGINAL == "expression", ..raw_fields]
  original <- fdata[MARGINAL == "homoskedastic", ..raw_fields]
  for (dt in list(reference, original)) setorderv(dt, raw_fields[1:4])
  stopifnot(isTRUE(all.equal(reference, original, tolerance = 1e-12)))
  message("Expression and Homoskedastic match on the run grid and raw feature statistics.")
  rm(reference, original, dt)
}
fdata[, `:=`(
  var_sum = sum(var),
  scaled_var_sum = sum(scaled_var),
  biwhitened_var_sum = sum(biwhitened_var)
), by = .(MARGINAL, SEED, NOISE, NOISE_LEVEL)]
# The Rmd ranks features jointly over all retained runs.
fdata[, bin := factor(dplyr::ntile(rank, 3L))]
fdata[, `:=`(
  var_share = 100 * var / var_sum,
  scaled_var_share = 100 * scaled_var / scaled_var_sum,
  biwhitened_var_share = 100 * biwhitened_var / biwhitened_var_sum,
  signal_var_share = 100 * signal_var / var_sum,
  noise_var_share = 100 * noise_var / var_sum,
  biwhitened_signal_var_share = 100 * biwhitened_signal_var / biwhitened_var_sum,
  biwhitened_noise_var_share = 100 * biwhitened_noise_var / biwhitened_var_sum,
  cov_share = 200 * cov / var_sum,
  biwhitened_cov_share = 200 * biwhitened_cov / biwhitened_var_sum
)]
scaling_levels <- c("Before", unname(marginal_labels))
label_scaling <- function(dt, before) {
  dt <- dt[!before | MARGINAL == before_marginal]
  dt[, scaling := factor(
    ifelse(stage %chin% c("var_share", "signal_var_share", "noise_var_share"), "Before",
           scaling_levels[match(MARGINAL, marginals) + 1L]), scaling_levels
  )]
  dt
}
variance_share <- function(scaled, level) {
  dt <- melt(fdata[NOISE_LEVEL %in% c("0", level)],
    id.vars = c("MARGINAL", "NOISE", "bin"),
    measure.vars = c("var_share", scaled), variable.name = "stage",
    value.name = "var_share", variable.factor = FALSE)
  label_scaling(dt, dt$stage == "var_share")[
    , .(var_share = sum(var_share) / n_seed), by = .(NOISE, scaling, bin)
  ]
}
a <- list(scaled = variance_share("scaled_var_share", representation_level),
          standardized = variance_share("biwhitened_var_share", representation_level))
b_sources <- melt(fdata[NOISE_LEVEL == representation_level & NOISE != "none"],
  id.vars = c("MARGINAL", "NOISE", "NOISE_LEVEL", "SEED", "bin"),
  measure.vars = c("signal_var_share", "noise_var_share",
                   "biwhitened_signal_var_share", "biwhitened_noise_var_share"),
  variable.name = "stage", value.name = "var_share", variable.factor = FALSE)
b_sources <- label_scaling(b_sources, !startsWith(b_sources$stage, "biwhitened_"))
b_sources[, type := factor(ifelse(grepl("signal", stage), "Signal", "Noise"), c("Noise", "Signal"))]
b <- list(
  bins = b_sources[, .(var_share = sum(var_share)), by = .(NOISE, scaling, bin, type, SEED)],
  total = b_sources[, .(var_share = sum(var_share) / n_seed), by = .(NOISE, scaling, type)]
)
cat("Seed count:", n_seed, "\n")
cat("Panel A variance-share totals (%), by noise model and scaling:\n")
print(rbindlist(lapply(a, function(x) x[, .(total = sum(var_share)), by = .(NOISE, scaling)]), idcol = "matrix"))
cat("Panel B mean omitted covariance shares (%), before scaling or in Z:\n")
print(fdata[NOISE_LEVEL == representation_level, .(before = sum(cov_share) / n_seed,
  standardized = sum(biwhitened_cov_share) / n_seed), by = .(NOISE, MARGINAL)])
rm(feature_rows, fdata, b_sources)
evaluation <- order_levels(rbindlist(evaluations))
evaluation[, MARGINAL := factor(MARGINAL, marginals, labels = scaling_levels[-1])]
ratios <- rbind(
  order_levels(rbindlist(raw_ratios))[, .(SEED, NOISE, NOISE_LEVEL, scaling = "Raw", sigma_ratio)],
  evaluation[metric == "singular_value_ratio", .(SEED, NOISE, NOISE_LEVEL, scaling = as.character(MARGINAL), sigma_ratio = value)]
)
ratios[, scaling := factor(scaling, c("Raw", scaling_levels[-1]))]
if (supplement) ratios <- ratios[NOISE %in% c("none", scree_noise)]
spectrum <- order_levels(rbindlist(spectra))
spectrum[, scaling := factor(MARGINAL, c("Raw", marginals), levels(ratios$scaling))]
cat("Panel C spectrum means by noise level, noise model and component:\n")
print(spectrum[component %in% 2:4, .(mean = mean(normalized_spectral)), by = .(NOISE_LEVEL, NOISE, MARGINAL, component)])
c_inputs <- list(spectrum = spectrum, ratios = ratios, representation_level = representation_level)
d <- evaluation[metric %in% c("rmse", "oracle_rmse")]
print(d[, .(max_rmse = max(value)), by = side])
inputs <- list(A = a, B = b, C = c_inputs, D = d)
commit <- function(...) system2("git", c("-C", "../general_dual_simplex", ...), stdout = TRUE)
note <- c(
  paste("Package checkout at render time:", commit("rev-parse", "HEAD")),
  "git status --porcelain R src:", commit("status", "--porcelain", "R", "src"),
  paste("Loaded GeneralDualSimplex:", packageVersion("GeneralDualSimplex")),
  paste("Loaded library:", dirname(system.file(package = "GeneralDualSimplex"))),
  paste("Loaded package build commit:", Sys.getenv("GDS_BUILD_COMMIT", unset = "unrecorded")),
  paste("Selected noise level (A, B, C spectra):", representation_level),
  "Supplied archives (generating commits unknown):",
  provenance,
  if (supplement) "Mode: --supplement. Expression and Homoskedastic run grid and raw feature statistics matched (tolerance 1e-12).",
  "Generator: figure/fig3/extract_data.R, from 261208_figure3_components.Rmd"
)
for (panel in names(inputs)) {
  folder <- file.path(out, paste0("panel", panel))
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  saveRDS(inputs[[panel]], file.path(folder, "input_data.rds"), version = 3)
  writeLines(note, file.path(folder, "package_commit.txt"))
}
