# Data preparation extracted from 261130_figure3_revisit.Rmd, sections A–D.
# Read one archive at a time and unpack only the DSOs used for the spectra.
if (nzchar(Sys.getenv("GDS_LIB"))) .libPaths(c(Sys.getenv("GDS_LIB"), .libPaths()))
suppressPackageStartupMessages({
  library(data.table)
  library(GeneralDualSimplex)
})
source("figure/fig1/simulation_helpers.R")

out <- "figure/fig3"
files <- file.path("/data", c(
  "k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds",
  "k3_simulation_balanced-population_Landa_homoskedastic-marginals.rds"
))
noise <- c("none", "Normal", "Poisson", "Mul", "NB")
marginals <- c("uniform", "expression", "Landa")
levels_shown <- c("0", "1/64", "1/16", "1/4", "1")
# The PDF displays 1/4 for A's scaled matrix and 1/16 for A's standardized
# matrix, B, and the spectra in C. The Rmd filters 1/4 in all four places.
scaled_level <- "1/4"
draft_level <- "1/16"
feature_rows <- evaluations <- spectra <- raw_ratios <- versions <- list()

for (file in files) {
  message("Reading ", file)
  saved <- readRDS(file)
  versions[[file]] <- unique(vapply(saved$result, `[[`, "", "package_version"))
  saved <- saved[MARGINAL %in% marginals]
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
    show_spectrum <- run$MARGINAL != "uniform" && run$NOISE_LEVEL %in% c("0", draft_level)
    if (show_spectrum || run$MARGINAL == "expression") {
      dso <- unpack_simulation_dso(packed)
      if (show_spectrum) {
        inertia <- Matrix::norm(GetData(dso, "biwhitened"), type = "F")^2 - 1
        spectral <- state$misc$spectral[2:10]
        spectra[[length(spectra) + 1L]] <- cbind(run, data.table(
          component = 2:10, normalized_spectral = unname(spectral / inertia)
        ))
      }
      if (run$MARGINAL == "expression") {
        d <- svd(as.matrix(GetData(dso, "active")), nu = 0, nv = 0)$d
        raw_ratios[[length(raw_ratios) + 1L]] <- cbind(run, sigma_ratio = d[run$K + 1L] / d[run$K])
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
scaling_levels <- c("Before", "Uniform", "Expression", "Landa")
label_scaling <- function(dt, before) {
  dt <- dt[!before | MARGINAL == "uniform"]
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
a <- list(scaled = variance_share("scaled_var_share", scaled_level),
          standardized = variance_share("biwhitened_var_share", draft_level))
cat("Panel A scaled variance shares at 1/16 and 1/4 (draft comparison):\n")
print(rbindlist(list(`1/16` = variance_share("scaled_var_share", draft_level), `1/4` = a$scaled),
  idcol = "noise_level")[NOISE == "Normal" & scaling == "Before"])
cat("Panel A standardized variance shares at 1/16 and 1/4 (draft comparison):\n")
print(rbindlist(list(`1/16` = a$standardized, `1/4` = variance_share("biwhitened_var_share", "1/4")),
  idcol = "noise_level")[NOISE == "Normal" & scaling %in% c("Expression", "Landa")])
b_sources <- melt(fdata[NOISE_LEVEL %in% c(draft_level, "1/4") & NOISE != "none"],
  id.vars = c("MARGINAL", "NOISE", "NOISE_LEVEL", "SEED", "bin"),
  measure.vars = c("signal_var_share", "noise_var_share",
                   "biwhitened_signal_var_share", "biwhitened_noise_var_share"),
  variable.name = "stage", value.name = "var_share", variable.factor = FALSE)
b_sources <- label_scaling(b_sources, !startsWith(b_sources$stage, "biwhitened_"))
b_sources[, type := factor(ifelse(grepl("signal", stage), "Signal", "Noise"), c("Noise", "Signal"))]
cat("Panel B mean signal shares at 1/16 and 1/4 (draft comparison):\n")
print(b_sources[type == "Signal", .(var_share = sum(var_share) / n_seed),
  by = .(NOISE_LEVEL, NOISE, scaling)][order(NOISE_LEVEL, NOISE, scaling)])
b_sources <- b_sources[NOISE_LEVEL == draft_level]
b <- list(
  bins = b_sources[, .(var_share = sum(var_share)), by = .(NOISE, scaling, bin, type, SEED)],
  total = b_sources[, .(var_share = sum(var_share) / n_seed), by = .(NOISE, scaling, type)]
)
cat("Seed count:", n_seed, "\n")
cat("Panel A variance-share totals (%), by noise model and scaling:\n")
print(rbindlist(lapply(a, function(x) x[, .(total = sum(var_share)), by = .(NOISE, scaling)]), idcol = "matrix"))
cat("Panel B mean omitted covariance shares (%), before scaling or in Z:\n")
print(fdata[NOISE_LEVEL == draft_level, .(before = sum(cov_share) / n_seed,
  standardized = sum(biwhitened_cov_share) / n_seed), by = .(NOISE, MARGINAL)])
rm(feature_rows, fdata, b_sources)
evaluation <- order_levels(rbindlist(evaluations))
evaluation[, MARGINAL := factor(MARGINAL, marginals, labels = scaling_levels[-1])]
ratios <- rbind(
  order_levels(rbindlist(raw_ratios))[, .(SEED, NOISE, NOISE_LEVEL, scaling = "Raw", sigma_ratio)],
  evaluation[metric == "singular_value_ratio", .(SEED, NOISE, NOISE_LEVEL, scaling = as.character(MARGINAL), sigma_ratio = value)]
)
ratios[, scaling := factor(scaling, c("Raw", scaling_levels[-1]))]
spectrum <- order_levels(rbindlist(spectra))
cat("Panel C spectrum means by noise level, noise model and component:\n")
print(spectrum[component %in% 2:4, .(mean = mean(normalized_spectral)), by = .(NOISE_LEVEL, NOISE, MARGINAL, component)])
c_inputs <- list(spectrum = spectrum[NOISE_LEVEL %in% c("0", draft_level)], ratios = ratios)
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
  paste("Selected levels: A scaled", scaled_level, "| A standardized, B, C spectra", draft_level),
  "Supplied archives (generating commits unknown):",
  paste(files, vapply(versions, paste, "", collapse = ", "), system2("sha256sum", files, stdout = TRUE) |> sub(pattern = " .*", replacement = "")),
  "Generator: figure/fig3/extract_data.R, from 261130_figure3_revisit.Rmd"
)
for (panel in names(inputs)) {
  folder <- file.path(out, paste0("panel", panel))
  saveRDS(inputs[[panel]], file.path(folder, "input_data.rds"), version = 3)
  writeLines(note, file.path(folder, "package_commit.txt"))
}
