# All readouts for Figure 5B, 5E and the supplement: 15 in TCGA, the 11 shared ones in CPTAC (definitions as in 44_shared_readouts.R), for the TCGA-reference shares and for the shares of CPTAC's own fit.
# Columns of the main figure: shared readouts with |rho| >= 0.3 for at least one and the same corner, with the same sign, in both cohorts; plus HPV, leukocytes and purity, which CPTAC cannot test.
# CPTAC shares: TCGA corner profiles as reference (42_cptac_validation.R). Stored fits only. Run from the repository root.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(GeneralDualSimplex)})
f <- glue::glue; RES <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; TD <- path.expand("data/tcga_hnsc"); CD <- path.expand("data/cptac_hnscc/HS_CPTAC_HNSCC_"); source("analysis/tcga-hnsc/shared/hnsc_functions.R"); K <- 12
nonneg <- function(s) { s <- pmax(s, 0); sweep(s, 2, colSums(s), "/") }; NRF2 <- c("NFE2L2", "KEAP1", "CUL3")
# TCGA, definitions as in the report
t1 <- fread(file.path(OUT, "tcga_v4.csv")); ST <- t(as.matrix(t1[, paste0("c", 1:K), with = F])); s15 <- substr(t1$tumour, 1, 15); s16 <- substr(t1$tumour, 1, 16)
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(t1$tumour, 1, 12), patient)]; gdc <- fread(cmd = f("zcat {TD}/TCGA-HNSC.clinical.tsv.gz")); icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]; stopifnot(!anyNA(icd), all(icd == pt$ICD_10, na.rm = T))  # patient.tsv lacks the code of 5 tumors
tcr <- fread(file.path(TD, "mitcr.tsv")); cp <- read_matrix(file.path(TD, "gistic_hnsc.tsv")); maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mt <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA); at <- \(g) cp[g, match(s15, substr(colnames(cp), 1, 15))] == 2
RT <- list("T cells" = tcr[match(s16, SampleBarcode), totTCR_reads], "Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "NRF2 path. mut." = mt(NRF2), "TP53 mut." = mt("TP53"), "NSD1 mut." = mt("NSD1"), "CASP8 mut." = mt("CASP8"),
  "SOX2 amp." = at("SOX2"), "CCND1 amp." = at("CCND1"), "EGFR amp." = at("EGFR"), "Larynx" = grepl("^C32", icd), "Oral cavity" = grepl("^C00|^C0[2-6]", icd)) %>% lapply(as.numeric)
# CPTAC
SC <- as.matrix(read.csv(file.path(RES, "cptac_reference_shares.csv"), row.names = 1, check.names = F)); id <- colnames(SC); cli <- fread(paste0(CD, "CLI.tsi"), na.strings = c("NA", ""))[-1][match(id, case_id)]
mu <- read_matrix(paste0(CD, "SomaticMutations_gene_level.cbt")); cn <- read_matrix(paste0(CD, "SCNA_log2_gene_level.cct")); mc <- \(g) { m <- colSums(mu[intersect(g, rownames(mu)), , drop = F] > 0) > 0; m[id] }; ac <- \(g) cn[g, ][id] >= 1  # at least twice the normal copy number
RC <- list("T cells" = cli$CD3_IHC_count, "Grade" = substr(cli$histologic_grade, 2, 2), "NRF2 path. mut." = mc(NRF2), "TP53 mut." = mc("TP53"), "NSD1 mut." = mc("NSD1"), "CASP8 mut." = mc("CASP8"), "SOX2 amp." = ac("SOX2"), "CCND1 amp." = ac("CCND1"), "EGFR amp." = ac("EGFR"),
  "Larynx" = cli$tumor_site_curated == "Larynx", "Oral cavity" = cli$tumor_site_curated %in% c("Oral cavity", "Lip")) %>% lapply(as.numeric); RC[["Oral cavity"]][is.na(cli$tumor_site_curated)] <- NA

pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt")); leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]; sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
ONLY <- list("HPV+" = pt$SUBTYPE == "HNSC_HPV+", "Leukocytes" = leu[match(s16, s), v], "Purity" = pur[match(s15, array), purity], "Hypomethylated" = sub_dt[match(substr(t1$tumour, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated") %>% lapply(as.numeric)
own <- nonneg(get_share(best_fit(lapply(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{1:8}.rds"), readRDS))))[, id]; m <- fread(file.path(RES, "corner_correlation.csv"))
one <- function(S, R, set) { d <- CJ(corner = 1:K, readout = names(R), sorted = F); t <- Map(\(j, r) suppressWarnings(cor.test(S[j, ], R[[r]], method = "spearman", exact = F)), d$corner, d$readout)
  d[, `:=`(set = set, rho = sapply(t, `[[`, "estimate"), p = sapply(t, `[[`, "p.value"), n = sapply(R, \(r) sum(!is.na(r)))[readout])][, fdr := p.adjust(p, "BH")][] }
free <- own[m$one_to_one, ]  # row j: the CPTAC corner matched one to one with TCGA corner j by gene profile
all_dt <- rbind(one(ST, c(RT, ONLY), "TCGA"), one(SC, RC, "CPTAC, TCGA-reference"), one(free, RC, "CPTAC, reference-free"))
w <- dcast(all_dt[readout %in% names(RC)], corner + readout ~ set, value.var = "rho"); setnames(w, c("CPTAC, reference-free", "CPTAC, TCGA-reference", "TCGA"), c("free", "ref", "tcga"))
old <- fread(file.path(RES, "shared_readouts.csv"))[w, on = .(corner, readout)]; stopifnot(max(abs(old$tcga - old$i.tcga)) < 1e-8, max(abs(old$cptac - old$ref)) < 1e-8)
pick <- w[abs(tcga) >= 0.3 & abs(ref) >= 0.3 & sign(tcga) == sign(ref)]; print(pick); cat("chosen:", unique(pick$readout), "\n"); all_dt[, main := readout %in% c(pick$readout, "HPV+", "Leukocytes", "Purity")]
cat("agreement with TCGA, all 132 pairs: reference", w[, cor(tcga, ref)], " reference-free", w[, cor(tcga, free)], "| chosen columns only:", w[readout %in% pick$readout, cor(tcga, ref)], "| columns left out:", w[!readout %in% pick$readout, cor(tcga, ref)], "\n"); ok <- m[r_profile >= 0.5, tcga]; cat("reference-free, five returning corners:", w[corner %in% ok, cor(tcga, free)], "\n")
fwrite(all_dt, file.path(RES, "all_readouts.csv")); print(dcast(all_dt[set != "TCGA" & main], corner ~ set + readout, value.var = "rho")[, lapply(.SD, round, 2)])
