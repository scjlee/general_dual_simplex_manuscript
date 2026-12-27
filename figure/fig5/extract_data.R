# Plotted values of Figure 5, reduced from the analysis tables. No tumor or cell identifiers are written. Nothing is fitted.
# Run from the repository root. The scripts that made the input tables are in figure/fig5/source/ and artifact/20261224_fig5_tcga_hnsc/ (see README.md).
suppressPackageStartupMessages({library(data.table); library(magrittr)})
IN <- "out/20261226_fig5_draft"; REP <- "artifact/20261224_fig5_tcga_hnsc"; TO <- "figure/fig5/data"
read_in <- \(file) fread(file.path(IN, file)); save <- \(d, file) fwrite(d, file.path(TO, file))
round_to <- \(d) d[, lapply(.SD, \(v) if (is.double(v)) signif(v, 6) else v)]

# A: maps of genes and tumors, fitted corners
save(round_to(read_in("umap_genes_v4.csv")[, .(gene, x, y, corner)]), "A_genes.csv")
save(round_to(read_in("umap_tumors_v3.csv")[, .(x, y, hpv)]), "A_tumors.csv")
OUT <- IN; source(file.path(IN, "label_offsets_v3.R"))  # OFF: label positions set by hand (the file reads OUT)
save(merge(read_in("umap_corners_v3.csv"), OFF, by = c("map", "corner")) %>% round_to(), "A_corners.csv")

# B and E: correlations with measurements; first three marker genes; proteins
overview <- fread(file.path(REP, "biology_k12_k13_overview.csv"))[sums == "k = 12"]
save(overview[, .(corner, genes = gsub(" ", ", ", sub("^((\\S+ ){2}\\S+).*", "\\1", markers)))], "B_genes.csv")
save(fread(file.path(REP, "all_readouts.csv"))[main == T & set != "CPTAC, reference-free", .(set, corner, readout, n, rho, fdr)], "BE_readouts.csv")
save(fread(file.path(REP, "cptac_validation_protein.csv"))[, .(corner, rho, next_best)], "E_proteins.csv")

# C: published coordinates (Kleverov et al.) and marker scores; only the maps that are drawn
cell <- read_in("cells_v5.csv"); key <- \(v) gsub("-", ".", v, fixed = T)
all_map <- read_in("kleverov_cells.csv")[, .(cell = key(cell), x = tsne_1, y = tsne_2)]; mal_map <- read_in("kleverov_malignant.csv")[, .(cell = key(cell), x = umap_1, y = umap_2)]
all <- merge(cell, all_map, by = "cell"); mal <- merge(cell, mal_map, by = "cell"); stopifnot(nrow(all) == 54239, nrow(mal) == 5113, all(mal$type == "Malignant cells"), uniqueN(all$sample) == 37)
save(round_to(all[, .(type, x, y, s5, s7, s12, s3)]), "C_cells.csv.gz"); save(round_to(mal[, .(hpv, x, y, s2, s8, s1)]), "C_malignant.csv")
save(fread(file.path(IN, "celltype_v5.csv"), header = T), "C_means.csv")

# D: share of the HPV-associated corner; mean score of malignant cells per sample
save(round_to(read_in("tcga_v4.csv")[!is.na(hpv), .(hpv, share = c2)]), "D_tumors.csv"); save(round_to(read_in("hpv_sc_v5.csv")[, .(hpv, score, cells = n)]), "D_samples.csv")
