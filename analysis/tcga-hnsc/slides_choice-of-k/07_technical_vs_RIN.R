# Proportion of the Technical corner against RIN, 502 tumors, with a least-squares line. Needs 01_load.R and 03_scree.R to 06_umap_samples.R in the same R session.
technical_dt <- lapply(SLIDE_KS, function(k) {
  id <- as.character(k)
  j <- grep("^Technical", CORNER_NAMES[[id]])
  stopifnot(length(j) == 1)
  data.table(k, name = CORNER_NAMES[[id]][[j]], RIN = RIN[is_tumor], proportion = share[[id]][j, is_tumor])
}) %>%
  rbindlist()
fwrite(technical_dt, file.path(SLIDE_DIR, "technical_vs_RIN.csv"))
technical_dt[["panel"]] <- factor(f("k = {technical_dt$k}"), f("k = {SLIDE_KS}"))
fit_dt <- technical_dt[, .(rho = cor(RIN, proportion, method = "spearman"), slope = coef(lm(proportion ~ RIN))[[2]], zero = mean(proportion == 0)), by = .(k, name, panel)]
print(fit_dt)

p_technical <- ggplot(technical_dt, aes(RIN, proportion)) +
  geom_point(size = 1.6, alpha = 0.45, colour = "#7F7F7F", position = position_jitter(width = 0.03, height = 0, seed = 1)) +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#D62728", fill = "#D62728", alpha = 0.2, linewidth = 1.1) +
  geom_text(data = fit_dt, aes(x = Inf, y = Inf, label = paste0("\u03c1 = ", sub("-", "\u2212", sprintf("%.2f", rho)))), hjust = 1.1, vjust = 1.4, size = 6, family = "Liberation Sans") +
  facet_wrap(vars(panel), nrow = 2, axes = "all") +
  labs(x = "RIN", y = "Technical proportion") +
  theme_classic(base_size = 20, base_family = "Liberation Sans") +
  theme(strip.background = element_blank(), strip.text = element_text(size = 20), axis.text = element_text(colour = "black"))
ggsave(file.path(SLIDE_DIR, "technical_vs_RIN.png"), p_technical, width = 13, height = 8, dpi = 200, bg = "white")
cat("technical done\n")
