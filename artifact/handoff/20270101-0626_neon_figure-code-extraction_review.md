# Review: figure code extracted from the analysis scripts

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`, branch `main`, HEAD `8bab641` plus **uncommitted** changes in the working tree. Package: `GeneralDualSimplex` 0.49.0 (`69f2b577787720e0595f7cd17d2318c22e84a67e`), read only at `../general_dual_simplex`.

## Background

Folders were re-organized on 2027-01-01 so that each figure is self-contained: a script in `figure/` reads only `figure/`, `data/`, `out/figures/` and `out/shared/`. Code that Figures 4A and 5 need was copied or reduced from analysis scripts. Nothing was refitted: the new fit scripts were checked only up to the gene filter and by comparison with stored fits. That makes errors in the fit settings the most important thing to find.

`artifact/workflow/20270101_moves.tsv` translates old paths to new ones. Originals in Git: `git show HEAD:<old path>` (old analysis folder: `artifact/20261224_fig5_tcga_hnsc/`). Some originals were never tracked; their current version is in `analysis/`.

## Compare

| New | Original (now in) |
|---|---|
| `figure/fig5/source/fit_tcga.R` | `analysis/tcga-hnsc/48-84_fit-settings/67_fit_small_steps_ks.R`, tumors + normals, k = 12 |
| `figure/fig5/source/fit_cptac.R` | `analysis/tcga-hnsc/reports/261226_CPTAC-HNSC_k12.Rmd` |
| `figure/fig5/source/sample_quality.R` | `analysis/tcga-hnsc/27-47_tumor-only-fit/27_sample_qc.R` |
| `figure/fig5/source/single_cell_matrix.R` | `analysis/tcga-hnsc/reports/261225_TCGA-HNSC_biology.Rmd` |
| `figure/fig5/source/hnsc_functions.R` | `analysis/tcga-hnsc/shared/hnsc_functions.R` |
| `figure/fig5/source/{kleverov_maps,tables_tumor_normal,score_maps_all_corners}.R` | the same files at HEAD |
| `figure/fig4A/source/{fun,prepare,size_factors,raw_counts}.R` | `analysis/dream/{fun,01_prepare,01b_size_factors,17_raw_counts}.R` |
| `figure/shared/svg_master.py` | `figure/fig1/assemble_layout.py` at HEAD |
| `figure/shared/svg_plot.py` | `figure/fig5/assemble.py` at HEAD |
| `figure/shared/simulation_helpers.R` | `figure/fig1/simulation_helpers.R` at HEAD |
| assemble, extract and render scripts of fig1, fig3, fig4A, fig5, fig5S, fig5S2 | the same files at HEAD |

## Questions

1. Does any new script change a filter, sample set, seed, penalty, step size, number of iterations, tolerance, scaling type, order of steps or any formula? Compare line by line.
2. Would `fit_tcga.R` and `fit_cptac.R`, run with an empty output folder, repeat the original computation? Check seeds, random-number kind, parallel settings and order of genes and samples.
3. Do the header comments state the settings correctly?
4. Does any script in `figure/` still read `analysis/`, `artifact/` or an old path, including paths assembled from pieces (`paste0`, `glue`, `file.path`)?
5. Does a script read a file that no script in `figure/` or `data/` provides? Is the run order in `figure/fig5/README.md` and `figure/fig4A/README.md` correct and complete?

## Answer

For each finding: severity (must fix, should fix, minor), file and line, original line, new line, consequence. Then a list of what you compared and found equal. Do not propose style changes.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
