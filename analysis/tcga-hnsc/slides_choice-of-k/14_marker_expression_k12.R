# Expression of the top 7 markers of each corner (by log2 fold change over the next highest corner) in all corners, k = 12. A corner with fewer markers shows all it has (Uniform V1: 4).
# Values: profile (W_hat; negative values set to 0, each corner sums to one) x 1e6. Color: min-max per gene, on the same linear values.
# Run with local = runs$Empirical or runs$Uniform after 01_load.R, 03_scree.R, 04_corner_names.R and 09_heatmaps.R.
TOP_N <- 7
profile_12 <- best[["12"]]$profile * 1e6
corner_order <- match(row_order(12), CORNER_NAMES[["12"]])
stopifnot(setequal(corner_order, seq_len(ncol(profile_12))), all(lengths(markers[["12"]]) >= 1), max(abs(colSums(profile_12) - 1e6)) < 1e-3)
fold_12 <- get_fold_change(best[["12"]]$profile)
top_dt <- rbindlist(lapply(corner_order, \(j) data.table(marker_of = j, gene = head(markers[["12"]][[j]], TOP_N))[, .(marker_of, rank = .I, gene)]))
top_dt[["log2FC"]] <- fold_12[cbind(match(top_dt$gene, rownames(fold_12)), top_dt$marker_of)]
stopifnot(!anyDuplicated(top_dt$gene), top_dt$log2FC >= 1, top_dt[, all(diff(log2FC) <= 0), by = marker_of]$V1)
expression_dt <- top_dt[, .(corner = seq_len(ncol(profile_12)), value = profile_12[gene, ]), by = .(marker_of, rank, gene, log2FC)]
expression_dt[["scaled"]] <- expression_dt[, .(s = (value - min(value)) / (max(value) - min(value))), by = gene]$s
stopifnot(expression_dt[, corner[which.max(value)] == marker_of[1], by = gene]$V1)  # each gene is highest in its own corner
name_of <- \(j) CORNER_NAMES[["12"]][j]
expression_dt[["name"]] <- factor(name_of(expression_dt$corner), rev(row_order(12)))
expression_dt[["block"]] <- factor(name_of(expression_dt$marker_of), row_order(12))
expression_dt[["gene"]] <- factor(expression_dt$gene, top_dt$gene)
expression_dt[["label"]] <- with(expression_dt, fifelse(value < 9.95, sprintf("%.1f", value), fifelse(value < 999.5, sprintf("%.0f", value), fifelse(value < 9950, sprintf("%.1fk", value / 1000), sprintf("%.0fk", value / 1000)))))
fwrite(expression_dt[, .(gene, marker_of = block, rank, log2FC, corner = name, value_per_million = value, scaled)], file.path(SLIDE_DIR, "heatmap_marker_expression_k12.csv"))
p_expression <- ggplot(expression_dt, aes(gene, name, fill = scaled)) +
  geom_tile(colour = "white", linewidth = 0.4) +
  geom_text(aes(label = label, colour = abs(scaled - 0.5) > 0.3), size = 3.3, family = "Liberation Sans") +
  facet_grid(cols = vars(block), scales = "free_x", space = "free_x") +
  scale_colour_manual(values = c("FALSE" = "black", "TRUE" = "white"), guide = "none") +
  scale_fill_gradientn(colours = c("#2166AC", "#F7F7F7", "#B2182B"), limits = c(0, 1), breaks = c(0, 1), labels = c("min", "max"), name = "Expression\n(per gene)") +
  scale_x_discrete(expand = c(0, 0)) +
  scale_y_discrete(expand = c(0, 0)) +
  labs(x = NULL, y = NULL) +
  heat_theme +
  theme(axis.text.x = element_text(angle = 90, hjust = 1, vjust = 0.5, face = "italic", size = 13), strip.text = element_text(size = 13), strip.clip = "off")
ggsave(file.path(SLIDE_DIR, "heatmap_marker_expression_k12.png"), p_expression, width = 30, height = 8, dpi = 200, bg = "white")
print(top_dt[, .(genes = paste0(gene, " ", sprintf("%.1f", log2FC), collapse = ", ")), by = .(name = name_of(marker_of))])
print(summary(expression_dt$value))
cat("marker expression done\n")
