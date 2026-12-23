**Figure 1 | Recovery errors and variance redistribution in rank-3 noise simulations.**
**A** Signal generation, perturbation and factor estimation. V = WH is the
noiseless signal and V_obs the perturbed data. The sum is schematic: ε is the
residual V_obs − V, after depth correction for Poisson and NB. Matrix tiles are
illustrative. **B** Deconvolution RMSE for W and H. **C** Oracle subspace
projection RMSE for W and H. Each factor uses the same RMSE scale in B and C,
with W RMSE shown in units of 10⁻⁴.
**D** Mean normalized singular values for the four perturbed models before
scaling (Unscaled, dashed) and after uniform scaling and marginal weighting
(Uniformly scaled, solid; left). In both cases, singular values are divided by the first singular
value (σ₁ = 1 for the marginal-weighted matrix) and then by the sum of squares
of those ratios from component 2 onward (equivalently, one less than the
squared Frobenius norm of the marginal-weighted matrix). Unscaled curves
nearly coincide at components 2 and 3. Bands span replicate minima and maxima for the
scaled curves, and the vertical guide marks rank 3. The right plot shows the
fourth-to-third singular-value ratio (σ₄ / σ₃) before and after scaling.
In B–D, points in boxplots denote replicates. Boxes span the interquartile
range, with a line at the median and whiskers extending to the most extreme
points within 1.5 interquartile ranges of the box.
**E** Feature variance share by raw expression rank (left) and mean total share
in three raw expression rank bins (right). Within each run, features were
ranked by decreasing observed row total before scaling and divided into three
groups of 718, 718 and 717 features (high, middle and low), held fixed across
stages. Points and ribbons on the left show the mean and range across
replicates at each rank. The y-axis ends at the 99.9th percentile of noiseless
shares (2.29%). After scaling, mean variance shares at several low-expression
ranks exceed that limit for Normal, Poisson and NB.
**F** Signal and noise shares of total observed variance by expression bin,
with bars showing replicate means and points showing individual runs (left).
Labels h, m and l denote high, middle and low expression, and Scaled denotes
uniformly scaled data. Shares on the right
are summed over bins and then averaged across runs. Signal and noise shares use
total observed variance as the denominator; the contribution of twice the
signal–noise covariance is omitted, so displayed shares need not sum to 100%.

∅ denotes noiseless data. Normal denotes clipped normal noise, NB denotes
negative binomial noise and Mul denotes multiplicative gamma noise. Target SNR
is the ratio of signal variance to target noise variance. The perturbed runs
span SNR 10⁴, 10³, 10², 10 and 1. The noiseless control has SNR ∞. D left, E
and F use SNR 10 for the perturbed examples. Each condition uses 20
replicates. In E and F, one feature that clipping set entirely to zero is
omitted from each of four Normal runs, leaving 716 features in their low bin and
16 runs at the last Normal rank.
