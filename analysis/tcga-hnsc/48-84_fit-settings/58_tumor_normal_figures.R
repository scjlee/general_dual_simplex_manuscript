# The figures of 48_condition_figures.R for fits of primary tumors and normal samples together (502 + 44): Expression sums, 99.9% distance filter, k = 9 to 12 and 14.
# Stored fits of 57_fit_tumor_normal.R; nothing is fitted. Metadata and RNA quality: primary tumors only.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/58_tumor_normal_figures.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
fit_dir <- \(k) "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits"
OUT_DIR <- "out/tcga-hnsc/plots/tumor-normal_q99.9_empirical"
CACHE <- "out/tcga-hnsc/plots/tumor-normal_q99.9_empirical_cache.rds"  # projections, distances and UMAPs; delete to recompute
TD <- path.expand("data/tcga_hnsc")
KS <- c(9:12, 14)
Q <- 0.999
K_MAX <- 30
MIN_LOG2 <- 1      # marker rule of Figure 5: at least 2-fold over the next highest corner,
MAX_MARKERS <- 100  # at most 100 per corner

INK <- "#202b3a"
GREY <- "#666666"
# Former names, matched to the tumor-only k = 12 fit (99.9% filter); corner_names.R turns them into the names shown
LABELS <- c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle")
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#4D4D4D", "#1F77B4", "#D9B300", "#2CA02C", "#8E5BBF", "#E377C2", "#00806A", "#17BECF", "#8B0000")
MIXED <- "NRF2 + HPV"
BOTH <- "C3 + C9"  # one corner for C3 and C9
NEW <- paste0("C", 13:15)  # corners without a match in the tumor-only k = 12 fit
CCOL <- setNames(c(COLORS, "#8E5BBF", "#F28E1C", "#5C6BC0", "#9BBF3B", "#C49A6C"), c(LABELS, MIXED, BOTH, NEW))
ORDER <- c("Immune", "Fibroblast", "Muscle", "HPV-associated", MIXED, "NRF2", "Technical", "C1", "C3", BOTH, "C9", "C6", "C10", "C11", NEW)

source("analysis/tcga-hnsc/shared/hnsc_functions.R")
dir.create(OUT_DIR, showWarnings = F, recursive = T)
theme_set(theme_classic(base_size = 11, base_family = "Liberation Sans") + theme(
  text = element_text(colour = INK),
  axis.text = element_text(colour = INK),
  strip.background = element_blank(),
  strip.text = element_text(size = 11, face = "bold", hjust = 0),
  plot.title = element_text(size = 12, face = "bold"),
  plot.subtitle = element_text(size = 10, colour = GREY),
  plot.title.position = "plot"
))
minus <- \(x) sub("-", "\u2212", x)
save_plot <- function(p, name, width, height) {
  ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 300, bg = "white")
  ggsave(file.path(OUT_DIR, f("{name}.pdf")), p, width = width, height = height, device = cairo_pdf, bg = "white")
}
nonneg <- function(s) {
  s <- pmax(s, 0)
  sweep(s, 2, colSums(s), "/")
}
facet_k <- \(k) factor(f("k = {k}"), levels = f("k = {KS}"))


# ---- Stored fits ----
fits <- lapply(setNames(KS, KS), \(k) lapply(f("{fit_dir(k)}/{k}_0_1_{1:8}.rds"), readRDS))
# Empty corners (mass below 1e-3) of the best start are left out
drop_empty <- function(fit) {
  keep <- which(is_kept(fit))
  fit[["X"]] <- fit$X[keep, ]
  fit[["Omega"]] <- fit$Omega[, keep]
  fit[["mass"]] <- fit$mass[keep]
  fit[["H_tilde"]] <- fit$H_tilde[keep, ]
  fit[["profile"]] <- fit$profile[, keep]
  colnames(fit$profile) <- seq_along(keep)
  fit
}
best <- lapply(fits, \(x) drop_empty(best_fit(x)))
n_corners <- \(k) length(best[[as.character(k)]]$mass)
print(sapply(KS, n_corners))
samples <- colnames(best[["12"]]$H_tilde)
is_tumor <- substr(samples, 14, 15) == "01"
tumors <- samples[is_tumor]
stopifnot(sum(is_tumor) == 502, all(substr(samples[!is_tumor], 14, 15) == "11"), all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))))
raw_share <- lapply(best, get_share)
share_all <- lapply(raw_share, nonneg)
share <- lapply(share_all, \(s) s[, is_tumor])  # tumors only
stopifnot(all(sapply(best, \(x) all(is_kept(x)))))

# Names set by hand from the shares of the 502 tumors (correlation with the tumor-only k = 12 fit of Figure 5), HPV and NRF2 mutation AUC, RIN and top genes.
# Both programs in one corner (NRF2 + HPV): NRF2 AUC 0.67 to 0.70 and HPV AUC 0.67 to 0.80 at k = 9 to 12; at k = 14 NRF2 has its own corner (AUC 0.77).
# C13: salivary gland genes (SLC5A5, CFTR, CCL28); C14: ODAM, FDCSP, ALX1; C15: between Technical (0.67) and C1 (0.48), RIN -0.16 only.
NAMES <- list(
  "9" = c(MIXED, "C15", BOTH, "Fibroblast", "C11", "Immune", "C14", "C10", "Muscle"),
  "10" = c(MIXED, "C1", BOTH, "Fibroblast", "Technical", "C11", "C13", "C14", "C10", "Muscle"),
  "11" = c(MIXED, "C1", "Technical", BOTH, "Fibroblast", "C11", "C6", "C14", "Muscle", "C13", "C10"),
  "12" = c(MIXED, "C1", BOTH, "Technical", "Immune", "Fibroblast", "C11", "C6", "Muscle", "C14", "C13", "C10"),
  "14" = c("HPV-associated", "C1", "Technical", "Immune", "C3", "C9", "NRF2", "Fibroblast", "C11", "C6", "Muscle", "C14", "C13", "C10")
)
stopifnot(identical(unname(lengths(NAMES)), unname(sapply(KS, n_corners))))
reference <- nonneg(get_share(best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS))))[, tumors]
match_dt <- lapply(KS, function(k) {
  s <- share[[as.character(k)]]
  a <- share_all[[as.character(k)]]
  label <- NAMES[[as.character(k)]]
  r <- cor(t(s), t(reference), method = "spearman")
  r14 <- cor(t(s), t(share[["14"]]), method = "spearman")
  own <- \(m, names) sapply(seq_along(label), \(j) if (label[[j]] %in% names) m[j, match(label[[j]], names)] else NA_real_)
  data.table(k, corner = seq_along(label), label, r_same_label_tumor_only_k12 = own(r, LABELS), closest_tumor_only_k12 = LABELS[max.col(r)], r_closest = apply(r, 1, max),
    r_same_label_k14 = own(r14, NAMES[["14"]]), mean_share_tumor = rowMeans(a[, is_tumor]), mean_share_normal = rowMeans(a[, !is_tumor]))
}) %>%
  rbindlist()
setnames(match_dt, "closest_tumor_only_k12", "closest_tumor_only_k12_former_label")
source("analysis/tcga-hnsc/shared/corner_names.R")
match_dt[["former_label"]] <- copy(match_dt$label)  # copy: := below changes the column in place
match_dt[, label := renumber_corners(label), by = k]
CCOL <- CORNER_COLORS
ORDER <- names(CORNER_COLORS)
print(match_dt)
fwrite(match_dt, file.path(OUT_DIR, "00_corner_names.csv"))
stopifnot(match_dt[, .(ok = !anyDuplicated(label)), by = k]$ok)
label_of <- \(k_now) match_dt[k == k_now, label]


# ---- Projections, distances, UMAPs (cached) ----
regex_genes <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)

get_distances <- function(x, k) {
  p <- project_expression(x, type = "expression", k = k)$projection
  Z <- as.matrix(ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)$scale(x)) %>%
    `/`(sqrt(p$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(p$c), FUN = `/`)
  one <- function(name, squared, mass, vectors) {
    zero <- colSums((p$sigma[2:k] * vectors[2:k, ])^2)
    data.table(name, zero = sqrt(zero), plane = sqrt(pmax(squared / mass - 1 - zero, 0)))
  }
  list("genes" = one(rownames(x), rowSums(Z^2), p$r, p$Phi), "tumors" = one(colnames(x), colSums(Z^2), p$c, p$Psi))
}
flag <- \(d) d$zero > quantile(d$zero, Q) | d$plane > quantile(d$plane, Q)

# As in Figure 5A: UMAP of the points together with the fitted corners
run_umap <- function(points, corners) {
  set.seed(4)
  xy <- uwot::umap(rbind(points, corners), nn_method = "annoy", n_neighbors = 10, n_threads = 1)
  data.table(x = xy[, 1], y = xy[, 2])
}

cache <- if (file.exists(CACHE)) readRDS(CACHE) else list()
todo <- setdiff(KS, as.integer(names(cache$space)))
if (length(todo) > 0) {
  expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
    as.matrix() %>%
    `[`(!duplicated(rownames(.)), )
  spectrum <- function(genes, sums, columns = samples) {
    x <- project_expression(expr[genes, columns], tolower(sums), K_MAX)
    data.table(i = 2:K_MAX, sums, n_genes = nrow(expr[genes, ]), normalized = x$projection$sigma[2:K_MAX] / x$inertia, sigma = x$projection$sigma[2:K_MAX])
  }
  if (is.null(cache$spectrum)) {
    old_genes <- rownames(readRDS("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_1.rds")$profile)
    cache[["spectrum"]] <- rbind(
      data.table(set = "Tumors + normals", spectrum(rownames(best[["12"]]$profile), "Expression")),
      data.table(set = "Tumors only", spectrum(old_genes, "Expression", tumors))
    )
  }
  for (k in todo) {
    id <- as.character(k)
    fit <- best[[id]]
    x <- expr[rownames(fit$profile), samples]
    p <- project_expression(x, "expression", k)$projection
    agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))  # sign of each dimension
    stopifnot(min(abs(agree)) > 0.9)
    signs <- c(1, sign(agree))
    sp <- list(
      "genes" = t(p$sigma[1:k] * p$Phi[1:k, ]),
      "tumors" = t(p$sigma[1:k] * p$Psi[1:k, ]),
      "gene_corners" = sweep(fit$X, 2, signs, "*"),
      "tumor_corners" = sweep(t(fit$Omega), 2, signs, "*")
    )
    sp[["gene_umap"]] <- run_umap(sp$genes[, -1], sp$gene_corners[, -1])
    sp[["tumor_umap"]] <- run_umap(sp$tumors[, -1], sp$tumor_corners[, -1])
    cache$other_k[[id]] <- spectrum(rownames(fit$profile), "Expression")$normalized
    cache$gene_distance[[id]] <- get_distances(expr[regex_genes, samples], k)$genes
    cache$tumor_distance[[id]] <- get_distances(x, k)$tumors
    cache$space[[id]] <- sp
  }
  saveRDS(cache, CACHE)
  rm(expr)
}
print(round(sapply(cache$other_k, `[`, c(1, 8:12, 19)), 4))
cat("largest difference between the spectra of the Expression gene sets:", max(abs(sapply(cache$other_k, `-`, cache$other_k[["12"]]))), "\n")


# ---- 1. Normalized spectrum ----
sp <- cache$spectrum
size_dt <- unique(sp[, .(set, n_genes)])
print(size_dt)
print(dcast(sp[i %in% c(2, 9:15, 20)], i ~ set, value.var = "normalized"))
p1 <- ggplot(sp, aes(i, normalized, colour = set, shape = set)) +
  annotate("rect", xmin = 9, xmax = 12, ymin = 0, ymax = Inf, fill = "#ECEFF2") +
  geom_vline(xintercept = 14, linetype = 2, linewidth = 0.4, colour = "#8A929C") +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  scale_colour_manual(values = c("Tumors + normals" = "#257de0", "Tumors only" = "#f47230"), name = NULL) +
  scale_shape_discrete(name = NULL) +
  scale_x_continuous(breaks = c(2, 5, 9, 12, 14, 20, 25, 30)) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.04))) +
  labs(x = "Component i", y = "Normalized singular value", title = "Normalized spectrum, Expression sums, 99.9% filter",
    subtitle = "502 tumors with and without the 44 normal samples. Singular value divided by total\nvariance (squared norm of Z, minus 1); trivial first component left out.\nFitted k: 9 to 12 (shaded) and 14 (dashed). Filter computed at k = 12.") +
  theme(legend.position = "top", legend.justification = "left")
save_plot(p1, "01_normalized_spectrum", 7.5, 5.4)


# ---- 2. Distance filter ----
gene_dt <- lapply(KS, function(k) {
  d <- cache$gene_distance[[as.character(k)]]
  d[["out"]] <- flag(d)
  stopifnot(setequal(d[out == F, name], rownames(best[[as.character(k)]]$profile)))  # same genes as in the stored fit
  data.table(k = facet_k(k), d, x0 = quantile(d$plane, Q), y0 = quantile(d$zero, Q))
}) %>%
  rbindlist()
tumor_dt <- lapply(KS, function(k) {
  d <- cache$tumor_distance[[as.character(k)]]
  d[["out"]] <- flag(d)
  data.table(k = facet_k(k), d, x0 = quantile(d$plane, Q), y0 = quantile(d$zero, Q))
}) %>%
  rbindlist()
print(gene_dt[out == T, .(n = .N, genes = paste(sort(name), collapse = " ")), by = k])
print(tumor_dt[out == T, .(k, name, zero, plane)])
plot_distance <- function(d, name_of, colour, title, subtitle, size, n_label) {
  lines <- unique(d[, .(k, x0, y0)])
  named <- d[out == T][, .SD[order(-pmax(zero / y0, plane / x0))][seq_len(min(.N, n_label))], by = k]
  named[["text"]] <- name_of(named$name)
  ggplot(d[out == F], aes(plane, zero)) +
    ggrastr::geom_point_rast(size = size, colour = "#B4BAC2", raster.dpi = 300) +
    geom_vline(data = lines, aes(xintercept = x0), linetype = 2, linewidth = 0.3, colour = GREY) +
    geom_hline(data = lines, aes(yintercept = y0), linetype = 2, linewidth = 0.3, colour = GREY) +
    geom_point(data = d[out == T], size = 1.8, colour = colour) +
    ggrepel::geom_text_repel(data = named, aes(label = text), size = 2.8, colour = INK, seed = 1, max.overlaps = Inf, segment.size = 0.2, min.segment.length = 0.1, force = 3, box.padding = 0.35, max.iter = 50000, max.time = 5) +
    facet_wrap(vars(k), ncol = 3) +
    scale_x_log10(expand = expansion(mult = c(0.05, 0.12))) +
    scale_y_log10(expand = expansion(mult = c(0.05, 0.1))) +
    labs(x = "Distance to plane", y = "Distance to zero", title = title, subtitle = subtitle)
}
n_out <- gene_dt[out == T, .N, by = k]
p2 <- plot_distance(gene_dt, identity, "#d9480f", f("Genes: {min(n_out$N)} to {max(n_out$N)} of {format(length(regex_genes), big.mark = ',')} removed, depending on k"),
  "Orange: above the 99.9% quantile (dashed) of either distance, removed before the fit. The 8 most extreme are named.", 0.4, 8) /
  plot_distance(tumor_dt, \(x) paste0(substr(x, 6, 12), ifelse(substr(x, 14, 15) == "11", " normal", "")), "#6a4ce2", "Samples: none removed, all 502 tumors and 44 normal samples were fitted",
    "Purple: samples that the same 99.9% rule would flag. Distances after the gene filter.", 0.9, 5)
save_plot(p2, "02_distance_filter", 13, 16)


# ---- 3. Shares against sample metadata ----
s15 <- substr(tumors, 1, 15)
s16 <- substr(tumors, 1, 16)
meta <- fread(file.path(REPORT_DIR, "sample_meta.csv"), na.strings = c("", "NA"))[match(tumors, barcode)]
qc <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(tumors, sample)]
# The 15 readouts are defined as in 45_all_readouts.R
pt <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(tumors, 1, 12), patient)]
gdc <- fread(cmd = f("zcat {TD}/TCGA-HNSC.clinical.tsv.gz"))
icd <- gdc[["icd_10_code.diagnoses"]][match(s16, gdc$sample)]
tcr <- fread(file.path(TD, "mitcr.tsv"))
cp <- read_matrix(file.path(TD, "gistic_hnsc.tsv"))
maf <- fread(file.path(TD, "maf_hnsc.tsv"), header = F, col.names = c("gene", "class", "sample", "filter"))
ALT <- c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")
mutated <- \(g) ifelse(s15 %in% maf$sample, s15 %in% maf[filter == "PASS" & class %in% ALT & gene %in% g, sample], NA)
amplified <- \(g) cp[g, match(s15, substr(colnames(cp), 1, 15))] == 2
pur <- fread(file.path(TD, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
leu <- fread(file.path(TD, "leuk.tsv"), header = F)[, .(v = mean(V3)), by = .(s = substr(V2, 1, 16))]
sub_dt <- fread(file.path(TD, "TCGASubtype.tsv"))
stage <- \(x, levels) match(sub("[ABC]$", "", toupper(x)), levels)
print(lapply(meta[, .(AJCC_PATHOLOGIC_TUMOR_STAGE, PATH_T_STAGE, PATH_N_STAGE, SEX)], table, useNA = "always"))
GROUPS <- list(
  "Immune / purity" = list("TCR reads" = tcr[match(s16, SampleBarcode), totTCR_reads], "Leukocytes" = leu[match(s16, s), v], "Purity" = pur[match(s15, array), purity]),
  "HPV / genome" = list("HPV+" = pt$SUBTYPE == "HNSC_HPV+", "Hypomethylated" = sub_dt[match(substr(tumors, 1, 12), pan.samplesID), Subtype_DNAmeth] == "hypo-methylated",
    "NRF2 path. mut." = mutated(c("NFE2L2", "KEAP1", "CUL3")), "TP53 mut." = mutated("TP53"), "NSD1 mut." = mutated("NSD1"), "CASP8 mut." = mutated("CASP8"),
    "SOX2 amp." = amplified("SOX2"), "CCND1 amp." = amplified("CCND1"), "EGFR amp." = amplified("EGFR")),
  "Clinical" = list("Grade" = c(G1 = 1, G2 = 2, G3 = 3, G4 = 4)[pt$GRADE], "Stage" = stage(meta$AJCC_PATHOLOGIC_TUMOR_STAGE, paste("STAGE", c("I", "II", "III", "IV"))),
    "T stage" = stage(meta$PATH_T_STAGE, paste0("T", 0:4)), "N stage" = stage(meta$PATH_N_STAGE, paste0("N", 0:3)),
    "Oral cavity" = grepl("^C00|^C0[2-6]", icd), "Larynx" = grepl("^C32", icd), "Age" = meta$AGE, "Male" = meta$SEX == "Male"),
  "RNA quality" = list("RIN" = qc$RIN, "Read depth" = qc$reads)
)
readouts <- lapply(unlist(unname(GROUPS), recursive = F), as.numeric)
cor_dt <- lapply(KS, function(k) {
  s <- share[[as.character(k)]]
  d <- CJ(corner = seq_len(n_corners(k)), readout = names(readouts), sorted = F)
  tests <- Map(\(j, r) suppressWarnings(cor.test(s[j, ], readouts[[r]], method = "spearman", exact = F)), d$corner, d$readout)
  d[["rho"]] <- sapply(tests, `[[`, "estimate")
  d[["p"]] <- sapply(tests, `[[`, "p.value")
  d[["fdr"]] <- p.adjust(d$p, "BH")
  d[["n"]] <- sapply(readouts, \(r) sum(!is.na(r)))[d$readout]
  data.table(k, d, label = label_of(k)[d$corner])
}) %>%
  rbindlist()
fwrite(cor_dt[, .(k, corner_in_fit = corner, label, readout, n, rho, p, fdr)], file.path(OUT_DIR, "03_correlation_metadata.csv"))
cor_dt[["group"]] <- factor(rep(names(GROUPS), lengths(GROUPS))[match(cor_dt$readout, names(readouts))], names(GROUPS))
cor_dt[["readout"]] <- factor(cor_dt$readout, names(readouts))
cor_dt[["label"]] <- factor(cor_dt$label, rev(ORDER))
plot_cor <- function(k_now) {
  d <- cor_dt[k == k_now]
  ggplot(d, aes(readout, label, fill = rho)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(data = d[abs(rho) >= 0.3 & fdr < 0.05], aes(label = minus(sprintf("%.2f", rho)), colour = abs(rho) > 0.45), size = 2.7) +
    facet_grid(cols = vars(group), scales = "free_x", space = "free_x") +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.7, 0.7), oob = scales::squish, breaks = c(-0.6, -0.3, 0, 0.3, 0.6), labels = minus, name = "Spearman \u03c1") +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), axis.line = element_blank(), axis.ticks = element_blank(), strip.text = element_text(size = 9, face = "plain"), strip.clip = "off")
}
p3 <- wrap_plots(lapply(KS, plot_cor), ncol = 2, guides = "collect") +
  plot_annotation(title = "Corner shares against sample metadata, 502 primary tumors (fits include 44 normal samples)",
    subtitle = paste0("Shares: negative values set to 0, rescaled to sum to 1 per tumor. Numbers: |\u03c1| \u2265 0.3 and FDR < 0.05 (Benjamini-Hochberg, per k). Number of tumors with data: 278 to 502, see 03_correlation_metadata.csv.\n", CORNER_NOTE))
save_plot(p3, "03_correlation_metadata", 18, 17)


# ---- 4. Loss of the eight starts ----
start_dt <- lapply(KS, function(k) {
  all <- fits[[as.character(k)]]
  loss <- sapply(all, `[[`, "loss")
  data.table(
    k, start = 1:8, loss, ratio = loss / min(loss),
    empty = sapply(all, \(x) sum(!is_kept(x))),
    lowest_r = sapply(all, \(x) min(fcoalesce(match_corners(raw_share[[as.character(k)]], get_share(x)[is_kept(x), ])$r, 0))),
    late_change = sapply(all, \(x) with(x$history, 1 - value[iteration == 20000] / value[iteration == 18000]))
  )
}) %>%
  rbindlist()
STATUS <- c("Same corners as best start", "Different corners", "One or more empty corners", "Still falling at the limit")
start_dt[["status"]] <- start_dt[, fcase(
  late_change > 0.001, STATUS[[4]],
  lowest_r > 0.95, STATUS[[1]],
  empty > 0, STATUS[[3]],
  default = STATUS[[2]]
)]
print(start_dt)
history_dt <- lapply(KS, \(k) lapply(1:8, \(i) data.table(k, start = i, fits[[as.character(k)]][[i]]$history[, .(iteration, loss = value)])) %>% rbindlist()) %>%
  rbindlist() %>%
  merge(start_dt[, .(k, start, status)], by = c("k", "start"))
for (d in c("start_dt", "history_dt")) {
  x <- get(d)
  x[["panel"]] <- facet_k(x$k)
  x[["status"]] <- factor(x$status, STATUS)
  assign(d, x)
}
status_scale <- scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230", "#6a4ce2"), STATUS), drop = F, name = NULL)
p4a <- ggplot(history_dt, aes(iteration / 1000, loss, colour = status, group = start)) +
  geom_line(linewidth = 0.6, alpha = 0.8, show.legend = F) +
  facet_wrap(vars(panel), ncol = 3) +
  scale_y_log10() +
  status_scale +
  labs(x = "Iteration (thousands)", y = "Total loss", title = "Loss of 8 random starts", subtitle = "Second stage of the fit (20,000 iterations). The first stage (650 iterations, stronger penalty) was not stored.")
n_same <- start_dt[, .(text = paste(sum(lowest_r > 0.95), "of 8 agree")), by = panel]
p4b <- ggplot(start_dt, aes(factor(start), ratio, colour = status)) +
  geom_hline(yintercept = 1, linewidth = 0.3, colour = GREY) +
  geom_point(size = 3, show.legend = T) +
  geom_text(data = n_same, aes(x = 0.6, y = max(start_dt$ratio) * 1.5, label = text), hjust = 0, size = 3.5, colour = INK, inherit.aes = F) +
  facet_wrap(vars(panel), ncol = 3) +
  scale_y_log10() +
  status_scale +
  labs(x = "Random start", y = "Final loss / best loss", title = "Final loss relative to the best start", subtitle = "Agree: every corner matched to the best start with Spearman \u03c1 > 0.95 of the shares.") +
  theme(legend.position = "bottom")
save_plot(p4a / p4b, "04_loss_8_starts", 13, 13)


# ---- 5. Simplices and UMAPs ----
status <- fread(file.path(TD, "patient.tsv"), na.strings = "NA")[match(substr(samples, 1, 12), patient), SUBTYPE]
hpv <- ifelse(is_tumor, fcoalesce(sub("HNSC_", "", status), "unknown"), "normal tissue")
print(table(hpv))
HCOL <- c("HPV+" = "#D62728", "normal tissue" = "#257de0", "HPV-" = "#9A9FA5", "unknown" = "#DFE2E5")
folds <- lapply(best, \(x) get_fold_change(x$profile))
# Names: genes; values: label of the corner
get_markers <- function(k) {
  fc <- folds[[as.character(k)]]
  top <- lapply(seq_len(n_corners(k)), function(j) {
    x <- sort(fc[, j], decreasing = T)
    head(names(x)[x >= MIN_LOG2], MAX_MARKERS)
  })
  setNames(rep(label_of(k), lengths(top)), unlist(top))
}
for (k in KS) print(c(k = k, table(factor(get_markers(k), ORDER))))
corner_layer <- function(d, colours = scale_colour_manual(values = CCOL, na.value = "#D3D3D3", guide = "none")) {
  list(
    geom_point(data = d, aes(fill = label), shape = 23, size = 2.4, stroke = 0.4, colour = "black"),
    ggrepel::geom_label_repel(data = d, aes(label = label), size = 2.7, colour = INK, fill = scales::alpha("white", 0.8), label.size = 0, label.padding = 0.1, seed = if (nrow(d) == 11) 7 else 1, max.overlaps = Inf, segment.size = 0.25, min.segment.length = 0.1, force = 4, box.padding = 0.4, max.iter = 50000, max.time = 5),
    scale_fill_manual(values = CCOL, guide = "none"),
    colours
  )
}
# Tumors are mixtures, so they are colored by HPV status and not by their largest share
hpv_scale <- scale_colour_manual(values = HCOL, labels = minus, name = NULL, guide = guide_legend(override.aes = list(size = 2.5)))
hpv_order <- order(-match(hpv, names(HCOL)))  # HPV+ drawn last
plot_simplex <- function(k) {
  s <- cache$space[[as.character(k)]]
  marker <- get_markers(k)
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  one <- function(points, corners, colour, size, dims, ...) {
    d <- data.table(x = points[, dims[[1]]], y = points[, dims[[2]]], colour)
    cd <- data.table(x = corners[, dims[[1]]], y = corners[, dims[[2]]], label = label_of(k))
    ggplot(d, aes(x, y)) +
      ggrastr::geom_point_rast(aes(colour = colour), size = size, raster.dpi = 300) +
      corner_layer(cd, ...) +
      scale_x_continuous(expand = expansion(mult = 0.16)) +
      scale_y_continuous(expand = expansion(mult = c(0.22, 0.1))) +
      labs(x = f("Dimension {dims[[1]]}"), y = f("Dimension {dims[[2]]}"))
  }
  gene_colour <- marker[rownames(best[[as.character(k)]]$profile)]
  gene_order <- order(!is.na(gene_colour))
  genes <- lapply(pairs, \(d) one(s$genes[gene_order, ], s$gene_corners, gene_colour[gene_order], 0.4, d))
  samples <- lapply(pairs, \(d) one(s$tumors[hpv_order, ], s$tumor_corners, factor(hpv, names(HCOL))[hpv_order], 0.9, d, colours = hpv_scale))
  rows <- ceiling(length(pairs) / 3)
  row <- \(x, title) wrap_elements(full = wrap_plots(x, ncol = 3, nrow = rows, guides = "collect") + plot_annotation(title = title) & theme(legend.position = "top", legend.justification = "left"))
  p <- row(genes, f("k = {k}, genes: markers in color (at least 2-fold over the next highest corner, at most {MAX_MARKERS} per corner)")) / row(samples, f("k = {k}, samples: colored by HPV status (diamonds: corners)"))
  save_plot(p, sprintf("05_simplex_k%02d", k), 14, 0.8 + 8.4 * rows)
}
plot_umap <- function(k) {
  s <- cache$space[[as.character(k)]]
  genes <- rownames(best[[as.character(k)]]$profile)
  ng <- length(genes)
  nt <- length(samples)
  corners <- \(u, n) data.table(u[n + seq_len(n_corners(k))], label = label_of(k))
  bare <- list(labs(x = NULL, y = NULL), theme(axis.text = element_blank(), axis.ticks = element_blank(), axis.line = element_blank(), legend.position = "bottom"))
  g <- data.table(s$gene_umap[seq_len(ng)], colour = get_markers(k)[genes])[order(!is.na(colour))]
  t1 <- data.table(s$tumor_umap[seq_len(nt)], hpv = factor(hpv, names(HCOL)))[hpv_order]
  a <- ggplot(g, aes(x, y)) + ggrastr::geom_point_rast(aes(colour = colour), size = 0.35, raster.dpi = 300) + corner_layer(corners(s$gene_umap, ng)) + bare +
    labs(title = f("k = {k}: {format(ng, big.mark = ',')} genes"), subtitle = f("Color: markers, at least 2-fold, at most {MAX_MARKERS} per corner"))
  b <- ggplot(t1, aes(x, y)) + geom_point(aes(colour = hpv), size = 1.3) + corner_layer(corners(s$tumor_umap, nt), hpv_scale) + bare +
    labs(title = f("{nt} samples"), subtitle = "Color: HPV status. Diamonds: corners")
  save_plot(a + b, sprintf("05_umap_k%02d", k), 11.5, 6.2)
}
for (k in KS) {
  plot_simplex(k)
  plot_umap(k)
}


# ---- 6. Technical corner against RNA quality ----
rin_dt <- lapply(KS[sapply(KS, \(k) "Technical" %in% label_of(k))], \(k) data.table(k = facet_k(k), share = share[[as.character(k)]][which(label_of(k) == "Technical"), ], RIN = qc$RIN, plate = qc$plate)) %>%
  rbindlist() %>%
  `[`(!is.na(RIN))
rin_text <- rin_dt[, {
  t <- suppressWarnings(cor.test(share, RIN, method = "spearman", exact = F))
  .(n = .N, rho = t$estimate, p = t$p.value, rho_without_A31N = cor(share[plate != "A31N"], RIN[plate != "A31N"], method = "spearman"))
}, by = k]
print(rin_text)
rin_text[["text"]] <- rin_text[, paste0("\u03c1 = ", minus(sprintf("%.2f", rho)), ", n = ", n)]
p6 <- ggplot(rin_dt, aes(RIN, share)) +
  geom_point(size = 1.4, alpha = 0.45, stroke = 0, colour = "#257de0", position = position_jitter(width = 0.03, height = 0, seed = 1)) +
  geom_smooth(method = "loess", formula = y ~ x, se = F, linewidth = 0.8, colour = INK) +
  geom_text(data = rin_text, aes(x = Inf, y = Inf, label = text), hjust = 1.05, vjust = 1.4, size = 3.8, colour = INK) +
  facet_wrap(vars(k), ncol = 2) +
  scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
  labs(x = "RNA integrity number (RIN)", y = "Share of the technical corner", title = "Technical corner and RNA quality",
    subtitle = "One point per primary tumor. Line: loess. \u03c1: Spearman. No technical corner at k = 9.")
save_plot(p6, "06_technical_vs_RIN", 8, 7.4)


# ---- 7. Angle to the corner against distance to zero ----
MAX_FOLD <- 32  # larger values get the darkest color
unit_rows <- \(x) x / sqrt(rowSums(x^2))
get_angles <- function(k) {
  s <- cache$space[[as.character(k)]]
  fc <- folds[[as.character(k)]]
  points <- s$genes[, 2:k]  # dimension 1 is constant
  cosine <- tcrossprod(unit_rows(points), unit_rows(s$gene_corners[, 2:k]))
  marker <- get_markers(k)
  d <- data.table(
    k, gene = rep(rownames(fc), ncol(fc)), corner = rep(seq_len(ncol(fc)), each = nrow(fc)), label = rep(label_of(k), each = nrow(fc)),
    angle = acos(pmin(pmax(as.vector(cosine), -1), 1)) * 180 / pi, zero_distance = rep(sqrt(rowSums(points^2)), ncol(fc)), fold_change = 2^as.vector(fc)
  )
  d[["marker"]] <- fcoalesce(unname(marker[d$gene]) == d$label, F)
  d[["label"]] <- factor(d$label, ORDER)
  d
}
angle_dt <- lapply(KS, get_angles) %>%
  rbindlist()
angle_summary <- angle_dt[fold_change >= 2, .(
  at_least_2fold = .N, at_least_2fold_within_45 = sum(angle <= 45), markers = sum(marker), markers_within_30 = sum(marker & angle <= 30),
  markers_within_45 = sum(marker & angle <= 45), median_marker_angle = median(angle[marker]), max_fold_change = max(fold_change)
), by = .(k, corner, label)][order(k, label)]
stopifnot(nrow(angle_summary) == sum(sapply(KS, n_corners)))
fwrite(angle_summary, file.path(OUT_DIR, "07_angle_distance.csv"))
print(angle_summary)
plot_angle <- function(k_now, by_fold) {
  d <- angle_dt[k == k_now]
  n <- angle_summary[k == k_now]
  title <- if (by_fold) n[, paste0(label, " (", at_least_2fold, " genes, ", at_least_2fold_within_45, " \u2264 45\u00b0)")] else n[, paste0(label, " (", markers, " markers, ", markers_within_45, " \u2264 45\u00b0)")]
  layer <- if (by_fold) {
    list(
      ggrastr::geom_point_rast(data = d[fold_change >= 2][order(fold_change)], aes(colour = fold_change), size = 0.8, raster.dpi = 300),
      scale_colour_gradientn(colours = c("#FDC57B", "#F47230", "#B5300C", "#4A0D05"), trans = "log2", limits = c(2, MAX_FOLD), oob = scales::squish,
        breaks = 2^(1:5), labels = c(2^(1:4), "\u2265 32"), name = "Fold change"),
      guides(colour = guide_colourbar(barwidth = 14, barheight = 0.6, title.vjust = 1)),
      theme(legend.position = "top", legend.justification = "left")
    )
  } else {
    list(ggrastr::geom_point_rast(data = d[marker == T], aes(colour = label), size = 0.9, raster.dpi = 300), scale_colour_manual(values = CCOL, guide = "none"))
  }
  what <- if (by_fold) "genes at least 2-fold higher in this corner than in the next highest, no limit on number" else f("markers of this corner, at least 2-fold over the next highest corner, at most {MAX_MARKERS}")
  p <- ggplot(d, aes(angle, zero_distance)) +
    ggrastr::geom_point_rast(size = 0.2, colour = "#D5D9DE", raster.dpi = 300) +
    geom_vline(xintercept = c(30, 45), linetype = 2, linewidth = 0.3, colour = GREY) +
    layer +
    facet_wrap(vars(label), ncol = 4, labeller = as_labeller(setNames(title, n$label))) +
    scale_x_continuous(breaks = c(0, 30, 45, 90, 135)) +
    scale_y_log10() +
    labs(x = "Angle to the corner of the panel (degrees)", y = "Distance to zero (log scale)", title = f("k = {k_now}: angle and distance, {if (by_fold) 'colored by fold change' else 'markers in color'}"),
      subtitle = f("Every panel shows all {format(uniqueN(d$gene), big.mark = ',')} genes. Color: {what}. Dashed: 30\u00b0 and 45\u00b0."))
  save_plot(p, sprintf("07_angle_%s_k%02d", if (by_fold) "fold_change" else "markers", k_now), 14, 0.5 + 0.7 * by_fold + 3 * ceiling(nrow(n) / 4))
}
for (k in KS) {
  plot_angle(k, F)
  plot_angle(k, T)
}


# ---- 8. Marker scores in single cells, as in Figure 5C (tables_v5.R) ----
cell <- fread("out/tcga-hnsc/former-figure5/cells_v4.csv")[, .(cell, type)]
sc <- readRDS("out/shared/gse181919_lognorm.rds")[, cell$cell]
mu <- Matrix::rowMeans(sc)
bin <- setNames(cut(rank(mu, ties.method = "first"), 24, labels = F), names(mu))
by_bin <- split(names(bin), bin)
score_cells <- function(genes) {
  g <- intersect(genes, rownames(sc))
  set.seed(1)
  draws <- table(unlist(lapply(g, \(i) sample(by_bin[[bin[[i]]]], 100))))
  Matrix::colMeans(sc[g, , drop = F]) - as.numeric(Matrix::crossprod(sc[names(draws), ], as.numeric(draws))) / sum(draws)
}
cell_dt <- lapply(KS, function(k) {
  marker <- get_markers(k)
  lapply(seq_len(n_corners(k)), function(j) {
    genes <- names(marker)[marker == label_of(k)[[j]]]
    data.table(type = cell$type, score = score_cells(genes))[, .(mean = mean(score)), by = type] %>%
      `[`(, .(k, corner = j, label = label_of(k)[[j]], markers = length(genes), in_cells = sum(genes %in% rownames(sc)), type, mean))
  }) %>%
    rbindlist()
}) %>%
  rbindlist()
fwrite(cell_dt, file.path(OUT_DIR, "08_single_cell_scores.csv"))
print(cell_dt[, .(highest = type[which.max(mean)], max = max(mean), second = type[order(-mean)[2]], next_max = sort(mean, decreasing = T)[2], in_cells = in_cells[1]), by = .(k, label)][order(factor(label, ORDER), k)])
TYPES <- c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells")
short <- sub("_", "/", sub("(?<!^T) cells", "", TYPES, perl = T))
cell_dt[["type"]] <- factor(cell_dt$type, TYPES, short)
cell_dt[["s"]] <- cell_dt[, (mean - min(mean)) / (max(mean) - min(mean)), by = .(k, corner)]$V1
plot_cells <- function(k_now) {
  d <- cell_dt[k == k_now]
  d[["row"]] <- paste0(d$label, " (", d$in_cells, ")")
  d[["row"]] <- factor(d$row, rev(unique(d$row[order(match(d$label, ORDER))])))
  ggplot(d, aes(type, row, fill = s)) +
    geom_tile(colour = "white", linewidth = 0.5) +
    geom_text(aes(label = minus(sub("^-0.00$", "0.00", sprintf("%.2f", mean))), colour = s > 0.55), size = 2.8) +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_fill_gradient(low = "#F4F6F8", high = "#1F5F8B", breaks = c(0, 1), labels = c("low", "high"), name = "Color scaled per row") +
    labs(x = NULL, y = NULL, title = f("k = {k_now}")) +
    theme(axis.text.x = element_text(angle = 45, hjust = 1), axis.line = element_blank(), axis.ticks = element_blank(), plot.title.position = "panel")
}
p8 <- wrap_plots(lapply(KS, plot_cells), ncol = 2, guides = "collect") +
  plot_annotation(title = f("Mean marker score per cell type, GSE181919 ({format(nrow(cell), big.mark = ',')} cells)"),
    subtitle = paste0("Markers minus control genes of similar expression, as in Figure 5C. In parentheses: markers found in the single-cell data. Color is scaled per row, so compare the numbers when a row is near zero.\n", CORNER_NOTE)) &
  theme(legend.position = "bottom")
save_plot(p8, "08_single_cell_scores", 14, 18)


# ---- 9. Mean share in tumors and normal samples ----
mean_dt <- melt(match_dt[, .(k = facet_k(k), label = factor(label, rev(ORDER)), Tumors = mean_share_tumor, Normal = mean_share_normal)], id.vars = c("k", "label"), variable.name = "tissue", value.name = "share")
p9 <- ggplot(mean_dt, aes(share, label)) +
  geom_line(aes(group = label), linewidth = 0.5, colour = "#B4BAC2") +
  geom_point(aes(colour = tissue), size = 2.6) +
  facet_wrap(vars(k), ncol = 3, scales = "free_y") +
  scale_colour_manual(values = c(Tumors = "#f47230", Normal = "#257de0"), labels = c("502 primary tumors", "44 normal samples"), name = NULL) +
  scale_x_continuous(labels = scales::percent, limits = c(0, NA)) +
  labs(x = "Mean share", y = NULL, title = "Mean share of every corner in tumors and normal samples") +
  theme(legend.position = "top", legend.justification = "left")
save_plot(p9, "09_share_tumor_normal", 12, 7.4)
cat("done\n")
