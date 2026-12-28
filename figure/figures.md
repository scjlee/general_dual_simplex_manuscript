\newpage

# Figures

![](figure/fig1/figure1.png)

**Figure 1. Noise-dependent variance share redistribution by Sinkhorn scaling impairs subspace estimation and simplex retrieval.**
(A) Noise perturbation experiments.
(B) Deconvolution errors.
(C) Subspace projection errors.
(D) Sinkhorn scaling impairs spectral separation of perturbed data, except under multiplicative noise.
(E) Sinkhorn scaling increases the variance share of low-expression features.
(F) Variance redistribution increases the noise share of total observed variance, except under multiplicative noise.

\newpage

![](figure/fig2/figure2.png)

**Figure 2. Positive diagonal scaling preserves the link between feature and sample simplices.**
(A) Schematics of different marginal choices. Uniform marginals reproduce uniform scaling used in original DualSimplex pipeline tested in figure 1. Expression marginals keep relative row and column sums of the observed data. Beyond Uniform and Expression marginals, user can choose any feasible marginals with desired properties, for example, bi-wightening of Poisson noise.
(B) Core mathematical engines of proposed method. Prescribed marginal Sinkhorn-Knopp algorithm iteratively scales input matrix to have row sums $\mathbf r$ and column sums $\mathbf c$ until convergence. At convergence, scaled matrix $\widetilde V$ will simultaneously has row sums $\mathbf r$ and column sums $\mathbf c$. Projection basis $\Phi$  and $\Psi$ can be further constructed from a SVD on marginal-weighed matrix ($Z = D_r^{-\frac 1 2} \widetilde V D_c^{-\frac 1 2}$). $D_x$ is the diagonal matrix of $\mathbf x$. Superscript (1) marks the cumulative multipliers after round 1 of Sinkhorn-Knopp iteration. 
(C) Geometry of generalized DualSimplex form.
(D) Feature and sample simplices survive after feasible marginal scalings.
(E) Generalized DualSimplex workflow.

\newpage

![](figure/fig3/figure3.png)

**Figure 3. Expression-marginal and Landa-marginal scalings improve deconvolution accuracy under normal and count noise models.**
(A) Variance shares in scaled ($\widetilde V$) and standardized (Z) data.
(B) Variance shares in signal and noise compartments.
(C) Spectral analysis of Z.
(D) Projection errors.
(E) Deconvolution errors.


\newpage

![](figure/fig4/figure4.png)

**Figure 4. **
(A) Variance shares in scaled ($\widetilde V$) and standardized (Z) data.
(B) 


\newpage

![](figure/fig5/figure5.png)

**Figure 5. **
(A) Variance shares in scaled ($\widetilde V$) and standardized (Z) data.
(B) 


\newpage

![](figure/fig2S/figure2S.png)

**Supplementary Figure 1. Homoscedastic and QVF scalings.**

\newpage

