# Figure 4A (candidate for Figure 4, 180 x 138 mm): writes the raw SVG that assemble.py turns into layers and named groups.
# Run from the repository root: Rscript figure/fig4A/render_plots.R
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2)})
read_in <- \(file) fread(file.path("figure/fig4A/data", file)); FONT <- "Liberation Sans"; INK <- "#202b3a"; GREY <- "#555555"; LW <- 0.18; mm <- \(pt) pt / .pt
SUMS <- c(uniform = "Uniform", expression = "Empirical", Landa = "Landa"); COL <- c(Uniform = "#D55E00", Empirical = "#009E73", Landa = "#4B2E83")
sums <- \(x) factor(SUMS[x], SUMS); minus <- \(x) sub("-", "−", x)
theme_set(theme_classic(base_size = 6, base_family = FONT) + theme(
  text = element_text(colour = INK), plot.title = element_text(size = 6, colour = INK, margin = margin(b = 1)), plot.subtitle = element_text(size = 5.5, colour = GREY, margin = margin(b = 2)),
  axis.title = element_text(size = 5.5), axis.text = element_text(size = 5, colour = INK), axis.line = element_line(linewidth = LW), axis.ticks = element_line(linewidth = LW), axis.ticks.length = unit(0.55, "mm"),
  strip.text = element_text(size = 5.5, colour = INK, margin = margin(0.6, 0, 0.6, 0, "mm")), strip.background = element_rect(fill = "white", colour = "#595959", linewidth = LW), panel.spacing = unit(1.2, "mm"),
  legend.text = element_text(size = 5, margin = margin(l = 1)), legend.title = element_blank(), legend.key.size = unit(2, "mm"), legend.margin = margin(0, 0, 0, 0), legend.box.spacing = unit(0.8, "mm"), legend.key.spacing.x = unit(1.2, "mm"), legend.key.spacing.y = unit(0.35, "mm"),
  plot.margin = margin(1, 1, 1, 1)))
DATASET <- c(DS1 = "DS1 (breast)", DS2 = "DS2 (colorectal)", DS3 = "DS3 (breast)", DS4 = "DS4 (colorectal)")

# A: known proportions, samples ordered by cancer share; genes by mean expression
CELL <- c(cancer = "Cancer", fibroblasts = "Fibroblasts", endothelial.cells = "Endothelial", macrophages = "Macrophages", monocytes = "Monocytes", myeloid.dendritic.cells = "Dendritic", NK.cells = "NK", memory.CD8.T.cells = "CD8 T, memory",
  naive.CD4.T.cells = "CD4 T, naive", memory.CD4.T.cells = "CD4 T, memory", regulatory.T.cells = "T, regulatory", naive.B.cells = "B, naive")
CCOL <- setNames(c("#8A8F96", "#C9A66B", "#8A8B3A", "#A34A5A", "#D98C98", "#F0C3C9", "#0B5C73", "#2F86A6", "#6FB3CC", "#A5D2E2", "#D2E8F0", "#E9D66B"), CELL)
p <- read_in("A_proportions.csv"); stopifnot(setequal(p$cell, names(CELL))); p[, cell := factor(CELL[cell], CELL)]
p <- merge(p, p[cell == "Cancer", .(sample, x = frank(-proportion, ties.method = "first")), by = dataset], by = c("dataset", "sample"))
pA1 <- ggplot(p, aes(x, proportion, fill = cell)) + geom_col(width = 1, colour = "white", linewidth = 0.05) + facet_grid(cols = vars(dataset), scales = "free_x", space = "free_x", labeller = as_labeller(DATASET)) +
  scale_fill_manual(values = CCOL) + scale_x_continuous(expand = c(0, 0), breaks = NULL) + scale_y_continuous(expand = c(0, 0), breaks = c(0, 0.5, 1)) + labs(x = "Mixtures by cancer proportion (30, 30, 18 and 18)", y = "Known RNA proportion") + guides(fill = guide_legend(ncol = 1))
GCOL <- c(Rare = "#D9DCE0", Other = "#9AA3AD", Abundant = "#3E4854"); g <- read_in("A_genes.csv")[, .(genes = sum(genes) / 4), by = .(group, bin)][bin >= -3]
g[, group := factor(group, names(GCOL))]; n <- read_in("A_genes.csv")[, .(n = sum(genes) / 4), by = group]; f <- glue::glue; big <- \(x) format(round(n[group == x, n]), big.mark = ",")
pA2 <- ggplot(g, aes(bin + 0.125, genes, fill = group)) + geom_col(width = 0.25, colour = "white", linewidth = 0.05) +
  scale_fill_manual(values = GCOL, labels = c(Rare = f("Rare: below 1 ({big('Rare')})"), Other = f("Other ({big('Other')})"), Abundant = "Abundant: top 400")) + scale_x_continuous(breaks = -3:5, labels = c("0.001", "0.01", "0.1", "1", "10", "100", "1,000", "10,000", "100,000"), expand = c(0.01, 0)) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05))) + labs(x = "Mean expression (counts per million)", y = "Genes", title = "Mean number of genes per expression bin") + theme(legend.position = "inside", legend.position.inside = c(0.01, 1), legend.justification = c(0, 1), legend.background = element_blank())

# B: variance of Z by gene group, split by what the known proportions explain (all detected genes)
b <- read_in("B_variance.csv")[depth == "coding"][, `:=`(type = sums(type), group = factor(group, c("Abundant", "Other", "Rare")))]; PART <- c(unexplained = "Not explained", explained = "Explained by the known proportions")
m <- b[, .(unexplained = 100 * mean(share * unexplained), explained = 100 * mean(share * (1 - unexplained))), by = .(type, group)] %>% melt(id.vars = c("type", "group"), variable.name = "part"); m[, part := factor(PART[as.character(part)], PART)]
pB <- ggplot(m, aes(group, value)) + geom_col(aes(fill = part), width = 0.72) + geom_point(data = b, aes(y = 100 * share), size = 0.55, stroke = 0, position = position_jitter(width = 0.13, height = 0, seed = 1), colour = "#161616") + facet_grid(cols = vars(type)) +
  scale_fill_manual(values = setNames(c("#CC79A7", "#0072B2"), PART)) + scale_y_continuous(expand = expansion(mult = c(0, 0.04)), limits = c(0, 100)) + labs(x = "Gene group (all detected genes)", y = "% of variance of Z") + theme(legend.position = "bottom")

# C: subspace score when genes are removed; thin lines, datasets; thick lines, mean
s <- read_in("C_sweep.csv")[, .(score = mean(score)), by = .(low, top, dataset, type)][, type := sums(type)]
lines <- \(d, cut, title, xlab) ggplot(d, aes(x, score, colour = type)) + geom_vline(xintercept = cut, linetype = "dashed", linewidth = LW, colour = GREY) + geom_line(aes(group = paste(type, dataset)), alpha = 0.28, linewidth = 0.18) +
  geom_line(data = d[, .(score = mean(score)), by = .(x, type)], aes(group = type, linetype = type), linewidth = 0.28) + geom_point(data = d[, .(score = mean(score)), by = .(x, type)], aes(shape = type, size = type), stroke = 0.25) +
  scale_colour_manual(values = COL) + scale_linetype_manual(values = c("solid", "solid", "22")) + scale_shape_manual(values = c(16, 16, 1)) + scale_size_manual(values = c(0.8, 0.8, 1.4)) + scale_y_continuous(limits = c(0, 1), expand = c(0, 0)) + labs(title = title, x = xlab, y = "Subspace score") + theme(legend.position = "none")
low <- s[top == 0 & low %in% c(0, .01, .03, .1, .3, 1, 3, 10)][, x := factor(low)]; top <- s[low == 0 & top %in% c(0, 50, 100, 200, 400, 800)][, x := factor(top)]
pC1 <- lines(low, which(levels(low$x) == "1"), "Rare genes removed", "Lowest mean kept (counts per million)"); pC2 <- lines(top, which(levels(top$x) == "400"), "Abundant genes removed", "Number of top genes removed") + labs(y = NULL)

# D: deconvolution error for four gene sets (best of 8 starts)
e <- read_in("D_deconvolution.csv")[, type := sums(type)]; k <- e[, .(lo = min(genes), hi = max(genes)), by = set]; SET <- c(all = "All detected genes", low1 = "Without rare genes", top400 = "Without abundant genes", low1top400 = "Without both")
e[, set := factor(SET[set], SET)]; dodge <- position_dodge(0.78); md <- e[, .(error = median(error)), by = .(set, type)]; ch <- unique(e[, .(set, type, dataset, chance)])[, .(chance = mean(chance)), by = .(set, type)]; print(dcast(md, set ~ type, value.var = "error"))
pD <- ggplot(e, aes(type, error, colour = type)) + geom_point(size = 0.5, stroke = 0, alpha = 0.55, position = position_jitter(width = 0.2, height = 0, seed = 1)) + geom_boxplot(outlier.shape = NA, linewidth = LW, width = 0.62, fill = NA, colour = "#222222", staplewidth = 0) +
  geom_segment(data = ch, aes(x = as.integer(type) - 0.42, xend = as.integer(type) + 0.42, y = chance, yend = chance), linetype = "22", linewidth = 0.2, colour = GREY) +
  geom_text(data = md, aes(y = 1.08, label = sprintf("%.2f", error)), size = mm(5.5), family = FONT, colour = INK) + facet_grid(cols = vars(set)) + scale_colour_manual(values = COL, guide = "none") +
  scale_y_continuous(breaks = seq(0, 1, 0.25), limits = c(0, 1.13), expand = expansion(mult = c(0.01, 0))) + labs(x = NULL, y = "Deconvolution error (1 − r²)")
kd <- data.table(type = factor(SUMS, SUMS), x = c(0, 17, 37))
key <- ggplot(kd, aes(x, 0, colour = type)) + geom_segment(aes(xend = x + 4, yend = 0, linetype = type), linewidth = 0.28) + geom_point(aes(x = x + 2, shape = type, size = type), stroke = 0.25) + geom_text(aes(x = x + 5, label = type), hjust = 0, size = mm(5), family = FONT, colour = INK) +
  scale_colour_manual(values = COL) + scale_linetype_manual(values = c("solid", "solid", "22")) + scale_shape_manual(values = c(16, 16, 1)) + scale_size_manual(values = c(0.8, 0.8, 1.4)) + scale_x_continuous(limits = c(0, 50), expand = c(0, 0)) + theme_void() + theme(legend.position = "none")

place <- \(plot, x, y, w, h) print(plot, vp = grid::viewport(x = unit(x, "mm"), y = unit(138 - y, "mm"), width = unit(w, "mm"), height = unit(h, "mm"), just = c("left", "top")))
dir.create("out/figures/fig4A/svg", showWarnings = F, recursive = T); svglite::svglite("out/figures/fig4A/svg/raw.svg", width = 180 / 25.4, height = 138 / 25.4, fix_text_size = F)
grid::grid.newpage(); place(pA1, 1, 6, 111, 39); place(pA2, 116, 6, 63, 39); place(pB, 1, 52, 78, 41); place(pC1, 84, 52, 49, 37.5); place(pC2, 133, 52, 46, 37.5)
place(key, 109, 90, 50, 3); place(pD, 1, 99, 178, 38); invisible(dev.off())
