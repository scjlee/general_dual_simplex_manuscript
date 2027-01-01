# Supplementary Figure X (180 x 142 mm): every measurement against the corners in TCGA and CPTAC. Writes the raw SVG that assemble.py turns into layers and named groups.
# Run from the repository root, after figure/fig5/extract_data.R:
#   Rscript figure/fig5S2/render_figure5S2.R && python3 -B figure/fig5S2/assemble.py out/figures/fig5/svg/figure5S2_new.svg
suppressPackageStartupMessages({
  library(data.table)
  library(magrittr)
  library(ggplot2)
  library(patchwork)
})
f <- glue::glue
IN <- "figure/fig5S2/data"
RAW <- "out/figures/fig5/svg/raw_S2.svg"
NAMES <- c("C1", "HPV-associated", "Technical", "C2", "NRF2", "Immune", "C3", "Fibroblast", "C4", "C6", "C5", "Muscle")  # as in figure/fig5/render_plots.R
GROUPS <- list("Normal" = c(6, 8, 12), "Tumor" = c(2, 5), "Other" = c(1, 4, 7, 9, 11, 10, 3))
ORDER <- unlist(GROUPS, use.names = F)
SHARED <- c("T cells", "Grade", "NRF2 path. mut.", "TP53 mut.", "NSD1 mut.", "CASP8 mut.", "SOX2 amp.", "CCND1 amp.", "EGFR amp.", "Larynx", "Oral cavity")
ONLY <- c("HPV+", "Leukocytes", "Purity", "Hypomethylated")
QUALITY <- c("RIN", "Read depth")
SETS <- c("TCGA", "CPTAC, TCGA-reference", "CPTAC, own fit")
FONT <- "Liberation Sans"
INK <- "#202b3a"
minus <- \(x) sub("-", "−", x)
block_of <- \(corner) factor(rep(names(GROUPS), lengths(GROUPS))[match(corner, ORDER)], names(GROUPS))

d <- fread(file.path(IN, "readouts.csv"))
own <- fread(file.path(IN, "own_match.csv"))
plate <- fread("figure/fig5/data/B_plate.csv")
stopifnot(setequal(d$set, SETS), setequal(d$readout, c(SHARED, ONLY, QUALITY)), nrow(d) == 12 * (17 + 11 + 11))
d[["block"]] <- block_of(d$corner)
d[["side"]] <- fcase(d$readout %in% SHARED, "a", d$readout %in% ONLY, "b", default = "c")
d[["readout"]] <- factor(d$readout, c(SHARED, ONLY, QUALITY))
wide <- dcast(d[readout %in% SHARED], corner + readout ~ set, value.var = "rho")
agreement <- \(s) sprintf("%.2f", cor(wide[["TCGA"]], wide[[s]]))

theme_set(theme_classic(base_size = 6, base_family = FONT) + theme(
  text = element_text(colour = INK), plot.title = element_text(size = 7, face = "bold"), plot.subtitle = element_text(size = 5.5, colour = "#555555"),
  axis.line = element_blank(), axis.ticks = element_blank(), axis.text.x = element_text(size = 5, colour = INK, angle = 45, hjust = 1, vjust = 1), axis.text.y = element_text(size = 5.5, colour = INK),
  strip.text = element_blank(), strip.background = element_blank(), panel.spacing = unit(0.9, "mm"), plot.margin = margin(2, 2, 1, 2),
  legend.position = "bottom", legend.text = element_text(size = 5), legend.title = element_text(size = 5.5, vjust = 1), legend.key.height = unit(1.3, "mm"), legend.key.width = unit(6, "mm")))

tile <- function(s, tcell, title, subtitle, labels = NAMES) {
  ggplot(d[set == s], aes(readout, factor(corner, rev(ORDER)), fill = rho)) +
    geom_tile(colour = "white", linewidth = 0.25) +
    geom_text(data = d[set == s & fdr < 0.05], aes(label = minus(sprintf("%.2f", rho)), colour = rho > 0.45 | rho < -0.37), size = 5 / .pt, family = FONT) +
    facet_grid(block ~ side, scales = "free", space = "free") +
    scale_colour_manual(values = c(INK, "white"), guide = "none") +
    scale_x_discrete(labels = c("T cells" = tcell)) +
    scale_y_discrete(labels = setNames(labels, 1:12)) +
    scale_fill_gradient2(low = "#4A3A8C", mid = "#F7F7F7", high = "#A3262A", limits = c(-0.7, 0.7), oob = scales::squish, breaks = c(-0.6, 0, 0.6), labels = minus, name = "Spearman ρ (printed if FDR < 0.05)") +
    labs(title = title, subtitle = subtitle, x = NULL, y = NULL)
}
p1 <- tile("TCGA", "TCR reads", "A   TCGA, corners of Figure 5", "502 tumors")
# Plate has no order: explained variance (adjusted R2), every value printed, as in Figure 5B
p_plate <- ggplot(plate, aes("Plate (R²)", factor(corner, rev(ORDER)), fill = R2)) +
  geom_tile(colour = "white", linewidth = 0.25) +
  geom_text(aes(label = sprintf("%.2f", pmax(R2, 0))), size = 5 / .pt, family = FONT, colour = INK) +
  facet_grid(rows = vars(block_of(corner)), scales = "free", space = "free") +
  scale_fill_gradient(low = "#F7F7F7", high = "#A9AEB5", limits = c(0, 0.3), oob = scales::squish, guide = "none") +
  scale_y_discrete(labels = NULL) +
  labs(x = NULL, y = NULL)
p2 <- tile("CPTAC, TCGA-reference", "CD3 staining", "B   CPTAC, TCGA corners as reference", f("109 tumors; agreement with A: r = {agreement('CPTAC, TCGA-reference')}"))
own_label <- own[order(corner), paste0(NAMES[corner], " (", minus(sprintf("%.2f", r_profile)), ")")]
p3 <- tile("CPTAC, own fit", "CD3 staining", "C   CPTAC, corners of its own fit", f("Matched by gene profile (r); agreement with A: r = {agreement('CPTAC, own fit')}"), own_label)
fig <- (p1 + p_plate + plot_spacer() + plot_layout(widths = c(17, 1, 2.2))) / (p2 + p3) + plot_layout(guides = "collect") & theme(legend.position = "bottom")
dir.create(dirname(RAW), showWarnings = F, recursive = T)
svglite::svglite(RAW, width = 180 / 25.4, height = 142 / 25.4, fix_text_size = F, bg = "white")
print(fig)
invisible(dev.off())
