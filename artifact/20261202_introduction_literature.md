# Literature collection for the manuscript introduction

Curated bibliography for drafting the Introduction of the generalized DualSimplex manuscript, focused on **fully unsupervised, reference-free (complete) deconvolution** and its mathematical, spectral, and noise-modeling foundations. Physical mixture provenance, marker-guided/single-cell-assisted complete methods, reference-based methods, and reference-based benchmarks are placed in the Appendix.

Project context references `../general_dual_simplex/.ai/20261103_figure1-narrative-discussion-summary.md` and `../general_dual_simplex/.ai/20261102_scaling-discussion-summary.md` (package commit `cff5b6d1effa5ac599df4807446446acbfd82474`), plus `artifact/20261130_figure2_math_check.md`. Revised after independent review by Astra (`codex/gpt-6.2-astra`, high; recorded in `artifact/handoff/20261202-1452_codex_intro_literature_review_response.md`).

---

## Start here: minimal reading list (6 core papers)

Read these six papers first before drafting the Introduction. They cover the biological lineage, simplex comparator, scaling feasibility, Correspondence Analysis identity, and variance-balancing bridge directly used in the manuscript.

1. **Kleverov et al. (2026)** — *Non-negative matrix factorization and deconvolution as a dual simplex problem* (DualSimplex). *Genome Biology*, DOI: `10.1186/s13059-025-03910-1`.
   - **Read for:** The exact baseline formulation (uniform Sinkhorn row/column-sum equalization, SVD projection, and linked feature/sample simplices) that this manuscript analyzes and generalizes.

2. **Zaitsev et al. (2019)** — *Complete deconvolution of cellular mixtures based on linearity of transcriptional signatures* (LinSeed). *Nature Communications*, DOI: `10.1038/s41467-019-09990-5`.
   - **Read for:** The direct biological lineage establishing mutual linearity of cell-type markers and simplex geometry for unsupervised transcriptomic deconvolution.

3. **Wang et al. (2016)** — *Mathematical modelling of transcriptional heterogeneity identifies novel markers and subpopulations in complex tissues* (CAM). *Scientific Reports*, DOI: `10.1038/srep18909`.
   - **Read for:** The primary single-simplex geometric comparator in biology (identifying pure-marker vertices in sample space), clarifying how linked dual-simplex factorization differs.

4. **Rothblum & Schneider (1989)** — *Scalings of matrices which have prespecified row sums and column sums via optimization*. *Linear Algebra and its Applications*, 114–115, 737–764, DOI: `10.1016/0024-3795(89)90491-6`.
   - **Read for:** Necessary and sufficient support conditions for feasible positive prescribed row and column marginals of equal total mass—especially relevant for sparse non-negative matrices.

5. **Greenacre (2017)** — *Correspondence Analysis in Practice* (3rd ed.). Chapman & Hall / CRC Press, DOI: `10.1201/9781315369983`.
   - **Read for:** Selected introductory/theory chapters on the standardized correspondence matrix and generalized SVD; removing the leading trivial unit singular component from our Expression-marginal matrix yields the classical CA standardized residual matrix.

6. **Landa, Zhang & Kluger (2022)** — *Biwhitening reveals the rank of a count matrix*. *SIAM Journal on Mathematics of Data Science*, 4(4), 1420–1446, DOI: `10.1137/21M1456807`.
   - **Read for:** Sections 1–3 on Poisson bi-whitening via Sinkhorn scaling of entrywise variance estimates, and Section 5.1 on quadratic variance functions. For Poisson counts, one marginal choice in generalized DualSimplex gives a matrix $Z = Q / \sigma_1(Q)$ proportional to Landa's bi-whitened matrix $Q$ before SVD.

---

## Topic 1: Fully unsupervised, reference-free biological deconvolution and the DualSimplex lineage

Classified strictly by **inputs required**: every method here estimates both expression profiles and mixture proportions (*complete* deconvolution) without supplied signature matrices, marker lists, or single-cell reference data. (Marker-guided and single-cell-assisted complete methods are separated into Appendix A.2.)

1. **Venet et al. (2001)** — *Separation of samples into their constituents using gene expression data*. *Bioinformatics*, DOI: `10.1093/bioinformatics/17.suppl_1.s279`.
   - **Why include:** An early formulation of complete gene expression deconvolution as a constrained matrix factorization problem without reference profiles.

2. **Repsilber et al. (2010)** — *Biomarker discovery in heterogeneous tissue samples - taking the in-silico deconfounding approach* (deconf). *BMC Bioinformatics*, DOI: `10.1186/1471-2105-11-27`.
   - **Why include:** Early alternating least-squares NMF approach to unsupervised tissue deconvolution; illustrates the non-uniqueness and initialization sensitivity of unconstrained NMF in biology.

3. **Schwartz & Shackney (2010)** — *Applying unmixing to gene expression data for tumor phylogeny inference*. *BMC Bioinformatics*, DOI: `10.1186/1471-2105-11-42`.
   - **Why include:** Early biological application of geometric simplex unmixing to bulk tumor gene expression, predating CAM and showing the direct transfer of convex geometry to transcriptomics.

4. **Wang et al. (2016)** — *Mathematical modelling of transcriptional heterogeneity identifies novel markers and subpopulations in complex tissues* (CAM). *Scientific Reports*, DOI: `10.1038/srep18909`.
   - **Why include:** Introduces Convex Analysis of Mixtures (CAM) to transcriptomics, identifying cell-type-specific marker genes as vertices of a simplex in sample space without prior signatures.

5. **Chen et al. (2020)** — *debCAM: a bioconductor R package for fully unsupervised deconvolution of complex tissues*. *Bioinformatics*, DOI: `10.1093/bioinformatics/btaa205`.
   - **Why include:** Practical Bioconductor implementation of CAM-based fully unsupervised convex-geometry deconvolution; a direct reference-free competitor in the R ecosystem.

6. **Kang et al. (2019)** — *CDSeq: A novel complete deconvolution method for dissecting heterogeneous samples using gene expression data*. *PLOS Computational Biology*, DOI: `10.1371/journal.pcbi.1007510`.
   - **Why include:** Representative probabilistic (Latent Dirichlet Allocation–based) fully unsupervised deconvolution method operating on bulk RNA-seq counts; contrasts generative count modeling with geometric SVD/simplex approaches.

7. **Peng et al. (2019)** — *De novo compartment deconvolution and weight estimation of tumor samples using DECODER*. *Nature Communications*, DOI: `10.1038/s41467-019-12517-7`.
   - **Why include:** Widely cited NMF-based reference-free tumor compartment deconvolution method showing practical utility of unsupervised factorization in oncology.

8. **Li & Wu (2019)** — *TOAST: improving reference-free cell composition estimation by cross-cell type differential analysis*. *Genome Biology*, DOI: `10.1186/s13059-019-1778-0`.
   - **Why include:** Shows that iterative feature selection substantially improves reference-free deconvolution, underscoring how feature weighting and selection affect unsupervised recovery.

9. **Zaitsev et al. (2019)** — *Complete deconvolution of cellular mixtures based on linearity of transcriptional signatures* (LinSeed). *Nature Communications*, DOI: `10.1038/s41467-019-09990-5`.
   - **Why include:** Direct precursor to DualSimplex. Exploits mutual linearity of marker genes and simplex geometry in gene/sample space, laying the conceptual foundation for dual-space deconvolution.

10. **Kleverov et al. (2026)** — *Non-negative matrix factorization and deconvolution as a dual simplex problem* (DualSimplex). *Genome Biology*, DOI: `10.1186/s13059-025-03910-1` (preprint 2024).
    - **Why include:** The direct foundation that this manuscript analyzes and generalizes. Formulates deconvolution in two linked simplices via uniform Sinkhorn row/column-sum scaling and SVD. Our manuscript examines how uniform Sinkhorn scaling redistributes variation across expression levels and how recovery under uniform scaling varies across perturbation models (Figure 1), then generalizes the dual-simplex construction to feasible positive prescribed marginals of equal total mass (Figure 2).

11. **Jin & Liu (2021)** — *A benchmark for RNA-seq deconvolution analysis under dynamic testing environments*. *Genome Biology*, DOI: `10.1186/s13059-021-02290-6` *(cross-listed with Appendix A.5)*.
    - **Why include:** Explicitly benchmarks fully unsupervised methods (**LinSeed** and **CAMfree**) alongside marker-guided and reference-based methods across varying noise and testing environments—directly relevant to evaluating reference-free recovery under perturbation.

*Note on physical mixture benchmark datasets:* Provenance for wet-lab mixture datasets used to test reference-free methods—GSE11058 (Abbas et al. 2009) and GSE19830 (Shen-Orr et al. 2010)—is listed in Appendix A.1.

---

## Topic 2: Mathematical foundations — NMF, identifiability, and simplex-structured factorization

Grounds the manuscript in applied mathematics and signal processing: why estimating two unknown non-negative factors requires geometric structure, what assumptions yield uniqueness, and how single-simplex formulations relate to dual-simplex linkage.

1. **Paatero & Tapper (1994)** — *Positive matrix factorization: A non-negative factor model with optimal utilization of error estimates of data values*. *Environmetrics*, DOI: `10.1002/env.3170050203`.
   - **Why include:** Early introduction of Positive Matrix Factorization in chemometrics and environmental source apportionment; notably weighted entries by measurement uncertainty—a theme our generalized scaling revisits in a spectral dual-simplex setting.

2. **Lee & Seung (1999)** — *Learning the parts of objects by non-negative matrix factorization*. *Nature*, DOI: `10.1038/44565`.
   - **Why include:** Foundational paper popularizing NMF as a parts-based representation across machine learning and biology.

3. **Donoho & Stodden (2003)** — *When does non-negative matrix factorization give a correct decomposition into parts?* *Advances in Neural Information Processing Systems 16 (NIPS 2003)*, [NeurIPS publication record](https://papers.neurips.cc/paper_files/paper/2003/hash/1843e35d41ccf6e63273495ba42df3c1-Abstract.html).
   - **Why include:** Seminal geometric analysis of NMF identifiability: under full-rank and separability (anchor-feature) assumptions, the decomposition is unique up to permutation and positive diagonal scaling.

4. **Craig (1994)** — *Minimum-volume transforms for remotely sensed data*. *IEEE Transactions on Geoscience and Remote Sensing*, DOI: `10.1109/36.297973`.
   - **Why include:** Origin of Craig's minimum-volume simplex criterion in hyperspectral unmixing—the geometric principle for recovering endmembers without pure samples.

5. **Nascimento & Bioucas-Dias (2005)** — *Vertex component analysis: A fast algorithm to unmix hyperspectral data* (VCA). *IEEE Transactions on Geoscience and Remote Sensing*, DOI: `10.1109/TGRS.2005.844293`.
   - **Why include:** Canonical pure-pixel simplex algorithm in remote sensing, illustrating the parallel between hyperspectral unmixing and biological deconvolution.

6. **Bioucas-Dias et al. (2012)** — *Hyperspectral unmixing overview: Geometrical, statistical, and sparse regression-based approaches*. *IEEE Journal of Selected Topics in Applied Earth Observations and Remote Sensing*, DOI: `10.1109/JSTARS.2012.2194696`.
   - **Why include:** Authoritative survey connecting linear mixing models, simplex geometry, and noise sensitivity in hyperspectral imaging.

7. **Li et al. (2015)** — *Minimum volume simplex analysis: A fast algorithm for linear hyperspectral unmixing* (MVSA; building on IGARSS 2008, `10.1109/IGARSS.2008.4779330`). *IEEE Transactions on Geoscience and Remote Sensing*, 53(9), 5067–5082, DOI: `10.1109/TGRS.2015.2417162`.
   - **Why include:** Classic optimization framework solving the hard-constrained minimum-volume simplex problem (and contrasting it with soft-penalty robust variants such as SISAL when noise pushes points outside the simplex).

8. **Gillis & Vavasis (2014)** — *Fast and robust recursive algorithms for separable nonnegative matrix factorization* (SPA). *IEEE Transactions on Pattern Analysis and Machine Intelligence*, DOI: `10.1109/TPAMI.2013.226`.
   - **Why include:** Provably robust recursive algorithm (Successive Projection Algorithm) for separable NMF under bounded noise; standard theoretical benchmark for simplex vertex extraction.

9. **Fu, Huang & Sidiropoulos (2018)** — *On identifiability of nonnegative matrix factorization*. *IEEE Signal Processing Letters*, DOI: `10.1109/LSP.2018.2789405`.
   - **Why include:** Establishes that for a full-rank non-negative matrix, the sufficiently scattered condition (strictly weaker than separability) guarantees uniqueness up to permutation and scaling under the minimum-volume NMF criterion.

10. **Fu, Huang, Sidiropoulos & Ma (2019)** — *Nonnegative matrix factorization for signal and data analytics: Identifiability, algorithms, and applications*. *IEEE Signal Processing Magazine*, DOI: `10.1109/MSP.2018.2877582`.
    - **Why include:** Accessible, comprehensive review linking NMF identifiability theory, simplex geometry, topic modeling, and spectral unmixing; ideal single background survey for readers outside signal processing.

11. **Gillis (2020)** — *Nonnegative Matrix Factorization*. SIAM, DOI: `10.1137/1.9781611976410`.
    - **Why include:** Modern textbook covering NMF theory, separability, minimum-volume factorization, and algorithmic solvers.

12. **Abdolali & Gillis (2021)** — *Simplex-structured matrix factorization: Sparsity-based identifiability and provably correct algorithms*. *SIAM Journal on Mathematics of Data Science*, DOI: `10.1137/20M1354982`.
    - **Why include:** Formalizes Simplex-Structured Matrix Factorization (SSMF), closely related to the single-simplex view; provides a precise backdrop for contrasting single-simplex versus linked dual-simplex formulations.

---

## Topic 3: Related reference-free simplex models — topic modeling, archetypal analysis, and single-cell, spatial, and epigenomic mixtures

Situates reference-free dual-simplex factorization alongside related unsupervised mixture models across statistics and genomics. (Keep brief in the Introduction—most items serve as optional background or one-sentence cross-modality breadth.)

1. **Cutler & Breiman (1994)** — *Archetypal analysis*. *Technometrics*, 36(4), 338–347, DOI: `10.1080/00401706.1994.10485840`.
   - **Why include:** Foundational convex-hull / simplex representation where observations are convex combinations of extremal archetypes and archetypes are convex combinations of observations—conceptually parallel to dual-space simplex modeling.

2. **Blei, Ng & Jordan (2003)** — *Latent Dirichlet Allocation* (LDA). *Journal of Machine Learning Research*, 3, 993–1022, [JMLR publication record](https://www.jmlr.org/papers/v3/blei03a.html).
   - **Why include:** Canonical probabilistic simplex mixture model for count tables (documents $\times$ words), widely adapted to reference-free transcriptomic and spatial deconvolution.

3. **Ding, Li & Peng (2008)** — *On the equivalence between Non-negative Matrix Factorization and Probabilistic Latent Semantic Indexing*. *Computational Statistics & Data Analysis*, DOI: `10.1016/j.csda.2008.01.011`.
   - **Why include:** Establishes the equivalence between KL-divergence NMF and probabilistic latent semantic indexing (pLSI) under appropriate normalization (distinct from Bayesian topic models with Dirichlet priors).

4. **Carbonetto, Sarkar, Wang & Stephens (2026)** — *Non-negative matrix factorization algorithms generally improve topic model fits* (`fastTopics`). *Statistics and Computing*, DOI: `10.1007/s11222-026-10866-0` (preprint 2021: `10.48550/arXiv.2105.13440`).
   - **Why include:** Connects Poisson NMF directly to multinomial topic-model likelihoods and shows practical optimization advantages of NMF solvers on count data.

5. **Carbonetto et al. (2023)** — *GoM DE: interpreting structure in sequence count data with differential expression analysis allowing for grades of membership*. *Genome Biology*, DOI: `10.1186/s13059-023-03067-9`.
   - **Why include:** Demonstrates practical Grade-of-Membership topic modeling and downstream interpretation on single-cell RNA-seq count matrices.

6. **Ke & Wang (2024)** — *Using SVD for topic modeling* (Topic-SCORE). *Journal of the American Statistical Association*, 119(545), DOI: `10.1080/01621459.2022.2123813` (online 2022).
   - **Why include:** Recovers simplex vertices from count matrices by combining pre-SVD normalization (for word-frequency heterogeneity) with post-SVD singular-vector ratios—an instructive statistical parallel to pre-SVD scaling in DualSimplex.

7. **Dey, Hsiao & Stephens (2017)** — *Visualizing the structure of RNA-seq expression data using grade of membership models* (CountClust). *PLOS Genetics*, DOI: `10.1371/journal.pgen.1006599`.
   - **Why include:** Early application of continuous simplex/topic models to bulk and single-cell RNA-seq, bridging hard clustering (pure cells) and continuous mixtures.

8. **Kotliar et al. (2019)** — *Identifying gene expression programs of cell-type identity and cellular activity with single-cell RNA-Seq* (cNMF). *eLife*, DOI: `10.7554/eLife.43803`.
   - **Why include:** Widely adopted unsupervised NMF method for discovering cell-identity and continuous activity programs in scRNA-seq, illustrating how mixture factorization extends from bulk tissues to single-cell data.

9. **Miller et al. (2022)** — *Reference-free cell type deconvolution of multi-cellular pixel-resolution spatially resolved transcriptomics data* (STdeconvolve). *Nature Communications*, DOI: `10.1038/s41467-022-30033-z`.
   - **Why include:** Prominent reference-free spatial transcriptomics deconvolution method (built on LDA), demonstrating demand for unsupervised mixture methods in spatial omics.

10. **Houseman et al. (2016)** — *Reference-free deconvolution of DNA methylation data and mediation by cell composition effects* (RefFreeEWAS). *BMC Bioinformatics*, DOI: `10.1186/s12859-016-1140-4`.
    - **Why include:** Demonstrates that reference-free deconvolution of non-negative mixture matrices spans molecular modalities beyond transcriptomics.

---

## Topic 4: Matrix scaling (Sinkhorn balancing), spectral preprocessing, and Correspondence Analysis (CA)

Provides the mathematical and genomic lineage of diagonal matrix scaling, feasible prescribed marginals, iterative bistochastization versus marginal normalization before SVD, and Correspondence Analysis.

1. **Sinkhorn (1964)** — *A relationship between arbitrary positive matrices and doubly stochastic matrices*. *The Annals of Mathematical Statistics*, DOI: `10.1214/aoms/1177703591`.
   - **Why include:** Original theorem proving existence and uniqueness (up to reciprocal scalar) of positive diagonal scaling of strictly positive matrices to doubly stochastic form—the basis of uniform Sinkhorn scaling in original DualSimplex.

2. **Sinkhorn & Knopp (1967)** — *Concerning nonnegative matrices and doubly stochastic matrices*. *Pacific Journal of Mathematics*, DOI: `10.2140/pjm.1967.21.343`.
   - **Why include:** Establishes the classical non-negative square-matrix scaling theorems: *support* suffices for convergence of the normalized matrices, *total support* guarantees finite positive diagonal factors, and *full indecomposability* gives uniqueness of the diagonal factors up to reciprocal scale.

3. **Rothblum & Schneider (1989)** — *Scalings of matrices which have prespecified row sums and column sums via optimization*. *Linear Algebra and its Applications*, 114–115, 737–764, DOI: `10.1016/0024-3795(89)90491-6`.
   - **Why include:** Gives exact feasibility conditions for diagonal scaling to positive prescribed row and column marginals of equal total mass when matrices have zeros—essential for qualifying when prescribed-marginal Sinkhorn scaling exists on sparse data.

4. **Idel (2016)** — *A review of matrix scaling and Sinkhorn's normal form for matrices and positive maps*. *arXiv:1609.06349*, DOI: `10.48550/arXiv.1609.06349`.
   - **Why include:** Modern survey of matrix scaling to prescribed row and column marginals, covering algorithms, uniqueness, and cross-disciplinary applications.

5. **Kluger, Basri, Chang & Gerstein (2003)** — *Spectral biclustering of microarray data: coclustering genes and conditions*. *Genome Research*, DOI: `10.1101/gr.648603`.
   - **Why include:** Key transcriptomic precedent directly comparing independent row/column marginal normalization and iterative bistochastization (Sinkhorn scaling) of gene-expression matrices prior to SVD—important context so we state our novelty precisely as deriving how these scaling choices enter the linked dual-simplex factorization.

6. **Greenacre (2017)** — *Correspondence Analysis in Practice* (3rd ed.). Chapman & Hall / CRC Press, DOI: `10.1201/9781315369983`.
   - **Why include:** Standard reference for Correspondence Analysis (CA) and the generalized SVD of contingency tables. Our Expression-marginal scaling produces the uncentered standardized correspondence matrix $D_a^{-1/2} \widetilde{V} D_b^{-1/2}$; removing its leading unit singular component gives the classical CA standardized residual matrix.

7. **Culhane et al. (2002)** — *Between-group analysis of microarray data*. *Bioinformatics*, DOI: `10.1093/bioinformatics/18.12.1600`.
   - **Why include:** Early influential application of Correspondence Analysis for joint gene-and-sample ordination in transcriptomics.

8. **Hsu & Culhane (2023)** — *Correspondence analysis for dimension reduction, batch integration, and visualization of single-cell RNA-seq data* (`corral`). *Scientific Reports*, DOI: `10.1038/s41598-022-26434-1`.
   - **Why include:** Modern genomics application comparing CA and variance-stabilized variants on scRNA-seq count matrices. Note that its strongest empirical results are for Freeman–Tukey residuals rather than classical Pearson/CA standardization, so it motivates exploring CA-type scalings rather than establishing performance of our Expression case.

---

## Topic 5: Measurement noise, heteroskedasticity, variance stabilization, and spectral bi-whitening

Documents the diversity of transcriptomic mean–variance relationships and the distinct random-matrix and statistical explanations for when unweighted or naively scaled SVD degrades—culminating in Landa's bi-whitening.

1. **Rocke & Durbin (2001)** — *A model for measurement error for gene expression arrays*. *Journal of Computational Biology*, DOI: `10.1089/106652701753307485`.
   - **Why include:** Classic additive-plus-multiplicative error model for microarray intensities, providing a plausible noise-law framing for microarray mixtures (without identifying the specific noise law of processed GSE19830).

2. **Love, Huber & Anders (2014)** — *Moderated estimation of fold change and dispersion for RNA-seq data with DESeq2*. *Genome Biology*, DOI: `10.1186/s13059-014-0550-8`.
   - **Why include:** Standard reference for the negative binomial mean–variance model ($\mathrm{Var} = \mu + \alpha \mu^2$) in bulk RNA-seq counts (noting that dispersion $\alpha$ can encompass biological as well as technical variation).

3. **Townes et al. (2019)** — *Feature selection and dimension reduction for single-cell RNA-Seq based on a multinomial model* (GLM-PCA). *Genome Biology*, DOI: `10.1186/s13059-019-1861-6`.
   - **Why include:** Highlights how standard log-normalization interacts with sparse count noise and motivates count-aware dimension reduction and residual-based approximations.

4. **Hafemeister & Satija (2019)** — *Normalization and variance stabilization of single-cell RNA-seq data using regularized negative binomial regression* (`sctransform`). *Genome Biology*, DOI: `10.1186/s13059-019-1874-1`.
   - **Why include:** Widely used variance-stabilizing normalization for UMI counts based on regularized negative binomial Pearson residuals, underscoring the genomics community's attention to mean–variance stabilization before SVD/PCA.

5. **Lause, Berens & Kobak (2021)** — *Analytic Pearson residuals for normalization of single-cell RNA-seq UMI data*. *Genome Biology*, DOI: `10.1186/s13059-021-02451-7`.
   - **Why include:** Analyzes analytic Pearson residuals for Poisson and negative binomial count matrices prior to PCA. Note that the negative binomial Pearson denominator includes a quadratic mean term and generally cannot be realized by two diagonal CA scaling factors alone—clarifying the boundary between diagonal scaling and general entrywise variance stabilization.

6. **Ahlmann-Eltze & Huber (2023)** — *Comparison of transformations for single-cell RNA-seq data*. *Nature Methods*, DOI: `10.1038/s41592-023-01814-1`.
   - **Why include:** Empirical benchmark of count transformations before PCA/SVD showing that performance depends on data and noise regime, motivating systematic evaluation across mean–variance structures.

7. **Marchenko & Pastur (1967)** — *Distribution of eigenvalues for some sets of random matrices*. *Mathematics of the USSR-Sbornik*, DOI: `10.1070/SM1967v001n04ABEH001994`.
   - **Why include:** Foundational random matrix theorem giving the limiting **covariance-eigenvalue** distribution under i.i.d./isotropic noise assumptions (from which the limiting singular-value bulk follows by rescaling and taking square roots).

8. **Gavish & Donoho (2014)** — *The optimal hard threshold for singular values is $4/\sqrt{3}$*. *IEEE Transactions on Information Theory*, DOI: `10.1109/TIT.2014.2323359` (see also *Optimal Shrinkage of Singular Values*, 2017, DOI: `10.1109/TIT.2017.2653801`).
   - **Why include:** Derives optimal singular-value thresholding under a specified homoskedastic noise model, illustrating why spectral rank selection and denoising rely on noise-variance homogeneity.

9. **Hong, Balzano & Fessler (2018)** — *Asymptotic performance of PCA for high-dimensional heteroscedastic data*. *Journal of Multivariate Analysis*, DOI: `10.1016/j.jmva.2018.06.002`.
   - **Why include:** Quantifies how sample-dependent heteroscedastic noise degrades standard PCA subspace recovery, motivating noise-aware weighting before SVD.

10. **Zhang, Cai & Wu (2022)** — *Heteroskedastic PCA: Algorithm, optimality, and applications*. *The Annals of Statistics*, DOI: `10.1214/21-AOS2074`.
    - **Why include:** Analyzes inconsistency and diagonal bias of standard PCA under entrywise heteroskedastic noise, addressing it via iterative diagonal imputation (a distinct spectral mechanism from diagonal bi-whitening).

11. **Landa, Zhang & Kluger (2022)** — *Biwhitening reveals the rank of a count matrix*. *SIAM Journal on Mathematics of Data Science*, 4(4), 1420–1446, DOI: `10.1137/21M1456807`.
    - **Why include:** Central bridge for our noise-whitened scaling mode. Applies Sinkhorn scaling to an entrywise noise-variance estimate and scales observations by square-root factors so row and column average noise variances equalize. For Poisson counts, one marginal choice in generalized DualSimplex yields $Z = Q / \sigma_1(Q)$ before SVD, preserving Landa's singular vectors and relative spectrum (with absolute singular-value thresholds scaled by $1/\sigma_1(Q)$). Landa's broader quadratic-variance-function procedure requires a matching variance estimate and is not established merely by prescribing marginals.

12. **Landa & Kluger (2025)** — *The Dyson equalizer: adaptive noise stabilization for low-rank signal detection and recovery*. *Information and Inference: A Journal of the IMA*, DOI: `10.1093/imaiai/iaae036`.
    - **Why include:** Recent extension of bi-whitening for adaptive heteroskedastic noise stabilization in low-rank matrix recovery, showing active statistical development of diagonal noise equalization.

---

## Suggested mapping onto a reference-free Introduction outline

Retains the preference in `../general_dual_simplex/.ai/20261103_figure1-narrative-discussion-summary.md` to explain uniform Sinkhorn row/column-sum equalization concretely in the opening and introduce formal marginals when presenting the generalized framework:

1. **Paragraph 1 — Why reference-free deconvolution:** Introduce the linear mixture model ($V \approx WH$) in heterogeneous tissues, defining the mixture weights as **cell proportions** (cell-number fractions). Briefly contrast reference-based pipelines (1–2 sentences citing Appendix A.3–A.5): when matched single-cell atlases are unavailable, incomplete, or mismatched, fully unsupervised reference-free deconvolution is needed. Mention spatial and epigenomic breadth in one sentence (STdeconvolve, RefFreeEWAS; *Topic 3*).
2. **Paragraph 2 — Structure needed for complete deconvolution and simplex geometry:** Keep this paragraph focused on one job: explain why estimating two unknown non-negative factors requires geometric or structural constraints (*Topic 2*: identifiability/separability/minimum volume), then introduce marker-based simplex geometry in biology via Schwartz & Shackney (2010), CAM (Wang 2016), and LinSeed (Zaitsev 2019) (*Topic 1*). Leave hyperspectral algorithms, archetypes, and single-cell programs as optional background.
3. **Paragraph 3 — DualSimplex, uniform Sinkhorn scaling, and simulation-based count-noise motivation:** Introduce DualSimplex (Kleverov 2026) and its uniform Sinkhorn row/column-sum equalization (*Topics 1, 4*). Motivate the problem via **controlled simulations** spanning distinct mean–variance perturbation models, with primary focus on **count noise** (*Topic 5*): uniform scaling redistributes variation toward low-expression features, and recovery under uniform scaling varies across perturbation models (Figure 1). These observations motivate testing alternative scalings rather than changing the downstream solver.
4. **Paragraph 4 — Scaling before SVD: Correspondence Analysis and bi-whitening:** Review prior spectral scalings for biological count and expression matrices—marginal normalization versus iterative bistochastization (Kluger 2003), Correspondence Analysis (Greenacre 2017; `corral`), and heteroskedastic PCA / Poisson bi-whitening (Landa, Zhang & Kluger 2022) (*Topics 4–5*). State the contribution positively: this manuscript derives how feasible diagonal scalings enter the linked dual-simplex factorization.
5. **Paragraph 5 — Present contribution:** Summarize generalized DualSimplex for **feasible positive row and column marginals of equal total mass** (Rothblum & Schneider 1989): in the noiseless rank-$k$ model, each projected cloud retains barycentric coordinates in its corresponding simplex and the two vertex matrices satisfy the link identity $\Omega M X = \Sigma_k$. State its exact algebraic special cases before SVD—uniform Sinkhorn scaling (original DualSimplex), the uncentered CA matrix (Expression marginals, reducing to classical CA upon dropping the trivial unit dimension), and a matrix proportional to Landa's Poisson bi-whitened matrix ($Z = Q / \sigma_1(Q)$)—and summarize how the manuscript evaluates scaling choices under count noise (without introducing solver-level claims).

---

## Resolved framing decisions (author, 2026-12-02)

1. **Opening motivation:** Use controlled **simulation** (no GSE19830 in the opening).
2. **Scope of the contribution:** Focus on **scaling and count noise** (no new solver / not centered on solver comparisons).
3. **Meaning of "proportion":** **Cell proportions** (cell-number fractions) in biological mixtures.

---

## Appendix: Physical mixture provenance, marker-guided/sc-assisted methods, reference-based methods, and benchmarks

Background references kept outside the main fully-unsupervised reference-free sections.

### A.1 Physical mixture benchmark datasets (provenance)

1. **Abbas et al. (2009)** — *Deconvolution of blood microarray data identifies cellular activation patterns in systemic lupus erythematosus*. *PLoS ONE*, DOI: `10.1371/journal.pone.0006098`.
   - **Why include:** Provenance of GSE11058, mixing four human immune cell lines in known cell-line proportions. Treat as benchmark provenance unless a completed analysis supports an empirical claim about it.

2. **Shen-Orr et al. (2010)** — *Cell type-specific gene expression differences in complex tissues*. *Nature Methods*, DOI: `10.1038/nmeth.1439`.
   - **Why include:** Provenance of GSE19830, mixing rat brain, liver, and lung **cRNA from one animal** across compositions with three technical replicates each (so mixing fractions are cRNA fractions, not cell-number fractions). Cite in the main text alongside the project's GSE19830 analysis wherever the technical-replicate redistribution result appears.

### A.2 Marker-guided and single-cell-assisted complete deconvolution methods

These methods estimate both profiles and proportions (*complete*) but require supplied marker genes or external single-cell data rather than being fully unsupervised.

3. **Gaujoux & Seoighe (2012)** — *Semi-supervised Nonnegative Matrix Factorization for gene expression deconvolution: a case study*. *Infection, Genetics and Evolution*, DOI: `10.1016/j.meegid.2011.08.014`.
   - **Why include:** Semi-supervised NMF incorporating supplied marker genes to resolve identifiability limits of plain NMF.

4. **Zhong et al. (2013)** — *Digital sorting of complex tissues for cell type-specific gene expression profiles* (DSA). *BMC Bioinformatics*, DOI: `10.1186/1471-2105-14-89`.
   - **Why include:** Classic marker-guided complete deconvolution method requiring a supplied list of cell-type-specific markers.

5. **Li, Xu, Wang, Ertekin-Taner & Chen (2025)** — *An augmented GSNMF model for complete deconvolution of bulk RNA-seq data* (GSNMF+). *Mathematical Biosciences and Engineering*, DOI: `10.3934/mbe.2025036`.
   - **Why include:** Recent geometric NMF bulk deconvolution framework, but relies on external single-cell RNA-seq data to construct pseudobulk mixtures that augment the observed bulk matrix—hence single-cell-assisted rather than fully reference-free.

### A.3 Reference-based bulk deconvolution methods

6. **Newman et al. (2015)** — *Robust enumeration of cell subsets from tissue expression profiles* (CIBERSORT). *Nature Methods*, DOI: `10.1038/nmeth.3337`.
   - **Why include:** Canonical first-generation signature-matrix reference-based method (support vector regression).

7. **Newman et al. (2019)** — *Determining cell type abundance and expression from bulk tissues with digital cytometry* (CIBERSORTx). *Nature Biotechnology*, DOI: `10.1038/s41587-019-0114-2`.
   - **Why include:** Representative second-generation method using scRNA-seq references and batch correction; illustrates continued dependence on matched reference atlases.

8. **Wang et al. (2019)** — *Bulk tissue cell type deconvolution with multi-subject single-cell expression reference* (MuSiC). *Nature Communications*, DOI: `10.1038/s41467-018-08023-x`.
   - **Why include:** Illustrates supervised gene weighting by cross-subject variance—a contrast to unsupervised matrix scaling in reference-free deconvolution.

9. **Chu et al. (2022)** — *Cell type and gene expression deconvolution with BayesPrism enables Bayesian integrative analysis across bulk and single-cell RNA sequencing in oncology* (BayesPrism). *Nature Cancer*, DOI: `10.1038/s43018-022-00356-3`.
   - **Why include:** Bayesian reference-based method adapting scRNA-seq references to bulk tissues; illustrates the remaining gap when reference cell states are absent or unknown.

### A.4 Reference-based spatial deconvolution methods

10. **Cable et al. (2022)** — *Robust decomposition of cell type mixtures in spatial transcriptomics* (RCTD). *Nature Biotechnology*, DOI: `10.1038/s41587-021-00830-w`.
    - **Why include:** Representative reference-based spatial deconvolution method accounting for platform effects and count noise.

11. **Kleshchevnikov et al. (2022)** — *Cell2location maps fine-grained cell types in spatial transcriptomics*. *Nature Biotechnology*, DOI: `10.1038/s41587-021-01139-4`.
    - **Why include:** Leading Bayesian hierarchical negative-binomial spatial deconvolution method using scRNA-seq references.

### A.5 Systematic benchmarks

12. **Avila Cobos et al. (2020)** — *Benchmarking of cell type deconvolution pipelines for transcriptomics data*. *Nature Communications*, DOI: `10.1038/s41467-020-19015-1` (correction: `10.1038/s41467-020-20288-9`).
    - **Why include:** Major benchmark showing that normalization and scaling choices strongly influence accuracy across the evaluated deconvolution pipelines.

13. **Jin & Liu (2021)** — *A benchmark for RNA-seq deconvolution analysis under dynamic testing environments*. *Genome Biology*, DOI: `10.1186/s13059-021-02290-6` *(cross-listed in Topic 1)*.
    - **Why include:** Benchmarks reference-based, marker-guided, and fully unsupervised (LinSeed, CAMfree) methods across platform shifts, missing cell types, and noise settings.

14. **Li et al. (2022)** — *Benchmarking spatial and single-cell transcriptomics integration methods for transcript distribution prediction and cell type deconvolution*. *Nature Methods*, DOI: `10.1038/s41592-022-01480-9`.
    - **Why include:** Comprehensive spatial deconvolution benchmark highlighting spot-level sparsity and reference mismatch.

15. **Dietrich et al. (2026)** — *omnideconv: a unifying framework for using and benchmarking single-cell-informed deconvolution of bulk RNA-seq data*. *Genome Biology*, DOI: `10.1186/s13059-026-03955-w` (preprint 2024: `10.1101/2024.06.10.598226`).
    - **Why include:** Current comprehensive benchmark of single-cell-informed deconvolution methods; documents persistent reference-bias limitations.
