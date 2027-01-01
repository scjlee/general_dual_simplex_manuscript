# Corner names in the style of Figure 5 for the fits without names: Uniform with the 99% filter (k = 5, 7, 9, 11, 12, 13), Expression with it (k = 5, 7), and both without it (k = 7, 9, 11, 12).
# Only Immune, Fibroblast, Muscle, HPV-associated, NRF2 and Technical are named, by the rule in `name_corners`; all other (uncertain) corners are C1, C2, ... without gaps, as in corner_names.R.
# The thresholds were chosen after seeing the values. Check: the rule is applied to the Expression fits with names (k = 9 to 13). Nothing is fitted.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/84_named_corners.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
source("analysis/tcga-hnsc/shared/corner_names.R")
LABEL_COLORS <- c(CORNER_COLORS, "Immune + HPV" = "#0B3C6F")
BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
FITS_NONE <- "out/tcga-hnsc/fits/tumor-normal_no-distance-filter/fits"
OUT_DIR <- "out/tcga-hnsc/plots/named-corners"
TD <- path.expand("data/tcga_hnsc")
dir.create(OUT_DIR, showWarnings = F)
INK <- "#202b3a"
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
options(width = 200)

sets <- rbind(data.table(marginals = "U", filter = "99%", k = c(5, 7, 9, 11, 12, 13)), data.table(marginals = "E", filter = "99%", k = c(5, 7)), CJ(marginals = c("U", "E"), filter = "none", k = c(7, 9, 11, 12), sorted = F),
  data.table(marginals = "E", filter = "99%", k = 9:13))
sets[["id"]] <- sets[, paste(marginals, filter, k)]
sets[["check"]] <- sets[, marginals == "E" & filter == "99%" & k >= 9]
fit_paths <- function(marginals, filter, k) {
  if (filter == "none") return(f("{FITS_NONE}/{c(U = 'uniform', E = 'expression')[[marginals]]}_{k}_{1:8}.rds"))
  f("{BASE}{if (marginals == 'U') '_uniform' else if (k < 9) '_empirical_k-5-7' else '_empirical'}/fits/{k}_{1:8}.rds")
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
former <- fread("out/tcga-hnsc/plots/tumor-normal_q99_empirical/00_corner_names.csv")
figure5 <- share[["E 99% 12"]][, is_tumor]
rownames(figure5) <- former[k == 12][order(corner), label]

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
TYPES <- unique(cell$type)

name_corners <- function(id_now) {
  s <- share[[id_now]][, is_tumor]
  v <- sapply(tests[c("HPV", "NRF2", "TCR", "RIN_low", "plate")], \(y) value(unname(y[!is.na(y)]), s[, !is.na(y)]))  # positive: higher in positive tumors
  type_mean <- t(sapply(markers[[id_now]], \(g) tapply(score_cells(g), cell$type, mean)))
  top <- t(apply(type_mean, 1, sort, decreasing = T))[, 1:2]
  is_type <- \(type) colnames(type_mean)[max.col(type_mean)] == type & top[, 1] >= 0.1 & top[, 1] >= 2 * top[, 2]
  hits <- cbind("Immune" = v[, "TCR"] >= 0.6, "Fibroblast" = is_type("Fibroblasts"), "Muscle" = is_type("Myocytes"), "NRF2" = v[, "NRF2"] >= 0.7, "HPV" = v[, "HPV"] >= 0.85, "Technical" = v[, "RIN_low"] >= 0.35 & v[, "plate"] >= 0.2)
  label <- apply(hits, 1, \(h) paste(colnames(hits)[h], collapse = " + "))
  label[label == "HPV"] <- "HPV-associated"
  r <- cor(t(s), t(figure5), method = "spearman")
  # C corners: the number of the matched C corner of Figure 5 (one to one, rho >= 0.6) if it is not above the number of C corners; the others fill the gaps, largest mean proportion first
  free <- which(label == "")
  numbers <- rep(NA_integer_, length(free))
  if (length(free) > 1) {
    matched <- match_corners(s[free, ], figure5[paste0("C", 1:6), ])
    ok <- which(matched$r >= 0.6 & matched$match <= length(free))
    numbers[ok] <- matched$match[ok]
  }
  open <- which(is.na(numbers))
  numbers[open[order(-rowMeans(s)[free][open])]] <- setdiff(seq_along(free), numbers)
  label[free] <- paste0("C", numbers)
  stopifnot(!anyDuplicated(label), all(label %in% names(LABEL_COLORS)))
  data.table(id = id_now, corner = seq_along(label), label, tumor = rowMeans(s), normal = rowMeans(share[[id_now]][, !is_tumor]), v, top_type = colnames(type_mean)[max.col(type_mean)], top_score = top[, 1], second_score = top[, 2],
    closest_figure5 = rownames(figure5)[max.col(r, "first")], r_figure5 = apply(r, 1, max), top_genes = sapply(markers[[id_now]], \(g) paste(head(g, 6), collapse = " ")))
}
named <- lapply(sets$id, name_corners) %>% rbindlist()

# Check against the names in use
check <- merge(named[id %in% sets[check == T, id], .(id, corner, rule = label)], former[, .(id = paste("E 99%", k), corner, in_use = label)], by = c("id", "corner"))
is_c <- \(x) grepl("^C[0-9]+$", x)
check[["same"]] <- check[, rule == in_use | (is_c(rule) & is_c(in_use))]
print(check[, .(corners = .N, same = sum(same), different = paste(in_use[!same], "->", rule[!same], collapse = "; ")), by = id])
fwrite(check, file.path(OUT_DIR, "check_expression.csv"))
stopifnot(check[id == "E 99% 12", all(same)])

named <- named[id %in% sets[check == F, id]]
fwrite(named, file.path(OUT_DIR, "corner_names.csv"))
print(named[, !c("top_genes", "second_score")], digits = 2, nrows = 200)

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
for (id in sets[check == F, id]) {
  filter_text <- if (grepl("none", id)) "no distance filter" else "99% filter"
  prefix <- paste0(if (grepl("none", id)) "no-filter" else "q99", "_")
  k <- sets[["k"]][match(id, sets$id)]
  tag <- named[["label"]][named$id == id]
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
  stopifnot(length(tag) == n_kept)
  corner_colors <- unname(LABEL_COLORS[tag])
  draw <- function(xy, cd, what, title) {
    ord <- if (what == "genes") order(!is.na(gene_corner)) else order(-as.integer(hpv))
    d <- data.table(xy, colour = if (what == "genes") gene_corner else hpv)[ord]
    ggplot(d, aes(x, y)) +
      ggrastr::geom_point_rast(aes(colour = colour), size = if (what == "genes") 0.4 else 1, raster.dpi = 300) +
      geom_point(data = cd, shape = 23, size = 2.6, fill = corner_colors, colour = "black") +
      ggrepel::geom_text_repel(data = cd, aes(label = tag), size = 3.4, family = "Liberation Sans", colour = INK, bg.color = "white", bg.r = 0.18, box.padding = 0.35, seed = 1, max.overlaps = Inf, min.segment.length = 0.1, segment.size = 0.25) +
      (if (what == "genes") scale_colour_manual(values = setNames(corner_colors, seq_along(corner_colors)), na.value = "#D3D3D3", guide = "none") else scale_colour_manual(values = HCOL, name = NULL)) +
      scale_x_continuous(expand = expansion(mult = 0.16)) + scale_y_continuous(expand = expansion(mult = 0.12)) + labs(title = title)
  }
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  simplex <- lapply(c("genes", "samples"), \(w) lapply(pairs, \(d) draw(data.table(x = pts[[w]][, d[[1]]], y = pts[[w]][, d[[2]]]), data.table(x = cor_xy[[w]][, d[[1]]], y = cor_xy[[w]][, d[[2]]]), w, f("{marginals}, {filter_text}, k = {k}, {w}")) +
    labs(x = f("Dimension {d[[1]]}"), y = f("Dimension {d[[2]]}")))) %>%
    unlist(recursive = F)
  ggsave(file.path(OUT_DIR, f("{prefix}{tolower(marginals)}_k{k}_simplex.png")), wrap_plots(simplex, nrow = 2, guides = "collect") + plot_annotation(caption = "C numbers are given within each fit; the same number in two fits need not be the same corner."), width = 4.4 * length(pairs) + 1.2, height = 8.6, dpi = 150, bg = "white")
  umaps <- lapply(c("genes", "samples"), function(w) {
    u <- run_umap(pts[[w]][, -1], cor_xy[[w]][, -1])
    n <- nrow(pts[[w]])
    draw(u[seq_len(n)], u[n + seq_len(n_kept)], w, f("{marginals}, {filter_text}, k = {k}: UMAP of {n} {w}")) + labs(x = NULL, y = NULL) + theme(axis.text = element_blank(), axis.ticks = element_blank())
  })
  ggsave(file.path(OUT_DIR, f("{prefix}{tolower(marginals)}_k{k}_umap.png")), wrap_plots(umaps, guides = "collect") + plot_annotation(caption = "C numbers are given within each fit; the same number in two fits need not be the same corner."), width = 12.5, height = 6, dpi = 150, bg = "white")
}
cat("done\n")
