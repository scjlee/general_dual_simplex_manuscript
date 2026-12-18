# Run from the manuscript root using GeneralDualSimplex 0.47.0.
# Variant of figure/fig2/panelC/project.R using set.seed(1000) for Random marginals,
# saving to figure/fig2/panelC_proposed/ so figure/fig2/panelC/ stays untouched.
if (nzchar(Sys.getenv("GDS_LIB"))) .libPaths(c(Sys.getenv("GDS_LIB"), .libPaths()))
suppressPackageStartupMessages({
  library(data.table)
  library(GeneralDualSimplex)
})
source("figure/fig1/simulation_helpers.R")

read_seed_one <- function(archive) {
  saved <- readRDS(archive)
  run <- saved[SEED == 1 & NOISE == "none" & NOISE_LEVEL == "0" & MARGINAL == "expression"]
  packed <- run$result[[1L]]
  list(V = as.matrix(GetData(unpack_simulation_dso(packed), "active")),
       version = packed$package_version,
       vertices = packed$state$misc$true_vertices)
}

project_marginals <- function(input, out) {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  V <- input$V
  m <- nrow(V)
  n <- ncol(V)
  k <- 3L
  pure_rows <- paste0("pure_feature", seq_len(k))
  pure_cols <- paste0("pure_sample", seq_len(k))
  W <- V[, pure_cols]
  H <- sweep(V[pure_rows, ], 1L, diag(W[pure_rows, ]), "/")
  normalize <- function(x) x / sum(x)

  set.seed(1000)
  targets <- list(
    Uniform = list(r = rep(1 / m, m), c = rep(1 / n, n)),
    Expression = list(r = normalize(rowSums(V)), c = normalize(colSums(V))),
    Random = list(r = normalize(runif(m, min = 0.1, max = 1.1)),
                  c = normalize(runif(n, min = 0.1, max = 1.1)))
  )
  # Build each CA coordinate system independently. Orient the axes to agree
  # with Expression on the same feature points, resolving SVD sign ambiguity.
  fits <- lapply(names(targets), function(choice) {
    target <- targets[[choice]]
    if (choice == "Expression") {
      a <- rep(1 / sum(V), m)
      b <- rep(1, n)
    } else {
      sk <- GeneralDualSimplex:::sinkhorn_prescribed(V, target$r, target$c)
      a <- sk$u
      b <- sk$v
    }
    Vt <- sweep(a * V, 2L, b, "*")
    r <- rowSums(Vt)
    c <- colSums(Vt)
    Z <- sweep(Vt / sqrt(r), 2L, sqrt(c), "/")
    sv <- svd(Z, nu = k, nv = k)
    phi_t <- sv$u / sqrt(r)
    psi_t <- sv$v / sqrt(c)
    orientation <- sign(sum(phi_t[, 1L]))
    phi_t[, 1L] <- orientation * phi_t[, 1L]
    psi_t[, 1L] <- orientation * psi_t[, 1L]
    feature <- (Vt / r) %*% psi_t
    sample <- crossprod(sweep(Vt, 2L, c, "/"), phi_t)
    X <- feature[pure_rows, ]
    Omega <- t(sample[pure_cols, ])
    M <- colSums(a * W) * drop(H %*% b)
    cat(sprintf("%s: target sums %.16g %.16g, max relative marginal error %.3g, max |link residual| = %.3g, sigma4 %.3g\n",
                choice, sum(target$r), sum(target$c),
                max(abs(r / target$r - 1), abs(c / target$c - 1)),
                max(abs(Omega %*% (M * X) - diag(sv$d[seq_len(k)]))), sv$d[k + 1L]))
    list(feature = feature, sample = sample)
  })
  names(fits) <- names(targets)

  reference <- fits$Expression$feature[, 2:3]
  coordinates <- lapply(names(fits), function(choice) {
    fit <- fits[[choice]]
    signs <- sign(colSums(fit$feature[, 2:3] * reference))
    points <- function(space, values, vertices) {
      values <- sweep(values[, 2:3], 2L, signs, "*")
      data.table(marginal = choice, simplex = space,
                 type = c(rep("point", nrow(values)), rep("vertex", length(vertices))),
                 id = c(rownames(values), vertices),
                 dim2 = c(values[, 1L], values[vertices, 1L]),
                 dim3 = c(values[, 2L], values[vertices, 2L]))
    }
    rbind(points("feature", fit$feature, pure_rows), points("sample", fit$sample, pure_cols))
  })
  marginal_rows <- lapply(names(targets), function(choice) {
    data.table(marginal = choice, axis = rep(c("r", "c"), c(m, n)),
               id = c(rownames(V), colnames(V)), target = unlist(targets[[choice]], use.names = FALSE))
  })
  expected <- cbind(input$vertices$X, t(input$vertices$Omega))
  drawn <- cbind(fits$Expression$feature[pure_rows, ], fits$Expression$sample[pure_cols, ])
  error <- min(vapply(list(c(1, 1), c(1, -1), c(-1, 1), c(-1, -1)), function(signs) {
    max(abs(sweep(drawn, 2L, rep(c(1, signs), 2), "*") - expected))
  }, numeric(1)))
  cat(sprintf("V: %d x %d; max |V - WH| = %.3g; min H = %.3g; Expression vertices vs archive (up to sign): %.3g\n",
              m, n, max(abs(V - W %*% H)), min(H), error))
  fwrite(rbindlist(coordinates), file.path(out, "coordinates.csv"))
  fwrite(rbindlist(marginal_rows), file.path(out, "marginals.csv"))
}

if (sys.nframe() == 0L) {
  archive <- "/data/k3_simulation_balanced-population.rds"
  out <- "figure/fig2/panelC_proposed"
  input <- read_seed_one(archive)
  project_marginals(input, out)
  package_git <- function(...) system2("git", c("-C", "../general_dual_simplex", ...), stdout = TRUE)
  writeLines(c(
    paste("Package checkout:", package_git("rev-parse", "HEAD")),
    "git status --porcelain R src:", package_git("status", "--porcelain", "R", "src"),
    paste("Loaded GeneralDualSimplex:", packageVersion("GeneralDualSimplex")),
    paste("Loaded archive-reader and sinkhorn_prescribed build commit:", Sys.getenv("GDS_BUILD_COMMIT", unset = "unrecorded")),
    paste("Archive package version:", input$version),
    "Supplied archive (generating commit unknown), SHA-256:",
    system2("sha256sum", archive, stdout = TRUE),
    "Archive selection: K=3, SEED=1, NOISE=none, NOISE_LEVEL=0, MARGINAL=expression",
    "Random marginal seed: 1000",
    paste("R version:", getRversion()), paste("R RNG:", paste(RNGkind(), collapse = ", "))
  ), file.path(out, "package_commit.txt"))
}
