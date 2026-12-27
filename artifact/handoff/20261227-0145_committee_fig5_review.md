# Committee review: Figure 5 (TCGA-HNSC), caption and text

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Read `AGENTS.md` first. Everything for Figure 5 is uncommitted and has not been reviewed before.

## Question

Is Figure 5 with its caption and Results text correct, supported by the data, and clear to a reader of a computational biology methods journal? What must change before it is final?

## What to review

- Figure: `out/20261226_fig5_draft/figure5_draft_v11.png` (.pdf beside it), code `plot_v11.R`. Open the image itself.
- Text and caption: `text/result/figure5_TCGA_draft.md`. The comment at its end lists sources and known limits.
- Planned supplement: `out/20261226_fig5_draft/figure5_supp_readouts.png` (Fig. X), `corner_correlation_tcga_cptac.png` (Fig. Y).
- Analysis code and tables in `artifact/20261224_fig5_tcga_hnsc/`: `42_cptac_validation.R`, `43_corner_correlation.R`, `44_shared_readouts.R`, `45_all_readouts.R`, their CSV files, and `hnsc_functions.R`; `out/20261226_fig5_draft/tables_v4.R` (markers, marker scores, shares).
- For the story: `text/result/figure1.md` to `figure4.md` and the figures in `figure/`.

## Decisions the author has made

- Expression sums, k = 12, 502 primary tumors. No new fits, no split tests.
- Markers: at least twofold over the next corner, at most 100. Shares: negatives set to 0, then rescaled to sum to 1.
- Panel C heatmap: color scaled per row, mean scores printed.
- Panels B and E show selected measurements; all of them go to the supplement. No scatter plot of the two cohorts in the main figure.
- The mucosal corner is grouped as malignant. The technical corner stays in the figure and is named in the text only.

You may disagree with a decision, but mark it as such and give evidence.

## Please check

1. Numbers: compare every number in the text, caption and figure with the CSV files. List each mismatch with its source.
2. Code: errors in 42 to 45 (sample matching, gene matching, sign, corner order, weights, FDR) that change a shown result.
3. Claims: wording stronger than the evidence, missing limits, circularity (measurements chosen because they agree; marker proteins and shares from the same tumors), and whether "reference-based deconvolution" is a fair name for weighted least squares on fixed corner profiles.
4. Caption: does it define all that is shown, and does it match the figure?
5. Figure: legibility at 180 mm width, labels, colors, and panels a reader could misread.
6. Story: does the section follow from Figures 1 to 4, and is anything unnecessary?

## Answer format

At most 900 words. Start with a verdict (ready, minor changes, major changes). Then findings ordered by severity, each with location, problem, evidence (file and value) and proposed fix. End with what you checked and found correct.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
