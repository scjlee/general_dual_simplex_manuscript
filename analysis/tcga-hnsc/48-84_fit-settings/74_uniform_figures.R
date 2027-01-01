# Uniform (73_fit_uniform_small_steps.R) against Expression marginals (67_fit_small_steps_ks.R) at the same k: tumors + normals, 99% distance filter, small steps. Nothing is fitted.
# Based on 72_k5_k7_figures.R; both marginals are scored with the same code. Readouts: 502 primary tumors only. Uniform corners carry their number in the fit, not a name.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/74_uniform_figures.R [k ...]
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
KS <- as.numeric(commandArgs(trailingOnly = T))
if (length(KS) == 0) KS <- c(9, 12)
IDS <- c(paste("U", KS), paste("E", KS))
SUFFIX <- if (identical(KS, c(9, 12))) "" else paste0("_k-", paste(KS, collapse = "-"))  # tables; k = 9 and 12 keep the first names
BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
OUT_DIR <- "out/tcga-hnsc/plots/tumor-normal_q99_uniform"
TD <- path.expand("data/tcga_hnsc")
dir.create(OUT_DIR, showWarnings = F)
INK <- "#202b3a"
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#1F77B4", "#2CA02C", "#8E5BBF", "#17BECF", "#D9B300", "#E377C2", "#00806A", "#8B0000", "#4D4D4D", "#5C6BC0", "#C49A6C")
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
options(width = 220)

fits <- lapply(setNames(IDS, IDS), \(id) lapply(f("{BASE}{if (startsWith(id, 'U')) '_uniform' else if (substring(id, 3) %in% c('5', '7')) '_empirical_k-5-7' else '_empirical'}/fits/{substring(id, 3)}_{1:8}.rds"), readRDS))
# Empty corners (mass below 1e-3) of the best start are left out, as in script 68
drop_empty <- function(fit) {
  keep <- which(is_kept(fit))
  if (length(keep) < length(fit$mass)) cat("empty corners left out:", length(fit$mass) - length(keep), "\n")
  fit[["X"]] <- fit$X[keep, ]
  fit[["Omega"]] <- fit$Omega[, keep]
  fit[["mass"]] <- fit$mass[keep]
  fit[["H_tilde"]] <- fit$H_tilde[keep, ]
  fit[["profile"]] <- fit$profile[, keep]
  colnames(fit$profile) <- seq_along(keep)
  fit
}
best <- lapply(fits, \(x) drop_empty(best_fit(x)))
nonneg <- \(s) sweep(pmax(s, 0), 2, colSums(pmax(s, 0)), "/")
share <- lapply(best, \(x) nonneg(get_share(x)))
samples <- colnames(best[[1]]$H_tilde)
is_tumor <- substr(samples, 14, 15) == "01"
tumors <- samples[is_tumor]
stopifnot(length(tumors) == 502, length(samples) == 546, all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))))
corner_names <- fread("out/tcga-hnsc/plots/tumor-normal_q99_empirical/00_corner_names.csv")
labels_of <- \(id) if (startsWith(id, "E") && as.numeric(substring(id, 3)) %in% corner_names$k) corner_names[k == as.numeric(substring(id, 3))][order(corner), label] else as.character(seq_along(best[[id]]$mass))
other <- \(id) paste(if (startsWith(id, "U")) "E" else "U", substring(id, 3))

# Starts: same rule as in script 68
starts <- lapply(names(fits), \(k) data.table(k, start = 1:8, loss = sapply(fits[[k]], `[[`, "loss"), empty = sapply(fits[[k]], \(x) sum(!is_kept(x))),
  lowest_r = sapply(fits[[k]], \(x) min(fcoalesce(match_corners(get_share(best[[k]]), get_share(x)[is_kept(x), ])$r, 0))),
  late_change = sapply(fits[[k]], \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]])))) %>%
  rbindlist()
print(starts)
fwrite(starts, file.path(OUT_DIR, paste0("starts", SUFFIX, ".csv")))

# Markers and top genes
folds <- lapply(best, \(x) get_fold_change(x$profile))
markers <- lapply(folds, \(fc) lapply(seq_len(ncol(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= 1], 100) }))

# Outside readouts
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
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

sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
hypo <- sub_dt[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated"
nsd1 <- ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene == "NSD1", sample], NA)

# Marker scores per cell type (GSE181919)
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
cells <- lapply(names(best), \(k) lapply(seq_along(markers[[k]]), \(j) data.table(type = cell$type, score = score_cells(markers[[k]][[j]]))[, .(k, corner = j, mean = mean(score)), by = type]) %>% rbindlist()) %>%
  rbindlist()
fwrite(cells, file.path(OUT_DIR, paste0("cell_types", SUFFIX, ".csv")))

corners <- lapply(names(best), function(k_now) {
  k <- k_now
  s <- share[[k]][, is_tumor]
  r <- cor(t(s), t(share[[other(k)]][, is_tumor]), method = "spearman")
  data.table(k, corner = seq_len(nrow(s)), label = labels_of(k), tumor = rowMeans(s), normal = rowMeans(share[[k]][, !is_tumor]), n_markers = lengths(markers[[k]]),
    HPV = apply(s, 1, auc, pt$SUBTYPE == "HNSC_HPV+"), NRF2 = apply(s, 1, auc, nrf2), NSD1 = apply(s, 1, auc, nsd1), hypometh = apply(s, 1, auc, hypo), TCR = apply(s, 1, rho, tcr[match(s16, SampleBarcode), totTCR_reads]), leukocytes = apply(s, 1, rho, leu[match(s16, s), v]),
    purity = apply(s, 1, rho, pur[match(s15, array), purity]), grade = apply(s, 1, rho, c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE]), RIN = apply(s, 1, rho, qc$RIN), plate = apply(s, 1, plate_R2),
    r_closest = apply(r, 1, max), closest_other = apply(r, 1, \(x) { o <- order(-x)[1:3]; paste0(labels_of(other(k))[o], " ", sprintf("%.2f", x[o]), collapse = ", ") }),
    cell_types = sapply(seq_len(nrow(s)), \(j) cells[k == k_now & corner == j][order(-mean)][1:2, paste0(type, " ", sprintf("%.2f", mean), collapse = ", ")], USE.NAMES = F),
    top_genes = sapply(markers[[k]], \(g) paste(head(g, 12), collapse = " ")))
}) %>%
  rbindlist()
fwrite(corners, file.path(OUT_DIR, paste0("corners", SUFFIX, ".csv")))
print(corners[, !c("closest_other", "cell_types", "top_genes")], digits = 2)
print(corners[, .(k, label, closest_other, cell_types)])
for (i in seq_len(nrow(corners))) cat(corners$k[[i]], corners$label[[i]], "|", corners$top_genes[[i]], "\n")
# Best corner per readout. RIN: negative correlation, as in script 68
top <- melt(corners[, .(k, label, HPV, NRF2, NSD1, hypometh, TCR, leukocytes, purity, grade_low = -grade, RIN_low = -RIN, plate)], id.vars = c("k", "label"))[, .SD[which.max(value)], by = .(k, variable)]
print(dcast(top, variable ~ k, value.var = c("value", "label")), digits = 2)
fwrite(top, file.path(OUT_DIR, paste0("best_corner_per_readout", SUFFIX, ".csv")))

# Uniform minus Expression, best corner per readout: paired bootstrap over tumors, the best corner is chosen again in every draw; fits held fixed
tests <- list("HPV" = pt$SUBTYPE == "HNSC_HPV+", "NRF2" = nrf2, "NSD1" = nsd1, "hypometh" = hypo, "TCR" = tcr[match(s16, SampleBarcode), totTCR_reads], "leukocytes" = leu[match(s16, s), v],
  "purity" = pur[match(s15, array), purity], "grade_low" = -c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "RIN_low" = -qc$RIN)
best_value <- function(s, y) if (is.logical(y)) max(apply(s, 1, auc, y)) else max(suppressWarnings(cor(t(s), y, method = "spearman")))
set.seed(1)
boot <- lapply(KS, \(k) lapply(names(tests), function(n) {
  use <- which(!is.na(tests[[n]]))
  y <- tests[[n]][use]
  u <- share[[paste("U", k)]][, is_tumor][, use]
  e <- share[[paste("E", k)]][, is_tumor][, use]
  d <- replicate(1000, { i <- sample(length(y), replace = T); best_value(u[, i], y[i]) - best_value(e[, i], y[i]) })
  data.table(k, readout = n, n = length(y), uniform = best_value(u, y), expression = best_value(e, y), low = quantile(d, 0.025), high = quantile(d, 0.975))
}) %>% rbindlist()) %>%
  rbindlist()
print(boot, digits = 2)
fwrite(boot, file.path(OUT_DIR, paste0("uniform_minus_expression", SUFFIX, ".csv")))

# Simplices and UMAPs
expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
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
  id <- paste("U", k)
  fit <- best[[id]]
  p <- project_expression(expr[rownames(fit$profile), samples], "uniform", k)$projection
  # Largest part of one gene or sample on an axis after the filter
  part <- sweep(p$Phi[2:k, ]^2, 2, p$r, "*")
  o <- order(-apply(part, 2, max))[1:4]
  cat(id, "| genes", nrow(fit$profile), "| largest gene parts:", paste(rownames(fit$profile)[o], round(apply(part, 2, max)[o], 2), collapse = ", "), "| largest sample part:", round(max(sweep(p$Psi[2:k, ]^2, 2, p$c, "*")), 2), "\n")
  n_kept <- length(fit$mass)
  agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))
  stopifnot(min(abs(agree)) > 0.9)
  signs <- c(1, sign(agree))
  pts <- list(genes = t(p$sigma[1:k] * p$Phi[1:k, ]), samples = t(p$sigma[1:k] * p$Psi[1:k, ]))
  cor_xy <- list(genes = sweep(fit$X, 2, signs, "*"), samples = sweep(t(fit$Omega), 2, signs, "*"))
  m <- markers[[id]]
  gene_corner <- factor(setNames(rep(seq_along(m), lengths(m)), unlist(m))[rownames(fit$profile)], seq_len(n_kept))
  tag <- paste0(seq_len(n_kept), ": ", sapply(m, \(g) paste(head(g, 2), collapse = ", ")))
  draw <- function(xy, cd, what, title) {
    ord <- if (what == "genes") order(!is.na(gene_corner)) else order(-as.integer(hpv))
    d <- data.table(xy, colour = if (what == "genes") gene_corner else hpv)[ord]
    ggplot(d, aes(x, y)) +
      ggrastr::geom_point_rast(aes(colour = colour), size = if (what == "genes") 0.4 else 1, raster.dpi = 300) +
      geom_point(data = cd, shape = 23, size = 2.6, fill = COLORS[seq_len(n_kept)], colour = "black") +
      ggrepel::geom_label_repel(data = cd, aes(label = tag), size = 2.7, fill = scales::alpha("white", 0.8), label.size = 0, label.padding = 0.1, seed = 1, max.overlaps = Inf, min.segment.length = 0.1, segment.size = 0.25) +
      (if (what == "genes") scale_colour_manual(values = setNames(COLORS, seq_along(COLORS)), na.value = "#D3D3D3", guide = "none") else scale_colour_manual(values = HCOL, name = NULL)) +
      scale_x_continuous(expand = expansion(mult = 0.16)) + scale_y_continuous(expand = expansion(mult = 0.12)) + labs(title = title)
  }
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  simplex <- lapply(c("genes", "samples"), \(w) lapply(pairs, \(d) draw(data.table(x = pts[[w]][, d[[1]]], y = pts[[w]][, d[[2]]]), data.table(x = cor_xy[[w]][, d[[1]]], y = cor_xy[[w]][, d[[2]]]), w, f("Uniform, k = {k}, {w}")) +
    labs(x = f("Dimension {d[[1]]}"), y = f("Dimension {d[[2]]}")))) %>%
    unlist(recursive = F)
  ggsave(file.path(OUT_DIR, f("simplex_uniform_k{k}.png")), wrap_plots(simplex, nrow = 2, guides = "collect"), width = 4.4 * length(pairs) + 1.2, height = 8.6, dpi = 150, bg = "white")
  umaps <- lapply(c("genes", "samples"), function(w) {
    u <- run_umap(pts[[w]][, -1], cor_xy[[w]][, -1])
    n <- nrow(pts[[w]])
    draw(u[seq_len(n)], u[n + seq_len(n_kept)], w, f("Uniform, k = {k}: UMAP of {n} {w}")) + labs(x = NULL, y = NULL) + theme(axis.text = element_blank(), axis.ticks = element_blank())
  })
  ggsave(file.path(OUT_DIR, f("umap_uniform_k{k}.png")), wrap_plots(umaps, guides = "collect"), width = 12.5, height = 6, dpi = 150, bg = "white")
}
cat("done\n")
