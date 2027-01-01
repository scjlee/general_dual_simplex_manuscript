# Figure 4A: DREAM mixtures (candidate for Figure 4)

Active review target: `figure4A.png` (600 dpi). Editable master: `figure4A.svg` (180 × 138 mm). Vector export: `figure4A.pdf`. Caption draft: `caption.md`.

Status, 2026-12-27: mock with real results, requested by the user, who will decide on Figure 4 later. The name marks a candidate, not a panel. The current Figure 4 (correspondence analysis) in `figure/fig4/` is unchanged. Reviewed by gpt-6.3-astra and gemini-4-neon in two rounds (`artifact/handoff/20261227-0454_committee_fig4A_review_response.md`).

Message: in real RNA mixtures with known proportions, the marginals decide which genes do harm: mainly rare genes for Uniform, abundant genes for Empirical and Landa (clear for the subspace, weak for the deconvolution).

- **A:** known proportions and gene groups. Rare: mean below 1 count per million. Abundant: 400 highest means.
- **B:** variance of `Z` (without its first singular component) by gene group, all detected genes. New. "Not explained" = variance left after regression on the known proportions, divided by the mean left after regression on proportions with shuffled samples (1,000 shuffles). Sample depth (total of coding, non-mitochondrial genes) stays in place in both. The first version adjusted by degrees of freedom instead and overestimated the explained share of abundant genes, as shuffled proportions showed (committee, round 1). With the total of all genes as depth (`depth = all` in `B_variance.csv`), the plotted means change by less than 2 points of variance for Uniform and Empirical and by up to 8 points for Landa (single datasets: up to 5 and 13 points).
- **C:** subspace score on raw counts, mean over 12 cell types. New; it replaces the TPM sweep of the pilot. All 312 scalings converged. With shuffled samples the mean score is between −0.02 and 0.02 for every plotted gene set, dataset and choice of marginals (168 cases, 200 shuffles each; `out/archive/2026-12/20261227_fig4A_committee/calibration_filters.csv`).
- **D:** stored deconvolutions, `out/figures/fig4A/raw_counts.csv`.

Check: subspace scores and gene numbers of the four gene sets in D match the stored values in all 48 runs (differences below 1e-15; `extract_data.R` stops if gene numbers differ).

## Limits

- Abundant genes: removing them raises the subspace score of Empirical from 0.65 to 0.76, higher in all four datasets, but lowers the deconvolution error by only 0.04 on average (95% interval −0.003 to 0.08; Landa 0.06, 0.02 to 0.11; `out/dream/tables/contrasts.csv`).
- Filtered Uniform is as good as or better than the other choices. Don't claim higher accuracy for GDS.
- "Not explained" contains misfit of the mixing model, not only noise.
- Four datasets from the same purified cells are not four independent confirmations. The cut-offs are our choice; the number of components comes from the truth.
- Not shown: Empirical and Landa agree less between random starts, and every choice underestimates cancer in DS1 and DS2 (12 to 27% on average against 74%).

## Rebuild

All code is in this folder; `source/` holds copies of the scripts of `analysis/dream/` that the figure needs. Intermediate files are in `out/figures/fig4A/` (ignored). Versions and checksums: `package_commit.txt` (written before 2027-01-01, with the former folder names; the files are the same).

```sh
Rscript figure/fig4A/source/prepare.R        # input.rds from data/
Rscript figure/fig4A/source/size_factors.R   # input_s.rds
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript figure/fig4A/source/raw_counts.R 3   # deconvolutions of D; stored fits are not repeated
OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 Rscript figure/fig4A/extract_data.R 4
Rscript figure/fig4A/render_plots.R                                    # out/figures/fig4A/svg/raw.svg
python3 -B figure/fig4A/assemble.py out/figures/fig4A/svg/figure4A_new.svg     # new file, never overwrites
python3 -B figure/fig4A/assemble.py --refresh data-panelB-variance     # after hand edits: replaces only the named groups
inkscape figure/fig4A/figure4A.svg --export-type=png --export-dpi=600
inkscape figure/fig4A/figure4A.svg --export-type=pdf
```
