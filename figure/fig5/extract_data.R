# Plotted values of Figure 5, reduced from the analysis tables. No tumor or cell identifiers are written. Nothing is fitted.
# Run from the repository root. The input tables are made by figure/fig5/source/tables_tumor_normal.R (see README.md).
suppressPackageStartupMessages({library(data.table); library(magrittr)})
IN <- "out/figures/fig5/tables"; MAPS <- "out/figures/fig5/kleverov-maps"; TO <- "figure/fig5/data"
read_in <- \(file) fread(file.path(IN, file)); save <- \(d, file) fwrite(d, file.path(TO, file))
round_to <- \(d) d[, lapply(.SD, \(v) if (is.double(v)) signif(v, 6) else v)]

# A: maps of genes and samples, fitted corners
save(round_to(read_in("umap_genes.csv")[, .(gene, x, y, corner)]), "A_genes.csv")
save(round_to(read_in("umap_samples.csv")[, .(x, y, hpv)]), "A_tumors.csv")  # hpv: "normal" for the 44 normal samples
source("figure/fig5/source/label_offsets_tumor_normal.R")  # OFF: label positions set by hand
save(merge(read_in("umap_corners.csv"), OFF, by = c("map", "corner")) %>% round_to(), "A_corners.csv")

# B and F: correlations with measurements; plate; first three marker genes; proteins
save(read_in("markers.csv")[, .(genes = paste(head(gene, 3), collapse = ", ")), by = corner], "B_genes.csv")
save(read_in("readouts.csv")[main == T, .(set, corner, readout, n, rho, fdr)], "BF_readouts.csv")
save(read_in("plate.csv"), "B_plate.csv")
save(read_in("proteins.csv")[, .(corner, rho, next_best)], "F_proteins.csv")

# Supplementary Figure X: all measurements, and the match of CPTAC's own corners
SX <- "figure/fig5S2/data"; dir.create(SX, showWarnings = F, recursive = T)
fwrite(read_in("readouts_all.csv"), file.path(SX, "readouts.csv")); fwrite(read_in("cptac_own_match.csv")[, .(corner, own, r_profile)], file.path(SX, "own_match.csv"))

# C, D and Supplementary Figure X5: published coordinates (Kleverov et al.) and marker scores of all corners
cell <- read_in("cells.csv"); key <- \(v) gsub("-", ".", v, fixed = T)
all_map <- fread(file.path(MAPS, "kleverov_cells.csv"))[, .(cell = key(cell), x = tsne_1, y = tsne_2)]; mal_map <- fread(file.path(MAPS, "kleverov_malignant.csv"))[, .(cell = key(cell), x = umap_1, y = umap_2)]
all <- merge(cell, all_map, by = "cell"); mal <- merge(cell, mal_map, by = "cell"); stopifnot(nrow(all) == 54239, nrow(mal) == 5113, all(mal$type == "Malignant cells"), uniqueN(all$sample) == 37)
scores <- paste0("s", 1:12); short <- \(d) d[, lapply(.SD, \(v) if (is.double(v)) signif(v, 4) else v)]  # 4 digits keep the file small
fwrite(short(all[, c("type", "x", "y", scores), with = F]), "figure/fig5S/data/cells.csv.gz"); save(round_to(mal[, .(hpv, x, y, s2, s5, s1, s4, s7, s9, s10)]), "D_malignant.csv")
save(fread(file.path(IN, "cell_types.csv"), header = T), "C_means.csv")

# E: share of the HPV-associated corner; mean score of malignant cells per sample
save(round_to(read_in("hpv_tumors.csv")[!is.na(hpv), .(hpv, share)]), "E_tumors.csv"); save(round_to(read_in("hpv_cells.csv")[, .(hpv, score, cells = n)]), "E_samples.csv")
