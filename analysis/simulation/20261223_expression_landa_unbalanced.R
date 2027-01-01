# Do stronger markers or unbalanced components separate Expression from Landa scaling? Exploratory; run from the repo root.
suppressPackageStartupMessages({library(GeneralDualSimplex); library(data.table)})
ab <- list(meanlog = c(1.5, 3.5), sdlog = c(2, 1), weight = c(.65, .35))   # manuscript generator
k <- 3; n <- 500
make <- function(fold, content, design) {
  nm <- c(few = 50, many = 500)[[content]]; nb <- c(few = 2000, many = 500)[[content]]
  size  <- if (design %in% c("RNA content", "all")) c(1, 3, 10) else rep(1, k)
  alpha <- if (design %in% c("abundance", "all")) c(1.6, .6, .2) else rep(.8, k)
  s <- GenerateMixture2(n_sample = n, n_component = k, n_marker = nm, n_background = nb,
    marker_fold = c(2.5, 10) * fold, marker_abundance = ab, background_abundance = ab,
    cell_size = size, alpha = alpha, spread_sd = .3, ceiling_quantile = .95)
  W <- s$W; H <- s$H
  if (design %in% c("marker number", "all")) {                             # keep 100%, 30%, 10%
    id <- rep(1:k, each = nm); W <- W[c(which(ave(id, id, FUN = seq_along) <= nm * c(1, .3, .1)[id]), k * nm + 1:nb), ]
  }
  list(W = W, H = H)
}
proj <- function(V, type) { d <- FindProjection(ScaleDSO(CreateDSO(V), type, tolerance = 1e-9, max_iterations = 20000L), k = k)
  p <- d@projection; s <- d@scaling
  list(wr = log(s$a) - .5 * log(p$r), wc = log(s$b) - .5 * log(p$c), r = p$r, c = p$c,
       f = p$Phi, h = p$Psi, S = t(p$Phi) * sqrt(p$r),
       Wsp = qr.Q(qr(t(p$Phi) * (p$r / s$a))), Hsp = qr.Q(qr(t(p$Psi) * (p$c / s$b)))) }
sinmax <- function(A, B) sqrt(max(0, 1 - min(svd(crossprod(A, B))$d)^2))
wdiff <- function(x, y) 100 * (exp(c(sd(x$wr - y$wr), sd(x$wc - y$wc))) - 1)   # spread of weight ratio, %
err <- function(p, W, H) { W <- t(t(W) / colSums(W))
  c(W = sqrt(mean((W - p$Wsp %*% crossprod(p$Wsp, W))^2)), H = sqrt(mean((H - H %*% p$Hsp %*% t(p$Hsp))^2))) }
g <- CJ(fold = c(1, 10, 1000), content = c("few", "many"),
        design = c("balanced", "marker number", "abundance", "RNA content", "all"), seed = 1:5, sorted = FALSE)
res <- g[, { set.seed(seed); s <- make(fold, content, design); V <- s$W %*% s$H
  e <- proj(V, "expression"); l <- proj(V, "Landa"); u <- proj(V, "uniform")
  d <- 1 * sum(rowMeans(V)) / sum(apply(V, 1, var))                        # Poisson depth for SNR 1
  Y <- matrix(rpois(length(V), d * V), nrow(V), dimnames = dimnames(V)); keep <- rowSums(Y > 0) >= 25  # 5% of samples
  Y <- Y[keep, ]; x <- sapply(c(E = "expression", L = "Landa", U = "uniform"), function(t) tryCatch(err(proj(Y, t), s$W[keep, ], s$H), error = function(e) c(W = NA_real_, H = NA_real_)))
  .(rowL = wdiff(l, e)[1], colL = wdiff(l, e)[2], rowU = wdiff(u, e)[1], colU = wdiff(u, e)[2],
    sinL = sinmax(l$S, e$S), sinU = sinmax(u$S, e$S),
    H_E = x["H", "E"], H_L = x["H", "L"], H_U = x["H", "U"], W_E = x["W", "E"], W_L = x["W", "L"], W_U = x["W", "U"])
}, by = .(fold, content, design, seed)]
fwrite(res, "out/simulation/20261223_expression_landa_unbalanced.csv")
print(res[, .(rowL = median(rowL), rowU = median(rowU), colL = median(colL), sinL = median(sinL), sinU = median(sinU),
  H_LvsE = median(100 * (H_L / H_E - 1), na.rm = TRUE), H_UvsE = median(100 * (H_U / H_E - 1), na.rm = TRUE),
  W_LvsE = median(100 * (W_L / W_E - 1), na.rm = TRUE), W_UvsE = median(100 * (W_U / W_E - 1), na.rm = TRUE), Lwins_H = sum(H_L < H_E, na.rm = TRUE), fail = sum(is.na(H_L))),
  by = .(content, design, fold)][order(content, design, fold)], digits = 3, nrows = 99)

# Exact case: equal blocks give identical scalings at any marker strength; unequal blocks do not
gap <- function(V) { f <- function(t) { d <- ScaleDSO(CreateDSO(V), t, tolerance = 1e-12, max_iterations = 1e5L); V2 <- as.matrix(d@scaling$scale(V)); V2/sqrt(outer(rowSums(V2), colSums(V2))) }
  max(abs(f("Landa")/f("expression") - 1)) }
nm <- function(V) { dimnames(V) <- list(paste0("g", 1:nrow(V)), paste0("s", 1:ncol(V))); V }
block <- function(m, n, off) { W <- matrix(off, sum(m), 3); W[cbind(1:sum(m), rep(1:3, m))] <- 1; H <- matrix(off, 3, sum(n)); H[cbind(rep(1:3, n), 1:sum(n))] <- 1; nm(W %*% H) }
for (off in c(.5, .1, .001)) cat(sprintf("off-target %5.3f  equal blocks %.1e | markers 100/30/10 %.3f | markers and samples 100/30/10 %.3f\n", off, gap(block(c(50,50,50), c(50,50,50), off)), gap(block(c(100,30,10), c(50,50,50), off)), gap(block(c(100,30,10), c(100,30,10), off))))
