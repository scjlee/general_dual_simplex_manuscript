# Figures and tables of the fits of 71_fit_k5_k7.R (k = 5 and 7), compared with the stored k = 12 fit of Figure 5. Nothing is fitted.
# Readouts, marker rule, UMAP settings and cell scores as in 68_small_steps_ks_figures.R. Readouts: 502 primary tumors only. Corners carry their number in the fit, not a name.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript artifact/20261224_fig5_tcga_hnsc/72_k5_k7_figures.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
KS <- c(5, 7)
BASE <- "out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps"
OUT_DIR <- "out/20261228_tcga-hnsc_tumor-normal_q99_small-steps_k-5-7"
TD <- path.expand("~/data/tcga_hnsc")
dir.create(OUT_DIR, showWarnings = F)
INK <- "#202b3a"
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#1F77B4", "#2CA02C", "#8E5BBF", "#17BECF")
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
options(width = 220)

fits <- lapply(setNames(KS, KS), \(k) lapply(f("{BASE}_k-5-7/fits/{k}_{1:8}.rds"), readRDS))
best <- lapply(fits, best_fit)
best[["12"]] <- best_fit(lapply(f("{BASE}/fits/12_{1:8}.rds"), readRDS))
stopifnot(all(sapply(best, \(x) all(is_kept(x)))))
nonneg <- \(s) sweep(pmax(s, 0), 2, colSums(pmax(s, 0)), "/")
share <- lapply(best, \(x) nonneg(get_share(x)))
samples <- colnames(best[["12"]]$H_tilde)
is_tumor <- substr(samples, 14, 15) == "01"
tumors <- samples[is_tumor]
stopifnot(length(tumors) == 502, length(samples) == 546, all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))))
names12 <- fread("out/20261228_tcga-hnsc_tumor-normal_q99_small-steps/00_corner_names.csv")[k == 12][order(corner), label]

# Starts: same rule as in script 68
starts <- lapply(names(fits), \(k) data.table(k, start = 1:8, loss = sapply(fits[[k]], `[[`, "loss"), empty = sapply(fits[[k]], \(x) sum(!is_kept(x))),
  lowest_r = sapply(fits[[k]], \(x) min(fcoalesce(match_corners(get_share(best[[k]]), get_share(x)[is_kept(x), ])$r, 0))),
  late_change = sapply(fits[[k]], \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]])))) %>%
  rbindlist()
print(starts)
fwrite(starts, file.path(OUT_DIR, "starts.csv"))

# Markers and top genes
folds <- lapply(best, \(x) get_fold_change(x$profile))
markers <- lapply(folds, \(fc) lapply(seq_len(ncol(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= 1], 100) }))

# Outside readouts
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
qc <- fread("out/261226_TCGA-HNSC_normal-and-QC/qc.csv")[match(tumors, sample)]
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
nrf2 <- ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% c("NFE2L2", "KEAP1", "CUL3"), sample], NA)
auc <- function(x, positive) {
  known <- !is.na(positive)
  rank_x <- rank(x[known])
  positive <- positive[known]
  (mean(rank_x[positive]) - (sum(positive) + 1) / 2) / sum(!positive)
}
plate_R2 <- function(y) {
  ok <- qc$plate %in% names(which(table(qc$plate) >= 8))
  summary(lm(rank(y[ok]) ~ qc$plate[ok]))$adj.r.squared
}
rho <- \(x, y) cor(x, y, method = "spearman", use = "complete.obs")

# Marker scores per cell type (GSE181919)
cell <- fread("out/20261226_fig5_draft/cells_v4.csv")[, .(cell, type)]
sc <- readRDS("out/gse181919_lognorm.rds")[, cell$cell]
mu <- Matrix::rowMeans(sc)
bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu))
by_bin <- split(names(bin), bin)
score_cells <- function(genes) {
  g <- intersect(genes, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}
cells <- lapply(names(best), \(k) lapply(seq_along(markers[[k]]), \(j) data.table(type = cell$type, score = score_cells(markers[[k]][[j]]))[, .(k, corner = j, mean = mean(score)), by = type]) %>% rbindlist()) %>%
  rbindlist()
fwrite(cells, file.path(OUT_DIR, "cell_types.csv"))

corners <- lapply(names(best), function(k_now) {
  k <- k_now
  s <- share[[k]][, is_tumor]
  r <- cor(t(s), t(share[["12"]][, is_tumor]), method = "spearman")
  data.table(k, corner = seq_len(nrow(s)), tumor = rowMeans(s), normal = rowMeans(share[[k]][, !is_tumor]), n_markers = lengths(markers[[k]]),
    HPV = apply(s, 1, auc, pt$SUBTYPE == "HNSC_HPV+"), NRF2 = apply(s, 1, auc, nrf2), TCR = apply(s, 1, rho, tcr[match(s16, SampleBarcode), totTCR_reads]), leukocytes = apply(s, 1, rho, leu[match(s16, s), v]),
    purity = apply(s, 1, rho, pur[match(s15, array), purity]), grade = apply(s, 1, rho, c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE]), RIN = apply(s, 1, rho, qc$RIN), plate = apply(s, 1, plate_R2),
    closest_k12 = apply(r, 1, \(x) { o <- order(-x)[1:3]; paste0(names12[o], " ", sprintf("%.2f", x[o]), collapse = ", ") }),
    cell_types = sapply(seq_len(nrow(s)), \(j) cells[k == k_now & corner == j][order(-mean)][1:2, paste0(type, " ", sprintf("%.2f", mean), collapse = ", ")], USE.NAMES = F),
    top_genes = sapply(markers[[k]], \(g) paste(head(g, 12), collapse = " ")))
}) %>%
  rbindlist()
fwrite(corners, file.path(OUT_DIR, "corners.csv"))
print(corners[, !c("closest_k12", "cell_types", "top_genes")], digits = 2)
print(corners[k != "12", .(k, corner, closest_k12, cell_types)])
for (i in which(corners$k != "12")) cat(corners$k[[i]], corners$corner[[i]], corners$top_genes[[i]], "\n")
r12 <- lapply(names(fits), function(k) {
  r <- cor(t(share[["12"]][, is_tumor]), t(share[[k]][, is_tumor]), method = "spearman")
  data.table(k, corner12 = names12, best_corner = max.col(r, "first"), r = apply(r, 1, max))
}) %>%
  rbindlist()
fwrite(r12, file.path(OUT_DIR, "k12_corners_in_smaller_k.csv"))
print(dcast(r12, corner12 ~ k, value.var = c("best_corner", "r")), digits = 2)

# Simplices and UMAPs
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
hpv <- fcoalesce(sub("HNSC_", "", fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(samples, 1, 12), patient), SUBTYPE]), "unknown")
hpv <- factor(ifelse(is_tumor, hpv, "normal tissue"), names(HCOL))
run_umap <- function(points, corners) {
  set.seed(4)
  xy <- uwot::umap(rbind(points, corners), nn_method = "annoy", n_neighbors = 10, n_threads = 1)
  data.table(x = xy[, 1], y = xy[, 2])
}
theme_set(theme_classic(base_size = 10, base_family = "Liberation Sans") + theme(text = element_text(colour = INK), plot.title = element_text(size = 11, face = "bold")))
for (k in KS) {
  fit <- best[[as.character(k)]]
  p <- project_expression(expr[rownames(fit$profile), samples], "expression", k)$projection
  agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))
  stopifnot(min(abs(agree)) > 0.9)
  signs <- c(1, sign(agree))
  pts <- list(genes = t(p$sigma[1:k] * p$Phi[1:k, ]), samples = t(p$sigma[1:k] * p$Psi[1:k, ]))
  cor_xy <- list(genes = sweep(fit$X, 2, signs, "*"), samples = sweep(t(fit$Omega), 2, signs, "*"))
  m <- markers[[as.character(k)]]
  gene_corner <- factor(setNames(rep(seq_along(m), lengths(m)), unlist(m))[rownames(fit$profile)], seq_len(k))
  tag <- paste0(seq_len(k), ": ", sapply(m, \(g) paste(head(g, 2), collapse = ", ")))
  draw <- function(xy, cd, what, title) {
    ord <- if (what == "genes") order(!is.na(gene_corner)) else order(-as.integer(hpv))
    d <- data.table(xy, colour = if (what == "genes") gene_corner else hpv)[ord]
    ggplot(d, aes(x, y)) +
      ggrastr::geom_point_rast(aes(colour = colour), size = if (what == "genes") 0.4 else 1, raster.dpi = 300) +
      geom_point(data = cd, shape = 23, size = 2.6, fill = COLORS[seq_len(k)], colour = "black") +
      ggrepel::geom_label_repel(data = cd, aes(label = tag), size = 2.7, fill = scales::alpha("white", 0.8), label.size = 0, label.padding = 0.1, seed = 1, max.overlaps = Inf, min.segment.length = 0.1, segment.size = 0.25) +
      (if (what == "genes") scale_colour_manual(values = setNames(COLORS, 1:7), na.value = "#D3D3D3", guide = "none") else scale_colour_manual(values = HCOL, name = NULL)) +
      scale_x_continuous(expand = expansion(mult = 0.16)) + scale_y_continuous(expand = expansion(mult = 0.12)) + labs(title = title)
  }
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  simplex <- lapply(c("genes", "samples"), \(w) lapply(pairs, \(d) draw(data.table(x = pts[[w]][, d[[1]]], y = pts[[w]][, d[[2]]]), data.table(x = cor_xy[[w]][, d[[1]]], y = cor_xy[[w]][, d[[2]]]), w, f("k = {k}, {w}")) +
    labs(x = f("Dimension {d[[1]]}"), y = f("Dimension {d[[2]]}")))) %>%
    unlist(recursive = F)
  ggsave(file.path(OUT_DIR, f("simplex_k{k}.png")), wrap_plots(simplex, nrow = 2, guides = "collect"), width = 5 * length(pairs) + 1.2, height = 9, dpi = 150, bg = "white")
  umaps <- lapply(c("genes", "samples"), function(w) {
    u <- run_umap(pts[[w]][, -1], cor_xy[[w]][, -1])
    n <- nrow(pts[[w]])
    draw(u[seq_len(n)], u[n + seq_len(k)], w, f("k = {k}: UMAP of {n} {w}")) + labs(x = NULL, y = NULL) + theme(axis.text = element_blank(), axis.ticks = element_blank())
  })
  ggsave(file.path(OUT_DIR, f("umap_k{k}.png")), wrap_plots(umaps, guides = "collect"), width = 12.5, height = 6, dpi = 150, bg = "white")
}
cat("done\n")
