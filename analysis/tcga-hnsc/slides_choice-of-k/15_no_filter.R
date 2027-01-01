# The slide figures for the k = 12 fits WITHOUT the 99% distance filter (13,964 genes), Empirical and Uniform side by side, in a separate folder with the same file names. Nothing is fitted.
# Needs runs$Empirical and runs$Uniform of 00_run.R and changes neither: everything is made in child environments (runs_no_filter), which reuse the plot functions of the main scripts.
# Corner names: the rule of 04_corner_names.R (Spearman rho >= 0.55 between rows of H_hat, 502 tumors), with the FILTERED k = 12 fit of the same marginals as reference.
# Corners without a filtered counterpart: CN1, CN2, ... (Empirical) and VN1, VN2, ... (Uniform); the same number at two k means rho >= 0.55 between them.
# Corners of (almost) zero mass (is_kept, hnsc_functions.R) are left out, as in 82_no_distance_filter_figures.R; the panel title then gives the number of corners.
# Not made: scree plot (the line "Before filtering" of the main one) and distance filter.
NO_FILTER_DIR <- "out/tcga-hnsc/slides/k-slides_no-filter"
SCRIPT_DIR <- "analysis/tcga-hnsc/slides_choice-of-k"
FITS_NONE <- "out/tcga-hnsc/fits/tumor-normal_no-distance-filter/fits"
TABLES_NONE <- "out/tcga-hnsc/plots/tumor-normal_no-distance-filter"
N_COLORS <- c("#C71585", "#C49A6C", "#5C6BC0", "#FF9DA7", "#6B8E23", "#00B8D9", "#A65E00", "#A0CBE8", "#7F5F9F", "#20B2AA")
KS_NONE <- 12
PAIR_DIR <- file.path(NO_FILTER_DIR, "k12_side-by-side")
dir.create(PAIR_DIR, recursive = T, showWarnings = F)
TEMP_DIR <- tempfile("no_filter_")  # scripts 12 and 14 write here; only their plots and tables are used
dir.create(TEMP_DIR)
runs_no_filter <- list()

for (m in names(runs)) {
  cat("\n====", m, "\n")
  main <- runs[[m]]
  e <- new.env(parent = main)
  runs_no_filter[[m]] <- e
  for (x in c("FITS_NONE", "TABLES_NONE", "N_COLORS", "KS_NONE", "TEMP_DIR")) e[[x]] <- get(x)
  e[["plots"]] <- list()
  local({
    main <- parent.env(environment())
    SLIDE_KS <- KS_NONE
    SLIDE_DIR <- file.path(TEMP_DIR, MARGINALS)
    dir.create(SLIDE_DIR, recursive = T, showWarnings = F)
    reuse <- function(name) {  # function of the main scripts that reads the objects of this environment
      fun <- get(name, envir = main)
      environment(fun) <- parent.frame()
      fun
    }

    # ---- fits ----
    fits <- lapply(setNames(SLIDE_KS, SLIDE_KS), \(k) lapply(f("{FITS_NONE}/{SCALING}_{k}_{1:8}.rds"), readRDS))
    drop_empty <- function(fit) {
      keep <- which(is_kept(fit))
      fit[["X"]] <- fit$X[keep, ]
      fit[["Omega"]] <- fit$Omega[, keep]
      fit[["mass"]] <- fit$mass[keep]
      fit[["H_tilde"]] <- fit$H_tilde[keep, ]
      fit[["profile"]] <- fit$profile[, keep]
      colnames(fit$profile) <- seq_along(keep)
      fit
    }
    best <- lapply(fits, \(x) drop_empty(best_fit(x)))
    n_corners <- sapply(best, \(x) length(x$mass))
    print(n_corners)
    stopifnot(all(sapply(best, \(x) identical(colnames(x$H_tilde), samples))), all(sapply(best, \(x) setequal(rownames(x$profile), unfiltered))))
    panel_title <- setNames(ifelse(n_corners < SLIDE_KS, f("{MARGINALS} ({n_corners} corners)"), MARGINALS), SLIDE_KS)
    as_panel <- \(k) factor(panel_title[as.character(k)], panel_title)
    share <- lapply(best, \(x) nonneg(get_share(x)))
    markers <- lapply(best, function(x) {
      fold <- get_fold_change(x$profile)
      lapply(seq_len(ncol(fold)), \(j) {
        y <- sort(fold[, j], decreasing = T)
        head(names(y)[y >= 1], 100)
      })
    })

    # ---- names ----
    genes_all <- rownames(best[["12"]]$profile)
    stopifnot(all(rowSums(expr[genes_all, ] > 0) >= 5))
    H_hat <- lapply(best, function(fit) {
      b <- as.vector(ScaleDSO(expr[rownames(fit$profile), ], type = SCALING, max_iterations = 5000L, tolerance = 1e-8)$b)
      H <- sweep(fit$H_tilde, 2, b, "/")
      H / rowSums(H)
    })
    H_ref <- main$H_hat[["12"]]
    stopifnot(identical(colnames(H_ref), samples))
    rho_12 <- lapply(H_hat, \(H) cor(t(H[, is_tumor]), t(H_ref[, is_tumor]), method = "spearman")[, match(ORDER_12, NAMES_12)] %>% `colnames<-`(ORDER_12))
    CORNER_NAMES <- lapply(rho_12, name_corners)
    NEW <- if (IS_UNIFORM) "VN" else "CN"
    pool <- list()  # corners without a filtered counterpart
    for (k in intersect(c("12", "11", "9", "7"), names(best))) {
      open <- which(is.na(CORNER_NAMES[[k]]))
      if (length(open) > 0 && length(pool) > 0) {
        r <- cor(t(H_hat[[k]][open, is_tumor, drop = F]), t(do.call(rbind, pool)[, is_tumor, drop = F]), method = "spearman")
        while (max(r) >= RHO_LIMIT) {
          top <- which(r == max(r), arr.ind = T)[1, ]
          CORNER_NAMES[[k]][open[top[1]]] <- names(pool)[top[2]]
          cat("k", k, "corner", open[top[1]], "is", names(pool)[top[2]], sprintf("%.2f", max(r)), "\n")
          r[top[1], ] <- -Inf
          r[, top[2]] <- -Inf
        }
      }
      for (j in which(is.na(CORNER_NAMES[[k]]))) {
        name <- paste0(NEW, length(pool) + 1)
        CORNER_NAMES[[k]][j] <- name
        pool[[name]] <- H_hat[[k]][j, ]
        cat("new: k", k, "corner", j, name, "; closest filtered corner", names(which.max(rho_12[[k]][j, ])), sprintf("%.2f", max(rho_12[[k]][j, ])), "\n")
      }
    }
    stopifnot(!any(sapply(CORNER_NAMES, anyDuplicated)), lengths(CORNER_NAMES) == n_corners)
    print(CORNER_NAMES)
    rho_dt <- rbindlist(lapply(names(rho_12), \(k) data.table(k = as.integer(k), corner = as.vector(row(rho_12[[k]])), name = CORNER_NAMES[[k]][as.vector(row(rho_12[[k]]))], corner_12 = ORDER_12[as.vector(col(rho_12[[k]]))], rho = as.vector(rho_12[[k]]))))
    fwrite(rho_dt, file.path(SLIDE_DIR, "corner_correlation_with_filtered_k12.csv"))
    rho_dt[["corner_12"]] <- factor(rho_dt$corner_12, ORDER_12)
    one <- \(plot_one) plot_one(SLIDE_KS) + labs(title = panel_title[[1]])
    plots[["corner_correlation_with_filtered_k12"]] <- one(reuse("plot_rho"))

    # ---- UMAPs ----
    all_names <- unique(unlist(CORNER_NAMES))
    NAME_COLORS <- c(main$NAME_COLORS, setNames(N_COLORS, paste0(NEW, seq_along(N_COLORS))))
    combined <- setdiff(all_names, names(NAME_COLORS))
    NAME_COLORS <- c(NAME_COLORS, setNames(NAME_COLORS[sub("^HPV$", "HPV-associated", sub(" [+(].*$", "", combined))], combined))
    if ("NRF2 + HPV" %in% all_names) NAME_COLORS[["NRF2 + HPV"]] <- "#B0479E"
    for (x in CORNER_NAMES) for (y in intersect(x[grepl(" \\+ ", x)], x)) if (sum(NAME_COLORS[x] == NAME_COLORS[[y]]) > 1) {
      NAME_COLORS[[y]] <- N_COLORS[10]
      cat("own color:", y, "\n")
    }
    stopifnot(!anyNA(NAME_COLORS[all_names]), !any(sapply(CORNER_NAMES, \(x) anyDuplicated(NAME_COLORS[x]))))
    umaps <- lapply(setNames(SLIDE_KS, SLIDE_KS), function(k) {
      fit <- best[[as.character(k)]]
      p <- project_expression(expr[rownames(fit$profile), ], SCALING, k)$projection
      agree <- diag(cor((fit$H_tilde %*% t(p$Psi[1:k, ]))[, 2:k], fit$X[, 2:k]))
      stopifnot(min(abs(agree)) > 0.9)
      signs <- c(1, sign(agree))
      list(
        genes = run_umap(t(p$sigma[1:k] * p$Phi[1:k, ])[, -1], sweep(fit$X, 2, signs, "*")[, -1]),
        samples = run_umap(t(p$sigma[1:k] * p$Psi[1:k, ])[, -1], sweep(t(fit$Omega), 2, signs, "*")[, -1])
      )
    })
    layers_for <- \(d) list(
      geom_point(data = d, aes(fill = name), shape = 23, size = 3.6, stroke = 0.6, colour = "black"),
      ggrepel::geom_text_repel(data = d, aes(label = name), size = 4.8, family = "Liberation Sans", colour = "black", bg.color = "white", bg.r = 0.15, seed = 1, max.overlaps = Inf, box.padding = 0.4, segment.size = 0.3, min.segment.length = 0.2, max.iter = 50000, max.time = 5),
      scale_fill_manual(values = NAME_COLORS, guide = "none")
    )
    umap_dt <- rbindlist(lapply(SLIDE_KS, function(k) {
      id <- as.character(k)
      genes <- rownames(best[[id]]$profile)
      marker_of <- setNames(rep(CORNER_NAMES[[id]], lengths(markers[[id]])), unlist(markers[[id]]))
      none <- rep(NA, n_corners[[id]])
      data.table(k, umaps[[id]]$genes, type = rep(c("gene", "corner"), c(length(genes), n_corners[[id]])), name = c(genes, CORNER_NAMES[[id]]), marker = c(marker_of[genes], none), log10_total = c(log10(total_expression[genes]), none))
    }))
    fwrite(umap_dt, file.path(SLIDE_DIR, "umap_genes.csv"))
    umap_dt[["panel"]] <- as_panel(umap_dt$k)
    gene_dt <- umap_dt[type == "gene"]
    set.seed(1)
    p_markers <- base_umap(gene_dt[order(!is.na(marker))]) + ggrastr::geom_point_rast(aes(colour = marker), size = 0.35, raster.dpi = 200) +
      scale_colour_manual(values = NAME_COLORS, na.value = "#D3D3D3", guide = "none") + layers_for(umap_dt[type == "corner"])
    p_total <- base_umap(gene_dt[sample(.N)]) + ggrastr::geom_point_rast(aes(colour = log10_total), size = 0.35, raster.dpi = 200) +
      scale_colour_viridis_c(limits = quantile(gene_dt$log10_total, c(0.01, 0.99)), oob = scales::squish, name = "Total expression\n(log10 TPM)") + layers_for(umap_dt[type == "corner"]) +
      theme(strip.text = element_blank(), legend.key.height = unit(1.4, "cm"), legend.title = element_text(size = 16))
    plots[["umap_genes"]] <- list(p_markers, p_total)

    sample_dt <- rbindlist(lapply(SLIDE_KS, function(k) {
      id <- as.character(k)
      none <- rep(NA, n_corners[[id]])
      data.table(k, umaps[[id]]$samples, type = rep(c("sample", "corner"), c(length(samples), n_corners[[id]])), name = c(rep("", length(samples)), CORNER_NAMES[[id]]), hpv = c(hpv, none), tissue = c(tissue, none), RIN = c(RIN, none))
    }))
    fwrite(sample_dt, file.path(SLIDE_DIR, "umap_samples.csv"))  # no barcodes
    sample_dt[["panel"]] <- as_panel(sample_dt$k)
    point_dt <- sample_dt[type == "sample"]
    corner_layers <- layers_for(sample_dt[type == "corner"])
    p_hpv <- base_umap(point_dt[order(hpv == "HPV+")]) + geom_point(aes(colour = hpv), size = 1.3) + scale_colour_manual(values = c("HPV+" = "#D62728", "Other" = "#BDBDBD"), name = "HPV status") + corner_layers + big_key
    p_tissue <- base_umap(point_dt[order(tissue == "Normal")]) + geom_point(aes(colour = tissue), size = 1.3) + scale_colour_manual(values = c("Normal" = "#257de0", "Tumor" = "#BDBDBD"), name = "Tissue") + corner_layers + big_key + theme(strip.text = element_blank())
    set.seed(1)
    p_RIN <- base_umap(point_dt[sample(.N)]) + geom_point(aes(colour = RIN), size = 1.3) + scale_colour_viridis_c(limits = quantile(point_dt$RIN, c(0.01, 0.99), na.rm = T), oob = scales::squish, name = "RIN", na.value = "#BDBDBD") + corner_layers + theme(strip.text = element_blank(), legend.key.height = unit(1.4, "cm"))
    plots[["umap_samples"]] <- list(p_hpv, p_tissue, p_RIN)

    # ---- Technical corner against RIN; a k without a Technical corner has an empty panel ----
    technical_dt <- rbindlist(lapply(SLIDE_KS, function(k) {
      id <- as.character(k)
      j <- grep("Technical", CORNER_NAMES[[id]])
      stopifnot(length(j) <= 1)
      if (length(j) == 1) data.table(k, name = CORNER_NAMES[[id]][[j]], RIN = RIN[is_tumor], proportion = share[[id]][j, is_tumor]) else data.table(k, name = "none", RIN = RIN[is_tumor], proportion = NA_real_)
    }))
    fwrite(technical_dt, file.path(SLIDE_DIR, "technical_vs_RIN.csv"))
    technical_dt[["panel"]] <- as_panel(technical_dt$k)
    fit_dt <- technical_dt[, .(label = if (name[1] == "none") "no Technical corner" else paste0("\u03c1 = ", minus(sprintf("%.2f", cor(RIN, proportion, method = "spearman"))))), by = .(k, name, panel)]
    print(fit_dt)
      p_technical <- ggplot(technical_dt, aes(RIN, proportion)) +
        geom_point(size = 1.6, alpha = 0.45, colour = "#7F7F7F", position = position_jitter(width = 0.03, height = 0, seed = 1), na.rm = T) +
        geom_smooth(method = "lm", formula = y ~ x, colour = "#D62728", fill = "#D62728", alpha = 0.2, linewidth = 1.1, na.rm = T) +
        geom_text(data = fit_dt, aes(x = Inf, y = Inf, label = label), hjust = 1.1, vjust = 1.4, size = 6, family = "Liberation Sans") +
        facet_wrap(vars(panel), nrow = 2, axes = "all") + labs(x = "RIN", y = "Technical proportion") +
        theme_classic(base_size = 20, base_family = "Liberation Sans") + theme(strip.background = element_blank(), strip.text = element_text(size = 20), axis.text = element_text(colour = "black"))
      plots[["technical_vs_RIN"]] <- p_technical

    # ---- metadata ----
    add_names <- reuse("add_names")
    row_order <- reuse("row_order")
    metadata_dt <- rbindlist(lapply(SLIDE_KS, function(k_now) {
      s <- share[[as.character(k_now)]][, is_tumor]
      d <- CJ(corner = seq_len(nrow(s)), field = names(metadata), sorted = F)
      tests <- Map(\(j, r) suppressWarnings(cor.test(s[j, ], metadata[[r]], method = "spearman", exact = F)), d$corner, d$field)
      d[["n"]] <- sapply(metadata, \(x) sum(!is.na(x)))[d$field]
      d[["value"]] <- sapply(tests, \(x) x$estimate[[1]])
      d[["fdr"]] <- p.adjust(sapply(tests, `[[`, "p.value"), "BH")
      plate <- data.table(corner = seq_len(nrow(s)), field = "Plate (R\u00b2)", n = sum(in_plate), value = apply(s, 1, \(y) summary(lm(rank(y[in_plate]) ~ factor(qc_tumor$plate[in_plate])))$adj.r.squared), fdr = NA_real_)
      data.table(k = k_now, rbind(d, plate))
    })) %>% add_names()
    stored <- fread(file.path(TABLES_NONE, "corners.csv"))[id %in% paste(if (IS_UNIFORM) "U" else "E", "none", SLIDE_KS)]
    stored[["k"]] <- as.integer(sub(".* ", "", stored$id))
    both <- merge(metadata_dt, melt(stored[, .(k, corner, "TCR reads" = TCR, "Leukocytes" = leukocytes, "Purity" = purity, "Plate (R\u00b2)" = plate, "RIN" = -RIN_low)], id.vars = c("k", "corner"), variable.name = "field", value.name = "rho", variable.factor = F), by = c("k", "corner", "field"))
    cat("metadata, pairs also stored:", nrow(both), "largest difference", both[, max(abs(value - rho))], "\n")
    stopifnot(nrow(both) == 5 * sum(n_corners), both[, max(abs(value - rho))] < 1e-6)
    fwrite(metadata_dt[, .(k, corner, name, field, n, value, fdr)], file.path(SLIDE_DIR, "heatmap_metadata.csv"))
    plots[["heatmap_metadata"]] <- one(reuse("plot_metadata"))

    rho_values <- metadata_dt[!grepl("^Plate", field)]
    rho_values[["panel"]] <- as_panel(rho_values$k)
    stopifnot(max(abs(rho_values$value)) < 0.9)
    rho_summary <- rho_values[, .(pairs = .N, median_abs = median(abs(value)), q90_abs = quantile(abs(value), 0.9), max_abs = max(abs(value)), strong = sum(abs(value) >= 0.3 & fdr < 0.05), strong_percent = 100 * mean(abs(value) >= 0.3 & fdr < 0.05)), by = k]
    print(rho_summary, digits = 3)
    fwrite(rho_summary, file.path(SLIDE_DIR, "rho_distribution.csv"))
    p_dist <- ggplot(rho_values, aes(value)) + geom_histogram(aes(y = after_stat(density) * 0.1), binwidth = 0.1, boundary = 0, fill = "#B4BAC2", colour = "white") +
      geom_vline(xintercept = c(-0.3, 0.3), linetype = 2, linewidth = 0.4, colour = "#666666") + facet_wrap(vars(panel), nrow = 2, axes = "all") +
      scale_x_continuous(breaks = c(-0.6, -0.3, 0, 0.3, 0.6), labels = minus, limits = c(-0.9, 0.9)) + scale_y_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.05))) +
      labs(x = "Spearman \u03c1", y = "Corner\u2013field pairs") + theme_classic(base_size = 20, base_family = "Liberation Sans") +
      theme(strip.background = element_blank(), strip.text = element_text(size = 20), axis.text = element_text(colour = "black"))
    plots[["rho_distribution"]] <- p_dist

    # ---- single cells ----
    cell_type_dt <- fread(file.path(TABLES_NONE, "cell_types.csv"))
    cell_type_dt <- cell_type_dt[id %in% paste(if (IS_UNIFORM) "U" else "E", "none", SLIDE_KS)]
    cell_type_dt[["k"]] <- as.integer(sub(".* ", "", cell_type_dt$id))
    cell_type_dt <- cell_type_dt[, .(k, corner, type, mean)] %>% add_names()
    stopifnot(nrow(cell_type_dt) == 10 * sum(n_corners))
    cell_type_dt[["scaled"]] <- cell_type_dt[, .(s = (mean - min(mean)) / (max(mean) - min(mean))), by = .(k, corner)]$s
    cell_type_dt[["n_markers"]] <- mapply(\(k, j) length(markers[[as.character(k)]][[j]]), cell_type_dt$k, cell_type_dt$corner)
    cell_type_dt[["n_in_cells"]] <- mapply(\(k, j) sum(markers[[as.character(k)]][[j]] %in% sc_genes), cell_type_dt$k, cell_type_dt$corner)
    fwrite(cell_type_dt[, .(k, corner, name, n_markers, n_in_cells, type, mean_score = mean)], file.path(SLIDE_DIR, "heatmap_single_cell.csv"))
    count_labels <- reuse("count_labels")
    plots[["heatmap_single_cell"]] <- one(reuse("plot_cell_types"))
    cat("\nHighest cell type per corner\n")
    print(cell_type_dt[order(-mean), .(highest = type[1], score = round(mean[1], 2), second = type[2], next_score = round(mean[2], 2), n = n_markers[1]), by = .(k, corner, name)][order(k, corner)], nrows = 100)
    cat("largest share of one sample per corner\n")
    print(rbindlist(lapply(names(share), \(k) data.table(k, name = CORNER_NAMES[[k]], mass = round(best[[k]]$mass, 4), top_sample = round(apply(share[[k]] / rowSums(share[[k]]), 1, max), 2), top_is = tissue[apply(share[[k]], 1, which.max)], top_genes = sapply(markers[[k]], \(g) paste(head(g, 5), collapse = " "))))), nrows = 100)
  }, envir = e)
  source(file.path(SCRIPT_DIR, "12_heatmap_malignant_clusters.R"), local = e)
  e$plots[["heatmap_malignant_clusters"]] <- e$one(e$plot_clusters)
  source(file.path(SCRIPT_DIR, "14_marker_expression_k12.R"), local = e)
  e$plots[["heatmap_marker_expression"]] <- e$p_expression + labs(title = e$panel_title[[1]])
}

# ---- side by side: Empirical left, Uniform right (marker expression: Empirical above Uniform) ----
E <- runs_no_filter$Empirical$plots
U <- runs_no_filter$Uniform$plots
save_pair <- \(name, p, width, height) ggsave(file.path(PAIR_DIR, paste0(name, ".png")), p, width = width, height = height, dpi = 200, bg = "white")
beside <- \(name) wrap_plots(E[[name]], U[[name]], ncol = 2, guides = "collect")
save_pair("corner_correlation_with_filtered_k12", beside("corner_correlation_with_filtered_k12") + plot_annotation(caption = "Columns: corners at k = 12 with the 99% filter, same marginals", theme = theme(plot.caption = element_text(size = 15, family = "Liberation Sans"))), 16.5, 6.5)
save_pair("umap_genes", wrap_plots(E$umap_genes[[1]], U$umap_genes[[1]], E$umap_genes[[2]], U$umap_genes[[2]], ncol = 2, guides = "collect"), 13.5, 13)
save_pair("umap_samples", wrap_plots(E$umap_samples[[1]], U$umap_samples[[1]], E$umap_samples[[2]], U$umap_samples[[2]], E$umap_samples[[3]], U$umap_samples[[3]], ncol = 2, guides = "collect"), 13.5, 19)
save_pair("technical_vs_RIN", beside("technical_vs_RIN") & coord_cartesian(ylim = c(0, 1)), 10, 4.6)  # same axis in both panels
save_pair("rho_distribution", beside("rho_distribution") & coord_cartesian(ylim = c(0, 0.3)), 10, 4.6)
save_pair("heatmap_metadata", beside("heatmap_metadata"), 20, 7)
save_pair("heatmap_single_cell", beside("heatmap_single_cell"), 17, 7)
save_pair("heatmap_malignant_clusters", beside("heatmap_malignant_clusters"), 14, 6)
save_pair("heatmap_marker_expression", wrap_plots(E$heatmap_marker_expression, U$heatmap_marker_expression, ncol = 1, guides = "collect"), 30, 16)
for (name in sub("\\.csv$", "", list.files(file.path(TEMP_DIR, "Empirical"), "csv$"))) {  # one table for both marginals
  d <- rbindlist(lapply(c(Empirical = "Empirical", Uniform = "Uniform"), \(m) fread(file.path(TEMP_DIR, m, paste0(name, ".csv")))), idcol = "marginals")
  fwrite(d, file.path(PAIR_DIR, paste0(if (name == "heatmap_marker_expression_k12") "heatmap_marker_expression" else name, ".csv")))
}
cat("no filter done\n")
