# Supplementary Figure X5: marker scores of all corners in all cells

Active review target: `figure5S.png` (600 dpi). Editable master: `figure5S.svg` (180 × 200 mm). Vector export: `figure5S.pdf`. Caption draft: `caption.md`. X5 is a placeholder until all supplementary figures are decided.

The user moved the t-SNE maps of Figure 5 here on 2026-12-28. Corner names, scores and colors are those of Figure 5; the data are in `data/cells.csv.gz` (no cell or sample identifiers).

## Limits

- Each map has its own color scale. The scale of the HPV-associated map runs only from −0.03 to 0.07 (after clipping at the 1st and 99.8th percentile), so its dark cells have low scores.
- C5: 208 of the 217 epithelial cells with a score above 0.1 come from one normal hypopharynx sample (N38).

## Rebuild

```sh
Rscript figure/fig5/extract_data.R        # also writes figure/fig5S/data/
Rscript figure/fig5S/render_figure5S.R    # out/figures/fig5/svg/raw_S.svg
python3 -B figure/fig5S/assemble.py out/figures/fig5/svg/figure5S_new.svg   # new file; stops if it exists
cp out/figures/fig5/svg/figure5S_new.svg figure/fig5S/figure5S.svg          # only if the master has no hand edits
inkscape figure/fig5S/figure5S.svg --export-type=png --export-dpi=600
inkscape figure/fig5S/figure5S.svg --export-type=pdf
```
