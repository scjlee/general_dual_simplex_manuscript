# Numbers of the Results text (text/result/figure5_TCGA_draft.md) that no table of tables_tumor_normal.R holds. Stored fits only; nothing is fitted.
# Run from the repository root, after tables_tumor_normal.R:
#   Rscript figure/fig5/source/text_numbers.R > out/20261228_fig5_tumor-normal/text_numbers.log
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(GeneralDualSimplex)
})
f <- glue::glue
IN <- "out/20261228_fig5_tumor-normal"
RES <- "artifact/20261224_fig5_tcga_hnsc"
TD <- path.expand("~/data/tcga_hnsc")
CPTAC <- path.expand("~/data/cptac_hnscc/HS_CPTAC_HNSCC_")
NAMES <- c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "C5", "Muscle")
source(file.path(RES, "hnsc_functions.R"))
read_in <- \(file) fread(file.path(IN, file), header = T)
shares <- function(file, first) {
  d <- read_in(file)
  m <- t(as.matrix(d[, first:(first + 11), with = F]))
  dimnames(m) <- list(1:12, d$sample)
  m
}
auc <- function(s, p) {
  known <- !is.na(p)
  s <- s[known]
  p <- p[known]
  (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p)
}
spearman <- \(a, b) cor(a, b, method = "spearman", use = "complete.obs")
section <- \(x) cat("\n##", x, "\n")
tcga <- shares("shares_tcga.csv", 3)
status <- read_in("shares_tcga.csv")$status
is_tumor <- status != "normal"
placed <- shares("shares_cptac.csv", 2)
own <- shares("shares_cptac_own.csv", 2)
stopifnot(sum(is_tumor) == 502, identical(colnames(placed), colnames(own)))

section("Marker genes (first 12 of each corner) and number")
read_in("markers.csv")[, .(n = .N, genes = paste(head(gene, 12), collapse = " ")), by = corner][, paste0(NAMES[corner], " (", n, "): ", genes)] %>% cat(sep = "\n")
cat("NRF2 targets among the NRF2 markers:", intersect(c("AKR1C1", "AKR1C2", "AKR1C3", "TXNRD1", "NQO1", "GCLM", "GPX2", "SRXN1", "CYP4F11"), read_in("markers.csv")[corner == 5, gene]), "\n")

section("Normal tissue against tumors (TCGA, proportions of the fit): mean, and patients with both samples")
patient <- substr(colnames(tcga), 1, 12)
pairs <- intersect(patient[!is_tumor], patient[is_tumor])
a <- match(pairs, ifelse(is_tumor, NA, patient))
b <- match(pairs, ifelse(is_tumor, patient, NA))
print(data.table(name = NAMES, normal = rowMeans(tcga[, !is_tumor]), tumor = rowMeans(tcga[, is_tumor]), tumors_above_0.1 = rowSums(tcga[, is_tumor] > 0.1),
                 pairs = length(pairs), paired_normal = rowMeans(tcga[, a]), paired_tumor = rowMeans(tcga[, b]),
                 p = sapply(1:12, \(j) wilcox.test(tcga[j, a], tcga[j, b], paired = T, exact = F)$p.value))[, lapply(.SD, \(v) if (is.double(v)) signif(v, 3) else v)])
print(read_in("cptac_normals.csv")[, .(name = NAMES[corner], normal = round(normal, 3), tumor = round(tumor, 3), pairs)])

section("HPV")
hpv <- c("HPV+" = T, "HPV-" = F)[status[is_tumor]]
h <- tcga[2, is_tumor]
cat("AUC", auc(h, hpv), " medians", median(h[hpv %in% T]), median(h[hpv %in% F]), " HPV- above the HPV+ median:", sum(h[hpv %in% F] > median(h[hpv %in% T])), "of", sum(hpv %in% F), "\n")
cells <- read_in("hpv_cells.csv")
by_patient <- cells[, .(score = weighted.mean(score, n)), by = .(patient, hpv)]
cat("single cells: AUC per sample", auc(cells$score, cells$hpv == "HPV+"), "p", wilcox.test(score ~ hpv, cells)$p.value, "| per patient", auc(by_patient$score, by_patient$hpv == "HPV+"), "p", wilcox.test(score ~ hpv, by_patient)$p.value, by_patient[, .N, by = hpv]$N, "\n")

section("Readouts: agreement of TCGA and CPTAC over the 132 pairs")
wide <- dcast(read_in("readouts_all.csv")[readout %in% read_in("readouts_all.csv")[set == "CPTAC, own fit", readout]], corner + readout ~ set, value.var = "rho")
setnames(wide, c("CPTAC, own fit", "CPTAC, TCGA-reference", "TCGA"), c("own", "placed", "tcga"))
shown <- c("T cells", "Grade", "NRF2 path. mut.", "SOX2 amp.", "Oral cavity")
print(wide[, .(placed = cor(tcga, placed), own = cor(tcga, own)), by = .(shown = readout %in% shown)])
cat("all: placed", wide[, cor(tcga, placed)], " own", wide[, cor(tcga, own)], "\n")

section("Marker proteins")
protein <- read_in("proteins.csv")
print(protein[order(-rho), .(name = NAMES[corner], proteins, rho = round(rho, 3), next_best = round(next_best, 3), own_highest = rho > next_best)])

section("CPTAC fitted on its own")
matched <- read_in("cptac_own_match.csv")
stopifnot(matched$corner == 1:12)
print(matched[, .(name = NAMES[corner], own, r_profile = round(r_profile, 2), rho_share = round(rho_share, 2), genes)])
own_markers <- function(fit) {
  fc <- get_fold_change(fit$profile)
  lapply(1:12, \(j) names(sort(fc[, j], decreasing = T))[1:100])
}
tcga_fit <- best_fit(lapply(f("out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps/fits/12_{1:8}.rds"), readRDS))
cptac_fit <- best_fit(lapply(f("out/261226_CPTAC-HNSC_k12/fits/cptac_12_{1:8}.rds"), readRDS))
m1 <- own_markers(tcga_fit)
m2 <- own_markers(cptac_fit)
cat("common genes among the 100 most specific:", paste(NAMES, sapply(1:12, \(j) length(intersect(m1[[j]], m2[[matched$own[[j]]]]))), collapse = ", "), "\n")

section("Proliferation: mean of 20 standardized genes (46_hpv_proliferation.R), none on 17q12-q21")
PROLIFERATION <- c("MKI67", "PCNA", "MCM2", "MCM3", "MCM4", "MCM5", "MCM6", "MCM7", "CDK1", "CCNB1", "CCNB2", "BUB1", "AURKA", "AURKB", "PLK1", "RRM2", "TYMS", "BIRC5", "CDC20", "UBE2C")
expr <- as.matrix(readRDS(path.expand("~/data/kleverov2026/large/x/HNSC.Rda")))
z1 <- colMeans(t(scale(t(log2(expr[PROLIFERATION, colnames(tcga)[is_tumor]] + 1)))))
rna <- read_matrix(paste0(CPTAC, "RNAseq_RSEM_UQ_log2_Tumor.cct"))
z2 <- colMeans(t(scale(t(rna[PROLIFERATION, colnames(own)]))))
negative <- hpv %in% F
print(data.table(name = NAMES, tcga = apply(tcga[, is_tumor], 1, spearman, z1), tcga_hpv_negative = apply(tcga[, is_tumor][, negative], 1, spearman, z1[negative]), cptac_placed = apply(placed, 1, spearman, z2), cptac_own = apply(own[matched$own, ], 1, spearman, z2))[, lapply(.SD, \(v) if (is.double(v)) round(v, 2) else v)])

section("NRF2")
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
altered <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
id15 <- substr(colnames(tcga)[is_tumor], 1, 15)
mutated <- ifelse(id15 %in% maf$sample, id15 %in% maf[filter == "PASS" & class %in% altered & gene %in% c("NFE2L2", "KEAP1", "CUL3"), sample], NA)
cat("AUC of the NRF2 corner in TCGA:", auc(tcga[5, is_tumor], mutated), " mutated", sum(mutated, na.rm = T), "of", sum(!is.na(mutated)), "\n")

section("Fits of Supplementary Table 1 (502 tumors, 13,934 common genes) against the fit of Figure 5: Spearman correlation of proportions, tumors")
for (sums in c("Expression", "Uniform")) {
  other <- pmax(get_share(best_fit(lapply(f("out/261226_TCGA-HNSC_common-genes/fits/{sums}_12_{1:8}.rds"), readRDS))), 0)
  other <- sweep(other, 2, colSums(other), "/")
  q <- cor(t(tcga[, is_tumor]), t(other[, colnames(tcga)[is_tumor]]), method = "spearman")
  cat(sums, "\n")
  print(data.table(name = NAMES, closest = max.col(q), rho = round(apply(q, 1, max), 2), reciprocal = sapply(1:12, \(i) which.max(q[, which.max(q[i, ])]) == i)))
}
