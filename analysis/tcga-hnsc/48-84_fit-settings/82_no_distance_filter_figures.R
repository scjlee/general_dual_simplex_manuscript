# With and without the 99% distance filter, Uniform and Expression marginals (fits: 81 without; 67, 71 and 73 with the filter). Nothing is fitted.
# Tumors + normals, regex filter, small steps. Readouts: 502 primary tumors. Based on 74_uniform_figures.R and 79_readouts_absolute.R.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/82_no_distance_filter_figures.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
KS <- c(7, 9, 11, 12)
N <- 1000
BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
FITS_NONE <- "out/tcga-hnsc/fits/tumor-normal_no-distance-filter/fits"
OUT_DIR <- "out/tcga-hnsc/plots/tumor-normal_no-distance-filter"
TD <- path.expand("data/tcga_hnsc")
dir.create(OUT_DIR, showWarnings = F)
INK <- "#202b3a"
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#1F77B4", "#2CA02C", "#8E5BBF", "#17BECF", "#D9B300", "#E377C2", "#00806A", "#8B0000", "#4D4D4D", "#5C6BC0", "#C49A6C")
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
options(width = 230)

sets <- CJ(marginals = c("U", "E"), filter = c("none", "99%"), k = KS, sorted = F)
sets[["id"]] <- sets[, paste(marginals, filter, k)]
fit_paths <- function(marginals, filter, k) {
  if (filter == "none") return(f("{FITS_NONE}/{c(U = 'uniform', E = 'expression')[[marginals]]}_{k}_{1:8}.rds"))
  f("{BASE}{if (marginals == 'U') '_uniform' else if (k == 7) '_empirical_k-5-7' else '_empirical'}/fits/{k}_{1:8}.rds")
}
fits <- lapply(setNames(seq_len(nrow(sets)), sets$id), \(i) lapply(fit_paths(sets$marginals[[i]], sets$filter[[i]], sets$k[[i]]), readRDS))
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
labels_of <- function(id) {
  k_now <- as.numeric(sub(".* ", "", id))
  if (startsWith(id, "E 99%") && k_now %in% corner_names$k) corner_names[k == k_now][order(corner), label] else as.character(seq_along(best[[id]]$mass))
}

# Starts: same rule as in script 68
starts <- lapply(names(fits), \(k) data.table(id = k, start = 1:8, loss = sapply(fits[[k]], `[[`, "loss"), empty = sapply(fits[[k]], \(x) sum(!is_kept(x))),
  lowest_r = sapply(fits[[k]], \(x) min(fcoalesce(match_corners(get_share(best[[k]]), get_share(x)[is_kept(x), ])$r, 0))),
  late_change = sapply(fits[[k]], \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]])))) %>%
  rbindlist()
print(starts[, .(agree = sum(lowest_r > 0.95 & empty == 0), with_empty = sum(empty > 0), best_loss = min(loss), unfinished = sum(late_change > 0.01), other_starts_lowest_r = paste(sprintf("%.2f", sort(lowest_r)[1:3]), collapse = " ")), by = id])
fwrite(starts, file.path(OUT_DIR, "starts.csv"))

# Markers and top genes
folds <- lapply(best, \(x) get_fold_change(x$profile))
markers <- lapply(folds, \(fc) lapply(seq_len(ncol(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= 1], 100) }))

# Variables as in script 74
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA)
plate <- ifelse(qc$plate %in% names(which(table(qc$plate) >= 8)), qc$plate, NA)
tests <- list("HPV" = pt$SUBTYPE == "HNSC_HPV+", "NRF2" = mutated(c("NFE2L2", "KEAP1", "CUL3")), "NSD1" = mutated("NSD1"), "hypometh" = sub_dt[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
  "TCR" = tcr[match(s16, SampleBarcode), totTCR_reads], "leukocytes" = leu[match(s16, s), v], "purity" = pur[match(s15, array), purity], "grade_low" = -c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "RIN_low" = -qc$RIN, "plate" = plate)

value <- function(y, s) {
  if (is.logical(y)) { r <- apply(s, 1, rank); a <- (colMeans(r[y, , drop = F]) - (sum(y) + 1) / 2) / sum(!y); return(ifelse(a < 0.5, -(1 - a), a)) }  # negative sign: lower in positive tumors
  if (is.character(y)) return(apply(s, 1, \(v) summary(lm(rank(v) ~ y))$adj.r.squared))
  as.numeric(cor(t(s), y, method = "spearman"))
}
strongest <- \(v) v[which.max(abs(v))]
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
cells <- lapply(sets[filter == "none", id], \(id) lapply(seq_along(markers[[id]]), \(j) data.table(type = cell$type, score = score_cells(markers[[id]][[j]]))[, .(id, corner = j, mean = mean(score)), by = type]) %>% rbindlist()) %>%
  rbindlist()
fwrite(cells, file.path(OUT_DIR, "cell_types.csv"))

# Corners without the filter, matched to the corners with the filter (same marginals, same k)
corners <- lapply(sets[filter == "none", id], function(id_now) {
  s <- share[[id_now]][, is_tumor]
  with_filter <- sub("none", "99%", id_now)
  r <- cor(t(s), t(share[[with_filter]][, is_tumor]), method = "spearman")
  data.table(id = id_now, corner = seq_len(nrow(s)), tumor = rowMeans(s), normal = rowMeans(share[[id_now]][, !is_tumor]), top_sample = apply(share[[id_now]], 1, \(x) max(x) / sum(x)), n_markers = lengths(markers[[id_now]]),
    sapply(tests, \(y) value(unname(y[!is.na(y)]), s[, !is.na(y)])), r_closest = apply(r, 1, max), closest = apply(r, 1, \(x) { o <- order(-x)[1:2]; paste0(labels_of(with_filter)[o], " ", sprintf("%.2f", x[o]), collapse = ", ") }),
    cell_types = sapply(seq_len(nrow(s)), \(j) cells[id == id_now & corner == j][order(-mean)][1:2, paste0(type, " ", sprintf("%.2f", mean), collapse = ", ")]),
    top_genes = sapply(markers[[id_now]], \(g) paste(head(g, 12), collapse = " ")))
}) %>%
  rbindlist()
fwrite(corners, file.path(OUT_DIR, "corners.csv"))
print(corners[, !c("closest", "cell_types", "top_genes")], digits = 2, nrows = 100)
print(corners[, .(id, corner, closest, cell_types)], nrows = 100)
for (i in seq_len(nrow(corners))) cat(corners$id[[i]], corners$corner[[i]], "|", corners$top_genes[[i]], "\n")
# The other direction: is each corner of the filtered fit still found without the filter?
kept <- lapply(sets[filter == "none", id], function(id_now) {
  with_filter <- sub("none", "99%", id_now)
  r <- cor(t(share[[with_filter]][, is_tumor]), t(share[[id_now]][, is_tumor]), method = "spearman")
  data.table(id = id_now, filtered_corner = labels_of(with_filter), corner = max.col(r, "first"), r = apply(r, 1, max))
}) %>%
  rbindlist()
fwrite(kept, file.path(OUT_DIR, "filtered_corners_found.csv"))
print(kept[, .(found = paste0(filtered_corner, " ", sprintf("%.2f", r), collapse = " | ")), by = id])

# Strongest corner per variable, either direction; paired bootstrap over tumors, strongest corner chosen again, fits held fixed
contrasts <- rbind(sets[filter == "none", .(k, contrast = paste(marginals, "none - 99%"), a = id, b = sub("none", "99%", id))],
  sets[filter == "none" & marginals == "U", .(k, contrast = "none: U - E", a = id, b = sub("U", "E", id))])
set.seed(1)
result <- lapply(names(tests), \(v) lapply(seq_len(nrow(contrasts)), function(i) {
  use <- which(!is.na(tests[[v]]))
  y <- unname(tests[[v]][use])
  a <- share[[contrasts$a[[i]]]][, is_tumor][, use]
  b <- share[[contrasts$b[[i]]]][, is_tumor][, use]
  d <- if (v == "plate") c(NA, NA) else quantile(replicate(N, { j <- sample(length(y), replace = T); max(abs(value(y[j], a[, j]))) - max(abs(value(y[j], b[, j]))) }), c(0.025, 0.975), na.rm = T)
  data.table(variable = v, contrasts[i, .(k, contrast)], n = length(y), first = strongest(value(y, a)), second = strongest(value(y, b)), low = d[[1]], high = d[[2]])
})) %>%
  unlist(recursive = F) %>%
  rbindlist()
fwrite(result, file.path(OUT_DIR, "readouts_absolute.csv"))
result[["clear"]] <- result[, fifelse(low > 0, "first", fifelse(high < 0, "second", ""))]
print(result[order(contrast)], digits = 2, nrows = 200)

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
# Largest contribution of single genes and samples per axis, r_g * Phi[i, g]^2
contributions <- lapply(seq_len(nrow(sets)), function(i) {
  id <- sets$id[[i]]
  k <- sets$k[[i]]
  p <- project_expression(expr[rownames(best[[id]]$profile), samples], c(U = "uniform", E = "expression")[[sets$marginals[[i]]]], k)$projection
  gene_part <- sweep(p$Phi[2:k, ]^2, 2, p$r, "*")
  sample_part <- sweep(p$Psi[2:k, ]^2, 2, p$c, "*")
  data.table(id, axis = 2:k, gene = rownames(best[[id]]$profile)[max.col(gene_part, "first")], gene_part = apply(gene_part, 1, max), sample_part = apply(sample_part, 1, max), sample_type = ifelse(is_tumor, "tumor", "normal")[max.col(sample_part, "first")])
}) %>%
  rbindlist()
fwrite(contributions, file.path(OUT_DIR, "contributions.csv"))
print(contributions[, .(genes = paste0(head(paste0(gene, " ", round(100 * gene_part), "%")[order(-gene_part)], 5), collapse = ", "), axes_above_20 = sum(gene_part > 0.2), sample = max(sample_part)), by = id], digits = 2)

for (id in sets[filter == "none", id]) {
  k <- sets[["k"]][sets$id == id]
  marginals <- c(U = "Uniform", E = "Expression")[[substr(id, 1, 1)]]
  fit <- best[[id]]
  p <- project_expression(expr[rownames(fit$profile), samples], tolower(marginals), k)$projection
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
  simplex <- lapply(c("genes", "samples"), \(w) lapply(pairs, \(d) draw(data.table(x = pts[[w]][, d[[1]]], y = pts[[w]][, d[[2]]]), data.table(x = cor_xy[[w]][, d[[1]]], y = cor_xy[[w]][, d[[2]]]), w, f("{marginals}, no distance filter, k = {k}, {w}")) +
    labs(x = f("Dimension {d[[1]]}"), y = f("Dimension {d[[2]]}")))) %>%
    unlist(recursive = F)
  ggsave(file.path(OUT_DIR, f("simplex_{tolower(marginals)}_k{k}.png")), wrap_plots(simplex, nrow = 2, guides = "collect"), width = 4.4 * length(pairs) + 1.2, height = 8.6, dpi = 150, bg = "white")
  umaps <- lapply(c("genes", "samples"), function(w) {
    u <- run_umap(pts[[w]][, -1], cor_xy[[w]][, -1])
    n <- nrow(pts[[w]])
    draw(u[seq_len(n)], u[n + seq_len(n_kept)], w, f("{marginals}, no distance filter, k = {k}: UMAP of {n} {w}")) + labs(x = NULL, y = NULL) + theme(axis.text = element_blank(), axis.ticks = element_blank())
  })
  ggsave(file.path(OUT_DIR, f("umap_{tolower(marginals)}_k{k}.png")), wrap_plots(umaps, guides = "collect"), width = 12.5, height = 6, dpi = 150, bg = "white")
}
cat("done\n")
