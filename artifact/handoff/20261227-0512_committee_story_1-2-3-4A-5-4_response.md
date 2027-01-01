# Response: the story in the order 1, 2, 3, 4A, 5, 4

Reviewers: gpt-6.3-astra (medium, agent `a6d1c05b`) and gemini-4-neon (xhigh, agent `1cd99197`), 2026-12-27, fresh agents, one round. Both opened all six figures before captions. Summary and checks by the Lead (Claude Opus 5.6), not verbatim. No figure, caption or text was changed.

| | Astra | Neon |
|---|---|---|
| 1→2, 2→3 | smooth | smooth |
| 3→4A | small jump | small jump |
| 4A→5 | break | break |
| 5→4 | break | break |
| Preferred order | 1, 2, 3, 4, 4A, 5 | 1, 2, 4, 3, 4A, 5 |
| 4A | strengthens | strengthens, but exposes that filtered Uniform is as good |
| Ready | 1, 2 | 1, 3 |
| Journal | specialist methods journal | Genome Biology, PLOS Computational Biology or Bioinformatics |

**Agreed.** Do not end with correspondence analysis (CA); end with tumors. Keep DREAM in the main paper. Caption and text of CA ("the scaling followed from here on", "the tumor data that follow") break in the last position.

**Disagreed.** Position of CA. Astra: after the simulations, as the reason for Expression sums. Neon: directly after Figure 2, so that simulations, mixtures and tumors stay together. Each names the other's advantage as the best argument against its own choice.

**Must fix (text or caption)**

- Results text for 4A, with the cancer underestimate, the weak gain from removing abundant genes and the agreement of starts.
- Bridges 3→4A and 4A→5; gene filters of the tumor analysis in the Results.
- Figure 5: say that Uniform also finds interpretable programs (Astra); link the good result of Uniform to 4A (Neon).
- Neon: "balanced components" cannot be the reason why Expression and Landa coincide, because they also coincide in DREAM, where cancer dominates DS1 and DS2.

**Checked by the Lead**

- Neon's bridge "after low-expression filtering Uniform and Expression sums reach similar accuracy" is wrong. Without rare genes Uniform is better (median error 0.32 against 0.41; mean difference 0.09, 95% interval 0.04 to 0.14; `artifact/20261225_fig5_dream/contrasts.csv`). They are close only after both filters (0.31 and 0.33).
- Astra's bridge "after filtering both expression extremes" must not suggest that the tumor data were filtered in this way. The tumor analysis removed rare genes, but not the 400 most abundant ones (`artifact/20261226_gene-filters_dream-and-tcga.md`). By Figure 4A this setting favors Uniform, which is consistent with Uniform following 6 of 15 tumor measurements more closely.
- "Balanced": the pilot agrees with Neon. Unequal abundance alone hardly separates the two scalings; unequal RNA content does more (`artifact/20261223_expression_landa_unbalanced.md`).

**Strongest objections.** Astra: too little guidance on sensitivity to scaling and filtering when the truth is unknown. Neon: basic filtering already fixes the problem that the generalization solves.
