# Supplementary Figure X: all measurements in TCGA and CPTAC

Active review target: `figure5S2.png` (600 dpi). Editable master: `figure5S2.svg` (180 × 142 mm). Vector export: `figure5S2.pdf`. Caption draft: `caption.md`. X is a placeholder until all supplementary figures are decided.

Built on 2026-12-28 for the fit of Figure 5 (tumors + normal tissues, 99% distance filter, k = 12). It replaces the former drafts of Supplementary Figures X and Y: Panel C now also gives the match of the gene profiles.

- **A, B:** all measurements behind Figures 5B and 5F.
- **C:** stored fit of CPTAC alone (`out/figures/fig5/fits/cptac/`, from `figure/fig5/source/fit_cptac.R`, 109 tumors, 99.9% filter); nothing was refitted. This fit has no normal tissues, unlike the TCGA fit.
- Data: `data/readouts.csv`, `data/own_match.csv`, `figure/fig5/data/B_plate.csv` (no identifiers), from `figure/fig5/source/tables_tumor_normal.R` and `figure/fig5/extract_data.R`.

Reviewed by gpt-6.3-astra on 2026-12-28, with the Results text (`artifact/handoff/20261228-1513_astra_fig5_results_review_response.md`).

## Rebuild

```sh
Rscript figure/fig5/extract_data.R          # also writes figure/fig5S2/data/
Rscript figure/fig5S2/render_figure5S2.R    # out/figures/fig5/svg/raw_S2.svg
python3 -B figure/fig5S2/assemble.py out/figures/fig5/svg/figure5S2_new.svg   # new file; stops if it exists
cp out/figures/fig5/svg/figure5S2_new.svg figure/fig5S2/figure5S2.svg         # only if the master has no hand edits
inkscape figure/fig5S2/figure5S2.svg --export-type=png --export-dpi=600
inkscape figure/fig5S2/figure5S2.svg --export-type=pdf
```
