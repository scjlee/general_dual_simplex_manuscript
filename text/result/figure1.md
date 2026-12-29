# Results

## Sinkhorn scaling upweights noise-dominated low-expression features

DualSimplex<sup>ref:Kleverov</sup> scales a non-negative data matrix to uniform row and column sums (marginals) using Sinkhorn scaling.
It then estimates low-dimensional feature and sample subspaces by singular value decomposition (SVD).
Finally, it finds linked simplex vertices in those subspaces to recover component expression profiles $\widehat{W}$ and sample mixing proportions $\widehat{H}$ (Fig. 1A).
To test how noise structure affects this pipeline, we simulated 20 replicate rank-3 noiseless matrices $V = WH$ with 2,153 features and 503 samples.
Columns of $W$ give component expression profiles, and columns of $H$ give sample mixing proportions (Fig. 1A; Methods).
We independently perturbed each entry of $V$ to obtain $V_{\text{obs}}$ under four noise models: clipped normal (Normal), Poisson, negative binomial (NB), and multiplicative gamma (Mul).
We tested signal-to-noise ratios (SNRs) from $10^4$ to $1$ with a noiseless control ($\varnothing$, SNR $\infty$; Methods).
At each SNR, we set model parameters to match the same target pooled-variance SNR #ref:Hastie;Hu&, while allowing the noise distribution to vary with expression levels (Methods).

On noiseless data ($\varnothing$), DualSimplex recovered both factor matrices with negligible root-mean-square error (RMSE).
Median RMSE was $7.82 \times 10^{-9}$ for column-normalized $\widehat{W}$ and $6.09 \times 10^{-6}$ for $\widehat{H}$ (Fig. 1B).
Under noise perturbation, deconvolution error generally increased as SNR fell, but failure began at different SNRs across models (Fig. 1B).
Clipped normal noise increased errors even at SNR $10^4$, where target noise variance is only $0.01\%$ of signal variance.
At SNR $10^4$, its median RMSEs were $1.25 \times 10^{-5}$ for $\widehat{W}$ and $2.63 \times 10^{-2}$ for $\widehat{H}$, which were 82- and 354-fold higher than under multiplicative noise.
Clipped normal errors reached a high-error plateau by SNR $10^2$ (median $\widehat{H}$ RMSE $0.464$).
Under Poisson and NB noise, large errors appeared at lower SNRs with wide spread across replicates at the transition.
At SNR $10$, median $\widehat{H}$ RMSE jumped to $0.283$ for Poisson and $0.0449$ for NB.
At SNR $1$, Poisson and NB errors matched the clipped normal level, with medians near $2.1 \times 10^{-4}$ for $\widehat{W}$ and $0.48$ for $\widehat{H}$.
By contrast, DualSimplex stayed accurate under multiplicative noise across all tested SNRs.
Even at SNR $1$, median RMSE was $1.49 \times 10^{-5}$ for $\widehat{W}$ and $8.70 \times 10^{-3}$ for $\widehat{H}$, about 14- and 55-fold below the other three models (Fig. 1B).

Because DualSimplex finds vertices inside estimated subspaces, errors in subspace estimation can harm recovery before optimization starts.
To test this, we projected column-normalized $W$ and ground-truth $H$ onto their respective rank-3 subspaces estimated from noisy data, and then measured the projection RMSE (Fig. 1C; Methods).
Across models and SNRs, projection error followed the same broad trend as deconvolution error.
It increased earliest under clipped normal noise, next under Poisson and NB noise, and stayed low under multiplicative noise (at SNR $1$, median $1.45 \times 10^{-5}$ for $W$ and $6.49 \times 10^{-3}$ for $H$; Fig. 1C).
However, projection errors were often smaller than deconvolution errors.
At clipped normal SNR $10^3$, median $H$ projection RMSE reached $0.162$ versus $0.255$ for deconvolution.
Under the same condition, median $W$ projection RMSE stayed near $8.15 \times 10^{-7}$ versus $8.19 \times 10^{-5}$ for deconvolution.
Under clipped normal noise at SNR $\le 10^2$ and Poisson and NB noise at SNR $1$, median $H$ projection RMSE plateaued tightly near $0.258$, compared with $0.46\text{--}0.48$ in Fig. 1B.
Thus, substantial subspace error was already present before vertex finding, especially for $H$.
At the same time, the larger deconvolution errors indicate additional error from joint vertex identification or post-processing.

DualSimplex uses the subspaces spanned by the leading $k = 3$ singular vectors of the Sinkhorn-scaled matrix, where the first singular pair is the trivial constant component.
We therefore checked how cleanly components 2 and 3 separated from the remaining singular components ($i \ge 4$) before and after Sinkhorn scaling (Fig. 1D; Methods).
At SNR $10$, normalized spectra before scaling showed a sharp drop between $\sigma_3$ and $\sigma_4$ for all four models (dashed lines, Fig. 1D, left).
After scaling, this drop narrowed under clipped normal, Poisson, and NB noise, but remained sharp under multiplicative noise (solid lines, Fig. 1D, left).
In the full sweep, the fourth-to-third singular-value ratio ($\sigma_4 / \sigma_3$) stayed near zero in the noiseless control and below $0.33$ before scaling in every perturbed run (Fig. 1D, right).
After scaling, $\sigma_4 / \sigma_3$ increased toward $1$ under clipped normal noise even at SNR $10^4$ (median $0.0010$ before vs. $0.610$ after).
It increased similarly by SNR $10$ under Poisson ($0.048$ vs. $0.934$) and NB ($0.068$ vs. $0.708$) noise (Fig. 1D, right).
A high $\sigma_4 / \sigma_3$ ratio alone did not guarantee severe failure.
Clipped normal noise at SNR $10^4$ and NB noise at SNR $10$ both showed strong spectral compression while keeping moderate median recovery errors compared with lower SNRs (Fig. 1B–D).
Under multiplicative noise, Sinkhorn scaling had the opposite effect: it lowered the median $\sigma_4 / \sigma_3$ ratio by $3.6\text{-}$ to $3.7\text{-fold}$ at every SNR (for example, $0.263$ before vs. $0.072$ after at SNR $1$), indicating increased signal–noise separation (Fig. 1D, right).

Sinkhorn scaling enforces uniform row and column marginals, which upweights low-expression features and downweights high-expression ones.
To see how this reweighting affects total observed variance, we measured each feature's share before and after scaling at SNR $10$ and in the noiseless control (Fig. 1E; Methods).
Within each run, we ranked features by observed row total before scaling and split them into three nearly equal, fixed bins: high, middle, and low expression.
Before scaling, the mean share of observed variance in the high-expression bin exceeded $92\%$ in every condition (Fig. 1E).
After scaling, variance shifted toward lower-expression features even without noise, spreading across all three bins ($25.4\%$ high, $36.1\%$ middle, and $38.4\%$ low; Fig. 1E, right).
Multiplicative noise kept a nearly identical balanced post-scaling split to the noiseless control while maintaining low recovery errors (Fig. 1B, E).
Variance redistribution alone therefore need not harm recovery.
Under clipped normal, Poisson, and NB noise, however, the low-expression bin took most post-scaling variance ($97.6\%$, $90.3\%$, and $85.0\%$; Fig. 1E).

Next, we tested whether this post-scaling low-expression variance came from signal or noise.
At SNR $10$, we decomposed each entry into its scale-aligned signal and noise residual and measured their shares of total observed variance before and after scaling (Fig. 1F; Methods).
This comparison omits the signal–noise covariance term, whose mean contribution stayed within $0.2$ percentage points of zero in every condition (Supplementary Fig. 2).
Before scaling, all four models had nearly the same total noise share—about $9\%$ noise and $91\%$ signal—reflecting the matched target SNR (Fig. 1F, right).
However, their noise was distributed very differently across expression bins (Fig. 1F, left).
High-expression features carried over $90\%$ of raw variance, and at the matched pooled SNR, low-expression features had more noise than signal before scaling under clipped normal ($1.44\%$ noise vs. $0.05\%$ signal), Poisson ($0.14\%$ vs. $0.05\%$), and NB ($0.07\%$ vs. $0.05\%$) noise.
Under multiplicative noise, noise stayed far below signal even in the low-expression bin ($0.003\%$ noise vs. $0.05\%$ signal; Fig. 1F, left).

Row scaling alone multiplies a feature's signal and noise by the same constant, leaving its signal-to-noise variance ratio unchanged while changing its weight in total variance.
Sinkhorn scaling also applies column scaling that can alter the variance ratio within each feature.
Together, row and column scaling raised the variance share of low-expression features here.
Low-expression features were already noise-dominated before scaling under clipped normal, Poisson, and NB noise, and their noise dominated total observed variance after Sinkhorn scaling: $97.2\%$ under clipped normal, $86.3\%$ under Poisson, and $77.7\%$ under NB noise (Fig. 1F, left).
Under multiplicative noise, signal stayed dominant in every bin and total noise share dropped from $9.1\%$ to $5.5\%$ (Fig. 1F, right).
In these rank-3 simulations, the DualSimplex pipeline therefore kept high accuracy and stronger spectral separation under multiplicative noise.
Under the other three models, poor recovery coincided with narrowed spectral separation and noise-dominated low-expression variance after scaling.
Together, these findings motivate testing whether prescribing alternative row and column marginals improves recovery in broader noise conditions.
