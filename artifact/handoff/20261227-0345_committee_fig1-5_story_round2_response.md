# Response: story of Figures 1–5 after revision

Reviewers: gpt-6.3-astra (medium) and gemini-4-neon (xhigh), 2026-12-27, fresh agents, same brief. Both opened all five figures before the captions. Summary by the Lead; findings checked against code and data.

**Story.** Both: it works. 1→2 and 2→3 smooth, 3→4 and 4→5 a small jump (4→5 was a break before). Figure 2 ready; 1, 3, 4 and 5 minor changes.

**Comparison of sums.** Both: code correct, table matches its output. Both: the text named only the corner unique to Expression.

Fixed

- Text 5: comparison rewritten and moved after the choice of k; names NSD1, both unmatched corners and the limits.
- Supplementary Table 1b: TCGA HPV row marked as not independent; CPTAC test of NSD1 mutations added (AUC 0.64 Expression, 0.72 Uniform; stored fits, added after the results were known); share and weight definitions.
- Caption 3: title, unscaled data in B, pooled bins, normalization, vertical lines. Caption 4: neutral wording of counts, weighting in C, contradiction between D and E on Alternating and Official. Caption 5: HPV row in C, samples and patients in D.

Open, for the author (answered the same day: caption 1 shortened and corrected; sentence on Uniform added to text 5; the Figure 3 titles and the Discussion are in `todo.md`)

- Caption 1: 529 words; the parenthesis on the squared Frobenius norm in D holds only for the marginal-weighted matrix.
- Figure 3A (bottom) and 3B: the title says Z, but the first facet is the unscaled matrix.
- Whether to state that the failure of Uniform scaling in Figures 1 and 3 was not seen on these tumors.
- Discussion: how to choose sums and k for new data.

Not adopted

- Neon's reason why Uniform did well (mostly multiplicative variance after filtering): not tested.
- Neon's quoted NSD1 AUC of 0.65 and 0.73 use shares with negative estimates; with the rule of Table 1b they are 0.64 and 0.72.

Strongest objections. Astra: no rule for choosing sums and rank without looking at the desired associations. Neon: Uniform stays competitive on the only real cohort, so a rescue of a real failure is not shown.
