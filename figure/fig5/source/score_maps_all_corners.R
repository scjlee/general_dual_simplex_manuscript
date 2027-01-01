# Marker scores of all corners on the maps of Kleverov et al., used to choose the maps of Figure 5D and Supplementary Figure X5. Nothing is fitted.
# Run from the repository root, after tables_tumor_normal.R:
#   Rscript figure/fig5/source/score_maps_all_corners.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
})
f <- glue::glue
IN <- "out/figures/fig5/tables"
MAPS <- "out/figures/fig5/kleverov-maps"  # coordinates of Kleverov et al.
OUT <- file.path(IN, "score_maps")
NAMES <- c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "C5", "Muscle")
ORDER <- c(6, 8, 12, 2, 5, 1, 4, 7, 9, 11, 10, 3)  # rows of Figure 5
TCOL <- c("T cells" = "#1F77B4", "B_Plasma cells" = "#9CC9EA", "Macrophages" = "#5E4FA2", "Dendritic cells" = "#C3B1E1", "Mast cells" = "#8F8F8F",
          "Fibroblasts" = "#2CA02C", "Endothelial cells" = "#8A8B3A", "Myocytes" = "#8B0000", "Epithelial cells" = "#F7B7A3", "Malignant cells" = "#C46A55")
HCOL <- c("HPV+" = "#D62728", "HPV-" = "#9A9FA5")
INK <- "#202b3a"
dir.create(OUT, showWarnings = F, recursive = T)
minus <- \(x) gsub("-", "−", x)
key <- \(v) gsub("-", ".", v, fixed = T)

cell <- fread(file.path(IN, "cells.csv"))
all_dt <- merge(cell, fread(file.path(MAPS, "kleverov_cells.csv"))[, .(cell = key(cell), x = tsne_1, y = tsne_2)], by = "cell")
mal_dt <- merge(cell, fread(file.path(MAPS, "kleverov_malignant.csv"))[, .(cell = key(cell), x = umap_1, y = umap_2)], by = "cell")
stopifnot(nrow(all_dt) == 54239, nrow(mal_dt) == 5113)
type_mean <- fread(file.path(IN, "cell_types.csv"), header = T) %>% melt(id.vars = "type", variable.name = "corner", variable.factor = F)
top_type <- type_mean[order(-value), .(type = type[1], value = value[1]), by = .(corner = as.integer(corner))]
cancer_high <- intersect(ORDER, top_type[type == "Malignant cells", corner])  # highest mean score in malignant cells

theme_set(theme_void(base_size = 7, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK), plot.title = element_text(size = 7, face = "bold"), plot.subtitle = element_text(size = 6, colour = "#555555", margin = margin(1, 0, 1, 0)),
  plot.margin = margin(2, 3, 2, 3), legend.position = "bottom", legend.text = element_text(size = 6), legend.title = element_text(size = 6, vjust = 1),
  legend.key.height = unit(1.5, "mm"), legend.key.width = unit(6, "mm")))
points <- \(...) ggrastr::geom_point_rast(..., stroke = 0, raster.dpi = 600)

# Colors as in Figure 5D: each map has its own scale, from the 1st to the 99.8th percentile; the subtitle gives this range
score_map <- function(j, from, size, note) {
  d <- from[, .(x, y, s = get(paste0("s", j)))]
  q <- quantile(d$s, c(0.01, 0.998))
  d[["s"]] <- (pmin(pmax(d$s, q[1]), q[2]) - q[1]) / (q[2] - q[1])
  ggplot(d[order(s)], aes(x, y)) +
    points(aes(colour = s), size = size) +
    scale_colour_gradientn(colours = c("#E4E7EA", "#A9C6DA", "#1F5F8B", "#0B2F4A"), limits = c(0, 1), breaks = c(0, 1), labels = c("low", "high"), name = "Marker score per cell, each map scaled separately") +
    labs(title = NAMES[j], subtitle = minus(f("{note(j)}range {sprintf('%.2f', q[1])} to {sprintf('%.2f', q[2])}")))
}
export <- function(p, name, width, height) {
  for (type in c("png", "pdf")) ggsave(file.path(OUT, f("{name}.{type}")), p, width = width, height = height, units = "mm", dpi = 600, bg = "white", device = if (type == "pdf") cairo_pdf else "png")
}

set.seed(1)
short <- \(x) sub("_", "/", x)
# B/plasma cells and T cells form two separate groups each, as in render_plots.R
label_dt <- all_dt[!(type == "Epithelial cells" & y > 5), .(x, y, type, side = (type == "B_Plasma cells" & x > 5) | (type == "T cells" & x > 22))]
label_dt <- label_dt[, .(x = median(x), y = median(y)), by = .(type, side)]
types <- ggplot(all_dt[sample(.N)], aes(x, y)) +
  points(aes(colour = type), size = 0.2) +
  scale_colour_manual(values = TCOL, guide = "none") +
  ggrepel::geom_text_repel(data = label_dt, aes(label = short(type)), size = 6 / .pt, family = "Liberation Sans", colour = INK, bg.color = "white", bg.r = 0.15, min.segment.length = 0.5, seed = 1) +
  labs(title = "Published cell types", subtitle = f("{format(nrow(all_dt), big.mark = ',')} cells, 37 samples (GSE181919)"))
highest <- \(j) top_type[corner == j, paste0(sub("(?<!T) cells", "", short(type), perl = T), " ", sprintf("%.2f", value), "; ")]
all_maps <- lapply(ORDER, score_map, all_dt, 0.12, highest)
p_all <- wrap_plots(c(list(types), all_maps), design = "AABC\nAADE\nFGHI\nJKLM", guides = "collect") +
  plot_annotation(title = "Marker scores of all 12 corners, all cells (t-SNE)", subtitle = "Below each name: cell type with the highest mean score, and the color range", theme = theme(plot.title = element_text(size = 8)))
export(p_all & theme(legend.position = "bottom"), "1_all-cells_all-corners", 180, 205)

status <- ggplot(mal_dt[sample(.N)], aes(x, y)) +
  points(aes(colour = hpv), size = 0.45) +
  scale_colour_manual(values = HCOL, labels = \(x) paste(minus(x), "sample"), name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 1.8))) +
  labs(title = "HPV status", subtitle = f("{format(nrow(mal_dt), big.mark = ',')} malignant cells, {uniqueN(mal_dt$sample)} samples"))
mean_of <- \(j) f("mean {sprintf('%.2f', mean(mal_dt[[paste0('s', j)]]))}; ")
p_mal <- wrap_plots(c(list(status), lapply(cancer_high, score_map, mal_dt, 0.35, mean_of)), ncol = 3, guides = "collect") +
  plot_annotation(title = "Marker scores of the corners that are highest in malignant cells (UMAP)", subtitle = "Below each name: mean score of the malignant cells, and the color range", theme = theme(plot.title = element_text(size = 8)))
export(p_mal & theme(legend.position = "bottom"), "2_malignant-cells_cancer-high-corners", 180, 200)
cat("highest in malignant cells:", NAMES[cancer_high], "\n")
print(top_type[order(match(corner, ORDER)), .(name = NAMES[corner], type, value = round(value, 3))])
