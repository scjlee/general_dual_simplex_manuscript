# Committee: do Figures 1–3 tell one linear story by themselves?

Images are in `out/20261223_story123_committee/` (`figureN.png` is the whole page; `_top` and `_bottom` are 600 dpi crops).

## Part 1. Images only

Open Figures 1, 2 and 3 in order before reading any file, including Part 2 of this brief if you can avoid it. Write down your answers before going on.

1. The story of the three figures in at most five sentences.
2. For each figure: its message in one sentence, your confidence (high, medium, low), and what it takes from the figure before.
3. The first panel, in reading order, where you had to stop, guess or go back, and why. Then any others.
4. Which terms, symbols or colours appear before the figures explain them, or change meaning?
5. What do you expect Figure 4 to show, and which marks made you expect it?

## Part 2. The author's scope (read after Part 1 is written)

The author has set this outline. Judge the figures against it. Do not propose a different outline.

1. Identify the problem (Figure 1).
2. The solution and its concept (Figure 2).
3. Validate the solution (Figure 3).
4. Figure 3 shows that Expression and Landa scaling look the same. Figure 4 explains why, linking to classical correspondence analysis and the Poisson noise of count data.
5. Test on a real dataset.
6. Optional: a single-cell case with a different optimization algorithm.

The main message is that the DualSimplex workflow is generalized. Fixed: Landa stays in Figure 3 as a hint towards Figure 4. How to match scaling to the noise model is left to the Discussion as future work.

6. Which Part 1 problems remain under this outline, and which disappear?
7. Does Figure 3 work as validation of the solution, and does it make the reader notice that Expression and Landa coincide? If not, what is the smallest change?
8. Figure 1C–D (projection error, singular values) use the estimated subspace, but Figure 1A shows DualSimplex only as "Scale to uniform row & column sums". The text says that DualSimplex scales the data, estimates subspaces by SVD, then finds simplex vertices in them. Compare: (a) text steps inside the existing box; (b) a small drawn pipeline in place of the box; (c) a tag linking each later panel to its step; (d) leave it to the text. Combinations are allowed. Give exact wording and the space it costs.
9. Figure 2D, third example. It now shows "Arbitrary feasible sums", with 10× row sums for markers of component 3. The author is considering Landa scaling there instead.
   - Facts: on the 2D data the largest difference in coordinate values from Expression was 0.015 for Landa and 0.069 for Uniform (`artifact/decisions.md`, 2026-12-23, "Make the three scalings in Figure 2D distinguishable"). The link Ω M X = Σ is a mathematical identity for all feasible sums; the plots illustrate it.
   - Give the case for and against Landa, including its effect on "any feasible sums", then your recommendation. Consider alternatives such as naming Landa elsewhere in Figure 2.

After answering 6–9 you may read `figure/fig1/caption.md`, `figure/fig2/caption.md`, `figure/fig3/README.md` and `text/result/figure1.md` to `figure3.md`. Say which answers this changed.

## Part 3. Decision

10. For each figure: ready, minor change or major change, for the story only.
11. At most six changes across the three figures, ranked, each marked "must fix" or "optional", with exact wording or marks.
12. The strongest argument against the three figures as a linear story.

Be critical and do not invent problems. Under 1,100 words in total.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
