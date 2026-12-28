# Loss and smallest corner mass over the iterations for the step-size settings of 65_step_size_test.R; the positivity solver is in a figure of its own (internal comparison only). Nothing is fitted.
# Rscript artifact/20261224_fig5_tcga_hnsc/66_step_size_figure.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
FIT_DIR <- "out/20261228_TCGA-HNSC_step-size"
OUT_DIR <- "out/20261228_tcga-hnsc_step-size"
dir.create(OUT_DIR, showWarnings = F)
INK <- "#202b3a"
LABELS <- c("current" = "Current: stage 1 Omega 0.1, X 0.001; stage 2 both 0.001", "stage1" = "0.05 for both in stage 1; stage 2 both 0.001", "both" = "0.05 for both in both stages", "small" = "0.001 for both in both stages")
STATUS <- c("Best solution (12 corners)", "12 corners, not there yet", "One empty corner", "Two or three empty corners")
jobs <- fread(file.path(FIT_DIR, "starts.csv"))
jobs[["status"]] <- jobs[, fcase(empty == 0 & lowest_r > 0.95, STATUS[[1]], empty == 0, STATUS[[2]], empty == 1, STATUS[[3]], default = STATUS[[4]])] %>% factor(STATUS)
h_all <- lapply(seq_len(nrow(jobs)), \(i) data.table(jobs[i, .(steps, seed, status)], readRDS(f("{FIT_DIR}/fits/{jobs$id[[i]]}.rds"))$history)) %>% rbindlist()
h <- h_all[!steps %in% c("positivity", "small-long")]
fwrite(h, file.path(OUT_DIR, "history.csv"))
lost <- h[metric == "mass_min", .(first = if (any(value < 1e-3)) iteration[which(value < 1e-3)[1]] else NA_integer_, end = last(value)), by = .(steps, seed, stage)]
print(dcast(lost, steps + seed ~ stage, value.var = c("first", "end")), digits = 2)
print(dcast(h[stage == 1 & metric == "mass_min" & iteration %in% c(0, 10, 20, 50, 100, 200, 400, 650)], steps + seed ~ iteration, value.var = "value"), digits = 2)

h[["panel"]] <- factor(LABELS[h$steps], LABELS)
h[["row"]] <- factor(h$steps, names(LABELS))
base <- theme_classic(base_size = 11, base_family = "Liberation Sans") +
  theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), plot.title = element_text(size = 12, face = "bold"), plot.subtitle = element_text(size = 10, colour = "#666666"), strip.background = element_blank(),
    strip.text = element_text(size = 10.5, face = "bold", hjust = 0), plot.title.position = "plot")
draw <- function(which_stage, metric_name, title, y, scale) {
  d <- h[stage == which_stage & metric == metric_name]
  ggplot(d, aes(iteration, value, group = seed, colour = status)) +
    geom_line(linewidth = 0.55, alpha = 0.85) +
    ggrepel::geom_text_repel(data = d[iteration == max(iteration)], aes(label = seed), size = 2.8, direction = "y", nudge_x = max(d$iteration) * 0.045, hjust = 0, segment.size = 0.2, min.segment.length = 0, box.padding = 0.06, seed = 1, max.overlaps = Inf, show.legend = F) +
    facet_wrap(vars(panel), ncol = 1, axes = "all") +
    scale_x_continuous(labels = scales::comma, expand = expansion(mult = c(0.02, 0.13))) +
    scale +
    scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230", "#7a4fbf"), STATUS), drop = F, name = NULL) +
    labs(x = "Iteration", y = y, title = title) + base
}
p <- (draw(1, "mass_min", "Stage 1: smallest corner mass", "Smallest mass", scale_y_continuous(limits = c(0, NA))) +
  draw(1, "total_loss", "Stage 1: total loss", "Total loss (log scale)", scale_y_log10()) +
  draw(2, "total_loss", "Stage 2: total loss", "Total loss (log scale)", scale_y_log10())) +
  plot_layout(ncol = 3, guides = "collect") +
  plot_annotation(title = "Starting step size, eight random starts: tumors + normals, 99% distance filter, k = 12", subtitle = "Numbers: random start. A corner is empty when its mass reaches 0. The two stages use different penalty weights, so their losses are not comparable.", theme = base) &
  theme(legend.position = "top", legend.justification = "left")
ggsave(file.path(OUT_DIR, "step_size_history.png"), p, width = 15, height = 13, dpi = 200, bg = "white")
ggsave(file.path(OUT_DIR, "step_size_history.pdf"), p, width = 15, height = 13, device = cairo_pdf, bg = "white")

# Positivity, internal comparison only
d <- h_all[steps == "positivity" & metric %in% c("total_loss", "mass_min")]
fwrite(h_all[steps == "positivity"], file.path(OUT_DIR, "positivity_history_internal.csv"))
print(d[metric == "total_loss", .(start = first(value), end = last(value), within_1_percent = iteration[which(value < 1.01 * last(value))[1]], last = last(iteration)), by = seed])
print(d[metric == "mass_min", .(lowest = min(value), end = last(value)), by = seed])
d[["panel"]] <- factor(d$metric, c("total_loss", "mass_min"), c("Total loss (0.5 x negative parts of W and H)", "Smallest corner mass"))
pp <- ggplot(d, aes(iteration, value, group = seed, colour = factor(seed))) +
  geom_line(linewidth = 0.55, alpha = 0.85) +
  facet_wrap(vars(panel), scales = "free_y") +
  scale_y_log10() +
  scale_colour_manual(values = c("#257de0", "#f47230", "#00a37f", "#7a4fbf", "#d9b300", "#8b0000", "#17becf", "#4d4d4d"), name = "Start") +
  labs(x = "Iteration", y = "Log scale", title = "Positivity solver from the same eight starts (internal comparison)", subtitle = "Tumors + normals, 99% distance filter, k = 12. This loss has no link term, so it is not on the scale of coordinate descent.") + base
ggsave(file.path(OUT_DIR, "positivity_history_internal.png"), pp, width = 11, height = 4.8, dpi = 200, bg = "white")
ggsave(file.path(OUT_DIR, "positivity_history_internal.pdf"), pp, width = 11, height = 4.8, device = cairo_pdf, bg = "white")

# 0.001 for both with 60,000 iterations in stage 2
d <- h_all[steps == "small-long" & stage == 2 & metric == "total_loss"]
fwrite(h_all[steps == "small-long"], file.path(OUT_DIR, "history_60000.csv"))
print(dcast(d[iteration %in% c(0, seq(10000, 60000, 10000))], seed + status ~ iteration, value.var = "value"), digits = 4)
print(d[, .(settled = iteration[which(value < 1.01 * last(value))[1]]), by = seed])
pl <- ggplot(d, aes(iteration, value, group = seed, colour = status)) +
  geom_vline(xintercept = 20000, linetype = 2, linewidth = 0.4, colour = "#8A929C") +
  geom_line(linewidth = 0.6, alpha = 0.85) +
  ggrepel::geom_text_repel(data = d[, .SD[.N], by = seed][, iteration := 60000], aes(label = seed), size = 3, direction = "y", nudge_x = 2500, hjust = 0, segment.size = 0.2, min.segment.length = 0, box.padding = 0.06, seed = 1, max.overlaps = Inf, show.legend = F) +
  scale_x_continuous(labels = scales::comma, breaks = seq(0, 60000, 10000), expand = expansion(mult = c(0.02, 0.1))) +
  scale_y_log10(breaks = c(0.01, 0.02, 0.05, 0.1, 0.2, 0.5)) +
  scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230", "#7a4fbf"), STATUS), name = NULL) +
  labs(x = "Iteration (stage 2)", y = "Total loss (log scale)", title = "Steps of 0.001 for both, 60,000 iterations: eight random starts", subtitle = "Tumors + normals, 99% distance filter, k = 12. Numbers: random start. Dashed: where the earlier runs stopped (20,000).\nStarts 2, 4 and 5 ended by themselves after 40,000 to 48,000 iterations (step below 1e-9).") + base +
  theme(legend.position = "top", legend.justification = "left")
ggsave(file.path(OUT_DIR, "small_steps_60000.png"), pl, width = 8.5, height = 5.5, dpi = 200, bg = "white")
ggsave(file.path(OUT_DIR, "small_steps_60000.pdf"), pl, width = 8.5, height = 5.5, device = cairo_pdf, bg = "white")
