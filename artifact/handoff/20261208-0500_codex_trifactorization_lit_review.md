# Independent review of the $\widetilde{V} = \widetilde{W} M \widetilde{H}$ tri-factorization and dual-simplex literature survey

Recipient: Codex reviewer (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, mode `auto-review`, thinking `high`).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md` and `README.md`. The user asked:
> Besides Kleverov 2026, is there any literature discuss factorization of a non-negative matrix that is similar to (or the same as) our dual simplex form "V = W_tilde M H_tilde"?
> Summarize into a separate md file and create the corresponding .bib file. As before, give me a small "first-read" paper list.

Two files were created:
- `artifact/20261208_dual_simplex_trifactorization_literature.md`
- `artifact/20261208_dual_simplex_trifactorization_literature.bib`

## What to review

Check both files rigorously, read-only:

1. **Mathematical accuracy and alignment with our project notation:**
   - Check the executive anatomy of $\widetilde{V} = \widetilde{W} M \widetilde{H}$, marginal identities, barycentric profile equations ($V_{\text{fs}} = \widetilde{W} B_{\text{fs}}$, $V_{\text{ss}} = B_{\text{ss}} \widetilde{H}$), GSVD projection ($Z = D_a^{-1/2}\widetilde{V}D_b^{-1/2}$), and link $\Omega M X = \Sigma_{1..k,1..k}$ against `README.md` and `artifact/20261130_figure2_math_check.md`.
   - Check the mathematical claims for every lineage in the comparison table and Topics 1–6:
     - Topic 1 (LCA, LBA, and CA bridge: Goodman 1974; Gilula 1979, 1983, 1984; Clogg 1981; de Leeuw, van der Heijden & Verboon 1990; de Leeuw & van der Heijden 1991; van der Heijden, Mooijaart & de Leeuw 1992; van der Ark & van der Heijden 1998; van der Heijden, Gilula & van der Ark 1999; van der Ark, van der Heijden & Sikkel 1999). Are the exact model equations, equivalences, and claims about row/column simplices in CA space accurately stated without overclaiming?
     - Topic 2 (pLSA/pLSI, PLCA, KL-NMF equivalence: Hofmann 1999, 2001; Gaussier & Goutte 2005; Ding, Li & Peng 2008; Shashanka, Raj & Smaragdis 2008). Verify exact scope of the equivalence and parameterizations.
     - Topic 3 (Nonnegative rank & probability matrix factorizations: Cohen & Rothblum 1993; Finesso & Spreij 2006; Vavasis 2009; Gillis & Glineur 2012). Verify exact statements of nonnegative rank / nested polytope / intermediate simplex results.
     - Topic 4 (Chemometrics SMCR, receptor duality, dual Borgen plots: Lawton & Sylvestre 1971; Borgen & Kowalski 1985; Henry 2005; Rajkó 2006; Sawall et al. 2017, 2018). Verify how $D = (U_k T^{-1})(T \Sigma_k V_k^\top)$ and dual Borgen plots work and whether the comparison to $\Omega M X = \Sigma_{1..k,1..k}$ is accurate and properly qualified.
     - Topic 5 (Look-alikes: Ding et al. 2006 NMTF; Abdolali, Barbarino & Gillis 2024 DSVM; Duan, Ke & Wang 2019 Markov state aggregation; Ke & Wang 2024 Topic-SCORE). Verify each distinction is accurate (especially Duan, Ke & Wang 2019's exact factorization and anchor-state assumptions, and Abdolali et al. 2024's polar-simplex formulation).
     - Topic 6 (Kleverov et al. 2026, Zaitsev et al. 2019, Rothblum & Schneider 1989, Greenacre 2017, Landa, Zhang & Kluger 2022). Check consistency with `artifact/20261202_introduction_literature.md` and `artifact/20261130_figure2_math_check.md`. Especially check whether Kleverov et al. (2026)'s own scaling/factorization is described accurately!
2. **Bibliographic & BibTeX verification:**
   - Verify authors (especially Sawall et al. 2017 and 2018, Duan et al. 2019, van der Ark & van der Heijden 1998, Shashanka et al. 2008), titles, venues, volumes, issues, page ranges/article IDs, DOIs, and URLs against primary publisher/indexed records.
   - Check 1-to-1 match between `.md` and `.bib`, `first-read` tag alignment, BibTeX syntax / Zotero import cleanliness (`keywords`, `annote`, diacritics/escaping), and Markdown/Pandoc table rendering.
3. **Missing major literature or scope gaps:**
   - Flag any major omission where a nonnegative matrix is factored in the exact form $\widetilde{V} = \widetilde{W} M \widetilde{H}$ (stochastic outer factors + diagonal middle matrix) or with coupled dual simplices, and assess whether the 6-paper `first-read` list is well chosen.

## Output format

Return directly in your final message:
- **Verdict** (ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, with exact file and line numbers
- **Open questions** (if any)

## Review outcome

Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high thinking; agent `e5d7d49f-3ca6-414b-8da9-aaae6777bb54`) returned a verdict of **Major revisions** with 6 prioritized findings: (1) add the same-table condition and ordinary-vs-nonnegative rank distinction for the CA–LCA bridge (including de Leeuw & van der Heijden's 1991 correction of Gilula 1979, the JCA-of-fitted-bivariate-margins scope of van der Heijden et al. 1999, and qualifying the 1998 chapter's displays); (2) state the exact rectangular Sinkhorn normalization ($V_{\text{ss}}^\infty = m\widetilde{V}$, $V_{\text{fs}}^\infty = n\widetilde{V}$, $M = D/m$) and distinguish Kleverov's minimal single-vertex-matrix $k(k-1)$ formulation from its main block-wise solver; (3) make the comparison table's algebraic-match criterion consistent across explicit vs. algebraically convertible vs. structurally distinct models, and tighten the Sawall, Henry, Duan, Ke–Wang, NMTF, and Abdolali accounts; (4) correct three DOIs (`deleeuw1990lba` → `10.1111/j.1467-9574.1990.tb01268.x`, `vanderheijden1992clba` → `10.2307/270999`, `rajko2006duality` → `10.1002/cem.999`); (5) tighten the generalized KL-divergence, observed-count $\chi^2$, Vavasis rank-equality, and Gillis–Glineur Restricted NMF statements; and (6) add Qi, van der Heijden & Prins (2025, `arXiv:2512.22282`, moved to #1 in `first-read`), Carlini & Rapallo (2010), and Kluger et al. (2003), plus carry over the Landa correspondence conditions. Full response saved verbatim in `artifact/handoff/20261208-0500_codex_trifactorization_lit_review_response.md`. All findings were addressed in the revised `.md` and `.bib` files; the reviewer agent was archived.
