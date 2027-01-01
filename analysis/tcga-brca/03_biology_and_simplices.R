# Stage 3: Full simplex visualizations and internal TCGA-BRCA biological annotation at k = 12
# (plus cross-k tracking for k = 6, 9, 12, 14). No split tests, no external cohorts, <= 2 processes.
# Run with: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-brca/03_biology_and_simplices.R

Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")

library(data.table)
library(ggplot2)
library(patchwork)
library(uwot)
library(GeneralDualSimplex)

source("analysis/tcga-brca/brca_functions.R")
theme_set(theme_classic(base_size = 9.5))

DATA_DIR <- path.expand("data")
BRCA_DIR <- file.path(DATA_DIR, "tcga_brca")
HNSC_DIR <- file.path(DATA_DIR, "tcga_hnsc")
OUT_DIR <- "out/tcga-brca"
FIT_DIR <- file.path(OUT_DIR, "fits_counts_expr")

K_MAIN <- 12L

prep <- readRDS(file.path(OUT_DIR, "prepared_brca.rds"))
cnt_tum <- prep$cnt_tum
tpm_tum <- prep$tpm_tum
cnt_norm <- prep$cnt_norm
projs <- readRDS(file.path(OUT_DIR, "projections_counts_expr.rds"))

load_best <- function(k_now) {
  paths <- file.path(FIT_DIR, sprintf("expr_cnt_k%02d_s%d.rds", k_now, 1:6))
  fs <- lapply(paths, readRDS)
  fs[[which.min(sapply(fs, `[[`, "loss"))]]
}

bf12 <- load_best(K_MAIN)
p12_entry <- projs[[as.character(K_MAIN)]]
proj12 <- p12_entry$proj_obj$projection
genes12 <- names(p12_entry$proj_obj$a)
tum_ids <- colnames(cnt_tum)
tum15 <- substr(tum_ids, 1, 15)
tum12 <- substr(tum_ids, 1, 12)

share12 <- get_share(bf12)
prof12 <- bf12$profile
fc12 <- get_fold_change(prof12)

# Verify coordinate orientation vs H_tilde / W_tilde
# Gene simplex coords (m x (k-1)): sigma[2:k] * Phi[2:k, ]
# Corner coords in gene simplex (k x (k-1)): X[, 2:k]
gene_pts <- t(proj12$sigma[2:K_MAIN] * proj12$Phi[2:K_MAIN, , drop = FALSE])
rownames(gene_pts) <- genes12
colnames(gene_pts) <- paste0("Phi", 2:K_MAIN)
corners_X <- bf12$X[, 2:K_MAIN, drop = FALSE]
rownames(corners_X) <- paste0("C", 1:K_MAIN)
colnames(corners_X) <- paste0("Phi", 2:K_MAIN)

# Sample simplex coords (n x (k-1)): sigma[2:k] * Psi[2:k, ]
# Corner coords in sample simplex (k x (k-1)): t(Omega)[, 2:k]
samp_pts <- t(proj12$sigma[2:K_MAIN] * proj12$Psi[2:K_MAIN, , drop = FALSE])
rownames(samp_pts) <- tum_ids
colnames(samp_pts) <- paste0("Psi", 2:K_MAIN)
corners_Om <- t(bf12$Omega)[, 2:K_MAIN, drop = FALSE]
rownames(corners_Om) <- paste0("C", 1:K_MAIN)
colnames(corners_Om) <- paste0("Psi", 2:K_MAIN)

# Ray membership per gene
p_norm <- sqrt(rowSums(gene_pts^2))
c_norm <- sqrt(rowSums(corners_X^2))
cos_mat <- tcrossprod(gene_pts / pmax(p_norm, 1e-12), corners_X / pmax(c_norm, 1e-12))
way_mat <- sweep(tcrossprod(gene_pts, corners_X), MARGIN = 2, STATS = pmax(rowSums(corners_X^2), 1e-12), FUN = `/`)
ray_counts <- colSums(cos_mat > 0.8 & way_mat > 0.5)

# Assign each gene to its highest-cosine corner (for plotting ray genes)
best_ray_corner <- apply(cos_mat, 1, which.max)
best_ray_cos <- apply(cos_mat, 1, max)
best_ray_way <- way_mat[cbind(seq_len(nrow(way_mat)), best_ray_corner)]
is_ray_gene <- best_ray_cos > 0.8 & best_ray_way > 0.5

# Effective transcript length proxy: median(count / TPM) per gene (proportional to gene length)
eff_len <- apply((cnt_tum[genes12, ] + 1e-6) / (tpm_tum[genes12, ] + 1e-6), 1, function(v) {
  nz <- v[v > 0.01 & is.finite(v)]
  if (length(nz) == 0) NA_real_ else median(nz)
})
# Normalize so median gene = 1.0
eff_len_rel <- eff_len / median(eff_len, na.rm = TRUE)

# Housekeeping genes
hk_genes <- scan(file.path(DATA_DIR, "kleverov2026", "paper_repo", "data", "gene_annotation_lists", "HK.txt"),
                 what = "", quiet = TRUE)

# Load internal TCGA-BRCA metadata (all already on disk)
cat("Loading internal TCGA-BRCA molecular & clinical annotations...\n")
sub_dt <- fread(file.path(HNSC_DIR, "TCGASubtype.tsv"))[cancer.type == "BRCA"]
sub_dt[, s15 := substr(pan.samplesID, 1, 15)]
sub_dt <- sub_dt[!duplicated(s15)]
pam50 <- sub_dt$Subtype_mRNA[match(tum15, sub_dt$s15)]

# Plate from 28-char RNA aliquot barcode (mitcr.tsv has RNA aliquot barcodes for BRCA!)
mitcr_dt <- fread(file.path(HNSC_DIR, "mitcr.tsv"))[Study == "BRCA"]
mitcr_dt[, s15 := substr(AliquotBarcode, 1, 15)]
mitcr_dt <- mitcr_dt[!duplicated(s15)]
tcr_reads <- as.numeric(mitcr_dt$totTCR_reads[match(tum15, mitcr_dt$s15)])
rna_aliquot <- mitcr_dt$AliquotBarcode[match(tum15, mitcr_dt$s15)]
# Fall back to TCGASubtype pan.samplesID where missing
miss_aq <- is.na(rna_aliquot)
rna_aliquot[miss_aq] <- sub_dt$pan.samplesID[match(tum15[miss_aq], sub_dt$s15)]
plate <- ifelse(!is.na(rna_aliquot) & nchar(rna_aliquot) >= 25, substr(rna_aliquot, 22, 25), NA_character_)
plate_tab <- table(plate)
valid_plates <- names(plate_tab[plate_tab >= 8])
has_plate <- !is.na(plate) & plate %in% valid_plates
cat(sprintf("Matched PAM50: %d/%d | Matched plates (>=8 tumors): %d/%d (%d plates)\n",
            sum(!is.na(pam50)), length(tum_ids), sum(has_plate), length(tum_ids), length(valid_plates)))

abs_dt <- fread(file.path(BRCA_DIR, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
abs_dt <- abs_dt[!duplicated(array)]
purity <- as.numeric(abs_dt$purity[match(tum15, abs_dt$array)])
ploidy <- as.numeric(abs_dt$ploidy[match(tum15, abs_dt$array)])

leuk_dt <- fread(file.path(HNSC_DIR, "leuk.tsv"), header = FALSE, col.names = c("type", "aliquot", "leuk"))[type == "BRCA"]
leuk_dt[, s15 := substr(aliquot, 1, 15)]
leuk_dt <- leuk_dt[!duplicated(s15)]
leuk <- leuk_dt$leuk[match(tum15, leuk_dt$s15)]

rppa_dt <- fread(file.path(HNSC_DIR, "rppa.txt"))[TumorType == "BRCA"]
rppa_dt[, s15 := substr(SampleID, 1, 15)]
rppa_dt <- rppa_dt[!duplicated(s15)]
rppa_prot_cols <- setdiff(names(rppa_dt), c("SampleID", "TumorType", "s15"))
rppa_mat <- suppressWarnings(apply(as.matrix(rppa_dt[match(tum15, s15), ..rppa_prot_cols]), 2, as.numeric))
rownames(rppa_mat) <- tum_ids

arms_dt <- fread(file.path(HNSC_DIR, "arms.txt"))[Type == "BRCA"]
arms_dt[, s15 := substr(Sample, 1, 15)]
arms_dt <- arms_dt[!duplicated(s15)]
arm_cols <- setdiff(names(arms_dt), c("Sample", "Type", "s15"))
arms_mat <- suppressWarnings(apply(as.matrix(arms_dt[match(tum15, s15), ..arm_cols]), 2, as.numeric))
rownames(arms_mat) <- tum_ids

safe_spearman <- function(x, y) {
  ok <- is.finite(x) & is.finite(y)
  if (sum(ok) < 10L || sd(x[ok]) == 0 || sd(y[ok]) == 0) return(NA_real_)
  suppressWarnings(cor(x[ok], y[ok], method = "spearman"))
}

# Extract PASS non-silent BRCA somatic mutations from mc3.maf.gz (fast grep/awk on BRCA barcodes)
cat("Extracting TCGA-BRCA PASS mutations from mc3.maf.gz...\n")
brca_mut_cache <- file.path(OUT_DIR, "brca_mc3_drivers.csv")
DRIVER_GENES <- c("TP53", "PIK3CA", "CDH1", "GATA3", "MAP3K1", "KMT2C", "PTEN", "AKT1", "CBFB", "RUNX1", "TBX3", "FOXA1", "ERBB2", "NF1", "RB1", "ESR1", "BRCA1", "BRCA2")
if (!file.exists(brca_mut_cache)) {
  # Filter mc3.maf.gz cleanly in R/awk for our 12-char patient IDs and driver genes
  pt_file <- file.path(OUT_DIR, "brca_patients.tmp")
  writeLines(unique(tum12), pt_file)
  gene_pat <- paste(DRIVER_GENES, collapse = "|")
  cmd <- sprintf(
    "zcat %s | awk -F'\\t' 'NR==FNR{p[$1]=1; next} FNR==1{print $1\"\\t\"$9\"\\t\"$16\"\\t\"$109; next} (substr($16,1,12) in p) && $109==\"PASS\" && $9 !~ /^(Silent|Intron|3.UTR|5.UTR|3.Flank|5.Flank|IGR|RNA)$/{print $1\"\\t\"$9\"\\t\"$16\"\\t\"$109}' %s -",
    shQuote(file.path(HNSC_DIR, "mc3.maf.gz")), shQuote(pt_file)
  )
  mut_dt <- fread(cmd = cmd)
  unlink(pt_file)
  mut_dt[, s12 := substr(Tumor_Sample_Barcode, 1, 12)]
  fwrite(mut_dt, brca_mut_cache)
} else {
  mut_dt <- fread(brca_mut_cache)
}
# Patients covered in MC3 (any mutation present in mc3)
mc3_patients <- unique(mut_dt$s12)
cat(sprintf("Patients with PASS non-silent calls in MC3: %d/%d\n", sum(tum12 %in% mc3_patients), length(tum12)))
mut_mat <- sapply(DRIVER_GENES, function(g) {
  has_g <- unique(mut_dt[Hugo_Symbol == g, s12])
  ifelse(tum12 %in% mc3_patients, tum12 %in% has_g, NA)
})
rownames(mut_mat) <- tum_ids
cat("Driver mutation counts (PASS non-silent):\n")
print(colSums(mut_mat, na.rm = TRUE))

# Project 113 matched normal breast samples onto the 12 tumor corners
# Use inverse-root-mean weighted least squares on the tumor profiles (same transfer formula as HNSC)
cat("Projecting 113 matched normal breast samples onto the 12 tumor corners...\n")
W_tum <- prof12[genes12, , drop = FALSE]
w_inv <- 1 / sqrt(pmax(rowMeans(cnt_tum[genes12, ]), 1e-6))
# Normalize each sample to sum 1 before fitting W_tum * h
norm_prop <- sweep(cnt_norm[genes12, , drop = FALSE], 2, colSums(cnt_norm[genes12, , drop = FALSE]), `/`)
tum_prop  <- sweep(cnt_tum[genes12, , drop = FALSE],  2, colSums(cnt_tum[genes12, , drop = FALSE]),  `/`)
A_w <- W_tum * w_inv
pinv <- MASS::ginv(A_w)
proj_norm_h <- pinv %*% (norm_prop * w_inv)
proj_norm_h <- sweep(pmax(proj_norm_h, 0), 2, colSums(pmax(proj_norm_h, 0)), `/`)
proj_tum_h  <- pinv %*% (tum_prop * w_inv)
proj_tum_h  <- sweep(pmax(proj_tum_h, 0), 2, colSums(pmax(proj_tum_h, 0)), `/`)

# Matched pairs (patients with both 01 and 11)
norm12 <- substr(colnames(cnt_norm), 1, 12)
paired_pts <- intersect(tum12, norm12)
cat("Matched tumor-normal pairs:", length(paired_pts), "\n")
p_t_idx <- match(paired_pts, tum12)
p_n_idx <- match(paired_pts, norm12)

# Build comprehensive per-corner biological table for k = 12
corner_info <- list()
marker_table <- list()
for (j in seq_len(K_MAIN)) {
  sh <- share12[j, ]
  fc_ord <- sort(fc12[, j], decreasing = TRUE)
  top15 <- names(fc_ord)[1:15]
  top100 <- names(fc_ord)[1:100]

  # Top ray genes (cosine > 0.8 & way_out > 0.5, ordered by projection)
  r_idx <- which(cos_mat[, j] > 0.8 & way_mat[, j] > 0.5)
  ray_top <- if (length(r_idx) > 0) {
    genes12[r_idx[order(way_mat[r_idx, j], decreasing = TRUE)]][1:min(10, length(r_idx))]
  } else character(0)

  # PAM50 AUCs & mean share per subtype
  pam_aucs <- sapply(c("LumA", "LumB", "Her2", "Basal", "Normal"), function(st) auc_wilcox(sh, pam50 == st))
  best_pam <- names(which.max(pam_aucs))

  # RPPA top 4 positive proteins
  rppa_cors <- apply(rppa_mat, 2, function(v) safe_spearman(sh, v))
  rppa_cors <- rppa_cors[is.finite(rppa_cors)]
  top_prot <- sort(rppa_cors, decreasing = TRUE)[1:min(4, length(rppa_cors))]
  top_prot_str <- paste(sprintf("%s(%.2f)", names(top_prot), top_prot), collapse = ", ")

  # Mutations: top driver AUCs (>= 0.60)
  mut_aucs <- sapply(DRIVER_GENES, function(g) auc_wilcox(sh, mut_mat[, g]))
  top_mut <- sort(mut_aucs, decreasing = TRUE)
  top_mut_hi <- top_mut[!is.na(top_mut) & top_mut >= 0.60]
  mut_str <- if (length(top_mut_hi) > 0) paste(sprintf("%s(%.2f)", names(top_mut_hi), top_mut_hi), collapse = ", ") else "none>=0.60"

  # Chromosome arm top positive correlations
  arm_cors <- apply(arms_mat, 2, function(v) safe_spearman(sh, v))
  arm_cors <- arm_cors[is.finite(arm_cors)]
  top_arms <- sort(arm_cors, decreasing = TRUE)[1:min(2, length(arm_cors))]
  arm_str <- paste(sprintf("%s(%.2f)", names(top_arms), top_arms), collapse = ", ")

  # Plate R2
  plate_r2 <- summary(lm(rank(sh[has_plate]) ~ plate[has_plate]))$adj.r.squared

  # Median relative gene length & HK overlap in top 100 markers
  med_len <- median(eff_len_rel[top100], na.rm = TRUE)
  hk_n <- sum(top100 %in% hk_genes)

  # Normal vs paired tumor
  norm_mean <- mean(proj_norm_h[j, ])
  tum_mean_p <- mean(proj_tum_h[j, p_t_idx])
  norm_mean_p <- mean(proj_norm_h[j, p_n_idx])
  p_nt <- wilcox.test(proj_norm_h[j, p_n_idx], proj_tum_h[j, p_t_idx], paired = TRUE)$p.value

  corner_info[[j]] <- data.table(
    corner = paste0("C", j),
    mass = round(bf12$mass[[j]], 4),
    ray_genes = ray_counts[[j]],
    med_len_rel = round(med_len, 2),
    hk_in_top100 = hk_n,
    plate_R2 = round(plate_r2, 3),
    best_pam50 = best_pam,
    auc_LumA = round(pam_aucs["LumA"], 3),
    auc_LumB = round(pam_aucs["LumB"], 3),
    auc_Her2 = round(pam_aucs["Her2"], 3),
    auc_Basal = round(pam_aucs["Basal"], 3),
    auc_Normal = round(pam_aucs["Normal"], 3),
    rho_purity = round(cor(sh, purity, method = "spearman", use = "complete.obs"), 3),
    rho_ploidy = round(cor(sh, ploidy, method = "spearman", use = "complete.obs"), 3),
    rho_leuk = round(cor(sh, leuk, method = "spearman", use = "complete.obs"), 3),
    rho_tcr = round(cor(sh, log1p(tcr_reads), method = "spearman", use = "complete.obs"), 3),
    normal_share = round(norm_mean, 3),
    paired_tum_share = round(tum_mean_p, 3),
    paired_norm_p = signif(p_nt, 2),
    top_rppa = top_prot_str,
    top_muts = mut_str,
    top_arms = arm_str,
    top15_markers = paste(top15, collapse = " "),
    top_ray_genes = paste(ray_top, collapse = " ")
  )

  marker_table[[j]] <- data.table(
    corner = paste0("C", j),
    rank = 1:30,
    gene = names(fc_ord)[1:30],
    log2_fc = round(as.numeric(fc_ord[1:30]), 3),
    mean_tpm = round(rowMeans(tpm_tum[names(fc_ord)[1:30], ]), 2),
    in_ray = names(fc_ord)[1:30] %in% genes12[r_idx]
  )
}

info_dt <- rbindlist(corner_info)
markers_dt <- rbindlist(marker_table)
fwrite(info_dt, file.path(OUT_DIR, "k12_biology_summary.csv"))
fwrite(markers_dt, file.path(OUT_DIR, "k12_top30_markers.csv"))

cat("\n=== K = 12 FULL BIOLOGY & TECHNICAL SUMMARY ===\n")
print(info_dt[, .(corner, mass, ray_genes, med_len_rel, hk_in_top100, plate_R2, best_pam50,
                  auc_LumA, auc_LumB, auc_Her2, auc_Basal, auc_Normal, rho_purity, rho_leuk, rho_tcr, normal_share, paired_tum_share)])
cat("\n=== K = 12 RPPA, MUTATIONS, ARMS, MARKERS ===\n")
for (j in seq_len(K_MAIN)) {
  r <- info_dt[j]
  cat(sprintf("%s (mass=%.3f, ray=%d, len=%.2f, plateR2=%.3f):\n  RPPA: %s\n  Muts: %s | Arms: %s\n  Markers: %s\n  Ray top: %s\n",
              r$corner, r$mass, r$ray_genes, r$med_len_rel, r$plate_R2,
              r$top_rppa, r$top_muts, r$top_arms, r$top15_markers, r$top_ray_genes))
}

# Also inspect k = 14 key differences (ERBB2 amplicon, LumA split, FDCSP) vs k = 12 and k = 9
bf9 <- load_best(9L)
bf14 <- load_best(14L)
m_9_12 <- match_corners(get_share(bf9), share12)
m_14_12 <- match_corners(get_share(bf14), share12)
cat("\n=== MATCHING k = 9 -> k = 12 ===\n")
print(m_9_12)
cat("\n=== MATCHING k = 14 -> k = 12 ===\n")
print(m_14_12)

# Check k = 14 RPPA/mutations/normals for corners 3, 6, 8, 10 (the newly split corners at k=14)
sh14 <- get_share(bf14)
fc14 <- get_fold_change(bf14$profile)
k14_extra <- rbindlist(lapply(1:14, function(j) {
  sh <- sh14[j, ]
  rppa_cors <- apply(rppa_mat, 2, function(v) safe_spearman(sh, v))
  rppa_cors <- rppa_cors[is.finite(rppa_cors)]
  top_p <- sort(rppa_cors, decreasing = TRUE)[1:min(3, length(rppa_cors))]
  mut_aucs <- sapply(DRIVER_GENES, function(g) auc_wilcox(sh, mut_mat[, g]))
  top_m <- sort(mut_aucs, decreasing = TRUE)
  top_m <- top_m[!is.na(top_m) & top_m >= 0.62]
  data.table(
    k14_corner = paste0("C", j),
    k12_match = paste0("C", m_14_12$match[j]),
    r_to_k12 = round(m_14_12$r[j], 3),
    mass = round(bf14$mass[j], 4),
    plate_R2 = round(summary(lm(rank(sh[has_plate]) ~ plate[has_plate]))$adj.r.squared, 3),
    auc_Her2 = round(auc_wilcox(sh, pam50 == "Her2"), 3),
    auc_LumA = round(auc_wilcox(sh, pam50 == "LumA"), 3),
    auc_Basal = round(auc_wilcox(sh, pam50 == "Basal"), 3),
    rho_leuk = round(cor(sh, leuk, method = "spearman", use = "complete.obs"), 3),
    top_rppa = paste(sprintf("%s(%.2f)", names(top_p), top_p), collapse = ", "),
    top_muts = paste(sprintf("%s(%.2f)", names(top_m), top_m), collapse = ", "),
    top8 = paste(names(sort(fc14[, j], decreasing = TRUE))[1:8], collapse = " ")
  )
}))
fwrite(k14_extra, file.path(OUT_DIR, "k14_vs_k12.csv"))
cat("\n=== K = 14 vs K = 12 COMPARISON ===\n")
print(k14_extra[, .(k14_corner, k12_match, r_to_k12, mass, plate_R2, auc_Her2, auc_LumA, auc_Basal, top_rppa, top_muts)])

# Readable provisional labels for plotting k = 12 (will refine after reviewing exact metrics)
CORNER_LABS <- c(
  C1  = "C1: ER+ Luminal",
  C2  = "C2: 17q/Prolif/HER2",
  C3  = "C3: Short-gene/Tech?",
  C4  = "C4: Basal-like",
  C5  = "C5: CAF / ECM",
  C6  = "C6: Immune (B/T)",
  C7  = "C7: PIP / Secretory",
  C8  = "C8: Apocrine / AR",
  C9  = "C9: Squamous Basal",
  C10 = "C10: Mammaglobin",
  C11 = "C11: CPB1 (ray=2)",
  C12 = "C12: OLFM4 / Basal-sec"
)
CORNER_COLS <- c(
  C1  = "#1F78B4", C2  = "#E31A1C", C3  = "#7F7F7F", C4  = "#6A3D9A",
  C5  = "#33A02C", C6  = "#00A087", C7  = "#A6CEE3", C8  = "#FF7F00",
  C9  = "#B15928", C10 = "#FB9A99", C11 = "#CAB2D6", C12 = "#FDBF6F"
)
PAM_COLS <- c(Basal = "#6A3D9A", Her2 = "#E31A1C", LumA = "#1F78B4", LumB = "#A6CEE3", Normal = "#33A02C")

# ---- FIGURE A: Gene Simplex 2D projections (6 dimension pairs covering dims 2..12) ----
cat("\nPlotting Gene Simplex 2D projections...\n")
gene_df <- as.data.table(gene_pts)
gene_df[, `:=`(gene = genes12, corner = paste0("C", best_ray_corner), is_ray = is_ray_gene)]
corn_g_df <- as.data.table(corners_X)
corn_g_df[, `:=`(corner = paste0("C", 1:K_MAIN), label = CORNER_LABS[paste0("C", 1:K_MAIN)])]

dim_pairs_g <- list(c(2, 3), c(4, 5), c(6, 7), c(8, 9), c(10, 11), c(11, 12))
g_plots <- lapply(dim_pairs_g, function(dp) {
  xcol <- paste0("Phi", dp[1])
  ycol <- paste0("Phi", dp[2])
  # Show labels only for corners farthest from origin in this 2D plane (top 6 by radius)
  rad <- sqrt(corn_g_df[[xcol]]^2 + corn_g_df[[ycol]]^2)
  lab_df <- corn_g_df[order(-rad)][1:6]
  ggplot() +
    geom_point(data = gene_df[is_ray == FALSE], aes(x = .data[[xcol]], y = .data[[ycol]]),
               color = "gray86", size = 0.35, alpha = 0.6) +
    geom_point(data = gene_df[is_ray == TRUE], aes(x = .data[[xcol]], y = .data[[ycol]], color = corner),
               size = 0.75, alpha = 0.85) +
    geom_segment(data = corn_g_df, aes(x = 0, y = 0, xend = .data[[xcol]], yend = .data[[ycol]], color = corner),
                 linewidth = 0.4, alpha = 0.55) +
    geom_point(data = corn_g_df, aes(x = .data[[xcol]], y = .data[[ycol]], color = corner),
               shape = 21, fill = "white", size = 2.4, stroke = 1.0) +
    geom_text(data = lab_df, aes(x = .data[[xcol]], y = .data[[ycol]], label = label, color = corner),
              size = 2.3, vjust = -0.6, fontface = "bold", check_overlap = TRUE) +
    scale_color_manual(values = CORNER_COLS, guide = "none") +
    labs(x = paste0("sigma_", dp[1], " * Phi_", dp[1]),
         y = paste0("sigma_", dp[2], " * Phi_", dp[2]),
         title = paste0("Dims ", dp[1], " vs ", dp[2]))
})
ggsave(file.path(OUT_DIR, "03_gene_simplex_k12.png"),
       wrap_plots(g_plots, ncol = 3) +
         plot_annotation(title = "TCGA-BRCA (STAR counts, Expression, k = 12): Gene simplex projections (colored = ray genes, circles = corners X)"),
       width = 13, height = 8.5, dpi = 180)

# ---- FIGURE B: Sample (Tumor) Simplex 2D projections (colored by PAM50, corners Omega) ----
cat("Plotting Sample Simplex 2D projections...\n")
samp_df <- as.data.table(samp_pts)
samp_df[, `:=`(sample = tum_ids, pam50 = ifelse(is.na(pam50), "NA", pam50),
               dom_corner = paste0("C", apply(share12, 2, which.max)))]
corn_s_df <- as.data.table(corners_Om)
corn_s_df[, `:=`(corner = paste0("C", 1:K_MAIN), label = CORNER_LABS[paste0("C", 1:K_MAIN)])]

dim_pairs_s <- list(c(2, 3), c(4, 5), c(6, 7), c(8, 9), c(10, 11), c(11, 12))
s_plots <- lapply(dim_pairs_s, function(dp) {
  xcol <- paste0("Psi", dp[1])
  ycol <- paste0("Psi", dp[2])
  rad <- sqrt(corn_s_df[[xcol]]^2 + corn_s_df[[ycol]]^2)
  lab_df <- corn_s_df[order(-rad)][1:6]
  ggplot() +
    geom_point(data = samp_df[pam50 == "NA"], aes(x = .data[[xcol]], y = .data[[ycol]]),
               color = "gray80", size = 0.8, alpha = 0.5) +
    geom_point(data = samp_df[pam50 != "NA"], aes(x = .data[[xcol]], y = .data[[ycol]], color = pam50),
               size = 0.9, alpha = 0.72) +
    geom_point(data = corn_s_df, aes(x = .data[[xcol]], y = .data[[ycol]]),
               shape = 21, fill = "white", color = "black", size = 2.4, stroke = 0.9) +
    geom_text(data = lab_df, aes(x = .data[[xcol]], y = .data[[ycol]], label = label),
              size = 2.2, vjust = -0.6, color = "black", fontface = "bold", check_overlap = TRUE) +
    scale_color_manual(values = PAM_COLS, name = "PAM50") +
    labs(x = paste0("sigma_", dp[1], " * Psi_", dp[1]),
         y = paste0("sigma_", dp[2], " * Psi_", dp[2]),
         title = paste0("Dims ", dp[1], " vs ", dp[2]))
})
ggsave(file.path(OUT_DIR, "03_sample_simplex_k12.png"),
       wrap_plots(s_plots, ncol = 3) + plot_layout(guides = "collect") +
         plot_annotation(title = "TCGA-BRCA (STAR counts, Expression, k = 12): Tumor simplex projections (colored by PAM50, circles = corners Omega)"),
       width = 13.5, height = 8.5, dpi = 180)

# ---- FIGURE C: UMAP of Gene Simplex (with corners X) and Tumor Simplex (PAM50 & dominant corner) ----
cat("Computing UMAPs of gene simplex and tumor simplex (2 threads)...\n")
set.seed(42)
# Include corners X together with genes in UMAP so corners sit in the same 2D embedding
um_gene <- umap(rbind(gene_pts, corners_X), n_neighbors = 25, min_dist = 0.3, n_threads = 2)
um_g_df <- data.table(
  U1 = um_gene[1:nrow(gene_pts), 1],
  U2 = um_gene[1:nrow(gene_pts), 2],
  corner = paste0("C", best_ray_corner),
  is_ray = is_ray_gene
)
um_gc_df <- data.table(
  U1 = um_gene[(nrow(gene_pts) + 1):nrow(um_gene), 1],
  U2 = um_gene[(nrow(gene_pts) + 1):nrow(um_gene), 2],
  corner = paste0("C", 1:K_MAIN),
  label = CORNER_LABS[paste0("C", 1:K_MAIN)]
)

set.seed(42)
um_samp <- umap(rbind(samp_pts, corners_Om), n_neighbors = 20, min_dist = 0.3, n_threads = 2)
um_s_df <- data.table(
  U1 = um_samp[1:nrow(samp_pts), 1],
  U2 = um_samp[1:nrow(samp_pts), 2],
  pam50 = ifelse(is.na(pam50), "NA", pam50),
  dom_corner = paste0("C", apply(share12, 2, which.max))
)
um_sc_df <- data.table(
  U1 = um_samp[(nrow(samp_pts) + 1):nrow(um_samp), 1],
  U2 = um_samp[(nrow(samp_pts) + 1):nrow(um_samp), 2],
  corner = paste0("C", 1:K_MAIN),
  label = CORNER_LABS[paste0("C", 1:K_MAIN)]
)

pu1 <- ggplot() +
  geom_point(data = um_g_df[is_ray == FALSE], aes(U1, U2), color = "gray87", size = 0.3, alpha = 0.5) +
  geom_point(data = um_g_df[is_ray == TRUE], aes(U1, U2, color = corner), size = 0.75, alpha = 0.85) +
  geom_point(data = um_gc_df, aes(U1, U2, color = corner), shape = 21, fill = "white", size = 3, stroke = 1.1) +
  geom_text(data = um_gc_df, aes(U1, U2, label = label), size = 2.5, vjust = -0.7, fontface = "bold", check_overlap = TRUE) +
  scale_color_manual(values = CORNER_COLS, guide = "none") +
  labs(title = "Gene simplex UMAP (14,218 genes + 12 corners X)", x = "UMAP 1", y = "UMAP 2")

pu2 <- ggplot() +
  geom_point(data = um_s_df[pam50 == "NA"], aes(U1, U2), color = "gray80", size = 0.8) +
  geom_point(data = um_s_df[pam50 != "NA"], aes(U1, U2, color = pam50), size = 1.0, alpha = 0.8) +
  geom_point(data = um_sc_df, aes(U1, U2), shape = 21, fill = "white", color = "black", size = 2.8, stroke = 1.0) +
  geom_text(data = um_sc_df, aes(U1, U2, label = corner), size = 2.5, vjust = -0.7, fontface = "bold") +
  scale_color_manual(values = PAM_COLS, name = "PAM50") +
  labs(title = "Tumor simplex UMAP (1,095 tumors + 12 corners Omega)", x = "UMAP 1", y = "UMAP 2")

pu3 <- ggplot() +
  geom_point(data = um_s_df, aes(U1, U2, color = dom_corner), size = 1.0, alpha = 0.8) +
  geom_point(data = um_sc_df, aes(U1, U2, color = corner), shape = 21, fill = "white", size = 2.8, stroke = 1.0) +
  geom_text(data = um_sc_df, aes(U1, U2, label = label), size = 2.4, vjust = -0.7, fontface = "bold", check_overlap = TRUE) +
  scale_color_manual(values = CORNER_COLS, guide = "none") +
  labs(title = "Tumor simplex UMAP (colored by dominant corner)", x = "UMAP 1", y = "UMAP 2")

ggsave(file.path(OUT_DIR, "03_umaps_k12.png"),
       pu1 | pu2 | pu3, width = 15, height = 5.2, dpi = 180)

# ---- FIGURE D: Biology summary heatmap (PAM50 AUCs, key molecular readouts, RPPA, mutations, Normal vs Tumor) ----
cat("Plotting biology heatmap...\n")
corner_order <- paste0("C", 1:K_MAIN)
info_dt[, corner := factor(corner, levels = rev(corner_order))]

pam_long <- melt(info_dt[, .(corner, LumA = auc_LumA, LumB = auc_LumB, Her2 = auc_Her2, Basal = auc_Basal, Normal = auc_Normal)],
                 id.vars = "corner", variable.name = "subtype", value.name = "AUC")
hp_pam <- ggplot(pam_long, aes(x = subtype, y = corner, fill = AUC)) +
  geom_tile(color = "white") +
  geom_text(aes(label = sprintf("%.2f", AUC)), size = 2.5) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", midpoint = 0.5, limits = c(0.15, 1.0)) +
  labs(x = NULL, y = NULL, title = "PAM50 subtype (AUC)") +
  theme(axis.text.x = element_text(angle = 35, hjust = 1))

# Selected non-RNA / molecular correlations
key_rppa <- c("ERALPHA", "PR", "HER2", "AR", "GATA3", "ECADHERIN", "COLLAGENVI", "CAVEOLIN1", "LCK", "PCNA")
key_rppa <- intersect(key_rppa, colnames(rppa_mat))
cor_rows <- rbindlist(lapply(1:K_MAIN, function(j) {
  sh <- share12[j, ]
  vals <- c(
    Purity = cor(sh, purity, method = "spearman", use = "complete.obs"),
    Leukocyte = cor(sh, leuk, method = "spearman", use = "complete.obs"),
    TCR = cor(sh, log1p(tcr_reads), method = "spearman", use = "complete.obs"),
    sapply(key_rppa, function(p) safe_spearman(sh, rppa_mat[, p]))
  )
  data.table(corner = paste0("C", j), readout = names(vals), rho = as.numeric(vals))
}))
cor_rows[, corner := factor(corner, levels = rev(corner_order))]
cor_rows[, readout := factor(readout, levels = c("Purity", "Leukocyte", "TCR", key_rppa))]
hp_cor <- ggplot(cor_rows, aes(x = readout, y = corner, fill = rho)) +
  geom_tile(color = "white") +
  geom_text(aes(label = ifelse(abs(rho) >= 0.20, sprintf("%.2f", rho), "")), size = 2.3) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", limits = c(-0.75, 0.75), oob = scales::squish) +
  labs(x = NULL, y = NULL, title = "Purity, Leukocytes, TCR & key RPPA proteins (Spearman rho)") +
  theme(axis.text.x = element_text(angle = 40, hjust = 1), axis.text.y = element_blank(), axis.ticks.y = element_blank())

# Key driver mutations AUCs
key_muts <- c("TP53", "PIK3CA", "CDH1", "GATA3", "MAP3K1")
mut_rows <- rbindlist(lapply(1:K_MAIN, function(j) {
  sh <- share12[j, ]
  data.table(corner = paste0("C", j), driver = key_muts,
             AUC = sapply(key_muts, function(g) auc_wilcox(sh, mut_mat[, g])))
}))
mut_rows[, corner := factor(corner, levels = rev(corner_order))]
hp_mut <- ggplot(mut_rows, aes(x = driver, y = corner, fill = AUC)) +
  geom_tile(color = "white") +
  geom_text(aes(label = ifelse(abs(AUC - 0.5) >= 0.10, sprintf("%.2f", AUC), "")), size = 2.3) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B2182B", midpoint = 0.5, limits = c(0.2, 0.85)) +
  labs(x = NULL, y = NULL, title = "Driver mutations (AUC)") +
  theme(axis.text.x = element_text(angle = 40, hjust = 1), axis.text.y = element_blank(), axis.ticks.y = element_blank())

# Normal vs paired tumor mean share
nt_long <- melt(info_dt[, .(corner, Tumor = paired_tum_share, Normal = normal_share)],
                id.vars = "corner", variable.name = "tissue", value.name = "mean_share")
hp_nt <- ggplot(nt_long, aes(x = mean_share, y = corner, fill = tissue)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.65) +
  scale_fill_manual(values = c(Tumor = "#4C72B0", Normal = "#55A868"), name = NULL) +
  labs(x = "Mean share (paired)", y = NULL, title = "Paired Normal vs Tumor") +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank())

ggsave(file.path(OUT_DIR, "03_biology_summary_k12.png"),
       (hp_pam | hp_cor | hp_mut | hp_nt) + plot_layout(widths = c(1.1, 2.3, 1.0, 1.0)),
       width = 15, height = 5.6, dpi = 180)

cat("Stage 3 complete.\n")
