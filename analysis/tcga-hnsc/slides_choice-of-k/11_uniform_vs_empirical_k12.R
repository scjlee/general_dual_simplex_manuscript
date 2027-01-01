# Uniform corners at every k against the Empirical corners at k = 12 (Figure 5). Needs runs$Empirical and runs$Uniform of 00_run.R.
# Spearman correlation between rows of H_hat (row-normalized, see 04_corner_names.R) over the 502 tumors. H_tilde is kept in the CSV only: it still contains the scaling b, which differs between the marginals.
# Checks: (1) proportions of the scaled data, (2) proportions of the expression, on the same scale for both marginals,
# (3) gene profiles on shared genes (Pearson of log2 profiles, centered per gene over the corners of each fit), which does not use the samples' coordinates.
for (p in c("data.table", "magrittr", "ggplot2", "patchwork")) library(p, character.only = TRUE)
compare_env <- new.env(parent = as.environment(2))
compare_env[["E"]] <- runs$Empirical
compare_env[["U"]] <- runs$Uniform
local({
  f <- glue::glue
  minus <- \(x) sub("-", "\u2212", x)
  stopifnot(identical(E$samples, U$samples), sum(E$is_tumor) == 502)
  tumor <- E$is_tumor
  corner_order <- match(E$ORDER_12, E$NAMES_12)

  # Proportion of the expression of a sample: total of each corner's profile in expression units times its coordinates; the sample scaling cancels
  expression_share <- function(run, k) {
    fit <- run$best[[as.character(k)]]
    x <- run$project_expression(run$expr[rownames(fit$profile), ], run$SCALING, k)
    p <- x$projection
    agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))
    signs <- c(1, sign(agree))
    W_tilde <- p$r * t(p$Phi[1:k, ]) %*% (signs * fit$Omega)  # dso-projection.R: W_tilde = D_r Phi^T Omega
    W <- pmax(W_tilde / x$a[rownames(fit$profile)], 0)
    error <- max(abs(sweep(W, 2, colSums(W), "/") - fit$profile)) / max(fit$profile)
    if (error > 1e-4) stop("profile not reproduced: ", error)
    s <- fit$mass * colSums(W) * fit$H_tilde
    run$nonneg(sweep(s, 2, colSums(s), "/"))
  }
  spearman <- \(a, b) cor(t(a[, tumor]), t(b[, tumor]), method = "spearman")[, corner_order]
  E_fit <- E$best[["12"]]
  E_share <- expression_share(E, 12)
  cat("Empirical, k = 12: proportions of expression against the ones in use, largest difference", max(abs(E_share - E$share[["12"]])), "\n")

  rho_dt <- lapply(U$SLIDE_KS, function(k) {
    id <- as.character(k)
    fit <- U$best[[id]]
    genes <- intersect(rownames(fit$profile), rownames(E_fit$profile))
    r <- list(
      H_hat = spearman(U$H_hat[[id]], E$H_hat[["12"]]),
      H_tilde = spearman(fit$H_tilde, E_fit$H_tilde), proportion = spearman(U$share[[id]], E$share[["12"]]), expression_proportion = spearman(expression_share(U, k), E_share),
      profile = cor(t(U$centred_log(fit$profile[genes, ])), t(E$centred_log(E_fit$profile[genes, ])))[, corner_order]
    )
    data.table(k, corner = as.vector(row(r[[1]])), uniform = U$CORNER_NAMES[[id]][as.vector(row(r[[1]]))], empirical_12 = E$ORDER_12[as.vector(col(r[[1]]))], sapply(r, as.vector), shared_genes = length(genes))
  }) %>%
    rbindlist()
  fwrite(rho_dt, "out/tcga-hnsc/slides/k-slides/uniform_vs_empirical_k12.csv")

  # H_tilde = X Psi D_c carries the sample marginals c: equal for Uniform, the sample totals after gene filtering for Empirical
  sample_total <- colSums(E$expr[rownames(E_fit$profile), tumor])
  cat("Empirical sample totals (tumors), 5%, 50%, 95% relative to the mean:", round(quantile(sample_total, c(0.05, 0.5, 0.95)) / mean(sample_total), 3), "\n")
  cat("largest difference from H_tilde:\n")
  print(rho_dt[, .(H_hat = max(abs(H_hat - H_tilde)), H_hat_against_expression_proportion = max(abs(H_hat - expression_proportion)), r_H_hat_with_profile = cor(profile, H_hat), proportion = max(abs(proportion - H_tilde)), expression_proportion = max(abs(expression_proportion - H_tilde)), r_with_profile = cor(profile, H_tilde), shared_genes = shared_genes[1]), by = k], digits = 2)
  best_of <- \(value) rho_dt[, .(x = sprintf("%s %.2f", uniform[which.max(get(value))], max(get(value)))), by = .(k, empirical_12)] %>% dcast(factor(empirical_12, E$ORDER_12) ~ k, value.var = "x")
  for (v in c("H_hat", "H_tilde", "expression_proportion", "profile")) {
    cat("\nBest Uniform corner for each Empirical k = 12 corner,", v, "\n")
    print(best_of(v))
  }
  cat("\nSame best match by H_tilde and by the others, out of 12:\n")
  print(rho_dt[, .(h = uniform[which.max(H_hat)] == uniform[which.max(H_tilde)], hp = uniform[which.max(H_hat)] == uniform[which.max(profile)], best_hat = max(H_hat), e = uniform[which.max(expression_proportion)] == uniform[which.max(H_tilde)], p = uniform[which.max(profile)] == uniform[which.max(H_tilde)], best = max(H_tilde)), by = .(k, empirical_12)][, .(H_hat = sum(h), H_hat_and_profile = sum(hp), mean_best_H_hat = mean(best_hat), H_hat_0.55 = sum(best_hat >= 0.55), expression_proportion = sum(e), profile = sum(p), mean_best_rho = mean(best), at_least_0.55 = sum(best >= 0.55), at_least_0.7 = sum(best >= 0.7)), by = k], digits = 3)

  rho_dt[["empirical_12"]] <- factor(rho_dt$empirical_12, E$ORDER_12)
  draw <- function(k_now, version) {
    d <- rho_dt[k == k_now]
    d[["rho"]] <- d[[version]]
    row_order <- d[, .(first = as.integer(empirical_12)[which.max(rho)], top = max(rho)), by = uniform][order(first, -top), uniform]
    d[["uniform"]] <- factor(d$uniform, rev(row_order))
    ggplot(d, aes(empirical_12, uniform, fill = rho)) +
      geom_tile(colour = "white", linewidth = 0.6) +
      geom_tile(data = d[rho >= 0.55], fill = NA, colour = "black", linewidth = 0.7, width = 0.94, height = 0.94) +
      geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", rho))), colour = abs(rho) > 0.6), size = 3.5, family = "Liberation Sans") +
      scale_colour_manual(values = c("FALSE" = "black", "TRUE" = "white"), guide = "none") +
      scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1), labels = minus, name = "Spearman \u03c1") +
      scale_x_discrete(expand = c(0, 0)) +
      scale_y_discrete(expand = c(0, 0)) +
      labs(x = "Empirical, k = 12", y = f("Uniform, k = {k_now}"), title = f("k = {k_now}")) +
      theme_minimal(base_size = 15, base_family = "Liberation Sans") +
      theme(panel.grid = element_blank(), axis.text = element_text(colour = "black"), axis.text.x = element_text(angle = 45, hjust = 1), plot.title = element_text(size = 18))
  }
  ggsave("out/tcga-hnsc/slides/k-slides/uniform_vs_empirical_k12.png", wrap_plots(lapply(U$SLIDE_KS, draw, "H_hat"), ncol = 3, guides = "collect"), width = 24, height = 13, dpi = 200, bg = "white")
}, envir = compare_env)
cat("comparison done\n")
