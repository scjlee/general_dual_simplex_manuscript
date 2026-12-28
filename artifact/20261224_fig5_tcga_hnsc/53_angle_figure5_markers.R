# Angle against distance to zero, with the markers of Figure 5 in color (markers_v4.csv: at least 2-fold over the next highest corner, at most 100 per corner).
# Run after 50 in the same session.
fig5_dt <- merge(fc_dt, fold_markers[, .(gene, corner)], by = c("gene", "corner"))
stopifnot(nrow(fig5_dt) == nrow(fold_markers), !anyDuplicated(fig5_dt$gene), fig5_dt$log2_fold >= 1)
fig5_summary <- fig5_dt[, .(
  markers = .N, within_30 = sum(angle <= 30), within_45 = sum(angle <= 45), median_angle = median(angle), max_angle = max(angle),
  min_fold = 2^min(log2_fold), median_distance = median(zero_distance)
), by = .(corner, panel)][order(panel)]
fig5_title <- setNames(paste0(fig5_summary$panel, " (", fig5_summary$markers, " markers, ", fig5_summary$within_45, " \u2264 45\u00b0)"), fig5_summary$panel)
p_fig5 <- ggplot(fc_dt, aes(angle, zero_distance)) +
  ggrastr::geom_point_rast(size = 0.2, colour = "#D5D9DE", raster.dpi = 300) +
  geom_vline(xintercept = c(30, 45), linetype = 2, linewidth = 0.3, colour = GREY) +
  ggrastr::geom_point_rast(data = fig5_dt, aes(colour = panel), size = 0.9, raster.dpi = 300) +
  facet_wrap(vars(panel), ncol = 4, labeller = as_labeller(fig5_title)) +
  scale_colour_manual(values = CCOL, guide = "none") +
  scale_x_continuous(breaks = c(0, 30, 45, 90, 135)) +
  scale_y_log10() +
  labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = "Angle and distance, Figure 5 markers in color",
    subtitle = f("Every panel shows all {format(nrow(points), big.mark = ',')} genes. Color: markers of this corner, at least 2-fold over the next highest corner, at most 100. Dashed: 30\u00b0 and 45\u00b0."))
ggsave(file.path(FC_DIR, "angle_distance_figure5_markers.pdf"), p_fig5, width = 14, height = 9.5, device = cairo_pdf, bg = "white")
ggsave(file.path(FC_DIR, "angle_distance_figure5_markers.png"), p_fig5, width = 14, height = 9.5, dpi = 300, bg = "white")
fwrite(fig5_summary, file.path(FC_DIR, "summary_figure5_markers.csv"))
