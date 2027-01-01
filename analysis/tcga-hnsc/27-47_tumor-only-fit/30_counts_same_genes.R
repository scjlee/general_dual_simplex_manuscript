# Control for 29_counts.R: counts on the exact gene lists of the TPM fits, tumours alone, k = 12 and 13. Run from the repository root.
# OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 Rscript analysis/tcga-hnsc/27-47_tumor-only-fit/30_counts_same_genes.R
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


# Fits
conditions <- lapply(setNames(nm = c("same-genes-k-12", "same-genes-k-13")), function(name) {
  k <- as.integer(sub(".*-", "", name))
  tpm_fits <- lapply(f("{TUMOUR_DIR}/{k}_0_1_{1:N_STARTS}.rds"), readRDS)
  list(k = k, genes = rownames(tpm_fits[[1]]$profile), samples = tumours, tpm = tpm_fits)
})
inputs <- mclapply(conditions, \(x) project_expression(counts[x$genes, x$samples], type = "expression", k = 20), mc.cores = 2)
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



# Comparison: four count solutions and two TPM solutions against the TPM corners at k = 12
to_tpm <- function(fit) {
  profile <- fit$profile / gene_length[rownames(fit$profile)]
  sweep(profile, 2, colSums(profile), "/")
}
extra <- fread("out/tcga-hnsc/former-figure5/tcga.csv")
e <- extra[match(tumours, tumour)]
own <- function(name) lapply(readRDS_all(name), \(fit) { fit[["profile"]] <- to_tpm(fit); fit })
readRDS_all <- \(name) lapply(f("{OUT_DIR}/fits/{name}_{1:N_STARTS}.rds"), readRDS)
solutions <- list("TPM 12" = conditions[[1]]$tpm, "counts 12" = own("tumours-k-12"), "counts 12, TPM genes" = own("same-genes-k-12"),
                  "TPM 13" = conditions[[2]]$tpm, "counts 13" = own("tumours-k-13"), "counts 13, TPM genes" = own("same-genes-k-13"))
genes <- Reduce(intersect, lapply(solutions, \(x) rownames(x[[1]]$profile)))
get_log <- \(fit) centred_log(fit$profile[genes, is_kept(fit)])
base <- best_fit(solutions[["TPM 12"]])
kept_share <- \(fit) get_share(fit)[is_kept(fit), ]
table_dt <- lapply(names(solutions), function(n) {
  fit <- best_fit(solutions[[n]])
  m <- match_corners(get_log(base), get_log(fit), method = "pearson")
  share <- kept_share(fit)
  starts <- sapply(solutions[[n]], \(y) match_corners(get_log(base), get_log(y), method = "pearson")$r)
  cat("\n==", n, "| kept", nrow(share), "| starts agreeing", sum(sapply(solutions[[n]], \(y) min(fcoalesce(match_corners(share, kept_share(y))$r, 0))) > 0.95),
      "| HPV AUC", round(get_auc(share[m$match[2], ], e$hpv), 4), "| NRF2 AUC", round(get_auc(share[m$match[8], ], e$nrf2), 4), "| TCR", round(spearman(share[m$match[5], ], e$tcr), 3),
      "| technical mass", round(fit$mass[is_kept(fit)][m$match[4]], 4), "\n")
  fc <- get_fold_change(fit$profile[, is_kept(fit)])
  weak <- setdiff(seq_len(nrow(share)), m$match[which(m$r >= 0.5)])
  for (j in weak) {
    in_starts <- sum(sapply(solutions[[n]], \(y) max(cor(get_log(fit)[j, ], t(get_log(y))))) >= 0.8)
    cat("  unmatched", rownames(share)[j], "| starts", in_starts, "| highest tumour part", round(max(pmax(share[j, ], 0)) / sum(pmax(share[j, ], 0)), 3), "|", names(sort(-fc[, j]))[1:14], "\n")
  }
  data.table(solution = n, corner = CORNERS, r = round(m$r, 2), starts = rowSums(starts >= 0.5, na.rm = T))
}) %>% rbindlist()
options(width = 200)
print(dcast(table_dt, factor(corner, CORNERS) ~ factor(solution, names(solutions)), value.var = "r"))
print(dcast(table_dt, factor(corner, CORNERS) ~ factor(solution, names(solutions)), value.var = "starts"))
fwrite(table_dt, file.path(REPORT_DIR, "counts_same_genes.csv"))
# do the two count solutions find the same corners?
for (k in 12:13) { a <- best_fit(solutions[[f("counts {k}")]]); b <- best_fit(solutions[[f("counts {k}, TPM genes")]]); cat("counts own genes against TPM genes, k =", k, ":", sort(round(match_corners(get_log(a), get_log(b), method = "pearson")$r, 2)), "\n") }
