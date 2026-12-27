# Figure 5 (180 x 185 mm): writes the raw SVG that assemble.py turns into layers and named groups. Run from the repository root:
#   Rscript figure/fig5/render_plots.R && python3 -B figure/fig5/assemble.py
# Layout approved by the author as draft version 13 (2026-12-27). A number is printed in B and E if |rho| >= 0.3 and FDR < 0.05.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2); library(patchwork)})
f <- glue::glue; IN <- "figure/fig5/data"; RAW <- "out/fig5_svg/raw.svg"; read_in <- \(file) fread(file.path(IN, file))
FONT <- "Liberation Sans"; INK <- "#202b3a"; GREY <- "#555555"; LW <- 0.18; mm <- \(pt) pt / .pt; minus <- \(x) sub("-", "−", x)
NAMES <- c("Basal edge", "HPV-associated", "Keratinizing", "Technical", "Immune (IFN-γ)", "S100A7", "Fibroblast", "NRF2", "Late epidermal", "Gland/airway", "Mucosal", "Muscle")
CCOL <- c("#7B4B2A", "#D62728", "#F28E1C", "#4D4D4D", "#1F77B4", "#D9B300", "#2CA02C", "#8E5BBF", "#E377C2", "#00806A", "#17BECF", "#8B0000")
GROUPS <- list("Normal" = c(5, 7, 12, 10), "Squamous/tumor" = c(1, 3, 9, 11, 2, 8), "Other" = c(6, 4)); ORDER <- unlist(GROUPS, use.names = F); stopifnot(setequal(ORDER, 1:12))
BLOCK <- factor(rep(names(GROUPS), lengths(GROUPS))[match(1:12, ORDER)], names(GROUPS))
theme_set(theme_classic(base_size = 6, base_family = FONT) + theme(
  text = element_text(colour = INK), plot.title = element_text(size = 6, colour = INK, margin = margin(b = 1.5)),
  plot.subtitle = element_text(size = 5.5, colour = GREY, margin = margin(b = 2)), axis.title = element_text(size = 5.5), axis.text = element_text(size = 5, colour = INK),
  axis.line = element_line(linewidth = LW), axis.ticks = element_line(linewidth = LW), axis.ticks.length = unit(0.55, "mm"),
  legend.text = element_text(size = 5), legend.title = element_text(size = 5.5), plot.margin = margin(1, 2, 1, 1)))
map <- theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank(), axis.title = element_blank())
rast <- \(...) ggrastr::geom_point_rast(..., stroke = 0, raster.dpi = 600)
center <- function(x, y) { D <- as.matrix(dist(cbind(x, y))); i <- which.min(apply(D, 1, median)); list(x = x[i], y = y[i]) }  # most central point
HALO <- "#202B3B"  # marks labels that get a white outline in assemble.py
halo <- \(d, size = 5) geom_text(data = d, aes(lx, ly, label = label, hjust = h), size = mm(size), family = FONT, colour = HALO, inherit.aes = F)
repel <- \(d, size) ggrepel::geom_text_repel(data = d, aes(x, y, label = label), inherit.aes = F, size = mm(size), family = FONT, colour = HALO, segment.size = 0.25, segment.colour = INK,
  min.segment.length = unit(1, "mm"), box.padding = unit(0.4, "mm"), point.padding = 0, force = 0.2, force_pull = 2, nudge_x = d$nx, nudge_y = d$ny, max.overlaps = Inf, seed = 1)

# A: UMAPs of genes and tumors, built together with the fitted corners
g <- read_in("A_genes.csv"); t <- read_in("A_tumors.csv"); fitted <- read_in("A_corners.csv")[, label := NAMES[corner]]; set.seed(1)
solution <- \(m) list(geom_point(data = fitted[map == m], aes(x, y, fill = factor(corner)), shape = 23, size = 1.5, stroke = 0.3, colour = "black", inherit.aes = F), scale_fill_manual(values = setNames(CCOL, 1:12), guide = "none"))
pA1 <- ggplot(g[is.na(corner)], aes(x, y)) + rast(size = 0.12, colour = "#D3D3D3") + rast(data = g[!is.na(corner)][sample(.N)], aes(colour = factor(corner)), size = 0.42) +
  scale_colour_manual(values = setNames(CCOL, 1:12), guide = "none") + solution("genes") + halo(fitted[map == "genes"]) + scale_x_continuous(expand = expansion(mult = c(0.04, 0.06))) + map + labs(title = f("{format(nrow(g), big.mark = ',')} genes, UMAP"), subtitle = "Colored: marker genes; ◆ fitted corner")
HCOL <- c("HPV+" = "#D62728", "HPV-" = "#9A9FA5", unknown = "#DFE2E5")
n <- t[, .N, by = hpv]; hl <- setNames(paste0(minus(n$hpv), " (", n$N, ")"), n$hpv)
pA2 <- ggplot(t[order(factor(hpv, c("unknown", "HPV-", "HPV+")))], aes(x, y)) + geom_point(aes(colour = hpv), size = 0.85, stroke = 0) +
  scale_colour_manual(values = HCOL, breaks = names(HCOL), labels = hl[names(HCOL)], name = NULL) + solution("tumors") + halo(fitted[map == "tumors"]) + scale_x_continuous(expand = expansion(mult = c(0.04, 0.08))) + map + labs(title = f("{nrow(t)} tumors, UMAP"), subtitle = "HPV status; ◆ fitted corner") +
  guides(colour = guide_legend(override.aes = list(size = 1.4))) +
  theme(legend.position = "bottom", legend.key.size = unit(2, "mm"), legend.margin = margin(0, 0, 0, 0), legend.box.margin = margin(-1, 0, 0, 0), legend.key.spacing.x = unit(1, "mm"))

# B: corner, marker genes, TCGA readouts
blocks <- data.table(corner = 1:12, block = BLOCK); yf <- \(j) factor(j, levels = rev(ORDER))
bare <- list(facet_grid(rows = vars(block), scales = "free_y", space = "free_y"), theme(axis.line = element_blank(), axis.ticks = element_blank(), strip.text = element_blank(), strip.background = element_blank(),
  panel.spacing.y = unit(0.9, "mm"), axis.text.x = element_text(angle = 45, hjust = 1, vjust = 1), axis.text.y = element_blank(), legend.position = "bottom", legend.key.height = unit(1.3, "mm"), legend.key.width = unit(4.5, "mm"),
  legend.margin = margin(0, 0, 0, 0), legend.box.margin = margin(-1, 0, 0, 0), legend.title = element_text(vjust = 1), plot.margin = margin(1, 1, 1, 0)), labs(x = NULL, y = NULL))
lab <- merge(blocks, read_in("B_genes.csv"), by = "corner")
strips <- theme(strip.text.y.left = element_text(size = 5.5, angle = 90, colour = INK, margin = margin(0, 1.5, 0, 0)), strip.placement = "outside", strip.background = element_rect(fill = "#ECEFF2", colour = NA))
names_col <- function(genes, dots = T) {
  p <- ggplot(lab, aes(y = yf(corner))) + (if (dots) geom_point(aes(x = 0, colour = factor(corner)), size = 1.2)) + geom_text(aes(x = if (dots) 0.1 else 1.1, label = NAMES[corner]), hjust = if (dots) 0 else 1, size = mm(5.5), family = FONT, colour = INK) +
    scale_colour_manual(values = setNames(CCOL, 1:12), guide = "none") + bare + scale_x_continuous(limits = c(-0.05, if (genes) 3 else 1.15), expand = c(0, 0), breaks = NULL)
  if (genes) p + geom_text(aes(x = 1.17, label = genes), hjust = 0, size = mm(5), family = FONT, fontface = "italic", colour = GREY) else p
}
ar <- read_in("BE_readouts.csv") %>% merge(blocks, by = "corner"); SHARED <- c("T cells", "Grade", "NRF2 path. mut.", "SOX2 amp.", "Oral cavity"); ONLY <- c("HPV+", "Leukocytes", "Purity"); stopifnot(setequal(unique(ar$readout), c(SHARED, ONLY)))
ar[, side := factor(fifelse(readout %in% SHARED, "a", "b"))]; ar[, `:=`(readout = factor(readout, c(SHARED, ONLY)), show = abs(rho) >= 0.3 & fdr < 0.05)]
readout_map <- function(d, tcell, title) ggplot(d, aes(readout, yf(corner), fill = rho)) + geom_tile(colour = "white", linewidth = 0.25) + geom_text(data = d[show == T], aes(label = minus(sprintf("%.2f", rho)), colour = abs(rho) > 0.45), size = mm(5), family = FONT) +
  scale_colour_manual(values = c(INK, "white"), guide = "none") + scale_x_discrete(labels = c("T cells" = tcell)) + scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.7, 0.7), oob = scales::squish, breaks = c(-0.6, 0, 0.6), labels = minus, name = "Spearman ρ") + bare +
  facet_grid(rows = vars(block), cols = vars(side), scales = "free", space = "free") + theme(panel.spacing.x = unit(0.9, "mm")) + labs(title = title)
pB2 <- readout_map(ar[set == "TCGA"], "TCR reads", "Correlation of readouts with corner share")
pB <- names_col(T) + facet_grid(rows = vars(block), scales = "free_y", space = "free_y", switch = "y") + strips + labs(title = "Corner and top marker genes") + pB2 + plot_layout(widths = c(1.12, 1))

# C: GSE181919 on the maps of Kleverov et al.: t-SNE of all cells, UMAP of the malignant cells (both after Harmony)
cell <- read_in("C_cells.csv.gz"); mal <- read_in("C_malignant.csv")
TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells"); short <- setNames(sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T)), TYPES)
# T cells, fibroblasts and myocytes share the color of their corner; the other cell types have colors that no corner uses
TCOL <- setNames(c("#1F77B4", "#9CC9EA", "#5E4FA2", "#C3B1E1", "#8F8F8F", "#2CA02C", "#8A8B3A", "#8B0000", "#F7B7A3", "#C46A55"), TYPES); stopifnot(setequal(TYPES, cell$type))
# one label per cluster; B/plasma cells and T cells form two separate groups each
part <- cell[!(type == "Epithelial cells" & y > 5), .(x, y, type)]  # epithelial label: at their own cluster
part <- part[, side := fcase(type == "B_Plasma cells" & x > 5, 2L, type == "T cells" & x > 22, 2L, default = 1L)]
set.seed(1); cl <- part[, .SD[sample(.N, min(.N, 1500))], by = .(type, side)][, center(x, y), by = .(type, side)][, label := short[type]]
cl[, `:=`(nx = fcase(type == "Epithelial cells", 6, type == "Mast cells", -7, type == "Myocytes", 6, type == "T cells" & side == 2L, 3, default = 0), ny = fcase(type == "Epithelial cells", 7, type == "Mast cells", -3.5, type == "Myocytes", 0.5, type == "T cells" & side == 2L, -4, default = 0))]
pC1 <- ggplot(cell[sample(.N)], aes(x, y)) + rast(aes(colour = type), size = 0.1) + scale_colour_manual(values = TCOL, guide = "none") + repel(cl, 5) + map +
  labs(title = f("{format(nrow(cell), big.mark = ',')} cells, t-SNE"), subtitle = f("Published cell types, 37 samples"))
ct <- fread(file.path(IN, "C_means.csv"), header = T) %>% melt(id.vars = "type", variable.name = "corner", value.name = "s", variable.factor = F)
ct[, corner := as.integer(corner)]; ct[["mean"]] <- copy(ct$s); ct[, s := (s - min(s)) / (max(s) - min(s)), by = corner]; ct <- merge(ct, blocks, by = "corner"); ct[, type := factor(type, TYPES, short)]
pC2 <- ggplot(ct, aes(type, yf(corner), fill = s)) + geom_tile(colour = "white", linewidth = 0.25) + geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = s > 0.55), size = mm(5), family = FONT) +
  scale_colour_manual(values = c(INK, "white"), guide = "none") + scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Color scaled per row") + bare + labs(title = "Mean marker score per cell type", x = NULL, y = NULL)
tiny <- theme(plot.margin = margin(0.5, 1, 0.5, 1), plot.title = element_text(size = 5.5), legend.key.height = unit(1.3, "mm"), legend.key.width = unit(4.5, "mm"), legend.title = element_text(vjust = 1), legend.margin = margin(0, 0, 0, 0))
score_map <- function(j, from, size) {
  d <- from[, .(x, y, s = get(paste0("s", j)))]; q <- quantile(d$s, c(0.01, 0.998)); d[, s := (pmin(pmax(s, q[1]), q[2]) - q[1]) / (q[2] - q[1])]
  ggplot(d[order(s)], aes(x, y)) + rast(aes(colour = s), size = size) + scale_colour_gradientn(colours = c("#E4E7EA", "#A9C6DA", "#1F5F8B", "#0B2F4A"), limits = c(0, 1), breaks = c(0, 1), labels = c("low", "high"), name = "Marker score per cell") + map + labs(title = NAMES[j]) + tiny
}
status <- ggplot(mal[sample(.N)], aes(x, y)) + rast(aes(colour = hpv), size = 0.2) + scale_colour_manual(values = HCOL, breaks = c("HPV+", "HPV-"), labels = \(x) paste(minus(x), "sample"), name = NULL) + map + labs(title = "HPV status") + tiny +
  guides(colour = guide_legend(override.aes = list(size = 1.6), ncol = 1)) + theme(legend.position = "bottom", legend.key.spacing.y = unit(0.2, "mm"), legend.key.size = unit(2, "mm"), legend.key.height = unit(2, "mm"), legend.key.width = unit(2, "mm"), legend.text = element_text(size = 5.5), legend.box.margin = margin(-1, 0, 0, 0), legend.key.spacing.x = unit(0.6, "mm"), legend.box.spacing = unit(0, "mm"), legend.justification = "left")
head_row <- \(x) wrap_elements(full = grid::textGrob(x, x = 0.01, hjust = 0, gp = grid::gpar(fontsize = 6, fontfamily = FONT, col = INK)))
r1 <- wrap_plots(lapply(c(5, 7, 12, 3), score_map, cell, 0.08), nrow = 1) & theme(legend.position = "none")
r2 <- wrap_plots(status, wrap_plots(lapply(c(2, 8, 1), score_map, mal, 0.2), nrow = 1, guides = "collect") & theme(legend.position = "bottom"), nrow = 1, widths = c(1, 3.2))
pC3 <- head_row("All cells, t-SNE") / r1 / head_row(f("{format(nrow(mal), big.mark = ',')} malignant cells, UMAP")) / r2 + plot_layout(heights = c(0.12, 1, 0.12, 1.25))
stopifnot(max(abs(ct[, mean(mean), by = .(corner, type)]$V1)) < 2, min(ct$mean) < 0)  # true scores, not the scaled ones
pC <- wrap_plots(pC1, wrap_elements(full = names_col(F, F) + pC2 + plot_layout(widths = c(0.3, 1))), wrap_elements(full = pC3), widths = c(0.95, 1.5, 1.45))

# D, E: outside tests (shares: negative values set to 0 and rescaled to sum 1 per tumor)
t1 <- read_in("D_tumors.csv"); t3 <- read_in("D_samples.csv")
auc <- \(s, p) (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p)
two <- function(s, p, labs2, title, ylab, col, low = "#8A8A8A", unit = "") {
  d <- data.table(s, p)[!is.na(p)]; n <- d[, .N, by = p][order(p)]; d[, g := factor(p, c(F, T), f("{labs2}\n({if (unit == '') 'n = ' else ''}{n$N}{if (unit == '') '' else paste0(' ', unit)})"))]
  ggplot(d, aes(g, s)) + geom_boxplot(outlier.shape = NA, width = 0.55, linewidth = 0.2, colour = INK) + geom_point(aes(colour = p), position = position_jitter(0.16, 0, seed = 1), size = if (nrow(d) > 200) 0.35 else 0.6, stroke = 0, alpha = 0.7) +
    scale_colour_manual(values = c(low, col), guide = "none") + scale_y_continuous(labels = \(x) minus(format(x))) + labs(title = title, subtitle = f("AUC {sprintf('%.2f', auc(d$s, d$p))}"), x = NULL, y = ylab)
}
pD <- two(t1$share, t1$hpv, c("HPV−", "HPV+"), "TCGA tumors", "Share of HPV-assoc. corner", CCOL[2], "#8A8F95") + two(t3$score, t3$hpv == "HPV+", c("HPV−", "HPV+"), "Single-cell samples", "Mean score of malignant cells", CCOL[2], "#8A8F95")
pE1 <- readout_map(ar[set == "CPTAC, TCGA-reference"], "CD3 staining", "Clinical and genetic readouts") + labs(subtitle = "Chosen for agreement with B") + theme(legend.position = "none")
pr <- read_in("E_proteins.csv") %>% merge(blocks, by = "corner"); stopifnot(nrow(pr) == 12, uniqueN(pr$corner) == 12)
pE2 <- ggplot(pr, aes(y = yf(corner))) + geom_vline(xintercept = 0, linewidth = LW, colour = "#AAAAAA") + geom_segment(aes(x = next_best, xend = rho, yend = yf(corner)), linewidth = 0.25, colour = "#BBBBBB") +
  geom_point(aes(x = next_best, shape = "Best other corner"), size = 1.1, stroke = 0.3, colour = "#777777", fill = "white") + geom_point(aes(x = rho, colour = factor(corner), shape = "Same corner"), size = 1.6, stroke = 0) +
  scale_colour_manual(values = setNames(CCOL, 1:12), guide = "none") + scale_shape_manual(values = c("Same corner" = 16, "Best other corner" = 21), breaks = c("Same corner", "Best other corner"), name = NULL) +
  facet_grid(rows = vars(block), scales = "free_y", space = "free_y") + scale_y_discrete(labels = NULL) + scale_x_continuous(limits = c(-0.02, 1), breaks = c(0, 0.5, 1), labels = c("0", "0.5", "1"), expand = expansion(mult = c(0.02, 0.03))) +
  labs(title = "Marker proteins, mass spectrometry", subtitle = "Spearman ρ with corner share", x = NULL, y = NULL) + guides(shape = guide_legend(nrow = 1, override.aes = list(colour = c(INK, "#777777"), size = c(1.6, 1.1)))) +
  theme(strip.text = element_blank(), strip.background = element_blank(), panel.spacing.y = unit(0.9, "mm"), axis.line.y = element_blank(), axis.ticks.y = element_blank(), panel.grid.major.y = element_line(linewidth = 0.1, colour = "#EEEEEE"), legend.position = "bottom", legend.key.size = unit(2, "mm"),
    legend.key.spacing.y = unit(0.1, "mm"), legend.margin = margin(0, 0, 0, 0), legend.box.margin = margin(-1, 0, 0, 0), legend.box.spacing = unit(0.5, "mm"))

pE <- names_col(F, F) + pE1 + plot_spacer() + pE2 + plot_layout(widths = c(17, 25, 1.5, 52))
row <- \(p, h) wrap_elements(full = p + plot_annotation(title = h, theme = theme(plot.title = element_text(size = 7, face = "bold", family = FONT, margin = margin(b = 1.5)), plot.margin = margin(1, 1, 1, 1))))
top <- (row(pA1 + pA2, "A   GDS of TCGA head and neck tumors (Expression sums, k = 12)") | row(pB, "B   Twelve corners in TCGA")) + plot_layout(widths = c(84, 96))
bottom <- (row(pD, "D   HPV status") | row(pE, "E   Reference-based deconvolution of CPTAC with the TCGA corners")) + plot_layout(widths = c(72, 108))
fig <- top / row(pC, "C   Corner markers in single cells of head and neck cancer (GSE181919)") / bottom + plot_layout(heights = c(64, 62, 60))
dir.create(dirname(RAW), showWarnings = F, recursive = T); svglite::svglite(RAW, width = 180 / 25.4, height = 185 / 25.4, fix_text_size = F, bg = "white"); print(fig); invisible(dev.off())
