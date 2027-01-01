# Corner names at every k by one rule, and the correlations behind them. Needs 01_load.R and 03_scree.R in the same R session.
# Reference: the k = 12 fit with the same marginals. No marker genes in names (user decision, 2026-12-30).
# Empirical: names of Figure 5, except that C5 is called Epithelial, for its highest mean marker score in single cells (user decision, 2026-12-30). C6 keeps its number.
# Uniform: Immune, Fibroblast, Muscle, Epithelial, HPV-associated, NRF2 and Technical as in 84_named_corners.R (Epithelial: C5 there, by the same criterion as for Empirical);
# the other corners are V1, V2, ... in the order of the fit, so that C numbers always mean Empirical corners.
# Rule: a corner is named after every k = 12 corner with Spearman rho >= 0.55 between the rows of H_hat over the 502 tumors.
# H_hat: the estimated H on the original expression scale, H = D_h H_tilde D_b^-1 (README, Mathematical Notation), each row divided by its sum (this removes D_h and does not change rho).
# Two corners with the same name: the one with the lower rho gets a new number (C7, ... or V6, ...). The same for a corner without any k = 12 corner above the limit.
RHO_LIMIT <- 0.55
NAMES_12 <- if (IS_UNIFORM) {  # in fit order
  c("V1", "Technical", "NRF2", "Fibroblast", "Immune", "V2", "V3", "HPV-associated", "V4", "Muscle", "V5", "Epithelial")
} else {
  c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "Epithelial", "Muscle")
}
ORDER_12 <- c("Immune", "Fibroblast", "Muscle", "Epithelial", "HPV-associated", "NRF2", paste0("C", 1:6), paste0("V", 1:5), "Technical") %>% intersect(NAMES_12)
stopifnot(setequal(ORDER_12, NAMES_12), length(ORDER_12) == 12)

H_hat <- lapply(setNames(SLIDE_KS, SLIDE_KS), function(k) {
  fit <- best[[as.character(k)]]
  x <- expr[rownames(fit$profile), colnames(fit$H_tilde)]
  stopifnot(all(rowSums(x > 0) >= 5))  # project_expression left out no gene
  b <- as.vector(ScaleDSO(x, type = SCALING, max_iterations = 5000L, tolerance = 1e-8)$b)
  stopifnot(length(b) == ncol(x), all(b > 0))
  H <- sweep(fit$H_tilde, 2, b, "/")
  H / rowSums(H)
})

compare <- function(get, columns = is_tumor) {
  lapply(setNames(SLIDE_KS, SLIDE_KS), \(k) cor(t(get(as.character(k))[, columns]), t(get("12")[, columns]), method = "spearman")[, match(ORDER_12, NAMES_12)] %>% `colnames<-`(ORDER_12))
}
rho_12 <- compare(\(k) H_hat[[k]])

# How much do other choices change rho?
others <- list(
  "H_tilde" = compare(\(k) best[[k]]$H_tilde),
  "proportions, negative values set to 0" = compare(\(k) share[[k]]),
  "H_hat, all 546 samples" = compare(\(k) H_hat[[k]], rep(T, length(samples)))
)
for (i in names(others)) {
  cat(i, ": largest difference", sprintf("%.3f", max(mapply(\(a, b) max(abs(a - b)), rho_12, others[[i]]))), "\n")
  for (k in names(rho_12)) {
    changed <- which((rho_12[[k]] >= RHO_LIMIT) != (others[[i]][[k]] >= RHO_LIMIT), arr.ind = T)
    for (j in seq_len(nrow(changed))) cat("   k", k, "corner", changed[j, 1], ORDER_12[changed[j, 2]], sprintf("H_hat %.3f, other %.3f", rho_12[[k]][changed[j, , drop = F]], others[[i]][[k]][changed[j, , drop = F]]), "\n")
  }
}

name_corners <- function(rho) {
  top <- apply(rho, 1, max)
  label <- apply(rho, 1, \(r) {
    above <- sort(r[r >= RHO_LIMIT], decreasing = T)
    if (setequal(names(above), c("HPV-associated", "NRF2"))) "NRF2 + HPV" else if (length(above) > 1) paste(sub("HPV-associated", "HPV", names(above)), collapse = " + ") else paste(names(above))
  })
  label <- as.character(label)
  label[label %in% c("", "character(0)")] <- NA
  label[duplicated(label[order(-top)])[order(order(-top))]] <- NA  # lower rho of two equal names
  label
}
CORNER_NAMES <- lapply(rho_12, name_corners)
next_number <- if (IS_UNIFORM) 6 else 7
for (k in names(CORNER_NAMES)) {
  for (j in which(is.na(CORNER_NAMES[[k]]))) {
    CORNER_NAMES[[k]][j] <- paste0(if (IS_UNIFORM) "V" else "C", next_number)
    cat("new number: k", k, "corner", j, CORNER_NAMES[[k]][j], "; closest k = 12 corner", names(which.max(rho_12[[k]][j, ])), sprintf("%.2f", max(rho_12[[k]][j, ])), "\n")
    next_number <- next_number + 1
  }
}
stopifnot(identical(unname(CORNER_NAMES[["12"]]), NAMES_12), !any(sapply(CORNER_NAMES, anyDuplicated)))
print(CORNER_NAMES)

rho_dt <- lapply(names(rho_12), \(k) data.table(k = as.integer(k), corner = as.vector(row(rho_12[[k]])), name = CORNER_NAMES[[k]][as.vector(row(rho_12[[k]]))], corner_12 = ORDER_12[as.vector(col(rho_12[[k]]))], rho = as.vector(rho_12[[k]]))) %>%
  rbindlist()
fwrite(rho_dt, file.path(SLIDE_DIR, "corner_correlation_with_k12.csv"))
rho_dt[["corner_12"]] <- factor(rho_dt$corner_12, ORDER_12)
minus <- \(x) sub("-", "\u2212", x)

plot_rho <- function(k_now) {
  d <- rho_dt[k == k_now]
  row_order <- d[, .(first = as.integer(corner_12)[which.max(rho)], top = max(rho)), by = name][order(first, -top), name]
  d[["name"]] <- factor(d$name, rev(row_order))
  ggplot(d, aes(corner_12, name, fill = rho)) +
    geom_tile(colour = "white", linewidth = 0.6) +
    geom_tile(data = d[rho >= RHO_LIMIT], fill = NA, colour = "black", linewidth = 0.7, width = 0.94, height = 0.94) +
    geom_text(aes(label = minus(sprintf("%.2f", rho)), colour = abs(rho) > 0.6), size = 3.5, family = "Liberation Sans") +
    scale_colour_manual(values = c("black", "white"), guide = "none") +
    scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-1, 1), breaks = c(-1, -0.5, 0, 0.5, 1), labels = minus, name = "Spearman \u03c1") +
    scale_x_discrete(expand = c(0, 0)) +
    scale_y_discrete(expand = c(0, 0)) +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    theme_minimal(base_size = 15, base_family = "Liberation Sans") +
    theme(panel.grid = element_blank(), axis.text = element_text(colour = "black"), axis.text.x = element_text(angle = 45, hjust = 1), plot.title = element_text(size = 18))
}
p_rho <- wrap_plots(lapply(SLIDE_KS, plot_rho), ncol = 3, guides = "collect") + plot_annotation(caption = "Columns: corners at k = 12", theme = theme(plot.caption = element_text(size = 15, family = "Liberation Sans")))
ggsave(file.path(SLIDE_DIR, "corner_correlation_with_k12.png"), p_rho, width = 24, height = 12, dpi = 200, bg = "white")
cat("names done\n")
