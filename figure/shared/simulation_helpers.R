# Requires magrittr and  GeneralDualSimplex. Does not change scaling, fitting, or evaluation.

library(magrittr)


# --- helpers -----
whiten <- function(A, scaling) {
  Matrix::colScale(Matrix::rowScale(A, 1 / sqrt(scaling$r)), 1 / sqrt(scaling$c))
}

# --- visualization -----

# Add simplex edges to an existing GSVD DualPlot, using the same plotted dims.
# vertices is the list saved by save_projected_truth(): X and Omega matrices.
add_true_vertices <- function(plot, vertices, dims = 2:3, colour = "black",
                              linetype = "dashed", linewidth = 0.4) {
  dims <- paste0("dim", dims)
  edge_layer <- function(coordinates) {
    pairs <- utils::combn(seq_len(nrow(coordinates)), 2L)
    edges <- data.frame(
      x = coordinates[pairs[1L, ], 1L],
      y = coordinates[pairs[1L, ], 2L],
      xend = coordinates[pairs[2L, ], 1L],
      yend = coordinates[pairs[2L, ], 2L]
    )
    ggplot2::geom_segment(
      data = edges, ggplot2::aes(x = x, y = y, xend = xend, yend = yend),
      inherit.aes = FALSE, show.legend = FALSE,
      colour = colour, linetype = linetype, linewidth = linewidth
    )
  }
  
  # DualPlot puts features (Psi) on the left and samples (Phi) on the right.
  plot[[1L]] <- plot[[1L]] + edge_layer(vertices$X[, dims, drop = FALSE])
  plot[[2L]] <- plot[[2L]] + edge_layer(t(vertices$Omega[dims, , drop = FALSE]))
  plot
}


# --- metrics -----
column_entropy <- function(M) {
  M %<>% sweep(2, 1 / colSums(.), `*`)
  
  apply(
    M,
    MARGIN = 2,
    FUN = function(col) {
      col <- col[col > 0]
      -sum(col * log2(col))
    }
  )
  
}

prepare_simulation_stats <- function(dso, A, S) {
  if (!identical(dimnames(S), dimnames(A))) {
    S <- S[rownames(A), colnames(A), drop = FALSE]
  }
  
  noise <- A - S
  scaling <- dso@scaling
  rows <- names(scaling$a)
  columns <- names(scaling$b)
  
  A_scaled <- scaling$scale(A[rows, columns, drop = FALSE])
  S_scaled <- scaling$scale(S[rows, columns, drop = FALSE])
  noise_scaled <- scaling$scale(noise[rows, columns, drop = FALSE])
  
  list(
    raw = list(signal = S, noise = noise),
    scaled = list(
      observed = A_scaled,
      signal = S_scaled,
      noise = noise_scaled
    ),
    biwhitened = list(
      observed = whiten(A_scaled, scaling),
      signal = whiten(S_scaled, scaling),
      noise = whiten(noise_scaled, scaling)
    )
  )
}

calculate_all_extra_stats <- function(
    dso, A, S, margin = c("row", "column"), raw_stats = NULL,
    matrices = prepare_simulation_stats(dso, A, S)
) {
  margin <- match.arg(margin)
  axis <- paste0(margin, "s")
  ids <- if (margin == "row") rownames(A) else colnames(A)
  stat_names <- c("var", "total", "mean")
  
  get_stats <- function(x) {
    GeneralDualSimplex::CalculateMatrixStats(
      x, margin = axis, stats = stat_names
    )[[axis]]
  }
  
  align <- function(x) {
    out <- x[match(ids, rownames(x)), , drop = FALSE]
    rownames(out) <- ids
    out
  }
  
  stage_stats <- function(stage, observed, prefix = "") {
    signal <- get_stats(stage$signal)
    noise <- get_stats(stage$noise)
    covariance <- (observed$var - signal$var - noise$var) / 2
    
    names(signal) <- paste0(prefix, "signal_", names(signal))
    names(noise) <- paste0(prefix, "noise_", names(noise))
    names(observed) <- paste0(prefix, names(observed))
    split <- cbind(signal, noise)
    split[[paste0(prefix, "cov")]] <- covariance
    
    list(observed = align(observed), split = align(split))
  }
  
  raw_observed <- if (is.null(raw_stats)) {
    get_stats(A)
  } else {
    align(raw_stats[[margin]][stat_names])
  }
  
  raw <- stage_stats(matrices$raw, raw_observed)
  raw$observed$rank <- order(order(raw$observed$total, decreasing = TRUE))
  
  scaled <- stage_stats(
    matrices$scaled, get_stats(matrices$scaled$observed), "scaled_"
  )
  biwhitened <- stage_stats(
    matrices$biwhitened, get_stats(matrices$biwhitened$observed), "biwhitened_"
  )
  
  truth <- dso@misc$ground_truth
  if (margin == "row") {
    W <- as.matrix(truth$W[ids, , drop = FALSE])
    metadata <- data.frame(
      scaling = dso@scaling$a[ids],
      entropy = column_entropy(t(W)),
      type = factor(
        ifelse(grepl("marker", ids), "marker", "background"),
        levels = c("marker", "background")
      ),
      marker = factor(
        sub("\\.\\d+$", "", ids),
        levels = paste0("marker", seq_len(ncol(W)))
      ),
      row.names = ids
    )
  } else {
    metadata <- data.frame(
      scaling = dso@scaling$b[ids],
      entropy = column_entropy(as.matrix(truth$H[, ids, drop = FALSE])),
      row.names = ids
    )
  }
  
  cbind(
    metadata,
    raw$observed, scaled$observed, biwhitened$observed,
    raw$split, scaled$split, biwhitened$split
  )
}


# --- reduce footprint -----

save_projected_truth <- function(dso, ground_truth,
                                 dims = seq_len(nrow(ground_truth$H))) {
  W <- ground_truth$W[colnames(dso@projection$Phi), , drop = FALSE]
  H <- ground_truth$H[, colnames(dso@projection$Psi), drop = FALSE]

  # Normalize the true profiles using THIS run's fitted scaling weights.
  W_tilde <- sweep(W, 1L, dso@scaling$a, "*")
  W_tilde <- sweep(W_tilde, 2L, colSums(W_tilde), "/")
  H_tilde <- sweep(H, 2L, dso@scaling$b, "*")
  H_tilde <- sweep(H_tilde, 1L, rowSums(H_tilde), "/")

  dso@misc$true_vertices <- list(
    Omega = dso@projection$Phi[dims, , drop = FALSE] %*% W_tilde,
    X = H_tilde %*% t(dso@projection$Psi[dims, , drop = FALSE]),
    dims = dims,
    scaling_id = dso@scaling$id,
    projection_id = dso@projection$id
  )
  dso
}


# --- save -----

# Use keep_history = FALSE only for final analysis objects: trajectories and
# warm starts are then unavailable. Factors, evaluation, and raw endpoints stay.
pack_simulation_dso <- function(dso, keep_history = TRUE) {
  state <- stats::setNames(
    lapply(methods::slotNames(dso), function(name) methods::slot(dso, name)),
    methods::slotNames(dso)
  )

  # R6 methods carry environments into RDS. Store only constructor inputs;
  # unpack_simulation_dso restores the public classes from the installed package.
  if (!is.null(dso@scaling)) {
    fields <- c("a", "b", "r", "c", "type", "params", "sinkhorn", "parent")
    state$scaling <- stats::setNames(
      lapply(fields, function(name) dso@scaling[[name]]), fields
    )
    # The constructor takes the original Sinkhorn application weights as an attribute.
    if (!is.null(state$scaling$sinkhorn)) {
      attr(state$scaling$sinkhorn, "application_weights") <-
        dso@scaling$.__enclos_env__$private$.application_weights
    }
  }
  if (!is.null(dso@projection)) {
    fields <- c("Phi", "sigma", "Psi", "r", "c", "k", "method", "seed", "parent")
    state$projection <- stats::setNames(
      lapply(fields, function(name) dso@projection[[name]]), fields
    )
  }

  if (!keep_history && !is.null(state$optimization)) {
    state$optimization@history <- state$optimization@history[FALSE, , drop = FALSE]
    for (name in c("history", "X_tilde_history", "Q_history")) {
      state$optimization@raw[[name]] <- NULL
    }
    state$misc$storage$history_removed <- TRUE
  }

  list(
    package_version = as.character(utils::packageVersion("GeneralDualSimplex")),
    state = state
  )
}

unpack_simulation_dso <- function(packed) {
  state <- packed$state
  if (!is.null(state$scaling)) {
    state$scaling <- do.call(GeneralDualSimplex::DSScaling$new, state$scaling)
  }
  if (!is.null(state$projection)) {
    state$projection <- do.call(GeneralDualSimplex::DSProjection$new, state$projection)
  }
  do.call(methods::new, c(list(Class = "DualSimplexObject"), state))
}

# These archive a base data.frame and replace only its result list-column.
save_simulation_rds <- function(experiments, file, compress = "gzip", keep_history = F) {
  saved <- data.table::copy(experiments)
  saved[["result"]] <- lapply(saved[["result"]], pack_simulation_dso, keep_history = keep_history)
  saveRDS(saved, file, compress = compress, version = 3)
  invisible(file)
}

read_simulation_rds <- function(file) {
  saved <- readRDS(file)
  saved[["result"]] <- lapply(saved[["result"]], unpack_simulation_dso)
  saved
}
