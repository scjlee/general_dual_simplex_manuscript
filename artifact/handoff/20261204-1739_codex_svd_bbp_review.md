# Independent review of the SVD / Eckart–Young / "X Analysis" / BBP synthesis and BibTeX

Recipient: Codex reviewer (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, mode `auto-review`, thinking `high`).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md` and `README.md`. The user asked:
> I want to understand the relation between singular value decomposition (SVD), Eckart-Young theorem, Baik–Ben Arous–Péché (BBP) phase transition, and "X analysis" like principal component analysis (PCA), canonical correlation analysis (CCA), linear discriminant analysis (LDA), etc.
> Please focus on:
> 1. what questions are asked and what they want to solve
> 2. what are the mathematical novelty
> 3. what are the implications
> Compile a list of reference and create a bib file for Zotero.

Two files were created:
- `artifact/20261204_svd_eckart_young_bbp_multivariate_analysis.md`
- `artifact/20261204_svd_eckart_young_bbp_multivariate_analysis.bib`

## What to review

Check both files rigorously, read-only:

1. **Mathematical accuracy of every formula and equivalence:**
   - SVD, metric-weighted GSVD vs. quotient GSVD (Van Loan 1976 / Paige & Saunders 1981), Eckart–Young–Mirsky norms & uniqueness, Wedin (1972) perturbation gap.
   - Master table and algebraic reductions for PCA, correlation PCA, CCA, LDA, CA, RDA, PLS-SVD vs. NIPALS PLS, classical MDS / PCoA, and Factor Analysis / PPCA. Specifically verify:
     - LDA $\equiv$ CCA on class indicators ($\lambda_{\text{LDA}} = \rho^2 / (1 - \rho^2)$), and check the exact matrix passed to SVD in the Master Table (especially LDA row: $S_W^{-1/2} S_B^{1/2}$ vs $S_T^{-1/2} \tilde{X}^T P_{Y_{\text{cls}}}$ — check dimensions and scaling!).
     - CA $\equiv$ CCA on category indicators and uncentered CA matrix $D_a^{-1/2} P D_b^{-1/2}$.
     - RDA SVD of $\frac{1}{\sqrt{n}} P_X \tilde{Y}$ vs $S_{XX}^{-1/2} S_{XY}$ (check if they have identical nonzero singular values and right singular vectors!).
     - Marchenko–Pastur bulk edges (including $\gamma > 1$ zero eigenvalues nuance!), Wachter bulk edge $d_+$, BBP threshold ($\theta_c = \sqrt{\gamma}$), outlier limit $\ell(1 + \gamma/(\ell - 1))$, Paul (2007) eigenvector squared cosine $\frac{1 - \gamma/\theta^2}{1 + \gamma/\theta}$.
     - Rectangular additive spiked SVD (Benaych-Georges & Nadakuditi 2012): threshold $x_c = \beta^{1/4}$, outlier $y = \sqrt{(x^2+1)(x^2+\beta)/x^2}$, left/right cosines $c_u^2, c_v^2$.
     - Gavish & Donoho (2014, 2017): Frobenius shrinker $\eta_F^*(y) = \frac{\sqrt{(y^2 - 1 - \beta)^2 - 4\beta}}{y}$ and hard threshold $(4/\sqrt{3})\sigma\sqrt{n}$.
     - Spiked CCA (Bao, Hu, Pan & Zhou 2019; Ma & Yang 2023): threshold $r_c = \sqrt{\frac{c_1 c_2}{(1-c_1)(1-c_2)}}$, outlier $\frac{(r(1-c_1)+c_1)(r(1-c_2)+c_2)}{r}$, and $c_1 + c_2 \to 1$ degeneracy.
     - Touchpoint to Generalized DualSimplex (verify against `README.md`, `artifact/20261130_figure2_math_check.md`, and `artifact/20261202_introduction_literature.md`).
2. **Historical attribution & scope precision:** Check Beltrami/Jordan/Schmidt/Eckart–Young/Mirsky, Pearson/Hotelling/Fisher/Rao/Hirschfeld/Benzécri/Escoufier, BBP/Baik–Silverstein/Paul/Johnstone/Bickel–Levina/Wachter/Bao et al. Flag any overclaim, missing assumption (e.g., Gaussianity, simple spikes, centering degrees of freedom, $c_1 + c_2 < 1$), or conflation.
3. **Bibliographic & BibTeX accuracy:** Spot-check DOIs, authors, years, venues, page ranges, Zotero import cleanliness (`keywords`, `annote`, escaping), and 1-to-1 consistency between the `.md` and `.bib` files.
4. **Completeness & clarity:** Are the three requested lenses (questions asked, mathematical novelty, implications) cleanly answered without major omissions or redundancies?

## Output format

Return directly in your final message:
- **Verdict** (ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, with exact file and line numbers
- **Open questions** (if any)

## Review outcome

Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high thinking; agent `84805ec6-36c8-4999-b4fd-a55e43b99ce0`) returned a verdict of **Major revisions** with 6 high-priority mathematical findings, 3 secondary mathematical/project findings, 3 bibliography/presentation fixes (including De Bie chapter DOI `10.1007/3-540-28247-5_5`, Wegelin UW report URL, and GFM table pipe escaping), and 1 open question on CCA vector alignment. Full response saved verbatim in `artifact/handoff/20261204-1739_codex_svd_bbp_review_response.md`. All findings were addressed in the revised `.md` and `.bib` artifacts. The reviewer agent was archived.
