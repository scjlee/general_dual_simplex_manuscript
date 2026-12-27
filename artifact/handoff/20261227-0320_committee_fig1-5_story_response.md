# Committee response: story of Figures 1–5, figures first

Brief: `20261227-0320_committee_fig1-5_story.md`. Reviewers: GPT-6.3 Astra (medium, agent `3ef10ae6`) and Gemini 4 Neon (xhigh, agent `e4ee1d42`), new, independent, one round. Lead's summary; nothing has been changed yet.

| | Astra | Neon |
|---|---|---|
| 1→2 | smooth | smooth |
| 2→3 | smooth | small jump (Landa not defined) |
| 3→4 | smooth | small jump (why household tasks, why Landa is dropped) |
| 4→5 | **break** | **break** |
| Confidence, Figures 1–5 | high, high, high, high, medium | high, high, medium, high, medium |
| Verdict, Figures 1–5 | minor, ready, minor, ready, major | ready, ready, minor, minor, major |

- 4→5: the figure does not name GDS, Expression sums or k = 12, nor the UMAP input. Solved by the caption (both).
- Strongest objection of both: no figure shows that another choice of sums than Uniform helps on real tumors.
- Figure 3, Landa: solved by the text only; the caption is a stub and calls Z "standardized", the figure "marginal-weighted".
- Figure 4: no caption. In 4C the sum to k equals Z only if k is the rank of Z (already noted in `figure/fig4/README.md`).

Checked by the Lead

- 5C against 5D (Neon): valid. Malignant cells average 0.010 in HPV+ and −0.018 in HPV− samples, so the pooled mean is near zero (`figure/fig5/data/C_malignant.csv`). The caption sentence "rows near zero carry little signal" misleads for this row.
- Red marks both the HPV-associated corner and HPV+ tumors (`render_plots.R`): valid.
- A comparison of sums exists from stored fits and earlier reviews (`20261226_committee_fig5_sums_response.md`): Uniform and Expression at k = 12 and 13 find mostly the same programs and neither is better overall. Limit: the gene filters kept slightly different genes for the two sums. **Superseded the same day** by `artifact/20261224_fig5_tcga_hnsc/47_sums_comparison.R` on common genes: Uniform follows 6 of 15 tumor measurements more closely, Expression 1; only Expression resolves a reproducible mucosal corner.
