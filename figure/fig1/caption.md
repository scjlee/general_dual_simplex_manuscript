**Figure 1 | Recovery errors and variance redistribution in rank-three noise simulations.**
**A** Signal generation, perturbation and factor estimation. Matrix tiles are
illustrative. **B** Deconvolution RMSE for W and H. **C** Oracle subspace
projection RMSE for W and H. Each factor uses the same RMSE scale in B and C.
**D** After scaling and bi-whitening, the left plot shows mean singular values
normalized by the squared Frobenius norm of the bi-whitened matrix minus one.
Bands span the replicate minima and maxima. The right plot shows the
fourth-to-third singular-value ratio before and after scaling.
In B–D, points in boxplots denote replicates. Boxes span the interquartile
range, with a line at the median and whiskers extending to the most extreme
points within 1.5 interquartile ranges of the box.
**E** Feature variance share by raw expression rank (left) and mean total
share in each expression rank bin (right). The left plot shows replicate means
and ranges. The y-axis ends at the 99.9th percentile of noiseless shares
(2.29%). After scaling, some low-expression means exceed that limit for
Normal, Poisson and NB.
**F** Signal and noise shares by expression bin, with bars showing replicate
means and points showing individual runs (left). Labels h, m and l denote high,
middle and low expression. Shares on the right are summed over bins and then
averaged across runs. F omits covariance.

∅ denotes noiseless data. Gamma denotes multiplicative Gamma noise and
NB denotes negative binomial noise. Nominal SNR is the ratio of signal variance
to target noise variance. The perturbed runs span SNR 10⁴, 10³, 10², 10¹ and
10⁰. The noiseless control has SNR ∞. D left, E and F use SNR 10¹ for the
perturbed examples. Each condition uses 20 replicates, except Normal in E
and F, where both stages use the same 16 complete runs.
