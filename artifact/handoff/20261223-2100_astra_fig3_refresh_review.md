# Review brief: Figure 3 data refresh

Repo: /workspace/dual_simplex_functional/general_dual_simplex_manuscript. Fresh context. Read `AGENTS.md` first.

**Change (uncommitted):** Figure 3 was extracted again from `/data/k3_simulation_balanced-population.rds` (SHA-256 `1f68d68d4bbd4b267852ba4e992aa66ea9119a2d70eb79d3a8590a5570fe74ed`, GeneralDualSimplex 0.49.0), the archive used for Figure 1. SNR labels now follow Figure 1 (∞, 10⁴, 10³, 10², 10, 1).

**Inspect:** `git diff` for `figure/fig3/`, `todo.md` and the last entry of `artifact/decisions.md`; `figure/fig3/figure3.png` and `figure/fig1/figure1.png` (open both); `figure/fig3/panel*/input_data.rds` and `package_commit.txt`; the previous inputs in `out/20261223_fig3_refresh/old/`; `compare.R`, `stats.R` and `extract.log` in `out/20261223_fig3_refresh/`; `figure/fig1/panelB/input_data.rds`.

You may read the saved RDS files with short read-only R commands. Do not rerun the extraction or rendering.

## Questions

1. Are the new inputs and provenance consistent with the archive used for Figure 1? Do the Uniform values in panels D and E match Figure 1 panels C and B?
2. Is the reported difference right: A–D unchanged to rounding, and only Uniform deconvolution changed in E?
3. Do the SNR labels map correctly to the archived noise levels in every panel, and match Figure 1? Is any label clipped or overlapping?
4. Which numbers in `text/result/figure3.md` and `text/result/figure1.md` no longer match the current inputs? List line, printed value and current value. Leave out the Supplementary (Homoskedastic, QVF) numbers, which come from another archive.
5. Are the README and decision entry accurate?

Report: verdict (accept / accept with changes / reject), then findings with location and correction.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
