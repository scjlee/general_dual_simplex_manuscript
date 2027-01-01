# Committee: review of Figure 4A (DREAM mixtures), round 1

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Manuscript commit `46d9abd202470e32b4f9c83d10a5519e26cb4a0d`; everything about Figure 4A is uncommitted. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e` (`../general_dual_simplex`, read only).

## Context

The manuscript is a proof of concept: generalized DualSimplex (GDS) works for any feasible row and column sums. It aims at understanding, not at higher accuracy than existing tools. Figure 4A is a candidate for Figure 4: real RNA mixtures with known proportions. Message: the sums decide which genes do harm, mainly rare genes for Uniform, abundant genes for Expression and Landa. Decided by the user, please do not reopen: no filtered Uniform in Figure 1; no claim that GDS is more accurate than filtered Uniform; the name "4A" marks a candidate.

## Step 1. Figure alone

Open `figure/fig4A/figure4A.png` (whole page, 180 x 138 mm, 600 dpi) and the crops `out/20261227_fig4A_committee/panel_A.png`, `panel_BC.png`, `panel_D.png`. Before opening anything else, write down: the message of each panel in one sentence, your confidence, and every place where you had to stop or guess.

## Step 2. Caption and code

Open `figure/fig4A/caption.md`, `README.md`, `extract_data.R`, `render_plots.R`, `data/*.csv`, then `artifact/20261225_fig5_dream/fun.R`, `17_raw_counts.R`, `raw_counts.csv`, `contrasts.csv` and `artifact/20261225_fig5_dream.md`. Figures 1 and 3 (`figure/fig1/figure1.png`, `figure/fig3/figure3.png`) show the simulation counterparts.

Check in particular:

1. **Panel B, new calculation.** Is the split into explained and unexplained variance correct? Points to test: weights that map counts and proportions into Z; removal of the first component; the factor (n - 1) / (n - 13), the same for every gene group and choice of sums; whether "adjusted for chance" is a fair description; whether the label "Not explained" and the heading "Uniform sums weight rare genes" are right.
2. **Panel C, new calculation.** Is the subspace score right for raw counts, and is its name and description understandable? Is the heading "The sums decide which genes harm the subspace" supported?
3. **Panel D, stored fits.** Do plotted values, medians and the dashed level match the tables? Is the error definition stated correctly? Does the panel make the weak effect of abundant genes visible enough?
4. **Panel A.** Are proportions, cell types, tissue labels, numbers of mixtures and gene groups right? Does the panel earn its space?
5. **Consistency** with Figures 1 and 3: colors, bin order, names, meaning of blue and pink.
6. **Overclaiming or missing limits** in figure or caption. Does something important need to be in the figure that is now only in the README (start-to-start agreement, underestimated cancer)?

## Answer

- Verdict: ready, minor or major changes.
- Errors first: wrong numbers, wrong calculation, misleading marks. Give file and line, and the correct value.
- Then at most eight changes, ranked, each "must fix" or "optional", with exact wording or marks. Prefer the smallest change that works. Do not propose new solver fits unless the figure is wrong without them.
- The strongest objection a referee would raise.

Be critical, do not invent problems, cite each number with its file. At most 900 words, result first.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
