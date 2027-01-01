# Simplex plots (genes on neighboring dimensions) and UMAPs of the best fits of 33_no_housekeeping.R; nothing is fitted. Run from the repository root.
# Settings as in 32_length_only_maps.R: 25 markers per corner on dimensions, 100 on UMAPs, 10 neighbors, seed 4.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

DATA_DIR <- path.expand("data")
REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/fits/no-housekeeping"
FAMILY <- c("basal edge" = "#7B4B2A", "HPV" = "#D62728", "keratinizing" = "#FF9F1C", "technical" = "#555555", "immune" = "#1F77B4", "S100A7" = "#F4D03F",
  "fibroblast" = "#2CA02C", "NRF2" = "#9467BD", "late epidermal" = "#E377C2", "mucosal" = "#17BECF", "muscle" = "#8B0000", "gland" = "#00806A", "new corner" = "#9ACD32")
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
theme_set(theme_classic(base_size = 10))


# Functions
run_umap <- function(points, corners) {
  set.seed(4)
  model <- uwot::umap(points, nn_method = "annoy", n_neighbors = 10, ret_model = T, n_threads = 1)
  data.table(x = model$embedding[, 1], y = model$embedding[, 2])
}
draw <- function(points, color, scale, labels, title = NULL, xlab = NULL, ylab = NULL, size = 0.4) {
  dt <- copy(points)[, color := color][order(!is.na(color))]
  ggplot(dt, aes(x, y)) +
    ggrastr::geom_point_rast(aes(color = color), size = size, raster.dpi = 150) +
    geom_label(data = labels, aes(label = corner), size = 3, label.padding = unit(0.1, "lines"), alpha = 0.8) +
    scale +
    labs(title = title, x = xlab, y = ylab, color = NULL) +
    guides(color = guide_legend(override.aes = list(size = 3)))
}
unit_rows <- \(M) M / sqrt(rowSums(M^2))


# Data
tpm <- readRDS(file.path(DATA_DIR, "kleverov2026", "large", "x", "HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
extra <- fread("out/tcga-hnsc/former-figure5/tcga.csv")
corner_dt <- fread(file.path(REPORT_DIR, "no_housekeeping_corners.csv"), na.strings = "")[input == "no housekeeping"]

for (k in 12:13) {
  id <- paste0("k-", k)
  ax <- 2:k
  fit <- best_fit(lapply(f("{OUT_DIR}/fits/{id}_{1:8}.rds"), readRDS))
  kept <- which(is_kept(fit))
  s <- colnames(fit$H_tilde)
  g <- rownames(fit$profile)
  P <- project_expression(tpm[g, s], "expression", k = 20)$projection
  agree <- diag(cor((fit$H_tilde %*% t(P$Psi[1:k, ]))[kept, ax], fit$X[kept, ax]))
  stopifnot(min(abs(agree)) > 0.9)
  genes <- sweep(t(P$sigma[ax] * P$Phi[ax, ]), 2, sign(agree), "*")
  tumors <- sweep(t(P$sigma[ax] * P$Psi[ax, ]), 2, sign(agree), "*")
  X <- fit$X[kept, ax]
  O <- t(fit$Omega)[kept, ax]

  name <- fcoalesce(corner_dt[corner_dt$condition == id][match(kept, corner), programme], "new corner")
  lab <- paste(kept, name)
  scale <- scale_color_manual(values = setNames(FAMILY[name], lab), breaks = lab, na.value = "gray85")
  fold_change <- get_fold_change(fit$profile[, kept])
  get_marker <- function(n) {
    top <- unlist(lapply(colnames(fold_change), \(j) names(sort(fold_change[, j], decreasing = T))[1:n]))
    unname(setNames(rep(lab, each = n), top)[g])
  }

  # simplex
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  m25 <- get_marker(25)
  p <- lapply(pairs, function(d) {
    draw(data.table(x = genes[, d[1] - 1], y = genes[, d[2] - 1]), m25, scale, data.table(corner = kept, x = X[, d[1] - 1], y = X[, d[2] - 1]), xlab = f("dim {d[1]}"), ylab = f("dim {d[2]}"))
  }) %>%
    c(list(guide_area())) %>%
    wrap_plots(ncol = 4, guides = "collect") &
    theme(legend.text = element_text(size = 9), legend.key.height = unit(4, "mm"))
  ggsave(f("{OUT_DIR}/dims_{id}.png"), p + plot_annotation(title = f("No housekeeping genes, tumors only, k = {k}: genes, 25 markers per corner")), width = 14, height = 7, dpi = 150)

  # UMAP; a label sits on the marker (gene map) or the tumor (tumor map) closest in direction to the corner in the full space
  m100 <- get_marker(100)
  gene_cos <- unit_rows(genes) %*% t(unit_rows(X))
  tumor_cos <- unit_rows(tumors) %*% t(unit_rows(O))
  gene_map <- run_umap(genes)
  tumor_map <- run_umap(tumors)
  gene_labels <- lapply(seq_along(kept), \(i) gene_map[m100 %in% lab[i]][which.max(gene_cos[m100 %in% lab[i], i])][, corner := kept[i]]) %>% rbindlist()
  tumor_labels <- lapply(seq_along(kept), \(i) tumor_map[which.max(tumor_cos[, i])][, corner := kept[i]]) %>% rbindlist()
  share <- get_share(fit)[kept, ]
  hpv <- extra$hpv[match(s, extra$tumour)]
  status <- fcase(hpv %in% T, "HPV+", hpv %in% F, "HPV-", default = "unknown")
  status_scale <- scale_color_manual(values = c("HPV+" = "#D62728", "HPV-" = "#9DB9D6", "unknown" = "gray85"))
  bare <- theme(axis.text = element_blank(), axis.ticks = element_blank())
  u <- (draw(gene_map, m100, scale, gene_labels, "genes, 100 markers per corner", size = 0.2) + bare + theme(legend.position = "none")) +
    (draw(tumor_map, lab[apply(share, 2, which.max)], scale, tumor_labels, "tumors by largest corner", size = 0.9) + bare) +
    (draw(tumor_map, status, status_scale, tumor_labels, "tumors by HPV status", size = 0.9) + bare)
  ggsave(f("{OUT_DIR}/umap_{id}.png"), u + plot_annotation(title = f("No housekeeping genes, tumors only, k = {k}")), width = 17, height = 5, dpi = 150)

  cat("\n==", id, "\n")
  near <- sapply(seq_along(kept), \(i) mean(m100[order(-gene_cos[, i])[1:20]] %in% lab[i]))
  print(data.table(corner = lab, markers_among_20_nearest = near, tumors_largest = as.integer(table(factor(lab[apply(share, 2, which.max)], lab)))))
  if (any(name == "new corner")) {
    j <- which(name == "new corner")
    top <- order(-share[j, ])[1:8]
    print(data.table(tumor = s[top], share = round(share[j, top], 2), hpv = hpv[top], CHGB = round(tpm["CHGB", s[top]]), SYP = round(tpm["SYP", s[top]], 1)))
    cat("median share", round(median(share[j, ]), 3), "| CHGB median", round(median(tpm["CHGB", s]), 1), "| highest tumor part of CHGB", round(max(tpm["CHGB", s]) / sum(tpm["CHGB", s]), 2), "\n")
  }
}
