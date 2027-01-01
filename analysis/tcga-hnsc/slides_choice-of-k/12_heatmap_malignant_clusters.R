# 2-by-3 heatmap: mean marker score of malignant cells per malignant subcluster of Choi et al. (GSE181919; CC0-CC5, Source Data, sheet Fig.3h).
# Rows: only corners whose mean score is highest in malignant cells (heatmap_single_cell.png). Exception: Uniform V1 at k = 12 (highest in dendritic cells, 4 markers), added by the user. Cells of all samples are pooled, as there.
# Needs 01_load.R, 03_scree.R, 04_corner_names.R and 09_heatmaps.R in the same R session. Same score as Figure 5C.
CHOI_FILE <- "out/tcga-hnsc/plots/choi-subclusters/choi_clusters.csv"
cell_info <- fread(cmd = "zcat data/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2", header = F)[, .(cell = gsub("-", ".", V1, fixed = T), sample = V3, type = gsub(".", " ", V9, fixed = T))]
choi <- fread(CHOI_FILE)
cell_info[["cluster"]] <- choi$cluster[match(cell_info$cell, gsub("-", ".", choi$cell, fixed = T))]
is_malignant <- !is.na(cell_info$cluster)
stopifnot(sum(is_malignant) == 5113, all(cell_info[is_malignant, type] == "Malignant cells"), sum(cell_info$type == "Malignant cells") == 5113)

sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell_info$cell]
gene_mean <- Matrix::rowMeans(sc)  # bins from all cells, as in Figure 5C
bin <- setNames(as.integer(cut(rank(gene_mean, ties.method = "first"), 24)), names(gene_mean))
by_bin <- split(names(gene_mean), bin)
sc <- sc[, is_malignant]
score_malignant <- function(genes) {
  g <- intersect(genes, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}
malignant_corners <- cell_type_dt[, .(highest = type[which.max(mean)], in_malignant = mean[type == "Malignant cells"]), by = .(k, corner, name)][highest == "Malignant cells" | (IS_UNIFORM & k == 12 & name == "V1")]
CLUSTERS <- paste0("CC", 0:5)
cluster_cells <- cell_info[is_malignant]
cluster_dt <- lapply(seq_len(nrow(malignant_corners)), function(i) {
  row <- malignant_corners[i]
  s <- score_malignant(markers[[as.character(row$k)]][[row$corner]])
  stopifnot(abs(mean(s) - row$in_malignant) < 1e-6)  # equals the stored mean of all malignant cells
  data.table(k = row$k, corner = row$corner, name = row$name, cluster_cells[, .(sample, cluster)], s = s)[, .(cells = .N, samples = uniqueN(sample), mean_score = mean(s)), by = .(k, corner, name, cluster)]
}) %>%
  rbindlist()
rm(sc)
stopifnot(cluster_dt[, .N, by = .(k, corner)][, all(N == 6)])
cluster_dt[["scaled"]] <- cluster_dt[, .(s = (mean_score - min(mean_score)) / (max(mean_score) - min(mean_score))), by = .(k, corner)]$s
fwrite(cluster_dt[order(k, corner, cluster), .(k, corner, name, cluster, cells, samples, mean_score)], file.path(SLIDE_DIR, "heatmap_malignant_clusters.csv"))

plot_clusters <- function(k_now) {
  d <- cluster_dt[k == k_now]
  d[["name"]] <- factor(d$name, rev(intersect(row_order(k_now), d$name)))
  ggplot(d, aes(factor(cluster, CLUSTERS), name, fill = scaled)) +
    geom_tile(colour = "white", linewidth = 0.6) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean_score))), colour = scaled > 0.55), size = 5, family = "Liberation Sans") +
    scale_colour_manual(values = c("FALSE" = "black", "TRUE" = "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Marker score\n(per row)") +
    scale_x_discrete(expand = c(0, 0)) +
    scale_y_discrete(expand = c(0, 0), labels = count_labels(k_now)) +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    heat_theme +
    theme(axis.text.x = element_text(angle = 0, hjust = 0.5))
}
ggsave(file.path(SLIDE_DIR, "heatmap_malignant_clusters.png"), wrap_plots(lapply(SLIDE_KS, plot_clusters), ncol = 3, guides = "collect"), width = 20, height = 11, dpi = 200, bg = "white")
print(unique(cluster_dt[, .(cluster, cells, samples)]))
print(malignant_corners[, .(kept = paste(name, collapse = ", ")), by = k])
print(cluster_dt[order(-mean_score), .(highest = cluster[1], score = round(mean_score[1], 2), second = cluster[2], next_score = round(mean_score[2], 2)), by = .(k, name)][order(k)])
cat("malignant clusters done\n")
