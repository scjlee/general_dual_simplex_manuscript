# TPM without the housekeeping list of Kleverov et al.: Expression sums, tumors alone, k = 12 and 13. Run from the repository root.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/33_no_housekeeping.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue

DATA_DIR <- path.expand("data")
REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/fits/no-housekeeping"  # delete `fits` in this folder to refit
MAIN_DIR <- "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits"
QC_PATH <- "out/tcga-hnsc/fits/normal-and-QC/qc.csv"
HK_PATH <- file.path(DATA_DIR, "kleverov2026", "paper_repo", "data", "gene_annotation_lists", "HK.txt")
N_CORES <- 4
N_STARTS <- 8
N_MARKERS <- 100
GENE_QUANTILE <- 0.999
CORNERS <- c("basal edge", "HPV", "keratinizing", "technical", "immune", "S100A7", "fibroblast", "NRF2", "late epidermal", "gland", "mucosal", "muscle")
source("analysis/tcga-hnsc/shared/hnsc_functions.R")


# Functions
within_filter <- function(x, k) {  # 99.9% distance filter, as in 261226_TCGA-HNSC_k-9-13.Rmd
  projection <- project_expression(x, type = "expression", k = k)$projection
  scaling <- ScaleDSO(x, type = "expression", max_iterations = 5000L, tolerance = 1e-8)
  Z <- as.matrix(scaling$scale(x)) %>%
    `/`(sqrt(projection$r)) %>%
    sweep(MARGIN = 2, STATS = sqrt(projection$c), FUN = `/`)
  zero <- colSums((projection$sigma[2:k] * projection$Phi[2:k, ])^2)
  plane <- sqrt(pmax(rowSums(Z^2) / projection$r - 1 - zero, 0))
  rownames(x)[sqrt(zero) <= quantile(sqrt(zero), GENE_QUANTILE) & plane <= quantile(plane, GENE_QUANTILE)]
}
get_auc <- function(x, positive) {
  known <- !is.na(positive)
  r <- rank(x[known])
  positive <- positive[known]
  (mean(r[positive]) - (sum(positive) + 1) / 2) / sum(!positive)
}
get_plate_R2 <- function(y, plate) {
  ok <- plate %in% names(which(table(plate) >= 8))
  summary(lm(rank(y[ok]) ~ plate[ok]))$adj.r.squared
}
spearman <- \(y, z) cor(y, z, method = "spearman", use = "complete.obs")


# Data
housekeeping <- scan(HK_PATH, what = "", quiet = T)
regex_genes <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
qc_dt <- fread(QC_PATH)
tpm <- readRDS(file.path(DATA_DIR, "kleverov2026", "large", "x", "HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
tumors <- qc_dt[type == "tumour", sample] %>% intersect(colnames(tpm), .)
tpm <- tpm[regex_genes, tumors]
is_hk <- regex_genes %in% housekeeping
hk_part <- colSums(tpm[is_hk, ]) / colSums(tpm)
cat("Genes", length(regex_genes), "| on the list", sum(is_hk), "| their part of TPM: median", round(median(hk_part), 3), "range", round(range(hk_part), 3), "\n")


# Fits
gene_sets <- mclapply(setNames(12:13, c("k-12", "k-13")), \(k) within_filter(tpm[!is_hk, ], k), mc.cores = 2)
inputs <- mclapply(gene_sets, \(g) project_expression(tpm[g, ], type = "expression", k = 20), mc.cores = 2)
jobs <- CJ(condition = names(gene_sets), seed = 1:N_STARTS, sorted = F)
jobs[["k"]] <- as.integer(sub("k-", "", jobs$condition))
jobs[["id"]] <- jobs[, paste(condition, seed, sep = "_")]
run_one <- function(i) {
  input <- inputs[[jobs$condition[[i]]]]
  fit <- fit_corners(input$projection, jobs$k[[i]], jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, input$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- tumors
  fit
}
fits <- run_jobs(jobs, run_one, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES) %>%
  setNames(jobs$id)


# Comparison with the main fits
solutions <- list()
for (k in 12:13) {
  solutions[[f("k-{k} all genes")]] <- lapply(f("{MAIN_DIR}/{k}_0_1_{1:N_STARTS}.rds"), readRDS)
  solutions[[f("k-{k} no housekeeping")]] <- unname(fits[paste0("k-", k, "_", 1:N_STARTS)])
}
for (n in names(solutions)) for (i in 1:N_STARTS) colnames(solutions[[n]][[i]]$H_tilde) <- tumors
genes <- Reduce(intersect, lapply(solutions, \(x) rownames(x[[1]]$profile)))
get_log <- \(fit) centred_log(fit$profile[genes, is_kept(fit)])
kept_share <- \(fit) get_share(fit)[is_kept(fit), ]
base <- best_fit(solutions[["k-12 all genes"]])
base_log <- get_log(base)
base_share <- kept_share(base)
rownames(base_log) <- rownames(base_share) <- CORNERS
e <- fread("out/tcga-hnsc/former-figure5/tcga.csv")[match(tumors, tumour)]
qc <- qc_dt[match(tumors, sample)]

corner_dt <- lapply(names(solutions), function(n) {
  fit <- best_fit(solutions[[n]])
  share <- kept_share(fit)
  positive <- pmax(share, 0)
  m <- match_corners(base_log, get_log(fit), method = "pearson")
  named <- match(seq_len(nrow(share)), m$match)
  share_rho <- cor(t(share), t(base_share), method = "spearman")
  fold_change <- get_fold_change(fit$profile[, is_kept(fit)])
  markers <- lapply(seq_len(nrow(share)), \(j) names(sort(fold_change[, j], decreasing = T))[1:N_MARKERS])
  data.table(
    condition = sub(" .*", "", n), input = sub("^\\S+ ", "", n), corner = which(is_kept(fit)),
    programme = CORNERS[named], r_profile = m$r[named],
    rho_share = share_rho[cbind(seq_along(named), named)],
    nearest_share = CORNERS[max.col(share_rho)], rho_nearest = apply(share_rho, 1, max), rho_technical = share_rho[, "technical"],
    mass = fit$mass[is_kept(fit)],
    starts = rowSums(sapply(solutions[[n]], \(y) apply(cor(t(get_log(fit)), t(get_log(y))), 1, max)) >= 0.8),
    largest_sample = apply(positive, 1, max) / rowSums(positive),
    reads = apply(share, 1, spearman, qc$reads), RIN = apply(share, 1, spearman, qc$RIN), plate_R2 = apply(share, 1, get_plate_R2, qc$plate),
    HPV_auc = apply(share, 1, get_auc, e$hpv), NRF2_auc = apply(share, 1, get_auc, e$nrf2), TCR = apply(share, 1, spearman, e$tcr),
    hk_markers = sapply(markers, \(x) sum(x %in% housekeeping)),
    markers = sapply(markers, \(x) paste(x[1:12], collapse = " "))
  )
}) %>% rbindlist()
fwrite(corner_dt, file.path(REPORT_DIR, "no_housekeeping_corners.csv"))
summary_dt <- lapply(names(solutions), function(n) {
  fit <- best_fit(solutions[[n]])
  data.table(solution = n, genes = nrow(fit$profile), kept = sum(is_kept(fit)),
    starts_agreeing = sum(sapply(solutions[[n]], \(y) min(fcoalesce(match_corners(kept_share(fit), kept_share(y))$r, 0))) > 0.95), link_error = max(fit$link_error))
}) %>% rbindlist()
fwrite(summary_dt, file.path(REPORT_DIR, "no_housekeeping_summary.csv"))

options(width = 250)
for (n in names(inputs)) {
  P <- inputs[[n]]$projection
  k <- as.integer(sub("k-", "", n))
  cat(n, "sigma", round(P$sigma[1:16], 3), "| largest axis part of one tumor", round(max(sweep(P$Psi[2:k, ]^2, 2, P$c, "*")), 2), "\n")
  cat("  removed by the distance filter:", setdiff(regex_genes[!is_hk], gene_sets[[n]]), "\n")
}
# was the distance filter needed? largest part of one axis held by one gene and by one tumor, before and after it
for (k in 12:13) {
  for (step in c("before", "after")) {
    g <- if (step == "before") regex_genes[!is_hk] else gene_sets[[paste0("k-", k)]]
    P <- project_expression(tpm[g, ], type = "expression", k = 20)$projection
    gene_part <- sweep(P$Phi[2:k, ]^2, 2, P$r, "*")
    tumor_part <- sweep(P$Psi[2:k, ]^2, 2, P$c, "*")
    top <- apply(gene_part, 1, which.max)
    cat("k", k, step, "| axis sums", round(range(rowSums(gene_part)), 2), "| gene part", round(apply(gene_part, 1, max), 2), "| tumor part", round(apply(tumor_part, 1, max), 2), "\n   top genes", rownames(tpm[g, ])[top], "\n")
  }
}
print(summary_dt)
rounded <- corner_dt[, lapply(.SD, \(x) if (is.double(x)) round(x, 3) else x)]
for (n in unique(rounded$condition)) for (i in unique(rounded$input)) print(rounded[condition == n & input == i, -c("condition", "input")])
