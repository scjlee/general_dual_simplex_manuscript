# Committee review: Figure 2 wording, variance bars and D notation (2026-12-29)

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_abf130d2b9ce4603). Read `AGENTS.md` and "Mathematical Notation" in `README.md` first.

Review the uncommitted changes to Figure 2 and its text. Open `figure/fig2/figure2.png` itself (600 dpi); `out/20261229_fig2_supervisor/A4.png` is a zoom of Panel A. The previous versions are `out/20261229_fig2_supervisor/figure2.png` (before today) and `figure2_backup_03_user-edit.png` (the user's hand edit). The latest artwork edits are in `out/20261229_fig2_supervisor/edit3.py`. See also `git diff -- figure/fig2/caption.md figure/fig2/README.md figure/fig2/figure2_sources.md text/result/figure2.md README.md AGENTS.md todo.md`.

Already decided by the user and their supervisor; report an error in these, but do not reopen matters of taste: the headings "Empirical marginals" and "Any feasible choice tailored to goal"; the three gray notes in 2A, including variance as the example of a free choice; "Define dual simplex projection"; "Marginal-Weighted Dual Simplex Theorem"; `Ω D X`; `diag()` in the artwork with `D_r`, `D_c` in the text; no PDF export. Renaming "Expression" outside Figure 2 and writing the theorem and proof are recorded in `todo.md` for later.

Questions:

1. 2A: is each gray note mathematically correct for the marginals it describes, given that the total is 1? Do the bars agree with the notes and with the drawn matrix? The third-row bars are proportional to the sample variance of each row and column, with values read back from the tile colours. Recompute by hand or by inspection where you can.
2. 2A: the framework is not limited to expression data. Is anything left in 2A–C that assumes it, or that a new reader would misread? Is the variance choice feasible for the drawn matrix?
3. 2C and the text: are all formulas correct with `D` in place of `M`? Is any `M` left in `README.md`, the caption or `text/result/figure2.md`? Is `D` distinct enough from `D_a`, `D_b`, `D_r`, `D_c`?
4. Caption: is every statement correct and consistent with the artwork, including the new sentence on bars and outlines?
5. Layout: overlap, clipping, uneven spacing or misalignment, especially in 2A.

Answer in under 350 words, most serious first. Separate errors from suggestions, and name your model.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
