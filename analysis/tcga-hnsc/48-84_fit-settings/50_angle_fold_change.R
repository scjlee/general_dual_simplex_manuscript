# Angle against distance to zero, all genes in every panel, colored where log2 fold change over the next highest corner is above 1.
# Uses objects of 49_angle_markers.R (sections "Markers" and "Scores"), so run it in a session where those were sourced:
#   source(textConnection(head(readLines("analysis/tcga-hnsc/48-84_fit-settings/49_angle_markers.R"), 150)))
MIN_LOG2 <- 1
FC_DIR <- "out/tcga-hnsc/plots/angle-markers_fold-change"
dir.create(FC_DIR, showWarnings = F)

fc_dt <- data.table(
  gene = rep(rownames(points), K),
  corner = rep(1:K, each = nrow(points)),
  angle = acos(pmin(pmax(as.vector(cosine), -1), 1)) * 180 / pi,
  zero_distance = rep(sqrt(rowSums(points^2)), K),
  log2_fold = as.vector(fold)
)
stopifnot(identical(rownames(fold), rownames(points)))
fc_dt[["panel"]] <- factor(LABELS[fc_dt$corner], ORDER)
high <- fc_dt[log2_fold > MIN_LOG2]
fc_summary <- high[, .(
  genes = .N, within_30 = sum(angle <= 30), within_45 = sum(angle <= 45), beyond_45 = sum(angle > 45),
  median_angle = median(angle), max_angle = max(angle)
), by = .(corner, panel)][order(panel)]
print(fc_summary)
stopifnot(!anyDuplicated(high$gene))
panel_title <- setNames(paste0(fc_summary$panel, " (", fc_summary$genes, " genes, ", fc_summary$within_45, " within 45\u00b0)"), fc_summary$panel)

p <- ggplot(fc_dt, aes(angle, zero_distance)) +
  ggrastr::geom_point_rast(size = 0.2, colour = "#C3C8CF", raster.dpi = 300) +
  geom_vline(xintercept = c(30, 45), linetype = 2, linewidth = 0.3, colour = GREY) +
  ggrastr::geom_point_rast(data = high, aes(colour = panel), size = 0.7, raster.dpi = 300) +
  facet_wrap(vars(panel), ncol = 4, labeller = as_labeller(panel_title)) +
  scale_colour_manual(values = CCOL, guide = "none") +
  scale_x_continuous(breaks = c(0, 30, 45, 90, 135)) +
  scale_y_log10() +
  labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = "Angle and distance, genes with log2 fold change > 1 in color",
    subtitle = f("Every panel shows all {format(nrow(points), big.mark = ',')} genes. Color: more than 2-fold higher in this corner than in the next highest corner, no limit on number. Dashed: 30\u00b0 and 45\u00b0."))
ggsave(file.path(FC_DIR, "angle_distance_fold_change.png"), p, width = 14, height = 9.5, dpi = 300, bg = "white")
ggsave(file.path(FC_DIR, "angle_distance_fold_change.pdf"), p, width = 14, height = 9.5, device = cairo_pdf, bg = "white")
fwrite(fc_summary, file.path(FC_DIR, "summary.csv"))
cat("PLOT_DONE\n")
