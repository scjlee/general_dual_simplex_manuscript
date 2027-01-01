# Committee response: descriptive titles for Figure 2A and 2B

- **Request:** `artifact/handoff/20261228-0530_committee_fig2AB_titles.md`. Pair P was the author's proposal and pair Q the Lead's; the reviewers were not told.
- **Reviewers (fresh, both archived, outputs read in full):** Codex GPT-6.3-Astra (`73d1ca8f-8112-4e20-ba08-d773f54de54a`) and Gemini 4 Neon (`f1dd5fa0-e7a7-40ea-91c2-bd800e3569d6`). Lead: Claude Opus 5.6.
- **Images:** `out/20261228_fig2AB_title_committee/` (ignored scratch). Both state that they opened all five.
- **Rounds:** one of two allowed. No material disagreement remained.

## Agreed

1. Between the pairs, Q for both panels.
2. P-2A: "weights" could mean multipliers, marginal weights or variance shares; "affect" is vague and makes a claim.
3. P-2B: "procedure" covers the whole method and overlaps with 2E, while 2B stops at the projection bases. The name is spelled "DualSimplex".
4. Q-2A mixes an operation ("scaling") with its target ("marginals").
5. 2D should be descriptive too: "recognizable" is subjective.
6. The grey note should say that noise can dominate, not that variance shifts.

## Not agreed (minor)

| Topic | Astra | Neon |
|---|---|---|
| 2A | "Choosing row and column marginals for scaling" | Q; alternatives "From uniform to any feasible marginals" and "Choosing row and column marginals" |
| 2D | "Feature and sample simplices under different scalings" | "Feature and sample simplices across marginal choices" |
| Grey note | "Noise in low-expression features can dominate variance (Fig. 1F)" | "Low-expression noise can dominate variance (Fig. 1F)" |
| 2C | Unchanged | Capitalize "Generalized" |

## Lead synthesis

- A "Choosing row and column marginals"; B "Scaling and marginal-weighted SVD"; C unchanged (sentence case); D Astra's; E unchanged; grey note Neon's (Astra's is too wide).

Limits: two AI reviewers, not human readers.

Status: awaiting the author's choice. No figure, caption or manuscript file changed; `preview.png` is in the image folder.
