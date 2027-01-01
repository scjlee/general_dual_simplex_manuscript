# The figures of 58_tumor_normal_figures.R for the fits of 67_fit_small_steps_ks.R: tumors + normals (502 + 44), Expression sums, 99% distance filter at the k of the fit,
# starting steps 0.001, at most 45,000 iterations, k = 9 to 14, 16 and 18. Stored fits; nothing is fitted. Metadata and RNA quality: primary tumors only.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/48-84_fit-settings/68_small_steps_ks_figures.R [tumor]
# Argument "tumor": the fits of the 502 tumors only.
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
  library(GeneralDualSimplex)
})
f <- glue::glue

REPORT_DIR <- "out/tcga-hnsc/tables"
SET <- if ("tumor" %in% commandArgs(trailingOnly = T)) "tumor" else "tumor-normal"
WITH_NORMAL <- SET == "tumor-normal"
FIT_DIR <- f("out/tcga-hnsc/fits/{SET}_q99_empirical/fits")
OUT_DIR <- f("out/tcga-hnsc/plots/{SET}_q99_empirical")
CACHE <- f("out/tcga-hnsc/plots/{SET}_q99_empirical_cache.rds")  # projections, distances and UMAPs; delete to recompute
TD <- path.expand("data/tcga_hnsc")
KS <- c(9:14, 16, 18)
Q <- 0.99
K_MAX <- 30
MIN_LOG2 <- 1      # marker rule of Figure 5: at least 2-fold over the next highest corner,
MAX_MARKERS <- 100  # at most 100 per corner

INK <- "#202b3a"
GREY <- "#666666"
# Former names, matched to the tumor-only k = 12 fit (99.9% filter); corner_names.R turns them into the names shown
LABELS <- c("C1", "HPV-associated", "C3", "Technical", "Immune", "C6", "Fibroblast", "NRF2", "C9", "C10", "C11", "Muscle")
COLORS <- c("#7B4B2A", "#D62728", "#F28E1C", "#4D4D4D", "#1F77B4", "#D9B300", "#2CA02C", "#8E5BBF", "#E377C2", "#00806A", "#17BECF", "#8B0000")
MIXED <- c("NRF2 + HPV", "C6 + HPV", "C17 + HPV", "C10 + HPV")
BOTH <- c("C3 + C9", "C1 + C3", "C3 + C15")  # one corner for two
NEW <- paste0("C", 15:22)  # corners without a match in the tumor-only k = 12 fit
CCOL <- setNames(c(COLORS, "#B0479E", "#A08A00", "#E8837E", "#3FA796", "#F28E1C", "#B5651D", "#C77CFF", "#5C6BC0", "#9BBF3B", "#C49A6C", "#3E6B8A", "#7A3E9D", "#5E8C61", "#8A8A00", "#FF7FA7"), c(LABELS, MIXED, BOTH, NEW))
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
  ggsave(file.path(OUT_DIR, f("{name}.png")), p, width = width, height = height, dpi = 200, bg = "white")
  ggsave(file.path(OUT_DIR, f("{name}.pdf")), p, width = width, height = height, device = cairo_pdf, bg = "white")
}
nonneg <- function(s) {
  s <- pmax(s, 0)
  sweep(s, 2, colSums(s), "/")
}
facet_k <- \(k) factor(f("k = {k}"), levels = f("k = {KS}"))


# ---- Stored fits ----
fits <- lapply(setNames(KS, KS), \(k) lapply(f("{FIT_DIR}/{k}_{1:8}.rds"), readRDS))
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
stopifnot(sum(is_tumor) == 502, length(samples) == if (WITH_NORMAL) 546 else 502, all(substr(samples[!is_tumor], 14, 15) == "11"), all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))))
raw_share <- lapply(best, get_share)
share_all <- lapply(raw_share, nonneg)
share <- lapply(share_all, \(s) s[, is_tumor])  # tumors only
stopifnot(all(sapply(best, \(x) all(is_kept(x)))))

# Set by hand from the correlations with the k = 12 fits, the correlations between neighboring k, and the top genes. A name with "+" is one corner for two.
# C13 and C14 are not used: they name other corners in 58_tumor_normal_figures.R. New here: C15 SPRR2 genes, C16 LCE and FLG genes (split from C9 and C3),
# C17 (KRTAP5-9, SGK1), C18 (COL7A1, MMP10, CXCL14), C19 (NTS, SOX2-like), C20 (SFRP1, MGP, MUCL1).
NAMES <- list(
  "9" = c("NRF2 + HPV", "C1", "Immune", "C3 + C9", "Technical", "Fibroblast", "C10", "C11", "Muscle"),
  "10" = c("NRF2 + HPV", "C1", "Immune", "C3", "Technical", "C9", "Fibroblast", "C11", "C10", "Muscle"),
  "11" = c("NRF2 + HPV", "C1", "C3", "Technical", "Immune", "C6 + HPV", "C9", "Fibroblast", "C11", "C10", "Muscle"),
  "12" = c("C1", "HPV-associated", "Technical", "C3", "NRF2", "Immune", "C6", "Fibroblast", "C9", "C11", "C10", "Muscle"),
  "13" = c("C1", "HPV-associated", "Technical", "C3", "Immune", "C6", "NRF2", "Fibroblast", "C9", "C11", "C16", "C10", "Muscle"),
  "14" = c("C1", "C17 + HPV", "Technical", "HPV-associated", "C3", "Immune", "C6", "C15", "Fibroblast", "NRF2", "C9", "C11", "C10", "Muscle"),
  "16" = c("C1", "C17 + HPV", "HPV-associated", "C3", "Technical", "Immune", "C6", "C18", "C15", "NRF2", "Fibroblast", "C9", "C16", "C11", "C10", "Muscle"),
  "18" = c("C1", "C3", "C17", "Technical", "HPV-associated", "C18", "Immune", "C6", "C19", "C20", "C15", "Fibroblast", "C9", "NRF2", "C16", "C11", "C10", "Muscle")
)
if (!WITH_NORMAL) {
  # Same names as above where the shares match the k = 12 fit of Figure 5 or the tumor + normal fit of the same k. New: C21 (no markers, follows RIN and plate), C22 (REEP2, FOXG1, CENPV).
  NAMES <- list(
    "9" = c("C1", "NRF2 + HPV", "C6 + HPV", "Technical", "C3", "Immune", "Fibroblast", "C9", "C11"),
    "10" = c("C1", "HPV-associated", "Technical", "C3", "Immune", "NRF2", "C6", "Fibroblast", "C9", "C11"),
    "11" = c("C1", "HPV-associated", "Technical", "C3", "Immune", "C6", "NRF2", "Fibroblast", "C9", "C16", "C11"),
    "12" = c("C1", "HPV-associated", "Technical", "C3", "Immune", "NRF2", "C6", "C9", "Fibroblast", "C16", "C11", "Muscle"),
    "13" = c("HPV-associated", "C1", "C1 + C3", "Technical", "C3 + C15", "Immune", "NRF2", "C6", "Fibroblast", "C9", "C11", "C16", "Muscle"),
    "14" = c("C1", "HPV-associated", "C3", "Technical", "C15", "C17", "Immune", "C6", "NRF2", "Fibroblast", "C16", "C9", "C11", "Muscle"),
    "16" = c("C1", "C3", "HPV-associated", "Technical", "C15", "Immune", "C17", "C6", "C18", "C10 + HPV", "Fibroblast", "NRF2", "C9", "C16", "C11", "Muscle"),
    "18" = c("C21", "C3", "C22", "C1", "Technical", "C15", "HPV-associated", "Immune", "C6", "C17", "NRF2", "Fibroblast", "C18", "C20", "C9", "C16", "C11", "Muscle")
  )
}
stopifnot(identical(unname(lengths(NAMES)), unname(sapply(KS, n_corners))))
reference <- nonneg(get_share(best_fit(lapply(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{1:8}.rds"), readRDS))))[, tumors]
match_dt <- lapply(KS, function(k) {
  s <- share[[as.character(k)]]
  a <- share_all[[as.character(k)]]
  label <- NAMES[[as.character(k)]]
  r <- cor(t(s), t(reference), method = "spearman")
  r12 <- cor(t(s), t(share[["12"]]), method = "spearman")
  own <- \(m, names) sapply(seq_along(label), \(j) if (label[[j]] %in% names) m[j, match(label[[j]], names)] else NA_real_)
  data.table(k, corner = seq_along(label), label, r_same_label_tumor_only_k12 = own(r, LABELS), closest_tumor_only_k12 = LABELS[max.col(r)], r_closest = apply(r, 1, max),
    r_same_label_k12 = own(r12, NAMES[["12"]]), mean_share_tumor = rowMeans(a[, is_tumor]), mean_share_normal = if (WITH_NORMAL) rowMeans(a[, !is_tumor]) else NA_real_)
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
regex_genes <- fread(file.path(dirname(FIT_DIR), "distances.csv"))[k == 12, gene]  # expressed coding genes on the samples of the fit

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
    old_genes <- rownames(readRDS(if (WITH_NORMAL) "out/tcga-hnsc/fits/tumor-normal_q99.9_empirical/fits/12_0_1_1.rds" else "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_1.rds")$profile)
    cache[["spectrum"]] <- rbind(
      data.table(set = "99% filter", spectrum(rownames(best[["12"]]$profile), "Expression")),
      data.table(set = "99.9% filter", spectrum(old_genes, "Expression"))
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
  annotate("rect", xmin = 9, xmax = 14, ymin = 0, ymax = Inf, fill = "#ECEFF2") +
  geom_vline(xintercept = c(16, 18), linetype = 2, linewidth = 0.4, colour = "#8A929C") +
  geom_line(linewidth = 0.7) +
  geom_point(size = 2) +
  scale_colour_manual(values = c("99% filter" = "#257de0", "99.9% filter" = "#f47230"), name = NULL) +
  scale_shape_discrete(name = NULL) +
  scale_x_continuous(breaks = c(2, 5, 9, 12, 14, 16, 18, 20, 25, 30)) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.04))) +
  labs(x = "Component i", y = "Normalized singular value", title = paste("Normalized spectrum, Expression sums,", if (WITH_NORMAL) "tumors + normals" else "tumors only"),
    subtitle = "Singular value divided by total variance (squared norm of Z, minus 1).\nTrivial first component left out. Filters computed at k = 12.\nFitted k: 9 to 14 (shaded), 16 and 18 (dashed).") +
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
    facet_wrap(vars(k), ncol = 4) +
    scale_x_log10(expand = expansion(mult = c(0.05, 0.12))) +
    scale_y_log10(expand = expansion(mult = c(0.05, 0.1))) +
    labs(x = "Distance to plane", y = "Distance to zero", title = title, subtitle = subtitle)
}
n_out <- gene_dt[out == T, .N, by = k]
p2 <- plot_distance(gene_dt, identity, "#d9480f", f("Genes: {min(n_out$N)} to {max(n_out$N)} of {format(length(regex_genes), big.mark = ',')} removed, depending on k"),
  "Orange: above the 99% quantile (dashed) of either distance, removed before the fit. The 8 most extreme are named.", 0.4, 8) /
  plot_distance(tumor_dt, \(x) paste0(substr(x, 6, 12), ifelse(substr(x, 14, 15) == "11", " normal", "")), "#6a4ce2", paste("Samples: none removed, all 502 tumors", if (WITH_NORMAL) "and 44 normal samples were fitted" else "were fitted"),
    "Purple: samples that the same 99% rule would flag. Distances after the gene filter.", 0.9, 5)
save_plot(p2, "02_distance_filter", 17, 17)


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
  plot_annotation(title = paste("Corner shares against sample metadata, 502 primary tumors", if (WITH_NORMAL) "(fits include 44 normal samples)" else "(fits on tumors only)"),
    subtitle = paste0("Shares: negative values set to 0, rescaled to sum to 1 per tumor. Numbers: |\u03c1| \u2265 0.3 and FDR < 0.05 (Benjamini-Hochberg, per k). Number of tumors with data: 278 to 502, see 03_correlation_metadata.csv.\n", CORNER_NOTE))
save_plot(p3, "03_correlation_metadata", 18, 27)

# Best corner per readout at every k
auc <- function(x, positive) {
  known <- !is.na(positive)
  rank_x <- rank(x[known])
  positive <- positive[known]
  (mean(rank_x[positive]) - (sum(positive) + 1) / 2) / sum(!positive)
}
plate_R2 <- function(y) {
  ok <- qc$plate %in% names(which(table(qc$plate) >= 8))
  summary(lm(rank(y[ok]) ~ qc$plate[ok]))$adj.r.squared
}
readout_dt <- lapply(KS, function(k) {
  s <- share[[as.character(k)]]
  data.table(k, label = label_of(k), HPV = apply(s, 1, auc, pt$SUBTYPE == "HNSC_HPV+"), NRF2 = apply(s, 1, auc, mutated(c("NFE2L2", "KEAP1", "CUL3"))),
    TCR = apply(s, 1, cor, readouts[["TCR reads"]], method = "spearman", use = "complete.obs"), RIN = apply(s, 1, cor, qc$RIN, method = "spearman", use = "complete.obs"), plate = apply(s, 1, plate_R2))
}) %>%
  rbindlist()
fwrite(readout_dt, file.path(OUT_DIR, "03_corner_readouts.csv"))
READOUTS <- c("HPV" = "HPV status (AUC)", "NRF2" = "NRF2 pathway mutation (AUC)", "TCR" = "T-cell receptor reads (\u03c1)", "RIN" = "Low RNA quality, RIN (\u2212\u03c1)", "plate" = "Plate (R\u00b2)")
top_dt <- melt(readout_dt[, RIN := -RIN], id.vars = c("k", "label"), variable.name = "readout")[, .SD[which.max(value)], by = .(k, readout)]
top_dt[["panel"]] <- factor(READOUTS[as.character(top_dt$readout)], READOUTS)
print(dcast(top_dt, k ~ readout, value.var = c("value", "label")), digits = 2)
p3b <- ggplot(top_dt, aes(factor(k), value, group = 1)) +
  geom_line(linewidth = 0.5, colour = "#B4BAC2") +
  geom_point(aes(colour = label), size = 3, show.legend = F) +
  ggrepel::geom_text_repel(aes(label = paste0(sprintf("%.2f", value), "\n", label)), size = 2.9, colour = INK, nudge_y = 0.035, direction = "y", segment.size = 0.2, seed = 1, lineheight = 0.9) +
  facet_wrap(vars(panel), ncol = 2, scales = "free_y") +
  scale_colour_manual(values = CCOL) +
  scale_y_continuous(expand = expansion(mult = c(0.12, 0.3))) +
  labs(x = "k", y = NULL, title = "Best corner for each outside readout, 502 primary tumors", subtitle = "The label names the corner; C numbers do not match between k. AUC 0.5 is chance.")
save_plot(p3b, "03b_best_corner_by_k", 13, 9.5)



# ---- 4. Loss of the eight starts ----
start_dt <- lapply(KS, function(k) {
  all <- fits[[as.character(k)]]
  loss <- sapply(all, `[[`, "loss")
  data.table(
    k, start = 1:8, loss, ratio = loss / min(loss),
    empty = sapply(all, \(x) sum(!is_kept(x))),
    lowest_r = sapply(all, \(x) min(fcoalesce(match_corners(raw_share[[as.character(k)]], get_share(x)[is_kept(x), ])$r, 0))),
    late_change = sapply(all, \(x) with(x$history[stage == 2 & metric == "total_loss"], 1 - last(value) / value[which(iteration >= 0.9 * max(iteration))[1]]))
  )
}) %>%
  rbindlist()
STATUS <- c("Same corners as best start", "Different corners", "One or more empty corners", "Still falling in the last 10% of iterations")
start_dt[["status"]] <- start_dt[, fcase(
  late_change > 0.001, STATUS[[4]],
  lowest_r > 0.95, STATUS[[1]],
  empty > 0, STATUS[[3]],
  default = STATUS[[2]]
)]
print(start_dt)
fwrite(start_dt, file.path(OUT_DIR, "04_starts.csv"))
history_dt <- lapply(KS, \(k) lapply(1:8, \(i) data.table(k, start = i, fits[[as.character(k)]][[i]]$history[stage == 2 & metric == "total_loss", .(iteration, loss = value)])) %>% rbindlist()) %>%
  rbindlist() %>%
  merge(start_dt[, .(k, start, status)], by = c("k", "start"))
for (d in c("start_dt", "history_dt")) {
  x <- get(d)
  x[["panel"]] <- facet_k(x$k)
  x[["status"]] <- factor(x$status, STATUS)
  assign(d, x)
}
status_scale <- scale_colour_manual(values = setNames(c("#257de0", "#00a37f", "#f47230", "#6a4ce2"), STATUS), name = NULL)
n_same <- start_dt[, .(n = sum(lowest_r > 0.95)), by = panel]
agree_label <- setNames(paste0(n_same$panel, ": ", n_same$n, " of 8 starts agree"), n_same$panel)
last_dt <- history_dt[, .SD[.N], by = .(panel, start)][, iteration := 45000]
p4 <- ggplot(history_dt, aes(iteration / 1000, loss, colour = status, group = start)) +
  geom_line(linewidth = 0.6, alpha = 0.8) +
  ggrepel::geom_text_repel(data = last_dt, aes(label = start), size = 2.8, direction = "y", nudge_x = 2.5, hjust = 0, segment.size = 0.2, min.segment.length = 0, box.padding = 0.05, seed = 1, max.overlaps = Inf, show.legend = F) +
  facet_wrap(vars(panel), ncol = 4, axes = "all", labeller = labeller(panel = agree_label)) +
  scale_x_continuous(breaks = seq(0, 45, 15), expand = expansion(mult = c(0.02, 0.16))) +
  scale_y_log10(breaks = c(0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1)) +
  status_scale +
  labs(x = "Iteration of stage 2 (thousands)", y = "Total loss (log scale)", title = "Loss of the eight random starts, steps of 0.001, at most 45,000 iterations",
    subtitle = "Numbers: random start. Agree: every corner matches the best start (Spearman \u03c1 > 0.95 of the shares). Compare starts within a panel only.") +
  theme(legend.position = "top", legend.justification = "left")
save_plot(p4, "04_loss_history", 15, 8.5)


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
hpv_scale <- scale_colour_manual(values = if (WITH_NORMAL) HCOL else HCOL[names(HCOL) != "normal tissue"], labels = minus, name = NULL, guide = guide_legend(override.aes = list(size = 2.5)))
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
    labs(title = paste(nt, if (WITH_NORMAL) "samples" else "tumors"), subtitle = "Color: HPV status. Diamonds: corners")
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
  facet_wrap(vars(k), ncol = 4) +
  scale_y_continuous(expand = expansion(mult = c(0.02, 0.12))) +
  labs(x = "RNA integrity number (RIN)", y = "Share of the technical corner", title = "Technical corner and RNA quality",
    subtitle = "One point per primary tumor. Line: loess. \u03c1: Spearman.")
save_plot(p6, "06_technical_vs_RIN", 14, 7.4)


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
fwrite(cell_dt, file.path(OUT_DIR, "07_single_cell_scores.csv"))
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
save_plot(p8, "07_single_cell_scores", 14, 26)


# ---- 9. Mean share in tumors and normal samples ----
if (WITH_NORMAL) {
  mean_dt <- melt(match_dt[, .(k = facet_k(k), label = factor(label, rev(ORDER)), Tumors = mean_share_tumor, Normal = mean_share_normal)], id.vars = c("k", "label"), variable.name = "tissue", value.name = "share")
  p9 <- ggplot(mean_dt, aes(share, label)) +
    geom_line(aes(group = label), linewidth = 0.5, colour = "#B4BAC2") +
    geom_point(aes(colour = tissue), size = 2.6) +
    facet_wrap(vars(k), ncol = 4, scales = "free_y") +
    scale_colour_manual(values = c(Tumors = "#f47230", Normal = "#257de0"), labels = c("502 primary tumors", "44 normal samples"), name = NULL) +
    scale_x_continuous(labels = scales::percent, limits = c(0, NA)) +
    labs(x = "Mean share", y = NULL, title = "Mean share of every corner in tumors and normal samples") +
    theme(legend.position = "top", legend.justification = "left")
  save_plot(p9, "08_share_tumor_normal", 15, 8)
}
cat("done\n")
