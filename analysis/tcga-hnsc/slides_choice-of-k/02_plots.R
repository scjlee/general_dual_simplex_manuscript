# Slides for the choice of k. Needs the objects of 01_load.R in the same R session.
# Corner names are those of Figure 5 at every k, so the same name is the same kind of corner in all plots.
# (The older plots renumber C1, C2, ... within each k.)

INK <- "#202b3a"
GREY <- "#666666"
CORNER_COLORS <- c(
  "Immune" = "#1F77B4", "Fibroblast" = "#2CA02C", "Muscle" = "#8B0000", "HPV-associated" = "#D62728", "NRF2 + HPV" = "#B0479E", "NRF2" = "#8E5BBF",
  "Technical" = "#4D4D4D", "C1" = "#7B4B2A", "C2" = "#F28E1C", "C3" = "#D9B300", "C4" = "#E377C2", "C5" = "#00806A", "C6" = "#17BECF", "Other" = "#A9B0B8"
)

# Names in fit order. From NAMES of 68_small_steps_ks_figures.R, translated to Figure 5 (C3, C6, C9, C10, C11 there are C2, C3, C4, C5, C6 here).
# k = 5 and 7: by the correlations with k = 12. "A + B": one corner for two. Corners without a counterpart at k = 12 carry a marker gene.
CORNERS <- list(
  "5" = c("CXCL10", "NRF2 + HPV", "C2 + C4", "Fibroblast", "C6"),
  "7" = c("NRF2 + HPV", "CXCL10", "C2 + C4", "Fibroblast", "C6", "C5", "Muscle"),
  "9" = c("NRF2 + HPV", "C1", "Immune", "C2 + C4", "Technical", "Fibroblast", "C5", "C6", "Muscle"),
  "10" = c("NRF2 + HPV", "C1", "Immune", "C2", "Technical", "C4", "Fibroblast", "C6", "C5", "Muscle"),
  "11" = c("NRF2 + HPV", "C1", "C2", "Technical", "Immune", "C3 + HPV", "C4", "Fibroblast", "C6", "C5", "Muscle"),
  "12" = c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "C5", "Muscle"),
  "13" = c("C1", "HPV-associated", "Technical", "C2", "Immune", "C3", "NRF2", "Fibroblast", "C4", "C6", "LCE5A", "C5", "Muscle"),
  "14" = c("C1", "KRTAP5-9 + HPV", "Technical", "HPV-associated", "C2", "Immune", "C3", "SPRR2", "Fibroblast", "NRF2", "C4", "C6", "C5", "Muscle"),
  "16" = c("C1", "KRTAP5-9 + HPV", "HPV-associated", "C2", "Technical", "Immune", "C3", "COL7A1", "SPRR2", "NRF2", "Fibroblast", "C4", "LCE5A", "C6", "C5", "Muscle"),
  "18" = c("C1", "C2", "KRTAP5-9", "Technical", "HPV-associated", "COL7A1", "Immune", "C3", "NTS", "MUCL1", "SPRR2", "Fibroblast", "C4", "NRF2", "LCE5A", "C6", "C5", "Muscle")
)
stopifnot(identical(lengths(CORNERS), sapply(best, \(x) length(x$mass))))
KIND <- c("C2 + C4" = "C2", "C3 + HPV" = "HPV-associated", "KRTAP5-9 + HPV" = "NRF2 + HPV")
color_of <- function(name) {
  name <- fcoalesce(KIND[name], name)
  factor(ifelse(name %in% names(CORNER_COLORS), name, "Other"), names(CORNER_COLORS))
}
corners <- lapply(KS, \(k) data.table(k, corner = seq_len(k), name = CORNERS[[as.character(k)]])) %>%
  rbindlist() %>%
  merge(readouts, by = c("k", "corner"))
corners[["kind"]] <- color_of(corners$name)
corners[["n_markers"]] <- unlist(lapply(markers, lengths))
corners[["tumor"]] <- unlist(lapply(share, \(s) rowMeans(s[, is_tumor])))
corners[["normal"]] <- unlist(lapply(share, \(s) rowMeans(s[, !is_tumor])))
fwrite(corners, file.path(OUT_DIR, "corners.csv"))

theme_set(theme_classic(base_size = 15, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK),
  axis.text = element_text(colour = INK),
  strip.background = element_blank(),
  strip.text = element_text(size = 14, face = "bold", hjust = 0),
  plot.title = element_text(size = 19, face = "bold"),
  plot.subtitle = element_text(size = 13, colour = GREY),
  plot.title.position = "plot"
))
save_slide <- \(p, name, width = 13.33, height = 7.5) ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 200, bg = "white")
k_axis <- \(k) factor(k, KS)
facet_k <- \(k) factor(f("k = {k}"), f("k = {KS}"))
SAMPLES_NOTE <- "502 tumors + 44 normal tissues, 99% distance filter, Empirical marginals"


# ---- 1. Random starts ----
STATUS <- c("Same corners, finished", "Same corners, loss still falling", "Different corners, loss still falling", "Different corners, finished")
starts[["same"]] <- starts$lowest_r > 0.95
starts[["falling"]] <- starts$late_change > 0.001  # rule of 68_small_steps_ks_figures.R: loss fell by more than 0.1% in the last 10% of iterations
starts[["status"]] <- factor(starts[, fcase(same & !falling, STATUS[[1]], same & falling, STATUS[[2]], !same & falling, STATUS[[3]], default = STATUS[[4]])], STATUS)
fwrite(starts, file.path(OUT_DIR, "starts.csv"))
start_n <- starts[, .N, by = .(k, status)]
p_starts <- ggplot(start_n, aes(k_axis(k), N, fill = status)) +
  geom_col(width = 0.72, colour = "white", linewidth = 0.8, position = position_stack(reverse = T)) +
  geom_text(aes(label = N, colour = status), position = position_stack(vjust = 0.5, reverse = T), size = 5, show.legend = F) +
  scale_fill_manual(values = setNames(c("#1f5fae", "#9cc4ef", "#f7c59f", "#d9480f"), STATUS), name = NULL, drop = F) +
  scale_colour_manual(values = setNames(c("white", INK, INK, "white"), STATUS)) +
  scale_y_continuous(breaks = c(0, 4, 8), expand = expansion(mult = c(0, 0.03))) +
  labs(x = "k", y = "Random starts")
save_slide(
  p_starts + theme(legend.position = "top", legend.justification = "left") + guides(fill = guide_legend(nrow = 2, byrow = T)) +
    labs(title = "Do the random starts find the same corners?", subtitle = f("8 starts per k, each compared with the start with the lowest loss (same: Spearman \u03c1 > 0.95 for every corner).\n{SAMPLES_NOTE}.")),
  "1_random_starts"
)


# ---- 2. Best corner for each readout ----
PANELS <- c("HPV" = "HPV status (AUC)", "NRF2" = "NRF2 pathway mutation (AUC)", "TCR" = "T-cell receptor reads (\u03c1)", "low_RIN" = "Technical: low RIN (\u03c1)", "plate" = "Technical: plate (adjusted R\u00b2)")
top <- copy(corners)
top[["low_RIN"]] <- -top$RIN
top <- melt(top, id.vars = c("k", "corner", "name", "kind"), measure.vars = names(PANELS), variable.name = "readout")[, .SD[which.max(value)], by = .(k, readout)]
top[["panel"]] <- factor(PANELS[as.character(top$readout)], PANELS)
fwrite(top[, .(k, readout, corner, name, value)], file.path(OUT_DIR, "best_corner_per_readout.csv"))
floor_dt <- data.table(panel = factor(PANELS, PANELS), value = c(0.5, 0.5, 0, 0, 0), top = c(1, 1, 1, 0.6, 0.6)) %>% melt(id.vars = "panel", value.name = "value")
plot_top <- function(d, ncol) {
  ggplot(d, aes(k_axis(k), value)) +
    geom_blank(data = floor_dt[panel %in% d$panel], aes(x = NULL)) +
    geom_line(aes(group = 1), linewidth = 0.8, colour = "#C3C9D0") +
    geom_point(aes(fill = kind), shape = 21, size = 4.2, colour = "white", stroke = 0.7, show.legend = T) +
    geom_text(aes(label = sprintf("%.2f", value)), size = 3.9, vjust = -1.1, colour = INK) +
    facet_wrap(vars(panel), ncol = ncol, scales = "free_y", axes = "all") +
    scale_fill_manual(values = CORNER_COLORS, breaks = \(x) intersect(names(CORNER_COLORS), as.character(d$kind)), name = "Best corner") +
    scale_y_continuous(expand = expansion(mult = c(0, 0.08))) +
    labs(x = "k", y = NULL)
}
save_slide(
  plot_top(top, 3) + theme(legend.position = "inside", legend.position.inside = c(0.84, 0.22)) +
    labs(title = "How closely does the best corner follow each measurement?", subtitle = "502 tumors, positive associations only. AUC axes start at 0.5 (chance). These measurements also guided the choice of k = 12.\nk = 11: the best HPV corner is mixed with C3. k = 14: the best HPV corner is mixed with NRF2."),
  "2_best_corner_per_measurement"
)


# ---- 3. HPV and NRF2: one corner or two? ----
split <- copy(corners)
split[["panel"]] <- facet_k(split$k)
split[["shown"]] <- split$HPV >= 0.75 | split$NRF2 >= 0.65
p_split <- ggplot(split, aes(HPV, NRF2)) +
  geom_vline(xintercept = 0.5, linewidth = 0.3, colour = "#C3C9D0") +
  geom_hline(yintercept = 0.5, linewidth = 0.3, colour = "#C3C9D0") +
  geom_point(data = split[shown == F], colour = "#C3C9D0", size = 2) +
  geom_point(data = split[shown == T], aes(fill = kind), shape = 21, size = 4, colour = "white", stroke = 0.6) +
  ggrepel::geom_text_repel(data = split[shown == T], aes(label = name), size = 3.7, colour = INK, seed = 3, box.padding = 0.45, min.segment.length = 0.2, segment.size = 0.25, max.overlaps = Inf) +
  facet_wrap(vars(panel), ncol = 5, axes = "all") +
  scale_fill_manual(values = CORNER_COLORS, guide = "none") +
  scale_x_continuous(limits = c(0.1, 1.02), breaks = c(0.25, 0.5, 0.75, 1)) +
  scale_y_continuous(limits = c(0.3, 0.92), breaks = c(0.4, 0.6, 0.8)) +
  labs(x = "AUC for HPV status", y = "AUC for NRF2 pathway mutation", title = "From k = 12 on, HPV and NRF2 have separate corners",
    subtitle = "Each point is one corner. Named: HPV AUC at least 0.75 or NRF2 AUC at least 0.65. Lines: chance (0.5). 483 tumors with HPV status, 495 with mutation data.")
save_slide(p_split, "3_HPV_and_NRF2_separation")


# ---- 4. Corners across k ----
ROWS <- c("Technical", "C1", "Fibroblast", "Muscle", "Immune", "C3", "HPV-associated", "NRF2", "KRTAP5-9", "NTS", "C5", "C6", "C4", "SPRR2", "LCE5A", "C2", "COL7A1", "MUCL1")
row_of <- setNames(seq_along(ROWS), ROWS)
row_of <- c(row_of, "NRF2 + HPV" = 7.5, "C2 + C4" = 14.5, "C3 + HPV" = 6.5, "KRTAP5-9 + HPV" = 9, "CXCL10" = 1.5)
nodes <- copy(corners)
nodes[["x"]] <- match(nodes$k, KS)
nodes[["y"]] <- row_of[nodes$name]
stopifnot(!anyNA(nodes$y), !anyDuplicated(nodes[, .(k, y)]))
edges <- lapply(seq_len(length(KS) - 1), function(i) {
  r <- tumor_cor(KS[[i]], KS[[i + 1]])
  data.table(i, from = as.vector(row(r)), to = as.vector(col(r)), r = as.vector(r))
}) %>%
  rbindlist()
fwrite(edges[, .(k_from = KS[i], corner_from = from, k_to = KS[i + 1], corner_to = to, spearman = r)], file.path(OUT_DIR, "corner_correlations_between_k.csv"))
edges <- edges[r >= 0.6]
edges[["y"]] <- nodes[edges, on = .(x = i, corner = from), x.y]
edges[["yend"]] <- nodes[edges[, .(x = i + 1, corner = to)], on = .(x, corner), x.y]
p_tree <- ggplot(nodes, aes(x, y)) +
  annotate("rect", xmin = 5.55, xmax = 6.45, ymin = 0.3, ymax = 18.7, fill = "#EEF1F4") +
  geom_segment(data = edges, aes(x = i, xend = i + 1, y = y, yend = yend, linewidth = r, alpha = r), colour = "#6B7683") +
  geom_point(aes(size = tumor, fill = kind), shape = 21, colour = "white", stroke = 0.6) +
  geom_text(aes(label = name), size = 3.3, vjust = -1.25, colour = INK) +
  scale_fill_manual(values = CORNER_COLORS, guide = "none") +
  scale_size_area(max_size = 10, breaks = c(0.05, 0.1, 0.2), name = "Mean proportion\nin tumors") +
  scale_linewidth(range = c(0.3, 2), limits = c(0.6, 1), breaks = c(0.6, 0.8, 1), name = "Spearman \u03c1") +
  scale_alpha(range = c(0.25, 0.8), limits = c(0.6, 1), breaks = c(0.6, 0.8, 1), name = "Spearman \u03c1") +
  scale_x_continuous(breaks = seq_along(KS), labels = f("k = {KS}"), position = "top", expand = expansion(add = 0.5)) +
  scale_y_reverse(expand = expansion(add = c(0.5, 0.3))) +
  labs(x = NULL, y = NULL, title = "How do corners split and appear as k grows?",
    subtitle = "Lines join corners of neighboring fits with similar proportions over the 502 tumors (Spearman \u03c1 \u2265 0.6). Shaded: Figure 5.\nNames as in Figure 5. \"A + B\": one corner for two. Gray: corners without a counterpart at k = 12, named by a marker gene.") +
  theme(axis.line = element_blank(), axis.ticks = element_blank(), axis.text.y = element_blank(), axis.text.x.top = element_text(face = "bold"))
save_slide(p_tree, "4_corners_across_k", 15, 10)


# ---- 5. Marker genes per corner ----
set.seed(1)
few <- corners[n_markers < 20]
p_markers <- ggplot(corners, aes(k_axis(k), n_markers)) +
  geom_hline(yintercept = 20, linetype = 2, linewidth = 0.4, colour = GREY) +
  geom_point(data = corners[n_markers >= 20], colour = "#C3C9D0", size = 2.6, position = position_jitter(width = 0.13, height = 0, seed = 1)) +
  geom_point(data = few, aes(fill = kind), shape = 21, size = 4.2, colour = "white", stroke = 0.6) +
  ggrepel::geom_text_repel(data = few, aes(label = paste0(name, " (", n_markers, ")")), size = 3.8, colour = INK, direction = "y", hjust = 0, nudge_x = 0.14, segment.size = 0.2, min.segment.length = 0.3, seed = 1, box.padding = 0.12, max.overlaps = Inf) +
  scale_fill_manual(values = CORNER_COLORS, guide = "none") +
  scale_x_discrete(expand = expansion(add = c(0.5, 1))) +
  scale_y_continuous(breaks = c(0, 20, 50, 100), limits = c(-1, 103)) +
  labs(x = "k", y = "Marker genes per corner", title = "Do all corners keep enough marker genes?",
    subtitle = "Markers: at least 2-fold higher than in any other corner of the same fit, at most 100 per corner.\nNamed: corners with fewer than 20 markers (dashed line; our own reading aid, not a test).")
save_slide(p_markers, "5_marker_genes_per_corner")


# ---- 0. One-slide summary ----
summary_dt <- top[readout %in% c("HPV", "NRF2")]
strip_k <- \(p) p + labs(x = NULL) + theme(legend.position = "right", legend.justification = "left")
p_low <- ggplot(corners[, .(n = sum(n_markers < 20)), by = k], aes(k_axis(k), n)) +
  geom_col(width = 0.72, fill = "#7d8794") +
  geom_text(aes(label = n), vjust = -0.4, size = 4.6, colour = INK) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.3)), breaks = c(0, 3, 6)) +
  labs(x = "k", y = "Corners", subtitle = "Corners with fewer than 20 marker genes")
p_auc <- ggplot(summary_dt, aes(k_axis(k), value, group = readout)) +
  geom_line(aes(linetype = readout), linewidth = 0.8, colour = "#8A929C", show.legend = F) +
  geom_point(aes(fill = kind), shape = 21, size = 4.4, colour = "white", stroke = 0.7) +
  geom_text(aes(label = sprintf("%.2f", value)), vjust = -1.1, size = 3.9, colour = INK) +
  geom_text(data = summary_dt[k == 18], aes(label = ifelse(readout == "HPV", "HPV status", "NRF2 mutation")), hjust = 0, nudge_x = 0.25, size = 4.4, colour = INK) +
  scale_fill_manual(values = CORNER_COLORS, breaks = \(x) intersect(names(CORNER_COLORS), as.character(summary_dt$kind)), name = "Best corner") +
  scale_x_discrete(expand = expansion(add = c(0.6, 1.7))) +
  scale_y_continuous(limits = c(0.5, 1), breaks = c(0.5, 0.75, 1)) +
  labs(x = NULL, y = "AUC", subtitle = "Best corner for HPV status and for NRF2 pathway mutation (0.5: chance)")
same_x <- scale_x_discrete(expand = expansion(add = c(0.6, 1.7)))
save_slide(
  (strip_k(p_starts) + same_x + labs(y = "Starts", subtitle = "Random starts compared with the best start")) / strip_k(p_auc) / (p_low + same_x) +
    plot_layout(heights = c(1, 1.5, 0.7)) +
    plot_annotation(title = "Choice of k: start agreement, biology and marker genes", subtitle = SAMPLES_NOTE),
  "0_summary", 13.33, 9.5
)
cat("plots 0 to 5 done\n")
