# Counts instead of TPM: Expression sums, k = 12 and 13, tumours alone and with normals. Run from the repository root.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/29_counts.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue

DATA_DIR <- path.expand("data")
REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/fits/counts"  # delete `fits` in this folder to refit
TUMOUR_DIR <- "out/tcga-hnsc/fits/tumor_q99.9_empirical/fits"
NORMAL_DIR <- "out/tcga-hnsc/fits/normal-and-QC"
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
tpm <- readRDS(file.path(DATA_DIR, "kleverov2026", "large", "x", "HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), )
regex_genes <- rownames(readRDS("out/tcga-hnsc/fits/informative-genes/fits/informative_Expression_0_1_12_1.rds")$profile)
qc_dt <- fread(file.path(NORMAL_DIR, "qc.csv"))
tumours <- qc_dt[type == "tumour", sample] %>% intersect(colnames(tpm), .)
normals <- qc_dt[type == "normal", sample] %>% intersect(colnames(tpm), .)
samples <- c(tumours, normals)
tpm <- tpm[regex_genes, samples]

counts <- read_matrix(file.path(DATA_DIR, "tcga_hnsc", "TCGA-HNSC.star_counts.tsv.gz"))  # log2(count + 1)
probe <- fread(file.path(DATA_DIR, "tcga_hnsc", "gencode.v36.annotation.gtf.gene.probemap"))
symbols <- probe[match(rownames(counts), id), gene]
counts <- round(2^counts[match(regex_genes, symbols), substr(samples, 1, 16)] - 1)
dimnames(counts) <- list(regex_genes, samples)

ratio <- counts / tpm
ratio[!is.finite(ratio) | ratio == 0] <- NA
gene_length <- sweep(ratio, 2, matrixStats::colMedians(ratio, na.rm = T), "/") %>%
  matrixStats::rowMedians(na.rm = T) %>%
  setNames(regex_genes)  # relative


# Genes
tumour_genes <- mclapply(setNames(nm = 12:13), \(k) within_filter(counts[, tumours], k), mc.cores = 2)
normal_genes <- mclapply(setNames(nm = 12:13), \(k) intersect(tumour_genes[["12"]], within_filter(counts[, samples], k)), mc.cores = 2)
conditions <- list(
  "tumours-k-12" = list(k = 12, genes = tumour_genes[["12"]], samples = tumours, tpm = f("{TUMOUR_DIR}/12_0_1_{1:N_STARTS}.rds")),
  "tumours-k-13" = list(k = 13, genes = tumour_genes[["13"]], samples = tumours, tpm = f("{TUMOUR_DIR}/13_0_1_{1:N_STARTS}.rds")),
  "normals-k-12" = list(k = 12, genes = normal_genes[["12"]], samples = samples, tpm = f("{NORMAL_DIR}/fits/normals-k-12_{1:N_STARTS}.rds")),
  "normals-k-13" = list(k = 13, genes = normal_genes[["13"]], samples = samples, tpm = f("{NORMAL_DIR}/fits/normals-k-13_{1:N_STARTS}.rds"))
)


# Fits
inputs <- mclapply(conditions, \(x) project_expression(counts[x$genes, x$samples], type = "expression", k = 20), mc.cores = N_CORES)
jobs <- CJ(condition = names(conditions), seed = 1:N_STARTS, sorted = F)
jobs[["id"]] <- jobs[, paste(condition, seed, sep = "_")]
run_one <- function(i) {
  name <- jobs$condition[[i]]
  fit <- fit_corners(inputs[[name]]$projection, conditions[[name]]$k, jobs$seed[[i]])
  fit[["profile"]] <- get_profile(fit, inputs[[name]]$a)
  fit[["W_tilde"]] <- NULL
  colnames(fit$H_tilde) <- conditions[[name]]$samples
  fit
}
fits <- run_jobs(jobs, run_one, file.path(OUT_DIR, "fits"), file.path(OUT_DIR, "progress.log"), N_CORES) %>%
  setNames(jobs$id)


# Comparison with TPM
extra <- fread("out/tcga-hnsc/former-figure5/tcga.csv")
kept_share <- \(fit) get_share(fit)[is_kept(fit), ]
to_tpm <- function(fit) {  # corner profiles of counts in TPM units
  profile <- fit$profile / gene_length[rownames(fit$profile)]
  sweep(profile, 2, colSums(profile), "/")
}
base <- best_fit(lapply(f("{TUMOUR_DIR}/12_0_1_{1:N_STARTS}.rds"), readRDS))

summarise <- function(name, unit) {
  x <- conditions[[name]]
  all_starts <- if (unit == "TPM") lapply(x$tpm, readRDS) else fits[jobs[condition == name, id]]
  all_starts <- lapply(all_starts, function(fit) {
    colnames(fit$H_tilde) <- x$samples
    fit
  })
  fit <- best_fit(all_starts)
  if (unit == "counts") fit[["profile"]] <- to_tpm(fit)
  kept <- which(is_kept(fit))
  agreeing <- sapply(all_starts, \(y) min(fcoalesce(match_corners(kept_share(fit), kept_share(y))$r, 0)))
  list("fit" = fit, "kept" = kept, "agreeing" = sum(agreeing > 0.95))
}
get_log <- function(s, genes) centred_log(s$fit$profile[genes, s$kept])

result <- lapply(names(conditions), function(name) {
  both <- lapply(c("TPM" = "TPM", "counts" = "counts"), \(unit) summarise(name, unit))
  genes <- Reduce(intersect, list(rownames(both$TPM$fit$profile), rownames(both$counts$fit$profile), rownames(base$profile)))
  base_log <- centred_log(base$profile[genes, ])
  matched <- match_corners(get_log(both$TPM, genes), get_log(both$counts, genes), method = "pearson")
  corners <- lapply(names(both), function(unit) {
    s <- both[[unit]]
    named <- match_corners(base_log, get_log(s, genes), method = "pearson")
    share <- get_share(s$fit)[s$kept, ]
    positive <- pmax(share, 0)
    fold_change <- get_fold_change(s$fit$profile[, s$kept])
    markers <- lapply(seq_along(s$kept), \(j) names(sort(fold_change[, j], decreasing = T))[1:N_MARKERS])
    own <- share[, tumours]
    qc <- qc_dt[match(tumours, sample)]
    e <- extra[match(tumours, tumour)]
    data.table(
      condition = name, unit = unit, corner = s$kept,
      programme = CORNERS[match(seq_along(s$kept), named$match)],
      r_programme = named$r[match(seq_along(s$kept), named$match)],
      partner = if (unit == "TPM") both$counts$kept[matched$match] else both$TPM$kept[match(seq_along(s$kept), matched$match)],
      r_partner = if (unit == "TPM") matched$r else matched$r[match(seq_along(s$kept), matched$match)],
      mass = s$fit$mass[s$kept],
      largest_sample = apply(positive, 1, max) / rowSums(positive),
      normal_part = rowSums(positive[, colnames(share) %in% normals, drop = F]) / rowSums(positive),
      reads = apply(own, 1, spearman, qc$reads), RIN = apply(own, 1, spearman, qc$RIN), plate_R2 = apply(own, 1, get_plate_R2, qc$plate),
      HPV_auc = apply(own, 1, get_auc, e$hpv), NRF2_auc = apply(own, 1, get_auc, e$nrf2), TCR = apply(own, 1, spearman, e$tcr),
      marker_length = sapply(markers, \(m) median(gene_length[m])),
      markers = sapply(markers, \(m) paste(m[1:8], collapse = " "))
    )
  }) %>% rbindlist()
  # correlation of the shares of partners over the tumours
  tpm_share <- get_share(both$TPM$fit); count_share <- get_share(both$counts$fit)
  corners[["share_r"]] <- mapply(\(u, i, j) if (is.na(j)) NA else if (u == "TPM") spearman(tpm_share[i, tumours], count_share[j, tumours]) else spearman(count_share[i, tumours], tpm_share[j, tumours]), corners$unit, corners$corner, corners$partner)
  list(
    "corners" = corners,
    "summary" = data.table(condition = name, unit = names(both), genes = sapply(both, \(s) nrow(s$fit$profile)), kept = sapply(both, \(s) length(s$kept)), starts_agreeing = sapply(both, `[[`, "agreeing"), link_error = sapply(both, \(s) max(s$fit$link_error)))
  )
})
corner_dt <- rbindlist(lapply(result, `[[`, "corners"))
summary_dt <- rbindlist(lapply(result, `[[`, "summary"))
fwrite(corner_dt, file.path(REPORT_DIR, "counts_corners.csv"))
fwrite(summary_dt, file.path(REPORT_DIR, "counts_summary.csv"))

options(width = 230)
cat("Spread of the column totals (max / min): counts", round(max(colSums(counts[, tumours])) / min(colSums(counts[, tumours])), 1), " TPM", round(max(colSums(tpm[, tumours])) / min(colSums(tpm[, tumours])), 1), "\n")
tpm_genes <- lapply(conditions, \(x) rownames(readRDS(x$tpm[[1]])$profile))
for (n in names(conditions)) cat(n, "| only in counts:", setdiff(conditions[[n]]$genes, tpm_genes[[n]]), "| only in TPM:", setdiff(tpm_genes[[n]], conditions[[n]]$genes), "\n")
for (n in names(inputs)) {
  P <- inputs[[n]]$projection
  held <- sweep(P$Psi[2:conditions[[n]]$k, ]^2, 2, P$c, "*")
  cat(n, "sigma", round(P$sigma[1:16], 3), "| largest axis part of one sample", round(max(held), 2), "\n")
}
print(summary_dt)
for (n in names(conditions)) for (u in c("counts", "TPM")) print(corner_dt[condition == n & unit == u, -c("condition", "unit")][, lapply(.SD, \(x) if (is.double(x)) round(x, 2) else x)], nrows = 20)
