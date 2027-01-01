data_dir <- path.expand("data/dream_deconv")
tpm <- readRDS(file.path(data_dir, "DREAM_datasets.rds"))
proportions <- readRDS(file.path(data_dir, "DREAM_proportions.rds"))
counts <- as.matrix(read.csv(file.path(data_dir, "DREAM_GSE199324_symbol_counts.csv.gz"),
                             row.names = 1, check.names = FALSE))
coding <- scan(path.expand(paste0("data/kleverov2026/paper_repo/data/",
                                 "gene_annotation_lists/CODING_ENSEMBL.txt")),
               what = character(), quiet = TRUE)

gene_sets <- function(x) {
  genes <- rownames(x)
  mean_tpm <- rowMeans(x)
  expressed <- genes[mean_tpm > 0]
  top <- genes[order(mean_tpm, decreasing = TRUE)]
  list(all = expressed,
       coding_ge_1 = genes[genes %in% coding & mean_tpm >= 1],
       all_ge_0.01 = genes[mean_tpm >= 0.01],
       all_ge_0.1 = genes[mean_tpm >= 0.1],
       all_ge_1 = genes[mean_tpm >= 1],
       all_ge_10 = genes[mean_tpm >= 10],
       minus_top_6 = setdiff(expressed, head(top, 6)),
       minus_top_50 = setdiff(expressed, head(top, 50)),
       minus_top_400 = setdiff(expressed, head(top, 400)))
}

scaled_space <- function(y, k, method) {
  m <- nrow(y)
  n <- ncol(y)
  b <- rep(1, n)
  if (method == "Expression") {
    total <- sum(y)
    a <- rep(1 / total, m)
    r <- rowSums(y) / total
    c <- colSums(y) / total
    steps <- 0L
  } else {
    r <- rep(1 / m, m)
    c <- rep(1 / n, n)
    for (steps in seq_len(10000L)) {
      a <- r / drop(y %*% b)
      b <- c / drop(crossprod(y, a))
      if (max(abs(a * drop(y %*% b) / r - 1)) <= 1e-9) break
    }
  }
  stopifnot(all(is.finite(a) & a > 0), all(is.finite(b) & b > 0))
  scaled <- sweep(y * a, 2, b, "*")
  error <- max(abs(rowSums(scaled) / r - 1), abs(colSums(scaled) / c - 1))
  stopifnot(error <= 1e-8)
  z <- sweep(scaled / sqrt(r), 2, sqrt(c), "/")
  decomposition <- svd(z, nu = 0L, nv = k)
  stopifnot(decomposition$d[k] > 1e-10 * decomposition$d[1])
  list(x = decomposition$v * (sqrt(c) / b), error = error, steps = steps)
}

orthonormal <- function(x) {
  decomposition <- svd(x, nv = 0L)
  decomposition$u[, decomposition$d > 1e-10 * decomposition$d[1], drop = FALSE]
}

center <- function(x) sweep(x, 2, colMeans(x), "-")

score_projection <- function(basis, truth, k) {
  residual <- truth - basis %*% crossprod(basis, truth)
  n <- nrow(truth)
  tss <- colSums(center(truth)^2)
  stopifnot(n > k, all(tss > 0))
  mean(1 - (colSums(residual^2) / (n - k)) / (tss / (n - 1)))
}

run_matrix <- function(full, sets, h, dataset, input) {
  stopifnot(all(is.finite(full) & full >= 0), !anyDuplicated(rownames(full)))
  genes <- rownames(full)
  s <- colSums(full[genes %in% coding & !startsWith(genes, "MT-"), , drop = FALSE])
  stopifnot(all(s > 0))
  truth <- t(h)
  k <- nrow(h)
  truth_centered <- orthonormal(center(truth))
  rows <- list()
  for (gene_set in names(sets)) {
    chosen <- sets[[gene_set]]
    y <- full[intersect(chosen, genes), , drop = FALSE]
    y <- y[rowSums(y) > 0, , drop = FALSE]
    stopifnot(nrow(y) >= k, all(colSums(y) > 0))
    for (method in c("Uniform", "Expression")) {
      fit <- scaled_space(y, k, method)
      x <- fit$x / s
      basis <- orthonormal(x)
      basis_centered <- orthonormal(center(x))
      stopifnot(ncol(basis) == k)
      # The mean squared cosine measures the overlap of the centred subspaces.
      overlap <- sum(crossprod(truth_centered, basis_centered)^2) / ncol(truth_centered)
      rows[[length(rows) + 1L]] <- data.frame(
        dataset = dataset, input = input, gene_set = gene_set, method = method,
        n = ncol(y), k = k, genes_requested = length(chosen), genes_used = nrow(y),
        mean_score = score_projection(basis, truth, k),
        centered_angle_score = overlap,
        score_without_sample_division = score_projection(orthonormal(fit$x), truth, k),
        constant_overlap = sum(colSums(basis)^2) / ncol(y),
        centered_truth_rank = ncol(truth_centered), centered_space_rank = ncol(basis_centered),
        scale_error = fit$error, scale_steps = fit$steps)
    }
  }
  do.call(rbind, rows)
}

in_vitro <- c("DS1", "DS2", "DS3", "DS4")
results <- list()
for (dataset in c(in_vitro, "AA", "AB", "AE", "AF")) {
  x <- as.matrix(tpm[[dataset]])
  samples <- colnames(x)
  stopifnot(setequal(samples, colnames(proportions[[dataset]])))
  h <- proportions[[dataset]][, samples, drop = FALSE]
  h <- rbind(h, cancer = 1 - colSums(h))
  sets <- gene_sets(x)
  results[[paste(dataset, "TPM")]] <- run_matrix(x, sets, h, dataset, "TPM")
  if (dataset %in% in_vitro) {
    full <- counts[, samples, drop = FALSE]
    stopifnot(all(colSums(full) > 0))
    # Equalize library totals on the full matrix before taking gene subsets.
    full <- sweep(full, 2, colSums(full) / 1e6, "/")
    results[[paste(dataset, "counts")]] <- run_matrix(full, sets[c("all", "coding_ge_1")],
                                                      h, dataset, "counts")
  }
  message("Completed ", dataset)
}
write.table(do.call(rbind, results), "dream_scores.tsv", sep = "\t", quote = FALSE,
            row.names = FALSE)
