# Distance filter at each k: distance to the plane against distance to zero, 13,964 genes. Needs 01_load.R and 03_scree.R in the same R session.
# Removed: above the 99% quantile (dashed) of either distance. The 8 most extreme genes are named, as in 02_distance_filter.png of 68_small_steps_ks_figures.R.
distance_dt <- copy(distances)
removed_genes <- lapply(SLIDE_KS, \(x) distance_dt[k == x & kept == F, gene])
panel_names <- f("k = {SLIDE_KS} (# removed: {lengths(removed_genes)})")
distance_dt[["panel"]] <- factor(panel_names[match(distance_dt$k, SLIDE_KS)], panel_names)
limit_dt <- distance_dt[, .(plane_limit = quantile(plane, 0.99), zero_limit = quantile(zero, 0.99), removed = sum(!kept)), by = .(k, panel)]
distance_dt <- merge(distance_dt, limit_dt[, .(k, plane_limit, zero_limit)], by = "k")
stopifnot(distance_dt[, all(kept == (zero <= zero_limit & plane <= plane_limit))])
print(limit_dt)
named_dt <- distance_dt[kept == F][order(-pmax(zero / zero_limit, plane / plane_limit)), head(.SD, 8), by = k]

p_distance <- ggplot(distance_dt[order(!kept)], aes(plane, zero)) +
  ggrastr::geom_point_rast(aes(colour = kept), size = 0.6, raster.dpi = 300) +
  geom_vline(data = limit_dt, aes(xintercept = plane_limit), linetype = 2, linewidth = 0.4, colour = "#666666") +
  geom_hline(data = limit_dt, aes(yintercept = zero_limit), linetype = 2, linewidth = 0.4, colour = "#666666") +
  ggrepel::geom_text_repel(data = named_dt, aes(label = gene), size = 4, family = "Liberation Sans", seed = 1, max.overlaps = Inf, segment.size = 0.25, min.segment.length = 0.1, box.padding = 0.35, force = 3, max.iter = 50000, max.time = 5) +
  facet_wrap(vars(panel), nrow = 2, axes = "all") +
  scale_colour_manual(values = c("TRUE" = "#B4BAC2", "FALSE" = "#d9480f"), guide = "none") +
  scale_x_log10(breaks = c(0.3, 1, 3, 10), labels = c("0.3", "1", "3", "10"), expand = expansion(mult = c(0.05, 0.12))) +
  scale_y_log10(breaks = c(0.01, 0.1, 1, 10), labels = c("0.01", "0.1", "1", "10"), expand = expansion(mult = c(0.05, 0.14))) +
  labs(x = "Distance to plane", y = "Distance to zero") +
  theme_classic(base_size = 20, base_family = "Liberation Sans") +
  theme(strip.background = element_blank(), strip.text = element_text(size = 20), axis.text = element_text(colour = "black"))
ggsave(file.path(SLIDE_DIR, "distance_filter.png"), p_distance, width = 15, height = 10, dpi = 200, bg = "white")

# Genes removed at every k
shared_genes <- sort(Reduce(intersect, removed_genes))
stopifnot(all(lengths(removed_genes) == limit_dt[match(SLIDE_KS, k), removed]), !anyDuplicated(shared_genes))
writeLines(shared_genes, file.path(SLIDE_DIR, "removed_genes_intersection.txt"))
cat("removed at every k:", length(shared_genes), " at any k:", length(Reduce(union, removed_genes)), "\n")
print(table(times_removed = table(unlist(removed_genes))))
cat("above both cut-offs, per k:\n"); print(distance_dt[zero > zero_limit & plane > plane_limit, .N, by = k])
cat("named genes not in the intersection:", setdiff(named_dt$gene, shared_genes), "\n")
cat("distance done\n")
