# Shared helper functions for TCGA-BRCA exploratory GDS analysis (2026-12-26).
# Mirrors analysis/tcga-hnsc/shared/hnsc_functions.R and 261225/261226 HNSC filters.

library(data.table)
library(Matrix)
library(parallel)
library(GeneralDualSimplex)

gene_regex_filter <- function(gnames, invert = TRUE, ignore.case = TRUE) {
  regexs <- list(
    "^LOC\\d+",
    "^C\\w+orf\\d+",
    "orf",
    "^SNOR.+",
    "^LINC\\d+",
    "^AC\\d+\\.\\d+",
    "^AF\\d+\\.\\d+",
    "^AL\\d+\\.\\d+",
    "^AP\\d+\\.\\d+",
    "^FP\\d+\\.\\d+",
    "-AS\\d$",
    "^MT-.+",
    "^(MRPL|MRPS).+",
    ".+rRNA$",
    "^(RPL|RPS).+",
    "^IG[H|K|L]",
    "^TRA[V|J|C]",
    "^TRB[V|D|J|C]"
  )
  keep <- "^RPS6K|^MORF4|^IGHMBP2$|^IGLON5$"
  matched <- unique(unlist(lapply(
    regexs,
    function(pat) grep(pat, gnames, ignore.case = ignore.case, value = TRUE)
  )))
  matched <- grep(keep, matched, invert = TRUE, value = TRUE)
  if (invert) setdiff(gnames, matched) else matched
}

project_expression <- function(expr_mtx, type, k) {
  expr_mtx <- expr_mtx[rowSums(expr_mtx > 0) >= 5, , drop = FALSE]
  scaling <- ScaleDSO(expr_mtx, type = type, max_iterations = 5000L, tolerance = 1e-8)
  scaled <- as.matrix(scaling$scale(expr_mtx))
  projection <- FindProjection(scaled, k = k, method = "irlba")
  standardized <- sweep(scaled / sqrt(projection$r), MARGIN = 2, STATS = sqrt(projection$c), FUN = `/`)
  list(
    a = setNames(scaling$a, rownames(expr_mtx)),
    b = setNames(scaling$b, colnames(expr_mtx)),
    projection = projection,
    inertia = sum(standardized^2) - 1
  )
}

get_gene_distances <- function(x, type, k) {
  proj_obj <- project_expression(x, type = type, k = k)
  projection <- proj_obj$projection
  genes_used <- names(proj_obj$a)
  x_used <- x[genes_used, , drop = FALSE]
  scaling <- ScaleDSO(x_used, type = type, max_iterations = 5000L, tolerance = 1e-8)
  Z <- sweep(as.matrix(scaling$scale(x_used)) / sqrt(projection$r), MARGIN = 2, STATS = sqrt(projection$c), FUN = `/`)
  zero_sq <- colSums((projection$sigma[2:k] * projection$Phi[2:k, , drop = FALSE])^2)
  data.table(
    name = genes_used,
    zero_distance = sqrt(zero_sq),
    plane_distance = sqrt(pmax(rowSums(Z^2) / projection$r - 1 - zero_sq, 0)),
    largest_part = apply(sweep(projection$Phi[2:k, , drop = FALSE]^2, MARGIN = 2, STATS = projection$r, FUN = `*`), 2, max),
    row_share = projection$r
  )
}

get_sample_outliers <- function(proj_obj, k) {
  p <- proj_obj$projection
  part <- sweep(p$Psi[2:k, , drop = FALSE]^2, MARGIN = 2, STATS = p$c, FUN = `*`)
  data.table(
    sample = colnames(p$Psi),
    max_axis_part = apply(part, 2, max),
    which_axis = apply(part, 2, which.max) + 1L,
    col_share = p$c
  )[order(-max_axis_part)]
}

distance_filter <- function(x, type, k, q = 0.999) {
  dt <- get_gene_distances(x, type = type, k = k)
  dt[zero_distance <= quantile(zero_distance, q) & plane_distance <= quantile(plane_distance, q), name]
}

select_x_start <- function(projection, k, seed, max_draws = 1000) {
  set.seed(seed)
  sigma <- projection$sigma[1:k]
  points <- sigma * projection$Phi[1:k, , drop = FALSE]
  rays <- sweep(points, MARGIN = 2, STATS = colSums(points * rowMeans(points)), FUN = `/`)

  best <- list(mass = -Inf)
  for (draw in seq_len(max_draws)) {
    chosen <- integer(k)
    basis <- matrix(0, k, k)
    basis[k, 1] <- 1
    for (i in seq_len(k)) {
      direction <- runif(k)
      direction <- direction - basis %*% MASS::ginv(basis) %*% direction
      chosen[[i]] <- which.max(abs(crossprod(direction, rays)))
      basis[, i] <- rays[, chosen[[i]]]
    }
    X <- t(points[, chosen, drop = FALSE])
    if (rcond(X) < 1e-12) next
    mass <- solve(t(X), c(1, rep(0, k - 1)))
    if (min(mass) > min(best[["mass"]])) best <- list(X = X, mass = mass)
    if (all(mass > 0)) break
  }

  Omega <- diag(sigma) %*% solve(best[["mass"]] * best[["X"]])
  list(
    Omega_prime = Omega[-1, , drop = FALSE],
    X_prime = best[["X"]][, -1, drop = FALSE],
    M = diag(best[["mass"]])
  )
}

fit_corners <- function(projection, k, seed) {
  t0 <- Sys.time()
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
      Omega_prime = strong@raw$Omega[-1, , drop = FALSE],
      X_prime = strong@raw$X[, -1, drop = FALSE],
      M = strong@raw$M
    ),
    k = k,
    max_iter = 20000L,
    hinge_weights = list(W = 0.01, H = 0.01),
    step_init = list(Omega = 0.001, X = 0.001)
  )

  list(
    Omega = weak@solution$Omega,
    X = weak@solution$X,
    mass = diag(weak@solution$M),
    W_tilde = weak@solution$W_tilde,
    H_tilde = weak@solution$H_tilde,
    loss = weak@loss,
    link_error = weak@link_error,
    iterations = weak@iterations,
    stop_reason = weak@stop_reason,
    seconds = as.numeric(difftime(Sys.time(), t0, units = "secs")),
    history = as.data.table(weak@history)[metric == "total_loss" & iteration %% 500 == 0]
  )
}

get_share <- function(fit) {
  share <- fit[["mass"]] * fit[["H_tilde"]]
  share <- sweep(share, MARGIN = 2, STATS = colSums(share), FUN = `/`)
  rownames(share) <- seq_len(nrow(share))
  share
}

get_profile <- function(fit, a) {
  profile <- pmax(fit[["W_tilde"]] / a, 0)
  profile <- sweep(profile, MARGIN = 2, STATS = colSums(profile), FUN = `/`)
  colnames(profile) <- seq_len(ncol(profile))
  profile
}

get_fold_change <- function(profile) {
  sapply(
    colnames(profile),
    function(j) log2((profile[, j] + 1e-7) / (apply(profile[, setdiff(colnames(profile), j), drop = FALSE], 1, max) + 1e-7))
  )
}

is_kept <- function(fit) fit[["mass"]] >= 1e-3

count_ray <- function(points, corners) {
  # points: m x (k-1) matrix of dims 2..k; corners: k_kept x (k-1) matrix
  p_norm <- sqrt(rowSums(points^2))
  c_norm <- sqrt(rowSums(corners^2))
  cosine <- tcrossprod(points / pmax(p_norm, 1e-12), corners / pmax(c_norm, 1e-12))
  way_out <- sweep(tcrossprod(points, corners), MARGIN = 2, STATS = pmax(rowSums(corners^2), 1e-12), FUN = `/`)
  colSums(cosine > 0.8 & way_out > 0.5)
}

match_corners <- function(x, ref, method = "spearman") {
  similarity <- suppressWarnings(cor(t(x), t(ref), method = method))
  similarity[is.na(similarity)] <- 0
  matched <- data.table(corner = seq_len(nrow(x)), match = NA_integer_, r = NA_real_)
  for (i in seq_len(min(dim(similarity)))) {
    top <- which(similarity == max(similarity), arr.ind = TRUE)[1, ]
    matched[["match"]][top[[1]]] <- top[[2]]
    matched[["r"]][top[[1]]] <- similarity[top[[1]], top[[2]]]
    similarity[top[[1]], ] <- -Inf
    similarity[, top[[2]]] <- -Inf
  }
  matched
}

auc_wilcox <- function(score, flag) {
  ok <- !is.na(score) & !is.na(flag)
  score <- score[ok]
  flag <- as.logical(flag[ok])
  n1 <- sum(flag)
  n0 <- sum(!flag)
  if (n1 < 3 || n0 < 3) return(NA_real_)
  (sum(rank(score)[flag]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
