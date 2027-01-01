# Counts divided by gene length but not by library size: Expression sums, k = 12 and 13, tumours alone and with normals. Run from the repository root.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/31_length_only.R
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(parallel)
  library(GeneralDualSimplex)
})
f <- glue::glue

DATA_DIR <- path.expand("data")
REPORT_DIR <- "out/tcga-hnsc/tables"
OUT_DIR <- "out/tcga-hnsc/fits/length-only"
COUNT_DIR <- "out/tcga-hnsc/fits/counts/fits"  # delete `fits` in this folder to refit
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
stopifnot(all(is.finite(gene_length)))
scaled_counts <- counts / gene_length  # the input: TPM x one factor per sample


# Genes
tumour_genes <- mclapply(setNames(nm = 12:13), \(k) within_filter(scaled_counts[, tumours], k), mc.cores = 2)
normal_genes <- mclapply(setNames(nm = 12:13), \(k) intersect(tumour_genes[["12"]], within_filter(scaled_counts[, samples], k)), mc.cores = 2)
conditions <- list(
  "tumours-k-12" = list(k = 12, genes = tumour_genes[["12"]], samples = tumours, tpm = f("{TUMOUR_DIR}/12_0_1_{1:N_STARTS}.rds")),
  "tumours-k-13" = list(k = 13, genes = tumour_genes[["13"]], samples = tumours, tpm = f("{TUMOUR_DIR}/13_0_1_{1:N_STARTS}.rds")),
  "normals-k-12" = list(k = 12, genes = normal_genes[["12"]], samples = samples, tpm = f("{NORMAL_DIR}/fits/normals-k-12_{1:N_STARTS}.rds")),
  "normals-k-13" = list(k = 13, genes = normal_genes[["13"]], samples = samples, tpm = f("{NORMAL_DIR}/fits/normals-k-13_{1:N_STARTS}.rds"))
)


# Fits
inputs <- mclapply(conditions, \(x) project_expression(scaled_counts[x$genes, x$samples], type = "expression", k = 20), mc.cores = N_CORES)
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


# Comparison with TPM and counts; everything in TPM units
extra <- fread("out/tcga-hnsc/former-figure5/tcga.csv")
e <- extra[match(tumours, tumour)]
qc <- qc_dt[match(tumours, sample)]
kept_share <- \(fit) get_share(fit)[is_kept(fit), ]
to_tpm <- function(fit) {
  profile <- fit$profile / gene_length[rownames(fit$profile)]
  fit[["profile"]] <- sweep(profile, 2, colSums(profile), "/")
  fit
}
solutions <- list()
for (n in names(conditions)) {
  solutions[[paste(n, "TPM")]] <- lapply(conditions[[n]]$tpm, readRDS)
  solutions[[paste(n, "length only")]] <- unname(fits[jobs[condition == n, id]])
  solutions[[paste(n, "counts")]] <- lapply(lapply(f("{COUNT_DIR}/{n}_{1:N_STARTS}.rds"), readRDS), to_tpm)
}
for (n in names(solutions)) for (i in 1:N_STARTS) colnames(solutions[[n]][[i]]$H_tilde) <- conditions[[sub(" .*", "", n)]]$samples
normal_14 <- best_fit(lapply(f("{NORMAL_DIR}/fits/normals-k-14_{1:N_STARTS}.rds"), readRDS))
genes <- Reduce(intersect, lapply(solutions, \(x) rownames(x[[1]]$profile))) %>%
  intersect(rownames(normal_14$profile))
get_log <- \(fit) centred_log(fit$profile[genes, is_kept(fit)])

# names: one-to-one match to the TPM corners at k = 12 and three corners of the TPM fit with normals at k = 14
reference <- rbind(get_log(best_fit(solutions[["tumours-k-12 TPM"]])), get_log(normal_14)[c(9, 13, 14), ])
rownames(reference) <- c(CORNERS, "SPRR cornified", "ciliated airway", "secretory gland")

corner_dt <- lapply(names(solutions), function(n) {
  fit <- best_fit(solutions[[n]])
  share <- kept_share(fit)
  positive <- pmax(share, 0)
  m <- match_corners(reference, get_log(fit), method = "pearson")
  named <- match(seq_len(nrow(share)), m$match)
  fold_change <- get_fold_change(fit$profile[, is_kept(fit)])
  markers <- lapply(seq_len(nrow(share)), \(j) names(sort(fold_change[, j], decreasing = T))[1:8])
  own <- share[, tumours]
  data.table(
    condition = sub(" .*", "", n), input = sub("^\\S+ ", "", n), corner = which(is_kept(fit)),
    programme = rownames(reference)[named], r = m$r[named], mass = fit$mass[is_kept(fit)],
    starts = rowSums(sapply(solutions[[n]], \(y) apply(cor(t(get_log(fit)), t(get_log(y))), 1, max)) >= 0.8),
    largest_sample = apply(positive, 1, max) / rowSums(positive),
    normal_part = rowSums(positive[, colnames(share) %in% normals, drop = F]) / rowSums(positive),
    reads = apply(own, 1, spearman, qc$reads), RIN = apply(own, 1, spearman, qc$RIN), plate_R2 = apply(own, 1, get_plate_R2, qc$plate),
    HPV_auc = apply(own, 1, get_auc, e$hpv), NRF2_auc = apply(own, 1, get_auc, e$nrf2), TCR = apply(own, 1, spearman, e$tcr),
    markers = sapply(markers, paste, collapse = " ")
  )
}) %>% rbindlist()
fwrite(corner_dt, file.path(REPORT_DIR, "length_only_corners.csv"))
summary_dt <- lapply(names(solutions), function(n) {
  fit <- best_fit(solutions[[n]])
  data.table(solution = n, genes = nrow(fit$profile), kept = sum(is_kept(fit)),
    starts_agreeing = sum(sapply(solutions[[n]], \(y) min(fcoalesce(match_corners(kept_share(fit), kept_share(y))$r, 0))) > 0.95), link_error = max(fit$link_error))
}) %>% rbindlist()
fwrite(summary_dt, file.path(REPORT_DIR, "length_only_summary.csv"))

options(width = 220)
cat("Column totals max / min:", round(max(colSums(scaled_counts[, tumours])) / min(colSums(scaled_counts[, tumours])), 1), "| rho with reads", round(spearman(colSums(scaled_counts[, tumours]), qc$reads), 2), "\n")
for (n in names(conditions)) { g <- rownames(solutions[[paste(n, "TPM")]][[1]]$profile); cat(n, "| only here:", setdiff(conditions[[n]]$genes, g), "| only in TPM:", setdiff(g, conditions[[n]]$genes), "\n") }
for (n in names(inputs)) { P <- inputs[[n]]$projection; cat(n, "sigma", round(P$sigma[1:16], 3), "| largest axis part", round(max(sweep(P$Psi[2:conditions[[n]]$k, ]^2, 2, P$c, "*")), 2), "\n") }
print(summary_dt)
order_of <- c(rownames(reference))
for (n in names(conditions)) print(dcast(corner_dt[condition == n & !is.na(programme)], factor(programme, order_of) ~ factor(input, c("TPM", "length only", "counts")), value.var = "r", fun.aggregate = \(x) round(x[1], 2)))
print(corner_dt[(programme == "HPV"), .(condition, input, programme, auc = round(HPV_auc, 3))]); print(corner_dt[(programme == "NRF2"), .(condition, input, auc = round(NRF2_auc, 3))]); print(corner_dt[(programme == "immune"), .(condition, input, TCR = round(TCR, 3))])
print(corner_dt[(programme == "technical"), .(condition, input, mass, reads, RIN, plate_R2)])
print(corner_dt[input == "length only", .(condition, corner, programme, r = round(r, 2), mass = round(mass, 3), starts, big = round(largest_sample, 2), normal = round(normal_part, 2), reads = round(reads, 2), markers)], nrows = 100)
