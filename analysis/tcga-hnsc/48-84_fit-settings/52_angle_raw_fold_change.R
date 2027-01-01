# As 51_angle_fold_change_continuous.R, but colored where the raw (not log2) fold change over the next highest corner is above 1.
# Same fold change as the marker rule of Figure 5, which asks for at least 2. Run after 50 in the same session.
MAX_FOLD <- 32  # larger values get the darkest color
fc_dt[["fold_change"]] <- 2^fc_dt$log2_fold
raw_high <- fc_dt[fold_change > 1]
stopifnot(!anyDuplicated(raw_high$gene))
raw_summary <- raw_high[, .(
  genes = .N, at_least_2 = sum(fold_change >= 2), within_45 = sum(angle <= 45), at_least_2_within_45 = sum(fold_change >= 2 & angle <= 45),
  median_fold = median(fold_change), max_fold = max(fold_change), above_limit = sum(fold_change > MAX_FOLD),
  rho_angle = cor(fold_change, angle, method = "spearman"), rho_distance = cor(fold_change, zero_distance, method = "spearman")
), by = .(corner, panel)][order(panel)]
options(width = 200)
raw_title <- setNames(paste0(raw_summary$panel, " (", raw_summary$genes, " genes, ", raw_summary$at_least_2, " \u2265 2-fold)"), raw_summary$panel)
p_raw <- ggplot(fc_dt, aes(angle, zero_distance)) +
  ggrastr::geom_point_rast(size = 0.2, colour = "#D5D9DE", raster.dpi = 300) +
  geom_vline(xintercept = c(30, 45), linetype = 2, linewidth = 0.3, colour = GREY) +
  ggrastr::geom_point_rast(data = raw_high[order(fold_change)], aes(colour = fold_change), size = 0.6, raster.dpi = 300) +
  facet_wrap(vars(panel), ncol = 4, labeller = as_labeller(raw_title)) +
  scale_colour_gradientn(colours = c("#FDDDA8", "#FDB366", "#F47230", "#B5300C", "#4A0D05"), trans = "log2", limits = c(1, MAX_FOLD), oob = scales::squish,
    breaks = 2^(0:5), labels = c(2^(0:4), "\u2265 32"), name = "Fold change") +
  scale_x_continuous(breaks = c(0, 30, 45, 90, 135)) +
  scale_y_log10() +
  guides(colour = guide_colourbar(barwidth = 16, barheight = 0.6, title.vjust = 1)) +
  labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = "Angle and distance, colored by fold change",
    subtitle = f("Every panel shows all {format(nrow(points), big.mark = ',')} genes. Color: fold change over the next highest corner, if above 1 (gene highest in this corner). Figure 5 markers need at least 2. Dashed: 30\u00b0 and 45\u00b0.")) +
  theme(legend.position = "top", legend.justification = "left")
ggsave(file.path(FC_DIR, "angle_distance_raw_fold_change.pdf"), p_raw, width = 14, height = 10, device = cairo_pdf, bg = "white")
ggsave(file.path(FC_DIR, "angle_distance_raw_fold_change.png"), p_raw, width = 14, height = 10, dpi = 300, bg = "white")
fwrite(raw_summary, file.path(FC_DIR, "summary_raw_fold_change.csv"))
cat("RAW_DONE\n")
