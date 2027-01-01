# Stage 1: Prepare TCGA-BRCA matrices, inspect gene/sample filters, spectra, and benchmark timing.
# Run with: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-brca/01_prepare_and_rank.R

Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")

library(data.table)
library(ggplot2)
library(patchwork)
library(parallel)
library(GeneralDualSimplex)

source("analysis/tcga-brca/brca_functions.R")
theme_set(theme_classic(base_size = 10))

DATA_DIR <- path.expand("data")
BRCA_DIR <- file.path(DATA_DIR, "tcga_brca")
OUT_DIR <- "out/tcga-brca"
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)

N_CORES <- 2L
K_MAX <- 25L
K_DIST <- c(6L, 8L, 10L, 12L, 14L, 16L)

# Record provenance
gds_ver <- as.character(packageVersion("GeneralDualSimplex"))
gds_commit <- trimws(system("git -C ../general_dual_simplex rev-parse HEAD", intern = TRUE))
gds_status <- paste(system("git -C ../general_dual_simplex status --porcelain R src", intern = TRUE), collapse = "; ")
ms_commit <- trimws(system("git rev-parse HEAD", intern = TRUE))
sha_txt <- readLines(file.path(BRCA_DIR, "SHA256SUMS.txt"))
writeLines(c(
  paste("date:", Sys.time()),
  paste("GeneralDualSimplex_version:", gds_ver),
  paste("GeneralDualSimplex_commit:", gds_commit),
  paste("GeneralDualSimplex_status:", ifelse(nchar(gds_status) == 0, "clean", gds_status)),
  paste("manuscript_HEAD:", ms_commit),
  "data_SHA256SUMS:",
  sha_txt
), file.path(OUT_DIR, "provenance.txt"))

cat("Loading probe map and coding gene list...\n")
pmap <- fread(file.path(BRCA_DIR, "gencode.v36.annotation.gtf.gene.probemap"))
coding_list <- unique(scan(
  file.path(DATA_DIR, "kleverov2026", "paper_repo", "data", "gene_annotation_lists", "CODING_ENSEMBL.txt"),
  what = "", quiet = TRUE
))

read_xena_linear <- function(path, is_counts = FALSE) {
  dt <- fread(cmd = paste("zcat", shQuote(path)))
  ids <- dt[[1]]
  mtx <- as.matrix(dt[, -1])
  rm(dt); gc(FALSE)
  mtx <- 2^mtx - 1
  if (is_counts) mtx <- round(mtx)
  mtx[mtx < 0] <- 0
  sym <- pmap$gene[match(ids, pmap$id)]
  # If a gene symbol maps to multiple Ensembl IDs, keep the one with highest mean expression
  ok <- !is.na(sym) & nzchar(sym)
  mtx <- mtx[ok, , drop = FALSE]
  sym <- sym[ok]
  if (anyDuplicated(sym)) {
    ord <- order(rowMeans(mtx), decreasing = TRUE)
    mtx <- mtx[ord, , drop = FALSE]
    sym <- sym[ord]
    keep <- !duplicated(sym)
    mtx <- mtx[keep, , drop = FALSE]
    sym <- sym[keep]
  }
  rownames(mtx) <- sym
  mtx
}

cat("Reading STAR TPM and STAR counts...\n")
tpm_all <- read_xena_linear(file.path(BRCA_DIR, "TCGA-BRCA.star_tpm.tsv.gz"), is_counts = FALSE)
cnt_all <- read_xena_linear(file.path(BRCA_DIR, "TCGA-BRCA.star_counts.tsv.gz"), is_counts = TRUE)

common_genes <- intersect(rownames(tpm_all), rownames(cnt_all))
common_samples <- intersect(colnames(tpm_all), colnames(cnt_all))
tpm_all <- tpm_all[common_genes, common_samples]
cnt_all <- cnt_all[common_genes, common_samples]

sample_type <- substr(common_samples, 14, 15)
patient_id <- substr(common_samples, 1, 12)
cat("Sample types:\n")
print(table(sample_type))

# Deduplicate primary tumors (01) by patient, preferring 01A over 01B
prim_idx <- which(sample_type == "01")
prim_samples_raw <- common_samples[prim_idx]
prim_patients <- substr(prim_samples_raw, 1, 12)
dup_pts <- unique(prim_patients[duplicated(prim_patients)])
cat("Duplicate primary patients:", length(dup_pts), "\n")
if (length(dup_pts) > 0) {
  # Sort so 01A precedes 01B, then take first per patient
  ord <- order(prim_samples_raw)
  prim_samples_raw <- prim_samples_raw[ord]
  prim_samples <- prim_samples_raw[!duplicated(substr(prim_samples_raw, 1, 12))]
} else {
  prim_samples <- prim_samples_raw
}
norm_samples <- common_samples[sample_type == "11"]
cat("Primary unique tumors:", length(prim_samples), "| Matched normals:", length(norm_samples), "\n")

# Gene filtering matching HNSC protocol (261226_gene-filters_dream-and-tcga.md)
coding_present <- intersect(coding_list, rownames(tpm_all))
expressed_genes <- coding_present[rowMeans(tpm_all[coding_present, prim_samples] >= 1) >= 0.1]
regex_genes <- gene_regex_filter(expressed_genes)
regex_removed <- gene_regex_filter(expressed_genes, invert = FALSE)

cat(sprintf(
  "Gene counts: total=%d | coding=%d | expressed(TPM>=1 in >=10%% tumors)=%d | after regex=%d (removed %d)\n",
  nrow(tpm_all), length(coding_present), length(expressed_genes), length(regex_genes), length(regex_removed)
))

tpm_tum <- tpm_all[regex_genes, prim_samples]
cnt_tum <- cnt_all[regex_genes, prim_samples]
tpm_norm <- tpm_all[regex_genes, norm_samples]
cnt_norm <- cnt_all[regex_genes, norm_samples]

# Top abundant genes check (TPM vs Counts)
top_tpm <- sort(rowSums(tpm_tum) / sum(tpm_tum), decreasing = TRUE)[1:20]
top_cnt <- sort(rowSums(cnt_tum) / sum(cnt_tum), decreasing = TRUE)[1:20]
top_abund <- data.table(
  rank = 1:20,
  tpm_gene = names(top_tpm), tpm_pct = 100 * as.numeric(top_tpm),
  cnt_gene = names(top_cnt), cnt_pct = 100 * as.numeric(top_cnt)
)
fwrite(top_abund, file.path(OUT_DIR, "top_abundant_genes.csv"))
cat("\nTop 15 abundant genes (% of total matrix sum after regex filter):\n")
print(top_abund[1:15], digits = 3)

# Save prepared matrices
saveRDS(list(
  tpm_tum = tpm_tum, cnt_tum = cnt_tum,
  tpm_norm = tpm_norm, cnt_norm = cnt_norm,
  coding_present = coding_present,
  expressed_genes = expressed_genes,
  regex_genes = regex_genes,
  regex_removed = regex_removed
), file.path(OUT_DIR, "prepared_brca.rds"))

# Spectra on regex_genes: TPM vs Raw Counts, Expression vs Uniform vs Unscaled
cat("\nComputing SVD spectra (k = 2..25) on TPM and Raw Counts...\n")
get_unscaled_spectrum <- function(mtx) {
  d <- sqrt(svd(crossprod(mtx), nu = 0, nv = 0)$d)
  d <- d / d[[1]]
  data.table(i = 2:K_MAX, sigma = d[2:K_MAX], normalized = d[2:K_MAX] / sum(d[-1]^2))
}
get_scaled_spectrum <- function(mtx, type) {
  x <- project_expression(mtx, type = type, k = K_MAX)
  data.table(i = 2:K_MAX, sigma = x$projection$sigma[2:K_MAX], normalized = x$projection$sigma[2:K_MAX] / x$inertia)
}

spec_jobs <- list(
  list(unit = "TPM", sums = "Unscaled"),
  list(unit = "TPM", sums = "Uniform"),
  list(unit = "TPM", sums = "Expression"),
  list(unit = "Counts", sums = "Unscaled"),
  list(unit = "Counts", sums = "Uniform"),
  list(unit = "Counts", sums = "Expression")
)

spec_list <- mclapply(spec_jobs, function(j) {
  m <- if (j$unit == "TPM") tpm_tum else cnt_tum
  dt <- if (j$sums == "Unscaled") get_unscaled_spectrum(m) else get_scaled_spectrum(m, tolower(j$sums))
  dt[, `:=`(unit = j$unit, sums = j$sums)]
  dt
}, mc.cores = N_CORES)
spectrum_dt <- rbindlist(spec_list)
fwrite(spectrum_dt, file.path(OUT_DIR, "spectrum_regex.csv"))

# Sample outlier check on TPM and Counts (Expression & Uniform, k = 15)
cat("\nChecking sample outliers (k = 15)...\n")
outlier_summary <- rbindlist(mclapply(
  list(
    list(unit = "TPM", sums = "expression"),
    list(unit = "TPM", sums = "uniform"),
    list(unit = "Counts", sums = "expression"),
    list(unit = "Counts", sums = "uniform")
  ),
  function(j) {
    m <- if (j$unit == "TPM") tpm_tum else cnt_tum
    p <- project_expression(m, type = j$sums, k = 15L)
    out <- get_sample_outliers(p, k = 15L)
    out[, `:=`(unit = j$unit, sums = j$sums)]
    out[1:15]
  }, mc.cores = N_CORES
))
fwrite(outlier_summary, file.path(OUT_DIR, "sample_outliers_top15.csv"))
cat("Samples holding >25% of an axis (k=15, before gene distance filter):\n")
print(outlier_summary[max_axis_part > 0.25])

# Gene distance diagnostics (99.9% filter) across K_DIST on TPM (Expression) and Counts (Expression)
cat("\nComputing gene distances and 99.9% filter across k = 6..16 (Expression sums)...\n")
dist_jobs <- CJ(unit = c("TPM", "Counts"), k = K_DIST)
dist_res <- mclapply(seq_len(nrow(dist_jobs)), function(idx) {
  u <- dist_jobs$unit[[idx]]
  k_now <- dist_jobs$k[[idx]]
  m <- if (u == "TPM") tpm_tum else cnt_tum
  before <- get_gene_distances(m, type = "expression", k = k_now)
  q_zero <- quantile(before$zero_distance, 0.999)
  q_plane <- quantile(before$plane_distance, 0.999)
  kept <- before[zero_distance <= q_zero & plane_distance <= q_plane, name]
  rem <- setdiff(before$name, kept)
  after <- get_gene_distances(m[kept, ], type = "expression", k = k_now)
  p_after <- project_expression(m[kept, ], type = "expression", k = max(k_now, 20L))
  samp_out <- get_sample_outliers(p_after, k = k_now)
  list(
    unit = u, k = k_now,
    before = before[, `:=`(unit = u, k = k_now, removed = !(name %in% kept))],
    after = after[, `:=`(unit = u, k = k_now)],
    removed = rem,
    n_kept = length(kept),
    max_gene_part_before = max(before$largest_part),
    max_gene_part_after = max(after$largest_part),
    max_samp_part_after = max(samp_out$max_axis_part),
    n_samp_over25 = sum(samp_out$max_axis_part > 0.25),
    sigma_after = p_after$projection$sigma[2:20],
    inertia_after = p_after$inertia
  )
}, mc.cores = N_CORES)

dist_summary <- rbindlist(lapply(dist_res, function(r) {
  data.table(
    unit = r$unit, k = r$k, n_kept = r$n_kept, n_removed = length(r$removed),
    max_gene_part_before = r$max_gene_part_before,
    max_gene_part_after = r$max_gene_part_after,
    max_samp_part_after = r$max_samp_part_after,
    n_samp_over25 = r$n_samp_over25,
    removed_genes = paste(sort(r$removed), collapse = " ")
  )
}))
fwrite(dist_summary, file.path(OUT_DIR, "distance_filter_summary.csv"))
cat("\nDistance filter summary (99.9%):\n")
print(dist_summary[, .(unit, k, n_kept, n_removed, max_gene_part_before = round(max_gene_part_before, 3),
                       max_gene_part_after = round(max_gene_part_after, 3),
                       max_samp_part_after = round(max_samp_part_after, 3), n_samp_over25)])

# Spectrum AFTER 99.9% distance filter (at k = 12 filter) for TPM and Counts
spec_after <- rbindlist(lapply(dist_res, function(r) {
  if (r$k != 12L) return(NULL)
  data.table(unit = r$unit, i = 2:20, sigma = r$sigma_after, normalized = r$sigma_after / r$inertia_after)
}))
fwrite(spec_after, file.path(OUT_DIR, "spectrum_after_dist12.csv"))

# Plot 1: Scree & Ratio plots (regex_genes + post-distance filter)
SUM_COLORS <- c("Unscaled" = "#595959", "Uniform" = "#D55E00", "Expression" = "#009E73")
spectrum_dt[, sums := factor(sums, levels = names(SUM_COLORS))]
ratio_dt <- spectrum_dt[, .(k = i[-.N], ratio = sigma[-1] / sigma[-.N]), by = .(unit, sums)]

p_scree <- ggplot(spectrum_dt, aes(x = i, y = normalized, color = sums)) +
  geom_line() + geom_point(size = 1.4) +
  facet_wrap(~unit, scales = "free_y") +
  scale_color_manual(values = SUM_COLORS) +
  scale_x_continuous(breaks = seq(2, K_MAX, 2)) +
  expand_limits(y = 0) +
  labs(x = "Dimension i", y = "Normalized singular value", color = NULL,
       title = "TCGA-BRCA (1,095 primary tumors): SVD spectrum on expressed coding regex-filtered genes")

p_ratio <- ggplot(ratio_dt, aes(x = k, y = ratio, color = sums)) +
  geom_line() + geom_point(size = 1.4) +
  facet_wrap(~unit) +
  scale_color_manual(values = SUM_COLORS) +
  scale_x_continuous(breaks = seq(2, K_MAX, 2)) +
  labs(x = "k", y = "sigma_{k+1} / sigma_k", color = NULL,
       title = "Adjacent singular-value ratio (drops mark candidate ranks)")

spec_after_ratio <- spec_after[, .(k = i[-.N], ratio = sigma[-1] / sigma[-.N]), by = unit]
p_after <- ggplot(spec_after, aes(x = i, y = normalized, color = unit)) +
  geom_line() + geom_point(size = 1.5) +
  scale_x_continuous(breaks = seq(2, 20, 2)) + expand_limits(y = 0) +
  labs(x = "Dimension i", y = "Normalized singular value", color = NULL,
       title = "Expression sums AFTER 99.9% distance filter (at k=12)")
p_after_r <- ggplot(spec_after_ratio, aes(x = k, y = ratio, color = unit)) +
  geom_line() + geom_point(size = 1.5) +
  scale_x_continuous(breaks = seq(2, 20, 2)) +
  labs(x = "k", y = "sigma_{k+1} / sigma_k", color = NULL,
       title = "Adjacent ratio AFTER 99.9% distance filter")

ggsave(file.path(OUT_DIR, "01_scree_and_ratios.png"),
       (p_scree / p_ratio / (p_after | p_after_r)) + plot_layout(heights = c(1, 1, 0.9)),
       width = 10, height = 10.5, dpi = 180)

# Plot 2: Distance-to-zero vs distance-to-plane (TPM & Counts, before/after 99.9% filter at k = 8, 10, 12, 14)
before_all <- rbindlist(lapply(dist_res, `[[`, "before"))
after_all <- rbindlist(lapply(dist_res, `[[`, "after"))

for (u in c("TPM", "Counts")) {
  sub_b <- before_all[unit == u & k %in% c(8L, 10L, 12L, 14L)]
  sub_b[, k_lab := factor(paste("k =", k), levels = paste("k =", c(8L, 10L, 12L, 14L)))]
  rem_b <- sub_b[removed == TRUE]
  top_b <- sub_b[order(-largest_part), head(.SD, 6), by = k_lab]

  p_b <- ggplot(sub_b, aes(x = plane_distance, y = zero_distance)) +
    geom_point(size = 0.4, color = "gray80") +
    geom_point(data = rem_b, size = 1.0, color = "#B2182B") +
    geom_text(data = top_b, aes(label = name), size = 2.6, hjust = -0.1, color = "#B2182B", check_overlap = TRUE) +
    facet_wrap(~k_lab) + scale_x_log10() + scale_y_log10() +
    labs(x = "Distance to k-plane", y = "Distance to zero (dims 2..k)",
         title = paste0("TCGA-BRCA (", u, ", Expression): BEFORE 99.9% filter (red = removed)"))

  sub_a <- after_all[unit == u & k %in% c(8L, 10L, 12L, 14L)]
  sub_a[, k_lab := factor(paste("k =", k), levels = paste("k =", c(8L, 10L, 12L, 14L)))]
  top_a <- sub_a[order(-largest_part), head(.SD, 6), by = k_lab]

  p_a <- ggplot(sub_a, aes(x = plane_distance, y = zero_distance)) +
    geom_point(size = 0.4, color = "gray80") +
    geom_point(data = top_a, size = 1.2, color = "#E66101") +
    geom_text(data = top_a, aes(label = name), size = 2.6, hjust = -0.1, color = "#E66101", check_overlap = TRUE) +
    facet_wrap(~k_lab) + scale_x_log10() + scale_y_log10() +
    labs(x = "Distance to k-plane", y = "Distance to zero (dims 2..k)",
         title = paste0("TCGA-BRCA (", u, ", Expression): AFTER 99.9% filter (orange = top 6 largest_part)"))

  ggsave(file.path(OUT_DIR, paste0("01_distances_", tolower(u), ".png")),
         p_b / p_a, width = 10, height = 11, dpi = 180)
}

# Benchmark 1 fit at k = 10 on TPM (Expression, 99.9% filter)
cat("\nBenchmarking one coordinate_descent fit at k = 10 (TPM, Expression)...\n")
genes_k10 <- setdiff(regex_genes, dist_res[[which(dist_jobs$unit == "TPM" & dist_jobs$k == 10L)]]$removed)
proj_k10 <- project_expression(tpm_tum[genes_k10, ], type = "expression", k = 10L)
bench_fit <- fit_corners(proj_k10$projection, k = 10L, seed = 1L)
cat(sprintf(
  "Benchmark k=10 fit: %.1f s | iter=%d (%s) | loss=%.6f | link_err=%.2e | min_mass=%.4f | kept=%d/%d\n",
  bench_fit$seconds, bench_fit$iterations, bench_fit$stop_reason,
  bench_fit$loss, bench_fit$link_error, min(bench_fit$mass), sum(is_kept(bench_fit)), 10L
))
cat("Stage 1 complete.\n")
