# Correlation of the 12 TCGA corners with the 12 corners of CPTAC's own fit (stored fits, nothing is fitted). Run from the repository root.
# Left: gene profiles, Pearson correlation of centred log2 profiles, as in 261226_CPTAC-HNSC_k12.Rmd. Right: shares in the CPTAC tumors, reference-based (TCGA corners) against reference-free.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2); library(patchwork); library(GeneralDualSimplex)})
f <- glue::glue; RES <- "out/tcga-hnsc/tables"; OUT <- "out/tcga-hnsc/former-figure5"; source("analysis/tcga-hnsc/shared/hnsc_functions.R")
NAMES <- c("Basal edge", "HPV-associated", "Keratinizing", "Technical", "Immune (IFN-γ)", "S100A7", "Fibroblast", "NRF2", "Late epidermal", "Gland/airway", "Mucosal", "Muscle"); ORDER <- c(5, 7, 12, 10, 1, 3, 9, 11, 2, 8, 6, 4)
TF <- best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS)); CF <- best_fit(lapply(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{1:8}.rds"), readRDS)); stopifnot(all(is_kept(CF)))
g <- intersect(rownames(TF$profile), rownames(CF$profile)); cat("shared genes", length(g), "of", nrow(TF$profile), "and", nrow(CF$profile), "\n")
R <- cor(t(centred_log(TF$profile[g, ])), t(centred_log(CF$profile[g, ]))); dimnames(R) <- list(1:12, 1:12)
ref <- fread(file.path(RES, "cptac_k12_matches.csv")); print(ref)
# reference-based shares, written by 42_cptac_validation.R
S <- as.matrix(read.csv(file.path(RES, "cptac_reference_shares.csv"), row.names = 1, check.names = F)); own <- get_share(CF) %>% pmax(0) %>% { sweep(., 2, colSums(.), "/") }
stopifnot(setequal(colnames(S), colnames(own))); Q <- cor(t(S), t(own[, colnames(S)]), method = "spearman"); dimnames(Q) <- list(1:12, 1:12)
m <- match_corners(centred_log(TF$profile[g, ]), centred_log(CF$profile[g, ]), method = "pearson")
# reciprocal best: the highest value of both its row and its column
rb <- \(M) sapply(1:12, \(i) { j <- which.max(M[i, ]); if (which.max(M[, j]) == i) j else NA })
tab <- data.table(tcga = 1:12, name = NAMES, one_to_one = m$match, r_profile = m$r, best_profile = max.col(R), r_best = apply(R, 1, max), reciprocal_profile = rb(R), best_share = max.col(Q), rho_best = apply(Q, 1, max), reciprocal_share = rb(Q), rho_at_match = Q[cbind(1:12, m$match)])
print(tab[ORDER, lapply(.SD, \(v) if (is.double(v)) round(v, 2) else v)]); fwrite(tab, file.path(RES, "corner_correlation.csv"))
long <- \(M, what) as.data.table(as.table(M)) %>% setnames(c("tcga", "cptac", "r")) %>% .[, what := what]; fwrite(rbind(long(R, "profile"), long(Q, "share")), file.path(RES, "corner_correlation_long.csv"))
col <- m$match[ORDER]; INK <- "#202b3a"
tile <- function(M, title, sub, lab) { d <- long(M, ""); d[, `:=`(y = factor(NAMES[as.integer(tcga)], rev(NAMES[ORDER])), x = factor(paste0("C", cptac), paste0("C", col)))]; pick <- d[mapply(\(a, b) m$match[as.integer(a)] == as.integer(b), tcga, cptac)]
  ggplot(d, aes(x, y, fill = r)) + geom_tile(colour = "white", linewidth = 0.3) + geom_text(aes(label = sub("-", "−", sub("^-0.00$", "0.00", sprintf("%.2f", r))), colour = abs(r) > 0.6), size = 5.5 / .pt, family = "Liberation Sans") + geom_tile(data = pick, fill = NA, colour = "black", linewidth = 0.35) +
    scale_colour_manual(values = c(INK, "white"), guide = "none") + scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-1, 1), breaks = c(-0.5, 0, 0.5), labels = c("−0.5", "0", "0.5"), name = lab) + labs(title = title, subtitle = sub, x = "Corner of CPTAC's own fit", y = "TCGA corner") + coord_equal() }
p <- tile(R, "Gene profiles", f("{format(length(g), big.mark = ',')} shared genes; box: one-to-one match"), "Pearson r") + (tile(Q, "Shares in the 109 CPTAC tumors", "TCGA-reference against reference-free; same boxes", "Spearman ρ") + labs(y = NULL)) &
  theme_minimal(base_size = 7, base_family = "Liberation Sans") + theme(panel.grid = element_blank(), text = element_text(colour = INK), axis.text = element_text(colour = INK, size = 6), plot.title = element_text(size = 7.5, face = "bold"), legend.position = "bottom", legend.key.height = unit(1.8, "mm"))
for (d in c("png", "pdf")) ggsave(file.path(OUT, f("corner_correlation_tcga_cptac.{d}")), p, width = 180, height = 100, units = "mm", dpi = 400, bg = "white", device = if (d == "pdf") cairo_pdf else NULL)
