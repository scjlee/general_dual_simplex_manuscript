# Shared helpers. Run every script from the repository root with OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1.
suppressMessages({library(GeneralDualSimplex); library(data.table); library(parallel)})
res <- "out/figures/fig4A"; out <- "out/figures/fig4A"; TY <- c("uniform", "expression", "Landa")
project <- function(Y, type, k) { sc <- ScaleDSO(Y, type = type, max_iterations = 20000L, tolerance = 1e-8); Z <- sc$scale(Y); p <- FindProjection(Z, k = min(dim(Y)), method = "svd")
  list(a = sc$a, b = sc$b, sigma = p$sigma, conv = if (is.null(sc$sinkhorn)) TRUE else sc$sinkhorn$converged, p = p, k = k) }
# orthonormal basis (n x k) of the space every estimate of H lies in, as in EvaluateBenchmark
h_space <- function(q, s = 1, k = q$k) qr.Q(qr(t(q$p$Psi[1:k, ]) * (q$p$c / q$b) / s))   # s: sample size factors, removed from the space
# share of each true proportion's variance that the space explains, chance-adjusted: k of n dimensions explain k/n of a random vector
subspace_r2 <- function(Q, H) { n <- ncol(H); k <- ncol(Q); rss <- rowSums((H - (H %*% Q) %*% t(Q))^2); tss <- rowSums((H - rowMeans(H))^2); cbind(raw = 1 - rss / tss, adj = 1 - (rss / (n - k)) / (tss / (n - 1))) }
best_perm <- function(S) apply(lpSolve::lp.assign(t(S), "max")$solution, 1, which.max)    # S: estimate x truth (square); estimate index per truth column
norm_cols <- function(A) sweep(A, 2, colSums(A), "/")
mm <- function(x) (x - min(x)) / (max(x) - min(x))
# published scores: match by |r| of raw rows over the non-cancer truth (one estimate left over), renormalise the matched rows, then r^2 and min-max RMSE
score_paper <- function(E, H) { Tn <- H[rownames(H) != "cancer", ]; E <- pmax(E, 0); S <- suppressWarnings(abs(cor(t(E), t(Tn)))); S[is.na(S)] <- 0; S <- cbind(S, extra = 0); o <- best_perm(S)[seq_len(nrow(Tn))]
  A <- norm_cols(E[o, ]); A[!is.finite(A)] <- 0; B <- norm_cols(Tn); r <- suppressWarnings(sapply(seq_len(nrow(B)), function(i) cor(A[i, ], B[i, ]))); r[is.na(r)] <- 0
  data.table(cell = rownames(Tn), r = r, loss = 1 - r^2, rmse_mm = sapply(seq_len(nrow(B)), function(i) if (sd(A[i, ]) == 0) NA else sqrt(mean((mm(A[i, ]) - mm(B[i, ]))^2)))) }
# stricter scores: every component incl. cancer, matched by squared error, H in RNA shares
score_full <- function(E, H) { A <- norm_cols(pmax(E, 0)); A[!is.finite(A)] <- 0; S <- -outer(seq_len(nrow(H)), seq_len(nrow(H)), Vectorize(function(i, j) sum((A[i, ] - H[j, ])^2))); o <- best_perm(S - min(S)); A <- A[o, ]
  r <- suppressWarnings(sapply(seq_len(nrow(H)), function(i) cor(A[i, ], H[i, ]))); r[is.na(r)] <- 0; data.table(cell = rownames(H), r_full = r, rmse = sqrt(rowMeans((A - H)^2))) }
fit <- function(q, seed, k = q$k, max_iter = 15000L) { o <- FindSolution(q$p, solver = "positivity", k = k, init = "random_invertible", seed = seed, max_iter = max_iter); s <- o@solution
  list(loss = o@loss, stop = o@stop_reason, W = s$W_tilde / q$a, H = sweep(s$H_tilde * diag(s$M), 2, q$b, "/"), m = diag(s$M)) }
# A solution fixes each row of H up to one weight. Three choices (added after review: the first scoring kept the component mass of the scaled space, which is none of these):
#   rna: profiles in W sum to 1 over the retained genes, so H is in RNA shares; H then reproduces the column totals of the fitted matrix, which determines the weights exactly
#   ls:  columns of H sum to 1 in the least-squares sense after division by the sample size factor s (GetFactors(type = "deconvolution"))
# H may carry any positive row scaling on input.
calibrate <- function(H, q, how, s = 1) { b <- q$b; Ht <- sweep(H, 2, b, "*"); Ht <- Ht / rowSums(Ht); k <- nrow(H); p <- q$p
  if (how == "rna") { t <- as.vector(crossprod(as.vector(p$Phi[1:k, ] %*% (p$r / q$a)) * p$sigma[1:k], p$Psi[1:k, ])) * p$c; g <- qr.coef(qr(t(Ht)), t) } else g <- qr.coef(qr(t(Ht) / (b * s)), rep(1, ncol(H)))
  list(H = sweep(Ht * g, 2, b, "/"), g = g) }
# correlation that needs no component weights: rows of H divided by s, matched by |r|
score_free <- function(E, H, s) { Tn <- H[rownames(H) != "cancer", ]; E <- sweep(E, 2, s, "/"); S <- suppressWarnings(cor(t(E), t(Tn))); S[is.na(S)] <- 0; o <- best_perm(cbind(abs(S), 0))[seq_len(nrow(Tn))]; data.table(cell = rownames(Tn), r_free = S[cbind(o, seq_len(nrow(Tn)))]) }
