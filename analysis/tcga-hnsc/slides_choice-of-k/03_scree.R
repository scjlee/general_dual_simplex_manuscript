# Normalized singular values before the distance filter and after the 99% filter at each k. Needs 01_load.R in the same R session.
# Normalized: sigma_i / (||Z||_F^2 - 1), as in Figures 1 and 3; the trivial first component is left out.
SLIDE_DIR <- f("out/tcga-hnsc/slides/k-slides/{MARGINALS}-marginal")
dir.create(SLIDE_DIR, showWarnings = F, recursive = T)
SLIDE_KS <- c(5, 7, 9, 11, 12, 13)
K_MAX <- 30

expr <- readRDS(path.expand("data/kleverov2026/large/x/HNSC.Rda")) %>%
  as.matrix() %>%
  `[`(!duplicated(rownames(.)), samples)
distance_files <- if (IS_UNIFORM) list.files(f("{FIT_BASE}_uniform"), "^distances.*csv$", full.names = T) else f("{FIT_BASE}_empirical{c('', '_k-5-7')}/distances.csv")
distances <- rbindlist(lapply(distance_files, fread))[k %in% SLIDE_KS]
stopifnot(!anyDuplicated(distances[, .(k, gene)]))
unfiltered <- distances[k == 12, gene]
gene_sets <- c(
  list("Before filtering" = unfiltered),
  lapply(setNames(SLIDE_KS, f("k = {SLIDE_KS}")), \(k_now) distances[k == k_now & kept, gene])
)
stopifnot(
  all(sapply(SLIDE_KS, \(k_now) setequal(distances[k == k_now, gene], unfiltered))),
  all(sapply(SLIDE_KS, \(k_now) setequal(distances[k == k_now & kept, gene], rownames(best[[as.character(k_now)]]$profile))))
)

scree <- lapply(names(gene_sets), function(set) {
  x <- project_expression(expr[gene_sets[[set]], ], SCALING, K_MAX)
  data.table(set, n_genes = length(gene_sets[[set]]), component = 2:K_MAX, sigma = x$projection$sigma[2:K_MAX], normalized = x$projection$sigma[2:K_MAX] / x$inertia)
}) %>%
  rbindlist()
scree[["set"]] <- factor(scree$set, names(gene_sets))
fwrite(scree, file.path(SLIDE_DIR, "scree.csv"))

p_scree <- ggplot(scree, aes(component, normalized, colour = set)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 1.8) +
  scale_colour_manual(values = setNames(c("#d9480f", "#9ecae1", "#6baed6", "#4292c6", "#2171b5", "#08519c", "#08306b"), names(gene_sets)), name = NULL) +
  scale_x_continuous(breaks = c(2, 5, 7, 9, 11, 13, 20, 30)) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
  labs(x = "Component", y = "Normalized singular value", title = "Scree plot") +
  theme_classic(base_size = 18, base_family = "Liberation Sans")
ggsave(file.path(SLIDE_DIR, "scree.png"), p_scree, width = 10, height = 6, dpi = 200, bg = "white")
print(unique(scree[, .(set, n_genes)]))
print(dcast(scree[component %in% c(2:14, 20, 30)], component ~ set, value.var = "normalized"), digits = 3)
cat("scree done\n")
