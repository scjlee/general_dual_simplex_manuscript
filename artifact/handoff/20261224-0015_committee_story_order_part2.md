# Committee, Part 2: which order for the last two figures?

Keep your Part 1 answers as written. Figures 1–3 are fixed for this question. The main message of the paper is that the DualSimplex workflow is generalized to any feasible row and column sums.

## Two orders

**Order X**

- Figure 4: real data (e.g. TCGA tumour RNA-seq).
- Figure 5: correspondence analysis (CA), as a side story.

**Order Y**

- Figure 4: CA. It also explains why Expression sums suit count data.
- Figure 5: real data, using Expression sums as the default, with that choice supported indirectly by Figures 3 and 4.

## The CA figure

Its purpose is to acknowledge CA. It uses `housetasks`, a small textbook table of 13 tasks by 4 arrangements. Panels A–D are mocked up in `out/20261224_story_order_committee/ca_mock_AtoD.png` (layout is rough; judge content only).

- **A:** observed counts with row and column sums.
- **B:** counts expected under independence, and Pearson residuals. A line would say that, for Poisson counts under independence, √expected is the noise SD.
- **C, "CA draws the map":** CA and GDS coordinates coincide under Expression sums (an algebraic identity).
- **D, "GDS finds its corners":** the same maps with the fitted linked triangles.
- **E (planned for Order Y, not drawn):** noise variance in `Z` against feature expression under Uniform, Expression and Landa sums. It would use the Poisson simulation of Figure 3, not housetasks.

Working title for Order Y: "Expression scaling links GDS to correspondence analysis and suits count data".

## Evidence and limits

- Figure 3, Poisson noise at SNR 10: noise variance in `Z` is spread almost evenly over the three expression bins under Expression and Landa, about 7.8% of observed variance each (`text/result/figure3.md`). Under multiplicative noise, Uniform is better.
- Poisson noise is evened out exactly by Expression sums when the expected matrix has rank 1 (independence). It is approximate otherwise.
- Exploratory pilot with unbalanced components: Expression and Landa separate; Expression usually has slightly lower projection error. One noise model, one SNR, 5 seeds (`artifact/20261223_expression_landa_unbalanced.md`). The planned wider simulations are in `todo.md`. The current plan is to keep this out of the CA figure.
- No real-data result exists yet. Real tumour counts also vary biologically, so their noise is not only Poisson.

## Questions

5. Is Order X linear? Is Order Y? For each, write the one-sentence link from every figure to the next, and name the weakest link.
6. Which order fits your open questions from Part 1 better?
7. Does Order Y make the CA figure carry too much (acknowledge CA, explain Poisson, justify a default, show corners)? If so, what should go, and where?
8. Does "Expression as a default for counts" follow from Figures 3 and 4, or is it circular or overclaimed? Give the strongest wording you would accept.
9. Is Panel E needed, or does it repeat Figure 3B? Does switching from housetasks to simulated data inside one figure break it?
10. Is there a simpler option than both, such as a CA supplement, a CA panel in another figure, or a paragraph? Judge it against the author's wish to acknowledge CA visibly.
11. Decision: X, Y or your alternative, with confidence (high, medium, low), the strongest argument against your own choice, and what would change your mind.
12. At most four changes that would make your chosen order work, ranked, each "must fix" or "optional", with exact wording where it applies.

Be critical and do not invent problems. If neither order is linear, say so. Under 1,000 words in total for Parts 1 and 2.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
