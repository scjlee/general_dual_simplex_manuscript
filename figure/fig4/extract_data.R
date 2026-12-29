# Figure 4 data: correspondence analysis (CA) and GDS on housetasks. Run from the manuscript root.
suppressPackageStartupMessages(library(GeneralDualSimplex))
out <- "figure/fig4/data"; dir.create(out, showWarnings = FALSE)
# Counts as distributed in factoextra::housetasks (names tidied); still to be checked against the primary source
V <- matrix(c(156,14,2,4, 124,20,5,4, 77,11,7,13, 82,36,15,7, 53,11,1,57, 32,24,4,53, 33,23,9,55,
              12,46,23,15, 10,51,75,3, 13,13,21,66, 8,1,53,77, 0,3,160,2, 0,1,6,153), 13, byrow = TRUE,
  dimnames = list(c("Laundry", "Main meal", "Dinner", "Breakfast", "Tidying", "Dishes", "Shopping", "Official",
                    "Driving", "Finances", "Insurance", "Repairs", "Holidays"), c("Wife", "Alternating", "Husband", "Jointly")))
N <- sum(V); r <- rowSums(V) / N; c <- colSums(V) / N; stopifnot(N == 1744)
E <- N * outer(r, c); P <- (V - E) / sqrt(E)

# Classical CA: SVD of the standardized residuals; principal coordinates
ca <- svd(P / sqrt(N)); inertia <- ca$d[1:3]^2 / sum(ca$d[1:3]^2)
caT <- t(t(ca$u[, 1:2] / sqrt(r)) * ca$d[1:2]); caA <- t(t(ca$v[, 1:2] / sqrt(c)) * ca$d[1:2])
# GDS with Empirical marginals (package option "expression"), k = 3, coordinate descent (as in the simulations and Figure 5); the default of 10,000 updates
# ends before the solver's own stopping rule
d <- FindSolution(FindProjection(ScaleDSO(CreateDSO(V), "expression"), k = 3, method = "svd"),
                  solver = "coordinate_descent", init = "random_invertible", seed = 1, max_iter = 100000L)
stopifnot(d@optimization@converged)
p <- d@projection; s <- d@optimization@solution
gT <- t(p$Phi[1:3, ] * p$sigma[1:3]); gA <- t(p$Psi[1:3, ] * p$sigma[1:3]); X <- as.matrix(s$X); Om <- t(as.matrix(s$Omega))
sg <- sign(colSums(gT[, 2:3] * caT)); caT <- t(t(caT) * sg); caA <- t(t(caA) * sg)      # SVD signs are arbitrary
flip <- c(1, sign(gA["Husband", 2]), sign(gA["Jointly", 3]))                            # Husband right, Jointly up
gT <- t(t(gT) * flip); gA <- t(t(gA) * flip); X <- t(t(X) * flip); Om <- t(t(Om) * flip)
caT <- t(t(caT) * flip[-1]); caA <- t(t(caA) * flip[-1])
gap <- max(abs(gT[, 2:3] - caT), abs(gA[, 2:3] - caA)); stopifnot(gap < 1e-10, max(abs(c(gT[, 1], gA[, 1]) - 1)) < 1e-10)
o <- apply(gA[c("Wife", "Husband", "Jointly"), ], 1, function(a) which.min(colSums((t(Om) - a)^2))); stopifnot(!anyDuplicated(o))
X <- X[o, ]; Om <- Om[o, ]; M <- as.matrix(s$M); M <- if (ncol(M) == 1) M[o] else diag(M)[o]
link <- max(abs(t(Om) %*% diag(M) %*% X - diag(p$sigma[1:3])))                          # this solver fits the link only approximately
stopifnot(abs(link - d@optimization@link_error) < 1e-10)

write.csv(data.frame(task = rep(rownames(V), 4), arrangement = rep(colnames(V), each = 13), count = as.vector(V),
  expected = as.vector(E), residual = as.vector(P)), file.path(out, "counts.csv"), row.names = FALSE, quote = FALSE)
write.csv(data.frame(set = rep(c("task", "arrangement"), c(13, 4)), id = c(names(r), names(c)), sum = c(r, c),
  gds2 = c(gT[, 2], gA[, 2]), gds3 = c(gT[, 3], gA[, 3]), ca2 = c(caT[, 1], caA[, 1]), ca3 = c(caT[, 2], caA[, 2])),
  file.path(out, "coordinates.csv"), row.names = FALSE, quote = FALSE)
write.csv(data.frame(set = rep(c("task", "arrangement"), each = 3), corner = rep(1:3, 2), x = c(X[, 2], Om[, 2]), y = c(X[, 3], Om[, 3])),
  file.path(out, "corners.csv"), row.names = FALSE, quote = FALSE)
cat(sprintf("N = %d; inertia of axes: %s%%; max |GDS - CA| = %.1g\n", as.integer(N), paste(round(100 * inertia, 1), collapse = ", "), gap))
cat(sprintf("coordinate descent: %d updates, loss %.6f, largest link error %.3f\n", d@optimization@iterations, d@optimization@loss, link))
cat("shares of points outside a triangle:\n"); B <- rbind(gT %*% solve(X), gA %*% solve(Om)); print(round(B[apply(B < -1e-3, 1, any), ], 3))
writeLines(c(paste("GeneralDualSimplex", packageVersion("GeneralDualSimplex")), "commit 69f2b577787720e0595f7cd17d2318c22e84a67e"), "figure/fig4/package_commit.txt")
