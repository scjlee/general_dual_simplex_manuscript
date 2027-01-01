# Gene and tumor simplices of the main fit (Expression sums, k = 12, all genes) and the dimensions that carry each corner; nothing is fitted.
# Run from the repository root: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/37_main_simplices.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/plots/main-simplices"
K <- 12
FAMILY <- c("basal edge" = "#7B4B2A", "HPV" = "#D62728", "keratinizing" = "#FF9F1C", "technical" = "#111111", "immune" = "#1F77B4", "S100A7" = "#F4D03F",
  "fibroblast" = "#2CA02C", "NRF2" = "#9467BD", "late epidermal" = "#E377C2", "gland" = "#00806A", "mucosal" = "#17BECF", "muscle" = "#8B0000")
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F)
theme_set(theme_classic(base_size = 11))


# Data
tpm <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/{K}_0_1_{1:8}.rds"), readRDS))
tumors <- colnames(fit$H_tilde)
genes <- rownames(fit$profile)
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
P <- project_expression(tpm[genes, tumors], "expression", k = 20)$projection
ax <- 2:K
agree <- diag(cor((fit$H_tilde %*% t(P$Psi[1:K, ]))[, ax], fit$X[, ax]))
stopifnot(min(abs(agree)) > 0.9)
gene_xy <- sweep(t(P$sigma[ax] * P$Phi[ax, ]), 2, sign(agree), "*")
tumor_xy <- sweep(t(P$sigma[ax] * P$Psi[ax, ]), 2, sign(agree), "*")
corners <- list("genes" = fit$X[, ax], "tumors" = t(fit$Omega)[, ax])
lab <- paste(1:K, names(FAMILY))
share <- get_share(fit)
fold_change <- get_fold_change(fit$profile)
marker <- unlist(lapply(1:K, \(j) setNames(rep(lab[j], 25), names(sort(fold_change[, j], decreasing = T))[1:25])))[genes]
largest <- lab[apply(share, 2, which.max)]


# Plots
pairs <- list(c(2, 3), c(4, 5), c(6, 7), c(8, 9), c(10, 11), c(11, 12))
corner_scale <- scale_color_manual(values = setNames(FAMILY, lab), breaks = lab, na.value = "gray85")
panel <- function(xy, d, color, scale, corner, size, highlight = NULL) {
  dt <- data.table(x = xy[, d[1] - 1], y = xy[, d[2] - 1], color = color)
  dt <- if (is.numeric(color)) dt[order(color)] else dt[order(!is.na(color))]
  labels <- data.table(x = corner[, d[1] - 1], y = corner[, d[2] - 1], corner = 1:K)
  if (!is.null(highlight)) labels <- labels[corner == highlight]
  ggplot(dt, aes(x, y)) +
    geom_hline(yintercept = 0, color = "gray92") +
    geom_vline(xintercept = 0, color = "gray92") +
    ggrastr::geom_point_rast(aes(color = color), size = size, raster.dpi = 150, na.rm = F) +
    geom_label(data = labels, aes(label = corner), size = 3.2, label.padding = unit(0.12, "lines"), alpha = 0.85) +
    scale +
    labs(x = f("dimension {d[1]}"), y = f("dimension {d[2]}"), color = NULL)
}
save_grid <- function(name, title, xy, color, corner, size) {
  p <- lapply(pairs, \(d) panel(xy, d, color, corner_scale, corner, size) + guides(color = guide_legend(override.aes = list(size = 3))))
  ggsave(f("{OUT_DIR}/{name}.png"), wrap_plots(p, ncol = 3, guides = "collect") + plot_annotation(title = title), width = 13, height = 7.5, dpi = 150)
}
save_grid("genes", "Main fit, k = 12. Gene simplex: 25 markers per corner; numbers are fitted corners", gene_xy, unname(marker), corners$genes, 0.5)
save_grid("tumors", "Main fit, k = 12. Tumor simplex: colored by largest corner; numbers are fitted corners", tumor_xy, largest, corners$tumors, 1)

technical_genes <- unname(ifelse(marker == lab[4], lab[4], NA))
share_scale <- scale_color_gradient(low = "gray88", high = "#111111", limits = c(0, quantile(share[4, ], 0.98)), oob = scales::squish, name = "technical\nshare")
p <- c(
  lapply(pairs[1:4], \(d) panel(gene_xy, d, technical_genes, corner_scale, corners$genes, 0.5, 4) + theme(legend.position = "none")),
  lapply(pairs[1:4], \(d) panel(tumor_xy, d, share[4, ], share_scale, corners$tumors, 1.1, 4) + labs(color = "technical\nshare"))
)
ggsave(f("{OUT_DIR}/technical.png"), wrap_plots(p, ncol = 4, guides = "collect") + plot_annotation(title = "Technical corner (4). Top: its 25 markers in the gene simplex. Bottom: its share in the tumor simplex"), width = 15, height = 7.2, dpi = 150)


# Which dimensions carry each corner? R2 of the share explained by dimensions 2 to d
explained <- sapply(ax, \(d) apply(share, 1, \(y) summary(lm(y ~ tumor_xy[, 1:(d - 1), drop = F]))$r.squared))
dimnames(explained) <- list(names(FAMILY), paste0("2-", ax))
get_R2 <- function(y) {
  ok <- qc$plate %in% names(which(table(qc$plate) >= 8))
  summary(lm(rank(y[ok]) ~ qc$plate[ok]))$adj.r.squared
}
dims <- data.table(
  dimension = ax, sigma = P$sigma[ax], plate_R2 = apply(tumor_xy, 2, get_R2),
  RIN = apply(tumor_xy, 2, \(y) cor(y, qc$RIN, method = "spearman", use = "complete.obs")),
  reads = apply(tumor_xy, 2, \(y) cor(y, qc$reads, method = "spearman", use = "complete.obs")),
  technical_rho = apply(tumor_xy, 2, \(y) cor(y, share[4, ], method = "spearman")),
  technical_X = corners$genes[4, ], technical_Omega = corners$tumors[4, ]
)
options(width = 200)
print(round(explained, 2))
print(dims[, lapply(.SD, round, 2)])
print(table(factor(largest, lab)))
fwrite(data.table(corner = rownames(explained), explained), file.path(REPORT_DIR, "main_corner_dimensions.csv"))
fwrite(dims, file.path(REPORT_DIR, "main_dimensions_technical.csv"))
