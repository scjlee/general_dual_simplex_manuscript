# Response: figure code extracted from the analysis scripts

Reviewer: gemini-4-neon (Paseo profile "Advisor - Neon", read only), 2027-01-01. Task: `20270101-0626_neon_figure-code-extraction_review.md`. Condensed by the Lead from the reviewer's final message.

**Verdict:** the extraction changed no filter, sample set, order of genes or samples, seed, scaling type, penalty, step size, iteration limit, tolerance, formula or SVG helper. From the source code, `fit_tcga.R` and `fit_cptac.R` repeat the original computations. No active script in `figure/` reads `analysis/`, `artifact/` or an old path.

| # | Severity | Finding | Done |
|---|---|---|---|
| 1 | Must fix | `fig5/source/single_cell_matrix.R` does not create `out/shared/` | Fixed |
| 2 | Must fix | `fig5/source/kleverov_maps.R` does not create `out/figures/fig5/kleverov-maps/` | Fixed |
| 3 | Must fix | `fig4A/source/prepare.R` does not create `out/figures/fig4A/` | Fixed |
| 4 | Should fix | `fig5/source/sample_quality.R` does not create its folder | Fixed |
| 5 | Should fix | `render_figure5S.R`, `render_figure5S2.R` do not create the `svg/` folder | Fixed |
| 6 | Should fix | `make_figure4S.py` does not create the folder of its output | Fixed |
| 7 | Should fix | `fig5S2/README.md` names the analysis copy of the CPTAC fits | Fixed |
| 8 | Minor | Header of `fit_cptac.R` leaves out the gene filter and solver settings | Added |
| 9 | Minor | Header of `tables_tumor_normal.R` says "Expression sums" | "Empirical marginals" |

**Differences noted, without effect:** `fit_tcga.R` uses 3 instead of 6 processes; diagnostic tables of the original scripts are left out; checks of package version and gene and sample order were added.

**Limits stated by the reviewer:** no script was run and no image was opened. `27_sample_qc.R`, `261225_TCGA-HNSC_biology.Rmd` and the DREAM scripts were not in Git at `8bab641`, so their current copies in `analysis/` were used.

**Check by the Lead after the fixes:** Figures 4A, 4S, 5, 5S and 5S2 were rebuilt from an empty `out/`, with only the stored fits added. Plotted data are byte-identical to the repository; the assembled SVGs of 4A, 5, 5S and 5S2 are byte-identical to those of the unchanged code at `8bab641`, and that of 4S to its master.
