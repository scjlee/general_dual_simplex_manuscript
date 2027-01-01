# Two 2-by-3 heatmaps, one panel per k. Needs 01_load.R, 03_scree.R and 04_corner_names.R in the same R session.
# 1. Spearman correlation of corner proportions with metadata, 502 tumors; fields and definitions of Supplementary Figure X (figure/fig5/source/tables_tumor_normal.R).
#    Printed: every |rho| > 0.1, whatever its FDR (FDR is in the CSV), and every plate R2.
#    All 17 fields are shown, not the subset of Figure 5B, which was selected with the k = 12 fit.
# 2. Mean marker score per annotated cell type, GSE181919, as in Figure 5C (stored scores).
TCGA_DIR <- path.expand("data/tcga_hnsc")
tumors <- samples[is_tumor]
s12 <- substr(tumors, 1, 12)
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
patient_dt <- fread(file.path(TCGA_DIR, "patient.tsv"), na.strings = "NA")[match(s12, patient)]
gdc <- fread(cmd = f("zcat {TCGA_DIR}/TCGA-HNSC.clinical.tsv.gz"))
icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]
tcr <- fread(file.path(TCGA_DIR, "mitcr.tsv"))
gistic <- read_matrix(file.path(TCGA_DIR, "gistic_hnsc.tsv"))
maf <- fread(file.path(TCGA_DIR, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
purity_dt <- fread(file.path(TCGA_DIR, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
leukocyte_dt <- fread(file.path(TCGA_DIR, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
methylation <- fread(file.path(TCGA_DIR, "TCGASubtype.tsv"))
qc_tumor <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
ALTERED <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALTERED & gene %in% g, sample], NA)
amplified <- \(g) gistic[g, match(s15, substr(colnames(gistic), 1, 15))] == 2
metadata <- list(
  "HPV+" = patient_dt$SUBTYPE == "HNSC_HPV+", "NRF2 path. mut." = mutated(c("NFE2L2", "KEAP1", "CUL3")), "SOX2 amp." = amplified("SOX2"), "TP53 mut." = mutated("TP53"), "NSD1 mut." = mutated("NSD1"),
  "CASP8 mut." = mutated("CASP8"), "CCND1 amp." = amplified("CCND1"), "EGFR amp." = amplified("EGFR"), "Hypomethylated" = methylation[match(s12, pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
  "TCR reads" = tcr[match(s16, SampleBarcode), totTCR_reads], "Leukocytes" = leukocyte_dt[match(s16, s), v], "Purity" = purity_dt[match(s15, array), purity],
  "Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[patient_dt$GRADE], "Larynx" = grepl("^C32", icd), "Oral cavity" = grepl("^C00|^C0[2-6]", icd), "RIN" = qc_tumor$RIN, "Read depth" = qc_tumor$reads
) %>%
  lapply(\(x) as.numeric(unname(x)))
in_plate <- qc_tumor$plate %in% names(which(table(qc_tumor$plate) >= 8))

metadata_dt <- lapply(SLIDE_KS, function(k_now) {
  s <- share[[as.character(k_now)]][, is_tumor]
  d <- CJ(corner = seq_len(k_now), field = names(metadata), sorted = F)
  tests <- Map(\(j, r) suppressWarnings(cor.test(s[j, ], metadata[[r]], method = "spearman", exact = F)), d$corner, d$field)
  d[["n"]] <- sapply(metadata, \(x) sum(!is.na(x)))[d$field]
  d[["value"]] <- sapply(tests, \(x) x$estimate[[1]])
  d[["fdr"]] <- p.adjust(sapply(tests, `[[`, "p.value"), "BH")  # over all pairs at this k
  plate <- data.table(corner = seq_len(k_now), field = "Plate (R\u00b2)", n = sum(in_plate), value = apply(s, 1, \(y) summary(lm(rank(y[in_plate]) ~ factor(qc_tumor$plate[in_plate])))$adj.r.squared), fdr = NA_real_)
  data.table(k = k_now, rbind(d, plate))
}) %>%
  rbindlist()

# Checks against the stored tables
if (IS_UNIFORM) {
  UNIFORM_TABLES <- "out/tcga-hnsc/plots/tumor-normal_q99_uniform"
  read_uniform <- function(name) {
    d <- rbindlist(lapply(f("{UNIFORM_TABLES}/{name}{c('', '_k-5-7-11-13')}.csv"), fread))[startsWith(k, "U ")]
    d[["k"]] <- as.integer(sub("U ", "", d$k))
    d[k %in% SLIDE_KS]
  }
  cell_type_dt <- read_uniform("cell_types")[, .(k, corner, type, mean)]
  stored <- read_uniform("corners")
  stopifnot(nrow(stored) == sum(SLIDE_KS), nrow(cell_type_dt) == 10 * sum(SLIDE_KS), all(mapply(\(k, j, n) length(markers[[as.character(k)]][[j]]) == n, stored$k, stored$corner, stored$n_markers)))
  long <- melt(stored[, .(k, corner, "TCR reads" = TCR, "Leukocytes" = leukocytes, "Purity" = purity, "Grade" = grade, "RIN" = RIN, "Plate (R\u00b2)" = plate)], id.vars = c("k", "corner"), variable.name = "field", value.name = "rho", variable.factor = F)
  both <- merge(metadata_dt, long, by = c("k", "corner", "field"))
  all_12 <- merge(metadata_dt[k == 12], fread(file.path(UNIFORM_TABLES, "k12_variables.csv"))[set == "Uniform", .(corner, field = readout, rho)], by = c("corner", "field"))
  cat("metadata, pairs also stored:", nrow(both), "largest difference", both[, max(abs(value - rho))], "; k = 12:", nrow(all_12), "pairs", all_12[, max(abs(value - rho))], "\n")
  stopifnot(nrow(both) == 6 * sum(SLIDE_KS), both[, max(abs(value - rho))] < 1e-6, nrow(all_12) > 0, all_12[, max(abs(value - rho))] < 1e-6)
} else {
  stored <- fread(file.path(TABLE_DIR, "03_correlation_metadata.csv"))
  both <- merge(metadata_dt, stored[, .(k, corner = corner_in_fit, field = readout, rho)], by = c("k", "corner", "field"))
  fig5 <- merge(metadata_dt[k == 12], fread("out/figures/fig5/tables/readouts.csv")[set == "TCGA", .(corner, field = sub("^T cells$", "TCR reads", readout), rho, fdr5 = fdr)], by = c("corner", "field"))
  fig5_plate <- merge(metadata_dt[k == 12 & grepl("^Plate", field)], fread("out/figures/fig5/tables/plate.csv"), by = "corner")
  cat("metadata, pairs also stored (k 9 to 13):", nrow(both), "largest difference", both[, max(abs(value - rho))], "\nFigure 5 table:", nrow(fig5), fig5[, max(abs(value - rho))], "plate", fig5_plate[, max(abs(value - R2))], "\n")
  stopifnot(nrow(both) == sum(c(9, 11, 12, 13)) * 17, both[, max(abs(value - rho))] < 1e-6, nrow(fig5) == 12 * 17, fig5[, max(abs(value - rho))] < 1e-6, fig5_plate[, max(abs(value - R2))] < 1e-6)
  cat("stored fields not shown:\n")
  print(stored[k %in% SLIDE_KS & !readout %in% names(metadata), .(largest = max(abs(rho))), by = readout])

  cell_type_dt <- rbind(
    fread(file.path(TABLE_DIR, "07_single_cell_scores.csv"))[k %in% setdiff(SLIDE_KS, SMALL_KS), .(k, corner, type, mean)],
    fread(f("{TABLE_DIR}_k-5-7/cell_types.csv"))[k %in% SMALL_KS, .(k, corner, type, mean)]
  )
  stored_markers <- unique(fread(file.path(TABLE_DIR, "07_single_cell_scores.csv"))[k %in% SLIDE_KS, .(k, corner, markers)])
  stopifnot(all(mapply(\(k, j, n) length(markers[[as.character(k)]][[j]]) == n, stored_markers$k, stored_markers$corner, stored_markers$markers)))
  fig5_cells <- fread("figure/fig5/data/C_means.csv", header = T) %>% melt(id.vars = "type", variable.name = "corner", value.name = "fig5", variable.factor = F)
  fig5_cells[["corner"]] <- as.integer(fig5_cells$corner)
  check <- merge(cell_type_dt[k == 12], fig5_cells, by = c("type", "corner"))
  cat("cell scores, k = 12 against Figure 5C: largest difference", check[, max(abs(mean - fig5))], "\n")
  stopifnot(nrow(check) == 120, check[, max(abs(mean - fig5))] < 1e-6, nrow(cell_type_dt) == 10 * sum(SLIDE_KS))
}
cell_type_dt[["scaled"]] <- cell_type_dt[, .(s = (mean - min(mean)) / (max(mean) - min(mean))), by = .(k, corner)]$s

# Rows in the same order as in corner_correlation_with_k12.png
add_names <- function(d) {
  d[["name"]] <- mapply(\(k, j) CORNER_NAMES[[as.character(k)]][[j]], d$k, d$corner)
  d
}
metadata_dt <- add_names(metadata_dt)
cell_type_dt <- add_names(cell_type_dt)
# Number of marker genes per corner, printed after the name in the marker score heatmaps; n_in_cells: those present in GSE181919, which the score uses
sc_genes <- rownames(readRDS("out/shared/gse181919_lognorm.rds"))
cell_type_dt[["n_markers"]] <- mapply(\(k, j) length(markers[[as.character(k)]][[j]]), cell_type_dt$k, cell_type_dt$corner)
cell_type_dt[["n_in_cells"]] <- mapply(\(k, j) sum(markers[[as.character(k)]][[j]] %in% sc_genes), cell_type_dt$k, cell_type_dt$corner)
count_labels <- function(k_now) {
  d <- unique(cell_type_dt[k == k_now, .(name, n_markers)])
  stopifnot(!anyDuplicated(d$name))
  setNames(f("{d$name} ({d$n_markers})"), d$name)
}
fwrite(metadata_dt[, .(k, corner, name, field, n, value, fdr)], file.path(SLIDE_DIR, "heatmap_metadata.csv"))
fwrite(cell_type_dt[, .(k, corner, name, n_markers, n_in_cells, type, mean_score = mean)], file.path(SLIDE_DIR, "heatmap_single_cell.csv"))
row_order <- \(k_now) rho_dt[k == k_now][, .(first = as.integer(corner_12)[which.max(rho)], top = max(rho)), by = name][order(first, -top), name]
heat_theme <- theme_minimal(base_size = 17, base_family = "Liberation Sans") +
  theme(panel.grid = element_blank(), axis.text = element_text(colour = "black"), axis.text.x = element_text(angle = 45, hjust = 1), plot.title = element_text(size = 20), strip.text = element_blank(), panel.spacing.x = unit(2, "mm"), legend.key.height = unit(12, "mm"))

FIELDS <- c(names(metadata), "Plate (R\u00b2)")
plot_metadata <- function(k_now) {
  d <- metadata_dt[k == k_now]
  d[["name"]] <- factor(d$name, rev(row_order(k_now)))
  d[["block"]] <- fcase(d$field %in% FIELDS[1:9], "a", d$field %in% FIELDS[10:12], "b", d$field %in% FIELDS[13:15], "c", default = "d")
  d[["field"]] <- factor(d$field, FIELDS)
  is_plate <- grepl("^Plate", d$field)
  ggplot(d, aes(field, name)) +
    geom_tile(data = d[!is_plate], aes(fill = value), colour = "white", linewidth = 0.6) +
    geom_tile(data = d[is_plate], fill = "#ECECEC", colour = "white", linewidth = 0.6) +
    geom_text(data = d[is_plate | abs(value) > 0.1], aes(label = minus(sprintf("%.2f", ifelse(grepl("^Plate", field), pmax(value, 0), value))), colour = !grepl("^Plate", field) & (value > 0.45 | value < -0.37)), size = 3.4, family = "Liberation Sans") +
    facet_grid(cols = vars(block), scales = "free_x", space = "free_x") +
    scale_colour_manual(values = c("FALSE" = "black", "TRUE" = "white"), guide = "none") +
    scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.7, 0.7), oob = scales::squish, breaks = c(-0.6, -0.3, 0, 0.3, 0.6), labels = minus, name = "Spearman \u03c1") +
    scale_x_discrete(expand = c(0, 0)) +
    scale_y_discrete(expand = c(0, 0)) +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    heat_theme
}
ggsave(file.path(SLIDE_DIR, "heatmap_metadata.png"), wrap_plots(lapply(SLIDE_KS, plot_metadata), ncol = 3, guides = "collect"), width = 28, height = 13, dpi = 200, bg = "white")

TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells")
TYPE_LABELS <- sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T))
plot_cell_types <- function(k_now) {
  d <- cell_type_dt[k == k_now]
  d[["name"]] <- factor(d$name, rev(row_order(k_now)))
  d[["type"]] <- factor(d$type, TYPES, TYPE_LABELS)
  ggplot(d, aes(type, name, fill = scaled)) +
    geom_tile(colour = "white", linewidth = 0.6) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = scaled > 0.55), size = 4, family = "Liberation Sans") +
    scale_colour_manual(values = c("black", "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Marker score\n(per row)") +
    scale_x_discrete(expand = c(0, 0)) +
    scale_y_discrete(expand = c(0, 0), labels = count_labels(k_now)) +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    heat_theme
}
ggsave(file.path(SLIDE_DIR, "heatmap_single_cell.png"), wrap_plots(lapply(SLIDE_KS, plot_cell_types), ncol = 3, guides = "collect"), width = 24, height = 13, dpi = 200, bg = "white")

cat("Strongest corner per field, by |rho|:\n")
print(dcast(metadata_dt[, .SD[which.max(abs(value))], by = .(k, field)][, .(field = factor(field, FIELDS), k, x = sprintf("%s %.2f", name, value))], field ~ k, value.var = "x"))
cat("Highest and second cell type per corner:\n")
print(cell_type_dt[order(-mean), .(highest = type[1], score = round(mean[1], 2), second = type[2], next_score = round(mean[2], 2)), by = .(k, name)][order(k)])
cat("heatmaps done\n")
