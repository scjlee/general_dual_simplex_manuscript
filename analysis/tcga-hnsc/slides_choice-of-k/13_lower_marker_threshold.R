# The two marker score heatmaps with a lower marker threshold: log2 fold change > 0.5 over the next highest corner (main results: >= 1), still at most 100 per corner.
# Uses runs$Empirical and runs$Uniform of 00_run.R and changes neither: everything is made in a child environment and saved in log2FC-0.5/.
MIN_LOG2FC <- 0.5
LOW_DIR <- "out/tcga-hnsc/slides/k-slides/log2FC-0.5"
low <- list()
cell_type_of <- fread(cmd = "zcat data/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2", header = F)[, .(cell = gsub("-", ".", V1, fixed = T), type = gsub(".", " ", V9, fixed = T))]
for (m in names(runs)) {
  e <- new.env(parent = runs[[m]])
  e[["SLIDE_DIR"]] <- file.path(LOW_DIR, paste0(m, "-marginal"))
  dir.create(e$SLIDE_DIR, recursive = T, showWarnings = F)
  e[["markers"]] <- lapply(runs[[m]]$best, function(x) {
    fold <- runs[[m]]$get_fold_change(x$profile)
    lapply(seq_len(ncol(fold)), \(j) {
      y <- sort(fold[, j], decreasing = T)
      head(names(y)[y > MIN_LOG2FC], 100)
    })
  })
  # the main markers are always the first genes of the longer lists
  stopifnot(all(unlist(Map(\(a, b) Map(\(x, y) identical(x, head(y, length(x))), a, b), runs[[m]]$markers, e$markers))))

  sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell_type_of$cell]
  gene_mean <- Matrix::rowMeans(sc)
  bin <- setNames(cut(rank(gene_mean, ties.method = "first"), 24, labels = F), names(gene_mean))
  by_bin <- split(names(bin), bin)
  type_means <- function(genes) {
    g <- intersect(genes, rownames(sc))
    set.seed(1)
    draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
    s <- Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
    data.table(type = cell_type_of$type, s = s)[, .(mean = mean(s)), by = type]
  }
  # check: the main markers give the stored scores at k = 12
  main_12 <- rbindlist(lapply(1:12, \(j) type_means(runs[[m]]$markers[["12"]][[j]])[, .(corner = j, type, new = mean)]))
  check <- merge(runs[[m]]$cell_type_dt[k == 12], main_12, by = c("corner", "type"))
  cat(m, "check at k = 12, largest difference:", check[, max(abs(mean - new))], "\n")
  stopifnot(nrow(check) == 120, check[, max(abs(mean - new))] < 1e-6)

  d <- rbindlist(lapply(runs[[m]]$SLIDE_KS, \(k_now) rbindlist(lapply(seq_len(k_now), \(j) type_means(e$markers[[as.character(k_now)]][[j]])[, .(k = k_now, corner = j, type, mean)]))))
  d[["scaled"]] <- d[, .(s = (mean - min(mean)) / (max(mean) - min(mean))), by = .(k, corner)]$s
  d <- runs[[m]]$add_names(d)
  d[["n_markers"]] <- mapply(\(k, j) length(e$markers[[as.character(k)]][[j]]), d$k, d$corner)
  d[["n_in_cells"]] <- mapply(\(k, j) sum(e$markers[[as.character(k)]][[j]] %in% rownames(sc)), d$k, d$corner)
  rm(sc)
  e[["cell_type_dt"]] <- d
  fwrite(d[, .(k, corner, name, n_markers, n_in_cells, type, mean_score = mean)], file.path(e$SLIDE_DIR, "heatmap_single_cell.csv"))
  for (fun in c("count_labels", "plot_cell_types")) {  # same plots, but reading the new scores
    e[[fun]] <- runs[[m]][[fun]]
    environment(e[[fun]]) <- e
  }
  ggsave(file.path(e$SLIDE_DIR, "heatmap_single_cell.png"), wrap_plots(lapply(runs[[m]]$SLIDE_KS, e$plot_cell_types), ncol = 3, guides = "collect"), width = 24, height = 13, dpi = 200, bg = "white")
  source("analysis/tcga-hnsc/slides_choice-of-k/12_heatmap_malignant_clusters.R", local = e)

  top <- \(x) x[order(-mean), .(top = type[1], gap = mean[1] - mean[2], n = n_markers[1]), by = .(k, corner, name)]
  both <- merge(top(runs[[m]]$cell_type_dt), top(d), by = c("k", "corner", "name"), suffixes = c("_main", "_low"))
  cat("\n", m, ": number of markers and highest cell type, main and lower threshold (corners that changed)\n")
  print(both[n_main != n_low | top_main != top_low], nrows = 200, digits = 2)
  cat("corners:", nrow(both), "; same highest cell type:", both[, sum(top_main == top_low)], "\n")
  c2 <- merge(runs[[m]]$cluster_dt[, .(k, corner, name, cluster, main = mean_score)], e$cluster_dt[, .(k, corner, name, cluster, low = mean_score)], by = c("k", "corner", "name", "cluster"), all = T)
  cat("highest Choi subcluster\n")
  print(c2[, .(main = if (anyNA(main)) "not shown" else cluster[which.max(main)], main_score = round(max(main), 2), low = if (anyNA(low)) "not shown" else cluster[which.max(low)], low_score = round(max(low), 2)), by = .(k, corner, name)], nrows = 200)
  low[[m]] <- e
}
cat("lower threshold done\n")
