# One coordinate-descent fit; a setting is a list of stages, each continuing from the last.
st <- function(h, sX, sO, n) list(hinge_weights = list(W = h, H = h), step_init = list(Omega = sO, X = sX), max_iter = n)
SET <- list(default = list(st(.5, .01, .01, 20000L)), kleverov = list(st(1, .001, .1, 650L), st(.01, .001, .001, 20000L)), h0.1 = list(st(.1, .001, .001, 20000L)), h0.01 = list(st(.01, .001, .001, 20000L)), h0.001 = list(st(.001, .001, .001, 20000L)))
neg_share <- function(A) sum(pmax(-A, 0)) / sum(abs(A))
# Port of upstream select_x + set_solution_from_x (artyomovlab/dualsimplex 089c982): extreme genes along random directions as X,
# then m and Omega from the link. A starting point only. Redrawn (up to 1000 times) until every mass is positive;
# if none is, the draw with the largest smallest mass is used, as upstream would, and `valid` is FALSE.
select_x <- function(p, k, seed) { set.seed(seed); x <- p$sigma[1:k] * p$Phi[1:k, ]; y <- sweep(x, 2, colSums(x * rowMeans(x)), "/")
  for (tries in 1:1000) { A <- matrix(0, k, k); A[k, 1] <- 1; id <- integer(k); for (i in 1:k) { w <- runif(k); f <- w - A %*% MASS::ginv(A) %*% w; id[i] <- which.max(abs(crossprod(f / sqrt(sum(f^2)), y))); A[, i] <- y[, id[i]] }
    X <- t(x[, id]); if (rcond(X) < 1e-12) next; m <- solve(t(X), c(1, rep(0, k - 1))); if (tries == 1 || !exists("bm", inherits = FALSE) || min(m) > min(bm)) { bm <- m; bX <- X; bid <- id }; if (all(m > 0)) break }
  m <- bm; X <- bX; id <- bid; Om <- diag(p$sigma[1:k]) %*% solve(m * X); list(init = list(Omega_prime = Om[-1, ], X_prime = X[, -1], M = diag(m)), tries = tries, valid = all(m > 0), genes = colnames(p$Phi)[id]) }
cd <- function(p, k, seed, setting, start = "select_x") { t0 <- Sys.time(); if (start == "select_x") { u <- select_x(p, k, seed); init <- u$init; tries <- u$tries; valid <- u$valid } else { init <- start; tries <- 1L; valid <- TRUE }
  for (z in SET[[setting]]) { o <- do.call(FindSolution, c(list(p, solver = "coordinate_descent", init = init, seed = seed, k = k), z)); init <- list(Omega_prime = o@raw$Omega[-1, ], X_prime = o@raw$X[, -1], M = o@raw$M) }
  s <- o@solution; m <- diag(s$M); H <- s$H_tilde * m; h1 <- function(A) sum(pmax(-A, 0)); dl <- unname(o@raw$loss_components["deconv_loss"])
  list(W = s$W_tilde, H = H, m = m, stat = data.table(tries = tries, valid = valid, sec = as.numeric(difftime(Sys.time(), t0, units = "secs")), dead = sum(m < 1e-3), min_mass = min(m), link = o@link_error, deconv = dl, negW = neg_share(s$W_tilde[, m > 1e-3]), negH = neg_share(H), loss01 = dl + .01 * (h1(s$W_tilde) + h1(s$H_tilde)), iter = o@iterations, stop = o@stop_reason)) }
match_r <- function(A, B) { R <- suppressWarnings(cor(t(A), t(B), method = "s")); R[is.na(R)] <- 0; v <- numeric(0); while (length(R)) { m <- which(R == max(R), arr.ind = TRUE)[1, ]; v <- c(v, R[m[1], m[2]]); R <- R[-m[1], -m[2], drop = FALSE] }; v }
