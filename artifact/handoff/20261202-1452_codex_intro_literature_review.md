# Independent review of the Introduction literature note

Recipient: Codex reviewer (`codex/gpt-6.2-astra`, thinking `high`; based on `profile=Advisor - Codex` with user-requested model override to Astra).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md`, `README.md`, `figure/fig1/caption_notes.md`, and `figure/fig2/caption_notes.md` to confirm the manuscript's scope and mathematical framing. The manuscript focuses on **reference-free (complete / unsupervised) deconvolution**, diagnosing how uniform Sinkhorn scaling in original DualSimplex interacts with measurement noise and generalizing DualSimplex to arbitrary prescribed marginals (unifying uniform Sinkhorn scaling, Expression-marginal Correspondence Analysis, and Landa's bi-whitening).

The user asked to:
1. Focus the Introduction literature note on reference-free deconvolution.
2. Move reference-based methods to an Appendix.
3. Compile a minimal reading list to read first.
4. Send the finished note (`artifact/20261202_introduction_literature.md`) to Astra (high) for independent review.

## What to review

Inspect `artifact/20261202_introduction_literature.md` thoroughly and evaluate:

1. **Minimal reading list (9 core papers):** Is this the sharpest, truly minimal first-read list for drafting the Introduction? Should any paper be dropped, replaced, or promoted from the main list or outside it?
2. **Topic organization and Appendix split:** Does the 5-topic main body plus Appendix cleanly reflect a reference-free deconvolution manuscript? Check edge cases such as physical mixture datasets (Abbas 2009 / GSE11058, Shen-Orr 2010 / GSE19830) and Avila Cobos (2020) being in the Appendix, and whether any reference-based methods remain in the main body (or reference-free methods landed in the Appendix).
3. **Coverage and omissions:** Flag any major missing papers in reference-free deconvolution (transcriptomics, spatial, epigenomics, or NMF/simplex/topic modeling), matrix scaling / correspondence analysis, or heteroskedastic PCA / spectral bi-whitening. Also flag weak, redundant, or low-value entries that clutter the list.
4. **Scientific and bibliographic accuracy:** Check every paper's "Why include" rationale and the 5-paragraph Introduction outline against the manuscript's actual mathematics and scope (`README.md`, Figure 1–2 notes, and the cited package notes in `../general_dual_simplex/.ai/`, read-only). Flag any inaccurate characterization of a paper's method, any overclaim about what generalized DualSimplex reproduces, or any suspicious citation metadata (authors, year, venue, DOI).
5. **Clarity and usability:** Note any structural or wording issues that would hinder drafting the Introduction.

## Output format

Return directly in your final message:
- **Verdict** (e.g., ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, each with `artifact/20261202_introduction_literature.md` line numbers
- **Suggested additions or removals** (if any), with brief justification
- **Open questions** for the author

## Review outcome

Astra (`codex/gpt-6.2-astra`, high thinking; agent `2897a1be-67ba-4223-b4f4-8926e67525b1`) returned a verdict of **Major revisions before drafting** with 9 prioritized findings, a tightened 6-paper minimal reading list, 3 recommended additions (`Kluger et al. 2003`, `Rothblum & Schneider 1989`, `Schwartz & Shackney 2010`), and 3 open questions for the author. Full response saved verbatim in `artifact/handoff/20261202-1452_codex_intro_literature_review_response.md`. All findings were addressed in `artifact/20261202_introduction_literature.md`. The reviewer agent was archived.
