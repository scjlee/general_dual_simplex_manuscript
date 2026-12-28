# Starting step sizes of coordinate descent: 0.05 for both Omega and X, instead of 0.1 (Omega) and 0.001 (X) in stage 1 and 0.001 for both in stage 2.
# Gene set and samples of the fit without housekeeping-neighbor filter, 99% distance filter (60_fit_housekeeping_neighbors.R 0 0.99): tumors + normals, Expression sums, k = 12, same 8 seeds.
# "stage1": 0.05 in stage 1 only; "both": 0.05 in both stages; "current" (schedule of `fit_corners`) is repeated to store the stage 1 history, and must return the stored fits.
# "small": 0.001 for both in both stages; "small-long": the same with 60,000 instead of 20,000 iterations in stage 2. "positivity": the positivity solver at its defaults (20,000 iterations) from the same starting corners; internal comparison only, not for the discussion or the manuscript.
# Stored fits are not repeated. `loss_stage2` is the stage 2 loss of coordinate descent (squared link error + 0.01 x negative parts of W_tilde and H_tilde) for every solver.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/65_step_size_test.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
K <- 12
N_CORES <- 3
STEPS <- list(
  "current" = list("stage1" = list(Omega = 0.1, X = 0.001), "stage2" = list(Omega = 0.001, X = 0.001)),
  "stage1" = list("stage1" = list(Omega = 0.05, X = 0.05), "stage2" = list(Omega = 0.001, X = 0.001)),
  "both" = list("stage1" = list(Omega = 0.05, X = 0.05), "stage2" = list(Omega = 0.05, X = 0.05)),
  "small" = list("stage1" = list(Omega = 0.001, X = 0.001), "stage2" = list(Omega = 0.001, X = 0.001)),
  "small-long" = list("stage1" = list(Omega = 0.001, X = 0.001), "stage2" = list(Omega = 0.001, X = 0.001), "max_iter" = 60000L)
)
OLD_DIR <- "out/20261228_TCGA-HNSC_housekeeping-neighbors_none_q99/fits"
OUT_DIR <- "out/20261228_TCGA-HNSC_step-size"
dir.create(OUT_DIR, showWarnings = F)
stopifnot(packageVersion("GeneralDualSimplex") == "0.49.0")

old <- lapply(f("{OLD_DIR}/tumor-normal_12_{1:8}.rds"), readRDS)
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
samples <- colnames(old[[1]]$H_tilde)
input <- project_expression(expr[rownames(old[[1]]$profile), samples], type = "expression", k = 20)  # k = 20 as in script 60
rm(expr)

keep_history <- function(x, stage, every) {
  as.data.table(x@history)[metric %in% c("total_loss", "deconv_loss", "neg_loss_W", "neg_loss_H", "mass_min", "step_X", "step_Omega") & iteration %% every == 0][, stage := stage][]
}
# `fit_corners` with the starting steps as an argument and the history of both stages
fit_steps <- function(projection, k, seed, steps) {
  strong <- FindSolution(projection, solver = "coordinate_descent", init = select_x_start(projection, k, seed), k = k, max_iter = 650L, hinge_weights = list(W = 1, H = 1), step_init = steps$stage1)
  weak <- FindSolution(projection, solver = "coordinate_descent", init = list("Omega_prime" = strong@raw$Omega[-1, ], "X_prime" = strong@raw$X[, -1], "M" = strong@raw$M), k = k, max_iter = if (is.null(steps$max_iter)) 20000L else steps$max_iter,
    hinge_weights = list(W = 0.01, H = 0.01), step_init = steps$stage2)
  list("Omega" = weak@solution$Omega, "X" = weak@solution$X, "mass" = diag(weak@solution$M), "W_tilde" = weak@solution$W_tilde, "H_tilde" = weak@solution$H_tilde, "loss" = weak@loss, "link_error" = weak@link_error,
    "stop_reason" = weak@stop_reason, "iterations" = weak@iterations, "history" = rbind(keep_history(strong, 1, 10), keep_history(weak, 2, 50)))
}
fit_positivity <- function(projection, k, seed) {
  start <- select_x_start(projection, k, seed)
  X_tilde <- diag(start$M) * cbind(1, start$X_prime)  # M X; the link is exact in this start
  fit <- FindSolution(projection, solver = "positivity", init = X_tilde, k = k)
  h <- as.data.table(fit@history)[metric %in% c("total_loss", "neg_loss_W", "neg_loss_H", "mass_min", "effective_lr")]
  list("Omega" = fit@solution$Omega, "X" = fit@solution$X, "mass" = diag(fit@solution$M), "W_tilde" = fit@solution$W_tilde, "H_tilde" = fit@solution$H_tilde, "loss" = fit@loss, "link_error" = fit@link_error,
    "stop_reason" = fit@stop_reason, "iterations" = fit@iterations, "history" = h[, stage := 2][])
}
jobs <- CJ(steps = c(names(STEPS), "positivity"), seed = 1:8, sorted = F)
jobs[["id"]] <- jobs[, paste(steps, seed, sep = "_")]
fits <- run_jobs(jobs, function(i) {
  s <- jobs$steps[[i]]
  fit <- if (s == "positivity") fit_positivity(input$projection, K, jobs$seed[[i]]) else fit_steps(input$projection, K, jobs$seed[[i]], STEPS[[s]])
  fit[["loss_stage2"]] <- sum((diag(input$projection$sigma[1:K]) - fit$Omega %*% (fit$mass * fit$X))^2) + 0.01 * (sum(pmax(-fit$W_tilde, 0)) + sum(pmax(-fit$H_tilde, 0)))
  fit[["profile"]] <- get_profile(fit, input$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- samples
  fit
}, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES)

reference <- get_share(best_fit(old))
jobs[["loss"]] <- sapply(fits, `[[`, "loss")
jobs[["loss_stage2"]] <- sapply(fits, \(x) if (is.null(x$loss_stage2)) x$loss else x$loss_stage2)  # the first 24 fits: their own loss
jobs[["link_error"]] <- sapply(fits, `[[`, "link_error")
jobs[["stop"]] <- sapply(fits, `[[`, "stop_reason")
jobs[["empty"]] <- sapply(fits, \(x) sum(!is_kept(x)))
jobs[["lowest_r"]] <- sapply(fits, \(x) if (all(is_kept(x))) min(match_corners(reference, get_share(x))$r) else NA)  # to the best stored fit
jobs[["late_change"]] <- sapply(fits, \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]]))  # over the last 10% of the iterations
jobs[["iterations"]] <- sapply(fits, \(x) if (is.null(x$iterations)) 20000L else x$iterations)
fwrite(jobs, file.path(OUT_DIR, "starts.csv"))
options(width = 220)
print(jobs, digits = 4)
print(all.equal(jobs[steps == "current", loss], sapply(old, `[[`, "loss")))
cat("ALL DONE\n")
