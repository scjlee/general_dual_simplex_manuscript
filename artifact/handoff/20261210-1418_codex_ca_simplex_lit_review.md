# Independent review of the Correspondence Analysis & simplex geometry literature survey

Recipient: Codex reviewer (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, mode `auto-review`, thinking `high`).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md` and `README.md` (note the 2026-12-10 notation standardization in `README.md`: $(\mathbf{r}, \mathbf{c})$ for marginals and $(\mathbf{a}, \mathbf{b})$ for scaling factors). The user asked to explore literature connecting simplex geometry and correspondence analysis starting from our three existing `literature.md` files, and then confirmed creating one `.md` guide + one `.bib` file covering all six CA–simplex threads plus the adjacent Sinkhorn / prescribed-marginal CA literature, with a primary starter reading list.

Two files were created:
- `artifact/20261210_correspondence_analysis_simplex_literature.md`
- `artifact/20261210_correspondence_analysis_simplex_literature.bib`

## What to review

Check both files rigorously, read-only:

1. **Mathematical accuracy and alignment with canonical `README.md` notation:**
   - Check the executive synthesis equations ($\widetilde{V} = D_a V D_b = \widetilde{W} M \widetilde{H}$, $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^\top \Sigma R$, $\Phi = S_{1..k,\ast}D_r^{-1/2}$, $\Psi = R_{1..k,\ast}D_c^{-1/2}$, $\Omega M X = \Sigma_{1..k,1..k}$) and the algebraic SCORE-ratio observation ($\Phi_{2..k,\ast} = S_{2..k,\ast} / S_{1,\ast}$ when $S_{1,\ast} = (\sqrt{\mathbf{r}})^\top$ under connected support).
   - Check every mathematical and methodological claim across Topics 1–7 and the comparison table, respecting the 2026-12-08 house rule (distinguish stated paper notation/methods from algebraically equivalent rewrites, and do not overclaim uninspected primary texts):
     - **Topic 1 (Ambient CA simplex):** Benzécri (1973), Greenacre (1984, 2017), Beh & Lombardo (2014), Abdi & Béra (2018).
     - **Topic 2 (Low-rank $k$-simplex in LCA / LBA ↔ CA):** consistency with `artifact/20261208_dual_simplex_trifactorization_literature.md`, plus newly added `vanderark1999thesis`, `mooijaart1999compositional`, `qi2024lsa_ca`, `qi2026mavnmf`.
     - **Topic 3 (Compositional / simplicial geometry vs. CA):** Fienberg (1968, 1970), Fienberg & Gilbert (1970), Aitchison & Greenacre (2002), Greenacre & Lewi (2009), Greenacre (2009, 2010, 2018), Pawlowsky-Glahn et al. (2015), Egozcue et al. (2015), Nakamura et al. (2026).
     - **Topic 4 (Single-cell directional CA):** Gralinska et al. (2022), Gralinska & Vingron (2023), Hsu & Culhane (2023), Zhao et al. (2024), Kohl & Vingron (2026, `CAdir`). Verify exact geometric claims about simplex / directions in CA space!
     - **Topic 5 (Spectral mixed-membership & bipartite networks):** Dhillon (2001), Kluger et al. (2003), Rohe, Qin & Yu (2016), Duan et al. (2019), Mao et al. (2021), Qing (2023), Jin, Ke & Luo (2024), Ke & Wang (2024), Qing & Wang (2024, 2026). Verify what matrix each method SVDs/eigendecomposes (adjacency vs. regularized Laplacian) and whether simplex/cone claims match the papers!
     - **Topic 6 (Information-theoretic PICs):** du Pin Calmon et al. (2017).
     - **Topic 7 (Prescribed-marginal / Sinkhorn CA):** Sinkhorn (1964), Benzécri (1983), Rothblum & Schneider (1989), Goodman (1996, `mfCA`), Choulakian (2022, 2023), Choulakian & Mahdi (2024), Choulakian & Allard (2025), Landa et al. (2022), Kleverov et al. (2026). Especially verify how Goodman (1996) and Choulakian (2022–2025) distinguish Sinkhorn/IPF scaling of the table vs. changing CA metric weights!

2. **Bibliographic & BibTeX verification:**
   - Verify authors, titles, venues, years, volumes, issues, pages/article IDs, ISBNs, DOIs, arXiv IDs, and URLs for all 35 new records (and consistency of the 23 reused keys with `20261202`, `20261204`, `20261208`).
   - Check especially: `abdi2018ca`, `qi2026mavnmf`, `nakamura2026simplicial`, `zhao2024cabinet`, `kohl2026cadir`, `qing2023didcmm`, `qing2024bimmdf`, `qing2026dimmsb`, `benzecri1983marges`, `goodman1996reconciliation`, `choulakian2024prespecified`, `choulakian2025scaleinvariant`.
   - Verify 1-to-1 match between `.md` and `.bib`, `first-read` tag alignment (6 entries), BibTeX syntax/Zotero cleanliness, and Markdown rendering.

3. **Coverage & starter reading list:**
   - Flag any major missing paper connecting simplex geometry and Correspondence Analysis (or prescribed-marginal/Sinkhorn CA), and evaluate whether the 6-paper `first-read` list is well balanced.

## Output format

Return directly in your final message:
- **Verdict** (ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, with exact file and line numbers
- **Open questions** (if any)

## Review outcome

Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high thinking; agent `cef0559d-fe87-4774-b72a-84aefb671230`) returned a verdict of **Major revisions before manuscript use** with 8 prioritized findings: (1) separate the algebraic identity from the estimator and novelty claim (explicitly state full ordinary rank, qualify disconnected support, and frame the contribution being evaluated as a coupled estimator across feasible scalings plus noise-based target selection); (2) distinguish adjusting the table (via IPF/Sinkhorn or least squares) before ordinary CA from changing CA metric weights, attribute Goodman's Eq. 46 IPF reconstruction via Choulakian (2022, §4), pin `2311.17594v1`, and report all three sparsity-regime routes in Choulakian & Allard (2025); (3) separate directional CA (`CAdir`) from low-rank latent-simplex models and distinguish full-space ambient CA vertices from projected images in reduced asymmetric maps; (4) split Topic 5 by matrix, coordinate normalization, and population geometry (`Dhillon`/`Kluger`/`Rohe` co-clustering vs. raw-adjacency `Mao`/`DiMSC`/`BiMMDF`/`DiMMSB` and SCORE-ratio `Mixed-SCORE`/`Topic-SCORE`, plus `Duan` stationary joint law); (5) correct Greenacre (2009, 2010) unweighted vs. weighted log-ratio limits, Greenacre & Lewi (2009) reconciliation weighting, Nakamura et al. (2026) skewness-departure orthogonality, and Calmon et al. (2017) PIC definition; (6) fix five confirmed metadata errors (`fienberg1968geometry` DOI ending `1177698242`, `greenacre2009power` DOI `10.1016/j.csda.2008.09.001`, `zhao2024cabinet` author names, `qing2026dimmsb` volume `751`, and `choulakian2024prespecified` title `Pre-Specified`); (7) tighten secondary attributions (`qi2024lsa_ca`, `qi2026mavnmf`, `kluger2003spectral`, `greenacre2018coda`, `sinkhorn1964`, `benzecri1983marges` Numdam link, `landa2022biwhitening` `Q` definition); and (8) correct the reused-record verification wording and add `greenacre1987geometric`, `mosteller1968association`, and `madre1980ajustement`. Full response saved verbatim in `artifact/handoff/20261210-1418_codex_ca_simplex_lit_review_response.md`. All findings were addressed in the revised `.md` and `.bib` files; the reviewer agent was archived.
