# Uniform against Expression marginals, k = 12 (tumors + normals, 99% distance filter, small steps): correlation with clinical and technical variables, marker scores per cell type,
# and marker scores on the t-SNE of all cells and the UMAP of malignant cells (GSE181919, coordinates of Kleverov et al.). Nothing is fitted.
# Variables as in 68_small_steps_ks_figures.R; markers, scores and color scales as in Figure 5 and Supplementary Figure X5.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/78_uniform_expression_heatmaps_maps.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(Matrix)
})
f <- glue::glue
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
BASE <- "out/tcga-hnsc/fits/tumor-normal_q99"
OUT <- "out/tcga-hnsc/plots/named-corners"  # since 2026-12-29, with the corner names of 84_named_corners.R; the version with numbers is in out/tcga-hnsc/plots/tumor-normal_q99_uniform
TD <- path.expand("data/tcga_hnsc")
INK <- "#202b3a"
SETS <- c("Uniform", "Expression")
best <- list("Uniform" = best_fit(lapply(f("{BASE}_uniform/fits/12_{1:8}.rds"), readRDS)), "Expression" = best_fit(lapply(f("{BASE}_empirical/fits/12_{1:8}.rds"), readRDS)))
stopifnot(all(sapply(best, \(x) all(is_kept(x)))))
nonneg <- \(s) sweep(pmax(s, 0), 2, colSums(pmax(s, 0)), "/")
share <- lapply(best, \(x) nonneg(get_share(x)))
tumors <- grep("^.{13}01", colnames(share[[1]]), value = T)
share <- lapply(share, \(s) s[, tumors])
stopifnot(length(tumors) == 502)

# Rows: matched by the highest correlation of proportions (corners.csv); the last four have no partner of their own
E_NAMES <- fread("out/tcga-hnsc/plots/tumor-normal_q99_empirical/00_corner_names.csv")[k == 12][order(corner), label]
U_ROWS <- c("Immune" = 5, "Fibroblast" = 4, "Muscle" = 10, "HPV-associated" = 8, "NRF2" = 3, "C1" = 1, "C2" = 6, "C5" = 12, "C6" = 9, "Technical" = 2, "NR5A1" = 7, "CCL28" = 11)
PAIRED <- names(U_ROWS)[1:10]
r <- cor(t(share$Uniform), t(share$Expression), method = "spearman")
pair_r <- setNames(r[cbind(U_ROWS[PAIRED], match(PAIRED, E_NAMES))], PAIRED)
print(round(pair_r, 2))
stopifnot(max.col(r[U_ROWS[PAIRED], ]) == match(PAIRED, E_NAMES))
ROWS <- c(PAIRED, "NR5A1", "CCL28", "C3", "C4")
corner_of <- function(set, row) if (set == "Uniform") unname(U_ROWS[row]) else match(row, E_NAMES)
# Names of the Uniform corners from 84_named_corners.R. C3 and C4 (rows NR5A1 and CCL28 here) are not C3 and C4 of Expression.
U_NAMES <- fread(file.path(OUT, "corner_names.csv"))[id == "U 99% 12"][order(corner), label]
label_of <- function(set, row) if (set == "Uniform") U_NAMES[U_ROWS[row]] else row
stopifnot(label_of("Uniform", PAIRED) == PAIRED, setequal(label_of("Uniform", c("NR5A1", "CCL28")), c("C3", "C4")))

s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
meta <- fread("out/tcga-hnsc/tables/sample_meta.csv", na.strings = c("", "NA"))[match(tumors, barcode)]
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
# The 15 readouts are defined as in 45_all_readouts.R
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
gdc <- fread(cmd = f("zcat {TD}/TCGA-HNSC.clinical.tsv.gz"))
icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
cp <- read_matrix(file.path(TD, "gistic_hnsc.tsv"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA)
amplified <- \(g) cp[g, match(s15, substr(colnames(cp), 1, 15))] == 2
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
stage <- \(x, levels) match(sub("[ABC]$", "", toupper(x)), levels)
GROUPS <- list(
  "Immune / purity" = list("TCR reads" = tcr[match(s16, SampleBarcode), totTCR_reads], "Leukocytes" = leu[match(s16, s), v], "Purity" = pur[match(s15, array), purity]),
  "HPV / genome" = list("HPV+" = pt$SUBTYPE == "HNSC_HPV+", "Hypomethylated" = sub_dt[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
    "NRF2 path. mut." = mutated(c("NFE2L2", "KEAP1", "CUL3")), "TP53 mut." = mutated("TP53"), "NSD1 mut." = mutated("NSD1"), "CASP8 mut." = mutated("CASP8"),
    "SOX2 amp." = amplified("SOX2"), "CCND1 amp." = amplified("CCND1"), "EGFR amp." = amplified("EGFR")),
  "Clinical" = list("Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "Stage" = stage(meta$AJCC_PATHOLOGIC_TUMOR_STAGE, paste("STAGE", c("I", "II", "III", "IV"))),
    "T stage" = stage(meta$PATH_T_STAGE, paste0("T", 0:4)), "N stage" = stage(meta$PATH_N_STAGE, paste0("N", 0:3)),
    "Oral cavity" = grepl("^C00|^C0[2-6]", icd), "Larynx" = grepl("^C32", icd), "Age" = meta$AGE, "Male" = meta$SEX == "Male"),
  "RNA quality" = list("RIN" = qc$RIN, "Read depth" = qc$reads)
)
readouts <- lapply(unlist(unname(GROUPS), recursive = F), as.numeric)

readouts[["Plate"]] <- NULL
plate <- ifelse(qc$plate %in% names(which(table(qc$plate) >= 8)), qc$plate, NA)
cor_dt <- lapply(SETS, \(set) CJ(corner = 1:12, readout = names(readouts), sorted = F)[, {
  t <- suppressWarnings(cor.test(share[[set]][corner, ], readouts[[readout]], method = "spearman", exact = F))
  .(rho = t$estimate, p = t$p.value)
}, by = .(corner, readout)][, `:=`(set = set, fdr = p.adjust(p, "BH"))]) %>%
  rbindlist()
cor_dt[["group"]] <- rep(names(GROUPS), lengths(GROUPS))[match(cor_dt$readout, names(readouts))]
plate_dt <- lapply(SETS, \(set) data.table(corner = 1:12, readout = "Plate (R\u00b2)", rho = apply(share[[set]], 1, \(y) summary(lm(rank(y[!is.na(plate)]) ~ plate[!is.na(plate)]))$adj.r.squared), p = NA_real_, set = set, fdr = 0, group = "RNA quality")) %>%
  rbindlist()
cor_dt <- rbind(cor_dt, plate_dt)
row_dt <- lapply(SETS, \(set) data.table(set, row = ROWS, corner = sapply(ROWS, corner_of, set = set))[!is.na(corner)][, label := label_of(set[[1]], row)]) %>%
  rbindlist()
stopifnot(row_dt[, .N, by = set]$N == 12)
cor_dt <- merge(cor_dt, row_dt, by = c("set", "corner"))
fwrite(cor_dt, file.path(OUT, "k12_variables.csv"))
minus <- \(x) gsub("-", "\u2212", x)

theme_set(theme_classic(base_size = 11, base_family = "Liberation Sans") + theme(text = element_text(colour = INK), axis.text = element_text(colour = INK), strip.background = element_blank(),
  plot.title = element_text(size = 12, face = "bold"), axis.line = element_blank(), axis.ticks = element_blank()))
plot_cor <- function(set_now) {
  d <- cor_dt[set == set_now]
  d[["readout"]] <- factor(d$readout, c(names(readouts), "Plate (R\u00b2)"))
  d[["group"]] <- factor(d$group, names(GROUPS))
  d[["label"]] <- factor(d$label, rev(row_dt[set == set_now, label]))
  ggplot(d, aes(readout, label, fill = rho)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(data = d[(abs(rho) >= 0.3 & fdr < 0.05) | readout == "Plate (R\u00b2)"], aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", rho))), colour = abs(rho) > 0.45), size = 2.7) +
    facet_grid(cols = vars(group), scales = "free_x", space = "free_x") +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.7, 0.7), oob = scales::squish, breaks = c(-0.6, -0.3, 0, 0.3, 0.6), labels = minus, name = "Spearman \u03c1\n(plate: R\u00b2)") +
    labs(x = NULL, y = NULL, title = paste(set_now, "marginals")) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), strip.text = element_text(size = 9), strip.clip = "off")
}
p1 <- plot_cor("Uniform") / plot_cor("Expression") + plot_layout(guides = "collect") +
  plot_annotation(title = "Corner proportions against clinical and technical variables, k = 12, 502 primary tumors",
    subtitle = "Rows 1 to 10 are matched between the panels (highest correlation of proportions); C3 and C4 (last two rows) have no partner and are different corners in the two panels.\nNumbers: |\u03c1| \u2265 0.3 and FDR < 0.05 (Benjamini-Hochberg, per panel). Plate has no order: adjusted R\u00b2, all values printed.")
ggsave(file.path(OUT, "k12_1_variables.png"), p1, width = 12.5, height = 11, dpi = 200, bg = "white")
ggsave(file.path(OUT, "k12_1_variables.pdf"), p1, width = 12.5, height = 11, device = cairo_pdf, bg = "white")

# ---- Marker scores in single cells ----
key <- \(v) gsub("-", ".", v, fixed = T)
old <- fread("out/figures/fig5/tables/cells.csv")  # scores of Figure 5, for a check
cell <- fread("out/tcga-hnsc/former-figure5/cells_v4.csv")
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
scores <- list()
row_dt[["n_cells"]] <- 0L
for (set in SETS) {
  fc <- get_fold_change(best[[set]]$profile)
  for (i in which(row_dt$set == set)) {
    x <- sort(fc[, row_dt$corner[[i]]], decreasing = T)
    genes <- head(names(x)[x >= 1], 100)
    row_dt[["n_cells"]][[i]] <- sum(genes %in% rownames(sc))
    scores[[paste(set, row_dt$row[[i]])]] <- score_cells(genes)
  }
}
check <- sapply(1:12, \(j) cor(scores[[paste("Expression", E_NAMES[[j]])]][match(old$cell, key(cell$cell))], old[[paste0("s", j)]]))
if (anyNA(check)) check <- sapply(1:12, \(j) cor(scores[[paste("Expression", E_NAMES[[j]])]][match(old$cell, cell$cell)], old[[paste0("s", j)]]))
cat("correlation with the stored scores of Figure 5:", round(check, 4), "\n")
TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells")
type_dt <- lapply(seq_len(nrow(row_dt)), \(i) data.table(row_dt[i], type = cell$type, score = scores[[paste(row_dt$set[[i]], row_dt$row[[i]])]])[, .(mean = mean(score)), by = .(set, row, corner, label, n_cells, type)]) %>%
  rbindlist()
fwrite(type_dt, file.path(OUT, "k12_cell_types.csv"))
print(type_dt[order(-mean), .(highest = type[1], mean = mean[1], second = type[2], mean2 = mean[2], n = n_cells[1]), by = .(set, label)][order(set)], digits = 2)
type_dt[, s := (mean - min(mean)) / (max(mean) - min(mean)), by = .(set, row)]
plot_types <- function(set_now) {
  d <- type_dt[set == set_now]
  levels <- row_dt[set == set_now, paste0(label, ", ", n_cells)]
  d[["label"]] <- factor(paste0(d$label, ", ", d$n_cells), rev(levels))
  d[["type"]] <- factor(d$type, TYPES, sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T)))
  ggplot(d, aes(type, label, fill = s)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = s > 0.55), size = 2.9) +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Color scaled per row") +
    labs(x = NULL, y = NULL, title = paste(set_now, "marginals")) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
}
p2 <- plot_types("Uniform") + plot_types("Expression") + plot_layout(guides = "collect") +
  plot_annotation(title = f("Mean marker score per cell type, k = 12 ({format(nrow(cell), big.mark = ',')} cells, GSE181919)"),
    subtitle = "Markers minus control genes of similar expression. After each name: number of markers found in the single-cell data. C3 and C4 are different corners in the two panels.\nColor is scaled per row, so compare the printed numbers when a row is near zero.") &
  theme(legend.position = "bottom")
ggsave(file.path(OUT, "k12_2_cell_types.png"), p2, width = 14, height = 7.2, dpi = 200, bg = "white")
ggsave(file.path(OUT, "k12_2_cell_types.pdf"), p2, width = 14, height = 7.2, device = cairo_pdf, bg = "white")

# ---- Maps ----
cells <- data.table(id = key(cell$cell), type = cell$type, as.data.table(scores))
names(cells)[-(1:2)] <- names(scores)
cells <- merge(cells, old[, .(id = key(cell), hpv)], by = "id")
all_dt <- merge(cells, fread("out/tcga-hnsc/former-figure5/kleverov_cells.csv")[, .(id = key(cell), x = tsne_1, y = tsne_2)], by = "id")
mal_dt <- merge(cells, fread("out/tcga-hnsc/former-figure5/kleverov_malignant.csv")[, .(id = key(cell), x = umap_1, y = umap_2)], by = "id")
stopifnot(nrow(all_dt) == 54239, nrow(mal_dt) == 5113)
TCOL <- c("T cells" = "#1F77B4", "B_Plasma cells" = "#9CC9EA", "Macrophages" = "#5E4FA2", "Dendritic cells" = "#C3B1E1", "Mast cells" = "#8F8F8F",
  "Fibroblasts" = "#2CA02C", "Endothelial cells" = "#8A8B3A", "Myocytes" = "#8B0000", "Epithelial cells" = "#F7B7A3", "Malignant cells" = "#C46A55")
theme_map <- theme_void(base_size = 9, base_family = "Liberation Sans") + theme(text = element_text(colour = INK), plot.title = element_text(size = 9.5, face = "bold"), plot.subtitle = element_text(size = 8, colour = "#555555"), plot.margin = margin(4, 5, 4, 5))
score_map <- function(d, set, row, size) {
  v <- d[[paste(set, row)]]
  q <- quantile(v, c(0.01, 0.998))
  d <- data.table(d[, .(x, y)], s = (pmin(pmax(v, q[1]), q[2]) - q[1]) / (q[2] - q[1]))
  ggplot(d[order(s)], aes(x, y)) +
    ggrastr::geom_point_rast(aes(colour = s), size = size, stroke = 0, raster.dpi = 300) +
    scale_colour_gradientn(colours = c("#E4E7EA", "#A9C6DA", "#1F5F8B", "#0B2F4A"), limits = c(0, 1), breaks = c(0, 1), labels = c("low", "high"), name = "Marker score, each map scaled separately") +
    labs(title = paste0(set, ": ", label_of(set, row)), subtitle = minus(f("mean {sprintf('%.2f', mean(v))}; range {sprintf('%.2f', q[1])} to {sprintf('%.2f', q[2])}"))) +
    theme_map
}
maps <- function(d, size, reference, title, name) {
  pair <- lapply(PAIRED, \(row) lapply(SETS, \(set) score_map(d, set, row, size))) %>% unlist(recursive = F)
  single <- list(score_map(d, "Uniform", "NR5A1", size), score_map(d, "Uniform", "CCL28", size), score_map(d, "Expression", "C3", size), score_map(d, "Expression", "C4", size))
  p <- wrap_plots(c(reference, pair, single), design = paste(c("AABB", apply(matrix(LETTERS[3:26], ncol = 4, byrow = T), 1, paste, collapse = "")), collapse = "\n"), guides = "collect") +
    plot_annotation(title = title, subtitle = "Rows 2 to 6: matched corners side by side (Uniform, then Expression). Last row: C3 and C4, which have no partner and are different corners in the two fits.\nColor range: 1st to 99.8th percentile of each map.") &
    theme(legend.position = "bottom", text = element_text(family = "Liberation Sans", colour = INK))
  ggsave(file.path(OUT, paste0(name, ".png")), p, width = 13, height = 21, dpi = 170, bg = "white")
  ggsave(file.path(OUT, paste0(name, ".pdf")), p, width = 13, height = 21, device = cairo_pdf, bg = "white")
}
set.seed(1)
type_label <- all_dt[, .(x = median(x), y = median(y)), by = .(type, side = (type == "B_Plasma cells" & x > 5) | (type == "T cells" & x > 22))]
types <- ggplot(all_dt[sample(.N)], aes(x, y)) +
  ggrastr::geom_point_rast(aes(colour = type), size = 0.3, stroke = 0, raster.dpi = 300) +
  scale_colour_manual(values = TCOL, guide = "none") +
  ggrepel::geom_text_repel(data = type_label, aes(label = sub("_", "/", type)), size = 3, colour = INK, bg.color = "white", bg.r = 0.15, seed = 1) +
  labs(title = "Published cell types", subtitle = f("{format(nrow(all_dt), big.mark = ',')} cells")) + theme_map
status <- \(d, size) ggplot(d[sample(.N)], aes(x, y)) +
  ggrastr::geom_point_rast(aes(colour = hpv), size = size, stroke = 0, raster.dpi = 300) +
  scale_colour_manual(values = c("HPV+" = "#D62728", "HPV-" = "#9A9FA5"), labels = \(x) paste(minus(x), "sample"), name = NULL, guide = guide_legend(override.aes = list(size = 2.5))) +
  labs(title = "HPV status of the sample", subtitle = f("{format(nrow(d), big.mark = ',')} cells")) + theme_map
maps(all_dt, 0.25, list(types, status(all_dt, 0.3)), "Marker scores of all corners in all cells (t-SNE), k = 12", "k12_3_tsne_all_cells")
print(fread("out/tcga-hnsc/former-figure5/kleverov_malignant.csv", nrows = 2))
mal_dt[["sample"]] <- old[match(mal_dt$id, key(old$cell)), sample]
by_sample <- ggplot(mal_dt[sample(.N)], aes(x, y)) +
  ggrastr::geom_point_rast(aes(colour = sample), size = 0.7, stroke = 0, raster.dpi = 300) +
  scale_colour_discrete(guide = "none") +
  labs(title = "Sample", subtitle = f("One color per sample, {uniqueN(mal_dt$sample)} samples")) + theme_map
maps(mal_dt, 0.7, list(status(mal_dt, 0.7), by_sample), "Marker scores of all corners in malignant cells (UMAP), k = 12", "k12_4_umap_malignant_cells")

# HPV status of single-cell samples, as in Figure 5E: mean score of the malignant cells of samples with at least 20 of them
auc <- \(x, pos) (mean(rank(x)[pos]) - (sum(pos) + 1) / 2) / sum(!pos)
m <- data.table(cells, sample = old[match(cells$id, key(old$cell)), sample])[type == "Malignant cells"]
hpv_dt <- m[, c(.(n = .N), lapply(.SD, mean)), by = .(sample, hpv), .SDcols = names(scores)][n >= 20]
hpv_auc <- sapply(names(scores), \(v) auc(hpv_dt[[v]], hpv_dt$hpv == "HPV+"))
cat("samples:", table(hpv_dt$hpv), "\n")
print(round(sort(hpv_auc, decreasing = T), 2))
cat("done\n")
