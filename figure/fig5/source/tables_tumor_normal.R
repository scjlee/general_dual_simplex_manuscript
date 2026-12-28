# Analysis tables of Figure 5 from the stored fit of 502 TCGA tumors and 44 normal samples (Expression sums, k = 12, 99% distance filter). Nothing is fitted.
# Replaces extract.R, umap.R, umap_v3.R, tables_v4.R and tables_v5.R of the first version (tumors only, 99.9% filter); definitions are unchanged unless noted.
# The fit: artifact/20261224_fig5_tcga_hnsc/67_fit_small_steps_ks.R. Run from the repository root:
#   OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript figure/fig5/source/tables_tumor_normal.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(Matrix)
  library(GeneralDualSimplex)
})
f <- glue::glue
FITS <- f("out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps/fits/12_{1:8}.rds")
HPV <- "2"  # HPV-associated corner
OUT <- "out/20261228_fig5_tumor-normal"
MAPS <- "out/20261226_fig5_draft"  # kleverov_cells.csv and kleverov_malignant.csv of kleverov_maps.R
TD <- path.expand("~/data/tcga_hnsc")
CPTAC <- path.expand("~/data/cptac_hnscc/HS_CPTAC_HNSCC_")
K <- 12
source("artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R")
dir.create(OUT, showWarnings = F)
save <- \(d, file) fwrite(d, file.path(OUT, file))
unit <- \(m) sweep(m, 2, colSums(m), "/")
nonneg <- \(s) unit(pmax(s, 0))  # shares: negative values set to 0, then rescaled to sum 1 per sample
auc <- function(s, p) {
  known <- !is.na(p)
  s <- s[known]
  p <- p[known]
  (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p)
}

fit <- best_fit(lapply(FITS, readRDS))
stopifnot(all(is_kept(fit)))
profile <- fit$profile
genes <- rownames(profile)
samples <- colnames(fit$H_tilde)
tumors <- samples[substr(samples, 14, 15) == "01"]
stopifnot(length(tumors) == 502, all(substr(setdiff(samples, tumors), 14, 15) == "11"))
share <- nonneg(get_share(fit))
expr <- readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )


# ---- Markers: at least 2-fold over the next highest corner, at most 100 per corner ----
fc <- get_fold_change(profile)
markers <- lapply(setNames(nm = colnames(fc)), \(j) {
  x <- sort(fc[, j], decreasing = T)
  head(names(x)[x >= 1], 100)
})
stopifnot(!anyDuplicated(unlist(markers)))
save(data.table(corner = rep(1:K, lengths(markers)), gene = unlist(markers), log2_fold = unlist(lapply(names(markers), \(j) fc[markers[[j]], j]))), "markers.csv")


# ---- A: UMAPs of genes and samples, each built together with the fitted corners ----
P <- project_expression(expr[genes, samples], "expression", K)$projection
ax <- 2:K
agree <- diag(cor((fit$H_tilde %*% t(P$Psi[1:K, ]))[, ax], fit$X[, ax]))  # sign of each dimension
stopifnot(min(abs(agree)) > 0.9)
build <- function(points, corners) {
  set.seed(4)
  xy <- uwot::umap(rbind(points, sweep(corners[, ax], 2, sign(agree), "*")), nn_method = "annoy", n_neighbors = 10, n_threads = 1)
  n <- nrow(points)
  list("points" = xy[1:n, ], "corners" = data.table(corner = 1:K, x = xy[n + 1:K, 1], y = xy[n + 1:K, 2]))
}
gene_map <- build(t(P$sigma[ax] * P$Phi[ax, ]), fit$X)
sample_map <- build(t(P$sigma[ax] * P$Psi[ax, ]), t(fit$Omega))
label <- setNames(rep(1:K, lengths(markers)), unlist(markers))
save(data.table(gene = genes, x = gene_map$points[, 1], y = gene_map$points[, 2], corner = label[genes]), "umap_genes.csv")
subtype <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(samples, 1, 12), patient), SUBTYPE]
status <- ifelse(samples %in% tumors, fcoalesce(sub("HNSC_", "", subtype), "unknown"), "normal")
save(data.table(sample = samples, x = sample_map$points[, 1], y = sample_map$points[, 2], hpv = status), "umap_samples.csv")
save(rbind(data.table(map = "genes", gene_map$corners), data.table(map = "tumors", sample_map$corners)), "umap_corners.csv")
hpv <- setNames(c("HPV+" = T, "HPV-" = F)[status], samples)
save(data.table(sample = tumors, hpv = hpv[tumors], share = share[HPV, tumors]), "hpv_tumors.csv")
save(data.table(sample = samples, status, t(share)), "shares_tcga.csv")
cat("AUC HPV, tumors:", auc(share[HPV, tumors], hpv[tumors]), "\n")


# ---- C, D, E: marker scores of single cells ----
# Mean of the markers minus the mean over markers of 100 control genes from the marker's own expression bin (24 bins)
cell <- fread(cmd = "zcat ~/data/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2", header = F) %>%
  setnames(c("cell", "patient", "sample", "sex", "age", "tissue", "subsite", "hpv", "type"))
cell[["cell"]] <- gsub("-", ".", cell$cell, fixed = T)
cell[["type"]] <- gsub(".", " ", cell$type, fixed = T)
sc <- readRDS("out/gse181919_lognorm.rds")[, cell$cell]
bin <- setNames(cut(rank(Matrix::rowMeans(sc), ties.method = "first"), 24, labels = F), rownames(sc))
by_bin <- split(names(bin), bin)
score <- sapply(markers, function(g) {
  g <- intersect(g, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
})
colnames(score) <- paste0("s", 1:K)
rm(sc)
cell <- data.table(cell[, .(cell, sample, patient, hpv, type)], score)
save(cell, "cells.csv")
save(cell[, lapply(.SD, mean), by = type, .SDcols = paste0("s", 1:K)] %>% setnames(c("type", 1:K)), "cell_types.csv")
cell[["hpv_score"]] <- cell[[paste0("s", HPV)]]
per_sample <- cell[type == "Malignant cells", .(score = mean(hpv_score), n = .N), by = .(patient, sample, hpv)][n >= 20]
save(per_sample, "hpv_cells.csv")
cat("AUC HPV, single-cell samples:", auc(per_sample$score, per_sample$hpv == "HPV+"), " p =", wilcox.test(score ~ hpv, per_sample, exact = T)$p.value, "\n")


# ---- F: shares of CPTAC samples with the TCGA profiles held fixed ----
# Weighted least squares, weights 1/sqrt(mean); CPTAC RNA divided by gene length, estimated from TCGA counts and TPM
cptac <- \(file) read_matrix(paste0(CPTAC, file))
counts <- read_matrix(file.path(TD, "TCGA-HNSC.star_counts.tsv.gz"))
symbol <- fread(file.path(TD, "gencode.v36.annotation.gtf.gene.probemap"))[match(rownames(counts), id), gene]
both <- tumors[substr(tumors, 1, 16) %in% colnames(counts)]
ratio <- (2^counts[match(genes, symbol), substr(both, 1, 16)] - 1) / expr[genes, both]
ratio[!is.finite(ratio) | ratio == 0] <- NA
len <- setNames(matrixStats::rowMedians(sweep(ratio, 2, matrixStats::colMedians(ratio, na.rm = T), "/"), na.rm = T), genes)
rm(counts, ratio)
to_linear <- function(m) {
  m[is.na(m)] <- 0
  g <- intersect(names(which(!is.na(len))), rownames(m))
  unit(pmax(2^m[g, ] - 1, 0) / len[g])
}
rna <- to_linear(cptac("RNAseq_RSEM_UQ_log2_Tumor.cct"))
rna_normal <- to_linear(cptac("RNAseq_RSEM_UQ_log2_Normal.cct"))
place <- function(m) {
  g <- rownames(rna)
  w <- 1 / sqrt(rowMeans(rna) + 1e-12)
  s <- qr.coef(qr(unit(profile[g, ]) * w), m[g, ] * w)
  rownames(s) <- 1:K
  nonneg(unit(s))
}
placed <- place(rna)
placed_normal <- place(rna_normal)
id <- colnames(placed)
cat("CPTAC tumors:", length(id), " shared genes:", nrow(rna), "\n")
save(data.table(sample = id, t(placed)), "shares_cptac.csv")
pairs <- intersect(colnames(placed_normal), id)
save(data.table(corner = 1:K, normal = rowMeans(placed_normal[, pairs]), tumor = rowMeans(placed[, pairs]), pairs = length(pairs)), "cptac_normals.csv")

# marker proteins, standardized and averaged; own corner against the best other corner
protein <- cptac("Proteomics_TMT_Gene_level_Tumor.cct")
protein <- protein[rowSums(!is.na(protein)) >= 60, ]
shared <- intersect(colnames(protein), id)
z <- t(scale(t(protein[, shared])))
level <- sapply(markers, \(g) colMeans(z[intersect(g, rownames(z)), , drop = F], na.rm = T))
cc <- cor(t(placed[, shared]), level, method = "spearman", use = "pairwise.complete.obs")
save(data.table(corner = 1:K, proteins = sapply(markers, \(g) sum(g %in% rownames(z))), rho = diag(cc), next_best = sapply(1:K, \(j) max(cc[-j, j]))), "proteins.csv")


# ---- B, F: correlations with measurements (definitions of 45_all_readouts.R; new: RIN, read depth and plate) ----
ALTERED <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
NRF2 <- c("NFE2L2", "KEAP1", "CUL3")
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
patient_dt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
gdc <- fread(cmd = f("zcat {TD}/TCGA-HNSC.clinical.tsv.gz"))
icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
gistic <- read_matrix(file.path(TD, "gistic_hnsc.tsv"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
purity <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
leukocytes <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
methylation <- fread(file.path(TD, "TCGASubtype.tsv"))
qc <- fread("out/261226_TCGA-HNSC_normal-and-QC/qc.csv")[match(tumors, sample)]
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALTERED & gene %in% g, sample], NA)
amplified <- \(g) gistic[g, match(s15, substr(colnames(gistic), 1, 15))] == 2
tcga_readouts <- list(
  "T cells" = tcr[match(s16, SampleBarcode), totTCR_reads], "Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[patient_dt$GRADE],
  "NRF2 path. mut." = mutated(NRF2), "TP53 mut." = mutated("TP53"), "NSD1 mut." = mutated("NSD1"), "CASP8 mut." = mutated("CASP8"),
  "SOX2 amp." = amplified("SOX2"), "CCND1 amp." = amplified("CCND1"), "EGFR amp." = amplified("EGFR"), "Larynx" = grepl("^C32", icd), "Oral cavity" = grepl("^C00|^C0[2-6]", icd),
  "HPV+" = patient_dt$SUBTYPE == "HNSC_HPV+", "Leukocytes" = leukocytes[match(s16, s), v], "Purity" = purity[match(s15, array), purity],
  "Hypomethylated" = methylation[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
  "RIN" = qc$RIN, "Read depth" = qc$reads
)
cli <- fread(paste0(CPTAC, "CLI.tsi"), na.strings = c("NA", ""))[-1][match(id, case_id)]
mutations <- cptac("SomaticMutations_gene_level.cbt")
copies <- cptac("SCNA_log2_gene_level.cct")
c_mutated <- \(g) (colSums(mutations[intersect(g, rownames(mutations)), , drop = F] > 0) > 0)[id]
c_amplified <- \(g) copies[g, ][id] >= 1  # at least twice the normal copy number
site <- cli$tumor_site_curated
cptac_readouts <- list(
  "T cells" = cli$CD3_IHC_count, "Grade" = substr(cli$histologic_grade, 2, 2),
  "NRF2 path. mut." = c_mutated(NRF2), "TP53 mut." = c_mutated("TP53"), "NSD1 mut." = c_mutated("NSD1"), "CASP8 mut." = c_mutated("CASP8"),
  "SOX2 amp." = c_amplified("SOX2"), "CCND1 amp." = c_amplified("CCND1"), "EGFR amp." = c_amplified("EGFR"), "Larynx" = site == "Larynx", "Oral cavity" = ifelse(is.na(site), NA, site %in% c("Oral cavity", "Lip"))
)
correlate <- function(s, readouts, set) {
  readouts <- lapply(readouts, as.numeric)
  d <- CJ(corner = 1:K, readout = names(readouts), sorted = F)
  tests <- Map(\(j, r) suppressWarnings(cor.test(s[j, ], readouts[[r]], method = "spearman", exact = F)), d$corner, d$readout)
  d[["set"]] <- set
  d[["n"]] <- sapply(readouts, \(r) sum(!is.na(r)))[d$readout]
  d[["rho"]] <- sapply(tests, `[[`, "estimate")
  d[["fdr"]] <- p.adjust(sapply(tests, `[[`, "p.value"), "BH")
  d
}
all_dt <- rbind(correlate(share[, tumors], tcga_readouts, "TCGA"), correlate(placed, cptac_readouts, "CPTAC, TCGA-reference"))
# Columns shown in B and F: |rho| >= 0.3 for the same corner, with the same sign, in both cohorts. Only in B: measurements that CPTAC cannot test, and RNA quality.
wide <- dcast(all_dt[readout %in% names(cptac_readouts)], corner + readout ~ set, value.var = "rho") %>% setnames(c("corner", "readout", "cptac", "tcga"))
pick <- wide[abs(tcga) >= 0.3 & abs(cptac) >= 0.3 & sign(tcga) == sign(cptac)]
print(pick)  # SOX2 amplification misses the rule (NRF2 corner: 0.28 in TCGA, 0.32 in CPTAC); the author added it
cat("agreement of all", nrow(wide), "pairs: r =", wide[, cor(tcga, cptac)], " shown:", wide[readout %in% pick$readout, cor(tcga, cptac)], " not shown:", wide[!readout %in% pick$readout, cor(tcga, cptac)], "\n")
all_dt[["main"]] <- all_dt$readout %in% c(pick$readout, "SOX2 amp.", "HPV+", "Leukocytes", "Purity", "RIN", "Read depth")
save(all_dt, "readouts.csv")

# ---- Supplementary Figure X: the same measurements against the corners of CPTAC's own stored fit (tumors only, 99.9% filter) ----
# One-to-one match of the gene profiles (Pearson correlation of centered log2 profiles), as in 43_corner_correlation.R
own_fit <- best_fit(lapply(f("out/261226_CPTAC-HNSC_k12/fits/cptac_12_{1:8}.rds"), readRDS))
stopifnot(all(is_kept(own_fit)))
own_genes <- intersect(genes, rownames(own_fit$profile))
own_match <- match_corners(centred_log(profile[own_genes, ]), centred_log(own_fit$profile[own_genes, ]), method = "pearson")
own_share <- nonneg(get_share(own_fit))[, id]
save(data.table(sample = id, t(own_share)), "shares_cptac_own.csv")
matched <- own_share[own_match$match, ]
save(data.table(corner = 1:K, own = own_match$match, r_profile = own_match$r, rho_share = sapply(1:K, \(j) cor(placed[j, ], matched[j, ], method = "spearman")), genes = length(own_genes)), "cptac_own_match.csv")
save(rbind(all_dt[, .(corner, readout, set, n, rho, fdr)], correlate(matched, cptac_readouts, "CPTAC, own fit")), "readouts_all.csv")

# Plate has no order: adjusted R2 of the ranked shares on plate, plates with at least 8 tumors
in_plate <- qc$plate %in% names(which(table(qc$plate) >= 8))
plate <- apply(share[, tumors], 1, \(y) summary(lm(rank(y[in_plate]) ~ factor(qc$plate[in_plate])))$adj.r.squared)
save(data.table(corner = 1:K, R2 = plate, tumors = sum(in_plate), plates = uniqueN(qc$plate[in_plate])), "plate.csv")
print(data.table(corner = 1:K, plate = round(plate, 3), dcast(all_dt[main == T & set == "TCGA"], corner ~ readout, value.var = "rho")[, -1] %>% round(2)))
