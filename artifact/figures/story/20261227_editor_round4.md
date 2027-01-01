# Editor round 4 (Neon, fresh agent) and comparison of all four rounds

**Order judged:** 1, 2, 4, 3, 4A, 5 (your figure names), the version changed after round 3.
**Result:** the editor moves correspondence analysis (your Figure 4) to the supplement. **New order: 1, 2, 3, 4A, 5.** This is the same order as after Astra (round 2).

## Where does Figure 4 work best? (Neon's ranking)

1. Supplement, with its equation explained at Figure 2
2. Directly after Figure 2
3. Last figure: feels like "stepping down from 502 tumors to a 13×4 tutorial"
4. Before the tumors

To work as the ending, Neon says it needs a new role: "GDS adds simplex corners to correspondence analysis for any count table". Figure 2 would mention the link only briefly, panels A–B would shrink, and C–E would lead.

## Verdict

- *Nature Methods*, *Nature Communications*: decline.
- *Genome Biology* or *PLOS Computational Biology*: send to review after the restructuring.

## Transitions in the order judged

| Step | Verdict | Reason |
|---|---|---|
| 1 → 2 | works | the failure raises the question |
| 2 → 4 | weak | the household-tasks tutorial stops the momentum |
| 4 → 3 | breaks | from household tasks back to simulated noise |
| 3 → 4A | works | tests the choice of sums on real mixtures |
| 4A → 5 | weak | Uniform is best after the rare-gene filter, but four tumor panels show only Expression |

## What I changed (on copies only)

| Suggestion | Done |
|---|---|
| Correspondence analysis to the supplement | yes, Supplementary Figure 1 |
| Its equation in Figure 2 | in the caption of B only; no space in the drawing |
| Figure 2: say that the link is exact only for exact mixtures | yes, title and panel D |
| Simulations: show Homoskedastic and QVF | yes, in A–C instead of Landa; Landa stays in D–E |
| Mixtures: simplify | yes, Landa only in D |
| Tumors: compare Uniform and Expression early | yes, now panel B, with the corner behind each value |
| Tumors: say that solver variability is included | yes, heading and caption |
| Tumors: fewer Expression-only panels | partly: cell types moved to the supplement, HPV status kept |

## Checks

- One suspected contradiction is none: 3 of 8 random starts agree for the main tumor fit, 4 (Expression) and 5 (Uniform) of 8 for the two compared fits. The caption now says so.
- The solver objection is partly answered by existing data: the mucosal corner (Expression) and the *NR5A1* corner (Uniform) each returned in 5 of 5 half splits, and the difference between the sums held in all 10 halves (`artifact/20261224_fig5_tcga_hnsc/common_splits_parts.csv`).
- No new fits. The baseline copies are unchanged (24 of 24 checksums).
- **No agent has judged this final version.**

## Strongest objection

After the usual rare-gene filter, Uniform is as good or better in the mixtures and follows 6 of the 7 tumor measurements that differ. Without a rule for choosing sums, GDS explains filtering but does not look necessary.

## All four rounds

| Round | Editor | Order judged | Figure 4 moved to |
|---|---|---|---|
| 1 | Opus | 1, 2, 4, 3, 4A, 5 | before the tumors |
| 2 | Astra | 1, 2, 3, 4A, 4, 5 | supplement |
| 3 | Opus | 1, 2, 3, 4A, 5, 4 | after Figure 2 |
| 4 | Neon | 1, 2, 4, 3, 4A, 5 | supplement |

- In every place in the main text, at least one step next to Figure 4 was called "weak" or "breaks".
- All four agreed that 1 → 2 works.
- The main objection was similar each time: after filtering, the benefit of other sums is unclear.
- They disagreed on the Uniform–Expression panel in the tumor figure: Astra and Neon want it early, Opus (round 3) last.

## My recommendation

Use **1, 2, 3, 4A, 5** with correspondence analysis as Supplementary Figure 1. If you want it in the main text, put it directly after Figure 2. I would not use it as the ending in its current form.

## Your decisions

1. Correspondence analysis: supplement, after Figure 2, or rebuilt as an ending?
2. Homoskedastic and QVF in the main simulation figure, with Landa reduced? This reverses your decisions of 2026-12-21 and 2026-12-23 (`artifact/decisions.md`).
3. Tumor figure: comparison early (as now) or last?
4. Which of these changes should go into the real figures? So far none has.

## Files

- Final version: `out/20261227_editor_rounds/final4/` (`story.md`, `figures/`, `more/` for supplement candidates)
- Judged version: `out/20261227_editor_rounds/round4/`
- Baseline, six current figures: `out/20261227_editor_rounds/baseline/`
- Brief: `artifact/handoff/20261227-0547_neon_editor-round4.md`
