# Distribution of the Spearman correlations of heatmap_metadata.png (17 fields x k corners; plate R2 left out). Needs 09_heatmaps.R in the same R session.
rho_values <- metadata_dt[!grepl("^Plate", field)]
stopifnot(rho_values[, .N, by = k][, all(N == 17 * k)])
rho_summary <- rho_values[, .(pairs = .N, median = median(value), q25 = quantile(value, 0.25), q75 = quantile(value, 0.75), min = min(value), max = max(value), median_abs = median(abs(value)), q90_abs = quantile(abs(value), 0.9),
  strong = sum(abs(value) >= 0.3 & fdr < 0.05), strong_percent = 100 * mean(abs(value) >= 0.3 & fdr < 0.05), fdr_percent = 100 * mean(fdr < 0.05)), by = k]
best_dt <- rho_values[, .(best = max(abs(value))), by = .(k, field)]
rho_summary <- merge(rho_summary, best_dt[, .(mean_best_per_field = mean(best), fields_with_strong = sum(best >= 0.3)), by = k], by = "k")
print(rho_summary, digits = 3)
fwrite(rho_summary, file.path(SLIDE_DIR, "rho_distribution.csv"))
rho_values[["panel"]] <- factor(f("k = {rho_values$k}"), f("k = {SLIDE_KS}"))
stopifnot(max(abs(rho_values$value)) < 0.9)  # nothing outside the axis
p_dist <- ggplot(rho_values, aes(value)) +
  geom_histogram(aes(y = after_stat(density) * 0.1), binwidth = 0.1, boundary = 0, fill = "#B4BAC2", colour = "white") +  # percent within each panel
  geom_vline(xintercept = c(-0.3, 0.3), linetype = 2, linewidth = 0.4, colour = "#666666") +
  facet_wrap(vars(panel), nrow = 2, axes = "all") +
  scale_x_continuous(breaks = c(-0.6, -0.3, 0, 0.3, 0.6), labels = minus, limits = c(-0.9, 0.9)) +
  scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.05))) +
  labs(x = "Spearman \u03c1", y = "Corner\u2013field pairs") +
  theme_classic(base_size = 20, base_family = "Liberation Sans") +
  theme(strip.background = element_blank(), strip.text = element_text(size = 20), axis.text = element_text(colour = "black"))
ggsave(file.path(SLIDE_DIR, "rho_distribution.png"), p_dist, width = 13, height = 8, dpi = 200, bg = "white")
cat("distribution done\n")
