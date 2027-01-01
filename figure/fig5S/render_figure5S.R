# Supplementary Figure X5 (180 x 200 mm): t-SNE maps of all cells of GSE181919. Writes the raw SVG that assemble.py turns into layers and named groups.
# Run from the repository root, after figure/fig5/extract_data.R:
#   Rscript figure/fig5S/render_figure5S.R && python3 -B figure/fig5S/assemble.py out/figures/fig5/svg/figure5S_new.svg
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
})
f <- glue::glue
RAW <- "out/figures/fig5/svg/raw_S.svg"
NAMES <- c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "C5", "Muscle")  # as in figure/fig5/render_plots.R
ORDER <- c(6, 8, 12, 2, 5, 1, 4, 7, 9, 11, 10, 3)  # rows of Figure 5B
# T cells, fibroblasts and myocytes share the color of their corner; the other cell types have colors that no corner uses
TCOL <- c("T cells" = "#1F77B4", "B_Plasma cells" = "#9CC9EA", "Macrophages" = "#5E4FA2", "Dendritic cells" = "#C3B1E1", "Mast cells" = "#8F8F8F",
          "Fibroblasts" = "#2CA02C", "Endothelial cells" = "#8A8B3A", "Myocytes" = "#8B0000", "Epithelial cells" = "#F7B7A3", "Malignant cells" = "#C46A55")
FONT <- "Liberation Sans"
INK <- "#202b3a"
HALO <- "#202B3B"  # marks labels that get a white outline in assemble.py
minus <- \(x) gsub("-", "−", x)
cell <- fread("figure/fig5S/data/cells.csv.gz")
stopifnot(nrow(cell) == 54239, setequal(names(TCOL), cell$type))

theme_set(theme_void(base_size = 6, base_family = FONT) + theme(
  text = element_text(colour = INK), plot.title = element_text(size = 6), plot.subtitle = element_text(size = 5, colour = "#555555", margin = margin(1, 0, 1, 0)), plot.margin = margin(2, 3, 2, 3),
  legend.position = "bottom", legend.text = element_text(size = 5), legend.title = element_text(size = 5.5, vjust = 1), legend.key.height = unit(1.3, "mm"), legend.key.width = unit(6, "mm")))
rast <- \(...) ggrastr::geom_point_rast(..., stroke = 0, raster.dpi = 600)
heading <- \(x) wrap_elements(full = grid::textGrob(x, x = unit(1, "mm"), hjust = 0, gp = grid::gpar(fontsize = 7, fontface = "bold", fontfamily = FONT, col = INK)))

# A: one label per group; B/plasma cells and T cells form two separate groups each; the epithelial label goes to their own cluster
set.seed(1)
label_dt <- cell[!(type == "Epithelial cells" & y > 5), .(x, y, type, side = (type == "B_Plasma cells" & x > 5) | (type == "T cells" & x > 22))]
label_dt <- label_dt[, .(x = median(x), y = median(y)), by = .(type, side)]
label_dt[["up"]] <- ifelse(label_dt$type == "Epithelial cells", 1, 0)  # own place and line for the small epithelial cluster
label_dt[["label"]] <- sub("_", "/", sub("(?<!^T) cells", "", label_dt$type, perl = T))
types <- ggplot(cell[sample(.N)], aes(x, y)) +
  rast(aes(colour = type), size = 0.18) +
  scale_colour_manual(values = TCOL, guide = "none") +
  ggrepel::geom_text_repel(data = label_dt, aes(label = label), size = 6 / .pt, family = FONT, colour = HALO, segment.size = 0.25, segment.colour = INK, min.segment.length = unit(1, "mm"), box.padding = 0.15, nudge_x = 6 * label_dt$up, nudge_y = 7 * label_dt$up, seed = 1) +
  labs(title = f("{format(nrow(cell), big.mark = ',')} cells, 37 samples"))

# B: colors as in Figure 5D: each map has its own scale, from the 1st to the 99.8th percentile; the subtitle gives this range
score_map <- function(j) {
  d <- cell[, .(x, y, s = get(paste0("s", j)))]
  q <- quantile(d$s, c(0.01, 0.998))
  d[["s"]] <- (pmin(pmax(d$s, q[1]), q[2]) - q[1]) / (q[2] - q[1])
  ggplot(d[order(s)], aes(x, y)) +
    rast(aes(colour = s), size = 0.1) +
    scale_colour_gradientn(colours = c("#E4E7EA", "#A9C6DA", "#1F5F8B", "#0B2F4A"), limits = c(0, 1), breaks = c(0, 1), labels = c("low", "high"), name = "Marker score per cell, each map scaled separately") +
    labs(title = NAMES[j], subtitle = minus(f("{sprintf('%.2f', q[1])} to {sprintf('%.2f', q[2])}")))
}
parts <- c(list(heading("A   Published cell types (GSE181919, t-SNE)"), heading("B   Marker scores of the 12 corners"), types), lapply(ORDER, score_map))
fig <- wrap_plots(parts, design = "AABB\nCCDE\nCCFG\nHIJK\nLMNO", heights = c(0.09, 1, 1, 1, 1), guides = "collect") & theme(legend.position = "bottom")
dir.create(dirname(RAW), showWarnings = F, recursive = T)
svglite::svglite(RAW, width = 180 / 25.4, height = 200 / 25.4, fix_text_size = F, bg = "white")
print(fig)
invisible(dev.off())
