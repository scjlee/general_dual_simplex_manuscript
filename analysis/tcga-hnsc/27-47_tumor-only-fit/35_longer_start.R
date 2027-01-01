# Continues four starts of the main fit (k = 12, all genes) beyond 20,000 iterations. Run from the repository root.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/35_longer_start.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue

DATA_DIR <- path.expand("data")
REPORT_DIR <- "out/tcga-hnsc/tables"
MAIN_DIR <- "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits"
OUT_DIR <- "out/tcga-hnsc/fits/longer"  # one file per start, rewritten after every block
K <- 12
STARTS <- c(2, 3, 4, 5)
N_BLOCKS <- 10
BLOCK <- 20000L
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F)

tpm <- readRDS(file.path(DATA_DIR, "kleverov2026", "large", "x", "HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
stored <- lapply(1:8, \(i) readRDS(f("{MAIN_DIR}/{K}_0_1_{i}.rds")))
tumors <- colnames(stored[[1]]$H_tilde)
input <- project_expression(tpm[rownames(stored[[1]]$profile), tumors], type = "expression", k = 20)

continue_fit <- function(i) {
  fit <- stored[[i]]
  state <- list("Omega_prime" = fit$Omega[-1, ], "X_prime" = fit$X[, -1], "M" = diag(fit$mass))
  history <- data.table(iteration = 20000, loss = fit$loss)
  for (block in 1:N_BLOCKS) {
    weak <- FindSolution(
      input$projection,
      solver = "coordinate_descent",
      init = state,
      k = K,
      max_iter = BLOCK,
      hinge_weights = list(W = 0.01, H = 0.01),
      step_init = list(Omega = 0.001, X = 0.001)
    )
    state <- list("Omega_prime" = weak@raw$Omega[-1, ], "X_prime" = weak@raw$X[, -1], "M" = weak@raw$M)
    steps <- as.data.table(weak@history)[metric == "total_loss"]
    if (block == 1) cat("start", i, "| stored loss", fit$loss, "| first loss after restart", steps$value[1], "\n")
    history <- rbind(history, steps[iteration %% 2000 == 0, .(iteration = 20000 + (block - 1) * BLOCK + iteration, loss = value)])
    result <- list(
      "Omega" = weak@solution$Omega, "X" = weak@solution$X, "mass" = diag(weak@solution$M),
      "W_tilde" = weak@solution$W_tilde, "H_tilde" = weak@solution$H_tilde, "loss" = weak@loss, "link_error" = weak@link_error
    )
    result[["profile"]] <- get_profile(result, input$a)
    result[["W_tilde"]] <- NULL
    result[["loss_history"]] <- history
    colnames(result$H_tilde) <- tumors
    saveRDS(result, f("{OUT_DIR}/12_start-{i}.rds"))
  }
  result
}
longer <- mclapply(STARTS, continue_fit, mc.cores = 4) %>% setNames(STARTS)

best <- best_fit(stored)
names_k12 <- c("basal edge", "HPV", "keratinizing", "technical", "immune", "S100A7", "fibroblast", "NRF2", "late epidermal", "gland", "mucosal", "muscle")
kept_share <- \(fit) get_share(fit)[is_kept(fit), ]
empty_gland <- kept_share(stored[[3]])
options(width = 200)
for (i in names(longer)) {
  fit <- longer[[i]]
  h <- fit$loss_history
  m <- match_corners(kept_share(best), kept_share(fit))
  cat("\n== start", i, "| corners", sum(is_kept(fit)), "| loss / best", round(fit$loss / best$loss, 4), "| link error", signif(max(fit$link_error), 2), "| smallest mass", signif(min(fit$mass), 2), "\n")
  print(h[iteration %in% c(20000, 22000, 24000, 30000, seq(40000, 220000, 20000)), .(iteration, ratio = round(loss / best$loss, 4))] %>% transpose())
  print(setNames(round(fcoalesce(m$r, 0), 3), names_k12))
  cat("lowest r to the empty-gland solution:", round(min(fcoalesce(match_corners(empty_gland, kept_share(fit))$r, 0)), 3), "\n")
}
rbindlist(lapply(names(longer), \(i) longer[[i]]$loss_history[, start := as.integer(i)])) %>%
  fwrite(file.path(REPORT_DIR, "longer_start_loss.csv"))
