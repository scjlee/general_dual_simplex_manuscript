# Figure 2D, third example: one arbitrary feasible pair of row and column sums.
# Run from the manuscript root with base R:  Rscript figure/fig2/panelD/project_arbitrary.R
# Input: archived Expression coordinates and sums in panelD/source_panelC/ (copied from commit
# 3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5, backup_20261218/panelC/). They determine the
# exactly rank-3 matrix V / sum(V); no simulation archive is read. No random numbers are used.
# Target sums: row sums are 10 for the 50 simulated markers of component 3 (ids marker3.*) and 1 for
# every other feature; column sums are equal. Each set is then normalized to total 1.
src <- "figure/fig2/panelD/source_panelC"; out <- "figure/fig2/panelD"
k <- 3L; fold <- 10
co <- read.csv(file.path(src, "coordinates.csv")); ma <- read.csv(file.path(src, "marginals.csv"))
coords <- function(choice, space) {
  x <- co[co$marginal == choice & co$simplex == space & co$type == "point", ]
  structure(cbind(1, x$dim2, x$dim3), dimnames = list(x$id, NULL))
}
sums <- function(choice, ax) { x <- ma[ma$marginal == choice & ma$axis == ax, ]; setNames(x$target, x$id) }
norm1 <- function(x) x / sum(x)
F0 <- coords("Expression", "feature"); S0 <- coords("Expression", "sample")
r0 <- sums("Expression", "r"); c0 <- sums("Expression", "c")
stopifnot(identical(rownames(F0), names(r0)), identical(rownames(S0), names(c0)))
# V_ss Psi' = D_r^-1/2 S' Sigma and Phi V_fs = Sigma R D_c^-1/2, so V = D_r F0 Sigma^-1 S0' D_c
Sig2 <- crossprod(F0 * sqrt(r0)); stopifnot(max(abs(Sig2 - diag(diag(Sig2)))) < 1e-12)
V <- (r0 * F0) %*% diag(1 / sqrt(diag(Sig2))) %*% t(S0 * c0)
zero <- abs(V) < 1e-15; V[zero] <- 0     # pure features are absent from the other pure samples
pr <- paste0("pure_feature", 1:k); pc <- paste0("pure_sample", 1:k)
W <- V[, pc]; H <- V[pr, ] / diag(W[pr, ])
stopifnot(min(V) >= 0, sum(zero) == k * (k - 1), max(abs(V - W %*% H)) < 1e-12 * max(V))

project <- function(r, c) {
  b <- rep(1, ncol(V))
  for (it in 1:10000) {                  # Sinkhorn-Knopp to prescribed sums
    a <- r / drop(V %*% b); b <- c / drop(crossprod(V, a))
    if (max(abs(a * drop(V %*% b) / r - 1)) < 1e-13) break
  }
  Vt <- t(t(a * V) * b); r <- rowSums(Vt); c <- colSums(Vt)
  sv <- svd(Vt / sqrt(outer(r, c)), k, k)
  Phi <- sv$u / sqrt(r); Psi <- sv$v / sqrt(c)
  o <- sign(sum(Phi[, 1])); Phi[, 1] <- o * Phi[, 1]; Psi[, 1] <- o * Psi[, 1]
  f <- (Vt / r) %*% Psi; s <- (t(Vt) / c) %*% Phi
  sg <- c(1, sign(colSums(f[, 2:3] * F0[, 2:3])))        # orient axes as in Expression
  f <- t(t(f) * sg); s <- t(t(s) * sg); dimnames(f) <- dimnames(F0); dimnames(s) <- dimnames(S0)
  M <- colSums(a * W) * drop(H %*% b)
  link <- max(abs(t(s[pc, ]) %*% (M * f[pr, ]) - diag(sv$d[1:k])))
  list(f = f, s = s, M = M, d = sv$d, link = link, it = it, r = r, c = c)
}
for (choice in c("Uniform", "Random")) {   # check against the archived projections
  p <- project(sums(choice, "r"), sums(choice, "c"))
  e <- max(abs(p$f - coords(choice, "feature"))[, 2:3], abs(p$s - coords(choice, "sample"))[, 2:3])
  cat(sprintf("%s vs archive: %.2g\n", choice, e)); stopifnot(e < 1e-10)
}
marker <- grepl("^marker3\\.", names(r0)); stopifnot(sum(marker) == 50)
r <- setNames(norm1(ifelse(marker, fold, 1)), names(r0))
c <- setNames(norm1(rep(1, length(c0))), names(c0))
p <- project(r, c); e <- project(r0, c0)
err <- max(abs(p$r / r - 1), abs(p$c / c - 1)); stopifnot(err < 1e-10, p$link < 1e-12)
cat(sprintf("10-fold row sums: %d of %d features; iterations %d; max relative sum error %.2g; link residual %.2g; sigma4 %.2g\n",
            sum(marker), length(r), p$it, err, p$link, p$d[4]))
cat("component totals M: Expression", signif(e$M, 4), "| Arbitrary", signif(p$M, 4), "\n")
cat("coordinate 1 range:", signif(range(p$f[, 1], p$s[, 1]), 12), "\n")
rows <- function(space, x, v) data.frame(marginal = "Arbitrary", simplex = space,
  type = rep(c("point", "vertex"), c(nrow(x), k)), id = c(rownames(x), v),
  dim2 = signif(c(x[, 2], x[v, 2]), 15), dim3 = signif(c(x[, 3], x[v, 3]), 15))
write.csv(rbind(rows("feature", p$f, pr), rows("sample", p$s, pc)), file.path(out, "coordinates_arbitrary.csv"), row.names = FALSE, quote = FALSE)
write.csv(data.frame(marginal = "Arbitrary", axis = rep(c("r", "c"), c(length(r), length(c))),
  id = c(names(r), names(c)), target = signif(c(r, c), 15)), file.path(out, "marginals_arbitrary.csv"), row.names = FALSE, quote = FALSE)
