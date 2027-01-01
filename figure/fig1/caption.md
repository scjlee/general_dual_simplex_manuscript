**Figure 1 | Recovery errors and variance redistribution in rank-3 noise simulations.**
**A** Signal generation, perturbation and factor estimation. V = WH is the
noiseless signal and V_obs the perturbed data. The sum is schematic: ε is the
residual V_obs − V, after depth correction for Poisson and NB. Matrix tiles are
illustrative. DualSimplex scales V_obs to uniform row and column marginals (grey
bars), then fits a simplex in the estimated subspace.
**B**, **C** Root-mean-square error (RMSE) of deconvolution (**B**) and of
oracle subspace projection (**C**).
**D** Left, mean singular values before (dashed) and after (solid) uniform
scaling and marginal weighting, each divided by the first singular value and
then by the sum of squares of these ratios from component 2 onward. Bands,
minimum to maximum of the scaled curves; vertical line, true rank. Unscaled
curves nearly coincide at components 2 and 3. Right, ratio of the fourth to
the third singular value.
**E** Share of observed variance by raw expression rank (left; points, means;
ribbons, range) and by thirds of the ranked features (right; means). The left
y-axis ends at 2.29%, the 99.9th percentile of noiseless shares; after
scaling, some low-expression means exceed it for Normal, Poisson and NB.
**F** Signal and noise shares of observed variance by expression bin (left;
h, high; m, middle; l, low; bars, means; points, runs) and summed over bins
(right). The signal–noise covariance is not shown, so shares need not sum to
100%.

∅, noiseless control; Normal, clipped normal noise; NB, negative binomial
noise; Mul, multiplicative gamma noise; SNR, ratio of signal variance to
target noise variance (10 for the perturbed data in D left, E and F). Each
condition has 20 runs. Boxes, median and interquartile range (IQR); whiskers,
furthest point within 1.5 IQR; points, runs.

<!--
Shortened from 529 words on 2026-12-27 at the author's request; previous text in Git and in out/archive/2026-12/round2_backup/caption1.md.
Moved out of the caption, for Methods:
- D: for the marginal-weighted matrix the first singular value is 1, so the denominator equals its squared Frobenius norm minus 1. This does not hold for unscaled data.
- E, F: within each run, features are ranked by decreasing observed row total before scaling and divided into groups of 718, 718 and 717 (high, middle, low), held fixed across stages.
- E, F: clipping set one feature entirely to zero in each of four Normal runs. It is omitted, which leaves 716 features in their low bin and 16 runs at the last Normal rank.
- F: the omitted term is twice the signal-noise covariance; all shares use total observed variance as the denominator. Shares on the right are summed over bins, then averaged across runs.
-->
