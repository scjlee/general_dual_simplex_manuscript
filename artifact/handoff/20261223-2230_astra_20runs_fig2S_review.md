# Review brief: 20 runs in Figure 1E–F, and Figure 2S refresh

Repo: /workspace/dual_simplex_functional/general_dual_simplex_manuscript. Fresh context. Read `AGENTS.md` first. All changes are uncommitted.

## Changes

1. **Figure 1E–F** keep all 20 Normal runs at SNR 10 and omit only features that clipping set entirely to zero (one in each of seeds 2, 16, 19 and 20). Previously those four runs were dropped. Code: `figure/fig1/figure1_components.Rmd` (section E onward) and `assemble_layout.py` (optional panel letters). Only the E and F groups of `figure1.svg` were refreshed.
2. **Figure 2S** was extracted again from the 0.49.0 archives and re-rendered with Figure 1's SNR labels, noise-model order and "Unscaled" label.
3. Text and records: `text/result/figure1.md`, `figure/fig1/caption.md`, `figure/fig1/README.md`, `figure/fig2S/README.md`, the last two entries of `artifact/decisions.md`, and `todo.md`.
4. `text/result/figure3.md:16` and `:23` were corrected after an earlier review and not re-reviewed.

**Previous versions:** `out/20261223_fig1_fig2S_20runs/old_fig1/` and `old_fig2S/`. Comparison and logs: `cmp.R`, `qvf.R`, `fig1.log`, `fig2S.log` in the same folder.

You may read saved RDS files with short read-only R commands. Do not rerun the extraction or rendering.

## Questions

1. Is omitting the all-zero features correct for every quantity in E and F (total variance before and after scaling, ranks, bins, seed means)? Does it agree with `text/method/method.md:72` and with how `figure/fig3/extract_data.R` treats them?
2. Do the saved inputs show 20 seeds per condition and changes only in Normal? Check the quoted bounds, including Figure 1 against Figure 3.
3. Which numbers in `text/result/figure1.md` lines 48–72, and in the caption, no longer match the inputs?
4. Figure 2S: are provenance, data, order and labels right, and do the supplementary numbers in `text/result/figure3.md` and the README's QVF statements hold?
5. Open `figure/fig1/figure1.png` and `figure/fig2S/figure2S.png`. Are labels correct, readable and unclipped, and are panels A–D of Figure 1 unchanged from `old_fig1/figure1.png`?
6. Are the two corrected sentences in `text/result/figure3.md` right?

Report: verdict (accept / accept with changes / reject), then findings with location and correction.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
