# Makes all slide figures for both marginals from stored fits. Run from the repository root. The two sets of objects stay in runs$Empirical and runs$Uniform.
# The environments do not see the global workspace, so nothing of one run can be used by the other.
for (p in c("data.table", "magrittr", "ggplot2", "patchwork", "GeneralDualSimplex")) library(p, character.only = TRUE)
SCRIPTS <- setdiff(list.files("analysis/tcga-hnsc/slides_choice-of-k", "^[0-9]+_.*R$", full.names = TRUE), c("analysis/tcga-hnsc/slides_choice-of-k/00_run.R", "analysis/tcga-hnsc/slides_choice-of-k/02_plots.R", "analysis/tcga-hnsc/slides_choice-of-k/15_no_filter.R", "analysis/tcga-hnsc/slides_choice-of-k/11_uniform_vs_empirical_k12.R", "analysis/tcga-hnsc/slides_choice-of-k/13_lower_marker_threshold.R", "analysis/tcga-hnsc/slides_choice-of-k/14_marker_expression_k12.R"))
runs <- list()
for (m in c("Empirical", "Uniform")) {
  runs[[m]] <- new.env(parent = as.environment(2))
  runs[[m]][["MARGINALS"]] <- m
  for (s in SCRIPTS) {
    cat("\n====", m, basename(s), "\n")
    source(s, local = runs[[m]])
  }
}
source("analysis/tcga-hnsc/slides_choice-of-k/11_uniform_vs_empirical_k12.R")  # uses both runs
source("analysis/tcga-hnsc/slides_choice-of-k/13_lower_marker_threshold.R")  # log2FC-0.5/
for (m in names(runs)) source("analysis/tcga-hnsc/slides_choice-of-k/14_marker_expression_k12.R", local = runs[[m]])
