# Fresh review: Figure 2D third example and final caption

Open `figure/fig2/figure2.png` first and look at Panel D. Then read `figure/fig2/caption.md`, `figure/fig2/panelD/project_arbitrary.R`, its two CSV files, `figure/fig2/figure2_sources.md`, the last two entries of `artifact/decisions.md`, and as needed `figure/fig2/backup_20261218/panelC/` (archived inputs), `text/method/method.md` and `text/result/figure4.md`.

The third example now uses equal column sums and 10-fold larger row sums for the 50 simulated markers of component 3. The Uniform and Expression point clouds are unchanged.

Check:

1. Script: reconstruction of `V` from the archived Expression coordinates and sums, the choice of marker rows, the scaling, the projection, the axis signs and the checks. Do the CSV files match the description (50 rows at 10-fold, equal column sums, totals of 1)?
2. Drawn points against the CSV: pick a few ids in `figure2.svg` (groups `D_arbitrary_feature_dots`, `D_arbitrary_sample_dots`, and the vertices). Feature mapping: x = 137.4 + 11.09·dim2, y = 164.8 − 11.09·dim3. Sample mapping for this plot only: x = 165.8 + 16.897·dim2, y = 164.8 − 16.897·dim3. Are its ticks (±0.4) placed correctly?
3. Header wording: "Original DualSimplex (Fig. 1)", "Reproduce classical correspondence analysis", "For example, 10× row sums for markers of component 3". Is each correct and clear? Does `text/result/figure4.md` support the second one, and what exactly is reproduced?
4. Every caption sentence for D, including "coordinates are not comparable between scalings" and "Axis signs follow Expression". Does the different axis range of the third sample plot need a mention? The caption has 297 of 300 words.
5. Statements in `figure2_sources.md` and `artifact/decisions.md` that disagree with the current figure.

Verdict (accept, accept with changes, reject), then findings as "must fix" or "optional" with location and exact wording. Do not invent problems. Under 400 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
