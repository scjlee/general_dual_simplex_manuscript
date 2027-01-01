# Markers by angle: genes within ANGLE degrees of their nearest corner, ranked by distance to zero, at most N_TOP per corner.
# Arguments: angle, top, then angle and top of a second set for comparison. Default 30 50 30 25; also run with 45 100 30 50.
# Expression sums, k = 12, 99.9% distance filter (fit of Figure 5). Compared with the fold-change rule of Figure 5. Nothing is fitted.
# Run from the repository root, after 48_condition_figures.R:
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/49_angle_markers.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(Matrix)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
DRAFT_DIR <- "out/tcga-hnsc/former-figure5"
args <- as.numeric(commandArgs(trailingOnly = T))
if (length(args) == 0) args <- c(30, 50, 30, 25)
ANGLE <- args[[1]]
N_TOP <- args[[2]]
CHECK_ANGLE <- args[[3]]
N_CHECK <- args[[4]]
OUT_DIR <- if (ANGLE == 30) "out/tcga-hnsc/plots/angle-markers" else f("out/tcga-hnsc/plots/angle-markers_{ANGLE}deg-top{N_TOP}")
K <- 12
MIN_COSINE <- cospi(ANGLE / 180)
MAIN <- f("Angle {ANGLE}\u00b0, top {N_TOP}")
CHECK <- f("Angle {CHECK_ANGLE}\u00b0, top {N_CHECK}")

INK <- "#202b3a"
GREY <- "#666666"
LABELS <- c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle")
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#4D4D4D", "#1F77B4", "#D9B300", "#2CA02C", "#8E5BBF", "#E377C2", "#00806A", "#17BECF", "#8B0000")
CCOL <- setNames(COLORS, LABELS)
ORDER <- c("Immune", "Fibroblast", "Muscle", "HPV-associated", "NRF2", "Technical", "C1", "C3", "C6", "C9", "C10", "C11")

source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F)
theme_set(theme_classic(base_size = 11, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK),
  axis.text = element_text(colour = INK),
  strip.background = element_blank(),
  strip.text = element_text(size = 11, face = "bold", hjust = 0),
  plot.title = element_text(size = 12, face = "bold"),
  plot.subtitle = element_text(size = 10, colour = GREY),
  plot.title.position = "plot"
))
minus <- \(x) sub("-", "\u2212", x)
save_plot <- function(p, name, width, height) {
  ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 300, bg = "white")
  ggsave(file.path(OUT_DIR, f("{name}.pdf")), p, width = width, height = height, device = cairo_pdf, bg = "white")
}


# ---- Markers ----
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/{K}_0_1_{1:8}.rds"), readRDS))
space <- readRDS("out/tcga-hnsc/plots/conditions_cache.rds")$space[[as.character(K)]]
points <- space$genes[, 2:K]  # dimension 1 is constant
corners <- space$gene_corners[, 2:K]
rownames(points) <- rownames(fit$profile)

unit_rows <- \(x) x / sqrt(rowSums(x^2))
cosine <- tcrossprod(unit_rows(points), unit_rows(corners))
cat("genes within the angle of two corners (nearest is used):", sum(rowSums(cosine >= MIN_COSINE) > 1), "\n")
fold <- get_fold_change(fit$profile)
nearest <- max.col(cosine, ties.method = "first")
gene_dt <- data.table(
  gene = rownames(points),
  corner = nearest,
  label = LABELS[nearest],
  cosine = cosine[cbind(seq_along(nearest), nearest)],
  zero_distance = sqrt(rowSums(points^2)),
  fold_change = 2^fold[cbind(seq_along(nearest), nearest)]
)
gene_dt[["angle"]] <- acos(pmin(gene_dt$cosine, 1)) * 180 / pi
marker_dt <- gene_dt[cosine >= MIN_COSINE][order(corner, -zero_distance)]
marker_dt[["rank"]] <- rowid(marker_dt$corner)
n_within <- marker_dt[, .N, by = corner][order(corner), N]
top <- marker_dt[rank <= N_TOP]

fold_markers <- fread(file.path(DRAFT_DIR, "markers_v4.csv"))  # the markers of Figure 5
rules <- list(
  lapply(1:K, \(j) top[corner == j, gene]),
  lapply(1:K, \(j) gene_dt[corner == j & cosine >= cospi(CHECK_ANGLE / 180)][order(-zero_distance)][seq_len(min(.N, N_CHECK)), gene]),
  lapply(1:K, \(j) fold_markers[corner == j, gene])
) %>%
  setNames(c(MAIN, CHECK, "Fold change (Figure 5)"))


# ---- Scores in single cells, as in Figure 5C (tables_v5.R) ----
cell <- fread(file.path(DRAFT_DIR, "cells_v4.csv"))[, .(cell, sample, patient, tissue, hpv, type)]
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
mu <- Matrix::rowMeans(sc)
bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu))
by_bin <- split(names(bin), bin)
score_cells <- function(genes) {
  g <- intersect(genes, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}
scores <- lapply(rules, \(sets) sapply(sets, score_cells))
means <- lapply(scores, function(s) {
  data.table(type = cell$type, s)[, lapply(.SD, mean), by = type] %>%
    melt(id.vars = "type", variable.name = "corner", value.name = "mean") %>%
    `[`(, .(type, corner = as.integer(sub("V", "", corner)), mean))
}) %>%
  rbindlist(idcol = "rule")
old <- fread(file.path(DRAFT_DIR, "celltype_v5.csv"), header = T) %>%
  melt(id.vars = "type", variable.name = "corner", value.name = "old", variable.factor = F)
old[["corner"]] <- as.integer(old$corner)
check <- merge(means[rule == "Fold change (Figure 5)"], old, by = c("type", "corner"))
stopifnot(nrow(check) == 120, max(abs(check$mean - check$old)) < 1e-8)  # same scores as in Figure 5C

get_auc <- \(s, p) (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p)
top_type <- old[, .(type = type[which.max(old)]), by = corner][order(corner), type]  # reference: highest cell type with the Figure 5 rule
summary_dt <- lapply(names(rules), function(rule_now) {
  m <- means[rule == rule_now]
  data.table(
    rule = rule_now,
    corner = 1:K,
    label = LABELS,
    markers = lengths(rules[[rule_now]]),
    in_cells = sapply(rules[[rule_now]], \(g) sum(g %in% rownames(sc))),
    detected = sapply(rules[[rule_now]], \(g) median(Matrix::rowMeans(sc[intersect(g, rownames(sc)), , drop = F] > 0))),
    highest = sapply(1:K, \(j) m[corner == j, type[which.max(mean)]]),
    reference_type = top_type,
    auc = sapply(1:K, \(j) get_auc(scores[[rule_now]][, j], cell$type == top_type[[j]]))
  )
}) %>%
  rbindlist()
hpv_dt <- lapply(names(rules), function(rule_now) {
  data.table(cell, s = scores[[rule_now]][, 2])[type == "Malignant cells", .(score = mean(s), n = .N), by = .(patient, sample, hpv)][n >= 20] %>%
    `[`(, .(rule = rule_now, hpv_auc = get_auc(score, hpv == "HPV+"), positive = sum(hpv == "HPV+"), negative = sum(hpv != "HPV+")))
}) %>%
  rbindlist()
overlap <- data.table(
  corner = 1:K, label = LABELS, within_angle = n_within, angle = lengths(rules[[1]]), fold = lengths(rules[[3]]),
  shared = mapply(\(a, b) length(intersect(a, b)), rules[[1]], rules[[3]]),
  median_fold = top[order(corner), .(m = median(fold_change)), by = corner]$m,
  above_2fold = top[order(corner), .(m = sum(fold_change >= 2)), by = corner]$m
)
options(width = 200)
print(overlap)
print(summary_dt[, .(rule, label, markers, in_cells, detected = round(detected, 3), highest, reference_type, auc = round(auc, 3))])
print(hpv_dt)
top[["shared_with_figure5"]] <- mapply(\(g, j) g %in% rules[[3]][[j]], top$gene, top$corner)
fwrite(top[, .(corner, label, rank, gene, angle, zero_distance, fold_change, shared_with_figure5)], file.path(OUT_DIR, f("markers_angle{ANGLE}_top{N_TOP}.csv")))
fwrite(merge(summary_dt, overlap[, .(corner, within_angle, shared)], by = "corner")[order(rule, corner)], file.path(OUT_DIR, "summary.csv"))


# ---- 1. Selection ----
all_dt <- data.table(gene = rep(rownames(points), K), corner = rep(1:K, each = nrow(points)), angle = acos(pmin(pmax(as.vector(cosine), -1), 1)) * 180 / pi, zero_distance = rep(gene_dt$zero_distance, K))
all_dt[["panel"]] <- factor(LABELS[all_dt$corner], ORDER)
sel <- merge(all_dt, top[, .(gene, corner, rank)], by = c("gene", "corner"))
title_of <- setNames(f("{LABELS} ({n_within} genes, {lengths(rules[[1]])} used)"), LABELS)
p1 <- ggplot(all_dt, aes(angle, zero_distance)) +
  ggrastr::geom_point_rast(size = 0.2, colour = "#C3C8CF", raster.dpi = 300) +
  geom_vline(xintercept = ANGLE, linetype = 2, linewidth = 0.3, colour = GREY) +
  geom_point(data = sel, aes(colour = panel), size = 0.9) +
  ggrepel::geom_text_repel(data = sel[rank <= 4], aes(label = gene), size = 2.6, colour = INK, seed = 1, max.overlaps = Inf, segment.size = 0.2, min.segment.length = 0.1, force = 3, max.time = 3) +
  facet_wrap(vars(panel), ncol = 4, labeller = as_labeller(title_of)) +
  scale_colour_manual(values = CCOL, guide = "none") +
  scale_x_continuous(breaks = seq(0, 180, 45)) +
  scale_y_log10(expand = expansion(mult = c(0.03, 0.12))) +
  labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = "Marker selection by angle",
    subtitle = f("Every panel shows all {format(nrow(points), big.mark = ',')} genes. Color: within {ANGLE}\u00b0 (dashed), nearest to this corner, and among the {N_TOP} farthest from zero. Four farthest named."))
save_plot(p1, "01_selection", 14, 9.5)


# ---- 2. Simplex ----
corner_layer <- function(d) {
  list(
    geom_point(data = d, aes(fill = label), shape = 23, size = 2.4, stroke = 0.4, colour = "black"),
    ggrepel::geom_label_repel(data = d, aes(label = label), size = 2.7, colour = INK, fill = scales::alpha("white", 0.8), label.padding = 0.1, seed = 1, max.overlaps = Inf, segment.size = 0.25, min.segment.length = 0.1, force = 4, box.padding = 0.4, max.iter = 50000, max.time = 5),
    scale_fill_manual(values = CCOL, guide = "none"),
    scale_colour_manual(values = CCOL, na.value = "#D3D3D3", guide = "none")
  )
}
colour_of <- function(sets) setNames(rep(LABELS, lengths(sets)), unlist(sets))[rownames(points)]
pairs <- lapply(seq(2, K, 2), \(d) if (d == K) c(d - 1, d) else c(d, d + 1))
p2 <- lapply(pairs, function(dims) {
  d <- data.table(x = space$genes[, dims[[1]]], y = space$genes[, dims[[2]]], colour = colour_of(rules[[1]]))[order(!is.na(colour))]
  cd <- data.table(x = space$gene_corners[, dims[[1]]], y = space$gene_corners[, dims[[2]]], label = LABELS)
  ggplot(d, aes(x, y)) +
    ggrastr::geom_point_rast(aes(colour = colour, size = is.na(colour)), raster.dpi = 300) +
    scale_size_manual(values = c("TRUE" = 0.3, "FALSE" = 0.9), guide = "none") +
    corner_layer(cd) +
    scale_x_continuous(expand = expansion(mult = 0.1)) +
    scale_y_continuous(expand = expansion(mult = 0.1)) +
    labs(x = f("Dimension {dims[[1]]}"), y = f("Dimension {dims[[2]]}"))
}) %>%
  wrap_plots(ncol = 3) +
  plot_annotation(title = "Genes in the simplex, markers by angle in color", subtitle = f("Within {ANGLE}\u00b0 of the corner, at most {N_TOP} per corner. Diamonds: fitted corners. The angle uses all dimensions 2 to 12, so markers can look far from their corner in one plot."))
save_plot(p2, "02_simplex", 14, 9.4)


# ---- 3. UMAP ----
n_genes <- nrow(points)
umap_corners <- data.table(space$gene_umap[n_genes + seq_len(K)], label = LABELS)
plot_umap <- function(rule_now, subtitle) {
  d <- data.table(space$gene_umap[seq_len(n_genes)], colour = colour_of(rules[[rule_now]]))[order(!is.na(colour))]
  ggplot(d, aes(x, y)) +
    ggrastr::geom_point_rast(aes(colour = colour, size = is.na(colour)), raster.dpi = 300) +
    scale_size_manual(values = c("TRUE" = 0.3, "FALSE" = 0.9), guide = "none") +
    corner_layer(umap_corners) +
    labs(x = NULL, y = NULL, title = rule_now, subtitle = subtitle) +
    theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank())
}
p3 <- plot_umap(MAIN, f("{sum(lengths(rules[[1]]))} markers")) +
  plot_umap("Fold change (Figure 5)", f("{sum(lengths(rules[[3]]))} markers, at least 2-fold, at most 100 per corner"))
save_plot(p3, "03_umap", 13, 6.6)


# ---- 4. Single cells, as in Figure 5C ----
TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells")
short <- sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T))
means[["s"]] <- means[, (mean - min(mean)) / (max(mean) - min(mean)), by = .(rule, corner)]$V1
means <- merge(means, summary_dt[, .(rule, corner, in_cells)], by = c("rule", "corner"))
means[["type"]] <- factor(means$type, TYPES, short)
plot_means <- function(rule_now) {
  d <- means[rule == rule_now]
  row_names <- unique(d[, .(corner, row = paste0(LABELS[corner], " (", in_cells, ")"))])
  d <- merge(d, row_names, by = "corner")
  d[["row"]] <- factor(d$row, rev(row_names[match(ORDER, LABELS[corner]), row]))
  ggplot(d, aes(type, row, fill = s)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = s > 0.55), size = 2.6) +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Color scaled per row") +
    labs(x = NULL, y = NULL, title = rule_now) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), axis.line = element_blank(), axis.ticks = element_blank(), legend.position = "bottom", plot.title.position = "panel")
}
p4 <- wrap_plots(lapply(names(rules), plot_means), nrow = 1, guides = "collect") +
  plot_annotation(title = "Mean marker score per cell type, GSE181919 (54,239 cells)", subtitle = "Markers minus control genes of similar expression, as in Figure 5C. In parentheses: markers found in the single-cell data.") &
  theme(legend.position = "bottom")
save_plot(p4, "04_single_cell_means", 17, 5.8)

key <- \(v) gsub("-", ".", v, fixed = T)
score_dt <- data.table(cell[, .(cell, type, hpv)], scores[[MAIN]])
all_map <- fread(file.path(DRAFT_DIR, "kleverov_cells.csv"))[, .(cell = key(cell), x = tsne_1, y = tsne_2)] %>%
  merge(score_dt, by = "cell")
malignant_map <- fread(file.path(DRAFT_DIR, "kleverov_malignant.csv"))[, .(cell = key(cell), x = umap_1, y = umap_2)] %>%
  merge(score_dt, by = "cell")
stopifnot(nrow(all_map) == 54239, nrow(malignant_map) == 5113)
bare <- theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank(), axis.title = element_blank(), plot.title = element_text(size = 11, face = "plain"))
TCOL <- setNames(c("#1F77B4", "#9CC9EA", "#5E4FA2", "#C3B1E1", "#8F8F8F", "#2CA02C", "#8A8B3A", "#8B0000", "#F7B7A3", "#C46A55"), TYPES)
score_map <- function(j, from, size) {
  d <- data.table(x = from$x, y = from$y, s = from[[f("V{j}")]])
  q <- quantile(d$s, c(0.01, 0.998))
  d[["s"]] <- (pmin(pmax(d$s, q[[1]]), q[[2]]) - q[[1]]) / (q[[2]] - q[[1]])
  ggplot(d[order(s)], aes(x, y)) +
    ggrastr::geom_point_rast(aes(colour = s), size = size, stroke = 0, raster.dpi = 300) +
    scale_colour_gradientn(colours = c("#E4E7EA", "#A9C6DA", "#1F5F8B", "#0B2F4A"), limits = c(0, 1), breaks = c(0, 1), labels = c("low", "high"), name = "Marker score per cell") +
    labs(title = LABELS[[j]]) +
    bare
}
set.seed(1)
type_map <- ggplot(all_map[sample(.N)], aes(x, y)) +
  ggrastr::geom_point_rast(aes(colour = type), size = 0.3, stroke = 0, raster.dpi = 300) +
  scale_colour_manual(values = TCOL, breaks = TYPES, labels = short, name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 2.5), ncol = 1)) +
  labs(title = "All cells: published types") +
  bare
hpv_map <- ggplot(malignant_map[sample(.N)], aes(x, y)) +
  ggrastr::geom_point_rast(aes(colour = hpv), size = 0.7, stroke = 0, raster.dpi = 300) +
  scale_colour_manual(values = c("HPV+" = "#D62728", "HPV-" = "#9A9FA5"), labels = minus, name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 2.5))) +
  labs(title = "Malignant cells: HPV status") +
  bare
p5 <- (wrap_plots(c(list(type_map), lapply(c(5, 7, 12, 3), score_map, all_map, 0.3)), nrow = 1) /
  wrap_plots(c(list(hpv_map), lapply(c(2, 8, 1, 4), score_map, malignant_map, 0.7)), nrow = 1)) +
  plot_layout(guides = "collect") +
  plot_annotation(title = f("Marker scores in single cells: {MAIN}"), subtitle = "Coordinates of Kleverov et al.: t-SNE of all cells (top), UMAP of malignant cells (bottom). Each score map is scaled separately and clipped at the 1st and 99.8th percentiles.")
save_plot(p5, "05_single_cell_maps", 18, 7.4)
cat("done\n")
