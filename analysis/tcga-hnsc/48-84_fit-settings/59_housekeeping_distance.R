# Distance of every gene to its 10th nearest housekeeping gene, as in 5c_bulk_hnsc_preprocessing.Rmd of Kleverov et al., but with Expression sums and k = 12.
# All 548 samples (502 primary tumors, 2 metastases, 44 normals), 13,969 regex-filtered genes, before any distance filter. Nothing is fitted and no gene is removed.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/59_housekeeping_distance.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/plots/housekeeping-distance"
KLEVEROV_DIR <- path.expand("data/kleverov2026")
K <- 12
N_NEIGHBORS <- 10
PUBLISHED_CUTOFF <- 0.015
CUTOFFS <- c(0.005, 0.0075, 0.01, 0.0125, 0.015, 0.02, 0.025, 0.03)
INK <- "#202b3a"
GREY <- "#666666"
GROUPS <- c("On the housekeeping list" = "#2a78d6", "Other genes" = "#eb6834")
CORNERS <- list(  # names of 48_condition_figures.R and 58_tumor_normal_figures.R
  "Tumors only (Figure 5 fit)" = c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle"),
  "Tumors + normals" = c("NRF2 + HPV", "C1", "C3 + C9", "Technical", "Immune", "Fibroblast", "C11", "C6", "Muscle", "C14", "C13", "C10")
)
FIT_DIRS <- c("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits", "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits") %>%
  setNames(names(CORNERS))

source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F, recursive = T)
theme_set(theme_classic(base_size = 11, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK),
  axis.text = element_text(colour = INK),
  strip.background = element_blank(),
  strip.text = element_text(size = 11, face = "bold", hjust = 0),
  plot.title = element_text(size = 12, face = "bold"),
  plot.subtitle = element_text(size = 10, colour = GREY),
  plot.title.position = "plot",
  legend.position = "top", legend.justification = "left"
))
save_plot <- function(p, name, width, height) {
  ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 200, bg = "white")
  ggsave(file.path(OUT_DIR, f("{name}.pdf")), p, width = width, height = height, device = cairo_pdf, bg = "white")
}


# ---- Data ----
expr <- readRDS(file.path(KLEVEROV_DIR, "large", "x", "HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
regex_genes <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
housekeeping <- scan(file.path(KLEVEROV_DIR, "paper_repo", "data", "gene_annotation_lists", "HK.txt"), what = "", quiet = T)
expr <- expr[regex_genes, ]
stopifnot(ncol(expr) == 548, length(regex_genes) == 13969)
is_hk <- regex_genes %in% housekeeping


# ---- Distances ----
# Gene coordinates of DualSimplex (`proj$X`) are sigma * Phi / sqrt(number of samples) for Uniform sums; the same division is used for Expression sums
get_points <- function(x, type, k) {
  p <- project_expression(x, type = type, k = k)$projection
  t(p$sigma[1:k] * p$Phi[1:k, ]) / sqrt(ncol(x))
}
hk_distance <- function(points) FNN::get.knnx(points[is_hk, ], points, k = N_NEIGHBORS)$nn.dist[, N_NEIGHBORS]  # as in the paper, a housekeeping gene counts itself
points <- list("Expression" = get_points(expr, "expression", K), "Uniform" = get_points(expr, "uniform", K))
stopifnot(all(sapply(points, nrow) == length(regex_genes)))

# Check of the scale against the DualSimplex package, Uniform sums
solver <- DualSimplex::DualSimplexSolver$new()
solver$set_data(expr, max_sinkhorn_iterations = 50)
solver$project(K)
X <- solver$st$proj$X
stopifnot(setequal(rownames(X), regex_genes))
X <- X[regex_genes, ]
package_distance <- hk_distance(X)
cat("Uniform, ours against DualSimplex: r", cor(hk_distance(points$Uniform), package_distance), "| largest relative difference", max(abs(hk_distance(points$Uniform) / package_distance - 1)), "\n")

gene_dt <- lapply(names(points), \(n) data.table(sums = n, gene = regex_genes, housekeeping = is_hk, distance = hk_distance(points[[n]]), zero = sqrt(rowSums(points[[n]][, -1]^2)))) %>%
  rbindlist()
gene_dt[["group"]] <- ifelse(gene_dt$housekeeping, names(GROUPS)[[1]], names(GROUPS)[[2]])
gene_dt[, rank := frank(distance, ties.method = "first"), by = sums]
fwrite(gene_dt, file.path(OUT_DIR, "distances.csv"))


# ---- Markers of the k = 12 fits (rule of Figure 5: at least 2-fold over the next highest corner, at most 100) ----
marker_dt <- lapply(names(CORNERS), function(n) {
  fit <- best_fit(lapply(f("{FIT_DIRS[[n]]}/12_0_1_{1:8}.rds"), readRDS))
  fold_change <- get_fold_change(fit$profile)
  stopifnot(ncol(fold_change) == 12)
  lapply(1:12, function(j) {
    top <- sort(fold_change[, j], decreasing = T)
    data.table(fit = n, corner = CORNERS[[n]][[j]], gene = head(names(top)[top >= 1], 100))
  }) %>% rbindlist()
}) %>% rbindlist()

cut_dt <- CJ(sums = names(points), cutoff = CUTOFFS)
cut_dt <- cut_dt[, {
  d <- gene_dt[sums == .BY$sums]
  .(removed = sum(d$distance < cutoff), kept = sum(d$distance >= cutoff), listed_removed = sum(d$distance < cutoff & d$housekeeping), other_removed = sum(d$distance < cutoff & !d$housekeeping))
}, by = .(sums, cutoff)]
cut_dt[["listed_percent"]] <- 100 * cut_dt$listed_removed / sum(is_hk)
cut_dt[["other_percent"]] <- 100 * cut_dt$other_removed / sum(!is_hk)
fwrite(cut_dt, file.path(OUT_DIR, "cutoffs.csv"))
print(cut_dt)

lost_dt <- lapply(CUTOFFS, function(x) {
  removed <- gene_dt[sums == "Expression" & distance < x, gene]
  marker_dt[, .(cutoff = x, markers = .N, removed = sum(gene %in% removed)), by = .(fit, corner)]
}) %>% rbindlist()
lost_dt[["percent"]] <- 100 * lost_dt$removed / lost_dt$markers
fwrite(lost_dt, file.path(OUT_DIR, "markers_removed.csv"))
print(dcast(lost_dt, fit + corner + markers ~ cutoff, value.var = "percent"), digits = 2)


# ---- Figures ----
facet_sums <- \(x) factor(x, levels = c("Expression", "Uniform"), labels = c("Expression sums", "Uniform sums (as in the paper)"))
gene_dt[["panel"]] <- facet_sums(gene_dt$sums)
set.seed(1)
p1 <- ggplot(gene_dt[sample(.N)], aes(x = rank, y = distance, colour = group)) +
  geom_hline(yintercept = c(0.005, 0.01, 0.02, 0.03), colour = "gray85", linewidth = 0.3) +
  ggrastr::geom_point_rast(size = 0.35, raster.dpi = 300) +
  geom_hline(yintercept = PUBLISHED_CUTOFF, colour = INK, linewidth = 0.5, linetype = "dashed") +
  annotate("text", x = 0, y = PUBLISHED_CUTOFF * 1.15, label = "0.015 (cutoff of the paper)", hjust = 0, size = 3.2, colour = INK) +
  facet_wrap(vars(panel)) +
  scale_y_log10(breaks = c(0.002, 0.005, 0.01, 0.02, 0.03, 0.1, 0.3, 1)) +
  scale_x_continuous(labels = scales::comma) +
  scale_colour_manual(values = GROUPS, breaks = names(GROUPS), name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 2.5))) +
  labs(x = "Genes sorted by distance", y = "Distance to the 10th nearest housekeeping gene",
    title = f("Distance to housekeeping genes, k = {K}, 548 samples, 13,969 genes"),
    subtitle = "Genes below a cutoff would be removed")
save_plot(p1, "01_distance_curve", 10, 5)

p2 <- ggplot(gene_dt, aes(x = distance, fill = group)) +
  geom_histogram(bins = 80, position = "identity", alpha = 0.6) +
  geom_vline(xintercept = PUBLISHED_CUTOFF, colour = INK, linewidth = 0.5, linetype = "dashed") +
  facet_wrap(vars(panel)) +
  scale_x_log10(breaks = c(0.005, 0.015, 0.05, 0.2, 1)) +
  scale_fill_manual(values = GROUPS, breaks = names(GROUPS), name = NULL) +
  labs(x = "Distance to the 10th nearest housekeeping gene", y = "Genes", title = "Distribution of the distance", subtitle = "Dashed line: 0.015, the cutoff of the paper")
save_plot(p2, "02_distance_histogram", 10, 4.2)

row_order <- c("Technical", "Immune", "Fibroblast", "Muscle", "HPV-associated", "NRF2", "NRF2 + HPV", "C1", "C3", "C3 + C9", "C6", "C9", "C10", "C11", "C13", "C14")
size_dt <- cut_dt[sums == "Expression"]
lost_dt[["row"]] <- factor(lost_dt$corner, levels = rev(row_order))
lost_dt[["column"]] <- factor(f("{lost_dt$cutoff}\n({scales::comma(size_dt$kept[match(lost_dt$cutoff, size_dt$cutoff)])})"), levels = f("{CUTOFFS}\n({scales::comma(size_dt$kept)})"))
p3 <- ggplot(lost_dt, aes(x = column, y = row, fill = percent)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = round(percent), colour = percent > 55), size = 3.2, show.legend = F) +
  facet_wrap(vars(fit), scales = "free_y") +
  scale_fill_gradient(low = "#f2f6fc", high = "#184f95", limits = c(0, 100), name = "Markers\nremoved (%)") +
  scale_colour_manual(values = c("TRUE" = "white", "FALSE" = INK)) +
  labs(x = "Cutoff (genes kept)", y = NULL, title = "Corner markers removed at each cutoff, Expression sums", subtitle = "Markers of the k = 12 fits, rule of Figure 5 (at least 2-fold, at most 100 per corner)") +
  theme(legend.position = "right", axis.line = element_blank(), axis.ticks = element_blank())
save_plot(p3, "03_markers_removed", 13, 5.2)
cat("done\n")
