# The clinical plots of Kleverov et al. (their Figure 5f) with the main fit (Expression sums, k = 12, 502 primary tumors; nothing is fitted). Run from the repository root after 39_kleverov_5f.R.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2); library(patchwork)})
f <- glue::glue; OUT <- "out/tcga-hnsc/plots/kleverov-5f"; RES <- "out/tcga-hnsc/tables"; source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); p <- fit$profile
for (g in list(ct5 = c("PAX1", "VCAM1", "SSTR2", "IL1R2"), ct8 = c("KRTDAP", "LCE3D", "LCE3E", "LCE3A"))) { g <- intersect(g, rownames(p)); cat(paste(g, apply(p[g, , drop = F], 1, which.max)), "\n"); print(round(1e6 * p[g, , drop = F], 1)) }
s <- pmax(get_share(fit), 0); s <- sweep(s, 2, colSums(s), "/")  # non-negative shares, as in Figure 5D-F
q <- as.data.table(read.csv("data/kleverov2026/paper_repo/data/HNSC/clinical/nationwidechildrens.org_clinical_patient_hnsc.txt", sep = "\t", colClasses = "character"))[match(substr(colnames(s), 1, 12), bcr_patient_barcode)]
ours <- fread("data/tcga_hnsc/patient.tsv", na.strings = "NA")[match(substr(colnames(s), 1, 12), patient), SUBTYPE]
d <- data.table(barcode = colnames(s), p16 = fifelse(q$hpv_status_p16 %in% c("Negative", "Positive"), q$hpv_status_p16, NA_character_), ours = c("HNSC_HPV-" = "Negative", "HNSC_HPV+" = "Positive")[ours], grade = fifelse(q$tumor_grade %in% c("G1", "G2", "G3", "GX"), q$tumor_grade, NA_character_), hpv = s[2, ], ker = s[3, ], late = s[9, ])
u <- fread(file.path(RES, "kleverov_5f.csv")); d[["u_hpv"]] <- u$ct5_share[match(d$barcode, u$barcode)]; d[["u_ct8"]] <- u$ct8_share[match(d$barcode, u$barcode)]
fwrite(d, file.path(RES, "main_fit_5f.csv"))
auc <- function(s, p) { i <- !is.na(p) & !is.na(s); s <- s[i]; p <- p[i]; (mean(rank(s)[p]) - (sum(p) + 1) / 2) / sum(!p) }
dunn <- function(s, g, a, b) { i <- !is.na(g) & !is.na(s); s <- s[i]; g <- g[i]; n <- length(s); r <- rank(s); t <- table(s); k <- length(unique(g)); z <- (mean(r[g == a]) - mean(r[g == b])) / sqrt((n * (n + 1) / 12 - sum(t^3 - t) / (12 * (n - 1))) * (1 / sum(g == a) + 1 / sum(g == b))); min(1, 2 * pnorm(-abs(z)) * k * (k - 1) / 2) }
for (l in c("p16", "ours")) { cat("\n", l, "main fit: AUC", round(auc(d$hpv, d[[l]] == "Positive"), 3), "p", signif(dunn(d$hpv, d[[l]], "Negative", "Positive"), 2), "\n"); print(d[!is.na(get(l)), .(.N, median = round(median(hpv), 3)), by = l]) }
b <- d[!is.na(u_hpv)]; cat("\nsame tumors in both fits:\n")
for (z in list(b[!is.na(p16)], b[!is.na(ours)], b[!is.na(p16) & !is.na(ours)])) for (l in c("p16", "ours")) if (!anyNA(z[[l]])) cat(l, "n", nrow(z), "main", round(auc(z$hpv, z[[l]] == "Positive"), 3), " Uniform k9", round(auc(z$u_hpv, z[[l]] == "Positive"), 3), "\n")
cat("\ngrade\n"); print(d[!is.na(grade), .(.N, ker = round(median(ker), 3), late = round(median(late), 3), u_ct8 = round(median(u_ct8, na.rm = T), 3)), keyby = grade])
num <- c(G1 = 1, G2 = 2, G3 = 3)[b$grade]; for (v in c("ker", "late", "u_ct8")) cat(v, "G1 vs G3 p", signif(dunn(d[[v]], d$grade, "G1", "G3"), 2), " rho with G1-G3, same tumors", round(cor(b[[v]], num, method = "spearman", use = "complete.obs"), 2), "\n")
cat("rho with Uniform CT8: ker", round(cor(b$ker, b$u_ct8, method = "s"), 2), "late", round(cor(b$late, b$u_ct8, method = "s"), 2), "; HPV corners", round(cor(b$hpv, b$u_hpv, method = "s"), 2), "\n")
theme_set(theme_bw(base_size = 9, base_family = "Liberation Sans") + theme(panel.grid.minor = element_blank(), plot.title = element_text(size = 9, face = "bold"), plot.subtitle = element_text(size = 8, colour = "#555555")))
box <- function(g, v, title, sub, ylab) { x <- d[!is.na(get(g))]; n <- x[, .N, keyby = c(g)]; x[["g"]] <- factor(x[[g]], n[[g]], f("{n[[g]]}\n(n = {n$N})")); x[["y"]] <- x[[v]]
  ggplot(x, aes(g, y)) + geom_boxplot(outlier.shape = NA, width = 0.6, linewidth = 0.3) + geom_point(position = position_jitter(0.12, 0, seed = 1), size = 0.6, alpha = 0.6) + scale_y_continuous(limits = c(0, 1)) + labs(title = title, subtitle = sub, x = NULL, y = ylab) }
a <- \(l) f("AUC {sprintf('%.2f', auc(d$hpv, d[[l]] == 'Positive'))}")
fig <- box("p16", "hpv", "Their label: p16 stain", a("p16"), "Share of HPV-associated corner") + box("ours", "hpv", "Our label", a("ours"), NULL) + box("grade", "ker", "Tumor grade", "Keratinizing corner", "Share of corner") + box("grade", "late", "Tumor grade", "Late epidermal corner", NULL) + plot_layout(nrow = 1, widths = c(1, 1, 1.5, 1.5))
ggsave(file.path(OUT, "main_fit_5f.png"), fig, width = 11, height = 3.5, dpi = 200)
