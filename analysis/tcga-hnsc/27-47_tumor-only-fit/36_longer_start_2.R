# Start 2 of the main fit until its loss settles: same settings (from 220,000 iterations) and 10 times larger first steps (from 20,000).
# Run from the repository root, after 35_longer_start.R. OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/36_longer_start_2.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue
REPORT_DIR <- "out/tcga-hnsc/tables"
MAIN_DIR <- "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits"
OUT_DIR <- "out/tcga-hnsc/fits/longer"
K <- 12
BLOCK <- 20000L
N_BLOCKS <- 40
source("analysis/tcga-hnsc/shared/hnsc_functions.R")

tpm <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
stored <- readRDS(f("{MAIN_DIR}/{K}_0_1_2.rds"))
best_loss <- readRDS(f("{MAIN_DIR}/{K}_0_1_5.rds"))$loss
tumors <- colnames(stored$H_tilde)
input <- project_expression(tpm[rownames(stored$profile), tumors], type = "expression", k = 20)
runs <- list(
  "same-steps" = list(fit = readRDS(f("{OUT_DIR}/12_start-2.rds")), done = 220000, step = 0.001),
  "larger-steps" = list(fit = stored, done = 20000, step = 0.01)
)

mclapply(names(runs), function(name) {
  run <- runs[[name]]
  fit <- run$fit
  state <- list("Omega_prime" = fit$Omega[-1, ], "X_prime" = fit$X[, -1], "M" = diag(fit$mass))
  history <- data.table(iteration = run$done, loss = fit$loss)
  for (block in 1:N_BLOCKS) {
    weak <- FindSolution(input$projection, solver = "coordinate_descent", init = state, k = K, max_iter = BLOCK,
      hinge_weights = list(W = 0.01, H = 0.01), step_init = list(Omega = run$step, X = run$step))
    state <- list("Omega_prime" = weak@raw$Omega[-1, ], "X_prime" = weak@raw$X[, -1], "M" = weak@raw$M)
    history <- rbind(history, data.table(iteration = run$done + block * BLOCK, loss = weak@loss))
    result <- list("Omega" = weak@solution$Omega, "X" = weak@solution$X, "mass" = diag(weak@solution$M), "W_tilde" = weak@solution$W_tilde,
      "H_tilde" = weak@solution$H_tilde, "loss" = weak@loss, "link_error" = weak@link_error)
    result[["profile"]] <- get_profile(result, input$a)
    result[["W_tilde"]] <- NULL
    result[["loss_history"]] <- history
    colnames(result$H_tilde) <- tumors
    saveRDS(result, f("{OUT_DIR}/12_start-2_{name}.rds"))
    cat(format(Sys.time(), "%H:%M:%S"), name, run$done + block * BLOCK, round(weak@loss / best_loss, 4), "\n", file = f("{OUT_DIR}/progress.log"), append = T)
    if (abs(1 - tail(history$loss, 2)[1] / weak@loss) < 1e-4) break
  }
}, mc.cores = 2) %>% invisible()
