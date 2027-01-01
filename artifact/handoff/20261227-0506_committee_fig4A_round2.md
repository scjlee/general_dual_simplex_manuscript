# Committee: Figure 4A, round 2 (last)

You reviewed version 1. Version 2 is in place: `figure/fig4A/figure4A.png` (.svg, .pdf), `caption.md`, `README.md`, `extract_data.R`, `render_plots.R`, `assemble.py`, `data/`. Version 1: `out/20261227_fig4A_committee/figure4A_v1.png`, `caption_v1.md`, `B_variance_v1.csv`.

## What the Lead tested and changed

1. **Panel B, chance adjustment.** Test: shuffle the samples of the known proportions (`out/20261227_fig4A_committee/calibration.R`, `calibration.csv`). The old adjustment was calibrated for rare genes (unexplained fraction about 1.00) but not for abundant ones (0.77 for Expression): sample depth, and with it ribosomal and mitochondrial RNA, counted as explained. The design had rank 13 in all 12 cases.
   Now: "Not explained" = variance left after regression on the known proportions, divided by the mean left after regression on shuffled proportions (1,000 shuffles, depth kept in place). Bar heights are unchanged. Explained part of the abundant genes under Expression: 20% before, 15% now. Neon's variant, depth as the total of all genes, is stored as a check (`depth = all`).
2. **Panel C.** Astra doubted that 0 is the level expected by chance. With shuffled samples the mean score is 0.00 for all three choices of sums (each dataset within 0.02), so the caption keeps this statement, now with "average for shuffled proportions".
3. **Headings and headline.** B "The sums weight different genes"; C "Which filter helps depends on the sums"; caption headline "the choice of row and column sums changes which gene filter improves recovery".
4. **Caption.** "First singular component"; start chosen by lowest loss; matching by absolute correlation and rescaling without cancer; meaning of the dashed lines; weak deconvolution gain for abundant genes with interval; underestimated cancer; agreement of starts.
5. **Marks.** A: gene counts, numbers of mixtures, "RNA proportion", no dashed line. C: Landa dashed, as in Figure 3. D: note names 11 cell types without cancer.

Not adopted: another order of the gene sets in D (kept in the order of C); arrow in the axis title of C; "Unexplained after adjustment" as a label, because the new comparison needs no adjustment by degrees of freedom.

## Questions

1. Is the new split in B correct and correctly described? Check `extract_data.R`, section B, and `data/B_variance.csv`.
2. Are your "must fix" points solved? List those that are not.
3. Did version 2 add a new error in figure, caption or README? Check every number.
4. Verdict: ready, minor or major changes. Anything still open must be a concrete change with exact wording.

At most 400 words. No new wishes that you would not call "must fix".

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
