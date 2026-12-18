# From SVD and Eckart–Young to "X Analysis" and the BBP Phase Transition

A conceptual and mathematical guide to how **Singular Value Decomposition (SVD)**, the **Eckart–Young–Mirsky theorem**, classical **"X analysis"** multivariate methods (PCA, CCA, LDA, CA, RDA, PLS, MDS, and Factor Analysis), and the **Baik–Ben Arous–Péché (BBP) phase transition** fit together as one four-stage story.

Companion Zotero bibliography: `artifact/20261204_svd_eckart_young_bbp_multivariate_analysis.bib` (import in Zotero via **File → Import**; `keywords` map to Zotero Tags and `annote` maps to Notes). Revised after independent review by Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high; recorded in `artifact/handoff/20261204-1739_codex_svd_bbp_review_response.md`).

---

## Executive Overview: Four Layers of One Story

The four topics are not isolated results. They form a single progression from **exact linear algebra** to **deterministic approximation**, then to **classical multivariate statistics**, and finally to **high-dimensional random-matrix limits**:

```mermaid
flowchart LR
    A["1. SVD / Weighted GSVD<br/>Canonical orthogonal decomposition<br/>of any rectangular matrix"] --> B["2. Eckart-Young-Mirsky<br/>Truncated SVD is the exact best<br/>rank-k fit to the observed matrix"]
    B --> C["3. Classical 'X Analysis'<br/>PCA, CCA, LDA, CA, RDA, PLS, MDS:<br/>choose preprocessing & metric, run SVD"]
    C --> D["4. BBP Phase Transition<br/>When p/n -> gamma > 0 under noise:<br/>detection wall, biased axes, shrinkage"]
```

| Layer | Core Question | Mathematical Breakthrough | Core Implication |
|---|---|---|---|
| **1. SVD & Weighted GSVD** | How to decompose any rectangular linear map (under Euclidean or separable weighted inner products) into decoupled orthogonal 1D components? | Every rectangular matrix $A \in \mathbb{R}^{m \times n}$ admits orthogonal diagonalization $A = U \Sigma V^T$ using *two* orthonormal bases; separable metric weights reduce to ordinary SVD of $M^{1/2} A W^{1/2}$. | One computational engine handles rank, geometry, pseudoinverses, and row–column duality for arbitrary rectangular tables. |
| **2. Eckart–Young–Mirsky** | What is the closest matrix $B$ of rank $\le k$ to a given matrix $A$? | Despite the rank constraint being non-convex, truncating an SVD to its top $k$ terms is a global optimum for *every* unitarily invariant norm. | Justifies rank-$k$ SVD truncation as optimal **compression** of an observed matrix, and gives closed-form solutions to classical multivariate objectives. |
| **3. "X Analysis" (PCA, CCA, LDA, CA, ...)** | How to extract low-dimensional structure answering a specific scientific question (variance, cross-correlation, class separation, contingency association, distances)? | Nearly all linear multivariate methods reduce to the same two-step template: **center/scale/whiten** the table(s) to encode the question and metric, then apply **SVD/eigendecomposition + Eckart–Young**. | Methods differ primarily in *what matrix is passed to SVD* (their row/column metrics and covariance whitening). Whitening buys invariance, but becomes unstable when $p \sim n$. |
| **4. BBP Phase Transition** | When data are noisy and high-dimensional ($p/n \to \gamma > 0$), do sample SVD / PCA / CCA / LDA recover the true low-rank structure? | Sharp random-matrix phase transitions: below a critical signal-to-noise threshold, spikes stay buried in the noise bulk (and ordinary spiked PCA/SVD vectors lose alignment); above it, eigenvalues/singular values inflate and estimated vectors remain strictly biased. | Eckart–Young optimizes fit to **observed data**, not recovery of **true signal**. High dimensions separate detection, direction estimation, and matrix denoising, motivating shrinkage, regularization, sparsity, or noise stabilization. |

---

## 1. Singular Value Decomposition (SVD) and Generalized SVD (GSVD)

### 1.1 Questions Asked and Problems Solved

Square symmetric matrices are diagonalized by an orthonormal eigenbasis ($A = Q \Lambda Q^T$). Real data tables, however, are almost always **rectangular** ($m$ features $\times$ $n$ samples, or $n$ observations $\times$ $p$ variables): row space $\mathbb{R}^n$ and column space $\mathbb{R}^m$ have different dimensions and different physical units.

SVD asks: **Can we choose one orthonormal basis for the input (row) space and a second orthonormal basis for the output (column) space so that *any* linear map $A \in \mathbb{R}^{m \times n}$ acts purely by non-negative diagonal scaling along paired axes?**

Metric-weighted GSVD asks the next question: **What if Euclidean distance is the wrong geometry for rows or columns**—for example, when samples have unequal weights, features have unequal scales or variances, or counts follow $\chi^2$ geometry?

### 1.2 Mathematical Novelty

1. **Universal orthogonal diagonalization for rectangular matrices.** Early derivations arose in bilinear-form theory—Beltrami (1873) for real square nonsingular matrices with distinct singular values and Jordan (1874) for general real square bilinear forms—followed by Schmidt (1907) for integral operators with unsymmetric kernels (surveyed in Stewart, 1993). In its modern general form, every rectangular matrix $A \in \mathbb{R}^{m \times n}$ of rank $r \le \min(m,n)$ factors as

   $$A = U \Sigma V^T = \sum_{i=1}^{r} \sigma_i u_i v_i^T,$$

   where $U = [u_1, \dots, u_m] \in \mathbb{R}^{m \times m}$ and $V = [v_1, \dots, v_n] \in \mathbb{R}^{n \times n}$ are orthogonal ($U^T U = I_m$, $V^T V = I_n$), and $\Sigma \in \mathbb{R}^{m \times n}$ is diagonal with uniquely determined singular values $\sigma_1 \ge \sigma_2 \ge \dots \ge \sigma_r > 0$. Equivalently, $A v_i = \sigma_i u_i$ and $A^T u_i = \sigma_i v_i$: left and right singular vectors are coupled **dual** bases, and $u_i, v_i$ are eigenvectors of $A A^T$ and $A^T A$ with shared nonzero eigenvalues $\sigma_i^2$.
2. **Numerical breakthrough without squaring condition numbers.** For nearly a century SVD was mostly theoretical because forming $A^T A$ squares the condition number ($\kappa(A^T A) = \kappa(A)^2$, for full column rank or under the nonzero-singular-value convention $\sigma_1/\sigma_r$) and destroys small singular values in floating-point arithmetic. Golub & Kahan (1965) and Golub & Reinsch (1970) introduced Householder bidiagonalization plus implicit QR iteration directly on $A$, turning SVD into a backward-stable workhorse (Golub & Van Loan, 2013).
3. **Critical disambiguation — two distinct notions of "GSVD":**
   - **Metric-weighted GSVD (multivariate statistics / French school):** Given positive-definite symmetric row metric $M \in \mathbb{R}^{m \times m}$ and column metric $W \in \mathbb{R}^{n \times n}$ (Greenacre, 1984; Escoufier, 1987; Abdi, 2007), decompose

     $$A = \Phi \Sigma \Psi^T, \qquad \Phi^T M \Phi = I, \qquad \Psi^T W \Psi = I.$$

     Setting $Z = M^{1/2} A W^{1/2}$ and taking the ordinary SVD $Z = U \Sigma V^T$ recovers $\Phi = M^{-1/2} U$ and $\Psi = W^{-1/2} V$.
   - **Quotient GSVD of a matrix pair (numerical linear algebra):** Given two matrices $A \in \mathbb{R}^{m \times p}$ and $B \in \mathbb{R}^{q \times p}$ with the same number of columns (Van Loan, 1976; Paige & Saunders, 1981), simultaneously factor $A = U C X^T$ and $B = V S X^T$ with $U, V$ orthogonal and $X$ invertible. When the stacked matrix $\bigl[\begin{smallmatrix} A \\ B \end{smallmatrix}\bigr]$ has full column rank $p$, the non-negative diagonal factors satisfy $C^T C + S^T S = I_p$; for an arbitrary rank-deficient pair, Paige & Saunders (1981) separate the common nullspace and normalize on the rank-sized active block. This solves $A^T A v = \lambda B^T B v$ stably without forming cross-products or inverting $B^T B$—directly relevant to ill-conditioned CCA and LDA.

### 1.3 Implications

- **Fundamental subspaces in one shot:** SVD simultaneously exposes the rank, column space, row space, nullspaces, Moore–Penrose pseudoinverse $A^+ = V \Sigma^+ U^T$, and spectral/Frobenius norms.
- **Row–column duality:** Rows and columns live in linked coordinate systems connected by the exact transition equations $u_i = \sigma_i^{-1} A v_i$ and $v_i = \sigma_i^{-1} A^T u_i$. This duality powers biplots (Gabriel, 1971), Correspondence Analysis, and dual-simplex factorization.
- **Metric modularity:** Any least-squares or inner-product-weighted spectral problem with **separable** left and right weights $(M, W)$ reduces to forming $M^{1/2} A W^{1/2}$ and running ordinary SVD.

---

## 2. The Eckart–Young–Mirsky Theorem

### 2.1 Questions Asked and Problems Solved

SVD represents a matrix exactly as a sum of $r$ rank-1 layers. In data compression, factor modeling, and exploratory visualization, we want a simpler rank-$k$ summary ($k < r$). The theorem asks: **Among all matrices $B \in \mathbb{R}^{m \times n}$ with $\mathrm{rank}(B) \le k$, which one minimizes the approximation error $\|A - B\|$?**

### 2.2 Mathematical Novelty

1. **Global optimality of a non-convex problem in closed form.** The set $\{B \in \mathbb{R}^{m \times n} : \mathrm{rank}(B) \le k\}$ is non-convex (the sum of two rank-$k$ matrices can have rank $2k$). Remarkably, a global minimizer requires no iterative non-convex search: it is obtained directly by truncating an SVD of $A$ to its top $k$ terms,

   $$A_k = \sum_{i=1}^{k} \sigma_i u_i v_i^T.$$

2. **Historical progression across norms:**
   - **Schmidt (1907)** proved the infinite-dimensional $L^2$ (Hilbert–Schmidt) version for integral-equation kernels.
   - **Eckart & Young (1936)**, motivated by psychometric factor tables, proved the finite-matrix least-squares (**Frobenius norm**) result for real matrices:

     $$\min_{\mathrm{rank}(B) \le k} \|A - B\|_F = \|A - A_k\|_F = \sqrt{\sum_{i=k+1}^{r} \sigma_i^2}.$$

     For $1 \le k < r$, the Frobenius-norm minimizer $A_k$ is unique if and only if $\sigma_k > \sigma_{k+1}$.
   - **Mirsky (1960)** proved via von Neumann's symmetric gauge functions that the *very same* truncated SVD $A_k$ simultaneously minimizes $\|A - B\|$ for **every unitarily invariant norm** (any norm satisfying $\|Q_1 C Q_2\| = \|C\|$ for orthogonal/unitary $Q_1, Q_2$). In particular:
     - **Spectral (operator 2-) norm:** $\min_{\mathrm{rank}(B) \le k} \|A - B\|_2 = \sigma_{k+1}$.
     - **Nuclear (trace) norm:** $\min_{\mathrm{rank}(B) \le k} \|A - B\|_* = \sum_{i=k+1}^{r} \sigma_i$.
     - **Weighted Frobenius norm corollary (metric-weighted GSVD):** Minimizing $\|M^{1/2}(A - B)W^{1/2}\|_F$ over $\mathrm{rank}(B) \le k$ is solved by truncating the metric-weighted GSVD $A_k = \sum_{i=1}^k \sigma_i \phi_i \psi_i^T$.
3. **Deterministic perturbation bridge (Wedin, 1972):** Eckart–Young is purely deterministic—it says nothing about an unobserved "true" matrix $X$ when we only observe $Y = X + E$. Two separate deterministic guarantees hold when perturbation noise is small:
   - **Matrix approximation:** If $\operatorname{rank}(X) \le k$, then Eckart–Young and the triangle inequality give $\|Y_k - X\|_2 \le \|Y_k - Y\|_2 + \|Y - X\|_2 \le 2\|E\|_2$, so $Y_k \to X$ in operator norm whenever $\|E\|_2 \to 0$.
   - **Subspace stability (Wedin, 1972):** If the singular-value gap $\delta = \sigma_k(X) - \sigma_{k+1}(Y) > 0$, Wedin's $\sin\Theta$ theorem bounds the canonical angles between the top-$k$ left and right singular subspaces of $X$ and $Y$ in any unitarily invariant norm (such as $\|\sin\Theta\|_2$ or $\|\sin\Theta\|_F$) by $O(\|E\| / \delta)$.

### 2.3 Implications

- **Nested optimal representations:** Within a fixed choice of SVD (singular-value ties allow orthogonal rotations within the tied subspace), $A_1, A_2, \dots, A_k$ are built sequentially by adding one orthogonal rank-1 term at a time, so increasing $k$ preserves the first $k-1$ axes.
- **Instant solution to classical multivariate problems:** Whenever a statistical method can be written as minimizing a Frobenius (or separable weighted Frobenius) reconstruction error of rank $\le k$—or equivalently maximizing a trace of quadratic forms over orthonormal bases—Eckart–Young–Mirsky immediately gives a global closed-form SVD solution.
- **The crucial statistical blind spot (data fitting vs. signal recovery):** Eckart–Young proves that $Y_k$ is the best rank-$k$ approximation **to the observed noisy matrix $Y = X + E$**, *not* to the unobserved noiseless signal $X$. Keep two classical regimes strictly distinct:
  - In **deterministic matrix denoising**, $Y_k$ recovers $X$ only if $\|E\|_2 \to 0$ (small noise relative to signal).
  - In **classical fixed-$p$, large-$n$ PCA** (Anderson, 1963), the noise matrix $E$ does *not* vanish—even for $p = 1$, a rank-1 truncation keeps the entire noisy data row whose norm grows like $\sqrt{n}$ for fixed entry variance! Instead, the sample covariance $S$ converges to the *noisy* population covariance $\Sigma$, whose separated eigenspaces coincide with the signal eigenspaces under isotropic noise ($\Sigma = \Sigma_{\text{sig}} + \sigma^2 I_p$).
  - When $p/n \to \gamma > 0$, *even covariance eigenspaces* lose consistency—the exact failure analyzed by BBP theory.

---

## 3. "X Analysis": Multivariate Spectral Methods as Preprocessed (G)SVD

### 3.1 Questions Asked and Problems Solved

Classical multivariate statistics grew out of distinct applied problems across biology, psychology, ecology, and chemistry. Each "X analysis" poses a different question about one or two data tables (convention below: $X \in \mathbb{R}^{n \times p}$ has $n$ samples as rows and $p$ features as columns, centered as $\tilde{X} = J X$ where $J = I_n - \frac{1}{n}\mathbf{1}\mathbf{1}^T$):

- **PCA (Principal Component Analysis):** *Single table $X$.* Find orthogonal directions capturing maximum variance—or equivalently the closest low-dimensional affine subspace to the sample cloud (Pearson, 1901; Hotelling, 1933; Jolliffe, 2002).
- **CCA (Canonical Correlation Analysis):** *Two paired tables $(X, Y)$ on the same $n$ samples.* Find linear combinations $Xu$ and $Yv$ with maximum scale-invariant Pearson correlation (Hotelling, 1936).
- **LDA (Linear Discriminant Analysis):** *Table $X$ plus $G$ class labels.* Find linear projections maximizing between-class separation relative to within-class scatter (Fisher, 1936; Rao, 1948).
- **CA (Correspondence Analysis):** *Non-negative contingency / count table $N \in \mathbb{R}_{\ge 0}^{m \times n}$.* Find low-dimensional row and column coordinates best representing departures from row–column independence in $\chi^2$ distance (Hirschfeld, 1935; Benzécri, 1973; Greenacre, 1984, 2017).
- **RDA (Redundancy Analysis):** *Predictor table $X$ and response table $Y$.* Find directions in $Y$ constrained to be linear combinations of $X$ that explain the maximum total variance of $Y$ (Rao, 1964; van den Wollenberg, 1977).
- **PLS (Partial Least Squares):** *Paired tables $(X, Y)$, often with $p, q \gg n$.* Find latent directions maximizing cross-covariance between $X$ and $Y$ without inverting sample covariance matrices (Wold, 1966, 1975, 1985; Wegelin, 2000; Barker & Rayens, 2003; Rosipal & Krämer, 2006).
- **Classical MDS / PCoA (Principal Coordinates Analysis):** *Pairwise dissimilarity matrix $D \in \mathbb{R}^{n \times n}$.* Embed $n$ objects into $\mathbb{R}^k$ so Euclidean distances best reproduce $D$ (Torgerson, 1952; Gower, 1966).
- **Factor Analysis (FA) — the instructive non-SVD contrast:** *Single table $X$.* Decompose covariance into *shared* low-rank latent factors plus *feature-specific* independent noise: $\Sigma = \Lambda \Lambda^T + \Psi$ with diagonal $\Psi$ (Spearman, 1904; Anderson & Rubin, 1956; Lawley & Maxwell, 1971).

### 3.2 Mathematical Novelty: Individual Objectives and One Unifying Geometry

#### The Unifying Lens: Escoufier's Duality Diagram and Generalized Eigenproblems

Escoufier (1987), building on Benzécri's French geometric school (Greenacre, 1984; Abdi, 2007; and Holmes, 2008, which explicitly develops PCA, CA, and discriminant analysis through the diagram), showed that descriptive "X analyses" are specified by a **duality diagram** $(A, Q, D)$—a data table $A$, a column inner-product metric $Q$, and a row weight/metric matrix $D$—reducing directly to the **ordinary SVD of $D^{1/2} A Q^{1/2}$** followed by Eckart–Young truncation. Equivalently, De Bie, Cristianini & Rosipal (2005) cast PCA, CCA, PLS, and Fisher LDA as instances of a **symmetric generalized eigenproblem** $C_1 v = \lambda C_2 v$. When $C_2 \succ 0$, whitening reduces this to the **symmetric eigendecomposition** of $C_2^{-1/2} C_1 C_2^{-1/2}$ (note: eigendecomposition preserves eigenvalue signs, whereas ordinary SVD orders by $\lvert \lambda \rvert$ unless $C_1$ is positive semidefinite or signs are tracked explicitly; for singular $C_2$, quotient GSVD or regularization is required).

#### Master Comparison Table

Notation: $\tilde{X} = JX \in \mathbb{R}^{n \times p}$ and $\tilde{Y} = JY \in \mathbb{R}^{n \times q}$ are column-centered; $S_{XX} = \frac{1}{n}\tilde{X}^T \tilde{X}$, $S_{YY} = \frac{1}{n}\tilde{Y}^T \tilde{Y}$, $S_{XY} = \frac{1}{n}\tilde{X}^T \tilde{Y}$ (assuming full rank where inverted); $P_X = \tilde{X}(\tilde{X}^T\tilde{X})^{-1}\tilde{X}^T$ is the orthogonal projector onto $\mathrm{col}(\tilde{X})$; for LDA with $G$ nonempty classes, $S_T = \tilde{X}^T \tilde{X} = S_B + S_W$ with $S_W \succ 0$, and $Q_G \in \mathbb{R}^{n \times (G-1)}$ is an orthonormal basis for the centered class-indicator column space; for contingency table $N$ with positive marginals, $P = N / \sum_{ij} N_{ij}$, $a = P\mathbf{1} > 0$, $b = P^T\mathbf{1} > 0$.

| Method | Scientific Question | Variational Objective | Exact Matrix Passed to SVD / Eigendecomposition | Row / Column Metrics $(D, Q)$ | High-Dimensional Fragility ($p \sim n$ or $p > n$) |
|---|---|---|---|---|---|
| **Covariance PCA** | Max variance / closest affine subspace | $\max_{\lVert v \rVert = 1} v^T S_{XX} v$ or $\min_{\mathrm{rank}\le k} \lVert \tilde{X} - B \rVert_F$ | $\mathrm{SVD}\!\left(\frac{1}{\sqrt{n}}\tilde{X}\right)$ | $D = \frac{1}{n} I_n,\; Q = I_p$ | Spiked BBP threshold $\theta_c = \sqrt{p/n}$; sample PCs biased & inconsistent. |
| **Correlation PCA** | Scale-invariant PCA across mixed-unit features | PCA on z-scored features | $\mathrm{SVD}\!\left(\frac{1}{\sqrt{n}}\tilde{X} D_\sigma^{-1}\right)$ | $D = \frac{1}{n} I_n,\; Q = D_\sigma^{-2}$ | Spiked phase transitions depend on the population correlation structure; dividing by noisy small SDs amplifies noise features. |
| **CCA** | Max correlation between two views $(X, Y)$ | $\max_{u,v} \frac{u^T S_{XY} v}{\sqrt{u^T S_{XX} u}\sqrt{v^T S_{YY} v}}$ | $\mathrm{SVD}\!\left(S_{XX}^{-1/2} S_{XY} S_{YY}^{-1/2}\right)$ | Whitened both views ($S_{XX}^{-1}, S_{YY}^{-1}$) | BBP/Wachter wall $r_c = \sqrt{\frac{c_1 c_2}{(1-c_1)(1-c_2)}}$; collapses ($\hat{\rho}_1 = 1$) once $\mathrm{rank}(\tilde{X}) + \mathrm{rank}(\tilde{Y}) > n - 1$. |
| **LDA** | Max between-class to within-class separation | $\max_v \frac{v^T S_B v}{v^T S_W v}$ | $\mathrm{SVD}\!\left(S_W^{-1/2} S_B^{1/2}\right)$ (sq. s.v. $\lambda_{\text{LDA}}$); equivalent directions from $\mathrm{SVD}\!\left(S_T^{-1/2}\tilde{X}^T Q_G\right)$ (sq. s.v. $\rho^2$) | Class weights / Mahalanobis $S_W^{-1}$ | $S_W^{-1}$ blows up as $p \to n - G$; Moore–Penrose Fisher LDA has worst-case error $\to 1/2$ as $p/n \to \infty$ (Bickel & Levina, 2004). |
| **CA** | Departure from independence in count table $N$ | Best rank-$k$ fit to $P - ab^T$ in $\chi^2$ norm | $\mathrm{SVD}\!\left(D_a^{-1/2}(P - ab^T)D_b^{-1/2}\right)$ | $D = D_a^{-1},\; Q = D_b^{-1}$ on $P - ab^T$ | Rare rows/columns have tiny $a_i, b_j$; $D_a^{-1/2}, D_b^{-1/2}$ can amplify low-count noise. |
| **RDA** | Variance of $Y$ explained linearly by $X$ | $\min_{\mathrm{rank}(B)\le k} \lVert \tilde{Y} - \tilde{X}B \rVert_F$ | $\mathrm{SVD}\!\left(\frac{1}{\sqrt{n}} P_X \tilde{Y}\right)$ or $\mathrm{SVD}\!\left(S_{XX}^{-1/2} S_{XY}\right)$ (identical nonzero s.v. & right singular subspaces) | Whitens $X$ only ($S_{XX}^{-1}$), Euclidean on $Y$ | When centered predictors span $\mathrm{col}(J)$ (e.g., full-rank $p \ge n - 1$), $P_X = J$ and RDA degenerates into unconstrained PCA of $\tilde{Y}$. |
| **PLS-SVD** *(and NIPALS PLS)* | Max cross-covariance between $X$ and $Y$ (under common preprocessing) | $\max_{\lVert u \rVert = \lVert v \rVert = 1} u^T S_{XY} v$ *(NIPALS deflates scores after comp. 1)* | $\mathrm{SVD}(S_{XY})$ *(for PLS-SVD & comp. 1 of NIPALS)* | $I_p,\; I_q$ (no covariance inversion) | Survives $p, q \gg n$ without inversion blow-up, at the cost of losing affine invariance. |
| **Classical MDS / PCoA** | Euclidean embedding of pairwise distances $D$ | Best rank-$k$ **PSD** fit to centered Gram matrix $B = -\frac{1}{2} J D^{(2)} J$ | Top-$k$ positive eigenpairs of $B$ (for Euclidean $D$, same nonzero spectrum as $\tilde{X}\tilde{X}^T$) | $I_n,\; I_n$ on Gram matrix $B$ | Inherits PCA's high-dimensional noise geometry when $D$ is Euclidean on noisy features. |
| **Factor Analysis (FA)** *(contrast)* | Separate shared latent factors from feature-specific noise $\Psi$ | Fit $\Sigma = \Lambda \Lambda^T + \Psi$ ($\Psi \succ 0$ diagonal, MLE / minres) | **Not unweighted SVD**; given $\Psi \succ 0$, Gaussian MLE uses top eigenpairs of $\Psi^{-1/2} S_{XX} \Psi^{-1/2}$ with noise-floor subtraction | Noise-precision metric $\Psi^{-1}$ | Jointly estimates $\Psi$; identifiability & Heywood cases ($\hat{\psi}_j \le 0$); bridges to heteroskedastic PCA. |

#### Highlighting the Hidden Algebraic Equivalences

Several famous "different" methods are algebraically tightly coupled:

1. **PCA: Geometric vs. Statistical Equivalence (Pearson 1901 vs. Hotelling 1933).** Pearson asked for the $k$-dimensional plane minimizing perpendicular squared distances to the points (Eckart–Young on $\tilde{X}$); Hotelling asked for orthogonal linear projections maximizing variance. By the Pythagorean decomposition $\|\tilde{X}\|_F^2 = \|\tilde{X} P_V\|_F^2 + \|\tilde{X}(I - P_V)\|_F^2$, minimizing orthogonal residuals is algebraically identical to maximizing projected variance.
2. **LDA and CCA on Class Indicators (Bartlett, 1938; Rao, 1948; Hastie, Tibshirani & Buja, 1994).** Let $Y_{\text{cls}} \in \mathbb{R}^{n \times G}$ be the one-hot indicator matrix for $G$ nonempty classes, $\tilde{Y}_{\text{cls}} = J Y_{\text{cls}}$ its centered version (rank $G - 1$), and $Q_G \in \mathbb{R}^{n \times (G-1)}$ an orthonormal basis for $\mathrm{col}(\tilde{Y}_{\text{cls}})$. Because $\tilde{X}^T \mathbf{1} = 0$, the uncentered and centered class projectors give the same product $\tilde{X}^T P_{\tilde{Y}_{\text{cls}}} \tilde{X} = S_B$, with $S_T = \tilde{X}^T \tilde{X} = S_B + S_W$ (no extra $1/\sqrt{n}$ factor is needed in scatter convention). The two matrices passed to SVD have **different singular spectra**:
   - The $p \times p$ LDA matrix $S_W^{-1/2} S_B^{1/2}$ has squared singular values $\lambda_{\text{LDA}}$.
   - The thin $p \times (G - 1)$ CCA matrix $S_T^{-1/2} \tilde{X}^T Q_G$ has squared singular values $\rho^2$.
   
   Yet with $S_W \succ 0$, maximizing the CCA Rayleigh quotient against $\tilde{Y}_{\text{cls}}$ yields

   $$\rho^2 = \frac{v^T S_B v}{v^T S_T v} = \frac{v^T S_B v}{v^T (S_B + S_W) v} = \frac{\lambda_{\text{LDA}}}{1 + \lambda_{\text{LDA}}} \quad \Longleftrightarrow \quad \lambda_{\text{LDA}} = \frac{\rho^2}{1 - \rho^2}.$$

   Thus the back-transformed feature **directions** (coefficient vectors $v$, as distinct from the resulting sample scores or *canonical variates* $\tilde{X} v$) agree up to normalization and choice of basis in tied eigenspaces, and the eigenvalues satisfy the exact monotone bijection $\lambda_{\text{LDA}} = \rho^2 / (1 - \rho^2)$.
3. **CA $\equiv$ CCA on Row and Column Category Indicators (Hirschfeld, 1935; Greenacre, 1984).** Assuming positive marginals ($a_i > 0, b_j > 0$), expanding a contingency table $N$ of total count $T = \sum_{ij} N_{ij}$ into $T$ observation rows with centered row- and column-category indicator contrasts gives canonical correlations equal to the singular values of the CA standardized residual matrix $D_a^{-1/2}(P - ab^T)D_b^{-1/2}$. Equivalently, starting from the uncentered correspondence matrix $Z_{\text{CA}} = D_a^{-1/2} P D_b^{-1/2}$, subtracting its specific rank-1 leading triplet $\sqrt{a}\sqrt{b}^T$ (with $\sigma_1 = 1$) yields the exact CA residual matrix—even when disconnected block support causes additional unit singular values to appear.
4. **The Two-Block Whitening Continuum (PLS-SVD $\leftrightarrow$ RDA $\leftrightarrow$ CCA):** For centered blocks $(\tilde{X}, \tilde{Y})$ under common preprocessing, the three major two-table spectral methods differ by which covariance matrices are inverted before SVD:
   - **PLS-SVD:** $\mathrm{SVD}(S_{XY})$ — whitens neither block (maximizes covariance). For iterative **NIPALS PLS regression** (Wold, 1966, 1975), the *first* component equals the leading singular pair of $S_{XY}$, while subsequent components deflate along latent *scores* ($t_j = \tilde{X} w_j$) rather than orthogonal weights, so components $\ge 2$ *generally* differ from PLS-SVD (Wegelin, 2000; Rosipal & Krämer, 2006).
   - **RDA:** $\mathrm{SVD}(S_{XX}^{-1/2} S_{XY})$ — whitens $X$ only. Writing the isometry $Q_X = \tilde{X}(\tilde{X}^T\tilde{X})^{-1/2}$, we have $\frac{1}{\sqrt{n}} P_X \tilde{Y} = Q_X (S_{XX}^{-1/2} S_{XY})$, so both matrices share identical right Gram matrices, identical nonzero singular values, and identical right singular subspaces.
   - **CCA:** $\mathrm{SVD}(S_{XX}^{-1/2} S_{XY} S_{YY}^{-1/2})$ — whitens both $X$ and $Y$ (maximizes affine-invariant correlation).
5. **Classical MDS $\equiv$ PCA on Euclidean Distances (Gower, 1966).** Classical MDS / PCoA minimizes Gram-matrix strain $\|B - \hat{B}\|_F$ over *positive semidefinite* matrices $\hat{B}$ of rank $\le k$ by keeping the top $k$ *positive* eigenpairs of $B = -\frac{1}{2} J D^{(2)} J$ (important when $D$ is non-Euclidean and $B$ has negative eigenvalues). When $D_{ij} = \|x_i - x_j\|_2$ is Euclidean, $B = \tilde{X}\tilde{X}^T$ is PSD and shares the nonzero spectrum of $\tilde{X}^T\tilde{X}$—two faces of the same SVD of $\tilde{X}$.
6. **Factor Analysis vs. PCA (Tipping & Bishop, 1999).** Unlike PCA, Factor Analysis posits $x = \Lambda z + \varepsilon$ with $\mathrm{Cov}(\varepsilon) = \Psi = \mathrm{diag}(\psi_1, \dots, \psi_p) \succ 0$. When $\Psi = \sigma^2 I_p$ is isotropic, Gaussian maximum-likelihood estimation recovers the PCA subspace (**Probabilistic PCA**, Tipping & Bishop, 1999), with $\sigma^2$ subtracted from the eigenvalues of the low-rank covariance term $\Lambda\Lambda^T$. In general heteroskedastic FA, $\Psi$ must be estimated jointly with $\Lambda$; for any fixed $\Psi \succ 0$, the Gaussian likelihood step eigendecomposes the noise-whitened covariance $\Psi^{-1/2} S_{XX} \Psi^{-1/2}$ with noise-floor subtraction in whitened coordinates.

### 3.3 Implications

- **Every "X analysis" is a choice of geometry before SVD.** Choosing PCA vs. correlation PCA vs. CA vs. CCA vs. LDA is deciding *which inner product defines "error" in Eckart–Young*.
- **The invariance–stability trade-off:** Inverting sample covariances ($S_{XX}^{-1/2}, S_{YY}^{-1/2}, S_W^{-1/2}$) makes CCA and LDA invariant to arbitrary invertible linear reparameterizations of the features, which is ideal when $p \ll n$. When $p$ approaches $n$, those very inversions blow up small noise eigenvalues, triggering high-dimensional breakdown—explaining why PLS and ridge/shrinkage-regularized variants often outperform raw CCA/LDA in genomics and chemometrics.

---

## 4. The Baik–Ben Arous–Péché (BBP) Phase Transition and High-Dimensional Spectral Theory

### 4.1 Questions Asked and Problems Solved

Classical multivariate asymptotics (Anderson, 1963) held feature dimension $p$ fixed while letting sample size $n \to \infty$, ensuring that sample covariance matrices and their separated eigenspaces are consistent. Modern data (genomics, neuroimaging, finance, signal processing) violate $p \ll n$: $p$ and $n$ are both large, with non-negligible aspect ratio $p/n \to \gamma \in (0, \infty)$. Random matrix theory asks three distinct questions in this proportional regime:

1. **Spectral detection:** How strong must a true low-rank signal be before its sample eigenvalue or singular value separates from the pure-noise bulk?
2. **Direction / subspace estimation:** Once a signal separates from the bulk, how well do sample eigenvectors or singular vectors align with the true signal directions?
3. **Matrix denoising:** If Eckart–Young truncation overfits high-dimensional noise, what spectral estimator minimizes true signal-recovery loss?

### 4.2 Mathematical Novelty

#### 1. The Null Baseline: Pure Noise Has Structured Spread (Marchenko–Pastur, Wachter, Johnstone)

- **Marchenko & Pastur (1967):** If $X \in \mathbb{R}^{p \times n}$ has i.i.d. entries with mean $0$ and variance $1$ ($\Sigma = I_p$) and $p/n \to \gamma \in (0, \infty)$, the empirical eigenvalue distribution of $S = \frac{1}{n} X X^T$ does *not* concentrate at $1$. Its continuous bulk spans

  $$\left[\lambda_-, \, \lambda_+\right] = \left[(1 - \sqrt{\gamma})^2, \, (1 + \sqrt{\gamma})^2\right],$$

  with an additional point mass of $1 - 1/\gamma$ at $0$ whenever $\gamma > 1$. Equivalently, the nonzero singular values of $X/\sqrt{n}$ fill $[\lvert 1 - \sqrt{\gamma}\rvert, \, 1 + \sqrt{\gamma}]$; rescaling by $\max(p, n)$ instead gives singular-value edges $[1 - \sqrt{\beta}, \, 1 + \sqrt{\beta}]$ for $X/\sqrt{\max(p,n)}$ with aspect ratio $\beta = \min(p,n)/\max(p,n) \in (0, 1]$.
- **Johnstone (2001):** Proved that the largest sample eigenvalue of a null real Wishart matrix fluctuates around $(1 + \sqrt{\gamma})^2$ on scale $n^{-2/3}$ according to the **Tracy–Widom $F_1$ law**—and introduced the **spiked covariance model** $\Sigma = I_p + \sum_{j=1}^k \theta_j v_j v_j^T$ to study low-rank signal in high-dimensional PCA.
- **Wachter (1980) and Johnstone (2008):** For two independent high-dimensional Gaussian blocks (null CCA, $p/n \to c_1$, $q/n \to c_2$, $c_1 + c_2 < 1$), squared sample canonical correlations do *not* vanish; they fill the **Wachter bulk** $[d_-, d_+]$ with upper edge

  $$d_+ = \left(\sqrt{c_1(1 - c_2)} + \sqrt{c_2(1 - c_1)}\right)^2,$$

  and the largest null root obeys Tracy–Widom fluctuations (Johnstone, 2008). Under null Gaussian MANOVA / multi-class LDA with common covariance, within-class degrees of freedom $n - G$, and between-class degrees of freedom $G - 1$, transforming Fisher discriminant roots via $\lambda_{\text{LDA}} / (1 + \lambda_{\text{LDA}})$ yields the same Jacobi/Wachter bulk and Tracy–Widom edge mechanics (Johnstone, 2008).

#### 2. The BBP Phase Transition in Spiked Covariance / PCA (Baik, Ben Arous & Péché 2005; Baik & Silverstein 2006; Paul 2007)

Consider the fixed-rank spiked population covariance $\Sigma = I_p + \sum_{j=1}^k \theta_j v_j v_j^T$ with orthonormal spike directions $v_1, \dots, v_k$, population spike eigenvalues $\ell_j = 1 + \theta_j$ ($\theta_j > 0$), and $p/n \to \gamma \in (0, \infty)$.

- **Sharp critical threshold** (established with full fluctuation laws for complex Wishart matrices by Baik, Ben Arous & Péché, 2005; extended to almost-sure eigenvalue limits for general real/complex distributions with finite fourth moments by Baik & Silverstein, 2006; extended to real Gaussian eigenvectors and CLTs for $0 < \gamma < 1$ and simple spikes by Paul, 2007, Theorem 4):

  $$\theta_c = \sqrt{\gamma} \qquad \left(\text{equivalently } \ell_c = 1 + \sqrt{\gamma}\right).$$

- **Subcritical regime ($\theta_j \le \sqrt{\gamma}$):**
  - The sample eigenvalue **fails to escape the noise edge**: $\hat{\lambda}_j \xrightarrow{\text{a.s.}} (1 + \sqrt{\gamma})^2$. (In BBP 2005, fluctuations follow Tracy–Widom for $\theta_j < \sqrt{\gamma}$ and a distinct critical deformed Tracy–Widom law right at $\theta_j = \sqrt{\gamma}$.)
  - For the ordinary sample PCA estimator, the sample eigenvector is **asymptotically orthogonal** to the true direction (Paul, 2007; Johnstone & Lu, 2009):

    $$\lvert \langle \hat{v}_j, v_j \rangle \rvert^2 \xrightarrow{\text{a.s.}} 0.$$

- **Supercritical regime ($\theta_j > \sqrt{\gamma}$):**
  - The sample eigenvalue pops out as an isolated outlier with $n^{-1/2}$ Gaussian fluctuations, **strictly inflated** above the true eigenvalue $\ell_j = 1 + \theta_j$:

    $$\hat{\lambda}_j \xrightarrow{\text{a.s.}} \ell_j \left(1 + \frac{\gamma}{\ell_j - 1}\right) = (1 + \theta_j)\left(1 + \frac{\gamma}{\theta_j}\right) > 1 + \theta_j.$$

  - For a simple spike in Paul's (2007) real Gaussian model ($0 < \gamma < 1$), the sample eigenvector achieves positive alignment yet remains **strictly inconsistent** (tilted on a cone around $v_j$):

    $$\lvert \langle \hat{v}_j, v_j \rangle \rvert^2 \xrightarrow{\text{a.s.}} \frac{1 - \gamma/\theta_j^2}{1 + \gamma/\theta_j} = \frac{\theta_j^2 - \gamma}{\theta_j(\theta_j + \gamma)} < 1.$$

  Notice the bias asymptotics: at fixed $\gamma > 0$ as $\theta_j \to \infty$, the eigenvector alignment approaches $1$ and the *relative* eigenvalue bias vanishes, whereas the *absolute* eigenvalue bias $\hat{\lambda}_j - (1 + \theta_j) \to \gamma(1 + 1/\theta_j) \to \gamma$ remains nonzero; both absolute and relative bias vanish only as $\gamma \to 0$.

#### 3. Rectangular Additive Spiked SVD (Benaych-Georges & Nadakuditi 2012)

For direct low-rank matrix denoising—the exact setting of Eckart–Young—consider an $m \times n$ signal-plus-noise matrix of fixed finite rank $r$,

$$Y = X + E = \sum_{i=1}^{r} x_i u_i v_i^T + E, \qquad \frac{m}{n} \to \beta \in (0, 1],$$

with independent Gaussian noise $E_{ij} \stackrel{\text{i.i.d.}}{\sim} \mathcal{N}(0, 1/n)$ as a clean sufficient noise model (more generally, unitarily invariant or fourth-moment-controlled rectangular noise with limiting bulk $\mu_E$ supported on $[a, b]$; entry variance alone does not control the largest noise singular value). Benaych-Georges & Nadakuditi (2012, §3.1; extending their Hermitian theory, 2011, via the rectangular $D$-transform with general threshold $x_c = D_{\mu_E}(b^+)^{-1/2}$) derived the exact rectangular BBP law:

- **Critical signal singular value (Gaussian white noise):** $x_c = \beta^{1/4}$ (so $x_c^2 = \sqrt{\beta}$).
- **Subcritical ($x_i \le \beta^{1/4}$):** Empirical singular value $y_i \xrightarrow{\text{a.s.}} 1 + \sqrt{\beta}$ and both left and right alignments vanish for the ordinary SVD estimator: $\lvert \langle \hat{u}_i, u_i \rangle \rvert^2 \to 0$, $\lvert \langle \hat{v}_i, v_i \rangle \rvert^2 \to 0$.
- **Supercritical ($x_i > \beta^{1/4}$, simple/separated spikes for individual vector overlaps):** Empirical singular value inflates strictly above $x_i$,

  $$y_i \xrightarrow{\text{a.s.}} \sqrt{\frac{(x_i^2 + 1)(x_i^2 + \beta)}{x_i^2}} = \sqrt{x_i^2 + 1 + \beta + \frac{\beta}{x_i^2}} > x_i,$$

  and left and right singular vectors exhibit **asymmetric** alignment whenever $\beta < 1$:

  $$c_u^2 = \lvert \langle \hat{u}_i, u_i \rangle \rvert^2 \xrightarrow{\text{a.s.}} \frac{x_i^4 - \beta}{x_i^2(x_i^2 + \beta)}, \qquad c_v^2 = \lvert \langle \hat{v}_i, v_i \rangle \rvert^2 \xrightarrow{\text{a.s.}} \frac{x_i^4 - \beta}{x_i^2(x_i^2 + 1)}.$$

  When $m < n$ ($\beta < 1$), the shorter side ($u_i \in \mathbb{R}^m$) has strictly *higher* cosine alignment than the longer side ($v_i \in \mathbb{R}^n$), because fewer parameters are estimated per observation along the shorter dimension.

#### 4. Why BBP Overturns Eckart–Young Truncation: Optimal Shrinkage (Shabalin & Nobel 2013; Gavish & Donoho 2014, 2017)

Suppose we want to estimate the **noiseless signal** $X = \sum_{i=1}^r x_i u_i v_i^T$ from $Y = X + E$ within the class of **spectral shrinkers** $\hat{X} = \sum_i \eta(y_i) \hat{u}_i \hat{v}_i^T$ (keeping the empirical singular vectors unchanged and shrinking only the singular values) to minimize Frobenius MSE $\|\hat{X} - X\|_F^2$.

- **Eckart–Young truncation** sets $\eta_{\text{EY}}(y_i) = y_i$ for $i \le r$ and $0$ otherwise. That commits a **double error** under high-dimensional noise:
  1. $y_i$ is strictly larger than the true signal $x_i$ (singular-value inflation);
  2. Even using the true $x_i$ would overshoot, because $\hat{u}_i \hat{v}_i^T$ is rotated away from $u_i v_i^T$ with projection factor $c_u c_v < 1$.
- Projecting $x_i u_i v_i^T$ onto the empirical rank-1 basis $\hat{u}_i \hat{v}_i^T$ yields the asymptotically optimal Frobenius-norm spectral shrinker (Shabalin & Nobel, 2013; Gavish & Donoho, 2017):

  $$\eta_F^*(y) = x(y)\, c_u(x)\, c_v(x) = \frac{\sqrt{(y^2 - 1 - \beta)^2 - 4\beta}}{y} \quad \text{for } y > 1 + \sqrt{\beta}, \qquad 0 \text{ otherwise.}$$

  For a square matrix ($\beta = 1$) with known entry noise standard deviation $\sigma$ (bulk edge $2\sigma\sqrt{n}$), this simplifies to $\eta_F^*(y) = \sqrt{y^2 - 4n\sigma^2}$ for $y > 2\sigma\sqrt{n}$. Note carefully: singular-value shrinkage improves **matrix denoising loss** without changing the retained singular vectors $\hat{u}_i, \hat{v}_i$ themselves.
- Even within **hard thresholding** (keeping raw $y_i$ above a cutoff), Gavish & Donoho (2014) proved that keeping every spike above the BBP bulk edge $2\sigma\sqrt{n}$ (for $\beta = 1$, known $\sigma$) is *still* suboptimal in Frobenius MSE: weak spikes just above $2\sigma\sqrt{n}$ have such poor vector alignment that including them adds more noise than signal. The MSE-optimal hard threshold for square matrices with known $\sigma$ is $(4/\sqrt{3})\,\sigma\sqrt{n} \approx 2.309\,\sigma\sqrt{n}$ (and when $\sigma$ is unknown, Gavish & Donoho provide an explicit plug-in threshold calibrated to the median empirical singular value).

#### 5. BBP Beyond PCA: CCA, LDA, and Heteroskedastic Matrices

The BBP phenomenon strikes across the "X analysis" family, often **more severely** when sample covariance inversions are involved:

- **Spiked CCA (Bao, Hu, Pan & Zhou, 2019; Yang, 2022; Ma & Yang, 2023):** For two views of dimensions $p, q$ with $p/n \to c_1$, $q/n \to c_2$, $c_1 + c_2 < 1$, and finite-rank population squared canonical correlations $r_1 \ge \dots \ge r_k > 0$ ($r_i = \rho_i^2$), the sharp BBP phase-transition threshold is

  $$r_c = \sqrt{\frac{c_1 c_2}{(1 - c_1)(1 - c_2)}} \qquad \left(\text{so } \rho_c = \left[\frac{c_1 c_2}{(1 - c_1)(1 - c_2)}\right]^{1/4}\right).$$

  - **Subcritical ($r_i < r_c$):** Sample squared canonical correlations stick to the Wachter bulk edge $d_+ = (\sqrt{c_1(1-c_2)} + \sqrt{c_2(1-c_1)})^2$, with Tracy–Widom edge fluctuations (for Gaussian vectors in Bao et al., 2019; extended to non-Gaussian vectors under finite-moment / shared-factor assumptions and spike separation from $r_c$ in Yang, 2022, and Ma & Yang, 2023, Theorem 2.14).
  - **Supercritical ($r_i > r_c$):** Outliers detach (almost surely for Gaussian data in Bao et al., 2019; in probability in Ma & Yang's, 2023, fourth-moment shared-factor model) to the **inflated** limit

    $$\hat{\rho}_i^2 \longrightarrow \frac{\bigl(r_i(1 - c_1) + c_1\bigr)\bigl(r_i(1 - c_2) + c_2\bigr)}{r_i} > r_i,$$

    with Gaussian fluctuations under the respective moment and spike-separation conditions of Bao et al. (2019) and Yang (2022).
  - **Degeneracy regime:** In finite samples, centered CCA collapses deterministically ($\hat{\rho}_1 = 1$) as soon as $\operatorname{rank}(\tilde{X}) + \operatorname{rank}(\tilde{Y}) > n - 1$ (which becomes $p + q \ge n$ when $\tilde{X}, \tilde{Y}$ have full column rank). Asymptotically, along any interior approach to $c_1 + c_2 = 1$ with $c_1, c_2$ bounded away from $0$, *both* $d_+ \to 1$ and $r_c \to 1$.
- **High-Dimensional LDA (Bickel & Levina, 2004; Johnstone, 2008):** Because LDA inverts $S_W$, its null spectral behavior links to Jacobi/Wachter ensembles (Johnstone, 2008). In a specified two-class Gaussian model, Bickel & Levina (2004, Theorem 1) proved that the Moore–Penrose Fisher LDA rule has **worst-case** misclassification error tending to $1/2$ (no better than random guessing) as $p/n \to \infty$, whereas their diagonal ("naive Bayes") rule obeys a separate risk upper bound under additional covariance conditions.
- **Heteroskedasticity Breaks Standard BBP — Bi-Whitening and Adaptive Equalizers (Hong, Balzano & Fessler, 2018; Zhang, Cai & Wu, 2022; Landa, Zhang & Kluger, 2022; Landa & Kluger, 2025):** Standard Marchenko–Pastur and BBP theorems assume *homoskedastic* (constant-variance) noise entries. Under **heteroskedastic** noise (e.g., Poisson or negative-binomial count matrices where $\mathrm{Var}(V_{ij})$ varies with the mean):
  1. Sample-dependent noise variances shift the BBP threshold and degrade PCA subspace recovery (Hong, Balzano & Fessler, 2018);
  2. Entrywise heteroskedasticity induces uneven diagonal bias in $Y Y^T$, making standard PCA inconsistent even at high SNR (Zhang, Cai & Wu, 2022, who mitigate it via iterative diagonal imputation);
  3. High-variance rows or columns distort the noise bulk edge. Two distinct diagonal-scaling remedies address this:
     - **Bi-whitening** (Landa, Zhang & Kluger, 2022) Sinkhorn-scales an *estimated entrywise variance matrix* so row and column average noise variances equalize, then multiplies the data matrix by the square-root scaling factors—restoring a calibrated Marchenko–Pastur null edge under its model assumptions (though weak signal spikes can still fall below that edge).
     - **The Dyson equalizer** (Landa & Kluger, 2025) estimates diagonal scaling factors *adaptively from the data matrix's resolvent* rather than requiring a pre-specified entrywise variance model, stabilizing heteroskedastic noise for signal detection and recovery.

### 4.3 Implications

1. **Detection is a sharp wall, not a smooth fade.** Below the BBP threshold ($\theta_c = \sqrt{\gamma}$ for spiked PCA, $x_c = \beta^{1/4}$ for rectangular white-noise SVD, $r_c = \sqrt{\frac{c_1 c_2}{(1-c_1)(1-c_2)}}$ for spiked CCA), ordinary spectral estimators cannot separate signal from the noise bulk until SNR crosses the threshold.
2. **Scree plots systematically lie in high dimensions.** Supercritical sample eigenvalues/singular values *overestimate* true signal strength (with non-vanishing absolute bias $\gamma(1 + 1/\theta)$ in spiked PCA), and null bulk eigenvalues climb to $(1+\sqrt{\gamma})^2$ (or $d_+$ in CCA), creating false "elbows."
3. **Detection, vector estimation, and matrix denoising require different tools.** Shrinking singular values (Gavish & Donoho, 2017) optimizes Frobenius matrix recovery without improving the empirical singular vectors; improving *directions* past the BBP barrier requires extra structure such as sparsity (Johnstone & Lu, 2009), regularized covariance estimation (ridge CCA/LDA or PLS), or heteroskedastic noise stabilization (Zhang, Cai & Wu, 2022; Landa, Zhang & Kluger, 2022; Landa & Kluger, 2025).
4. **Preprocessing changes *both* Eckart–Young and BBP.** Scaling a matrix before SVD is never merely cosmetic: it simultaneously chooses the metric minimized by Eckart–Young *and* reshapes the noise-variance structure governing the spectral bulk and BBP threshold.

---

## 5. Direct Cross-Synthesis: Classical vs. High-Dimensional View

| Concept / Method | Classical / Small-Noise Baseline | High-Dimensional Noisy Regime ($p/n \to \gamma > 0$) | Practical Fix |
|---|---|---|---|
| **SVD + Eckart–Young** | Best rank-$k$ fit to $Y$; recovers $X$ in operator norm if $\lVert E \rVert_2 \to 0$ (and subspaces via Wedin, 1972). | Truncated SVD overfits noise ($y_i > x_i$, tilted $\hat{u}_i, \hat{v}_i$); ordinary SVD fails to detect spikes with $x_i \le \beta^{1/4}$. | Optimal spectral shrinkage $\eta_F^*(y)$ for denoising (Gavish & Donoho, 2017); hard threshold above BBP edge. |
| **PCA** | Fixed $p$, $n \to \infty$: sample covariance $S$ and separated eigenspaces consistent (Anderson, 1963). | Threshold $\theta_c = \sqrt{\gamma}$; inflated $\hat{\lambda}_i$; inconsistent $\hat{v}_i$ ($\lvert \langle \hat{v}_i, v_i \rangle \rvert^2 < 1$). | Sparse PCA (Johnstone & Lu, 2009), eigenvalue shrinkage, or heteroskedastic/noise-whitened PCA. |
| **CCA** | Affine-invariant recovery of canonical correlations and variates ($p, q$ fixed, $n \to \infty$). | Wachter edge $d_+$; threshold $r_c = \sqrt{\frac{c_1 c_2}{(1-c_1)(1-c_2)}}$; collapses once $\mathrm{rank}(\tilde{X}) + \mathrm{rank}(\tilde{Y}) > n - 1$. | Regularized/ridge CCA, sparse CCA, or switch to PLS (avoids $S_{XX}^{-1}, S_{YY}^{-1}$). |
| **LDA** | Optimal linear Bayes classifier under shared Gaussian covariance ($p$ fixed, $n \to \infty$). | $S_W^{-1}$ unstable as $p \to n - G$; Moore–Penrose Fisher LDA has worst-case error $\to 1/2$ as $p/n \to \infty$ (Bickel & Levina, 2004). | Regularized LDA, shrinkage covariance, or diagonal LDA under suitable covariance conditions. |
| **CA / Count Tables** | $\chi^2$-metric GSVD of $P - ab^T$ equals CCA of centered category indicator contrasts. | Rare rows/columns inflate $D_a^{-1/2}, D_b^{-1/2}$; count heteroskedasticity distorts bulk edge. | Variance-stabilizing scalings, Poisson bi-whitening (Landa et al., 2022), or Dyson equalization (Landa & Kluger, 2025). |

> **Touchpoint to Generalized DualSimplex (project context):** In this manuscript's notation (`README.md`; verified in `artifact/20261130_figure2_math_check.md`, lines 183–204, against `GeneralDualSimplex` **0.44.0**, commit `18a2f2151b6d3601e033c3d10f96765259b34394`), generalized DualSimplex rescales a non-negative matrix $V$ to feasible positive marginals $(\mathbf{a}, \mathbf{b})$ of equal total mass via $\widetilde{V} = D_r V D_c$, forms $Z = D_a^{-1/2} \widetilde{V} D_b^{-1/2}$, and takes its SVD $Z = S^T \Sigma R$ (defining GSVD coordinates $\Phi = S_{1..k,\ast} D_a^{-1/2}$ and $\Psi = R_{1..k,\ast} D_b^{-1/2}$). Viewed through the four-layer lens above:
>
> - Algebraically, this is **Layer 1 & 3 (metric-weighted GSVD)**—with Expression marginals giving the uncentered CA matrix (reducing to classical CA upon subtracting the leading rank-1 unit component $\sqrt{\mathbf{a}}\sqrt{\mathbf{b}}^T$; Greenacre, 2017).
> - In the noiseless rank-$k$ model, **Layer 2 (Eckart–Young)** recovers the exact $k$-dimensional **spectral subspaces** (while recovering the simplex vertices or non-negative factors requires additional geometric identifiability conditions).
> - Under noisy count data, **Layer 4 (BBP & heteroskedasticity)** explains why the marginal choice matters: in the manuscript's Figure 1 controlled simulations across mean–variance perturbation models (`artifact/20261202_introduction_literature.md`, lines 217, 230–232), uniform Sinkhorn scaling redistributes variation toward low-expression features and recovery varies across perturbation models; conversely, for Poisson counts—under the feasibility and positive leading-singular-pair conditions checked in `artifact/20261130_figure2_math_check.md`—choosing marginals matched to Landa's bi-whitening yields $Z = Q / \sigma_1(Q)$ proportional to Landa's noise-equalized matrix before SVD (Landa, Zhang & Kluger, 2022).

---

## 6. Curated Reference List (Companion to `.bib` File)

All 66 works below (65 numbered entries, with Hotelling 1933 Parts 1–2 split into two BibTeX records for clean DOI resolution) are included in `artifact/20261204_svd_eckart_young_bbp_multivariate_analysis.bib` with Zotero tags (`keywords`) and structured notes (`annote`).

### Start Here: 6 Essential Papers to Read First

1. **Stewart (1993)** — *On the early history of the singular value decomposition*. *SIAM Review*, 35(4), 551–566. DOI: `10.1137/1035134` — Crisp narrative of how SVD and low-rank approximation grew from Beltrami, Jordan, Schmidt, and Eckart–Young.
2. **Eckart & Young (1936)** — *The approximation of one matrix by another of lower rank*. *Psychometrika*, 1(3), 211–218. DOI: `10.1007/BF02288367` — Short, readable original paper establishing finite-matrix Frobenius-norm optimality of truncated SVD.
3. **Holmes (2008)** — *Multivariate data analysis: the French way*. *IMS Collections*, 2, 219–233. DOI: `10.1214/193940307000000455` — Accessible modern introduction to Escoufier's duality diagram unifying PCA, CA, and discriminant analysis as weighted GSVD.
4. **Baik, Ben Arous & Péché (2005)** — *Phase transition of the largest eigenvalue for nonnull complex sample covariance matrices*. *The Annals of Probability*, 33(5), 1643–1697. DOI: `10.1214/009117905000000233` — The origin of the BBP phase transition.
5. **Benaych-Georges & Nadakuditi (2012)** — *The singular values and vectors of low rank perturbations of large rectangular random matrices*. *Journal of Multivariate Analysis*, 111, 120–135. DOI: `10.1016/j.jmva.2012.04.019` — Exact rectangular SVD version of BBP (both singular values and left/right singular-vector alignments).
6. **Gavish & Donoho (2017)** — *Optimal shrinkage of singular values*. *IEEE Transactions on Information Theory*, 63(4), 2137–2152. DOI: `10.1109/TIT.2017.2653801` — Shows directly why BBP makes Eckart–Young truncation suboptimal under noise and derives the exact optimal spectral shrinkers.

---

### Theme A: SVD, GSVD, and Perturbation Foundations (`tag: svd-gsvd`)

1. **Beltrami (1873)** — *Sulle funzioni bilineari*. *Giornale di Matematiche*, 11, 98–106. (First independent derivation of the SVD for real square nonsingular matrices with distinct singular values.)
2. **Jordan (1874)** — *Mémoire sur les formes bilinéaires*. *Journal de Mathématiques Pures et Appliquées*, Sér. 2, 19, 35–54. (Independent discovery of the SVD via maximization of bilinear forms.)
3. **Stewart (1993)** — *On the early history of the singular value decomposition*. *SIAM Review*, 35(4), 551–566. DOI: `10.1137/1035134`.
4. **Golub & Kahan (1965)** — *Calculating the singular values and pseudo-inverse of a matrix*. *Journal of the Society for Industrial and Applied Mathematics, Series B: Numerical Analysis*, 2(2), 205–224. DOI: `10.1137/0702016`.
5. **Golub & Reinsch (1970)** — *Singular value decomposition and least squares solutions*. *Numerische Mathematik*, 14(5), 403–420. DOI: `10.1007/BF02163027`.
6. **Golub & Van Loan (2013)** — *Matrix Computations* (4th ed.). Johns Hopkins University Press. DOI: `10.1137/1.9781421407944`.
7. **Van Loan (1976)** — *Generalizing the singular value decomposition*. *SIAM Journal on Numerical Analysis*, 13(1), 76–83. DOI: `10.1137/0713009`. (Quotient GSVD of a matrix pair $(A, B)$.)
8. **Paige & Saunders (1981)** — *Towards a generalized singular value decomposition*. *SIAM Journal on Numerical Analysis*, 18(3), 398–405. DOI: `10.1137/0718026`. (Rank-deficiency-safe quotient GSVD.)
9. **Abdi (2007)** — *Singular value decomposition (SVD) and generalized singular value decomposition (GSVD)*. In N. J. Salkind (Ed.), *Encyclopedia of Measurement and Statistics*, pp. 907–912. SAGE. (Concise exposition of metric-weighted GSVD.)

### Theme B: Eckart–Young–Mirsky Theorem & Deterministic Approximation (`tag: eckart-young`)

1. **Schmidt (1907)** — *Zur Theorie der linearen und nichtlinearen Integralgleichungen. I. Teil*. *Mathematische Annalen*, 63, 433–476. DOI: `10.1007/BF01449770`. (Infinite-dimensional $L^2$ precursor.)
2. **Eckart & Young (1936)** — *The approximation of one matrix by another of lower rank*. *Psychometrika*, 1(3), 211–218. DOI: `10.1007/BF02288367`.
3. **Mirsky (1960)** — *Symmetric gauge functions and unitarily invariant norms*. *The Quarterly Journal of Mathematics*, 11(1), 50–59. DOI: `10.1093/qmath/11.1.50`. (Generalization to every unitarily invariant norm.)
4. **Gabriel (1971)** — *The biplot graphic display of matrices with application to principal component analysis*. *Biometrika*, 58(3), 453–467. DOI: `10.1093/biomet/58.3.453`. (Geometric rank-2 visualization of SVD/Eckart–Young.)
5. **Wedin (1972)** — *Perturbation bounds in connection with singular value decomposition*. *BIT Numerical Mathematics*, 12(1), 99–111. DOI: `10.1007/BF01932678`. (Deterministic $\sin\Theta$ singular-subspace perturbation bound.)

### Theme C: Classical "X Analysis" & Unifying Frameworks (`tag: x-analysis`)

1. **Pearson (1901)** — *On lines and planes of closest fit to systems of points in space*. *Philosophical Magazine*, Ser. 6, 2(11), 559–572. DOI: `10.1080/14786440109462720`. (Geometric PCA.)
2. **Hotelling (1933)** — *Analysis of a complex of statistical variables into principal components*. *Journal of Educational Psychology*, 24(6), 417–441 & 24(7), 498–520. DOIs: `10.1037/h0071325`, `10.1037/h0070888`. (Statistical maximum-variance PCA.)
3. **Anderson (1963)** — *Asymptotic theory for principal component analysis*. *The Annals of Mathematical Statistics*, 34(1), 122–148. DOI: `10.1214/aoms/1177704248`. (Classical fixed-$p$, $n \to \infty$ covariance/eigenspace asymptotics—the baseline overturned by BBP.)
4. **Tipping & Bishop (1999)** — *Probabilistic principal component analysis*. *Journal of the Royal Statistical Society: Series B*, 61(3), 611–622. DOI: `10.1111/1467-9868.00196`. (Isotropic-noise Factor Analysis recovers PCA subspace.)
5. **Jolliffe (2002)** — *Principal Component Analysis* (2nd ed.). Springer. DOI: `10.1007/b98835`.
6. **Hotelling (1936)** — *Relations between two sets of variates*. *Biometrika*, 28(3–4), 321–377. DOI: `10.1093/biomet/28.3-4.321`. (Canonical Correlation Analysis.)
7. **Fisher (1936)** — *The use of multiple measurements in taxonomic problems*. *Annals of Eugenics*, 7(2), 179–188. DOI: `10.1111/j.1469-1809.1936.tb02137.x`. (Two-class LDA.)
8. **Bartlett (1938)** — *Further aspects of the theory of multiple regression*. *Mathematical Proceedings of the Cambridge Philosophical Society*, 34(1), 33–40. DOI: `10.1017/S0305004100019897`. (Early link between discriminant analysis and canonical correlations.)
9. **Rao (1948)** — *The utilization of multiple measurements in problems of biological classification*. *Journal of the Royal Statistical Society: Series B*, 10(2), 159–193. DOI: `10.1111/j.2517-6161.1948.tb00008.x`. (Multi-class canonical variates / LDA.)
10. **Hastie, Tibshirani & Buja (1994)** — *Flexible discriminant analysis by optimal scoring*. *Journal of the American Statistical Association*, 89(428), 1255–1270. DOI: `10.1080/01621459.1994.10476866`. (Clean modern formulation of LDA $\equiv$ optimal scoring / CCA on class indicators.)
11. **Hirschfeld (1935)** — *A connection between correlation and contingency*. *Mathematical Proceedings of the Cambridge Philosophical Society*, 31(4), 520–524. DOI: `10.1017/S0305004100013517`. (Algebraic origin of Correspondence Analysis as canonical correlation on contingency tables.)
12. **Benzécri (1973)** — *L'Analyse des Données, Tome 2: L'Analyse des Correspondances*. Dunod, Paris. (Geometric $\chi^2$ foundation of CA.)
13. **Greenacre (1984)** — *Theory and Applications of Correspondence Analysis*. Academic Press. (Rigorous GSVD development of CA.)
14. **Greenacre (2017)** — *Correspondence Analysis in Practice* (3rd ed.). Chapman & Hall/CRC. DOI: `10.1201/9781315369983`.
15. **Rao (1964)** — *The use and interpretation of principal component analysis in applied research*. *Sankhyā: Series A*, 26(4), 329–358. (Introduces PCA with instrumental variables = RDA.)
16. **van den Wollenberg (1977)** — *Redundancy analysis: an alternative for canonical correlation analysis*. *Psychometrika*, 42(2), 207–219. DOI: `10.1007/BF02294050`.
17. **Wold (1966)** — *Estimation of principal components and related models by iterative least squares*. In P. R. Krishnaiah (Ed.), *Multivariate Analysis*, pp. 391–420. Academic Press. (NIPALS / PLS origin.)
18. **Wold (1975)** — *Soft modelling by latent variables: the non-linear iterative partial least squares (NIPALS) approach*. In J. Gani (Ed.), *Perspectives in Probability and Statistics*, pp. 117–142. Academic Press.
19. **Wold (1985)** — *Partial least squares*. In S. Kotz & N. L. Johnson (Eds.), *Encyclopedia of Statistical Sciences*, Vol. 6, pp. 581–591. Wiley.
20. **Wegelin (2000)** — *A survey of partial least squares (PLS) methods, with emphasis on the two-block case*. Technical Report No. 371, Dept. of Statistics, University of Washington. URL: `https://stat.uw.edu/research/tech-reports/survey-partial-least-squares-pls-methods-emphasis-two-block-case`. (Clarifies PLS-SVD vs. NIPALS PLS.)
21. **Barker & Rayens (2003)** — *Partial least squares for discrimination*. *Journal of Chemometrics*, 17(3), 166–173. DOI: `10.1002/cem.785`. (Connects PLS-DA to LDA when $p > n$.)
22. **Rosipal & Krämer (2006)** — *Overview and recent advances in partial least squares*. In *LNCS* 3940, pp. 34–51. Springer. DOI: `10.1007/11752790_2`.
23. **Torgerson (1952)** — *Multidimensional scaling: I. Theory and method*. *Psychometrika*, 17(4), 401–419. DOI: `10.1007/BF02288916`.
24. **Gower (1966)** — *Some distance properties of latent root and vector methods used in multivariate analysis*. *Biometrika*, 53(3–4), 325–338. DOI: `10.1093/biomet/53.3-4.325`. (Distance–PCA duality / PCoA.)
25. **Spearman (1904)** — *“General intelligence,” objectively determined and measured*. *The American Journal of Psychology*, 15(2), 201–293. DOI: `10.2307/1412107`. (Origin of Factor Analysis.)
26. **Anderson & Rubin (1956)** — *Statistical inference in factor analysis*. In *Proc. Third Berkeley Symposium on Mathematical Statistics and Probability*, Vol. 5, pp. 111–150. Univ. of California Press.
27. **Lawley & Maxwell (1971)** — *Factor Analysis as a Statistical Method* (2nd ed.). Butterworths, London.
28. **Escoufier (1987)** — *The duality diagram: a means for better practical applications*. In P. Legendre & L. Legendre (Eds.), *Developments in Numerical Ecology*, pp. 139–156. Springer. DOI: `10.1007/978-3-642-70880-0_3`.
29. **De Bie, Cristianini & Rosipal (2005)** — *Eigenproblems in pattern recognition*. In *Handbook of Geometric Computing*, pp. 129–167. Springer. DOI: `10.1007/3-540-28247-5_5`. (Unifies PCA, CCA, PLS, and FDA/LDA as generalized eigenproblems.)
30. **Holmes (2008)** — *Multivariate data analysis: the French way*. *IMS Collections*, 2, 219–233. DOI: `10.1214/193940307000000455`.

### Theme D: BBP Phase Transition, Spiked Models, Denoising, & Heteroskedasticity (`tag: bbp-rmt`)

1. **Marchenko & Pastur (1967)** — *Distribution of eigenvalues for some sets of random matrices*. *Mathematics of the USSR-Sbornik*, 1(4), 457–483. DOI: `10.1070/SM1967v001n04ABEH001994`.
2. **Wachter (1980)** — *The limiting empirical measure of multiple discriminant ratios*. *The Annals of Statistics*, 8(5), 937–957. DOI: `10.1214/aos/1176345134`. (Null bulk for CCA and MANOVA/LDA.)
3. **Johnstone (2001)** — *On the distribution of the largest eigenvalue in principal components analysis*. *The Annals of Statistics*, 29(2), 295–327. DOI: `10.1214/aos/1009210544`. (Spiked covariance model & Tracy–Widom null limit.)
4. **Bickel & Levina (2004)** — *Some theory for Fisher's linear discriminant function, 'naive Bayes', and some alternatives when there are many more variables than observations*. *Bernoulli*, 10(6), 989–1010. DOI: `10.3150/bj/1106314847`. (Worst-case failure of Moore–Penrose Fisher LDA as $p/n \to \infty$.)
5. **Baik, Ben Arous & Péché (2005)** — *Phase transition of the largest eigenvalue for nonnull complex sample covariance matrices*. *The Annals of Probability*, 33(5), 1643–1697. DOI: `10.1214/009117905000000233`. (Foundational BBP phase transition.)
6. **Baik & Silverstein (2006)** — *Eigenvalues of large sample covariance matrices of spiked population models*. *Journal of Multivariate Analysis*, 97(6), 1382–1408. DOI: `10.1016/j.jmva.2005.08.003`. (Almost-sure BBP limits for general real/complex distributions.)
7. **Paul (2007)** — *Asymptotics of sample eigenstructure for a large dimensional spiked covariance model*. *Statistica Sinica*, 17(4), 1617–1642. (Exact eigenvector inconsistency & asymptotic cosine angle for real Gaussian spiked PCA, $0 < \gamma < 1$.)
8. **Johnstone (2008)** — *Multivariate analysis and Jacobi ensembles: largest eigenvalue, Tracy–Widom limits and rates of convergence*. *The Annals of Statistics*, 36(6), 2638–2716. DOI: `10.1214/08-AOS605`. (Null high-dimensional edge theory for CCA, LDA/MANOVA.)
9. **Johnstone & Lu (2009)** — *On consistency and sparsity for principal components analysis in high dimensions*. *Journal of the American Statistical Association*, 104(486), 682–693. DOI: `10.1198/jasa.2009.0121`. (Proves inconsistency of ordinary PCA unless $p/n \to 0$ and motivates sparse PCA.)
10. **Benaych-Georges & Nadakuditi (2011)** — *The eigenvalues and eigenvectors of finite, low rank perturbations of large random matrices*. *Advances in Mathematics*, 227(1), 494–521. DOI: `10.1016/j.aim.2011.02.007`. (General Hermitian additive/multiplicative BBP via free probability.)
11. **Benaych-Georges & Nadakuditi (2012)** — *The singular values and vectors of low rank perturbations of large rectangular random matrices*. *Journal of Multivariate Analysis*, 111, 120–135. DOI: `10.1016/j.jmva.2012.04.019`. (Rectangular SVD BBP phase transition & singular-vector cosines.)
12. **Shabalin & Nobel (2013)** — *Reconstruction of a low-rank matrix in the presence of Gaussian noise*. *Journal of Multivariate Analysis*, 118, 67–76. DOI: `10.1016/j.jmva.2013.03.005`. (Optimal singular-value shrinkage for noisy low-rank matrix recovery.)
13. **Gavish & Donoho (2014)** — *The optimal hard threshold for singular values is $4/\sqrt{3}$*. *IEEE Transactions on Information Theory*, 60(8), 5040–5053. DOI: `10.1109/TIT.2014.2323359`.
14. **Gavish & Donoho (2017)** — *Optimal shrinkage of singular values*. *IEEE Transactions on Information Theory*, 63(4), 2137–2152. DOI: `10.1109/TIT.2017.2653801`.
15. **Hong, Balzano & Fessler (2018)** — *Asymptotic performance of PCA for high-dimensional heteroscedastic data*. *Journal of Multivariate Analysis*, 167, 435–452. DOI: `10.1016/j.jmva.2018.06.002`.
16. **Bao, Hu, Pan & Zhou (2019)** — *Canonical correlation coefficients of high-dimensional Gaussian vectors: finite rank case*. *The Annals of Statistics*, 47(1), 612–640. DOI: `10.1214/18-AOS1704`. (BBP phase transition for high-dimensional Gaussian CCA.)
17. **Yang (2022)** — *Limiting distribution of the sample canonical correlation coefficients of high-dimensional random vectors*. *Electronic Journal of Probability*, 27(86), 1–71. DOI: `10.1214/22-EJP814`.
18. **Zhang, Cai & Wu (2022)** — *Heteroskedastic PCA: algorithm, optimality, and applications*. *The Annals of Statistics*, 50(1), 53–80. DOI: `10.1214/21-AOS2074`.
19. **Ma & Yang (2023)** — *Sample canonical correlation coefficients of high-dimensional random vectors with finite rank correlations*. *Bernoulli*, 29(3), 1905–1932. DOI: `10.3150/22-BEJ1525`. (Non-Gaussian fourth-moment universality for finite-rank spiked CCA coefficients.)
20. **Landa, Zhang & Kluger (2022)** — *Biwhitening reveals the rank of a count matrix*. *SIAM Journal on Mathematics of Data Science*, 4(4), 1420–1446. DOI: `10.1137/21M1456807`. (Restoring a calibrated Marchenko–Pastur bulk edge under heteroskedastic count noise.)
21. **Landa & Kluger (2025)** — *The Dyson equalizer: adaptive noise stabilization for low-rank signal detection and recovery*. *Information and Inference: A Journal of the IMA*, 14(1), iaae036. DOI: `10.1093/imaiai/iaae036`.
