# CPTAC tumors deconvolved with fixed TCGA corner profiles: checks against measurements that are not RNA, and the HPV corner of the stored
# Uniform k = 9 fit on the gene list of Kleverov et al. No corner is fitted. Run from the repository root.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(Matrix); library(GeneralDualSimplex)})
f <- glue::glue; RES <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; DATA <- path.expand("data"); K <- 12
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); profile <- fit$profile
nonneg <- function(s) { s <- pmax(s, 0); sweep(s, 2, colSums(s), "/") }; unit <- \(m) sweep(m, 2, colSums(m), "/")
get_markers <- function(p) { fc <- get_fold_change(p); lapply(setNames(nm = colnames(fc)), \(j) { x <- sort(fc[, j], decreasing = T); head(names(x)[x >= 1], 100) }) }
auc <- function(s, p) { i <- !is.na(p); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
rho <- function(a, b) { t <- suppressWarnings(cor.test(a, b, method = "spearman", exact = F)); c(rho = unname(t$estimate), p = t$p.value, n = sum(complete.cases(a, b))) }
KU <- readRDS("out/tcga-hnsc/fits/first-analysis/cd_best.rds")$B[["paper 535 uniform 9"]]; WU <- pmax(KU$W, 0); HU <- KU$H; rownames(HU) <- colnames(WU) <- 1:9

# CPTAC RNA divided by gene length (from TCGA counts and TPM)
cnt <- read_matrix(file.path(DATA, "tcga_hnsc/TCGA-HNSC.star_counts.tsv.gz")); probe <- fread(file.path(DATA, "tcga_hnsc/gencode.v36.annotation.gtf.gene.probemap")); sym <- probe[match(rownames(cnt), id), gene]
expr <- readRDS(file.path(DATA, "kleverov2026/large/x/HNSC.Rda")) %>% as.matrix() %>% `[`(!duplicated(rownames(.)), )
share <- get_share(fit); all_genes <- union(rownames(profile), rownames(WU)) %>% intersect(rownames(expr)); st <- colnames(share)[substr(colnames(share), 1, 16) %in% colnames(cnt)]
r <- (2^cnt[match(all_genes, sym), substr(st, 1, 16)] - 1) / expr[all_genes, st]; r[!is.finite(r) | r == 0] <- NA
len <- setNames(matrixStats::rowMedians(sweep(r, 2, matrixStats::colMedians(r, na.rm = T), "/"), na.rm = T), all_genes); rm(cnt, r)
cp <- function(x) { m <- read_matrix(file.path(DATA, f("cptac_hnscc/HS_CPTAC_HNSCC_{x}"))); m }
lin <- function(m) { m[is.na(m)] <- 0; g <- intersect(names(which(!is.na(len))), rownames(m)); pmax(2^m[g, ] - 1, 0) / len[g] }
RT <- cp("RNAseq_RSEM_UQ_log2_Tumor.cct"); RN <- cp("RNAseq_RSEM_UQ_log2_Normal.cct"); MT <- lin(RT); MN <- lin(RN)
place <- function(p, m, ref = m, power = 0.5) { g <- intersect(rownames(p), rownames(m)); w <- (rowMeans(unit(ref[g, ])) + 1e-12)^-power; s <- qr.coef(qr(unit(p[g, ]) * w), unit(m[g, ]) * w); rownames(s) <- colnames(p); s }
placed <- nonneg(unit(place(profile, MT))); normal <- nonneg(unit(place(profile, MN, MT)))
old <- fread(file.path(OUT, "cptac_v4.csv")); cat("agreement with panel E:", cor(placed["8", ], old$placed8), "\n")
write.csv(placed, file.path(RES, "cptac_reference_shares.csv"))
cli <- fread(file.path(DATA, "cptac_hnscc/HS_CPTAC_HNSCC_CLI.tsi"), na.strings = c("NA", ""))[-1][match(colnames(RT), case_id)]
NAMES <- c("basal edge", "HPV-associated", "keratinizing", "technical", "immune", "S100A7", "fibroblast", "NRF2", "late epidermal", "gland/airway", "mucosal", "muscle")

cat("\n== proteins of the marker genes (TMT), own corner against the other 11\n"); mk <- get_markers(profile); PR <- cp("Proteomics_TMT_Gene_level_Tumor.cct")
PR <- PR[rowSums(!is.na(PR)) >= 60, ]; id <- intersect(colnames(PR), colnames(placed)); z <- t(scale(t(PR[, id])))
prot <- sapply(mk, \(g) colMeans(z[intersect(g, rownames(z)), , drop = F], na.rm = T)); cc <- cor(t(placed[, id]), prot, method = "spearman", use = "p")
tab <- data.table(corner = 1:K, name = NAMES, proteins = sapply(mk, \(g) sum(g %in% rownames(z))), rho = diag(cc), p = sapply(1:K, \(j) rho(placed[j, id], prot[, j])["p"]), rank_of_own = sapply(1:K, \(j) rank(-cc[, j])[j]), next_best = sapply(1:K, \(j) max(cc[-j, j])))
print(tab[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 2) else v)]); fwrite(tab, file.path(RES, "cptac_validation_protein.csv"))

cat("\n== matched adjacent normal against tumor\n"); b <- intersect(colnames(RN), colnames(RT)); cat("pairs", length(b), "\n")
nt <- data.table(corner = 1:K, name = NAMES, normal = rowMeans(normal[, b]), tumor = rowMeans(placed[, b]), p = sapply(1:K, \(j) wilcox.test(normal[j, b], placed[j, b], paired = T, exact = F)$p.value)); print(nt[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 2) else v)]); fwrite(nt, file.path(RES, "cptac_validation_normal.csv"))

cat("\n== pathology and DNA\n"); path <- sapply(regmatches(cli$tumor_pathology_review, gregexpr("(?<=SCC |PDCa )[0-9]+(?=%)", cli$tumor_pathology_review, perl = T)), \(v) if (length(v)) mean(as.numeric(v)) else NA); print(summary(path)); print(head(unique(cli$tumor_pathology_review), 12))
CN <- cp("SCNA_log2_gene_level.cct"); cna <- apply(CN, 2, sd, na.rm = T)[colnames(RT)]; grade <- as.numeric(substr(cli$histologic_grade, 2, 2)); cd3 <- as.numeric(cli$CD3_IHC_count)
non <- colSums(placed[c("5", "7", "10", "12"), ]); print(rbind(nonmalignant_vs_pathology_tumor_pct = rho(non, path), nonmalignant_vs_copy_number_sd = rho(non, cna), pathology_vs_copy_number = rho(path, cna)) %>% signif(2))
ph <- rbindlist(lapply(1:K, \(j) data.table(corner = j, name = NAMES[j], t(c(cd3 = rho(placed[j, ], cd3)[1:2], grade = rho(placed[j, ], grade)[1:2], tumor_pct = rho(placed[j, ], path)[1:2], cna = rho(placed[j, ], cna)[1:2]))))); print(ph[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 2) else v)]); fwrite(ph, file.path(RES, "cptac_validation_phenotype.csv"))

cat("\n== CPTAC's own fit: C3N-02693\n"); own <- get_share(best_fit(lapply(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{1:8}.rds"), readRDS))); ID <- "C3N-02693"; print(rbind(share = round(own[, ID], 2), rank = apply(own, 1, \(v) rank(-v)[colnames(own) == ID])))

cat("\n== HPV corner: main fit against Uniform k = 9 on the gene list of Kleverov et al.\n")
lab <- fread(file.path(DATA, "tcga_hnsc/patient.tsv"), na.strings = "NA"); hpv <- \(b) c("HNSC_HPV-" = F, "HNSC_HPV+" = T)[lab$SUBTYPE[match(substr(b, 1, 12), lab$patient)]]
common <- intersect(colnames(HU), colnames(share)); h <- hpv(common); T1 <- nonneg(share)["2", common]; T2 <- nonneg(unit(HU))["6", common]; T3 <- nonneg(unit(HU * colSums(WU)))["6", common]
neg <- setdiff(colnames(RT), ID); mt <- MT
row <- function(name, t, c, c0) data.table(name, tcga_auc = auc(t, h), tcga_pos_median = median(t[which(h)]), tcga_neg_above = mean(t[which(!h)] > median(t[which(h)])), cptac_rank = rank(-c)[ID], cptac_share = c[ID], cptac_neg_median = median(c[neg]), cptac_neg_max = max(c[neg]), self_place_rho = cor(t, c0[common], method = "spearman"), self_auc = auc(c0[common], h))
TC <- expr[all_genes, common]; pu <- \(m, ref, pw) place(WU, m, ref, pw); resc <- \(s) nonneg(unit(s / colSums(WU)))
res <- rbind(row("main, k = 12", T1, placed["2", ], nonneg(unit(place(profile, TC)))["2", ]),
  row("Uniform k = 9, share, weight 1/mean", T2, resc(pu(MT, MT, 1))["6", ], resc(pu(TC, TC, 1))["6", ]), row("Uniform k = 9, share, weight 1/sqrt(mean)", T2, resc(pu(MT, MT, .5))["6", ], resc(pu(TC, TC, .5))["6", ]),
  row("Uniform k = 9, expression, weight 1/mean", T3, nonneg(unit(pu(MT, MT, 1)))["6", ], nonneg(unit(pu(TC, TC, 1)))["6", ]))
cat("tumors", length(common), "HPV+", sum(h, na.rm = T), "HPV-", sum(!h, na.rm = T), " genes of the list in CPTAC", length(intersect(rownames(WU), rownames(MT))), "of", nrow(WU), "\n"); print(t(res[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 3) else v)])); fwrite(res, file.path(RES, "cptac_validation_hpv.csv"))

# single cells: same score as panel D
cell <- fread(file.path(OUT, "cells_v4.csv")); sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]; mu <- Matrix::rowMeans(sc); bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu)); by_bin <- split(names(bin), bin)
sc_score <- function(g) { g <- intersect(g, rownames(sc)); set.seed(1); ctl <- unique(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100)))); Matrix::colMeans(sc[g, , drop = F]) - Matrix::colMeans(sc[ctl, ]) }
mu9 <- get_markers(unit(WU)); mus <- get_markers(sweep(WU, 2, 1, "*")); S <- cbind(main = sc_score(mk[["2"]]), uniform = sc_score(mu9[["6"]]))
d <- data.table(cell[, .(sample, hpv, type)], S)[type == "Malignant cells", .(main = mean(main), uniform = mean(uniform), n = .N), by = .(sample, hpv)][n >= 20]
cat("\nmarkers", length(mk[["2"]]), length(mu9[["6"]]), "shared", length(intersect(mk[["2"]], mu9[["6"]])), "| in cells", length(intersect(mu9[["6"]], rownames(sc))), "\n", head(mu9[["6"]], 25), "\n"); print(d[, .(main = mean(main), uniform = mean(uniform), n = .N), by = hpv]); cat("AUC main", auc(d$main, d$hpv == "HPV+"), " uniform", auc(d$uniform, d$hpv == "HPV+"), "\n")
print(data.table(cell[, .(type)], S)[, lapply(.SD, \(v) round(mean(v), 3)), by = type])
