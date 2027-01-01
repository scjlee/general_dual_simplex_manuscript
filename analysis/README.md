# Analysis code

Code only. Results go to `out/<project>/` (index: `out/INDEX.md`), notes to `artifact/<topic>/`. Run every script from the repository root. Code of the figures is in `figure/`.

| Folder | Contents | Results |
|---|---|---|
| `tcga-hnsc/shared/` | Functions used by most scripts | |
| `tcga-hnsc/01-26_first-analysis/` | First fits (490 tumors), validation, comparison of gene sets and solvers | `out/tcga-hnsc/fits/first-analysis/`, `tables/` |
| `tcga-hnsc/27-47_tumor-only-fit/` | Sample quality, counts, CPTAC and other checks of the former main fit (502 tumors, 99.9% filter) | `out/tcga-hnsc/fits/`, `tables/` |
| `tcga-hnsc/48-84_fit-settings/` | Filters, k, step sizes, marginals, tumors with normal tissues | `out/tcga-hnsc/fits/`, `plots/` |
| `tcga-hnsc/reports/` | R Markdown reports; each names its render command | `out/tcga-hnsc/reports/` |
| `tcga-hnsc/slides_choice-of-k/` | Slides of 2026-12-30 (`00_run.R` runs the others; `02_plots.R` and `15_no_filter.R` run separately) | `out/tcga-hnsc/slides/` |
| `tcga-hnsc/gds-report/` | Short GDS report on TCGA-HNSC | `out/tcga-hnsc/fits/gds-report_k12/` |
| `tcga-hnsc/former-figure5/` | Scripts of the former Figure 5 | `out/tcga-hnsc/former-figure5/` |
| `tcga-hnsc/paper-text/` | Numbers quoted in the text that no figure table holds | `out/figures/fig5/tables/text_numbers.log` |
| `dream/` | DREAM benchmark | `out/dream/` |
| `tcga-brca/` | Breast cancer | `out/tcga-brca/` |
| `simulation/` | Noise, storage and scaling checks | `out/simulation/` |

Script numbers and names did not change on 2027-01-01, so notes that name a script still point to the right one.
