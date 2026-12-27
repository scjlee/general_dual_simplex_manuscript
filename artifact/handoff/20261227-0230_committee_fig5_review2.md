# Committee review 2: Figure 5 (TCGA-HNSC) v13, caption and text

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Read `AGENTS.md` first. All Figure 5 work is uncommitted.

## Question

Is Figure 5 v13 with its caption and Results text correct, supported and clear? Were the problems of the first review solved, and did the fixes add new ones?

## What to review

- Figure: `out/20261226_fig5_draft/figure5_draft_v13.png` (.pdf beside it), code `plot_v13.R`. Open the image itself.
- Text and caption: `text/result/figure5_TCGA_draft.md`; the version reviewed before is `out/20261226_fig5_draft/figure5_TCGA_draft_v11_reviewed.md`. The comment at its end lists sources, facts for Methods and known limits.
- Planned supplement: `out/20261226_fig5_draft/figure5_supp_readouts.png` (Fig. X), `corner_correlation_tcga_cptac.png` (Fig. Y).
- First review: `artifact/handoff/20261227-0145_committee_fig5_review.md` (brief) and `..._response.md` (summary and what was done).
- Code changed since then: `artifact/20261224_fig5_tcga_hnsc/44_shared_readouts.R` and `45_all_readouts.R` (tumor site codes), `out/20261226_fig5_draft/tables_v5.R` (control genes of the marker score). Tables: `all_readouts.csv`, `shared_readouts.csv` in the first folder, `celltype_v5.csv`, `cells_v5.csv`, `hpv_sc_v5.csv` in the second.

## Decisions the author has made

- Expression sums, k = 12, 502 primary tumors. No new fits, no split tests. No AUCell.
- Markers: at least twofold over the next corner, at most 100. Shares: negatives set to 0, then rescaled to sum to 1.
- Panel C heatmap: color scaled per row with printed means. The caption warns about rows near zero.
- Panels B and E show selected measurements, all of them in the supplement. No scatter plot in the main figure.
- The six squamous, HPV and NRF2 corners are grouped as "Squamous/tumor". The technical corner stays and is named in the text only.

These are settled: comment only if you have new evidence that one of them makes a statement false.

## Known open points (no need to report)

Methods are not written. Supplementary figures have no numbers yet. The last sentence of `text/result/figure4_draft.md` promises a comparison of sums on biological data that Figure 5 does not show. The artwork is not yet an editable SVG.

## Please check

1. Each finding of the first review: solved, partly solved or not solved.
2. The two code changes: are they correct, and do the figure, text and caption use the new values?
3. Every number in the text, caption and figure against the CSV files. List each mismatch with its source.
4. Claims: anything stronger than the evidence, or wrong. Also say where the text is now more hedged than the evidence requires.
5. Caption: complete, matches v13, below 300 words.
6. Clarity: sentences or labels a reader would misunderstand. Suggest replacement wording.

## Answer format

At most 700 words. Start with a verdict (ready, minor changes, major changes). Separate "must fix" from "optional". Give location, problem, evidence (file and value) and proposed wording or fix for each. End with what you checked and found correct.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
