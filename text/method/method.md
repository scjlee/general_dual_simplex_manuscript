# Method

## Mathematical setup

We write $V = WH$ for factorizable non-negative data, where $W$ ($m \times k$) and $H$ ($k \times n$) are non-negative. We write $V_{\text{obs}}$ for perturbed data, which generally do not factorize exactly with $k$ components. The exact geometric results assume $\mathrm{rank}(V) = k$ and positive row and column sums. For $V_{\text{obs}}$, the same scaling and singular value decomposition apply when all row and column sums are positive, but the rank-$k$ factorization is then approximate. Scaling to uniform or other prescribed row and column sums further requires a pattern of zeros that permits them.

## Generalized DualSimplex (GDS) method

GDS takes a non-negative matrix $V$ or $V_{\text{obs}}$ with positive row and column sums, a target rank $2 \le k \le \min(m,n)$ and a scaling scheme. We normalize the scaled matrix to a grand total of one for the analyses. We give the derivations for any positive total $T$.

### Prescribed marginal scaling

For positive row multipliers $\mathbf a \in \mathbb R_{>0}^m$ and column multipliers $\mathbf b \in \mathbb R_{>0}^n$, positive diagonal scaling produces $\widetilde V = D_a V D_b$, where $D_x$ places vector $\mathbf x$ on the diagonal. Its row and column sums (marginals) are $\mathbf r = \widetilde V \mathbf 1_n$ and $\mathbf c = \widetilde V^T \mathbf 1_m$, with total $T = \mathbf 1_m^T \mathbf r = \mathbf 1_n^T \mathbf c$. Conversely, positive target marginals $(\mathbf r, \mathbf c)$ with equal totals ($\sum_{i=1}^m r_i = \sum_{j=1}^n c_j = T$) are feasible (attainable by positive diagonal scaling of $V$) if and only if there exists a non-negative matrix with the exact same nonzero positions (support) as $V$ whose row and column sums equal $\mathbf r$ and $\mathbf c$ <sup>ref:Idel</sup>.

When $(\mathbf r, \mathbf c)$ are feasible, alternating row and column rescaling by the Sinkhorn–Knopp algorithm,

$$
\mathbf u^{(t)} = \frac{\mathbf r}{V \mathbf v^{(t-1)}},
\qquad
\mathbf v^{(t)} = \frac{\mathbf c}{V^T \mathbf u^{(t)}}
$$

(with entrywise division from $\mathbf v^{(0)} = \mathbf 1_n$), converges to a unique scaled matrix $\widetilde V = D_a V D_b$ with row sums $\mathbf r$ and column sums $\mathbf c$ <sup>ref:Idel</sup>. Individual multipliers $(\mathbf a, \mathbf b)$ are unique up to one reciprocal positive scalar $(\gamma \mathbf a, \gamma^{-1} \mathbf b)$ per connected component of the bipartite graph connecting feature $i$ to sample $j$ wherever $V_{ij} > 0$.

We compared three scaling schemes at $T = 1$.

- **Uniform scaling** uses Sinkhorn–Knopp balancing to give every feature the same row sum $r_i = 1/m$ and every sample the same column sum $c_j = 1/n$, as in DualSimplex <sup>ref:Kleverov</sup>.
- **Expression scaling** divides $V$ by its grand total, preserving the relative row and column sums.
- **Landa scaling** uses Poisson bi-whitening to determine the row and column multipliers.

### Subspace estimation

From $\widetilde V$ with positive marginals $\mathbf r$ and $\mathbf c$, define row-normalized feature profiles $V_{\mathrm{ss}} = D_r^{-1} \widetilde V$ and column-normalized sample profiles $V_{\mathrm{fs}} = \widetilde V D_c^{-1}$, which satisfy $D_r V_{\mathrm{ss}} = \widetilde V = V_{\mathrm{fs}} D_c$. The entrywise geometric mean of the two profile matrices defines the standardized matrix

$$
Z = D_r^{-1/2} \widetilde V D_c^{-1/2}
= D_r^{1/2} V_{\mathrm{ss}} D_c^{-1/2}
= D_r^{-1/2} V_{\mathrm{fs}} D_c^{1/2},
\qquad
Z_{ij} = \sqrt{(V_{\mathrm{ss}})_{ij}(V_{\mathrm{fs}})_{ij}} = \frac{\widetilde V_{ij}}{\sqrt{r_i c_j}} = \frac{a_i b_j}{\sqrt{r_i c_j}} V_{ij}.
$$

We compute the leading $k$ singular triplets of $Z$, written $Z_k = S^T \Sigma R$, where $S \in \mathbb R^{k \times m}$ and $R \in \mathbb R^{k \times n}$ have orthonormal rows ($S S^T = R R^T = I_k$) and $\Sigma = \operatorname{diag}(\sigma_1, \dots, \sigma_k)$ contains the leading $k$ singular values in descending order. For factorizable $V = WH$ of rank $k$, $Z$ has rank $k$ and $Z = S^T \Sigma R$ exactly. The paired projection matrices are $\Phi = S D_r^{-1/2}$ and $\Psi = R D_c^{-1/2}$, which are orthonormal under the marginal-weighted inner products ($\Phi D_r \Phi^T = I_k$, $\Psi D_c \Psi^T = I_k$) and map feature and sample profiles to $V_{\mathrm{ss}} \Psi^T$ and $\Phi V_{\mathrm{fs}}$.

**Leading singular pair and connected-support requirement.** Because $\widetilde V \mathbf 1_n = \mathbf r$ and $\widetilde V^T \mathbf 1_m = \mathbf c$, the positive unit vectors $S_{1,\ast}^T = \sqrt{\mathbf r / T}$ and $R_{1,\ast}^T = \sqrt{\mathbf c / T}$ satisfy $Z R_{1,\ast}^T = S_{1,\ast}^T$ and $Z^T S_{1,\ast}^T = R_{1,\ast}^T$ (with square roots taken entrywise). For any vectors $\mathbf x \in \mathbb R^m$ and $\mathbf y \in \mathbb R^n$, Cauchy–Schwarz gives

$$
|\mathbf x^T Z \mathbf y|
= \left| \sum_{i,j} \left(x_i \sqrt{\frac{\widetilde V_{ij}}{r_i}}\right)\left(y_j \sqrt{\frac{\widetilde V_{ij}}{c_j}}\right) \right|
\le \left(\sum_{i,j} x_i^2 \frac{\widetilde V_{ij}}{r_i}\right)^{1/2} \left(\sum_{i,j} y_j^2 \frac{\widetilde V_{ij}}{c_j}\right)^{1/2}
= \|\mathbf x\|_2 \|\mathbf y\|_2,
$$

so $\sigma_1 = 1$ is the largest singular value of $Z$ and $(\sqrt{\mathbf r/T}, \sqrt{\mathbf c/T})$ is a leading singular pair. When the feature–sample bipartite graph of nonzero entries of $\widetilde V$ is connected, $\sigma_1 = 1$ is simple ($\sigma_2 < 1$) and this leading singular pair is unique up to simultaneous sign flip. Taking the positive pair as the first rows of $S$ and $R$ yields $\Phi_{1,\ast} = T^{-1/2}\mathbf 1_m^T$ and $\Psi_{1,\ast} = T^{-1/2}\mathbf 1_n^T$, giving every unit-sum profile first coordinate $1/\sqrt T$. At $T = 1$, this coordinate equals one.

The marginal-weighted mean feature profile is $\sum_{i=1}^m (r_i/T)(V_{\mathrm{ss}})_{i,\ast} = \mathbf c^T/T$, and the marginal-weighted mean sample profile is $\sum_{j=1}^n (c_j/T)(V_{\mathrm{fs}})_{\ast,j} = \mathbf r/T$.

Mathematically, the centered matrix $Z - \sqrt{\mathbf r}\sqrt{\mathbf c}^T / T$ is the standardized residual matrix of classical correspondence analysis <sup>ref:Greenacre</sup> applied to the scaled matrix $\widetilde V$ (coinciding with classical correspondence analysis of $V$ under Expression scaling).

### Vertex identification

For factorizable $V = WH$ of rank $k$ under positive diagonal scaling $\widetilde V = D_a V D_b = (D_a W)(H D_b)$, let $\mathbf w = (D_a W)^T \mathbf 1_m = W^T \mathbf a$ and $\mathbf h = (H D_b)\mathbf 1_n = H \mathbf b$ denote the positive column sums of $D_a W$ and row sums of $H D_b$. Normalizing the columns of $D_a W$ and the rows of $H D_b$ to sum to one gives $\widetilde W = D_a W D_w^{-1}$ ($\mathbf 1_m^T \widetilde W = \mathbf 1_k^T$) and $\widetilde H = D_h^{-1} H D_b$ ($\widetilde H \mathbf 1_n = \mathbf 1_k$). Defining the diagonal component-mass matrix $M = D_w D_h$ (with $\sum_{t=1}^k M_{tt} = T$) yields $\widetilde V = \widetilde W M \widetilde H$. The normalized profiles then satisfy $V_{\mathrm{ss}} = B_{\mathrm{ss}}\widetilde H$ with $B_{\mathrm{ss}} = D_r^{-1}\widetilde W M$ ($B_{\mathrm{ss}}\mathbf 1_k = \mathbf 1_m$) and $V_{\mathrm{fs}} = \widetilde W B_{\mathrm{fs}}$ with $B_{\mathrm{fs}} = M\widetilde H D_c^{-1}$ ($\mathbf 1_k^T B_{\mathrm{fs}} = \mathbf 1_n^T$), so every feature profile is a convex combination of rows of $\widetilde H$ and every sample profile is a convex combination of columns of $\widetilde W$.

**Diagonal link, conditional vertex determination and reconstruction.** Defining the projected sample-simplex vertices $\Omega = \Phi \widetilde W \in \mathbb R^{k \times k}$ and feature-simplex vertices $X = \widetilde H \Psi^T \in \mathbb R^{k \times k}$, we have $\Omega_{1,\ast} = T^{-1/2}\mathbf 1_k^T$, $X_{\ast,1} = T^{-1/2}\mathbf 1_k$, and

$$
\Omega M X = \Phi \widetilde W M \widetilde H \Psi^T = \Phi \widetilde V \Psi^T = S Z R^T = \Sigma.
$$

Because $\operatorname{rank}(V) = k$, $\Sigma$ is nonsingular, so $\Omega$ and $X$ are invertible and $\Omega M = \Sigma X^{-1}$ (equivalently $M X = \Omega^{-1}\Sigma$). For a fixed SVD of $Z$ and known total $T$, the constant first row $\Omega_{1,\ast} = T^{-1/2}\mathbf 1_k^T$ implies that the first row of $\Sigma X^{-1}$ equals $(M_{11}, \dots, M_{kk}) / \sqrt T$, uniquely determining $M$ and therefore $\Omega = (\Sigma X^{-1}) M^{-1}$ from $X$ (and symmetrically determining $M$ and $X$ from $\Omega$). Conversely, because $D_r^{-1/2}\widetilde W$ lies in the column space of $Z$ ($S^T S D_r^{-1/2}\widetilde W = D_r^{-1/2}\widetilde W$) and $\widetilde H D_c^{-1/2}$ lies in the row space of $Z$ ($\widetilde H D_c^{-1/2} R^T R = \widetilde H D_c^{-1/2}$), the scaled factors reconstruct from the projected vertices via

$$
\widetilde W = D_r \Phi^T \Omega,
\qquad
\widetilde H = X \Psi D_c.
$$

For rank-$k$ factorizable data, the true vertices satisfy $\Omega M X = \Sigma$. To estimate the vertices and component masses, we use coordinate descent with the first row of $\Omega$ and the first column of $X$ fixed at one. We penalize departures from the link by $\|\Sigma - \Omega M X\|_F^2$. Weighted hinge penalties discourage negative entries in $\widetilde W$ and $\widetilde H$ but do not guarantee non-negativity.

### Reverse scaling

For deconvolution, each column of $H$ contains mixing proportions that sum to one ($\mathbf 1_k^T H = \mathbf 1_n^T$). Reversing the scaling gives the product $\widehat W \widehat H = D_a^{-1} \widetilde W M \widetilde H D_b^{-1}$. Multiplying a row of $\widehat H$ and dividing the corresponding column of $\widehat W$ by the same positive constant leaves this product unchanged.

To make the estimated mixing proportions sum as closely as possible to one in each sample, we estimate the component scales $\mathbf g$ by least squares,

$$
\mathbf g = \arg\min_{\mathbf g \in \mathbb R^k} \left\| D_b^{-1} \widetilde H^T \mathbf g - \mathbf 1_n \right\|_2,
$$

returning $\widehat W = D_a^{-1}\widetilde W M D_g^{-1}$ and $\widehat H = D_g \widetilde H D_b^{-1}$. This requires $\operatorname{rank}(\widetilde H) = k$. The component scales must be positive. A negative $g_t$ reverses the signs of both factors for component $t$, and a zero $g_t$ makes $D_g^{-1}$ undefined. Under perturbation or rank mismatch, the column sums of $\widehat H$ may differ from one. We require prior normalization for sequencing depth because the $k$ component scales cannot account for arbitrary sample-specific depth factors.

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

Within each replicate, we ranked features by decreasing observed row sum before scaling. For Fig. 1E,F, we divided this ranking into three nearly equal groups (high, middle and low expression) and kept each feature in the same group before and after scaling. We used only runs with complete variance shares at both stages. This excluded clipped normal runs in which clipping left an entire feature at zero.

For the comparison across scaling schemes, we kept all runs and excluded only features without a scaling multiplier. We pooled the within-run ranks across replicates, scaling schemes, noise models and noise levels and divided them into thirds.

We split the observed matrix into the noiseless signal on the observation scale and a noise residual. On the count scale, the signal is $dV$ for Poisson and negative binomial noise, where $d$ is the corresponding depth factor. For the other models, the signal is $V$. We applied the same row and column multipliers estimated from the observations to both parts. For analyses of $Z$, we also applied the same marginal weights to both parts.

At each stage, let $A$ denote the observed matrix, $S_A$ the corresponding signal and $E_A = A - S_A$ the residual. For a group of features $G$, we calculated the variance share of each matrix $Y \in \{A,S_A,E_A\}$ as a percentage,

$$
p_G(Y) = 100\,\frac{\sum_{i\in G}\mathrm{Var}_j(Y_{ij})}
{\sum_i\mathrm{Var}_j(A_{ij})}.
$$

We calculated each variance across samples. The denominator is the total observed variance at that stage. We used a single row for individual feature shares and all rows for overall signal and noise shares. We calculated shares within each replicate before averaging. The signal and noise bars omit twice the covariance between signal and residual, so their sum can differ from the observed share.

## Evaluation metrics

We evaluated component expression profiles and sample mixing proportions separately in each replicate. We restricted the true factors to the retained features and samples and normalized each column of $W$ to sum to one, giving $W^\ast$. The columns of $H$ already sum to one. For a reference matrix $A$ and an estimate $B$ of the same dimensions $p \times q$, we calculated the root-mean-square error across all entries,

$$
\mathrm{RMSE}(A,B) = \sqrt{\frac{1}{pq}\sum_{i=1}^p\sum_{j=1}^q(A_{ij}-B_{ij})^2}.
$$

### Deconvolution error

We set negative entries of $\widehat W$ and $\widehat H$ to zero and normalized each column of each matrix to sum to one. Because the order of the fitted components is arbitrary, we matched the rows of the processed $\widehat H$ to those of $H$ by minimizing the total squared difference over all one-to-one assignments. We applied the same permutation to the columns of the processed $\widehat W$. We then calculated RMSE against $W^\ast$ and $H$, respectively.

### Projection error

To assess subspace estimation independently of vertex fitting, we projected the true factors onto the estimated rank-$k$ subspaces after reversing the scaling. Let $Q_W$ and $Q_H$ have orthonormal columns spanning the column spaces of $D_a^{-1}D_r\Phi^T$ and $D_b^{-1}D_c\Psi^T$, respectively. The orthogonal projections are

$$
W_{\mathrm{proj}} = Q_W Q_W^T W^\ast,
\qquad
H_{\mathrm{proj}} = H Q_H Q_H^T.
$$

We calculated RMSE between each projected factor and its reference without clipping or renormalizing the projection. This measures the smallest error attainable within each estimated linear subspace before imposing non-negativity or sum constraints.

### Singular value separation

We measured separation at the target rank by $\sigma_{k+1}/\sigma_k$ for the observed matrix before scaling and for $Z$. A ratio near one indicates little separation. For the spectral plots, we divided each singular value by the leading singular value of the same matrix, giving $u_\ell = \sigma_\ell/\sigma_1$. We plotted the replicate mean of $u_\ell/\sum_{j\ge 2}u_j^2$ for $\ell \ge 2$, using all nonleading singular values in the denominator.
