# Fresh Cross-Provider Review Request (Advisor - Opus 5.5): Revised `text/result/figure3.md` and Restored Figure 3

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working tree atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Workspace ID:** `wks_693d7232ef14b49a`
- **Active Figure 3 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig3/figure3.png` (600 dpi; restored from `figure/fig4/figure4.png`)
  - Editable master: `figure/fig3/figure3.svg` (not regenerated)
- **Supplementary Figure 2S:**
  - Active visual review target: `figure/fig2S/figure2S.png` (editable master `figure/fig2S/figure2S.svg`)

## Scope of Review

The user restored `figure/fig4/` as `figure/fig3/` (keeping `Uniform`, `Expression`, and `Landa` in main Figure 3, keeping `Homoskedastic` and `QVF` in Supplementary Figure 2S, and leaving `text/result/figure2.md` unchanged with no early CA pointer). We drafted the revised `text/result/figure3.md` and updated `artifact/decisions.md` and `todo.md`.

Please audit `text/result/figure3.md` independently for:
1. **Numerical accuracy:** Verify every cited percentage, median `σ_4/σ_3`, median RMSE, fold-change, and matched win count against `figure/fig3/panel{A,B,C,D}/input_data.rds` and `figure/fig2S/panelD/input_data.rds` (plus `figure/fig3/figure3.png` and `figure/fig2S/figure2S.png`).
2. **Mathematical & statistical precision:** Check the Landa embedding description (`../general_dual_simplex/R/dso-scaling.R`, `ScaleDSO`), Expression entry multiplier `1/√(R_i C_j)`, rank-1 equivalence caveat, Panel B covariance/bin-balance phrasing, Panel D projection description (`../general_dual_simplex/R/benchmark.R`), and causal/evidential discipline (no unsupported causal claims or "confirms/proves" without evidence that could show otherwise).
3. **Bridge & terminology alignment:** Check continuity from `text/result/figure2.md` (and `text/result/figure1.md` / `README.md` notation) and the closing bridge to Figure 4 (CA connection), respecting the user's decision not to add CA to Figure 2.
4. **Clarity & journal fit:** Flag any awkward wording, overstatements, or remaining mismatches between `text/result/figure3.md` and `figure/fig3/figure3.png` (noting that graphical refresh of `figure3.png` is deferred as a `todo.md` item).

Return a concise verdict first (**Approve / Approve with minor edits / Revise**), followed by **Must-fix items** (if any) and **Optional polish**.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
