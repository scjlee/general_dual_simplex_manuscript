# Supplementary table: Expression and Uniform sums fitted to the same genes (stored fits, k = 12, 502 TCGA tumors). Nothing is fitted. Run from the repository root.
# Rules set before the results were seen: (1) for each measurement, the corner with the largest |rho| of each choice of sums; the bootstrap of the difference picks the corner again in every resample.
# (2) outside TCGA, the corner is the one picked in TCGA for the same measurement (HPV status, NRF2 pathway mutations, T-cell receptor reads).
# Added after the results, because a reviewer noted its absence: NSD1 mutations in CPTAC, by rule (2).
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix); library(GeneralDualSimplex)})
f <- glue::glue; RES <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; TD <- path.expand("data/tcga_hnsc"); DATA <- path.expand("data"); CD <- path.expand("data/cptac_hnscc/HS_CPTAC_HNSCC_"); K <- 12; SUMS <- c("Expression", "Uniform"); N_BOOT <- 2000
source("analysis/tcga-hnsc/shared/hnsc_functions.R"); nonneg <- function(s) { s <- pmax(s, 0); sweep(s, 2, colSums(s), "/") }; NRF2 <- c("NFE2L2", "KEAP1", "CUL3"); unit <- \(m) sweep(m, 2, colSums(m), "/")
get_markers <- function(p) { fc <- get_fold_change(p); lapply(setNames(nm = colnames(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= 1], 100) }) }
auc <- function(s, p) { i <- !is.na(p); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
starts <- lapply(setNames(nm = SUMS), \(u) lapply(f("out/tcga-hnsc/fits/common-genes/fits/{u}_{K}_{1:8}.rds"), readRDS)); fits <- lapply(starts, best_fit); genes <- rownames(fits[[1]]$profile); stopifnot(identical(genes, rownames(fits[[2]]$profile)), sapply(fits, \(x) all(is_kept(x))))
main <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); raw <- lapply(fits, get_share); S <- lapply(raw, nonneg); stopifnot(identical(colnames(S[[1]]), colnames(S[[2]])))
NAMES <- c("Basal edge", "HPV-associated", "Keratinizing", "Technical", "Immune (IFN-γ)", "S100A7", "Fibroblast", "NRF2", "Late epidermal", "Gland/airway", "Mucosal", "Muscle")
to_main <- match_corners(get_share(main)[, colnames(S[[1]])], raw$Expression); cat("Expression corners of the main fit on the common genes:\n"); print(data.table(name = NAMES, to_main)); ename <- character(K); ename[to_main$match] <- NAMES

# measurements in TCGA, as in 45_all_readouts.R
t1 <- fread(file.path(OUT, "tcga_v4.csv")); s15 <- substr(t1$tumour, 1, 15); s16 <- substr(t1$tumour, 1, 16)
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(t1$tumour, 1, 12), patient)]; gdc <- fread(cmd = f("zcat {TD}/TCGA-HNSC.clinical.tsv.gz")); icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]; stopifnot(!anyNA(icd), all(icd == pt$ICD_10, na.rm = T))  # patient.tsv lacks the code of 5 tumors
tcr <- fread(file.path(TD, "mitcr.tsv")); cp <- read_matrix(file.path(TD, "gistic_hnsc.tsv")); maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mt <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA); at <- \(g) cp[g, match(s15, substr(colnames(cp), 1, 15))] == 2
RT <- list("T cells" = tcr[match(s16, SampleBarcode), totTCR_reads], "Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "NRF2 path. mut." = mt(NRF2), "TP53 mut." = mt("TP53"), "NSD1 mut." = mt("NSD1"), "CASP8 mut." = mt("CASP8"),
  "SOX2 amp." = at("SOX2"), "CCND1 amp." = at("CCND1"), "EGFR amp." = at("EGFR"), "Larynx" = grepl("^C32", icd), "Oral cavity" = grepl("^C00|^C0[2-6]", icd)) %>% lapply(as.numeric)
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt")); leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]; sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
ONLY <- list("HPV+" = pt$SUBTYPE == "HNSC_HPV+", "Leukocytes" = leu[match(s16, s), v], "Purity" = pur[match(s15, array), purity], "Hypomethylated" = sub_dt[match(substr(t1$tumour, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated") %>% lapply(as.numeric)
stopifnot(identical(t1$tumour, colnames(S[[1]]))); R <- c(RT, ONLY); X <- lapply(S, t)
best <- function(x, y) { i <- !is.na(y); r <- cor(apply(x[i, ], 2, rank), rank(y[i]))[, 1]; j <- which.max(abs(r)); unname(c(j, r[j])) }
one <- function(name) { y <- R[[name]]; b <- lapply(X, best, y); set.seed(1); d <- replicate(N_BOOT, { i <- sample(length(y), replace = T); abs(best(X$Uniform[i, ], y[i])[2]) - abs(best(X$Expression[i, ], y[i])[2]) })
  data.table(measurement = name, n = sum(!is.na(y)), expression_corner = ename[b$Expression[1]], expression_rho = b$Expression[2], uniform_corner = b$Uniform[1], uniform_rho = b$Uniform[2], difference = abs(b$Uniform[2]) - abs(b$Expression[2]), low = quantile(d, 0.025), high = quantile(d, 0.975)) }
m <- rbindlist(lapply(names(R), one)); fwrite(m, file.path(RES, "sums_measurements.csv")); print(m[, lapply(.SD, \(v) if (is.double(v)) round(v, 2) else v)])

# corners: markers, half splits, closest corner of the other sums
mk <- lapply(fits, \(x) { p <- x$profile; colnames(p) <- 1:K; get_markers(p) }); sp <- fread(file.path(RES, "common_splits_corners.csv")); between <- cor(t(raw$Expression), t(raw$Uniform), method = "spearman"); stopifnot(all(sub(" .*", "", sp[sums == "Uniform"][order(corner), markers]) == sapply(mk$Uniform, `[`, 1)), all(sub(" .*", "", sp[sums == "Expression"][order(corner), markers]) == sapply(mk$Expression, `[`, 1)))
corners <- rbindlist(lapply(SUMS, \(u) { b <- if (u == "Expression") between else t(between); j <- max.col(b); data.table(sums = u, corner = 1:K, name = if (u == "Expression") ename else NA_character_, markers = sapply(mk[[u]], \(g) paste(head(g, 4), collapse = ", ")), n_markers = lengths(mk[[u]]), splits_found = sp[sums == u][order(corner), splits_found], closest = j, r = b[cbind(1:K, j)], reciprocal = max.col(t(b))[j] == 1:K) }))
corners[sums == "Uniform", name := fifelse(reciprocal & r >= 0.5, ename[closest], "")]; fwrite(corners, file.path(RES, "sums_corners.csv")); print(corners[, lapply(.SD, \(v) if (is.double(v)) round(v, 2) else v)])

# stability
half <- function(u, s, h) best_fit(lapply(f("out/tcga-hnsc/fits/common-genes-splits/fits/{u}_{s}_{h}_{1:4}.rds"), readRDS))
direct <- sapply(setNames(nm = SUMS), \(u) sapply(1:5, \(s) { a <- half(u, s, 1)$profile; b <- half(u, s, 2)$profile; g <- intersect(rownames(a), rownames(b)); sum(match_corners(centred_log(a[g, ]), centred_log(b[g, ]), method = "pearson")$r >= 0.5) }))
agree <- sapply(SUMS, \(u) sum(sapply(starts[[u]], \(x) if (all(is_kept(x))) min(match_corners(raw[[u]], get_share(x))$r) else 0) > 0.95))

# outside TCGA: corner picked in TCGA
chosen <- function(name) sapply(SUMS, \(u) best(X[[u]], R[[name]])[1]); hc <- chosen("HPV+"); nc <- chosen("NRF2 path. mut."); tc <- chosen("T cells"); sc1 <- chosen("NSD1 mut.")
cell <- fread(file.path(OUT, "cells_v5.csv"), select = c("cell", "sample", "patient", "hpv", "type")); sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]; mu <- Matrix::rowMeans(sc); bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu)); by_bin <- split(names(bin), bin); mal <- cell$type == "Malignant cells"
score <- function(g) { g <- intersect(g, rownames(sc)); set.seed(1); dr <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100)))); Matrix::colMeans(sc[g, mal, drop = F]) - as.numeric(Matrix::crossprod(sc[names(dr), mal], as.numeric(dr))) / sum(dr) }  # as in tables_v5.R
hpv <- sapply(SUMS, \(u) { d <- data.table(cell[mal], v = score(mk[[u]][[hc[[u]]]]))[, .(v = mean(v), n = .N), by = .(sample, patient, hpv)][n >= 20]; auc(d$v, d$hpv == "HPV+") }); hpv_tcga <- sapply(SUMS, \(u) auc(X[[u]][, hc[[u]]], ONLY[["HPV+"]] == 1))
cnt <- read_matrix(file.path(TD, "TCGA-HNSC.star_counts.tsv.gz")); probe <- fread(file.path(TD, "gencode.v36.annotation.gtf.gene.probemap")); sym <- probe[match(rownames(cnt), id), gene]; expr <- readRDS(file.path(DATA, "kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
st <- t1$tumour[substr(t1$tumour, 1, 16) %in% colnames(cnt)]; r <- (2^cnt[match(genes, sym), substr(st, 1, 16)] - 1) / expr[genes, st]; r[!is.finite(r) | r == 0] <- NA; len <- setNames(matrixStats::rowMedians(sweep(r, 2, matrixStats::colMedians(r, na.rm = T), "/"), na.rm = T), genes); rm(cnt, r)
MT <- read_matrix(paste0(CD, "RNAseq_RSEM_UQ_log2_Tumor.cct")); MT[is.na(MT)] <- 0; g <- intersect(names(which(!is.na(len))), rownames(MT)); MT <- pmax(2^MT[g, ] - 1, 0) / len[g]; w <- (rowMeans(unit(MT)) + 1e-12)^-0.5
placed <- lapply(fits, \(x) nonneg(unit(qr.coef(qr(unit(x$profile[g, ]) * w), unit(MT) * w)))); id <- colnames(MT); mu2 <- read_matrix(paste0(CD, "SomaticMutations_gene_level.cbt")); mut <- colSums(mu2[intersect(NRF2, rownames(mu2)), id] > 0) > 0; cli <- fread(paste0(CD, "CLI.tsi"), na.strings = c("NA", ""))[-1][match(id, case_id)]
nrf2 <- sapply(SUMS, \(u) auc(placed[[u]][nc[[u]], ], mut)); is_nsd1 <- mu2["NSD1", id] > 0; nsd1 <- sapply(SUMS, \(u) auc(placed[[u]][sc1[[u]], ], is_nsd1)); cd3 <- sapply(SUMS, \(u) cor(placed[[u]][tc[[u]], ], as.numeric(cli$CD3_IHC_count), method = "spearman", use = "complete.obs"))
tests <- data.table(test = c("Starts (of 8) that agree with the best fit", "Corners (of 12) found in both halves in at least 4 of 5 splits", "Corners shared by two halves directly, mean of 5 splits", "HPV+ against HPV-, TCGA tumors, AUC", "HPV+ against HPV-, single-cell samples, AUC", "NRF2 pathway mutation, CPTAC tumors, AUC", "NSD1 mutation, CPTAC tumors, AUC", "CD3 staining, CPTAC tumors, Spearman rho"),
  rbind(agree, sapply(SUMS, \(u) sp[sums == u, sum(splits_found >= 4)]), colMeans(direct), hpv_tcga, hpv, nrf2, nsd1, cd3)); fwrite(tests, file.path(RES, "sums_tests.csv")); print(tests); print(direct); cat("genes", length(genes), " CPTAC genes", length(g), " mutated", sum(mut), "of", length(mut), " NSD1 mutated", sum(is_nsd1), "\nUniform corners used: HPV", hc[["Uniform"]], " NRF2", nc[["Uniform"]], " T cells", tc[["Uniform"]], "\n")
