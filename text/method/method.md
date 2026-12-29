# Method

## Mathematical setup

We write $V = WH$ for factorizable non-negative data, where $W$ ($m \times k$) and $H$ ($k \times n$) are non-negative. We write $V_{\text{obs}}$ for perturbed data, which generally do not factorize exactly with $k$ components. The exact geometric results assume $\mathrm{rank}(V) = k$ and positive row and column sums. For $V_{\text{obs}}$, the same scaling and singular value decomposition apply when all row and column sums are positive, but the rank-$k$ factorization is then approximate. Scaling to uniform or other prescribed row and column marginals further requires a pattern of zeros that permits them.

## Generalized DualSimplex (GDS) method

GDS takes a non-negative matrix $V$ or $V_{\text{obs}}$ with positive row and column sums, a target rank $2 \le k \le \min(m,n)$ and a scaling scheme. We normalize the scaled matrix to a grand total of one for the analyses. We give the derivations for any positive total $T$.

### Prescribed marginal scaling

- **Uniform scaling** uses Sinkhorn–Knopp balancing to give every feature the same row marginal $r_i = 1/m$ and every sample the same column marginal $c_j = 1/n$, as in DualSimplex <sup>ref:Kleverov</sup>.
- **Empirical scaling** divides $V$ by its grand total, preserving the relative row and column marginals.
- **Landa scaling** uses Poisson bi-whitening to determine the row and column multipliers.

### Subspace estimation

From $\widetilde V$ with positive marginals $\mathbf r$ and $\mathbf c$, define row-normalized feature profiles $V_{\mathrm{ss}} = D_r^{-1} \widetilde V$ and column-normalized sample profiles $V_{\mathrm{fs}} = \widetilde V D_c^{-1}$, which satisfy $D_r V_{\mathrm{ss}} = \widetilde V = V_{\mathrm{fs}} D_c$. The entrywise geometric mean of the two profile matrices defines the marginal-weighted matrix

$$
Z = D_r^{-1/2} \widetilde V D_c^{-1/2}
= D_r^{1/2} V_{\mathrm{ss}} D_c^{-1/2}
= D_r^{-1/2} V_{\mathrm{fs}} D_c^{1/2},
\qquad
Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}} = \frac{\widetilde V_{ij}}{\sqrt{r_i c_j}} = \frac{a_i b_j}{\sqrt{r_i c_j}} V_{ij}.
$$

We compute the leading $k$ singular triplets of $Z$, written $Z_k = S^T \Sigma R$, where $S \in \mathbb R^{k \times m}$ and $R \in \mathbb R^{k \times n}$ have orthonormal rows ($S S^T = R R^T = I_k$) and $\Sigma = \operatorname{diag}(\sigma_1, \dots, \sigma_k)$ contains the leading $k$ singular values in descending order. For factorizable $V = WH$ of rank $k$, $Z$ has rank $k$ and $Z = S^T \Sigma R$ exactly. The paired projection matrices are $\Phi = S D_r^{-1/2}$ and $\Psi = R D_c^{-1/2}$, which are orthonormal under the marginal-weighted inner products ($\Phi D_r \Phi^T = I_k$, $\Psi D_c \Psi^T = I_k$) and map feature and sample profiles to $V_{\mathrm{ss}} \Psi^T$ and $\Phi V_{\mathrm{fs}}$.

### Vertex identification


### Reverse scaling


## Simulation

We simulate a noiseless signal matrix by $V = WH$. Each column of the profile matrix $W$ gives the expression profile of a component. Each column of the proportion matrix $H$ gives the sum-to-one mixing coefficient of a sample. Both $W$ and $H$ are non-negative.

For a rank-$k$ signal matrix, we simulate 50 markers and 1 pure feature per component and 2,000 background features. We first draw a vector of $(2,000 + 50k)$ elements from a mixture of two log-normal distributions with the following parameters (probability, mean, standard deviations (SD)): (0.65, 1.5, 2) and (0.35, 3.5, 1). Both mean and standard deviation are in the natural-log scale. To control the marker strength, we divide each off-target expression by a random “fold change” uniformly drawn between 2.5 and 10. Afterward, we independently multiply each entry by a lognormal multiplier with mean = 0 and SD = 0.3. To maintain marker-background identity after multiplier, we redrew rows until every marker exceeded all off-target fold change by at least 2.5-fold and every background had a maximum-to-minimum ratio below 2.5. For each feature, we compress row maximum above the $95^{\text{th}}$ percentile of $W$ by “quantile * [1 + log(expression / quantile)]”. We further add a pure expression of the mean of $W$ to each component.

Each proportion matrix contains 500 mixed samples with one pure sample per component, whose noiseless expression equals that component’s profile. Each proportion is drawn from a symmetric Dirichlet distribution with parameter 0.8 per component.

## Noise perturbation

Noise perturbation is applied independently to each element of pure signal $V$ based on the signal strength $V_{ij}$ according to the following formula.

- Clipped normal:
  - $V_{\text{obs},ij} = \max(0, V_{ij} + \varepsilon)$; $\varepsilon \sim N(0, \sigma^2)$.
    $E[\varepsilon] = 0$; $\mathrm{Var}[\varepsilon] = \sigma^2$ (before clipping negative values)
- Poisson:
  - $V_{\text{obs},ij} \sim \mathrm{Poisson}(d_{\text{Poission}} * V_{ij})$.
    $E[V_{\text{obs},ij}] = d_{\text{Poission}} V_{ij}$; $\mathrm{Var}[\varepsilon] = d_{\text{Poission}} V_{ij}$.
- Negative binomial:
  - $V_{\text{obs},ij} \sim \mathrm{NB}(\text{mean} = d_{\text{NB}} V_{ij},\ \text{dispersion} = \varphi_{\text{NB}})$.
    $E[V_{\text{obs},ij}] = d_{\text{NB}} V_{ij}$; $\mathrm{Var}[\varepsilon] = d_{\text{NB}} V_{ij} + \varphi_{\text{NB}} {V_{ij}}^2$.
- Gamma:
  - $V_{\text{obs},ij} \sim \mathrm{Gamma}(\text{shape} = 1/\varphi_{\text{Gamma}},\ \text{scale} = \varphi_{\text{Gamma}} * V_{ij})$.
    $E[V_{\text{obs},ij}] = V_{ij}$; $\mathrm{Var}[\varepsilon] = \varphi_{\text{Gamma}} {V_{ij}}^2$.

## Signal-to-noise ratio

To calibrate perturbation strength across noise models, we used the variance based signal-to-noise ratio (SNR) definition<sup><sup>ref:Hastie&:</sup> and pooled over features<sup>ref:Hu</sup>:

$$\mathrm{SNR} = \frac{\sum_{i=1}^{m} \mathrm{Var}[V_{i,\cdot}]}{\sum_{i=1}^{m} \mathrm{Var}[\varepsilon_{i,\cdot}]}.$$

It denotes how much additional variance is added by perturbation. For example, under SNR of 1, perturbation adds the same row variance as the original pure signal. This criteria is calculated on the original $V$ scale. For Poisson and NB noises, it requires dividing $V_{\text{obs},ij}$ by the depth factor $d_{\text{Poisson}}$ or $d_{\text{NB}}$. For each noise level, we calculate parameters $\sigma$, $f_{\text{Poission}}$, $f_{\text{NB}}$, $\varphi_{\text{NB}}$, and $\varphi_{\text{Gamma}}$ to obtain desired variance. For NB noise, we select a dispersion parameter such that half of the variance comes from the quadratic term ($\varphi_{\text{NB}} {V_{ij}}^2$).

## Analyses of variance share

Within each replicate, we ranked features by decreasing observed row sum before scaling. For Fig. 1E,F, we divided this ranking into three nearly equal groups (high, middle and low expression) and annotate each feature. We kept all runs and excluded only features with zero expression after perturbation.

We split the observed matrix into the noiseless signal on the observation scale and a noise residual. On the count scale, the signal is $dV$ for Poisson and negative binomial noise, where $d$ is the corresponding depth factor. For the other models, the signal is $V$. We applied the same row and column multipliers estimated from the observations to both parts. For analyses of $Z$, we also applied the same marginal weights to both parts.

At each stage, let $O$ denote the observed matrix, $V$ the corresponding signal and $\varepsilon = O - V$ the residual. We calculated the variance share of each matrix $Y \in \{O,V,\varepsilon\}$ as a percentage,

$$
\text{variance share} = 100 \times \frac{\sum_{i\in G}\mathrm{Var}_j(Y_{ij})}
{\sum_i\mathrm{Var}_j(O_{ij})}.
$$

We calculated each variance across samples.
We calculated shares within each replicate before averaging.
The signal and noise bars omit the covariance part between signal and residual, so their sum can differ from the observed share.

## Evaluation metrics

We evaluated component expression profiles and sample mixing proportions separately in each replicate. We restricted the true factors to the retained features and samples and normalized each column of $W$ to sum to one, giving $W^\ast$. The columns of $H$ already sum to one. For a reference matrix $A$ and an estimate $B$ of the same dimensions $p \times q$, we calculated the root-mean-square error across all entries,

$$
\mathrm{RMSE}(A,B) = \sqrt{\frac{1}{pq}\sum_{i=1}^p\sum_{j=1}^q(A_{ij}-B_{ij})^2}.
$$

### Deconvolution error

We set negative entries of $\widehat W$ and $\widehat H$ to zero and normalized each column of each matrix to sum to one. Because the order of the fitted components is arbitrary, we matched the rows of the processed $\widehat H$ to those of $H$ by minimizing the total squared difference over all one-to-one assignments. We applied the same permutation to the columns of the processed $\widehat W$. We then calculated RMSE against $W^\ast$ and $H$, respectively.

### Projection error

### Singular value separation

We measured separation at the target rank by $\sigma_{k+1}/\sigma_k$ for the observed matrix before scaling and for $Z$. A ratio near one indicates little separation. For the spectral plots, we divided each singular value by the leading singular value of the same matrix, giving $u_\ell = \sigma_\ell/\sigma_1$. We plotted the replicate mean of $u_\ell/\sum_{j\ge 2}u_j^2$ for $\ell \ge 2$, using all nonleading singular values in the denominator.
