# Do the corners follow the same measurements in TCGA and in CPTAC? Every TCGA readout of 261226_TCGA-HNSC_biology_k12-k13.Rmd that CPTAC also has is used.
# CPTAC shares: TCGA corner profiles as reference (42_cptac_validation.R). Stored fits only. Run from the repository root.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(GeneralDualSimplex)})
f <- glue::glue; RES <- "artifact/20261224_fig5_tcga_hnsc"; OUT <- "out/20261226_fig5_draft"; TD <- path.expand("~/data/tcga_hnsc"); CD <- path.expand("~/data/cptac_hnscc/HS_CPTAC_HNSCC_"); source(file.path(RES, "hnsc_functions.R")); K <- 12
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
print(data.table(readout = names(RT), tcga_n = sapply(RT, \(x) sum(!is.na(x))), tcga_mean = round(sapply(RT, mean, na.rm = T), 2), cptac_n = sapply(RC, \(x) sum(!is.na(x))), cptac_mean = round(sapply(RC, mean, na.rm = T), 2)))
as_mtx <- \(R) do.call(cbind, R); rho <- \(S, R) suppressWarnings(cor(t(S), as_mtx(R), method = "spearman", use = "pairwise"))
pv <- \(S, R) sapply(R, \(r) apply(S, 1, \(s) suppressWarnings(cor.test(s, r, method = "spearman", exact = F)$p.value)))
a <- rho(ST, RT); b <- rho(SC, RC); pa <- pv(ST, RT); pb <- pv(SC, RC); long <- data.table(corner = rep(1:K, ncol(a)), readout = rep(colnames(a), each = K), tcga = c(a), cptac = c(b), fdr_tcga = p.adjust(c(pa), "BH"), fdr_cptac = p.adjust(c(pb), "BH"))
neg <- which(pt$SUBTYPE == "HNSC_HPV-"); long[["tcga_hpv_neg"]] <- c(rho(ST[, neg], lapply(RT, `[`, neg)))
fwrite(long, file.path(RES, "shared_readouts.csv"))
agree <- \(x, y) c(pearson = cor(x, y), spearman = cor(x, y, method = "spearman")); print(round(rbind(all = agree(c(a), c(b)), hpv_neg_tcga = agree(long$tcga_hpv_neg, c(b)), no_technical = agree(c(a[-4, ]), c(b[-4, ])), no_site = agree(c(a[, 1:9]), c(b[, 1:9])), no_nrf2_tcell = agree(c(a[, -c(1, 3)]), c(b[, -c(1, 3)]))), 2))
# null: measurements of whole CPTAC tumors shuffled against the shares
set.seed(1); null <- replicate(5000, { i <- sample(ncol(SC)); cor(c(a), c(rho(SC, lapply(RC, `[`, i)))) }); cat("permutation p", (1 + sum(null >= cor(c(a), c(b)))) / 5001, " null 95%:", quantile(null, .95), "\n")
s <- long[fdr_tcga < 0.01]; cat("TCGA FDR<0.01:", nrow(s), " same sign:", s[, sum(sign(tcga) == sign(cptac))], " | with |rho|>=0.3:", s[abs(tcga) >= .3, .N], s[abs(tcga) >= .3, sum(sign(tcga) == sign(cptac))], "\n"); print(long[abs(tcga) >= .3 | fdr_cptac < 0.05][order(-abs(cptac)), lapply(.SD, \(v) if (is.numeric(v)) signif(v, 2) else v)])
cat("per measurement, correlation over the 12 corners\n"); print(round(diag(cor(a, b)), 2)); cat("per corner\n"); print(round(diag(cor(t(a), t(b))), 2))
