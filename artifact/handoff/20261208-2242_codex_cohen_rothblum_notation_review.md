# Independent review of Cohen & Rothblum (1993) PDF correction and stated-notation distinctions

Recipient: Codex reviewer (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, mode `auto-review`, thinking `high`).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md` (including the newly added 2026-12-08 house rule) and `README.md`. The user uploaded the full PDF of Cohen & Rothblum (1993) at `/home/paseo/.paseo/uploads/upload_8da20970-8fa3-4770-b060-19853f658190/Cohen and Rothblum - 1993 - Nonnegative ranks, decompositions, and factorizations of nonnegative matrices.pdf` and pointed out that Cohen & Rothblum do not write a tri-factorization.

After inspecting the full PDF, we revised:
- `artifact/20261208_dual_simplex_trifactorization_literature.md`
- `artifact/20261208_dual_simplex_trifactorization_literature.bib`
- `AGENTS.md` (added dated house rule `2026-12-08`)

## What to review

Check the revised `.md` and `.bib` files rigorously, read-only:

1. **Cohen & Rothblum (1993) accuracy against the uploaded PDF:**
   - Verify our citations of Lemma 2.1 (p. 151), Lemma 2.8 (p. 154), Theorem 3.1 and proof (pp. 155–156), Theorem 3.2 (p. 156), the Inscribing-Polytope Problem (pp. 156–157), and Section 6, Eq. (6.1) (pp. 164–165, citing Suppes & Zanotti 1981).
   - Verify that no claim of a three-matrix product or "polyhedral-cone geometry" remains attributed to Cohen & Rothblum (1993) in either `.md` or `.bib`.
2. **Stated notation vs. equivalent rewrite across all rows and topics:**
   - Check the revised 4-way distinction in the comparison table ("Explicit 3-matrix product" vs. "Equivalent scalar / rank-1 sum" vs. "Algebraically convertible" vs. "Structurally distinct").
   - Specifically verify whether **Ding, Li & Peng (2008)** literally writes the three-matrix normalized product $\widetilde{C} S \widetilde{H}^\top$ (or check their exact letter names in the paper!) and whether any other entry still labels an uninspected paper's notation as "explicit" or assigns a literal equation not verified in the primary text.
   - Check Topic 1 (de Leeuw & van der Heijden 1991, van der Heijden et al. 1992, van der Ark et al. 1999), Topic 2 (Hofmann 1999/2001, Gaussier & Goutte 2005, Ding et al. 2008, Shashanka et al. 2008), and Topic 3 (Carlini & Rapallo 2010) for consistency between `.md` and `.bib`.
3. **Formatting and consistency:**
   - Confirm `.md` and `.bib` annotations match, Pandoc parses all 38 records cleanly, and the Scope & Verification note accurately reflects what was inspected directly.

## Output format

Return directly in your final message:
- **Verdict** (ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, with exact file and line numbers
- **Open questions** (if any)

## Review outcome

Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high thinking; agent `d8e055db-2115-4df6-a1a2-ff896b1f88c0`) returned a verdict of **Major revisions** with 5 prioritized findings: (1) credit the verified explicit stochastic–diagonal–stochastic three-matrix products in Hofmann (1999 §4.3; 2001 p. 184), Gaussier & Goutte (2005 §2, p. 601: $(WA^{-1})(AB)(B^{-1}H)$), Shashanka et al. (2008: scalar sum Eq. 2 and $P=WSG$ Eq. 3), and Qi et al. (`arXiv:2512.22282v2`, Sep 2026, Eq. 5: $\Psi = A\Theta B$); (2) cite Ding, Li & Peng (2008) §4 Eqs. 11–13 for $CH^\top = \widetilde{C} S \widetilde{H}^\top$ ($S = D_C D_H$, frequency table scaled to unit mass) and Eq. 8 (not Eq. 9) for the $\delta_{ij}^2/(2F_{ij})$ Taylor term on observed normalized frequencies $F_{ij}$; (3) narrow Cohen & Rothblum's wording so it does not contradict Lemma 2.8 ($B = DAE$), attribute $z_k, x^{(k)}, y^{(k)}$ specifically to Eq. 6.1 (p. 164; converse p. 165) and $\beta_t, v'^t, u'^t$ to Theorem 3.1's proof (pp. 155–156), and name Gillis & Glineur (2012) as the polarity source in the Topic 3 table row; (4) distinguish source equations from survey notation across de Leeuw & van der Heijden (1991, Thomas's entrywise nonnegative matrix of ordinary rank 3), van der Heijden et al. (1992, label scalar equation as survey notation), Carlini & Rapallo (2010, preprint Eq. 3 expanded sum; minimal parameterizations for rank $\le 2$), Sawall et al. (2017 Eq. 2 uses $U,\Sigma,V$ without $k$ subscripts), Duan et al. (2019 Eq. 2: $P = UV^\top$), Ke & Wang (2024: $\mathbb{E}[D] = AW$), and Kleverov et al. (2026 Eq. 8 prints projected $\Omega DX$; label unprojected $V_{\text{ss}}^\infty = \widetilde{W}D\widetilde{H}$ as project notation); and (5) update the verification record. Full response saved verbatim in `artifact/handoff/20261208-2242_codex_cohen_rothblum_notation_review_response.md`. All findings were addressed in the revised `.md` and `.bib` files; the reviewer agent was archived.
