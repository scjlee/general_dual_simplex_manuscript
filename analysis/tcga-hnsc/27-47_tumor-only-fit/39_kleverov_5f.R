# Figure 5f of Kleverov et al. from the stored Uniform fit on their gene list (k = 9, 4,326 genes, 535 samples; nothing is fitted). Run from the repository root.
# Clinical filters follow their `5g_bulk_hnsc_clinical_correlations.Rmd` (commit 7113f89). The 535 samples are rebuilt from the counts of Table S2.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2); library(patchwork)})
f <- glue::glue; OUT <- "out/tcga-hnsc/plots/kleverov-5f"; RES <- "out/tcga-hnsc/tables"; dir.create(OUT, showWarnings = F)
CLIN <- path.expand("data/kleverov2026/paper_repo/data/HNSC"); MIN_GROUP <- 6
HPV <- "6"; CORNIFIED <- "5"  # corners that hold all their CT5 and CT8 genes (s4_hnsc_further.Rmd)

fit <- readRDS("out/tcga-hnsc/fits/first-analysis/cd_best.rds")$B[["paper 535 uniform 9"]]; W <- fit$W; H <- fit$H; rownames(H) <- colnames(W) <- 1:9
stopifnot(all(apply(W[c("PAX1", "VCAM1", "SSTR2", "IL1R2"), ], 1, which.max) == as.integer(HPV)), all(apply(W[c("KRTDAP", "LCE3D", "LCE3E", "LCE3A"), ], 1, which.max) == as.integer(CORNIFIED)))
unit <- \(h) sweep(h, 2, colSums(h), "/")
clip <- \(h) pmin(pmax(h, 0), 1)  # their step before plotting
prop <- list("share" = clip(unit(H)),                          # share as in our Figure 5 (scaled matrix), before the rescaling
             "expression" = clip(unit(H * colSums(W))))        # corner profiles with equal total TPM, as `W` with column sums of 1

# clinical table, with their recoding and removal of groups with fewer than 6 samples
read_gdc <- function(path) { x <- read.csv(file.path(CLIN, path), sep = "\t", colClasses = "character"); x[!grepl("^(bcr_|CDE_ID)", x[[1]]) | x[[1]] == "", ] }
patient <- read_gdc("clinical/nationwidechildrens.org_clinical_patient_hnsc.txt"); sample <- read_gdc("biomedical/nationwidechildrens.org_biospecimen_sample_hnsc.txt")
barcode <- colnames(H); pid <- substr(barcode, 1, 12)
FACTORS <- c("anatomic_organ_subdivision", "gender", "race", "ethnicity", "history_other_malignancy", "lymph_node_neck_dissection_indicator", "lymph_node_dissection_method", "lymph_nodes_examined", "margin_status", "vital_status",
  "tumor_status", "ajcc_pathologic_tumor_stage", "extracapsular_spread_pathologic", "tumor_grade", "lymphovascular_invasion", "perineural_invasion", "radiation_treatment_adjuvant", "treatment_outcome_first_course",
  "new_tumor_event_dx_indicator", "clinical_stage", "hpv_status_p16", "egfr_amplification_status", "tissue_source_site", "pharmaceutical_tx_adjuvant", "alcohol_consumption_frequency")
x <- cbind(sample_type = sample$sample_type[match(substr(barcode, 1, 16), sample$bcr_sample_barcode)], patient[match(pid, patient$bcr_patient_barcode), FACTORS])
x[] <- lapply(x, \(v) { v[v %in% c("[Not Available]", "[Not Applicable]", "[Not Evaluated]", "[Unknown]", "[Discrepancy]", "[Completed]", "")] <- NA; v })
x$alcohol_consumption_frequency <- c("2" = "2-2.5", "2.5" = "2-2.5", "3" = "3-4", "4" = "3-4", "5" = "5-6", "6" = "5-6")[x$alcohol_consumption_frequency] %>% fcoalesce(x$alcohol_consumption_frequency)
d <- data.table(barcode, x); d[["i"]] <- seq_len(nrow(d))
ours <- fread("data/tcga_hnsc/patient.tsv", na.strings = "NA"); d[["ours"]] <- c("HNSC_HPV-" = "Negative", "HNSC_HPV+" = "Positive")[ours$SUBTYPE[match(pid, ours$patient)]]
for (n in names(prop)) { d[[paste0("ct5_", n)]] <- prop[[n]][HPV, ]; d[[paste0("ct8_", n)]] <- prop[[n]][CORNIFIED, ] }
kept <- copy(d)
repeat { small <- c("sample_type", FACTORS) %>% .[sapply(., \(v) min(table(kept[[v]])) < MIN_GROUP)]; if (!length(small)) break
  for (v in small) { n <- table(kept[[v]]); kept <- kept[!get(v) %in% names(n)[n < MIN_GROUP]] } }
cat("samples:", nrow(d), "after their group filter:", nrow(kept), "\n"); print(table(kept$hpv_status_p16, kept$sample_type)); print(table(kept$tumor_grade, kept$sample_type))
fwrite(d[, .(barcode, sample_type, p16 = hpv_status_p16, ours, tumor_grade, kept = barcode %in% kept$barcode, ct5_share, ct8_share, ct5_expression, ct8_expression)], file.path(RES, "kleverov_5f.csv"))

# medians, AUC, tests (Dunn as in rstatix: ranks over all groups, tie correction, Bonferroni)
auc <- function(s, p) { i <- !is.na(p); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
dunn <- function(s, g, a, b) { i <- !is.na(g); s <- s[i]; g <- g[i]; n <- length(s); r <- rank(s); t <- table(s); k <- length(unique(g)); na <- sum(g == a); nb <- sum(g == b)
  z <- (mean(r[g == a]) - mean(r[g == b])) / sqrt((n * (n + 1) / 12 - sum(t^3 - t) / (12 * (n - 1))) * (1 / na + 1 / nb)); min(1, 2 * pnorm(-abs(z)) * k * (k - 1) / 2) }
tumor <- d[sample_type == "Primary Tumor"]; both <- tumor[!is.na(hpv_status_p16) & !is.na(ours)]
stats <- rbindlist(lapply(names(prop), \(n) { s <- paste0("ct5_", n); g <- paste0("ct8_", n)
  one <- \(x, lab, set) data.table(definition = n, set = set, neg = sum(x[[lab]] == "Negative", na.rm = T), pos = sum(x[[lab]] == "Positive", na.rm = T), median_neg = median(x[[s]][which(x[[lab]] == "Negative")]), median_pos = median(x[[s]][which(x[[lab]] == "Positive")]),
    auc = auc(x[[s]], x[[lab]] == "Positive"), p = dunn(x[[s]], x[[lab]], "Negative", "Positive"))
  rbind(one(kept, "hpv_status_p16", "p16, their filter"), one(both, "hpv_status_p16", "p16, tumors with both labels"), one(both, "ours", "ours, tumors with both labels"), one(tumor, "ours", "ours, all primary tumors")) }))
print(stats[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 3) else v)]); fwrite(stats, file.path(RES, "kleverov_5f_hpv.csv"))
grade <- rbindlist(lapply(names(prop), \(n) rbindlist(lapply(c("with normals", "without normals"), \(w) { y <- if (w == "with normals") kept else kept[sample_type == "Primary Tumor"]; g <- paste0("ct8_", n)
  y[!is.na(tumor_grade), .(definition = n, set = w, n = .N, median = median(get(g))), by = tumor_grade][order(tumor_grade)][, p_G1_G3 := dunn(y[[g]], y$tumor_grade, "G1", "G3")] }))))
print(grade[, lapply(.SD, \(v) if (is.numeric(v)) signif(v, 3) else v)]); fwrite(grade, file.path(RES, "kleverov_5f_grade.csv"))
cat("high p16-negative samples:\n"); print(kept[hpv_status_p16 == "Negative"][order(-ct5_share)][1:4, .(barcode, anatomic_organ_subdivision, ours, ct5_share, ct5_expression)])
cat("primary tumors, our label:\n"); print(tumor[ours == "Negative" & ct5_share > 0.3, .(barcode, anatomic_organ_subdivision, hpv_status_p16, ct5_share)][order(-ct5_share)])

# plot
theme_set(theme_bw(base_size = 9, base_family = "Liberation Sans") + theme(panel.grid.minor = element_blank(), plot.title = element_text(size = 9, face = "bold"), plot.subtitle = element_text(size = 8, colour = "#555555"), legend.position = "bottom"))
box <- function(x, g, s, title, sub, ylab, normal = F) { x <- x[!is.na(get(g))]; n <- x[, .N, keyby = c(g)]; x[["g"]] <- factor(x[[g]], n[[g]], f("{n[[g]]}\n(n = {n$N})")); x[["y"]] <- x[[s]]; x[["tissue"]] <- fifelse(grepl("Normal", x$sample_type), "Normal tissue", "Tumor")
  p <- ggplot(x, aes(g, y)) + geom_boxplot(outlier.shape = NA, width = 0.6, linewidth = 0.3) + geom_point(aes(colour = tissue), position = position_jitter(0.12, 0, seed = 1), size = 0.6, alpha = 0.7) +
    scale_colour_manual(values = c("Tumor" = "black", "Normal tissue" = "#E07B00"), name = NULL, guide = if (normal) "legend" else "none") + scale_y_continuous(limits = c(0, 1)) + labs(title = title, subtitle = sub, x = NULL, y = ylab); p }
row <- function(n) { a <- stats[definition == n]; t <- \(s) f("AUC {sprintf('%.2f', a[set == s, auc])}"); s <- paste0("ct5_", n)
  box(kept, "hpv_status_p16", s, "Their label: p16 stain", t("p16, their filter"), "HPV corner (CT5) proportion", T) + box(both, "ours", s, "Our label, tumors with a p16 result", t("ours, tumors with both labels"), NULL) +
    box(tumor, "ours", s, "Our label, all tumors", t("ours, all primary tumors"), NULL) + box(kept, "tumor_grade", paste0("ct8_", n), "Tumor grade", "their filter, normal samples marked", "Cornified corner (CT8) proportion", T) + plot_layout(nrow = 1, widths = c(1, 1, 1, 1.5)) }
for (n in names(prop)) ggsave(file.path(OUT, f("kleverov_5f_{n}.png")), row(n), width = 11, height = 3.8, dpi = 200)
