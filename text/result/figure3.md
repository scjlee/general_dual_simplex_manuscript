## Expression and Landa scaling improve deconvolution accuracy under Poisson and NB noise.

We next asked whether changing scalings improves subspace estimation and deconvolution.
We analysie the same noise perturbed rank-3 simulations from figure 1 under Uniform and Expression scalings.
Because biological count noise is heteroskedastic and bi-whitening can improve spectral recovery under heteroskedastic noise <sup>ref:Landa-2022,2025</sup>, we also included a third scaling which reproduces Landa's Poisson bi-whitening (Landa scaling; Method).

To see how scaling redistributes observed variance across features, we first compared the share of observed variance in high-, middle-, and low-expression bins of both the scaled matrix $\widetilde V$ and the marginal-weighted matrix $Z$ at SNR 10 and in the noiseless control (Fig. 3A; Methods).
In $\widetilde V$, Expression scaling preserves the raw variance shares by construction, and Landa scaling closely resambles these raw variance shares in $\widetilde V$.
Going from $\widetilde V$ to $Z$ leaves variance shares unchanged under Uniform scaling, because dividing by constant row and column sums rescales $\widetilde V$ by a single scalar.
Under both Expression and Landa scaling, however, each entry of $Z$ carries the multiplier $1/\sqrt{r_i c_j}$, which redistributes variance in $Z$ (Fig. 3A, bottom).
Under Mul, NB, and Poisson, NB, Mul noise and noiseless ($\varnothing$), the high-expression bin still retains $68.6\%\text{--}79.8\%$ of total variance in $Z$ under Expression scaling ($68.7\%\text{--}79.8\%$ under Landa), compared with $3.2\%\text{--}25.8\%$ under Uniform scaling.
Under clipped normal noise, the redistribution in $Z$ is still substantial for both Expression and Landa scalings: the high-expression bin drops from $92.2\%$ in raw to $33.6\%$ ($33.9\%$ Landa), while the low-expression bin rises from $1.50\%$ to $43.3\%$ ($43.0\%$ Landa), though still well below Uniform's $97.6\%$.

We then again decomposed observed variance in $Z$ at SNR 10 into signal and noise components across expression bins (Fig. 3B; Methods).
Under Poisson and NB noise, Expression and Landa scaling both keep most observed variance in signal ($76.6\%$ and $83.9\%$ total signal, down from $90.8\%$ and $90.9\%$ before scaling) in contrast to Uniform scaling ($10.7\%$ and $19.3\%$).
Signal in the high-expression bin alone accounts for most of the observed variance ($60.8\%$ under Expression and $60.9\%$ under Landa for Poisson, and $66.5\%$ under both for NB).
Moreover, under Poisson noise, Expression and Landa distribute noise variance almost evenly across the three expression bins (approximately $7.8\%$ of total observed variance per bin).
Under multiplicative noise, Uniform scaling gained small advatage ovre the others: it retains the more variance share in signal ($94.6\%$, vs. $92.6\%$ for Expression and Landa and $90.8\%$ before scaling) and redistributes noise variance nearly evenly across bins.
Under clipped normal noise, low-expression noise still accounts for $42.4\%$ of total variance in $Z$ under Expression ($42.2\%$ under Landa), making total noise variance ($61.5\%$ Expression, $61.2\%$ Landa) larger than total signal variance ($38.5\%$ and $38.8\%$), though still far lower than Uniform's $98.8\%$ noise and $1.35\%$ signal (Fig. 3B, bottom).

The singular-value spectra of $Z$ largely mirrored the variance patterns (Fig. 3C).
Under NB noise (SNR=10), Expression and Landa preserve a sharp drop between $\sigma_3$ and $\sigma_4$ (median $\sigma_4/\sigma_3 = 0.0443$ compare to $0.0681$ for Unscaled), whereas Uniform compresses the gap ($\sigma_4/\sigma_3 =0.708$; Fig. 3C, left and right).
Across the full SNR sweep, Expression and Landa maintain much lower $\sigma_4/\sigma_3$ ratios than Uniform under clipped normal ($0.138$ for Expression and $0.137$ for Landa vs. $0.892$ for Uniform at SNR 10), Poisson ($0.0542$ vs. $0.934$), and NB ($0.0443$ vs. $0.708$) noise (Fig. 3C, right).
Under Mul noise, however, Uniform achieves the smallest $\sigma_4/\sigma_3$ ratio at every tested SNR ($0.0229$ vs. $0.0420$ for Expression, $0.0421$ for Landa, and $0.0851$ for Unscaled at SNR 10; Fig. 3C, middle and right).
Notably, Unscaled retains a smaller median $\sigma_4/\sigma_3$ ratio than Expression and Landa under Normal noise across the sweep ($0.0324$ vs. $0.138$ Expression and $0.137$ Landa at SNR 10) and slightly smaller under Poisson noise ($0.0480$ vs. $0.0542$ at SNR 10).

Next, we evaluated how scaling affects projection error (Fig. 3D) and deconvolution error (Fig. 3E).
In the noiseless control ($\varnothing$), all three scalings recover both factors with negligible error (median deconvolution RMSE $\le 1.81 \times 10^{-8}$ for $\widehat W$ and $\le 1.21 \times 10^{-5}$ for $\widehat H$).
Under Normal, Poisson, and NB noise, Expression and Landa reduce both projection and deconvolution RMSE relative to Uniform in all 300 matched $H$ comparisons (20 seeds $\times$ 5 perturbed SNRs $\times$ 3 noise models).
For $W$, Expression achieved lower deconvolution RMSE than Uniform in 270 of 300 matched comparisons, with 30 exceptions being under Poisson and NB noise at high SNR.
At SNR 1, Expression and Landa lower median $\widehat H$ deconvolution RMSE roughly 20- to 25-fold—from $0.474$ to $0.0236$ ($0.0237$ Landa) under Normal, from $0.479$ to $0.0200$ ($0.0198$) under Poisson, and from $0.484$ to $0.0192$ ($0.0192$) under NB.
They also lower median $\widehat W$ deconvolution RMSE roughly 11-fold at SNR 1 (from $2.06\text{--}2.17 \times 10^{-4}$ of Uniform to $1.84\text{--}1.97 \times 10^{-5}$; Fig. 3E).
Under Normal noise at SNR 10, Expression keeps median $H$ projection RMSE arond $5.03 \times 10^{-3}$ (vs. $0.258$ for Uniform) despite noise accounting for $61.5\%$ of total variance in $Z$, indicating that total noise variance share alone does not predict projection error.

Under Mul noise, the ranking reverses.
Uniform outperforms both Expression and Landa in all 100 matched $H$ projection and deconvolution comparisons across the entire SNR sweep, with roughly half the median error at SNR 1 ($H$ projection RMSE $6.49 \times 10^{-3}$ vs. $1.27 \times 10^{-2}$; $\widehat H$ deconvolution RMSE $8.70 \times 10^{-3}$ vs. $1.74 \times 10^{-2}$; Fig. 3D,E).
Across all four noise models and both metrics, Expression and Landa perform similarly to each other, differing by less than $1\%$ in median RMSE at SNR 1 (and by at most $4.2\%$ across the perturbed sweep, for $\widehat H$ under Mul at SNR $10^4$).

To test whether marginal weighting improves over an unscaled SVD subspace and whether scaling can adapt without knowing the noise model, we additionally benchmarked Homoskedastic scaling that reproduces the first singular vectors of unscaled $V_{\mathrm{obs}}$ and quadratic-variance-function (QVF) scaling that reproduces Landa's QVF bi-whitening<sup>Landa-2022</sup> in the same simulations (Supplementary Fig. S1; Methods).
Under clipped normal noise at SNR 1, Homoskedastic scaling achieved lower median $H$ projection and deconvolution RMSE than Expression  ($0.0102$ vs. $0.0160$ projection; $0.0174$ vs. $0.0236$ deconvolution), whereas Expression outperformed Homoskedastic under Poisson ($0.0139$ vs. $0.0188$ projection; $0.0200$ vs. $0.0292$ deconvolution), NB ($0.0135$ vs. $0.0242$ projection; $0.0192$ vs. $0.0371$ deconvolution), and Mul ($0.0127$ vs. $0.0272$ projection; $0.0174$ vs. $0.0407$ deconvolution) at the same SNR.
Because Unscaled and Homoskedastic share the same $\sigma_4/\sigma_3$ ratio (Fig S1C right), Expression's advantage over Homoskedastic under Poisson noise again shows that spectral separation alone does not determine factor recovery.
Adaptive QVF remained competitive across count and multiplicative noises (SNR 1 median $\widehat H$ deconvolution RMSE: $0.0198$ Poisson, $0.0199$ NB, and $0.00862$ Mul, close to Uniform's $0.00870$).

Among the fixed scalings tested, Uniform scaling gave the lowest $\widehat H$ error under multiplicative noise, whose variance is proportional to the squared mean; Homoskedastic scaling gave the lowest $\widehat H$ error under clipped normal noise; and Expression scaling closely matched Poisson bi-whitening and outperformed both Uniform and Homoskedastic scalings under Poisson and NB noise, all with the same linked-vertex fitting procedure.

