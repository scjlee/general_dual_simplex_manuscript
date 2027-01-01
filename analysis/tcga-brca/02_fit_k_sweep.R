# Stage 2: Multi-start GDS k-sweep on TCGA-BRCA STAR raw counts (Expression sums, 99.9% distance filter).
# No split tests, no external cohorts, strictly 2 processes.
# Run with: OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-brca/02_fit_k_sweep.R

Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1")

library(data.table)
library(ggplot2)
library(patchwork)
library(parallel)
library(GeneralDualSimplex)

source("analysis/tcga-brca/brca_functions.R")
theme_set(theme_classic(base_size = 10))

OUT_DIR <- "out/tcga-brca"
FIT_DIR <- file.path(OUT_DIR, "fits_counts_expr")
dir.create(FIT_DIR, showWarnings = FALSE, recursive = TRUE)
LOG_PATH <- file.path(OUT_DIR, "k_sweep_progress.log")

N_CORES <- 2L
K_RANGE <- c(6L, 8L, 9L, 10L, 11L, 12L, 13L, 14L)
N_STARTS <- 6L
DIST_Q <- 0.999

prep <- readRDS(file.path(OUT_DIR, "prepared_brca.rds"))
cnt_tum <- prep$cnt_tum
rm(prep); gc(FALSE)

# Step 2a: Compute per-k 99.9% distance filter and projections (on 2 cores)
cat("Computing per-k 99.9% distance filter and projections...\n")
proj_cache <- file.path(OUT_DIR, "projections_counts_expr.rds")
if (file.exists(proj_cache)) {
  projs <- readRDS(proj_cache)
} else {
  proj_list <- mclapply(K_RANGE, function(k_now) {
    before <- get_gene_distances(cnt_tum, type = "expression", k = k_now)
    kept <- before[
      zero_distance <= quantile(zero_distance, DIST_Q) &
        plane_distance <= quantile(plane_distance, DIST_Q),
      name
    ]
    removed <- setdiff(before$name, kept)
    proj_obj <- project_expression(cnt_tum[kept, , drop = FALSE], type = "expression", k = max(k_now + 2L, 20L))
    after <- get_gene_distances(cnt_tum[kept, , drop = FALSE], type = "expression", k = k_now)
    samp_out <- get_sample_outliers(proj_obj, k = k_now)
    list(
      k = k_now,
      kept = kept,
      removed = removed,
      proj_obj = proj_obj,
      max_gene_part_after = max(after$largest_part),
      top_gene_after = after[which.max(largest_part), name],
      max_samp_part_after = max(samp_out$max_axis_part),
      n_samp_over25 = sum(samp_out$max_axis_part > 0.25)
    )
  }, mc.cores = N_CORES)
  projs <- setNames(proj_list, as.character(K_RANGE))
  saveRDS(projs, proj_cache)
}

# Step 2b: Multi-start coordinate_descent fits across K_RANGE (strictly 2 processes)
jobs <- CJ(k = K_RANGE, seed = seq_len(N_STARTS))
jobs[, id := sprintf("expr_cnt_k%02d_s%d", k, seed)]
paths <- file.path(FIT_DIR, paste0(jobs$id, ".rds"))
todo <- which(!file.exists(paths))

cat(sprintf("Running %d/%d fits across k = %s (%d starts each) on %d processes...\n",
            length(todo), nrow(jobs), paste(K_RANGE, collapse = ","), N_STARTS, N_CORES))

t_start <- Sys.time()
if (length(todo) > 0) {
  mclapply(todo, function(i) {
    k_now <- jobs$k[[i]]
    seed_now <- jobs$seed[[i]]
    p_entry <- projs[[as.character(k_now)]]
    fit <- fit_corners(p_entry$proj_obj$projection, k = k_now, seed = seed_now)
    fit$profile <- get_profile(fit, p_entry$proj_obj$a)
    fit$W_tilde <- NULL
    tmp <- paste0(paths[[i]], ".tmp")
    saveRDS(fit, tmp)
    file.rename(tmp, paths[[i]])
    cat(sprintf("%s  %s  %.1fs  loss=%.6f  min_mass=%.4f  kept=%d/%d\n",
                format(Sys.time(), "%H:%M:%S"), jobs$id[[i]], fit$seconds,
                fit$loss, min(fit$mass), sum(is_kept(fit)), k_now),
        file = LOG_PATH, append = TRUE)
    TRUE
  }, mc.cores = N_CORES, mc.preschedule = FALSE)
}
cat(sprintf("All fits done in %.1f s.\n", as.numeric(difftime(Sys.time(), t_start, units = "secs"))))

fits <- setNames(lapply(paths, readRDS), jobs$id)

# Step 2c: Load internal TCGA-BRCA annotations (already on disk) for quick biological tracking across k
DATA_DIR <- path.expand("data")
HNSC_DIR <- file.path(DATA_DIR, "tcga_hnsc")
BRCA_DIR <- file.path(DATA_DIR, "tcga_brca")

tum_ids <- colnames(cnt_tum)          # 16-char: TCGA-XX-XXXX-01A
tum15 <- substr(tum_ids, 1, 15)       # TCGA-XX-XXXX-01
tum12 <- substr(tum_ids, 1, 12)       # TCGA-XX-XXXX

sub_dt <- fread(file.path(HNSC_DIR, "TCGASubtype.tsv"))[cancer.type == "BRCA"]
sub_dt[, s15 := substr(pan.samplesID, 1, 15)]
sub_dt <- sub_dt[!duplicated(s15)]
pam50 <- sub_dt$Subtype_mRNA[match(tum15, sub_dt$s15)]

abs_dt <- fread(file.path(BRCA_DIR, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
abs_dt <- abs_dt[!duplicated(array)]
purity <- as.numeric(abs_dt$purity[match(tum15, abs_dt$array)])

leuk_dt <- fread(file.path(HNSC_DIR, "leuk.tsv"), header = FALSE, col.names = c("type", "aliquot", "leuk"))[type == "BRCA"]
leuk_dt[, s15 := substr(aliquot, 1, 15)]
leuk_dt <- leuk_dt[!duplicated(s15)]
leuk <- leuk_dt$leuk[match(tum15, leuk_dt$s15)]

rppa_dt <- fread(file.path(HNSC_DIR, "rppa.txt"))[TumorType == "BRCA"]
rppa_dt[, s15 := substr(SampleID, 1, 15)]
rppa_dt <- rppa_dt[!duplicated(s15)]
rppa_idx <- match(tum15, rppa_dt$s15)
er_prot <- as.numeric(rppa_dt$ERALPHA[rppa_idx])
her2_prot <- as.numeric(rppa_dt$HER2[rppa_idx])
ecad_prot <- as.numeric(rppa_dt$ECADHERIN[rppa_idx])
col6_prot <- as.numeric(rppa_dt$COLLAGENVI[rppa_idx])
lck_prot <- as.numeric(rppa_dt$LCK[rppa_idx])

# Step 2d: Summarize every k (convergence, ray counts, lost corners, biological associations)
neg_share <- function(A) sum(pmax(-A, 0)) / sum(abs(A))

k_summary <- list()
corner_rows <- list()

for (k_now in K_RANGE) {
  ids_k <- jobs[k == k_now, id]
  fits_k <- fits[ids_k]
  losses <- sapply(fits_k, `[[`, "loss")
  best_idx <- which.min(losses)
  bf <- fits_k[[best_idx]]
  kept_flags <- is_kept(bf)
  bf_share <- get_share(bf)[kept_flags, , drop = FALSE]

  # Agreement of each start with best fit (min one-to-one Spearman r across kept corners)
  min_rs <- sapply(fits_k, function(ff) {
    sh <- get_share(ff)[is_kept(ff), , drop = FALSE]
    if (nrow(sh) != nrow(bf_share)) return(NA_real_)
    min(match_corners(sh, bf_share)$r, na.rm = TRUE)
  })
  n_agree_90 <- sum(!is.na(min_rs) & min_rs >= 0.90)
  n_agree_80 <- sum(!is.na(min_rs) & min_rs >= 0.80)
  n_lost_any <- sum(sapply(fits_k, function(ff) sum(!is_kept(ff)) > 0))

  # Ray gene counts in gene simplex space (dims 2..k)
  p_entry <- projs[[as.character(k_now)]]
  proj <- p_entry$proj_obj$projection
  gene_pts <- t(proj$sigma[2:k_now] * proj$Phi[2:k_now, , drop = FALSE])
  corners_X <- bf$X[kept_flags, 2:k_now, drop = FALSE]
  rays <- count_ray(gene_pts, corners_X)

  # Marker genes
  prof_kept <- bf$profile[, kept_flags, drop = FALSE]
  fc <- get_fold_change(prof_kept)

  # Singular value ratio at k_now
  sig_ratio <- proj$sigma[k_now + 1L] / proj$sigma[k_now]

  k_summary[[as.character(k_now)]] <- data.table(
    k = k_now,
    n_genes = length(p_entry$kept),
    max_gene_part = round(p_entry$max_gene_part_after, 3),
    top_gene = p_entry$top_gene_after,
    max_samp_part = round(p_entry$max_samp_part_after, 3),
    sigma_ratio = round(sig_ratio, 4),
    best_loss = round(bf$loss, 6),
    loss_sd = round(sd(losses), 6),
    kept_best = sum(kept_flags),
    starts_with_lost = n_lost_any,
    starts_agree_90 = n_agree_90,
    starts_agree_80 = n_agree_80,
    median_min_r = round(median(min_rs, na.rm = TRUE), 3),
    min_mass = round(min(bf$mass), 4),
    neg_H = round(neg_share(bf$H_tilde), 4),
    min_ray = min(rays),
    n_ray_lt10 = sum(rays < 10),
    n_ray_lt5 = sum(rays < 5),
    rays_sorted = paste(sort(rays), collapse = ",")
  )

  for (j in seq_len(ncol(prof_kept))) {
    top_g <- names(sort(fc[, j], decreasing = TRUE))[1:8]
    sh_j <- bf_share[j, ]
    aucs <- c(
      Basal = auc_wilcox(sh_j, pam50 == "Basal"),
      Her2  = auc_wilcox(sh_j, pam50 == "Her2"),
      LumA  = auc_wilcox(sh_j, pam50 == "LumA"),
      LumB  = auc_wilcox(sh_j, pam50 == "LumB"),
      Normal = auc_wilcox(sh_j, pam50 == "Normal")
    )
    best_pam <- names(which.max(aucs))
    corner_rows[[length(corner_rows) + 1L]] <- data.table(
      k = k_now,
      corner = j,
      mass = round(bf$mass[which(kept_flags)[j]], 4),
      ray = rays[[j]],
      top_genes = paste(top_g, collapse = " "),
      best_pam50 = best_pam,
      best_pam50_auc = round(max(aucs, na.rm = TRUE), 3),
      rho_purity = round(cor(sh_j, purity, method = "spearman", use = "complete.obs"), 3),
      rho_leuk = round(cor(sh_j, leuk, method = "spearman", use = "complete.obs"), 3),
      rho_ER = round(cor(sh_j, er_prot, method = "spearman", use = "complete.obs"), 3),
      rho_HER2 = round(cor(sh_j, her2_prot, method = "spearman", use = "complete.obs"), 3),
      rho_ECAD = round(cor(sh_j, ecad_prot, method = "spearman", use = "complete.obs"), 3),
      rho_COL6 = round(cor(sh_j, col6_prot, method = "spearman", use = "complete.obs"), 3),
      rho_LCK = round(cor(sh_j, lck_prot, method = "spearman", use = "complete.obs"), 3)
    )
  }
}

sum_dt <- rbindlist(k_summary)
cor_dt <- rbindlist(corner_rows)
fwrite(sum_dt, file.path(OUT_DIR, "k_sweep_summary.csv"))
fwrite(cor_dt, file.path(OUT_DIR, "k_sweep_corners.csv"))

cat("\n=== K-SWEEP SUMMARY ===\n")
print(sum_dt[, .(k, max_gene_part, max_samp_part, sigma_ratio, kept_best, starts_agree_90, starts_agree_80, median_min_r, min_mass, min_ray, n_ray_lt10, n_ray_lt5)])

# Plot k-selection diagnostics
p1 <- ggplot(sum_dt, aes(x = k, y = starts_agree_90)) +
  geom_col(fill = "#2A78A8", width = 0.65) +
  geom_text(aes(label = paste0(starts_agree_90, "/", N_STARTS)), vjust = -0.35, size = 3) +
  scale_x_continuous(breaks = K_RANGE) + ylim(0, N_STARTS + 0.8) +
  labs(x = "k", y = "Starts agreeing (min r >= 0.90)", title = "Solver start convergence")

p2 <- ggplot(sum_dt, aes(x = k, y = min_ray)) +
  geom_hline(yintercept = 10, linetype = "dashed", color = "#B2182B") +
  geom_line(color = "#009E73") + geom_point(size = 2.2, color = "#009E73") +
  geom_text(aes(label = min_ray), vjust = -0.6, size = 3) +
  scale_x_continuous(breaks = K_RANGE) + expand_limits(y = 0) +
  labs(x = "k", y = "Smallest corner ray (genes)", title = "Minimum ray support (dashed = 10)")

p3 <- ggplot(sum_dt, aes(x = k, y = sigma_ratio)) +
  geom_line(color = "#595959") + geom_point(size = 2.2, color = "#595959") +
  scale_x_continuous(breaks = K_RANGE) +
  labs(x = "k", y = "sigma_{k+1} / sigma_k", title = "Singular-value ratio after 99.9% filter")

p4 <- ggplot(sum_dt, aes(x = k, y = max_gene_part)) +
  geom_line(color = "#D55E00") + geom_point(size = 2.2, color = "#D55E00") +
  geom_text(aes(label = top_gene), vjust = -0.6, size = 2.8) +
  scale_x_continuous(breaks = K_RANGE) + expand_limits(y = c(0, 0.7)) +
  labs(x = "k", y = "Max single-gene axis share", title = "Largest gene axis share after filter")

ggsave(file.path(OUT_DIR, "02_k_selection.png"),
       (p1 | p2) / (p3 | p4) + plot_annotation(title = "TCGA-BRCA (STAR counts, Expression sums): k-selection diagnostics"),
       width = 9.5, height = 7.2, dpi = 180)

cat("Stage 2 complete.\n")
