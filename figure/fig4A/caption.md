**Figure 4A (candidate) | In real RNA mixtures, the choice of row and column marginals changes which gene filter improves recovery.**

**A**, Left, known RNA proportions in four DREAM datasets of purified RNA, mixed and sequenced. Right, detected genes by mean expression. Rare, mean below 1 count per million; abundant, the 400 highest means. Genes below 0.001 are not shown.

**B**, Share of the variance of $Z$ (without its first singular component) held by each gene group, for all detected genes. Not explained, variance left after regression on the known proportions, relative to regression on shuffled proportions; it contains noise and misfit of the mixing model.

**C**, Subspace score: how much of the variance of the known proportions the estimated subspace can hold, averaged over the 12 cell types (1, all; 0, average for shuffled proportions). No simplex is fitted. Each filter is applied to all detected genes. Dashed vertical lines, cut-offs used in D.

**D**, Error of the proportions estimated from raw counts. Of 8 random starts, we used the one with the lowest solver loss. Components were matched to cell types by absolute correlation, and the proportions without cancer were rescaled to sum to one before computing $1-r^2$ ($r$, Pearson correlation across mixtures). Dashed, mean over datasets of the median error with shuffled samples. Boxes, median and interquartile range (IQR); whiskers, furthest point within 1.5 IQR.

Removing abundant genes improved the subspace more consistently than the deconvolution (mean error change for Empirical −0.04, 95% interval −0.08 to 0.003). With both filters, the three choices have similar errors. All three underestimate cancer in DS1 and DS2, and random starts agree less with Empirical and Landa than with Uniform marginals.

<!--
Lead's draft, 2026-12-27, revised after two rounds of committee review (gpt-6.3-astra, gemini-4-neon). Sources: figure/fig4A/README.md.
-->
