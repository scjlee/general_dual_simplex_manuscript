# Figure 5

Active review target: `figure5.png` (600 dpi). Editable master: `figure5.svg` (180 × 185 mm). Vector export: `figure5.pdf`. Layout approved by the user on 2026-12-27 (draft version 13); fit changed by the user on 2026-12-28 (tumors + normal tissues, 99% distance filter, k = 12). On the same day the user split the former Panel C: the t-SNE maps moved to Supplementary Figure X5 (`figure/fig5S/`), C keeps the heatmap, D shows the malignant cells, and the former D and E became E and F. Caption: `caption.md`. Text: `text/result/figure5_TCGA_draft.md` (rewritten for this fit on 2026-12-28). All measurements: Supplementary Figure X (`figure/fig5S2/`).

Message: GDS resolves stromal, immune and malignant programs in head and neck cancer. The figure does not argue that Empirical marginals are the best choice.

- **Fit:** `out/figures/fig5/fits/tcga/12_{1..8}.rds` from `source/fit_tcga.R` (copies of the fits of `analysis/tcga-hnsc/48-84_fit-settings/67_fit_small_steps_ks.R`, which also covers other k): Empirical marginals, k = 12, steps of 0.001, at most 45,000 iterations, 8 random starts; start 6 has the lowest loss (0.01357), and 7 of 8 starts match every corner of the start with the lowest loss (Spearman ρ > 0.95); the loss of one of them, start 7, was still falling late in the run. GeneralDualSimplex: `package_commit.txt`.
- **Names:** only Immune, Fibroblast, Muscle, Epithelial, HPV-associated, NRF2 and Technical are named. Epithelial was C5 until 2026-12-30 (user: its markers score highest in epithelial cells, Panel C); it is in the Normal group, and C6 keeps its number. The k = 12 panels of the discussion figures use the same names since 2026-12-28 (`out/tcga-hnsc/plots/tumor-normal_q99_empirical/`; before: C1, C3, C6, C9, C10, C11). C numbers there do not match between k.
- **A:** UMAPs of 13,702 genes and 546 TCGA samples (502 tumors, 44 normal tissues), computed together with the 12 fitted corners.
- **B:** first three marker genes of each corner; Spearman correlation of corner proportions with measurements of the same tumors. Numbers: |ρ| ≥ 0.3 and FDR < 0.05. RIN, read depth and plate show why one corner is called Technical. Plate has no order, so its column gives the adjusted R² of ranked proportions on plate, with all values printed. B and F exclude normal tissues. SOX2 amplification misses the selection rule (|ρ| ≥ 0.3 for the same corner, with the same sign, in both cohorts; NRF2 corner 0.28 in TCGA, 0.32 in CPTAC); the user added it on 2026-12-28, and its 0.28 is the only printed correlation with |ρ| < 0.3.
- **C:** mean marker scores per cell type in GSE181919.
- **D:** malignant cells of GSE181919 (UMAP coordinates of Kleverov et al.): HPV status and the seven corners with their highest mean score in malignant cells, without Technical (user, 2026-12-28).
- **E:** HPV-associated corner against HPV status, TCGA tumors with known status, and single-cell samples with at least 20 malignant cells (including lymph nodes).
- **F:** CPTAC tumors with corner proportions estimated from the fixed TCGA profiles: measurements shared with B, and marker proteins.

Labels changed after the story review of 2026-12-27: the title of A names GDS, the marginals and k = 12; B says what is correlated. On 2026-12-28 the user changed "Expression sums" to "Expression marginals" (as in Figure 2; "Empirical marginals" since 2026-12-29) and "share" to "proportion", and removed the grey note on the choice of readouts from F; the caption states how they were chosen. Empirical against Uniform marginals: `text/result/supplementary_table1_draft.md`.

## Files

- `data/`: plotted values only, without tumor or cell identifiers; file names start with the panel letters (renamed on 2026-12-28 after the split of Panel C). `A_tumors.csv` holds one row per TCGA sample (tumors and normal tissues), `E_tumors.csv` one row per tumor with known HPV status, both without identifiers. The user approved committing them (tumors on 2026-12-27, normal tissues on 2026-12-28). Tables with tumor barcodes stay out of Git.
- `source/tables_tumor_normal.R`: makes all analysis tables of the current figure in the ignored folder `out/figures/fig5/tables/`; `source/label_offsets_tumor_normal.R` holds the label positions of A. Run on the former fit, the script reproduces the former figure data (readout ρ identical; FDR differs by at most 0.014, because RIN and read depth add 24 tests).
- Upstream scripts in `source/`, added on 2027-01-01 so that the figure needs no other code folder. They hold the unchanged code of the analysis scripts named in their headers, reduced to what the figure uses: `fit_tcga.R` and `fit_cptac.R` (fits), `sample_quality.R` (plate, RIN, read depth), `single_cell_matrix.R` and `kleverov_maps.R` (single cells). `hnsc_functions.R` is a fixed copy of the functions in `analysis/`.
- `source/score_maps_all_corners.R`: marker scores of all corners on the maps of D and Supplementary Figure X5 (`out/figures/fig5/tables/score_maps/`), from which the user picked the maps.
- Scripts of the former figure: `analysis/tcga-hnsc/former-figure5/`; their tables: `out/tcga-hnsc/former-figure5/`. The remaining numbers of the Results text: `analysis/tcga-hnsc/paper-text/figure5_text_numbers.R`.

## Rebuild

```sh
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1
# only if out/ is empty; stored fits are not repeated
Rscript figure/fig5/source/fit_tcga.R
Rscript figure/fig5/source/fit_cptac.R
Rscript figure/fig5/source/sample_quality.R
Rscript figure/fig5/source/single_cell_matrix.R   # stops if the matrix exists
Rscript figure/fig5/source/kleverov_maps.R
# the figure
Rscript figure/fig5/source/tables_tumor_normal.R   # analysis tables, from the stored fit
Rscript figure/fig5/extract_data.R      # data/, from the analysis tables
Rscript figure/fig5/render_plots.R      # out/figures/fig5/svg/raw.svg
python3 -B figure/fig5/assemble.py out/figures/fig5/svg/figure5_new.svg
# then one of the two:
cp out/figures/fig5/svg/figure5_new.svg figure/fig5/figure5.svg              # full rebuild; only if the master has no hand edits
python3 -B figure/fig5/assemble.py --refresh data-panelB-readouts   # after hand edits: name every group that changed
# exports always come from the master figure5.svg
inkscape figure/fig5/figure5.svg --export-type=png --export-dpi=600
inkscape figure/fig5/figure5.svg --export-type=pdf
```

`figure5_reproduce.Rmd` **reproduces the former figure** (tumors only, 99.9% filter) and has not been updated. It is a separate, standalone route: it downloads the public data, refits all models, draws Panels A to E and lists every number of the text next to its recomputed value. It does not write to `data/` or to the figure.

`assemble.py` never overwrites an existing file unless `--refresh` is used. Each panel is an Inkscape layer; data groups are named `data-panel<letter>-<plot>`.

## Notes

- Text is 5–7 pt, lines 0.4–0.6 pt. Dense point clouds (genes, cells) are embedded images at 600 dpi; everything else is vector.
- White outlines of map labels use the SVG property `paint-order`. Inkscape and the PDF show them correctly; if Illustrator does not, open the PDF.
- Differences between the former figure (tumors only) and its draft version 13: tumors in A are vector points, lines were set to 0.4–0.6 pt, the diamonds in the subtitles of A are shapes, and the drawing order of overlapping marker genes is now fixed. Printed labels and numbers were identical.
- Reviews: `artifact/handoff/20261227-0145_committee_fig5_review_response.md`, `20261227-0230_committee_fig5_review2_response.md`, `20261227-0251_astra_hpv_proliferation_review_response.md`; current fit: `20261228-1431_astra_fig5_tumor-normal_review_response.md`, `20261228-1502_astra_fig5_split_review_response.md`.
