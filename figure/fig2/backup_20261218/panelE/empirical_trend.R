# Figure 2E, right: empirical trend of Z_ij / V_ij against 1 / (rho_i gamma_j).
#
# Extracted from the user's 261201_figure2.Rmd (sections "load", "E" and
# "Trend + point"). The computation is the same; only the memory use differs:
# each archive is read, reduced and freed in turn, and the merge by
# (K, SEED, feature, sample) is done by matrix names instead of a 65M-row join.
#
# rho_i, gamma_j: row and column sums of the noiseless active V of the
# Uniform run; rg = rho_i gamma_j / (m n) = (row mean)(column mean).
# scaling = Z / V with Z = GetData(dso, "biwhitened"), V = GetData(dso, "active").
#
# Run from the repository root with GeneralDualSimplex 0.44.0 (commit
# 18a2f2151b6d3601e033c3d10f96765259b34394) on the library path. The archives
# were packed by 0.42.0 (Uniform, Expression) and 0.44.0 (Landa); renv holds 0.38.0:
#   GDS_LIB=/tmp/gdslib Rscript figure/fig2/panelE/empirical_trend.R
# Writes binned.csv, trend.csv and package_commit.txt next to this script.

if (nzchar(Sys.getenv("GDS_LIB"))) .libPaths(c(Sys.getenv("GDS_LIB"), .libPaths()))
suppressPackageStartupMessages({
  library(data.table)
  library(Matrix)
  library(GeneralDualSimplex)
})
source("figure/fig1/simulation_helpers.R")   # unpack_simulation_dso()

OUT <- "figure/fig2/panelE"
FILES <- c(
  "/data/k3_simulation_balanced-population_with-pure_both-marginals_coord-optimization.rds",
  "/data/k3_simulation_balanced-population_Landa_homoskedastic-marginals.rds"
)
MARGINALS <- c("uniform", "expression", "Landa")
N_BINS <- 200

# ---- read: noiseless runs, homoskedastic excluded (as in the Rmd) ----------
runs <- list()          # one entry per (file, K, SEED, MARGINAL): V and Z
versions <- character()
for (file in FILES) {
  saved <- readRDS(file)
  versions <- c(versions, unique(vapply(saved$result, `[[`, "", "package_version")))
  keep <- saved[NOISE == "none" & MARGINAL != "homoskedastic"]
  rm(saved); invisible(gc())
  for (r in seq_len(nrow(keep))) {
    dso <- unpack_simulation_dso(keep$result[[r]])
    runs[[length(runs) + 1]] <- list(
      file = basename(file), K = keep$K[r], SEED = keep$SEED[r],
      MARGINAL = as.character(keep$MARGINAL[r]),
      V = as.matrix(GetData(dso, "active")), Z = as.matrix(GetData(dso, "biwhitened")))
  }
  cat(sprintf("%s: %d noiseless runs kept (%s)\n", basename(file), nrow(keep),
              paste(names(table(keep$MARGINAL))[table(keep$MARGINAL) > 0], collapse = ", ")))
  rm(keep); invisible(gc())
}
cat("package_version in archives:", paste(unique(versions), collapse = ", "), "\n")

# ---- rho gamma from the Uniform V; Z/V for every marginal ----------------
key <- function(run) paste(run$K, run$SEED)
uniform_V <- list()
for (run in runs) if (run$MARGINAL == "uniform") uniform_V[[key(run)]] <- run$V

pieces <- list()
v_diff <- 0; dropped <- 0
for (run in runs) {
  U <- uniform_V[[key(run)]]
  if (is.null(U)) { dropped <- dropped + length(run$V); next }
  rows <- intersect(rownames(U), rownames(run$V))
  cols <- intersect(colnames(U), colnames(run$V))
  dropped <- dropped + length(run$V) - length(rows) * length(cols)
  U <- U[rows, cols, drop = FALSE]
  V <- run$V[rows, cols, drop = FALSE]
  Z <- run$Z[rows, cols, drop = FALSE]
  v_diff <- max(v_diff, max(abs(V - U)) / max(abs(U)))
  rho <- rowSums(U); gamma <- colSums(U)
  rg <- outer(rho, gamma) / (length(rho) * length(gamma))
  pieces[[length(pieces) + 1]] <- data.table(
    MARGINAL = run$MARGINAL, inv_rg = as.vector(1 / rg), scaling = as.vector(Z / V))
}
rm(runs, uniform_V); invisible(gc())
dt <- rbindlist(pieces); rm(pieces); invisible(gc())
n_all <- nrow(dt)
dt <- dt[!is.na(inv_rg) & !is.na(scaling)]
cat(sprintf("rows: %d kept, %d with NA removed, %d unmatched; max relative |V - V_uniform| = %.1e\n",
            nrow(dt), n_all - nrow(dt), dropped, v_diff))
cat(sprintf("non-finite or non-positive scaling: %d\n", dt[!is.finite(scaling) | scaling <= 0, .N]))

# ---- bins along log10(1 / rg), shared by all marginals (as in the Rmd) ------
dt[, x_bin := cut(log10(inv_rg), breaks = N_BINS, labels = FALSE)]
binned <- dt[, .(
  inv_rg  = median(inv_rg),
  mean_y  = mean(scaling),
  lower_y = quantile(scaling, 0.05),
  upper_y = quantile(scaling, 0.95),
  n       = .N
), by = .(MARGINAL, x_bin)][order(MARGINAL, x_bin)]

# ---- OLS of log10(scaling) on log10(1 / rg) over all rows (as in the Rmd) ---
trend <- dt[, {
  lx <- log10(inv_rg)
  ly <- log10(scaling)
  slope <- cov(lx, ly) / var(lx)
  intercept <- mean(ly) - slope * mean(lx)
  resid <- ly - intercept - slope * lx
  .(slope = slope, intercept = intercept,
    r_squared = 1 - sum(resid^2) / sum((ly - mean(ly))^2),
    residual_sd = sd(resid),
    min_x = min(inv_rg), max_x = max(inv_rg), n = .N)
}, by = MARGINAL]
# Z/V = kappa (rho gamma)^p with p = -slope and kappa = 10^intercept.
trend[, `:=`(p = -slope, kappa = 10^intercept)]

fwrite(binned, file.path(OUT, "binned.csv"))
fwrite(trend, file.path(OUT, "trend.csv"))
print(trend[, .(MARGINAL, n, p = signif(p, 6), kappa = signif(kappa, 6),
                r_squared = signif(r_squared, 6), residual_sd = signif(residual_sd, 4))])

pkg <- "/workspace/dual_simplex_functional/general_dual_simplex"
writeLines(c(
  paste("Loaded GeneralDualSimplex:", as.character(packageVersion("GeneralDualSimplex")),
        "from", dirname(system.file(package = "GeneralDualSimplex"))),
  paste("Archive package_version:", paste(unique(versions), collapse = ", ")),
  "GDS_LIB copy of 0.44.0 built from commit 18a2f2151b6d3601e033c3d10f96765259b34394",
  paste("Package checkout HEAD at run time (reference only, not the loaded code):", system2("git", c("-C", pkg, "rev-parse", "HEAD"), stdout = TRUE)),
  "Inputs (supplied archives; generating commit unknown):",
  paste(" ", FILES, tools::md5sum(FILES)),
  "Filter: NOISE == 'none', MARGINAL in uniform, expression, Landa",
  "Generator: figure/fig2/panelE/empirical_trend.R (from the user's 261201_figure2.Rmd)"
), file.path(OUT, "package_commit.txt"))
