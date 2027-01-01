# Literature Connecting Simplex Geometry and Correspondence Analysis (and Prescribed-Marginal / Sinkhorn CA)

Curated literature survey mapping how **simplex geometry** and **Correspondence Analysis (CA)** connect across six distinct research traditions, together with the adjacent **prescribed-marginal and Sinkhorn-scaled CA** literature (Topic 7). Built starting from the three existing literature collections (`artifact/20261202_introduction_literature.md`, `artifact/20261204_svd_eckart_young_bbp_multivariate_analysis.md`, and `artifact/20261208_dual_simplex_trifactorization_literature.md`).

Companion Zotero bibliography: `artifact/20261210_correspondence_analysis_simplex_literature.bib` (import in Zotero via **File → Import**; `keywords` map to Zotero Tags, including `first-read`, and `annote` maps to Notes). Across the 61 unique entries, 23 citation keys are reused from the earlier `.bib` files (`benzecri1973ca`, `greenacre1984ca`, `greenacre2017ca`, `goodman1974lca`, `gilula1979svd`, `clogg1981mobility`, `gilula1983lci`, `gilula1984cca_lca`, `deleeuw1990lba`, `deleeuw1991reduced`, `vanderheijden1992clba`, `vanderark1998graphical`, `vanderheijden1999ca_lca`, `vanderark1999identifiability`, `qi2026compositional`, `hsu2023corral`, `kluger2003spectral`, `duan2019markov`, `ke2024topicscore`, `sinkhorn1964`, `rothblum1989scaling`, `landa2022biwhitening`, `kleverov2026dualsimplex`), with tags and `annote` fields tailored to this survey.

Mathematical notation follows the canonical `README.md` table as standardized on 2026-12-10: in the noiseless full-rank theoretical model ($\operatorname{rank}(V) = k$), $(\mathbf{a}, \mathbf{b})$ denote positive row and column scaling factors ($\widetilde{V} = D_a V D_b$, $\sum_{ij}\widetilde{V}_{ij}=1$), $(\mathbf{r}, \mathbf{c})$ denote row and column marginals ($\mathbf{r} = \widetilde{V}\mathbf{1}$, $\mathbf{c} = \widetilde{V}^\top\mathbf{1}$), $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^\top\Sigma R$, $\Phi = S_{1..k,\ast}D_r^{-1/2}$, $\Psi = R_{1..k,\ast}D_c^{-1/2}$, and $\Omega M X = \Sigma_{1..k,1..k}$ with $\Omega = \Phi\widetilde{W}$ and $X = \widetilde{H}\Psi^\top$. (Earlier literature notes from 2026-12-02 through 2026-12-08 used the pre-swap symbols.) Revised after independent review by Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high; recorded in `artifact/handoff/20261210-1418_codex_ca_simplex_lit_review_response.md`).

---

## Start here: primary starter reading list (6 core works)

Read these six works first (tagged `first-read` in the companion `.bib`) to span the main connections between CA, simplex geometry, and Sinkhorn/prescribed-marginal scaling:

1. **Greenacre (2017)** — *Correspondence Analysis in Practice* (3rd ed.). Chapman & Hall / CRC, DOI: `10.1201/9781315369983` *(start with Ch. 2 on profiles and the profile simplex and Ch. 8–9 on asymmetric biplots and barycentric transition geometry; pair with Greenacre & Hastie, 1987, for a concise primary paper on CA's geometric interpretation)*.
   - **Read for:** The classical **ambient profile simplex** of CA: in full profile space, row profiles live in the $(J-1)$-simplex whose $J$ vertices are unit-vector column extremes (and symmetrically for column profiles in the $(I-1)$-simplex). In reduced-dimensional asymmetric maps, the barycentric relations survive projection, though projected category points need not remain distinct extreme points or form a simplex—clarifying how CA's ambient category geometry differs from a low-rank $k$-component latent simplex ($k \ll \min(I, J)$).

2. **van der Heijden, Gilula & van der Ark (1999)** — *An extended study into the relationship between correspondence analysis and latent class analysis*. *Sociological Methodology*, 29(1), 147–186, DOI: `10.1111/0081-1750.00063` *(pair with de Leeuw & van der Heijden, 1991, for the 4-page ordinary-rank vs. nonnegative-rank distinction; van der Ark & van der Heijden, 1998, for graphical displays; van der Ark, van der Heijden & Sikkel, 1999, for inner/outer simplex identifiability; and Qi, van der Heijden & Prins, 2026, for the modern cross-disciplinary synthesis)*.
   - **Read for:** The closest classical precedent to our **Expression**-marginal case: when two-way LCA/LBA and CA describe the same exact rank-$k$ fitted probability table, CA coordinates relate directly to rescaled latent-class parameters and the induced $k$-component profile simplices.

3. **Greenacre (2010)** — *Log-ratio analysis is a limiting case of correspondence analysis*. *Mathematical Geosciences*, 42(1), 129–134, DOI: `10.1007/s11004-008-9212-2` *(pair with Greenacre, 2009, and Egozcue et al., 2015, on simplicial geometry of contingency tables)*.
   - **Read for:** A six-page bridge between CA's $\chi^2$ profile simplex and Aitchison's log-ratio simplicial geometry of compositional data, showing that the Box–Cox power $\alpha \to 0$ limit of appropriately rescaled power-transformed CA yields unweighted log-ratio analysis (from positive raw entries) or weighted log-ratio analysis (from contingency ratios in the weighted construction).

4. **Kohl & Vingron (2026)** — *CAdir: Joint clustering of cells and genes for single-cell transcriptomics with visualization-driven cluster quality assessment*. *PLOS Computational Biology*, 22(6), e1014418, DOI: `10.1371/journal.pcbi.1014418` *(pair with Gralinska & Vingron, 2023, on Association Plots)*.
   - **Read for:** Contemporary computational-biology use of ambient CA profile geometry to motivate directional clustering: `CAdir` fits origin-based directions to **cell principal coordinates** in truncated CA space (where the number of retained CA dimensions and the number of clusters are separate), assigns cells by orthogonal distance subject to nonnegative projection, splits/merges clusters by angles, and then assigns selected genes to the fitted directions—contrasting directional co-clustering with continuous barycentric deconvolution.

5. **Qing & Wang (2024)** — *Bipartite mixed membership distribution-free model. A novel model for community detection in overlapping bipartite weighted networks* (`BiMMDF`). *Expert Systems with Applications*, 235, 121088, DOI: `10.1016/j.eswa.2023.121088` *(pair with Rohe, Qin & Yu, 2016, for regularized bipartite Laplacian SVD; Jin, Ke & Luo, 2024, for Mixed-SCORE; and Ke & Wang, 2024, for Topic-SCORE)*.
   - **Read for:** Modern spectral mixed-membership estimation on rectangular/bipartite matrices using raw adjacency SVD: population left and right singular vectors form two ideal simplices linked by a general (possibly signed) interaction matrix, recovered via separate pure-node vertex searches on both sides—contrasting with generalized DualSimplex's prescribed-marginal Sinkhorn/GSVD family and joint $\Omega M X = \Sigma_{1..k,1..k}$ coupling.

6. **Goodman (1996)** — *A single general method for the analysis of cross-classified data: Reconciliation and synthesis of some methods of Pearson, Yule, and Fisher, and also some methods of correspondence analysis and association analysis*. *Journal of the American Statistical Association*, 91(433), 408–428, DOI: `10.1080/01621459.1996.10476702` *(pair with Choulakian, 2022, §4, `arXiv:2202.01620`, for the executable IPF description of `mfCA`, plus Choulakian & Mahdi, 2024, and Choulakian & Allard, 2025)*.
   - **Read for:** The foundational origin of **marginal-free correspondence analysis (`mfCA`)**—constructed in Choulakian's account by adjusting the table to uniform marginals via IPF/Sinkhorn and then applying ordinary CA—and its placement inside Benzécri's 1980s *CA with pre-specified marginals*, essential context so our manuscript does not overclaim Sinkhorn-scaled CA itself.

---

## Executive synthesis: separating six CA–simplex connections plus Sinkhorn CA

In the noiseless full-rank generalized DualSimplex model ($\operatorname{rank}(V) = k$, positive entries/marginals as in `README.md`), scaling $V = WH$ by positive diagonals $(D_a, D_b)$ to feasible positive marginals $(\mathbf{r}, \mathbf{c})$ of unit total mass preserves ordinary and nonnegative rank and produces $\widetilde{V} = \widetilde{W} M \widetilde{H}$ (the same two-way latent-class model class at every feasible target). Forming the marginal-weighted matrix $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^\top\Sigma R$ yields leading singular value $\sigma_1 = 1$, which is simple under connected support so the leading pair is uniquely $S_{1,\ast} = (\sqrt{\mathbf{r}})^\top$ and $R_{1,\ast} = (\sqrt{\mathbf{c}})^\top$ up to sign (with disconnected support, this square-root marginal pair can still be chosen, though a generic SVD may rotate it within the leading unit-singular-value subspace). Defining $\Phi = S_{1..k,\ast} D_r^{-1/2}$ and $\Psi = R_{1..k,\ast} D_c^{-1/2}$ maps the scaled factors to vertex matrices $\Omega = \Phi\widetilde{W}$ and $X = \widetilde{H}\Psi^\top$ satisfying $\Omega M X = \Sigma_{1..k,1..k}$.

Three structural distinctions organize the surrounding literature and separate **algebraic identities** from **estimation procedures**:

- **Different geometric objects across threads.** Classical CA (Topic 1) and compositional/simplicial or information-theoretic treatments (Topics 3 and 6) operate on the **ambient probability simplex** ($\Delta^{J-1}$, $\Delta^{I-1}$, or $\Delta^{IJ-1}$). Directional single-cell CA (Topic 4, `CAdir`) uses ambient profile geometry as motivation to fit origin-based directions to cell principal coordinates in truncated CA space, where cluster count and retained CA dimension are independent. Only two-way LCA/LBA (Topic 2) and spectral mixed-membership / topic vertex-hunting models (Topic 5) formulate a **low-rank $k$-component latent simplex** ($k \ll \min(I, J)$).
- **Algebraic kinship vs. actual spectral algorithms.** Under connected support, dividing nontrivial singular vectors $S_{2..k,\ast}$ and $R_{2..k,\ast}$ of $Z$ by the leading pair $S_{1,\ast} = (\sqrt{\mathbf{r}})^\top$ and $R_{1,\ast} = (\sqrt{\mathbf{c}})^\top$ gives exactly the CA standard coordinates $\Phi_{2..k,\ast}$ and $\Psi_{2..k,\ast}$—the same ratio algebra used by SCORE. In Topic 5, however, each method uses a distinct matrix and coordinate step (unregularized or regularized Laplacian vs. raw adjacency SVD, unit-length row normalization vs. SCORE ratios vs. pure-node vertex hunting without ratios); no single cited method combines them into a Sinkhorn-scaled GSVD dual-simplex solver.
- **Adjusting the table vs. changing metric weights, and what is evaluated as new.** In Topic 7, Choulakian (2022, §4) constructs a **new table** matching prespecified marginals (via association-preserving IPF/Sinkhorn when feasible, or a separate least-squares adjustment) and then runs ordinary CA on that new table—a different procedure from simply altering CA metric weights on the unadjusted table. Because both two-way LCA/LBA (Topic 2) and IPF-adjusted CA (Topic 7) already exist, the manuscript's candidate contribution being evaluated is specifically a **coupled dual-simplex estimator ($\Omega M X = \Sigma_{1..k,1..k}$) across feasible scalings and its noise-based choice of target marginals**.

| Thread | Geometric object | Matrix / scaling before SVD | Spectral / CA space | Coupled low-rank dual simplices? | Main difference from generalized DualSimplex |
|---|---|---|---|---|---|
| **1. Classical CA ambient simplex** (Benzécri 1973; Greenacre 1984, 2017; Greenacre & Hastie 1987; Beh & Lombardo 2014; Abdi & Béra 2018) | Ambient $(J-1)$- and $(I-1)$-simplices; barycentric images in reduced asymmetric maps | Observed marginals (Expression case) | CA / metric-weighted GSVD | Dual *ambient* category spaces ($J$ and $I$ categories; projected images need not form a simplex) | Vertices in full space are all observed categories, not $k \ll \min(I,J)$ latent mixture components. |
| **2. Two-way LCA / LBA ↔ CA** (de Leeuw et al. 1990; de Leeuw & van der Heijden 1991; van der Ark & van der Heijden 1998; van der Heijden et al. 1999; Qi et al. 2026) | Low-rank $k$-vertex latent simplices (with inner/outer identifiability bounds in LBA) | Observed table marginals (Expression case) | CA / GSVD when fitted full-rank-$k$ tables coincide | **Yes** (same exact rank-$k$ fitted table) | Fixed observed marginals; estimates via EM/ML or least squares rather than a coupled $\Omega M X = \Sigma_k$ estimator across feasible scalings. |
| **3. Compositional / simplicial geometry vs. CA** (Fienberg 1968, 1970; Aitchison & Greenacre 2002; Greenacre & Lewi 2009; Greenacre 2009, 2010, 2018; Egozcue et al. 2015; Nakamura et al. 2026) | Ambient simplex ($\Delta^{J-1}$ or $\Delta^{IJ-1}$) with Aitchison vs. $\chi^2$ / IPF geometry | Power transform $\alpha \to 0$, log-ratios, or IPF | Contrasts CA ($\chi^2$) with unweighted/weighted LRA (Aitchison) | No (ambient metrics & independence/skewness manifolds) | Studies geometry of the ambient simplex itself rather than low-rank $k$-simplex mixture deconvolution. |
| **4. Single-cell directional CA** (Gralinska & Vingron 2022, 2023; Hsu & Culhane 2023; Zhao et al. 2024; Kohl & Vingron 2026) | Origin-based cluster directions fitted to cell principal coordinates in truncated CA space (motivated by ambient profile geometry) | Observed marginals (or Freeman–Tukey in `corral`) | Truncated CA space (retained dimension separate from cluster count) | No (directional co-clustering & gene assignment to fitted directions) | Hard/directional co-clustering and marker ranking along rays, not continuous barycentric deconvolution via $\Omega M X = \Sigma_k$. |
| **5a. Bipartite spectral co-clustering** (Dhillon 2001; Kluger et al. 2003; Rohe et al. 2016) | Hard row/column clusters (no simplex recovery) | Unregularized $D_r^{-1/2} A D_c^{-1/2}$ (Dhillon), regularized $D_{r,\tau}^{-1/2} A D_{c,\tau}^{-1/2}$ + unit-norm rows (`di-sim`), or CA / bistochastization / log-interaction (Kluger) | Uncentered CA ($\tau = 0$) or regularized bipartite Laplacian SVD | No | Partitions rows and columns into clusters rather than recovering continuous barycentric mixture weights. |
| **5b. Spectral mixed-membership & topic vertex hunting** (Duan et al. 2019; Mao et al. 2021; Qing 2023; Jin et al. 2024; Ke & Wang 2024; Qing & Wang 2024, 2026) | Ideal $(k-1)$-simplex (or row cone + column simplex in `DiMSC`) in population singular/eigen-vector or SCORE-ratio space | Raw adjacency $A$ (`Mao`, `Mixed-SCORE`, `DiMSC`, `BiMMDF`, `DiMMSB`), word-weighted SVD (`Topic-SCORE`), or stationary transition matrix (`Duan`) | Adjacency SVD/eigendecomposition (with SCORE ratios in `Mixed-SCORE`/`Topic-SCORE`, without ratios in `BiMMDF`/`DiMMSB`) | Two population simplices in `BiMMDF`/`DiMMSB` (linked by general, possibly signed interaction matrix) | No Sinkhorn prescribed-marginal family; separate pure-node/anchor vertex searches rather than joint nonnegative $\Omega M X = \Sigma_k$ estimation. |
| **6. Information-theoretic inertia on the simplex** (du Pin Calmon et al. 2017) | Conditional distributions on ambient probability simplex | Observed joint law | Principal Inertia Components (squared nontrivial singular values) & principal functions | No | Uses inertia geometry on the simplex for estimation and privacy bounds, not matrix factorization. |
| **7. Prescribed-marginal / Sinkhorn CA** (Mosteller 1968; Madre 1980; Benzécri 1983; Goodman 1996; Choulakian 2022, 2023, 2024, 2025) | Ambient profile space of an adjusted table with uniform or pre-specified marginals | Adjusts table to target marginals (IPF/Sinkhorn or least squares), then runs ordinary CA | Marginal-free CA (`mfCA`) / pre-specified-marginal CA | No low-rank $k$-simplex factorization | Establishes table adjustment to target marginals before CA for scale invariance, without coupled dual-simplex deconvolution or noise-matched target selection. |

---

## Topic 1: Ambient profile simplex in classical Correspondence Analysis

Classical CA embeds row and column profiles inside two coupled **ambient** simplices ($\Delta^{J-1}$ and $\Delta^{I-1}$, stretched by inverse square-root marginals under the $\chi^2$ metric), with the $J$ or $I$ observed categories forming unit-vector vertices in full profile space. In reduced-dimensional asymmetric maps, barycentric relations survive projection, though the projected category points need not all remain distinct extreme points or form a simplex.

1. **Benzécri (1973)** — *L'Analyse des Données. Tome 2: L'Analyse des Correspondances*. Dunod, Paris *(key `benzecri1973ca`, shared with `20261204`)*.
   - **Connection:** Foundational French-school monograph developing CA as low-rank $\chi^2$ geometry on the clouds of row and column profiles and their barycentric transition formulas.

2. **Greenacre (1984)** — *Theory and Applications of Correspondence Analysis*. Academic Press, London *(key `greenacre1984ca`, shared with `20261204`)*.
   - **Connection:** Rigorous English-language mathematical treatment of CA via metric-weighted GSVD, detailing profile clouds in the ambient simplex, $\chi^2$ distance stretching, and row–column duality.

3. **Greenacre & Hastie (1987)** — *The geometric interpretation of correspondence analysis*. *Journal of the American Statistical Association*, 82(398), 437–447, DOI: `10.1080/01621459.1987.10478446` *(key `greenacre1987geometric`)*.
   - **Connection:** Concise primary journal paper laying out the geometric interpretation of CA—profile clouds in the ambient simplex, $\chi^2$ metric rescaling, low-dimensional projection, and barycentric category displays.

4. **Greenacre (2017)** — *Correspondence Analysis in Practice* (3rd ed.). Chapman & Hall / CRC, DOI: `10.1201/9781315369983` *(key `greenacre2017ca`, shared with `20261202`, `20261204`, `20261208`; **`first-read`**)*.
   - **Connection:** Accessible standard reference; Chapter 2 introduces row and column profiles inside the ambient **profile simplex** with unit-vector vertices and barycentric coordinates, and Chapters 8–9 develop asymmetric biplots projecting those category vertices alongside barycentric profile coordinates.

5. **Beh & Lombardo (2014)** — *Correspondence Analysis: Theory, Practice and New Strategies*. Wiley, ISBN `978-1-119-95324-1`, DOI: `10.1002/9781118762875` *(key `beh2014ca`)*.
   - **Connection:** Comprehensive modern monograph covering geometric interpretations of CA, asymmetric/barycentric displays, variants of CA, and historical links to categorical-data models.

6. **Abdi & Béra (2018)** — *Correspondence Analysis*. In R. Alhajj & J. Rokne (Eds.), *Encyclopedia of Social Network Analysis and Mining* (2nd ed., pp. 429–439). Springer, New York, DOI: `10.1007/978-1-4939-7131-2_140` *(key `abdi2018ca`; note conflicting secondary pagination records; verify page numbers and exact wording against the 2nd-edition chapter PDF)*.
   - **Connection:** Concise geometric exposition associated with the "stretched simplex" visual interpretation of how row and column profiles and their barycenter sit inside the $\chi^2$-stretched category simplex.

---

## Topic 2: Low-rank $k$-simplex in two-way LCA, Latent Budget Analysis (LBA), and CA

The Dutch categorical-data school provides the **closest classical precedent** for low-rank $k$-component profile simplices in CA space (matching our **Expression**-marginal case when the fitted full-rank-$k$ probability tables coincide), together with inner/outer simplex identifiability theory and contemporary NMF unifications.

1. **Goodman (1974)** — *Exploratory latent structure analysis using both identifiable and unidentifiable models*. *Biometrika*, 61(2), 215–231, DOI: `10.1093/biomet/61.2.215` *(key `goodman1974lca`, shared with `20261208`)*.
   - **Connection:** Classic ML formulation of discrete latent class models expressing joint contingency probabilities via conditional independence given a $k$-state latent variable, alongside local identifiability analysis.

2. **Gilula (1979)** — *Singular value decomposition of probability matrices: probabilistic aspects of latent dichotomous variables*. *Biometrika*, 66(2), 339–344, DOI: `10.1093/biomet/66.2.339` *(key `gilula1979svd`, shared with `20261208`)*.
   - **Connection:** Early comparison between the SVD/canonical decomposition of a bivariate probability matrix and latent dichotomous factorizations (later corrected by de Leeuw & van der Heijden, 1991, on ordinary vs. nonnegative rank).

3. **Clogg (1981)** — *Latent structure models of mobility*. *American Journal of Sociology*, 86(4), 836–868, DOI: `10.1086/227319` *(key `clogg1981mobility`, shared with `20261208`)*.
   - **Connection:** Applies two-way LCA to mobility tables using directional conditional-probability parameterizations that directly motivated Latent Budget Analysis.

4. **Gilula (1983)** — *Latent conditional independence in two-way contingency tables: A diagnostic approach*. *British Journal of Mathematical and Statistical Psychology*, 36(1), 114–122, DOI: `10.1111/j.2044-8317.1983.tb00767.x` *(key `gilula1983lci`, shared with `20261208`)*.
   - **Connection:** Analyzes two-way latent conditional independence and develops rank-based diagnostics linking table rank to the number of latent classes.

5. **Gilula (1984)** — *On some similarities between canonical correlation models and latent class models for two-way contingency tables*. *Biometrika*, 71(3), 523–529, DOI: `10.1093/biomet/71.3.523` *(key `gilula1984cca_lca`, shared with `20261208`)*.
   - **Connection:** Directly compares canonical correlation / CA models with two-way latent class models, clarifying how an exact $k$-class table lies inside a reduced-rank canonical subspace subject to nonnegativity and simplex constraints.

6. **de Leeuw, van der Heijden & Verboon (1990)** — *A latent time-budget model*. *Statistica Neerlandica*, 44(1), 1–22, DOI: `10.1111/j.1467-9574.1990.tb01268.x` *(key `deleeuw1990lba`, shared with `20261208`)*.
   - **Connection:** Formalizes Latent Budget Analysis (LBA), modeling compositional row profiles as convex combinations of $k$ latent budgets (our $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$) and showing algebraic equivalence with two-way LCA.

7. **de Leeuw & van der Heijden (1991)** — *Reduced rank models for contingency tables*. *Biometrika*, 78(1), 229–232, DOI: `10.1093/biomet/78.1.229` *(key `deleeuw1991reduced`, shared with `20261208`; primary text inspected)*.
   - **Connection:** Concise four-page comparison of CA (reduced ordinary rank) and two-way LCA/LBA (nonnegative reduced-rank model equivalent to our Expression case), distinguishing ordinary rank from nonnegative rank via Thomas's rank-3 counterexample (§§3–4) and correcting Gilula (1979).

8. **van der Heijden, Mooijaart & de Leeuw (1992)** — *Constrained latent budget analysis*. *Sociological Methodology*, 22, 279–320, DOI: `10.2307/270999` *(key `vanderheijden1992clba`, shared with `20261208`)*.
   - **Connection:** Develops the symmetric relationship between row-budget LBA, column-budget LBA, and two-way LCA, together with identifiability and parameter constraints.

9. **van der Ark & van der Heijden (1998)** — *Graphical display of latent budget analysis and latent class analysis, with special reference to correspondence analysis*. In J. Blasius & M. Greenacre (Eds.), *Visualization of Categorical Data* (Ch. 33, pp. 489–509). Academic Press, ISBN `978-0122990458` *(key `vanderark1998graphical`, shared with `20261208`)*.
   - **Connection:** Develops graphical displays connecting LBA, LCA, and CA. *Inspection note:* the book chapter itself has not yet been read directly; verify from the chapter text whether both fitted profile $k$-simplices are overlaid directly in CA coordinates (and which coordinate scalings are used) before citing specifics.

10. **van der Ark (1999)** — *Contributions to Latent Budget Analysis: A Tool for the Analysis of Compositional Data*. Ph.D. thesis / monograph, Utrecht University, DSWO Press, Leiden *(key `vanderark1999thesis`)*.
    - **Connection:** Ph.D. monograph collecting van der Ark's developments on LBA for compositional data (not inspected directly; verify chapter contents and exact CA/simplex displays from the monograph before citing specifics).

11. **van der Heijden, Gilula & van der Ark (1999)** — *An extended study into the relationship between correspondence analysis and latent class analysis*. *Sociological Methodology*, 29(1), 147–186, DOI: `10.1111/0081-1750.00063` *(key `vanderheijden1999ca_lca`, shared with `20261208`; primary text inspected; **`first-read`**)*.
    - **Connection:** Shows in the bivariate case that CA coordinates map directly to rescaled latent-class parameters **when both models describe the same fitted table** (exact full-rank-$k$ probability matrix; independently fitted CA and LCA on noisy data generally differ), and extends the link to multiway tables via joint correspondence analysis (JCA) of fitted bivariate margins in at most $k-1$ nontrivial dimensions.

12. **van der Ark, van der Heijden & Sikkel (1999)** — *On the identifiability in the latent budget model*. *Journal of Classification*, 16(1), 117–137, DOI: `10.1007/s003579900045` *(key `vanderark1999identifiability`, shared with `20261208`)*.
    - **Connection:** Studies rotational non-uniqueness in LBA via **inner extreme** and **outer extreme** solutions on the compositional simplex—closely paralleling NMF volume identifiability and chemometric feasible-solution regions.

13. **Mooijaart, van der Heijden & van der Ark (1999)** — *A least squares algorithm for a mixture model for compositional data*. *Computational Statistics & Data Analysis*, 30(4), 359–379, DOI: `10.1016/S0167-9473(98)00098-X` *(key `mooijaart1999compositional`)*.
    - **Connection:** Develops weighted and unweighted least-squares estimation for the LBA compositional mixture model on the simplex as an alternative to multinomial maximum likelihood, contrasting directly with $\chi^2$/CA least-squares fitting.

14. **Qi, Hessen, Deoskar & van der Heijden (2024)** — *A comparison of latent semantic analysis and correspondence analysis of document-term matrices*. *Natural Language Engineering*, 30(4), 722–752, DOI: `10.1017/S1351324923000244` *(key `qi2024lsa_ca`)*.
    - **Connection:** Compares CA against **four** LSA variants on document-term matrices, analyzing how CA accounts for row and column margins in its geometry (while remaining generally sensitive to arbitrary row and column rescaling).

15. **Qi, van der Heijden & Prins (2026)** — *Nonnegative matrix factorizations and related compositional models: Equivalence, identifiability, and an application on the grain-size analysis of sediments*. `arXiv:2512.22282v2` *(v1 Dec 2025; v2 Sep 2026; key `qi2026compositional`, shared with `20261208`; primary text inspected)*.
    - **Connection:** Direct contemporary cross-disciplinary synthesis unifying NMF, symmetric/asymmetric pLSA, two-way LCA, LBA, and geological end-member analysis on the compositional simplex, printing $\Psi = A\Theta B$ (v2, Eq. 5) and reviewing identifiability criteria.

16. **Qi, Chen & van der Heijden (2026)** — *Identification of NMF by choosing maximum-volume basis vectors*. *IEEE Signal Processing Letters*, 33, 2595–2599, DOI: `10.1109/LSP.2026.3706072` *(preprint `arXiv:2603.24227v1`; key `qi2026mavnmf`; primary text inspected)*.
    - **Connection:** Introduces maximum-volume-constrained NMF (MAV-NMF) for highly mixed compositional/end-member data; Theorem 1 proves identifiability under full rank of both factors and sufficient scattering of the **transposed basis**—providing a conceptual analogy to LBA outer-extreme solutions (distinct from proving formal equivalence).

---

## Topic 3: Compositional and simplicial geometry of contingency tables vs. CA

This lineage treats the **ambient probability simplex** ($\Delta^{J-1}$ for row compositions or $\Delta^{IJ-1}$ for whole contingency tables) as a geometric space in its own right—comparing Aitchison log-ratio simplicial geometry, CA's $\chi^2$ geometry, and multiplicative/IPF manifolds.

1. **Fienberg (1968)** — *The geometry of an $r \times c$ contingency table*. *The Annals of Mathematical Statistics*, 39(4), 1186–1190, DOI: `10.1214/aoms/1177698242` *(key `fienberg1968geometry`)*.
   - **Connection:** Places an entire $r \times c$ joint probability table as a point inside the $(rc - 1)$-dimensional probability simplex and characterizes constant cross-product-ratio (interaction) manifolds within it.

2. **Fienberg & Gilbert (1970)** — *The geometry of a two by two contingency table*. *Journal of the American Statistical Association*, 65(330), 694–701, DOI: `10.1080/01621459.1970.10481117` *(key `fienberg1970twobytwo`)*.
   - **Connection:** Classic visual exposition of the $2 \times 2$ probability table inside the 3-simplex (tetrahedron), illustrating the independence surface, constant-odds-ratio manifolds, and fixed-marginal slices.

3. **Fienberg (1970)** — *An iterative procedure for estimation in contingency tables*. *The Annals of Mathematical Statistics*, 41(3), 907–917, DOI: `10.1214/aoms/1177696968` *(key `fienberg1970iterative`)*.
   - **Connection:** Gives a geometric proof of convergence for Iterative Proportional Fitting (IPF / Sinkhorn scaling to prescribed marginals) using manifolds of constant interaction and orthosimplotopes inside the probability simplex.

4. **Aitchison & Greenacre (2002)** — *Biplots of compositional data*. *Journal of the Royal Statistical Society: Series C (Applied Statistics)*, 51(4), 375–392, DOI: `10.1111/1467-9876.00275` *(key `aitchison2002biplots`)*.
   - **Connection:** Foundational paper on centered log-ratio biplots for compositional data on the simplex, framing the methodological relationship and contrast with CA biplots.

5. **Greenacre & Lewi (2009)** — *Distributional equivalence and subcompositional coherence in the analysis of compositional data, contingency tables and ratio-scale measurements*. *Journal of Classification*, 26(1), 29–54, DOI: `10.1007/s00357-009-9027-y` *(key `greenacre2009distributional`)*.
   - **Connection:** Systematically compares CA's distributional equivalence ($\chi^2$ geometry on the simplex) against log-ratio analysis's subcompositional coherence (Aitchison geometry), and develops a weighting scheme that reconciles both properties.

6. **Greenacre (2009)** — *Power transformations in correspondence analysis*. *Computational Statistics & Data Analysis*, 53(8), 3107–3116, DOI: `10.1016/j.csda.2008.09.001` *(key `greenacre2009power`)*.
   - **Connection:** Introduces Box–Cox power-transformed CA as a one-parameter family connecting classical CA ($\alpha = 1$) toward log-ratio geometry ($\alpha \to 0$) under appropriate rescaling.

7. **Greenacre (2010)** — *Log-ratio analysis is a limiting case of correspondence analysis*. *Mathematical Geosciences*, 42(1), 129–134, DOI: `10.1007/s11004-008-9212-2` *(key `greenacre2010logratio`; **`first-read`**)*.
   - **Connection:** Establishes that taking the $\alpha \to 0$ limit on the appropriately rescaled power-transformed CA gives **unweighted** log-ratio analysis when powering positive raw entries and **weighted** log-ratio analysis when powering contingency ratios in the weighted construction—a six-page bridge between the two simplex-geometry traditions.

8. **Pawlowsky-Glahn, Egozcue & Tolosana-Delgado (2015)** — *Modeling and Analysis of Compositional Data*. Wiley, ISBN `978-1-119-00313-7`, DOI: `10.1002/9781119003144` *(key `pawlowskyglahn2015coda`)*.
   - **Connection:** Standard mathematical reference for Aitchison simplicial geometry (perturbation, powering, inner product, isometric log-ratio coordinates) on the probability simplex.

9. **Egozcue, Pawlowsky-Glahn, Templ & Hron (2015)** — *Independence in contingency tables using simplicial geometry*. *Communications in Statistics - Theory and Methods*, 44(18), 3978–3996, DOI: `10.1080/03610926.2013.824980` *(key `egozcue2015contingency`)*.
   - **Connection:** Models normalized contingency tables as points in the Aitchison simplex, where independent tables form a linear subspace so any positive table splits orthogonally into independent and interaction components—a simplicial alternative to CA's $\chi^2$ residual decomposition.

10. **Greenacre (2018)** — *Compositional Data Analysis in Practice*. Chapman & Hall / CRC, ISBN `978-1-138-31661-4`, DOI: `10.1201/9780429455537` *(key `greenacre2018coda`)*.
    - **Connection:** Practical textbook uniting compositional simplex geometry, log-ratio analysis, and CA; notes that CA can compute coordinates when zero cells occur alongside positive margins (whereas log-ratios require positive entries, though ordinary CA's independence baseline still assigns positive expected mass to structural zeros).

11. **Nakamura, Nakagawa & Tahata (2026)** — *Quasi-symmetry and geometric marginal homogeneity: a simplicial approach to square contingency tables*. *Information Geometry*, 9(2), 419–443, DOI: `10.1007/s41884-025-00176-1` *(online 2025; key `nakamura2026simplicial`; primary text inspected)*.
    - **Connection:** Extends Egozcue et al.'s simplicial contingency-table framework to square tables: the quasi-symmetry and geometric-marginal-homogeneity subspaces share the symmetric subspace, and Theorems 2–4 establish orthogonality of the **two departure components of skewness** inside the Aitchison simplex.

---

## Topic 4: Directional rays, Association Plots, and single-cell CA geometry

In single-cell transcriptomics, recent methods use CA's ambient profile geometry as motivation to cluster cells and rank marker genes along **origin-based directions in truncated CA space**—a geometric paradigm distinct from both low-rank $k$-component latent simplices and continuous barycentric deconvolution.

1. **Gralinska, Kohl, Sokhandan Fadakar & Vingron (2022)** — *Visualizing cluster-specific genes from single-cell transcriptomics data using Association Plots*. *Journal of Molecular Biology*, 434(11), 167525, DOI: `10.1016/j.jmb.2022.167525` *(key `gralinska2022apl`)*.
   - **Connection:** Introduces Association Plots (APL) for scRNA-seq, projecting high-dimensional CA coordinates of genes onto cluster-centroid directions to identify cluster-specific marker genes.

2. **Gralinska & Vingron (2023)** — *Association Plots: visualizing cluster-specific associations in high-dimensional correspondence analysis biplots*. *Journal of the Royal Statistical Society: Series C (Applied Statistics)*, 72(4), 1023–1040, DOI: `10.1093/jrsssc/qlad039` *(key `gralinska2023apl`)*.
   - **Connection:** Statistical and geometric formalization of Association Plots, relating angular alignment and projection lengths in high-dimensional CA biplots to cluster-specific row–column associations.

3. **Hsu & Culhane (2023)** — *Correspondence analysis for dimension reduction, batch integration, and visualization of single-cell RNA-seq data* (`corral`). *Scientific Reports*, 13(1), 1197, DOI: `10.1038/s41598-022-26434-1` *(key `hsu2023corral`, shared with `20261202`)*.
   - **Connection:** Benchmarks classical CA and variance-stabilized variants (notably Freeman–Tukey residuals) on scRNA-seq count matrices, establishing modern genomics interest in CA embeddings before downstream clustering or factorization.

4. **Zhao, Kohl, Rosebrock, Hu, Hu & Vingron (2024)** — *CAbiNet: joint clustering and visualization of cells and genes for single-cell transcriptomics*. *Nucleic Acids Research*, 52(13), e57, DOI: `10.1093/nar/gkae480` *(key `zhao2024cabinet`)*.
   - **Connection:** Performs graph-based biclustering of cells and genes in shared CA space and links co-clusters to Association Plot marker diagnostics.

5. **Kohl & Vingron (2026)** — *CAdir: Joint clustering of cells and genes for single-cell transcriptomics with visualization-driven cluster quality assessment*. *PLOS Computational Biology*, 22(6), e1014418, DOI: `10.1371/journal.pcbi.1014418` *(key `kohl2026cadir`; primary text inspected; **`first-read`**)*.
   - **Connection:** Motivated by ambient CA profile geometry, `CAdir` fits origin-based directions in truncated CA space to **cell principal coordinates** (with retained CA dimension separate from cluster count), assigns cells by orthogonal distance subject to nonnegative projection, splits or merges cell clusters by angles, and then assigns selected genes to the fitted directions—contrasting directional co-clustering with continuous barycentric deconvolution inside linked dual simplices.

---

## Topic 5: Spectral mixed-membership, bipartite co-clustering, and ideal-simplex vertex hunting

Network statistics and spectral topic modeling rarely cite CA by name, and their methods split cleanly across **matrix choice**, **coordinate normalization**, and **population geometry**: bipartite co-clustering (`Dhillon 2001`; `Kluger et al. 2003`; `Rohe, Qin & Yu 2016`) uses unregularized or regularized degree normalization ($D_r^{-1/2} A D_c^{-1/2}$ equals uncentered CA at zero regularization) for hard partitioning, whereas spectral mixed-membership models (`Mao et al. 2021`; `Qing 2023`; `Jin, Ke & Luo 2024`; `Qing & Wang 2024, 2026`) apply SVD/eigendecomposition to the **raw adjacency matrix $A$** (with SCORE eigenvector ratios in `Mixed-SCORE`, word-weighted left singular-vector ratios in `Topic-SCORE`, a row cone + column simplex in `DiMSC`, and neither SCORE ratios nor cones in `BiMMDF`/`DiMMSB`) to hunt pure-node/anchor vertices separately rather than solving a Sinkhorn-scaled GSVD coupled-vertex problem.

1. **Dhillon (2001)** — *Co-clustering documents and words using bipartite spectral graph partitioning*. *Proceedings of the 7th ACM SIGKDD International Conference on Knowledge Discovery and Data Mining (KDD '01)*, 269–274, DOI: `10.1145/502512.502550` *(key `dhillon2001coclustering`)*.
   - **Connection:** Foundational spectral co-clustering paper taking the SVD of the unregularized degree-normalized matrix $D_r^{-1/2} A D_c^{-1/2}$ (algebraically the uncentered CA matrix) to jointly partition rows and columns via normalized cuts.

2. **Kluger, Basri, Chang & Gerstein (2003)** — *Spectral biclustering of microarray data: coclustering genes and conditions*. *Genome Research*, 13(4), 703–716, DOI: `10.1101/gr.648603` *(key `kluger2003spectral`, shared with `20261202`, `20261208`)*.
   - **Connection:** Transcriptomic precedent directly comparing three spectral preprocessing routes prior to SVD: independent marginal normalization ($D_r^{-1/2} V D_c^{-1/2}$, uncentered CA), iterative bistochastization (uniform Sinkhorn scaling), and **log-interaction normalization**.

3. **Rohe, Qin & Yu (2016)** — *Co-clustering directed graphs to discover asymmetries and directional communities* (`di-sim`). *Proceedings of the National Academy of Sciences (PNAS)*, 113(45), 12679–12684, DOI: `10.1073/pnas.1525793113` *(key `rohe2016disim`; primary text inspected)*.
   - **Connection:** Co-clusters directed/bipartite networks by adding a degree regularizer $\tau$ before SVD ($D_{r,\tau}^{-1/2} A D_{c,\tau}^{-1/2}$, matching uncentered CA at $\tau = 0$) and normalizing each embedded node row to unit length prior to $k$-means clustering (no simplex recovery).

4. **Duan, Ke & Wang (2019)** — *State aggregation learning from Markov transition data*. *Advances in Neural Information Processing Systems 32 (NeurIPS 2019)*, 4463–4474, `arXiv:1811.02619` *(key `duan2019markov`, shared with `20261208`; primary text inspected)*.
   - **Connection:** Models Markov transitions as $P = U V^\top$ (Eq. 2); for a positive stationary law $\boldsymbol{\pi}$, it is the **stationary joint law** $D_\pi P$ that admits the normalized factorization $(D_\pi U D_\mu^{-1}) D_\mu V^\top$, while the main spectral algorithm hunts **disaggregation** anchors on the right (with a left-sided variant for aggregation anchors).

5. **Mao, Sarkar & Chakrabarti (2021)** — *Estimating mixed memberships with sharp eigenvector deviations*. *Journal of the American Statistical Association*, 116(536), 1928–1940, DOI: `10.1080/01621459.2020.1751645` *(key `mao2021mixed`)*.
   - **Connection:** Establishes sharp entrywise eigenvector perturbation bounds for **adjacency-matrix** spectral embedding in Mixed Membership Stochastic Blockmodels, where rows of the **population** eigenvector embedding lie in an ideal $(k-1)$-simplex recovered by corner finding.

6. **Qing (2023)** — *Estimating mixed memberships in directed networks by spectral clustering*. *Entropy*, 25(2), 345, DOI: `10.3390/e25020345` *(preprint `arXiv:2109.07826`; key `qing2023didcmm`; primary text inspected)*.
   - **Connection:** Introduces the Directed Degree-Corrected Mixed Membership (DiDCMM) model and the DiMSC algorithm, applying top-$k$ SVD to the **raw directed adjacency matrix $A$** and exploiting a **column simplex and row simplicial-cone** construction (§3) to recover both row and column mixed memberships.

7. **Jin, Ke & Luo (2024)** — *Mixed membership estimation for social networks* (`Mixed-SCORE`). *Journal of Econometrics*, 239(2), 105369, DOI: `10.1016/j.jeconom.2022.12.003` *(key `jin2024mixedscore`)*.
   - **Connection:** Develops Mixed-SCORE for Degree-Corrected Mixed Membership models using **adjacency eigenvector ratios** (dividing eigenvectors $2..k$ by the first eigenvector to cancel degree heterogeneity and expose a population ideal $(k-1)$-simplex for vertex hunting—algebraically analogous to how $\Phi_{2..k,\ast} = S_{2..k,\ast} / S_{1,\ast}$ behaves on $Z$).

8. **Ke & Wang (2024)** — *Using SVD for topic modeling* (`Topic-SCORE`). *Journal of the American Statistical Association*, 119(545), 434–449, DOI: `10.1080/01621459.2022.2123813` *(key `ke2024topicscore`, shared with `20261202`, `20261208`; primary text inspected)*.
   - **Connection:** Recovers topic-model simplices from word–document count tables via **word-weighted SVD**, **left singular-vector ratios** (SCORE), and one-sided anchor-word vertex hunting.

9. **Qing & Wang (2024)** — *Bipartite mixed membership distribution-free model. A novel model for community detection in overlapping bipartite weighted networks* (`BiMMDF`). *Expert Systems with Applications*, 235, 121088, DOI: `10.1016/j.eswa.2023.121088` *(preprint `arXiv:2211.00912`; key `qing2024bimmdf`; primary text inspected; **`first-read`**)*.
   - **Connection:** Uses **raw adjacency SVD** on general weighted bipartite matrices: in the **population** singular vectors, row and column nodes form two ideal simplices linked by a general interaction matrix that may contain **signed entries** (§3), and Algorithm 1 performs separate pure-node vertex searches on both sides without SCORE ratios, cones, Sinkhorn scaling, or joint nonnegative $\Omega M X = \Sigma_k$ optimization.

10. **Qing & Wang (2026)** — *Directed mixed membership stochastic blockmodel* (`DiMMSB`). *Information Sciences*, 751, 123577, DOI: `10.1016/j.ins.2026.123577` *(preprint `arXiv:2101.02307`; key `qing2026dimmsb`)*.
    - **Connection:** Formulates the directed/bipartite mixed-membership stochastic blockmodel and spectral algorithm DiSP using **raw adjacency SVD** and separate pure-node vertex searches on both sides to recover row and column mixed-membership simplices.

---

## Topic 6: Information-theoretic inertia on the probability simplex

Information theory reinterprets CA's spectral decomposition via mechanical moments of inertia of conditional probability distributions on the ambient probability simplex.

1. **du Pin Calmon, Makhdoumi, Médard, Varia, Christiansen & Duffy (2017)** — *Principal inertia components and applications*. *IEEE Transactions on Information Theory*, 63(8), 5011–5038, DOI: `10.1109/TIT.2017.2700857` *(preprint `arXiv:1704.00820`; key `calmon2017pic`; primary text inspected)*.
   - **Connection:** Defines **principal inertia components** as the **squared nontrivial singular values** of the normalized joint law and the corresponding singular functions as **principal functions** (Definition 1 & Theorem 1), linking CA's inertia decomposition to conditional distributions $p_{X \mid Y}(\cdot \mid y)$ on the ambient probability simplex for estimation and privacy bounds rather than matrix factorization.

---

## Topic 7: Prescribed-marginal, marginal-free, and Sinkhorn-scaled Correspondence Analysis

This adjacent literature is **critical for accurate novelty claims**: adjusting a contingency table to uniform or pre-specified marginals prior to ordinary Correspondence Analysis already exists in categorical data analysis (Mosteller 1968; Madre 1980; Benzécri 1983; Goodman 1996; Choulakian 2022–2025). Crucially, as detailed in Choulakian (2022, §4), this two-stage pipeline first **constructs an adjusted table** with the target marginals (via association-preserving IPF/Sinkhorn when feasible, or via a separate least-squares adjustment) and then runs ordinary CA on that adjusted table—distinct from merely changing CA metric weights on the unadjusted table. The contribution evaluated by generalized DualSimplex is therefore not Sinkhorn-scaled CA by itself, but a **coupled dual-simplex estimator ($\Omega M X = \Sigma_{1..k,1..k}$) across feasible scalings and its noise-based choice of target marginals**.

1. **Sinkhorn (1964)** — *A relationship between arbitrary positive matrices and doubly stochastic matrices*. *The Annals of Mathematical Statistics*, 35(2), 876–879, DOI: `10.1214/aoms/1177703591` *(key `sinkhorn1964`, shared with `20261202`)*.
   - **Connection:** Foundational theorem proving existence and uniqueness (up to reciprocal scalar) of positive diagonal scaling of **strictly positive square** matrices to doubly stochastic form.

2. **Mosteller (1968)** — *Association and estimation in contingency tables*. *Journal of the American Statistical Association*, 63(321), 1–28, DOI: `10.1080/01621459.1968.11009219` *(key `mosteller1968association`)*.
   - **Connection:** Classic statistical argument for standardizing contingency tables via IPF to uniform (or prescribed) marginals so association structure can be compared independently of marginal totals—a direct precursor to Goodman's `mfCA`.

3. **Madre (1980)** — *Méthodes d'ajustement d'un tableau à des marges*. *Les Cahiers de l'Analyse des Données*, 5(1), 87–99, [Numdam](https://www.numdam.org/item/CAD_1980__5_1_87_0/) *(key `madre1980ajustement`; primary text inspected)*.
   - **Connection:** Early French-school exposition comparing methods for adjusting a contingency table to pre-specified marginals prior to Correspondence Analysis.

4. **Benzécri (1983)** — *Sur une généralisation du problème de l'ajustement d'une mesure à des marges*. *Les Cahiers de l'Analyse des Données*, 8(3), 359–370, [Numdam](https://www.numdam.org/item/CAD_1983__8_3_359_0/) *(key `benzecri1983marges`; primary text inspected)*.
   - **Connection:** French-school generalization of adjusting a table/measure to pre-specified marginals, part of the 1980s *Cahiers de l'Analyse des Données* lineage cited by Choulakian for CA with pre-specified marginals.

5. **Rothblum & Schneider (1989)** — *Scalings of matrices which have prespecified row sums and column sums via optimization*. *Linear Algebra and its Applications*, 114–115, 737–764, DOI: `10.1016/0024-3795(89)90491-6` *(key `rothblum1989scaling`, shared with `20261202`, `20261208`)*.
   - **Connection:** Gives necessary and sufficient support conditions for positive diagonal scaling $\widetilde{V} = D_a V D_b$ to feasible positive prescribed row and column marginals $(\mathbf{r}, \mathbf{c})$ of equal total mass.

6. **Goodman (1996)** — *A single general method for the analysis of cross-classified data: Reconciliation and synthesis of some methods of Pearson, Yule, and Fisher, and also some methods of correspondence analysis and association analysis*. *Journal of the American Statistical Association*, 91(433), 408–428, DOI: `10.1080/01621459.1996.10476702` *(key `goodman1996reconciliation`; **`first-read`**)*.
   - **Connection:** Introduces **marginal-free correspondence analysis (`mfCA`)** to remove marginal dependence and reconcile Pearson's correlation framework with Yule's odds-ratio/association measures. *Inspection note:* the IPF construction of Goodman's uniform-marginal table (Eq. 46) is verified via Choulakian (2022, §4); check Goodman's primary text directly before attributing specific algorithmic wording to Goodman himself.

7. **Choulakian (2022)** — *Some notes on Goodman's marginal-free correspondence analysis*. `arXiv:2202.01620` *(key `choulakian2022mfca`; primary text inspected)*.
   - **Connection:** Section 4 details the two-stage pipeline—first constructing a new table with target marginals (via either association-preserving IPF/Sinkhorn when feasible or a separate least-squares criterion), then running ordinary CA on that adjusted table—showing Goodman's `mfCA` (Eq. 46) is the uniform-target IPF branch of Benzécri's 1980s CA with pre-specified marginals and a first-order approximation to unweighted log-ratio analysis.

8. **Choulakian (2023)** — *Scale invariant correspondence analysis*. `arXiv:2311.17594v1` *(pinned to v1; later 2025 arXiv revision is co-authored with Allard under the published Analytics title; key `choulakian2023scaleinvariant`; primary text inspected)*.
   - **Connection:** Preprint v1 organizing scale-invariant CA transformations, including Sinkhorn/IPF bistochastization (`mfCA`), to eliminate sensitivity to arbitrary row and column rescalings.

9. **Choulakian & Mahdi (2024)** — *Correspondence analysis with pre-specified marginals and Goodman's marginal-free correspondence analysis*. In E. J. Beh, R. Lombardo & J. G. Clavel (Eds.), *Analysis of Categorical Data from Historical Perspectives: Essays in Honour of Shizuhiko Nishisato* (Ch. 20, pp. 335–352). Springer, Singapore, DOI: `10.1007/978-981-99-5329-5_20` *(book copyright 2023; released 2024; key `choulakian2024prespecified`)*.
   - **Connection:** Formal book-chapter synthesis placing Goodman's marginal-free CA inside the framework of CA with pre-specified marginals.

10. **Choulakian & Allard (2025)** — *Scale-invariant correspondence analysis of compositional data*. *Analytics*, 4(4), 32, DOI: `10.3390/analytics4040032` *(key `choulakian2025scaleinvariant`; primary text inspected)*.
    - **Connection:** Compares three scale-invariant CA routes across different sparsity regimes (§§2–5)—Greenacre's small-power limit, Goodman's IPF-based `mfCA`, and CA of the sign-transformed table—bridging compositional simplex geometry and Sinkhorn-scaled CA without coupled low-rank dual-simplex deconvolution.

11. **Landa, Zhang & Kluger (2022)** — *Biwhitening reveals the rank of a count matrix*. *SIAM Journal on Mathematics of Data Science*, 4(4), 1420–1446, DOI: `10.1137/21M1456807` *(key `landa2022biwhitening`, shared with `20261202`, `20261204`, `20261208`; primary text inspected)*.
    - **Connection:** Applies Sinkhorn scaling to entrywise variance estimates to stabilize heteroskedastic count noise; letting $Q$ denote the Poisson-biwhitened input matrix, under the feasibility and positive-leading-pair conditions checked in `artifact/20261130_figure2_math_check.md`, one prescribed-marginal choice in generalized DualSimplex yields $Z = Q / \sigma_1(Q)$ before SVD (establishing proportionality of the SVD input, not a comparison of rank estimators or deconvolution performance).

12. **Kleverov, Aladyeva, Serdyukov & Artyomov (2026)** — *Non-negative matrix factorization and deconvolution as a dual simplex problem* (`DualSimplex`). *Genome Biology*, 27(1), 25, DOI: `10.1186/s13059-025-03910-1` *(key `kleverov2026dualsimplex`, shared with `20261202`, `20261208`; primary text inspected)*.
    - **Connection:** Direct baseline corresponding to the **Uniform**-marginal case up to scalar normalization—combining uniform Sinkhorn scaling with coupled feature- and sample-space simplices, without the general feasible-marginal CA/GSVD framework or noise-matched target selection.

---

## Scope and verification note

- **Primary texts inspected directly** (across our Dec 2, Dec 8, and Dec 10 Codex reviews; see `artifact/handoff/20261210-1418_codex_ca_simplex_lit_review_response.md`): **Greenacre (2017)**, **de Leeuw & van der Heijden (1991)**, **van der Heijden, Gilula & van der Ark (1999)**, **Qi, van der Heijden & Prins (2026, `arXiv:2512.22282v2`)**, **Qi, Chen & van der Heijden (2026, `arXiv:2603.24227v1`)**, **Nakamura, Nakagawa & Tahata (2026)**, **Hsu & Culhane (2023)**, **Kohl & Vingron (2026, `CAdir`)**, **Kluger et al. (2003)**, **Rohe, Qin & Yu (2016)**, **Duan, Ke & Wang (2019)**, **Qing (2023, `DiMSC`)**, **Ke & Wang (2024)**, **Qing & Wang (2024, `BiMMDF`)**, **du Pin Calmon et al. (2017)**, **Sinkhorn (1964)**, **Madre (1980)**, **Benzécri (1983)**, **Rothblum & Schneider (1989)**, **Choulakian (2022, `arXiv:2202.01620`; 2023, `arXiv:2311.17594v1`)**, **Choulakian & Allard (2025)**, **Landa, Zhang & Kluger (2022)**, and **Kleverov et al. (2026)** (24 records total; 37 remaining records below).
- **Works verified via publisher/index records and secondary accounts rather than full-PDF inspection:** `benzecri1973ca`, `greenacre1984ca`, `greenacre1987geometric`, `beh2014ca`, `abdi2018ca`, `goodman1974lca`, `gilula1979svd`, `clogg1981mobility`, `gilula1983lci`, `gilula1984cca_lca`, `deleeuw1990lba`, `vanderheijden1992clba`, `vanderark1998graphical`, `vanderark1999thesis`, `vanderark1999identifiability`, `mooijaart1999compositional`, `qi2024lsa_ca`, `fienberg1968geometry`, `fienberg1970twobytwo`, `fienberg1970iterative`, `aitchison2002biplots`, `greenacre2009distributional`, `greenacre2009power`, `greenacre2010logratio`, `pawlowskyglahn2015coda`, `egozcue2015contingency`, `greenacre2018coda`, `gralinska2022apl`, `gralinska2023apl`, `zhao2024cabinet`, `dhillon2001coclustering`, `mao2021mixed`, `jin2024mixedscore`, `qing2026dimmsb`, `mosteller1968association`, `goodman1996reconciliation`, and `choulakian2024prespecified`. Inspect primary PDFs before quoting specific theorem numbers, equation labels, or display conventions verbatim in manuscript prose.
- **Open primary-text checks remaining:** (1) `vanderark1998graphical` (whether both fitted latent simplices are overlaid directly in CA coordinates and which coordinate scalings are used); (2) `goodman1996reconciliation` (exact algorithmic wording of Goodman's Eq. 46 vs. Choulakian's IPF account); (3) `abdi2018ca` and `vanderark1999thesis` (conflicting secondary pagination records for Abdi–Béra 2018 and direct inspection of thesis contents / 2nd-edition stretched-simplex wording).
