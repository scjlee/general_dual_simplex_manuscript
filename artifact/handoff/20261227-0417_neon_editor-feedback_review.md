# Review: is the Lead's editorial feedback on the story right?

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript (Paseo workspace wks_78c4ffde252bf51a). Manuscript commit `46d9abd202470e32b4f9c83d10a5519e26cb4a0d` plus uncommitted edits. Read `README.md` for notation.

The user asked the Lead (Claude Opus 5.6) to judge the story as a journal editor. The feedback is copied below. The user is now open to making DREAM Figure 4 and wants your review of the feedback before any panels are proposed. Try to refute it. Do not design panels.

## Read, in this order

1. `figure/fig1/figure1.png` to `figure/fig5/figure5.png`, then `figure/fig2S/figure2S.png`. Captions: `figure/fig1/caption.md` to `figure/fig4/caption.md`; Figure 5 in `text/result/figure5_TCGA_draft.md`.
2. Results text: `text/result/figure1.md`, `figure2.md`, `figure3.md`, `figure4_draft.md`, `figure5_TCGA_draft.md`, `supplementary_table1_draft.md`.
3. DREAM pilot: `artifact/20261225_fig5_dream.md`, plan, scripts and tables in `artifact/20261225_fig5_dream/`, rough plot `out/20261225_fig5_dream/pilot.png`.
4. Only after forming your own view: earlier reviews `artifact/handoff/20261225-1100_*_fig5_dream_review_response.md` and `artifact/handoff/20261227-0345_committee_fig1-5_story_round2_response.md`.

## The Lead's feedback

Verdict: the idea is attractive, but the story does not yet pay off. Not sent to review at Nature Methods in this version; borderline at Genome Biology; probably reviewed at Bioinformatics or PLOS Computational Biology.

Attractive: a routine scaling step silently decides which genes drive the result; Figure 2 is a clean, general idea; the paper shows where Uniform wins.

Problems:

1. The promise is broken. Figures 1-3 say Uniform fails and GDS fixes it. In the only real cohort, Uniform follows 6 of 15 measurements more closely and Expression 1.
2. Figure 1 may look like a straw man. The simulation drops only all-zero features, while the published workflow filters genes. In DREAM, removing rare genes repairs most of Uniform's error (median 0.72 to 0.32, against 0.37 to 0.41 for Expression; raw counts).
3. No usable advice. "It depends on the noise" is not enough if users do not know their noise.
4. Figure 5 confirms known biology in a cohort already analyzed with DualSimplex. k was chosen after inspecting the fits, and 3 of 8 starts agree.
5. Figure 4 (correspondence analysis, household tasks) interrupts the story and does not justify Expression sums for tumors.
6. Competing methods are missing from the main figures.

Proposed message: "Row and column sums decide which genes can spoil a deconvolution. GDS makes that choice explicit."

Proposed order: 1, the problem, shorter, with and without gene filtering. 2, the theory, with correspondence analysis as one panel. 3, which sums suit which noise, including QVF. 4, DREAM: accuracy against known proportions. 5, TCGA, shorter, as the application.

- DREAM: rare genes hurt Uniform most, abundant genes hurt Expression and Landa most; with both removed the three are close (0.31 to 0.33). It would not show that GDS is more accurate overall: with the published filter, Uniform still leads on average.
- QVF, which fits the sums to the noise, is hidden in the supplement. In simulations it matches Expression under count noise and nearly matches Uniform under multiplicative noise; under normal noise Homoskedastic is better. On DREAM counts its subspace score is 0.79 with all genes and 0.90 with the published filter (median over cell types). This could be the missing advice, but it is an unreviewed side check without deconvolution (`09_qvf_side_check.R`, `qvf_side_check.csv`).

Recommendation: make DREAM Figure 4, move correspondence analysis into Figure 2 or the supplement, test QVF fully on DREAM. "The QVF result decides the level": if it holds, a method people would adopt; if not, a theory paper for a specialist journal.

## Questions

1. For each of the six problems: agree, partly or disagree, with evidence (file and line, table or panel). Which one is overstated? Which serious problem did the Lead miss?
2. Does the proposed message survive the DREAM data? In particular: filtered Uniform, close to existing practice, is as good as or better than every other choice (`contrasts.csv`, `raw_counts.csv`). What is then the reason to use GDS, and would DREAM as Figure 4 strengthen the paper or expose it?
3. QVF: check the script and table. Is the comparison with the subspace scores of the other scalings fair (gene sets, units, library size, mean or median, chance adjustment)? Is it reasonable to stake the level of the paper on it? State which result would count against QVF.
4. Correspondence analysis: main figure, one panel of Figure 2, or supplement? Give the best argument against your choice.
5. What should DREAM as Figure 4 claim, in one sentence, and which claims must it avoid? Name the smallest set of extra analyses needed before it can be a main figure; mark each "must" or "optional" and "stored fits" or "new fits".
6. Your own verdict as an editor, in two sentences.

Be critical, do not invent problems, and do not agree out of courtesy. Cite every number with its file. At most 1,000 words, result first, plain English.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
