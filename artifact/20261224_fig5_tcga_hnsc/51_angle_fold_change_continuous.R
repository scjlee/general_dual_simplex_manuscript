# As 50_angle_fold_change.R, but colored by the size of the log2 fold change (only genes above 1). Run after 50 in the same session.
MAX_LOG2 <- 5  # larger values get the darkest color
cat("genes above the color limit:", sum(high$log2_fold > MAX_LOG2), "of", nrow(high), " largest:", max(high$log2_fold), "\n")
print(high[, .(median = median(log2_fold), max = max(log2_fold), above_limit = sum(log2_fold > MAX_LOG2), rho_angle = cor(log2_fold, angle, method = "spearman"), rho_distance = cor(log2_fold, zero_distance, method = "spearman")), by = panel][order(panel)])
p_cont <- ggplot(fc_dt, aes(angle, zero_distance)) +
  ggrastr::geom_point_rast(size = 0.2, colour = "#D5D9DE", raster.dpi = 300) +
  geom_vline(xintercept = c(30, 45), linetype = 2, linewidth = 0.3, colour = GREY) +
  ggrastr::geom_point_rast(data = high[order(log2_fold)], aes(colour = log2_fold), size = 0.8, raster.dpi = 300) +
  facet_wrap(vars(panel), ncol = 4, labeller = as_labeller(panel_title)) +
  scale_colour_gradientn(colours = c("#FDC57B", "#F47230", "#B5300C", "#4A0D05"), limits = c(MIN_LOG2, MAX_LOG2), oob = scales::squish, breaks = 1:5, labels = c(1:4, "\u2265 5"), name = "log2 fold change") +
  scale_x_continuous(breaks = c(0, 30, 45, 90, 135)) +
  scale_y_log10() +
  guides(colour = guide_colourbar(barwidth = 14, barheight = 0.6, title.vjust = 1)) +
  labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = "Angle and distance, colored by log2 fold change",
    subtitle = f("Every panel shows all {format(nrow(points), big.mark = ',')} genes. Color: fold change over the next highest corner; gray: log2 fold change of 1 or less. Dashed: 30\u00b0 and 45\u00b0.")) +
  theme(legend.position = "top", legend.justification = "left")
ggsave(file.path(FC_DIR, "angle_distance_fold_change_continuous.pdf"), p_cont, width = 14, height = 10, device = cairo_pdf, bg = "white")
ggsave(file.path(FC_DIR, "angle_distance_fold_change_continuous.png"), p_cont, width = 14, height = 10, dpi = 300, bg = "white")
file.create(file.path(FC_DIR, ".done"))
