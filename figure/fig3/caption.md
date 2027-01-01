**Figure 3 | Empirical and Landa scaling improve deconvolution accuracy over Uniform scaling under normal and count noise.**

Data are the simulations of Figure 1 (three balanced components, 20 runs per condition). Uniform scaling gives equal row marginals and equal column marginals, as in the original DualSimplex. Empirical scaling keeps the original relative marginals. Landa scaling sets the marginals by Poisson bi-whitening.

**A**, Mean share of observed variance by expression bin in the scaled matrix ($\widetilde V$, top) and the marginal-weighted matrix ($Z$, bottom; Fig. 2B). Bins divide the features into thirds by raw expression rank, pooled over runs.

**B**, Signal and noise shares of the observed variance of the unscaled data and of $Z$, by expression bin (top; bars, means; points, runs) and summed over bins (bottom). The signal–noise covariance is not shown, so shares need not sum to 100%.

**C**, Singular values, normalized as in Fig. 1D (left, middle; lines, means; bands, minimum to maximum) and ratio of the fourth to the third singular value (right). Vertical dashed lines mark the true rank, 3.

**D**, **E**, Root-mean-square error (RMSE) of the subspace projection (**D**) and of deconvolution (**E**) for the three scalings of GDS. Unscaled data are shown in A–C for reference only.

Empirical and Landa scaling nearly coincide in this simulation, in which the components are balanced. Under multiplicative noise, Uniform scaling had the lowest error for $H$ in all 100 matched runs, a difference too small to see on these axes.

∅, noiseless control; Normal, clipped normal noise; NB, negative binomial noise; Mul, multiplicative gamma noise; SNR, ratio of signal variance to target noise variance (10 in A, B and the left and middle plots of C). Boxes, median and interquartile range (IQR); whiskers, furthest point within 1.5 IQR; points, runs.

<!--
Lead's draft, 2026-12-27. Replaces the stub in figure/figures.md once approved.
Sources: figure/fig3/README.md, render_plots.R and extract_data.R; text/result/figure3.md (100 matched runs under Mul); text/method/method.md (scalings). "Balanced": the near match of Empirical and Landa under balanced components is also seen in artifact/simulation/20261223_expression_landa_unbalanced.md, a pilot without independent review; with unbalanced components they separate.
-->
