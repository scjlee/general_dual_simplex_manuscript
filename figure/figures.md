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
(A) Schematics of different marginal choices.
(B) Core mathematical engines of proposed method. $D_x$ is the diagonal matrix of $\mathbf x$. Superscript (1) marks the cumulative multipliers after round 1 of Sinkhorn-Knopp iteration. 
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

**Figure 4. GDS recapitulates classical correspondence analysis (CA) under Expression marginals**
(A) Textbook house task data of correspondence analysis (CA).
(B) CA analyze standardized Pearson residual.
(C) Marginal-weighted matrix Z from GDS contains both expectation and association terms in CA.
(D) GDS finds hidden components in the CA principle coordinates.


\newpage

![](figure/fig5/figure5.png)

**Figure 5. GDS resolves stromal, immune and malignant programs in head and neck cancer data (bulk TCGA-HNSC).**
(A) UMAPs of 13,702 genes (left) and 546 samples (right; 502 tumors and 44 normal tissues) from GDS coordinates 2–12 (Expression marginals). Diamonds indicated GDS solution projected on to the UMAPs. Colored marker genes are selected by log-fold change similar to Kleverov 2026 (Method). Samples are colored by TCGA meta data.
(B) Characteristics of GDS solutions.
(C) Mean marker score of corner markers in single cells of head and neck cancer single-cell data (GSE181919). Marker score is calculated as in Seurat's `AddModuleScore`. Cell type annotations are from the original publication.
(D) Tumor related marker score in subcluster of malignant cells. We use the same UMAP coordinate from Kleverov 2026.
(E) Correlation between predicted HPV-associated cell proportion and clinical annotation.
(F) Biological validation on independent cohort (CPTAC-HNSCC, 109 tumors). We estimate cell type proportions in CPTAC through NNLS using signatures obtained from deconvolution of TCGA-HNSC. Spearman correlation between estimated proportion clinical features (left) or matched protein abundance (right).fs


\newpage

![](figure/fig2S/figure2S.png)

**Supplementary Figure 1. Homoscedastic and QVF scalings.**

\newpage

