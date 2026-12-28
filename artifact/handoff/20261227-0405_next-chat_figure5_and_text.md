# Handoff: Figures 1–5, mainly Figure 5 (TCGA head and neck cancer)

Chat of 2026-12-26 to 2026-12-27. Written by the Lead for a new chat. Unless noted, paths in "Results" are in `artifact/20261224_fig5_tcga_hnsc/`.

## State

- **Commits on `main`, local, not pushed:** `e03c55f` (Figure 5), `9cf77e0` (sums comparison, Figure 4, captions 3–5) and the commit that adds this file.
- **In that last commit, not reviewed by another model:** `figure/fig1/caption.md` (294 words, was 529), one sentence on Uniform sums in `text/result/figure5_TCGA_draft.md`, `todo.md`, `artifact/decisions.md`, the response of the last review, this file.
- **Still uncommitted, older than this round:** artwork and code of Figures 1–3, `AGENTS.md`, many files in `artifact/` and `analysis/`. Do not mix them into other commits without asking.
- No agent and no fit is running.

## Story

1. Uniform scaling puts most variance into noisy low-expression features under normal and count noise (simulation).
2. GDS keeps the linked simplices for other row and column sums.
3. Expression and Landa sums avoid most of the error; under multiplicative noise Uniform is slightly better.
4. With Expression sums, GDS gives the map of correspondence analysis and adds corners.
5. In 502 TCGA head and neck tumors, GDS finds stromal, immune and malignant programs, checked in single cells and CPTAC.

Last review (gpt-6.3-astra, gemini-4-neon, 2026-12-27): the story works; Figure 2 ready, 1, 3, 4 and 5 minor changes. `artifact/handoff/20261227-0345_committee_fig1-5_story_round2_response.md`.

## Figure 5: what is settled

- Main fit: linear TPM, Expression sums, k = 12, 13,943 genes, `out/261226_TCGA-HNSC_k-9-13/fits/12_0_1_{1:8}.rds`; report `261226_TCGA-HNSC_k-9-13.Rmd`. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`.
- Corners 1–12: basal edge, HPV-associated, keratinizing, technical, immune (IFN-γ), S100A7, fibroblast, NRF2, late epidermal, gland/airway, mucosal, muscle.
- The user chose: this layout, selected readouts in 5B and 5E (the caption says so), colors scaled per row in 5C, all readouts in the supplement, no new fits, no AUCell.
- Master: `figure/fig5/figure5.svg`; how to refresh single groups: `figure/fig5/README.md`.

## Results to state correctly

- **Uniform against Expression** (same 13,934 genes, k = 12, `47_sums_comparison.R`, `sums_*.csv`): Uniform follows 6 of 15 tumor measurements more closely, Expression 1 (NRF2 mutations). HPV in single cells: AUC 0.96 Expression, 0.78 Uniform (6 HPV+ patients). NSD1 mutations in CPTAC: 0.64 and 0.72 (10 mutated tumors). Only Expression has a reproducible mucosal corner, only Uniform a corner tied to NSD1 mutations and hypomethylation. Never write that Expression is better on real tumors.
- **Choice of k:** k = 12 was chosen after inspecting fits; no k met all preset criteria; 3 of 8 starts agree with the best fit.
- **Stability:** 11 of 12 corners were found in both halves in 5 of 5 splits, gland/airway in none. Genes were filtered on the full cohort.
- **HPV corner:** AUC 0.90 in TCGA. It also tracks proliferation in HPV-negative tumors (ρ = 0.40), so it is not specific to HPV.
- **Not blind:** CPTAC and the single-cell data were used with earlier fits.
- Sources and limits for every number: comment at the end of `text/result/figure5_TCGA_draft.md`.

## Open, in suggested order

1. Methods for Figure 5: input, gene filters, fit, choice of k, splits, marker score, reference-based deconvolution, statistics. Facts are in the comment of the Figure 5 text; target `text/method/method.md`, which has open errors of its own (`todo.md`, "Methods").
2. Supplementary Figures X (all readouts) and Y (TCGA against CPTAC corners): drafts are `figure5_supp_readouts.png` and `corner_correlation_tcga_cptac.png` in `out/20261226_fig5_draft/`, which is not in Git. Build editable versions and number them.
3. Discussion: how to choose sums and k for new data (`todo.md`, "Discussion").
4. Two titles in Figure 3 (lower plot of A, and B) say Z for unscaled data (`todo.md`).
5. `text/result/figure1.md`: open fixes in `todo.md`. Keep in agreement with the new caption.
6. Figure 4: check the counts, and what one count means, in the original publication; new letters for the singular vectors (user deferred it).
7. Author's approval of captions 1, 3, 4 and 5 (each in `figure/figN/caption.md`). Caption 3 then replaces the stub in `figure/figures.md`.

Separate project: TCGA breast cancer, starting prompt in `artifact/handoff/20261226-2251_astra_tcga-brca_start.md`.

## Working rules learned here

- The user reads on a phone: short, result first, plain English, no invented labels.
- No new fits or split tests unless asked. More than 10 minutes for one fit is not worth it. At most 4 processes in this chat; check the load first.
- Every new fit report shows simplex plots and UMAPs.
- "Share" always means: negatives set to 0, rescaled to sum to 1 per tumor.
- Ask before changing claims. Tell the user when a new result contradicts an earlier message.
- Tables with one row per tumor stay out of Git, except `figure/fig5/data/A_tumors.csv` and `D_tumors.csv`, which the user approved. The scripts and notes in Git mention two public CPTAC codes; the Lead suggested leaving them, and the user has not objected.
- Commit only when asked, files by name, never push without asking.

## Starting prompt

> Read `AGENTS.md`, `README.md` and `artifact/handoff/20261227-0405_next-chat_figure5_and_text.md`. Then open the PNGs of Figures 1–5 and read their captions, `text/result/figure5_TCGA_draft.md` with its comment, and `text/method/method.md`. Check the handoff against `git status` and `todo.md`, and tell me about any mismatch.
>
> We continue with the Methods for Figure 5. First give me a short outline: the sections, what each will say, and which facts are missing or uncertain, each with its source file. Do not edit, fit or commit anything until I approve the outline.
