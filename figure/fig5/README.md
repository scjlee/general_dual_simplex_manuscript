# Figure 5

Active review target: `figure5.png` (600 dpi). Editable master: `figure5.svg` (180 × 185 mm). Vector export: `figure5.pdf`. Layout approved by the user on 2026-12-27 (draft version 13). Caption: `caption.md`. Text: `text/result/figure5_TCGA_draft.md`.

Message: GDS resolves stromal, immune and malignant programs in head and neck cancer. The figure does not argue that Expression sums are the best choice.

- **A:** UMAPs of 13,943 genes and 502 TCGA tumors, computed together with the 12 fitted corners (Expression sums, k = 12).
- **B:** first three marker genes of each corner; Spearman correlation of shares with measurements of the same tumors. Numbers: |ρ| ≥ 0.3 and FDR < 0.05.
- **C:** marker scores in single cells of GSE181919. Coordinates are those of Kleverov et al.
- **D:** HPV-associated corner against HPV status, TCGA tumors and single-cell samples.
- **E:** CPTAC tumors with shares estimated from the fixed TCGA profiles: measurements shared with B, and marker proteins.

Labels changed after the story review of 2026-12-27: the title of A names GDS, Expression sums and k = 12; B says what is correlated; E says that the readouts were chosen for agreement. Expression against Uniform sums: `text/result/supplementary_table1_draft.md`.

## Files

- `data/`: plotted values only, without tumor or cell identifiers. `D_tumors.csv` and `A_tumors.csv` hold one row per TCGA tumor without identifiers; the user approved committing them on 2026-12-27. Tables with tumor barcodes stay out of Git.
- `source/`: unchanged copies of the scripts that made the analysis tables in the ignored folder `out/20261226_fig5_draft/`. Order: `extract.R`, `umap.R`, `umap_v3.R`, `tables_v4.R`, `kleverov_maps.R`, `tables_v5.R`; `label_offsets*.R` hold label positions. Tables for B and E come from `artifact/20261224_fig5_tcga_hnsc/` (`42_cptac_validation.R`, `45_all_readouts.R`, `biology_k12_k13_overview.csv`). They read stored fits in `out/` and public data in `~/data/`.

## Rebuild

```sh
Rscript figure/fig5/extract_data.R      # data/, from the analysis tables
Rscript figure/fig5/render_plots.R      # out/fig5_svg/raw.svg
python3 -B figure/fig5/assemble.py out/fig5_svg/figure5_new.svg
python3 -B figure/fig5/assemble.py --refresh data-panelB-readouts   # after hand edits: replaces only the named groups
inkscape figure/fig5/figure5.svg --export-type=png --export-dpi=600
inkscape figure/fig5/figure5.svg --export-type=pdf
```

`figure5_reproduce.Rmd` is a separate, standalone route: it downloads the public data, refits all models, draws Panels A to E and lists every number of the text next to its recomputed value. It does not write to `data/` or to the figure.

`assemble.py` never overwrites an existing file unless `--refresh` is used. Each panel is an Inkscape layer; data groups are named `data-panel<letter>-<plot>`.

## Notes

- Text is 5–7 pt, lines 0.4–0.6 pt. Dense point clouds (genes, cells) are embedded images at 600 dpi; everything else is vector.
- White outlines of map labels use the SVG property `paint-order`. Inkscape and the PDF show them correctly; if Illustrator does not, open the PDF.
- Differences from draft version 13: tumors in A are vector points, lines were set to 0.4–0.6 pt, the diamonds in the subtitles of A are shapes, and the drawing order of overlapping marker genes is now fixed. Printed labels and numbers are identical.
- Reviews: `artifact/handoff/20261227-0145_committee_fig5_review_response.md`, `20261227-0230_committee_fig5_review2_response.md`, `20261227-0251_astra_hpv_proliferation_review_response.md`.
