# Figures of the fits of 60_fit_housekeeping_neighbors.R (Expression sums, housekeeping-neighbor cutoff 0.0075 or the first argument, own distance filter with quantile 99.9% or the second argument, k = 12), next to the stored k = 12 fits
# without the housekeeping-neighbor filter. Nothing is fitted. Metadata, RIN and plate: primary tumors only.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/61_housekeeping_neighbors_figures.R [cutoff] [quantile]
# Cutoff 0: no housekeeping-neighbor filter, tumors + normals only; the comparison is then between the 99.9% and the stricter distance filter.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
ARGS <- as.numeric(commandArgs(trailingOnly = T))
CUTOFF <- c(ARGS, 0.0075)[[1]]
Q <- if (length(ARGS) > 1) ARGS[[2]] else 0.999
NO_NEIGHBORS <- CUTOFF == 0
SUFFIX <- paste0(if (NO_NEIGHBORS) "_none" else if (CUTOFF != 0.0075) paste0("_", CUTOFF), if (Q != 0.999) paste0("_q", 100 * Q))
FIT_DIR <- paste0("out/tcga-hnsc/fits/housekeeping-neighbors", SUFFIX)
OUT_DIR <- paste0("out/tcga-hnsc/plots/housekeeping-neighbors", SUFFIX)
TD <- path.expand("data/tcga_hnsc")
K <- 12
INK <- "#202b3a"
GREY <- "#666666"
SETS <- c("tumor" = "Tumors only", "tumor-normal" = "Tumors + normals")
if (NO_NEIGHBORS) SETS <- SETS["tumor-normal"]
VERSIONS <- if (NO_NEIGHBORS) c("Without" = "99.9% distance filter", "With" = paste0(100 * Q, "% distance filter")) else c("Without" = "Without the filter", "With" = "With the filter")
# Colors as in 58_tumor_normal_figures.R; C16 and C17 are new
CCOL <- c("Immune" = "#1F77B4", "Fibroblast" = "#2CA02C", "Muscle" = "#8B0000", "HPV-associated" = "#D62728", "NRF2 + HPV" = "#8E5BBF", "NRF2" = "#8E5BBF", "HPV + Immune" = "#D62728", "Technical" = "#4D4D4D", "Immune + Technical" = "#4D4D4D",
  "C1" = "#7B4B2A", "C3" = "#F28E1C", "C3 + C9" = "#F28E1C", "C9" = "#E377C2", "C6" = "#D9B300", "C10" = "#00806A", "C11" = "#17BECF", "C13" = "#5C6BC0", "C14" = "#9BBF3B", "C16" = "#C49A6C", "C17" = "#A05D56", "C18" = "#6B8E23", "C6 + Technical" = "#D9B300")
# Names set by hand: Spearman correlation of the shares with the k = 12 fits without the filter, HPV and NRF2 mutation AUC, top genes.
# Tumors + normals: C6 also takes part of the technical genes (r 0.68 to C6, 0.35 to Technical). C16 (BPIFA1, KRT84) and C17 (ZG16B, ELOVL3) are each carried by a few normal samples.
# Cutoff 0.01, tumors only: corner 4 lies between Immune (r 0.59) and Technical (0.52), with ISG15, TMSB10 and CXCL11; corner 5 between HPV-associated (0.66) and Immune (0.59), HPV AUC 0.88.
NAMES <- list(
  "0.0075" = list(
    "tumor" = c("C3", "C1", "C9", "NRF2 + HPV", "Immune", "Technical", "Fibroblast", "C11", "C6", "C10", "Muscle", "C14"),
    "tumor-normal" = c("C3 + C9", "C1", "NRF2 + HPV", "Fibroblast", "C11", "C6", "C14", "Muscle", "C10", "C13", "C16", "C17")
  ),
  "0.01" = list(
    "tumor" = c("C3", "C1", "C9", "Immune + Technical", "HPV + Immune", "NRF2", "Fibroblast", "C11", "C6", "C10", "Muscle", "C14"),
    "tumor-normal" = c("C3 + C9", "C1", "NRF2 + HPV", "C11", "Fibroblast", "C6", "Muscle", "C14", "C10", "C13", "C16", "C17")
  ),
  # Quantile 98.8%. C18 (SMCP, SLC16A9): no single match (r at most 0.58). Tumors + normals, 0.0075: one corner is empty and left out; "C6 + Technical" has r 0.83 to C6 and 0.42 to Technical, plate R2 0.18.
  # Tumors + normals, 0.01: "Technical" is a weak match (r 0.45), named for RIN and plate; "HPV + Immune" has HPV AUC 0.90 and TCR rho 0.59.
  "0.0075_q98.8" = list(
    "tumor" = c("C3", "C1", "C9", "C6", "Technical", "Immune", "HPV-associated", "C18", "Fibroblast", "NRF2", "C11", "Muscle"),
    "tumor-normal" = c("C3", "C1", "C6 + Technical", "C9", "HPV-associated", "NRF2", "Immune", "Fibroblast", "C11", "C10", "Muscle")
  ),
  "0.01_q98.8" = list(
    "tumor" = c("C3", "C1", "C9", "C6", "Technical", "Immune", "Fibroblast", "HPV-associated", "C18", "NRF2", "C11", "Muscle"),
    "tumor-normal" = c("C6", "C3", "C1", "C9", "Technical", "C11", "NRF2", "HPV + Immune", "Fibroblast", "Muscle", "C10", "C13")
  ),
  # No housekeeping-neighbor filter. 99.75%: "NRF2 + HPV" has r 0.92 to that corner of the 99.9% fit, C14 r 0.81 (HPV AUC 0.89 in this corner), C13 r 0.60 (weak).
  # 98.8%: HPV-associated r 0.99, NRF2 0.84, Technical 0.97 to the tumor-only k = 12 fit; C10 r 0.80 to the 99.9% fit.
  "0_q99.75" = list("tumor-normal" = c("NRF2 + HPV", "C1", "Technical", "C3", "Immune", "C14", "C9", "Fibroblast", "C11", "C13", "C10", "Muscle")),
  "0_q99" = list("tumor-normal" = c("C1", "HPV-associated", "Technical", "C3", "NRF2", "Immune", "C6", "Fibroblast", "C9", "C11", "C10", "Muscle")),  # as 98.8% (r 0.83 to 0.99 to the tumor-only fit; C10 r 0.80 to the 99.9% fit)
  "0_q98.8" = list("tumor-normal" = c("C1", "HPV-associated", "Technical", "C3", "NRF2", "Immune", "C6", "Fibroblast", "C9", "C11", "C10", "Muscle"))
)[[paste0(CUTOFF, if (Q != 0.999) paste0("_q", 100 * Q))]]
stopifnot(!is.null(NAMES))
OLD_NAMES <- list(
  "tumor" = c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle"),
  "tumor-normal" = c("NRF2 + HPV", "C1", "C3 + C9", "Technical", "Immune", "Fibroblast", "C11", "C6", "Muscle", "C14", "C13", "C10")
)
OLD_DIRS <- c("tumor" = "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits", "tumor-normal" = "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits")[names(SETS)]

source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F, recursive = T)
theme_set(theme_classic(base_size = 11, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK), axis.text = element_text(colour = INK), strip.background = element_blank(),
  strip.text = element_text(size = 11, face = "bold", hjust = 0), plot.title = element_text(size = 12, face = "bold"),
  plot.subtitle = element_text(size = 10, colour = GREY), plot.title.position = "plot"
))
minus <- \(x) sub("-", "\u2212", x)
save_plot <- function(p, name, width, height) {
  ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 200, bg = "white")
  ggsave(file.path(OUT_DIR, f("{name}.pdf")), p, width = width, height = height, device = cairo_pdf, bg = "white")
}
nonneg <- function(s) {
  s <- pmax(s, 0)
  sweep(s, 2, colSums(s), "/")
}
panel_of <- \(set) factor(SETS[set], levels = SETS)


# ---- Stored fits ----
steps <- readRDS(file.path(FIT_DIR, "gene_filters.rds"))
fits <- lapply(setNames(names(SETS), names(SETS)), \(n) lapply(f("{FIT_DIR}/fits/{n}_{K}_{1:8}.rds"), readRDS))
old_fits <- lapply(OLD_DIRS, \(d) lapply(f("{d}/{K}_0_1_{1:8}.rds"), readRDS))
drop_empty <- function(fit) {  # empty corners (mass below 1e-3) of the best start are left out
  keep <- which(is_kept(fit))
  fit[["X"]] <- fit$X[keep, ]
  fit[["Omega"]] <- fit$Omega[, keep]
  fit[["mass"]] <- fit$mass[keep]
  fit[["H_tilde"]] <- fit$H_tilde[keep, ]
  fit[["profile"]] <- fit$profile[, keep]
  colnames(fit$profile) <- seq_along(keep)
  fit
}
best <- lapply(fits, \(x) drop_empty(best_fit(x)))
old_best <- lapply(old_fits, best_fit)
stopifnot(all(sapply(old_best, \(x) all(is_kept(x)))), identical(lengths(NAMES), sapply(best, \(x) length(x$mass))))
samples <- lapply(best, \(x) colnames(x$H_tilde))
tumors <- samples[["tumor-normal"]][1:502]
stopifnot(all(substr(tumors, 14, 15) == "01"), NO_NEIGHBORS || (identical(samples$tumor, tumors) && identical(colnames(old_best$tumor$H_tilde), tumors)), identical(colnames(old_best[["tumor-normal"]]$H_tilde), samples[["tumor-normal"]]))
share <- lapply(best, \(x) nonneg(get_share(x)))
old_share <- lapply(old_best, \(x) nonneg(get_share(x)))
MARKERS <- lapply(setNames(names(SETS), names(SETS)), function(n) {
  fc <- get_fold_change(best[[n]]$profile)
  top <- lapply(seq_len(ncol(fc)), function(j) {
    x <- sort(fc[, j], decreasing = T)
    head(names(x)[x >= 1], 100)
  })
  setNames(rep(NAMES[[n]], lengths(top)), unlist(top))
})


# ---- Readouts ----
s15 <- substr(tumors, 1, 15)
subtype <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")
hpv_status <- \(s) subtype[match(substr(s, 1, 12), patient), SUBTYPE]
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
nrf2 <- ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% c("NFE2L2", "KEAP1", "CUL3"), sample], NA)
tcr <- fread(file.path(TD, "mitcr.tsv"))[match(substr(tumors, 1, 16), SampleBarcode), totTCR_reads]
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
get_auc <- function(x, positive) {
  known <- !is.na(positive)
  r <- rank(x[known])
  positive <- positive[known]
  (mean(r[positive]) - (sum(positive) + 1) / 2) / sum(!positive)
}
get_plate_R2 <- function(y) {
  ok <- qc$plate %in% names(which(table(qc$plate) >= 8))
  summary(lm(rank(y[ok]) ~ qc$plate[ok]))$adj.r.squared
}
rho <- \(x, y) cor(x, y, method = "spearman", use = "complete.obs")
describe <- function(s, n, names, version, markers) {
  t <- s[, tumors]
  data.table(
    set = n, version, corner = seq_along(names), label = names, mean_share_tumor = rowMeans(t), mean_share_normal = if (ncol(s) > 502) rowMeans(s[, -(1:502)]) else NA_real_,
    HPV = apply(t, 1, get_auc, hpv_status(tumors) == "HNSC_HPV+"), NRF2 = apply(t, 1, get_auc, nrf2), TCR = apply(t, 1, rho, tcr), RIN = apply(t, 1, rho, qc$RIN), plate = apply(t, 1, get_plate_R2), n_markers = markers
  )
}
count_markers <- \(fit) colSums(get_fold_change(fit$profile) >= 1) %>% pmin(100)
corner_dt <- lapply(names(SETS), \(n) rbind(
  describe(old_share[[n]], n, OLD_NAMES[[n]], "Without", count_markers(old_best[[n]])),
  describe(share[[n]], n, NAMES[[n]], "With", count_markers(best[[n]]))
)) %>% rbindlist()
fwrite(corner_dt, file.path(OUT_DIR, "corners.csv"))
print(corner_dt, digits = 2)


# ---- 1. Filters ----
distance_dt <- lapply(names(SETS), \(n) data.table(panel = panel_of(n), distance = sort(steps[[n]]$distance))[, rank := .I]) %>% rbindlist()
text_dt <- lapply(names(SETS), \(n) data.table(panel = panel_of(n), text = with(steps[[n]], f("{scales::comma(length(start))} expressed genes\n{scales::comma(length(far))} after the housekeeping-neighbor filter\n{scales::comma(length(final))} after the {100 * Q}% filter")))) %>% rbindlist()
p1 <- ggplot(distance_dt, aes(rank, distance)) +
  ggrastr::geom_point_rast(aes(colour = distance < CUTOFF), size = 0.4, raster.dpi = 300) +
  geom_hline(yintercept = CUTOFF, linetype = 2, linewidth = 0.5) +
  geom_text(data = text_dt, aes(x = 0, y = 0.7, label = text), hjust = 0, vjust = 1, size = 3.5, colour = INK) +
  facet_wrap(vars(panel)) +
  scale_y_log10(breaks = c(0.002, 0.005, CUTOFF, 0.02, 0.1, 0.5)) +
  scale_x_continuous(labels = scales::comma) +
  scale_colour_manual(values = c("TRUE" = "#B4BAC2", "FALSE" = "#257de0"), labels = c("TRUE" = "Removed", "FALSE" = "Kept"), name = NULL) +
  guides(colour = guide_legend(override.aes = list(size = 2.5))) +
  labs(x = "Genes sorted by distance", y = "Distance to the 10th nearest housekeeping gene", title = f("Housekeeping-neighbor filter, cutoff {CUTOFF}, computed on each set's own samples")) +
  theme(legend.position = "top", legend.justification = "left")
if (!NO_NEIGHBORS) save_plot(p1, "01_filter", 10, 5)


# ---- 2. Loss of the eight starts, with and without the filter ----
STATUS <- c("Same corners as the best start", "Different corners", "One or more empty corners")
start_dt <- lapply(names(SETS), \(n) lapply(c("Without", "With"), function(v) {
  all <- if (v == "With") fits[[n]] else old_fits[[n]]
  loss <- sapply(all, `[[`, "loss")
  reference <- get_share(best_fit(all))[is_kept(best_fit(all)), ]
  data.table(set = n, version = v, start = 1:8, loss, ratio = loss / min(loss), empty = sapply(all, \(x) sum(!is_kept(x))),
    lowest_r = sapply(all, \(x) if (sum(is_kept(x)) == nrow(reference)) min(match_corners(reference, get_share(x)[is_kept(x), ])$r) else 0),
    late_change = sapply(all, \(x) with(x$history, 1 - value[iteration == 20000] / value[iteration == 18000])))
}) %>% rbindlist()) %>% rbindlist()
start_dt[["status"]] <- start_dt[, fcase(lowest_r > 0.95, STATUS[[1]], empty > 0, STATUS[[3]], default = STATUS[[2]])] %>% factor(STATUS)
start_dt[["still_falling"]] <- start_dt$late_change > 0.001
fwrite(start_dt, file.path(OUT_DIR, "starts.csv"))
print(start_dt, digits = 3)
start_dt[["panel"]] <- panel_of(start_dt$set)
start_dt[["row"]] <- factor(start_dt$version, names(VERSIONS), VERSIONS)
n_same <- start_dt[, .(text = paste(sum(lowest_r > 0.95), "of 8 agree")), by = .(panel, row)]
p2 <- ggplot(start_dt, aes(factor(start), ratio, colour = status)) +
  geom_hline(yintercept = 1, linewidth = 0.3, colour = GREY) +
  geom_point(aes(shape = still_falling), size = 3, stroke = 1.1) +
  geom_text(data = n_same, aes(x = 0.6, y = 400, label = text), hjust = 0, size = 3.7, colour = INK, inherit.aes = F) +
  facet_grid(row ~ panel) +
  scale_y_log10() +
  scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230"), STATUS), drop = F, name = NULL) +
  scale_shape_manual(values = c("FALSE" = 16, "TRUE" = 1), labels = c("FALSE" = "Settled", "TRUE" = "Loss still falling"), name = NULL) +
  labs(x = "Random start", y = "Final loss / best loss of the panel", title = "Eight random starts, k = 12", subtitle = "Agree: every corner matches the best start (Spearman \u03c1 > 0.95 of the shares)") +
  theme(legend.position = "bottom", legend.box = "vertical")
if (!NO_NEIGHBORS) save_plot(p2, "02_starts", 9, 6.8)  # without the neighbor filter: 02_history of 64_no_neighbor_filter_scree.R


# ---- 3. What the corners measure, with and without the filter ----
ORDER <- names(CCOL)
long <- melt(corner_dt, id.vars = c("set", "version", "label"), measure.vars = c("HPV", "NRF2", "TCR", "RIN", "plate"), variable.name = "readout")
long[["shown"]] <- long[, fifelse(readout %in% c("HPV", "NRF2"), 2 * (value - 0.5), value)]
long[["column"]] <- factor(long$readout, labels = c("HPV+\n(AUC)", "NRF2 mut.\n(AUC)", "TCR reads\n(\u03c1)", "RIN\n(\u03c1)", "Plate\n(R\u00b2)"))
long[["row"]] <- factor(long$label, rev(ORDER))
long[["panel"]] <- factor(paste0(SETS[long$set], ", ", sub("^W", "w", VERSIONS[long$version])), as.vector(t(outer(SETS, sub("^W", "w", VERSIONS), \(a, b) paste0(a, ", ", b)))))
p3 <- ggplot(long, aes(column, row, fill = shown)) +
  geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = minus(sprintf("%.2f", value)), colour = abs(shown) > 0.5), size = 3, show.legend = F) +
  facet_wrap(vars(panel), scales = "free", ncol = 2) +
  scale_colour_manual(values = c("TRUE" = "white", "FALSE" = INK)) +
  scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.8, 0.8), oob = scales::squish, guide = "none") +
  labs(x = NULL, y = NULL, title = "Corner shares against outside readouts, 502 primary tumors, k = 12", subtitle = "Purple: lower, red: higher. AUC 0.5 is white.") +
  theme(axis.line = element_blank(), axis.ticks = element_blank())
save_plot(p3, "03_readouts", 11, if (NO_NEIGHBORS) 5.4 else 9.5)


# ---- 4. Corner most related to RNA quality ----
RIN_CORNER <- lapply(setNames(names(SETS), names(SETS)), \(n) NAMES[[n]][which.min(corner_dt[set == n & version == "With", RIN])])
rin_dt <- lapply(names(SETS), \(n) data.table(panel = f("{SETS[[n]]}: {RIN_CORNER[[n]]}"), share = share[[n]][match(RIN_CORNER[[n]], NAMES[[n]]), tumors], RIN = qc$RIN)) %>%
  rbindlist() %>%
  `[`(!is.na(RIN))
rin_text <- rin_dt[, .(text = paste0("\u03c1 = ", minus(sprintf("%.2f", rho(share, RIN))), ", n = ", .N)), by = panel]
p4 <- ggplot(rin_dt, aes(RIN, share)) +
  geom_point(size = 1.4, alpha = 0.45, stroke = 0, colour = "#257de0", position = position_jitter(width = 0.03, height = 0, seed = 1)) +
  geom_smooth(method = "loess", formula = y ~ x, se = F, linewidth = 0.8, colour = INK) +
  geom_text(data = rin_text, aes(x = Inf, y = Inf, label = text), hjust = 1.05, vjust = 1.4, size = 3.8, colour = INK) +
  facet_wrap(vars(panel)) +
  scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
  labs(x = "RNA integrity number (RIN)", y = "Share of the corner", title = if (NO_NEIGHBORS) "RNA quality" else "RNA quality still shows after the filter", subtitle = paste0("The corner with the strongest negative correlation", if (!NO_NEIGHBORS) " in each fit", ".", if (NO_NEIGHBORS) "\n" else " ", "One point per primary tumor. Line: loess."))
save_plot(p4, "04_RIN", if (NO_NEIGHBORS) 5.5 else 9, 4.6)


# ---- 5. Simplices and UMAPs ----
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
run_umap <- function(points, corners) {
  set.seed(4)
  xy <- uwot::umap(rbind(points, corners), nn_method = "annoy", n_neighbors = 10, n_threads = 1)
  data.table(x = xy[, 1], y = xy[, 2])
}
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
hpv_scale <- scale_colour_manual(values = HCOL, labels = minus, name = NULL, guide = guide_legend(override.aes = list(size = 2.5)))
corner_layer <- function(d, colours = scale_colour_manual(values = CCOL, na.value = "#D3D3D3", guide = "none")) {
  list(
    geom_point(data = d, aes(fill = label), shape = 23, size = 2.4, stroke = 0.4, colour = "black"),
    ggrepel::geom_label_repel(data = d, aes(label = label), size = 2.7, colour = INK, fill = scales::alpha("white", 0.8), label.size = 0, label.padding = 0.1, seed = 1, max.overlaps = Inf, segment.size = 0.25, min.segment.length = 0.1, force = 4, box.padding = 0.4, max.iter = 50000, max.time = 5),
    scale_fill_manual(values = CCOL, guide = "none"),
    colours
  )
}
part_dt <- list()
scatter_dt <- list()
for (n in names(SETS)) {
  fit <- best[[n]]
  genes <- rownames(fit$profile)
  s <- samples[[n]]
  p <- project_expression(expr[genes, s], "expression", K)$projection
  agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:K, ]))[, 2:K], fit$X[, 2:K]))  # sign of each dimension
  stopifnot(min(abs(agree)) > 0.9)
  signs <- c(1, sign(agree))
  gene_points <- t(p$sigma[1:K] * p$Phi[1:K, ])
  sample_points <- t(p$sigma[1:K] * p$Psi[1:K, ])
  gene_corners <- sweep(fit$X, 2, signs, "*")
  sample_corners <- sweep(t(fit$Omega), 2, signs, "*")
  gene_part <- sweep(p$Phi[2:K, ]^2, 2, p$r, "*")
  # distances that the distance filter saw: genes left by the housekeeping-neighbor filter
  x <- expr[steps[[n]]$far, s]
  before <- project_expression(x, "expression", K)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(before$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(before$c), FUN = `/`)
  zero <- colSums((before$sigma[2:K] * before$Phi[2:K, ])^2)
  scatter_dt[[n]] <- data.table(set = n, gene = rownames(x), zero = sqrt(zero), plane = sqrt(pmax(rowSums(Z^2) / before$r - 1 - zero, 0)))
  scatter_dt[[n]][["zero_limit"]] <- quantile(scatter_dt[[n]]$zero, Q)
  scatter_dt[[n]][["plane_limit"]] <- quantile(scatter_dt[[n]]$plane, Q)
  scatter_dt[[n]][["largest_part"]] <- apply(gene_part, 2, max)[match(rownames(x), genes)]  # after the filter; NA for removed genes
  stopifnot(setequal(scatter_dt[[n]][zero <= zero_limit & plane <= plane_limit, gene], genes))
  sample_part <- sweep(p$Psi[2:K, ]^2, 2, p$c, "*")
  part_dt[[n]] <- data.table(set = n, dimension = 2:K, gene = genes[apply(gene_part, 1, which.max)], gene_part = apply(gene_part, 1, max), sample = substr(s[apply(sample_part, 1, which.max)], 6, 15), sample_part = apply(sample_part, 1, max))

  hpv <- ifelse(substr(s, 14, 15) == "01", fcoalesce(sub("HNSC_", "", hpv_status(s)), "unknown"), "normal tissue") %>% factor(names(HCOL))
  gene_colour <- MARKERS[[n]][genes]
  gene_order <- order(!is.na(gene_colour))
  sample_order <- order(-as.integer(hpv))
  one <- function(points, corners, colour, size, dims, ...) {
    d <- data.table(x = points[, dims[[1]]], y = points[, dims[[2]]], colour)
    cd <- data.table(x = corners[, dims[[1]]], y = corners[, dims[[2]]], label = NAMES[[n]])
    ggplot(d, aes(x, y)) +
      ggrastr::geom_point_rast(aes(colour = colour), size = size, raster.dpi = 300) +
      corner_layer(cd, ...) +
      scale_x_continuous(expand = expansion(mult = 0.16)) +
      scale_y_continuous(expand = expansion(mult = c(0.22, 0.1))) +
      labs(x = f("Dimension {dims[[1]]}"), y = f("Dimension {dims[[2]]}"))
  }
  pairs <- list(2:3, 4:5, 6:7, 8:9, 10:11, 11:12)
  row <- \(x, title) wrap_elements(full = wrap_plots(x, ncol = 3, guides = "collect") + plot_annotation(title = title) & theme(legend.position = "top", legend.justification = "left"))
  a <- row(lapply(pairs, \(d) one(gene_points[gene_order, ], gene_corners, gene_colour[gene_order], 0.4, d)), f("{SETS[[n]]}, genes: markers in color (at least 2-fold over the next highest corner, at most 100 per corner)"))
  b <- row(lapply(pairs, \(d) one(sample_points[sample_order, ], sample_corners, hpv[sample_order], 0.9, d, colours = hpv_scale)), f("{SETS[[n]]}, samples: colored by HPV status (diamonds: corners)"))
  save_plot(a / b, f("05_simplex_{n}"), 14, 17.6)

  gene_umap <- run_umap(gene_points[, -1], gene_corners[, -1])
  sample_umap <- run_umap(sample_points[, -1], sample_corners[, -1])
  n_corners <- length(NAMES[[n]])
  corners <- \(u) data.table(tail(u, n_corners), label = NAMES[[n]])
  bare <- list(labs(x = NULL, y = NULL), theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank(), legend.position = "bottom"))
  a <- ggplot(data.table(head(gene_umap, -n_corners), colour = gene_colour)[gene_order], aes(x, y)) + ggrastr::geom_point_rast(aes(colour = colour), size = 0.35, raster.dpi = 300) + corner_layer(corners(gene_umap)) + bare +
    labs(title = f("{SETS[[n]]}: {scales::comma(length(genes))} genes"), subtitle = "Color: markers of the corners")
  b <- ggplot(data.table(head(sample_umap, -n_corners), hpv)[sample_order], aes(x, y)) + geom_point(aes(colour = hpv), size = 1.3) + corner_layer(corners(sample_umap), hpv_scale) + bare +
    labs(title = f("{length(s)} samples"), subtitle = "Color: HPV status. Diamonds: corners")
  save_plot(a + b, f("06_umap_{n}"), 11.5, 6.2)
}
part_dt <- rbindlist(part_dt)
fwrite(part_dt, file.path(OUT_DIR, "dimension_parts.csv"))
print(part_dt, digits = 2)
rm(expr)

# Distance filter
STATE <- setNames(c("#d9480f", "#257de0"), c(f("Removed by the {100 * Q}% filter"), "Kept, but holds over 25% of a dimension"))
scatter_dt <- rbindlist(scatter_dt)
scatter_dt[["state"]] <- scatter_dt[, fcase(zero > zero_limit | plane > plane_limit, names(STATE)[[1]], largest_part > 0.25, names(STATE)[[2]])]
scatter_dt[["panel"]] <- panel_of(scatter_dt$set)
fwrite(scatter_dt[!is.na(state), .(set, gene, state, zero, plane, zero_limit, plane_limit, largest_part)], file.path(OUT_DIR, "distance_filter_genes.csv"))
print(scatter_dt[!is.na(state), .(n = .N, genes = paste(sort(gene), collapse = " ")), by = .(set, state)])
limit_dt <- unique(scatter_dt[, .(panel, zero_limit, plane_limit)])
# At most 16 removed genes per panel are named (the farthest beyond a limit), and always the watched and kept ones
named_dt <- scatter_dt[!is.na(state)]
named_dt[["excess"]] <- named_dt[, pmax(zero / zero_limit, plane / plane_limit)]
named_dt <- named_dt[, .SD[rank(-excess) <= 16 | state == names(STATE)[[2]] | gene %in% c("FDCSP", "FABP4", "ODAM")], by = panel]
pq <- ggplot(scatter_dt[is.na(state)], aes(plane, zero)) +
  ggrastr::geom_point_rast(size = 0.4, colour = "#B4BAC2", raster.dpi = 300) +
  geom_vline(data = limit_dt, aes(xintercept = plane_limit), linetype = 2, linewidth = 0.3, colour = GREY) +
  geom_hline(data = limit_dt, aes(yintercept = zero_limit), linetype = 2, linewidth = 0.3, colour = GREY) +
  geom_point(data = scatter_dt[!is.na(state)], aes(colour = state), size = 1.8) +
  ggrepel::geom_text_repel(data = named_dt, aes(label = gene), size = 2.9, colour = INK, seed = 1, max.overlaps = Inf, segment.size = 0.2, min.segment.length = 0.1, force = 3, box.padding = 0.35, max.iter = 50000, max.time = 5) +
  facet_wrap(vars(panel)) +
  scale_x_log10(expand = expansion(mult = c(0.05, 0.12))) +
  scale_y_log10(expand = expansion(mult = c(0.05, 0.1))) +
  scale_colour_manual(values = STATE, breaks = names(STATE), name = NULL) +
  labs(x = "Distance to plane", y = "Distance to zero", title = f("{100 * Q}% distance filter{if (NO_NEIGHBORS) ', no housekeeping-neighbor filter' else f(' after the housekeeping-neighbor filter (cutoff {CUTOFF})')}"), subtitle = f("Dashed: {100 * Q}% quantile of each distance, computed on each set's own genes and samples")) +
  theme(legend.position = "top", legend.justification = "left")
save_plot(pq, "01b_distance_scatter", if (NO_NEIGHBORS) 8 else 11, 6.2)


# ---- 7. Marker scores in single cells, as in Figure 5C ----
cell <- fread("out/tcga-hnsc/former-figure5/cells_v4.csv")[, .(cell, type)]
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
mu <- Matrix::rowMeans(sc)
bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu))
by_bin <- split(names(bin), bin)
score_cells <- function(genes) {
  g <- intersect(genes, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}
cell_dt <- lapply(names(SETS), \(n) lapply(NAMES[[n]], function(l) {
  genes <- names(MARKERS[[n]])[MARKERS[[n]] == l]
  data.table(type = cell$type, score = score_cells(genes))[, .(mean = mean(score)), by = type][, `:=`(set = n, label = l, in_cells = sum(genes %in% rownames(sc)))][]
}) %>% rbindlist()) %>% rbindlist()
fwrite(cell_dt, file.path(OUT_DIR, "single_cell_scores.csv"))
TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells")
cell_dt[["type"]] <- factor(cell_dt$type, TYPES, sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T)))
cell_dt[["s"]] <- cell_dt[, (mean - min(mean)) / (max(mean) - min(mean)), by = .(set, label)]$V1
p7 <- lapply(names(SETS), function(n) {
  d <- cell_dt[set == n]
  d[["row"]] <- paste0(d$label, " (", d$in_cells, ")")
  d[["row"]] <- factor(d$row, rev(unique(d$row[order(match(d$label, ORDER))])))
  ggplot(d, aes(type, row, fill = s)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = s > 0.55), size = 2.8) +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Color scaled per row") +
    labs(x = NULL, y = NULL, title = SETS[[n]]) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), axis.line = element_blank(), axis.ticks = element_blank(), plot.title.position = "panel")
}) %>%
  wrap_plots(ncol = length(SETS), guides = "collect") +
  plot_annotation(title = f("Mean marker score per cell type, GSE181919 ({format(nrow(cell), big.mark = ',')} cells)"), subtitle = "In parentheses: markers found in the single-cell data.\nColor is scaled per row, so read the numbers when a row is near zero.") &
  theme(legend.position = "bottom")
save_plot(p7, "07_single_cell_scores", if (NO_NEIGHBORS) 8.5 else 14, 6.8)
cat("done\n")
