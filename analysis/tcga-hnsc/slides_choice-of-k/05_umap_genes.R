# UMAPs of the genes with the fitted corners: marker genes (row 1) and total expression (row 2). Needs 01_load.R, 03_scree.R and 04_corner_names.R in the same R session.
# UMAP settings of Figure 5A. Empirical, k = 9 to 13: stored coordinates; all others: computed here.
# Figure 5 colors. A corner named after several k = 12 corners takes the color of the closest one; NRF2 + HPV and corners with a new number have their own.
NAME_COLORS <- c(
  "Immune" = "#1F77B4", "Fibroblast" = "#2CA02C", "Muscle" = "#8B0000", "HPV-associated" = "#D62728", "NRF2" = "#8E5BBF", "Technical" = "#4D4D4D",
  "C1" = "#7B4B2A", "C2" = "#F28E1C", "C3" = "#D9B300", "C4" = "#E377C2", "Epithelial" = "#00806A", "C6" = "#17BECF", "C7" = "#9BBF3B",
  # Uniform: V1, V2 and V4 take the colors of their closest Empirical corners (C1, C2, C6); V3, V5 and V6 have none
  "V1" = "#7B4B2A", "V2" = "#F28E1C", "V3" = "#8FD400", "V4" = "#17BECF", "V5" = "#3B3BD6", "V6" = "#E377C2"
)
all_names <- unique(unlist(lapply(CORNER_NAMES, unname)))
combined <- setdiff(all_names, names(NAME_COLORS))
NAME_COLORS <- c(NAME_COLORS, setNames(NAME_COLORS[sub("^HPV$", "HPV-associated", sub(" [+(].*$", "", combined))], combined))
if ("NRF2 + HPV" %in% all_names) NAME_COLORS[["NRF2 + HPV"]] <- "#B0479E"
if ("Fibroblast + Muscle" %in% all_names) NAME_COLORS[["Fibroblast + Muscle"]] <- NAME_COLORS[["Muscle"]]  # Uniform, k = 5: a separate Fibroblast corner exists
stopifnot(!anyNA(NAME_COLORS), !any(sapply(CORNER_NAMES, \(x) anyDuplicated(NAME_COLORS[x]))))

run_umap <- function(points, corner_points) {
  set.seed(4)
  xy <- uwot::umap(rbind(points, corner_points), nn_method = "annoy", n_neighbors = 10, n_threads = 1)
  data.table(x = xy[, 1], y = xy[, 2])
}
cache <- if (!IS_UNIFORM) readRDS(f("{TABLE_DIR}_cache.rds"))
gene_umap <- lapply(setNames(SLIDE_KS, SLIDE_KS), function(k) {
  fit <- best[[as.character(k)]]
  if (!IS_UNIFORM && !k %in% SMALL_KS) return(cache$space[[as.character(k)]]$gene_umap)
  p <- project_expression(expr[rownames(fit$profile), ], SCALING, k)$projection
  agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))  # sign of each dimension
  stopifnot(min(abs(agree)) > 0.9)
  run_umap(t(p$sigma[1:k] * p$Phi[1:k, ])[, -1], sweep(fit$X, 2, c(1, sign(agree)), "*")[, -1])
})

total_expression <- rowSums(expr)  # TPM, before any scaling, summed over the 546 samples
umap_dt <- lapply(SLIDE_KS, function(k) {
  id <- as.character(k)
  genes <- rownames(best[[id]]$profile)
  stopifnot(nrow(gene_umap[[id]]) == length(genes) + k)
  marker_of <- setNames(rep(CORNER_NAMES[[id]], lengths(markers[[id]])), unlist(markers[[id]]))
  data.table(
    k, gene_umap[[id]],
    type = rep(c("gene", "corner"), c(length(genes), k)),
    name = c(genes, CORNER_NAMES[[id]]),
    marker = c(marker_of[genes], rep(NA, k)),
    log10_total = c(log10(total_expression[genes]), rep(NA, k))
  )
}) %>%
  rbindlist()
fwrite(umap_dt, file.path(SLIDE_DIR, "umap_genes.csv"))
umap_dt[["panel"]] <- factor(f("k = {umap_dt$k}"), f("k = {SLIDE_KS}"))
gene_dt <- umap_dt[type == "gene"]
corner_dt <- umap_dt[type == "corner"]

print(gene_dt[, .(min = min(log10_total), median = median(log10_total), max = max(log10_total)), by = k])

base_umap <- function(points) {
  ggplot(points, aes(x, y)) +
    facet_wrap(vars(panel), nrow = 1, scales = "free") +
    labs(x = NULL, y = NULL) +
    scale_x_continuous(expand = expansion(mult = 0.12)) +
    scale_y_continuous(expand = expansion(mult = 0.08)) +
    theme_void(base_size = 20, base_family = "Liberation Sans") +
    theme(aspect.ratio = 1.1, panel.border = element_rect(fill = NA, colour = "#C8CCD1", linewidth = 0.6), panel.spacing.x = unit(4, "mm"), strip.text = element_text(size = 22, margin = margin(b = 6)), legend.position = "right", plot.margin = margin(4, 4, 4, 4))
}
corner_layers <- list(
  geom_point(data = corner_dt, aes(fill = name), shape = 23, size = 3.6, stroke = 0.6, colour = "black"),
  ggrepel::geom_text_repel(data = corner_dt, aes(label = name), size = 4.8, family = "Liberation Sans", colour = "black", bg.color = "white", bg.r = 0.15, seed = 1, max.overlaps = Inf, box.padding = 0.4, segment.size = 0.3, min.segment.length = 0.2, max.iter = 50000, max.time = 5),
  scale_fill_manual(values = NAME_COLORS, guide = "none")
)
set.seed(1)
p_markers <- base_umap(gene_dt[order(!is.na(marker))]) +
  ggrastr::geom_point_rast(aes(colour = marker), size = 0.35, raster.dpi = 200) +
  scale_colour_manual(values = NAME_COLORS, na.value = "#D3D3D3", guide = "none") +
  corner_layers
p_total <- base_umap(gene_dt[sample(.N)]) +
  ggrastr::geom_point_rast(aes(colour = log10_total), size = 0.35, raster.dpi = 200) +
  scale_colour_viridis_c(limits = quantile(gene_dt$log10_total, c(0.01, 0.99)), oob = scales::squish, name = "Total expression\n(log10 TPM)") +
  corner_layers +
  theme(strip.text = element_blank(), legend.key.height = unit(1.4, "cm"), legend.title = element_text(size = 16))
ggsave(file.path(SLIDE_DIR, "umap_genes.png"), p_markers / p_total, width = 26, height = 9.6, dpi = 200, bg = "white")
cat("umap genes done\n")
