# UMAPs of the samples with the fitted corners: HPV status (row 1), tissue (row 2) and RNA integrity number, RIN (row 3). Needs 01_load.R and 03_scree.R to 05_umap_genes.R in the same R session.
# UMAP settings of Figure 5A. Empirical, k = 9 to 13: stored coordinates; all others: computed here.
sample_umap <- lapply(setNames(SLIDE_KS, SLIDE_KS), function(k) {
  fit <- best[[as.character(k)]]
  if (!IS_UNIFORM && !k %in% SMALL_KS) return(cache$space[[as.character(k)]]$tumor_umap)
  p <- project_expression(expr[rownames(fit$profile), ], SCALING, k)$projection
  agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))  # sign of each dimension
  stopifnot(min(abs(agree)) > 0.9)
  run_umap(t(p$sigma[1:k] * p$Psi[1:k, ])[, -1], sweep(t(fit$Omega), 2, c(1, sign(agree)), "*")[, -1])
})

subtype <- fread("data/tcga_hnsc/patient.tsv", na.strings = "NA")[match(substr(samples, 1, 12), patient), SUBTYPE]
hpv <- ifelse(is_tumor & subtype %in% "HNSC_HPV+", "HPV+", "Other")  # Other: HPV-, unknown and normal tissue
tissue <- ifelse(is_tumor, "Tumor", "Normal")
RIN <- fread("out/tcga-hnsc/fits/normal-and-QC/qc.csv")[match(samples, sample), RIN]
cat("missing RIN:", sum(is.na(RIN)), "\n")
print(table(hpv, tissue))
print(tapply(RIN, tissue, summary))

sample_dt <- lapply(SLIDE_KS, function(k) {
  id <- as.character(k)
  stopifnot(nrow(sample_umap[[id]]) == length(samples) + k)
  data.table(
    k, sample_umap[[id]],
    type = rep(c("sample", "corner"), c(length(samples), k)),
    name = c(samples, CORNER_NAMES[[id]]),
    hpv = c(hpv, rep(NA, k)),
    tissue = c(tissue, rep(NA, k)),
    RIN = c(RIN, rep(NA, k))
  )
}) %>%
  rbindlist()
fwrite(sample_dt[, !"name"][, name := ifelse(sample_dt$type == "corner", sample_dt$name, "")], file.path(SLIDE_DIR, "umap_samples.csv"))  # no barcodes
sample_dt[["panel"]] <- factor(f("k = {sample_dt$k}"), f("k = {SLIDE_KS}"))
point_dt <- sample_dt[type == "sample"]
corner_dt <- sample_dt[type == "corner"]

corner_layers <- list(
  geom_point(data = corner_dt, aes(fill = name), shape = 23, size = 3.6, stroke = 0.6, colour = "black"),
  ggrepel::geom_text_repel(data = corner_dt, aes(label = name), size = 4.8, family = "Liberation Sans", colour = "black", bg.color = "white", bg.r = 0.15, seed = 1, max.overlaps = Inf, box.padding = 0.4, segment.size = 0.3, min.segment.length = 0.2, max.iter = 50000, max.time = 5),
  scale_fill_manual(values = NAME_COLORS, guide = "none")
)
big_key <- guides(colour = guide_legend(override.aes = list(size = 4)))
p_hpv <- base_umap(point_dt[order(hpv == "HPV+")]) +
  geom_point(aes(colour = hpv), size = 1.3) +
  scale_colour_manual(values = c("HPV+" = "#D62728", "Other" = "#BDBDBD"), name = "HPV status") +
  corner_layers + big_key
p_tissue <- base_umap(point_dt[order(tissue == "Normal")]) +
  geom_point(aes(colour = tissue), size = 1.3) +
  scale_colour_manual(values = c("Normal" = "#257de0", "Tumor" = "#BDBDBD"), name = "Tissue") +
  corner_layers + big_key + theme(strip.text = element_blank())
set.seed(1)
p_RIN <- base_umap(point_dt[sample(.N)]) +
  geom_point(aes(colour = RIN), size = 1.3) +
  scale_colour_viridis_c(limits = quantile(point_dt$RIN, c(0.01, 0.99), na.rm = T), oob = scales::squish, name = "RIN", na.value = "#BDBDBD") +
  corner_layers + theme(strip.text = element_blank(), legend.key.height = unit(1.4, "cm"))
ggsave(file.path(SLIDE_DIR, "umap_samples.png"), p_hpv / p_tissue / p_RIN, width = 26, height = 14.2, dpi = 200, bg = "white")
cat("umap samples done\n")
