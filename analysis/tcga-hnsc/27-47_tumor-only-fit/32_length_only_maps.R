# Simplex plots (genes on neighbouring dimensions) and UMAPs of the best fits of 31_length_only.R; nothing is fitted.
# Settings as in 261226_TCGA-HNSC_k-9-13.Rmd: 25 markers per corner on dimensions, 100 on UMAPs, 10 neighbours, seed 4.
suppressPackageStartupMessages({library(data.table); library(magrittr); library(ggplot2); library(patchwork); library(GeneralDualSimplex)})
f <- glue::glue
DATA_DIR <- path.expand("data"); REPORT_DIR <- "out/tcga-hnsc/tables"; OUT_DIR <- "out/tcga-hnsc/fits/length-only"; NORMAL_DIR <- "out/tcga-hnsc/fits/normal-and-QC"
source("analysis/tcga-hnsc/shared/hnsc_functions.R")
theme_set(theme_classic(base_size = 10))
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



pat <- fread(file.path(DATA_DIR, "tcga_hnsc", "patient.tsv"), na.strings = "NA")
type <- setNames(qc_dt$type, qc_dt$sample)
corner_dt <- fread(file.path(REPORT_DIR, "length_only_corners.csv"))[input == "length only"]
FAMILY <- c("basal edge"="#7B4B2A","HPV"="#D62728","keratinizing"="#FF9F1C","technical"="#555555","immune"="#1F77B4","S100A7"="#F4D03F","fibroblast"="#2CA02C",
  "NRF2"="#9467BD","NRF2-like"="#9467BD","late epidermal"="#E377C2","SPRR cornified"="#FF6F61","mucosal"="#17BECF","muscle"="#8B0000",
  "gland"="#00806A","gland/airway"="#00806A","ciliated/gland"="#00806A","ciliated airway"="#00806A","secretory gland"="#9ACD32")
run_umap <- function(points, corners) {
  set.seed(4)
  model <- uwot::umap(points, nn_method = "annoy", n_neighbors = 10, ret_model = T, n_threads = 1)
  placed <- uwot::umap_transform(corners, model = model, n_epochs = 100, learning_rate = 0.001, n_threads = 1)
  list(points = data.table(rn = rownames(points), x = model$embedding[, 1], y = model$embedding[, 2]), corners = data.table(corner = rownames(corners), x = placed[, 1], y = placed[, 2]))
}
draw <- function(points, corners, color, scale, title = NULL, xlab = NULL, ylab = NULL, size = 0.4) {
  dt <- copy(points)[, color := color][order(!is.na(color))]
  ggplot(dt, aes(x, y)) + ggrastr::geom_point_rast(aes(color = color), size = size, raster.dpi = 150) +
    geom_label(data = corners, aes(label = corner), size = 3, label.padding = unit(0.1, "lines"), alpha = 0.8) +
    scale + labs(title = title, x = xlab, y = ylab, color = NULL) + guides(color = guide_legend(override.aes = list(size = 3)))
}

TITLES <- c("tumours-k-12" = "Tumours only, k = 12", "tumours-k-13" = "Tumours only, k = 13", "normals-k-12" = "With normals, k = 12", "normals-k-13" = "With normals, k = 13")
for (id in names(TITLES)) {
  k <- as.integer(sub(".*-", "", id)); ax <- 2:k
  fit <- best_fit(lapply(f("{OUT_DIR}/fits/{id}_{1:8}.rds"), readRDS)); kept <- which(is_kept(fit))
  s <- colnames(fit$H_tilde); g <- rownames(fit$profile)
  P <- project_expression(scaled_counts[g, s], "expression", k = 20)$projection
  agree <- diag(cor((fit$H_tilde %*% t(P$Psi[1:k, ]))[kept, ax], fit$X[kept, ax])); sgn <- sign(agree)
  genes <- sweep(t(P$sigma[ax] * P$Phi[ax, ]), 2, sgn, "*"); rownames(genes) <- g
  samples_xy <- sweep(t(P$sigma[ax] * P$Psi[ax, ]), 2, sgn, "*"); rownames(samples_xy) <- s
  Xc <- fit$X[kept, ax]; Oc <- t(fit$Omega)[kept, ax]; rownames(Xc) <- rownames(Oc) <- kept
  nm <- corner_dt[condition == id][match(kept, corner), programme]; stopifnot(!anyNA(nm))
  lab <- paste(kept, nm); scale <- scale_color_manual(values = setNames(FAMILY[nm], lab), breaks = lab, na.value = "gray85")
  fc <- get_fold_change(fit$profile[, kept])
  mk <- function(n) setNames(rep(lab, each = n), unlist(lapply(colnames(fc), \(j) names(sort(fc[, j], decreasing = T))[1:n])))
  pairs <- lapply(seq(2, k, 2), \(d) if (d == k) c(d - 1, d) else c(d, d + 1))
  color <- unname(mk(25)[g])
  p <- lapply(pairs, \(d) draw(data.table(x = genes[, d[1] - 1], y = genes[, d[2] - 1]), data.table(corner = kept, x = Xc[, d[1] - 1], y = Xc[, d[2] - 1]), color, scale, xlab = f("dim {d[1]}"), ylab = f("dim {d[2]}"))) %>%
    c(list(guide_area())) %>% wrap_plots(ncol = 4, guides = "collect") & theme(legend.text = element_text(size = 9), legend.key.height = unit(4, "mm"))
  ggsave(f("{OUT_DIR}/dims_{id}.png"), p + plot_annotation(title = f("Counts / gene length. {TITLES[[id]]}: genes, 25 markers per corner")), width = 14, height = 7, dpi = 150)
  m100 <- unname(mk(100)[g]); unit_rows <- \(M) M / sqrt(rowSums(M^2)); cs <- unit_rows(genes) %*% t(unit_rows(Xc))
  gm <- run_umap(genes, Xc); sm <- run_umap(samples_xy, Oc)
  near <- \(D) sapply(seq_along(kept), \(i) mean(m100[order(D[, i])[1:20]] %in% lab[i]))
  D <- sapply(seq_along(kept), \(i) (gm$points$x - gm$corners$x[i])^2 + (gm$points$y - gm$corners$y[i])^2)
  cat("\n==", id, "axis agreement", round(min(abs(agree)), 4), "\n"); print(data.table(corner = lab, full_space = near(-cs), umap = near(D)))
  G <- P$sigma[1:k] * P$Phi[1:k, ]; for (d in 11:k) cat("dim", d, ":", names(sort(-table(m100[order(-abs(G[d, ]))[1:50]])))[1:3], "\n")
  if (any(type[s] == "normal")) { h <- sweep(P$Psi[1:k, ]^2, 2, P$c, "*"); cat("normals: mass", round(sum(P$c[type[s] == "normal"]), 3), "axis parts", round(rowSums(h[, type[s] == "normal"]) / rowSums(h), 2), "\n") }
  largest <- lab[apply(get_share(fit)[kept, ], 2, which.max)]
  hpv <- pat$SUBTYPE[match(substr(s, 1, 12), pat$patient)]
  status <- ifelse(type[s] == "normal", "normal", fcase(hpv == "HNSC_HPV+", "HPV+ tumour", hpv == "HNSC_HPV-", "HPV- tumour", default = "tumour, HPV unknown"))
  st <- scale_color_manual(values = c("normal" = "#111111", "HPV+ tumour" = "#D62728", "HPV- tumour" = "#9DB9D6", "tumour, HPV unknown" = "gray85"))
  bare <- theme(axis.text = element_blank(), axis.ticks = element_blank())
  u <- (draw(gm$points, gm$corners, m100, scale, "genes, 100 markers per corner", size = 0.2) + bare + theme(legend.position = "none")) +
    (draw(sm$points, sm$corners, largest, scale, "samples by largest corner", size = 0.9) + bare) + (draw(sm$points, sm$corners, status, st, "samples by status", size = 0.9) + bare)
  ggsave(f("{OUT_DIR}/umap_{id}.png"), u + plot_annotation(title = f("Counts / gene length. {TITLES[[id]]}")), width = 17, height = 5, dpi = 150)
}
