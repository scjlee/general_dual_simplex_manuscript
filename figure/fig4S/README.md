# Supplementary Figure X4: asymmetric maps of correspondence analysis

Active review target: `figure4S.png` (600 dpi). Editable master: `figure4S.svg` (180 × 96 mm). `figure4S.pdf` (not tracked) still shows the former version with three panels. Caption draft: `caption.md`. X4 is a placeholder until all supplementary figures are decided (user, 2026-12-27); file and folder names keep `4S` until then.

Message (user, 2026-12-27): positions in CA depend on the scaling, while GDS finds shared components that link the two sets of coordinates.

- **A, B:** asymmetric maps; performers (A) or tasks (B) in standard coordinates. The symmetric map, formerly panel C, is Figure 4E since 2026-12-29 and was removed here (user).
- Points and corners are those of Figure 4 (`figure/fig4/data/`, coordinate descent); nothing is refitted. Corners are divided by the same singular values as the points of their set. Equal numbers mark the two corners of one component (user, 2026-12-27; the grey connecting lines of the reviewed version were removed).
- Nearest tasks are computed from the two plotted axes (`data/nearest.csv`).

## Limits

- Don't write that CA mismatches tasks and performers. Map A places Repairs next to Husband (0.06) and Holidays next to Jointly (0.12). The point is that the reader has to know which scaling was used.
- Equal corner weights in all maps follow from the algebra. They are barycentric coordinates and can be negative (Repairs, Wife), so don't call them proportions. They do not show that GDS is right.
- Some nearest tasks win by little: in the symmetric map (Figure 4E), Husband is 0.42 from Driving and 0.45 from Repairs; Jointly is 0.42 from Holidays and 0.43 from Finances.
- The two corners of a component also lie apart (up to 1.09 in B). GDS pairs them by the fit, in which the link `Ω D X = Σ` holds approximately (`figure/fig4/README.md`).

Reviewed by gpt-6.3-astra, 2026-12-27: calculation correct; its five suggestions on wording and marks are applied; the positions in A and B are unchanged since then (`artifact/handoff/20261227-1900_astra_fig4S_review_response.md`).

## Rebuild

```sh
Rscript -e 'rmarkdown::render("figure/fig4S/figure4S_components.Rmd")'   # calculation and checks; writes data/*.csv
python3 -B figure/fig4S/make_figure4S.py out/figures/fig4S/figure4S_new.svg            # never overwrites an existing file
```
