# Fixed copy of analysis/tcga-hnsc/shared/hnsc_functions.R, made on 2027-01-01 so that later analyses cannot change Figure 5. Do not source the original here.
# Functions shared by the two TCGA-HNSC reports of 2026-12-25 (stability and biology).


# Starting point of Kleverov et al.: `select_x` and `set_solution_from_x` of artyomovlab/dualsimplex (commit 089c982).
# Extreme genes along random directions become the corners X; the masses and Omega follow from Omega M X = Sigma.
# Draws are repeated until all masses are positive. If none is, the draw closest to that is used.
select_x_start <- function(projection, k, seed, max_draws = 1000) {
  set.seed(seed)
  sigma <- projection$sigma[1:k]
  points <- sigma * projection$Phi[1:k, ]
  rays <- sweep(points, MARGIN = 2, STATS = colSums(points * rowMeans(points)), FUN = `/`)

  best <- list("mass" = -Inf)
  for (draw in 1:max_draws) {
    chosen <- integer(k)
    basis <- matrix(0, k, k)
    basis[k, 1] <- 1
    for (i in 1:k) {
      direction <- runif(k)
      direction <- direction - basis %*% MASS::ginv(basis) %*% direction
      chosen[[i]] <- which.max(abs(crossprod(direction, rays)))
      basis[, i] <- rays[, chosen[[i]]]
    }

    X <- t(points[, chosen])
    if (rcond(X) < 1e-12) next
    mass <- solve(t(X), c(1, rep(0, k - 1)))
    if (min(mass) > min(best[["mass"]])) best <- list("X" = X, "mass" = mass)
    if (all(mass > 0)) break
  }

  Omega <- diag(sigma) %*% solve(best[["mass"]] * best[["X"]])
  list(
    "Omega_prime" = Omega[-1, ],
    "X_prime" = best[["X"]][, -1],
    "M" = diag(best[["mass"]])
  )
}


# Penalty schedule of Kleverov et al. (`5de_bulk_hnsc_deconvolution.Rmd`): a short strong stage, then a long weak one.
fit_corners <- function(projection, k, seed) {
  strong <- FindSolution(
    projection,
    solver = "coordinate_descent",
    init = select_x_start(projection, k, seed),
    k = k,
    max_iter = 650L,
    hinge_weights = list(W = 1, H = 1),
    step_init = list(Omega = 0.1, X = 0.001)
  )

  weak <- FindSolution(
    projection,
    solver = "coordinate_descent",
    init = list(
      "Omega_prime" = strong@raw$Omega[-1, ],
      "X_prime" = strong@raw$X[, -1],
      "M" = strong@raw$M
    ),
    k = k,
    max_iter = 20000L,
    hinge_weights = list(W = 0.01, H = 0.01),
    step_init = list(Omega = 0.001, X = 0.001)
  )

  list(
    "Omega" = weak@solution$Omega,
    "X" = weak@solution$X,
    "mass" = diag(weak@solution$M),
    "W_tilde" = weak@solution$W_tilde,
    "H_tilde" = weak@solution$H_tilde,
    "loss" = weak@loss,
    "link_error" = weak@link_error,
    "history" = as.data.table(weak@history)[metric == "total_loss" & iteration %% 200 == 0]
  )
}


# Genes seen in fewer than five of the given tumours are left out, then the matrix is scaled and decomposed.
# `inertia` is ||Z||_F^2 - 1 of the standardized matrix Z, the denominator of the singular values in Figures 1 and 3.
project_expression <- function(expr_mtx, type, k) {
  expr_mtx <- expr_mtx[rowSums(expr_mtx > 0) >= 5, ]
  scaling <- ScaleDSO(expr_mtx, type = type, max_iterations = 5000L, tolerance = 1e-8)
  scaled <- as.matrix(scaling$scale(expr_mtx))
  projection <- FindProjection(scaled, k = k, method = "irlba")
  standardized <- sweep(scaled / sqrt(projection$r), MARGIN = 2, STATS = sqrt(projection$c), FUN = `/`)
  list(
    "a" = setNames(scaling$a, rownames(expr_mtx)),
    "projection" = projection,
    "inertia" = sum(standardized^2) - 1
  )
}


# Runs `run_one(i)` for every row of `jobs` on `n_cores` processes. Each result is stored as soon as it is ready,
# so an interrupted run continues where it stopped; progress is written to `log_path`.
run_jobs <- function(jobs, run_one, fit_dir, log_path, n_cores) {
  dir.create(fit_dir, showWarnings = F, recursive = T)
  paths <- file.path(fit_dir, paste0(jobs[["id"]], ".rds"))
  todo <- which(!file.exists(paths))
  done <- mclapply(
    todo,
    function(i) {
      start_time <- Sys.time()
      result <- run_one(i)
      saveRDS(result, paste0(paths[[i]], ".tmp"))
      file.rename(paste0(paths[[i]], ".tmp"), paths[[i]])
      seconds <- round(as.numeric(difftime(Sys.time(), start_time, units = "secs")))
      cat(f("{format(Sys.time(), '%m-%d %H:%M:%S')}  {jobs[['id']][[i]]}  {seconds} s"), "\n", file = log_path, append = T)
      T
    },
    mc.cores = n_cores,
    mc.preschedule = F
  )
  failed <- which(!file.exists(paths))
  if (length(failed) > 0) stop(f("{length(failed)} fits failed, first: {jobs[['id']][[failed[[1]]]]}"))
  lapply(paths, readRDS)
}


best_fit <- function(fits) fits[[which.min(sapply(fits, `[[`, "loss"))]]


# part of each tumour explained by each corner; columns sum to 1, small negative values can remain
get_share <- function(fit) {
  share <- fit[["mass"]] * fit[["H_tilde"]]
  share <- sweep(share, MARGIN = 2, STATS = colSums(share), FUN = `/`)
  rownames(share) <- seq_len(nrow(share))
  share
}


# corner profiles in expression units; columns sum to 1
get_profile <- function(fit, a) {
  profile <- pmax(fit[["W_tilde"]] / a, 0)
  profile <- sweep(profile, MARGIN = 2, STATS = colSums(profile), FUN = `/`)
  colnames(profile) <- seq_len(ncol(profile))
  profile
}


# log2 fold change of a corner over the next highest corner (marker rule of Kleverov et al.)
get_fold_change <- function(profile) {
  sapply(
    colnames(profile),
    \(j) log2((profile[, j] + 1e-7) / (apply(profile[, setdiff(colnames(profile), j)], 1, max) + 1e-7))
  )
}


# one-to-one matching of rows of `x` to rows of `ref`, highest correlation first
match_corners <- function(x, ref, method = "spearman") {
  similarity <- suppressWarnings(cor(t(x), t(ref), method = method))
  similarity[is.na(similarity)] <- 0
  matched <- data.table(corner = seq_len(nrow(x)), match = NA_integer_, r = NA_real_)
  for (i in seq_len(min(dim(similarity)))) {
    top <- which(similarity == max(similarity), arr.ind = T)[1, ]
    matched[["match"]][top[[1]]] <- top[[2]]
    matched[["r"]][top[[1]]] <- similarity[top[[1]], top[[2]]]
    similarity[top[[1]], ] <- -Inf
    similarity[, top[[2]]] <- -Inf
  }
  matched
}


read_matrix <- function(path) {
  dt <- if (endsWith(path, ".gz")) fread(cmd = f("zcat {path}")) else fread(path)
  mtx <- as.matrix(dt[, -1])
  rownames(mtx) <- dt[[1]]
  mtx[!duplicated(rownames(mtx)), ]
}


plot_tiles <- function(dt, x, y, fill, limit = 1, label = NULL) {
  p <- ggplot(dt, mapping = aes(x = .data[[x]], y = .data[[y]], fill = .data[[fill]])) +
    geom_tile() +
    scale_fill_gradient2(
      low = "#2166AC",
      mid = "white",
      high = "#B2182B",
      limits = c(-limit, limit),
      oob = scales::squish
    ) +
    labs(x = NULL, y = NULL) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))

  if (!is.null(label)) p <- p + geom_text(aes(label = .data[[label]]), size = 2.5)
  p
}


# log2 profiles centred per gene over the corners, corners in rows; the scale on which gene profiles are compared
centred_log <- function(profile) {
  profile <- sweep(profile, MARGIN = 2, STATS = colSums(profile), FUN = `/`)
  x <- log2(profile + 1e-6)
  t(x - rowMeans(x))
}


is_kept <- function(fit) fit[["mass"]] >= 1e-3  # a corner with less mass is counted as lost
